unit Edit_IC_Engine;

interface

uses Windows, Messages, G_Engine, Software_Engine, XML_Support, MoreForm,
     ccoc_consts, ccoc_types, ccoc_routines, Contnrs, Menus, Controls,
     Forms, SysUtils, Classes, Software_DB, Edit_Software_Engine;

type
  TEdit_IC_Page = class( TEditSoftwarePage )
  protected
    procedure CreatePopupMenu; override;
    procedure Private_MenuItemClick( MenuItem : TMenuItem; Prog : TProgram ); override;
  public
    class function GetPageName : string; override;
    constructor CreateParent(AParent: TWinControl); override;
  end;

implementation

constructor TEdit_IC_Page.CreateParent(AParent: TWinControl);
begin
     inherited;

     AddButton.FCaption := 'Add an IC';
     ProgramType := 'IC';
     Private_LoadFromXML := @IC_LoadFromXML;
end;

procedure TEdit_IC_Page.CreatePopupMenu;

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
          for i := 0 to High( ICCatNames ) do
          begin
               Item := NewItem( Items );
               with Item do
               begin
                    Caption := ICCatNames[i];
                    for j := 0 to ICCatHighs[i] do
                      with NewItem(Item) do
                      begin
                           Caption := ICCats[i]^[j].Name;
                           Tag := j;
                           OnClick := InternalMenuItemClick;
                      end;
               end;
          end;
     end;
end;

class function TEdit_IC_Page.GetPageName: string;
begin
     Result := 'Intrusion Countermeasures';
end;

procedure TEdit_IC_Page.Private_MenuItemClick(MenuItem: TMenuItem;
  Prog: TProgram);
begin
     with MenuItem do
       InitProgram( ICCats[Parent.MenuIndex], Tag, ICBaseOptions, Prog, 'IC' );
end;

end.
