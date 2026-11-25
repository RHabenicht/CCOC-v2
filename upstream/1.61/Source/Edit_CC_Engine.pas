unit Edit_CC_Engine;

interface

uses Windows, Controls, g_engine, ccoc_types, Terminal_Engine, Stdctrls, SysUtils,
     Forms, XML_Support, ccoc_consts, MoreForm, Classes, ccoc_routines, Graphics,
     Cyberterminal_Construction_Engine;

type
  TEditCCPage = class( TEditPage )
  private
    SASS_Prop,
    R_Filter_Props : TProperties;
    ListBox : TListBox;
    procedure Redisplay;
    procedure Change( Sender : TObject );
    procedure InternalChange( Sender : TObject );
    procedure InternalMore( Sender : TObject );
    procedure InternalTasksDisplay(Sender: TObject);
  protected
    procedure InitEntryDescs; override;
    function CreateEntries : integer; override;
    procedure PostInitEntries; override;
  public
    CC : TCranialCyberterminal;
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
  EditCC_Cats : array [0..3] of TCatDesc = (
    (Name: 'Core'; Index: 0; Entries: 8),
    (Name: 'Supportive firmware'; Index: 8; Entries: 4),
    (Name: 'Memory'; Index: 12; Entries: 1),
    (Name: 'External Interfaces'; Index: 13; Entries: 1)
    );

implementation

uses UI;

constructor TEditCCPage.CreateParent(AParent: TWinControl);
begin
     SetLength( Descs, 14 );
     CatDescs := @EditCC_Cats;
     CatDescsHigh := High(EditCC_Cats);
     inherited CreateParent( AParent );
     Height := 403+2*PanelMarginY+50;
     Width := 426;

     SetLength( SASS_Prop, 1 );
     with SASS_Prop[0] do
     begin
          Name := 'SASS';
          DataType := varString;
          Data := integer( @CC.SASS );
     end;

     SetLength( R_Filter_Props, 2 );
     with R_Filter_Props[0] do
     begin
          Name := 'Metaphor';
          DataType := varString;
          Data := integer( @CC.R_Filter_Metaphor );
     end;
     with R_Filter_Props[1] do
     begin
          Name := 'User';
          DataType := varString;
          Data := integer( @CC.R_Filter_User );
     end;

     ListBox := TListBox.Create( Self );
     with ListBox do
     begin
          Parent := Self;
          Width := 426-1;
          Height := 50;
          Left := 1;
          Top := 403+PanelMarginY;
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

procedure TEditCCPage.InitEntryDescs;
begin
     { Core }
     Init_Shortcut( 0, 'MPCP', 1, 0 );
     Init_Shortcut( 1, 'Bod', 1, 1*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 2, 'Evasion', 1, 2*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 3, 'Sensor', 1, 3*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 4, 'Masking', 1, 4*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 5, 'Icon', 1, 13*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 6, 'ASIST Interface', 2, 5*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 7, 'I/O Speed', 1, 6*SizeOf(TRatingPriceEssence) );

     { Supportive firmware }
     Init_Shortcut( 8, 'Hardening', 1, 7*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 9, 'ICCM Biofeedback Filter', 2, 8*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 10, 'Reality Filter', 2, 9*SizeOf(TRatingPriceEssence) );
     Init_Shortcut( 11, 'Response Increase', 1, 10*SizeOf(TRatingPriceEssence) );

     { Memory }
     Init_Shortcut( 12, 'Active Memory', 1, 11*SizeOf(TRatingPriceEssence) );

     { External Interfaces }
     Init_Shortcut( 13, 'External Jackpoint', 2, 12*SizeOf(TRatingPriceEssence) );
end;

function TEditCCPage.CreateEntries : integer;
var CatIndex : integer;
    i : integer;
begin
     Result := 26;
     for CatIndex := 0 to High(EditCC_Cats) do
     begin
          for i := EditCC_Cats[CatIndex].Index to
                   EditCC_Cats[CatIndex].Index+EditCC_Cats[CatIndex].Entries-1 do
          begin
               with Descs[i] do
               begin
                    if (i = 4 {Masking}) or (i = 10 {Reality Filter}) then
                      Entry := CreateEntry( Name, _Type, Self, Result, true, true )
                    else
                      Entry := CreateEntry( Name, _Type, Self, Result, true );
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

procedure TEditCCPage.PostInitEntries;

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
     Shortcut( 13 );

     TFlatEditN(Descs[7].Entry.Edit).FMaxValue := 999999;
     TFlatEditN(Descs[12].Entry.Edit).FMaxValue := 9999999;

     Descs[4].Entry.More.FOnChange := InternalMore;
     Descs[4].Entry.More.Tag := 0;
     Descs[10].Entry.More.FOnChange := InternalMore;
     Descs[10].Entry.More.Tag := 1;
end;

procedure TEditCCPage.Redisplay;
var i : integer;
begin
     for i := 0 to High(Descs) do
     begin
          with Descs[i].Entry do
          begin
               Price.Caption :=  FormatCur( PInteger(Integer(@CC)+Descs[i].Offset+4)^ ) + ' ' + NuYen;
               Essence.Caption := FloatToStr( PExtended(Integer(@CC)+Descs[i].Offset+8)^ );
          end;
     end;
     TForm(Parent).Caption := inttostr( CC.cost );
end;

procedure TEditCCPage.Refresh;
var i : integer;
begin
     inherited;
     for i := 0 to High(Descs) do
     begin
          with Descs[i].Entry do
          begin
               Price.Caption := FormatCur( PInteger(Integer(@CC)+Descs[i].Offset+4)^ ) + ' ' + NuYen;
               Essence.Caption := FloatToStr( PExtended(Integer(@CC)+Descs[i].Offset+8)^ );
               if _Type = 1 then
                 TEdit(Descs[i].Entry.Edit).Text := IntToStr( PInteger(Integer(@CC)+Descs[i].Offset)^ )
               else
               if _Type = 2 then
                 TFlatSwitch(Descs[i].Entry.Edit).Value := PInteger(Integer(@CC)+Descs[i].Offset)^;
          end;
     end;
end;


procedure TEditCCPage.Calculate;
var s : string;
begin
     s := ValidateCC( CC );
     if s = SValid then
       ListBox.Font.Color := clBlack
     else
       ListBox.Font.Color := clRed;
     ListBox.Items.Text := s;

     Calculate_CC( CC );
     if CC.SASS <> '' then
       Descs[4].Entry._Label.Caption := 'Masking (w/ SASS)'
     else
       Descs[4].Entry._Label.Caption := 'Masking'
end;

procedure TEditCCPage.LoadFromXML(AElement: TdomElement);
begin
     if AElement <> nil then
       DomElement := AElement;

     Changed := false;

     ResetCC( CC );
     DOM2CC( CC, DomElement );
     Calculate;
     Refresh;
end;

procedure TEditCCPage.New;
begin
     if ListBox <> nil then
     begin
          ListBox.Font.Color := clBlack;
          ListBox.Items.Text := SValid;
     end;

     ResetCC( CC );
     Descs[4].Entry._Label.Caption := 'Masking';
     Refresh;
end;

procedure TEditCCPage.Change(Sender: TObject);
begin
     if Sender is TFlatEditN then
       with TFlatEditN(Sender) do
         PInteger(Integer(@CC)+Descs[Tag].Offset)^ := Value
     else
     if Sender is TFlatSwitch then
       with TFlatSwitch(Sender) do
         PInteger(Integer(@CC)+Descs[Tag].Offset)^ := Value;

     Changed := true;

     Calculate;
     Redisplay;
     DoRefresh;
end;

class function TEditCCPage.GetPageName: string;
begin
     Result := 'Cranial Cyberterminal';
end;

procedure TEditCCPage.InternalMore(Sender: TObject);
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

function TEditCCPage.GetNameExtension: string;
begin
     Result := CC.Name;
end;

procedure TEditCCPage.SetNameExtension(AValue: string);
begin
     inherited;
     CC.Name := AValue;
end;

procedure TEditCCPage.SaveToXML( Temp : boolean = false );
var b : boolean;
begin
     b := DomElement = nil;
     inherited;
     if b then
     begin
          DomElement := Project.DomDocument.createElement( Self.GetTagName );
          EditedElement := DomElement;
          EditedDoc := Project.DomDocument;
          Attr( EditedElement, 'type', 'cranial' );
          with CC do
          begin
               Attr( EditedElement, 'name', Name );
               Attr( EditedElement, 'cost', Cost );
               Attr( EditedElement, 'essence', Essence );
          end;
     end;
     if not Temp then
     begin
          if not Changed then
            Exit
          else
            Changed := false;
     end;

     CC2XML( CC, DomElement, Project.DomDocument );
end;

function TEditCCPage.GetTagName: widestring;
begin
     Result := 'cyberterminal';
end;

function TEditCCPage.GetCost: integer;
begin
     Result := CC.Cost;
end;

procedure TEditCCPage.InternalChange(Sender: TObject);
begin
     Changed := true;
     Calculate;
     Redisplay;
     DoRefresh;
end;

procedure TEditCCPage.InternalTasksDisplay(Sender: TObject);
var TempTerminal : TCyberterminal;
begin
     with TDeckConstructionForm.Create( Self ) do
     begin
          CC2Deck( CC, TempTerminal );
          Edit( FCharacter, @TempTerminal );
          ShowModal;
     end;
end;

end.
