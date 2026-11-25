"""Export a standard custom cyberterminal in the original CCOC XML shape.
This is an interoperability snapshot, not a replacement for the native
project. Legacy software may recalculate the saved costs differently.
"""
from xml.etree import ElementTree as ET
from pathlib import Path
from rules.custom import SOFTWARE_MULTIPLIERS
from rules.pricing import cold_asist_rating
from rules.peripherals import active_memory,storage_memory,io_speed,ras_override,additional_ports,wired_interface

def export_deck(project):
    d=project.deck
    if d.stock_model:
        raise ValueError("Legacy export supports standard custom builds, not fixed stock purchases")
    q=d.calculate()
    p=d.persona;m=p.mpcp
    k=SOFTWARE_MULTIPLIERS[min(m,10)]
    root=ET.Element("paydata")
    deck=ET.SubElement(root,"cyberterminal",{"name":project.name,"cost":str(q.total)})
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
    warnings=["Export contains only the standard cyberterminal, not program or accessory inventory, archived XML, or separate hardware. Save native project to retain everything.",
        "Older CCOC versions may recalculate prices using their original formulas."]
    if d.sass and not project.metadata.sass_systems:
        warnings.append("SASS is enabled without a named system; old CCOC cannot preserve that state.")
    if project.metadata.icon_rating:
        warnings.append("Custom icon omitted because its separate acquisition cost is not recorded.")
    data=ET.SubElement(root,"datatrail")
    ET.SubElement(data,"generator").text="CCOC-v2"
    ET.SubElement(data,"version").text="0.9"
    ET.SubElement(data,"homepage").text="https://github.com/RHabenicht/CCOC-v2"
    return ET.tostring(root,encoding="utf-8",xml_declaration=True),tuple(warnings)

def save_legacy(path,project):
    raw,warnings=export_deck(project)
    with Path(path).open("xb") as f:
        f.write(raw)
    return warnings
