"""Frame/agent base construction and payload loading, Matrix pp. 88–91.
Core option size changes apply to the core; payload programs retain their own size.
"""
from dataclasses import dataclass
from math import ceil
from rules.program_design import Design
from rules.ic import ic_size,MULTIPLIERS
from rules.ic_design import ic_option_sizes
from rules.program_market import offer

@dataclass(frozen=True)
class FrameResult:
    core_mp:int
    total_mp:int
    persona_remaining:int
    frame_remaining:int
    reaction:int | None
    initiative_dice:int | None
    hacking_pool:int
    payload_used:int
    load_target:int | None
    load_days:int
    design_mp:int=0
    upload_mp:int=0
    core_price:int=0
    availability:int=0
    availability_days:int=0
    payload_price:int=0

def frame(kind,core,skill,persona,pilot,extra_dice,payload,utilities=(),core_options=()):
    if kind not in ("Dumb","Smart","Agent"):
        raise ValueError("Unknown frame type")
    if any(type(x) is not int or x<0 for x in (core,skill,pilot,extra_dice,payload,*persona)) or len(persona)!=4 or core<1:
        raise ValueError("Invalid rating")
    max_core={"Dumb":skill*2,"Smart":skill*3//2,"Agent":skill}[kind]
    if core>max_core:
        raise ValueError("Core exceeds programming skill limit")
    personapoints=core*(2 if kind=="Agent" else 1)
    if max(persona)>core or sum(persona)>personapoints:
        raise ValueError("Persona point limit exceeded")
    if kind=="Dumb":
        if pilot or extra_dice:
            raise ValueError("Dumb frames have no independent pilot or initiative")
    elif not 1<=pilot<=min(core,skill) or extra_dice>(4 if kind=="Agent" else 3):
        raise ValueError("Invalid Pilot or initiative")
    points=core*{"Dumb":2,"Smart":4,"Agent":6}[kind]
    spent=2*pilot+3*extra_dice+payload
    if spent>points:
        raise ValueError("Frame point limit exceeded")
    utilities=tuple(utilities)
    if any(not isinstance(u,Design) or not 1<=u.rating<=core for u in utilities):
        raise ValueError("Invalid payload program")
    used=sum(u.rating for u in utilities)
    if used>payload:
        raise ValueError("Payload exceeded")
    mult={"Dumb":3,"Smart":6,"Agent":10}[kind]
    opts=tuple(core_options)
    names=[n for n,r in opts]
    if len(names)!=len(set(names)):
        raise ValueError("Duplicate core option")
    if kind=="Agent":
        if set(names)&{"Cascading IC","Party Cluster","Trap"}:
            raise ValueError("Option not permitted on agent core")
        size,design=ic_option_sizes("Agent",core,mult,opts)
    else:
        if not set(names).issubset({"Optimization","Squeeze"}) or any(r is not None for n,r in opts):
            raise ValueError("Frame cores permit only Optimization and Squeeze")
        size=ceil(core**2*mult/2) if "Optimization" in names else core**2*mult
        design=(core+int("Squeeze" in names))**2*mult*(2 if "Optimization" in names else 1)
    base=offer(core,mult)
    payload_size=sum(u.actual_mp for u in utilities)
    total=size+payload_size
    upload=ceil(size/2)+payload_size if "Squeeze" in names else total
    double=2 if kind=="Agent" else 1
    avg=ceil(used/len(utilities)) if utilities else None
    return FrameResult(size,size+sum(u.actual_mp for u in utilities),
        personapoints-sum(persona),points-spent,
        None if kind=="Dumb" else core,None if kind=="Dumb" else 1+extra_dice,
        core if kind=="Agent" else 0,used,avg,2*avg**2 if avg else 0,
        design,upload,design*(base.price//base.size),base.availability*double,base.days*double,
        sum(u.price for u in utilities))

@dataclass(frozen=True)
class ConstructResult:
    core_mp:int
    total_mp:int
    payload_remaining:int
    hacking_pool:int
    design_mp:int=0
    core_price:int=0
    availability:int=0
    availability_days:int=0
    payload_price:int=0

def construct(core,skill,security_value,security_color,programs=(),core_options=()):
    if any(type(n) is not int or n<1 for n in (core,skill,security_value)) or core>min(skill,security_value):
        raise ValueError("Invalid construct rating")
    if security_color not in ("Blue","Green","Orange","Red"):
        raise ValueError("Invalid security color")
    programs=tuple(programs)
    if any(type(r) is not int or not 1<=r<=core for _,r in programs):
        raise ValueError("Invalid IC rating")
    used=sum(r for _,r in programs)
    if used>core*2:
        raise ValueError("IC payload exceeded")
    size,design=ic_option_sizes('IC construct',core,3,core_options)
    base=offer(core,3)
    return ConstructResult(size,size+sum(ic_size(n,r) for n,r in programs),core*2-used,
        ("Blue","Green","Orange","Red").index(security_color),design,
        design*(base.price//base.size),2*base.availability,2*base.days,
        sum(offer(r, MULTIPLIERS[n]).price for n,r in programs))
