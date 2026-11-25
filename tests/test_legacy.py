import tempfile
import unittest
from pathlib import Path
from rules.legacy import import_deck, standard_decks

SAMPLE='<paydata><cyberterminal name="Test" cost="549207"><mpcp rating="8"/><bod rating="6"/><evasion rating="6"/><masking rating="6" SASS="Test"/><sensor rating="6"/><ASIST rating="Hot"/><IO_speed rating="480"/><active_memory rating="1200"/><storage_memory rating="4000"/><matrix_interface cost="35"/><satellite_interface rating="3"/></cyberterminal><cyberterminal type="cranial" name="C2"/><SRItems name="Utilities"/></paydata>'

class LegacyTests(unittest.TestCase):
    def test_original_records(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"legacy.xml"
            p.write_text(SAMPLE,encoding="utf-8")
            self.assertEqual(standard_decks(p),((0,"Test","standard"),(1,"C2","cranial")))
            result=import_deck(p,0)
            self.assertTrue(result.deck.sass)
            self.assertEqual(result.deck.active,1200)
            self.assertTrue(any("satellite_interface" in w for w in result.warnings))
            self.assertEqual(p.read_text(),SAMPLE)
            with self.assertRaises(ValueError):
                import_deck(p,1)
    def test_dtd(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"legacy.xml"
            p.write_text('<!DOCTYPE paydata><paydata/>')
            with self.assertRaises(ValueError):
                standard_decks(p)
