"""Utility sizing and programming, Matrix pp. 76–79, 82–85, 165.
The planning table includes +1 per option; the p. 79 worked example
omits it. Follow the table. Round fractional Mp upward as a conservative
implementation convention; retain exact values for auditing.
"""
from dataclasses import dataclass
from fractions import Fraction
from math import ceil
from rules.options import allowed_options, option
from rules.utilities import UTILITIES
from rules.program_market import offer
from rules.programming import program_size,maximum_rating

@dataclass(frozen=True)
class Design:
    rating:int
    multiplier:int
    options:tuple
    effective_rating:int
    exact_actual:Fraction
    exact_design:Fraction
    actual_mp:int
    design_mp:int
    upload_mp:int
    price:int

def design_utility(name,rating,options=()):
    multiplier=UTILITIES[name]
    base=program_size(rating,multiplier)
    options=tuple(options)
    names=[n for n,_ in options]
    if len(names)!=len(set(names)):
        raise ValueError("Duplicate option")
    if not set(names).issubset(allowed_options(name)):
        raise ValueError("Option unavailable for this utility")
    if {"Chaser","Penetration"}.issubset(names):
        raise ValueError("Chaser and Penetration are incompatible")
    deltas=[]
    rated={"Area","Bug-ridden","Crashguard","DINAB","Noise","Sneak","Stealth"}
    for n,r in options:
        if n in rated:
            if type(r) is not int or not 1<=r<=rating:
                raise ValueError("Option rating must be within base program rating")
        elif r is not None:
            raise ValueError("Unrated option supplied with a rating")
        deltas.append(option(n,r))
    effective=max(1,rating+sum(o.design_rating_delta for o in deltas))
    design=Fraction(effective**2*multiplier)
    # Squeeze adds one to design rating only (p. 85).
    actual_rating=max(1,rating+sum(o.design_rating_delta for o,(n,_) in zip(deltas,options) if n!='Squeeze'))
    actual=Fraction(actual_rating**2*multiplier)
    for o in deltas:
        actual*=o.actual_size_factor
        design*=o.design_size_factor
    actual_mp,design_mp=max(1,ceil(actual)),max(1,ceil(design))
    upload=max(1,ceil(actual/2)) if "Squeeze" in names else actual_mp
    price_factor=offer(rating,multiplier).price//base
    return Design(rating,multiplier,options,effective,actual,design,actual_mp,design_mp,upload,design_mp*price_factor)

@dataclass(frozen=True)
class Plan:
    target:int
    hours:int
    memory_mp:int

def plan(d):
    rating_modifier=-1 if 5<=d.rating<=9 else 1 if d.rating>=10 else 0
    return Plan(max(2,4+rating_modifier+len(d.options)),
        (d.rating+len(d.options))*d.multiplier,d.design_mp//10)

@dataclass(frozen=True)
class ProgrammingTask:
    target:int
    skill_dice:int
    complementary_dice:int
    base_days:int
    minimum_memory:int

def programming_task(d,skill,active,storage,plan_successes=None,suite=0,host_color=None,host_security=0):
    if any(type(n) is not int or n<0 for n in (skill,active,storage,suite,host_security)):
        raise ValueError("Invalid skill, memory or tools")
    if d.rating>maximum_rating(skill):
        raise ValueError("Base rating exceeds programming skill")
    if host_color is None and min(active,storage)<d.design_mp:
        raise ValueError("Insufficient computer memory")
    if plan_successes is not None and (type(plan_successes) is not int or plan_successes<1):
        raise ValueError("A completed plan requires successes")
    tn=d.rating+(2 if plan_successes is None else -plan_successes)
    if host_color is not None or min(active,storage)>=2*d.design_mp:
        tn-=2
    if host_color is not None:
        if host_color not in ("Blue","Green","Orange","Red") or not 1<=host_security<=2*skill:
            raise ValueError("Invalid or inaccessible host")
        if suite:
            raise ValueError("Select local suite or host, not both")
        tn-=("Blue","Green","Orange","Red").index(host_color)+1
    elif host_security:
        raise ValueError("Host security requires a host color")
    return ProgrammingTask(max(2,tn),skill,host_security if host_color else min(skill,suite),d.design_mp,d.design_mp)

def completion_days(task,successes):
    if type(successes) is not int or successes<1:
        raise ValueError("A successful task requires at least one success")
    return Fraction(task.base_days,successes)
