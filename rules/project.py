"""Complete native deck project with inventory; reads version-1 deck files."""
from dataclasses import dataclass,asdict
from decimal import Decimal
from pathlib import Path
import json
from rules.documents import encode,decode
from rules.inventory import Program,Accessory,inventory
from rules.hardware import Hardware
from rules.legacy_archive import LegacyArchive

@dataclass(frozen=True)
class Project:
    name:str
    deck:object
    programs:tuple=()
    accessories:tuple=()
    reality_filter_active:bool=False
    hardware:tuple[Hardware,...]=()
    legacy_archives:tuple[LegacyArchive,...]=()

    def totals(self):
        if type(self.reality_filter_active) is not bool:
            raise ValueError("Invalid reality-filter state")
        return inventory(self.deck,self.programs,self.accessories,self.reality_filter_active,self.hardware)

def dumps(project):
    project.totals()
    for a in project.legacy_archives:a.bytes()
    obj=json.loads(encode(project.name,project.deck))
    obj.update(version=2,programs=[asdict(p) for p in project.programs],
        accessories=[{**asdict(a),"unit_cost":str(a.unit_cost)} for a in project.accessories],
        reality_filter_active=project.reality_filter_active,hardware=[asdict(h) for h in project.hardware],legacy_archives=[asdict(a) for a in project.legacy_archives])
    return json.dumps(obj,indent=2)

def loads(text):
    obj=json.loads(text)
    if not isinstance(obj,dict) or obj.get("format")!="CCOC-v2" or obj.get("version") not in (1,2):
        raise ValueError("Unsupported project format")
    version=obj["version"]
    name,deck=decode(json.dumps({**obj,"version":1}))
    if version==1: return Project(name,deck)
    programs=tuple(Program(**{**p,"options":tuple(tuple(x) for x in p.get("options",()))}) for p in obj["programs"])
    accessories=tuple(Accessory(**{**a,"unit_cost":Decimal(str(a["unit_cost"]))}) for a in obj["accessories"])
    p=Project(name,deck,programs,accessories,obj["reality_filter_active"],tuple(Hardware(**h) for h in obj.get("hardware",())),tuple(LegacyArchive(**a) for a in obj.get("legacy_archives",())))
    p.totals()
    for a in p.legacy_archives:a.bytes()
    return p

def save_project(path,project):
    path=Path(path)
    tmp=path.with_name(path.name+".tmp")
    tmp.write_text(dumps(project),encoding="utf-8")
    tmp.replace(path)

def load_project(path):
    return loads(Path(path).read_text(encoding="utf-8-sig"))

def summary(project):
    r=project.totals()
    return "\n".join([f"Storage: {r.storage_used}/{project.deck.storage} Mp",
        f"Active: {r.active_used}/{project.deck.active} Mp",
        f"FUPs: {r.ports_used}/{project.deck.persona.mpcp+project.deck.extra_ports}",
        f"Software: {r.software_cost:,.2f} nuyen | Equipment: {r.equipment_cost:,.2f} nuyen",
        f"Additional hardware: {r.hardware_cost:,.2f} nuyen",
        f"Total deck and inventory: {r.total:,.2f} nuyen",
        *["WARNING: "+w for w in r.warnings],
        "Programs:",*[f"{p.name} {p.rating} ({p.metrics()[0]} Mp; stored={p.stored}, active={p.active}; options={p.options})" for p in project.programs],
        "Accessories:",*[f"{a.quantity} × {a.name} @ {a.unit_cost} nuyen" for a in project.accessories],
        "Hardware:",*[f"{h.kind.title()} rating {h.rating}: {h.quote(project.deck.persona.mpcp):,.2f} nuyen" for h in project.hardware]])
