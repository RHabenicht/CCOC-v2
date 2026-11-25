unit Cyberterminal_Construction_Engine;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ccoc_routines, ccoc_types, Programming_Engine, Character_Engine,
  Terminal_Engine, ccoc_consts, g_engine, Contnrs, Rolling_Engine, Comctrls,
  StdCtrls, ExtCtrls, Task_Display_Engine;

type
  TDeckConstructionForm = class(TForm)
    Button1: TButton;
    GroupBox1: TGroupBox;
    GroupBox2: TGroupBox;
    ListBox1: TListBox;
    ScrollBox1: TScrollBox;
    Button2: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormKeyUp(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure ListBox1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
    Page : TDeckConstructionPage;
    FShowingHints : boolean;
    procedure FillParts;
  public
    { Public declarations }
    procedure Edit( ACharacter : PCharacter; ATerminal : PCyberterminal );
  end;

  TConstructionTaskEntry = array[0..9] of integer;

procedure CreateDesignTask( var Task : TTask; MPCP : integer; Modifier : integer; Character : PCharacter );
procedure CreateCookTask( var Task : TTask; Size, MPCP : integer; Character : PCharacter );

procedure CreateConstructionTasks( var Design, Plan, Software, Cook, Install : TTask; Index : integer; Terminal : PCyberterminal; Character : PCharacter );

const
  ConstructionTasks : array[0..24] of TConstructionTaskEntry = (
//  Notes: Installation tests imply Computer B/R (Skill index 2).
//         "Test" relates to a second test.
//         "Tgt" relates to the target number of the Computer B/R test.
//         "Tgt 2" Relates to the target number of "Test"
//  (Name                   D      Soft Rating      Multi            Time Unit        Time             Test                                                     Tgt              Tgt 2         Parts                                Tools )
    ({Active Memory}        -1,    -1,              -1,              tuHours,         0{Rating/200},   -1{Computer B/R},                                        4,               -1,           0{Rating*2.5},                       0 ),
    ({ASIST (hot)}          2,     esMPCP,          4,               tuDays,          esMPCP,          -1{Computer B/R},                                        esMPCP,          -1,           0{25*MPCP*MPCP},                     0 ),
    ({ASIST (cold)}         2,     esMPCP,          2,               tuDays,          esMPCP,          -1{Computer B/R},                                        esMPCP,          -1,           0{25*MPCP},                          0 ),
    ({Hardening}            3,     esRating,        8,               tuDays,          0{MPCP*Rating},  -1{Computer B/R},                                        esMPCP,          -1,           0{35*Rating*Rating},                 1 ),
    ({ICCM}                 1,     esMPCP,          4,               tuDays,          0{2*MPCP},       3{Computer B/R (4); Computer (Cybernetics) (MPCP)},      4,               esMPCP,       0{35*MPCP},                          1 ),
    ({Icon}                 0,     esRating,        2,               tuHours,         1,               -1{Computer B/R},                                        esRating,        -1,           0{35*Rating*Rating},                 0 ),
    ({I/O Speed}            0,     -1,              -1,              tuDays,          0{Rating/100},   -1{Computer B/R},                                        0{Rating/100},   -1,           0{35*Rating/10},                     0 ),
    ({Maser Interface}      0,     -1,              -1,              tuHours,         0{MPCP+4},       4{Computer B/R (MPCP); Electronics B/R (4)},             esMPCP,           4,           3000,                                0 ),
{8} ({Matrix Interface}     -1,    -1,              -1,              tuHours,         1,               -1{Computer B/R},                                        4,               -1,           35,                                  0 ),
    ({MPCP}                 0,     esMPCP,          8,               tuHours,         esMPCP,          -1{Computer B/R},                                        esMPCP,          -1,           0{35*MPCP*MPCP},                     1 ),
    ({Bod}                  0,     esRating,        3,               tuHours,         1,               -1{Computer B/R},                                        esRating,        -1,           0{35*Rating*Rating},                 0 ),
    ({Evasion}              1,     esRating,        3,               tuHours,         1,               -1{Computer B/R},                                        esRating,        -1,           0{35*Rating*Rating},                 0 ),
    ({Sensor}               0,     esRating,        2,               tuHours,         1,               -1{Computer B/R},                                        esRating,        -1,           0{35*Rating*Rating},                 0 ),
    ({Masking}              1,     esRating,        2,               tuHours,         1,               -1{Computer B/R},                                        esRating,        -1,           0{35*Rating*Rating},                 0 ),
    ({FUPs}                 -1,    -1,              -1,              tuHours,         1,               4{Computer B/R (4); Electronics B/R (4)},                4,                4,           0{235*Rating},                       0 ),
{15}({RAS}                  0,     -1,              -1,              tuHours,         esMPCP,          -1{Computer B/R},                                        4,               -1,           0{35*MPCP},                          0 ),
    ({Reality Filter}       2,     esMPCP,          10,              tuDays,          esMPCP,          3{Computer B/R (MPCP); Computer (Cybernetics) (MPCP)},   esMPCP,          esMPCP,       0{70*MPCP},                          1{Microtronics Shop, Biotech Kit} ),
    ({Response Increase}    1,     -1{esMPCP},      -1{Rating*2},    tuHours,         0{MPCP+Rating},  -1{Computer B/R},                                        0{Rating*2},     -1,           0{135*Rating},                       1 ),
    ({Storage Mem}          -1,    -1,              -1,              tuHours,         0{Rating/200},   -1{Computer B/R},                                        4,               -1,           esRating,                            0 ),
    ({Cell Int}             1,     -1,              -1,              tuHours,         0{MPCP+Rating},  4{Computer B/R (MPCP); Electronics B/R (Rating)},        esMPCP,          esRating,     0{35*Rating*Rating},                 0 ),
{20}({Radio Int}            0,     -1,              -1,              tuHours,         0{MPCP+Rating},  4{Computer B/R (MPCP); Electronics B/R (Rating)},        esMPCP,          esRating,     0{35*Rating*Rating},                 0 ),
    ({Sat Int}              2,     -1,              -1,              tuHours,         0{MPCP+Rating},  4{Computer B/R (MPCP); Electronics B/R (Rating)},        esMPCP,          esRating,     0{35*Rating*Rating},                 1 ),
    ({Laser Int}            0,     -1,              -1,              tuHours,         0{MPCP+4},       4{Computer B/R (MPCP); Electronics B/R (4)},             esMPCP,          4,            560,                                 0 ),
    ({Micro Int}            1,     -1,              -1,              tuHours,         0{MPCP+4},       4{Computer B/R (MPCP); Electronics B/R (4)},             esMPCP,          4,            560,                                 1 ),
    ({Signal Amp}           -1,    -1,              -1,              tuHours,         1,               4{Computer B/R (MPCP); Electronics B/R (Rating)},        4,               esRating,     35,                                  0 )
  );

implementation

{$R *.dfm}

procedure CreateDesignTask( var Task : TTask; MPCP : integer; Modifier : integer; Character : PCharacter );
begin
     if Modifier = -1 then
     begin
          Task.BaseTime.n := 0;
     end else
     begin
          with Task do
          begin
               // Set a test in Cyberterminal Design
               SetSingleTest( Tests, 1, (MPCP div 2)+Modifier );
               BaseTime.n := MPCP * 2;
               BaseTime.Units := tuHours;
          end;
     end;
end;

procedure CreateCookTask( var Task : TTask; Size, MPCP : integer; Character : PCharacter );
begin
     with Task do
     begin
          // Set a test in Computer B/R
          SetSingleTest( Tests, 2, 4 );
          BaseTime.n := MPCP;
          BaseTime.Units := tuDays;
          Parts := 'OMC @ Size: ' + IntToStr(Size div 2);
          SetLength( Tools, 2 );
          Tools[0].Tool := 0;
          Tools[0].Rating := 1;
          Tools[1].Tool := 1;
          Tools[1].Rating := Size;
     end;
end;

procedure CreateConstructionTasks( var Design, Plan, Software, Cook, Install : TTask; Index : integer; Terminal : PCyberterminal; Character : PCharacter );
var TaskEntry : TConstructionTaskEntry;
    i : integer;

  function Parse( n : integer ) : integer;
  begin
       if n = esMPCP then
         Result := Terminal.MPCP.Rating
       else
       if n = esRating then
         with Terminal^ do
         case Index of
           0:  Result := A_Memory.Rating;
//           1:  Result := 0; // ASIST
//           2:  Result := 0; // ASIST
           3:  Result := Hardening.Rating;
//           4:  Result := 0; // ICCM
           5:  Result := Icon.Rating;
           6:  Result := IO.Rating;
//           7:  Result := 0; // Maser Interface
           9:  Result := MPCP.Rating;
           10:  Result := Bod.Rating;
           11:  Result := Evasion.Rating;
           12:  Result := Sensor.Rating;
           13:  Result := Masking.Rating;
           14:  Result := FUPs.Rating;
//           15:  Result := 0; // RAS
//           16:  Result := 0; // R-Filter
           17:  Result := R_Increase.Rating;
           18:  Result := S_Memory.Rating;
           19:  Result := Cell_Int.Rating;
           20:  Result := Radio_Int.Rating;
           21:  Result := Satellite_Int.Rating;
//           22:  Result := Laser_Int.Rating;
//           23:  Result := Microwave_Int.Rating;
           24:  Result := Signal_Amp.Rating;
         else
           Result := 0;
         end
       else
         Result := n;
  end;

begin
     with Terminal^ do
     begin
          TaskEntry := ConstructionTasks[Index];
          CreateDesignTask( Design, MPCP.Rating, Parse(TaskEntry[ctDesignMod]), Character );
          CreateCyberterminalProgramPlanTask( Plan, Parse(TaskEntry[ctSoftRating]), Parse(TaskEntry[ctMulti]) );
          CreateCyberterminalProgrammingTask( Software, Parse(TaskEntry[ctSoftRating]), Parse(TaskEntry[ctMulti]), Character );
          if TaskEntry[ctSoftRating] <> -1 then
            CreateCookTask( Cook, Parse(TaskEntry[ctSoftRating])*Parse(TaskEntry[ctSoftRating])*Parse(TaskEntry[ctMulti]), MPCP.Rating, Character )
          else
            Cook.BaseTime.n := 0;
          with Install do
          begin
               BaseTime.n := Parse(TaskEntry[ctTime]);
               BaseTime.Units :=Parse(TaskEntry[ctTimeUnit]);
               SetLength( Tests, 1 + integer( TaskEntry[ctTest]<>-1 ) );
               // Setting Computer B/R
               i := Character.Tools[5] - Parse(TaskEntry[ctTools]);
               with Tests[0] do
               begin
                    Skill := 2;
                    BaseTgt := Parse(TaskEntry[ctTgt]);
                    if i > 0 then
                      AddTestStep( Steps, 'Better tools', 1-i*2 );
               end;
               if TaskEntry[ctTest]<>-1 then
               begin
                    with Tests[1] do
                    begin
                         Skill := Parse(TaskEntry[ctTest]);
                         BaseTgt := Parse(TaskEntry[ctTgt2]);
                         if i > 0 then
                           AddTestStep( Steps, 'Better tools', 1-i*2 );
                    end;
               end;

               Parts := IntToStr( Parse(TaskEntry[ctParts]) );
               SetSingleTool( Tools, 5, Parse(TaskEntry[ctTools]) );
          end;

          case Index of
            0: begin
                    // Active Memory
                    Install.BaseTime.n := DivUp( A_Memory.Rating, 200 );
                    Install.Parts := IntToStr( A_Memory.Rating*25 div 10 );
               end;
            1: begin
                    // ASIST (hot)
                    Install.Parts := IntToStr( MPCP.Rating*MPCP.Rating*25 );
               end;
            2: begin
                    // ASIST (cold)
                    Install.Parts := IntToStr( MPCP.Rating*25 );
               end;
            3: begin
                    // Hardening
                    Install.BaseTime.n := MPCP.Rating * Hardening.Rating;
                    Install.Parts := IntToStr( Hardening.Rating*Hardening.Rating*35 );
               end;
            4: begin
                    // ICCM
                    Install.BaseTime.n := 2 * MPCP.Rating;
                    Install.Parts := IntToStr( MPCP.Rating*35 );
               end;
            5: begin
                    // Icon
                    Install.Parts := IntToStr( Icon.Rating*Icon.Rating*35 );
               end;
            6: begin
                    // I/O Speed
                    Install.BaseTime.n := DivUp( IO.Rating, 100 );
                    Install.Tests[0].BaseTgt := DivUp( IO.Rating, 100 );
                    Install.Parts := IntToStr( 35*IO.Rating div 10 );
               end;
            7: begin
                    // Maser Interface
                    Install.BaseTime.n := 4 + MPCP.Rating;
               end;
            9: begin
                    // MPCP
                    Install.Parts := IntToStr( 35*MPCP.Rating*MPCP.Rating );
               end;
            10, 11, 12, 13:
               begin
                    // BESM
                    case Index of
                      10: i := Bod.Rating;
                      11: i := Evasion.Rating;
                      12: i := Sensor.Rating;
                      13: begin
                               i := integer( SASS <> '');
                               if i = 1 then
                               begin
                                    CreateDesignTask( Design, MPCP.Rating, Parse(TaskEntry[ctDesignMod])+1, Character );
                                    CreateCyberterminalProgramPlanTask( Plan, Parse(TaskEntry[ctSoftRating]), Parse(TaskEntry[ctMulti])+1 );
                                    CreateCyberterminalProgrammingTask( Software, Parse(TaskEntry[ctSoftRating]), Parse(TaskEntry[ctMulti])+1, Character );
                               end;

                               i := Masking.Rating;
                          end;
                    end;
                    Install.Parts := IntToStr( 35*i*i );
               end;
           14: begin
                    // FUPs
                    Install.Parts := IntToStr( 235*FUPs.Rating );
               end;
           15: begin
                    // RAS
                    Install.Parts := IntToStr( 35*MPCP.Rating );
               end;
           16: begin
                    // Reality Filter
                    Install.Parts := IntToStr( 70*MPCP.Rating );
                    SetLength( Install.Tools, 2 );
                    with Install.Tools[1] do
                    begin
                         Tool := 6;
                         Rating := 0;
                    end;
                    i := Character.Tools[6];
                    if i > 0 then
                      AddTestStep( Install.Tests[1].Steps, 'Better tools', 1-i*2 );
               end;
           17: begin
                    // Response Increase
                    CreateCyberterminalProgramPlanTask( Plan, MPCP.Rating, R_Increase.Rating*2 );
                    CreateCyberterminalProgrammingTask( Software, MPCP.Rating, R_Increase.Rating*2, Character );

                    Install.BaseTime.n := MPCP.Rating + R_Increase.Rating;
                    Install.Tests[0].BaseTgt := R_Increase.Rating*2;
                    Install.Parts := IntToStr( 135*R_Increase.Rating );
               end;
           18: begin
                    // Storage Memory
                    Install.BaseTime.n := DivUp( A_Memory.Rating, 200 );
               end;
           19..21:
               begin
                    // Cell, Radio, Sat
                    i := Parse( esRating );
                    Install.BaseTime.n := MPCP.Rating + i;
                    Install.Parts := IntToStr( 35*i*i );
               end;
           22, 23:
               begin
                    // Laser, Micro
                    Install.BaseTime.n := MPCP.Rating + 4;
               end;
          end;
     end;
end;

procedure TDeckConstructionForm.FillParts;
begin
     with Page.FTerminal^, ListBox1 do
     begin
          if MPCP.Rating <> 0 then AddItem( 'MPCP', TObject(9) );
          if Bod.Rating <> 0 then AddItem( 'Bod', TObject(10) );
          if Evasion.Rating <> 0 then AddItem( 'Evasion', TObject(11) );
          if Sensor.Rating <> 0 then AddItem( 'Sensor', TObject(12) );
          if Masking.Rating <> 0 then AddItem( 'Masking', TObject(13) );
          if ASIST.Rating <> 0 then
            AddItem( 'ASIST', TObject(1) )
          else
            AddItem( 'ASIST', TObject(2) );
          if IO.Rating <> 0 then AddItem( 'IO', TObject(6) );
          if Hardening.Rating <> 0 then AddItem( 'Hardening', TObject(4) );
          if ICCM.Rating <> 0 then AddItem( 'ICCM', TObject(5) );
          if R_Filter.Rating <> 0 then AddItem( 'Reality Filter', TObject(16) );
          if R_Increase.Rating <> 0 then AddItem( 'Response Increase', TObject(17) );
          if RAS.Rating <> 0 then AddItem( 'RAS', TObject(15) );
          if A_Memory.Rating <> 0 then AddItem( 'Active Memory', TObject(0) );
          if S_Memory.Rating <> 0 then AddItem( 'Storage Memory', TObject(18) );
          if Matrix_Int.Rating <> 0 then AddItem( 'Matrix Interface', TObject(8) );
          if FUPs.Rating <> 0 then AddItem( 'FUPs', TObject(14) );
          if Cell_Int.Rating <> 0 then AddItem( 'Cellular Interface', TObject(19) );
          if Laser_Int.Rating <> 0 then AddItem( 'Laser Interface', TObject(22) );
          if Microwave_Int.Rating <> 0 then AddItem( 'Microwave Interface', TObject(23) );
          if Radio_Int.Rating <> 0 then AddItem( 'Radio Interface', TObject(20) );
          if Satellite_Int.Rating <> 0 then AddItem( 'Satellite Interface', TObject(21) );
          if Maser_Int.Rating <> 0 then AddItem( 'Maser Interface', TObject(7) );
          if Signal_Amp.Rating <> 0 then AddItem( 'Signal Amplifier', TObject(24) );
     end;
end;

procedure TDeckConstructionForm.Edit(ACharacter: PCharacter; ATerminal: PCyberterminal);
begin
     Page.FCharacter := ACharacter;
     Page.FTerminal := ATerminal;
     FillParts;
     ListBox1.ItemIndex := 0;
     ListBox1Click(nil);
end;

procedure TDeckConstructionForm.FormCreate(Sender: TObject);
begin
     Page := TDeckConstructionPage.Create( ScrollBox1 );
     Page.Parent := ScrollBox1;
     KeyPreview := true;
     FShowingHints := false;
end;

procedure TDeckConstructionForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
     if not Page.AdvRoll and (Key = VK_SHIFT) then
     begin
          Page.ToggleAdvRoll( true );
     end;
end;

procedure TDeckConstructionForm.FormKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
     if not(ssShift in Shift) then
     begin
          Page.ToggleAdvRoll( false );
     end;
end;

procedure TDeckConstructionForm.ListBox1Click(Sender: TObject);
begin
     with Page do
     begin
          Cleanup;

          FReduceTgt := -1;
          CreateConstructionTasks( Design, Plan, Software, Cook, Install, integer(ListBox1.Items.Objects[ListBox1.ItemIndex]), FTerminal, FCharacter );
          Height := Page.PaintCalc( Page.Canvas );
          CreateControls;
     end;
end;

procedure TDeckConstructionForm.Button2Click(Sender: TObject);
begin
     FShowingHints := not FShowingHints;
     if FShowingHints then
     begin
          Button2.Caption := 'Hide Hints';
          ScrollBox1.VertScrollBar.Position := 0;
          Page.ShowHints;
     end else
     begin
          Button2.Caption := 'Show Hints';
          Page.HideHints;
     end;
end;

procedure TDeckConstructionForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
     Page.HideHints;
end;

end.
