import unittest
from tempfile import TemporaryDirectory
from pathlib import Path
from rules.legacy import read_root
from rules.documents import legacy_inspect
from rules.legacy_archive import archive
from rules.legacy_xml import parse

class LegacyEncodingTests(unittest.TestCase):
    def test_utf16(self):
        raw='<?xml version="1.0" encoding="UTF-16"?><paydata><cyberterminal name="Café"/></paydata>'.encode("utf-16")
        with TemporaryDirectory() as d:
            p=Path(d)/"original.xml";p.write_bytes(raw)
            self.assertEqual(read_root(p)[0].get("name"),"Café")
            self.assertEqual(legacy_inspect(p)[0][1],"Café")
            self.assertEqual(archive(p).bytes(),raw)
    def test_windows1252(self):
        raw='<?xml version="1.0" encoding="windows-1252"?><paydata><cyberterminal name="Café"/></paydata>'.encode("cp1252")
        self.assertEqual(parse(raw)[0].get("name"),"Café")
    def test_utf16_dtd(self):
        with self.assertRaises(ValueError):
            parse('<!DOCTYPE paydata><paydata/>'.encode("utf-16"))
