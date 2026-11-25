unit MoreForm;

interface

uses Windows, Controls, Forms, Classes, Messages, ExtCtrls,
     Graphics, ccoc_consts, SysUtils, Types, G_Engine;

type
  TProperty = record
    Name : string;
    DataType : integer;
    Data : integer;

    MinValue, MaxValue : integer;
    ComboStrings : TStringDynArray;
  end;
  TProperties = array of TProperty;

  TProcedureOfObject = procedure of object;

  TMoreFormPage = class( TCustomControl )
  private
    procedure InternalChange( Sender : TObject );
  protected
    procedure Paint; override;
  public
    FOnChanged : TNotifyEvent;
    FCaption : string;
    LastChanged : integer;
    FProperties : TProperties;
    FCalculate : TProcedure;
    FCalculateObject : TProcedureOfObject;
    FWidths : array[0..1] of integer;
    FPaintHeader : boolean;
    FCatName : string;
    procedure RefreshData;
    procedure SetProperties( AProperties : TProperties; ACalc : TProcedure; ACalcObj : TProcedureOfObject );
    constructor Create(AOwner: TComponent); override;
  end;

  TMoreForm = class( TMenuWindow )
  private
    procedure CMDeactivate(var Message: TCMDeactivate); message CM_DEACTIVATE;
  public
    Page : TMoreFormPage;
    function LastChanged : integer;
    procedure RefreshData;
    procedure SetProperties( AProperties : TProperties; ACalc : TProcedure; ACalcObj : TProcedureOfObject; AOnClose : TCloseEvent );
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

implementation

uses UI;

{ TMoreForm }

{procedure TMoreForm.CreateParams(var Params: TCreateParams);
begin
     inherited;
     with Params do
     begin
          Style := WS_BORDER or WS_POPUP;
          ExStyle := ExStyle or WS_EX_TOPMOST;
     end;
end;

procedure TMoreForm.KeyDown(var Key: Word; Shift: TShiftState);
begin
     if (Key = VK_ESCAPE) or (Key = VK_RETURN) then
     begin
          Close;
          Release;
     end;
end;}

procedure TMoreFormPage.Paint;
begin
     if FPaintHeader then
       PaintCatHeader( Canvas, FCatName, 0, 0, PanelWidth, Length(FProperties) )
     else
       PaintCatBody( Canvas, 0, 0, PanelWidth, Length(FProperties) );
end;

procedure TMoreFormPage.SetProperties( AProperties : TProperties; ACalc : TProcedure; ACalcObj : TProcedureOfObject );
var i : integer;
    ARight : integer;
    ATop : integer;
begin
     FCalculate := ACalc;
     FCalculateObject := ACalcObj;
     FProperties := AProperties;
     for i := 0 to Length( FProperties )-1 do
     begin
          with TFlatLabel.Create( Self ) do
          begin
               if FPaintHeader then
                 ATop := 26+i*15
               else
                 ATop := 10+i*15;
               SetBounds( LeftMargin, ATop, FWidths[0]{ControlWidth}, 16 );
               ARight := Left+Width;
               Caption := FProperties[i].Name;
               Parent := Self;
          end;
          case FProperties[i].DataType of
            varInteger:
              with TFlatEditN.Create( Self ) do
              begin
                   Value := FProperties[i].Data;
                   SetBounds( ARight-1, ATop, FWidths[1]{ControlWidth}, 16 );
                   Tag := i;
                   FOnChange := InternalChange;
                   Parent := Self;
                   FMinValue := FProperties[i].MinValue;
                   FMaxValue := FProperties[i].MaxValue;
              end;
            varArray:
              with TFlatSwitch.Create( Self ) do
              begin
                   SetBounds( ARight-1, ATop, FWidths[1]{ControlWidth}, 16 );
                   // ATop is uglily used here as a counter, coz it's already declared
                   for ATop := 0 to Length( FProperties[i].ComboStrings )-1 do
                     Strings.Add( FProperties[i].ComboStrings[ATop] );
                   Tag := i;
                   FOnChange := InternalChange;
                   Parent := Self;
                   Value := FProperties[i].Data;
              end;
            varString:
              with TFlatEdit.Create( Self ) do
              begin
                   SetBounds( ARight-1, ATop, FWidths[1]{ControlWidth}, 16 );
                   Tag := i;
                   FOnChange := InternalChange;
                   Parent := Self;
                   inc( Project.Loading );
                   Text := PString( FProperties[i].Data )^;
                   dec( Project.Loading );
              end;
          end;
     end;
end;

procedure TMoreForm.CMDeactivate(var Message: TCMDeactivate);
begin
     if Parent = nil then
     begin
          Close;
          Release;
     end;
end;

constructor TMoreForm.CreateNew(AOwner: TComponent; Dummy: Integer = 0);
begin
     inherited;
     Page := TMoreFormPage.Create( Self );
     with Page do
     begin
          Parent := Self;
          FCaption := 'Properties';
          Show;
     end;
end;

procedure TMoreFormPage.InternalChange(Sender: TObject);
begin
     LastChanged := TComponent(Sender).Tag;

     if Sender is TFlatEditN then
       FProperties[TComponent(Sender).Tag].Data := TFlatEditN(Sender).Value
     else
     if Sender is TFlatSwitch then
       FProperties[TComponent(Sender).Tag].Data := TFlatSwitch(Sender).Value
     else
     if Sender is TFlatEdit then
       PString( FProperties[TComponent(Sender).Tag].Data )^ := TFlatEdit(Sender).Text;

     if Assigned( FCalculateObject ) then
       FCalculateObject
     else
     if Assigned( FCalculate ) then
       FCalculate;

     if Assigned( FOnChanged ) then
       FOnChanged( Self );
end;

procedure TMoreFormPage.RefreshData;
var i : integer;
    e : integer;
begin
     e := High( FProperties );
     for i := 0 to e do
     begin
          case FProperties[i].DataType of
            varInteger:  TFlatEditN(Controls[i+e+1]).Value := FProperties[i].Data;
            varArray:    TFlatSwitch(Controls[i+e+1]).Value := FProperties[i].Data;
            varString:   TFlatEdit(Controls[i+e+1]).Text := PString( FProperties[i].Data )^;
          end;
     end;
end;

procedure TMoreForm.RefreshData;
begin
     Page.RefreshData;
end;

procedure TMoreForm.SetProperties(AProperties: TProperties;
  ACalc: TProcedure; ACalcObj: TProcedureOfObject; AOnClose: TCloseEvent);
begin
     Page.SetProperties( AProperties, ACalc, ACalcObj );
     OnClose := AOnClose;

     Page.SetBounds( PanelMarginX, PanelMarginY, PanelWidth, 28 + 15*Length( AProperties ) );

     Width := PanelWidth + 2*PanelMarginX;
     Height := Page.Height + 2*PanelMarginY;
end;

function TMoreForm.LastChanged: integer;
begin
     Result := Page.LastChanged;
end;

constructor TMoreFormPage.Create(AOwner: TComponent);
begin
     inherited;
     FOnChanged := nil;
     FWidths[0] := ControlWidth;
     FWidths[1] := ControlWidth;
     FPaintHeader := false; 
end;

end.
