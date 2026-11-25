"""Cranial migration based on CC2XML/DOM2CC in original Terminal_Engine.pas.
The original format has no dedicated cyberlimb record. A standard deck
can be evaluated as a modular cyberlimb deck separately.
"""
from dataclasses import dataclass
from decimal import Decimal
from rules.legacy import read_root
from rules.custom import CustomDeck
from rules.persona import Persona
from rules.deck_metadata import DeckMetadata
from rules.implant import cranial_deck,cyberlimb_deck

@dataclass(frozen=True)
class ImplantImport:
    name:str
    deck:CustomDeck
    metadata:DeckMetadata
    warnings:tuple[str,...]
    kind:str="Cranial"

    def calculate(self):
        if self.kind=="Cranial":
            return cranial_deck(self.deck,self.metadata.icon_cost(self.deck))
        return cyberlimb_deck(self.deck)

def records(path):
    return tuple((i,n.get("name","Untitled")) for i,n in enumerate(read_root(path))
        if n.tag=="cyberterminal" and n.get("type","").lower()=="cranial")

def import_cranial(path,index):
    root=read_root(path)
    if type(index) is not int or not 0<=index<len(root):
        raise ValueError("Invalid legacy cranial record")
    node=root[index]
    if node.tag!="cyberterminal" or node.get("type","").lower()!="cranial":
        raise ValueError("Not an original cranial cyberterminal")
    seen={}
    for child in node:
        if child.tag in seen:raise ValueError("Duplicate cranial component: "+child.tag)
        seen[child.tag]=child
    def rating(tag):
        return int(seen[tag].get("rating","0")) if tag in seen else 0
    def fitted(tag):
        return tag in seen and bool(seen[tag].attrib or len(seen[tag]))
    if not fitted("external_jackpoint"):
        raise ValueError("Original cranial record lacks the required external jackpoint")
    asist=seen.get("ASIST")
    if asist is None or asist.get("rating") not in ("Hot","Cold"):
        raise ValueError("Missing or invalid ASIST")
    masking=seen.get("masking")
    sass=masking.get("SASS","") if masking is not None else ""
    rf=seen.get("reality_filter")
    meta=DeckMetadata(rating("icon"),sass,rf.get("user","") if rf is not None else "",
                      rf.get("metaphor","") if rf is not None else "")
    deck=CustomDeck(Persona(*(rating(k) for k in ("mpcp","bod","evasion","masking","sensor"))),
        rating("active_memory"),0,rating("IO_speed"),rating("hardening"),
        rating("response_increase"),asist.get("rating")=="Hot",fitted("ICCM"),
        fitted("reality_filter"),True,0,0,bool(sass))
    deck.calculate()
    meta.icon_cost(deck)
    warnings=["Original saved costs and Essence are recalculated; external storage and surgery remain separate."]
    supported={"mpcp","bod","evasion","masking","sensor","ASIST","IO_speed","hardening",
               "ICCM","response_increase","active_memory","external_jackpoint","icon","reality_filter"}
    for key in seen.keys()-supported:
        if fitted(key):warnings.append(f"{key}: unsupported; retained in original XML")
    result=ImplantImport(node.get("name","Untitled"),deck,meta,tuple(warnings))
    result.calculate()
    return result
