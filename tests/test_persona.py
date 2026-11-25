import unittest
from rules.persona import Persona

class PersonaTests(unittest.TestCase):
    def test_published_example(self):
        self.assertEqual(Persona(8,6,6,6,6).errors(), ())
        self.assertEqual(Persona(8,8,5,6,5).errors(), ())
    def test_individual_limit(self):
        self.assertIn("Bod exceeds MPCP", Persona(8,9,4,4,4).errors())
    def test_total_limit(self):
        self.assertTrue(Persona(8,7,6,6,6).errors())
    def test_negative(self):
        self.assertTrue(Persona(8,-1,6,6,6).errors())
    def test_invalid_mpcp(self):
        self.assertTrue(Persona(0,0,0,0,0).errors())
    def test_noninteger(self):
        self.assertTrue(Persona(8,6.5,6,6,6).errors())

if __name__ == "__main__":
    unittest.main()
