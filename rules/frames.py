"""Frame/agent base construction and payload loading, Matrix pp. 88–91.
Core options and IC construct options are not included in base quotes.
"""
from dataclasses import dataclass
from math import ceil
from rules.program_design import Design
from rules.ic import ic_size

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

def frame(kind,core,skill,persona,pilot,extra_dice,payload,utilities=()):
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
    size=core**2*{"Dumb":3,"Smart":6,"Agent":10}[kind]
    avg=ceil(used/len(utilities)) if utilities else None
    return FrameResult(size,size+sum(u.actual_mp for u in utilities),
        personapoints-sum(persona),points-spent,
        None if kind=="Dumb" else core,None if kind=="Dumb" else 1+extra_dice,
        core if kind=="Agent" else 0,used,avg,2*avg**2 if avg else 0)

@dataclass(frozen=True)
class ConstructResult:
    core_mp:int
    total_mp:int
    payload_remaining:int
    hacking_pool:int

def construct(core,skill,security_value,security_color,programs=()):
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
    size=core**2*3
    return ConstructResult(size,size+sum(ic_size(n,r) for n,r in programs),core*2-used,
        ("Blue","Green","Orange","Red").index(security_color))
