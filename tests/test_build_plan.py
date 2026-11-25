import unittest
from rules.build_plan import plan_component
from rules.construction import mpcp,iccm,matrix_interface

class BuildPlanTests(unittest.TestCase):
    def test_precooked(self):
        p=plan_component(mpcp(8),8,"precooked")
        self.assertEqual(p.software_mp,512)
        self.assertFalse(any(s.name=="Chip encoding" for s in p.stages))
        self.assertEqual(p.base_hours,24)
    def test_self(self):
        p=plan_component(mpcp(8),8,"self",4,1024)
        self.assertEqual(p.chip_mp,512)
        self.assertEqual(p.cost,4800)
        self.assertEqual(p.base_hours,4184)
    def test_dual_installation(self):
        p=plan_component(iccm(8),8,"precooked")
        self.assertEqual(p.base_hours,144)
    def test_reduction_budget(self):
        with self.assertRaises(ValueError):
            plan_component(mpcp(8),8,"precooked",design_successes=2,install_reduction=2)
    def test_no_software(self):
        self.assertEqual(plan_component(matrix_interface(53),8).cost,88)

    def test_encoder_cap(self):
        p=plan_component(mpcp(8),8,"self",8,1024,computer_br_skill=3)
        self.assertEqual(next(s for s in p.stages if s.name=="Chip encoding").bonus_dice,3)
