import unittest
from rules.character import Character,Skill
from rules.build_plan import plan_component
from rules.construction import persona_chip,mpcp,reality_filter
from rules.deck_build import estimate
from rules.custom import CustomDeck
from rules.persona import Persona
from rules.program_design import design_utility,plan

class ProfileIntegrationTests(unittest.TestCase):
    def profile(self,**kwargs):
        return Character("Builder",{"Computer (Programming)":Skill(6),"Computer B/R":Skill(5),
            "Cyberterminal Design":Skill(5,"attribute"),"Cyberterminal Code Design":Skill(4),
            "Computer (Cybernetics)":Skill(4)},**kwargs)
    def test_component(self):
        c=self.profile(encoder=8,computer_active=1000,computer_storage=1000,suite=4,microtronics="Facility")
        p=plan_component(persona_chip("Bod",6),8,character=c)
        self.assertEqual(p.stages[0].target,8)
        stage=next(s for s in p.stages if s.name=="Programming")
        self.assertEqual((stage.target,stage.skill_dice,stage.complementary_dice),(6,6,4))
        cook=next(s for s in p.stages if s.name=="Chip encoding")
        self.assertEqual(cook.bonus_dice,5)
        self.assertEqual(p.stages[-1].target,3)
    def test_host(self):
        c=self.profile(encoder=4,computer_active=1000,computer_storage=1000,host_color="Orange",host_security=10,microtronics="Shop")
        p=plan_component(mpcp(8),8,character=c)
        stage=next(s for s in p.stages if s.name=="Programming")
        self.assertEqual((stage.target,stage.complementary_dice),(5,10))
        self.assertTrue(any("exceeds" in w for w in p.warnings))
    def test_missing_tools(self):
        c=self.profile(computer_active=1000,computer_storage=1000)
        p=plan_component(reality_filter(8),8,"precooked",character=c)
        self.assertTrue(any("Microtronics shop" in w for w in p.warnings))
        self.assertTrue(any("Biotech kit" in w for w in p.warnings))
    def test_deck(self):
        c=self.profile(computer_active=4096,computer_storage=4096,microtronics="Shop")
        d=CustomDeck(Persona(4,3,3,3,3),100,200,200)
        b=estimate(d,100,100,character=c)
        self.assertTrue(all(s.skill_dice is not None for p in b.components for s in p.stages))
    def test_high_rating_plan(self):
        self.assertEqual(plan(design_utility("Browse",10)).target,5)
