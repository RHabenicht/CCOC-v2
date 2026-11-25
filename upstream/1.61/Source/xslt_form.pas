unit xslt_form;

interface

{$I ccoc_includes.inc}

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons, UI, XML_Support, ShellApi, xslt_transformator
  {$IFDEF USE_MSXML}, ActiveX{$ELSE}, XpvFlXml, XpDOM, XpBase, XpvXSLT, XpvXSLPr, XpvFlBas{$ENDIF};

type
  TXSLTDialog = class(TForm)
    GroupBox1: TGroupBox;
    GroupBox3: TGroupBox;
    Label4: TLabel;
    HTMLEdit: TEdit;
    SpeedButton1: TSpeedButton;
    GroupBox4: TGroupBox;
    Label5: TLabel;
    SpeedButton2: TSpeedButton;
    XSLTEdit: TEdit;
    Button1: TButton;
    Button2: TButton;
    OpenDialog1: TOpenDialog;
    SaveDialog1: TSaveDialog;
    CheckBox1: TCheckBox;
    procedure SpeedButton2Click(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    function CheckPaths : boolean;
    { Private declarations }
  public
    { Public declarations }
  end;

var
  XSLTDialog: TXSLTDialog;

implementation

{$R *.dfm}

procedure TXSLTDialog.SpeedButton2Click(Sender: TObject);
begin
     if OpenDialog1.Execute then
     begin
          XSLTEdit.Text := OpenDialog1.FileName;
     end;
end;

procedure TXSLTDialog.SpeedButton1Click(Sender: TObject);
begin
     if SaveDialog1.Execute then
     begin
          HTMLEdit.Text := SaveDialog1.FileName;
     end;
end;

function FileExists( s : string ) : boolean;
var h : THandle;
begin
     h := Windows.CreateFile( PChar(s), 0, 0, nil, OPEN_EXISTING, 0, 0 );
     Result := h <> INVALID_HANDLE_VALUE;
     Windows.CloseHandle( h );
end;

function TXSLTDialog.CheckPaths : boolean;

  procedure Error( s : string );
  begin
       MessageBox( Handle, PChar(s), 'Error', mb_ok or MB_ICONHAND );
       Result := true;
       Abort;
  end;

begin
     if not FileExists( XSLTEdit.Text ) then
     begin
          Error( 'Cannot find the XSLT file. Aborted.' );
     end;

     Result := true;
end;

function GetTempFile : string;
var TempDir, TempFile : PChar;
    TempDirLength : integer;
begin
     TempDirLength := GetTempPath( 0, nil );
     TempDir := StrAlloc( TempDirLength );
     GetTempPath( TempDirLength, TempDir );
     TempFile := StrAlloc( MAX_PATH );
     GetTempFileName( TempDir, 'xml', 0, TempFile );
     Result := TempFile;
end;

procedure Replace( var s : string; old, new : string );
var i : integer;
begin
     i := pos( old, s );
     if i <> 0 then
     begin
          delete( s, i, Length(old) );
          Insert( new, s, i );
     end;
end;

procedure TXSLTDialog.Button2Click(Sender: TObject);
var FileStream : TFileStream;
    XML_Dom : TdomDocument;
    s : string;
begin
     CheckPaths;

     {$IFDEF USE_MSXML}
     FileStream := TFileStream.Create( HTMLEdit.Text, fmCreate );
     CreateDocument( XML_Dom );
     Project.SaveToDOM( XML_Dom, true );
     s := XSLT_Transform( XML_Dom, XSLTEdit.Text );
     FileStream := TFileStream.Create( HTMLEdit.Text, fmCreate );
     FileStream.Write( PChar(s)^, Length(s) );
     FileStream.Free;
     FreeDocument( XML_Dom );
     {$ELSE}
     CreateDocument( XML_Dom );
     Project.SaveToDOM( XML_Dom, true );
     Project.DomDocument.AddRef;
     Project.XmlToDomParser.Document := XML_Dom;

     s := XSLT_Transform( Project.XmlToDomParser, XSLTEdit.Text );
     FileStream := TFileStream.Create( HTMLEdit.Text, fmCreate );
     FileStream.Write( PChar(s)^, Length(s) );
     FileStream.Free;

     Project.XmlToDomParser.Document := Project.DomDocument;
     Project.DomDocument.Release;
     {$ENDIF}
     if CheckBox1.Checked then
     begin
          ShellExecute( Handle, 'open', PChar(HTMLEdit.Text), '', '', SW_NORMAL )
     end;
     ModalResult := mrOk;
end;

end.
