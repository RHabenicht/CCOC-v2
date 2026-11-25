import unittest
from fractions import Fraction
from rules.options import allowed_options, option, UTILITY_GROUPS
from rules.utilities import UTILITIES
from rules.ic import ic_size

class OptionsTests(unittest.TestCase):
    def test_coverage(self):
        self.assertEqual(set(UTILITY_GROUPS),set(UTILITIES))
    def test_eligibility(self):
        self.assertIn("Sneak",allowed_options("Browse"))
        self.assertNotIn("Sneak",allowed_options("Attack-M"))
    def test_rounding(self):
        self.assertEqual(option("DINAB",3).design_rating_delta,2)
    def test_sizes(self):
        self.assertEqual(option("One-shot").actual_size_factor,Fraction(1,4))
    def test_ic(self):
        self.assertEqual(ic_size("Killer",6),288)
