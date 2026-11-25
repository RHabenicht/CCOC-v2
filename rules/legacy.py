"""Explicit partial conversion of original CCOC paydata XML.
The original is never overwritten. Unsupported content is reported; only
standard, valid cyberterminals can be converted to a native custom order.
"""
from dataclasses import dataclass
from pathlib import Path
from xml.etree import ElementTree as ET
from rules.custom import CustomDeck
from rules.persona import Persona

@dataclass(frozen=True)
class Imported:
    name:str
    deck:CustomDeck
    warnings:tuple[str,...]

def read_root(path):
    data=Path(path).read_bytes()
    if len(data)>10_000_000:
        raise ValueError("Legacy file exceeds 10 MB")
    decoded=data.decode("utf-8-sig")
    if "<!DOCTYPE" in decoded.upper() or "<!ENTITY" in decoded.upper():
        raise ValueError("DTD/entity declarations are unsupported")
    root=ET.fromstring(decoded)
    if root.tag!="paydata":
        raise ValueError("Not an original CCOC paydata document")
    return root

def standard_decks(path):
    return tuple((i,node.get("name","Untitled"),node.get("type","standard"))
        for i,node in enumerate(read_root(path)) if node.tag=="cyberterminal")

def import_deck(path,index):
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
    if sass:
        warnings.append("SASS system list is not represented in native projects.")
    if fitted("reality_filter"):
        warnings.append("Reality-filter user and metaphor metadata are not represented.")
    if fitted("icon"):
        warnings.append("Legacy icon metadata and custom icon costs are not represented.")
    supported={"mpcp","bod","evasion","masking","sensor","ASIST","IO_speed","hardening",
               "ICCM","response_increase","RAS_override","active_memory","storage_memory",
               "matrix_interface","additional_FUPs","icon","reality_filter"}
    omitted=[c.tag for c in node if c.tag not in supported and (c.attrib or len(c))]
    if omitted:
        warnings.append("Unsupported fitted components omitted: "+", ".join(omitted))
    if any(n.tag not in ("cyberterminal","datatrail") for n in root):
        warnings.append("Other legacy inventory/program records remain in the original file.")
    d=CustomDeck(p,rating("active_memory"),rating("storage_memory"),rating("IO_speed"),
        rating("hardening"),rating("response_increase"),asist.get("rating")=="Hot",
        fitted("ICCM"),fitted("reality_filter"),fitted("RAS_override"),rating("additional_FUPs"),cable,sass)
    d.calculate()
    return Imported(node.get("name","Untitled"),d,tuple(warnings))
