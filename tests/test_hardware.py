import unittest
from decimal import Decimal
from rules.hardware import Hardware,transmission

class HardwareTests(unittest.TestCase):
    def test_transmission(self):
        self.assertEqual(transmission("radio",4).price,1000)
        self.assertEqual(transmission("radio",4).street_index,Decimal("0.5"))
    def test_satellite_separate_methods(self):
        h=Hardware("satellite",3,"standard portable",10)
        self.assertEqual(h.quote(8),4370)
        self.assertEqual(h.task(8).parts_cost,4125)
    def test_radio(self):
        self.assertEqual(Hardware("radio",4).quote(8),1560)
    def test_limits(self):
        with self.assertRaises(ValueError): Hardware("radio",9).quote(8)
        with self.assertRaises(ValueError): Hardware("satellite",4).quote(8)
    def test_amplifier(self):
        self.assertEqual(Hardware("signal amplifier",4,amplifier_cost=500).quote(8),535)
