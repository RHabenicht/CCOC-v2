import unittest
from decimal import Decimal
from rules.assembly import *
from rules.construction import asist, mpcp, hardening

class AssemblyTests(unittest.TestCase):
    def test_precooked(self):
        self.assertEqual(software_acquisition(6,3,"precooked").software_cost,17820)
        self.assertFalse(software_acquisition(6,3,"precooked").cook_required)
    def test_hardwire(self):
        t=hardwire(asist(8),1250)
        self.assertEqual((t.parts_cost,t.installation_time),(2050,16))
        with self.assertRaises(ValueError):
            hardwire(mpcp(8))
    def test_salvage(self):
        t=salvage(hardening(8,4),True)
        self.assertEqual((t.installation_time,t.installation_tests),(16,(("Computer B/R",6),)))
    def test_cranial(self):
        c=cranial("Active memory",250)
        self.assertEqual((c.essence,c.cost),(Decimal("0.25"),50000))
        self.assertEqual(cranial("MPCP",8,100).cost,120)
    def test_custom_adjustment(self):
        self.assertEqual(custom_order_adjustment(1000,[500],5),Decimal("997.5"))
