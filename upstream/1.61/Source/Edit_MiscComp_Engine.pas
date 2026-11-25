unit Edit_MiscComp_Engine;

interface

uses Windows, Messages, G_Engine, MiscComp_Engine, contnrs, Controls,
     XML_Support, Forms, SysUtils, stdctrls, Menus, ccoc_consts, Classes, MiscCompDB,
     MoreForm, ccoc_routines, ccoc_types;

type
  TEditMiscCompPage = class( TCustomEditPage )
  private
    InstalledMiscComp : TObjectList;
    Name : string;
    AddButton : TFlatButton;
    AddPopupMenu : TPopupMenu;

    // Sets visual properties of controls associated with Item
    procedure SetupControls( Item : TItem );
    procedure InternalButtonClick( Sender : TObject );
    procedure InternalMenuItemClick( Sender : TObject );
    procedure InternalRemoveItem( Sender : TObject );
    procedure InternalMore( Sender : TObject );
    procedure InternalChange( Sender : TObject ); // Called when a field of an installed comp. is changed
    procedure CreatePopupMenu;
    procedure RepositionAddButton;
    procedure IMRemoveItem( var Message : TMessage ); message IM_REMOVEITEM;
    procedure Setup(Edit: TControl; Index, ATop, ALastRight: integer;
      AParent: TWinControl);
  public
    Cost : integer;

    procedure New; override;
    procedure Calculate; override;
    procedure SaveToXML( Temp : boolean = false ); override;
    procedure LoadFromXML( AElement : TdomElement = nil ); override;
    function GetTagName : widestring; override;

    class function GetPageName : string; override;
    function GetNameExtension : string; override;
    procedure SetNameExtension( AValue : string ); override;
    function GetCost : integer; override;

    procedure Paint; override;
    constructor CreateParent(AParent: TWinControl); override;
    destructor Destroy; override;
    procedure Refresh; override;
  end;

implementation

uses UI;

{ TEditMiscCompPage }

const
  Widths : array[0..4] of integer = (186, 45, 61, 30, 60);

procedure TEditMiscCompPage.Setup( Edit : TControl; Index : integer; ATop, ALastRight : integer; AParent : TWinControl );
begin
     Edit.SetBounds( ALastRight-1, ATop, Widths[Index], 16 );
     Edit.Parent := AParent;
     if Edit is TFlatEdit then
       TFlatEdit( Edit ).FOnChange := InternalChange;
end;

procedure TEditMiscCompPage.SetupControls(Item: TItem);
var ATop : integer;
    ACount : integer;
begin
     ACount := InstalledMiscComp.Count-1;
     ATop := 26 + 15 * ACount + 15;
     with TItem(InstalledMiscComp[ACount]) do
     begin
          Setup( Name, 0, ATop, LeftMargin+1, Self );
          if Length(Item.Properties) > 0 then
          begin
               More.SetBounds( Name.Left+Name.Width-1, ATop, 16, 16 );
               More.FCaption := '...';
               More.Tag := integer( Item );
               More.FOnChange := InternalMore;
               More.Visible := true;
               More.Parent := Self;
          end;
          Remove.SetBounds( Name.Left+Name.Width+14, ATop, 16, 16 );
          Remove.Tag := integer( Item );
          Remove.FOnChange := InternalRemoveItem;
          Remove.Parent := Self;
          Setup( Cost, 1, ATop, Name.Left+Name.Width+30, Self );
          Setup( Availability, 2, ATop, Cost.Left+Cost.Width, Self );
          Setup( Index, 3, ATop, Availability.Left+Availability.Width, Self );
          Setup( Legality, 4, ATop, Index.Left+Index.Width, Self );
          if Length(Item.Properties) = 0 then
            Name.Width := 184+18;

          if Item.ClassType <> TItem then
            Name.ReadOnly := true;
     end;
end;

procedure TEditMiscCompPage.Calculate;
var i : integer;
begin
     Cost := 0;
     for i := 0 to InstalledMiscComp.Count-1 do
     begin
//          TItem(InstalledMiscComp[i]).Calculate;
          inc( Cost, TItem(InstalledMiscComp[i]).Cost.Value );
     end;
end;

constructor TEditMiscCompPage.CreateParent(AParent: TWinControl);
 begin
     inherited;
     Height := 52;
     Width := 426;
     InstalledMiscComp := TObjectList.Create;
     AddButton := TFlatButton.Create( Self );
     with AddButton do
     begin
          SetBounds( LeftMargin, 26, 408, 19 );
          Parent := Self;
          FCaption := 'Add a miscellenaous component';
          FOnChange := InternalButtonClick;
     end;
     AddPopupMenu := TPopupMenu.Create( Self );
     CreatePopupMenu;

     RepositionAddButton;
end;

destructor TEditMiscCompPage.Destroy;
begin
     InstalledMiscComp.Free;
//     AddButton.Free;  // the inherited Destroy should take care of this
     inherited;
end;

class function TEditMiscCompPage.GetPageName: string;
begin
     Result := 'Miscellaneous Components';
end;

procedure TEditMiscCompPage.LoadFromXML(AElement: TdomElement);
var Node : TdomNode;
    i : integer;
    ws : widestring;
    Item : TItem;
    ItemClass : TItemClass;
begin
     inherited;
     if AElement <> nil then
       DomElement := AElement;

     if DomElement.tagName <> 'SRItems' then
       raise EParsingException.CreateResFmt( @SNotParsable, ['SRItems'] );

//     New;

     Node := DomElement.firstChild;
     while Assigned(Node) do
     begin
          if IsElement(Node) then
          begin
               ItemClass := TItem;
               if ((Node as TdomElement).tagName = 'SRItem') then
               begin
                    ws := LoadAttr( (Node as TdomElement), 'itemid' );
                    for i := 0 to High(MiscCompClasses) do
                      if MiscCompClasses[i].GetName = ws then
                      begin
                           ItemClass := MiscCompClasses[i];
                           Break;
                      end;

                    Item := ItemClass.Create;
                    InstalledMiscComp.Add( Item );
                    Item.LoadFromXML( (Node as TdomElement) );
                    SetupControls( Item );
                    inc( Self.Cost, Item.Cost.Value );
               end;
          end;
          Node := Node.nextSibling;
     end;

     Refresh;
end;

procedure TEditMiscCompPage.New;
begin
     Cost := 0;
     InstalledMiscComp.Clear;
     Name := 'Untitled';     
     RepositionAddButton;
end;

procedure TEditMiscCompPage.Paint;
var FHeight : integer;
begin
     inherited;
     FHeight := PaintCatHeader( Canvas, 'List', 0, 0, 426, InstalledMiscComp.Count+1+1 );
     if FHeight <> Height then
       Height := FHeight;
     PaintHeader( Canvas, LeftMargin, 26,
       ['Name', 'Cost(' + NuYen + ')', 'Avail.', 'Indx', 'Legality'],
       [186+16+14, 45, 61, 30, 60] );
end;

procedure TEditMiscCompPage.Refresh;
begin
     inherited;
     RepositionAddButton;
end;

procedure TEditMiscCompPage.SaveToXML( Temp : boolean = false );
var i : integer;
    b : boolean;
begin
     b := DomElement = nil;
     inherited;
     if b then
     begin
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

     for i := 0 to InstalledMiscComp.Count-1 do
     begin
          b := Assigned( TItem(InstalledMiscComp[i]).DomElement ) and
               Assigned( TItem(InstalledMiscComp[i]).DomElement.ParentNode );
          TItem(InstalledMiscComp[i]).SaveToXML( Project.DomDocument );
          if not b then
            DomElement.appendChild( TItem(InstalledMiscComp[i]).DomElement );
     end;
end;

procedure TEditMiscCompPage.InternalButtonClick(Sender: TObject);
var p : TPoint;
begin
     with AddButton do
       p := ClientToScreen( Point(0,Height) );
     AddPopupMenu.Popup( p.x, p.y );
end;

procedure AddDBItem( Strings : TStringList; Index : integer );
begin
     Strings.AddObject( MiscComponents[Index].Name, TObject(Index) );
end;

procedure TEditMiscCompPage.CreatePopupMenu;

  function NewItem : TMenuItem;
  begin
       Result := TMenuItem.Create( AddPopupMenu );
       AddPopupMenu.Items.Add( Result );
  end;

var i : integer;
    Strings : TStringList;
begin
     Strings := TStringList.Create;
     Strings.Clear;

     for i := 0 to High( MiscCompClasses ) do
       Strings.AddObject( MiscCompClasses[i].GetName, TObject(-i) );
     AddDBItem( Strings, 1 );
     AddDBItem( Strings, 5 );
     AddDBItem( Strings, 6 );
     AddDBItem( Strings, 7 );
     AddDBItem( Strings, 8 );
     AddDBItem( Strings, 10 );
     AddDBItem( Strings, 11 );
     AddDBItem( Strings, 12 );
     AddDBItem( Strings, 13 );
     AddDBItem( Strings, 16 );
     AddDBItem( Strings, 17 );
     AddDBItem( Strings, 18 );
     AddDBItem( Strings, 21 );
     AddDBItem( Strings, 23 );
     AddDBItem( Strings, 30 );
     AddDBItem( Strings, 31 );
     AddDBItem( Strings, 32 );
     Strings.Sort;

     for i := 0 to -2+Strings.Count div 2 do
     begin
          with NewItem do
          begin
               Caption := Strings[i];
               Tag := integer( Strings.Objects[i] );
               OnClick := InternalMenuItemClick;
          end;
     end;

     NewItem.Caption := cLineCaption;
     NewItem.Enabled := false;

     with NewItem do
     begin
          i := 1+Strings.Count div 2;
          Caption := Strings[i];
          Tag := integer( Strings.Objects[i] );
          OnClick := InternalMenuItemClick;
          Break := mbBarBreak;
     end;

     for i := 2+(Strings.Count div 2) to Strings.Count-1 do
     begin
          with NewItem do
          begin
               Caption := Strings[i];
               Tag := integer( Strings.Objects[i] );
               OnClick := InternalMenuItemClick;
          end;
     end;
     NewItem.Caption := cLineCaption;
     with NewItem do
     begin
          Caption := 'Custom';
          Default := true;
          Tag := 33;
          OnClick := InternalMenuItemClick;
     end;

     Strings.Free;
end;

procedure TEditMiscCompPage.InternalMenuItemClick(Sender: TObject);
var Item : TItem;
    ItemClass : TItemClass;
begin
     with TMenuItem(Sender) do
     begin
          if Tag > 0 then
            ItemClass := TItem
          else
            ItemClass := MiscCompClasses[-Tag];

          Item := ItemClass.Create;
          if Tag >= 0 then
            Item.LoadFrom( Tag );
          Item.Calculate;
          InstalledMiscComp.Add( Item );
          SetupControls( Item );
          inc( Cost, Item.Cost.Value ); 
     end;
     RepositionAddButton;

     InternalChange( nil );
end;

procedure TEditMiscCompPage.RepositionAddButton;
begin
     AddButton.Top := 26 + 15 * (InstalledMiscComp.Count) + 15;
     AddButton.TabOrder := High(TTabOrder);
end;

procedure TEditMiscCompPage.InternalRemoveItem(Sender: TObject);
begin
     PostMessage( Handle, IM_REMOVEITEM, TComponent(Sender).Tag, 0 );
end;

procedure TEditMiscCompPage.IMRemoveItem(var Message: TMessage);
var i : integer;
    ATop : integer;
    Start : integer;
begin
     Start := InstalledMiscComp.IndexOf( TObject(Message.wParam) );
     with TItem( InstalledMiscComp[Start] ) do
     begin
          if Assigned( DomElement ) then
            DomElement.parentNode.removeChild( DomElement );
     end;
     InstalledMiscComp.Delete( Start );
     for i := Start to InstalledMiscComp.Count-1 do
     begin
          with TItem(InstalledMiscComp[i]) do
          begin
               ATop := 26 + 15 * i + 15;
               Name.Top := ATop;
               Cost.Top := ATop;
               Availability.Top := ATop;
               Index.Top := ATop;
               Legality.Top := ATop;
               Remove.Top := ATop;
               if More.Visible then
                 More.Top := ATop;
          end;
     end;
     RepositionAddButton;

     InternalChange( nil );
end;

procedure TEditMiscCompPage.InternalMore(Sender: TObject);
const
  AWidth = PanelWidth + 2*PanelMarginX;
var p : TPoint;
    AHeight : integer;
    Item : TItem;
    r : TRect;
begin
     with TMoreForm.CreateNew( Self ) do
     begin
          Item := TItem(TComponent(Sender).Tag);
          SetProperties( Item.Properties, nil, Item.Calculate, nil );
          AHeight := Height;
          Page.FOnChanged := InternalChange;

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

function TEditMiscCompPage.GetNameExtension: string;
begin
     Result := Name;
end;

procedure TEditMiscCompPage.SetNameExtension(AValue: string);
begin
     inherited;
     Name := AValue;
end;

procedure TEditMiscCompPage.InternalChange(Sender: TObject);
begin
     Changed := true;
     DoRefresh;
end;

function TEditMiscCompPage.GetTagName: widestring;
begin
     Result := 'SRItems';
end;

function TEditMiscCompPage.GetCost: integer;
begin
     if Changed then
     begin
          Calculate;
     end;
     Result := Cost;
end;

end.
