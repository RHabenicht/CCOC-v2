"""Matrix pp. 78–80, 87, 94: suites, applications, command sets and team work.
Command sets are modeled only as fictional game statistics, not executable scripts.
"""
from dataclasses import dataclass
from fractions import Fraction
from math import ceil
from rules.program_market import offer
from rules.program_design import Design,programming_task
from rules.dice import random_die

def design_software(rating,multiplier,options=()):
    base=offer(rating,multiplier)
    opts=tuple(options)
    if any(n!="Self-coder" or type(r) is not int or not 1<=r<=rating for n,r in opts) or len(opts)>1:
        raise ValueError("Invalid self-coder rating")
    if opts and multiplier!=15:
        raise ValueError("Self-coder requires a programming suite")
    effective=rating+sum(r for n,r in opts)
    size=effective**2*multiplier
    return Design(rating,multiplier,opts,effective,Fraction(size),Fraction(size),size,size,size,size*(base.price//base.size))

def suite(rating,self_coder=0):
    if type(self_coder) is not int or self_coder<0:
        raise ValueError("Invalid self-coder rating")
    return design_software(rating,15,(("Self-coder",self_coder),) if self_coder else ())

def application(rating,multiplier):
    if type(multiplier) is not int or not 1<=multiplier<=10:
        raise ValueError("Choose an application multiplier from 1 to 10")
    return design_software(rating,multiplier)

@dataclass(frozen=True)
class CommandSet:
    operations:int
    complex_actions:int
    design_mp:int
    base_programming_days:int

def command_set(operations,skill,die=None):
    if any(type(x) is not int or x<1 for x in (operations,skill)) or operations>skill:
        raise ValueError("Operation count exceeds programming skill")
    if operations<=skill//2:
        return CommandSet(operations,operations,0,0)
    n=(die or random_die)()
    if type(n) is not int or not 1<=n<=6:
        raise ValueError("Invalid die")
    return CommandSet(operations,0,n*5,n*5)

@dataclass(frozen=True)
class TeamMember:
    skill:int
    active:int
    storage:int
    suite:int=0
    task_pool:int=0

@dataclass(frozen=True)
class TeamTask:
    dice:int
    target:int
    complementary_dice:int
    base_days:int
    members:int
    def days_per_member(self,successes):
        if type(successes) is not int or successes<1:
            raise ValueError("Programming test must succeed")
        return ceil(Fraction(self.base_days,successes*(self.members+1)))

def team_task(design,members,plan_successes=None):
    members=tuple(members)
    if not members or any(not isinstance(m,TeamMember) for m in members):
        raise ValueError("Team members required")
    for m in members:
        if any(type(n) is not int or n<0 for n in (m.skill,m.active,m.storage,m.suite,m.task_pool)) or m.skill<1:
            raise ValueError("Invalid member statistics")
    highest=max(m.skill for m in members)
    if len(members)>highest//2 or design.rating>highest:
        raise ValueError("Team size or base rating exceeds skill limit")
    if any(min(m.active,m.storage)<design.design_mp for m in members):
        raise ValueError("Every member must have sufficient computer memory")
    task=programming_task(design,highest,min(m.active for m in members),min(m.storage for m in members),plan_successes)
    dice=sum(m.skill+m.task_pool for m in members)//len(members)
    suite=min(min(m.skill,m.suite) for m in members)
    return TeamTask(dice,task.target,suite,design.design_mp,len(members))
