unit Software_DB;

interface

type
  TProgramDescriptor = record
    Name : string;
    Multiplier : integer;
    Avail_Options : integer; // an Index into OptionGroups, containing lists of Options
  end;
  TOptionDescriptor = record
    Name : string;
    Actual_Rat_Mod : integer;
    Actual_Siz_Mod : integer;
    Design_Siz_Mod : integer;
    DataName : string;
    DataType : integer;
  end;
  TOptionGroup = set of byte;

  TProgramDescriptors = array[0..5000] of TProgramDescriptor;
  PProgramDescriptors = ^TProgramDescriptors;
  TProgramCategory = array[0..5000] of TProgramDescriptors;
  PProgramCategory = ^TProgramCategory;

const
  { Utilities }

  OperationalUtilities : array[0..21] of TProgramDescriptor = (
    (Name:'Analyze';              Multiplier: 3;  Avail_Options: 0),
    (Name:'Browse';               Multiplier: 1;  Avail_Options: 0),
    (Name:'Camo';                 Multiplier: 3;  Avail_Options: 0),
    (Name:'Commlink';             Multiplier: 1;  Avail_Options: 0),
    (Name:'Crash';                Multiplier: 3;  Avail_Options: 0),
    (Name:'Deception';            Multiplier: 2;  Avail_Options: 0),
    (Name:'Decrypt';              Multiplier: 1;  Avail_Options: 0),
    (Name:'Defuse';               Multiplier: 2;  Avail_Options: 0),
    (Name:'Encrypt';              Multiplier: 1;  Avail_Options: 0),
    (Name:'Evaluate';             Multiplier: 2;  Avail_Options: 0),
    (Name:'Mirrors';              Multiplier: 3;  Avail_Options: 0),
    (Name:'Purge';                Multiplier: 2;  Avail_Options: 0),
    (Name:'Read/Write';           Multiplier: 2;  Avail_Options: 0),
    (Name:'Redecorate';           Multiplier: 2;  Avail_Options: 0),
    (Name:'Relocate';             Multiplier: 2;  Avail_Options: 0),
    (Name:'Scanner';              Multiplier: 3;  Avail_Options: 0),
    (Name:'Sniffer';              Multiplier: 3;  Avail_Options: 0),
    (Name:'Snooper';              Multiplier: 2;  Avail_Options: 0),
    (Name:'Spoof';                Multiplier: 3;  Avail_Options: 0),
    (Name:'Swerve';               Multiplier: 3;  Avail_Options: 0),
    (Name:'Triangulation';        Multiplier: 2;  Avail_Options: 0),
    (Name:'Validate';             Multiplier: 4;  Avail_Options: 0) );

  SpecialUtilities : array[0..11] of TProgramDescriptor = (
    (Name:'BattleTac Matrixlink'; Multiplier: 5;  Avail_Options: 1),
    (Name:'Cellular Link';        Multiplier: 1;  Avail_Options: 1),
    (Name:'Compressor';           Multiplier: 2;  Avail_Options: 1),
    (Name:'Guardian';             Multiplier: 2;  Avail_Options: 1),
    (Name:'Laser Link';           Multiplier: 1;  Avail_Options: 1),
    (Name:'Maser Link';           Multiplier: 1;  Avail_Options: 1),
    (Name:'Microwave Link';       Multiplier: 1;  Avail_Options: 1),
    (Name:'Radio Link';           Multiplier: 1;  Avail_Options: 1),
    (Name:'Remote Control';       Multiplier: 3;  Avail_Options: 1),
    (Name:'Satellite Link';       Multiplier: 2;  Avail_Options: 1),
    (Name:'Sleaze';               Multiplier: 3;  Avail_Options: 1),
    (Name:'Track';                Multiplier: 8;  Avail_Options: 1) );

  OffensiveUtilities : array[0..9] of TProgramDescriptor = (
    (Name:'Attack-L';             Multiplier: 2;  Avail_Options: 2),
    (Name:'Attack-M';             Multiplier: 3;  Avail_Options: 2),
    (Name:'Attack-S';             Multiplier: 4;  Avail_Options: 2),
    (Name:'Attack-D';             Multiplier: 5;  Avail_Options: 2),
    (Name:'Black Hammer';         Multiplier: 20; Avail_Options: 3),
    (Name:'Erosion';              Multiplier: 3;  Avail_Options: 4),
    (Name:'Hog';                  Multiplier: 3;  Avail_Options: 5),
    (Name:'Killjoy';              Multiplier: 10; Avail_Options: 3),
    (Name:'Slow';                 Multiplier: 4;  Avail_Options: 4),
    (Name:'Steamroller';          Multiplier: 3;  Avail_Options: 6) );

  DefensiveUtilities : array[0..5] of TProgramDescriptor = (
    (Name:'Armor';                Multiplier: 3;  Avail_Options: 7),
    (Name:'Cloak';                Multiplier: 3;  Avail_Options: 8),
    (Name:'Lock-On';              Multiplier: 3;  Avail_Options: 8),
    (Name:'Medic';                Multiplier: 4;  Avail_Options: 9),
    (Name:'Restore';              Multiplier: 3;  Avail_Options: 10),
    (Name:'Shield';               Multiplier: 4;  Avail_Options: 7) );

  { Intrusion Countermeasures }

  WhiteIC : array[0..10] of TProgramDescriptor = (
    (Name:'Crippler (Acid)';      Multiplier: 6;  Avail_Options: 12),
    (Name:'Crippler (Binder)';    Multiplier: 6;  Avail_Options: 12),
    (Name:'Crippler (Jammer)';    Multiplier: 6;  Avail_Options: 12),
    (Name:'Crippler (Marker)';    Multiplier: 6;  Avail_Options: 12),
    (Name:'Data Bomb';            Multiplier: 5;  Avail_Options: 11),
    (Name:'Killer';               Multiplier: 8;  Avail_Options: 12),
    (Name:'Pavlov';               Multiplier: 4;  Avail_Options: 11),
    (Name:'Probe';                Multiplier: 3;  Avail_Options: 11),
    (Name:'Scout';                Multiplier: 5;  Avail_Options: 12),
    (Name:'Scramble';             Multiplier: 3;  Avail_Options: 11),
    (Name:'Tar baby';             Multiplier: 5;  Avail_Options: 11) );

  GrayIC : array[0..6] of TProgramDescriptor = (
    (Name:'Blaster';              Multiplier: 10; Avail_Options: 12),
    (Name:'Ripper (Acid-rip)';    Multiplier: 8;  Avail_Options: 12),
    (Name:'Ripper (Bind-rip)';    Multiplier: 8;  Avail_Options: 12),
    (Name:'Ripper (Jam-rip)';     Multiplier: 8;  Avail_Options: 12),
    (Name:'Ripper (Mark-rip)';    Multiplier: 8;  Avail_Options: 12),
    (Name:'Sparky';               Multiplier: 12; Avail_Options: 12),
    (Name:'Tar pit';              Multiplier: 7;  Avail_Options: 11) );

  TraceIC : array[0..0] of TProgramDescriptor = (
    (Name:'Trace';                Multiplier: 10; Avail_Options: 11) );

  BlackIC : array[0..3] of TProgramDescriptor = (
    (Name:'Black (Cerebropathic)';Multiplier: 16; Avail_Options: 12),
    (Name:'Black (Lethal)';       Multiplier: 25; Avail_Options: 12),
    (Name:'Black (Non-Lethal)';   Multiplier: 12; Avail_Options: 12),
    (Name:'Black (Psychotropic)'; Multiplier: 20; Avail_Options: 13) );

  Worms : array[0..5] of TProgramDescriptor = (
    (Name:'Crashworm';            Multiplier: 2;  Avail_Options: 14),
    (Name:'Dataworm';             Multiplier: 3;  Avail_Options: 14),
    (Name:'Deathworm';            Multiplier: 2;  Avail_Options: 14),
    (Name:'Spawnworm';            Multiplier: 2;  Avail_Options: 14),
    (Name:'Ringworm';             Multiplier: 2;  Avail_Options: 14),
    (Name:'Tapeworm';             Multiplier: 2;  Avail_Options: 14) );

  Frames : array[0..3] of TProgramDescriptor = (
    (Name:'Dumb frame';           Multiplier: 3;  Avail_Options: 15),
    (Name:'Smart frame';          Multiplier: 6;  Avail_Options: 15),
    (Name:'Agent';                Multiplier: 10; Avail_Options: 16),
    (Name:'IC Construct';         Multiplier: 3;  Avail_Options: 12) );

  UtilityCats : array[0..3] of PProgramDescriptors = ( @OffensiveUtilities, @DefensiveUtilities, @OperationalUtilities, @SpecialUtilities );
  UtilityCatNames : array[0..3] of string = ('Offensive',   'Defensive', 'Operational', 'Special' );
  UtilityCatHighs : array[0..3] of integer = ( High(OffensiveUtilities), High(DefensiveUtilities), High(OperationalUtilities), High(SpecialUtilities) );

  ICCats : array[0..3] of PProgramDescriptors = ( @WhiteIC, @GrayIC, @TraceIC, @BlackIC );
  ICCatNames : array[0..3] of string = ( 'White', 'Gray', 'Trace', 'Black' );
  ICCatHighs : array[0..3] of integer = ( High(WhiteIC), High(GrayIC), High(TraceIC), High(BlackIC) );

  // A list of all programs; has to be up to date for InitProgram to work on a specific program
  ProgramCats : array[0..9] of PProgramDescriptors = ( @OffensiveUtilities, @DefensiveUtilities, @OperationalUtilities, @SpecialUtilities, @WhiteIC, @GrayIC, @TraceIC, @BlackIC, @Worms, @Frames );
  ProgramCatNames : array[0..9] of string = ('Offensive', 'Defensive', 'Operational', 'Special', 'White', 'Gray', 'Trace', 'Black', 'Worms', 'Frames' );
  ProgramCatHighs : array[0..9] of integer = ( High(OffensiveUtilities), High(DefensiveUtilities), High(OperationalUtilities), High(SpecialUtilities), High(WhiteIC), High(GrayIC), High(TraceIC), High(BlackIC), High(Worms), High(Frames) );

  // All OptionGroups of Utilities imply options Adaptive, Bug-Ridden, Crashguard and Optimization
  // All OptionGroups of IC imply options Optimization, Sensitive, Armor, Shield, Shift and Trap
  UtilityBaseOptions = [0, 2, 4, 9];
  ICBaseOptions      = [2, 9, 12, 17, 22..24];
  FrameBaseOptions   = [2, 9, 14];
  OptionGroups : array[0..16] of TOptionGroup = (
    { Utility option groups }
    [7, 8, 5, 12, 13, 14],
    [14],
    [1, 3, 6, 8, 5, 10, 11, 15, 16],
    [8, 11, 16],
    [1, 8, 5, 11, 16],
    [8, 5, 11, 16],
    [8, 5, 15, 16],
    [],
    [8],
    [5],
    [8, 5],

    { IC option groups }
    [],                  // Reactive
    [18..21],            // Proactive
    [18..21, 25, 26],    // Black (Psychotropic)

    { Worm option groups }
    [9, 12],

    { Frame option groups }
    [],                  // Dumb/Smart
    [17, 19, 20, 22, 23] // Agents
     );

  // The Limit option (6) requires special handling because it is a Combo (Frame / IC / Persona / SK / AI)
  // As well as Expert Defense/Offense (19/20) ['No', '1', '2', '3']
  // And Psychotropy (26) [Cyberphobia, Frenzy, Judas, Pos. Cond.]
  // "Rating" = 65536; "Rating/2" = 32728; "-Rating" = -65536; "Rating*2" = 131072
  Rat_Mod_Rating = 65536;
  ProgramOptions : array[0..26] of TOptionDescriptor = (
    { Utility Options }
    (Name:'Adaptive';     Actual_Rat_Mod: 2;                       Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Area';         Actual_Rat_Mod: Rat_Mod_Rating;          Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varInteger),
    (Name:'Bug-Ridden';   Actual_Rat_Mod: 0;                       Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varInteger),
    (Name:'Chaser';       Actual_Rat_Mod: 1;                       Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Crashguard';   Actual_Rat_Mod: Rat_Mod_Rating;          Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varInteger),
    (Name:'DINAB';        Actual_Rat_Mod: Rat_Mod_Rating div 2;    Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varInteger),
    (Name:'Limit';        Actual_Rat_Mod: -1;                      Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Target';  DataType: varArray),
    (Name:'Noise';        Actual_Rat_Mod: -Rat_Mod_Rating;         Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varInteger),
    (Name:'One-Shot';     Actual_Rat_Mod: 0;                       Actual_Siz_Mod: -75; Design_Siz_Mod: 50;  DataName: '';        DataType: varArray),
    (Name:'Optimization'; Actual_Rat_Mod: 0;                       Actual_Siz_Mod: -50; Design_Siz_Mod: 100; DataName: '';        DataType: varArray),
    (Name:'Penetration';  Actual_Rat_Mod: 1;                       Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Selective';    Actual_Rat_Mod: 1;                       Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Passkey'; DataType: varString),
    (Name:'Sensitive';    Actual_Rat_Mod: 0;                       Actual_Siz_Mod: -50; Design_Siz_Mod: -50; DataName: 'Systems'; DataType: varString),
    (Name:'Sneak';        Actual_Rat_Mod: Rat_Mod_Rating*2;        Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varInteger),
    (Name:'Squeeze';      Actual_Rat_Mod: 1;                       Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Stealth';      Actual_Rat_Mod: Rat_Mod_Rating;          Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varInteger),
    (Name:'Targeting';    Actual_Rat_Mod: 2;                       Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),

    { IC Options }
    (Name:'Armor';          Actual_Rat_Mod: 2;                     Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Cascading-IC';   Actual_Rat_Mod: 3;                     Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Expert-Defense'; Actual_Rat_Mod: Rat_Mod_Rating;        Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varArray),
    (Name:'Expert-Offense'; Actual_Rat_Mod: Rat_Mod_Rating;        Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Rating';  DataType: varArray),
    (Name:'Party-Cluster';  Actual_Rat_Mod: 3;                     Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Shield';         Actual_Rat_Mod: 2;                     Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Shift';          Actual_Rat_Mod: 2;                     Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: '';        DataType: varArray),
    (Name:'Trap';           Actual_Rat_Mod: Rat_Mod_Rating;        Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Number';  DataType: varInteger),
    { Black (Psychotropic) Options }
    (Name:'Psychotropy';    Actual_Rat_Mod: 0;                     Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Type';    DataType: varArray),
    (Name:'Effect';         Actual_Rat_Mod: 0;                     Actual_Siz_Mod: 0;   Design_Siz_Mod: 0;   DataName: 'Description'; DataType: varString) );

  IncompatibleOptions : array[0..2] of TOptionGroup = (
    [3, 10],  // Chaser, Penetration
    [22, 23], // Shift, Shield
    [19, 20]  // Expert Defense, Expert Offense
  );

implementation

end.
