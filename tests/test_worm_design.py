import unittest
from rules.worm_design import design_worm
from rules.inventory import Program

class WormDesignTests(unittest.TestCase):
    def test_original_sample(self):
        q=design_worm("Deathworm",1,[("Optimization",None)])
        self.assertEqual((q.actual_mp,q.design_mp,q.price),(1,4,400))
    def test_selective(self):
        self.assertEqual(design_worm("Dataworm",2,[("Selective",None)]).actual_mp,27)
    def test_options(self):
        with self.assertRaises(ValueError): design_worm("Dataworm",2,[("Sneak",1)])
    def test_inventory(self):
        self.assertEqual(Program("Deathworm",1,(("Optimization",None),)).metrics(),(1,400))
        self.assertEqual(Program("Killer",6,(("Optimization",None),)).metrics(),(144,115200))
