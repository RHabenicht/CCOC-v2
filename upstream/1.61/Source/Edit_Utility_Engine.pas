unit Edit_Utility_Engine;

interface

uses Windows, Messages, G_Engine, Software_Engine, XML_Support, MoreForm,
     ccoc_consts, ccoc_types, ccoc_routines, Contnrs, Menus, Controls,
     Forms, SysUtils, Classes, Software_DB, Edit_Software_Engine;

type
  TEditUtilityPage = class( TEditSoftwarePage )
  protected
    procedure CreatePopupMenu; override;
    procedure Private_MenuItemClick( MenuItem : TMenuItem; Prog : TProgram ); override;
  public
    class function GetPageName : string; override;
    constructor CreateParent(AParent: TWinControl); override;
  end;

implementation

{ TEditUtilityPage }

constructor TEditUtilityPage.CreateParent(AParent: TWinControl);
begin
     inherited;

     AddButton.FCaption := 'Add a utility';
     ProgramType := 'utility';
     Private_LoadFromXML := @Utility_LoadFromXML;
end;

class function TEditUtilityPage.GetPageName: string;
begin
     Result := 'Utilities';
end;

procedure TEditUtilityPage.CreatePopupMenu;

  function NewItem( Root : TMenuItem ) : TMenuItem;
  begin
       Result := TMenuItem.Create( AddPopupMenu );
       Root.Add( Result );
  end;

var i, j : integer;
    Item : TMenuItem;
begin
     with AddPopupMenu do
     begin
          for i := 0 to High( UtilityCatNames ) do
          begin
               Item := NewItem( Items );
               with Item do
               begin
                    Caption := UtilityCatNames[i];
                    for j := 0 to UtilityCatHighs[i] do
                      with NewItem(Item) do
                      begin
                           Caption := UtilityCats[i]^[j].Name;
                           Tag := j;
                           OnClick := InternalMenuItemClick;
                      end;
               end;
          end;
     end;
end;

procedure TEditUtilityPage.Private_MenuItemClick(MenuItem: TMenuItem;
  Prog: TProgram);
begin
     with MenuItem do
       InitProgram( UtilityCats[Parent.MenuIndex], Tag, UtilityBaseOptions, Prog, 'utility' );
end;

end.
