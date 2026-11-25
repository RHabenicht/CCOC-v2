import unittest
from fractions import Fraction
from rules.software_quality import *

class SoftwareQualityTests(unittest.TestCase):
    def test_open_rule_of_six(self):
        dice=iter([6,6,3,4])
        q=occurrence_test(2,-2,1,lambda:next(dice))
        self.assertEqual((q.occurrence,q.modifier,q.rolls),(16,1,((6,6,3),(4,))))
    def test_debugging(self):
        t=debug_task(6,108,False)
        self.assertEqual((t.target,t.base_hours),(8,108))
        self.assertEqual(debug_result(t,5,4,2),(7,Fraction(54)))
        with self.assertRaises(ValueError): debug_task(6,108,source_available=False)
    def test_bug_ridden(self):
        self.assertEqual(bug_ridden(3),9)
    def test_verification(self):
        self.assertEqual(verification_task(108),(4,540))
        self.assertEqual(verification_task(108,True),(6,540))
    def test_glitch(self):
        dice=iter([6,5,1])
        self.assertEqual(glitch(lambda:next(dice))[:2],(12,"System crash"))
