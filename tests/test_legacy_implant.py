import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from rules.legacy_implant import records,import_cranial

FIXTURE=Path(__file__).resolve().parents[1]/"upstream"/"1.61"/"test.xml"

class LegacyImplantTests(unittest.TestCase):
    def test_invalid_original(self):
        self.assertEqual(records(FIXTURE),((1,"invalid cranial"),))
        with self.assertRaises(ValueError):import_cranial(FIXTURE,1)
    def test_valid(self):
        raw='<paydata><cyberterminal type="cranial" name="C2"><mpcp rating="8"/><bod rating="6"/><evasion rating="6"/><masking rating="6" SASS="A"/><sensor rating="6"/><ASIST rating="Hot"/><IO_speed rating="480"/><active_memory rating="250"/><external_jackpoint cost="500"/><icon rating="4"/><reality_filter user="R" metaphor="Forest" cost="1"/></cyberterminal></paydata>'
        with TemporaryDirectory() as td:
            p=Path(td)/"source.xml";p.write_text(raw)
            item=import_cranial(p,0)
            self.assertEqual(item.name,"C2")
            self.assertEqual(item.deck.active,250)
            self.assertEqual(item.metadata.reality_metaphor,"Forest")
            self.assertTrue(item.deck.ras)
            self.assertGreater(item.calculate().essence,0)
            self.assertEqual(p.read_text(),raw)
