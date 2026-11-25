import unittest
from rules.hardware import Hardware
from rules.project import Project,dumps,loads
from rules.persona import Persona
from rules.custom import CustomDeck
from rules.deck_build import estimate

class HardwareProjectTests(unittest.TestCase):
    def setUp(self):
        self.deck=CustomDeck(Persona(8,6,6,6,6),1000,1500,480)
        self.h=Hardware("radio",4)
    def test_roundtrip(self):
        p=Project("Wireless",self.deck,hardware=(self.h,))
        self.assertEqual(loads(dumps(p)),p)
        self.assertEqual(p.totals().hardware_cost,1560)
        self.assertEqual(p.totals().total,self.deck.calculate().total+1560)
        self.assertTrue(any("Radio Link" in w for w in p.totals().warnings))
    def test_build(self):
        a=estimate(self.deck,5000,7500)
        b=estimate(self.deck,5000,7500,hardware=(self.h,))
        self.assertEqual(b.cash_cost-a.cash_cost,1560)
