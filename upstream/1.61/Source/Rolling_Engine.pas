unit Rolling_Engine;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, ccoc_types, Character_Engine, G_Engine, CheckLst;

type
  TRollingForm = class( TMenuWindow )
  private
    FTest : TTest;
    FCheckListBox : TCheckListBox;
    FButton : TFlatButton;
    FToggleAdvProc : TToggleAdvProc;
//    procedure CMDeactivate(var Message: TCMDeactivate); message CM_DEACTIVATE;
    procedure InternalClick( Sender : TObject );
    procedure CheckClick( Sender : TObject );
    function  SumTgt : integer;
    procedure RecalcTgt;
  protected
//    procedure CreateParams( var Params : TCreateParams ); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    procedure Paint; override;
  public
    ResultEdit : TFlatEditN;
    procedure SetTest( Dice : integer; BaseTgt : integer; Steps : TTestSteps; AToggleAdvProc : TToggleAdvProc );
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

function RollTest( Dice, BaseTgt : integer; Steps : TTestSteps ) : integer;

implementation

const
  ControlWidth = 140;

function RollTest( Dice, BaseTgt : integer; Steps : TTestSteps ) : integer;
var i, r : integer;
begin
     Result := 0;
     Randomize;
     for i := 0 to High(Steps) do
       inc( BaseTgt, Steps[i].Modifier );
     while Dice > 0 do
     begin
          r := Random(6)+1;
          i := r;
          while r = 6 do
          begin
               r := Random(6)+1;
               inc( i, r );
          end;
          if i >= BaseTgt then
            inc( Result );

          dec( Dice );
     end;
end;

{ TRollingForm }

procedure TRollingForm.RecalcTgt;
begin
     with FCheckListBox do
       Items[Items.Count-1] := 'Actual Tgt: ' + IntToStr( SumTgt );
end;

procedure TRollingForm.CheckClick(Sender: TObject);
begin
     RecalcTgt;
end;

{procedure TRollingForm.CMDeactivate(var Message: TCMDeactivate);
begin
     Close;
     Release;
end;}

constructor TRollingForm.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
     inherited;
     KeyPreview := true;
     FCheckListBox := TCheckListBox.Create( Self );
     with FCheckListBox do
     begin
          Parent := Self;
          IntegralHeight := true;
//          Items.Add( '' );
//          Header[0] := true;
          OnClickCheck := CheckClick;
     end;
     FButton := TFlatButton.Create( Self );
     with FButton do
     begin
          FCaption := 'Roll';
          Parent := Self;
          FBorderColor := $00999999;
          SetBounds( 3, 0, ControlWidth+1, 17 );
          FOnChange := InternalClick;
     end;
     Width := ControlWidth+9;
end;

{procedure TRollingForm.CreateParams(var Params: TCreateParams);
begin
     inherited;
     with Params do
     begin
          Style := WS_BORDER or WS_POPUP;
          ExStyle := ExStyle or WS_EX_TOPMOST;
     end;
end;
}
procedure TRollingForm.InternalClick(Sender: TObject);
begin
     ResultEdit.Value := RollTest( FTest.Skill, SumTgt, nil );
     Close;
     Release;
end;

procedure TRollingForm.KeyDown(var Key: Word; Shift: TShiftState);
begin
     if (Key = VK_SHIFT) and Assigned(FToggleAdvProc) then
     begin
          FToggleAdvProc( true )
     end else
     if (Key = VK_ESCAPE) then
     begin
          Close;
          Release;
     end else
     if (Key = VK_RETURN) then
     begin
          InternalClick(nil);
     end;
end;

procedure TRollingForm.SetTest( Dice : integer; BaseTgt : integer; Steps : TTestSteps; AToggleAdvProc : TToggleAdvProc );
var i : integer;
begin
     FTest.Skill := Dice;
     FTest.BaseTgt := BaseTgt;
     FTest.Steps := Steps;
     FToggleAdvProc := AToggleAdvProc;

     with FCheckListBox do
     begin
//          Items[0] := 'Base Tgt: ' + IntToStr(BaseTgt);
          for i := 0 to High(Steps) do
          begin
               Items.Add( Format( '%s: %d', [Steps[i].Name, Steps[i].Modifier] ) );
               Checked[i] := true;
          end;
          Items.Add( '' );
          RecalcTgt;
          SetBounds( 3, 18, ControlWidth, (Length(Steps)+1)*FCheckListBox.ItemHeight+5 );
          FButton.Top := FCheckListBox.Height + 20;
          Header[ Length(Steps) ] := true;
     end;
     Height := FCheckListBox.Height + 42;
end;

function TRollingForm.SumTgt: integer;
var i : integer;
begin
     Result := 0;
     for i := 0 to FCheckListBox.Items.Count-2 do
       if FCheckListBox.Checked[i] then
         dec( Result, FTest.Steps[i].Modifier );
     Result := FTest.BaseTgt - Result;
     if Result < 2 then
       Result := 2;
end;

procedure TRollingForm.Paint;
begin
     inherited;
     Canvas.TextOut( 3, 3,
       Format( 'Dice: %-2d       Base Tgt: %2d', [FTest.Skill, FTest.BaseTgt] ) );
end;

procedure TRollingForm.KeyUp(var Key: Word; Shift: TShiftState);
begin
     if (Key = VK_SHIFT) and Assigned(FToggleAdvProc) then
     begin
          FToggleAdvProc( false );
     end;
end;

end.
