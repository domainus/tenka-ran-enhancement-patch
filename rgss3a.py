"""Fast, deterministic RGSS3A (RGSSAD v3) archive reader and surgical updater.

Preserves untouched encrypted payloads verbatim (no decryption/re-encryption of
other entries), along with the original seed, per-entry keys, entry order, and
16-byte TOC terminator so restoring an entry reproduces the exact original
archive byte for byte.
"""

from dataclasses import dataclass
from pathlib import Path
import os
import struct

MAGIC = b"RGSSAD\x00\x03"
CHUNK_SIZE = 1024 * 1024


@dataclass(frozen=True)
class Entry:
    name: str
    raw_name: bytes
    offset: int
    size: int
    fkey: int


@dataclass(frozen=True)
class ArchiveIndex:
    seed: int
    table_key: int
    terminator: bytes
    entries: list[Entry]


def _norm(name: str) -> str:
    return name.replace("\\", "/").lower()


def _crypt_payload(data: bytes, fkey: int) -> bytes:
    buf = bytearray(data)
    size = len(buf)
    k = fkey & 0xFFFFFFFF
    n4 = (size // 4) * 4
    for i in range(0, n4, 4):
        struct.pack_into("<I", buf, i, struct.unpack_from("<I", buf, i)[0] ^ k)
        k = (k * 7 + 3) & 0xFFFFFFFF
    if n4 < size:
        kb = struct.pack("<I", k)
        for i in range(n4, size):
            buf[i] ^= kb[i - n4]
    return bytes(buf)


def read_index(path: Path) -> ArchiveIndex:
    with path.open("rb") as f:
        magic = f.read(8)
        if magic != MAGIC:
            raise ValueError(f"Not an RGSS3A archive: {path} (magic={magic!r})")
        seed = struct.unpack("<I", f.read(4))[0]
        table_key = (seed * 9 + 3) & 0xFFFFFFFF
        kbytes = struct.pack("<I", table_key)
        entries: list[Entry] = []
        while True:
            raw16 = f.read(16)
            if len(raw16) < 4:
                raise ValueError(f"Truncated RGSS3A table of contents in {path}")
            offset = struct.unpack_from("<I", raw16, 0)[0] ^ table_key
            if offset == 0:
                terminator = raw16
                break
            if len(raw16) != 16:
                raise ValueError(f"Truncated RGSS3A entry header in {path}")
            size = struct.unpack_from("<I", raw16, 4)[0] ^ table_key
            fkey = struct.unpack_from("<I", raw16, 8)[0] ^ table_key
            nlen = struct.unpack_from("<I", raw16, 12)[0] ^ table_key
            enc_name = f.read(nlen)
            if len(enc_name) != nlen:
                raise ValueError(f"Truncated RGSS3A entry name in {path}")
            raw_name = bytes(enc_name[i] ^ kbytes[i & 3] for i in range(nlen))
            entries.append(
                Entry(
                    name=raw_name.decode("utf-8", "replace"),
                    raw_name=raw_name,
                    offset=offset,
                    size=size,
                    fkey=fkey,
                )
            )
    return ArchiveIndex(seed=seed, table_key=table_key, terminator=terminator, entries=entries)


def read_entry(path: Path, target_name: str, index: ArchiveIndex | None = None) -> bytes:
    idx = index or read_index(path)
    want = _norm(target_name)
    for entry in idx.entries:
        if _norm(entry.name) == want:
            with path.open("rb") as f:
                f.seek(entry.offset)
                enc = f.read(entry.size)
            if len(enc) != entry.size:
                raise ValueError(f"Truncated payload for {entry.name} in {path}")
            return _crypt_payload(enc, entry.fkey)
    raise KeyError(f"Entry not found in {path}: {target_name}")


def replace_entries(src_path: Path, dst_path: Path, replacements: dict[str, bytes]) -> None:
    """Write a copy of src_path with named entries replaced deterministically.

    Untouched entries are stream-copied verbatim in encrypted form.
    """
    idx = read_index(src_path)
    norm_repl = {_norm(k): v for k, v in replacements.items()}
    matched: set[str] = set()

    # Pre-encrypt replacements and compute TOC size.
    kbytes = struct.pack("<I", idx.table_key)
    toc_size = 12 + len(idx.terminator)
    for entry in idx.entries:
        toc_size += 16 + len(entry.raw_name)

    encrypted_repl: dict[str, bytes] = {}
    new_meta: list[tuple[Entry, int, int, bytes | None]] = []
    cur_off = toc_size
    for entry in idx.entries:
        key = _norm(entry.name)
        if key in norm_repl:
            matched.add(key)
            enc_payload = _crypt_payload(norm_repl[key], entry.fkey)
            encrypted_repl[key] = enc_payload
            new_size = len(enc_payload)
            new_meta.append((entry, cur_off, new_size, enc_payload))
        else:
            new_size = entry.size
            new_meta.append((entry, cur_off, new_size, None))
        cur_off += new_size

    missing = set(norm_repl.keys()) - matched
    if missing:
        raise KeyError(f"Entries not found in {src_path}: {sorted(missing)}")

    tmp_path = dst_path.with_name(dst_path.name + ".tmp")
    try:
        with src_path.open("rb") as src, tmp_path.open("wb") as dst:
            dst.write(MAGIC)
            dst.write(struct.pack("<I", idx.seed))
            tk = idx.table_key
            for entry, new_off, new_size, _ in new_meta:
                dst.write(
                    struct.pack(
                        "<4I",
                        new_off ^ tk,
                        new_size ^ tk,
                        entry.fkey ^ tk,
                        len(entry.raw_name) ^ tk,
                    )
                )
                enc_name = bytes(entry.raw_name[i] ^ kbytes[i & 3] for i in range(len(entry.raw_name)))
                dst.write(enc_name)
            dst.write(idx.terminator)

            for entry, _new_off, _new_size, enc_payload in new_meta:
                if enc_payload is not None:
                    dst.write(enc_payload)
                else:
                    src.seek(entry.offset)
                    remaining = entry.size
                    while remaining > 0:
                        chunk = src.read(min(CHUNK_SIZE, remaining))
                        if not chunk:
                            raise ValueError(f"Unexpected EOF copying {entry.name} from {src_path}")
                        dst.write(chunk)
                        remaining -= len(chunk)
            dst.flush()
            os.fsync(dst.fileno())
        os.replace(tmp_path, dst_path)
    except Exception:
        if tmp_path.exists():
            tmp_path.unlink()
        raise
