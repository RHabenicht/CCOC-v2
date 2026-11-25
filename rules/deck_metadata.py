"""Descriptive deck configuration fields retained from the original CCOC format."""
from dataclasses import dataclass

@dataclass(frozen=True)
class DeckMetadata:
    icon_rating:int=0
    sass_systems:str=""
    reality_user:str=""
    reality_metaphor:str=""

    def warnings(self,deck):
        if type(self.icon_rating) is not int or self.icon_rating<0:
            raise ValueError("Invalid icon rating")
        if any(not isinstance(x,str) for x in (self.sass_systems,self.reality_user,self.reality_metaphor)):
            raise ValueError("Invalid deck description")
        result=[]
        if self.icon_rating>deck.persona.mpcp:
            result.append("Icon rating exceeds MPCP.")
        if self.icon_rating:
            result.append("Custom icon rating is recorded; its separate purchase cost is not included.")
        if self.sass_systems and not deck.sass:
            result.append("SASS system list is present but SASS is disabled.")
        if (self.reality_user or self.reality_metaphor) and not deck.reality_filter:
            result.append("Reality-filter description is present but the filter is disabled.")
        return tuple(result)
