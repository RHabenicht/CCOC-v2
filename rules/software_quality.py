"""Optional software quality rules, Matrix pp. 81–82, 94.
Glitch outcomes are reported as game effects only. No executable program
analysis or real-world intrusion behavior is performed.
"""
from dataclasses import dataclass
from fractions import Fraction
from rules.dice import random_die

def _die(die):
    n=die()
    if type(n) is not int or not 1<=n<=6:
        raise ValueError("Invalid d6 result")
    return n

def _open(die):
    chain=[]
    while True:
        n=_die(die);chain.append(n)
        if n!=6:return tuple(chain)

@dataclass(frozen=True)
class Quality:
    occurrence:int
    rolls:tuple
    modifier:int

def occurrence_test(skill,modifier=0,debug_successes=0,die=None):
    if any(type(n) is not int for n in (skill,modifier,debug_successes)) or skill<1 or skill>100 or debug_successes<0:
        raise ValueError("Invalid quality test statistics")
    die=die or random_die
    rolls=tuple(_open(die) for _ in range(skill))
    bonus=modifier+3*debug_successes
    return Quality(max(1,max(map(sum,rolls))+bonus),rolls,bonus)

def bug_ridden(rating):
    if type(rating) is not int or rating<1 or rating>11:
        raise ValueError("Bug-ridden rating must produce a positive occurrence factor")
    return 12-rating

@dataclass(frozen=True)
class DebugTask:
    target:int
    base_hours:int

def debug_task(rating,actual_mp,original_author=True,source_available=True):
    if any(type(n) is not int or n<1 for n in (rating,actual_mp)):
        raise ValueError("Invalid program rating or size")
    if not source_available:
        raise ValueError("Source code is required")
    return DebugTask(max(2,rating+(0 if original_author else 2)),actual_mp)

def debug_result(task,occurrence,successes,quality_successes):
    if any(type(n) is not int for n in (occurrence,successes,quality_successes)) or occurrence<1 or successes<1 or not 0<=quality_successes<=successes:
        raise ValueError("Invalid allocation of debugging successes")
    return occurrence+quality_successes,Fraction(task.base_hours,max(1,successes-quality_successes))

def verification_task(actual_mp,repeat=False):
    if type(actual_mp) is not int or actual_mp<1:
        raise ValueError("Invalid program size")
    return 6 if repeat else 4,5*actual_mp

def glitch(die=None):
    die=die or random_die
    rolls=(_open(die),_open(die))
    total=sum(map(sum,rolls))
    effect=("Minor glitch" if total<=2 else "Major glitch" if total<=4 else
            "General protection fault" if total<=6 else "Run-time error" if total<=8 else
            "Resource allocation error" if total<=10 else "System crash")
    return total,effect,rolls
