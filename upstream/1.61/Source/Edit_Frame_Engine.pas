unit Edit_Frame_Engine;

interface

uses Windows, Messages, G_Engine, XML_Support, MoreForm,
     ccoc_consts, ccoc_types, ccoc_routines, Contnrs, Menus, Controls,
     Forms, SysUtils, Classes, Software_DB, Edit_Software_Engine, FrameEditForm,
     Software_Engine;

type
  TEditFramePage = class( TEditSoftwarePage )
  protected
    procedure CreatePopupMenu; override;
    procedure Private_MenuItemClick( MenuItem : TMenuItem; Prog : TProgram ); override;
    procedure InternalMore( Sender : TObject ); override;
  public
    procedure SaveToXML( Temp : boolean = false ); override;
    procedure LoadFromXML( AElement : TdomElement = nil ); override;
    class function GetPageName : string; override;
    constructor CreateParent(AParent: TWinControl); override;
  end;

implementation

uses UI;

{ TEditFramePage }

procedure TEditFramePage.SaveToXML( Temp : boolean = false );
var i : integer;
    b : boolean;
begin
     if DomElement = nil then
     begin
          DomElement := Project.DomDocument.createElement( Self.GetTagName );
          EditedElement := DomElement;
          EditedDoc := Project.DomDocument;
          Attr( EditedElement, 'name', GetPageName );
          Attr( EditedElement, 'NameExtension', GetNameExtension );
          Attr( EditedElement, 'cost', GetCost );
     end;

     if not Temp then
     begin
          if not Changed then
            Exit
          else
            Changed := false;
     end;

     EditedElement := DomElement;
     EditedDoc := Project.DomDocument;
     Attr( EditedElement, 'name', GetPageName );
     Attr( EditedElement, 'NameExtension', GetNameExtension );
     Attr( EditedElement, 'cost', GetCost );

     for i := 0 to InstalledPrograms.Count-1 do
     begin
          b := Assigned( TProgram(InstalledPrograms[i]).DomElement ) and
               Assigned( TProgram(InstalledPrograms[i]).DomElement.ParentNode );
          Frame_SaveToXML( Project.DomDocument, TFrame(InstalledPrograms[i]) );
          if not b then
            DomElement.appendChild( TProgram(InstalledPrograms[i]).DomElement );
     end;
end;

procedure TEditFramePage.LoadFromXML(AElement: TdomElement );
var Node : TdomNode;
    Item : TProgram;
    s, s1 : widestring;
begin
     LoadAttr( AElement, 'NameExtension', s );
     Self.SetNameExtension( s );
     Changed := false;

     if AElement <> nil then
       DomElement := AElement;

     Node := DomElement.firstChild;
     while Assigned(Node) do
     begin
          if IsElement(Node) then
          begin
               LoadAttr( Node as TdomElement, 'type', s );
               LoadAttr( Node as TdomElement, 'itemid', s1 );
               if ((Node as TdomElement).tagName = 'program') and
                  ((s = 'frame') or ((s = 'IC') and (s1='IC Construct'))) then
               begin
                    Item := TFrame.Create;
                    InstalledPrograms.Add( Item );
                    Private_LoadFromXML( Item, (Node as TdomElement) );
                    SetupControls( Item, InstalledPrograms.Count-1 );
                    inc( Self.Cost, Item.Cost.Value );
               end;
          end;
          Node := Node.nextSibling;
     end;

     Refresh;
end;

constructor TEditFramePage.CreateParent(AParent: TWinControl);
begin
     inherited;

     ColCaptions[1] := 'Core';

     AddButton.FCaption := 'Add a frame';
     ProgramType := 'frame';
     Private_LoadFromXML := @Frame_LoadFromXML;
     ProgramClass := TFrame;  
end;

procedure TEditFramePage.CreatePopupMenu;

  function NewItem( Root : TMenuItem ) : TMenuItem;
  begin
       Result := TMenuItem.Create( AddPopupMenu );
       Root.Add( Result );
  end;

var i : integer;
    Item : TMenuItem;
begin
     with AddPopupMenu do
     begin
          for i := 0 to High( Frames ) do
          begin
               Item := NewItem( Items );
               with Item do
               begin
                    Caption := Frames[i].Name;
                    Tag := i;
                    OnClick := InternalMenuItemClick;
               end;
          end;
     end;
end;

class function TEditFramePage.GetPageName: string;
begin
     Result := 'Frames/Agents/Constructs';
end;

procedure TEditFramePage.InternalMore(Sender: TObject);
const
  AWidth = PanelWidth + 2*PanelMarginX;
var p : TPoint;
    AHeight : integer;
    Item : TFrame;
    FrameEditor : TFrameEditForm;
    r : TRect;
    i : integer;
begin
     Item := TFrame(TComponent(Sender).Tag);
     FrameEditor := TFrameEditForm.CreateNew( Self );
     Item.Editor := FrameEditor.OptionEditor;
     FrameEditor.FCharacter := FCharacter;
     with FrameEditor do
     begin
          for i := 0 to High( Item.Properties ) do
            if Item.Properties[i].DataType = varInteger then
              Item.Properties[i].MaxValue := Item.Actual_Rating.Value;

          Edit( Item, InternalChange );

          AHeight := Height;

          with TControl(Sender) do
          begin
               r.TopLeft := ClientToScreen( Point(0,0) );
               r.BottomRight := ClientToScreen( Point(Width,Height) );
               p := ClientToScreen( Point(0, Height) );
          end;

          TrackPopupForm( p, AWidth, AHeight, Monitor.WorkareaRect, r );
          SetBounds( p.x, p.y, AWidth, AHeight );
          Show;
     end;
end;                       

procedure TEditFramePage.Private_MenuItemClick(MenuItem: TMenuItem;
  Prog: TProgram);
begin
     with MenuItem do
       if MenuItem.Tag < 3 then
         InitFrame( Tag, Prog as TFrame )
       else
         InitProgram( @Frames, Tag, ICBaseOptions, Prog, 'IC' );
end;

end.
