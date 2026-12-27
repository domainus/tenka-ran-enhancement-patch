#!/usr/bin/env python3
"""Automated tests for the Tenka Ran Enhancement Patch."""

import hashlib
import os
from pathlib import Path
import shutil
import tempfile
import unittest
import zlib

import apply_patch
import rvdata2

PATCH_DIR = Path(__file__).resolve().parent
LOCAL_SAMPLE_DIR = Path(os.environ["TENKA_RAN_DIR"]) if os.environ.get("TENKA_RAN_DIR") else None


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        while True:
            chunk = f.read(1024 * 1024)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


class TestTenkaRanPatch(unittest.TestCase):
    def test_options_rb_exists_and_ruby19_safe(self):
        src = (PATCH_DIR / "options.rb").read_text(encoding="utf-8")
        self.assertIn("module TROptions", src)
        self.assertIn("tr_scaler.dll", src)
        self.assertIn("tr_scaler_present", src)
        self.assertNotIn("KEOptions", src)
        self.assertNotIn("ke_scaler", src)
        self.assertNotIn("RHWOptions", src)
        self.assertNotIn("rhw_scaler", src)
        self.assertNotIn("&.", src)
        self.assertNotIn("%i[", src)

    def test_scaler_dll_built(self):
        dll = PATCH_DIR / "tr_scaler.dll"
        self.assertTrue(dll.is_file())
        self.assertGreater(dll.stat().st_size, 4096)

    def test_loose_apply_idempotent_and_restore(self):
        # Build a minimal valid synthetic Scripts.rvdata2 so tests pass anywhere (including CI/public checkout)
        def make_entry(sid: str, title: str, code: str):
            def u(b: bytes):
                return rvdata2.Wrapped("I", [rvdata2.String(b), rvdata2.Raw(b";\x00"), rvdata2.Raw(b"T")], b"\x06")
            return rvdata2.Seq("[", [u(sid.encode()), u(title.encode()), u(zlib.compress(code.encode()))])

        synthetic_scripts = rvdata2.dumps(
            rvdata2.Seq("[", [
                make_entry("1", "Vocab", "module Vocab; end\n"),
                make_entry("2", "Main", "rgss_main { SceneManager.run }\n"),
            ])
        )

        with tempfile.TemporaryDirectory(prefix="tr-patch-test-") as td:
            work = Path(td) / "Tenka Ran EN"
            (work / "Data").mkdir(parents=True)
            scripts_path = work / "Data" / "Scripts.rvdata2"
            scripts_path.write_bytes(synthetic_scripts)
            save_file = work / "Save01.rvdata2"
            save_file.write_bytes(b"untouched-save")

            orig_sha = sha256_file(scripts_path)
            res1 = apply_patch.apply_patch(work)
            self.assertEqual(res1["mode"], "loose")
            self.assertEqual(res1["original_target_sha256"], orig_sha)
            self.assertTrue((work / "tr_scaler.dll").is_file())

            root = rvdata2.loads(scripts_path.read_bytes())
            titles = [list(rvdata2.iter_strings(e))[1].data.decode("utf-8") for e in root.children]
            self.assertEqual(titles, ["Vocab", "TROptions", "Main"])

            res2 = apply_patch.apply_patch(work)
            self.assertEqual(res2["target_sha256"], res1["target_sha256"])

            v = apply_patch.verify_patch(work)
            self.assertTrue(v["tr_options_present"])
            self.assertTrue(v["scaler_matches_build"])

            r = apply_patch.restore_patch(work)
            self.assertTrue(r["exact_match"])
            self.assertEqual(r["restored_target_sha256"], orig_sha)
            self.assertFalse((work / "tr_scaler.dll").exists())
            self.assertFalse((work / apply_patch.BACKUP_DIR_NAME).exists())
            self.assertEqual(save_file.read_bytes(), b"untouched-save")

    def test_real_scripts_if_available(self):
        if LOCAL_SAMPLE_DIR is None:
            self.skipTest("Set TENKA_RAN_DIR to run real-game round-trip test")
        src_scripts = LOCAL_SAMPLE_DIR / "Data" / "Scripts.rvdata2"
        if not src_scripts.is_file():
            self.skipTest("TENKA_RAN_DIR/Data/Scripts.rvdata2 not present")

        with tempfile.TemporaryDirectory(prefix="tr-real-test-") as td:
            work = Path(td) / "Tenka Ran EN"
            (work / "Data").mkdir(parents=True)
            dst_scripts = work / "Data" / "Scripts.rvdata2"
            shutil.copy2(src_scripts, dst_scripts)
            orig_sha = sha256_file(dst_scripts)

            res1 = apply_patch.apply_patch(work)
            self.assertNotEqual(res1["target_sha256"], orig_sha)
            r = apply_patch.restore_patch(work)
            self.assertTrue(r["exact_match"])
            self.assertEqual(r["restored_target_sha256"], orig_sha)


if __name__ == "__main__":
    unittest.main()
