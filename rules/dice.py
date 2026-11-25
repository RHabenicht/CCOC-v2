"""SR3 success tests, Rule of Six and complementary skills.
Random results use the operating system's random source; deterministic
injected dice are supported only for unit tests or explicit replay.
"""
from dataclasses import dataclass
from secrets import randbelow
from fractions import Fraction
from math import ceil

def random_die(): return randbelow(6)+1

@dataclass(frozen=True)
class Roll:
    target:int
    chains:tuple
    complementary_chains:tuple
    primary_successes:int
    complementary_successes:int
    successes:int
    all_ones:bool

def _chains(count,target,die):
    result=[]
    for _ in range(count):
        chain=[]
        while True:
            n=die()
            if type(n) is not int or not 1<=n<=6: raise ValueError("Invalid d6")
            chain.append(n)
            if n!=6 or sum(chain)>=target: break
        result.append(tuple(chain))
    return tuple(result)

def success_test(dice,target,modifier=0,complementary=0,complementary_target=None,die=None):
    if any(type(x) is not int for x in (dice,target,modifier,complementary)) or not 1<=dice<=1000 or not 0<=complementary<=1000:
        raise ValueError("Invalid dice pool or target")
    target=max(2,target+modifier)
    if target>1000: raise ValueError("Target outside supported range")
    ct=target if complementary_target is None else complementary_target
    if type(ct) is not int or not 2<=ct<=1000: raise ValueError("Invalid complementary target")
    die=die or random_die
    main=_chains(dice,target,die); comp=_chains(complementary,ct,die)
    primary=sum(sum(x)>=target for x in main)
    extra=sum(sum(x)>=ct for x in comp)
    return Roll(target,main,comp,primary,extra,primary+extra//2 if primary else 0,all(x==(1,) for x in main))

def task_time(base,successes,die=None):
    base=Fraction(base)
    if base<=0 or type(successes) is not int or successes<0:
        raise ValueError("Invalid time or successes")
    if successes: return base/successes
    die=die or random_die
    rolls=(die(),die())
    if any(type(x) is not int or not 1<=x<=6 for x in rolls): raise ValueError("Invalid d6")
    return Fraction(ceil(base/sum(rolls)))
