unit Character_Engine;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, MoreForm, ccoc_consts, g_engine, ccoc_routines;

type
  TSkillsArray = array[0..16] of integer;

  // Defaults: if defaulting to skill[x] from an Attribute, Defaults[x] = 2.
  //           if defaulting to skill[x] from another skill, Defaults[x] = 1.
  TCharacter = record
    Skills : TSkillsArray; // For example, Computer B/R = 6 when Skills[2] = 6
    Defaults : TSkillsArray;  // For example, if defaulting from Intelligence to Computer B/R, Default[2] = 2
    Tools : array[0..6] of integer;
  end;
  PCharacter = ^TCharacter;

  TCharacterEditForm = class(TForm)
    Button1: TButton;
    Button2: TButton;
    GroupBox1: TGroupBox;
    Label1: TLabel;
    Button3: TButton;
    OpenDialog1: TOpenDialog;
    procedure FormDestroy(Sender: TObject);
    procedure Button2Click(Sender: TObject);
    procedure Button3Click(Sender: TObject);
  private
    { Private declarations }
    SkillProperties : TProperties;
    ToolProperties : TProperties;
    DefaultingProperties : TSkillsArray;
    SkillsPage : TMoreFormPage;
    procedure InternalChange( Sender : TObject );
    procedure CreateProperties;
    procedure SetDefaultingButtons(Page: TMoreFormPage;
      var DefProp: TSkillsArray);
    function StartParsing(Strings: TStrings; Index: integer) : boolean;
    procedure RefreshEdits;
  public
    { Public declarations }
    FCharacter : PCharacter;
    procedure Init;
  end;

const
  // Note: Non-existant tool means a 0 value

  // Note that CCOC references skills and tools using their index in the following two constants.
  // Thus, manipulating the list holds the risk of breaking existing code.
  SkillStrings : array[0..16] of string = (
    'Computer (Programming)',
    'Cyberterminal Design',
    'Computer B/R',
    'Computer (Cybernetics)',
    'Electronics B/R',              // 4
    'Defensive Utility Design',
    'Offensive Utility Design',
    'Special Utility Design',
    'Operational Utility Design',
    'Cyberterminal Code Design',
    'White IC Design',              // 10
    'Gray IC Design',
    'Black IC Design',
    'Trace IC Design',
    'Frame Core Design',
    'IC Construct Design',
    'Worm Design' );
  ToolStrings : array[0..6] of string = (
    'Encoder Rating',
    'Computer (Mp size)',
    'Programming Suite Rating',
    'Mainframe (Code)',
    'Mainframe (Value)',
    'Microtronics Tool',
    'Biotech Tool'
  );

  // The following constant is used to import Skill information
  // from NSRCG files.
  NSRCGSkillStrings : array[0..16] of string = (
    'Computer(INT)/Programing',
    'SW:Cyberterminal_Design(KNO)',
    'Computer_B/R(INT)',
    'Computer(INT)/Cybernetics',
    'Electronics_B/R(INT)',
    'PD:Defensive_Utility_Design(KNO)',
    'PD:Offensive_Utility_Design(KNO)',
    'PD:Special_Utility_Design(KNO)',
    'PD:Operational_Utility_Design(KNO)',
    'PD:Cyberterminal_Code_Design(KNO)',
    'PD:White_IC_Design(KNO)',
    'PD:Grey_IC_Design(KNO)',
    'PD:Black_IC_Design(KNO)',
    'PD:Trace_IC_Design(KNO)',
    'PD:Frame_Core_Design(KNO)',
    'PD:IC_Construct_Design(KNO)',
    'PD:Worm_Design_Design(KNO)'
  );

  MainFrameCodes : array[0..3] of string = ( 'Blue', 'Green', 'Orange', 'Red' );
  ToolCats : array[0..2] of string = ( 'Kit', 'Shop', 'Facility' );
  ComplementarySkill = -1;


var
  CharacterEditForm: TCharacterEditForm;

implementation

uses Math;

{$R *.dfm}

const
  SFormNote = 'To specify Defaulting, click on the third column of Skills. "S" denotes ' +
              'defaulting to another Skill (+2 Tgt); "A" denotes defaulting to an Attribute ' +
              '(+4 Tgt).'#13#10+
              'Example: You want to plan a worm. You don''t have Worm Design, so you '+
              'default to your Intelligence 7. Thus: type 7 in Worm Design, then click '+
              'the defaulting button until it shows "A".'; 

procedure TCharacterEditForm.CreateProperties;
var i : integer;
begin
     SetLength( SkillProperties, Length(SkillStrings) );
     for i := 0 to High(SkillStrings) do
     begin
          with SkillProperties[i] do
          begin
               Name := SkillStrings[i];
               DataType := varInteger;
               Data := FCharacter^.Skills[i];
               MinValue := 0;
               MaxValue := MaxInt;
          end;
     end;

     SetLength( ToolProperties, Length( ToolStrings ) ) ;
     for i := 0 to High(ToolStrings) do
     begin
          with ToolProperties[i] do
          begin
               Name := ToolStrings[i];
               DataType := varInteger;
               Data := FCharacter^.Tools[i];
               MinValue := 0;
               MaxValue := Maxint;
          end;
     end;
     with ToolProperties[4] do
     begin
          DataType := varArray;
          SetLength( ComboStrings, Length(MainFrameCodes)+1 );
          ComboStrings[0] := 'None';
          for i := 1 to Length(MainFrameCodes) do
            ComboStrings[i] := MainFrameCodes[i-1];
     end;
     with ToolProperties[5] do
     begin
          DataType := varArray;
          SetLength( ComboStrings, Length(ToolCats)+1 );
          ComboStrings[0] := 'None';
          for i := 1 to Length(ToolCats) do
            ComboStrings[i] := ToolCats[i-1];
     end;
     with ToolProperties[6] do
     begin
          DataType := varArray;
          SetLength( ComboStrings, Length(ToolCats)+1 );
          ComboStrings[0] := 'None';
          for i := 1 to Length(ToolCats) do
            ComboStrings[i] := ToolCats[i-1];
     end;
end;

procedure TCharacterEditForm.FormDestroy(Sender: TObject);
var i : integer;
begin
     for i := 0 to Length( SkillProperties )-1 do
     begin
          if SkillProperties[i].DataType = varArray  then
            Finalize( SkillProperties[i].ComboStrings );
     end;
     for i := 0 to Length( ToolProperties )-1 do
     begin
          if ToolProperties[i].DataType = varArray  then
            Finalize( ToolProperties[i].ComboStrings );
     end;
     Finalize( SkillProperties );
     Finalize( ToolProperties );
end;

procedure TCharacterEditForm.SetDefaultingButtons( Page : TMoreFormPage; var DefProp : TSkillsArray );
var i : integer;
begin
     for i := 0 to High(DefProp) do
       DefProp[i] := FCharacter^.Defaults[i];
     for i := 0 to High(DefProp) do
     begin
          with TFlatSwitch.Create( Self ) do
          begin
               SetBounds( 199+22, 26+i*15+26, 16, 16 );
               // ATop is uglily used here as a counter, coz it's already declared
               Strings.Add( '*' );
               Strings.Add( 'S' );
               Strings.Add( 'A' );
               Tag := i;
               FOnChange := InternalChange;
               Parent := Self;
               Value := DefaultingProperties[i];
          end;
     end;
end;

procedure TCharacterEditForm.Init;
const
  AWidth = PanelWidth;
begin
     CreateProperties;
     SkillsPage := TMoreFormPage.Create( Self );
     with SkillsPage do
     begin
          SetBounds( 10, 18, AWidth, 37 + 15*Length( SkillStrings ) );
          FWidths[0] := 145;
          FWidths[1] := 54;
          FPaintHeader := true;
          FCatName := 'Skills';
          Parent := GroupBox1;
          SetProperties( SkillProperties, nil, nil );
          SetDefaultingButtons( SkillsPage, DefaultingProperties );
     end;
     with TMoreFormPage.Create( Self ) do
     begin
          SetBounds( 264, 18, AWidth, 37 + 15*Length( ToolStrings ) );
          FWidths[0] := 145;
          FWidths[1] := 70;
          FPaintHeader := true;
          FCatName := 'Tools';
          Parent := GroupBox1;
          SetProperties( ToolProperties, nil, nil );
     end;
     Label1.Caption := SFormNote;
end;

procedure TCharacterEditForm.Button2Click(Sender: TObject);
var i : integer;
begin
     for i := 0 to High( TSkillsArray ) do
       FCharacter^.Skills[i] := SkillProperties[i].Data;
     for i := 0 to High( TSkillsArray ) do
       FCharacter^.Defaults[i] := DefaultingProperties[i];
     for i := 0 to High( ToolStrings ) do
       FCharacter^.Tools[i] := ToolProperties[i].Data;
end;

procedure TCharacterEditForm.InternalChange(Sender: TObject);
begin
     DefaultingProperties[TComponent(Sender).Tag] := TFlatSwitch(Sender).Value;
end;

{
Skill0=Computer(INT)/Programing~[2/4]=5
Skill1=Computer(INT)/Cybernetics~[2/4]=5
Skill2=Computer(INT)~[2]=3
Skill3=Computer_B/R(INT)~[1]=1
}

// Returns Skill Rating
procedure ParseSkill( s : string; var SkillIndex, SkillValue : integer );
var i : integer;
    d : integer;
begin
     SkillValue := 0;
     i := Pos( '=', s )+1;
     d := Pos('~',s)-i;
     SkillIndex := IndexOfString( Copy(s,i,d), NSRCGSkillStrings, -1 );
     if SkillIndex = -1 then
       exit;
     for i := Length(s) downto 2 do
       if s[i] = ']' then
       begin
            SkillValue := i-1;
       end else
       if (s[i] = '/') or (s[i] = '[') then
       begin
            SkillValue := StrToInt( Copy(s,i+1,SkillValue-i) );
            exit;
       end;
end;

function TCharacterEditForm.StartParsing( Strings : TStrings; Index : integer ) : boolean;
var SkillIndex : integer;
    SkillValue : integer;
begin
     Result := false;
     while (Index < Strings.Count) and (Strings[Index] <> '') do
     begin
          ParseSkill( Strings[Index], SkillIndex, SkillValue );
          if SkillIndex <> -1 then
          begin
               SkillProperties[SkillIndex].Data := SkillValue;
               Result := true;
          end;
          inc( Index );
     end;
end;

procedure TCharacterEditForm.Button3Click(Sender: TObject);
var Strings : TStringList;
    i : integer;
begin
     if OpenDialog1.Execute then
     begin
          for i := 0 to High( SkillProperties ) do
          begin
               SkillProperties[i].Data := 0;
               DefaultingProperties[i] := 0;
          end;
          for i := 0 to ControlCount-1 do
          begin
               if Controls[i] is TFlatSwitch then
                 TFlatSwitch( Controls[i] ).Value := 0;
          end;

          Strings := TStringList.Create;
          Strings.LoadFromFile( OpenDialog1.FileName );

          for i := 0 to Strings.Count-1 do
          begin
               if Copy(Strings[i], 1, 7) = 'Skill0=' then
               begin
                    if StartParsing( Strings, i ) then
                      RefreshEdits;
                    break;
               end;
          end;

          Strings.Free;
     end;
end;

procedure TCharacterEditForm.RefreshEdits;
begin
     SkillsPage.RefreshData;
end;

end.
