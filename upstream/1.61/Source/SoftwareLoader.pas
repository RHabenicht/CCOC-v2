unit SoftwareLoader;

interface

uses Windows, Forms, Edit_Software_Engine, Controls, Classes, G_Engine;

type
  TSoftwareLoader = class( TCustomForm )
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DoClose(var Action: TCloseAction); override;
  public
    FEditSoftwarePage : TEditSoftwarePage;
    property OnClose;
    procedure Edit( PageClass : TCustomEditPageClass );
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

implementation

{ TSoftwareLoader }

constructor TSoftwareLoader.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
     inherited;

     SetBounds( Monitor.Width div 2 - 228, Monitor.Height div 2 - 200, 457, 400 );
     BorderStyle := bsSizeToolWin;
     KeyPreview := true;
     VertScrollBar.Tracking := true;
end;

procedure TSoftwareLoader.DoClose(var Action: TCloseAction);
begin
     FEditSoftwarePage.DisconnectControls;
     inherited;
end;

procedure TSoftwareLoader.Edit(PageClass: TCustomEditPageClass);
begin
     FEditSoftwarePage := TEditSoftwarePage( PageClass.CreateParent( Self ) );
     with FEditSoftwarePage do
     begin
          Align := alTop;
          OwnsPrograms := false;
     end;
     Caption := FEditSoftwarePage.GetPageName + ' Loader';
end;

procedure TSoftwareLoader.KeyDown(var Key: Word; Shift: TShiftState);
begin
     if (Key = VK_ESCAPE) or (Key = VK_RETURN) then
     begin
          FEditSoftwarePage.DisconnectControls;
          ModalResult := mrOk;
     end;
end;

end.
