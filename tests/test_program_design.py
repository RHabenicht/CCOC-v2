import unittest
from rules.program_design import *

class DesignTests(unittest.TestCase):
    def test_market_example(self):
        d=design_utility("Attack-M",6,[("Stealth",4)])
        self.assertEqual((d.actual_mp,d.design_mp,d.price),(300,300,60000))
    def test_programming_example(self):
        d=design_utility("Attack-S",6,[("Targeting",None)])
        self.assertEqual(d.design_mp,256)
        self.assertEqual((plan(d).hours,plan(d).memory_mp),(28,25))
        t=programming_task(d,6,1000,1000,3,5)
        self.assertEqual((t.target,t.complementary_dice,t.base_days),(2,5,256))
    def test_layering(self):
        d=design_utility("Browse",6,[("Optimization",None),("Sensitive",None)])
        self.assertEqual((d.actual_mp,d.design_mp),(9,36))
    def test_conflict(self):
        with self.assertRaises(ValueError):
            design_utility("Attack-M",6,[("Chaser",None),("Penetration",None)])
    def test_max_rating(self):
        with self.assertRaises(ValueError):
            design_utility("Attack-M",6,[("Stealth",7)])
    def test_squeeze(self):
        d=design_utility("Browse",5,[("Squeeze",None)])
        self.assertEqual((d.actual_mp,d.upload_mp),(25,13))
    def test_no_plan(self):
        d=design_utility("Browse",6)
        self.assertEqual(programming_task(d,6,36,36).target,8)
    def test_memory(self):
        with self.assertRaises(ValueError):
            programming_task(design_utility("Browse",6),6,35,36)

    def test_mainframe_resources(self):
        d=design_utility("Browse",6)
        t=programming_task(d,6,0,0,host_color="Green",host_security=10)
        self.assertEqual((t.target,t.complementary_dice),(4,10))
        with self.assertRaises(ValueError):
            programming_task(d,6,0,0,host_color="Red",host_security=13)
