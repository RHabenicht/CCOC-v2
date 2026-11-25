"""Original CCOC miscellaneous item XML attributes (MiscComp_engine.pas).
Preserve explicit ratings; infer old native ratings only when unique.
"""
from decimal import Decimal,ROUND_HALF_UP
from xml.etree import ElementTree as ET
from rules.equipment import CATALOG

def resolve_rating(a):
    e=CATALOG[a.name]
    if a.rating is not None:
        return a.rating
    if e.min_rating==0:
        return 0
    if e.per_rating:
        r=(Decimal(str(a.unit_cost))-e.base)/e.per_rating
        if r==r.to_integral_value() and r>=e.min_rating and (e.max_rating is None or r<=e.max_rating):
            return int(r)
    if a.name=="Credstick reader" and a.unit_cost==12000:
        return 1
    raise ValueError("Catalog rating cannot be uniquely recovered; enter original rating")

def export_accessory(a):
    a.metrics()
    if a.name not in CATALOG:
        raise ValueError("Custom item has no verified catalog mapping")
    r=resolve_rating(a)
    e=CATALOG[a.name]
    q=e.market(r,a.unit_cost if e.maximum_price is not None else None)
    if q.price!=Decimal(str(a.unit_cost)):
        raise ValueError("Noncatalog purchase price requires native project")
    name=a.name
    attrs={}
    if name=="Casing (barrier rating)": name="Casing";attrs["Barrier"]=str(r)
    elif name=="Fiberoptic cable (m)":name="Fiberoptic Cable";attrs["Length"]=str(r)
    elif name=="Offline storage (Mp)":name="Offline Storage";attrs["Mp"]=str(r)
    elif name.startswith("Camera ("):attrs["Type"]=name.split("(")[1][:-1].title();name="Camera"
    elif name.startswith(("Microwave dish (","Satellite dish (")):
        prefix,typ=name.split(" (");name=prefix.title()
        attrs["Type"]={"fixed":"Fixed-base","standard portable":"Standard portable","large portable":"Large portable"}[typ[:-1]]
    elif name.endswith(" scanner"):
        attrs["Type"]={"Fingerprint scanner":"Fingerprint","Palmprint scanner":"Palmprint","Retinal scanner":"Retinal","Text/picture scanner":"Picture"}[name]
        attrs["Rating"]=str(r);name="Scanner"
    elif name in ("Signal locator","AOD signal locator"):
        attrs.update(Type="AOD" if name.startswith("AOD") else "Standard",Rating=str(r));name="Signal Locator"
    elif name.startswith("Touchpad"):
        if "mouse" in name:attrs["Mouse"]="Yes"
        if "trackball" in name:attrs["Trackball"]="Yes"
        name="Touchpad"
    elif name in ("Temporary satellite dish electronics","Plastic webbing","Spray polymer"):
        name={"Temporary satellite dish electronics":"Temp. Sat. Dish (Electronics)","Plastic webbing":"Temp. Sat. Dish (Plastic webbing)","Spray polymer":"Temp. Sat. Dish (Spray polymer)"}[name]
    elif name=="Passkey reader (blank)":name="Passkey Reader"
    elif name in ("Credstick reader","Simlink","Transceiver","Vid-link transmitter"):
        attrs["Rating"]=str(r);name=name.title()
    else:name=name.title()
    attrs.update(itemid=name,cost=str(int(q.price.to_integral_value(rounding=ROUND_HALF_UP))),Availability=q.availability,
        Street_Index=str(q.street_index if q.street_index is not None else 0),LegalityCode=q.legality)
    return ET.Element("SRItem",attrs)
