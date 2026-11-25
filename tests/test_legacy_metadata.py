import unittest
from pathlib import Path
from rules.legacy import import_deck
from rules.project import Project,dumps,loads,summary
from rules.deck_metadata import DeckMetadata

FIXTURE=Path(__file__).resolve().parents[1]/"upstream"/"1.61"/"test.xml"

class LegacyMetadataTests(unittest.TestCase):
    def test_original(self):
        d=import_deck(FIXTURE,0)
        self.assertEqual(d.metadata.icon_rating,8)
        self.assertEqual(d.metadata.sass_systems,"Mitsumi")
        p=Project(d.name,d.deck,metadata=d.metadata)
        self.assertEqual(loads(dumps(p)),p)
        self.assertIn("Mitsumi",summary(p))
    def test_warnings(self):
        d=import_deck(FIXTURE,0)
        self.assertTrue(any("MPCP" in w for w in DeckMetadata(99).warnings(d.deck)))
