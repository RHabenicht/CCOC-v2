unit UtilityLoader;

interface

uses Windows, Forms, Edit_Utility_Engine, Controls, Classes;

type
  TUtilityLoader = class( TCustomForm )
  protected
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure DoClose(var Action: TCloseAction); override;
  public
    FEditUtilityPage : TEditUtilityPage;
    property OnClose;
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

implementation

{ TUtilityLoader }

constructor TUtilityLoader.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
     inherited;

     SetBounds( Monitor.Width div 2 - 228, Monitor.Height div 2 - 200, 457, 400 );
     BorderStyle := bsSizeToolWin;
     Caption := 'Utility Loader';

     FEditUtilityPage := TEditUtilityPage.CreateParent( Self );
     with FEditUtilityPage do
     begin
          Align := alTop;
          OwnsPrograms := false;
     end;

     KeyPreview := true;
end;

procedure TUtilityLoader.DoClose(var Action: TCloseAction);
begin
     FEditUtilityPage.DisconnectControls;
     inherited;
end;

procedure TUtilityLoader.KeyDown(var Key: Word; Shift: TShiftState);
begin
     if (Key = VK_ESCAPE) or (Key = VK_RETURN) then
     begin
          FEditUtilityPage.DisconnectControls;
          ModalResult := mrOk;
     end;
end;

end.
