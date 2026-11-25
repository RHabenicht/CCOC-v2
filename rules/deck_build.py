"""Standard deck construction estimate using the component planner.
Memory-chip prices are explicit inputs: the player may own or buy chips.
This is a labor and cash estimate, not a completed-work tracker.
"""
from dataclasses import dataclass
from decimal import Decimal
from fractions import Fraction
from rules import construction as c
from rules.build_plan import ComponentPlan,plan_component

@dataclass(frozen=True)
class DeckBuild:
    components:tuple[ComponentPlan,...]
    cash_cost:Decimal
    base_hours:Fraction

def deck_tasks(deck,active_omc_cost,storage_omc_cost,icon_rating=1):
    if deck.stock_model:
        raise ValueError('Convert stock deck to a custom configuration before estimating scratch construction')
    deck.calculate()
    p=deck.persona
    m=p.mpcp
    tasks=[c.mpcp(m)]
    for name,r in (("Bod",p.bod),("Evasion",p.evasion),("Masking",p.masking),("Sensor",p.sensor)):
        if r:
            tasks.append(c.persona_chip(name,r,deck.sass and name=="Masking"))
    tasks.extend((c.asist(m,deck.hot),c.icon(m,icon_rating),c.io_module(m,deck.io),
                  c.memory(deck.active,active_omc_cost),c.matrix_interface(deck.cable_cost)))
    if deck.storage: tasks.append(c.memory(deck.storage,storage_omc_cost,False))
    if deck.hardening: tasks.append(c.hardening(m,deck.hardening))
    if deck.iccm: tasks.append(c.iccm(m))
    if deck.reality_filter: tasks.append(c.reality_filter(m))
    if deck.response: tasks.append(c.response_increase(m,deck.response))
    if deck.ras: tasks.append(c.ras_override(m))
    tasks.extend(c.port() for _ in range(deck.extra_ports))
    return tuple(tasks)

def estimate(deck,active_omc_cost,storage_omc_cost,computer_memory=4096,
             encoder_rating=0,computer_br_skill=None,mode="self",icon_rating=1,
             component_modes=None,hardware=(),character=None):
    tasks=deck_tasks(deck,active_omc_cost,storage_omc_cost,icon_rating)+tuple(h.task(deck.persona.mpcp) for h in hardware)
    choices=component_modes or {}
    if not set(choices).issubset({t.name for t in tasks if t.software_rating is not None}):
        raise ValueError("Unknown software component acquisition override")
    plans=tuple(plan_component(t,deck.persona.mpcp,
                  choices.get(t.name,mode) if t.software_rating is not None else "self",
                  encoder_rating,computer_memory,computer_br_skill=computer_br_skill,character=character) for t in tasks)
    return DeckBuild(plans,sum((p.cost for p in plans),Decimal(0)),
                     sum((p.base_hours for p in plans),Fraction(0)))
