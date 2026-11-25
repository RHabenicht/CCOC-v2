"""Selected component construction tasks, Matrix pp. 56–59.
Parts exclude separately purchased optical chips and software.
"""
from dataclasses import dataclass

@dataclass(frozen=True)
class Task:
    name: str
    design_modifier: int | None
    software_rating: int | None
    software_multiplier: int | None
    cook: bool
    installation_time: int
    time_unit: str
    installation_tests: tuple[tuple[str,int], ...]
    parts_cost: int
    tools: tuple[str,...]
    design_target: int | None = None

def positive(n):
    if type(n) is not int or n < 1:
        raise ValueError("Rating must be a positive integer")
    return n

def mpcp(rating):
    r=positive(rating)
    return Task("MPCP",None,r,8,True,r,"hours",(("Computer B/R",r),),35*r*r,("Microtronics shop",),r)

def persona_chip(kind,rating,sass=False):
    r=positive(rating)
    if kind not in ("Bod","Evasion","Masking","Sensor"):
        raise ValueError("Invalid persona type")
    if sass and kind!="Masking":
        raise ValueError("SASS requires Masking")
    return Task(kind,int(kind in ("Masking","Evasion"))+int(sass),r,
        (3 if kind in ("Bod","Evasion") else 2)+int(sass),True,1,"hours",
        (("Computer B/R",r),),35*r*r,("Microtronics kit",))

def reality_filter(rating):
    r=positive(rating)
    return Task("Reality filter",2,r,10,True,r,"days",
        (("Computer B/R",r),("Computer (Cybernetics)",r)),70*r,
        ("Microtronics shop","Biotech kit"))

def ras_override(rating):
    r=positive(rating)
    return Task("RAS override",None,None,None,False,r,"hours",
        (("Computer B/R",4),),1000+35*r,("Microtronics kit",))

def incompatible_after_mpcp_change(old,new):
    positive(old); positive(new)
    return () if old==new else ("ASIST","ICCM","Reality filter","Response Increase","RAS override")
