"""Shared desktop theme and scrollable, sidebar-based workspace for CCOC-v2."""
import tkinter as tk
from tkinter import ttk,font

PALETTE={
    "window":"#101820","sidebar":"#15222C","panel":"#1B2935","input":"#101C26",
    "line":"#344857","text":"#E9F0F4","muted":"#A8BAC7","accent":"#55D4C4",
    "accent_text":"#0A2525","hover":"#2B414E","selected":"#214B4C","warning":"#F5BC79"
}

GROUPS=(
    ("CYBERDECKS",("Custom order","Stock decks","Inventory","Interfaces","Implanted decks")),
    ("CONSTRUCTION",("Deck build","Construction tasks","Assembly / C2","Upgrades","Equipment")),
    ("SOFTWARE",("Program calculator","Utility design","Programming tools","Software quality","Frames / agents","IC design")),
    ("CHARACTER & DATA",("Character","Dice / tasks","Legacy archives"))
)
TITLES={
    "Custom order":("Deck configuration","Specify hardware, allocate persona ratings and review total project cost."),
    "Stock decks":("Stock cyberdecks","Compare published models and select a stock purchase."),
    "Inventory":("Deck inventory","Manage software, accessories and active or stored memory."),
    "Interfaces":("Transmission interfaces","Configure wired and wireless hardware and compare construction costs."),
    "Implanted decks":("Implanted cyberdecks","Estimate cranial and cyberlimb configurations."),
    "Deck build":("Whole-deck construction","Plan acquisition costs and base labor for the current deck."),
    "Construction tasks":("Component construction","Calculate parts, design, encoding and installation tasks."),
    "Assembly / C2":("Assembly and C2","Calculate implanted components and software acquisition."),
    "Upgrades":("Hardware and software upgrades","Estimate upgrade labor and review MPCP dependencies."),
    "Equipment":("Equipment catalog","Browse published market data and optical chip encoders."),
    "Program calculator":("Program catalog","Review base program sizes, prices and availability."),
    "Utility design":("Utility design","Configure options, design size and programming tests."),
    "Programming tools":("Programming tools","Plan suites, applications, command sets and team programming."),
    "Software quality":("Software quality and debugging","Resolve optional bug checks, debugging and program verification."),
    "Frames / agents":("Frames, agents and constructs","Allocate core attributes, payload and options."),
    "IC design":("Intrusion countermeasures","Design fictional IC with applicable options."),
    "Character":("Character profile","Manage skills, tools and programming resources."),
    "Dice / tasks":("Success tests","Resolve SR3 dice tests and task durations."),
    "Legacy archives":("Legacy data archives","Preserve and restore original CCOC XML data.")
}

def apply_theme(root):
    p=PALETTE
    root.configure(bg=p["window"])
    family="Segoe UI" if root.tk.call("tk","windowingsystem")=="win32" else "DejaVu Sans"
    mono="Consolas" if family=="Segoe UI" else "DejaVu Sans Mono"
    for name in ("TkDefaultFont","TkTextFont","TkMenuFont","TkHeadingFont","TkCaptionFont","TkSmallCaptionFont","TkIconFont","TkTooltipFont"):
        font.nametofont(name).configure(family=family,size=10)
    font.nametofont("TkFixedFont").configure(family=mono,size=10)
    root.option_add("*Text.background",p["input"])
    root.option_add("*Text.foreground",p["text"])
    root.option_add("*Text.insertBackground",p["accent"])
    root.option_add("*Text.selectBackground",p["selected"])
    root.option_add("*Text.selectForeground",p["text"])
    root.option_add("*Text.relief","flat")
    root.option_add("*Text.borderWidth",0)
    root.option_add("*Text.highlightThickness",1)
    root.option_add("*Text.highlightBackground",p["line"])
    root.option_add("*Text.highlightColor",p["accent"])
    root.option_add("*Text.padX",12)
    root.option_add("*Text.padY",10)
    root.option_add("*Text.font","TkFixedFont")
    root.option_add("*Listbox.background",p["input"])
    root.option_add("*Listbox.foreground",p["text"])
    root.option_add("*Listbox.selectBackground",p["selected"])
    root.option_add("*Listbox.selectForeground",p["text"])
    root.option_add("*Listbox.relief","flat")
    root.option_add("*Listbox.borderWidth",0)
    root.option_add("*Listbox.highlightThickness",1)
    root.option_add("*Listbox.highlightBackground",p["line"])
    root.option_add("*Listbox.highlightColor",p["accent"])
    root.option_add("*TCombobox*Listbox.background",p["input"])
    root.option_add("*TCombobox*Listbox.foreground",p["text"])
    root.option_add("*TCombobox*Listbox.selectBackground",p["selected"])
    root.option_add("*TCombobox*Listbox.selectForeground",p["text"])
    style=ttk.Style(root)
    style.theme_use("clam")
    style.configure(".",background=p["window"],foreground=p["text"],font=(family,10),
        bordercolor=p["line"],lightcolor=p["line"],darkcolor=p["line"],troughcolor=p["input"],
        focuscolor=p["accent"])
    style.configure("TFrame",background=p["window"])
    style.configure("TLabel",background=p["window"],foreground=p["text"])
    style.configure("Muted.TLabel",foreground=p["muted"])
    style.configure("Title.TLabel",font=(family,23,"bold"),foreground=p["text"])
    style.configure("Eyebrow.TLabel",font=(family,9,"bold"),foreground=p["accent"])
    style.configure("Panel.TFrame",background=p["panel"],borderwidth=1,relief="solid")
    style.configure("Panel.TLabel",background=p["panel"],foreground=p["text"])
    style.configure("Metric.TLabel",background=p["panel"],foreground=p["accent"],font=(family,21,"bold"))
    style.configure("MetricName.TLabel",background=p["panel"],foreground=p["muted"],font=(family,9,"bold"))
    style.configure("TLabelframe",background=p["window"],borderwidth=1,relief="solid")
    style.configure("TLabelframe.Label",background=p["window"],foreground=p["accent"],font=(family,10,"bold"))
    style.configure("TButton",background=p["panel"],foreground=p["text"],padding=(11,7),borderwidth=1)
    style.map("TButton",background=[("disabled",p["window"]),("pressed",p["selected"]),("active",p["hover"])],
        foreground=[("disabled",p["muted"])])
    style.configure("Primary.TButton",background=p["accent"],foreground=p["accent_text"],font=(family,10,"bold"),bordercolor=p["accent"])
    style.map("Primary.TButton",background=[("active","#87E6DB"),("pressed","#3FAE9F")],foreground=[("disabled",p["muted"])])
    for cls in ("TEntry","TCombobox"):
        style.configure(cls,fieldbackground=p["input"],foreground=p["text"],insertcolor=p["accent"],
            padding=(7,5),arrowcolor=p["muted"],background=p["panel"],selectbackground=p["selected"],selectforeground=p["text"])
        style.map(cls,fieldbackground=[("readonly",p["input"]),("disabled",p["panel"])],
            foreground=[("readonly",p["text"]),("disabled",p["muted"])],
            bordercolor=[("focus",p["accent"])])
    style.configure("TCheckbutton",background=p["window"],foreground=p["text"],
        indicatorcolor=p["input"],indicatorbackground=p["input"],padding=(3,3))
    style.map("TCheckbutton",indicatorcolor=[("selected",p["accent"])],background=[("active",p["window"])])
    style.configure("Treeview",background=p["input"],fieldbackground=p["input"],foreground=p["text"],
        rowheight=32,borderwidth=1)
    style.map("Treeview",background=[("selected",p["selected"])],foreground=[("selected",p["text"])])
    style.configure("Treeview.Heading",background=p["panel"],foreground=p["muted"],font=(family,9,"bold"),padding=(6,7))
    style.map("Treeview.Heading",background=[("active",p["hover"])])
    style.configure("TScrollbar",background=p["line"],troughcolor=p["input"],arrowcolor=p["muted"],borderwidth=0)
    style.configure("Workspace.TNotebook",background=p["window"],borderwidth=0,tabmargins=0)
    style.layout("Workspace.TNotebook.Tab",[])
    style.configure("Nav.TFrame",background=p["sidebar"])
    style.configure("NavGroup.TLabel",background=p["sidebar"],foreground=p["muted"],font=(family,8,"bold"))
    style.configure("Brand.TLabel",background=p["sidebar"],foreground=p["accent"],font=(family,18,"bold"))
    style.configure("BrandSub.TLabel",background=p["sidebar"],foreground=p["muted"],font=(family,9))
    style.configure("Nav.TButton",anchor="w",background=p["sidebar"],foreground=p["text"],
        relief="flat",borderwidth=0,padding=(11,6))
    style.map("Nav.TButton",background=[("active",p["hover"]),("pressed",p["selected"])])
    style.configure("ActiveNav.TButton",anchor="w",background=p["selected"],foreground=p["accent"],
        font=(family,10,"bold"),borderwidth=0,padding=(11,6))
    style.map("ActiveNav.TButton",background=[("active",p["selected"]),("pressed",p["selected"])])
    return style

class ScrollPage(ttk.Frame):
    """Canvas viewport preserves existing per-page grid/pack layouts at smaller sizes."""
    def __init__(self,parent):
        super().__init__(parent)
        p=PALETTE
        self.canvas=tk.Canvas(self,bg=p["window"],highlightthickness=0,borderwidth=0)
        vertical=ttk.Scrollbar(self,orient="vertical",command=self.canvas.yview)
        horizontal=ttk.Scrollbar(self,orient="horizontal",command=self.canvas.xview)
        self.canvas.configure(yscrollcommand=vertical.set,xscrollcommand=horizontal.set)
        self.canvas.grid(row=0,column=0,sticky="nsew")
        vertical.grid(row=0,column=1,sticky="ns")
        horizontal.grid(row=1,column=0,sticky="ew")
        self.rowconfigure(0,weight=1);self.columnconfigure(0,weight=1)
        self.body=ttk.Frame(self.canvas,padding=(2,4,14,12))
        self.window=self.canvas.create_window(0,0,window=self.body,anchor="nw")
        self.body.bind("<Configure>",self.fit)
        self.canvas.bind("<Configure>",self.fit)
        self._last_size=None

    def fit(self,event=None):
        size=(max(self.canvas.winfo_width(),self.body.winfo_reqwidth()),
              max(self.canvas.winfo_height(),self.body.winfo_reqheight()))
        if size!=self._last_size:
            self._last_size=size
            self.canvas.itemconfigure(self.window,width=size[0],height=size[1])
            self.canvas.configure(scrollregion=(0,0,*size))

class Workspace:
    """Navigation shell; Notebook remains available to existing code and GUI tests."""
    def __init__(self,root):
        self.root=root
        self.style=apply_theme(root)
        self.outer=ttk.Frame(root)
        self.outer.pack(fill="both",expand=True)
        self.sidebar=ttk.Frame(self.outer,style="Nav.TFrame",width=218)
        self.sidebar.pack(side="left",fill="y")
        self.sidebar.pack_propagate(False)
        brand=ttk.Frame(self.sidebar,style="Nav.TFrame",padding=(17,18,8,12))
        brand.pack(fill="x")
        ttk.Label(brand,text="CCOC / v2",style="Brand.TLabel").pack(anchor="w")
        ttk.Label(brand,text="CYBERTERMINAL WORKBENCH",style="BrandSub.TLabel").pack(anchor="w",pady=(3,0))
        self.navcanvas=tk.Canvas(self.sidebar,bg=PALETTE["sidebar"],highlightthickness=0,borderwidth=0)
        navscroll=ttk.Scrollbar(self.sidebar,orient="vertical",command=self.navcanvas.yview)
        navscroll.pack(side="right",fill="y",pady=(0,6))
        self.navcanvas.configure(yscrollcommand=navscroll.set)
        self.navcanvas.pack(fill="both",expand=True,padx=(8,4))
        self.navbody=ttk.Frame(self.navcanvas,style="Nav.TFrame",padding=(2,0,8,10))
        self.navwindow=self.navcanvas.create_window(0,0,window=self.navbody,anchor="nw")
        self.navcanvas.bind("<Configure>",lambda e:self.navcanvas.itemconfigure(self.navwindow,width=e.width))
        self.navbody.bind("<Configure>",lambda e:self.navcanvas.configure(scrollregion=self.navcanvas.bbox("all")))
        ttk.Label(self.sidebar,text="SHADOWRUN  /  THIRD EDITION\nUpdated by RHabenicht",style="NavGroup.TLabel",padding=(15,10)).pack(fill="x")
        self.main=ttk.Frame(self.outer,padding=(23,16,17,8))
        self.main.pack(side="left",fill="both",expand=True)
        header=ttk.Frame(self.main)
        header.pack(fill="x",pady=(0,12))
        self.actions=ttk.Frame(header)
        self.actions.pack(side="right",anchor="n",padx=(6,0))
        text=ttk.Frame(header)
        text.pack(side="left",fill="x",expand=True)
        self.group=tk.StringVar(value="CYBERDECKS")
        self.heading=tk.StringVar(value="Deck configuration")
        self.subtitle=tk.StringVar()
        ttk.Label(text,textvariable=self.group,style="Eyebrow.TLabel").pack(anchor="w")
        ttk.Label(text,textvariable=self.heading,style="Title.TLabel").pack(anchor="w",pady=(2,3))
        ttk.Label(text,textvariable=self.subtitle,style="Muted.TLabel",wraplength=490).pack(anchor="w")
        ttk.Separator(self.main).pack(fill="x",pady=(0,7))
        self.tabs=ttk.Notebook(self.main,style="Workspace.TNotebook")
        self.tabs.pack(fill="both",expand=True)
        self.pages={}
        self.buttons={}
        self.tabs.bind("<<NotebookTabChanged>>",self.sync)
        root.bind_all("<MouseWheel>",self.wheel,add="+")
        root.bind_all("<Button-4>",self.wheel,add="+")
        root.bind_all("<Button-5>",self.wheel,add="+")

    def page(self,name):
        page=ScrollPage(self.tabs)
        self.tabs.add(page,text=name)
        self.pages[name]=page
        return page.body

    def finish(self,save,load):
        for group,sections in GROUPS:
            ttk.Label(self.navbody,text=group,style="NavGroup.TLabel").pack(anchor="w",padx=11,pady=(10,4))
            for section in sections:
                if section not in self.pages: continue
                b=ttk.Button(self.navbody,text=TITLES[section][0] if section=="Custom order" else section,
                    style="Nav.TButton",command=lambda n=section:self.tabs.select(self.pages[n]))
                b.pack(fill="x",pady=1)
                self.buttons[section]=b
        ttk.Button(self.actions,text="Open deck",command=load).pack(side="left",padx=(0,5))
        ttk.Button(self.actions,text="Save deck",style="Primary.TButton",command=save).pack(side="left")
        self.sync()

    def sync(self,event=None):
        selected=self.tabs.select()
        if not selected:return
        name=self.tabs.tab(selected,"text")
        self.heading.set(TITLES.get(name,(name,""))[0])
        self.subtitle.set(TITLES.get(name,(name,""))[1])
        self.group.set(next((g for g,items in GROUPS if name in items),"WORKSPACE"))
        for n,b in self.buttons.items():b.configure(style="ActiveNav.TButton" if n==name else "Nav.TButton")

    def wheel(self,event):
        # Keep native text, list and tree scrolling intact.
        widget=self.root.winfo_containing(event.x_root,event.y_root)
        if widget is None or widget.winfo_class() in ("Text","Listbox","Treeview","TCombobox"):return
        node=widget; target=None
        while node is not None:
            if node==self.navcanvas or node==self.navbody:
                target=self.navcanvas;break
            if isinstance(node,ScrollPage):
                target=node.canvas;break
            node=getattr(node,"master",None)
        if target is not None:
            step=-1 if getattr(event,"num",None)==4 else 1 if getattr(event,"num",None)==5 else -int(event.delta/120) or (-1 if event.delta>0 else 1)
            target.yview_scroll(step,"units")
