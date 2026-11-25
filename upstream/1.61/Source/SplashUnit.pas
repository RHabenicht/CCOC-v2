unit SplashUnit;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  ExtCtrls, pngimage;

type
  TSplashForm = class(TForm)
    Timer1: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure FormClick(Sender: TObject);
    procedure FormDeactivate(Sender: TObject);
  private
    procedure UpdateWindow;
    { Private declarations }
  public
    { Public declarations }
  end;

var
  LayerWindow : boolean;
  ClipRegion : HRGN;
  SrcDIB : TBitmap;

  UpdateLayeredWindow : function( Handle : HWND; hdcDst : HDC; pptDst : PPoint; psize : PSize;
                                  hdcSrc : HWND; pptSrc : PPoint; crKey : COLORREF; pblend : PBLENDFUNCTION;
                                  dwFlags : DWORD ) : BOOL; stdcall;


implementation

{$R *.DFM}

procedure TSplashForm.UpdateWindow;
var
  ScreenDC    : HDC;
  NewWinPos   : TPoint;
  NewWinSize  : TSize;
  BlendFunc   : Windows.TBlendFunction;
  LayerPos    : TPoint;
begin
     // Blend function, currently the only member that can be changed in this
     // structure is SourceConstantAlpha, all other members must be set to
     // constants as defined in the msdn.
     BlendFunc.BlendOp             := AC_SRC_OVER;
     BlendFunc.BlendFlags          := 0;
     BlendFunc.SourceConstantAlpha := 255;
     BlendFunc.AlphaFormat         := AC_SRC_ALPHA;

     // The new window position.
     NewWinPos       := Point(Screen.DesktopWidth div 2 - Width div 2,
                              Screen.DesktopHeight div 2 - Height div 2);

     // The new window size.
     NewWinSize.cx   := Width;
     NewWinSize.cy   := Height;

     // The new position of the layer in the hdc.
     LayerPos := Point(0,0);

     // Resize the form to the size of the bitmap. Make sure we set ClientWidth and
     // ClientHeight and *not* just the Width/Height properties.
     ClientHeight := Height;
     ClientWidth  := Width;

     ScreenDC := GetDC( 0 );

     // Call UpdateLayeredWindow. This only needs to be done once, unless the form
     // changes in any way, apart from window position.
     UpdateLayeredWindow(Handle, ScreenDC, @NewWinPos, @NewWinSize, SrcDIB.Canvas.Handle, @LayerPos, 0, @BlendFunc, ULW_ALPHA);

     ReleaseDC( Handle, ScreenDC );
end;

procedure Short( Src, SrcAlpha, Dst : pointer );
var i : integer;
begin
     // We need to copy 3 bytes from Src and one byte from SrcAlpha into 4 bytes of Dst
     for i := 0 to 419 do
     begin
          inc( integer(dst), 3 );

          pbyte(dst)^ := pbyte(SrcAlpha)^;
          inc( integer(dst) );
          inc( integer(srcAlpha) );
     end;
end;

procedure Short2( Dst : pointer );
var i : integer;
    a : byte;
begin
     for i := 0 to 419 do
     begin
          a := pbyte( integer(Dst)+3 )^;
          pbyte( integer(dst) + 0 )^ := (pbyte( integer(dst) + 0 )^ * a) shr 8;
          pbyte( integer(dst) + 1 )^ := (pbyte( integer(dst) + 1 )^ * a) shr 8;
          pbyte( integer(dst) + 2 )^ := (pbyte( integer(dst) + 2 )^ * a) shr 8;
          inc( integer(dst), 4 );
     end;
end;

procedure MultiplyAlpha( DIB : TBitmap );
var i : integer;
begin
     for i := 0 to 254 do
     begin
          Short2( DIB.ScanLine[i] );
     end;
end;

procedure TSplashForm.FormCreate(Sender: TObject);
var i : cardinal;
    VersionInfo : TOSVersionInfo;
    PngImage : TPngObject;
begin
     { Determining if we running Windows 2000 and up }
     VersionInfo.dwOSVersionInfoSize := SizeOf( VersionInfo );
     GetVersionEx( VersionInfo );
     LayerWindow := VersionInfo.dwMajorVersion >= 5;

     if LayerWindow then
     begin
          { Trying to dynamically load UpdateLayeredWindow from 'user32.dll' }
          @UpdateLayeredWindow := GetProcAddress( GetModuleHandle('user32.dll'), 'UpdateLayeredWindow' );
          if @UpdateLayeredWindow = nil then
          begin
               { Failure: Fallback to non-layered windowing }
               LayerWindow := false;
          end;
     end;

     { Loading the Splash bitmap from resources }
     PngImage := TPngObject.Create;
     PngImage.LoadFromResourceName( hInstance, 'splash_image' );

     SrcDIB := TBitmap.Create;
     SrcDIB.Width := 420;
     SrcDIB.Height := 255;
     SrcDIB.PixelFormat := pf32bit;
     PngImage.Draw( SrcDIB.Canvas, Rect(0, 0, 420, 255) );

     if LayerWindow then
     begin
          { Set extended style of our window so it will be layered }
          i := GetWindowLong( Handle, GWL_EXSTYLE );
          SetWindowLong( Handle, GWL_EXSTYLE, i or WS_EX_LAYERED );

          { Pre-multiply image, and set layering }
          for i := 0 to 254 do
          begin
               Short( PngImage.Scanline[i], PngImage.AlphaScanline[i], SrcDIB.ScanLine[i] );
          end;
          MultiplyAlpha( SrcDIB );
          UpdateWindow;
     end else
     begin
          { Moving the form to the middle of the desktop }
          SetWindowPos( Handle, HWND_TOP, Screen.DesktopWidth div 2 - Width div 2,
                                          Screen.DesktopHeight div 2 - Height div 2,
                                          0, 0, SWP_NOSIZE );
          { Setting rounded-rectangle Window Region }
          SetWindowRgn( Handle,
                        CreateRoundRectRgn( 0, 0, Width, Height, 30, 20 ),
                        true );

          { Setting Brush style to Clear so RoundRect in FormPaint will not erase }
          { the image                                                             }
          Canvas.Brush.Style := bsClear;
     end;
     PngImage.Free;
end;

procedure TSplashForm.FormDestroy(Sender: TObject);
begin
     SrcDIB.Free;
end;

procedure TSplashForm.FormPaint(Sender: TObject);
begin
     if not LayerWindow then
     begin
          BitBlt( Canvas.Handle, 0, 3, Width, Height, SrcDIB.Canvas.Handle, 0, 0, SRCCOPY );
          Canvas.RoundRect( 0, 0, Width-1, Height-1, 30, 20 );
     end;
end;

procedure TSplashForm.Timer1Timer(Sender: TObject);
begin
     Release;
end;

procedure TSplashForm.FormClick(Sender: TObject);
begin
     Timer1Timer( nil );
end;

procedure TSplashForm.FormDeactivate(Sender: TObject);
begin
     Timer1Timer( nil );
end;

end.
