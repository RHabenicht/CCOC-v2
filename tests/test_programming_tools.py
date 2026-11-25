import unittest
from rules.programming_tools import *
from rules.program_design import design_utility

class ProgrammingToolsTests(unittest.TestCase):
    def test_suite(self):
        self.assertEqual(suite(5).design_mp,375)
        self.assertEqual(suite(5,2).design_mp,735)
        with self.assertRaises(ValueError): suite(5,6)
    def test_app(self):
        self.assertEqual(application(4,2).price,6400)
        with self.assertRaises(ValueError): application(4,11)
    def test_command(self):
        self.assertEqual(command_set(3,8).complex_actions,3)
        self.assertEqual(command_set(5,8,lambda:4).design_mp,20)
        with self.assertRaises(ValueError): command_set(9,8)
    def test_published_team(self):
        d=design_utility("Armor",8)
        members=[TeamMember(s,400,400,2) for s in (5,2,8,7)]
        q=team_task(d,members,2)
        self.assertEqual((q.dice,q.target,q.complementary_dice,q.base_days),(5,4,2,192))
        self.assertEqual(q.days_per_member(6),7)
    def test_team_limits(self):
        d=design_utility("Armor",8)
        with self.assertRaises(ValueError): team_task(d,[TeamMember(4,400,400)])
        with self.assertRaises(ValueError): team_task(d,[TeamMember(8,100,400)])
