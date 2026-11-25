unit main;

// Version 1.61
//
// Package - all executables, sources, misc files and auxilary
//           files that are part of CCOC.
//
// The contents of this Package are subject to the Mozilla Public License
// Version 1.1 (the "License"); you may not use this file except in compliance
// with the License. You may obtain a copy of the License at http://www.mozilla.org/MPL/
//
// Software distributed under the License is distributed on an "AS IS" basis,
// WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License for the
// specific language governing rights and limitations under the License.
//
// The original code is CCOC, first released on February 18, 2004.
//
// The initial developer of the original code is Carmi Grushko (sf_yourshadow@bezeqint.net)
//
//----------------------------------------------------------------------------------------------------------------------

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Terminal_Engine, ExtCtrls, ComObj,
  Edit_Deck_Engine, edit_cc_engine, g_engine, UI, Software_Engine,
  FrameEditForm, Edit_Frame_Engine, Edit_MiscComp_Engine, Menus,
  ccoc_consts, ComCtrls, ccoc_routines, XSLT_Form, Character_Engine,
  Cyberterminal_Construction_Engine, ccoc_types, CCOC_Server, About;

type
  TForm1 = class(TForm)
    PopupMenu1: TPopupMenu;
    Delete1: TMenuItem;
    Rename1: TMenuItem;
    AddPageMenu: TPopupMenu;
    Panel1: TPanel;
    Panel2: TPanel;
    Splitter1: TSplitter;
    Panel3: TPanel;
    Memo1: TMemo;
    Label1: TLabel;
    TotalCostLabel: TLabel;
    Button5: TButton;
    ListView1: TListView;
    Panel4: TPanel;
    ScrollBox1: TScrollBox;
    Splitter2: TSplitter;
    MainMenu1: TMainMenu;
    File1: TMenuItem;
    Exit1: TMenuItem;
    N1: TMenuItem;
    N2: TMenuItem;
    SaveAs1: TMenuItem;
    Open1: TMenuItem;
    New1: TMenuItem;
    ExporttoHTML1: TMenuItem;
    Help1: TMenuItem;
    About1: TMenuItem;
    OpenDialog1: TOpenDialog;
    SaveDialog1: TSaveDialog;
    Save1: TMenuItem;
    OpenOldFile1: TMenuItem;
    Settings1: TMenuItem;
    Character1: TMenuItem;
    UpdateClient1: TMenuItem;
    Clear1: TMenuItem;
    RegisterCOMserver1: TMenuItem;
    RegisterSIFFtypelibrary1: TMenuItem;
    COM1: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure Rename1Click(Sender: TObject);
    procedure AddPageMenuClick(Sender: TObject);
    procedure Delete1Click(Sender: TObject);
    procedure Button5Click(Sender: TObject);
    procedure ListView1SelectItem(Sender: TObject; Item: TListItem;
      Selected: Boolean);
    procedure ListView1ContextPopup(Sender: TObject; MousePos: TPoint;
      var Handled: Boolean);
    procedure EditPageRefresh( Sender : TObject );
    procedure New1Click(Sender: TObject);
    procedure Clear1Click(Sender : TObject);
    procedure Open1Click(Sender: TObject);
    procedure SaveAs1Click(Sender: TObject);
    procedure Exit1Click(Sender: TObject);
    procedure About1Click(Sender: TObject);
    procedure ExporttoHTML1Click(Sender: TObject);
    procedure OpenOldFile1Click(Sender: TObject);
    procedure Save1Click(Sender: TObject);
    procedure FormCloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure Character1Click(Sender: TObject);
    procedure Settings1Click(Sender: TObject);
    procedure RegisterCOMserver1Click(Sender: TObject);
    procedure RegisterSIFFtypelibrary1Click(Sender: TObject);
  public
    Character : TCharacter;
    Server : TCcocServer;
    Connection : integer;
    procedure DisplayFormCaption;
    function HandleDataChange: boolean;
    procedure SaveToFile(FileName: string);
    procedure ShowServingGUI;
  end;

var
  Form1: TForm1;
  EditPage : TEditPage;
  IsServing : boolean = false;

implementation

uses Edit_Software_Engine, Software_DB, ComServ, XML_Support, CCOC_TLB, SIFF_TLB, ActiveX;

{$R *.DFM}

var
  Frame : TFrame;


procedure TForm1.FormCreate(Sender: TObject);
var i : integer;
    MenuItem : TMenuItem;
begin
     ThousandSeparator := ',';
     DecimalSeparator := '.';

     ListView1.ItemIndex := -1;

     Project.PageScrollBox := ScrollBox1;
     Project.FOnRefresh := EditPageRefresh;

     for i := 0 to High(PageClasses) do
     begin
          MenuItem := TMenuItem.Create( AddPageMenu );
          with MenuItem do
          begin
               Caption := PageClasses[i].GetPageName;
               Tag := i;
               OnClick := AddPageMenuClick;
          end;
          AddPageMenu.Items.Add( MenuItem );
     end;

     ScrollBox1.Tag := -1;
     Project.ChangePage( -1 );

     FillChar( Character, SizeOf(Character), 0 );

     HintWindowClass := TFlatHintWindow;

     if ComServer.StartMode = smStandalone then
     begin
          Visible := true;
          DisplayFormCaption;
     end;

     ///////////////////////////////////// Test Zone

end;

procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
begin
     if Assigned( Server ) then
       Server.Fire_OnClose;
     Server.Free;
     Frame.Free;
     Project.DisconnectControls;
end;

procedure TForm1.Rename1Click(Sender: TObject);
var s : string;
begin
     s := TCustomEditPage( ScrollBox1.Controls[ ListView1.ItemIndex ] ).GetNameExtension;
     if InputQuery( 'Change name', 'New name', s ) then
     begin
          with TCustomEditPage( ScrollBox1.Controls[ ListView1.ItemIndex ] ) do
          begin
               SetNameExtension( s );
               ListView1.Items[ ListView1.ItemIndex ].Caption := GetPageName + ' (' + GetNameExtension + ') *';
               DisplayFormCaption;
          end;
     end;
end;

procedure TForm1.Delete1Click(Sender: TObject);
begin
     if ListView1.ItemIndex = -1 then
       exit;
     Project.ChangePage( -1 );
     Project.DeletePage( ListView1.ItemIndex );
     ListView1.Items.Delete( ListView1.ItemIndex );
end;

procedure TForm1.AddPageMenuClick(Sender: TObject);
var i : integer;
begin
     i := TMenuItem(Sender).Tag;
     with Project.AddPage( i ) do
     begin
          Left := 10;
          Top := 10;
          New;
          with ListView1.Items.Add do
          begin
               Caption := GetPageName + ' (' + GetNameExtension + ')';
               SubItems.Add( FormatCur(GetCost) );
          end;
          FOnRefresh := EditPageRefresh;
          FCharacter := @Character;
     end;
     Project.ChangePage( ListView1.Items.Count-1 );
     ListView1.ItemIndex := ListView1.Items.Count-1;
end;

procedure TForm1.Button5Click(Sender: TObject);
var p : TPoint;
begin
     p := Button5.ClientToScreen( Point(0,Button5.Height) );
     AddPageMenu.Popup( p.x, p.y );
end;

procedure TForm1.ListView1SelectItem(Sender: TObject; Item: TListItem;
  Selected: Boolean);
begin
     if Selected then
       Project.ChangePage( Item.Index );
end;

procedure TForm1.ListView1ContextPopup(Sender: TObject; MousePos: TPoint;
  var Handled: Boolean);
begin
     if ListView1.Selected = nil then
     begin
          Handled := true;
          exit;
     end;
end;

procedure TForm1.EditPageRefresh(Sender: TObject);
var i : integer;
    s : string;
begin
     for i := 0 to Project.Pages.Count-1 do
     begin
          if (Sender = nil) or (Project.Pages[i] = Sender) then
          begin
               with ListView1.Items[i], TCustomEditPage(Project.Pages[i]) do
               begin
                    SubItems[0] := FormatCur( GetCost );
                    if Changed then
                      s := ' *'
                    else
                      s := '';
                    Caption := GetPageName + ' (' + GetNameExtension + ')' + s;
               end;
               break;
          end;
     end;

     DisplayFormCaption;
end;

procedure TForm1.DisplayFormCaption;
var s : string;
    w : string;
begin
     if Project.IsChanged then
       s := '*';
     if Assigned( Server ) then
       w := 'Editing Data'
     else
       w := Project.EditedFileName;
     Caption := Format( SFormCaption, [CMajorVersion, CMinorVersion, SReleaseDate, w, s] );
     TotalCostLabel.Caption := 'Total cost: ' + FormatCur( Project.GetCost );
end;

procedure TForm1.New1Click(Sender: TObject);
begin
     if HandleDataChange then
     begin
          Project.New;
          Project.DisconnectControls;
          ListView1.Clear;
          DisplayFormCaption;
     end;
end;

procedure TForm1.Open1Click(Sender: TObject);
var i : integer;
begin
     if HandleDataChange and OpenDialog1.Execute then
     begin
          Project.LoadFromFile( OpenDialog1.FileName, Assigned(Server) );

          ListView1.Clear;
          for i := 0 to Project.Pages.Count-1 do
            with TCustomEditPage(Project.Pages[i]) do
            begin
                 Left := 10;
                 Top := 10;
                 Visible := false;
                 with ListView1.Items.Add do
                 begin
                      Caption := GetPageName + ' (' + GetNameExtension + ')';
                      SubItems.Add( FormatCur(GetCost) );
                 end;
                 FOnRefresh := EditPageRefresh;
                 FCharacter := @Character;
            end;
          ListView1.ItemIndex := -1;
          Project.PageScrollBox.Tag := -1;
          DisplayFormCaption;
     end;
end;

procedure TForm1.SaveToFile( FileName : string );
begin
     Project.SaveToFile( FileName, Assigned(Server) );
     Form1.EditPageRefresh( nil );
end;

procedure TForm1.SaveAs1Click(Sender: TObject);
begin
     if SaveDialog1.Execute then
     begin
          SaveToFile( SaveDialog1.FileName );
     end;
end;

procedure TForm1.Exit1Click(Sender: TObject);
begin
     Close;
end;

procedure TForm1.About1Click(Sender: TObject);
begin
{     ShowMessage( 'Written by Carmi Grushko, sf_yourshadow@bezeqint.net'+NewLine+
                  'SourceForge homepage - http://sf.net/projects/ccoc/'+NewLine+
                  'Homepage - http://ccoc.sf.net/'+NewLine+
                  'Released under MPL 1.1' );}
     with TAboutForm.Create(Self) do
     begin
          ShowModal;
          Free;
     end;
end;

procedure TForm1.ExporttoHTML1Click(Sender: TObject);
begin
     with TXSLTDialog.Create( Self ) do
     begin
          ShowModal;
     end;
end;

procedure TForm1.OpenOldFile1Click(Sender: TObject);
var i : integer;
begin
     if HandleDataChange and OpenDialog1.Execute then
     begin
          Project.LoadFromOldFile( OpenDialog1.FileName, Assigned(Server) );

          ListView1.Clear;
          for i := 0 to Project.Pages.Count-1 do
            with TCustomEditPage(Project.Pages[i]) do
            begin
                 Left := 10;
                 Top := 10;
                 Visible := false;
                 with ListView1.Items.Add do
                 begin
                      Caption := GetPageName + ' (' + GetNameExtension + ')';
                      SubItems.Add( FormatCur(GetCost) );
                 end;
                 FOnRefresh := EditPageRefresh;
            end;
          ListView1.ItemIndex := -1;
          Project.PageScrollBox.Tag := -1;
          DisplayFormCaption;
     end;
end;

function TForm1.HandleDataChange: boolean;
var i : integer;
    s : string;
begin
     Result := not Project.IsChanged;
     if not Result then
     begin
          if Assigned( Server ) then
            s := 'Edited Data'
          else
            s := Project.EditedFileName;
          i := MessageBox( Project.PageScrollBox.Handle, PChar(Format(SDataChanged, [s] )), 'Confirm', MB_YESNOCANCEL or MB_ICONEXCLAMATION );
          if i = id_Yes then
          begin
               Save1Click(nil);
               Result := not Project.IsChanged;
               exit;
          end
          else
          if i = id_No then
          begin
               Result := true;
               exit;
          end;
     end;
end;


procedure TForm1.Save1Click(Sender: TObject);
begin
     if Assigned( Server ) then
       Server.Fire_OnChange
     else
     begin
          if Project.EditedFileName = SUntitled then
            SaveAs1Click(nil)
          else
            SaveToFile( Project.EditedFileName );
     end;
end;

procedure TForm1.FormCloseQuery(Sender: TObject; var CanClose: Boolean);
begin
     CanClose := HandleDataChange;
end;

procedure TForm1.Character1Click(Sender: TObject);
begin
     with TCharacterEditForm.Create(Self) do
     begin
          FCharacter := @Character;
          Init;
          ShowModal;
          Free;
     end;
end;

procedure TForm1.ShowServingGUI;
begin
     IsServing := true;
     Button5.Enabled := false;
     Delete1.Enabled := false;
     New1.Caption := 'Clear';
     New1.OnClick := Clear1Click;
     Save1.Caption := 'Update Client';
end;

procedure TForm1.Clear1Click(Sender: TObject);
begin
     if HandleDataChange then
     begin
          Project.FChanged := true;
          with TCustomEditPage(Project.Pages[0]) do
          begin
               New;
               Changed := true;
          end;

          EditPageRefresh(nil);
     end;
end;

procedure TForm1.Settings1Click(Sender: TObject);
begin
     if IsServerInstalled then
          RegisterCOMserver1.Caption := 'Unregister COM server'
     else
          RegisterCOMserver1.Caption := 'Register COM server';

     if IsSIFFInstalled then
       RegisterSIFFtypelibrary1.Caption := 'Unregister SIFF type library'
     else
       RegisterSIFFtypelibrary1.Caption := 'Register SIFF type library'
end;

procedure TForm1.RegisterCOMserver1Click(Sender: TObject);
const
  SInstalling = 'This will register CCOC and SIFF into the registry,'#13#10+
                'which will allow other programs to work with it.'#13#10+
                'Proceed ?';
  SUninstalling =
                'This will unregister the CCOC COM server from the resgitry.'#13#10+
                'Other programs will not be able to work with it.'#13#10+
                'Proceed ?';
begin
     if not IsServerInstalled then
     begin
          if MessageBox( Handle, PChar( SInstalling ), 'Confirm', mb_yesno or mb_defbutton2 or mb_iconexclamation ) = idYes then
          begin
               RegisterTypeLibs;
          end;
     end else
     begin
          if MessageBox( Handle, PChar( SUninstalling ), 'Confirm', mb_yesno or mb_defbutton2 or mb_iconexclamation  ) = idYes then
          begin
               UnregisterTypeLibs;
          end;
     end;
end;

procedure TForm1.RegisterSIFFtypelibrary1Click(Sender: TObject);
const
  SInstalling = 'This will register the SIFF type library into the registry,'#13#10+
                'which will allow other programs to work with it.'#13#10+
                'Proceed ?';
  SUninstalling =
                'This will unregister the SIFF type library from the resgitry.'#13#10+
                'Other programs will not be able to work with it.'#13#10+
                'Proceed ?';
begin
     if IsSIFFInstalled then
     begin
          // Unregister
          if MessageBox( Handle, PChar( SUninstalling ), 'Confirm', mb_yesno or mb_defbutton2 or mb_iconexclamation ) = idYes then
          begin
               UnregisterSIFF;
               MessageBox( Handle, 'Uninstalled successfully', 'Info', mb_ok or mb_iconinformation );
          end;
     end else
     begin
          // Register
          if MessageBox( Handle, PChar( SInstalling ), 'Confirm', mb_yesno or mb_defbutton2 or mb_iconexclamation ) = idYes then
          begin
               RegisterSIFF;
               MessageBox( Handle, 'Installed successfully', 'Info', mb_ok or mb_iconinformation );
          end;
     end;
end;

end.
