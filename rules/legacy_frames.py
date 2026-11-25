"""Convert original standalone frame, agent and IC construct records.
Missing skill and host statistics are supplied explicitly, never inferred
from a record's old price. Invalid legacy builds remain in the source XML.
"""
from dataclasses import dataclass
from rules.legacy import read_root
from rules.legacy_groups import program,ALIASES,RATED
from rules.frame_project import FrameProject,Payload

@dataclass(frozen=True)
class Record:
    group:int
    index:int
    name:str
    kind:str
    rating:int

KINDS={"Dumb Frame":"Dumb","Smart Frame":"Smart","Dumb frame":"Dumb",
       "Smart frame":"Smart","Dumb":"Dumb","Smart":"Smart","Agent":"Agent","IC Construct":"IC construct"}

def records(path):
    root=read_root(path)
    result=[]
    for i,group in enumerate(root):
        if group.tag!="SRItems":continue
        for j,node in enumerate(group):
            if node.tag=="program" and node.get("itemid") in KINDS:
                result.append(Record(i,j,node.get("name") or node.get("itemid"),
                    KINDS[node.get("itemid")],int(node.get("Rating","0"))))
    return tuple(result)

def convert_frame(path,group,index,skill,host_security=0,host_color="Blue",extra_dice=None,payload=None):
    root=read_root(path)
    if any(type(x) is not int or x<0 for x in (group,index)) or group>=len(root) or root[group].tag!="SRItems" or index>=len(root[group]):
        raise ValueError("Invalid legacy frame record")
    node=root[group][index]
    if node.tag!="program" or node.get("itemid") not in KINDS:
        raise ValueError("Not a supported legacy frame")
    kind=KINDS[node.get("itemid")]
    rating=int(node.get("Rating","0"))
    core=node.find("core")
    loaded=node.find("loaded-programs")
    programs=[]
    warnings=[]
    for child in loaded if loaded is not None else ():
        p=program(child)
        programs.append(Payload(p.name,p.rating,p.options))
        if p.details or p.label or p.packaging!="source_and_object":
            warnings.append("Payload descriptive or packaging information remains in original XML: "+p.name)
    options=[]
    for child in node:
        if child.tag in ("core","loaded-programs"):continue
        key=ALIASES.get(child.tag,child.tag)
        options.append((key,int(child.get("Rating","0")) if key in RATED else None))
        if any(k!="Rating" for k in child.attrib):
            warnings.append("Core option descriptions remain in original XML: "+key)
    name=node.get("name") or node.get("itemid")
    if kind=="IC construct":
        if host_security<1:
            raise ValueError("Supply original host security value and color")
        project=FrameProject(name,kind,rating,skill,programs=tuple(programs),core_options=tuple(options),
            host_security=host_security,host_color=host_color)
    else:
        if core is None:raise ValueError("Missing legacy core attributes")
        persona=tuple(int(core.get(k,"0")) for k in ("Bod","Evasion","Masking","Sensor"))
        pilot=int(core.get("Pilot","0"))
        if extra_dice is None:
            if kind!="Dumb":
                raise ValueError("Supply extra initiative dice for the original core")
            extra_dice=0
        if payload is None:
            payload=sum(p.rating for p in programs)
            warnings.append("Payload capacity set to the sum of loaded ratings; adjust if original reserved additional points.")
        project=FrameProject(name,kind,rating,skill,persona,pilot,extra_dice,payload,
            tuple(programs),tuple(options))
    project.calculate()
    warnings.append("All sizes and prices are recalculated. Original XML is unchanged.")
    return project,tuple(warnings)
