"""Deck inventory of programs and accessories, Matrix pp. 20, 56, 59, 61, 82–85, 169.
Stored and active memory are tracked separately; loaded programs may retain a stored copy.
"""
from dataclasses import dataclass
from decimal import Decimal
from rules.program_design import design_utility
from rules.program_market import offer
from rules.utilities import UTILITIES,WORMS
from rules.worm_design import design_worm
from rules.ic import MULTIPLIERS
from rules.ic_design import design_ic

@dataclass(frozen=True)
class Program:
    name:str
    rating:int
    options:tuple=()
    stored:bool=True
    active:bool=False
    label:str=""
    packaging:str="source_and_object"
    details:tuple=()

    def metrics(self):
        if type(self.stored) is not bool or type(self.active) is not bool or not (self.stored or self.active):
            raise ValueError("Program must be stored, active, or both")
        if self.name in UTILITIES:
            d=design_utility(self.name,self.rating,self.options)
            size,price=d.actual_mp,d.price
        elif self.name in WORMS:
            d=design_worm(self.name,self.rating,self.options)
            size,price=d.actual_mp,d.price
        elif self.name in MULTIPLIERS:
            d=design_ic(self.name,self.rating,self.options)
            size,price=d.actual_mp,d.price
        else:
            raise ValueError("Unknown or unsupported program configuration")
        factors={"source_and_object":Decimal(1),"object_only":Decimal("0.75"),
                 "occ":Decimal("0.825"),"source_and_occ":Decimal("1.1")}
        if self.packaging not in factors:
            raise ValueError("Unknown program packaging")
        if not isinstance(self.label,str):
            raise ValueError("Invalid program label")
        if any(not isinstance(pair,(tuple,list)) or len(pair)!=2 or any(not isinstance(x,str) for x in pair) for pair in self.details):
            raise ValueError("Invalid program descriptions")
        return size,Decimal(price)*factors[self.packaging]

@dataclass(frozen=True)
class Accessory:
    name:str
    unit_cost:Decimal
    quantity:int=1
    ports_per_unit:int=1
    active:bool=True
    rating:int|None=None

    def metrics(self):
        if type(self.quantity) is not int or self.quantity<1 or type(self.ports_per_unit) is not int or self.ports_per_unit<0 or type(self.active) is not bool:
            raise ValueError("Invalid accessory quantities")
        if self.rating is not None and (type(self.rating) is not int or self.rating<0):
            raise ValueError('Invalid accessory rating')
        cost=Decimal(str(self.unit_cost))
        if not cost.is_finite() or cost<0 or not self.name.strip():
            raise ValueError("Invalid accessory price or name")
        return cost*self.quantity,self.quantity*self.ports_per_unit

@dataclass(frozen=True)
class InventoryResult:
    storage_used:int
    active_used:int
    ports_used:int
    active_accessories:int
    software_cost:Decimal
    equipment_cost:Decimal
    total:Decimal
    warnings:tuple[str,...]
    hardware_cost:Decimal=Decimal(0)
    icon_cost:Decimal=Decimal(0)

def inventory(deck,programs=(),accessories=(),reality_filter_active=False,hardware=()):
    quote=deck.calculate()
    if reality_filter_active and not deck.reality_filter:
        raise ValueError("No reality filter installed")
    effective=deck.persona.mpcp-int(reality_filter_active)
    active=stored=ports=accessory_count=0
    software=equipment=Decimal(0)
    warnings=[]
    if reality_filter_active:
        p=deck.persona
        if max(p.bod,p.evasion,p.masking,p.sensor)>effective or p.bod+p.evasion+p.masking+p.sensor>3*effective:
            warnings.append("Reduce persona ratings while the reality filter is active.")
    for p in programs:
        size,price=p.metrics()
        software+=price
        if p.stored: stored+=size
        if p.active:
            active+=size
            if p.name in WORMS or p.name in MULTIPLIERS:
                warnings.append(f"{p.name}: not a normal active utility.")
            if p.rating>effective:
                warnings.append(f"{p.name} exceeds effective MPCP; reduce its running rating or unload it.")
    for a in accessories:
        cost,used=a.metrics()
        equipment+=cost
        ports+=used
        if a.active: accessory_count+=a.quantity
    if stored>deck.storage: warnings.append("Storage memory exceeded.")
    if active>deck.active: warnings.append("Active memory exceeded.")
    if ports>deck.persona.mpcp+deck.extra_ports: warnings.append("Available FUPs exceeded.")
    if accessory_count>2*deck.persona.mpcp: warnings.append("Active accessory limit exceeded.")
    hardware_cost=sum((h.quote(deck.persona.mpcp) for h in hardware),Decimal(0))
    for h in hardware:
        if h.kind in ("cellular","radio","laser","microwave","satellite","maser"):
            link=h.kind.title()+" Link"
            if not any(p.name==link for p in programs):
                warnings.append(f"{h.kind.title()} interface requires {link} for use.")
    return InventoryResult(stored,active,ports,accessory_count,software,equipment,
        quote.total+software+equipment+hardware_cost,tuple(warnings),hardware_cost)
