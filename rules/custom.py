"""Custom-order configuration for verified standard components.
Published example on p. 66 contains a discrepancy for Response Increase
versus the table on p. 170. The table rule is used here (rating times two).
"""
from dataclasses import dataclass

# Matrix p. 170; 10+ shares the last bracket.
SOFTWARE_MULTIPLIERS = {1:10,2:25,3:60,4:65,5:70,6:90,7:100,8:110,9:120,10:140}
from rules.persona import Persona
from rules.pricing import Component, quote, cold_asist_rating
from rules.peripherals import active_memory, storage_memory, io_speed, ras_override, additional_ports, wired_interface

@dataclass(frozen=True)
class CustomDeck:
    persona: Persona
    active: int
    storage: int
    io: int
    hardening: int = 0
    response: int = 0
    hot: bool = True
    iccm: bool = False
    reality_filter: bool = False
    ras: bool = True
    extra_ports: int = 0
    cable_cost: int = 0
    sass: bool = False
    stock_model: str = ""

    def calculate(self, software_multiplier=None):
        p=self.persona
        if self.stock_model:
            from rules.stock import stock_quote
            return stock_quote(self)
        errors=p.errors()
        if errors:
            raise ValueError("; ".join(errors))
        if p.bod < 1 or p.sensor < 1:
            raise ValueError("Bod and Sensor are required")
        if self.sass and p.masking < 1:
            raise ValueError("SASS requires Masking")
        m=p.mpcp
        if software_multiplier is None:
            software_multiplier=SOFTWARE_MULTIPLIERS[min(m,10)]
        if any(type(x) is not int or x<0 for x in (self.hardening,self.response,self.extra_ports)):
            raise ValueError("Invalid component rating")
        if self.response>min(3,m//4) or self.extra_ports>m:
            raise ValueError("Response Increase or port limit exceeded")
        if type(self.io) is not int or self.io < 10 or self.io % 10 or self.io > m*100:
            raise ValueError("I/O speed must be a multiple of 10 up to MPCP × 100")
        if type(self.active) is not int or self.active < 1:
            raise ValueError("Active memory is required")
        components=[Component("MPCP",8,m)]
        for name,hw,r in (("Bod",1,p.bod),("Evasion",2,p.evasion),("Masking",3 if self.sass else 2,p.masking),("Sensor",1,p.sensor)):
            if r:
                components.append(Component(name,hw,r))
        components.append(Component("ASIST",2 if self.hot else 1,m if self.hot else cold_asist_rating(m)))
        if self.hardening:
            components.append(Component("Hardening",8,self.hardening))
        if self.response:
            components.append(Component("Response Increase",self.response*2,m))
        if self.iccm:
            components.append(Component("ICCM",4,m))
        if self.reality_filter:
            components.append(Component("Reality filter",8,m))
        other=[active_memory(self.active),storage_memory(self.storage),io_speed(self.io),
               additional_ports(self.extra_ports),wired_interface(self.cable_cost)]
        if self.ras:
            other.append(ras_override(m))
        return quote(m,software_multiplier,components,other,[1000] if self.iccm else [])
