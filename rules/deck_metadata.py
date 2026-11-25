"""Descriptive deck configuration fields retained from the original CCOC format."""
from dataclasses import dataclass

@dataclass(frozen=True)
class DeckMetadata:
    icon_rating:int=0
    sass_systems:str=""
    reality_user:str=""
    reality_metaphor:str=""

    def icon_cost(self,deck):
        from decimal import Decimal
        from rules.program_market import offer
        from rules.assembly import software_acquisition
        self.warnings(deck)
        if not self.icon_rating:
            return Decimal(0)
        if self.icon_rating>deck.persona.mpcp:
            raise ValueError('Icon rating exceeds MPCP')
        # Matrix pp. 57, 66, 94: default icon is included; a selected custom icon
        # is a separately purchased, installed object-code chip.
        return software_acquisition(self.icon_rating,2,'precooked').software_cost+35*self.icon_rating**2

    def warnings(self,deck):
        if type(self.icon_rating) is not int or self.icon_rating<0:
            raise ValueError("Invalid icon rating")
        if any(not isinstance(x,str) for x in (self.sass_systems,self.reality_user,self.reality_metaphor)):
            raise ValueError("Invalid deck description")
        result=[]
        if self.icon_rating>deck.persona.mpcp:
            result.append("Icon rating exceeds MPCP.")

        if self.sass_systems and not deck.sass:
            result.append("SASS system list is present but SASS is disabled.")
        if (self.reality_user or self.reality_metaphor) and not deck.reality_filter:
            result.append("Reality-filter description is present but the filter is disabled.")
        return tuple(result)
