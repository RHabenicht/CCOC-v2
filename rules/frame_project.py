"""Versioned standalone frame, agent and construct project documents."""
from dataclasses import dataclass,asdict
from pathlib import Path
import json
from rules.frames import frame,construct
from rules.program_design import design_utility

@dataclass(frozen=True)
class Payload:
    name:str
    rating:int
    options:tuple=()

@dataclass(frozen=True)
class FrameProject:
    name:str
    kind:str
    core:int
    skill:int
    persona:tuple=(0,0,0,0)
    pilot:int=0
    extra_dice:int=0
    payload:int=0
    programs:tuple=()
    core_options:tuple=()
    host_security:int=0
    host_color:str="Blue"

    def calculate(self):
        if not isinstance(self.name,str) or not self.name.strip():
            raise ValueError("A project name is required")
        if self.kind=="IC construct":
            if any(p.options for p in self.programs):
                raise ValueError("Individual IC payload programs cannot have options")
            return construct(self.core,self.skill,self.host_security,self.host_color,
                [(p.name,p.rating) for p in self.programs],self.core_options)
        return frame(self.kind,self.core,self.skill,self.persona,self.pilot,self.extra_dice,self.payload,
            [design_utility(p.name,p.rating,p.options) for p in self.programs],self.core_options)

def dumps(p):
    p.calculate()
    return json.dumps({"format":"CCOC-frame","version":1,"project":asdict(p)},indent=2)

def loads(text):
    obj=json.loads(text)
    if not isinstance(obj,dict) or obj.get("format")!="CCOC-frame" or obj.get("version")!=1:
        raise ValueError("Unsupported frame project")
    d=dict(obj["project"])
    d["persona"]=tuple(d["persona"])
    d["core_options"]=tuple(tuple(x) for x in d["core_options"])
    d["programs"]=tuple(Payload(p["name"],p["rating"],tuple(tuple(x) for x in p["options"])) for p in d["programs"])
    p=FrameProject(**d)
    p.calculate()
    return p

def save(path,p):
    path=Path(path); tmp=path.with_name(path.name+".tmp")
    tmp.write_text(dumps(p),encoding="utf-8")
    tmp.replace(path)

def load(path):
    return loads(Path(path).read_text(encoding="utf-8-sig"))

def parse_options(text):
    result=[]
    for part in text.split(","):
        if part.strip():
            key,sep,value=part.strip().partition("=")
            result.append((key.strip(),int(value) if sep else None))
    return tuple(result)

def parse_payload(text):
    # e.g. Browse=5[Optimization], or Attack-M=4[Stealth=2, Targeting]
    result=[]
    for item in text.split(";"):
        item=item.strip()
        if not item: continue
        main,sep,opts=item.partition("[")
        if sep and not opts.endswith("]"):
            raise ValueError("Unclosed payload options")
        name,rating=main.strip().split("=",1)
        result.append(Payload(name.strip(),int(rating),parse_options(opts[:-1]) if sep else ()))
    return tuple(result)

def format_options(options):
    return ", ".join(n if r is None else f"{n}={r}" for n,r in options)

def format_payload(programs):
    return "; ".join(f"{p.name}={p.rating}"+("["+format_options(p.options)+"]" if p.options else "") for p in programs)
