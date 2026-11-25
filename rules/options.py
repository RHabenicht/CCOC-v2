"""Program option eligibility and design rating changes, Matrix pp. 164–165.
Percentage size adjustments are deliberately returned separately for review;
this module does not silently assume an ordering of combined adjustments.
"""
from dataclasses import dataclass
from fractions import Fraction
from rules.utilities import OPERATIONAL,SPECIAL

GROUPS={
"A":"Adaptive Bug-ridden Crashguard DINAB Noise One-shot Optimization Sensitive Sneak Squeeze",
"B":"Adaptive Bug-ridden Crashguard Optimization Squeeze",
"C":"Adaptive Area Bug-ridden Chaser Crashguard DINAB Limit One-shot Optimization Penetration Selective Stealth Targeting",
"D":"Adaptive Bug-ridden Crashguard One-shot Optimization Selective Targeting",
"E":"Adaptive Area Bug-ridden Crashguard DINAB One-shot Optimization Selective Targeting",
"F":"Adaptive Bug-ridden Crashguard DINAB One-shot Optimization Selective Targeting",
"G":"Adaptive Bug-ridden Crashguard DINAB One-shot Optimization Stealth Targeting",
"H":"Adaptive Bug-ridden Crashguard Optimization",
"J":"Adaptive Bug-ridden Crashguard One-shot Optimization",
"K":"Adaptive Bug-ridden Crashguard DINAB Optimization",
"L":"Adaptive Bug-ridden Crashguard DINAB One-shot Optimization",
}
UTILITY_GROUPS={**dict.fromkeys(OPERATIONAL,"A"),**dict.fromkeys(SPECIAL,"B"),
                **dict.fromkeys(("Attack-L","Attack-M","Attack-S","Attack-D","Steamroller"),"C"),
                **dict.fromkeys(("Black Hammer","Killjoy"),"D"),
                **dict.fromkeys(("Erosion","Slow"),"E"),"Hog":"F",
                "Armor":"H","Shield":"H","Cloak":"J","Lock-On":"J","Medic":"K","Restore":"L"}

def allowed_options(utility):
    return tuple(GROUPS[UTILITY_GROUPS[utility]].split())

@dataclass(frozen=True)
class Option:
    design_rating_delta: int=0
    actual_size_factor: Fraction=Fraction(1)
    design_size_factor: Fraction=Fraction(1)

def option(name,rating=None):
    fixed={"Adaptive":2,"Bug-ridden":0,"Chaser":1,"Limit":-1,
           "Penetration":1,"Selective":1,"Squeeze":1,"Targeting":2}
    if name in fixed:
        return Option(fixed[name])
    if name=="One-shot":
        return Option(0,Fraction(1,4),Fraction(3,2))
    if name=="Optimization":
        return Option(0,Fraction(1,2),Fraction(2))
    if name=="Sensitive":
        return Option(0,Fraction(1,2),Fraction(1,2))
    if type(rating) is not int or rating<1:
        raise ValueError("Positive option rating required")
    rated={"Area":rating,"Crashguard":rating,"DINAB":(rating+1)//2,
           "Noise":-rating,"Sneak":2*rating,"Stealth":rating}
    if name not in rated:
        raise ValueError("Unknown option")
    return Option(rated[name])
