"""Build a TextMate bundle from the current Blyx grammar without a second copy."""
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile, ZipInfo
import json
import plistlib
import sys

root = Path(__file__).resolve().parents[2]
grammar = json.loads((root / "highlighters/blyx.tmLanguage.json").read_text("utf8"))
assert grammar["scopeName"] == "source.blyx"
grammar.pop("$schema", None)
grammar.update(fileTypes=["blyx"], uuid="2C520FEC-5B01-457C-B772-64251DC1B833")
metadata = dict(name="Blyx", uuid="CBA3C0A0-6466-4016-9210-9AA79BBF372D")
files = {
    "info.plist": plistlib.dumps(metadata),
    "Syntaxes/Blyx.tmLanguage": plistlib.dumps(grammar),
    "LICENSE": (root / "LICENSE").read_bytes(),
}
with ZipFile(sys.argv[1], "w") as z:
    for name, data in files.items():
        entry = ZipInfo("Blyx.tmbundle/" + name)
        entry.external_attr = 0o644 << 16
        z.writestr(entry, data, compress_type=ZIP_DEFLATED)
