"""Character skills and construction tools for SR3 and Matrix.
Defaulting uses the appropriate substitute skill/attribute supplied by the
player; a profile does not infer a legal default path.
"""
from dataclasses import dataclass,field,asdict
import json
from pathlib import Path

SKILLS=("Computer (Programming)","Cyberterminal Design","Computer B/R",
        "Computer (Cybernetics)","Electronics B/R","Defensive Utility Design",
        "Offensive Utility Design","Special Utility Design","Operational Utility Design",
        "Cyberterminal Code Design","White IC Design","Gray IC Design","Black IC Design",
        "Trace IC Design","Frame Core Design","IC Construct Design","Worm Design")
DEFAULTS={"trained":0,"skill":2,"attribute":4}

@dataclass(frozen=True)
class Skill:
    dice:int=0
    default:str="trained"
    def modifier(self):
        if type(self.dice) is not int or self.dice<0 or self.default not in DEFAULTS:
            raise ValueError("Invalid skill profile")
        return DEFAULTS[self.default]

@dataclass(frozen=True)
class Character:
    name:str="Unnamed"
    skills:dict=field(default_factory=dict)
    encoder:int=0
    computer_active:int=0
    computer_storage:int=0
    suite:int=0
    host_color:str=""
    host_security:int=0
    microtronics:str="None"
    biotech:str="None"
    def validate(self):
        if not isinstance(self.name,str) or not self.name.strip():
            raise ValueError("Character name required")
        if not set(self.skills).issubset(SKILLS):
            raise ValueError("Unknown skill")
        for s in self.skills.values():
            if not isinstance(s,Skill): raise ValueError("Invalid skill")
            s.modifier()
        for n in (self.encoder,self.computer_active,self.computer_storage,self.suite,self.host_security):
            if type(n) is not int or n<0: raise ValueError("Invalid tool rating")
        if self.encoder>8: raise ValueError("Encoder rating above published maximum")
        if self.host_color not in ("","Blue","Green","Orange","Red") or bool(self.host_color)!=bool(self.host_security):
            raise ValueError("Host color and security must be supplied together")
        for n in (self.microtronics,self.biotech):
            if n not in ("None","Kit","Shop","Facility"): raise ValueError("Unknown tool level")
        return self
    def skill(self,name):
        return self.skills.get(name,Skill())

def encode(character):
    character.validate()
    return json.dumps({"format":"CCOC-character","version":1,"character":asdict(character)},indent=2)

def decode(text):
    obj=json.loads(text)
    if obj.get("format")!="CCOC-character" or obj.get("version")!=1:
        raise ValueError("Unsupported character format")
    data=dict(obj["character"])
    data["skills"]={n:Skill(**s) for n,s in data.get("skills",{}).items()}
    return Character(**data).validate()

def save(path,character):
    path=Path(path); tmp=path.with_name(path.name+".tmp")
    tmp.write_text(encode(character),encoding="utf-8")
    tmp.replace(path)

def load(path):
    return decode(Path(path).read_text(encoding="utf-8-sig"))

def tool_bonus(required,available):
    levels=("None","Kit","Shop","Facility")
    if required not in levels[1:] or available not in levels:
        raise ValueError("Invalid tool category")
    if levels.index(available)<levels.index(required):
        raise ValueError("Required tools unavailable")
    return {("Kit","Shop"):-1,("Kit","Facility"):-3,("Shop","Facility"):-1}.get((required,available),0)
