unit ccoc_types;

interface

uses Controls, StdCtrls, SysUtils;

type
  TCatDesc = record
    Name : string;
    Index : integer; // Starting index
    Entries : integer;
  end;
  TCatDescArray = array[0..0] of TCatDesc;
  PCatDescArray = ^TCatDescArray;

  
  TRatingPrice = record
    Rating : integer;
    Cost : integer;
  end;
  TRatingPriceEssence = record
    Rating : integer;
    Cost : integer;
    Essence : extended;
  end;


  TSRTimeUnit = integer; // (tuHours, tuDays, tuMonths)
  TSRTime = record
    n : integer;
    Units : TSRTimeUnit;
  end;

  TTestStep = record
    Name : string;
    Modifier : integer;
  end;
  TTestSteps = array of TTestStep;
  TTest = record
    Skill : integer;
    BaseTgt : integer;
    Steps : TTestSteps;
    Edit : TControl;
  end;
  PTest = ^TTest;
  TTool = record
    Tool : integer;
    Rating : integer
  end;
  TTests = array of TTest;
  TTools = array of TTool;

  TTask = record
    BaseTime : TSRTime;
    Tests : TTests;
    Parts : string;
    Tools : TTools;
  end;
  PTask = ^TTask;

  EParsingException = class( Exception );

  TToggleAdvProc = procedure( Shift : boolean ) of object;

implementation

end.
