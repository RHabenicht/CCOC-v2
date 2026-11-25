import unittest
from fractions import Fraction
from rules.character import *
from rules.dice import success_test,task_time

class CharacterDiceTests(unittest.TestCase):
    def test_profile(self):
        c=Character("Decker",{"Computer B/R":Skill(6),"Cyberterminal Design":Skill(5,"attribute")},4,1000,1000,microtronics="Shop")
        self.assertEqual(decode(encode(c)),c)
        self.assertEqual(c.skill("Cyberterminal Design").modifier(),4)
    def test_tools(self):
        self.assertEqual(tool_bonus("Kit","Facility"),-3)
        self.assertEqual(tool_bonus("Shop","Facility"),-1)
        with self.assertRaises(ValueError): tool_bonus("Shop","Kit")
    def test_sixes(self):
        seq=iter([6,6,2,5,1])
        r=success_test(3,13,die=lambda:next(seq))
        self.assertEqual(r.chains,((6,6,2),(5,),(1,)))
        self.assertEqual(r.successes,1)
    def test_complementary(self):
        seq=iter([4,1,4,6,2])
        self.assertEqual(success_test(2,4,complementary=3,die=lambda:next(seq)).successes,2)
        seq=iter([1,1,6,6])
        r=success_test(2,4,complementary=2,die=lambda:next(seq))
        self.assertTrue(r.all_ones)
        self.assertEqual(r.successes,0)
    def test_time(self):
        self.assertEqual(task_time(9,2),Fraction(9,2))
        seq=iter([2,3])
        self.assertEqual(task_time(11,0,lambda:next(seq)),3)
