import unittest
import tempfile
from pathlib import Path
from rules.documents import *
from rules.custom import CustomDeck
from rules.persona import Persona

class DocumentTests(unittest.TestCase):
    def setUp(self):
        self.deck=CustomDeck(Persona(8,6,6,6,6),1000,1500,480,4,2,iccm=True,cable_cost=53)
    def test_roundtrip(self):
        self.assertEqual(decode(encode("Deck",self.deck)),("Deck",self.deck))
    def test_save_load(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"deck.json"
            save(p,"Deck",self.deck)
            self.assertEqual(load(p),("Deck",self.deck))
    def test_legacy(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"deck.xml"
            p.write_text('<paydata><cyberterminal name="Test" cost="100"/></paydata>')
            self.assertEqual(legacy_inspect(p),[("cyberterminal","Test","100")])
    def test_reject_dtd(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/"deck.xml"
            p.write_text('<!DOCTYPE paydata><paydata/>')
            with self.assertRaises(ValueError):
                legacy_inspect(p)
    def test_export(self):
        self.assertIn("460,116.00",deck_sheet("Deck",self.deck))
