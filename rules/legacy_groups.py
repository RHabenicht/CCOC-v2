"""Convert independently selected original CCOC inventory groups.

Legacy groups are not explicitly associated with a cyberterminal. Do not
attach any group automatically. Unsupported or invalid records are retained
in the original XML; conversion returns a per-record warning.
"""
from dataclasses import dataclass
from decimal import Decimal
from rules.legacy import read_root
from rules.inventory import Program,Accessory
from rules.equipment import CATALOG
from rules.utilities import UTILITIES,WORMS
from rules.ic import MULTIPLIERS

@dataclass(frozen=True)
class Group:
    index:int
    name:str
    count:int

def groups(path):
    return tuple(Group(i,n.get("name","Unnamed"),len(n)) for i,n in enumerate(read_root(path)) if n.tag=="SRItems")

@dataclass(frozen=True)
class Conversion:
    programs:tuple[Program,...]
    accessories:tuple[Accessory,...]
    warnings:tuple[str,...]

RATED={"Area","Bug-ridden","Crashguard","DINAB","Noise","Sneak","Stealth","Expert Defense","Expert Offense","Trap"}
ALIASES={"Bug-Ridden":"Bug-ridden","One-Shot":"One-shot","Party-Cluster":"Party Cluster","Expert-Offense":"Expert Offense","Expert-Defense":"Expert Defense","Cascading":"Cascading IC"}
PACKAGING={"":"source_and_object","Source-code":"source_and_object","OCC":"occ","Source + OCC":"source_and_occ"}

def program(node):
    name=node.get("itemid","")
    if node.get("type","").lower() not in ("utility","worm","ic") or name not in UTILITIES and name not in WORMS and name not in MULTIPLIERS:
        raise ValueError("Unsupported program category or name")
    options=[]
    details=[]
    for child in node:
        opt=ALIASES.get(child.tag,child.tag)
        for key,value in child.attrib.items():
            if key!="Rating" or opt not in RATED:
                details.append((opt+"."+key,value))
        if opt in ("Effect","Psychotropy"):
            continue
        options.append((opt,int(child.get("Rating","0")) if opt in RATED else None))
    pack=node.get("Packaging","")
    if pack not in PACKAGING:
        raise ValueError("Unknown program packaging")
    p=Program(name,int(node.get("Rating","0")),tuple(options),True,False,node.get("name",""),PACKAGING[pack],tuple(details))
    p.metrics()
    return p

def accessory(node):
    name=node.get("itemid","")
    typ=node.get("Type","").lower()
    r=int(node.get("Rating","0"))
    aliases={k.lower():k for k in CATALOG}
    key=aliases.get(name.lower())
    if name=="Casing":
        key="Casing (barrier rating)"; r=int(node.get("Barrier","0"))
    elif name=="Fiberoptic Cable":
        key="Fiberoptic cable (m)"; r=int(node.get("Length","0"))
    elif name=="Offline Storage":
        key="Offline storage (Mp)"; r=int(node.get("Mp","0"))
    elif name=="Passkey Reader":
        key="Passkey reader (blank)"
    elif name=="Camera":
        key={"trideo":"Camera (trideo)","video":"Camera (video)"}.get(typ)
    elif name in ("Satellite Dish","Microwave Dish"):
        suffix={"standard portable":"standard portable","large portable":"large portable","fixed-base":"fixed","fixed":"fixed"}.get(typ)
        key=name.capitalize()+" ("+suffix+")" if suffix else None
    elif name=="Scanner":
        key={"fingerprint":"Fingerprint scanner","finger/thumbprint":"Fingerprint scanner","palmprint":"Palmprint scanner","retinal":"Retinal scanner","text/picture":"Text/picture scanner","picture":"Text/picture scanner"}.get(typ)
    elif name=="Signal Locator":
        key={"standard":"Signal locator","aod":"AOD signal locator"}.get(typ)
    elif name=="Touchpad":
        mouse=node.get("Mouse")=="Yes"; ball=node.get("Trackball")=="Yes"
        if mouse and ball: raise ValueError("Dual touchpad adapter requires manual review")
        key="Touchpad with mouse adapter" if mouse else "Touchpad with trackball adapter" if ball else "Touchpad"
    elif name.startswith("Temp. Sat. Dish"):
        key={"Temp. Sat. Dish (Electronics)":"Temporary satellite dish electronics","Temp. Sat. Dish (Plastic webbing)":"Plastic webbing","Temp. Sat. Dish (Spray polymer)":"Spray polymer"}.get(name)
    if not key or key not in CATALOG:
        raise ValueError("Unsupported accessory")
    entry=CATALOG[key]
    chosen=node.get("cost") if entry.maximum_price is not None else None
    cost=entry.cost(r,chosen)
    # Imported equipment is an inventory holding, not automatically fitted.
    return Accessory(key,cost,1,0,False,r)

def convert(path,indices):
    root=read_root(path)
    indices=tuple(indices)
    if len(indices)!=len(set(indices)):
        raise ValueError("Duplicate group selection")
    programs=[]; accessories=[]; warnings=[]
    for i in indices:
        if type(i) is not int or not 0<=i<len(root) or root[i].tag!="SRItems":
            raise ValueError("Invalid legacy group index")
        for node in root[i]:
            label=node.get("itemid",node.tag)
            try:
                if node.tag=="program":
                    p=program(node); programs.append(p)
                    cost=p.metrics()[1]
                    if p.details:
                        warnings.append(f"{label}: descriptive option metadata retained; GM adjudicates its game effects.")
                elif node.tag=="SRItem":
                    a=accessory(node); accessories.append(a); cost=a.unit_cost
                else:
                    raise ValueError("Unsupported record")
                if node.get("cost"):
                    try:
                        old=Decimal(node.get("cost"))
                        if not old.is_finite() or old!=cost:
                            warnings.append(f"{label}: recalculated price differs from legacy price")
                    except ArithmeticError:
                        warnings.append(f"{label}: invalid saved price; recalculated price used")
            except (ValueError,TypeError,KeyError,ArithmeticError) as e:
                warnings.append(f"{label}: not converted ({e}); retained in original XML")
    return Conversion(tuple(programs),tuple(accessories),tuple(warnings))
