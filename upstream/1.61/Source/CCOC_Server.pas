unit CCOC_Server;

{$I ccoc_includes.inc}

{$WARN SYMBOL_PLATFORM OFF}

interface

uses
  Windows, AxCtrls, Classes, ComObj, CCOC_TLB, SIFF_TLB, StdVcl, CCOC_Consts,
  SysUtils, ActiveX, ccoc_routines, ComCtrls, xslt_transformator, xml_support;

type
  TCcocServer = class(TAutoObject, IConnectionPointContainer, ISiffEditRequest)
  private
    FConnectionPoints: TConnectionPoints;
    FConnectionPoint: TConnectionPoint;
    FEvents: ISiffEditRequestEvents;
    { note: FEvents maintains a *single* event sink. For access to more
      than one event sink, use FConnectionPoint.SinkList, and iterate
      through the list of sinks. }
    procedure RaiseError( Msg : string; Result : HRESULT );
    procedure SetEditProperties;
  public
    procedure GetData(var AData: OleVariant); safecall;
    procedure GetDataProperties(const Wanted: WideString; out Values: WideString); safecall;
    procedure GetDataProperty(const Wanted: WideString; out Value: WideString); safecall;
    procedure SetData(AData: OleVariant); safecall;
    procedure SetType(const AType: WideString); safecall;
    procedure Render(const AFormat: WideString; out Result: WideString); safecall;
    procedure StartEdit; safecall;

    property ConnectionPoints: TConnectionPoints read FConnectionPoints implements IConnectionPointContainer;
    procedure EventSinkChanged(const EventSink: IUnknown); override;
  public
    procedure Initialize; override;
    procedure Fire_OnClose;
    procedure Fire_OnChange;
  end;

function IsServerInstalled : boolean;
function IsSIFFInstalled : boolean;
procedure RegisterSIFF;
procedure UnregisterSIFF;
procedure RegisterTypeLibs;
procedure UnregisterTypeLibs;

implementation

uses ComServ, Main, UI, Variants, G_Engine, Edit_CC_Engine, Edit_Software_Engine, Registry, Forms,
  XpDOM;

function IsServerInstalled : boolean;
var
  Registry: TRegistry;
begin
  Registry := TRegistry.Create(KEY_READ);
  try
    Registry.RootKey := HKEY_CLASSES_ROOT;
    Result := Registry.KeyExists( 'CLSID\'+GUIDToString(CLASS_CcocServer) );
  finally
    Registry.Free;
  end;
end;

function IsSIFFInstalled : boolean;
var
  Registry: TRegistry;
begin
  Registry := TRegistry.Create(KEY_READ);
  try
    Registry.RootKey := HKEY_CLASSES_ROOT;
    Result := Registry.KeyExists( 'TypeLib\'+GUIDToString(LIBID_SIFF) );
  finally
    Registry.Free;
  end;
end;

procedure RegisterSIFF;
var ModuleName : widestring;
    TypeLib : ITypeLib;
begin
     ModuleName := ParamStr(0)+'\2';
     OleCheck( LoadTypeLib( PWideChar(ModuleName), TypeLib ) );
     OleCheck( RegisterTypeLib( TypeLib, PWideChar(ModuleName), '' ) );
end;

procedure UnregisterSIFF;
begin
     OleCheck( UnRegisterTypeLib(LIBID_SIFF, SIFFMajorVersion, SIFFMinorVersion, 0, SYS_WIN32) );
end;

procedure RegisterTypeLibs;
begin
     if not IsSIFFInstalled then
       RegisterSIFF;
     TAutoObjectFactory.Create(ComServer, TCcocServer, Class_CcocServer,
       ciSingleInstance, tmApartment);
     ComServer.UpdateRegistry( true );

     MessageBox( Application.Handle, 'Installed successfully', 'Info', mb_ok or mb_iconinformation );
end;

procedure UnregisterTypeLibs;
var b : boolean;
begin
     b := IsSIFFInstalled;
     if not b then
       RegisterSIFF;
     TAutoObjectFactory.Create(ComServer, TCcocServer, Class_CcocServer,
       ciSingleInstance, tmApartment);
     ComServer.UpdateRegistry( false );
     if not b then
       UnregisterSIFF;

     MessageBox( Application.Handle, 'Uninstalled successfully', 'Info', mb_ok or mb_iconinformation );       
end;

procedure TCcocServer.SetType(const AType: WideString); safecall;
var i : integer;
begin
     if Project.ServicingType <> '' then
       RaiseError( STypeSet, E_UNEXPECTED );
     for i := 0 to High( PageClasses ) do
     begin
          if AType = PageClasses[i].GetPageName then
          begin
               with Form1, Project.AddPage( i ) do
               begin
                    New;

                    SetEditProperties;

                    FCharacter := @Character;
                    Changed := false;
                    Project.FChanged := false;
               end;
               with Form1 do
               begin
                    Project.ChangePage( ListView1.Items.Count-1 );
                    ListView1.ItemIndex := ListView1.Items.Count-1;
               end;

               Project.ServicingType := AType;
               exit;
          end;
     end;
     RaiseError( Format(SUnrecognizedType, [AType]), E_INVALIDARG );
end;

procedure TCcocServer.SetData(AData: OleVariant); safecall;
//var Int : IUnknown;
    {$IFNDEF USE_MSXML}
//    Stream : TOleStream;
//    s : tstringstream;
    {$ENDIF}
begin
     if Project.ServicingType <> '' then
     begin
          case VarType( AData ) of
            varOleStr: with Project do
                       begin
                            LoadFromString( AData, true );
                            SetEditProperties;
                            TCustomEditPage( Project.Pages[0] ).Changed := false;
                            FChanged := false;
                            Form1.DisplayFormCaption;
                       end;
(*
            varUnknown: if Supports( AData, IStream ) then
                        begin
                             Int := AData;
                             {$IFNDEF USE_MSXML}
                             Stream := TOleStream.Create( Int as IStream );
                             s := tstringstream.Create('');
                             s.CopyFrom( Stream, 0 );
                             messagebox( 0, pchar(inttostr(stream.position)), '', mb_ok );
                             messagebox( 0, pchar(s.datastring), '', mb_ok );
//                             Project.LoadFromStream( {Stream}s, true );
                             Project.LoadFromString( s.DataString, true );
                             s.free;

                             Stream.Free;
                             {$ELSE}
                             Project.LoadFromStream( Int as IStream );
                             {$ENDIF}
                        end else
                        begin
                             RaiseError( SUnsupportedDataType, E_INVALIDARG );
                        end;
*)
          else
            RaiseError( SUnsupportedDataType, E_INVALIDARG );
          end;
     end else
     begin
          RaiseError( STypeNotSet, E_UNEXPECTED );
     end;
end;

procedure TCcocServer.StartEdit; safecall;
begin
     Form1.DisplayFormCaption;
     Form1.Show;
end;

procedure TCcocServer.GetData(var AData: OleVariant); safecall;
//var Int : IUnknown;
    {$IFNDEF USE_MSXML}
//    Stream : TOleStream;
    {$ENDIF}
begin
     if Project.ServicingType <> '' then
     begin
          case VarType( AData ) of
            varOleStr:  begin
                             // This code returns CCOC data without the 'paydata' tag
                             Project.SaveToDOM( nil, true );
                             {$IFDEF USE_MSXML}
                             AData := findFirstChildElement( Project.DomDocument.documentElement ).xml;
                             {$ELSE}
                             AData := findFirstChildElement( Project.DomDocument.documentElement ).XmlDocument;
                             {$ENDIF}

                             Project.FChanged := false;
                             TCustomEditPage( Project.Pages[0] ).Changed := false;
                             Form1.EditPageRefresh( nil );
                        end;
(*
            varUnknown: if Supports( AData, IStream ) then
                        begin
                             Int := AData;
                             {$IFNDEF USE_MSXML}
                             Stream := TOleStream.Create( Int as IStream );
                             Project.SaveToStream( Stream );
                             Stream.Free;
                             {$ELSE}
                             Project.SaveToStream( Int as IStream );
                             {$ENDIF}
                             Form1.EditPageRefresh( nil );
                        end else
                        begin
                             RaiseError( SUnsupportedDataType, E_INVALIDARG );
                        end;
*)
          else
            RaiseError( SUnsupportedDataType, E_INVALIDARG );
          end;
     end else
     begin
          RaiseError( STypeNotSet, E_UNEXPECTED );
     end;
end;

procedure TCcocServer.GetDataProperties(const Wanted: WideString; out Values: WideString); safecall;
var s : widestring;
    tw : widestring;
    t : widestring;
    i : integer;
begin
     try
       Values := '';
       tw := Wanted;
       while( tw <> '' ) do
       begin
            i := Pos( '<;!;>', tw );
            if i <> 0 then
            begin
                 s := Copy( tw, 1, i-1 );
                 Delete( tw, 1, i+4 );
            end else
            begin
                 s := tw;
                 tw := '';
            end;
            GetDataProperty( s, t );
            Values := Values + t + '<;!;>';
       end;
     except
       RaiseError( SUnsupportedDataType, E_INVALIDARG );
     end;
end;

procedure TCcocServer.Initialize;
begin
     inherited Initialize;
     FConnectionPoints := TConnectionPoints.Create(Self);
     if AutoFactory.EventTypeInfo <> nil then
       FConnectionPoint := FConnectionPoints.CreateConnectionPoint(
         AutoFactory.EventIID, ckSingle, EventConnect)
     else FConnectionPoint := nil;

     Form1.ShowServingGUI;
     Form1.Server := Self;
end;

procedure TCcocServer.EventSinkChanged(const EventSink: IUnknown);
begin
     FEvents := EventSink as ISiffEditRequestEvents
end;

procedure TCcocServer.RaiseError(Msg: string; Result: HRESULT);
begin
     raise EOleException.Create(
       Msg, Result, Factory.ProgID, '', -1 );
end;

procedure TCcocServer.Fire_OnChange;
var
  i: Integer;
  EventSinkList: TList;
  EventSink: ISiffEditRequestEvents;
begin
     if FConnectionPoint <> nil then
     begin
          EventSinkList := FConnectionPoint.SinkList; {get the list of client sinks }
          for i := 0 to EventSinkList.Count - 1 do
          begin
               EventSink := IUnknown(EventSinkList[i]) as ISiffEditRequestEvents;
               EventSink.OnChange;
          end;
     end;
end;

procedure TCcocServer.Fire_OnClose;
var
  i: Integer;
  EventSinkList: TList;
  EventSink: ISiffEditRequestEvents;
begin
     if FConnectionPoint <> nil then
     begin
          EventSinkList := FConnectionPoint.SinkList; {get the list of client sinks }
          for i := 0 to EventSinkList.Count - 1 do
          begin
               EventSink := IUnknown(EventSinkList[i]) as ISiffEditRequestEvents;
               EventSink.OnClose;
          end;
     end;
end;

procedure TCcocServer.GetDataProperty(const Wanted: WideString; out Value: WideString);
begin
     if Wanted = 'name' then
       Value := TCustomEditPage(Project.Pages[0]).GetNameExtension else
     if Wanted = 'cost' then
       Value := IntToStr( TCustomEditPage(Project.Pages[0]).GetCost ) else
     if (Wanted = 'essence') and (Project.Pages[0] is TEditCCPage) then
       Value := FloatToStr( TEditCCPage(Project.Pages[0]).CC.Essence ) else
     if (Wanted = 'mpsize') and (Project.Pages[0] is TEditSoftwarePage) then
       Value := IntToStr( TEditSoftwarePage(Project.Pages[0]).GetSize ) else
       Value := '';
end;

procedure TCcocServer.SetEditProperties;
var Item : TListItem;
begin
     with TCustomEditPage( Project.Pages[0] ) do
     begin
          Left := 10;
          Top := 10;
          if Form1.ListView1.Items.Count = 0 then
            Item := Form1.ListView1.Items.Add
          else
            Item := Form1.ListView1.Items[0];

          with Item do
          begin
               Caption := GetPageName + ' (' + GetNameExtension + ')';
               if SubItems.Count = 0 then
                 SubItems.Add( FormatCur(GetCost) )
               else
                 SubItems[0] := FormatCur(GetCost);
          end;
          FOnRefresh := Form1.EditPageRefresh;
          FCharacter := @Form1.Character;
     end;
end;

procedure TCcocServer.Render(const AFormat: WideString; out Result: WideString);
var b : boolean;
    StylePath : string;
    XML_Dom : TdomDocument;
begin
     if AFormat = 'html' then
     begin
          b := Project.IsChanged;
          if b then
          begin
               CreateDocument( XML_Dom );
               with Project do
               begin
                    SaveToDOM( XML_Dom, true );
                    DomDocument.AddRef;
                    XmlToDomParser.Document := XML_Dom;
               end;
          end;
          StylePath := ExtractFilePath( ParamStr(0) ) + 'Transformations\first.xslt';
          Result := XSLT_Transform( Project.XmlToDomParser, StylePath, true );
          if b then
          begin
               Project.XmlToDomParser.Document := Project.DomDocument;
               Project.DomDocument.Release;
          end;
     end else
       RaiseError( Format(SUnrecognizedType, [AFormat]), E_INVALIDARG );
end;

initialization
{  TAutoObjectFactory.Create(ComServer, TCcocServer, Class_CcocServer,
    ciSingleInstance, tmApartment);}
end.
