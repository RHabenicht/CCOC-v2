"""Cyberterminal accessory catalog, Matrix pp. 61–63, 169–170.
Published variable prices remain selectable within their printed ranges.
Restricted equipment is not automatically assigned a market price.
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
    availability:str="Always"
    street_index:str|None="1"
    legality:str="Legal"
    maximum_price:int|None=None

    def cost(self,rating=0,chosen_price=None):
        if type(rating) is not int or rating<self.min_rating or (self.max_rating is not None and rating>self.max_rating):
            raise ValueError("Invalid equipment rating")
        if self.name=="Credstick reader":
            if rating>=6:
                raise ValueError("Rating 6+ credstick readers are restricted; GM valuation required")
            return Decimal(12000 if rating==1 else 60000 if rating<=3 else 100000)
        if self.maximum_price is not None:
            price=Decimal(self.base) if chosen_price is None else Decimal(str(chosen_price))
            if not price.is_finite() or not self.base<=price<=self.maximum_price:
                raise ValueError("Selected price outside published range")
            return price
        if chosen_price is not None:
            raise ValueError("Only variable-price catalog entries accept a selected price")
        return Decimal(self.base+self.per_rating*rating)

    def market(self,rating=0,chosen_price=None):
        price=self.cost(rating,chosen_price)
        availability=self.availability.format(r=rating,r1=rating+1,r2=rating+2,h=12*rating)
        index=self.street_index
        if self.name=="Casing (barrier rating)":
            availability="2/12 hrs" if rating==3 else f"{rating}/{12*rating} hrs"
            index="0.5" if rating==3 else "2"
        elif self.name in ("Audio speakers","Monitor"):
            increment=225 if self.name=="Audio speakers" else 1000
            steps=int((price-self.base)//increment)
            availability=f"{2+steps}/{12+6*steps} hrs"
        return MarketQuote(price,availability,None if index is None else Decimal(index),self.legality)

@dataclass(frozen=True)
class MarketQuote:
    price:Decimal
    availability:str
    street_index:Decimal|None
    legality:str

CATALOG={e.name:e for e in (
    Equipment("Audio speakers",25,availability="2/12 hrs",maximum_price=2500),
    Equipment("Battery pack",25),
    Equipment("Camera (trideo)",200,maximum_price=2000),
    Equipment("Camera (video)",100,maximum_price=1000),
    Equipment("Casing (barrier rating)",-1400,500,3,12),
    Equipment("Chip reader",200,street_index="0.75"),
    Equipment("Credstick reader",0,min_rating=1),
    Equipment("Credstick slot",50),Equipment("Disk drive",200,street_index="0.75"),
    Equipment("Display screen",100,availability="2/24 hrs"),
    Equipment("Fiberoptic cable (m)",0,1,1),
    Equipment("Hitcher jack",250,availability="2/48 hrs"),
    Equipment("Keyboard",50,street_index="0.5"),
    Equipment("Micro-camcorder",2500,availability="6/48 hrs",street_index="2",legality="8P-U"),
    Equipment("Microphone",50,street_index="0.5"),
    Equipment("Microwave dish (standard portable)",5000,availability="6/1 wk"),
    Equipment("Microwave dish (large portable)",10000,availability="8/2 wks"),
    Equipment("Microwave dish (fixed)",2500,availability="8/1 mo"),
    Equipment("Monitor",100,availability="2/12 hrs",street_index="0.5",maximum_price=25000),
    Equipment("Offline storage (Mp)",50,5,1,availability="2/24 hrs"),
    Equipment("Passkey reader (blank)",250,availability="2/24 hrs",street_index="2",legality="9P-V"),
    Equipment("Power cord",150,availability="4/48 hrs"),Equipment("Printer",100),
    Equipment("Satellite dish (standard portable)",800,availability="5/48 hrs"),
    Equipment("Satellite dish (large portable)",1200,availability="6/48 hrs"),
    Equipment("Satellite dish (fixed)",900,availability="5/1 wk"),
    Equipment("Fingerprint scanner",0,200,1,availability="{r}/72 hrs"),
    Equipment("Palmprint scanner",0,300,1,availability="{r1}/72 hrs",street_index="2"),
    Equipment("Retinal scanner",0,1000,1,availability="{r2}/72 hrs",street_index="3"),
    Equipment("Text/picture scanner",100),
    Equipment("Signal locator",0,200,1,availability="{r}/48 hrs",street_index="1.5",legality="8P-U"),
    Equipment("AOD signal locator",0,500,1,availability="{r}/48 hrs",street_index="1.5",legality="8P-U"),
    Equipment("Simlink",25000,5000,1,availability="8/2 wks",street_index="2",legality="8P-U"),
    Equipment("Temporary satellite dish electronics",1000,availability="4/24 hrs",street_index="0.5"),
    Equipment("Plastic webbing",5,availability="4/24 hrs",street_index="0.5"),
    Equipment("Spray polymer",1,availability="4/24 hrs",street_index="0.5"),
    Equipment("Touchpad",50,street_index="0.5"),
    Equipment("Touchpad with mouse adapter",60),
    Equipment("Touchpad with trackball adapter",60),
    Equipment("Transceiver",0,500,1,availability="{r}/48 hrs",street_index="2",legality="8P-U"),
    Equipment("Trode jack",500,street_index=None),
    Equipment("Vid-link transmitter",0,2000,1,availability="4/1 wk",street_index="2",legality="8P-U"),
    Equipment("VR kit",250),
)}
