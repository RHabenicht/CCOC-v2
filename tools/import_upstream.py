"""Import the exact user-supplied CCOC 1.61 upstream archive without executing it."""
from pathlib import Path, PurePosixPath
import hashlib
import sys
from zipfile import ZipFile

SHA256 = "91835fdde464143b596dcdf047ab9055ad82e74402ba2334d1bbd5c910f21504"
archive=Path(sys.argv[1])
if hashlib.sha256(archive.read_bytes()).hexdigest()!=SHA256:
    raise SystemExit("Upstream archive checksum mismatch; import refused")
dest=Path("upstream/1.61")
if dest.exists():
    raise SystemExit("Upstream directory already exists; refusing overwrite")
with ZipFile(archive) as z:
    for member in z.infolist():
        p=PurePosixPath(member.filename)
        if p.is_absolute() or ".." in p.parts or "\\" in member.filename or (p.parts and ":" in p.parts[0]):
            raise SystemExit("Unsafe archive path")
    z.extractall(dest)
if not (dest/"Source/License (MPL 1.1).txt").is_file():
    raise SystemExit("Missing original license")
print("Original archive extracted with license and notices intact")
