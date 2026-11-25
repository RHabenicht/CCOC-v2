import unittest
from dataclasses import replace
from rules.stock import STOCK,TERMINALS,stock_config
from rules.project import Project,dumps,loads
from rules.documents import deck_sheet
from rules.deck_build import estimate
from rules.persona import Persona

class StockProjectTests(unittest.TestCase):
    def test_all_models(self):
        for model in STOCK+TERMINALS:
            with self.subTest(model=model.name):
                deck=stock_config(model.name)
                self.assertEqual(deck.calculate().total,model.price)
                p=Project(model.name,deck)
                self.assertEqual(loads(dumps(p)),p)
                self.assertIn("Stock purchase",deck_sheet(model.name,deck))
    def test_legal_published_exception(self):
        d=stock_config("CMT Portal")
        self.assertEqual((d.persona.mpcp,d.persona.bod,d.persona.sensor),(1,2,3))
        self.assertEqual(d.calculate().total,1300)
        with self.assertRaises(ValueError):
            replace(d,stock_model="").calculate()
    def test_no_hidden_hardware_changes(self):
        d=stock_config("Renraku Kraftwerk-8")
        with self.assertRaises(ValueError): replace(d,active=999).calculate()
        with self.assertRaises(ValueError): replace(d,iccm=True).calculate()
    def test_persona(self):
        p=Persona(8,8,5,6,5)
        d=stock_config("Renraku Kraftwerk-8",p)
        self.assertEqual(d.persona,p)
        self.assertEqual(d.calculate().total,400000)
        with self.assertRaises(ValueError):
            stock_config("Renraku Kraftwerk-8",Persona(8,8,8,8,8))
    def test_build_separate(self):
        d=stock_config("Fairlight Excalibur")
        with self.assertRaises(ValueError): estimate(d,1000,1000)
