import unittest
from decimal import Decimal
from rules.project import *
from rules.custom import CustomDeck
from rules.persona import Persona
from rules.documents import encode

class ProjectTests(unittest.TestCase):
    def setUp(self):
        self.deck=CustomDeck(Persona(8,6,6,6,6),100,500,480)
    def test_v1(self):
        self.assertEqual(loads(encode("Old",self.deck)),Project("Old",self.deck))
    def test_v2(self):
        p=Project("New",self.deck,(Program("Browse",6,(("Optimization",None),),True,True),),(Accessory("Keyboard",Decimal("50")),))
        self.assertEqual(loads(dumps(p)),p)
    def test_summary(self):
        p=Project("New",self.deck,(Program("Browse",6,active=True),))
        self.assertIn("Active: 36/100",summary(p))
