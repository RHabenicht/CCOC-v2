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

def asist(rating,hot=True):
    r=positive(rating)
    return Task("Hot ASIST" if hot else "Cold ASIST",2,r,4 if hot else 2,True,r,"days",
        (("Computer B/R",r),),1250+25*(r*r if hot else r),("Microtronics kit",))

def hardening(mpcp_rating,rating):
    m,r=positive(mpcp_rating),positive(rating)
    return Task("Hardening",3,r,8,True,m*r,"days",
        (("Computer B/R",m),),35*r*r,("Microtronics shop",))

def iccm(mpcp_rating):
    m=positive(mpcp_rating)
    return Task("ICCM",1,m,4,True,m*2,"days",
        (("Computer B/R",4),("Computer (Cybernetics)",m)),35*m+1000,("Microtronics shop",))

def icon(mpcp_rating,rating):
    m,r=positive(mpcp_rating),positive(rating)
    if r>m:
        raise ValueError("Icon exceeds MPCP")
    return Task("Icon",None,r,2,True,1,"hours",
        (("Computer B/R",r),),35*r*r,("Microtronics kit",))

def io_module(mpcp_rating,speed):
    m,s=positive(mpcp_rating),positive(speed)
    if s%10 or s>100*m:
        raise ValueError("Invalid I/O speed")
    time=(s+99)//100
    return Task("I/O",None,None,None,False,time,"days",
        (("Computer B/R",time),),35*(s//10),("Microtronics kit",))

def port(wireless_rating=None):
    tn=4 if wireless_rating is None else positive(wireless_rating)
    return Task("FUP",None,None,None,False,1,"hours",
        (("Computer B/R",4),("Electronics B/R",tn)),235,("Microtronics kit",))

def maser(mpcp_rating):
    m=positive(mpcp_rating)
    return Task("Maser interface",0,None,None,False,m+4,"hours",
        (("Computer B/R",m),("Electronics B/R",4)),3000,("Microtronics kit",))

def response_increase(mpcp_rating,rating):
    m,r=positive(mpcp_rating),positive(rating)
    if r>min(3,m//4):
        raise ValueError("Response Increase exceeds maximum")
    return Task("Response Increase",1,m,2*r,True,m+r,"hours",
        (("Computer B/R",2*r),),135*r,("Microtronics shop",))

def memory(mp,omc_cost,active=True):
    size=positive(mp)
    if type(omc_cost) is not int or omc_cost<0:
        raise ValueError("Invalid optical memory chip cost")
    parts=omc_cost+((3*size+1)//2 if active else (size+1)//2)
    return Task("Active memory" if active else "Storage memory",None,None,None,False,
        (size+199)//200,"hours",(("Computer B/R",4),),parts,("Microtronics kit",))

def matrix_interface(cable_cost):
    if type(cable_cost) is not int or cable_cost<0:
        raise ValueError("Invalid cable cost")
    return Task("Matrix interface",None,None,None,False,1,"hours",
        (("Computer B/R",4),),35+cable_cost,("Microtronics kit",))

def wireless(mpcp_rating,kind,device_rating,device_cost,dish_cost=0):
    m,r=positive(mpcp_rating),positive(device_rating)
    if r>m or any(type(n) is not int or n<0 for n in (device_cost,dish_cost)):
        raise ValueError("Invalid interface device")
    if kind in ("cellular","radio","satellite"):
        modifier={"cellular":1,"radio":0,"satellite":2}[kind]
        duration=m+r
        tn=r
        parts=35*r*r+device_cost+(dish_cost if kind=="satellite" else 0)
    elif kind in ("laser","microwave"):
        modifier=int(kind=="microwave")
        duration=m+4
        tn=4
        parts=560+device_cost+(dish_cost if kind=="microwave" else 0)
    else:
        raise ValueError("Unknown wireless interface")
    return Task(kind.title()+" interface",modifier,None,None,False,duration,"hours",
        (("Computer B/R",m),("Electronics B/R",tn)),parts,
        ("Microtronics shop" if kind in ("satellite","microwave") else "Microtronics kit",))

def signal_amplifier(rating,cost):
    r=positive(rating)
    if type(cost) is not int or cost<0:
        raise ValueError("Invalid amplifier cost")
    return Task("Signal amplifier",None,None,None,False,1,"hours",
        (("Computer B/R",4),("Electronics B/R",r)),35+cost,("Microtronics kit",))
