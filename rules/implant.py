"""Cranial and cyberlimb custom-order estimates, Matrix pp. 65–67, 168, 170.
C2 component construction cost is interpreted as the standard installed
component quote. The table's multiplier is applied once. Surgery, separate
headware memory, limb capacity, grades and external routers are not included.
"""
from dataclasses import dataclass
from decimal import Decimal
from rules.assembly import cranial
from rules.custom import SOFTWARE_MULTIPLIERS
from rules.pricing import cold_asist_rating
from rules.peripherals import io_speed,ras_override

@dataclass(frozen=True)
class ImplantQuote:
    components:tuple
    cost:Decimal
    essence:Decimal
    warnings:tuple[str,...]

def cranial_deck(deck,icon_cost=0,external_storage_cost=0):
    if deck.stock_model:
        raise ValueError('Convert a stock model to custom before creating an implant estimate')
    deck.calculate()
    if deck.extra_ports:
        raise ValueError("C2 units do not support ordinary additional FUPs")
    if not deck.ras:
        raise ValueError("C2 ASIST includes RAS override")
    if deck.cable_cost:
        raise ValueError("C2 uses a dedicated external jackpoint; remove standard cable cost")
    icon=Decimal(str(icon_cost)); storage=Decimal(str(external_storage_cost))
    if any(not x.is_finite() or x<0 for x in (icon,storage)):
        raise ValueError("Invalid icon or external storage cost")
    p=deck.persona; m=p.mpcp
    factor=SOFTWARE_MULTIPLIERS[min(m,10)]
    def component(hw,sw,extra=0):
        return Decimal(m*m*(hw+sw*factor)+extra)
    rows=[cranial("MPCP",m,component(8,m))]
    for name,hw,r in (("Bod",1,p.bod),("Evasion",2,p.evasion),
                      ("Masking",3 if deck.sass else 2,p.masking),("Sensor",1,p.sensor)):
        if r:
            c=cranial("Persona chip",r,component(hw,r))
            from dataclasses import replace
            rows.append(replace(c,name=name+" chip"))
    rows.extend((cranial("Hot ASIST" if deck.hot else "Cold ASIST",m,
                   component(2 if deck.hot else 1,m if deck.hot else cold_asist_rating(m))+ras_override(m)),
                 cranial("Icon",1,icon),
                 cranial("I/O",deck.io,io_speed(deck.io)),
                 cranial("Active memory",deck.active),cranial("External jackpoint")))
    if deck.hardening: rows.append(cranial("Hardening",deck.hardening,component(8,deck.hardening)))
    if deck.response: rows.append(cranial("Response Increase",deck.response,component(2*deck.response,m)))
    if deck.iccm: rows.append(cranial("ICCM",m,component(4,m,1000)))
    if deck.reality_filter: rows.append(cranial("Reality filter",m,component(8,m)))
    essence=sum((c.essence for c in rows),Decimal(0))
    warnings=["Surgery, implant grades, routers and external memory Essence are separate."]
    if deck.storage:
        warnings.append("Storage capacity requires separate headware or linked storage; supplied cost only is included.")
    if essence>=6:
        warnings.append("Base Essence cost reaches or exceeds 6; assess recipient and ware grade.")
    return ImplantQuote(tuple(rows),sum((c.cost for c in rows),storage),essence,tuple(warnings))

def cyberlimb_deck(deck,hardwired=False,casing_cost=0):
    if deck.stock_model:
        raise ValueError('Convert a stock model to custom before creating an implant estimate')
    if hardwired or casing_cost:
        raise ValueError("Cyberlimb cyberterminals must be modular and have no separate casing")
    return deck.calculate()
