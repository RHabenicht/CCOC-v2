"""Stock cyberdecks, Matrix p. 167."""
from dataclasses import dataclass

@dataclass(frozen=True)
class StockDeck:
    name: str
    mpcp: int
    hardening: int
    active: int
    storage: int
    io: int
    response: int
    price: int
    availability: int
    availability_days: int = 7
    street_index: int = 1

STOCK = tuple(StockDeck(*row) for row in (
    ("Allegiance Sigma",3,1,200,500,100,0,14000,4),
    ("Sony CTY-360-D",5,3,300,600,200,1,70000,4),
    ("Novatech Hyperdeck-6",6,4,500,1000,240,1,125000,4),
    ("CMT Avatar",7,4,700,1400,300,1,250000,6),
    ("Renraku Kraftwerk-8",8,4,1000,2000,360,2,400000,10),
    ("Transys Highlander",9,4,1500,2500,400,2,600000,14),
    ("Novatech Slimcase-10",10,5,2000,2500,480,2,960000,18),
    ("Fairlight Excalibur",12,6,3000,5000,600,3,1500000,22),
))
