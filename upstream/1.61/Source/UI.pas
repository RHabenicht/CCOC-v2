unit UI;

interface

{$I ccoc_includes.inc}

uses Forms, G_Engine, Edit_Deck_Engine, Edit_CC_Engine, Edit_MiscComp_Engine,
     Edit_Utility_Engine, Edit_IC_Engine, Edit_Worm_Engine, Edit_Frame_Engine,
     XML_Support, Contnrs, ccoc_consts, ccoc_routines, Windows, SysUtils, Classes,
     AxCtrls, ActiveX, Dialogs;

type
  TProject = class
  private
    FCost : integer;

    {$IFNDEF USE_MSXML}
    FDomImplementation : TdomImplementation;
    FXmlToDomParser : TXmlToDomParser;
//    FDomToXmlParser : TDomToXmlParser;
    {$ENDIF}
    FDomDocument : TdomDocument;

    procedure ProcessCyberterminal(el: TdomElement);
    procedure ProcessSRItems(el: TdomElement);
    function Recurse(el: TdomElement) : boolean;
    function RecurseServicing(el: TdomElement) : boolean;
    function Shortcut( IntPages : TObjectList; PageClass : TCustomEditPageClass ) : TCustomEditPage;
  public
    Loading : integer; // when 0 - not loading
    FChanged : boolean;
    FOnRefresh : TNotifyEvent;

    PageScrollBox : TScrollBox;
    Pages : TObjectList;
    EditedFileName : string;

    ServicingType : string;

    {$IFNDEF USE_MSXML}
//    function DomImplementation : TdomImplementation;
//    function DomToXmlParser : TDomToXmlParser;
    function XmlToDomParser : TXmlToDomParser;
    {$ENDIF}
    function DomDocument : TdomDocument;

    procedure Calculate;
    function IsChanged : boolean;
    procedure ChangePage( Index : integer );
    procedure DeletePage( Index : integer );
    function AddPage(Index: integer) : TCustomEditPage;
    procedure DoRefresh;
    function GetCost : integer;

    procedure LoadFromDOM( ADoc : TdomDocument; Servicing : boolean = false );
    procedure LoadFromString( s : string; Servicing : boolean = false );
    procedure LoadFromOldFile( FileName : string; Servicing : boolean = false );
    procedure LoadFromFile( FileName : string; Servicing : boolean = false );
    procedure LoadFromStream( Stream : {$IFDEF USE_MSXML}IStream{$ELSE}TStream{$ENDIF}; Servicing : boolean = false );
    procedure SaveToDOM( ADomDocument : TdomDocument = nil; Temp : boolean = false );
    procedure SaveToFile( FileName : string; Temp : boolean = false );
    procedure SaveToStream( Stream : {$IFDEF USE_MSXML}IStream{$ELSE}TStream{$ENDIF}; Temp : boolean = false );
    function  SaveToString( Temp : boolean = false ) : string;
    procedure New( CreateRoot : boolean = true );
    procedure DisconnectControls;
    procedure UpdateOldFile;

    constructor Create;
    destructor Destroy; override;
  end;

const
  PageClasses : array[0..6] of TCustomEditPageClass = (
    TEditDeckPage,
    TEditCCPage,
    TEditMiscCompPage,
    TEditUtilityPage,
    TEdit_IC_Page,
    TEditWormPage,
    TEditFramePage );

var
  Project : TProject;

implementation

uses main;

function TProject.Shortcut( IntPages : TObjectList; PageClass : TCustomEditPageClass ) : TCustomEditPage;
var i : integer;
begin
     Result := nil;
     for i := 0 to IntPages.Count-1 do
       if IntPages[i] is PageClass then
       begin
//            Result := TCustomEditPage( IntPages[i] );
//            Break;
            exit;
       end;
     if Result = nil then
     begin
          Result := PageClass.CreateParent( PageScrollBox );
          IntPages.Add( Result );
     end;
     Pages.Add( Result )
end;

procedure TProject.ProcessSRItems( el : TdomElement );
var IntPages : TObjectList;
    s : widestring;
    s1 : widestring;
    PageClass : TCustomEditPageClass;
    Page : TCustomEditPage;
    i : integer;
    t : TdomElement;
begin
     IntPages := TObjectList.Create( false );

     t := findFirstChildElement( el );
     while Assigned( t ) do
     begin
          PageClass := nil;
          if t.tagName = 'SRItem' then
          begin
               PageClass := TEditMiscCompPage;
          end else
          if t.tagName = 'program' then
          begin
               LoadAttr( t, 'type', s );
               if s = 'utility' then
                 PageClass := TEditUtilityPage
               else
               if s = 'IC' then
               begin
                    LoadAttr( t, 'itemid', s1 );
                    if s1 = 'IC Construct' then
                    begin
                         PageClass := TEditFramePage;
                    end else
                    begin
                         PageClass := TEdit_IC_Page;
                    end
               end else
               if s = 'worm' then
                 PageClass := TEditWormPage
               else
               if s = 'frame' then
                 PageClass := TEditFramePage;
          end;

          if PageClass <> nil then
            Page := ShortCut( IntPages, PageClass )
          else
            Page := nil;
          if Page <> nil then
            Page.LoadFromXML( t.parentNode as TdomElement );

          t := findNextSiblingElement( t );
     end;

     if IntPages.Count = 0 then
     begin
          LoadAttr( el, 'name', s );
          PageClass := TEditMiscCompPage;
          for i := 0 to High( PageClasses )do
            if PageClasses[i].GetPageName = s then
            begin
                 PageClass := PageClasses[i];
                 break;
            end;
          Page := PageClass.CreateParent( PageScrollBox );
          Page.LoadFromXML( el );
          Pages.Add( Page );
     end;

     IntPages.Free;
end;

procedure TProject.ProcessCyberterminal( el : TdomElement );
var Page : TCustomEditPage;
    s : widestring;
begin
     LoadAttr( el, 'type', s );
     if s = 'cranial' then
       Page := TEditCCPage.CreateParent( PageScrollBox )
     else
       Page := TEditDeckPage.CreateParent( PageScrollBox );

     Page.LoadFromXML( el );
     Pages.Add( Page );
end;

// Looks for SRItems/Cyberdecks, and returns 1 if SRItems,
// 2 if Cyberdeck, -1 if nothing was found.
function TProject.Recurse( el : TdomElement ) : boolean;
begin
     Result := false;
     if el.tagName = 'SRItems' then
     begin
          ProcessSRItems( el );
          Result := true;
     end else
     if el.tagName = 'cyberterminal' then
     begin
          ProcessCyberterminal( el );
          Result := true;
     end else
     begin
          el := findFirstChildElement( el );
          while Assigned( el ) do
          begin
               Recurse( el );
               el := findNextSiblingElement( el );
          end;
     end;
end;

function TProject.RecurseServicing( el : TdomElement ) : boolean;
var Cranial : boolean;
    tempNode : tdomNode;
begin
     Result := false;
     if (el.tagName = 'SRItems') and (LoadAttr(el, 'name') = ServicingType) then
     begin
          CreateDocument( FDomDocument{.$IFNDEF USE_MSXML, DomImplementation{$ENDIF} );
          tempNode :=
            {$IFDEF USE_MSXML}
            el
            {$ELSE}
            FDomDocument.importNode(el, true)
            {$ENDIF};
          FDomDocument.documentElement.appendChild( tempNode );
          ProcessSRItems( tempNode as TdomElement );
          Result := true;
     end else
     if (el.tagName = 'cyberterminal') then
     begin
          Cranial := LoadAttr(el, 'type') = 'cranial';
          if (Cranial and (ServicingType = 'Cranial Cyberterminal')) or
             (not Cranial and (ServicingType = 'Cyberterminal') ) then
          begin
               CreateDocument( FDomDocument{.$IFNDEF USE_MSXML, DomImplementation{$ENDIF} );
               tempNode :=
                 {$IFDEF USE_MSXML}
                 el
                 {$ELSE}
                 FDomDocument.importNode(el, true)
                 {$ENDIF};
               FDomDocument.documentElement.appendChild( tempNode );
               ProcessCyberterminal( tempNode as TdomElement );
               Result := true;
          end;
     end else
     begin
          el := findFirstChildElement( el );
          while Assigned( el ) do
          begin
               if RecurseServicing( el ) then
                 exit;
               el := findNextSiblingElement( el );
          end;
     end;
end;

procedure TProject.LoadFromDOM( ADoc : TdomDocument; Servicing : boolean = false );
var s : string;
begin
     inc( Loading );
     try
       if FDomDocument <> ADoc then
         New( false );
       if Servicing then
       begin
            RecurseServicing( {FDomDocument.}ADoc.documentElement );
            if Pages.Count = 0 then
            begin
                 ShowMessageFmt( 'Could not find entries of type %s; Reseting editor.', [ServicingType] );
                 s := ServicingType;
                 ServicingType := '';
                 Form1.ListView1.Clear;
                 Form1.Server.SetType( s );
            end;
            TCustomEditPage(Pages[0]).Changed := true;

            FreeDocument( ADoc );
       end else
       begin
            FDomDocument := ADoc;
            Recurse( FDomDocument.documentElement );
       end;
     finally
       dec( Loading );
     end;
     FChanged := {false}Servicing;
     Calculate;
end;

procedure TProject.ChangePage( Index : integer );
begin
     with PageScrollBox do
     begin
          if Index = Tag then
            exit;
          DisableAutoRange;
          if Tag <> -1 then
            Controls[Tag].Visible := false;
          Tag := Index;
          if Index <> -1 then
            Controls[Index].Visible := true;
          EnableAutoRange;
     end;
end;

procedure TProject.New( CreateRoot : boolean = true );
begin
     EditedFileName := SUntitled;
     PageScrollBox.Tag := -1;
     DisconnectControls;
     Pages.Clear;

     DomDocument.RemoveAll;
     if CreateRoot then
       with FDomDocument do
         AppendChild( CreateElement( 'paydata' ) );

     FChanged := {false}ServicingType <> '';
end;

constructor TProject.Create;
begin
     Pages := TObjectList.Create;
     EditedFileName := 'untitled';
     FChanged := false;
end;

destructor TProject.Destroy;
begin
     Pages.OwnsObjects := false;
     Pages.Free;
     {$IFNDEF USE_MSXML}
     FDomImplementation.Free;
     {$ENDIF}
     inherited;
end;

procedure TProject.DisconnectControls;
var i : integer;
begin
     for i := 0 to Pages.Count-1 do
       TCustomEditPage( Pages[i] ).Parent := nil;
end;

function TProject.IsChanged: boolean;
var i : integer;
begin
     Result := FChanged;
     if Result then
       exit;
     for i := 0 to Pages.Count-1 do
       if TCustomEditPage( Pages[i] ).Changed then
       begin
            Result := true;
            exit;
       end;
end;

procedure TProject.SaveToDOM( ADomDocument : TdomDocument = nil; Temp : boolean = false );
var i : integer;
    el : TdomElement;
begin
     if ADomDocument = nil then
       ADomDocument := DomDocument;

     if ServicingType = '' then
     begin
          // Setting Datatrail
          el := ReturnElement( ADomDocument.documentElement, 'datatrail' );
          ReturnTextNode( ReturnElement(el, 'generator') ).data := SGenerator;
          ReturnTextNode( ReturnElement(el, 'version') ).data := Format( '%d.%d', [CMajorVersion, CMinorVersion] );
          ReturnTextNode( ReturnElement(el, 'homepage') ).data := SHomepage;
          ReturnTextNode( ReturnElement(el, 'email') ).data := SEmail;
     end;

     if Temp then
     begin
          for i := 0 to Pages.Count-1 do
          begin
               TCustomEditPage(Pages[i]).SaveToXML( true );
               if TCustomEditPage(Pages[i]).DomElement.OwnerDocument <> ADomDocument then
                 el := ADomDocument.ImportNode( TCustomEditPage(Pages[i]).DomElement, true ) as TdomElement
               else
                 el := TCustomEditPage(Pages[i]).DomElement;
               ADomDocument.documentElement.appendChild( el );
          end;
     end else
     begin
          for i := 0 to Pages.Count-1 do
          begin
               el := TCustomEditPage(Pages[i]).DomElement;
               TCustomEditPage(Pages[i]).SaveToXML( false );
               if (el = nil) or (el.ParentNode = nil) then 
                 ADomDocument.documentElement.appendChild( TCustomEditPage(Pages[i]).DomElement );
          end;
     end;

     if not Temp then
       FChanged := false;
end;

procedure TProject.DeletePage(Index: integer);
begin
     with TCustomEditPage( Pages[Index] ) do
     begin
          Parent := nil;
          if Assigned( DomElement ) then
            DomElement.parentNode.removeChild( DomElement );
     end;
     Pages.Delete( Index );
     FChanged := true;
     DoRefresh;     
end;

procedure TProject.LoadFromString(s : string; Servicing : boolean = false);
begin
     New( false );
     {$IFDEF USE_MSXML}
     DomDocument.loadXML(s);
     LoadFromDOM( DomDocument, Servicing );
     {$ELSE}
     XmlToDomParser.LoadMemory( PChar(s)^, length(s) );
     LoadFromDOM(
       XmlToDomParser.Document, Servicing
        );
     {$ENDIF}
end;

procedure Recur( el : TdomElement );
var ws : widestring;
begin
     if (el.tagName = 'SRItem') then
     begin
          ws := LoadAttr( el, 'itemid' );
          if (ws = 'Microwave Dish') or (ws = 'Satellite Dish') then
          begin
               if LoadAttr( el, 'Type' ) = 'Lage portable' then
                 Attr( el, 'Type', 'Large portable' );
          end;
     end else
     if (el.tagName = 'program') then
     begin
          if LoadAttr( el, 'itemid' ) = 'Cloack' then
            Attr( el, 'itemid', 'Cloak' );
     end;

     el := findFirstChildElement( el );
     while Assigned(el) do
     begin
          Recur( el );
          el := findNextSiblingElement( el );
     end;
end;

procedure TProject.UpdateOldFile;
var el : TdomElement;
begin
     el := DomDocument.documentElement;
     Recur( el );
end;

procedure TProject.LoadFromOldFile( FileName : string; Servicing : boolean = false );
begin
     New( false );
     {$IFDEF USE_MSXML}
     DomDocument.load(FileName);
     {$ELSE}
     XmlToDomParser.LoadDataSource( FileName );
     FDomDocument := XmlToDomParser.Document;
     {$ENDIF}

     UpdateOldFile;
     LoadFromDOM( FDomDocument, Servicing );
     EditedFileName := FileName;
end;

procedure TProject.LoadFromStream( Stream : {$IFDEF USE_MSXML}IStream{$ELSE}TStream{$ENDIF}; Servicing : boolean = false );
begin
     New( false );
     {$IFDEF USE_MSXML}
     DomDocument.load(Stream);
     LoadFromDOM( DomDocument, Servicing );
     {$ELSE}
     XmlToDomParser.LoadStream( Stream );
     LoadFromDOM(
       XmlToDomParser.Document, Servicing
        );
     {$ENDIF}
end;

procedure TProject.LoadFromFile(FileName: string; Servicing : boolean = false);
begin
     New( false );
     {$IFDEF USE_MSXML}
     DomDocument.load(FileName);
     LoadFromDOM( DomDocument, Servicing );
     {$ELSE}
     XmlToDomParser.LoadDataSource( FileName );
     LoadFromDOM(
       XmlToDomParser.Document, Servicing
        );
     {$ENDIF}

     EditedFileName := FileName;
end;

procedure TProject.SaveToFile(FileName: string; Temp : boolean = false);
{$IFNDEF USE_MSXML}
var Stream : TFileStream;
{$ENDIF}
begin
     if not Temp then
       EditedFileName := FileName;

     {$IFDEF USE_MSXML}
     SaveToDOM( nil, Temp );
     FDomDocument.save( FileName );
     {$ELSE}
     Stream := TFileStream.Create( FileName, fmCreate );
     SaveToStream( Stream, Temp );
     Stream.Free;
     {$ENDIF}
end;

procedure TProject.SaveToStream( Stream : {$IFDEF USE_MSXML}IStream{$ELSE}TStream{$ENDIF}; Temp : boolean = false );
begin
     SaveToDOM( nil, Temp );

     {$IFDEF USE_MSXML}
     DomDocument.save( Stream );
     {$ELSE}
     XmlToDomParser.SaveToStream( Stream );
     {$ENDIF}
end;

function TProject.SaveToString( Temp : boolean = false ) : string;
begin
     SaveToDOM( nil, Temp );

     {$IFDEF USE_MSXML}
     Result := DomDocument.xml;
     {$ELSE}
     Result := XmlToDomParser.XmlDocument;
     {$ENDIF}
end;

function TProject.DomDocument: TdomDocument;
begin
     if FDomDocument = nil then
       CreateDocument( FDomDocument{.$IFNDEF USE_MSXML, DomImplementation{$ENDIF} );

     Result := FDomDocument;
end;

{$IFNDEF USE_MSXML}
{function TProject.DomImplementation: TdomImplementation;
begin
     if FDomImplementation = nil then
     begin
          FDomImplementation := TDomImplementation.Create;
     end;
     Result := FDomImplementation;
end;
}
{function TProject.DomToXmlParser: TDomToXmlParser;
begin
     if FDomToXmlParser = nil then
     begin
          FDomToXmlParser := TDomToXmlParser.Create( nil );
          FDomToXmlParser.DOMImpl := DomImplementation;
     end;
     Result := FDomToXmlParser;
end;
}
function TProject.XmlToDomParser: TXmlToDomParser;
begin
     if FXmlToDomParser = nil then
     begin
          FXmlToDomParser := TXmlToDomParser.Create( nil );
//          FXmlToDomParser.DOMImpl := DomImplementation;
          FXmlToDomParser.Document := DomDocument;  
          FXmlToDomParser.RaiseErrors := true;
     end;
     Result := FXmlToDomParser;
end;
{$ENDIF}

function TProject.AddPage(Index: integer) : TCustomEditPage;
begin
     PageScrollBox.AutoScroll := false;
     Result := PageClasses[index].CreateParent( PageScrollBox );
     PageScrollBox.AutoScroll := true;
     Project.Pages.Add( Result );
     FChanged := true;
     DoRefresh;
end;

procedure TProject.DoRefresh;
begin
     if Assigned( FOnRefresh ) then
       FOnRefresh( Self );
end;

function TProject.GetCost: integer;
begin
     if IsChanged then
     begin
          Calculate;
     end;
     Result := FCost;
end;

procedure TProject.Calculate;
var i : integer;
begin
     FCost := 0;
     for i := 0 to Pages.Count-1 do
       inc( FCost, TCustomEditpage(Pages[i]).GetCost );
end;

{ TStreamIntAdapter

constructor TStreamIntAdapter.Create(AStreamInt: IStream);
begin
     inherited Create;
     FStreamInt := AStreamInt;
end;

function TStreamIntAdapter.Read(var Buffer; Count: Integer): Longint;
begin
     FStreamInt.Read( @Buffer, Count, @Result );
end;

function TStreamIntAdapter.Write(const Buffer; Count: Integer): Longint;
begin
     FStreamInt.Write( @Buffer, Count, @Result );
end; }

initialization

  Project := TProject.Create;

finalization

  Project.Free;

end.
