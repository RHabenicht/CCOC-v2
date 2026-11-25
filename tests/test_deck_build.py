import unittest
from rules.custom import CustomDeck
from rules.persona import Persona
from rules.deck_build import deck_tasks,estimate

class DeckBuildTests(unittest.TestCase):
    def setUp(self):
        self.deck=CustomDeck(Persona(8,6,6,6,6),1000,1500,480,4,2,iccm=True,cable_cost=53)
    def test_components(self):
        t=deck_tasks(self.deck,5000,7500)
        self.assertEqual(len(t),15)
        self.assertIn("ICCM",[x.name for x in t])
        self.assertIn("Response Increase",[x.name for x in t])
    def test_total(self):
        p=estimate(self.deck,5000,7500,4096,4,6,"self")
        self.assertEqual(p.cash_cost,sum(x.cost for x in p.components))
        self.assertEqual(p.base_hours,sum(x.base_hours for x in p.components))
    def test_partial(self):
        p=estimate(self.deck,5000,7500,4096,4,6,"precooked",component_modes={"MPCP":"self"})
        m=next(c for c in p.components if c.name=="MPCP")
        self.assertTrue(any(s.name=="Chip encoding" for s in m.stages))
        a=next(c for c in p.components if c.name=="Bod")
        self.assertFalse(any(s.name=="Chip encoding" for s in a.stages))
