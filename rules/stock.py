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

@dataclass(frozen=True)
class StockTerminal:
    name:str
    mpcp:int
    bod:int
    sensor:int
    active:int
    storage:int
    io:int
    price:int
    availability:str="Always"
    street_index:float=0.5
    legality:str="Legal"
    asist:str="Cold"

# Preserve the printed low-end terminal defaults exactly. Several exceed
# ordinary custom-deck persona limits; do not treat these as custom builds.
TERMINALS=tuple(StockTerminal(*row) for row in (
    ("CMT Portal",1,2,3,50,100,50,1300),
    ("MCT Matrix Master",1,2,3,100,200,50,1900),
    ("CMT Comet",2,3,3,100,200,50,2000),
    ("Novatech Z-Term",2,2,4,100,250,50,2200),
    ("Renraku Cybot",3,4,5,100,200,50,6500),
    ("Sony Abacus",3,5,4,200,300,100,7500),
))
