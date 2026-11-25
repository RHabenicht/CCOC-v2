"""Lossless preservation of CCOC paydata files alongside migrated projects.
Legacy bytes are retained verbatim, including encoding and unsupported records.
The archive contains data only; no legacy code is executed.
"""
from dataclasses import dataclass
from pathlib import Path
from hashlib import sha256
from base64 import b64encode,b64decode
from xml.etree import ElementTree as ET

LIMIT=10_000_000

@dataclass(frozen=True)
class LegacyArchive:
    name:str
    digest:str
    data:str

    def bytes(self):
        if not isinstance(self.name,str) or not self.name or not isinstance(self.data,str) or len(self.data)>LIMIT*4//3+4:
            raise ValueError("Invalid legacy archive")
        raw=b64decode(self.data,validate=True)
        if len(raw)>LIMIT or sha256(raw).hexdigest()!=self.digest:
            raise ValueError("Legacy archive checksum or size mismatch")
        validate(raw)
        return raw

def validate(raw):
    from rules.legacy_xml import parse
    parse(raw)

def archive(path):
    path=Path(path)
    from rules.legacy_xml import read
    raw,_=read(path)
    return LegacyArchive(path.name,sha256(raw).hexdigest(),b64encode(raw).decode("ascii"))

def restore(path,a):
    path=Path(path)
    raw=a.bytes()
    with path.open("xb") as output:
        output.write(raw)
