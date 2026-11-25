import unittest
from fractions import Fraction
from rules.upgrades import *
from rules.construction import hardening,mpcp

class UpgradeTests(unittest.TestCase):
    def test_difference(self):
        self.assertEqual(software_upgrade_days(100,200),100)
    def test_minimum(self):
        self.assertEqual(software_upgrade_days(100,80),20)
        self.assertEqual(software_upgrade_days(100,101),Fraction(101,4))
    def test_source_required(self):
        with self.assertRaises(ValueError):
            software_upgrade_days(100,200,False)
    def test_hardware(self):
        u=hardwired_upgrade(hardening(8,4),3,4,design_successes=5,old_design_mp=72,new_design_mp=128)
        self.assertEqual(u.task.installation_time,1)
        self.assertEqual(u.task.installation_tests,(("Computer B/R",6),))
        self.assertEqual(u.usable_design_successes,2)
        self.assertEqual(u.software_days,56)
    def test_restrictions(self):
        with self.assertRaises(ValueError):
            hardwired_upgrade(mpcp(8),7,8)
        with self.assertRaises(ValueError):
            hardwired_upgrade(hardening(8,4),3,4,True)
