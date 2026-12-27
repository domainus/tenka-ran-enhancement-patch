"""Round-trip editor for Ruby Marshal 4.8 data used by RPG Maker VX Ace."""

from dataclasses import dataclass
import zlib


@dataclass
class Raw:
    data: bytes


@dataclass
class String:
    data: bytes


@dataclass
class Seq:
    tag: str
    children: list


@dataclass
class Wrapped:
    kind: str
    children: list
    between: bytes = b""
    tail: bytes = b""


def _read_long(data, pos):
    start = pos
    value = data[pos]
    pos += 1
    if value >= 128:
        value -= 256
    if value == 0:
        return 0, pos, data[start:pos]
    if 4 < value < 128:
        return value - 5, pos, data[start:pos]
    if -129 < value < -4:
        return value + 5, pos, data[start:pos]
    if value > 0:
        end = pos + value
        return int.from_bytes(data[pos:end], "little"), end, data[start:end]
    length = -value
    end = pos + length
    number = int.from_bytes(data[pos:end], "little") - (1 << (8 * length))
    return number, end, data[start:end]


def _encode_long(value):
    if value == 0:
        return b"\x00"
    if 0 < value < 123:
        return bytes([value + 5])
    if -124 < value < 0:
        return bytes([(value - 5) & 0xFF])
    if value > 0:
        length = (value.bit_length() + 7) // 8
        return bytes([length]) + value.to_bytes(length, "little")
    length = 1
    while value < -(1 << (8 * length)):
        length += 1
    payload = value + (1 << (8 * length))
    return bytes([(-length) & 0xFF]) + payload.to_bytes(length, "little")


def _parse_value(data, pos):
    start = pos
    kind = chr(data[pos])
    pos += 1

    if kind in "0TF":
        return Raw(data[start:pos]), pos
    if kind in "i@;":
        _, pos, _ = _read_long(data, pos)
        return Raw(data[start:pos]), pos
    if kind == "l":
        pos += 1  # sign byte
        length, pos, _ = _read_long(data, pos)
        pos += length * 2
        return Raw(data[start:pos]), pos
    if kind in ("f", "/"):
        length, pos, _ = _read_long(data, pos)
        pos += length
        return Raw(data[start:pos]), pos
    if kind == '"':
        length, pos, _ = _read_long(data, pos)
        end = pos + length
        return String(data[pos:end]), end
    if kind == ":":
        length, pos, _ = _read_long(data, pos)
        pos += length
        return Raw(data[start:pos]), pos
    if kind == "[":
        count, pos, _ = _read_long(data, pos)
        children = []
        for _ in range(count):
            child, pos = _parse_value(data, pos)
            children.append(child)
        return Seq("[", children), pos
    if kind in "{":
        count, pos, _ = _read_long(data, pos)
        children = []
        for _ in range(count * 2):
            child, pos = _parse_value(data, pos)
            children.append(child)
        return Seq("{", children), pos
    if kind == "}":
        count, pos, _ = _read_long(data, pos)
        children = []
        for _ in range(count * 2):
            child, pos = _parse_value(data, pos)
            children.append(child)
        default, pos = _parse_value(data, pos)
        children.append(default)
        return Seq("}", children), pos
    if kind in "oS":
        symbol, pos = _parse_value(data, pos)
        count, pos, raw_count = _read_long(data, pos)
        children = [symbol]
        for _ in range(count * 2):
            child, pos = _parse_value(data, pos)
            children.append(child)
        return Wrapped(kind, children, raw_count), pos
    if kind == "I":
        inner, pos = _parse_value(data, pos)
        count, pos, raw_count = _read_long(data, pos)
        children = [inner]
        for _ in range(count * 2):
            child, pos = _parse_value(data, pos)
            children.append(child)
        return Wrapped("I", children, raw_count), pos
    if kind == "u":
        symbol, pos = _parse_value(data, pos)
        length, pos, raw_count = _read_long(data, pos)
        tail = data[pos : pos + length]
        pos += length
        return Wrapped("u", [symbol], raw_count, tail), pos
    if kind in "UeC":
        symbol, pos = _parse_value(data, pos)
        value, pos = _parse_value(data, pos)
        return Wrapped(kind, [symbol, value]), pos
    if kind in "cmM":
        symbol, pos = _parse_value(data, pos)
        return Wrapped(kind, [symbol]), pos
    raise ValueError(f"Unknown Marshal type {kind!r} at offset {start}")


def loads(data):
    if data[:2] != b"\x04\x08":
        raise ValueError("Expected Ruby Marshal version 4.8")
    root, pos = _parse_value(data, 2)
    if pos != len(data):
        raise ValueError(f"Trailing bytes after Marshal stream: {len(data) - pos}")
    return root


def _dump(node):
    if isinstance(node, Raw):
        return node.data
    if isinstance(node, String):
        return b'"' + _encode_long(len(node.data)) + node.data
    if isinstance(node, Seq):
        if node.tag == "[":
            count = len(node.children)
        elif node.tag == "{":
            count = len(node.children) // 2
        else:
            count = (len(node.children) - 1) // 2
        return node.tag.encode() + _encode_long(count) + b"".join(_dump(c) for c in node.children)
    if isinstance(node, Wrapped):
        out = node.kind.encode() + _dump(node.children[0])
        if node.kind in ("o", "S", "I", "u"):
            out += node.between
        out += b"".join(_dump(c) for c in node.children[1:])
        if node.kind == "u":
            out += node.tail
        return out
    raise TypeError(type(node))


def dumps(root):
    return b"\x04\x08" + _dump(root)


def iter_strings(node):
    if isinstance(node, String):
        yield node
    elif isinstance(node, Seq):
        for child in node.children:
            yield from iter_strings(child)
    elif isinstance(node, Wrapped):
        for child in node.children:
            yield from iter_strings(child)


def replace_strings(data, edits):
    """Replace exact string payloads, checking the expected occurrence count."""
    root = loads(data)
    expected = {}
    replacements = {}
    for old, new in edits:
        old = old.encode() if isinstance(old, str) else old
        new = new.encode() if isinstance(new, str) else new
        expected[old] = expected.get(old, 0) + 1
        replacements[old] = new
    seen = {old: 0 for old in expected}

    def replace_in(node):
        if isinstance(node, String):
            if node.data in seen:
                seen[node.data] += 1
                node.data = replacements[node.data]
        elif isinstance(node, (Seq, Wrapped)):
            for child in node.children:
                replace_in(child)

    replace_in(root)
    bad = {old: (seen[old], count) for old, count in expected.items() if seen[old] != count}
    if bad:
        raise ValueError(f"String replacement count mismatch: {bad}")
    return dumps(root)


def replace_script(data, title, edits):
    """Replace text in one compressed script in Scripts.rvdata2."""
    root = loads(data)
    matches = []
    for entry in root.children:
        strings = list(iter_strings(entry))
        if len(strings) >= 3 and strings[1].data == title.encode():
            matches.append(strings[2])
    if len(matches) != 1:
        raise ValueError(f"Expected one script named {title!r}, found {len(matches)}")
    code_node = matches[0]
    text = zlib.decompress(code_node.data).decode("utf-8")
    for old, new in edits:
        count = text.count(old)
        if count != 1:
            raise ValueError(f"Expected one {old!r} in {title}, found {count}")
        text = text.replace(old, new)
    code_node.data = zlib.compress(text.encode("utf-8"))
    return dumps(root)


def insert_script(data, before_title, title, code, script_id="99900001"):
    """Insert a new compressed script immediately before before_title in Scripts.rvdata2."""
    root = loads(data)
    target_idx = None
    for idx, entry in enumerate(root.children):
        strings = list(iter_strings(entry))
        if len(strings) < 3:
            continue
        if strings[1].data == title.encode("utf-8"):
            raise ValueError(f"Script {title!r} already exists")
        if strings[1].data == before_title.encode("utf-8"):
            if target_idx is not None:
                raise ValueError(f"Multiple scripts named {before_title!r}")
            target_idx = idx
    if target_idx is None:
        raise ValueError(f"Could not find script named {before_title!r}")

    def utf8_wrapped(payload):
        return Wrapped("I", [String(payload), Raw(b";\x00"), Raw(b"T")], b"\x06")

    compressed = zlib.compress(code.encode("utf-8"))
    new_entry = Seq("[", [
        utf8_wrapped(script_id.encode("utf-8")),
        utf8_wrapped(title.encode("utf-8")),
        utf8_wrapped(compressed),
    ])
    root.children.insert(target_idx, new_entry)
    return dumps(root)
