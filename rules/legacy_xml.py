"""Shared bounded XML parser for legacy CCOC files.
Windows-era exports may use UTF-8, UTF-16 or a declared Windows code page.
Reject DTD/entity declarations before parsing and preserve the original bytes.
"""
from pathlib import Path
from xml.etree import ElementTree as ET
import re

LIMIT=10_000_000

def decode_xml(raw):
    if len(raw)>LIMIT:
        raise ValueError("Legacy file exceeds 10 MB")
    if raw.startswith((b"\xff\xfe\x00\x00",b"\x00\x00\xfe\xff")):
        s=raw.decode("utf-32")
    elif raw.startswith((b"\xff\xfe",b"\xfe\xff")):
        s=raw.decode("utf-16")
    elif raw.startswith(b"\x00<\x00?"):
        s=raw.decode("utf-16-be")
    elif raw.startswith(b"<\x00?\x00"):
        s=raw.decode("utf-16-le")
    else:
        match=re.match(br'\s*<\?xml\s+[^?]*encoding\s*=\s*["\']([A-Za-z0-9_-]+)["\']',raw[:256],re.I)
        encoding=match.group(1).decode("ascii").lower() if match else "utf-8-sig"
        if encoding not in ("utf-8","utf-8-sig","us-ascii","ascii","windows-1252","cp1252","iso-8859-1"):
            raise ValueError("Unsupported legacy XML encoding: "+encoding)
        s=raw.decode(encoding)
    s=s.lstrip("\ufeff")
    if "<!DOCTYPE" in s.upper() or "<!ENTITY" in s.upper():
        raise ValueError("DTD/entity declarations are unsupported")
    return s

def parse(raw):
    root=ET.fromstring(decode_xml(raw))
    if root.tag!="paydata":
        raise ValueError("Not an original CCOC paydata document")
    return root

def read(path):
    with Path(path).open("rb") as f:
        raw=f.read(LIMIT+1)
    return raw,parse(raw)
