"""Software and hardwired component upgrades: Matrix pp. 62, 81."""
from dataclasses import dataclass,replace
from fractions import Fraction
from rules.construction import Task

def software_upgrade_days(old_design_mp,new_design_mp,source_available=True):
    if any(type(n) is not int or n<1 for n in (old_design_mp,new_design_mp)):
        raise ValueError("Invalid program design size")
    if not source_available:
        raise ValueError("Program source code required")
    return max(Fraction(new_design_mp-old_design_mp),Fraction(new_design_mp,4))

@dataclass(frozen=True)
class HardwareUpgrade:
    task:Task
    old_rating:int
    new_rating:int
    usable_design_successes:int
    software_days:Fraction|None

def hardwired_upgrade(task,old_rating,new_rating,previously_upgraded=False,design_successes=0,
                      old_design_mp=None,new_design_mp=None):
    if not isinstance(task,Task):
        raise ValueError("Expected component construction task")
    if task.name=="MPCP":
        raise ValueError("MPCP cannot be upgraded")
    if previously_upgraded:
        raise ValueError("A hardwired component may be upgraded only once")
    if any(type(x) is not int or x<0 for x in (old_rating,new_rating,design_successes)) or new_rating!=old_rating+1 or old_rating<1:
        raise ValueError("Hardwired upgrade must raise the rating by exactly one")
    if task.software_rating is not None and (old_design_mp is None or new_design_mp is None):
        raise ValueError("Both program design sizes are required for the software upgrade")
    days=None if task.software_rating is None else software_upgrade_days(old_design_mp,new_design_mp)
    upgraded=replace(task,installation_time=1,time_unit="hours",
                     installation_tests=tuple((skill,max(2,tn-2)) for skill,tn in task.installation_tests))
    return HardwareUpgrade(upgraded,old_rating,new_rating,design_successes//2,days)
