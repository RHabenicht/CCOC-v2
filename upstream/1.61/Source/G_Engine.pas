unit G_Engine;

interface

uses Windows, Messages, Forms, Graphics, StdCtrls, Controls, Classes, SysUtils,
     ccoc_types, XML_Support, ccoc_consts, Types, ccoc_routines, comctrls;

type
  TFlatButton = class;

  TEntry = record
    _Label : TLabel;
    More : TFlatButton;
    Edit : TControl;
    Price : TLabel;
    Essence : TLabel;
    _Type : integer;
  end;

  TEntryDesc = record
    Name : string;
    _Type : integer;
    Entry : TEntry;
    Offset : integer;
  end;

  TFlatLabel = class( TLabel )
  private
    procedure CMHintShow( var Message : TCMHintShow ); message CM_HINTSHOW;
  protected
    procedure Paint; override;
    procedure DoDrawText(var Rect: TRect; Flags: Longint); override;
  public
    constructor Create(AOwner: TComponent); override;
  end;

  TFlatEdit = class( TEdit )
  private
    FBorderColor : TColor;
    BtnFaceBrush, WindowBrush: HBRUSH;
    procedure WMNCPaint (var Message: TMessage); message WM_NCPAINT;
    procedure WMNCCalcSize (var Message: TWMNCCalcSize); message WM_NCCALCSIZE;
    procedure RedrawBorder (const Clip: HRGN);
    procedure SetBorderColor(const Value: TColor);
  protected
    procedure Change; override;
    procedure KeyPress(var Key: Char); override;
  public
    FOnChange : TNotifyEvent;
    constructor Create (AOwner: TComponent); override;
    destructor Destroy; override;
    property BorderColor : TColor read FBorderColor write SetBorderColor;
  end;

  TFlatEditN = class( TFlatEdit )
  private
    FEditing : integer; // 0 = not editing
    FValue : integer;
    procedure SetValue(const AValue: integer);
    procedure CMChanged(var Message: TMessage); message CM_CHANGED;
    procedure CMExit( var Message : TMessage ); message CM_EXIT;
    procedure CMEnter( var Message : TMessage ); message CM_ENTER;
  protected
    procedure KeyPress(var Key: Char); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    FMinValue : integer;
    FMaxValue : integer;
    property Value : integer read FValue write SetValue;
    constructor Create (AOwner: TComponent); override;
  end;

  TFlatEditF = class( TFlatEdit )
  private
    FValue : extended;
    procedure SetValue(const AValue: extended);
    procedure CMChanged(var Message: TMessage); message CM_CHANGED;
    procedure CMExit( var Message : TMessage ); message CM_EXIT;
  protected
    procedure KeyPress(var Key: Char); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    FMinValue : extended;
    FMaxValue : extended;
    property Value : extended read FValue write SetValue;
    constructor Create (AOwner: TComponent); override;
  end;

  TFlatButton = class( TCustomControl )
  private
    procedure CMMouseEnter( var Message : TMessage ); message CM_MouseEnter;
    procedure CMMouseLeave( var Message : TMessage ); message CM_MouseLeave;
    procedure CMEnter( var Message : TMessage ); message CM_ENTER;
    procedure CMExit( var Message : TMessage ); message CM_EXIT;
  protected
    FStatus : (stNormal, stOver);
    FDown : boolean;
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
  public
    FCaption : string;
    FOverColor : TColor;
    FBorderColor : TColor;
    FDownColor : TColor;
    FOnChange : TNotifyEvent;
    constructor Create (AOwner: TComponent); override;
  end;

  TFlatSwitch = class( TFlatButton )
  private
    FValue : integer;
    FStrings : TStringList;
    procedure SetValue(const Value: integer);
  protected
    procedure Paint; override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
  public
    property Value : integer read FValue write SetValue;
    property Strings : TStringList read FStrings;
    constructor Create (AOwner: TComponent); override;
    destructor Destroy; override;
  end;

  TFlatTrackBar = class( TTrackBar )
  private
    procedure WMPaint( var Message : TMessage ); message WM_PAINT;
  end;

  TCustomEditPage = class( TCustomControl )
  public
    Background : TBitmap;
    BgRect : TRect;
    Changed : boolean;
    DomElement : TdomElement;

    FOnRefresh : TNotifyEvent;
    FCharacter : Pointer;

    procedure Paint; override;

    procedure New; virtual; abstract;
    procedure Calculate; virtual; abstract;
    procedure SaveToXML( Temp : boolean = false ); virtual;
    procedure LoadFromXML( AElement : TdomElement = nil ); virtual;
    function GetTagName : widestring; virtual; abstract;

    class function GetPageName : string; virtual; abstract;
    function GetNameExtension : string; virtual; abstract;
    procedure SetNameExtension( AValue : string ); virtual; 
    function GetCost : integer; virtual; abstract;

    procedure DoRefresh;

    constructor CreateParent(AParent: TWinControl); virtual;
    procedure Refresh; virtual;
  end;

  TCustomEditPageClass = class of TCustomEditPage;

  TEditPage = class( TCustomEditPage )
  protected
    Descs : array of TEntryDesc;
    CatDescs : PCatDescArray;
    CatDescsHigh : integer;

    procedure Init_Shortcut( Index : integer; AName : string; AType, AOffset : integer );
    procedure PostInitEntries; virtual; abstract;
    procedure InitEntryDescs; virtual; abstract;
    function CreateEntries : integer; virtual; abstract;
  public
    procedure Paint; override;
    constructor CreateParent(AParent: TWinControl); override;
  end;


  TMenuWindow = class( TCustomForm )
  private
    procedure CMDeactivate(var Message: TCMDeactivate); message CM_DEACTIVATE;
  protected
    procedure CreateParams( var Params : TCreateParams ); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

  TArrowPos = (NE, NW, SE, SW);
  TFlatHintWindow = class(THintWindow)
  private
    FArrowPos: TArrowPos;
    FArrowPoint: TPoint;
  protected
    procedure Paint; override;
    procedure CreateParams (var Params: TCreateParams); override;
  public
    FHintFont: TFont;
    FBackgroundColor: TColor;
    FBorderColor: TColor;
    FArrowBackgroundColor: TColor;
    FArrowColor: TColor;
    FHintWidth: Integer;
    procedure ActivateHint(HintRect: TRect; const AHint: string); override;
    procedure ActivateHintAt(HintRect: TRect; const AHint: string; Pnt : TPoint; AArrow : TArrowPos);
    constructor Create( AOwner : TComponent ); override;
  end;


procedure PaintCatBody( Canvas : TCanvas; x, y, width, entries : integer );
function PaintCatHeader( Canvas : TCanvas; Caption : string; x, y, width, entries : integer ) : integer;
function CreateEntry( AName : string; AType : integer; AParent : TWinControl; y : integer; AEssence : boolean = false; AMore : boolean = false ) : TEntry;
procedure PaintHeader( Canvas : TCanvas; x, y : integer; Captions : array of string; Lengths : array of integer );

implementation

uses UI, Character_Engine;

function CreateEntry( AName : string; AType : integer; AParent : TWinControl; y : integer; AEssence : boolean = false; AMore : boolean = false ) : TEntry;
const Widths : array[0..3] of integer = (136, 136, 70, 69);
begin
     with Result do
     begin
          _Type := AType;

          _Label := TFlatLabel.Create( AParent );
          with _Label do
          begin
               Caption := AName;
               Left := LeftMargin;
               Top := y;
               if AMore then
                 Width := Widths[0]-15
               else
                 Width := Widths[0];
               Height := 16;
               Color := clWhite;
               Parent := AParent;
          end;

          if AMore then
          begin
               More := TFlatButton.Create( AParent );
               with More do
               begin
                    FCaption := '...';
                    Left := _Label.Left+_Label.Width-1;
                    Top := y;
                    Width := 16;
                    Height := 16;
                    Parent := AParent;
               end;
          end;

          case _Type of
            0: Edit := TFlatEdit.Create( AParent );
            1: Edit := TFlatEditN.Create( AParent );
            2: Edit := TFlatSwitch.Create( AParent );
          end;
          with Edit do
          begin
               Left := LeftMargin + Widths[0] - 1;
               Top := y;
               Width := Widths[1];
               Height := 16;
               Parent := AParent;
          end;

          Price := TFlatLabel.Create( AParent );
          with Price do
          begin
               Left := LeftMargin + Widths[0] + Widths[1] - 2;
               Top := y;
               if AEssence then
                 Width := Widths[2]
               else
                 Width := Widths[2]+Widths[3]-1;
               Height := 16;
               Parent := AParent;
          end;

          if AEssence then
          begin
               Essence := TFlatLabel.Create( AParent );
               with Essence do
               begin
                    Left := LeftMargin + Widths[0] + Widths[1] + Widths[2] - 3;
                    Top := y;
                    Width := Widths[3];
                    Height := 16;
                    Parent := AParent;
               end;
          end;
     end;
end;

procedure PaintCatBody( Canvas : TCanvas; x, y, width, entries : integer );
begin
     with Canvas do
     begin
          Pen.Style := psSolid;
          Pen.Color := $00999999;
          Brush.Color := $00F1F1F1;
          Rectangle( x, y, x+Width, y + 28 + 15*Entries );
     end;
end;

function PaintCatHeader( Canvas : TCanvas; Caption : string; x, y, width, entries : integer ) : integer;
begin
     with Canvas do
     begin
          PaintCatBody( Canvas, x, y+9, width, entries );

          Pen.Style := psClear;
          Brush.Color := $00CC6600;  // Something bluish
          RoundRect( x, y, x+Width+1, y+20, 7, 7 );
          Rectangle( x, y+10, x+Width+1, y+20 );

          Brush.Style := bsClear;
          Font.Color := clWhite;
          Font.Style := Font.Style + [fsBold];
          TextOut( x+3, y+3, Caption );

          Result := 37 + 15*Entries;
     end;
end;

procedure PaintHeader( Canvas : TCanvas; x, y : integer; Captions : array of string; Lengths : array of integer );
var i : integer;
begin
     with Canvas do
     begin
          Brush.Color := clWhite;
          Pen.Color := $00D7D7D7;
          Pen.Style := psSolid;
          Font.Color := clBlack;

          for i := 0 to High( Lengths ) do
          begin
               Rectangle( x, y, x+Lengths[i], y+16 );
               TextOut( x+1, y+2, Captions[i] );
               inc( x, Lengths[i]-1 );
          end;
     end;
end;

{ TFlatLabel }

procedure TFlatLabel.CMHintShow(var Message: TCMHintShow);
begin
     with Message.HintInfo^ do
     begin
          if Canvas.TextWidth( Caption ) >= Width then
          begin
               ReshowTimeout := MaxInt;
               HideTimeout := MaxInt;
               HintStr := Caption;
               HintPos := ClientToScreen( Point(0, 0) );
               Dec( HintPos.X );
               Dec( HintPos.y );
          end;
     end;
end;

constructor TFlatLabel.Create(AOwner: TComponent);
begin
     inherited;
     Color := clWhite;
     Layout := tlCenter;
     AutoSize := false;
     ShowHint := true;
end;

procedure TFlatLabel.DoDrawText(var Rect: TRect; Flags: Integer);
begin
     inc( Rect.Left, 2 );
     inherited;
end;

procedure TFlatLabel.Paint;
begin
     inherited;
     Canvas.Brush.Style := bsClear;
     Canvas.Pen.Color := $00D7D7D7;
     Canvas.Rectangle( 0, 0, Width, Height );
end;

{ TFlatEdit - code adapted from TFlatEditUnit by [] }

procedure TFlatEdit.Change;
begin
     inherited;
     if Assigned( FOnChange ) and (Project.Loading = 0) then
       FOnChange( Self );
end;

constructor TFlatEdit.Create(AOwner: TComponent);
begin
     inherited;
     BorderStyle := bsNone;
     ControlStyle := ControlStyle - [csFramed];
     FOnChange := nil;

     FBorderColor := $00D7D7D7;
     Color := clWhite;

     BtnFaceBrush := CreateSolidBrush(ColorToRGB(FBorderColor));
     WindowBrush := CreateSolidBrush(ColorToRGB(Color));
end;

destructor TFlatEdit.Destroy;
begin
     DeleteObject(WindowBrush);
     DeleteObject(BtnFaceBrush);

     inherited;
end;

procedure TFlatEdit.KeyPress(var Key: Char);
begin
     if ( Key = Chr(VK_RETURN) ) or ( Key = Chr(VK_ESCAPE) ) then
       Key := #0;
end;

procedure TFlatEdit.RedrawBorder(const Clip: HRGN);
var
  DC: HDC;
  R: TRect;
begin
  DC := GetWindowDC(Handle);
  try
    R := Rect( 0, 0, Width, Height );

    FrameRect(DC, R, BtnFaceBrush);
    InflateRect(R, -1, -1);
    FrameRect(DC, R, WindowBrush);
    InflateRect(R, -1, -1);
    FrameRect(DC, R, WindowBrush);
  finally
    ReleaseDC(Handle, DC);
  end;
end;

procedure TFlatEdit.SetBorderColor(const Value: TColor);
begin
     if FBorderColor <> Value then
     begin
          DeleteObject(WindowBrush);
          DeleteObject(BtnFaceBrush);

          BtnFaceBrush := CreateSolidBrush(ColorToRGB(FBorderColor));
          WindowBrush := CreateSolidBrush(ColorToRGB(Color));

          FBorderColor := Value;
     end;
end;

procedure TFlatEdit.WMNCCalcSize(var Message: TWMNCCalcSize);
begin
  inherited;
  InflateRect(Message.CalcSize_Params^.rgrc[0], -2, -2);
end;

procedure TFlatEdit.WMNCPaint(var Message: TMessage);
begin
  inherited;
  RedrawBorder(HRGN(Message.WParam));
end;

{ TFlatEditN }

procedure TFlatEditN.CMChanged(var Message: TMessage);
var Code, t : integer;
begin
     inherited;

     Val( Text, t, Code );

     if Focused then
     begin
          FValue := t;
     end else
     begin
          if Code = 0 then
            FValue := t
          else
            exit;
     end;

     if FValue < FMinValue then
     begin
          FValue := FMinValue;
          if FEditing <> 0 then
            Text := IntToStr( FValue )
          else
            Text := FormatCur( FValue );
     end;
     if FValue > FMaxValue then
     begin
          FValue := FMaxValue;
          if FEditing <> 0 then
            Text := IntToStr( FValue )
          else
            Text := FormatCur( FValue );
     end;
end;

procedure TFlatEditN.CMEnter(var Message: TMessage);
var s : string;
    i : integer;
begin
     inc( FEditing );
     
     for i := 1 to Length(Text) do
       if Text[i] <> ThousandSeparator then
         s := s + Text[i];
     Text := s;
end;

procedure TFlatEditN.CMExit(var Message: TMessage);
begin
     if Text = '' then
       Text := '0';

     dec( FEditing );

     Text := FormatCur( FValue );
end;

constructor TFlatEditN.Create(AOwner: TComponent);
begin
     inherited;
     FMinValue := 0;
     FMaxValue := 100;
     Value := 0;
end;

procedure TFlatEditN.KeyDown(var Key: Word; Shift: TShiftState);
var t : integer;
begin
     inherited;
     if Key = VK_UP then
     begin
          t := FValue;
          Value := Value + 1;
          if t <> FValue then
            Change;
     end else
     if Key = VK_DOWN then
     begin
          t := Value;
          Value := Value - 1;
          if t <> FValue then
            Change;
     end;
end;

procedure TFlatEditN.KeyPress(var Key: Char);
begin
     if not (
       (Key in ['0'..'9']) or
       (   (Key < #32) and ( Key <> Chr(VK_RETURN) ) and ( Key <> Chr(VK_ESCAPE) ) )
       ) then
       Key := #0;
end;

procedure TFlatEditN.SetValue(const AValue: integer);
begin
     if (AValue >= FMinValue) and (AValue <= FMaxValue) then
     begin
          if FEditing = 0 then
            Text := FormatCur( AValue )
          else
            Text := IntToStr( AValue );
          FValue := AValue;
     end;
end;

{ TFlatSwitch }

procedure TFlatButton.CMEnter(var Message: TMessage);
begin
     inherited;
     Paint;
end;

procedure TFlatButton.CMExit(var Message: TMessage);
begin
     inherited;
     Paint;
end;

procedure TFlatButton.CMMouseEnter(var Message: TMessage);
begin
     if FStatus <> stOver then
     begin
          FStatus := stOver;
          Paint;
     end;
end;

procedure TFlatButton.CMMouseLeave(var Message: TMessage);
begin
     if FStatus <> stNormal then
     begin
          FStatus := stNormal;
          Paint;
     end;
end;

constructor TFlatSwitch.Create(AOwner: TComponent);
begin
     inherited;
     FStrings := TStringList.Create;
end;

destructor TFlatSwitch.Destroy;
begin
     FStrings.Free;
     inherited;
end;

procedure TFlatButton.KeyDown(var Key: Word; Shift: TShiftState);
begin
     inherited;
     if Key = VK_SPACE then
     begin
          FDown := true;
          Paint;
     end;
end;

procedure TFlatSwitch.KeyUp(var Key: Word; Shift: TShiftState);
begin
     if Key = VK_SPACE then
     begin
          inc( FValue );
          if FValue = FStrings.Count then
            FValue := 0;
     end;
     inherited;
end;

procedure TFlatButton.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
     inherited;
     SetFocus;
     FDown := true;
     Paint;
end;

procedure TFlatSwitch.MouseUp(Button: TMouseButton; Shift: TShiftState; X,
  Y: Integer);
begin
     if FStatus = stOver then
     begin
          inc( FValue );
          if FValue = FStrings.Count then
            FValue := 0;
     end;
     inherited;
end;

procedure TFlatSwitch.Paint;
begin
     FCaption := FStrings[FValue];
     inherited;
end;

procedure TFlatSwitch.SetValue(const Value: integer);
begin
     FValue := Value;
     Paint;
end;

{ TEditPage }

constructor TEditPage.CreateParent(AParent: TWinControl);
begin
     inherited CreateParent( AParent );
     InitEntryDescs;
     CreateEntries;
     PostInitEntries;
     New;
end;

procedure TEditPage.Init_Shortcut( Index : integer; AName : string; AType, AOffset : integer );
begin
     with Descs[Index] do
     begin
          Name := AName;
          _Type := AType;
          Offset := AOffset;
     end;
end;

procedure TEditPage.Paint;
var y : integer;
    i : integer;
begin
     inherited;

     y := PaintCatHeader( Canvas, CatDescs[0].Name, 0, 0, 426, CatDescs[0].Entries ) + PanelSpacing;
     for i := 1 to CatDescsHigh do
       inc( y, PaintCatHeader( Canvas, CatDescs[i].Name, 0, y, 426, CatDescs[i].Entries )+ PanelSpacing );
end;

{ TCustomEditPage }

constructor TCustomEditPage.CreateParent(AParent: TWinControl);
begin
     inherited Create( AParent );
     Parent := AParent;
     Background := nil;
     DoubleBuffered := true;
     DomElement := nil;
     Changed := false;
end;

procedure TCustomEditPage.DoRefresh;
begin
     if Assigned( FOnRefresh ) then
       FOnRefresh( Self );
end;

procedure TCustomEditPage.LoadFromXML(AElement: TdomElement);
begin
     if AElement <> nil then
       DomElement := AElement;
     Self.SetNameExtension( LoadAttr( DomElement, 'NameExtension' ) );
     Changed := false;
end;

procedure TCustomEditPage.Paint;
begin
     if Assigned(Background) then
       Canvas.CopyRect( Rect(0, 0, Width, Height), Background.Canvas, BgRect );
end;

procedure TCustomEditPage.Refresh;
begin
     DoRefresh;
end;

procedure TCustomEditPage.SaveToXML( Temp : boolean = false );
begin
     if DomElement = nil then
       DomElement := Project.DomDocument.createElement( Self.GetTagName )
end;

procedure TCustomEditPage.SetNameExtension(AValue: string);
begin
     Changed := true;
end;

{ TFlatEditF }

procedure TFlatEditF.CMChanged(var Message: TMessage);
begin
     if TextToFloat( PChar(Text), FValue, fvExtended ) then
     begin
          if FValue < FMinValue then
          begin
               FValue := FMinValue;
               Text := FloatToStr( FValue );
          end;
          if FValue > FMaxValue then
          begin
               FValue := FMaxValue;
               Text := FloatToStr( FValue );
          end;
     end;
end;

procedure TFlatEditF.CMExit(var Message: TMessage);
begin
     if Text = '' then
       Text := '0';
end;

constructor TFlatEditF.Create(AOwner: TComponent);
begin
     inherited;
     FMinValue := 0;
     FMaxValue := 100;
     Value := 0;
end;

procedure TFlatEditF.KeyDown(var Key: Word; Shift: TShiftState);
begin
     inherited;
     if Key = VK_UP then
       Value := Value + 1
     else
     if Key = VK_DOWN then
       Value := Value - 1;
 end;

procedure TFlatEditF.KeyPress(var Key: Char);
begin
     if Key = DecimalSeparator then
     begin
          if Pos(DecimalSeparator, Text) <> 0 then
            Key := #0;
     end else
     begin
          if not(  (Key in ['0'..'9']) or ( (Key < #32) and (Key <> Chr(VK_RETURN)) ) ) then
            Key := #0;
     end;
end;

procedure TFlatEditF.SetValue(const AValue: extended);
begin
     if (AValue >= FMinValue) and (AValue <= FMaxValue) then
       Text := FloatToStr( AValue );
end;

constructor TFlatButton.Create(AOwner: TComponent);
begin
     inherited;
     FOnChange := nil;
     TabStop := true;

     FBorderColor := $00D7D7D7;
     Color := clWhite;
     FDownColor := $001096C9;
     FOverColor := $009CDEF7;
end;

procedure TFlatButton.Paint;
var Size : TSize;
begin
     if Parent = nil then
     begin
          Self.Tag := 5;
     end;

     inherited;
     with Canvas do
     begin
          Pen.Color := FBorderColor;

          if (FStatus = stOver) then
            Brush.Color := FOverColor
          else
            Brush.Color := Color;
          if FDown then
            Brush.Color := FDownColor;

          Rectangle( 0, 0, Width, Height );

          Size := TextExtent( FCaption );
          TextOut(
            (Width div 2) - ( Size.cx div 2 ),
            (Height div 2) - ( Size.cy div 2 ),
            FCaption );

          if Focused then
            DrawFocusRect( Rect(2, 2, Width-2, Height-2) );
     end;
end;

procedure TFlatButton.KeyUp(var Key: Word; Shift: TShiftState);
begin
     inherited;
     if Key = VK_SPACE then
     begin
          if Assigned( FOnChange ) then
            FOnChange( Self );

          FDown := false;
          Paint;
     end;
end;

procedure TFlatButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X,
  Y: Integer);
begin
     inherited;
     if FStatus = stOver then
       if Assigned( FOnChange ) then
         FOnChange( Self );

     FDown := false;
     Paint;
end;

{ TMenuWindow }

procedure TMenuWindow.CMDeactivate(var Message: TCMDeactivate);
begin
     Close;
     Release;
end;

constructor TMenuWindow.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
     inherited;
     KeyPreview := true;
end;

procedure TMenuWindow.CreateParams(var Params: TCreateParams);
begin
     inherited;
     with Params do
     begin
          Style := WS_BORDER or WS_POPUP;
          ExStyle := ExStyle or WS_EX_TOPMOST;
     end;
end;

procedure TMenuWindow.KeyDown(var Key: Word; Shift: TShiftState);
begin
     if (Key = VK_ESCAPE) or (Key = VK_RETURN) then
     begin
          Close;
          Release;
     end;
end;

{ TFlatTrackBar }

procedure TFlatTrackBar.WMPaint(var Message: TMessage);
var DC : HDC;
    Paint : TPaintStruct;
begin
//     inherited;
     DC := BeginPaint( Handle, Paint );
     Rectangle( DC, 0, 0, Width, Height );
     EndPaint( Handle, Paint );
end;

{ TFlatHintWindow }

procedure TFlatHintWindow.CreateParams (var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style - WS_BORDER;
end;

procedure TFlatHintWindow.Paint;
var
  ArrowRect, TextRect: TRect;
begin
     // Set the Rect's
     case FArrowPos of
       NW, SW:
         begin
           ArrowRect := Rect(ClientRect.Left + 1, ClientRect.Top + 1, ClientRect.Left + 15, ClientRect.Bottom - 1);
           TextRect  := Rect(ClientRect.Left + 15, ClientRect.Top + 1, ClientRect.Right - 1, ClientRect.Bottom - 1);
         end;
       NE, SE:
         begin
           ArrowRect := Rect(ClientRect.Right - 15, ClientRect.Top + 1, ClientRect.Right - 1, ClientRect.Bottom - 1);
           TextRect  := Rect(ClientRect.Left + 1, ClientRect.Top + 1, ClientRect.Right - 15, ClientRect.Bottom - 1);
         end;
     end;

     // DrawBackground
     canvas.brush.color := FArrowBackgroundColor;
     canvas.FillRect(ArrowRect);
     canvas.brush.color := FBackgroundColor;
     canvas.FillRect(TextRect);

     // DrawBorder
     canvas.Brush.Color := FBorderColor;
     canvas.FrameRect(ClientRect);

     // DrawArrow
     case FArrowPos of
       NW: FArrowPoint := Point(ArrowRect.Left + 2, ArrowRect.Top + 2);
       NE: FArrowPoint := Point(ArrowRect.Right - 3, ArrowRect.Top + 2);
       SW: FArrowPoint := Point(ArrowRect.Left + 2, ArrowRect.Bottom - 3);
       SE: FArrowPoint := Point(ArrowRect.Right - 3, ArrowRect.Bottom - 3);
     end;
     canvas.Pen.Color := FArrowColor;
     case FArrowPos of
       NW: canvas.Polyline([Point(FArrowPoint.x,     FArrowPoint.y),     Point(FArrowPoint.x, FArrowPoint.y + 6),
                            Point(FArrowPoint.x + 1, FArrowPoint.y + 6), Point(FArrowPoint.x + 1, FArrowPoint.y),
                            Point(FArrowPoint.x + 6, FArrowPoint.y),     Point(FArrowPoint.x + 6, FArrowPoint.y + 1),
                            Point(FArrowPoint.x + 2, FArrowPoint.y + 1), Point(FArrowPoint.x + 2, FArrowPoint.y + 4),
                            Point(FArrowPoint.x + 5, FArrowPoint.y + 7), Point(FArrowPoint.x + 6, FArrowPoint.y + 7),
                            Point(FArrowPoint.x + 3, FArrowPoint.y + 4), Point(FArrowPoint.x + 3, FArrowPoint.y + 3),
                            Point(FArrowPoint.x + 6, FArrowPoint.y + 6), Point(FArrowPoint.x + 7, FArrowPoint.y + 6),
                            Point(FArrowPoint.x + 3, FArrowPoint.y + 2), Point(FArrowPoint.x + 4, FArrowPoint.y + 2),
                            Point(FArrowPoint.x + 7, FArrowPoint.y + 5), Point(FArrowPoint.x + 7, FArrowPoint.y + 6)]);
       NE: canvas.Polyline([Point(FArrowPoint.x,     FArrowPoint.y),     Point(FArrowPoint.x, FArrowPoint.y + 6),
                            Point(FArrowPoint.x - 1, FArrowPoint.y + 6), Point(FArrowPoint.x - 1, FArrowPoint.y),
                            Point(FArrowPoint.x - 6, FArrowPoint.y),     Point(FArrowPoint.x - 6, FArrowPoint.y + 1),
                            Point(FArrowPoint.x - 2, FArrowPoint.y + 1), Point(FArrowPoint.x - 2, FArrowPoint.y + 4),
                            Point(FArrowPoint.x - 5, FArrowPoint.y + 7), Point(FArrowPoint.x - 6, FArrowPoint.y + 7),
                            Point(FArrowPoint.x - 3, FArrowPoint.y + 4), Point(FArrowPoint.x - 3, FArrowPoint.y + 3),
                            Point(FArrowPoint.x - 6, FArrowPoint.y + 6), Point(FArrowPoint.x - 7, FArrowPoint.y + 6),
                            Point(FArrowPoint.x - 3, FArrowPoint.y + 2), Point(FArrowPoint.x - 4, FArrowPoint.y + 2),
                            Point(FArrowPoint.x - 7, FArrowPoint.y + 5), Point(FArrowPoint.x - 7, FArrowPoint.y + 6)]);
       SW: canvas.Polyline([Point(FArrowPoint.x,     FArrowPoint.y),     Point(FArrowPoint.x, FArrowPoint.y - 6),
                            Point(FArrowPoint.x + 1, FArrowPoint.y - 6), Point(FArrowPoint.x + 1, FArrowPoint.y),
                            Point(FArrowPoint.x + 6, FArrowPoint.y),     Point(FArrowPoint.x + 6, FArrowPoint.y - 1),
                            Point(FArrowPoint.x + 2, FArrowPoint.y - 1), Point(FArrowPoint.x + 2, FArrowPoint.y - 4),
                            Point(FArrowPoint.x + 5, FArrowPoint.y - 7), Point(FArrowPoint.x + 6, FArrowPoint.y - 7),
                            Point(FArrowPoint.x + 3, FArrowPoint.y - 4), Point(FArrowPoint.x + 3, FArrowPoint.y - 3),
                            Point(FArrowPoint.x + 6, FArrowPoint.y - 6), Point(FArrowPoint.x + 7, FArrowPoint.y - 6),
                            Point(FArrowPoint.x + 3, FArrowPoint.y - 2), Point(FArrowPoint.x + 4, FArrowPoint.y - 2),
                            Point(FArrowPoint.x + 7, FArrowPoint.y - 5), Point(FArrowPoint.x + 7, FArrowPoint.y - 6)]);
       SE: canvas.Polyline([Point(FArrowPoint.x,     FArrowPoint.y),     Point(FArrowPoint.x, FArrowPoint.y - 6),
                            Point(FArrowPoint.x - 1, FArrowPoint.y - 6), Point(FArrowPoint.x - 1, FArrowPoint.y),
                            Point(FArrowPoint.x - 6, FArrowPoint.y),     Point(FArrowPoint.x - 6, FArrowPoint.y - 1),
                            Point(FArrowPoint.x - 2, FArrowPoint.y - 1), Point(FArrowPoint.x - 2, FArrowPoint.y - 4),
                            Point(FArrowPoint.x - 5, FArrowPoint.y - 7), Point(FArrowPoint.x - 6, FArrowPoint.y - 7),
                            Point(FArrowPoint.x - 3, FArrowPoint.y - 4), Point(FArrowPoint.x - 3, FArrowPoint.y - 3),
                            Point(FArrowPoint.x - 6, FArrowPoint.y - 6), Point(FArrowPoint.x - 7, FArrowPoint.y - 6),
                            Point(FArrowPoint.x - 3, FArrowPoint.y - 2), Point(FArrowPoint.x - 4, FArrowPoint.y - 2),
                            Point(FArrowPoint.x - 7, FArrowPoint.y - 5), Point(FArrowPoint.x - 7, FArrowPoint.y - 6)]);
     end;

     // DrawHintText
     canvas.brush.Style := bsClear;
     InflateRect(TextRect, -3, -1);
     if BidiMode = bdRightToLeft then
       DrawText(canvas.handle, PChar(Caption), Length(Caption), TextRect, DT_RIGHT or DT_WORDBREAK or DT_NOPREFIX)
     else
       DrawText(canvas.handle, PChar(Caption), Length(Caption), TextRect, DT_WORDBREAK or DT_NOPREFIX);
end;

procedure TFlatHintWindow.ActivateHint (HintRect: TRect; const AHint: string);
var P : TPoint;
  NordWest, NordEast, SouthWest, SouthEast: TRect;
begin
     GetCursorPos( P );
     
     // Divide the screen in 4 pices
     NordWest :=  Rect(0, 0, Screen.Width div 2, Screen.Height div 2);
     NordEast :=  Rect(Screen.Width div 2, 0, Screen.Width, Screen.Height div 2);
     SouthWest := Rect(0, Screen.Height div 2, Screen.Width div 2, Screen.Height);
     SouthEast := Rect(Screen.Width div 2, Screen.Height div 2, Screen.Width, Screen.Height);

     if PtInRect(NordWest, P) then
       FArrowPos := NW
     else
       if PtInRect(NordEast, P) then
         FArrowPos := NE
       else
         if PtInRect(SouthWest, P) then
           FArrowPos := SW
         else
           FArrowPos := SE;

     ActivateHintAt( HintRect, AHint, P, FArrowPos );
end;

constructor TFlatHintWindow.Create(AOwner: TComponent);
begin
     inherited;
     FBackgroundColor := clWhite;
     FBorderColor := clBlack;
     FArrowBackgroundColor := $0053D2FF;
     FArrowColor := clBlack;
     FHintWidth := 200;
     FHintFont := Screen.HintFont;
end;

procedure TFlatHintWindow.ActivateHintAt(HintRect: TRect; const AHint: string; Pnt: TPoint; AArrow : TArrowPos );
var
  curWidth: Byte;
  HintHeight, HintWidth: Integer;
begin
     Caption := AHint;

     Canvas.Font.Assign(FHintFont);
     // Calculate width and height
     HintRect.Right := HintRect.Left + FHintWidth - 22;

     if BidiMode = bdRightToLeft then
       DrawText(Canvas.Handle, @AHint[1], Length(AHint), HintRect, DT_RIGHT or DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX)
     else
       DrawText(Canvas.Handle, @AHint[1], Length(AHint), HintRect, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);

     DrawText(Canvas.Handle, @AHint[1], Length(AHint), HintRect, DT_CALCRECT or DT_WORDBREAK or DT_NOPREFIX);
     Inc(HintRect.Right, 22);
     Inc(HintRect.Bottom, 6);

{     // Divide the screen in 4 pices
     NordWest :=  Rect(0, 0, Screen.Width div 2, Screen.Height div 2);
     NordEast :=  Rect(Screen.Width div 2, 0, Screen.Width, Screen.Height div 2);
     SouthWest := Rect(0, Screen.Height div 2, Screen.Width div 2, Screen.Height);
     SouthEast := Rect(Screen.Width div 2, Screen.Height div 2, Screen.Width, Screen.Height);

     if PtInRect(NordWest, Pnt) then
       FArrowPos := NW
     else
       if PtInRect(NordEast, Pnt) then
         FArrowPos := NE
       else
         if PtInRect(SouthWest, Pnt) then
           FArrowPos := SW
         else
           FArrowPos := SE;
}

     FArrowPos := AArrow;

     // Calculate the position of the hint
     if FArrowPos = NW then
       curWidth := 12
     else
       curWidth := 5;

     HintHeight := HintRect.Bottom - HintRect.Top;
     HintWidth  := HintRect.Right - HintRect.Left;

     case FArrowPos of
       NW: HintRect := Rect(Pnt.x + curWidth, Pnt.y + curWidth, Pnt.x + HintWidth + curWidth, Pnt.y + HintHeight + curWidth);
       NE: HintRect := Rect(Pnt.x - HintWidth - curWidth, Pnt.y + curWidth, Pnt.x - curWidth, Pnt.y + HintHeight + curWidth);
       SW: HintRect := Rect(Pnt.x + curWidth, Pnt.y - HintHeight - curWidth, Pnt.x + HintWidth + curWidth, Pnt.y - curWidth);
       SE: HintRect := Rect(Pnt.x - HintWidth - curWidth, Pnt.y - HintHeight - curWidth, Pnt.x - curWidth, Pnt.y - curWidth);
     end;

     BoundsRect := HintRect;

     Pnt := ClientToScreen(Point(0, 0));

     SetWindowPos(Handle, HWND_TOPMOST, Pnt.X, Pnt.Y, 0, 0, SWP_SHOWWINDOW or SWP_NOACTIVATE or SWP_NOSIZE);
end;

end.
