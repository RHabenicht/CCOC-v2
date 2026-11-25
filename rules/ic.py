"""Matrix p. 165: IC size multipliers; base size only."""
from rules.programming import program_size
MULTIPLIERS = {"Black (Cerebropathic)":16,"Black (Lethal)":16,
               "Black (Non-lethal)":12,"Black (Psychotropic)":20,
               "Blaster":10,"Crippler":6,"Data Bomb":5,"Killer":8,
               "Pavlov":4,"Probe":3,"Ripper":8,"Scout":5,"Scramble":3,
               "Sparky":12,"Tar Baby":5,"Tar Pit":7,"Trace":10}

# Named variants share their base IC category's multiplier.
for variant in ("Acid","Binder","Jammer","Marker"):
    MULTIPLIERS[f"Crippler ({variant})"]=MULTIPLIERS["Crippler"]
for variant in ("Acid-rip","Bind-rip","Jam-rip","Mark-rip"):
    MULTIPLIERS[f"Ripper ({variant})"]=MULTIPLIERS["Ripper"]

def ic_size(name,rating):
    return program_size(rating,MULTIPLIERS[name])
