"""Audited utility multipliers from Matrix utility tables.
Operational, special, offensive and defensive catalogs; Matrix pp. 163–164.
"""
from rules.program_market import offer

OPERATIONAL = {"Analyze":3,"Browse":1,"Camo":3,"Commlink":1,"Crash":3,
               "Deception":2,"Decrypt":1,"Defuse":2,"Encrypt":1,"Evaluate":2,
               "Mirrors":3,"Purge":2,"Read/Write":2,"Redecorate":2,"Relocate":2,
               "Scanner":3,"Sniffer":3,"Snooper":2,"Spoof":3,"Swerve":3,
               "Triangulation":2,"Validate":4}
SPECIAL = {"BattleTac Matrixlink":5,"Cellular Link":1,"Compressor":2,"Guardian":2,
           "Laser Link":1,"Maser Link":1,"Microwave Link":1,"Radio Link":1,"Remote Control":3,
           "Satellite Link":2,"Sleaze":3,"Track":8}
OFFENSIVE = {"Attack-L":2,"Attack-M":3,"Attack-S":4,"Attack-D":5,
             "Black Hammer":20,"Erosion":3,"Hog":3,"Killjoy":10,"Slow":4,"Steamroller":3}
DEFENSIVE = {"Armor":3,"Cloak":3,"Lock-On":3,"Medic":4,"Restore":3,"Shield":4}
UTILITIES = OPERATIONAL | SPECIAL | OFFENSIVE | DEFENSIVE
WORMS = {"Crashworm":2,"Dataworm":3,"Deathworm":2,"Spawnworm":2,"Ringworm":2,"Tapeworm":2}

def utility_offer(name,rating):
    return offer(rating,UTILITIES[name])
