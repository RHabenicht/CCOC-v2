import unittest
from tempfile import TemporaryDirectory
from pathlib import Path
from rules.legacy import missing_hardware,import_deck
from rules.hardware import Hardware
from test_legacy import SAMPLE

class LegacyWirelessTests(unittest.TestCase):
    def test_explicit_dish(self):
        with TemporaryDirectory() as d:
            path=Path(d)/"old.xml"
            path.write_text(SAMPLE)
            self.assertEqual(missing_hardware(path,0),(("satellite",3),))
            self.assertFalse(import_deck(path,0).hardware)
            h=Hardware("satellite",3,"fixed",10)
            self.assertEqual(import_deck(path,0,{"satellite":h}).hardware,(h,))
            with self.assertRaises(ValueError):
                import_deck(path,0,{"satellite":Hardware("satellite",4,"fixed")})
