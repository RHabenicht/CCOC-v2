"""Matrix pp. 66–67: custom-order pricing primitives.
Component selection and multiplier catalog are separate; callers supply audited values.
"""
from dataclasses import dataclass
from decimal import Decimal

@dataclass(frozen=True)
class Component:
    name: str
    hardware_multiplier: int
    software_rating: int

@dataclass(frozen=True)
class Quote:
    hardware: Decimal
    software: Decimal
    other: Decimal
    @property
    def total(self):
        return self.hardware + self.software + self.other

def cold_asist_rating(mpcp: int) -> int:
    if type(mpcp) is not int or mpcp < 1:
        raise ValueError("Invalid MPCP")
    return (mpcp + 1) // 2

def quote(mpcp: int, software_multiplier: int, components, other_costs=(), hardware_extras=()):
    if any(type(n) is not int or n < 1 for n in (mpcp, software_multiplier)):
        raise ValueError("Invalid MPCP or software multiplier")
    components = tuple(components)
    if any(type(n) is not int or n < 0 for c in components for n in (c.hardware_multiplier,c.software_rating)):
        raise ValueError("Invalid component values")
    extras = tuple(Decimal(str(n)) for n in hardware_extras)
    other = tuple(Decimal(str(n)) for n in other_costs)
    if any(not n.is_finite() or n < 0 for n in extras + other):
        raise ValueError("Invalid additional cost")
    square = mpcp ** 2
    return Quote(Decimal(sum(c.hardware_multiplier for c in components)*square)+sum(extras,Decimal(0)),
                 Decimal(sum(c.software_rating for c in components)*square*software_multiplier),
                 sum(other,Decimal(0)))
