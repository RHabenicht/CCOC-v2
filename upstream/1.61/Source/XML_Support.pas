unit XML_Support;

interface

{$I ccoc_includes.inc}

uses
  {$IFDEF USE_MSXML}
  ComObj,
  ActiveX,
  MSXML2_TLB;
  {$ELSE}
//  XDOM_3_1;
  XpDOM, XpvXSLPr;
  {$ENDIF}

type
  {$IFDEF USE_MSXML}
  TdomElement = IXMLDOMElement;
  TdomDocument = IXMLDOMDocument;
  TdomNode = IXMLDOMNode;
  TdomText = IXMLDOMText;
  TxslTemplate = IXSLTemplate;
  TxslProcessor = IXSLProcessor;
  {$ELSE}
  TdomElement = XpDOM.TXpElement;
  TdomDocument = XpDOM.TXpDocument;
  TdomNode = XpDOM.TXpNode;
  TdomText = XpDOM.TXpText;

  TdomImplementation = XpDOM.TXpDOMImplementation;
  TXmlToDomParser = XpDOM.TXpObjModel;
//  TXpToXmlParser = XpDOM.TXpToXmlParser;
  TxslProcessor = XpvXSLPr.TXpXSLProcessor;
  TxmlValue = TXpValue;
  {$ENDIF}

function IsElement( node : TdomNode ) : boolean;
function IsText( node : TdomNode ) : boolean;
procedure CreateDocument( var ADomDocument : TdomDocument{.$IFNDEF USE_MSXML; ADomImpl : TdomImplementation {$ENDIF} );
procedure FreeDocument( var ADomDocument : TdomDocument );
{$IFDEF USE_MSXML}
procedure CreateXslTemplate( var AXslTemplate : TxslTemplate );
procedure CreateXslProcessor( var AXslProc : TxslProcessor; XslTemplate : TxslTemplate );
procedure CreateFreeThreadedDocument( var ADomDocument : TdomDocument );
{$ENDIF}

implementation

function IsElement( node : TdomNode ) : boolean;
begin
     {$IFDEF USE_MSXML}
     Result := node.nodeType = NODE_ELEMENT;
     {$ELSE}
     Result := node.nodeType = ELEMENT_NODE;
     {$ENDIF}
end;

function IsText( node : TdomNode ) : boolean;
begin
     {$IFDEF USE_MSXML}
     Result := node.nodeType = NODE_TEXT;
     {$ELSE}
     Result := node.nodeType = TEXT_NODE;
     {$ENDIF}
end;

procedure CreateDocument( var ADomDocument : TdomDocument{.$IFNDEF USE_MSXML; ADomImpl : TdomImplementation {$ENDIF} );
begin
     {$IFDEF USE_MSXML}
     ADomDocument := CreateComObject( CLASS_DOMDocument40 ) as IXMLDOMDocument;
     with ADomDocument do
       documentElement := createElement( 'paydata' );
     {$ELSE}
//     ADomDocument := ADomImpl.createDocument( 'paydata', '', nil );
     ADomDocument := TdomDocument.Create;
     with ADomDocument do
       AppendChild( CreateElement( 'paydata' ) );
     {$ENDIF}
end;

procedure FreeDocument( var ADomDocument : TdomDocument );
begin
     if ADomDocument = nil then
       exit;
     {$IFNDEF USE_MSXML}
//     ADomDocument.domImplementation.freeDocument( ADomDocument );
     ADomDocument.Release;
     {$ENDIF}
     ADomDocument := nil;
end;

{$IFDEF USE_MSXML}
procedure CreateXslTemplate( var AXslTemplate : TxslTemplate );
begin
     AXslTemplate := CreateComObject( CLASS_XSLTemplate40 ) as TxslTemplate;
end;

procedure CreateXslProcessor( var AXslProc : TxslProcessor; XslTemplate : TxslTemplate );
begin
     AXslProc := XslTemplate.createProcessor;
end;

procedure CreateFreeThreadedDocument( var ADomDocument : TdomDocument );
begin
     ADomDocument := CreateComObject( CLASS_FreeThreadedDOMDocument40 ) as TdomDocument;
end;
{$ENDIF}

end.
