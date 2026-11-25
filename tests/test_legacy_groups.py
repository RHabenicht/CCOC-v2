import unittest
from pathlib import Path
from decimal import Decimal
from rules.legacy_groups import groups,convert
from rules.legacy import import_deck
from rules.inventory import Program

FIXTURE=Path(__file__).resolve().parents[1]/"upstream"/"1.61"/"test.xml"

class LegacyGroupsTests(unittest.TestCase):
    def test_original_standard_deck(self):
        d=import_deck(FIXTURE,0)
        self.assertEqual(d.name,"Cyberclaws")
        self.assertEqual(d.deck.active,1200)
        self.assertTrue(d.deck.sass)
    def test_original_inventory(self):
        g=groups(FIXTURE)
        ids=[x.index for x in g if x.name in ("Utilities","Miscellaneous Components")]
        r=convert(FIXTURE,ids)
        self.assertEqual(len(r.programs),1)
        self.assertEqual(len(r.accessories),4)
        self.assertEqual(r.programs[0].label,"Melancolic Death")
        self.assertEqual(r.programs[0].packaging,"occ")
        self.assertEqual(r.programs[0].metrics(),(10,Decimal(3300)))
        self.assertTrue(all(a.ports_per_unit==0 and not a.active for a in r.accessories))
    def test_unsupported_retained(self):
        g=groups(FIXTURE)
        ids=[x.index for x in g if x.name=="Frames/Agents/Constructs"]
        r=convert(FIXTURE,ids)
        self.assertFalse(r.programs)
        self.assertTrue(r.warnings)
    def test_packaging(self):
        self.assertEqual(Program("Browse",6,packaging="object_only").metrics()[1],5400)
