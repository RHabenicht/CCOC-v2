"""Explicit partial conversion of original CCOC paydata XML.
The original is never overwritten. Unsupported content is reported; only
standard, valid cyberterminals can be converted to a native custom order.
"""
from dataclasses import dataclass
from pathlib import Path
from xml.etree import ElementTree as ET
from rules.custom import CustomDeck
from rules.persona import Persona
from rules.deck_metadata import DeckMetadata
from rules.hardware import Hardware

@dataclass(frozen=True)
class Imported:
    name:str
    deck:CustomDeck
    warnings:tuple[str,...]
    metadata:DeckMetadata=DeckMetadata()
    hardware:tuple[Hardware,...]=()

def read_root(path):
    from rules.legacy_xml import read
    return read(path)[1]

def standard_decks(path):
    return tuple((i,node.get("name","Untitled"),node.get("type","standard"))
        for i,node in enumerate(read_root(path)) if node.tag=="cyberterminal")

def import_deck(path,index,hardware_overrides=None):
    root=read_root(path)
    if type(index) is not int or not 0<=index<len(root):
        raise ValueError("Invalid legacy record")
    node=root[index]
    if node.tag!="cyberterminal" or node.get("type","standard").lower() not in ("standard",""):
        raise ValueError("Only standard legacy cyberterminals can be converted")
    seen={}
    for child in node:
        if child.tag in seen:
            raise ValueError("Duplicate component: "+child.tag)
        seen[child.tag]=child
    def rating(tag,default=0):
        child=seen.get(tag)
        return default if child is None else int(child.get("rating",str(default)))
    def fitted(tag):
        child=seen.get(tag)
        return child is not None and bool(child.attrib or len(child))
    asist=seen.get("ASIST")
    if asist is None or asist.get("rating") not in ("Hot","Cold"):
        raise ValueError("Missing or invalid ASIST interface")
    p=Persona(rating("mpcp"),rating("bod"),rating("evasion"),rating("masking"),rating("sensor"))
    warnings=["Legacy prices are not reused; all supported components are recalculated."]
    wire=seen.get("matrix_interface")
    cable=0
    if wire is not None and wire.get("cost"):
        old=int(wire.get("cost"))
        if old>=35:
            cable=old-35
            warnings.append("Cable cost inferred from saved wired-interface price; verify against original.")
        else:
            warnings.append("Legacy wired-interface price invalid; cable cost set to zero.")
    elif wire is None:
        warnings.append("No wired interface recorded; native estimate includes the standard wired interface.")
    masking=seen.get("masking")
    sass=masking is not None and bool(masking.get("SASS","").strip())
    rf=seen.get("reality_filter")
    metadata=DeckMetadata(rating("icon"),masking.get("SASS","") if masking is not None else "",
        rf.get("user","") if rf is not None else "",rf.get("metaphor","") if rf is not None else "")
    hardware=[]
    overrides=hardware_overrides or {}
    if not set(overrides).issubset({"satellite","microwave","signal amplifier"}):
        raise ValueError("Unknown legacy hardware override")
    # Original format stores only device ratings for radio/cellular and
    # no separate dish model for satellite or microwave interfaces.
    for kind in ("cellular","radio","laser","maser"):
        tag=kind+"_interface"
        if fitted(tag):
            try:
                h=Hardware(kind,rating(tag,1))
                h.quote(p.mpcp)
                hardware.append(h)
            except ValueError as e:
                warnings.append(f"{tag}: retained in original XML ({e}).")
    for kind,tag in (("satellite","satellite_interface"),("microwave","microwave_interface"),("signal amplifier","signal_amplifier")):
        if kind not in overrides:continue
        h=overrides[kind]
        if not fitted(tag) or not isinstance(h,Hardware) or h.kind!=kind:
            raise ValueError("Override does not correspond to a fitted legacy component")
        if seen[tag].get("rating") is not None and h.rating!=rating(tag):
            raise ValueError("Override changes the original hardware rating")
        h.quote(p.mpcp)
        hardware.append(h)
        warnings.append(f"{tag}: missing specifications supplied by user; price recalculated.")
    supported={"mpcp","bod","evasion","masking","sensor","ASIST","IO_speed","hardening",
               "ICCM","response_increase","RAS_override","active_memory","storage_memory",
               "matrix_interface","additional_FUPs","icon","reality_filter"} | {("signal_amplifier" if h.kind=="signal amplifier" else h.kind+"_interface") for h in hardware}
    omitted=[c.tag for c in node if c.tag not in supported and (c.attrib or len(c))]
    if omitted:
        warnings.append("Unsupported fitted components omitted: "+", ".join(omitted))
    if any(n.tag not in ("cyberterminal","datatrail") for n in root):
        warnings.append("Other legacy inventory/program records remain in the original file.")
    d=CustomDeck(p,rating("active_memory"),rating("storage_memory"),rating("IO_speed"),
        rating("hardening"),rating("response_increase"),asist.get("rating")=="Hot",
        fitted("ICCM"),fitted("reality_filter"),fitted("RAS_override"),rating("additional_FUPs"),cable,sass)
    d.calculate()
    warnings.extend(metadata.warnings(d))
    return Imported(node.get("name","Untitled"),d,tuple(warnings),metadata,tuple(hardware))

def missing_hardware(path,index):
    root=read_root(path)
    if type(index) is not int or not 0<=index<len(root) or root[index].tag!="cyberterminal":
        raise ValueError("Invalid legacy record")
    result=[]
    for kind,tag in (("satellite","satellite_interface"),("microwave","microwave_interface"),("signal amplifier","signal_amplifier")):
        node=root[index].find(tag)
        if node is not None and bool(node.attrib or len(node)):
            result.append((kind,int(node.get("rating","0"))))
    return tuple(result)
