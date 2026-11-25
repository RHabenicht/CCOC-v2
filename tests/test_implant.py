import unittest
from decimal import Decimal
from rules.implant import cranial_deck,cyberlimb_deck
from rules.custom import CustomDeck
from rules.persona import Persona
from dataclasses import replace

class ImplantTests(unittest.TestCase):
    def setUp(self):
        self.deck=CustomDeck(Persona(8,6,6,6,6),250,0,480,4,2,iccm=True)
    def test_essence(self):
        q=cranial_deck(self.deck)
        self.assertEqual(q.essence,Decimal("3.35"))
        self.assertEqual(next(c for c in q.components if c.name=="Active memory").cost,50000)
        self.assertEqual(next(c for c in q.components if c.name=="MPCP").cost,Decimal("68198.4"))
    def test_external_storage(self):
        a=cranial_deck(self.deck)
        b=cranial_deck(replace(self.deck,storage=500),external_storage_cost=1000)
        self.assertEqual(b.cost-a.cost,1000)
        self.assertTrue(any("Storage" in w for w in b.warnings))
    def test_c2_constraints(self):
        for d in (replace(self.deck,ras=False),replace(self.deck,extra_ports=1),replace(self.deck,cable_cost=5)):
            with self.assertRaises(ValueError): cranial_deck(d)
    def test_limb(self):
        self.assertEqual(cyberlimb_deck(self.deck),self.deck.calculate())
        with self.assertRaises(ValueError): cyberlimb_deck(self.deck,hardwired=True)
