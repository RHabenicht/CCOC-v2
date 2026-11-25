"""Versioned native project files and read-only legacy inspection."""
import json
from dataclasses import asdict, fields
from pathlib import Path
from xml.etree import ElementTree as ET
from rules.custom import CustomDeck
from rules.persona import Persona

FORMAT="CCOC-v2"
VERSION=1

def encode(name,deck):
    if not isinstance(name,str):
        raise ValueError("Name must be text")
    deck.calculate()
    return json.dumps({"format":FORMAT,"version":VERSION,"name":name,"deck":asdict(deck)},indent=2)

def decode(text):
    obj=json.loads(text)
    if not isinstance(obj,dict) or obj.get("format")!=FORMAT or obj.get("version")!=VERSION:
        raise ValueError("Unsupported project format")
    if not isinstance(obj.get("name"),str) or not isinstance(obj.get("deck"),dict):
        raise ValueError("Invalid project")
    data=dict(obj["deck"])
    data["persona"]=Persona(**data["persona"])
    deck=CustomDeck(**data)
    for f in fields(deck):
        if f.name in ("hot","iccm","reality_filter","ras","sass") and type(getattr(deck,f.name)) is not bool:
            raise ValueError("Invalid boolean: "+f.name)
    if not isinstance(deck.stock_model,str):
        raise ValueError("Invalid stock model")
    deck.calculate()
    return obj["name"],deck

def save(path,name,deck):
    path=Path(path)
    temp=path.with_name(path.name+".tmp")
    temp.write_text(encode(name,deck),encoding="utf-8")
    temp.replace(path)

def load(path):
    return decode(Path(path).read_text(encoding="utf-8-sig"))

def legacy_inspect(path):
    # Keep all XML bytes untouched; this is an inventory, not a conversion.
    data=Path(path).read_bytes()
    if len(data)>10_000_000:
        raise ValueError("Legacy file exceeds 10 MB")
    decoded=data.decode("utf-8-sig")
    if "<!DOCTYPE" in decoded.upper() or "<!ENTITY" in decoded.upper():
        raise ValueError("DTD/entity declarations are unsupported")
    root=ET.fromstring(decoded)
    if root.tag!="paydata":
        raise ValueError("Not an original CCOC paydata document")
    return [(node.tag,node.get("name",""),node.get("cost","")) for node in root if node.tag!="datatrail"]

def deck_sheet(name,deck):
    q=deck.calculate()
    p=deck.persona
    return "\n".join([name,("CCOC-v2 | SR3 | Stock purchase: "+deck.stock_model) if deck.stock_model else "CCOC-v2 | SR3 | Custom order estimate",
        f"MPCP {p.mpcp} / Bod {p.bod} / Evasion {p.evasion} / Masking {p.masking} / Sensor {p.sensor}",
        f"Active {deck.active} Mp | Storage {deck.storage} Mp | I/O {deck.io}",
        f"Hardening {deck.hardening} | Response {deck.response} | ASIST {'Hot' if deck.hot else 'Cold'}",
        f"ICCM {deck.iccm} | Reality filter {deck.reality_filter} | RAS {deck.ras}",
        f"Extra ports {deck.extra_ports} | Cable cost {deck.cable_cost} | SASS {deck.sass}",
        f"Hardware: {q.hardware:,.2f} nuyen",f"Software: {q.software:,.2f} nuyen",
        f"Other: {q.other:,.2f} nuyen",f"Total: {q.total:,.2f} nuyen",
        "Partial implementation: unsupported construction options are excluded."])
