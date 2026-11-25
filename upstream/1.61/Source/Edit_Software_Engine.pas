unit Edit_Software_Engine;

interface

uses Windows, Messages, G_Engine, Software_Engine, XML_Support, MoreForm,
     ccoc_consts, ccoc_types, ccoc_routines, Contnrs, Menus, Controls,
     Forms, SysUtils, Classes, Software_DB, Programming_Engine, Task_Display_Engine,
     Character_Engine;

type
  TEditSoftwarePage = class( TCustomEditPage )
  private
    // Sets visual properties of controls associated with Item
    procedure InternalButtonClick( Sender : TObject );
    procedure InternalRemoveItem( Sender : TObject );
    procedure IMRemoveItem( var Message : TMessage ); message IM_REMOVEITEM;
    procedure Setup(Edit: TControl; Index, ATop, ALastRight: integer;
      AParent: TWinControl);
  protected
    ColWidths : array[0..5] of integer; // (110, 30, 61, 61, 60, 60);  // sigma = 382
    ColCaptions : array[0..5] of string;
    ProgramClass : TProgramClass;
    Name : string;
    AddButton : TFlatButton;
    AddPopupMenu : TPopupMenu;
    Private_LoadFromXML : TLoadFromXML_Procedure;
    ProgramType : string; // used by LoadFromXML
    procedure InternalChange( Sender : TObject );
    procedure RepositionAddButton;
    procedure SetupControls( Item : TProgram; Index : integer );
    procedure InternalMore( Sender : TObject ); virtual;
    procedure CreatePopupMenu; virtual; abstract;
    procedure InternalMenuItemClick( Sender : TObject ); virtual;
    procedure Private_MenuItemClick( MenuItem : TMenuItem; Prog : TProgram ); virtual;
  public
    InstalledPrograms : TObjectList;
    OwnsPrograms : boolean;
    MaxRating : integer;
    Cost : integer;

    procedure New; override;
    procedure Calculate; override;
    procedure SaveToXML( Temp : boolean = false ); override;
    procedure LoadFromXML( AElement : TdomElement = nil ); override;
    function GetTagName : widestring; override;

    function GetNameExtension : string; override;
    procedure SetNameExtension( AValue : string ); override;
    function GetCost : integer; override;
    function GetSize : integer; 

    procedure Paint; override;
    constructor CreateParent(AParent: TWinControl); override;
    destructor Destroy; override;
    procedure Refresh; override;
    procedure Rebuild;  // if InstalledPrograms was changed outside the editor
    procedure DisconnectControls;
  end;

  TSoftwareMoreForm = class( TMenuWindow )
  private
    FPage : TMoreFormPage;
    FTasksButton : TFlatButton;
    procedure InternalTasksClick( Sender : TObject );
  public
    FProgram : TProgram;
    FCharacter : PCharacter;
    procedure SetProperties( AProperties : TProperties; ACalc : TProcedure; ACalcObj : TProcedureOfObject; AOnClose : TCloseEvent );
    constructor CreateNew(AOwner: TComponent; Dummy: Integer = 0); override;
  end;

implementation

uses UI;

{ TEditSoftwarePage }

procedure TEditSoftwarePage.Setup( Edit : TControl; Index : integer; ATop, ALastRight : integer; AParent : TWinControl );
begin
     Edit.Parent := AParent;
     Edit.SetBounds( ALastRight-1, ATop, ColWidths[Index], 16 );

     if Edit is TFlatEdit then
     begin
          TFlatEdit(Edit).OnChange := InternalChange;
     end;
end;

procedure TEditSoftwarePage.SetupControls(Item: TProgram; Index : integer);
var ATop : integer;
    ACount : integer;
begin
     ACount := Index; // InstalledPrograms.IndexOf( Item ); //InstalledPrograms.Count-1;
     ATop := 26 + 15 * ACount + 15;
     with TProgram(InstalledPrograms[ACount]) do
     begin
          Setup( Name, 0, ATop, LeftMargin+1, Self );

          More.SetBounds( Name.Left+Name.Width-1, ATop, 16, 16 );
          More.FCaption := '...';
          More.Tag := integer( Item );
          More.FOnChange := InternalMore;
          More.Visible := true;
          More.Parent := Self;

          Remove.SetBounds( Name.Left+Name.Width+14, ATop, 16, 16 );
          Remove.Tag := integer( Item );
          Remove.FOnChange := InternalRemoveItem;
          Remove.Parent := Self;

          Setup( Actual_Rating, 1, ATop, Name.Left+Name.Width+30, Self );
          Setup( Actual_Size, 2, ATop, Actual_Rating.Left+Actual_Rating.Width, Self );
          Setup( Cost, 2, ATop, Actual_Size.Left+Actual_Size.Width, Self );
          Setup( Availability, 3, ATop, Cost.Left+Cost.Width, Self );
          Setup( Legality, 4, ATop, Availability.Left+Availability.Width, Self );

          Actual_Rating.FMaxValue := MaxRating;
     end;
end;

procedure TEditSoftwarePage.Calculate;
var i : integer;
begin
     Cost := 0;
     for i := 0 to InstalledPrograms.Count-1 do
     begin
//          TProgram(InstalledPrograms[i]).Calculate;
          inc( Cost, TProgram(InstalledPrograms[i]).Cost.Value );
     end;
end;

constructor TEditSoftwarePage.CreateParent(AParent: TWinControl);
begin
     inherited;
     Height := 52;
     Width := 426;
     ProgramClass := TProgram;

     ColWidths[0] := 110;
     ColWidths[1] := 30;
     ColWidths[2] := 61;
     ColWidths[3] := 61;
     ColWidths[4] := 60;
     ColWidths[5] := 60;

     ColCaptions[0] := 'Class';
     ColCaptions[1] := 'Rat.';
     ColCaptions[2] := 'Size (Mp)';
     ColCaptions[3] := 'Cost (' + NuYen + ')';
     ColCaptions[4] := 'Avail.';
     ColCaptions[5] := 'Legality';

     MaxRating := MaxInt;
     InstalledPrograms := TObjectList.Create;
     OwnsPrograms := true;
     AddButton := TFlatButton.Create( Self );
     with AddButton do
     begin
          SetBounds( LeftMargin, 26, 408, 19 );
          Parent := Self;
          FOnChange := InternalButtonClick;
     end;
     AddPopupMenu := TPopupMenu.Create( Self );
     CreatePopupMenu;

     RepositionAddButton;
end;

destructor TEditSoftwarePage.Destroy;
begin
     if OwnsPrograms then
       InstalledPrograms.Free
     else
       DisconnectControls;

//     AddButton.Free;  // the inherited Destroy should take care of this
     inherited;
end;

procedure TEditSoftwarePage.LoadFromXML(AElement: TdomElement );
var Node : TdomNode;
    Item : TProgram;
    s : widestring;
begin
     inherited;
     if AElement <> nil then
       DomElement := AElement;

     Changed := false;

     LoadAttr( DomElement, 'cost', Cost );

     Node := DomElement.firstChild;
     while Assigned(Node) do
     begin
          if IsElement(Node) then
          begin
               LoadAttr( Node as TdomElement, 'type', s );
               if ((Node as TdomElement).tagName = 'program') and
                  (s = ProgramType ) then
               begin
                    Item := TProgram.Create;
                    InstalledPrograms.Add( Item );
                    Private_LoadFromXML( Item, (Node as TdomElement) );
                    SetupControls( Item, InstalledPrograms.Count-1 );
               end;
          end;
          Node := Node.nextSibling;
     end;

     Refresh;
end;

procedure TEditSoftwarePage.New;
begin
     Cost := 0;
     InstalledPrograms.Clear;
     Name := 'Untitled';
     RepositionAddButton;
end;

procedure TEditSoftwarePage.Paint;
var FHeight : integer;
begin
     inherited;
     FHeight := PaintCatHeader( Canvas, 'List', 0, 0, 426, InstalledPrograms.Count+2 );
     if FHeight <> Height then
       Height := FHeight;
     PaintHeader( Canvas, LeftMargin, 26,
       ColCaptions,
       [140, 30, 61, 61, 61, 60] );
end;

procedure TEditSoftwarePage.Refresh;
begin
     inherited;
     RepositionAddButton;
end;

procedure TEditSoftwarePage.SaveToXML( Temp : boolean = false );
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

     for i := 0 to InstalledPrograms.Count-1 do
     begin
          b := Assigned( TProgram(InstalledPrograms[i]).DomElement ) and
               Assigned( TProgram(InstalledPrograms[i]).DomElement.ParentNode );
          Program_SaveToXML( EditedDoc, TProgram(InstalledPrograms[i]) );
          if (not b) then
            DomElement.appendChild( TProgram(InstalledPrograms[i]).DomElement );
     end;
end;

procedure TEditSoftwarePage.InternalButtonClick(Sender: TObject);
var p : TPoint;
begin
     with AddButton do
       p := ClientToScreen( Point(0,Height) );
     AddPopupMenu.Popup( p.x, p.y );
end;

procedure TEditSoftwarePage.InternalMenuItemClick(Sender: TObject);
var Prog : TProgram;
begin
     Prog := ProgramClass.Create;
     Self.Private_MenuItemClick( TMenuItem(Sender), Prog );
     CalculateProgram( Prog );

     InstalledPrograms.Add( Prog );
     SetupControls( Prog, InstalledPrograms.Count-1 );
     RepositionAddButton;

     InternalChange( nil );
end;

procedure TEditSoftwarePage.RepositionAddButton;
begin
     AddButton.Top := 26 + 15 * (InstalledPrograms.Count) + 15;
     AddButton.TabOrder := High(TTabOrder);
end;

procedure TEditSoftwarePage.InternalRemoveItem(Sender: TObject);
begin
     PostMessage( Handle, IM_REMOVEITEM, TComponent(Sender).Tag, 0 );
end;

procedure TEditSoftwarePage.IMRemoveItem(var Message: TMessage);
var i : integer;
    ATop : integer;
    Start : integer;
begin
     Start := InstalledPrograms.IndexOf( TObject(Message.wParam) );
     with TProgram( InstalledPrograms[Start] ) do
     begin
          if Assigned( DomElement ) then
            DomElement.parentNode.removeChild( DomElement );
     end;
     InstalledPrograms.Delete( Start );
     for i := Start to InstalledPrograms.Count-1 do
     begin
          with TProgram(InstalledPrograms[i]) do
          begin
               ATop := 26 + 15 * i + 15;
               Name.Top := ATop;
               Actual_Rating.Top := ATop;
               Actual_Size.Top := ATop;
               Cost.Top := ATop;
               Availability.Top := ATop;
               Legality.Top := ATop;
               Remove.Top := ATop;
               More.Top := ATop;
          end;
     end;
     RepositionAddButton;

     InternalChange( nil );
end;

procedure TEditSoftwarePage.InternalMore(Sender: TObject);
const
  AWidth = PanelWidth + 2*PanelMarginX;
var p : TPoint;
    AHeight : integer;
    Item : TProgram;
    Editor : TSoftwareMoreForm;
    i : integer;
    r : TRect;
begin
     Item := TProgram(TComponent(Sender).Tag);

     Editor := TSoftwareMoreForm.CreateNew( Self );
     Item.Editor := Editor.FPage;
     with Editor do
     begin
          FProgram := Item;
          FCharacter := Self.FCharacter;
          for i := 0 to High( Item.Properties ) do
            if Item.Properties[i].DataType = varInteger then
              Item.Properties[i].MaxValue := Item.Actual_Rating.Value;
          SetProperties( Item.Properties, nil, Item.Recalculate, Item.OnEditorClose );
          AHeight := Height;
          FPage.FOnChanged := InternalChange;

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

procedure TEditSoftwarePage.Private_MenuItemClick(MenuItem: TMenuItem;
  Prog: TProgram);
begin
end;

procedure TEditSoftwarePage.Rebuild;
var i : integer;
begin
     for i := 0 to InstalledPrograms.Count-1 do
     begin
          SetupControls( TProgram(InstalledPrograms[i]), i );
     end;

     Calculate;

     RepositionAddButton;
end;

procedure Disconnect( Prog : TProgram );
begin
     with Prog do
     begin
          Name.Parent := nil;
          Availability.Parent := nil;
          Legality.Parent := nil;
          Cost.Parent := nil;
          Actual_Rating.Parent := nil;
          Actual_Size.Parent := nil;
          Index.Parent := nil;
          Remove.Parent := nil;
          More.Parent := nil;
     end;
end;

procedure TEditSoftwarePage.DisconnectControls;
var i : integer;
begin
     for i := 0 to InstalledPrograms.Count-1 do
     begin
          Disconnect( TProgram( InstalledPrograms[i] ) )
     end;
end;

function TEditSoftwarePage.GetNameExtension: string;
begin
     Result := Name;
end;

procedure TEditSoftwarePage.SetNameExtension(AValue: string);
begin
     inherited;
     Name := AValue;
end;

procedure TEditSoftwarePage.InternalChange(Sender: TObject);
begin
     Changed := true;
     DoRefresh;
end;

function TEditSoftwarePage.GetTagName: widestring;
begin
     Result := 'SRItems';
end;

function TEditSoftwarePage.GetCost: integer;
begin
     if Changed then
     begin
          Calculate;
     end;
     Result := Cost;
end;

function TEditSoftwarePage.GetSize: integer;
var i : integer;
begin
     Result := 0;
     for i := 0 to InstalledPrograms.Count-1 do
     begin
          inc( Result, TProgram(InstalledPrograms[i]).Actual_Size.Value );
     end;
end;

{ TSoftwareMoreForm }

constructor TSoftwareMoreForm.CreateNew(AOwner: TComponent; Dummy: Integer);
begin
     inherited;
     FPage := TMoreFormPage.Create( Self );
     with FPage do
     begin
          Parent := Self;
          FCaption := 'Properties';
          Show;
     end;
     FTasksButton := TFlatButton.Create( Self );
     with FTasksButton do
     begin
          Parent := Self;
          FCaption := 'Tasks';
          FOnChange := InternalTasksClick;
          FBorderColor := $00999999;
          Show;
     end;
end;

procedure TSoftwareMoreForm.InternalTasksClick(Sender: TObject);
begin
     with TDeckConstructionForm.CreateNew( Self ) do
     begin
          with FPage do
          begin
               CreateProgramPlanTask( Plan, FProgram );
               CreateProgrammingTask( Software, FProgram, Self.FCharacter );
               FCharacter := Self.FCharacter;
          end;
          Init;
          ShowModal;
          Free;
     end;
end;

procedure TSoftwareMoreForm.SetProperties(AProperties: TProperties; ACalc: TProcedure; ACalcObj: TProcedureOfObject; AOnClose: TCloseEvent);
begin
     FPage.SetProperties( AProperties, ACalc, ACalcObj );
     OnClose := AOnClose;

     FPage.SetBounds( PanelMarginX, PanelMarginY, PanelWidth, 28 + 15*Length( AProperties ) );
     with FPage do
       FTasksButton.SetBounds( PanelMarginX, Height+Top+3, PanelWidth, 19 ); 

     Width := PanelWidth + 2*PanelMarginX;
     Height := FPage.Height + 2*PanelMarginY + 19{Page.Height} + 3;
end;

end.
