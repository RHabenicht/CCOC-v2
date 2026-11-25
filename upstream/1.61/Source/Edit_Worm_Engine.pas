unit Edit_Worm_Engine;

interface

uses Windows, Messages, G_Engine, Software_Engine, XML_Support, MoreForm,
     ccoc_consts, ccoc_types, ccoc_routines, Contnrs, Menus, Controls,
     Forms, SysUtils, Classes, Software_DB, Edit_Software_Engine;

type
  TEditWormPage = class( TEditSoftwarePage )
  protected
    procedure CreatePopupMenu; override;
    procedure Private_MenuItemClick( MenuItem : TMenuItem; Prog : TProgram ); override;
  public
    class function GetPageName : string; override;
    constructor CreateParent(AParent: TWinControl); override;
  end;

implementation

constructor TEditWormPage.CreateParent(AParent: TWinControl);
begin
     inherited;

     AddButton.FCaption := 'Add a Worm';
     ProgramType := 'worm';
     Private_LoadFromXML := @Worm_LoadFromXML;
end;

procedure TEditWormPage.CreatePopupMenu;

  function NewItem( Root : TMenuItem ) : TMenuItem;
  begin
       Result := TMenuItem.Create( AddPopupMenu );
       Root.Add( Result );
  end;

var i : integer;
begin
     with AddPopupMenu do
     begin
          for i := 0 to High(Worms) do
            with NewItem(Items) do
            begin
                 Caption := Worms[i].Name;
                 Tag := i;
                 OnClick := InternalMenuItemClick;
            end;
     end;
end;

class function TEditWormPage.GetPageName: string;
begin
     Result := 'Worms';
end;

procedure TEditWormPage.Private_MenuItemClick(MenuItem: TMenuItem;
  Prog: TProgram);
begin
     with MenuItem do
       InitProgram( @Worms, Tag, [], Prog, 'worm' );
end;

end.
