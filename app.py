"""CCOC-v2 preview desktop interface (Python 3.12 / Tk)."""
import tkinter as tk
from tkinter import ttk, filedialog, messagebox, simpledialog
from dataclasses import asdict,replace
from pathlib import Path
from rules.persona import Persona
from rules.custom import CustomDeck
from rules.stock import STOCK,TERMINALS,stock_config
from rules.utilities import UTILITIES,WORMS
from rules.ic import MULTIPLIERS
from rules.program_market import offer
from rules.documents import save,load,legacy_inspect,deck_sheet
from rules.legacy import standard_decks,import_deck
from rules.project import Project,save_project,load_project,summary
from rules.inventory import Program,Accessory
from rules.equipment import CATALOG
from rules.hardware import Hardware,transmission
from rules.legacy_archive import archive,restore
from rules.deck_metadata import DeckMetadata
from decimal import Decimal
from desktop_theme import Workspace

class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("CCOC-v2 — Shadowrun Third Edition (development preview)")
        width=min(1260,max(880,self.winfo_screenwidth()-70))
        height=min(840,max(620,self.winfo_screenheight()-120))
        self.geometry(f"{width}x{height}")
        self.minsize(880,620)
        self.workspace=Workspace(self)
        self.tabs=self.workspace.tabs
        self.programs=[]
        self.accessories=[]
        self.hardware=[]
        self.legacy_archives=[]
        self.metadata=DeckMetadata()
        self.filter_active=tk.BooleanVar(value=False)
        self.deck_tab()
        self.inventory_tab()
        self.stock_tab()
        self.equipment_tab()
        self.hardware_tab()
        self.construction_tab()
        self.deck_build_tab()
        self.assembly_tab()
        self.implant_tab()
        self.program_tab()
        self.design_tab()
        self.programming_tools_tab()
        self.quality_tab()
        self.frame_tab()
        self.ic_tab()
        self.upgrade_tab()
        self.character_tab()
        self.roll_tab()
        self.legacy_archive_tab()
        self.workspace.finish(self.save_file,self.load_file)
        menu=tk.Menu(self)
        help_menu=tk.Menu(menu,tearoff=False)
        help_menu.add_command(label="About CCOC-v2",command=self.about)
        menu.add_cascade(label="Help",menu=help_menu)
        self.configure(menu=menu)
        self.status=tk.StringVar(value="Development preview  |  Matrix expanded rules  |  Local project files")
        ttk.Label(self.workspace.main,textvariable=self.status,style="Muted.TLabel",wraplength=900,padding=(0,6)).pack(fill="x")

    def about(self):
        messagebox.showinfo("About CCOC-v2",
            "CCOC-v2 | Shadowrun Third Edition\n\n"
            "Updated and maintained by RHabenicht.\n"
            "Original CCOC: cgrushko and venndigram.\n"
            "Original source and MPL 1.1 notices preserved.\n\n"
            "https://github.com/RHabenicht/CCOC-v2",parent=self)

    def deck_tab(self):
        tab=self.workspace.page("Custom order")
        self.vars={}
        self.vars["stock_model"]=tk.StringVar(value="")
        self.metrics={k:tk.StringVar(value="—") for k in ("total","hardware","software","other")}
        cards=ttk.Frame(tab)
        cards.grid(row=0,column=0,columnspan=2,sticky="ew",pady=(0,15))
        for i,(key,label) in enumerate((("total","PROJECT TOTAL"),("hardware","HARDWARE"),("software","BUILT-IN SOFTWARE"),("other","OTHER / INVENTORY"))):
            cards.columnconfigure(i,weight=1,uniform="metrics")
            card=ttk.Frame(cards,style="Panel.TFrame",padding=(14,11))
            card.grid(row=0,column=i,sticky="nsew",padx=(0,8 if i<3 else 0))
            ttk.Label(card,text=label,style="MetricName.TLabel").pack(anchor="w")
            ttk.Label(card,textvariable=self.metrics[key],style="Metric.TLabel").pack(anchor="w",pady=(4,0))
        identity=ttk.Frame(tab)
        identity.grid(row=1,column=0,columnspan=2,sticky="ew",pady=(0,10))
        self.vars["name"]=tk.StringVar(value="Untitled")
        ttk.Label(identity,text="Deck name").pack(side="left",padx=(0,10))
        ttk.Entry(identity,textvariable=self.vars["name"],width=30).pack(side="left",fill="x",expand=True)
        ttk.Label(identity,textvariable=self.vars["stock_model"],style="Muted.TLabel").pack(side="left",padx=10)
        ttk.Button(identity,text="Convert to custom",command=self.convert_stock).pack(side="right")
        groups=(
            ("Persona & core",(("mpcp","MPCP",8),("bod","Bod",6),("evasion","Evasion",6),("masking","Masking",6),("sensor","Sensor",6))),
            ("Memory & hardware",(("active","Active memory (Mp)",1000),("storage","Storage memory (Mp)",1500),("io","I/O speed",480),("hardening","Hardening",4),("response","Response Increase",2),("extra_ports","Additional FUPs",0),("cable_cost","Cable and spooler cost",53)))
        )
        for i,(title,specs) in enumerate(groups):
            panel=ttk.LabelFrame(tab,text=title,padding=(13,10))
            panel.grid(row=2,column=i,sticky="nsew",padx=(0,8) if i==0 else (8,0),pady=(0,12))
            panel.columnconfigure(1,weight=1)
            for row,(key,label,default) in enumerate(specs):
                self.vars[key]=tk.StringVar(value=str(default))
                ttk.Label(panel,text=label).grid(row=row,column=0,sticky="w",padx=(0,15),pady=3)
                ttk.Entry(panel,textvariable=self.vars[key],width=12).grid(row=row,column=1,sticky="ew",pady=3)
        features=ttk.LabelFrame(tab,text="Installed features",padding=(10,8))
        features.grid(row=3,column=0,columnspan=2,sticky="ew",pady=(0,12))
        for i,(key,label,default) in enumerate((("hot","Hot ASIST",True),("iccm","ICCM",True),("reality_filter","Reality filter",False),("ras","RAS override",True),("sass","SASS",False))):
            self.vars[key]=tk.BooleanVar(value=default)
            ttk.Checkbutton(features,text=label,variable=self.vars[key]).pack(side="left",padx=6)
        buttons=ttk.Frame(tab)
        buttons.grid(row=4,column=0,columnspan=2,sticky="ew",pady=(0,10))
        for label,command in (("Calculate",self.calculate),("Details",self.edit_metadata),("Inspect XML",self.inspect),("Import legacy deck",self.import_legacy),("Export sheet",self.export)):
            ttk.Button(buttons,text=label,command=command,style="Primary.TButton" if label=="Calculate" else "TButton").pack(side="left",padx=(0,7))
        ttk.Label(tab,text="Configuration report",style="Eyebrow.TLabel").grid(row=5,column=0,columnspan=2,sticky="w",pady=(3,6))
        self.result=tk.Text(tab,height=12,wrap="word")
        self.result.grid(row=6,column=0,columnspan=2,sticky="nsew")
        tab.columnconfigure(0,weight=1,uniform="deck")
        tab.columnconfigure(1,weight=1,uniform="deck")
        tab.rowconfigure(6,weight=1)
        self.calculate()

    def edit_metadata(self):
        dialog=tk.Toplevel(self)
        dialog.title("Deck details")
        dialog.transient(self)
        dialog.grab_set()
        panel=ttk.Frame(dialog,padding=18)
        panel.pack(fill="both",expand=True)
        fields={}
        for row,(key,label) in enumerate((("icon_rating","Custom icon rating (0 = default)"),("sass_systems","SASS systems"),("reality_user","Reality-filter user"),("reality_metaphor","Reality-filter metaphor"))):
            fields[key]=tk.StringVar(value=str(getattr(self.metadata,key)))
            ttk.Label(panel,text=label).grid(row=row,column=0,sticky="w",padx=(0,12),pady=5)
            ttk.Entry(panel,textvariable=fields[key],width=36).grid(row=row,column=1,sticky="ew",pady=5)
        ttk.Label(panel,text="Descriptions are preserved in native files. A selected custom icon adds the price of a purchased installed object-code chip.",style="Muted.TLabel",wraplength=430).grid(row=4,column=0,columnspan=2,sticky="w",pady=8)
        def apply():
            try:
                m=DeckMetadata(int(fields["icon_rating"].get()),fields["sass_systems"].get(),fields["reality_user"].get(),fields["reality_metaphor"].get())
                m.warnings(self.current()[1])
                self.metadata=m
                self.calculate()
                dialog.destroy()
            except (ValueError,TypeError) as e:messagebox.showerror("Deck details",str(e),parent=dialog)
        ttk.Button(panel,text="Save details",style="Primary.TButton",command=apply).grid(row=5,column=1,sticky="e")
        ttk.Button(panel,text="Cancel",command=dialog.destroy).grid(row=5,column=0,sticky="w")
        dialog.bind("<Escape>",lambda e:dialog.destroy())

    def convert_stock(self):
        self.vars["stock_model"].set("")
        self.calculate()

    def select_stock(self,model):
        d=stock_config(model)
        if not messagebox.askyesno("Use stock model",f"Replace the current deck configuration with {model}? Inventory is retained."):
            return
        values=asdict(d)
        values.update(values.pop("persona"))
        values["name"]=model
        for k,v in values.items():
            self.vars[k].set(v)
        self.filter_active.set(False)
        self.metadata=DeckMetadata()
        self.refresh_hardware()
        self.tabs.select(0)

    def current(self):
        v=self.vars
        n=lambda k:int(v[k].get())
        p=Persona(*(n(k) for k in ("mpcp","bod","evasion","masking","sensor")))
        d=CustomDeck(p,*(n(k) for k in ("active","storage","io","hardening","response")),
            *(v[k].get() for k in ("hot","iccm","reality_filter","ras")),n("extra_ports"),n("cable_cost"),v["sass"].get(),v["stock_model"].get())
        return v["name"].get(),d

    def show_result(self,value):
        self.result.configure(state="normal")
        self.result.delete("1.0","end")
        self.result.insert("1.0",value)
        self.result.configure(state="disabled")

    def calculate(self):
        try:
            project=self.project()
            quote=project.deck.calculate()
            total=project.totals().total
            values={"total":total,"hardware":quote.hardware,"software":quote.software,
                    "other":total-quote.hardware-quote.software}
            for k,v in values.items():
                self.metrics[k].set(f"¥{v:,.0f}" if v==v.to_integral_value() else f"¥{v:,.2f}")
            self.show_result(deck_sheet(project.name,project.deck)+'\n\n'+summary(project))
        except (ValueError,TypeError,KeyError,ArithmeticError) as e:
            for v in self.metrics.values():v.set("—")
            self.show_result("Invalid configuration: "+str(e))

    def save_file(self):
        path=filedialog.asksaveasfilename(defaultextension=".json",filetypes=[("CCOC-v2 project","*.json")])
        if path:
            try: save_project(path,self.project())
            except (ValueError,OSError,TypeError,KeyError,ArithmeticError) as e: messagebox.showerror("Save failed",str(e))

    def load_file(self):
        path=filedialog.askopenfilename(filetypes=[("CCOC-v2 project","*.json")])
        if path:
            try:
                project=load_project(path)
                name,d=project.name,project.deck
                self.programs=list(project.programs)
                self.accessories=list(project.accessories)
                self.hardware=list(project.hardware)
                self.legacy_archives=list(project.legacy_archives)
                self.metadata=project.metadata
                self.refresh_archives()
                self.filter_active.set(project.reality_filter_active)
                values=asdict(d)
                values.update(values.pop("persona"))
                values["name"]=name
                for k,v in values.items(): self.vars[k].set(v)
                self.refresh_hardware()
            except (ValueError,OSError,TypeError,KeyError) as e: messagebox.showerror("Load failed",str(e))

    def inspect(self):
        path=filedialog.askopenfilename(filetypes=[("Legacy CCOC XML","*.xml")])
        if path:
            try:
                lines=["Legacy document inventory — read only; no conversion performed."]
                lines += [" | ".join(row) for row in legacy_inspect(path)]
                self.show_result("\n".join(lines))
            except Exception as e: messagebox.showerror("Inspection failed",str(e))

    def import_legacy(self):
        path=filedialog.askopenfilename(filetypes=[("Legacy CCOC XML","*.xml")])
        if not path:
            return
        try:
            records=standard_decks(path)
            if not records:
                raise ValueError("No cyberterminal records found")
            options="\n".join(f"{i}: {name} ({kind})" for i,name,kind in records)
            index=simpledialog.askinteger("Select legacy record",options+"\n\nEnter the record number.",parent=self,minvalue=0)
            if index is None:
                return
            from rules.legacy import missing_hardware
            overrides={}
            for kind,rating in missing_hardware(path,index):
                if not messagebox.askyesno("Complete legacy hardware",f"The original {kind} record is incomplete. Supply its missing specifications? Otherwise it remains in the archived XML.",parent=self):
                    continue
                if not rating:
                    rating=simpledialog.askinteger("Hardware rating",f"Original {kind} rating",parent=self,minvalue=1)
                    if rating is None:continue
                if kind=="signal amplifier":
                    cost=simpledialog.askinteger("Amplifier cost","Original amplifier purchase price in nuyen",parent=self,minvalue=1)
                    if cost is None:continue
                    overrides[kind]=Hardware(kind,rating,amplifier_cost=cost)
                else:
                    dish=simpledialog.askstring("Dish specification","Enter standard portable, large portable, or fixed.",parent=self)
                    if dish is None:continue
                    cable=simpledialog.askinteger("Extension cable","Enter the cable cost in nuyen.",parent=self,minvalue=0,initialvalue=0)
                    if cable is None:continue
                    overrides[kind]=Hardware(kind,rating,dish.strip().lower(),cable)
            item=import_deck(path,index,overrides)
            msg="\n".join(item.warnings)+"\n\nLoad this partial conversion into the editor? The original XML will be unchanged."
            if not messagebox.askyesno("Legacy conversion warnings",msg):
                return
            values=asdict(item.deck)
            values.update(values.pop("persona"))
            values["name"]=item.name
            for k,v in values.items():
                self.vars[k].set(v)
            self.programs.clear()
            self.accessories.clear()
            self.hardware=list(item.hardware)
            self.metadata=item.metadata
            self.legacy_archives=[archive(path)]
            self.refresh_archives()
            self.filter_active.set(False)
            self.refresh_hardware()
            self.calculate()
            self.status.set("Legacy deck converted. Review warnings and save as a new native project.")
        except Exception as e:
            messagebox.showerror("Legacy import failed",str(e))

    def export(self):
        path=filedialog.asksaveasfilename(defaultextension=".txt",filetypes=[("Text sheet","*.txt")])
        if path:
            try: Path(path).write_text(deck_sheet(*self.current())+'\n\n'+summary(self.project()),encoding="utf-8")
            except (ValueError,OSError,TypeError) as e: messagebox.showerror("Export failed",str(e))

    def project(self):
        name,deck=self.current()
        return Project(name,deck,tuple(self.programs),tuple(self.accessories),self.filter_active.get(),tuple(self.hardware),tuple(self.legacy_archives),self.metadata)

    def attach_archive(self,path):
        a=archive(path)
        if not any(x.digest==a.digest for x in self.legacy_archives):
            self.legacy_archives.append(a)
        self.refresh_archives()

    def legacy_archive_tab(self):
        tab=self.workspace.page("Legacy archives")
        ttk.Label(tab,text="Retain complete original CCOC XML inside your native project. Unsupported records and metadata are preserved byte-for-byte. Restore copies without modifying the originals.",wraplength=740).pack(anchor="w",pady=5)
        self.archive_list=tk.Listbox(tab,exportselection=False)
        self.archive_list.pack(fill="both",expand=True,pady=5)
        buttons=ttk.Frame(tab);buttons.pack(fill="x")
        def add():
            p=filedialog.askopenfilename(filetypes=[("Legacy XML","*.xml")])
            if p:
                try:self.attach_archive(p)
                except Exception as e:messagebox.showerror("Archive",str(e))
        def export():
            sel=self.archive_list.curselection()
            if not sel:return
            a=self.legacy_archives[sel[0]]
            p=filedialog.asksaveasfilename(initialfile=Path(a.name).name,defaultextension=".xml",filetypes=[("Legacy XML","*.xml")])
            if p:
                try:restore(p,a)
                except Exception as e:messagebox.showerror("Restore",str(e))
        def remove():
            sel=self.archive_list.curselection()
            if sel and messagebox.askyesno("Remove archive","Remove the archived copy from this project? Original files are unaffected."):
                self.legacy_archives.pop(sel[0]);self.refresh_archives()
        ttk.Button(buttons,text="Attach original XML",command=add).pack(side="left")
        ttk.Button(buttons,text="Restore copy",command=export).pack(side="left",padx=5)
        ttk.Button(buttons,text="Remove archive",command=remove).pack(side="left")
        def export_deck_snapshot():
            from rules.legacy_export import export_deck
            try:
                raw,warnings=export_deck(self.project(),include_programs=True,include_accessories=True)
                if not messagebox.askyesno("Legacy deck snapshot","\n\n".join(warnings)+"\n\nExport a new XML file?",parent=self):return
                p=filedialog.asksaveasfilename(defaultextension=".xml",filetypes=[("Legacy CCOC XML","*.xml")])
                if p:
                    with Path(p).open("xb") as output:output.write(raw)
            except (ValueError,TypeError,KeyError,OSError,ArithmeticError) as e:messagebox.showerror("Legacy deck export",str(e),parent=self)
        ttk.Separator(tab).pack(fill="x",pady=12)
        ttk.Label(tab,text="Interoperability export",style="Eyebrow.TLabel").pack(anchor="w")
        ttk.Label(tab,text="Export the current standard custom deck and supported program and accessory inventory in the original XML structure. Native files remain the complete record.",wraplength=650).pack(anchor="w",pady=5)
        ttk.Button(tab,text="Export legacy deck XML",command=export_deck_snapshot).pack(anchor="w")
        self.refresh_archives()

    def refresh_archives(self):
        if hasattr(self,"archive_list"):
            self.archive_list.delete(0,"end")
            for a in self.legacy_archives:
                self.archive_list.insert("end",f"{a.name} | SHA-256 {a.digest}")

    def inventory_tab(self):
        tab=self.workspace.page("Inventory")
        form=ttk.Frame(tab)
        form.pack(fill="x")
        name=tk.StringVar(value="Browse")
        rating=tk.StringVar(value="6")
        opts=tk.StringVar()
        stored=tk.BooleanVar(value=True)
        active=tk.BooleanVar(value=False)
        packaging=tk.StringVar(value="source_and_object")
        ttk.Combobox(form,textvariable=packaging,values=("source_and_object","object_only","occ","source_and_occ"),state="readonly",width=18).grid(row=2,column=2)
        ttk.Label(form,text="Program").grid(row=0,column=0,sticky="w")
        ttk.Combobox(form,textvariable=name,values=sorted(set(UTILITIES)|set(WORMS)|set(MULTIPLIERS)),state="readonly",width=24).grid(row=0,column=1,sticky="ew")
        ttk.Label(form,text="Rating").grid(row=0,column=2)
        ttk.Entry(form,textvariable=rating,width=6).grid(row=0,column=3)
        ttk.Label(form,text="Options (Name=rating; …)").grid(row=1,column=0)
        ttk.Entry(form,textvariable=opts,width=35).grid(row=1,column=1,columnspan=3,sticky="ew")
        ttk.Checkbutton(form,text="Stored",variable=stored).grid(row=2,column=0)
        ttk.Checkbutton(form,text="Active",variable=active).grid(row=2,column=1)
        def add_program():
            try:
                options=[]
                for item in opts.get().split(";"):
                    if item.strip():
                        k,sep,v=item.strip().partition("=")
                        options.append((k.strip(),int(v) if sep else None))
                p=Program(name.get(),int(rating.get()),tuple(options),stored.get(),active.get(),packaging=packaging.get())
                p.metrics()
                self.programs.append(p)
                self.refresh_inventory()
            except (ValueError,KeyError,TypeError) as e: messagebox.showerror("Program",str(e))
        ttk.Button(form,text="Add program",command=add_program).grid(row=2,column=3)
        ttk.Separator(form).grid(row=3,column=0,columnspan=4,sticky="ew",pady=8)
        en=tk.StringVar(value="Keyboard")
        er=tk.StringVar(value="0")
        ec=tk.StringVar(value="")
        eq=tk.StringVar(value="1")
        ep=tk.StringVar(value="1")
        ea=tk.BooleanVar(value=True)
        ttk.Label(form,text="Accessory").grid(row=4,column=0)
        ttk.Combobox(form,textvariable=en,values=sorted(CATALOG),width=28).grid(row=4,column=1,sticky="ew")
        ttk.Label(form,text="Rating").grid(row=4,column=2)
        ttk.Entry(form,textvariable=er,width=6).grid(row=4,column=3)
        ttk.Label(form,text="Unit price (blank = catalog)").grid(row=5,column=0)
        ttk.Entry(form,textvariable=ec).grid(row=5,column=1)
        ttk.Label(form,text="Qty / FUP per unit").grid(row=6,column=0)
        qbox=ttk.Frame(form)
        qbox.grid(row=6,column=1,sticky="w")
        ttk.Entry(qbox,textvariable=eq,width=6).pack(side="left")
        ttk.Entry(qbox,textvariable=ep,width=6).pack(side="left")
        ttk.Checkbutton(form,text="Active",variable=ea).grid(row=6,column=2)
        def add_accessory():
            try:
                if en.get() in CATALOG:
                    cost=CATALOG[en.get()].cost(int(er.get()),ec.get() if ec.get().strip() else None)
                else:
                    if not ec.get().strip(): raise ValueError("Enter a GM-approved custom item price")
                    cost=Decimal(ec.get())
                a=Accessory(en.get(),cost,int(eq.get()),int(ep.get()),ea.get(),int(er.get()) if en.get() in CATALOG else None)
                a.metrics()
                self.accessories.append(a)
                self.refresh_inventory()
            except (ValueError,KeyError,ArithmeticError) as e: messagebox.showerror("Accessory",str(e))
        ttk.Button(form,text="Add accessory",command=add_accessory).grid(row=6,column=3)
        self.inventory_list=tk.Listbox(tab,height=7,exportselection=False)
        self.inventory_list.pack(fill="both",expand=True,pady=5)
        tools=ttk.Frame(tab)
        tools.pack(fill="x")
        def remove():
            sel=self.inventory_list.curselection()
            if sel:
                i=sel[0]
                if i<len(self.programs): self.programs.pop(i)
                else: self.accessories.pop(i-len(self.programs))
                self.refresh_inventory()
        ttk.Button(tools,text="Remove selected",command=remove).pack(side="left")
        def edit_state():
            sel=self.inventory_list.curselection()
            if not sel: return
            i=sel[0]
            if i<len(self.programs):
                p=self.programs[i]
                v=simpledialog.askstring("Program memory","Enter stored, active, or both.",initialvalue="both" if p.stored and p.active else "stored" if p.stored else "active",parent=self)
                if v is None: return
                if v.lower() not in ("stored","active","both"):
                    messagebox.showerror("Memory","Enter stored, active, or both."); return
                self.programs[i]=replace(p,stored=v.lower() in ("stored","both"),active=v.lower() in ("active","both"))
            else:
                j=i-len(self.programs); a=self.accessories[j]
                ports=simpledialog.askinteger("Accessory FUPs","FUPs per unit (0 if unconnected or hardwired)",initialvalue=a.ports_per_unit,minvalue=0,parent=self)
                if ports is None: return
                active=messagebox.askyesno("Accessory","Is this accessory active?")
                self.accessories[j]=replace(a,ports_per_unit=ports,active=active)
            self.refresh_inventory()
        def import_groups():
            from rules.legacy_groups import groups,convert
            path=filedialog.askopenfilename(filetypes=[("Legacy CCOC XML","*.xml")])
            if not path: return
            try:
                g=groups(path)
                if not g: raise ValueError("No inventory groups found")
                selection=simpledialog.askstring("Select groups","\n".join(f"{x.index}: {x.name} ({x.count} records)" for x in g)+"\nEnter comma-separated group indices. Legacy groups have no automatic deck association.",parent=self)
                if selection is None: return
                r=convert(path,[int(v.strip()) for v in selection.split(",") if v.strip()])
                message=f"Attach {len(r.programs)} stored programs and {len(r.accessories)} unconnected accessories to this deck?\n\n"+"\n".join(r.warnings)
                if not messagebox.askyesno("Review legacy conversion",message): return
                self.attach_archive(path)
                self.programs.extend(r.programs)
                self.accessories.extend(r.accessories)
                self.refresh_inventory()
            except Exception as e: messagebox.showerror("Legacy groups",str(e))
        ttk.Button(tools,text="Edit state",command=edit_state).pack(side="left")
        ttk.Button(tools,text="Import legacy groups",command=import_groups).pack(side="left")
        ttk.Button(tools,text="Recalculate",command=self.refresh_inventory).pack(side="left")
        ttk.Checkbutton(tools,text="Reality filter active",variable=self.filter_active,command=self.refresh_inventory).pack(side="left",padx=8)
        self.inventory_result=tk.Text(tab,height=7,wrap="word")
        self.inventory_result.pack(fill="both",expand=True,pady=5)
        self.refresh_inventory()

    def refresh_inventory(self):
        self.inventory_list.delete(0,"end")
        for p in self.programs:
            self.inventory_list.insert("end",f"Program: {p.label or p.name} {p.rating} | {p.metrics()[0]} Mp | {p.packaging} | stored={p.stored} active={p.active}")
        for a in self.accessories:
            self.inventory_list.insert("end",f"Accessory: {a.quantity} × {a.name} @ {a.unit_cost}")
        try: value=summary(self.project())
        except (ValueError,KeyError,TypeError,ArithmeticError) as e: value=str(e)
        self.inventory_result.configure(state="normal")
        self.inventory_result.delete("1.0","end")
        self.inventory_result.insert("1.0",value)
        self.inventory_result.configure(state="disabled")
        self.calculate()

    def stock_tab(self):
        tab=self.workspace.page("Stock decks")
        cols=("name","mpcp","hardening","active","storage","io","response","price","availability")
        tree=ttk.Treeview(tab,columns=cols,show="headings")
        for key in cols:
            tree.heading(key,text=key.replace("_"," ").title())
            tree.column(key,width=180 if key=="name" else 78,anchor="w" if key=="name" else "e")
        for d in STOCK:
            tree.insert("","end",values=(d.name,d.mpcp,d.hardening,d.active,d.storage,d.io,d.response,f"{d.price:,}",f"{d.availability}/{d.availability_days}d"))
        tree.pack(fill="both",expand=True)
        def choose(tree):
            sel=tree.selection()
            if sel: self.select_stock(tree.item(sel[0],"values")[0])
        ttk.Button(tab,text="Use selected stock deck",command=lambda:choose(tree)).pack(anchor="w",pady=3)
        ttk.Label(tab,text="Legal low-end cyberterminals (published stock defaults)").pack(anchor="w",pady=(10,3))
        cols2=("name","mpcp","bod","sensor","active","storage","io","price")
        low=ttk.Treeview(tab,columns=cols2,show="headings",height=6)
        for key in cols2:
            low.heading(key,text=key.title())
            low.column(key,width=180 if key=="name" else 75,anchor="w" if key=="name" else "e")
        for d in TERMINALS:
            low.insert("","end",values=(d.name,d.mpcp,d.bod,d.sensor,d.active,d.storage,d.io,f"{d.price:,}"))
        low.pack(fill="both",expand=True)
        ttk.Button(tab,text="Use selected stock terminal",command=lambda:choose(low)).pack(anchor="w",pady=3)
        ttk.Label(tab,text="Cold ASIST; always available; Street Index 0.5. Some published default persona ratings exceed custom-building limits.",wraplength=750).pack(anchor="w",pady=5)

    def equipment_tab(self):
        from rules.build_plan import ENCODERS
        tab=self.workspace.page("Equipment")
        name=tk.StringVar(value="Keyboard")
        rating=tk.StringVar(value="0")
        price=tk.StringVar(value="")
        ttk.Label(tab,text="Catalog entry").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=name,values=sorted(CATALOG),state="readonly",width=40).grid(row=0,column=1,sticky="w")
        for i,(label,var) in enumerate((("Rating / quantity / Mp",rating),("Variable price (optional)",price)),1):
            ttk.Label(tab,text=label).grid(row=i,column=0,sticky="w",pady=4)
            ttk.Entry(tab,textvariable=var).grid(row=i,column=1,sticky="w")
        out=tk.StringVar()
        def compute():
            try:
                q=CATALOG[name.get()].market(int(rating.get()),price.get() or None)
                out.set(f"{q.price:,.2f} nuyen | Availability {q.availability} | Street Index {q.street_index if q.street_index is not None else 'N/A'} | {q.legality}")
            except (ValueError,ArithmeticError,KeyError) as e: out.set(str(e))
        ttk.Button(tab,text="Market quote",style="Primary.TButton",command=compute).grid(row=3,column=1,sticky="w",pady=5)
        ttk.Label(tab,textvariable=out,wraplength=720).grid(row=4,column=0,columnspan=2,sticky="w",pady=6)
        ttk.Label(tab,text="Optical chip encoders (blank OMC: 5 nuyen per Mp)").grid(row=5,column=0,columnspan=2,sticky="w",pady=(12,4))
        cols=("model","rating","price","availability","index")
        t=ttk.Treeview(tab,columns=cols,show="headings",height=9)
        for key in cols:
            t.heading(key,text=key.title())
            t.column(key,width=190 if key=="model" else 105,anchor="w")
        for model,r,cost,av,idx in ENCODERS:
            t.insert("","end",values=(model,r,f"{cost:,}",av,idx))
        t.grid(row=6,column=0,columnspan=2,sticky="nsew")
        tab.columnconfigure(1,weight=1)
        tab.rowconfigure(6,weight=1)
        compute()

    def hardware_tab(self):
        tab=self.workspace.page("Interfaces")
        kind=tk.StringVar(value="radio")
        ttk.Label(tab,text="Hardware").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=kind,values=("cellular","laser","microwave","radio","satellite","maser","signal amplifier"),state="readonly",width=25).grid(row=0,column=1,sticky="w")
        rating=tk.StringVar(value="4")
        dish=tk.StringVar(value="")
        cable=tk.StringVar(value="0")
        amp=tk.StringVar(value="0")
        for row,(label,var) in enumerate((("Device rating",rating),("Extension cable cost",cable),("Amplifier purchase cost",amp)),1):
            ttk.Label(tab,text=label).grid(row=row,column=0,sticky="w",pady=3)
            ttk.Entry(tab,textvariable=var,width=12).grid(row=row,column=1,sticky="w")
        ttk.Label(tab,text="Dish (microwave or satellite)").grid(row=4,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=dish,values=("","standard portable","large portable","fixed"),state="readonly").grid(row=4,column=1,sticky="w")
        result=tk.StringVar()
        def item():
            h=Hardware(kind.get(),int(rating.get()),dish.get(),int(cable.get()),int(amp.get()))
            m=self.current()[1].persona.mpcp
            h.quote(m)
            return h,m
        def preview():
            try:
                h,m=item()
                result.set(f"Custom order: {h.quote(m):,.2f} nuyen | Scratch parts: {h.task(m).parts_cost:,} nuyen")
            except (ValueError,KeyError,ArithmeticError) as e: result.set(str(e))
        def add():
            try:
                h,m=item()
                self.hardware.append(h)
                self.refresh_hardware()
            except (ValueError,KeyError,ArithmeticError) as e: messagebox.showerror("Interface",str(e))
        def remove():
            sel=self.hardware_list.curselection()
            if sel:
                self.hardware.pop(sel[0])
                self.refresh_hardware()
        controls=ttk.Frame(tab)
        controls.grid(row=5,column=0,columnspan=2,sticky="w",pady=6)
        ttk.Button(controls,text="Preview",command=preview).pack(side="left")
        ttk.Button(controls,text="Add to deck",command=add).pack(side="left")
        ttk.Button(controls,text="Remove selected",command=remove).pack(side="left")
        ttk.Button(controls,text="Refresh",command=self.refresh_hardware).pack(side="left")
        ttk.Label(tab,textvariable=result,wraplength=720).grid(row=6,column=0,columnspan=2,sticky="w")
        self.hardware_list=tk.Listbox(tab,exportselection=False,height=10)
        self.hardware_list.grid(row=7,column=0,columnspan=2,sticky="nsew",pady=5)
        tab.columnconfigure(1,weight=1)
        tab.rowconfigure(7,weight=1)
        self.refresh_hardware()
        preview()

    def refresh_hardware(self):
        self.hardware_list.delete(0,"end")
        try:
            m=self.current()[1].persona.mpcp
            for h in self.hardware:
                try: value=f"{h.quote(m):,.2f} nuyen"
                except ValueError as e: value=str(e)
                self.hardware_list.insert("end",f"{h.kind.title()} {h.rating} | {h.dish} | {value}")
        except ValueError:
            for h in self.hardware: self.hardware_list.insert("end",h.kind)
        self.refresh_inventory()

    def assembly_tab(self):
        from rules.assembly import cranial,software_acquisition,custom_order_adjustment
        tab=self.workspace.page("Assembly / C2")
        kind=tk.StringVar(value="Active memory")
        rating=tk.StringVar(value="250")
        price=tk.StringVar(value="0")
        ttk.Label(tab,text="Cranial component").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=kind,values=("Active memory","External jackpoint","MPCP","Hardening","Cold ASIST","Hot ASIST","ICCM","Icon","I/O","Persona chip","Reality filter","Response Increase"),state="readonly",width=28).grid(row=0,column=1,sticky="w",pady=4)
        for i,(label,var) in enumerate((("Rating / memory Mp",rating),("Standard construction cost",price)),1):
            ttk.Label(tab,text=label).grid(row=i,column=0,sticky="w")
            ttk.Entry(tab,textvariable=var).grid(row=i,column=1,sticky="w",pady=4)
        out=tk.StringVar()
        def calc():
            try:
                c=cranial(kind.get(),int(rating.get()),price.get())
                out.set(f"Essence: {c.essence} | Cost: {c.cost:,.2f} nuyen\nAvailability: {c.availability} | Street Index: {c.street_index} | Legality: {c.legality}")
            except (ValueError,ArithmeticError) as e: out.set(str(e))
        ttk.Button(tab,text="Calculate C2 component",style="Primary.TButton",command=calc).grid(row=3,column=1,sticky="w",pady=6)
        ttk.Label(tab,textvariable=out,wraplength=700).grid(row=4,column=0,columnspan=2,sticky="w",pady=8)
        ttk.Separator(tab).grid(row=5,column=0,columnspan=2,sticky="ew",pady=12)
        pr=tk.StringVar(value="6")
        mult=tk.StringVar(value="3")
        mode=tk.StringVar(value="precooked")
        for i,(label,var) in enumerate((("Software rating",pr),("Size multiplier",mult)),6):
            ttk.Label(tab,text=label).grid(row=i,column=0,sticky="w")
            ttk.Entry(tab,textvariable=var).grid(row=i,column=1,sticky="w",pady=4)
        ttk.Label(tab,text="Acquisition").grid(row=8,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=mode,values=("self","object","precooked"),state="readonly").grid(row=8,column=1,sticky="w",pady=4)
        pout=tk.StringVar()
        def purchase():
            try:
                q=software_acquisition(int(pr.get()),int(mult.get()),mode.get())
                pout.set(f"Purchased software: {q.software_cost:,.2f} nuyen | Cook required: {'Yes' if q.cook_required else 'No'}")
            except (ValueError,ArithmeticError) as e: pout.set(str(e))
        ttk.Button(tab,text="Calculate acquisition",style="Primary.TButton",command=purchase).grid(row=9,column=1,sticky="w",pady=8)
        ttk.Label(tab,textvariable=pout,wraplength=700).grid(row=10,column=0,columnspan=2,sticky="w")
        calc()
        purchase()

    def deck_build_tab(self):
        from rules.deck_build import estimate
        tab=self.workspace.page("Deck build")
        vals={}
        specs=(("active","Active-memory chip cost","5000"),("storage","Storage-memory chip cost","7500"),("memory","Computer memory (Mp)","4096"),("encoder","Encoder rating","4"),("skill","Computer B/R skill","6"),("icon","Icon rating","1"),("overrides","Acquisition overrides: Component=mode; …",""))
        for row,(key,label,value) in enumerate(specs):
            vals[key]=tk.StringVar(value=value)
            ttk.Label(tab,text=label).grid(row=row,column=0,sticky="w",pady=3)
            ttk.Entry(tab,textvariable=vals[key],width=45 if key=="overrides" else 12).grid(row=row,column=1,sticky="w")
        use_profile=tk.BooleanVar(value=False)
        mode=tk.StringVar(value="self")
        ttk.Label(tab,text="Default software acquisition").grid(row=7,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=mode,values=("self","object","precooked"),state="readonly",width=14).grid(row=7,column=1,sticky="w")
        ttk.Label(tab,text="Uses the current Custom order deck. Enter actual or already-owned memory chip costs. Tools and peripheral inventory are separate.",wraplength=720).grid(row=8,column=0,columnspan=2,sticky="w",pady=5)
        out=tk.Text(tab,wrap="word",height=12)
        out.grid(row=10,column=0,columnspan=2,sticky="nsew")
        tab.rowconfigure(10,weight=1)
        tab.columnconfigure(1,weight=1)
        def calculate():
            try:
                n=lambda k:int(vals[k].get())
                overrides={}
                for item in vals["overrides"].get().split(";"):
                    if item.strip():
                        key,value=item.split("=",1)
                        overrides[key.strip()]=value.strip()
                name,d=self.current()
                p=estimate(d,n("active"),n("storage"),n("memory"),n("encoder"),n("skill"),mode.get(),n("icon"),overrides,self.hardware,character=self.current_character() if use_profile.get() else None)
                result=f"{name}: {p.cash_cost:,.2f} nuyen | {p.base_hours} base labor hours\nCustom-order comparison: {d.calculate().total:,.2f} nuyen\n"
                for component in p.components:
                    result+=f"\n{component.name}: {component.cost:,.2f} nuyen / {component.base_hours} hours"
                if use_profile.get():
                    for component in p.components:
                        for stage in component.stages:
                            result+=f"\n  {component.name} / {stage.name}: TN {stage.target}; {stage.skill_dice} dice + {stage.bonus_dice} bonus + {stage.complementary_dice} complementary"
                        for warning in component.warnings:result+="\n  WARNING: "+warning
                result+="\n\nBase labor assumes serial work; success reductions, existing tools, inventory and casing are separate."
            except (ValueError,TypeError,KeyError,ArithmeticError) as e: result=str(e)
            out.configure(state="normal")
            out.delete("1.0","end")
            out.insert("1.0",result)
            out.configure(state="disabled")
        ttk.Checkbutton(tab,text="Use current character profile",variable=use_profile,command=calculate).grid(row=9,column=0,sticky="w")
        ttk.Button(tab,text="Estimate current deck",style="Primary.TButton",command=calculate).grid(row=9,column=1,sticky="w",pady=5)
        calculate()

    def implant_tab(self):
        from rules.implant import cranial_deck,cyberlimb_deck
        tab=self.workspace.page("Implanted decks")
        kind=tk.StringVar(value="Cranial")
        icon=tk.StringVar(value="0")
        storage=tk.StringVar(value="0")
        ttk.Label(tab,text="Implant type").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=kind,values=("Cranial","Cyberlimb"),state="readonly",width=20).grid(row=0,column=1,sticky="w")
        for row,(label,var) in enumerate((("Custom icon construction cost",icon),("External storage cost",storage)),1):
            ttk.Label(tab,text=label).grid(row=row,column=0,sticky="w",pady=4)
            ttk.Entry(tab,textvariable=var).grid(row=row,column=1,sticky="w")
        ttk.Label(tab,text="Uses the current custom deck. For cranial quotes, set cable cost and extra FUPs to zero; RAS must be included. Surgery, ware grades, linked memory Essence and limb capacity are separate.",wraplength=730).grid(row=3,column=0,columnspan=2,sticky="w",pady=8)
        out=tk.Text(tab,height=18,wrap="word")
        out.grid(row=5,column=0,columnspan=2,sticky="nsew")
        tab.columnconfigure(1,weight=1)
        tab.rowconfigure(5,weight=1)
        def compute():
            try:
                name,d=self.current()
                if kind.get()=="Cranial":
                    q=cranial_deck(d,icon.get(),storage.get())
                    result=f"{name} | Cranial | {q.cost:,.2f} nuyen | Essence {q.essence}\n"
                    result+="\n".join(f"{c.name}: {c.cost:,.2f} nuyen / Essence {c.essence}" for c in q.components)
                    result+="\n\n"+"\n".join(q.warnings)
                else:
                    q=cyberlimb_deck(d)
                    result=f"{name} | Cyberlimb | {q.total:,.2f} nuyen\nModular components only; no separate casing. Limb and capacity costs are excluded."
            except (ValueError,ArithmeticError,TypeError) as e: result=str(e)
            out.configure(state="normal")
            out.delete("1.0","end")
            out.insert("1.0",result)
            out.configure(state="disabled")
        def import_cranial():
            from rules.legacy_implant import records,import_cranial as read_cranial
            path=filedialog.askopenfilename(filetypes=[("Legacy CCOC XML","*.xml")])
            if not path:return
            try:
                items=records(path)
                if not items:raise ValueError("No original cranial cyberterminals found")
                selection=simpledialog.askinteger("Cranial record","\n".join(f"{i}: {name}" for i,(_,name) in enumerate(items)),parent=self,minvalue=0,maxvalue=len(items)-1)
                if selection is None:return
                item=read_cranial(path,items[selection][0])
                if not messagebox.askyesno("Review conversion","\n".join(item.warnings)+"\n\nReplace current deck configuration and clear inventory? The standard deck report remains a standard-component comparison; this page displays the cranial quote.",parent=self):return
                self.programs.clear();self.accessories.clear();self.hardware.clear()
                self.filter_active.set(False)
                values=asdict(item.deck);values.update(values.pop("persona"));values["name"]=item.name
                for key,value in values.items():self.vars[key].set(value)
                self.metadata=item.metadata
                self.attach_archive(path)
                kind.set("Cranial")
                icon.set(str(item.metadata.icon_cost(item.deck)))
                storage.set("0")
                self.refresh_hardware()
                compute()
            except Exception as e:messagebox.showerror("Cranial migration",str(e),parent=self)
        buttons=ttk.Frame(tab)
        buttons.grid(row=4,column=0,columnspan=2,sticky="w",pady=4)
        ttk.Button(buttons,text="Calculate implant",style="Primary.TButton",command=compute).pack(side="left")
        ttk.Button(buttons,text="Import legacy cranial",command=import_cranial).pack(side="left",padx=5)
        compute()

    def construction_tab(self):
        from rules import construction as c
        from rules.build_plan import plan_component
        from rules.assembly import salvage
        tab=self.workspace.page("Construction tasks")
        name=tk.StringVar(value="MPCP")
        mpcp=tk.StringVar(value="8")
        rating=tk.StringVar(value="4")
        cost=tk.StringVar(value="0")
        choices=("MPCP","Bod","Evasion","Masking","Masking with SASS","Sensor","Hot ASIST","Cold ASIST","Hardening","ICCM","Icon","I/O","FUP","RAS override","Reality filter","Response Increase","Active memory","Storage memory","Matrix interface","Maser interface","Signal amplifier","Cellular interface","Radio interface","Laser interface","Microwave interface","Satellite interface")
        ttk.Label(tab,text="Component").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,values=choices,textvariable=name,state="readonly",width=28).grid(row=0,column=1,pady=5,sticky="w")
        dish=tk.StringVar(value="0")
        for i,(label,var) in enumerate((("Deck MPCP",mpcp),("Component rating / Mp / I/O",rating),("Device, OMC, or cable cost",cost),("Dish cost (if needed)",dish)),1):
            ttk.Label(tab,text=label).grid(row=i,column=0,sticky="w")
            ttk.Entry(tab,textvariable=var).grid(row=i,column=1,pady=5,sticky="w")
        mode=tk.StringVar(value="self")
        memory=tk.StringVar(value="4096")
        encoder=tk.StringVar(value="4")
        skill=tk.StringVar(value="6")
        successes=tk.StringVar(value="")
        cookmod=tk.StringVar(value="0")
        installmod=tk.StringVar(value="0")
        hardwired=tk.BooleanVar(value=False)
        use_profile=tk.BooleanVar(value=False)
        external=tk.StringVar(value="0")
        plan=tk.StringVar(value="")
        controls=ttk.Frame(tab)
        controls.grid(row=5,column=0,columnspan=2,sticky="ew")
        ttk.Label(controls,text="Acquisition").grid(row=0,column=0,sticky="w")
        ttk.Combobox(controls,textvariable=mode,values=("self","object","precooked","salvage"),state="readonly",width=13).grid(row=0,column=1,sticky="w")
        for i,(label,var) in enumerate((("Computer memory",memory),("Encoder rating",encoder),("Computer B/R skill",skill),("Design successes (blank = pending)",successes),("Cook TN reduction",cookmod),("Install TN reduction",installmod),("Program plan successes",plan),("Separate hardware cost",external)),1):
            row=i//2
            col=(i%2)*2
            ttk.Label(controls,text=label).grid(row=row,column=col,sticky="w",padx=3,pady=2)
            ttk.Entry(controls,textvariable=var,width=9).grid(row=row,column=col+1,sticky="w",padx=3)
        ttk.Checkbutton(controls,text="Hardwired",variable=hardwired).grid(row=5,column=0,sticky="w")
        ttk.Checkbutton(controls,text="Use current character profile",variable=use_profile).grid(row=5,column=2,columnspan=2,sticky="w")
        out=tk.Text(tab,wrap="word",height=12)
        out.grid(row=7,column=0,columnspan=2,sticky="nsew")
        tab.rowconfigure(7,weight=1)
        tab.columnconfigure(1,weight=1)
        def compute():
            try:
                n=name.get(); m=int(mpcp.get()); r=int(rating.get()); price=int(cost.get())
                if n in ("Bod","Evasion","Masking","Masking with SASS","Sensor"):
                    t=c.persona_chip("Masking" if n=="Masking with SASS" else n,r,n=="Masking with SASS")
                elif n in ("Active memory","Storage memory"):
                    t=c.memory(r,price,n=="Active memory")
                elif n in ("Cellular interface","Radio interface","Laser interface","Microwave interface","Satellite interface"):
                    t=c.wireless(m,n.split()[0].lower(),r,price,int(dish.get()))
                else:
                    t={"MPCP":lambda:c.mpcp(m),"Hot ASIST":lambda:c.asist(m),"Cold ASIST":lambda:c.asist(m,False),
                       "Hardening":lambda:c.hardening(m,r),"ICCM":lambda:c.iccm(m),"Icon":lambda:c.icon(m,r),
                       "I/O":lambda:c.io_module(m,r),"FUP":c.port,"RAS override":lambda:c.ras_override(m),
                       "Reality filter":lambda:c.reality_filter(m),"Response Increase":lambda:c.response_increase(m,r),
                       "Matrix interface":lambda:c.matrix_interface(price),"Maser interface":lambda:c.maser(m),
                       "Signal amplifier":lambda:c.signal_amplifier(r,price)}[n]()
                result="\n".join(f"{k.replace('_',' ').title()}: {v}" for k,v in asdict(t).items())
                if mode.get()=="salvage":
                    recovered=salvage(t,hardwired.get())
                    result+="\n\nSalvage: "+str(recovered.installation_time)+" "+recovered.time_unit+"; tests "+str(recovered.installation_tests)
                else:
                    ds=successes.get().strip()
                    ps=plan.get().strip()
                    p=plan_component(t,m,mode.get(),int(encoder.get()),int(memory.get()),
                        int(ds) if ds else None,int(cookmod.get()),int(installmod.get()),
                        int(ps) if ps else None,hardwired.get(),int(external.get()),int(skill.get()),character=self.current_character() if use_profile.get() else None)
                    result+=f"\n\nTOTAL ACQUISITION COST: {p.cost:,.2f} nuyen | Base labor: {p.base_hours} hours\nProgram size: {p.software_mp} Mp | Blank chip capacity: {p.chip_mp} Mp"
                    for stage in p.stages:
                        result+=f"\n{stage.name}: {stage.skill}, TN {stage.target}, {stage.hours} base hours, {stage.cost:,.2f} nuyen, bonus dice {stage.bonus_dice}"
                        if stage.skill_dice is not None:result+=f", skill dice {stage.skill_dice}, complementary {stage.complementary_dice}"
                    for warning in p.warnings:result+="\nWARNING: "+warning
                    result+="\nBase labor excludes success-based time reductions and separate tool purchases."
            except (ValueError,TypeError,KeyError) as e: result=str(e)
            out.configure(state="normal")
            out.delete("1.0","end")
            out.insert("1.0",result)
            out.configure(state="disabled")
        ttk.Button(tab,text="Calculate task",style="Primary.TButton",command=compute).grid(row=6,column=1,sticky="w",pady=8)
        compute()

    def design_tab(self):
        from rules.options import allowed_options
        from rules.program_design import design_utility,plan,programming_task
        tab=self.workspace.page("Utility design")
        name=tk.StringVar(value="Attack-M")
        ttk.Label(tab,text="Utility").grid(row=0,column=0,sticky="w")
        selector=ttk.Combobox(tab,textvariable=name,values=sorted(UTILITIES),state="readonly")
        selector.grid(row=0,column=1,sticky="w",pady=4)
        vars={}
        for row,(key,label,value) in enumerate((("rating","Base rating","6"),("options","Options: Name or Name=rating; separated by ;","Stealth=4"),("skill","Programming skill","6"),("active","Computer active memory","1000"),("storage","Computer storage memory","1000"),("plan","Plan successes (blank = no plan)",""),("suite","Suite rating","0")),1):
            vars[key]=tk.StringVar(value=value)
            ttk.Label(tab,text=label).grid(row=row,column=0,sticky="w")
            ttk.Entry(tab,textvariable=vars[key],width=43).grid(row=row,column=1,sticky="ew",pady=3)
        use_profile=tk.BooleanVar(value=False)
        host=tk.StringVar(value="")
        security=tk.StringVar(value="0")
        ttk.Label(tab,text="Mainframe color / security (optional)").grid(row=8,column=0,sticky="w")
        hostbox=ttk.Frame(tab);hostbox.grid(row=8,column=1,sticky="w")
        ttk.Combobox(hostbox,textvariable=host,values=("","Blue","Green","Orange","Red"),state="readonly",width=10).pack(side="left")
        ttk.Entry(hostbox,textvariable=security,width=6).pack(side="left",padx=5)
        out=tk.Text(tab,wrap="word",height=12)
        out.grid(row=10,column=0,columnspan=2,sticky="nsew")
        tab.rowconfigure(10,weight=1)
        tab.columnconfigure(1,weight=1)
        def compute():
            try:
                opts=[]
                for item in vars["options"].get().split(";"):
                    if item.strip():
                        key,sep,val=item.strip().partition("=")
                        opts.append((key.strip(),int(val) if sep else None))
                d=design_utility(name.get(),int(vars["rating"].get()),opts)
                p=plan(d)
                result=f"Actual: {d.actual_mp} Mp | Design: {d.design_mp} Mp | Upload: {d.upload_mp} Mp\nPurchase: {d.price:,} nuyen\nPlan: TN {p.target}, {p.hours} hours, {p.memory_mp} Mp"
                try:
                    n=lambda k:int(vars[k].get())
                    ps=vars["plan"].get().strip()
                    if use_profile.get():
                        c=self.current_character()
                        sk=c.skill("Computer (Programming)")
                        t=programming_task(d,sk.dice,c.computer_active,c.computer_storage,int(ps) if ps else None,0 if c.host_color else c.suite,c.host_color or None,c.host_security)
                        if sk.modifier():
                            result+="\nDefaulting modifier: +"+str(sk.modifier())+" (confirm legal defaulting with GM)"
                    else:
                        t=programming_task(d,n("skill"),n("active"),n("storage"),int(ps) if ps else None,n("suite"),host.get() or None,int(security.get()))
                    result+=f"\nProgramming: TN {t.target}, {t.skill_dice} dice + {t.complementary_dice} complementary, {t.base_days} base days."
                except ValueError as e: result+="\nProgramming: "+str(e)
                result+="\n\nEligible options: "+", ".join(allowed_options(name.get()))
            except (ValueError,KeyError) as e: result=str(e)
            out.configure(state="normal")
            out.delete("1.0","end")
            out.insert("1.0",result)
            out.configure(state="disabled")
        ttk.Checkbutton(tab,text="Use current character profile",variable=use_profile,command=compute).grid(row=9,column=0,sticky="w")
        ttk.Button(tab,text="Calculate design",style="Primary.TButton",command=compute).grid(row=9,column=1,sticky="w",pady=8)
        compute()

    def programming_tools_tab(self):
        from rules.programming_tools import suite,application,command_set,TeamMember,team_task
        from rules.program_design import design_utility,plan,programming_task
        tab=self.workspace.page("Programming tools")
        mode=tk.StringVar(value="Programming suite")
        ttk.Label(tab,text="Calculator").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=mode,values=("Programming suite","Application","Command set","Team programming"),state="readonly",width=25).grid(row=0,column=1,sticky="w")
        vs={}
        specs=(("rating","Base rating / command operations","5"),("multiplier","Application multiplier","2"),("coder","Self-coder rating (suite only)","0"),("skill","Programming skill","8"),("utility","Team utility name","Armor"),("members","Team rows: skill/active/storage/suite/task pool","5/400/400/2/0;2/400/400/2/0;8/400/400/2/0;7/400/400/2/0"),("plan","Plan successes (blank = none)","2"),("successes","Team programming successes","6"))
        for row,(key,label,default) in enumerate(specs,1):
            vs[key]=tk.StringVar(value=default)
            ttk.Label(tab,text=label).grid(row=row,column=0,sticky="w",pady=3)
            ttk.Entry(tab,textvariable=vs[key],width=52).grid(row=row,column=1,sticky="ew",pady=3)
        out=tk.Text(tab,height=12,wrap="word")
        out.grid(row=10,column=0,columnspan=2,sticky="nsew",pady=5)
        tab.columnconfigure(1,weight=1)
        tab.rowconfigure(10,weight=1)
        def compute():
            try:
                n=lambda k:int(vs[k].get())
                typ=mode.get()
                if typ=="Command set":
                    q=command_set(n("rating"),n("skill"))
                    result="\n".join(f"{k.replace('_',' ').title()}: {v}" for k,v in asdict(q).items())
                    result+="\nCommand set size is rolled for each new design; record the result."
                elif typ=="Team programming":
                    d=design_utility(vs["utility"].get(),n("rating"))
                    members=[TeamMember(*map(int,v.strip().split("/"))) for v in vs["members"].get().split(";") if v.strip()]
                    q=team_task(d,members,int(vs["plan"].get()) if vs["plan"].get().strip() else None)
                    result="\n".join(f"{k.replace('_',' ').title()}: {v}" for k,v in asdict(q).items())
                    result+=f"\nMinimum labor per member: {q.days_per_member(n('successes'))} days"
                else:
                    d=suite(n("rating"),n("coder")) if typ=="Programming suite" else application(n("rating"),n("multiplier"))
                    p=plan(d)
                    result=f"Actual/design size: {d.actual_mp} / {d.design_mp} Mp\nPurchase: {d.price:,} nuyen\nPlan: TN {p.target}, {p.hours} hours, {p.memory_mp} Mp"
                    if d.rating>n("skill"):
                        result+="\nBase rating exceeds the programmer's skill."
                    else:
                        result+=f"\nBase programming: {d.design_mp} days."
                    if typ=="Programming suite" and n("coder"):
                        result+="\nSelf-coder doing more than half the work reduces the finished program rating by 1."
            except (ValueError,KeyError,TypeError,ArithmeticError) as e: result=str(e)
            out.configure(state="normal");out.delete("1.0","end");out.insert("1.0",result);out.configure(state="disabled")
        ttk.Button(tab,text="Calculate",style="Primary.TButton",command=compute).grid(row=9,column=1,sticky="w",pady=5)
        compute()

    def quality_tab(self):
        from rules.software_quality import occurrence_test,debug_task,debug_result,verification_task,glitch
        tab=self.workspace.page("Software quality")
        fields={}
        specs=(("rating","Program base rating","6"),("size","Actual size (Mp)","108"),
               ("skill","Programming skill","6"),("modifier","GM-approved bug test modifier","0"),
               ("debug","Programming successes assigned to bug prevention","0"),
               ("occurrence","Current occurrence factor","5"),("successes","Debugging test successes","4"),
               ("quality","Debugging successes assigned to quality","2"))
        form=ttk.LabelFrame(tab,text="Optional software quality rules",padding=12)
        form.pack(fill="x",pady=(0,10))
        for i,(key,label,default) in enumerate(specs):
            fields[key]=tk.StringVar(value=default)
            ttk.Label(form,text=label).grid(row=i,column=0,sticky="w",pady=3,padx=(0,12))
            ttk.Entry(form,textvariable=fields[key],width=12).grid(row=i,column=1,sticky="w")
        original=tk.BooleanVar(value=True)
        source=tk.BooleanVar(value=True)
        repeat=tk.BooleanVar(value=False)
        ttk.Checkbutton(form,text="Original author",variable=original).grid(row=8,column=0,sticky="w")
        ttk.Checkbutton(form,text="Source code available",variable=source).grid(row=9,column=0,sticky="w")
        ttk.Checkbutton(form,text="Repeat verification test",variable=repeat).grid(row=10,column=0,sticky="w")
        controls=ttk.Frame(tab);controls.pack(fill="x",pady=5)
        out=tk.Text(tab,height=12,wrap="word")
        out.pack(fill="both",expand=True,pady=(5,0))
        def execute(action):
            try:
                n=lambda k:int(fields[k].get())
                if action=="Bug test":
                    q=occurrence_test(n("skill"),n("modifier"),n("debug"))
                    result=f"Occurrence factor: {q.occurrence} | Modifier: {q.modifier}\nDice: {q.rolls}"
                    fields["occurrence"].set(q.occurrence)
                elif action=="Debugging":
                    q=debug_task(n("rating"),n("size"),original.get(),source.get())
                    quality,hours=debug_result(q,n("occurrence"),n("successes"),n("quality"))
                    result=f"Debugging TN {q.target} | Base labor {q.base_hours} hours\nNew occurrence factor: {quality} | Labor: {hours} hours"
                elif action=="Verify":
                    tn,minutes=verification_task(n("size"),repeat.get())
                    result=f"Detailed verification: TN {tn}, {minutes} base minutes. A basic verification is a TN 4 programming test."
                else:
                    total,effect,rolls=glitch()
                    result=f"Glitch result: {total} — {effect}\nDice: {rolls}"
            except (ValueError,TypeError,ArithmeticError) as e:result=str(e)
            out.configure(state="normal");out.insert("end",result+"\n\n");out.see("end");out.configure(state="disabled")
        for action in ("Bug test","Debugging","Verify","Glitch"):
            ttk.Button(controls,text=action,command=lambda a=action:execute(a)).pack(side="left",padx=(0,6))
        ttk.Label(form,text="GM determines applicable modifiers and when optional bug rules are used.",style="Muted.TLabel",wraplength=620).grid(row=11,column=0,columnspan=2,sticky="w",pady=5)

    def frame_tab(self):
        from rules.frame_project import FrameProject,parse_options,parse_payload,format_options,format_payload,save,load
        tab=self.workspace.page("Frames / agents")
        kind=tk.StringVar(value="Agent")
        ttk.Label(tab,text="Type").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=kind,values=("Dumb","Smart","Agent","IC construct"),state="readonly").grid(row=0,column=1,sticky="w",pady=3)
        vs={}
        specs=(("name","Project name","Untitled"),("core","Core rating","8"),("skill","Programming skill","8"),("persona","Bod / Evasion / Masking / Sensor","4/4/5/3"),("pilot","Pilot","8"),("dice","Extra initiative dice","4"),("payload","Utility payload","20"),("programs","Payload: Name=rating[options]; …","Deception=5; Sleaze=5; Browse=5; Attack-D=5"),("options","Core options (comma-separated)",""),("security","Host security value (IC only)","8"),("color","Host color (IC only)","Orange"))
        for i,(key,label,val) in enumerate(specs,1):
            vs[key]=tk.StringVar(value=val)
            ttk.Label(tab,text=label).grid(row=i,column=0,sticky="w")
            ttk.Entry(tab,textvariable=vs[key],width=52).grid(row=i,column=1,sticky="ew",pady=1)
        out=tk.Text(tab,height=8,wrap="word")
        out.grid(row=13,column=0,columnspan=2,sticky="nsew")
        tab.rowconfigure(13,weight=1)
        tab.columnconfigure(1,weight=1)
        def current():
            n=lambda k:int(vs[k].get())
            k=kind.get()
            return FrameProject(vs["name"].get(),k,n("core"),n("skill"),
                tuple(map(int,vs["persona"].get().split("/"))) if k!="IC construct" else (0,0,0,0),
                n("pilot") if k!="IC construct" else 0,n("dice") if k!="IC construct" else 0,
                n("payload") if k!="IC construct" else 0,parse_payload(vs["programs"].get()),
                parse_options(vs["options"].get()),n("security") if k=="IC construct" else 0,vs["color"].get())
        def compute():
            try:
                p=current()
                f=p.calculate()
                result="\n".join(f"{k.replace('_',' ').title()}: {v}" for k,v in asdict(f).items())
                result+=f"\nPurchase of core and all payload: {f.core_price+f.payload_price:,} nuyen"
                result+="\nPayload cost assumes purchased source and object code; omit cost for already-owned copies."
            except (ValueError,KeyError,TypeError) as e: result=str(e)
            out.configure(state="normal")
            out.delete("1.0","end")
            out.insert("1.0",result)
            out.configure(state="disabled")
        def save_design():
            try:
                p=current(); p.calculate()
                path=filedialog.asksaveasfilename(defaultextension=".json",filetypes=[("CCOC frame project","*.json")])
                if path: save(path,p)
            except (ValueError,KeyError,TypeError,OSError) as e: messagebox.showerror("Frame project",str(e))
        def populate(p):
            kind.set(p.kind)
            values={"name":p.name,"core":p.core,"skill":p.skill,"persona":"/".join(map(str,p.persona)),
                    "pilot":p.pilot,"dice":p.extra_dice,"payload":p.payload,"programs":format_payload(p.programs),
                    "options":format_options(p.core_options),"security":p.host_security,"color":p.host_color}
            for key,value in values.items(): vs[key].set(value)
            compute()
        def import_design():
            from rules.legacy_frames import records,convert_frame
            path=filedialog.askopenfilename(filetypes=[("Legacy CCOC XML","*.xml")])
            if not path:return
            try:
                items=records(path)
                if not items:raise ValueError("No supported frame records in this document")
                choice=simpledialog.askinteger("Select frame","\n".join(f"{i}: {r.name} ({r.kind}, rating {r.rating})" for i,r in enumerate(items)),parent=self,minvalue=0,maxvalue=len(items)-1)
                if choice is None:return
                r=items[choice]
                skill=simpledialog.askinteger("Programming skill","Enter the original programmer's skill.",parent=self,minvalue=1,initialvalue=int(vs["skill"].get()))
                if skill is None:return
                security=0;color="Blue";dice=0;payload=None
                if r.kind=="IC construct":
                    security=simpledialog.askinteger("Host security","Enter the original host security rating.",parent=self,minvalue=1)
                    if security is None:return
                    color=simpledialog.askstring("Host color","Blue, Green, Orange or Red",parent=self,initialvalue=vs["color"].get())
                    if color is None:return
                    color=color.strip().title()
                elif r.kind!="Dumb":
                    dice=simpledialog.askinteger("Initiative","Enter the number of additional initiative dice in the original core.",parent=self,minvalue=0,maxvalue=4 if r.kind=="Agent" else 3)
                    if dice is None:return
                p,warnings=convert_frame(path,r.group,r.index,skill,security,color,dice,payload)
                if not messagebox.askyesno("Review conversion","\n".join(warnings)+"\n\nLoad the converted design?",parent=self):return
                self.attach_archive(path)
                populate(p)
            except Exception as e:messagebox.showerror("Legacy frame",str(e),parent=self)
        def load_design():
            path=filedialog.askopenfilename(filetypes=[("CCOC frame project","*.json")])
            if not path:return
            try:
                populate(load(path))
            except (ValueError,KeyError,TypeError,OSError) as e: messagebox.showerror("Frame project",str(e))
        buttons=ttk.Frame(tab)
        buttons.grid(row=12,column=0,columnspan=2,sticky="w",pady=3)
        ttk.Button(buttons,text="Calculate frame",style="Primary.TButton",command=compute).pack(side="left")
        ttk.Button(buttons,text="Save",command=save_design).pack(side="left",padx=4)
        ttk.Button(buttons,text="Load",command=load_design).pack(side="left")
        ttk.Button(buttons,text="Import legacy frame",command=import_design).pack(side="left",padx=4)
        compute()

    def ic_tab(self):
        from rules.ic_design import design_ic
        tab=self.workspace.page("IC design")
        name=tk.StringVar(value="Killer")
        rating=tk.StringVar(value="6")
        options=tk.StringVar(value="Optimization")
        ttk.Label(tab,text="IC type").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=name,values=sorted(MULTIPLIERS),state="readonly",width=30).grid(row=0,column=1,sticky="w",pady=5)
        ttk.Label(tab,text="Rating").grid(row=1,column=0,sticky="w")
        ttk.Entry(tab,textvariable=rating,width=8).grid(row=1,column=1,sticky="w",pady=5)
        ttk.Label(tab,text="Options (Name=rating; …)").grid(row=2,column=0,sticky="w")
        ttk.Entry(tab,textvariable=options,width=55).grid(row=2,column=1,sticky="ew",pady=5)
        out=tk.StringVar()
        def calculate():
            try:
                opts=[]
                for item in options.get().split(";"):
                    if item.strip():
                        key,sep,val=item.strip().partition("=")
                        opts.append((key.strip(),int(val) if sep else None))
                q=design_ic(name.get(),int(rating.get()),opts)
                out.set(f"Actual size: {q.actual_mp} Mp\nDesign size: {q.design_mp} Mp\nBase programming: {q.design_mp} days\nPrice (source and object code): {q.price:,} nuyen\nAvailability: {q.availability}/{q.days} days")
            except (ValueError,KeyError) as e: out.set(str(e))
        ttk.Button(tab,text="Calculate IC",style="Primary.TButton",command=calculate).grid(row=3,column=1,sticky="w",pady=8)
        ttk.Label(tab,textvariable=out,justify="left").grid(row=4,column=0,columnspan=2,sticky="w",pady=8)
        ttk.Label(tab,text="Options: Armor, Cascading IC, Expert Defense, Expert Offense, Optimization, Party Cluster, Sensitive, Shield, Shift, Trap. Expert options require a rating; Trap requires a linked-program count.",wraplength=700).grid(row=5,column=0,columnspan=2,sticky="w")
        tab.columnconfigure(1,weight=1)
        calculate()

    def upgrade_tab(self):
        from rules.upgrades import software_upgrade_days
        from rules.construction import incompatible_after_mpcp_change
        tab=self.workspace.page("Upgrades")
        old=tk.StringVar(value="100")
        new=tk.StringVar(value="200")
        source=tk.BooleanVar(value=True)
        for row,(label,var) in enumerate((("Old program design size (Mp)",old),("New program design size (Mp)",new))):
            ttk.Label(tab,text=label).grid(row=row,column=0,sticky="w")
            ttk.Entry(tab,textvariable=var).grid(row=row,column=1,sticky="w",pady=5)
        ttk.Checkbutton(tab,text="Source code available",variable=source).grid(row=2,column=1,sticky="w")
        out=tk.StringVar()
        def calculate():
            try:
                days=software_upgrade_days(int(old.get()),int(new.get()),source.get())
                out.set(f"Base programming labor: {float(days):g} days ({float(days*8):g} hours).")
            except ValueError as e: out.set(str(e))
        ttk.Button(tab,text="Calculate program upgrade",style="Primary.TButton",command=calculate).grid(row=3,column=1,sticky="w",pady=8)
        ttk.Label(tab,textvariable=out).grid(row=4,column=0,columnspan=2,sticky="w")
        ttk.Separator(tab).grid(row=5,column=0,columnspan=2,sticky="ew",pady=12)
        a=tk.StringVar(value="8")
        b=tk.StringVar(value="9")
        for row,(label,var) in enumerate((("Old MPCP",a),("Replacement MPCP",b)),6):
            ttk.Label(tab,text=label).grid(row=row,column=0,sticky="w")
            ttk.Entry(tab,textvariable=var).grid(row=row,column=1,sticky="w",pady=5)
        dep=tk.StringVar()
        def check():
            try:
                parts=incompatible_after_mpcp_change(int(a.get()),int(b.get()))
                dep.set("Replace or assess mismatched: "+", ".join(parts) if parts else "No MPCP rating change.")
            except ValueError as e: dep.set(str(e))
        ttk.Button(tab,text="Check component dependencies",command=check).grid(row=8,column=1,sticky="w",pady=8)
        ttk.Label(tab,textvariable=dep,wraplength=720).grid(row=9,column=0,columnspan=2,sticky="w")
        calculate()
        check()

    def character_tab(self):
        from rules.character import Character,Skill,SKILLS,save,load
        tab=self.workspace.page("Character")
        header=ttk.Frame(tab)
        header.pack(fill="x")
        name=tk.StringVar(value="Unnamed")
        ttk.Label(header,text="Character").pack(side="left")
        ttk.Entry(header,textvariable=name,width=28).pack(side="left",padx=4)
        body=ttk.Frame(tab)
        body.pack(fill="both",expand=True)
        skillvars={}
        for i,key in enumerate(SKILLS):
            row=i%9; col=(i//9)*3
            d=tk.StringVar(value="0")
            default=tk.StringVar(value="trained")
            skillvars[key]=(d,default)
            ttk.Label(body,text=key).grid(row=row,column=col,sticky="w",pady=2)
            ttk.Entry(body,textvariable=d,width=4).grid(row=row,column=col+1,padx=3)
            ttk.Combobox(body,textvariable=default,values=("trained","skill","attribute"),state="readonly",width=9).grid(row=row,column=col+2,padx=(0,8))
        tools=ttk.LabelFrame(tab,text="Tools",padding=5)
        tools.pack(fill="x",pady=4)
        tv={}
        for i,(key,label,default) in enumerate((("encoder","Encoder","0"),("computer_active","Active Mp","0"),("computer_storage","Storage Mp","0"),("suite","Suite","0"),("host_security","Host security","0"))):
            v=tk.StringVar(value=default); tv[key]=v
            row=i//3; col=(i%3)*2
            ttk.Label(tools,text=label).grid(row=row,column=col,sticky="w",padx=3)
            ttk.Entry(tools,textvariable=v,width=8).grid(row=row,column=col+1,sticky="w")
        for i,(key,label,choices) in enumerate((("host_color","Host color",("","Blue","Green","Orange","Red")),("microtronics","Microtronics",("None","Kit","Shop","Facility")),("biotech","Biotech",("None","Kit","Shop","Facility")))):
            v=tk.StringVar(value=choices[0]); tv[key]=v
            ttk.Label(tools,text=label).grid(row=2,column=i*2,sticky="w",padx=3)
            ttk.Combobox(tools,textvariable=v,values=choices,state="readonly",width=9).grid(row=2,column=i*2+1,sticky="w")
        def current():
            c=Character(name.get(),{k:Skill(int(v.get()),d.get()) for k,(v,d) in skillvars.items()},
                int(tv["encoder"].get()),int(tv["computer_active"].get()),int(tv["computer_storage"].get()),
                int(tv["suite"].get()),tv["host_color"].get(),int(tv["host_security"].get()),
                tv["microtronics"].get(),tv["biotech"].get())
            return c.validate()
        self.current_character=current
        def save_profile():
            try:
                c=current()
                p=filedialog.asksaveasfilename(defaultextension=".json",filetypes=[("CCOC character","*.json")])
                if p: save(p,c)
            except (ValueError,TypeError,OSError) as e: messagebox.showerror("Character",str(e))
        def load_profile():
            p=filedialog.askopenfilename(filetypes=[("CCOC character","*.json")])
            if not p:return
            try:
                c=load(p); name.set(c.name)
                for k,(v,d) in skillvars.items():
                    sk=c.skill(k); v.set(sk.dice); d.set(sk.default)
                for k,v in tv.items():v.set(getattr(c,k))
            except (ValueError,TypeError,OSError,KeyError) as e: messagebox.showerror("Character",str(e))
        buttons=ttk.Frame(tab)
        buttons.pack(fill="x")
        ttk.Button(buttons,text="Save profile",command=save_profile).pack(side="left")
        ttk.Button(buttons,text="Load profile",command=load_profile).pack(side="left",padx=4)
        ttk.Label(tab,text="Select a legal defaulting path before entering substitute dice. Use the Dice / tasks tab to roll the selected skill.",wraplength=750).pack(anchor="w")

    def roll_tab(self):
        from rules.character import SKILLS,tool_bonus
        from rules.dice import success_test,task_time
        tab=self.workspace.page("Dice / tasks")
        chosen=tk.StringVar(value="Computer B/R")
        ttk.Label(tab,text="Character skill").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=chosen,values=SKILLS,state="readonly",width=35).grid(row=0,column=1,sticky="w")
        vs={}
        for row,(key,label,default) in enumerate((("dice","Dice (0 = profile skill)","0"),("target","Base target number","4"),("modifier","Other TN modifier","0"),("comp","Complementary dice","0"),("bonus","Bonus dice","0"),("time","Base task time (hours or days)","0")),1):
            v=tk.StringVar(value=default);vs[key]=v
            ttk.Label(tab,text=label).grid(row=row,column=0,sticky="w",pady=2)
            ttk.Entry(tab,textvariable=v,width=12).grid(row=row,column=1,sticky="w")
        tool=tk.StringVar(value="None")
        category=tk.StringVar(value="Microtronics")
        ttk.Label(tab,text="Required installation tool").grid(row=7,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=tool,values=("None","Kit","Shop","Facility"),state="readonly",width=12).grid(row=7,column=1,sticky="w")
        ttk.Label(tab,text="Tool category").grid(row=8,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=category,values=("Microtronics","Biotech"),state="readonly",width=15).grid(row=8,column=1,sticky="w")
        failure=tk.BooleanVar(value=False)
        ttk.Checkbutton(tab,text="Use construction failure discovery time (2D6 divisor)",variable=failure).grid(row=9,column=0,columnspan=2,sticky="w")
        out=tk.Text(tab,height=10,wrap="word")
        out.grid(row=11,column=0,columnspan=2,sticky="nsew",pady=4)
        tab.columnconfigure(1,weight=1); tab.rowconfigure(11,weight=1)
        def roll():
            try:
                c=self.current_character()
                sk=c.skill(chosen.get())
                n=lambda k:int(vs[k].get())
                manual=n("dice"); dice=manual or sk.dice
                modifier=n("modifier")+(sk.modifier() if not manual else 0)
                if tool.get()!="None":
                    modifier+=tool_bonus(tool.get(),c.microtronics if category.get()=="Microtronics" else c.biotech)
                r=success_test(dice+n("bonus"),n("target"),modifier,n("comp"))
                chain=lambda a:", ".join("+".join(map(str,c))+"="+str(sum(c)) for c in a)
                result=f"Target {r.target} | Primary {r.primary_successes} | Complementary {r.complementary_successes} | Total successes {r.successes}\nPrimary dice: {chain(r.chains)}\nComplementary dice: {chain(r.complementary_chains)}"
                if r.all_ones:result+="\nRule of One: all primary dice rolled 1."
                time=n("time")
                if time>0 and (r.successes or failure.get()):
                    result+=f"\nTask time: {task_time(time,r.successes)} base time units."
            except (ValueError,TypeError,KeyError,ArithmeticError) as e:result=str(e)
            out.configure(state="normal")
            out.insert("end",result+"\n\n")
            out.see("end")
            out.configure(state="disabled")
        ttk.Button(tab,text="Roll success test",style="Primary.TButton",command=roll).grid(row=10,column=1,sticky="w",pady=5)

    def program_tab(self):
        tab=self.workspace.page("Program calculator")
        catalog={**UTILITIES,**WORMS,**MULTIPLIERS}
        name=tk.StringVar(value="Browse")
        rating=tk.StringVar(value="6")
        out=tk.StringVar()
        ttk.Label(tab,text="Program").grid(row=0,column=0,sticky="w")
        ttk.Combobox(tab,textvariable=name,values=sorted(catalog),state="readonly",width=35).grid(row=0,column=1,padx=8,pady=8)
        ttk.Label(tab,text="Rating").grid(row=1,column=0,sticky="w")
        ttk.Entry(tab,textvariable=rating,width=10).grid(row=1,column=1,sticky="w",padx=8)
        def compute():
            try:
                n=name.get()
                q=offer(int(rating.get()),catalog[n])
                if n in MULTIPLIERS:
                    from rules.ic_design import design_ic
                    ic=design_ic(n,int(rating.get()))
                    out.set(f"{n}\\nBase size: {ic.actual_mp} Mp\\nPrice: {ic.price:,} nuyen\\nAvailability: {ic.availability}/{ic.days} days".replace("\\\\n","\\n"))
                    return
                # IC/frames can have separate pricing rules. Only quote verified utility/worm market prices.
                out.set(f"{n}\nBase size: {q.size} Mp"+(f"\nPrice: {q.price:,} nuyen\nAvailability: {q.availability}/{q.days} days\nStreet Index: {q.street_index}" if n in UTILITIES or n in WORMS else "\nIC market pricing not implemented."))
            except (ValueError,KeyError) as e: out.set(str(e))
        ttk.Button(tab,text="Calculate",style="Primary.TButton",command=compute).grid(row=2,column=1,sticky="w",pady=10)
        ttk.Label(tab,textvariable=out,justify="left").grid(row=3,column=0,columnspan=2,sticky="w",pady=12)
        compute()

def main():
    import sys
    if len(sys.argv)==3 and sys.argv[1]=="--smoke-test":
        a=App()
        a.withdraw()
        a.update_idletasks()
        assert len(a.tabs.tabs())>=19
        assert a.project().deck.calculate().total>0
        assert a.current_character().name=="Unnamed"
        a.destroy()
        Path(sys.argv[2]).write_text("CCOC-v2 GUI smoke test passed",encoding="utf-8")
        return
    App().mainloop()

if __name__=="__main__":
    main()

