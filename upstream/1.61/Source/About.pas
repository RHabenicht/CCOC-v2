unit About;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, ShellApi, FadingCredits, Clipbrd, Menus, ExtCtrls, PngImage,
  ccoc_consts;

type
  TAboutForm = class(TForm)
    Label1: TLabel;
    Button1: TButton;
    Label2: TLabel;
    FadingCredits1: TFadingCredits;
    Label3: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    PopupMenu1: TPopupMenu;
    Copyaddress1: TMenuItem;
    Panel1: TPanel;
    VersionLabel: TLabel;
    Label5: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    procedure Label3Click(Sender: TObject);
    procedure Copyaddress1Click(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    { Private declarations }
    procedure WMNCHitTest( var Msg : TWMNcHitTest ); message WM_NCHITTEST;
  public
    { Public declarations }
    LogoDIB : TBitmap;
  end;

var
  AboutForm: TAboutForm = nil;

implementation

{$R *.DFM}

procedure TAboutForm.Label3Click(Sender: TObject);
begin
     ShellExecute( Handle, 'open', PChar( (Sender as TControl).Hint), '', '', SW_SHOWMAXIMIZED );
end;

procedure TAboutForm.Copyaddress1Click(Sender: TObject);
begin
     Clipboard.AsText := (PopupMenu1.PopupComponent as TControl).Hint;
end;

procedure TAboutForm.FormCreate(Sender: TObject);
var PngImage : TPngObject;
begin
     VersionLabel.Caption := Format( 'Version %d.%d (%s)', [CMajorVersion, CMinorVersion, SReleaseDate] );

     SetWindowRgn( Handle,
                   CreateRoundRectRgn( 0, 0, ClientWidth, ClientHeight, 30, 30 ),
                   false );
     Canvas.Brush.Style := bsClear;

     { Load Logo from the image resource Splash_32 }
     PngImage := TPngObject.Create;
     PngImage.LoadFromResourceName( hInstance, 'splash_image' );

     LogoDIB := TBitmap.Create;
     with LogoDIB do
     begin
          Width := 420;
          Height := 255;
          PixelFormat := pf24bit;
     end;
     PngImage.Draw( LogoDIB.Canvas, Rect( 0, 0, 420, 255 ) );

     PngImage.Free;
end;

procedure TAboutForm.FormPaint(Sender: TObject);
begin
     Canvas.RoundRect( 0, 0, ClientWidth-1, ClientHeight-1, 30, 30 );
     Canvas.Draw( 16, 16, LogoDIB );
end;

procedure TAboutForm.WMNCHitTest(var Msg: TWMNcHitTest);
begin
     Msg.Result := HTCAPTION;
end;

procedure TAboutForm.FormDestroy(Sender: TObject);
begin
     LogoDIB.Free;
end;

end.
