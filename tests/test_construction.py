import unittest
from rules.construction import *
from rules.program_market import offer

class ConstructionTests(unittest.TestCase):
    def test_mpcp(self):
        task=mpcp(8)
        self.assertEqual(task.parts_cost,2240)
        self.assertEqual(task.design_target,8)
        self.assertEqual(task.software_multiplier,8)
    def test_masking(self):
        task=persona_chip("Masking",6,True)
        self.assertEqual(task.design_modifier,2)
        self.assertEqual(task.software_multiplier,3)
    def test_sass_restriction(self):
        with self.assertRaises(ValueError):
            persona_chip("Bod",6,True)
    def test_reality(self):
        self.assertEqual(reality_filter(8).parts_cost,560)
        self.assertEqual(len(reality_filter(8).installation_tests),2)
    def test_ras(self):
        self.assertEqual(ras_override(8).parts_cost,1280)
    def test_upgrade(self):
        self.assertEqual(len(incompatible_after_mpcp_change(8,9)),5)
        self.assertEqual(incompatible_after_mpcp_change(8,8),())
    def test_price_bands(self):
        self.assertEqual([offer(r,2).price for r in (3,4,7,10)],[1800,6400,49000,200000])
