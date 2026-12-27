#!/usr/bin/env python3
"""Apply or restore the Tenka Ran Enhancement Patch.

Supports both unencrypted installs (loose Data/Scripts.rvdata2, such as Tenka
Ran EN) and encrypted installs (Game.rgss3a). Injects TROptions immediately
before Main, installs tr_scaler.dll beside Game.exe, and saves the original
Scripts.rvdata2 + SHA-256 checksum in .tr_patch_backup/ so --restore reverts
byte for byte. Never modifies save files or Game.ini.
"""

import argparse
import hashlib
import json
import os
from pathlib import Path
import shutil
import sys

import rgss3a
import rvdata2

PATCH_DIR = Path(__file__).resolve().parent
OPTIONS_RB = PATCH_DIR / "options.rb"
SCALER_DLL = PATCH_DIR / "tr_scaler.dll"

SCRIPT_TITLE = "TROptions"
SCRIPT_ID = "99900001"
BACKUP_DIR_NAME = ".tr_patch_backup"
BACKUP_SCRIPTS_NAME = "Scripts.original.rvdata2"
BACKUP_META_NAME = "backup.json"


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        while True:
            chunk = f.read(1024 * 1024)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def find_game_dir(raw_path: str) -> Path:
    p = Path(raw_path).expanduser().resolve()
    for cand in [p, p / "Tenka Ran EN", p / "Tenka Ran"]:
        if (cand / "Data" / "Scripts.rvdata2").is_file() or (cand / "Game.rgss3a").is_file():
            return cand
    raise FileNotFoundError(f"Could not find Data/Scripts.rvdata2 or Game.rgss3a in {p}")


def detect_mode(game_dir: Path) -> str:
    if (game_dir / "Game.rgss3a").is_file():
        return "rgss3a"
    if (game_dir / "Data" / "Scripts.rvdata2").is_file():
        return "loose"
    raise FileNotFoundError(f"Missing Data/Scripts.rvdata2 and Game.rgss3a in {game_dir}")


def strip_existing_tr_options(scripts_data: bytes) -> bytes:
    """Remove any previously injected TROptions script entry (for idempotent re-apply)."""
    root = rvdata2.loads(scripts_data)
    filtered = []
    for entry in root.children:
        strings = list(rvdata2.iter_strings(entry))
        if len(strings) >= 3 and strings[1].data == SCRIPT_TITLE.encode("utf-8"):
            continue
        filtered.append(entry)
    if len(filtered) == len(root.children):
        return scripts_data
    root.children = filtered
    return rvdata2.dumps(root)


def build_patched_scripts(original_scripts: bytes, options_code: str) -> bytes:
    base = strip_existing_tr_options(original_scripts)
    return rvdata2.insert_script(
        base,
        before_title="Main",
        title=SCRIPT_TITLE,
        code=options_code,
        script_id=SCRIPT_ID,
    )


def _write_atomic(path: Path, data: bytes) -> None:
    tmp = path.with_name(path.name + ".tmp")
    try:
        with tmp.open("wb") as f:
            f.write(data)
            f.flush()
            os.fsync(f.fileno())
        os.replace(tmp, path)
    except Exception:
        if tmp.exists():
            tmp.unlink()
        raise


def apply_patch(game_dir: Path) -> dict:
    mode = detect_mode(game_dir)
    if not OPTIONS_RB.is_file():
        raise FileNotFoundError(f"Missing {OPTIONS_RB}")
    if not SCALER_DLL.is_file():
        raise FileNotFoundError(f"Missing {SCALER_DLL} (run make first)")

    target_path = (game_dir / "Game.rgss3a") if mode == "rgss3a" else (game_dir / "Data" / "Scripts.rvdata2")
    backup_dir = game_dir / BACKUP_DIR_NAME
    backup_scripts_path = backup_dir / BACKUP_SCRIPTS_NAME
    backup_meta_path = backup_dir / BACKUP_META_NAME

    current_scripts = (
        rgss3a.read_entry(target_path, "Data/Scripts.rvdata2")
        if mode == "rgss3a"
        else target_path.read_bytes()
    )

    if backup_scripts_path.is_file() and backup_meta_path.is_file():
        original_scripts = backup_scripts_path.read_bytes()
        meta = json.loads(backup_meta_path.read_text(encoding="utf-8"))
        if sha256_bytes(original_scripts) != meta["original_scripts_sha256"]:
            raise ValueError("Backup Scripts.original.rvdata2 checksum mismatch; refusing to overwrite")
    else:
        original_scripts = strip_existing_tr_options(current_scripts)
        orig_target_sha = sha256_file(target_path) if original_scripts == current_scripts else None
        backup_dir.mkdir(exist_ok=True)
        backup_scripts_path.write_bytes(original_scripts)
        meta = {
            "mode": mode,
            "original_target_sha256": orig_target_sha,
            "original_scripts_sha256": sha256_bytes(original_scripts),
            "original_scripts_size": len(original_scripts),
        }
        backup_meta_path.write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")

    options_code = OPTIONS_RB.read_text(encoding="utf-8")
    patched_scripts = build_patched_scripts(original_scripts, options_code)

    if mode == "rgss3a":
        rgss3a.replace_entries(target_path, target_path, {"Data/Scripts.rvdata2": patched_scripts})
        verify_scripts = rgss3a.read_entry(target_path, "Data/Scripts.rvdata2")
    else:
        _write_atomic(target_path, patched_scripts)
        verify_scripts = target_path.read_bytes()

    if verify_scripts != patched_scripts:
        raise RuntimeError("Post-write verification of Data/Scripts.rvdata2 failed")

    shutil.copy2(SCALER_DLL, game_dir / "tr_scaler.dll")

    return {
        "game_dir": str(game_dir),
        "mode": mode,
        "target_sha256": sha256_file(target_path),
        "scripts_sha256": sha256_bytes(patched_scripts),
        "scaler_sha256": sha256_file(game_dir / "tr_scaler.dll"),
        "original_target_sha256": meta.get("original_target_sha256"),
    }


def restore_patch(game_dir: Path) -> dict:
    mode = detect_mode(game_dir)
    target_path = (game_dir / "Game.rgss3a") if mode == "rgss3a" else (game_dir / "Data" / "Scripts.rvdata2")
    backup_dir = game_dir / BACKUP_DIR_NAME
    backup_scripts_path = backup_dir / BACKUP_SCRIPTS_NAME
    backup_meta_path = backup_dir / BACKUP_META_NAME

    if not backup_scripts_path.is_file() or not backup_meta_path.is_file():
        raise FileNotFoundError(f"No patch backup found in {backup_dir}")

    meta = json.loads(backup_meta_path.read_text(encoding="utf-8"))
    original_scripts = backup_scripts_path.read_bytes()
    if sha256_bytes(original_scripts) != meta["original_scripts_sha256"]:
        raise ValueError("Backup Scripts.original.rvdata2 checksum mismatch")

    if mode == "rgss3a":
        rgss3a.replace_entries(target_path, target_path, {"Data/Scripts.rvdata2": original_scripts})
    else:
        _write_atomic(target_path, original_scripts)

    restored_sha = sha256_file(target_path)
    expected_sha = meta.get("original_target_sha256")
    if expected_sha and restored_sha != expected_sha:
        raise RuntimeError(
            f"Restored target SHA-256 mismatch: got {restored_sha}, expected {expected_sha}"
        )

    scaler_dst = game_dir / "tr_scaler.dll"
    if scaler_dst.is_file():
        scaler_dst.unlink()
    backup_scripts_path.unlink()
    backup_meta_path.unlink()
    try:
        backup_dir.rmdir()
    except OSError:
        pass

    return {
        "game_dir": str(game_dir),
        "mode": mode,
        "restored_target_sha256": restored_sha,
        "exact_match": expected_sha is not None and restored_sha == expected_sha,
    }


def verify_patch(game_dir: Path) -> dict:
    mode = detect_mode(game_dir)
    target_path = (game_dir / "Game.rgss3a") if mode == "rgss3a" else (game_dir / "Data" / "Scripts.rvdata2")
    scaler_dst = game_dir / "tr_scaler.dll"
    if not scaler_dst.is_file():
        raise FileNotFoundError(f"Missing {scaler_dst}")

    scripts_raw = (
        rgss3a.read_entry(target_path, "Data/Scripts.rvdata2")
        if mode == "rgss3a"
        else target_path.read_bytes()
    )
    root = rvdata2.loads(scripts_raw)
    found = False
    for entry in root.children:
        strings = list(rvdata2.iter_strings(entry))
        if len(strings) >= 3 and strings[1].data == SCRIPT_TITLE.encode("utf-8"):
            found = True
            break
    if not found:
        raise RuntimeError(f"Script {SCRIPT_TITLE!r} not found in {target_path}")

    return {
        "game_dir": str(game_dir),
        "mode": mode,
        "tr_options_present": found,
        "scaler_matches_build": sha256_file(scaler_dst) == sha256_file(SCALER_DLL),
        "target_sha256": sha256_file(target_path),
        "scaler_sha256": sha256_file(scaler_dst),
    }


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Tenka Ran Enhancement Patch installer")
    parser.add_argument("game_dir", help="Path to Tenka Ran folder (containing Data/Scripts.rvdata2 or Game.rgss3a)")
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--restore", action="store_true", help="Restore the exact original Scripts/archive and remove tr_scaler.dll")
    group.add_argument("--verify", action="store_true", help="Verify patch installation without modifying files")
    args = parser.parse_args(argv)

    game_dir = find_game_dir(args.game_dir)
    if args.restore:
        res = restore_patch(game_dir)
    elif args.verify:
        res = verify_patch(game_dir)
    else:
        res = apply_patch(game_dir)
    print(json.dumps(res, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
