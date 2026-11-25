"""CCOC-v2 preview desktop interface (Python 3.12 / Tk)."""
import tkinter as tk
from tkinter import ttk, filedialog, messagebox
from dataclasses import asdict
from pathlib import Path
from rules.persona import Persona
from rules.custom import CustomDeck
from rules.stock import STOCK
from rules.utilities import UTILITIES,WORMS
from rules.ic import MULTIPLIERS
from rules.program_market import offer
from rules.documents import save,load,legacy_inspect,deck_sheet

class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("CCOC-v2 — Shadowrun Third Edition (development preview)")
        self.geometry("960x680")
        self.minsize(780,560)
        self.tabs=ttk.Notebook(self)
        self.tabs.pack(fill="both",expand=True,padx=12,pady=12)
        self.deck_tab()
        self.stock_tab()
        self.program_tab()
        self.status=tk.StringVar(value="Development preview: full original CCOC feature parity is pending.")
        ttk.Label(self,textvariable=self.status,wraplength=900).pack(fill="x",padx=12,pady=(0,10))

    def deck_tab(self):
        tab=ttk.Frame(self.tabs,padding=12)
        self.tabs.add(tab,text="Custom order")
        self.vars={}
        specs=[("name","Deck name","Untitled"),("mpcp","MPCP",8),("bod","Bod",6),("evasion","Evasion",6),("masking","Masking",6),("sensor","Sensor",6),("active","Active memory (Mp)",1000),("storage","Storage memory (Mp)",1500),("io","I/O speed",480),("hardening","Hardening",4),("response","Response Increase",2),("extra_ports","Additional FUPs",0),("cable_cost","Cable and spooler cost",53)]
        for i,(key,label,default) in enumerate(specs):
            col=(i//7)*2
            row=i%7
            self.vars[key]=tk.StringVar(value=str(default))
            ttk.Label(tab,text=label).grid(row=row,column=col,sticky="w",padx=5,pady=5)
            ttk.Entry(tab,textvariable=self.vars[key],width=18).grid(row=row,column=col+1,sticky="ew",padx=5)
        for i,(key,label,default) in enumerate([("hot","Hot ASIST",True),("iccm","ICCM",True),("reality_filter","Reality filter",False),("ras","RAS override",True)]):
            self.vars[key]=tk.BooleanVar(value=default)
            ttk.Checkbutton(tab,text=label,variable=self.vars[key]).grid(row=7+i//2,column=(i%2)*2,columnspan=2,sticky="w",pady=4)
        buttons=ttk.Frame(tab)
        buttons.grid(row=9,column=0,columnspan=4,sticky="ew",pady=12)
        for label,command in [("Calculate",self.calculate),("Save",self.save_file),("Load",self.load_file),("Inspect legacy XML",self.inspect),("Export sheet",self.export)]:
            ttk.Button(buttons,text=label,command=command).pack(side="left",padx=3)
        self.result=tk.Text(tab,height=13,wrap="word")
        self.result.grid(row=10,column=0,columnspan=4,sticky="nsew")
        for i in (1,3): tab.columnconfigure(i,weight=1)
        tab.rowconfigure(10,weight=1)
        self.calculate()

    def current(self):
        v=self.vars
        n=lambda k:int(v[k].get())
        p=Persona(*(n(k) for k in ("mpcp","bod","evasion","masking","sensor")))
        d=CustomDeck(p,*(n(k) for k in ("active","storage","io","hardening","response")),
            *(v[k].get() for k in ("hot","iccm","reality_filter","ras")),n("extra_ports"),n("cable_cost"))
        return v["name"].get(),d

    def show_result(self,value):
        self.result.configure(state="normal")
        self.result.delete("1.0","end")
        self.result.insert("1.0",value)
        self.result.configure(state="disabled")

    def calculate(self):
        try: self.show_result(deck_sheet(*self.current()))
        except (ValueError,TypeError) as e: self.show_result("Invalid configuration: "+str(e))

    def save_file(self):
        path=filedialog.asksaveasfilename(defaultextension=".json",filetypes=[("CCOC-v2 project","*.json")])
        if path:
            try: save(path,*self.current())
            except (ValueError,OSError,TypeError) as e: messagebox.showerror("Save failed",str(e))

    def load_file(self):
        path=filedialog.askopenfilename(filetypes=[("CCOC-v2 project","*.json")])
        if path:
            try:
                name,d=load(path)
                values=asdict(d)
                values.update(values.pop("persona"))
                values["name"]=name
                for k,v in values.items(): self.vars[k].set(v)
                self.calculate()
            except (ValueError,OSError,TypeError,KeyError) as e: messagebox.showerror("Load failed",str(e))

    def inspect(self):
        path=filedialog.askopenfilename(filetypes=[("Legacy CCOC XML","*.xml")])
        if path:
            try:
                lines=["Legacy document inventory — read only; no conversion performed."]
                lines += [" | ".join(row) for row in legacy_inspect(path)]
                self.show_result("\n".join(lines))
            except Exception as e: messagebox.showerror("Inspection failed",str(e))

    def export(self):
        path=filedialog.asksaveasfilename(defaultextension=".txt",filetypes=[("Text sheet","*.txt")])
        if path:
            try: Path(path).write_text(deck_sheet(*self.current()),encoding="utf-8")
            except (ValueError,OSError,TypeError) as e: messagebox.showerror("Export failed",str(e))

    def stock_tab(self):
        tab=ttk.Frame(self.tabs,padding=12)
        self.tabs.add(tab,text="Stock decks")
        cols=("name","mpcp","hardening","active","storage","io","response","price","availability")
        tree=ttk.Treeview(tab,columns=cols,show="headings")
        for key in cols:
            tree.heading(key,text=key.replace("_"," ").title())
            tree.column(key,width=180 if key=="name" else 78,anchor="w" if key=="name" else "e")
        for d in STOCK:
            tree.insert("","end",values=(d.name,d.mpcp,d.hardening,d.active,d.storage,d.io,d.response,f"{d.price:,}",f"{d.availability}/{d.availability_days}d"))
        tree.pack(fill="both",expand=True)

    def program_tab(self):
        tab=ttk.Frame(self.tabs,padding=12)
        self.tabs.add(tab,text="Program calculator")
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
                # IC/frames can have separate pricing rules. Only quote verified utility/worm market prices.
                out.set(f"{n}\nBase size: {q.size} Mp"+(f"\nPrice: {q.price:,} nuyen\nAvailability: {q.availability}/{q.days} days\nStreet Index: {q.street_index}" if n in UTILITIES or n in WORMS else "\nIC market pricing not implemented."))
            except (ValueError,KeyError) as e: out.set(str(e))
        ttk.Button(tab,text="Calculate",command=compute).grid(row=2,column=1,sticky="w",pady=10)
        ttk.Label(tab,textvariable=out,justify="left").grid(row=3,column=0,columnspan=2,sticky="w",pady=12)
        compute()

if __name__=="__main__":
    App().mainloop()
