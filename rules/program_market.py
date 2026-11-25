"""Source and object code purchasing, Matrix program prices table.
Base size only; option-adjusted design prices are calculated by program_design.
"""
from dataclasses import dataclass
from decimal import Decimal
from rules.programming import program_size

@dataclass(frozen=True)
class ProgramOffer:
    size: int
    price: int
    availability: int
    days: int
    street_index: Decimal

def offer(rating,multiplier):
    size=program_size(rating,multiplier)
    factor,tn,days,index = (
        (100,2,7,"1") if rating<=3 else
        (200,4,7,"1.5") if rating<=6 else
        (500,8,14,"2") if rating<=9 else (1000,16,30,"3")
    )
    return ProgramOffer(size,size*factor,tn,days,Decimal(index))
