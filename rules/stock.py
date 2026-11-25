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

def stock_config(name,persona=None):
    from rules.custom import CustomDeck
    from rules.persona import Persona
    normal=next((d for d in STOCK if d.name==name),None)
    if normal:
        m=normal.mpcp
        if persona is None:
            base,remaining=divmod(3*m,4)
            persona=Persona(m,*(base+int(i<remaining) for i in range(4)))
        d=CustomDeck(persona,normal.active,normal.storage,normal.io,normal.hardening,
                     normal.response,True,False,False,True,stock_model=name)
    else:
        low=next((d for d in TERMINALS if d.name==name),None)
        if low is None: raise ValueError("Unknown stock model")
        default=Persona(low.mpcp,low.bod,0,0,low.sensor)
        if persona is not None and persona!=default:
            raise ValueError("Published low-end persona is fixed")
        d=CustomDeck(default,low.active,low.storage,low.io,hot=False,ras=False,stock_model=name)
    d.calculate()
    return d

def stock_quote(deck):
    from decimal import Decimal
    from rules.pricing import Quote
    from rules.persona import Persona
    name=deck.stock_model
    normal=next((d for d in STOCK if d.name==name),None)
    low=next((d for d in TERMINALS if d.name==name),None)
    if normal:
        p=deck.persona
        if p.errors() or p.bod<1 or p.sensor<1 or p.mpcp!=normal.mpcp:
            raise ValueError("Stock deck persona allocation invalid")
        expected=(normal.active,normal.storage,normal.io,normal.hardening,normal.response,True,False,False,True,0,0,False)
    elif low:
        if deck.persona!=Persona(low.mpcp,low.bod,0,0,low.sensor):
            raise ValueError("Stock terminal must retain its published default persona")
        expected=(low.active,low.storage,low.io,0,0,False,False,False,False,0,0,False)
    else:
        raise ValueError("Unknown stock model")
    actual=(deck.active,deck.storage,deck.io,deck.hardening,deck.response,deck.hot,deck.iccm,
            deck.reality_filter,deck.ras,deck.extra_ports,deck.cable_cost,deck.sass)
    if actual!=expected:
        raise ValueError("Stock hardware changed; convert to custom order or restore stock specifications")
    return Quote(Decimal(0),Decimal(0),Decimal((normal or low).price))
