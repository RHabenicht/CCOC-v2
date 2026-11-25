"""Integrated component acquisition and work estimates, Matrix pp. 54–62, 76–79, 168.
Times are base labor, not promised completion. Skill rolls and failures are
resolved separately. Separate hardware prices are supplied by the caller.
"""
from dataclasses import dataclass,replace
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
    skill_dice:int|None=None
    complementary_dice:int=0

@dataclass(frozen=True)
class ComponentPlan:
    name:str
    stages:tuple[Stage,...]
    cost:Decimal
    base_hours:Fraction
    software_mp:int
    chip_mp:int
    warnings:tuple[str,...]=()

def plan_component(task,mpcp,mode="self",encoder_rating=0,computer_memory=0,
                   design_successes=None,cook_reduction=0,install_reduction=0,
                   plan_successes=None,hardwired=False,external_cost=0,computer_br_skill=None,
                   character=None):
    if character is not None:
        character.validate()
        encoder_rating=character.encoder
        computer_memory=min(character.computer_active,character.computer_storage)
        computer_br_skill=character.skill("Computer B/R").dice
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
    def target(n):return n if character is not None else max(2,n)
    design_required=task.design_target is not None or task.design_modifier is not None
    if design_required:
        tn=task.design_target if task.design_target is not None else mpcp//2+task.design_modifier
        stages.append(Stage("Component design","Cyberterminal Design",target(tn),Fraction(mpcp*2)))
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
            host=character.host_color if character else ""
            if not host and computer_memory<size:
                raise ValueError("Computer lacks required programming memory")
            tn=r+(2 if plan_successes is None else -plan_successes)+penalty
            if host or computer_memory>=size*2: tn-=2
            if host:
                if character.host_security>2*character.skill('Computer (Programming)').dice:
                    raise ValueError('Host security exceeds programming access limit')
                tn-=("Blue","Green","Orange","Red").index(host)+1
            if plan_successes is not None:
                stages.append(Stage("Program plan","Cyberterminal Code Design",3 if 5<=r<=9 else 5 if r>=10 else 4,Fraction(r*m)))
            stages.append(Stage("Programming","Computer (Programming)",target(tn),Fraction(size*8)))
        if acq.cook_required and task.cook:
            if (max(character.computer_active,character.computer_storage) if character else computer_memory)<size:
                raise ValueError("Computer lacks required encoding memory")
            # Matrix pp. 54–55: blank OMC capacity must hold the entire program.
            chip_mp=size
            stages.append(Stage("Chip encoding","Computer B/R",target(4+penalty-cook_reduction),
                Fraction(mpcp*8),Decimal(chip_mp*5),min(encoder_rating,computer_br_skill) if computer_br_skill is not None else encoder_rating))
        elif cook_reduction:
            raise ValueError("Cook reduction supplied without a cook stage")
    elif mode!="self" or cook_reduction:
        raise ValueError("No software or chip acquisition for this component")
    hours=Fraction(task.installation_time)*(8 if task.time_unit=="days" else 1)
    # Multi-skill installation is one stage; do not count its duration twice.
    for i,(skill,tn) in enumerate(task.installation_tests):
        stages.append(Stage("Installation",skill,target(tn+penalty-install_reduction),
            hours if i==0 else Fraction(0),Decimal(task.parts_cost) if i==0 else Decimal(0)))
    warnings=[]
    if character is not None:
        from rules.character import tool_bonus
        from rules.programming import maximum_rating
        adjusted=[]
        for stage in stages:
            sk=character.skill(stage.skill)
            if sk.dice==0:
                warnings.append(f"{stage.name}: no dice assigned to {stage.skill}.")
            modifier=sk.modifier()
            comp=0
            if stage.name=="Programming":
                persona=task.name in ("Bod","Evasion","Masking","Sensor")
                if task.software_rating>maximum_rating(sk.dice,persona):
                    warnings.append("Software rating exceeds character's programming skill limit.")
                comp=character.host_security if character.host_color else min(sk.dice,character.suite)
                if character.host_color:
                    warnings.append("Mainframe access charges are separate: "+str(character.host_security*100)+" nuyen per day.")
            if stage.name=="Installation":
                for requirement in task.tools:
                    category,level=requirement.split(" ",1)
                    # Biotech tools apply to the cybernetics test; shared
                    # microtronics tools apply to both hardware tests.
                    if category.lower()=="biotech" and stage.skill!="Computer (Cybernetics)":continue
                    if category.lower()=="microtronics" and stage.skill=="Computer (Cybernetics)" and any(t.startswith("Biotech ") for t in task.tools):continue
                    available=getattr(character,category.lower())
                    try:modifier+=tool_bonus(level.title(),available)
                    except ValueError:warnings.append(f"{stage.name}: requires {requirement}; profile has {available}.")
            adjusted.append(replace(stage,target=max(2,stage.target+modifier),skill_dice=sk.dice,complementary_dice=comp))
        stages=adjusted
    return ComponentPlan(task.name,tuple(stages),software_cost+sum((s.cost for s in stages),Decimal(0)),
        sum((s.hours for s in stages),Fraction(0)),size,chip_mp,tuple(dict.fromkeys(warnings)))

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
