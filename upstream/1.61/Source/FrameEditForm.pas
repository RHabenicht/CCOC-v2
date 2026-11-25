unit FrameEditForm;

interface

uses Forms, MoreForm, Windows, Controls, Classes, Software_Engine,
     stdctrls, Graphics, G_Engine, ccoc_consts, SoftwareLoader, Messages,
     Edit_Utility_Engine, Edit_IC_Engine, SysUtils, Task_Display_Engine,
     Programming_Engine, Character_Engine;

type
  TFrameEditForm = class( TCustomForm )
  private
    FOnChanged : TNotifyEvent;
    ListBox : TListBox;
    AddButton : TFlatButton;
    TasksButton : TFlatButton;
    FSoftwareLoader : TSoftwareLoader;
    Loading : boolean;
    IsFrame : boolean;
    FramePoints : TLabel;
    PersonaPoints : TLabel;
    procedure InternalOnChanged( Sender : TObject );
    procedure Calculate;
    procedure InternalButtonClick( Sender : TObject );
    procedure InternalTasksClick( Sender : TObject );
    procedure FOnLoaderClose(Sender: TObject; var Action: TCloseAction);
    procedure CMDeactivate(var Message: TCMDeactivate); message CM_DEACTIVATE;
    procedure WMNCHitTest( var Message: TWMNCHitTest ); message WM_NCHITTEST;
    procedure WMNCMouseMove( var Msg : TWMNCMouseMove ); message WM_NCMOUSEMOVE;
    procedure RedisplayPoints;
    procedure RedisplayValid;
  protected
    procedure Paint; override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
  public
    OptionEditor,
    CoreEditor : TMoreFormPage;
    FFrame : TFrame;
    FCharacter : PCharacter;
    procedure Edit( AFrame : TFrame; AOnChanged : TNotifyEvent );
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

implementation

uses Edit_Software_Engine;

{ TFrameEditForm }

procedure TFrameEditForm.Calculate;
begin
     if CorrectOptions( TProgram(FFrame), false ) then
       OptionEditor.RefreshData;
     RedisplayValid;
     CalculateFrame( FFrame );
     RedisplayPoints;
end;

procedure TFrameEditForm.CMDeactivate(var Message: TCMDeactivate);
begin
     if not Loading then
     begin
          Close;
          Release;
     end;
end;

constructor TFrameEditForm.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
     inherited;
     OptionEditor := TMoreFormPage.Create( Self );
     with OptionEditor do
     begin
          Parent := Self;
          OptionEditor.FCaption := 'Properties';
     end;

     CoreEditor := TMoreFormPage.Create( Self );
     with CoreEditor do
     begin
          Parent := Self;
          CoreEditor.FCaption := 'Core Properties';
     end;

     ListBox := TListBox.Create( Self );
     with ListBox do
     begin
          Parent := Self;
          Width := PanelWidth;
          Height := 50;
          Left := PanelMarginX;
          Color := clBtnFace;
          Font.Style := Font.Style + [fsBold];
          Items.Text := SValid;
     end;

     AddButton := TFlatButton.Create( Self );
     with AddButton do
     begin
          Parent := Self;
          Width := PanelWidth div 2 - 1;
          Height := 19;
          Left := PanelMarginX;
          FOnChange := InternalButtonClick;
//          FCaption := 'Load utilities...';
          FBorderColor := $00999999;
     end;

     TasksButton := TFlatButton.Create( Self );
     with TasksButton do
     begin
          Parent := Self;
          Width := PanelWidth div 2 - 1;
          Height := 19;
          Left := AddButton.Left + AddButton.Width + 1;
          FOnChange := InternalTasksClick;
          FCaption := 'Tasks';
          FBorderColor := $00999999;
     end;

     Width := PanelWidth + 2*PanelMarginX;
     BorderStyle := bsNone;
     KeyPreview := true;
     Loading := false;

     Canvas.Brush.Color := clBlack;
end;

procedure TFrameEditForm.Edit(AFrame: TFrame; AOnChanged : TNotifyEvent);
begin
     if AFrame <> FFrame then
     begin
          FFrame := AFrame;
          IsFrame := FFrame._Type <> 'IC';
          FOnChanged := AOnChanged;

          if IsFrame then
          begin
               CoreEditor.SetProperties( AFrame.CoreProperties, nil, Calculate );
               CoreEditor.SetBounds( PanelMarginX, PanelMarginY, PanelWidth, 23 + 15*Length(CoreEditor.FProperties) );
               CoreEditor.FOnChanged := AOnChanged;
               AddButton.FCaption := 'Load utilities...';
          end else
          begin
               CoreEditor.Height := PanelMarginY;
               AddButton.FCaption := 'Load IC...';
          end;

          OptionEditor.SetProperties( AFrame.Properties, nil, Calculate );
          OptionEditor.SetBounds( PanelMarginX, CoreEditor.Height, PanelWidth, 33 + 15*Length(OptionEditor.FProperties) );
          OptionEditor.FOnChanged := AOnChanged;

          FramePoints := TLabel.Create( Self );
          with FramePoints do
          begin
               Parent := OptionEditor;
               Top := 12 + 15*Length(OptionEditor.FProperties);
               Left := PanelMarginX-1 + ControlWidth;
               Width := ControlWidth;
               AutoSize := false;
               Alignment := taRightJustify;
               Transparent := true;
               Font.Style := Font.Style + [fsBold];
          end;

          PersonaPoints := TLabel.Create( Self );
          with PersonaPoints do
          begin
               Parent := OptionEditor;
               Top := 12 + 15*Length(OptionEditor.FProperties);
               Left := PanelMarginX+1;
               Transparent := true;
               Font.Style := Font.Style + [fsBold];
          end;

          RedisplayValid;
          RedisplayPoints;

          AddButton.Top := OptionEditor.Height + CoreEditor.Height;
          TasksButton.Top := AddButton.Top;
          ListBox.Top := AddButton.Top + AddButton.Height + PanelMarginY;
          ListBox.Visible := IsFrame;

          Height := ListBox.Top + integer(IsFrame)*(30 + 4*PanelMarginY);

          OptionEditor.show;
     end;
end;

procedure TFrameEditForm.FOnLoaderClose(Sender: TObject; var Action: TCloseAction);
begin
     Loading := false;
     RedisplayPoints;
end;

procedure TFrameEditForm.InternalButtonClick(Sender: TObject);
begin
     Loading := true;
     FSoftwareLoader := TSoftwareLoader.CreateNew( Self );
     if IsFrame then
       FSoftwareLoader.Edit( TEditUtilityPage )
     else
       FSoftwareLoader.Edit( TEdit_IC_Page );
     FSoftwareLoader.FEditSoftwarePage.MaxRating := FFrame.Actual_Rating.Value;
     with FSoftwareLoader.FEditSoftwarePage do
     begin
          InstalledPrograms.Free;
          InstalledPrograms := FFrame.LoadedUtilities;
          Rebuild;
          FOnRefresh := InternalOnChanged;
     end;
     with FSoftwareLoader do
     begin
          OnClose := FOnLoaderClose;
          ShowModal;
//          FChanged^ := FChanged^ or FEditSoftwarePage.Changed;
          Release;
     end;
end;

procedure TFrameEditForm.InternalOnChanged(Sender: TObject);
begin
     CalculateFrame( FFrame );
     if Assigned( FOnChanged ) then
       FOnChanged( Sender );
end;

procedure TFrameEditForm.InternalTasksClick(Sender: TObject);
begin
     with TDeckConstructionForm.CreateNew( Self ) do
     begin
          with FPage do
          begin
               CreateProgramPlanTask( Plan, FFrame );
               CreateProgrammingTask( Software, FFrame, Self.FCharacter );
               CreateLoadSoftwareTask( LoadSoftware, FFrame );
               FCharacter := Self.FCharacter;
          end;
          Init;
          ShowModal;
          Free;
     end;
end;

procedure TFrameEditForm.KeyDown(var Key: Word; Shift: TShiftState);
begin
     if (Key = VK_ESCAPE) or (Key = VK_RETURN) then
     begin
          Close;
          Release;
     end;
end;

procedure TFrameEditForm.Paint;
begin
     inherited;
     Canvas.FrameRect( Rect(0, 0, Width, Height) );
end;

procedure TFrameEditForm.RedisplayPoints;
begin
     if IsFrame then
     begin
          FramePoints.Caption := 'Frame Points: ' + IntToStr( FreeFramePoints(FFrame) );
          PersonaPoints.Caption := 'Persona Points: ' + IntToStr( FreePersonaPoints(FFrame) );
     end else
     begin
          PersonaPoints.Caption := 'Constrcut Points: ' + IntToStr( FreeConstructPoints(FFrame) );
     end;
end;

procedure TFrameEditForm.RedisplayValid;
var s : string;
begin
     if IsFrame then
     begin
          s := ValidateFrame( FFrame );
          if s = SValid then
            ListBox.Font.Color := clBlack
          else
            ListBox.Font.Color := clRed;
          ListBox.Items.Text := s;
     end;
end;

procedure TFrameEditForm.WMNCHitTest(var Message: TWMNCHitTest);
begin
     inherited;
     Message.Result := HTCAPTION;
end;

procedure TFrameEditForm.WMNCMouseMove(var Msg: TWMNCMouseMove);
begin
     inherited;
     SetCursor( Screen.Cursors[crSizeAll] );
end;

end.
