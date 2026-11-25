import unittest
from tempfile import TemporaryDirectory
from pathlib import Path
from rules.legacy_export import export_deck,save_legacy
from rules.legacy import import_deck
from rules.deck_metadata import DeckMetadata
from rules.custom import CustomDeck
from rules.persona import Persona
from rules.project import Project
from rules.stock import stock_config

class LegacyExportTests(unittest.TestCase):
    def test_roundtrip(self):
        d=CustomDeck(Persona(8,6,6,6,6),1000,1500,480,4,2,iccm=True,cable_cost=53,sass=True,reality_filter=True)
        p=Project("Example",d,metadata=DeckMetadata(8,"Mitsumi","User","Forest"))
        with TemporaryDirectory() as td:
            path=Path(td)/"export.xml"
            save_legacy(path,p)
            result=import_deck(path,0)
            self.assertEqual(result.deck,d)
            self.assertEqual(result.metadata,p.metadata)
            with self.assertRaises(FileExistsError):save_legacy(path,p)
    def test_stock_rejected(self):
        with self.assertRaises(ValueError):
            export_deck(Project("Stock",stock_config("CMT Portal")))

    def test_custom_icon_cost(self):
        p=Project("Icon",CustomDeck(Persona(8,6,6,6,6),1000,1500,480),metadata=DeckMetadata(8))
        self.assertEqual(p.totals().icon_cost,55040)
        self.assertEqual(p.totals().total,p.deck.calculate().total+55040)
        with self.assertRaises(ValueError):
            Project("Invalid",p.deck,metadata=DeckMetadata(9)).totals()
