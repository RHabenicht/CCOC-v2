"""IC program options and purchase quotes, Matrix pp. 85–87, 94, 165."""
from dataclasses import dataclass
from fractions import Fraction
from math import ceil
from rules.ic import MULTIPLIERS
from rules.program_market import offer

REACTIVE={"Data Bomb","Pavlov","Probe","Scramble","Tar Baby","Tar Pit"}
FIXED={"Armor":2,"Cascading IC":3,"Expert Defense":1,"Expert Offense":1,
       "Party Cluster":3,"Shield":2,"Shift":2}
@dataclass(frozen=True)
class ICDesign:
    name:str
    rating:int
    actual_mp:int
    design_mp:int
    price:int
    availability:int
    days:int

def ic_option_sizes(name,rating,multiplier,options=()):
    offer(rating,multiplier)
    options=tuple(options)
    names=[n for n,_ in options]
    if len(set(names))!=len(names):
        raise ValueError("Duplicate IC option")
    if {"Shield","Shift"}.issubset(names) or {"Expert Defense","Expert Offense"}.issubset(names):
        raise ValueError("Incompatible IC options")
    if name in REACTIVE and "Cascading IC" in names:
        raise ValueError("Cascading requires proactive IC")
    delta=0
    actual_factor=design_factor=Fraction(1)
    for n,r in options:
        if n in ("Expert Defense","Expert Offense"):
            if type(r) is not int or not 1<=r<=3:
                raise ValueError("Expert option rating must be 1–3")
            delta+=1
        elif n=="Trap":
            if type(r) is not int or r<1:
                raise ValueError("Trap requires a linked-program count")
            delta+=r
        elif n in FIXED:
            if r is not None: raise ValueError("Unexpected option rating")
            delta+=FIXED[n]
        elif n in ("Optimization","Sensitive"):
            if r is not None: raise ValueError("Unexpected option rating")
            actual_factor*=Fraction(1,2)
            design_factor*=2 if n=="Optimization" else Fraction(1,2)
        else:
            raise ValueError("Unknown IC option")
    size=max(1,rating+delta)**2*multiplier
    actual=max(1,ceil(size*actual_factor))
    design=max(1,ceil(size*design_factor))
    return actual,design

def design_ic(name,rating,options=()):
    multiplier=MULTIPLIERS[name]
    base=offer(rating,multiplier)
    actual,design=ic_option_sizes(name,rating,multiplier,options)
    return ICDesign(name,rating,actual,design,design*(base.price//base.size),2*base.availability,2*base.days)
