unit Programming_Engine;

interface

uses Software_Engine, Software_DB, ccoc_types, ccoc_routines, Character_Engine, ccoc_consts;

function GetProgramDesignSkill( Prog : TProgram ) : integer;
procedure CreateProgramPlanTask( var Task : TTask; Prog : TProgram );
procedure CreateCyberterminalProgramPlanTask( var Task : TTask; Rating, Multiplier : integer );
procedure CreateProgrammingTask( var Task : TTask; Prog : TProgram; Character : PCharacter );
procedure CreateCyberterminalProgrammingTask( var Task : TTask; Rating, Multiplier : integer; Character : PCharacter );
procedure CreateLoadSoftwareTask( var Task : TTask; Frame : TFrame );

implementation

uses StdCtrls;

function CheckProgramCategory( Cat : PProgramDescriptors; CatHigh : integer; itemid : string; SkillIndex : integer ) : integer;
var i : integer;
begin
     for i := 0 to CatHigh do
       if itemid = Cat^[i].Name then
       begin
            Result := SkillIndex;
            exit;
       end;
     Result := -1;
end;

function GetProgramDesignSkill( Prog : TProgram ) : integer;
var s : string;
begin
     s := Prog.Name.Caption;
     Result := CheckProgramCategory( @OperationalUtilities, High(OperationalUtilities), s, 8 ); if Result <> -1 then exit;
     Result := CheckProgramCategory( @DefensiveUtilities, High(DefensiveUtilities), s, 5 ); if Result <> -1 then exit;
     Result := CheckProgramCategory( @OffensiveUtilities, High(OffensiveUtilities), s, 6 ); if Result <> -1 then exit;
     Result := CheckProgramCategory( @SpecialUtilities, High(SpecialUtilities), s, 7 ); if Result <> -1 then exit;
     Result := CheckProgramCategory( @WhiteIC, High(WhiteIC), s, 10 ); if Result <> -1 then exit;
     Result := CheckProgramCategory( @GrayIC, High(GrayIC), s, 11 ); if Result <> -1 then exit;
     Result := CheckProgramCategory( @BlackIC, High(BlackIC), s, 12 ); if Result <> -1 then exit;
     Result := CheckProgramCategory( @TraceIC, High(TraceIC), s, 13 ); if Result <> -1 then exit;
     Result := CheckProgramCategory( @Worms, High(Worms), s, 16 ); if Result <> -1 then exit;
     if Prog._Type = 'frame' then
       Result := 14
     else
     if (Prog._Type = 'IC') and (s = 'IC Construct') then
       Result := 15;
end;

procedure CreateProgramPlanTask( var Task : TTask; Prog : TProgram );
var n : integer;
begin
     with Task do
     begin
          // Set a test in a Program Design Knowledge Skill
          SetSingleTest( Tests, GetProgramDesignSkill(Prog), 4 );
          n := InstalledOptionsCount(Prog);
          if n <> 0 then
            AddTestStep( Tests[0].Steps, 'Installed options', n );
          if Prog.Actual_Rating.Value < 4 then   AddTestStep( Tests[0].Steps, 'Rating 1-4', -1 );
          if Prog.Actual_Rating.Value >= 10 then AddTestStep( Tests[0].Steps, 'Rating 10+', +1 );

          BaseTime.n := (Prog.Actual_Rating.Value+n)*Prog.Multiplier;
          BaseTime.Units := tuHours;

          // Set a "Computer (Mp size)" tool
          SetSingleTool( Tools, 1, Prog.Design_Size div 10 );
     end;
end;

procedure CreateCyberterminalProgramPlanTask( var Task : TTask; Rating, Multiplier : integer );
begin
     if Rating = -1 then
     begin
          Task.BaseTime.n := 0;
     end else
       with Task do
       begin
            // Set a test in a Program Design Knowledge Skill
            SetSingleTest( Tests, 9, 4 );
//            SetLength( Tests[0].Steps, 1 );
            if Rating < 4 then   AddTestStep( Tests[0].Steps, 'Rating 1-4', -1 );
            if Rating >= 10 then AddTestStep( Tests[0].Steps, 'Rating 10+', +1 );

            BaseTime.n := Rating*Multiplier;
            BaseTime.Units := tuHours;

            // Set a "Computer (Mp size)" tool
            SetSingleTool( Tools, 1, Rating*Rating*Multiplier div 10 );
       end;
end;

function ProgrammingSuiteSize( Rating : integer ) : integer;
begin
     Result := Rating * Rating * 15;
end;

procedure CreateProgrammingTask( var Task : TTask; Prog : TProgram; Character : PCharacter{; PlanSuccesses : integer} );
var d : integer;
begin
     with Task do
     begin
          SetLength( Tests, 0 );
          // Complementary test
{          if Character.Tools[2] <> 0 then
            SetSingleTest( Tests, Character.Tools[2], 4 )   // Programming Suite Rating
          else
            SetSingleTest( Tests, Character.Tools[4], 4 );  // Mainframe Security Value
}            
          if (Character.Tools[2] <> 0) or (Character.Tools[4] <> 0) then
            SetSingleTest( Tests, -1, 4 );                   
          d := Length( Tests );

          // Set a test in Computers (Programming)
          AddTest( Tests, 0, Prog.Actual_Rating.Value );
          if Character.Tools[1] >= (Prog.Actual_Size.Value*2 + ProgrammingSuiteSize(Character.Tools[2])) then
            AddTestStep( Tests[d].Steps, 'Double Computer Memory', -2 );
{          if PlanSuccesses = 0 then
            AddTestStep( Tests[d].Steps, 'No programming plan', +2 )
          else
            AddTestStep( Tests[d].Steps, 'Plan Sucesses', -PlanSuccesses );
}
          if Character.Tools[3] = 1 then AddTestStep( Tests[d].Steps, 'Blue mainframe', -1 ) else
          if Character.Tools[3] = 1 then AddTestStep( Tests[d].Steps, 'Green mainframe', -2 ) else
          if Character.Tools[3] = 1 then AddTestStep( Tests[d].Steps, 'Orange mainframe', -3 ) else
          if Character.Tools[3] = 1 then AddTestStep( Tests[d].Steps, 'Red mainframe', -4 );

          // Before Rolling the Software Test, CCOC checks the Plan Sucesses (in its TFlatEditN box).
          // Then, according to the value, it sets the "Plan Sucesses" modifiers on this test.
          // Regardless of Plan Successes, a Plan Modifier will occur (either +2 or -Sucesses).
          // CCOC determines the modifier and then sets the *last* Step to be the Plan Modifier.
          // Thus, we create an empty Steps (must be the last one) that will later recieve values
          AddTestStep( Tests[d].Steps, '', 0 );

          BaseTime.n := Prog.Design_Size;
          BaseTime.Units := tuDays;

          // Set a "Computer (Mp size)" tool
          SetSingleTool( Tools, 1, Prog.Actual_Size.Value + ProgrammingSuiteSize( Character.Tools[2] ) );
     end;
end;

procedure CreateCyberterminalProgrammingTask( var Task : TTask; Rating, Multiplier : integer; Character : PCharacter{; PlanSuccesses : integer} );
var d : integer;
begin
     if Rating = -1 then
     begin
          Task.BaseTime.n := 0;
     end else
       with Task do
       begin
            SetLength( Tests, 0 );
            // Complementary test
{            if Character.Tools[2] <> 0 then
              SetSingleTest( Tests, Character.Tools[2], 4 )   // Programming Suite Rating
            else
              SetSingleTest( Tests, Character.Tools[4], 4 );  // Mainframe Security Value
}
            if (Character.Tools[2] <> 0) or (Character.Tools[4] <> 0) then
              SetSingleTest( Tests, -1, 4 );                   
            d := Length( Tests );

            // Set a test in Computers (Programming)
            AddTest( Tests, 0, Rating );
            if Character.Tools[1] >= (Rating*Rating*Multiplier*2 + ProgrammingSuiteSize(Character.Tools[2])) then
              AddTestStep( Tests[d].Steps, 'Double Computer Memory', -2 );
  {          if PlanSuccesses = 0 then
              AddTestStep( Tests[0].Steps, 'No programming plan', +2 )
            else
              AddTestStep( Tests[0].Steps, 'Plan Sucesses', -PlanSuccesses );

  }
            if Character.Tools[3] = 1 then AddTestStep( Tests[d].Steps, 'Blue mainframe', -1 ) else
            if Character.Tools[3] = 1 then AddTestStep( Tests[d].Steps, 'Green mainframe', -2 ) else
            if Character.Tools[3] = 1 then AddTestStep( Tests[d].Steps, 'Orange mainframe', -3 ) else
            if Character.Tools[3] = 1 then AddTestStep( Tests[d].Steps, 'Red mainframe', -4 );

            // Before Rolling the Software Test, CCOC checks the Plan Sucesses (in its TFlatEditN box).
            // Then, according to the value, it sets the "Plan Sucesses" modifiers on this test.
            // Regardless of Plan Successes, a Plan Modifier will occur (either +2 or -Sucesses).
            // CCOC determines the modifier and then sets the *last* Step to be the Plan Modifier.
            // Thus, we create an empty Steps (must be the last one) that will later recieve values
            AddTestStep( Tests[d].Steps, '', 0 );

            BaseTime.n := Rating*Rating*Multiplier;
            BaseTime.Units := tuDays;

            // Set a "Computer (Mp size)" tool
            SetSingleTool( Tools, 1, Rating*Rating*Multiplier + ProgrammingSuiteSize( Character.Tools[2] ) );
       end;
end;

procedure CreateLoadSoftwareTask( var Task : TTask; Frame : TFrame );
var i : integer;
    d : integer;
begin
     with Task do
     begin
          if Frame.LoadedUtilities.Count = 0 then
          begin
               Task.BaseTime.n := 0;
               exit;
          end;

          d := 0;
          for i := 0 to Frame.LoadedUtilities.Count-1 do
            inc( d, TProgram(Frame.LoadedUtilities[i]).Actual_Rating.Value );
          d := DivUp( d, Frame.LoadedUtilities.Count );
          BaseTime.n := d*d * 2;
          BaseTime.Units := tuDays;
          SetSingleTest( Tests, 0, d );
     end;
end;

end.
