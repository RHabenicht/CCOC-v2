unit xslt_transformator;

interface

{$I ccoc_includes.inc}

uses {$IFDEF USE_MSXML}ActiveX{$ELSE}XpvFlXml, XpDOM, XpBase, XpvXSLT, XpvXSLPr, XpvFlBas{$ENDIF},
     XML_Support, ccoc_consts, SysUtils;

function XSLT_Transform( {$IFNDEF USE_MSXML}ObjModel : TXpObjModel; {$ELSE}SourceDoc : TdomDocument; {$ENDIF} StylesheetPath : string; InjectDatatrail : boolean = false ) : string;

implementation

uses main;

function CreateValue( s : widestring ) : TxmlValue;
begin
     Result := TxmlValue.Create;
     Result.AsString := s;
end;

function XSLT_Transform( {$IFNDEF USE_MSXML}ObjModel : TXpObjModel; {$ELSE}SourceDoc : TdomDocument; {$ENDIF} StylesheetPath : string; InjectDatatrail : boolean = false ) : string;
var {$IFDEF USE_MSXML}
    XslTemplate : TxslTemplate;
    XSLT_Dom : TdomDocument;
    XslProc : TXSLProcessor;
    {$ELSE}
    XslProc : TXpXSLProcessor;
    XmlFilter : TXpFilterXML;
    {$ENDIF}
begin
     {$IFDEF USE_MSXML}
     Don''t compile !!!
     CreateFreeThreadedDocument( XSLT_Dom );
     XSLT_Dom.Load( StylesheetPath );
     CreateXslTemplate( XslTemplate );
     XslTemplate.stylesheet := XSLT_Dom;
     CreateXslProcessor( XslProc, XslTemplate );
     with XslProc do
     begin
          input := SourceDoc;
          addParameter( 'use-format', 'yes', '' );
          transform;
          Result := output;
     end;

     FreeDocument( XSLT_Dom );
     {$ELSE}
     XslProc := TXpXSLProcessor.Create( nil );
     XmlFilter := TXpFilterXml.Create( nil );

     XslProc.Filter := XmlFilter;
     XslProc.StyleURL := StylesheetPath;
     XslProc.XmlObjModel := ObjModel;
     XslProc.SetParameter( 'use-format', CreateValue( 'yes' ) );
     if InjectDatatrail then
       with XslProc do
       begin
            SetParameter( 'generator', CreateValue( SGenerator ) );
            SetParameter( 'version', CreateValue( Format( '%d.%d', [CMajorVersion, CMinorVersion] ) ) );
            SetParameter( 'homepage', CreateValue( SHomepage ) );
            SetParameter( 'email', CreateValue( SEmail ) );
            SetParameter( 'show-datatrail', CreateValue( 'yes' ) );
       end;
     XmlFilter.FormattedOutput := false;
     XslProc.ApplyStyle;

     Result := XmlFilter.XMLDocument;

     XslProc.free;
     XmlFilter.free;
     {$ENDIF}
end;

end.
