"""Fictional SR3 worm program sizing and costs, Matrix pp. 92–94.
No network or executable worm behavior is implemented.
"""
from dataclasses import dataclass
from math import ceil
from rules.utilities import WORMS
from rules.program_market import offer

@dataclass(frozen=True)
class WormDesign:
    name:str
    rating:int
    actual_mp:int
    design_mp:int
    price:int
    availability:int
    days:int

def design_worm(name,rating,options=()):
    mult=WORMS[name]
    base=offer(rating,mult)
    opts=tuple(options)
    names=[n for n,r in opts]
    if len(set(names))!=len(names) or not set(names).issubset({"Optimization","Selective"}):
        raise ValueError("Only Optimization and Selective are permitted on worms")
    if any(r is not None for n,r in opts):
        raise ValueError("Worm options have no separate rating")
    size=(rating+int("Selective" in names))**2*mult
    actual=ceil(size/2) if "Optimization" in names else size
    design=size*2 if "Optimization" in names else size
    return WormDesign(name,rating,actual,design,design*(base.price//base.size),base.availability,base.days)
