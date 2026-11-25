import unittest
from decimal import Decimal
from rules.custom import CustomDeck
from rules.persona import Persona
from rules.inventory import Program,Accessory,inventory
from rules.equipment import CATALOG

class InventoryTests(unittest.TestCase):
    def setUp(self):
        self.deck=CustomDeck(Persona(8,6,6,6,6),100,500,480,reality_filter=True)
    def test_totals(self):
        r=inventory(self.deck,[Program("Browse",6,active=True)],[Accessory("Keyboard",50)])
        self.assertEqual((r.storage_used,r.active_used,r.ports_used),(36,36,1))
        self.assertEqual(r.software_cost,7200)
        self.assertEqual(r.total,self.deck.calculate().total+7250)
    def test_limits(self):
        r=inventory(self.deck,[Program("Attack-D",8,active=True)],[Accessory("Keyboard",50,9)],True)
        self.assertTrue(any("MPCP" in w for w in r.warnings))
        self.assertTrue(any("FUP" in w for w in r.warnings))
        self.assertTrue(any("Active memory" in w for w in r.warnings))
    def test_equipment(self):
        self.assertEqual(CATALOG["Offline storage (Mp)"].cost(100),550)
        self.assertEqual(CATALOG["Casing (barrier rating)"].cost(3),100)
        self.assertEqual(CATALOG["Casing (barrier rating)"].cost(4),600)
    def test_storage_only(self):
        r=inventory(self.deck,[Program("Browse",6)])
        self.assertEqual((r.storage_used,r.active_used),(36,0))
