unit Task_Display_Engine;

interface

uses
  Controls, ccoc_types, Contnrs, G_Engine, Graphics, Classes, Terminal_Engine,
  Character_Engine, StdCtrls, ComCtrls, ccoc_consts, ccoc_routines, Windows,
  Rolling_Engine, SysUtils, Forms;

type
  TDeckConstructionPage = class( TCustomControl )
  private
    RollButtons : TComponentList;
    TestLabels : TComponentList;
    Hints : array[0..3] of TFlatHintWindow;
    procedure Roll( Dice, BaseTgt : integer; Steps : TTestSteps; AResultEdit : TFlatEditN; RollButton : TFlatButton );
    procedure InternalInfoClick( Sender : TObject );
    procedure InternalRollClick( Sender : TObject );
    procedure InternalDesignOptionsClick( Sender : TObject );
    procedure InternalEditChange( Sender : TObject );
    procedure CreateTaskControls(var Task: TTask; var y: integer; TaskIndex : integer);
    procedure HandleDesignReductions(var FSteps: TTestSteps; SrcSteps: TTestSteps; IsCookTest : boolean);
    function  GetTestTgt( Test : TTest; Context : integer ) : integer;
  protected
    procedure Paint; override;
  public
    Design, Plan, Software, Cook, Install, LoadSoftware : TTask;
    AdvRoll : boolean;
    Lines : TStringList;
    FTerminal : PCyberterminal;
    FCharacter : PCharacter;
    FReduceTgt : integer;
    procedure CreateControls;
    function  PaintCalc( Canvas : TCanvas ) : integer;
    procedure Cleanup;
    procedure HideHints;
    procedure ShowHints;
    procedure UpdateTestLabels;
    procedure ToggleAdvRoll( Shift : boolean );
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property Canvas;
  end;

  TDetailsWindow = class( TMenuWindow )
  private
    function FormatTime(Time: TSRTime): string;
  protected
    procedure Paint; override;
    procedure CreateParams( var Params : TCreateParams ); override;
  public
    FTask : PTask;
    FTimeSuccesses : integer;
    FRealizationTime : TSRTime;
    procedure CalcDimensions;
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

  TDesignOptionsWindow = class( TMenuWindow )
  private
    Loading : integer;
    FRadioButton1,
    FRadioButton2 : TRadioButton;
    FTrackBar : TTrackBar;
    FTrackBarEnabled : boolean;
    procedure InternalRadioClick( Sender : TObject );
    procedure InternalTrackBarClick( Sender : TObject );
    procedure DrawText;
  protected
    procedure Paint; override;
  public
    FReduceCookTgt : PInteger;  // -1 means Reduce Time; any other number means Reduce Cook Tgt
    procedure Init;
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

  TDeckConstructionForm = class( TCustomForm )
  private
    FShowingHints : boolean;
    procedure InternalHintsClick( Sender : TObject );
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift : TShiftState); override;
  public
    FPage : TDeckConstructionPage;
    FCloseButton : TButton;
    FHintsButton : TButton;
    procedure Init;
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;


implementation

function Min( a, b : integer ) : integer;
begin
     if a < b then
       Result := a
     else
       Result := b;
end;

{ TDeckConstructionPage }

constructor TDeckConstructionPage.Create(AOwner: TComponent);
begin
     inherited;
     Width := 270;
     RollButtons := TComponentList.Create( false );
     TestLabels := TComponentList.Create( false );
     AdvRoll := false;
end;

function SumFlatTgt( Test : TTest ) : integer; overload;
var i : integer;
begin
     Result := 0;
     for i := 0 to High(Test.Steps) do
       dec( Result, Test.Steps[i].Modifier );
     Result := Test.BaseTgt - Result;
     if Result < 2 then
       Result := 2;
end;

function SumFlatTgt( BaseTgt : integer; Steps : TTestSteps ) : integer; overload;
var i : integer;
begin
     Result := 0;
     for i := 0 to High(Steps) do
       dec( Result, Steps[i].Modifier );
     Result := BaseTgt - Result;
     if Result < 2 then
       Result := 2;
end;

procedure TDeckConstructionPage.CreateTaskControls( var Task : TTask; var y : integer; TaskIndex : integer );
const
  Widths : array[0..2] of integer = (156, 50, 50);
var i, d : integer;
begin
     with TFlatButton.Create( Self ) do
     begin
          SetBounds( 270-13-PanelMarginX, y+3, 13, 13 );
          FCaption := '?';
          Tag := integer( @Task );
          FOnChange := InternalInfoClick;
          Parent := Self;
     end;
     d := y+27;
     for i := 0 to High( Task.Tests ) do
     begin
          with TestLabels do
            with TFlatLabel(Items[ Add( TFlatLabel.Create( Self ) ) ]) do
            begin
                 SetBounds( LeftMargin, d, Widths[0], 16 );
                 if Task.Tests[i].Skill = -1 then
//                   Caption := 'Complementary Test (4)'
                   Hint := 'Complementary Test'
                 else
//                   Caption := SkillStrings[ Task.Tests[i].Skill ] + ' (' + IntToStr(Task.Tests[i].BaseTgt) + ')';
                   Hint := SkillStrings[ Task.Tests[i].Skill ];
                 Color := clWhite;
                 Parent := Self;
                 Tag := integer( @Task.Tests[i] );
                 HelpContext := TaskIndex;
            end;
          Task.Tests[i].Edit := TFlatEditN.Create( Self );
          with TFlatEditN( Task.Tests[i].Edit ) do
          begin
               SetBounds( LeftMargin+Widths[0]-1, d, Widths[1], 16 );
               FOnChange := InternalEditChange;
               Parent := Self;
          end;
          with RollButtons do
            with TFlatButton(Items[ Add( TFlatButton.Create( Self ) ) ]) do
            begin
                 SetBounds( LeftMargin+Widths[0]+Widths[1]-2, d, Widths[2], 16 );
                 FCaption := 'Roll';
                 // HelpContext contains the TaskIndex (the "context" in which this test is performed)
                 // Tag contains a pointer to the test this Roll-button is associated with (PTask)
                 HelpContext := TaskIndex;
                 Tag := integer( @Task.Tests[i] );
                 FOnChange := InternalRollClick;
                 Parent := Self;
            end;
          inc( d, 15 );
     end;
     inc( y, Length(Task.Tests)*ItemSpacing+ PanelSpacing+37 );
end;

procedure TDeckConstructionPage.CreateControls;
var y : integer;
begin
     // Creates these controls for each Task :
     // a TFlatButton to display popup-window with Task information (time, tools, parts)

     // Creates these controls for each Test :
     // a TFlatLabel, to display Skill name
     // a TFlatEditN, to contain number of successes
     // a TFlatButton, "Roll". Holding Shift down will change it to "Adv. Roll"

     y := 0;
     if Design.BaseTime.n <> 0 then
     begin
          with TFlatButton.Create( Self ) do
          begin
               SetBounds( 270-27-PanelMarginX, y+3, 13, 13 );
               FCaption := '...';
               FOnChange := InternalDesignOptionsClick;
               Parent := Self;
          end;
          CreateTaskControls( Design, y, tiDesign );
     end;
     if Plan.BaseTime.n <> 0 then
       CreateTaskControls( Plan, y, tiPlan );
     if Software.BaseTime.n <> 0 then
       CreateTaskControls( Software, y, tiSoftware );
     if Cook.BaseTime.n <> 0 then
       CreateTaskControls( Cook, y, tiCook );
     if Install.BaseTime.n <> 0 then
       CreateTaskControls( Install, y, tiInstall );
     if LoadSoftware.BaseTime.n <> 0 then
       CreateTaskControls( LoadSoftware, y, tiLoadSoftware );

     UpdateTestLabels;
end;

procedure TDeckConstructionpage.Cleanup;
var i : integer;
    Control : TControl;
begin
     // Free all controls
     for i := ControlCount-1 downto 0 do
     begin
          Control := Controls[i];
          RemoveControl( Control );
          Control.Free;
     end;

     // Free all tasks
     FreeTask( Design );
     FreeTask( Plan );
     FreeTask( Software );
     FreeTask( Cook );
     FreeTask( Install );
     FreeTask( LoadSoftware );
end;

procedure TDeckConstructionPage.Paint;
begin
     inherited;
     PaintCalc( Canvas );
end;

function TDeckConstructionPage.PaintCalc(Canvas: TCanvas): integer;
var y : integer;
begin
     y := 0;
     if Design.BaseTime.n <> 0 then
       inc( y, PaintCatHeader( Canvas, 'Design Task', 0, y, 270, Length(Design.Tests) )+ PanelSpacing );
     if Plan.BaseTime.n <> 0 then
       inc( y, PaintCatHeader( Canvas, 'Plan Task', 0, y, 270, Length(Plan.Tests) )+ PanelSpacing );
     if Software.BaseTime.n <> 0 then
       inc( y, PaintCatHeader( Canvas, 'Software Task', 0, y, 270, Length(Software.Tests) )+ PanelSpacing );
     if Cook.BaseTime.n <> 0 then
       inc( y, PaintCatHeader( Canvas, 'Cook Task', 0, y, 270, Length(Cook.Tests) )+ PanelSpacing );
     if Install.BaseTime.n <> 0 then
       inc( y, PaintCatHeader( Canvas, 'Install Task', 0, y, 270, Length(Install.Tests) )+ PanelSpacing );
     if LoadSoftware.BaseTime.n <> 0 then
       inc( y, PaintCatHeader( Canvas, 'Load Software Task', 0, y, 270, Length(LoadSoftware.Tests) ) + PanelSpacing );
     Result := y;
end;

procedure TDeckConstructionPage.InternalInfoClick(Sender: TObject);
var r : TRect;
    p : TPoint;
    i : integer;
begin
     with TDetailsWindow.CreateNew(Self) do
     begin
          with TFlatButton(Sender) do
          begin
               r.TopLeft := ClientToScreen( Point(0,0) );
               r.BottomRight := ClientToScreen( Point(Width,Height) );
               p := ClientToScreen( Point(0, Height) );
          end;
          FTask := PTask(TFlatButton(Sender).Tag);

          if (FTask = @Design) and (FReduceTgt <> -1) then
          begin
               if TFlatEditN( FTask^.Tests[0].Edit ).Value = 0 then
                 FTimeSuccesses := 0
               else
                 FTimeSuccesses := 1;
          end else
          begin
               if FTask = @Software then
                 FTimeSuccesses := TFlatEditN( FTask^.Tests[ High(Software.Tests) ].Edit ).Value
               else
               begin
                    FTimeSuccesses := TFlatEditN( FTask^.Tests[0].Edit ).Value;
                    // All tests must succeseed
                    for i := 0 to High( FTask^.Tests ) do
                      if TFlatEditN( FTask^.Tests[i].Edit ).Value = 0 then
                      begin
                           FTimeSuccesses := 0;
                           Break;
                      end;
               end;
          end;

          if FTimeSuccesses = 0 then
          begin
               FRealizationTime := GetRealizationTime( FTask.BaseTime.Units );
          end;
          CalcDimensions;
          TrackPopupForm( p, Width, Height, Monitor.WorkareaRect, r );
          SetBounds( p.x, p.y, Width, Height );

          Show;
     end;
end;

procedure TDeckConstructionPage.ToggleAdvRoll(Shift: boolean);
var s : string;
    i : integer;
begin
     if Shift = AdvRoll then
       exit;
     AdvRoll := Shift;
     if Shift then
       s := 'Adv. Roll'
     else
       s := 'Roll';
     for i := 0 to RollButtons.Count-1 do
     begin
          with TFlatButton(RollButtons[i]) do
          begin
               FCaption := s;
               Refresh;
          end;
     end;
end;

destructor TDeckConstructionPage.Destroy;
begin
     Cleanup;
     RollButtons.Free;
     TestLabels.Free;
     inherited;
end;

procedure TDeckConstructionPage.HandleDesignReductions( var FSteps : TTestSteps; SrcSteps : TTestSteps; IsCookTest : boolean );
var i : integer;
begin
     // Duplicating the array
     SetLength( FSteps, Length(SrcSteps) );
     for i := 0 to High(FSteps) do
     begin
          FSteps[i] := SrcSteps[i];
     end;

     if FReduceTgt <> -1 then
     begin
          if IsCookTest then
            i := FReduceTgt
          else
            i := TFlatEditN(Design.Tests[0].Edit).Value - FReduceTgt;

          i := i div 2;

          if i <> 0 then
            AddTestStep( FSteps, 'Design Successes', -i )
     end;
end;

procedure TDeckConstructionPage.InternalRollClick(Sender: TObject);
var Test : TTest;
    Dice : integer;
    i : integer;
    FSteps : TTestSteps;
begin
     Test := PTest(TFlatButton(Sender).Tag)^;
     if Test.Skill <> -1 then
       Dice := FCharacter.Skills[ Test.Skill ]
     else
       Dice := 0;
     case TFlatButton(Sender).HelpContext of
       tiDesign:   Roll( Dice, Test.BaseTgt, Test.Steps, TFlatEditN( Test.Edit ), TFlatButton(Sender) );
       tiPlan:     Roll( Dice, Test.BaseTgt, Test.Steps, TFlatEditN( Test.Edit ), TFlatButton(Sender) );
       tiSoftware: if Test.Skill = -1 then
                   begin
                        if (FCharacter.Tools[2] <> 0) then
                          Roll( FCharacter.Tools[2], Test.BaseTgt, Test.Steps, TFlatEditN( Test.Edit ), TFlatButton(Sender) )
                        else
                          Roll( FCharacter.Tools[4], Test.BaseTgt, Test.Steps, TFlatEditN( Test.Edit ), TFlatButton(Sender) )
                   end else
                   begin
                        i := TFlatEditN(Plan.Tests[0].Edit).Value;  // Number of Plan Sucesses
                        if i = 0 then
                        begin
                             Test.Steps[ High(Test.Steps) ].Name := 'No programming plan';
                             Test.Steps[ High(Test.Steps) ].Modifier := +2;
                        end else
                        begin
                             Test.Steps[ High(Test.Steps) ].Name := 'Plan Sucesses';
                             Test.Steps[ High(Test.Steps) ].Modifier := -i;
                        end;
                        // Dice = Skill + Complementary / 2 (up to skill)
                        Roll( Dice+Min(TFlatEditN(Software.Tests[0].Edit).Value div 2, Dice), Test.BaseTgt, Test.Steps, TFlatEditN( Test.Edit ), TFlatButton(Sender) );
                   end;
       tiCook:     begin
                        HandleDesignReductions( FSteps, Test.Steps, true );
                        // Dice = Skill + Encoder (up to skill)
                        Roll( Dice+Min(FCharacter.Tools[0], Dice), Test.BaseTgt, FSteps{Test.Steps}, TFlatEditN( Test.Edit ), TFlatButton(Sender) );
                        Finalize( FSteps );
                   end;
       tiInstall:  begin
                        HandleDesignReductions( FSteps, Test.Steps, false );
                        Roll( Dice, Test.BaseTgt, FSteps{Test.Steps}, TFlatEditN( Test.Edit ), TFlatButton(Sender) );
                        Finalize( FSteps );
                   end;
       tiLoadSoftware :
                   begin
                        Roll( Dice, Test.BaseTgt, Test.Steps, TFlatEditN( Test.Edit ), TFlatButton(Sender) );
                   end;
     end;
end;

procedure TDeckConstructionPage.Roll( Dice, BaseTgt : integer; Steps : TTestSteps; AResultEdit : TFlatEditN; RollButton : TFlatButton );
var r : TRect;
    p : TPoint;
begin
     if AdvRoll then
     begin
          with TRollingForm.CreateNew( Self ) do
          begin
               SetTest( Dice, BaseTgt, Steps, ToggleAdvRoll );

               with RollButton do
               begin
                    r.TopLeft := ClientToScreen( Point(0,0) );
                    r.BottomRight := ClientToScreen( Point(Width,Height) );
                    p := ClientToScreen( Point(0, Height) );
               end;
               TrackPopupForm( p, Width, Height, Monitor.WorkareaRect, r );
               Left := p.x;
               Top := p.y;

               ResultEdit := AResultEdit;
               Show;
          end;
     end else
     begin
          AResultEdit.Value := RollTest( Dice, BaseTgt, Steps );
     end;
end;

procedure TDeckConstructionPage.InternalDesignOptionsClick(Sender: TObject);
var r : TRect;
    p : TPoint;
begin
     with TDesignOptionsWindow.CreateNew( Self ) do
     begin
          with TFlatButton(Sender) do
          begin
               r.TopLeft := ClientToScreen( Point(0,0) );
               r.BottomRight := ClientToScreen( Point(Width,Height) );
               p := ClientToScreen( Point(0, Height) );
          end;
          TrackPopupForm( p, Width, Height, Monitor.WorkareaRect, r );
          SetBounds( p.x, p.y, Width, Height );

          FTrackBar.Max := TFlatEditN( Design.Tests[0].Edit ).Value;
          FReduceCookTgt := @FReduceTgt;
          Init;

          Show;
     end;
end;

function TDeckConstructionPage.GetTestTgt(Test: TTest; Context: integer): integer;
var i : integer;
    FSteps : TTestSteps;
begin
     case Context of
       tiDesign:   Result := SumFlatTgt( Test );
       tiPlan:     Result := SumFlatTgt( Test );
       tiSoftware: if Test.Skill = -1 then
                   begin
                        Result := SumFlatTgt( Test );
                   end else
                   begin
                        i := TFlatEditN(Plan.Tests[0].Edit).Value;  // Number of Plan Sucesses
                        if i = 0 then
                        begin
                             Test.Steps[ High(Test.Steps) ].Name := 'No programming plan';
                             Test.Steps[ High(Test.Steps) ].Modifier := +2;
                        end else
                        begin
                             Test.Steps[ High(Test.Steps) ].Name := 'Plan Sucesses';
                             Test.Steps[ High(Test.Steps) ].Modifier := -i;
                        end;
                        Result := SumFlatTgt( Test );
                   end;
       tiCook:     begin
                        HandleDesignReductions( FSteps, Test.Steps, true );
                        Result := SumFlatTgt( Test.BaseTgt, FSteps );
                        Finalize( FSteps );
                   end;
       tiInstall:  begin
                        HandleDesignReductions( FSteps, Test.Steps, false );
                        Result := SumFlatTgt( Test.BaseTgt, FSteps );
                        Finalize( FSteps );
                   end;
       tiLoadSoftware :
                   begin
                        Result := SumFlatTgt( Test.BaseTgt, FSteps );
                   end;
     else
       Result := 0;
     end;
end;

procedure TDeckConstructionPage.UpdateTestLabels;
var i : integer;
begin
     for i := 0 to TestLabels.Count-1 do
     begin
          with TFlatLabel(TestLabels[i]) do
            Caption := Hint + ' (' + IntToStr(GetTestTgt( PTest(Tag)^, HelpContext )) + ')';
     end;
end;

procedure TDeckConstructionPage.InternalEditChange(Sender: TObject);
begin
     UpdateTestLabels;
end;

procedure TDeckConstructionPage.ShowHints;
var i : integer;
    b : array[0..3] of boolean;

  procedure Shortcut( Control : TControl; Hint : string; Arrow : TArrowPos; Index : integer );
  var p : TPoint;
      HintWindow : TFlatHintWindow;
  begin
       p := Control.ClientToScreen( Point( 10, 5 ) );
       HintWindow := TFlatHintWindow.Create( nil );
       HintWindow.ActivateHintAt( Rect(0, 0, 100, 100), Hint, p, Arrow );
       Hints[Index] := HintWindow;
  end;

begin
     FillChar( b, SizeOf(b), 0 );
     // Finds an Info Button
     for i := 0 to {Page.}ControlCount-1 do
     begin
          if ({Page.}Controls[i] is TFlatButton) and (TFlatButton({Page.}Controls[i]).FCaption = '?') and not b[0] then
          begin
               Shortcut( {Page.}Controls[i], 'Click here to obtain Task details such as Time and Parts', SW, 0 );
               b[0] := true;
          end;
          if ({Page.}Controls[i] is TFlatButton) and (TFlatButton({Page.}Controls[i]).FCaption = 'Roll') and not b[1] then
          begin
               Shortcut( {Page.}Controls[i], 'Click here to roll Dice against Tgt. Shift-Click will open an advanced-roll window', NW, 1 );
               b[1] := true;
          end;
          if ({Page.}Controls[i] is TFlatEditN) and not b[2] then
          begin
               Shortcut( {Page.}Controls[i], 'Number of Test successes', SW, 2 );
               b[2] := true;
          end;
          if ({Page.}Controls[i] is TFlatLabel) and not b[3] then
          begin
               Shortcut( {Page.}Controls[i], 'Name of test and Tgt', SE, 3 );
               b[3] := true;
          end;
     end;
end;

procedure TDeckConstructionPage.HideHints;
var i : integer;
begin
     for i := 0 to High( Hints ) do
     begin
          if Hints[i] <> nil then
            TFlatHintWindow(Hints[i]).ReleaseHandle;
     end;
end;

{ TDetailsWindow }

function Max( a, b, c : integer ) : integer;
begin
     if a > b then
     begin
          if a > c then
            Result := a
          else
            Result := c;
     end else
     begin
          if b > c then
            Result := b
          else
            Result := c;
     end;
end;

procedure TDetailsWindow.CalcDimensions;
var i : integer;
begin
     with Canvas do
       if FTimeSuccesses <> 0 then
       begin
            Width := Max( TextWidth('Time: '+ FormatTime(FTask.BaseTime)),
                          TextWidth('Parts: '+ FTask.Parts),
                          TextWidth('Tools: '+ ToolsToStr(FTask.Tools)) ) + 16;
            if FTask.Parts <> '' then
              i := 2
            else
              i := 1;
            if Length(FTask.Tools) <> 0 then
              inc( i );
       end else
       begin
            Width := TextWidth( 'Test failed. ' + SRTimeToStr(FRealizationTime) + ' before' ) + 16;
            i := 2;
       end;

     Height := Canvas.TextHeight( 'jK' ) * i + 6;
end;

constructor TDetailsWindow.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
     inherited;
     Color := $CCFFFF;
     Canvas.Pen.Color := $999999;
end;

procedure AddBold( Font : TFont );
begin
     Font.Style := Font.Style + [fsBold];
end;

procedure RemoveBold( Font : TFont );
begin
     Font.Style := Font.Style - [fsBold];
end;

procedure LineOut( s1, s2 : string; x : integer; var y : integer; Canvas : TCanvas );
begin
     if s2 = '' then
       exit;
     with Canvas do
     begin
          AddBold(Font);
          TextOut( x, y, s1 );
          inc( x, TextWidth(s1) );
          RemoveBold(Font);
          TextOut( x, y, s2 );
          inc( y, TextHeight(s1) );
     end;
end;

procedure TDetailsWindow.CreateParams(var Params: TCreateParams);
begin
     inherited;
     Params.Style := WS_POPUP;
end;

function TDetailsWindow.FormatTime( Time : TSRTime ) : string;
const
  UnitStrings : array[0..2] of string = ( 'Hours', 'Days', 'Months' );
begin
     Result := FormatFloat( '#.##', Time.n / FTimeSuccesses ) + ' ' + UnitStrings[integer(Time.Units)]
end;

procedure TDetailsWindow.Paint;
var
  x, y : integer;
begin
     with Canvas do
     begin
          Rectangle( Rect(0, 0, Width, Height) );
     end;

     x := 2;
     y := 2;
     with FTask^ do
     begin
          if FTimeSuccesses <> 0 then
          begin
               LineOut( 'Time: ', FormatTime(BaseTime), x, y, Canvas );
               LineOut( 'Parts: ', Parts, x, y, Canvas );
               LineOut( 'Tools: ', ToolsToStr(Tools), x, y, Canvas );
          end else
          begin
               Canvas.TextOut( 2, 2, 'Test failed. ' + SRTimeToStr(FRealizationTime) + ' before' );
               Canvas.TextOut( 2, 2+Canvas.TextHeight('Hj'), 'character realizes this.' );
          end;
     end;
end;

{ TDesignOptionsWindow }

constructor TDesignOptionsWindow.CreateNew(AOwner: TComponent;
  Dummy: Integer);
var b : TColor;
begin
     inherited;
     Width := 180;
     Height := 120;
     b := Canvas.Brush.Color;
     FRadioButton1 := TRadioButton.Create( Self );
     with FRadioButton1 do
     begin
          Left := 13;
          Top := 13;
          Parent := Self;
          Caption := 'Reduce time';
          Color := $00F1F1F1;
          Checked := true;
          Tag := 1;
          OnClick := InternalRadioClick;
     end;
     FRadioButton2 := TRadioButton.Create( Self );
     with FRadioButton2 do
     begin
          Left := 13;
          Top := 32;
          Parent := Self;
          Caption := 'Reduce Tgt';
          Color := $00F1F1F1;
          OnClick := InternalRadioClick;
     end;
     FTrackBar := TTrackBar.Create( Self );
     with FTrackBar do
     begin
          SetBounds( 24, 48, 145, 25 );
          Parent := Self;
          Color := $00F1F1F1;
          Min := 0;
          Enabled := false;
          OnChange := InternalTrackBarClick;
     end;
     Canvas.Brush.Color := b;
end;

procedure TDesignOptionsWindow.InternalRadioClick(Sender: TObject);
begin
     if Loading <> 0 then
       exit;
     FTrackBar.Enabled := TRadioButton(Sender).Tag = 0;
     FTrackBarEnabled := FTrackBar.Enabled;
     if FTrackBarEnabled then
       FReduceCookTgt^ := FTrackBar.Max - FTrackBar.Position
     else
       FReduceCookTgt^ := -1;
     DrawText;
end;

procedure TDesignOptionsWindow.DrawText;
begin
     with Canvas, FTrackBar do
     begin
          if FTrackBarEnabled then
            Font.Color := clBtnText
          else
            Font.Color := clGrayText;
          TextOut( 32, 80, 'Cook ('+IntToStr(Max-Position)+')' );
          TextOut( 120, 80, 'Install ('+IntToStr(Position)+')' );
     end;
end;

procedure TDesignOptionsWindow.Paint;
begin
     inherited;
     with Canvas do
     begin
          FillRect( Rect(0, 0, Width, Height) );

          Pen.Style := psSolid;
          Pen.Color := $00999999;
          Brush.Color := $00F1F1F1;
          Rectangle( PanelMarginX, PanelMarginY, Width-PanelMarginX-1, Height-PanelMarginY-1 );

          DrawText;
     end;
end;

procedure TDesignOptionsWindow.InternalTrackBarClick(Sender: TObject);
begin
     if Loading <> 0 then
       exit;
     with FTrackBar do
       FReduceCookTgt^ := Max - Position;
     DrawText;
end;

procedure TDesignOptionsWindow.Init;
begin
     inc( Loading );
     if FReduceCookTgt^ <> -1 then
     begin
          FRadioButton2.Checked := true;
          FTrackBar.Enabled := true;
          FTrackBarEnabled := true;
          FTrackBar.Position := Min( FTrackBar.Max - FReduceCookTgt^, FTrackBar.Max );
     end;
     dec( Loading );
end;


{ TDeckConstructionForm }

constructor TDeckConstructionForm.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
     inherited;
     KeyPreview := true;
     FPage := TDeckConstructionPage.Create( Self );
     FPage.Parent := Self;
     FCloseButton := TButton.Create( Self );
     with FCloseButton do
     begin
          Caption := 'Close';
          ModalResult := mrOk;
          Parent := Self;
          Left := 156;
     end;
     FHintsButton := TButton.Create( Self );
     with FHintsButton do
     begin
          Caption := 'Show Hints';
          Parent := Self;
          Left := 73;
          OnClick := InternalHintsClick;
     end;
     BorderStyle := bsToolWindow;
     Caption := 'Tasks';
end;

procedure TDeckConstructionForm.Init;
var w, h : integer;
begin
     with FPage do
     begin
          SetBounds( PanelMarginX, PanelMarginY, 270, PaintCalc( Canvas ) );
          CreateControls;
     end;
     FCloseButton.Top := FPage.Height + FPage.Top;
     FHintsButton.Top := FCloseButton.Top;
     w := 270+3*PanelMarginX;
     h := FCloseButton.Top + FCloseButton.Height + 4*PanelMarginY;
     SetBounds( (Screen.Width - w) div 2,
                (Screen.Height - h) div 2,
                w, h );
end;

procedure TDeckConstructionForm.InternalHintsClick(Sender: TObject);
begin
     FShowingHints := not FShowingHints;
     if FShowingHints then
     begin
          FHintsButton.Caption := 'Hide Hints';
          FPage.ShowHints;
     end else
     begin
          FHintsButton.Caption := 'Show Hints';
          FPage.HideHints;
     end;
end;

procedure TDeckConstructionForm.KeyDown(var Key: Word; Shift: TShiftState);
begin
     if (Key = VK_ESCAPE) or (Key = VK_RETURN) then
     begin
          ModalResult := mrOk;
     end else
     if not FPage.AdvRoll and (Key = VK_SHIFT) then
     begin
          FPage.ToggleAdvRoll( true );
     end;
end;

procedure TDeckConstructionForm.KeyUp(var Key: Word; Shift: TShiftState);
begin
     if not(ssShift in Shift) then
     begin
          FPage.ToggleAdvRoll( false );
     end;
end;

end.
