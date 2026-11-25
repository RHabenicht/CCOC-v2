import unittest
from rules.pricing import Component, quote, cold_asist_rating
from rules.programming import program_size, maximum_rating

class MatrixTests(unittest.TestCase):
    def test_suzyq(self):
        components = [Component(n,h,s) for n,h,s in [
            ("MPCP",8,8),("Bod",1,6),("Evasion",2,6),
            ("Masking",2,6),("Sensor",1,6),("Response",2,8),
            ("Hardening",8,4),("ICCM",4,8),("Hot ASIST",2,8)]]
        q = quote(8,110,components,[34668],[1000])
        self.assertEqual(q.hardware,2920)
        self.assertEqual(q.software,422400)
        self.assertEqual(q.total,459988)
    def test_reality_filter(self):
        self.assertEqual(quote(8,110,[Component("Reality filter",8,8)]).total,56832)
    def test_cold_asist(self):
        self.assertEqual(cold_asist_rating(7),4)
        self.assertEqual(cold_asist_rating(8),4)
    def test_size(self):
        self.assertEqual(program_size(6,3),108)
        self.assertEqual(program_size(2,3,0),3)
    def test_skill(self):
        self.assertEqual(maximum_rating(5,True),7)
        self.assertEqual(maximum_rating(5),5)
    def test_bad_cost(self):
        with self.assertRaises(ValueError):
            quote(8,110,[],[-1])

if __name__ == "__main__":
    unittest.main()
