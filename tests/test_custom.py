import unittest
from rules.custom import CustomDeck
from rules.persona import Persona
from rules.utilities import utility_offer

class CustomTests(unittest.TestCase):
    def test_table_based_suzyq(self):
        d=CustomDeck(Persona(8,6,6,6,6),1000,1500,480,4,2,iccm=True,cable_cost=53)
        self.assertEqual(d.calculate(110).total,460116)
    def test_limit(self):
        with self.assertRaises(ValueError):
            CustomDeck(Persona(8,6,6,6,6),100,100,100,response=3).calculate(110)
    def test_attack(self):
        self.assertEqual(utility_offer("Attack-M",6).size,108)
    def test_black_hammer(self):
        self.assertEqual(utility_offer("Black Hammer",6).size,720)
