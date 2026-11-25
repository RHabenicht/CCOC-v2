"""Integrated component acquisition and work estimates, Matrix pp. 54–62, 76–79, 168.
Times are base labor, not promised completion. Skill rolls and failures are
resolved separately. Separate hardware prices are supplied by the caller.
"""
from dataclasses import dataclass
from decimal import Decimal
from fractions import Fraction
from rules.construction import Task
from rules.assembly import software_acquisition,hardwire
from rules.programming import program_size

@dataclass(frozen=True)
class Stage:
    name:str
    skill:str
    target:int
    hours:Fraction
    cost:Decimal=Decimal(0)
    bonus_dice:int=0

@dataclass(frozen=True)
class ComponentPlan:
    name:str
    stages:tuple[Stage,...]
    cost:Decimal
    base_hours:Fraction
    software_mp:int
    chip_mp:int

def plan_component(task,mpcp,mode="self",encoder_rating=0,computer_memory=0,
                   design_successes=None,cook_reduction=0,install_reduction=0,
                   plan_successes=None,hardwired=False,external_cost=0,computer_br_skill=None):
    if type(mpcp) is not int or mpcp<1 or any(type(n) is not int or n<0 for n in
        (encoder_rating,computer_memory,cook_reduction,install_reduction)):
        raise ValueError("Invalid design or tool rating")
    if computer_br_skill is not None and (type(computer_br_skill) is not int or computer_br_skill<0):
        raise ValueError("Invalid Computer B/R skill")
    if encoder_rating>8:
        raise ValueError("Encoder rating exceeds published catalog")
    if design_successes is not None and (type(design_successes) is not int or design_successes<0):
        raise ValueError("Invalid design successes")
    if cook_reduction+install_reduction>(design_successes or 0)//2:
        raise ValueError("Design reductions exceed earned successes")
    if plan_successes is not None and (type(plan_successes) is not int or plan_successes<1):
        raise ValueError("Invalid programming plan successes")
    if mode not in ("self","object","precooked"):
        raise ValueError("Unknown acquisition mode")
    if hardwired: task=hardwire(task,external_cost)
    stages=[]
    design_required=task.design_target is not None or task.design_modifier is not None
    if design_required:
        tn=task.design_target if task.design_target is not None else mpcp//2+task.design_modifier
        stages.append(Stage("Component design","Cyberterminal Design",max(2,tn),Fraction(mpcp*2)))
    elif cook_reduction or install_reduction or design_successes is not None:
        raise ValueError("No design test for this component")
    penalty=2 if design_required and design_successes==0 else 0
    size=chip_mp=0
    software_cost=Decimal(0)
    if task.software_rating is not None:
        r,m=task.software_rating,task.software_multiplier
        size=program_size(r,m)
        acq=software_acquisition(r,m,mode)
        software_cost=acq.software_cost
        if mode=="self":
            if computer_memory<size:
                raise ValueError("Computer lacks required programming memory")
            tn=r+(2 if plan_successes is None else -plan_successes)+penalty
            if computer_memory>=size*2: tn-=2
            if plan_successes is not None:
                stages.append(Stage("Program plan","Cyberterminal Code Design",3 if 5<=r<=9 else 4,Fraction(r*m)))
            stages.append(Stage("Programming","Computer (Programming)",max(2,tn),Fraction(size*8)))
        if acq.cook_required and task.cook:
            if computer_memory<size:
                raise ValueError("Computer lacks required encoding memory")
            # Matrix pp. 54–55: blank OMC capacity must hold the entire program.
            chip_mp=size
            stages.append(Stage("Chip encoding","Computer B/R",max(2,4+penalty-cook_reduction),
                Fraction(mpcp*8),Decimal(chip_mp*5),min(encoder_rating,computer_br_skill) if computer_br_skill is not None else encoder_rating))
        elif cook_reduction:
            raise ValueError("Cook reduction supplied without a cook stage")
    elif mode!="self" or cook_reduction:
        raise ValueError("No software or chip acquisition for this component")
    hours=Fraction(task.installation_time)*(8 if task.time_unit=="days" else 1)
    # Multi-skill installation is one stage; do not count its duration twice.
    for i,(skill,tn) in enumerate(task.installation_tests):
        stages.append(Stage("Installation",skill,max(2,tn+penalty-install_reduction),
            hours if i==0 else Fraction(0),Decimal(task.parts_cost) if i==0 else Decimal(0)))
    return ComponentPlan(task.name,tuple(stages),software_cost+sum((s.cost for s in stages),Decimal(0)),
        sum((s.hours for s in stages),Fraction(0)),size,chip_mp)

ENCODERS=(
    ("Sony Encoder I",0,500,"4/24 hrs","1"),
    ("Cross Cooker 1000",1,2000,"4/72 hrs","1.5"),
    ("Novatech Burner",2,2700,"6/24 hrs","1"),
    ("Transys T-1000",3,3400,"8/24 hrs","1.5"),
    ("Sony Encoder II",4,6000,"8/72 hrs","1.5"),
    ("Novatech Novahot",5,7500,"10/72 hrs","2"),
    ("Hitachi RM-AX",6,9500,"10/7 days","2"),
    ("Cross Angelic",7,12000,"10/7 days","3"),
    ("Transys Quantum I",8,15000,"8/1 month","3"),
)
