import unittest
from decimal import Decimal
from rules.equipment import CATALOG
from rules.stock import TERMINALS

class EquipmentMarketTests(unittest.TestCase):
    def test_legal_terminals(self):
        self.assertEqual(len(TERMINALS),6)
        self.assertEqual(TERMINALS[1].price,1900)
        self.assertEqual((TERMINALS[-1].bod,TERMINALS[-1].sensor),(5,4))
    def test_variable(self):
        q=CATALOG["Audio speakers"].market(chosen_price=475)
        self.assertEqual((q.price,q.availability),(475,"4/24 hrs"))
        with self.assertRaises(ValueError):
            CATALOG["Monitor"].cost(chosen_price=25001)
    def test_credstick(self):
        self.assertEqual(CATALOG["Credstick reader"].cost(3),60000)
        with self.assertRaises(ValueError):
            CATALOG["Credstick reader"].cost(6)
    def test_metadata(self):
        q=CATALOG["Retinal scanner"].market(4)
        self.assertEqual((q.price,q.availability,q.street_index),(4000,"6/72 hrs",Decimal(3)))
        self.assertEqual(CATALOG["Micro-camcorder"].market().legality,"8P-U")
    def test_fixed_values(self):
        self.assertEqual(CATALOG["Satellite dish (fixed)"].cost(),900)
        self.assertEqual(CATALOG["Power cord"].cost(),150)
        self.assertEqual(CATALOG["Simlink"].cost(1),30000)
