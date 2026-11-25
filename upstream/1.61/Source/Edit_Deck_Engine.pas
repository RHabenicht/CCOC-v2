unit Edit_Deck_Engine;

interface

uses Windows, Forms, ExtCtrls, g_engine, Classes, Controls, Graphics, stdctrls,
     Terminal_Engine, SysUtils, ccoc_types, XML_Support, ccoc_consts, ccoc_routines,
     MoreForm, Cyberterminal_Construction_Engine;

type
  TEditDeckPage = class( TEditPage )
  private
    SASS_Prop,
    R_Filter_Props : TProperties;
    ListBox : TListBox;
    procedure Redisplay;
    procedure Change( Sender : TObject );
    procedure InternalChange( Sender : TObject );
    procedure InternalMore( Sender : TObject );
    procedure InternalTasksDisplay( Sender : TObject );
  protected
    procedure PostInitEntries; override;
    procedure InitEntryDescs; override;
    function CreateEntries : integer; override;
  public
    Cyberterminal : TCyberterminal;
    constructor CreateParent(AParent: TWinControl); override;
    procedure Refresh; override;

    procedure New; override;
    procedure Calculate; override;
    procedure SaveToXML( Temp : boolean = false ); override;
    procedure LoadFromXML( AElement : TdomElement = nil ); override;
    function GetTagName : widestring; override;

    class function GetPageName : string; override;
    function GetNameExtension : string; override;
    procedure SetNameExtension( AValue : string ); override;
    function GetCost : integer; override;    
  end;

const
  EditDeck_Cats : array [0..3] of TCatDesc = (
    (Name: 'Core'; Index: 0; Entries: 8),
    (Name: 'Supportive firmware'; Index: 8; Entries: 5),
    (Name: 'Memory'; Index: 13; Entries: 2),
    (Name: 'External Interfaces'; Index: 15; Entries: 9)
    );

implementation

uses UI;

constructor TEditDeckPage.CreateParent(AParent: TWinControl);
begin
     SetLength( Descs, 24 );
     CatDescs := @EditDeck_Cats;
     CatDescsHigh := High(EditDeck_Cats);
     inherited CreateParent( AParent );
     Height := 553+2*PanelMarginY+50;
     Width := 426;

     SetLength( SASS_Prop, 1 );
     with SASS_Prop[0] do
     begin
          Name := 'SASS';
          DataType := varString;
          Data := integer( @Cyberterminal.SASS );
     end;

     SetLength( R_Filter_Props, 2 );
     with R_Filter_Props[0] do
     begin
          Name := 'Metaphor';
          DataType := varString;
          Data := integer( @Cyberterminal.R_Filter_Metaphor );
     end;
     with R_Filter_Props[1] do
     begin
          Name := 'User';
          DataType := varString;
          Data := integer( @Cyberterminal.R_Filter_User );
     end;

     ListBox := TListBox.Create( Self );
     with ListBox do
     begin
          Parent := Self;
          Width := 426-1;
          Height := 50;
          Left := 1;
          Top := 553+PanelMarginY;
          Color := clBtnFace;
          Font.Style := Font.Style + [fsBold];
          Items.Text := SValid;
     end;

     with TFlatButton.Create( Self ) do
     begin
          SetBounds( 380, 3, 35, 13 );
          FCaption := 'Tasks';
          Parent := Self;
          FOnChange := InternalTasksDisplay;
     end;
end;

procedure TEditDeckPage.InitEntryDescs;
begin
     { Core }
     Init_Shortcut( 0, 'MPCP', 1, 0 );
     Init_Shortcut( 1, 'Bod', 1, 8 );
     Init_Shortcut( 2, 'Evasion', 1, 16 );
     Init_Shortcut( 3, 'Sensor', 1, 24 );
     Init_Shortcut( 4, 'Masking', 1, 32 );
     Init_Shortcut( 5, 'Icon', 1, 184 );
     Init_Shortcut( 6, 'ASIST Interface', 2, 40 );
     Init_Shortcut( 7, 'I/O Speed', 1, 48 );

     { Supportive firmware }
     Init_Shortcut( 8, 'Hardening', 1, 56 );
     Init_Shortcut( 9, 'ICCM Biofeedback Filter', 2, 64 );
     Init_Shortcut( 10, 'Reality Filter', 2, 72 );
     Init_Shortcut( 11, 'Response Increase', 1, 80 );
     Init_Shortcut( 12, 'RAS Override', 2, 88 );

     { Memory }
     Init_Shortcut( 13, 'Active Memory', 1, 96 );
     Init_Shortcut( 14, 'Storage Memory', 1, 104 );

     { External Interfaces }
     Init_Shortcut( 15, 'Matrix Interface', 2, 112 );
     Init_Shortcut( 16, 'Additional FUPs', 1, 120 );
     Init_Shortcut( 17, 'Cellular Interface', 1, 128 );
     Init_Shortcut( 18, 'Laser Interface', 2, 136 );
     Init_Shortcut( 19, 'Microwave Interface', 2, 144 );
     Init_Shortcut( 20, 'Radio Interface', 1, 152 );
     Init_Shortcut( 21, 'Satellite Interface', 1, 160 );
     Init_Shortcut( 22, 'Maser Interface', 2, 168 );
     Init_Shortcut( 23, 'Signal Amplifier', 1, 176 );
end;

function TEditDeckPage.CreateEntries : integer;
var CatIndex : integer;
    i : integer;
begin
     Result := 26;
     for CatIndex := 0 to High(EditDeck_Cats) do
     begin
          for i := EditDeck_Cats[CatIndex].Index to
                   EditDeck_Cats[CatIndex].Index+EditDeck_Cats[CatIndex].Entries-1 do
          begin
               with Descs[i] do
               begin
                    if (i = 4 {Masking}) or (i = 10 {Reality Filter}) then
                      Entry := CreateEntry( Name, _Type, Self, Result, false, true )
                    else
                      Entry := CreateEntry( Name, _Type, Self, Result );
                    with Entry do
                    begin
                         Edit.Tag := i;
                         if Edit is TFlatEdit then
                           TFlatEdit(Edit).FOnChange := Change
                         else
                         if Edit is TFlatSwitch then
                           TFlatSwitch(Edit).FOnChange := Change;
                    end;
               end;
               inc( Result, ItemSpacing );
          end;

          inc( Result, PanelSpacing+37 );
     end;
end;

procedure TEditDeckPage.PostInitEntries;

  procedure Shortcut( Index : integer );
  begin
       with TFlatSwitch( Descs[Index].Entry.Edit ) do
       begin
            Strings.Add( 'No' );
            Strings.Add( 'Yes' );
       end;
  end;

begin
     with TFlatSwitch( Descs[6].Entry.Edit ) do
     begin
          Strings.Add( 'Cold' );
          Strings.Add( 'Hot' );
     end;

     Shortcut( 9 );
     Shortcut( 10 );
     Shortcut( 12 );
     Shortcut( 15 );
     Shortcut( 18 );
     Shortcut( 19 );
     Shortcut( 22 );

     Descs[4].Entry.More.FOnChange := InternalMore;
     Descs[4].Entry.More.Tag := 0;
     Descs[10].Entry.More.FOnChange := InternalMore;
     Descs[10].Entry.More.Tag := 1;

     TFlatEditN(Descs[07].Entry.Edit).FMaxValue := 9999999;
     TFlatEditN(Descs[11].Entry.Edit).FMaxValue := 3;
     TFlatEditN(Descs[13].Entry.Edit).FMaxValue := 99999999;
     TFlatEditN(Descs[14].Entry.Edit).FMaxValue := 99999999;
end;

procedure TEditDeckPage.Change( Sender : TObject );
begin
     if Sender is TFlatEditN then
       with TFlatEditN(Sender) do
         PInteger(Integer(@Cyberterminal)+Descs[Tag].Offset)^ := Value
     else
     if Sender is TFlatSwitch then
       with TFlatSwitch(Sender) do
         PInteger(Integer(@Cyberterminal)+Descs[Tag].Offset)^ := Value;

     Changed := true;

     Calculate;
     Redisplay;
     DoRefresh;
end;

procedure TEditDeckPage.Redisplay;
var i : integer;
begin
     for i := 0 to High(Descs) do
     begin
          with Descs[i].Entry do
          begin
               Price.Caption := FormatCur( PInteger(Integer(@Cyberterminal)+Descs[i].Offset+4)^ ) + ' ' + NuYen;
          end;
     end;
end;

procedure TEditDeckPage.Refresh;
var i : integer;
begin
     inherited;
     for i := 0 to High(Descs) do
     begin
          with Descs[i].Entry do
          begin
               Price.Caption := FormatCur( PInteger(Integer(@Cyberterminal)+Descs[i].Offset+4)^ ) + ' ' + NuYen;
               if _Type = 1 then
                 TEdit(Descs[i].Entry.Edit).Text := IntToStr( PInteger(Integer(@Cyberterminal)+Descs[i].Offset)^ )
               else
               if _Type = 2 then
                 TFlatSwitch(Descs[i].Entry.Edit).Value := PInteger(Integer(@Cyberterminal)+Descs[i].Offset)^;
          end;
     end;
end;

procedure TEditDeckPage.Calculate;
var s : string;
begin
     s := ValidateTerminal( Cyberterminal );
     if s = SValid then
       ListBox.Font.Color := clBlack
     else
       ListBox.Font.Color := clRed;
     ListBox.Items.Text := s;

     Calculate_Cyberterminal( Cyberterminal );
     if Cyberterminal.SASS <> '' then
       Descs[4].Entry._Label.Caption := 'Masking (w/ SASS)'
     else
       Descs[4].Entry._Label.Caption := 'Masking'
end;

procedure TEditDeckPage.LoadFromXML(AElement: TdomElement);
begin
     if AElement <> nil then
       DomElement := AElement;

     Changed := false;

     ResetCyberterminal( Cyberterminal );
     DOM2Cyberterminal( Cyberterminal, DomElement );
     Calculate;
     Refresh;
end;

procedure TEditDeckPage.New;
begin
     if ListBox <> nil then
     begin
          ListBox.Font.Color := clBlack;
          ListBox.Items.Text := SValid;
     end;

     ResetCyberterminal( Cyberterminal );
     Descs[4].Entry._Label.Caption := 'Masking';
     Refresh;
end;

procedure TEditDeckPage.SaveToXML( Temp : boolean = false );
var b : boolean;
begin
     b := DomElement = nil;
     inherited;
     if b then
     begin
          DomElement := Project.DomDocument.createElement( Self.GetTagName );
          EditedElement := DomElement;
          EditedDoc := Project.DomDocument;
          with Cyberterminal do
          begin
               Attr( EditedElement, 'name', Name );
               Attr( EditedElement, 'cost', Cost );
          end;
     end;
     if not Temp then
     begin
          if not Changed then
            Exit
          else
            Changed := false;
     end;

     Cyberterminal2XML( Cyberterminal, DomElement, Project.DomDocument );
end;

class function TEditDeckPage.GetPageName: string;
begin
     Result := 'Cyberterminal';
end;

procedure TEditDeckPage.InternalMore(Sender: TObject);
const
  AWidth = PanelWidth + 2*PanelMarginX;
var p : TPoint;
    AHeight : integer;
begin
     with TMoreForm.CreateNew( Self ) do
     begin
          if TComponent(Sender).Tag = 0 then
            SetProperties( SASS_Prop, nil, Calculate, nil )
          else
            SetProperties( R_Filter_Props, nil, Calculate, nil );
          Page.FOnChanged := InternalChange;

          AHeight := {53 + 15*Length(FProperties)} Height;
          p := TControl(Sender).ClientToScreen( Point(0, TControl(Sender).Height) );
          if p.y + AHeight > Screen.Height then
            dec( p.y, TControl(Sender).Height + AHeight );
          if p.x + AWidth > Screen.Width then
            dec( p.x, AWidth );
          SetBounds( p.x, p.y, AWidth, AHeight );
          Show;
     end;
end;

function TEditDeckPage.GetNameExtension: string;
begin
     Result := Cyberterminal.Name;
end;

procedure TEditDeckPage.SetNameExtension(AValue: string);
begin
     inherited;
     Cyberterminal.Name := AValue;
end;

function TEditDeckPage.GetTagName: widestring;
begin
     Result := 'cyberterminal';
end;

function TEditDeckPage.GetCost: integer;
begin
     Result := Cyberterminal.Cost;
end;

procedure TEditDeckPage.InternalChange(Sender: TObject);
begin
     Changed := true;
     Calculate;
     Redisplay;
     DoRefresh;
end;

procedure TEditDeckPage.InternalTasksDisplay(Sender: TObject);
begin
     with TDeckConstructionForm.Create( Self ) do
     begin
          Edit( FCharacter, @Cyberterminal );
          ShowModal;
     end;
end;

end.
