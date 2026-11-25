import unittest
from tempfile import TemporaryDirectory
from pathlib import Path
from rules.legacy_export import save_legacy
from rules.legacy_groups import groups,convert
from rules.inventory import Program
from rules.project import Project
from rules.custom import CustomDeck
from rules.persona import Persona

class ProgramExportTests(unittest.TestCase):
    def test_groups_roundtrip(self):
        d=CustomDeck(Persona(8,6,6,6,6),1000,1500,480)
        programs=(Program("Browse",4,(("Optimization",None),),label="Browser"),
            Program("Deathworm",1,(("Optimization",None),),packaging="occ"),
            Program("Black (Psychotropic)",1,(("Expert Offense",1),),details=(("Effect.Description","Example"),("Psychotropy.Type","Frenzy"))))
        with TemporaryDirectory() as td:
            path=Path(td)/"export.xml"
            save_legacy(path,Project("Deck",d,programs),True)
            result=convert(path,[g.index for g in groups(path)])
            self.assertEqual(result.programs,programs)
    def test_unsupported_packaging(self):
        d=CustomDeck(Persona(8,6,6,6,6),1000,1500,480)
        with TemporaryDirectory() as td:
            path=Path(td)/"export.xml"
            w=save_legacy(path,Project("Deck",d,(Program("Browse",4,packaging="object_only"),)),True)
            self.assertTrue(any("Object-only" in x for x in w))
            self.assertFalse(groups(path))
