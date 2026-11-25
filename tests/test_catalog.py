import unittest
from rules.stock import STOCK
from rules.peripherals import *

class CatalogTests(unittest.TestCase):
    def test_stock(self):
        self.assertEqual(len(STOCK),8)
        self.assertEqual(STOCK[-1].price,1500000)
        self.assertEqual(STOCK[4].io,360)
    def test_suzyq_peripherals(self):
        total = active_memory(1000)+storage_memory(1500)+io_speed(480)+wired_interface(53)+ras_override(8)
        self.assertEqual(total,34668)
    def test_satellite(self):
        self.assertEqual(wireless_interface("satellite",1000),1560)
    def test_ports(self):
        self.assertEqual(additional_ports(3),705)
    def test_invalid(self):
        with self.assertRaises(ValueError):
            active_memory(-1)
