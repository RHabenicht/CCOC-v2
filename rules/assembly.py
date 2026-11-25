"""Matrix pp. 62–65: partial construction, hardwiring, salvage and C2 components."""
from dataclasses import dataclass, replace
from decimal import Decimal, ROUND_DOWN
from fractions import Fraction
from rules.construction import Task
from rules.program_market import offer

@dataclass(frozen=True)
class Acquisition:
    software_cost: Decimal
    cook_required: bool

def software_acquisition(rating,multiplier,mode="self"):
    price=Decimal(offer(rating,multiplier).price)
    if mode=="self":
        return Acquisition(Decimal(0),True)
    if mode=="object":
        return Acquisition(price*Decimal("0.75"),True)
    if mode=="precooked":
        return Acquisition(price*Decimal("0.75")*Decimal("1.1"),False)
    raise ValueError("Unknown acquisition mode")

def hardwire(task,external_cost=0):
    if task.name=="MPCP":
        raise ValueError("MPCP cannot be hardwired to itself")
    if type(external_cost) is not int or not 0<=external_cost<=task.parts_cost:
        raise ValueError("Invalid separate hardware cost")
    return replace(task,installation_time=task.installation_time*2,
        parts_cost=external_cost+(task.parts_cost-external_cost)//2)

def casing_price(base,hardwired_count):
    if any(type(n) is not int or n<0 for n in (base,hardwired_count)):
        raise ValueError("Invalid casing cost or component count")
    return Decimal(base)*(1+Decimal(hardwired_count)/10)

def salvage(task,hardwired=False):
    reduction=2 if hardwired else 4
    return replace(task,design_modifier=None,design_target=None,
        software_rating=None,software_multiplier=None,cook=False,
        installation_time=Fraction(task.installation_time,2),
        installation_tests=tuple((s,max(2,tn-reduction)) for s,tn in task.installation_tests),
        parts_cost=0)

def recovered_parts(cost):
    if type(cost) is not int or cost<0:
        raise ValueError("Invalid cost")
    return Decimal(cost)/2

@dataclass(frozen=True)
class CranialComponent:
    name:str
    essence:Decimal
    cost:Decimal
    availability:str
    street_index:Decimal
    legality:str="4P-S"

_FIXED={"Cold ASIST":("0.2","1","0.5"),"Hot ASIST":("0.4","1.2","1"),
        "ICCM":("0.2","1.2","1.5"),"Icon":("0.1","1.2","1.5"),
        "I/O":("0.1","1.2","1"),"Persona chip":("0.2","1.2","1"),
        "Reality filter":("0.2","1.2","2"),"Response Increase":("0.2","1.2","1")}

def cranial(name,rating=1,construction_cost=0):
    if type(rating) is not int or rating<1:
        raise ValueError("Invalid rating")
    cost=Decimal(str(construction_cost))
    if not cost.is_finite() or cost<0:
        raise ValueError("Invalid construction cost")
    if name=="Active memory":
        essence=Decimal(rating)/1000; cost=Decimal(200*rating); index=Decimal(1)
    elif name=="External jackpoint":
        essence=Decimal("0.1"); cost=Decimal(500); index=Decimal(1)
    elif name in ("MPCP","Hardening"):
        essence=Decimal(rating)/10; cost*=Decimal("1.2"); index=Decimal("1.5" if name=="Hardening" else "1")
    elif name in _FIXED:
        ess,factor,idx=_FIXED[name]
        essence=Decimal(ess); cost*=Decimal(factor); index=Decimal(idx)
    else:
        raise ValueError("Component not available in cranial form")
    return CranialComponent(name,essence,cost,"6/2 weeks",index)

def custom_order_adjustment(total,hardwired_costs=(),discount=0):
    total=Decimal(str(total)); discount=Decimal(str(discount))
    costs=tuple(Decimal(str(c)) for c in hardwired_costs)
    if any(not n.is_finite() or n<0 for n in (total,discount,*costs)) or discount>25 or sum(costs)>total:
        raise ValueError("Invalid adjustment")
    surcharge=min(sum(costs)*Decimal("0.10"),total*Decimal("0.50"))
    return (total+surcharge)*(1-discount/100)
