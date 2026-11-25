import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from dataclasses import replace
from rules.legacy_archive import archive,restore
from rules.project import Project,dumps,loads
from rules.stock import stock_config

class LegacyArchiveTests(unittest.TestCase):
    def test_exact_roundtrip(self):
        raw=b'\xef\xbb\xbf<?xml version="1.0" encoding="UTF-8"?>\r\n<paydata><unknown data="keep"/></paydata>'
        with TemporaryDirectory() as d:
            p=Path(d)/"original.xml";p.write_bytes(raw)
            a=archive(p)
            project=Project("Old",stock_config("CMT Portal"),legacy_archives=(a,))
            loaded=loads(dumps(project))
            self.assertEqual(loaded.legacy_archives[0].bytes(),raw)
            out=Path(d)/"copy.xml";restore(out,loaded.legacy_archives[0])
            self.assertEqual(out.read_bytes(),raw)
            with self.assertRaises(FileExistsError):restore(out,a)
            with self.assertRaises(ValueError):replace(a,digest="bad").bytes()
