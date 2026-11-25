"""Export a standard custom cyberterminal in the original CCOC XML shape.
This is an interoperability snapshot, not a replacement for the native
project. Legacy software may recalculate the saved costs differently.
"""
from xml.etree import ElementTree as ET
from pathlib import Path
from decimal import Decimal,ROUND_HALF_UP
from rules.utilities import UTILITIES,WORMS
from rules.ic import MULTIPLIERS
from rules.legacy_groups import ALIASES,RATED
from rules.program_design import design_utility
from rules.worm_design import design_worm
from rules.ic_design import design_ic
from rules.program_market import offer
from rules.custom import SOFTWARE_MULTIPLIERS
from rules.pricing import cold_asist_rating
from rules.peripherals import active_memory,storage_memory,io_speed,ras_override,additional_ports,wired_interface

def export_deck(project,include_programs=False):
    d=project.deck
    if d.stock_model:
        raise ValueError("Legacy export supports standard custom builds, not fixed stock purchases")
    q=d.calculate()
    p=d.persona;m=p.mpcp
    k=SOFTWARE_MULTIPLIERS[min(m,10)]
    root=ET.Element("paydata")
    deck=ET.SubElement(root,"cyberterminal",{"name":project.name,"cost":str(q.total+project.metadata.icon_cost(d))})
    def add(tag,cost,rating=None,**attrs):
        values={"cost":str(cost)}
        if rating is not None:values["rating"]=str(rating)
        values.update(attrs)
        ET.SubElement(deck,tag,values)
    def software(hw,sw,extra=0):
        return m*m*(hw+k*sw)+extra
    add("mpcp",software(8,m),m)
    for tag,hw,r in (("bod",1,p.bod),("evasion",2,p.evasion),("masking",3 if d.sass else 2,p.masking),("sensor",1,p.sensor)):
        if r:
            attrs={"SASS":project.metadata.sass_systems} if tag=="masking" and d.sass and project.metadata.sass_systems else {}
            add(tag,software(hw,r),r,**attrs)
    if project.metadata.icon_rating:
        add("icon",project.metadata.icon_cost(d),project.metadata.icon_rating)
    add("ASIST",software(2 if d.hot else 1,m if d.hot else cold_asist_rating(m)),"Hot" if d.hot else "Cold")
    add("IO_speed",io_speed(d.io),d.io)
    if d.hardening:add("hardening",software(8,d.hardening),d.hardening)
    if d.iccm:add("ICCM",software(4,m,1000))
    if d.reality_filter:add("reality_filter",software(8,m),user=project.metadata.reality_user,metaphor=project.metadata.reality_metaphor)
    if d.response:add("response_increase",software(d.response*2,m),d.response)
    if d.ras:add("RAS_override",ras_override(m))
    add("active_memory",active_memory(d.active),d.active)
    if d.storage:add("storage_memory",storage_memory(d.storage),d.storage)
    add("matrix_interface",wired_interface(d.cable_cost))
    if d.extra_ports:add("additional_FUPs",additional_ports(d.extra_ports),d.extra_ports)
    warnings=["Export omits accessory inventory, archived XML and separate hardware. Save native project to retain everything.",
        "Older CCOC versions may recalculate prices using their original formulas."]
    if d.sass and not project.metadata.sass_systems:
        warnings.append("SASS is enabled without a named system; old CCOC cannot preserve that state.")

    if include_programs:
        groups={}
        for item in project.programs:
            try:
                node,group=export_program(item)
            except ValueError as exc:
                warnings.append(f"{item.name}: omitted ({exc})")
                continue
            if group not in groups:
                groups[group]=ET.SubElement(root,"SRItems",{"name":group,"NameExtension":"Untitled","cost":"0"})
            g=groups[group]
            g.append(node)
            g.set("cost",str(int(g.get("cost"))+int(node.get("cost"))))
            if item.active or not item.stored:
                warnings.append(f"{item.name}: legacy format cannot record active/stored state.")
    elif project.programs:
        warnings.append("Program inventory omitted; enable program export to include supported records.")
    data=ET.SubElement(root,"datatrail")
    ET.SubElement(data,"generator").text="CCOC-v2"
    ET.SubElement(data,"version").text="0.9"
    ET.SubElement(data,"homepage").text="https://github.com/RHabenicht/CCOC-v2"
    return ET.tostring(root,encoding="utf-8",xml_declaration=True),tuple(warnings)

def save_legacy(path,project,include_programs=False):
    raw,warnings=export_deck(project,include_programs)
    with Path(path).open("xb") as f:
        f.write(raw)
    return warnings

def export_program(item):
    size,price=item.metrics()
    if item.name in UTILITIES:
        kind,group="utility","Utilities"
        d=design_utility(item.name,item.rating,item.options)
        market=offer(item.rating,UTILITIES[item.name])
        availability=f"{market.availability}/{market.days} days"
        index=market.street_index
    elif item.name in WORMS:
        kind,group="worm","Worms"
        d=design_worm(item.name,item.rating,item.options)
        market=offer(item.rating,WORMS[item.name])
        availability=f"{d.availability}/{d.days} days"
        index=market.street_index
    elif item.name in MULTIPLIERS:
        kind,group="IC","Intrusion Countermeasures"
        d=design_ic(item.name,item.rating,item.options)
        market=offer(item.rating,MULTIPLIERS[item.name])
        availability=f"{d.availability}/{d.days} days"
        index=market.street_index
    else:
        raise ValueError("Unsupported program category")
    packaging={"source_and_object":"Source-code","occ":"OCC","source_and_occ":"Source + OCC"}
    if item.packaging not in packaging:
        raise ValueError("Object-only packaging has no verified original XML representation")
    node=ET.Element("program",{"itemid":item.name,"type":kind,"Rating":str(item.rating),
        "Size":str(size),"cost":str(int(price.to_integral_value(rounding=ROUND_HALF_UP))),
        "Availability":availability,"Street_Index":str(index),"Packaging":packaging[item.packaging]})
    if item.label:node.set("name",item.label)
    tags={v:k for k,v in ALIASES.items()}
    children={}
    for name,rating in item.options:
        child=ET.SubElement(node,tags.get(name,name))
        children[name]=child
        if rating is not None:child.set("Rating",str(rating))
    for name,value in item.details:
        option,sep,key=name.partition(".")
        if not sep or not key or not option:
            raise ValueError("Invalid descriptive option key")
        if option not in children:
            if option not in ("Effect","Psychotropy"):
                raise ValueError("Description refers to absent option")
            children[option]=ET.SubElement(node,option)
        if key=="Rating" and option in RATED:
            raise ValueError("Description conflicts with rated option")
        children[option].set(key,value)
    return node,group
