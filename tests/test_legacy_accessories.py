import unittest
from decimal import Decimal
from rules.equipment import CATALOG
from rules.inventory import Accessory
from rules.legacy_accessories import export_accessory
from rules.legacy_groups import accessory

class LegacyAccessoryTests(unittest.TestCase):
    def test_catalog_roundtrip(self):
        for name,e in CATALOG.items():
            with self.subTest(name=name):
                r=e.min_rating
                a=Accessory(name,e.cost(r),1,0,False,r)
                b=accessory(export_accessory(a))
                self.assertEqual((b.name,b.unit_cost,b.rating),(a.name,a.unit_cost,a.rating))
    def test_old_price_inference(self):
        a=Accessory("Offline storage (Mp)",Decimal(550),1,0,False)
        self.assertEqual(export_accessory(a).get("Mp"),"100")
    def test_ambiguous_rating(self):
        with self.assertRaises(ValueError):export_accessory(Accessory("Credstick reader",60000))
