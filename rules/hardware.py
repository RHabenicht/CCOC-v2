"""Additional cyberterminal hardware, Matrix pp. 57, 60–61, 169–170.

Keep custom-order and from-scratch construction costs separate. Satellite
custom-order installation is priced at 560 nuyen plus the device, while
scratch construction uses the rating-squared formula.
"""
from dataclasses import dataclass
from decimal import Decimal
from rules.equipment import CATALOG
from rules.construction import wireless,maser,signal_amplifier

@dataclass(frozen=True)
class Transmission:
    price:int
    availability:str
    street_index:Decimal
    legality:str

def transmission(kind,rating):
    if type(rating) is not int or rating<1:
        raise ValueError("Positive transmission rating required")
    data={
        "cellular":(500*rating,f"{rating}/24 hrs","1"),
        "laser":(2500,"8/1 wk","2"),
        "microwave":(5000,"14/3 wks","2"),
        "radio":(250*rating,f"{rating}/12 hrs","0.5"),
        "satellite":(1000*rating,f"{rating}/3 days","2"),
    }
    if kind not in data:
        raise ValueError("Unknown transmission device")
    price,availability,index=data[kind]
    return Transmission(price,availability,Decimal(index),{"microwave":"8P-U","satellite":"6P-U"}.get(kind,"Legal"))

@dataclass(frozen=True)
class Hardware:
    kind:str
    rating:int=1
    dish:str=""
    cable_cost:int=0
    amplifier_cost:int=0

    def _parts(self,mpcp):
        if type(mpcp) is not int or mpcp<1 or type(self.rating) is not int or self.rating<1:
            raise ValueError("Invalid MPCP or hardware rating")
        if any(type(n) is not int or n<0 for n in (self.cable_cost,self.amplifier_cost)):
            raise ValueError("Invalid hardware cost")
        if self.kind in ("cellular","laser","microwave","radio","satellite"):
            if self.rating>mpcp:
                raise ValueError("Transmission device rating exceeds MPCP")
            if self.amplifier_cost:
                raise ValueError("Add the amplifier as a separate component")
            device=transmission(self.kind,self.rating)
            dish=0
            if self.kind in ("microwave","satellite"):
                if self.dish not in ("standard portable","large portable","fixed"):
                    raise ValueError("Select a dish")
                dish=int(CATALOG[self.kind.title()+" dish ("+self.dish+")"].cost())
            elif self.dish or self.cable_cost:
                raise ValueError("Dish and extension cable apply only to dish interfaces")
            return device.price,dish
        if self.kind=="maser":
            if self.dish or self.cable_cost or self.amplifier_cost:
                raise ValueError("Unexpected maser options")
            return 0,0
        if self.kind=="signal amplifier":
            if self.dish or self.cable_cost or self.amplifier_cost<1:
                raise ValueError("Enter an amplifier price and rating")
            return 0,0
        raise ValueError("Unknown hardware")

    def quote(self,mpcp):
        device,dish=self._parts(mpcp)
        if self.kind=="maser":
            return Decimal(3000)
        if self.kind=="signal amplifier":
            return Decimal(35+self.amplifier_cost)
        installation=35*self.rating**2 if self.kind in ("cellular","radio") else 560
        return Decimal(installation+device+dish+self.cable_cost)

    def task(self,mpcp):
        from dataclasses import replace
        device,dish=self._parts(mpcp)
        if self.kind=="maser": return maser(mpcp)
        if self.kind=="signal amplifier": return signal_amplifier(self.rating,self.amplifier_cost)
        task=wireless(mpcp,self.kind,self.rating,device,dish)
        return replace(task,parts_cost=task.parts_cost+self.cable_cost)
