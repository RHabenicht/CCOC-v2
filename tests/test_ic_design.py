import unittest
from rules.ic_design import design_ic

class ICDesignTests(unittest.TestCase):
    def test_market(self):
        q=design_ic("Killer",6)
        self.assertEqual((q.actual_mp,q.price,q.availability,q.days),(288,57600,8,14))
    def test_optimization(self):
        q=design_ic("Killer",6,[("Optimization",None)])
        self.assertEqual((q.actual_mp,q.design_mp),(144,576))
    def test_incompatible(self):
        with self.assertRaises(ValueError):
            design_ic("Killer",6,[("Shield",None),("Shift",None)])
    def test_proactive(self):
        with self.assertRaises(ValueError):
            design_ic("Probe",6,[("Cascading IC",None)])
    def test_expert(self):
        with self.assertRaises(ValueError):
            design_ic("Killer",6,[("Expert Defense",4)])
