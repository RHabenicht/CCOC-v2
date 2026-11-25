"""Selected fixed-price and rated cyberterminal accessories, Matrix p. 169.
Variable-price items require a player-selected market price; no invented defaults.
"""
from dataclasses import dataclass
from decimal import Decimal

@dataclass(frozen=True)
class Equipment:
    name:str
    base:int
    per_rating:int=0
    min_rating:int=0
    max_rating:int|None=None

    def cost(self,rating=0):
        if type(rating) is not int or rating<self.min_rating or (self.max_rating is not None and rating>self.max_rating):
            raise ValueError("Invalid equipment rating")
        return Decimal(self.base+self.per_rating*rating)

CATALOG={e.name:e for e in (
    Equipment("Battery pack",25),Equipment("Chip reader",200),Equipment("Credstick slot",50),
    Equipment("Disk drive",200),Equipment("Display screen",100),Equipment("Fiberoptic cable (m)",0,1,1),
    Equipment("Hitcher jack",250),Equipment("Keyboard",50),Equipment("Micro-camcorder",2500),
    Equipment("Microphone",50),Equipment("Microwave dish (standard portable)",5000),
    Equipment("Microwave dish (large portable)",10000),Equipment("Microwave dish (fixed)",2500),
    Equipment("Offline storage (Mp)",50,5,1),Equipment("Passkey reader (blank)",250),
    Equipment("Power cord",150),Equipment("Printer",100),
    Equipment("Satellite dish (standard portable)",800),Equipment("Satellite dish (large portable)",1200),
    Equipment("Fingerprint scanner",0,200,1),Equipment("Palmprint scanner",0,300,1),
    Equipment("Retinal scanner",0,1000,1),Equipment("Text/picture scanner",100),
    Equipment("Signal locator",0,200,1),Equipment("AOD signal locator",0,500,1),
    Equipment("Temporary satellite dish electronics",1000),Equipment("Plastic webbing",5),
    Equipment("Spray polymer",1),Equipment("Touchpad",50),Equipment("Touchpad with mouse adapter",60),
    Equipment("Touchpad with trackball adapter",60),Equipment("Transceiver",0,500,1),
    Equipment("Trode jack",500),Equipment("Vid-link transmitter",0,2000,1),Equipment("VR kit",250),
    Equipment("Casing (barrier rating)",-1400,500,3,12),
)}
