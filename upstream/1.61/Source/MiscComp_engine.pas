unit MiscComp_Engine;

interface

uses XML_Support, MiscCompDB, SysUtils, G_Engine, ccoc_consts, Forms, MoreForm,
     ccoc_routines;

type
  TItem = class
  public
    Name, Availability, Legality : TFlatEdit;
    Cost : TFlatEditN;
    Index : TFlatEditF;
    Remove : TFlatButton;
    More : TFlatButton;

    Properties : TProperties;

    DomElement : TdomElement;

    procedure LoadFrom( i : integer );
    procedure Calculate; virtual;
    procedure SaveToXML( Doc : TdomDocument ); virtual;
    procedure LoadFromXML( AElement : TdomElement = nil ); virtual;
    constructor Create; virtual;
    destructor Destroy; override;
    class function GetName : string; virtual;
  end;
  TItemClass = class of TItem;

  ///////////////////////////////
  TAudioSpeakers = class( TItem )
  private
    procedure FOnChange( Sender : TObject );
  public
    constructor Create; override;
    procedure Calculate; override;
    class function GetName : string; override;
  end;

  /////////////////////////
  TMonitor = class( TItem )
  private
    procedure FOnChange( Sender : TObject );
  public
    constructor Create; override;
    procedure Calculate; override;
    class function GetName : string; override;
  end;

  /////////////////////////
  TCasing = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  /////////////////////////////////
  TCredstickReader = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  /////////////////////////////////
  TFiberopticCable = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  ////////////////////////////////
  TOfflineStorage = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  /////////////////////////
  TScanner = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  /////////////////////////
  TSignalLocator = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  /////////////////////////
  TSimlink = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  /////////////////////////
  TTouchpad = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  /////////////////////////////////
  TTransceiver = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  /////////////////////////////////
  TVidlinkTransmitter = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  ////////////////////////
  TCamera = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  ////////////////////////
  TSatDish = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

  ////////////////////////
  TMicrowaveDish = class( TItem )
  public
    constructor Create; override;
    procedure Calculate; override;
    procedure SaveToXML( Doc : TdomDocument ); override;
    procedure LoadFromXML( Element : TdomElement ); override;
    class function GetName : string; override;
  end;

const
  MiscCompClasses : array[0..14] of TItemClass = (
    TAudioSpeakers,
    TMonitor,
    TCasing,
    TCredstickReader,
    TFiberopticCable,
    TOfflineStorage,
    TScanner,
    TSignalLocator,
    TSimlink,
    TTouchpad,
    TTransceiver,
    TVidlinkTransmitter,
    TCamera,
    TSatDish,
    TMicrowaveDish );

implementation

uses Terminal_Engine, UI;

{ TItem }

procedure TItem.Calculate;
begin
end;

constructor TItem.Create;
begin
     Name := TFlatEdit.Create( nil );
     Cost := TFlatEditN.Create( nil );
     Availability := TFlatEdit.Create( nil );
     Index := TFlatEditF.Create( nil );
     Legality := TFlatEdit.Create( nil );
     Remove := TFlatButton.Create( nil );
     Remove.FCaption := 'X';
     More   := TFlatButton.Create( nil );
     More.Visible := false;
     SetLength( Properties, 0 );

     Cost.FMaxValue := MaxInt;
end;

destructor TItem.Destroy;
begin
     Name.Free;
     Cost.Free;
     Availability.Free;
     Index.Free;
     Legality.Free;
     Remove.Free;
     More.Free;
     Finalize( Properties );
     SetLength( Properties, 0 );
     inherited;
end;

class function TItem.GetName: string;
begin
     Result := '';
end;

procedure TItem.LoadFrom(i: integer);
begin
     Name.Text := MiscComponents[i].Name;
     Cost.Value := MiscComponents[i].Cost;
     Availability.Text := MiscComponents[i].Availability;
     Index.Value := MiscComponents[i].Index;
     Legality.Text := MiscComponents[i].Legality;
end;

procedure TItem.LoadFromXML(AElement: TdomElement);
begin
     if AElement <> nil then
       DomElement := AElement;
     Name.Text := LoadAttr( DomElement, 'itemid' );
     Cost.Text := LoadAttr( DomElement, 'cost' );
     Availability.Text := LoadAttr( DomElement, 'Availability' );
     Index.Text := LoadAttr( DomElement, 'Street_Index' );
     Legality.Text := LoadAttr( DomElement, 'LegalityCode' );
end;

procedure TItem.SaveToXML( Doc : TdomDocument );
var s : string;
begin
     if DomElement = nil then
       DomElement := Project.DomDocument.createElement( 'SRItem' );

     if Self.ClassType = TItem then
       s := Name.Text
     else
       s := Self.GetName;

     EditedElement := DomElement;
     Attr( EditedElement, 'itemid', s );
     Attr( EditedElement, 'cost', Cost.Value );
     Attr( EditedElement, 'Availability', Availability.Text );
     Attr( EditedElement, 'Street_Index', Index.Text );
     Attr( EditedElement, 'LegalityCode', Legality.Text );
end;

{ TAudioSpeakers }

procedure TAudioSpeakers.Calculate;
var FCost : integer;
begin
     FCost := Cost.Value;
     dec( FCost, 25 );
     FCost := FCost div 225;
     Availability.Text := Format( '%d/%d hrs', [2+FCost, 12+6*FCost] );
end;

constructor TAudioSpeakers.Create;
begin
     inherited;
     LoadFrom( 0 );
     Cost.FOnChange := FOnChange;
end;

procedure TAudioSpeakers.FOnChange(Sender: TObject);
begin
     Calculate;
end;

class function TAudioSpeakers.GetName: string;
begin
     Result := MiscComponents[0].Name;
end;

{ TMonitor }

procedure TMonitor.Calculate;
var FCost : integer;
begin
     FCost := Cost.Value;
     dec( FCost, 100 );
     FCost := FCost div 1000;
     Availability.Text := Format( '%d/%d hrs', [2+FCost, 12+6*FCost] );
end;

constructor TMonitor.Create;
begin
     inherited;
     LoadFrom( 14 );
     Cost.FOnChange := FOnChange;     
end;

procedure TMonitor.FOnChange(Sender: TObject);
begin
     Calculate;
end;

class function TMonitor.GetName: string;
begin
     Result := MiscComponents[14].Name;
end;

{ TCasing }

procedure TCasing.Calculate;
var Barrier : integer;
begin
     Barrier := Properties[0].Data;
     if Barrier = 3 then
     begin
          Name.Text := 'Casing (Barrier: 3)';
          Cost.Value := 100;
          Availability.Text := '2/12 hrs';
          Index.Value := 0.5;
          Legality.Text := 'Legal';
     end else
     begin
          Name.Text := Format( 'Casing (Barrier: %d)', [Barrier] );
          Cost.Value := 100 + 500 * (Barrier-3);
          Availability.Text := Format( '%d/%d hrs', [Barrier, 12*Barrier] );
          Index.Value := 2;
          Legality.Text := 'Legal';
     end;
end;

constructor TCasing.Create;
begin
     inherited;
     LoadFrom( 4 );

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Barrier rating';
          DataType := varInteger;
          Data := 3;
          MinValue := 3;
          MaxValue := MaxInt;
     end;
end;

class function TCasing.GetName: string;
begin
     Result := 'Casing';
end;

procedure TCasing.LoadFromXML(Element: TdomElement);
var Code : integer;
begin
     inherited;
     Val( LoadAttr( Element, 'Barrier'), Properties[0].Data, Code );
     Name.Text := Format( 'Casing (Barrier: %d)', [Properties[0].Data] );
end;

procedure TCasing.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     Attr( EditedElement, 'Barrier', Properties[0].Data );
end;

{ TCredstickReader }

procedure TCredstickReader.Calculate;
var Rating : integer;
begin
     Rating := Properties[0].Data;
     if Rating < 6 then
     begin
          case Rating of
            1:   Cost.Value := Rating * 12000;
            2,3: Cost.Value := Rating * 60000;
            4,5: Cost.Value := Rating * 100000;
          end;
          Availability.Text := 'Always';
          Index.Value := 1;
          Legality.Text := 'Legal';
     end else
     begin
          Cost.Value := 0;
          Availability.Text := 'Restricted';
          Index.Value := 0;
          Legality.Text := 'Restricted';
     end;
     Name.Text := Format( 'Credstick Reader (Rating: %d)', [Rating] );
end;

constructor TCredstickReader.Create;
begin
     inherited;

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Rating';
          DataType := varInteger;
          Data := 1;
          MinValue := 1;
          MaxValue := MaxInt;
     end;
end;

class function TCredstickReader.GetName: string;
begin
     Result := 'Credstick Reader';
end;

procedure TCredstickReader.LoadFromXML(Element: TdomElement);
var Code : integer;
begin
     inherited;
     Val( LoadAttr( Element, 'Rating'), Properties[0].Data, Code );
     Name.Text := Format( 'Credstick Reader (Rating: %d)', [Properties[0].Data] );
end;

procedure TCredstickReader.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     Attr( EditedElement, 'Rating', Properties[0].Data );
end;

{ TFiberopticCable }

procedure TFiberopticCable.Calculate;
var Length : integer;
begin
     Length := Properties[0].Data;
     Cost.Value := Length;
     Name.Text := Format( 'Fiberoptic Cable (Rating: %d)', [Length] );
end;

constructor TFiberopticCable.Create;
begin
     inherited;
     LoadFrom( 9 );

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Length';
          DataType := varInteger;
          Data := 1;
          MinValue := 1;
          MaxValue := MaxInt;
     end;
end;

class function TFiberopticCable.GetName: string;
begin
     Result := 'Fiberoptic Cable';
end;

procedure TFiberopticCable.LoadFromXML(Element: TdomElement);
var Code : integer;
begin
     inherited;
     Val( LoadAttr( Element, 'Length'), Properties[0].Data, Code );
     Name.Text := Format( 'Fiberoptic Cable (Rating: %d)', [Properties[0].Data] );
end;

procedure TFiberopticCable.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     Attr( EditedElement, 'Length', Properties[0].Data );
end;

{ TOfflineStorage }

procedure TOfflineStorage.Calculate;
var Mp : integer;
begin
     Mp := Properties[0].Data;
     Cost.Value := 50 + 5*Mp;
     Name.Text := Format( 'Offline Storage (Mp: %d)', [Mp] );
end;

constructor TOfflineStorage.Create;
begin
     inherited;
     LoadFrom( 15 );

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Mp';
          DataType := varInteger;
          Data := 1;
          MinValue := 1;
          MaxValue := MaxInt;
     end;
end;

class function TOfflineStorage.GetName: string;
begin
     Result := 'Offline Storage';
end;

procedure TOfflineStorage.LoadFromXML(Element: TdomElement);
var Code : integer;
begin
     inherited;
     Val( LoadAttr( Element, 'Mp'), Properties[0].Data, Code );
     Name.Text := Format( 'Offline Storage (Mp: %d)', [Properties[0].Data] );
end;

procedure TOfflineStorage.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     Attr( EditedElement, 'Mp', Properties[0].Data );
end;

{ TScanner }

procedure TScanner.Calculate;
var Rating : integer;
begin
     Rating := Properties[1].Data;
     case Properties[0].Data of
       0: begin
               Cost.Value := Rating * 200;
               Availability.Text := IntToStr(Rating) + '/72 hrs';
               Index.Value := 1;
          end;
       1: begin
               Cost.Value := Rating * 300;
               Availability.Text := IntToStr(Rating+1) + '/72 hrs';
               Index.Value := 2;
          end;
       2: begin
               Cost.Value := Rating * 1000;
               Availability.Text := IntToStr(Rating+2) + '/72 hrs';
               Index.Value := 3;
          end;
       3: begin
               Cost.Value := 100;
               Availability.Text := 'Always';
               Index.Value := 1;
          end;
     end;
     with Properties[0] do
       Self.Name.Text := Format( 'Scanner (%s, Rating: %d)', [ComboStrings[Data], Rating] );
end;

constructor TScanner.Create;
begin
     inherited;
     Legality.Text := 'Legal';

     SetLength( Properties, 2 );
     with Properties[0] do
     begin
          Name := 'Type';
          DataType := varArray;
          Data := 0;
          SetLength( ComboStrings, 4 );
          ComboStrings[0] := 'Fingerprint';
          ComboStrings[1] := 'Palmprint';
          ComboStrings[2] := 'Retinal';
          ComboStrings[3] := 'Picture';
     end;
     with Properties[1] do
     begin
          Name := 'Rating';
          DataType := varInteger;
          Data := 1;
          MinValue := 1;
          MaxValue := MaxInt;
     end;
end;

class function TScanner.GetName: string;
begin
     Result := 'Scanner';
end;

procedure TScanner.LoadFromXML(Element: TdomElement);
var i : integer;
    s : string;
begin
     inherited;
     Val( LoadAttr( Element, 'Rating'), Properties[1].Data, i );
     s := LoadAttr( Element, 'Type');
     Properties[0].Data := 0;
     for i := 0 to High( Properties[0].ComboStrings ) do
     begin
          if Properties[0].ComboStrings[i] = s then
          begin
               Properties[0].Data := i;
               Break;
          end;
     end;
     with Properties[0] do
       Self.Name.Text := Format( 'Scanner (%s, Rating: %d)', [ComboStrings[Data], Properties[1].Data] );
end;

procedure TScanner.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     with Properties[0] do
     begin
          Attr( EditedElement, 'Type', ComboStrings[Data] );
          Attr( EditedElement, 'Rating', Properties[1].Data );
     end;
end;

{ TSignalLocator }

procedure TSignalLocator.Calculate;
var Rating : integer;
begin
     Rating := Properties[1].Data;
     case Properties[0].Data of
       0: Cost.Value := Rating * 200;
       1: Cost.Value := Rating * 500;
     end;
     Availability.Text := IntToStr(Rating) + '/48 hrs';
     with Properties[0] do
       Self.Name.Text := Format( 'Signal Locator (%s, Rating: %d)', [ComboStrings[Data], Rating] );
end;

constructor TSignalLocator.Create;
begin
     inherited;
     Index.Value := 1.5;
     Legality.Text := '8P-U';

     SetLength( Properties, 2 );
     with Properties[0] do
     begin
          Name := 'Type';
          DataType := varArray;
          Data := 0;
          SetLength( ComboStrings, 2 );
          ComboStrings[0] := 'Standard';
          ComboStrings[1] := 'AOD';
     end;
     with Properties[1] do
     begin
          Name := 'Rating';
          DataType := varInteger;
          Data := 1;
          MinValue := 1;
          MaxValue := MaxInt;
     end;
end;

class function TSignalLocator.GetName: string;
begin
     Result := 'Signal Locator';
end;

procedure TSignalLocator.LoadFromXML(Element: TdomElement);
var i : integer;
    s : string;
begin
     inherited;
     Val( LoadAttr( Element, 'Rating'), Properties[1].Data, i );
     s := LoadAttr( Element, 'Type');
     Properties[0].Data := 0;
     for i := 0 to High( Properties[0].ComboStrings ) do
     begin
          if Properties[0].ComboStrings[i] = s then
          begin
               Properties[0].Data := i;
               Break;
          end;
     end;
     with Properties[0] do
       Self.Name.Text := Format( 'Signal Locator (%s, Rating: %d)', [ComboStrings[Data], Properties[1].Data] );
end;

procedure TSignalLocator.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     with Properties[0] do
     begin
          Attr( EditedElement, 'Type', ComboStrings[Data] );
          Attr( EditedElement, 'Rating', Properties[1].Data );
     end;
end;

{ TSimlink }

procedure TSimlink.Calculate;
var Rating : integer;
begin
     Rating := Properties[0].Data;
     Cost.Value := 25000 + 5000*Rating;
     Name.Text := Format( 'Simlink (Rating: %d)', [Rating] );
end;

constructor TSimlink.Create;
begin
     inherited;
     LoadFrom( 19 );

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Rating';
          DataType := varInteger;
          Data := 1;
          MinValue := 1;
          MaxValue := MaxInt;
     end;
end;

class function TSimlink.GetName: string;
begin
     Result := 'Simlink';
end;

procedure TSimlink.LoadFromXML(Element: TdomElement);
var Code : integer;
begin
     inherited;
     Val( LoadAttr( Element, 'Rating'), Properties[0].Data, Code );
     Name.Text := Format( 'Simlink (Rating: %d)', [Properties[0].Data] );
end;

procedure TSimlink.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     Attr( EditedElement, 'Rating', Properties[0].Data );
end;

{ TTouchpad }

procedure TTouchpad.Calculate;
var i : integer;
    s : string;
begin
     LoadFrom( 20 );
     i := Properties[0].Data + Properties[1].Data;
     Cost.Value := 50 + 10 * ( i );
     if i > 0 then
       Index.Value := 1
     else
       Index.Value := 0.5;

     s := '';
     if Properties[0].Data=1 then
       s := 'Mouse, ';
     if Properties[1].Data=1 then
       s := s + 'Trackball'
     else
       Delete( s, Length(s)-1, 2 );
     if s <> '' then
       s := ' (' + s + ')';
     Name.Text := 'Touchpad' + s;
end;

constructor TTouchpad.Create;
begin
     inherited;
     LoadFrom( 20 );

     SetLength( Properties, 2 );
     with Properties[0] do
     begin
          Name := 'w/Mouse adapter';
          DataType := varArray;
          Data := 0;
          SetLength( ComboStrings, 2 );
          ComboStrings[0] := 'No';
          ComboStrings[1] := 'Yes';
     end;
     with Properties[1] do
     begin
          Name := 'w/Trackball adapter';
          DataType := varArray;
          Data := 0;
          SetLength( ComboStrings, 2 );
          ComboStrings[0] := 'No';
          ComboStrings[1] := 'Yes';
     end;
end;

class function TTouchpad.GetName: string;
begin
     Result := 'Touchpad';
end;

procedure TTouchpad.LoadFromXML(Element: TdomElement);
var s : string;
begin
     inherited;
     Properties[0].Data := integer( LoadAttr( Element, 'Mouse') = 'Yes' );
     Properties[1].Data := integer( LoadAttr( Element, 'Trackball') = 'Yes' );

     s := '';
     if Properties[0].Data=1 then
       s := 'Mouse, ';
     if Properties[1].Data=1 then
       s := s + 'Trackball'
     else
       Delete( s, Length(s)-1, 2 );
     if s <> '' then
       s := ' (' + s + ')';
     Name.Text := 'Touchpad' + s;
end;

procedure TTouchpad.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     with Properties[0] do
       if Data = 1 then
         Attr( EditedElement, 'Mouse', 'Yes' );
     with Properties[1] do
       if Data = 1 then
         Attr( EditedElement, 'Trackball', 'Yes' );
end;

{ TTransceiver }

procedure TTransceiver.Calculate;
var Rating : integer;
begin
     Rating := Properties[0].Data;
     Cost.Value := Rating*500;
     Availability.Text := IntToStr(Rating) + '/48 hrs';
     Name.Text := Format( 'Transceiver (Rating: %d)', [Rating] );
end;

constructor TTransceiver.Create;
begin
     inherited;
     Index.Value := 2;
     Legality.Text := '8P-U';

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Rating';
          DataType := varInteger;
          Data := 1;
          MinValue := 1;
          MaxValue := MaxInt;
     end;
end;

class function TTransceiver.GetName: string;
begin
     Result := 'Transceiver';
end;

procedure TTransceiver.LoadFromXML(Element: TdomElement);
var Code : integer;
begin
     inherited;
     Val( LoadAttr( Element, 'Rating'), Properties[0].Data, Code );
     Name.Text := Format( 'Transceiver (Rating: %d)', [Properties[0].Data] );
end;

procedure TTransceiver.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     Attr( EditedElement, 'Rating', Properties[0].Data );
end;

{ TVidlinkTransmitter }

procedure TVidlinkTransmitter.Calculate;
var Rating : integer;
begin
     Rating := Properties[0].Data;
     Cost.Value := Rating * 2000;
     Name.Text := Format( 'Vid-link Transmitter (Rating: %d)', [Rating] );
end;

constructor TVidlinkTransmitter.Create;
begin
     inherited;
     Availability.Text := '4/1 wks';
     Index.Value := 2;
     Legality.Text := '8P-U';

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Rating';
          DataType := varInteger;
          Data := 1;
          MinValue := 1;
          MaxValue := MaxInt;
     end;
end;

class function TVidlinkTransmitter.GetName: string;
begin
     Result := 'Vid-link Transmitter';
end;

procedure TVidlinkTransmitter.LoadFromXML(Element: TdomElement);
var Code : integer;
begin
     inherited;
     Val( LoadAttr( Element, 'Rating'), Properties[0].Data, Code );
     Name.Text := Format( 'Vid-link Transmitter (Rating: %d)', [Properties[0].Data] );
end;

procedure TVidlinkTransmitter.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     Attr( EditedElement, 'Rating', Properties[0].Data );
end;

{ TCamera }

procedure TCamera.Calculate;
begin
     LoadFrom( 2 + Properties[0].Data );
end;

constructor TCamera.Create;
begin
     inherited;

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Type';
          DataType := varArray;
          Data := 0;
          SetLength( ComboStrings, 2 );
          ComboStrings[0] := 'Trideo';
          ComboStrings[1] := 'Video';
     end;
end;

class function TCamera.GetName: string;
begin
     Result := 'Camera';
end;

procedure TCamera.LoadFromXML(Element: TdomElement);
begin
     inherited;
     Properties[0].Data := integer( LoadAttr( Element, 'Type') = 'Video' );
     Name.Text := MiscComponents[2 + Properties[0].Data].Name;
end;

procedure TCamera.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     with Properties[0] do
       Attr( EditedElement, 'Type', ComboStrings[Data] );
end;

{ TSatDish }

procedure TSatDish.Calculate;
begin
     LoadFrom( 27 + Properties[0].Data );
end;

constructor TSatDish.Create;
begin
     inherited;

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Type';
          DataType := varArray;
          Data := 0;
          SetLength( ComboStrings, 3 );
          ComboStrings[0] := 'Standard portable';
          ComboStrings[1] := 'Large portable';
          ComboStrings[2] := 'Fixed-base'
     end;
end;

class function TSatDish.GetName: string;
begin
     Result := 'Satellite Dish';
end;

procedure TSatDish.LoadFromXML(Element: TdomElement);
var s : string;
begin
     inherited;
     s := LoadAttr( Element, 'Type');
     with Properties[0] do
       if s = ComboStrings[0] then Data := 0 else
       if s = ComboStrings[1] then Data := 1 else
       if s = ComboStrings[2] then Data := 2;
     Name.Text := MiscComponents[27 + Properties[0].Data].Name;
end;

procedure TSatDish.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     with Properties[0] do
       Attr( EditedElement, 'Type', ComboStrings[Data] );
end;

{ TMicrowaveDish }

procedure TMicrowaveDish.Calculate;
begin
     LoadFrom( 24 + Properties[0].Data );
end;

constructor TMicrowaveDish.Create;
begin
     inherited;

     SetLength( Properties, 1 );
     with Properties[0] do
     begin
          Name := 'Type';
          DataType := varArray;
          Data := 0;
          SetLength( ComboStrings, 3 );
          ComboStrings[0] := 'Standard portable';
          ComboStrings[1] := 'Large portable';
          ComboStrings[2] := 'Fixed-base'
     end;
end;

class function TMicrowaveDish.GetName: string;
begin
     Result := 'Microwave Dish';
end;

procedure TMicrowaveDish.LoadFromXML(Element: TdomElement);
var s : string;
begin
     inherited;
     s := LoadAttr( Element, 'Type');
     with Properties[0] do
       if s = ComboStrings[0] then Data := 0 else
       if s = ComboStrings[1] then Data := 1 else
       if s = ComboStrings[2] then Data := 2;
     Name.Text := MiscComponents[24 + Properties[0].Data].Name;
end;


procedure TMicrowaveDish.SaveToXML(Doc: TdomDocument);
begin
     inherited;
     with Properties[0] do
       Attr( EditedElement, 'Type', ComboStrings[Data] );
end;

end.
