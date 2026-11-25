unit Software_Engine;

interface

uses Classes, Software_DB, G_Engine, MoreForm, XML_Support, ccoc_routines, Types,
     Forms, Contnrs, Math, Windows;

type
  TOptions = array of integer;

  { - - - Options - - -                                                     }
  { TOption contains a pointer (Index) into a table containing all required }
  { information, including DataType, which then implies the type of         }
  { TOption.Data : Integer or PString.                                      }
  {                                                                         }
  { TOptions is a dynamic array of TOption; OptionGroups is scanned, and    }
  { for each available option,TProgram.Options is resized and TOption.Index }
  { points to that option.                                                  }
  {                                                                         }
  { The data for an option (e.g. whether it's installed) is stored in       }
  { Properties[i], where the options is Options[i]                          }

  TProgram = class
  public
    Name : TFlatLabel;
    Availability, Legality : TFlatEdit;
    Cost : TFlatEditN;
    Actual_Rating, Actual_Size : TFlatEditN;
    Index : TFlatEditF;
    Remove : TFlatButton;
    More : TFlatButton;

    _Type : string;
    Design_Rating : integer;
    Design_Size : integer;
    Multiplier : integer;
    Options : TOptions;
    Properties : TProperties;
    Editor : TMoreFormPage;
    DomElement : TdomElement;

    constructor Create; virtual;
    destructor Destroy; override;
    procedure OnEditorClose(Sender: TObject; var Action: TCloseAction);
    procedure Recalculate( Sender : TObject ); overload;
    procedure Recalculate; overload;
  end;

  TFrame = class( TProgram )
  public
    LoadedUtilities : TObjectList;

    CoreProperties : TProperties;

    constructor Create; override;
    destructor Destroy; override;
  end;

  TProgramClass = class of TProgram;
  TLoadFromXML_Procedure = procedure( Prog : TProgram; Element : TdomElement );

function  FreeConstructPoints( Construct : TFrame ) : integer;
function  FreeFramePoints( Frame : TFrame ) : integer;
function  FreePersonaPoints( Frame : TFrame ) : integer;
function  ValidateFrame( Frame : TFrame ) : string;
procedure CalculateFrame( Frame : TFrame );
procedure CalculateLoadedSoftware( Frame : TFrame );
procedure InitFrame( Index : integer; Frame : TFrame ); overload;
procedure InitFrame( AName : string; Frame : TFrame ); overload;
procedure Frame_SaveToXML( Doc : TdomDocument; Frame : TFrame );
procedure Frame_LoadFromXML( Frame : TFrame; AElement : TdomElement = nil );

function  CorrectOptions( Prog : TProgram; Full : boolean = true ) : boolean;
procedure CalculateProgram( Prog : TProgram );
procedure Program_SaveToXML( Doc : TdomDocument; Prog : TProgram );
procedure Program_LoadFromXML( Prog : TProgram; AElement : TdomElement = nil );
procedure Options_LoadFromXML( Prog : TProgram; Element : TdomElement );

procedure Utility_LoadFromXML( Prog : TProgram; AElement : TdomElement = nil );
procedure IC_LoadFromXML     ( Prog : TProgram; AElement : TdomElement = nil );
procedure Worm_LoadFromXML   ( Prog : TProgram; AElement : TdomElement = nil );

procedure InitProgram( Category : PProgramDescriptors; AIndex : integer; BaseOptions : TOptionGroup; Prog : TProgram; AType : string; Reset : boolean = true ); overload;
procedure InitProgram( AName : string; BaseOptions : TOptionGroup; Prog : TProgram; AType : string; Reset : boolean = true ); overload;
procedure DestroyProgram( Prog : TProgram );

function  IsOptionInstalled( Prog : TProgram; i : integer ) : boolean;
function  InstalledOptionsCount( Prog : TProgram ) : integer;
procedure UninstallOption( Prog : TProgram; i : integer );

const
  // Frame CoreProperties indexes
  Bod = 0;
  Evasion = 1;
  Sensor = 2;
  Masking = 3;
  InitBonus = 4;
  Pilot = 5;

implementation

uses SysUtils, ccoc_consts, UI;

procedure Program_LoadFromXML( Prog : TProgram; AElement : TdomElement );
begin
     if AElement <> nil then
       Prog.DomElement := AElement;
     with Prog do
     begin
          Name.Caption := LoadAttr( DomElement, 'itemid' );
          _Type := LoadAttr( DomElement, 'type' );
          Actual_Rating.Text := LoadAttr( DomElement, 'Rating' );
          Actual_Size.Text := LoadAttr( DomElement, 'Size' );

          Properties[ High(Properties)-1 ].Data := IndexOfString(
            LoadAttr( DomElement, 'Packaging' ),
            Properties[ High(Properties)-1 ].ComboStrings );

          PString( Properties[ High(Properties) ].Data )^ :=
            LoadAttr( DomElement, 'name' );

          Cost.Text := LoadAttr( DomElement, 'cost' );
          Availability.Text := LoadAttr( DomElement, 'Availability' );
          Index.Text := LoadAttr( DomElement, 'Street_Index' );
          Legality.Text := LoadAttr( DomElement, 'LegalityCode' );
     end;
end;

procedure Options_LoadFromXML( Prog : TProgram; Element : TdomElement );

  procedure LoadOptionFromXML( PropertyIndex, OptionIndex : integer );
  var i, c : integer;
  begin
       with ProgramOptions[OptionIndex] do
       begin
            if DataName = '' then
            begin
                 Prog.Properties[PropertyIndex].Data := 1
            end else
            begin
                 case DataType of
                   varArray:
                     begin
                          Prog.Properties[PropertyIndex].Data := IndexOfString(
                            LoadAttr( Element, DataName ),
                            Prog.Properties[PropertyIndex].ComboStrings );


                          with Prog.Properties[PropertyIndex] do
                            for i := 0 to High( ComboStrings ) do
                              if LoadAttr( Element, DataName ) = ComboStrings[i] then
                              begin
                                   Prog.Properties[PropertyIndex].Data := i;
                                   Break;
                              end;
                     end;
                   varInteger:
                     begin
                          Val( LoadAttr( Element, DataName ), i, c );
                          Prog.Properties[PropertyIndex].Data := i;
                     end;
                   varString:
                     begin
                          PString( Prog.Properties[PropertyIndex].Data )^ := LoadAttr( Element, DataName );
                     end;
                 end;
            end;
       end;
  end;

var i, OptionIndex : integer;
begin
     with Prog do
     begin
          // Specific for utilities
          Element := findFirstChildElement( Element );
          while assigned( Element ) do
          begin
               for OptionIndex := 0 to High( ProgramOptions ) do
               begin
                    if Element.tagName = ProgramOptions[OptionIndex].Name then
                    begin
                         for i := 0 to High( Options ) do
                         begin
                              if Options[i] = OptionIndex then
                              begin
                                   LoadOptionFromXML( i, OptionIndex );
                              end;
                         end;
                         Break;
                    end;
               end;
               Element := findNextSiblingElement( Element );
          end;
     end;
end;

procedure Worm_LoadFromXML( Prog : TProgram; AElement : TdomElement );
begin
     if AElement <> nil then
       Prog.DomElement := AElement;
     with Prog do
     begin
          Name.Caption := LoadAttr( DomElement, 'itemid' );
          InitProgram( Name.Caption, [], Prog, 'worm', false );
     end;

     Program_LoadFromXML( Prog );
     Options_LoadFromXML( Prog, Prog.DomElement );
end;

procedure IC_LoadFromXML( Prog : TProgram; AElement : TdomElement );
begin
     if AElement <> nil then
       Prog.DomElement := AElement;
     with Prog do
     begin
          Name.Caption := LoadAttr( DomElement, 'itemid' );
          InitProgram( Name.Caption, ICBaseOptions, Prog, 'IC', false );
     end;

     Program_LoadFromXML( Prog );
     Options_LoadFromXML( Prog, Prog.DomElement );
end;

procedure Utility_LoadFromXML( Prog : TProgram; AElement : TdomElement );
begin
     if AElement <> nil then
       Prog.DomElement := AElement;
     with Prog do
     begin
          Name.Caption := LoadAttr( DomElement, 'itemid' );
          InitProgram( Name.Caption, UtilityBaseOptions, Prog, 'utility', false );
     end;

     Program_LoadFromXML( Prog );
     Options_LoadFromXML( Prog, Prog.DomElement );
end;

procedure Program_SaveToXML( Doc : TdomDocument; Prog : TProgram );
var i : integer;
begin
     if Prog.DomElement = nil then
       Prog.DomElement := Project.DomDocument.createElement( 'program' );

     EditedDoc := Project.DomDocument;
     EditedElement := Prog.DomElement;

     with Prog do
     begin
          i := High( Properties );

          if Properties[i].Data <> 0 then
            Attr( EditedElement, 'name', PString( Properties[i].Data )^ );

          dec( i );

          if Properties[i].Data <> 0 then
            with Properties[i] do
              Attr( EditedElement, 'Packaging', ComboStrings[Data] );

          for i := i-1 downto 0 do
          begin
               with ProgramOptions[Options[i]] do
               if DataName = '' then
               begin
                    if Properties[i].Data = 1 then
                      ReturnElement( DomElement, Name );
               end else
               begin
                    if DataType = varInteger then
                    begin
                         Attr( ReturnElement( DomElement, Name ), DataName, Properties[i].Data );
                    end else
                    if DataType = varString then
                    begin
                         Attr( ReturnElement( DomElement, Name ), DataName, PString(Properties[i].Data)^ );
                    end else
                    if DataType = varArray then
                    begin
                         with Properties[i] do
                           Attr( ReturnElement( DomElement, Name ), DataName, ComboStrings[Data], ComboStrings[0] );
                    end;
               end;
          end;

          Attr( EditedElement, 'type', _Type );
          Attr( EditedElement, 'itemid', Name.Caption );
          Attr( EditedElement, 'Rating', Actual_Rating.Value );
          Attr( EditedElement, 'Size', Actual_Size.Value );
          Attr( EditedElement, 'cost', Cost.Value );
          Attr( EditedElement, 'Availability', Availability.Text );
          Attr( EditedElement, 'Street_Index', Index.Text );
          Attr( EditedElement, 'LegalityCode', Legality.Text );
//          Result := StringOfChar( ' ', Indent*3 ) +
//                    Format( '<program type="%s" itemid="%s" Rating="%d" Size="%d" Cost="%d" Availability="%s" Street_Index="%s" LegalityCode="%s"%s',
//                            [_Type, Name.Caption, Actual_Rating.Value, Actual_Size.Value, Cost.Value, Availability.Text, Index.Text, Legality.Text, d] );
     end;
end;

function IsOptionInstalled( Prog : TProgram; i : integer ) : boolean;
begin
     if ProgramOptions[Prog.Options[i]].DataType = varString then
       Result := PString( Prog.Properties[i].Data )^ <> ''
     else
       Result := Prog.Properties[i].Data <> 0;
end;

function  InstalledOptionsCount( Prog : TProgram ) : integer;
var i : integer;
begin
     Result := 0;
     for i := 0 to High( Prog.Options ) do
       if Prog.Options[i] <> 2 then // If not Bug-Ridden, which cannot be considered an Option
         inc( Result, integer( IsOptionInstalled(Prog, i) ) );
end;

procedure UninstallOption( Prog : TProgram; i : integer );
begin
     if ProgramOptions[Prog.Options[i]].DataType = varString then
       PString( Prog.Properties[i].Data )^ := ''
     else
       Prog.Properties[i].Data := 0;
end;

procedure LoadedUtils_LoadFromXML( Utils : TObjectList; Element : TdomElement; ProgramType : widestring );
var Item : TProgram;
begin
     Utils.Clear;

     Element := findFirstChildElement( Element );
     while Assigned(Element) do
     begin
          if (Element.tagName = 'program') and
             (LoadAttr( Element, 'type' ) = ProgramType ) then
          begin
               Item := TProgram.Create;
               Utils.Add( Item );
               Utility_LoadFromXML( Item, Element );
          end;
          Element := findNextSiblingElement( Element );
     end;
end;

procedure Frame_LoadFromXML( Frame : TFrame; AElement : TdomElement );
var el : TdomElement;
begin
     if AElement <> nil then
       Frame.DomElement := AElement;

     with Frame do
     begin
          Name.Caption := LoadAttr( DomElement, 'itemid' );
          if LoadAttr( DomElement, 'type' ) = 'IC' then
            InitProgram( Name.Caption, {UtilityBaseOptions}ICBaseOptions, Frame, 'frame', false )
          else
            InitFrame( Name.Caption, Frame );
     end;

     Program_LoadFromXML( Frame );
     Options_LoadFromXML( Frame, Frame.DomElement );

     el := findFirstChildElement( Frame.DomElement );
     while Assigned( el ) do
     begin
          if el.tagName = 'loaded-programs' then
          begin
               if Frame._Type  = 'IC' then
                 LoadedUtils_LoadFromXML( Frame.LoadedUtilities, el, 'IC' )
               else
                 LoadedUtils_LoadFromXML( Frame.LoadedUtilities, el, 'utility' );
//               el.parentNode.removeChild( el );
//               break;
          end else
          if el.tagName = 'core' then
          begin
               with Frame do
               begin
                    LoadAttr( el, 'Bod', Frame.CoreProperties[Bod].Data );
                    LoadAttr( el, 'Evasion', Frame.CoreProperties[Evasion].Data );
                    LoadAttr( el, 'Masking', Frame.CoreProperties[Masking].Data );
                    LoadAttr( el, 'Sensor', Frame.CoreProperties[Sensor].Data );

                    if Multiplier <> 3 then // Smart/Agent
                    begin
                         LoadAttr( el, 'InitBonus', Frame.CoreProperties[InitBonus].Data );
                         LoadAttr( el, 'Pilot', Frame.CoreProperties[Pilot].Data );
                    end;
               end;
          end;
          el := findNextSiblingElement( el );
     end;
end;

procedure Frame_SaveToXML( Doc : TdomDocument; Frame : TFrame );
var i : integer;
    El : TdomElement;
    LoadedCost : integer;
    LoadedSize : integer;
begin
     Program_SaveToXML( Doc, TProgram(Frame) );

     if Frame.LoadedUtilities.Count > 0 then
     begin
          El := ReturnElement( Frame.DomElement, 'loaded-programs' );

          LoadedCost := 0;
          LoadedSize := 0;
          for i := 0 to Frame.LoadedUtilities.Count-1 do
          begin
               Program_SaveToXML( Doc, TProgram(Frame.LoadedUtilities[i]) );
               with TProgram(Frame.LoadedUtilities[i]) do
               begin
                    if not( Assigned(DomElement) and
                            Assigned(DomElement.ParentNode) ) then
                      El.appendChild( DomElement );
                    inc( LoadedCost, Cost.Value );
                    inc( LoadedSize, Actual_Size.Value );
               end;
          end;
          Attr( El, 'cost', LoadedCost );
          Attr( El, 'Size', LoadedSize );
     end;

     if Frame._Type = 'frame' then
     begin
          el := ReturnElement( Frame.DomElement, 'core' );
          with Frame do
          begin
               Attr( el, 'Bod', Frame.CoreProperties[Bod].Data );
               Attr( el, 'Evasion', Frame.CoreProperties[Evasion].Data );
               Attr( el, 'Masking', Frame.CoreProperties[Masking].Data );
               Attr( el, 'Sensor', Frame.CoreProperties[Sensor].Data );

               if Multiplier <> 3 then // Smart, Agent
               begin
                    Attr( el, 'InitBonus', Frame.CoreProperties[InitBonus].Data );
                    Attr( el, 'Pilot', Frame.CoreProperties[Pilot].Data );
               end;
          end;
     end;
end;

procedure InitFrame( AName : string; Frame : TFrame );
var i : integer;
begin
     for i := 0 to High(Frames) do
       if Frames[i].Name = AName then
       begin
            InitFrame( i, Frame );
            exit;
       end;
end;

procedure InitFrame( Index : integer; Frame : TFrame );
var i : integer;
begin
     InitProgram( @Frames, Index, FrameBaseOptions, TProgram(Frame), 'frame' );

     with Frame do
     begin
          SetLength( CoreProperties, 4 + 2*Integer(Multiplier <> 3) );

          CoreProperties[Bod].Name := 'Bod';
          CoreProperties[Evasion].Name := 'Evasion';
          CoreProperties[Sensor].Name := 'Sensor';
          CoreProperties[Masking].Name := 'Masking';

          for i := Bod to High(CoreProperties) do
            with CoreProperties[i] do
            begin
                 Data := 0;
                 DataType := varInteger;
                 MinValue := 0;
                 MaxValue := MaxInt;
            end;

          if Multiplier <> 3 then // Smart/Agent
          begin
               with CoreProperties[InitBonus] do
               begin
                    Name := 'Initiative Bonus';
                    MaxValue := 3 + Integer(Multiplier=10);  // +3D6 for Smart, +4D6 for Agents
               end;

               with CoreProperties[Pilot] do
               begin
                    Name := 'Pilot';
                    Data := 1;
                    MinValue := 1;
               end;
          end;
     end;
end;

procedure CalculateLoadedSoftware( Frame : TFrame );
var i, FSize : integer;
       FCost : integer;
begin
     FSize := 0;
     FCost := 0;
     with Frame do
       for i := 0 to LoadedUtilities.Count-1 do
       begin
            inc( FSize, TProgram(LoadedUtilities[i]).Actual_Size.Value );
            inc( FCost, TProgram(LoadedUtilities[i]).Cost.Value );
       end;
     Frame.Actual_Size.Value := Frame.Actual_Size.Value + FSize;
     Frame.Cost.Value := Frame.Cost.Value + FCost;
end;

procedure CalculateFrame( Frame : TFrame );
begin
     CalculateProgram( TProgram(Frame) );
     CalculateLoadedSoftware( Frame );
end;

function  FreePersonaPoints( Frame : TFrame ) : integer;
var d : integer;
begin
     with Frame do
     begin
          d := CoreProperties[Bod].Data + CoreProperties[Evasion].Data + CoreProperties[Masking].Data + CoreProperties[Sensor].Data;
          if Frame.Multiplier = 10 then
            // Agents
            Result := 2*Frame.Actual_Rating.Value - d
          else
            Result := Frame.Actual_Rating.Value - d;
     end;
end;

function FreeConstructPoints( Construct : TFrame ) : integer;
var i, d : integer;
begin
     with Construct do
     begin
          d := 0;
          for i := 0 to LoadedUtilities.Count-1 do
          begin
               inc( d, TProgram(LoadedUtilities[i]).Actual_Rating.Value );
          end;

          Result := Actual_Rating.Value*2 - d;
     end;
end;

function FreeFramePoints( Frame : TFrame ) : integer;
var i, d : integer;
begin
     Result := 0;
     with Frame do
     begin
          d := 0;
          if Multiplier <> 3 then // Smart/Agent
          begin
               d := CoreProperties[InitBonus].Data*3;
               d := d + CoreProperties[Pilot].Data*2;
          end;
          
          for i := 0 to LoadedUtilities.Count-1 do
          begin
               inc( d, TProgram(LoadedUtilities[i]).Actual_Rating.Value );
          end;

          if Multiplier = 3 then
            Result := Actual_Rating.Value*2 - d
          else
          if Multiplier = 6 then
            Result := Actual_Rating.Value*4 - d
          else
          if Multiplier = 10 then
            Result := Actual_Rating.Value*6 - d;
     end;
end;

function ValidateFrame( Frame : TFrame ) : string;

  procedure AddError( s : string );
  begin
       Result := Result + s + #13#10;
  end;

var t : integer;
begin
     Result := '';
     with Frame do
     begin
          t := Actual_Rating.Value;
          if CoreProperties[Bod].Data > t then AddError( 'Bod > Core' );
          if CoreProperties[Evasion].Data > t then AddError( 'Evasion > Core' );
          if CoreProperties[Sensor].Data > t then AddError( 'Sensor > Core' );
          if CoreProperties[Masking].Data > t then AddError( 'Masking > Core' );
          if Multiplier = 10 then // Agent
            if CoreProperties[Pilot].Data > t then AddError( 'Pilot > Core' );

          t := CoreProperties[Bod].Data + CoreProperties[Evasion].Data + CoreProperties[Sensor].Data + CoreProperties[Masking].Data;
          case Multiplier of
            10: // Agent
              if t > Actual_Rating.Value*2 then AddError( 'Sum of Persona > Core x 2' );
          else
              if t > Actual_Rating.Value then AddError( 'Sum of Persona > Core' );
          end;
     end;
     if Result = '' then
       Result := SValid;
end;

// Returns True if it changed anything
function CorrectOptions( Prog : TProgram; Full : boolean = true ) : boolean;

  procedure CorrectOptionIndex( OptionIndex : integer );
  var i, j : integer;
  begin
       with Prog do
       if IsOptionInstalled( Prog, OptionIndex ) then
       begin
            for i := 0 to High(IncompatibleOptions) do
              if Options[OptionIndex] in IncompatibleOptions[i] then
              begin
                   for j := 0 to High(Options) do
                     if (Options[j] in IncompatibleOptions[i]) and IsOptionInstalled( Prog, j ) and (j <> OptionIndex) then
                     begin
                          UninstallOption( Prog, j );
                          Result := true;
                     end;
              end;
       end;
  end;

var i : integer;
begin
     Result := false;
     with Prog do
     begin
          // Validating option compatibility
          if Full then
            for i := 0 to High(Options) do
            begin
                 CorrectOptionIndex( i );
            end
          else
            if Editor.LastChanged <= High(Options) then
            CorrectOptionIndex( Editor.LastChanged );
     end;
end;

procedure CalculateProgram( Prog : TProgram );
var i, t : integer;
    AvailTime, AvailTgt : integer;
begin
     with Prog do
     begin
          // Actual rating is the one CCOC changes;
          // Design rating is Actual Rating affected by options.
          Design_Rating := Actual_Rating.Value;
          for i := 0 to High( Options ) do
          begin
               if not IsOptionInstalled( Prog, i ) then
                 Continue;

               t := ProgramOptions[ Prog.Options[i] ].Actual_Rat_Mod;
               if (t = Rat_Mod_Rating) or
                  (t = Rat_Mod_Rating*2) or
                  (t = Rat_Mod_Rating div 2) or
                  (t = -Rat_Mod_Rating) then
                  inc( Design_Rating, Ceil(t * Prog.Properties[i].Data / Rat_Mod_Rating) )
               else
                  inc( Design_Rating, t );
          end;

          if Design_Rating < 1 then
            Design_Rating := 1;

          Design_Size := Design_Rating*Design_Rating * Multiplier;
          Actual_Size.Value := Design_Size;

          for i := 0 to Length( Options )-1 do
          begin
               if not IsOptionInstalled( Prog, i ) then
                 Continue;

               t := ProgramOptions[ Prog.Options[i] ].Design_Siz_Mod;
               if t <> 0 then
                 inc( Design_Size, Design_Size * t div 100 );
               t := ProgramOptions[ Prog.Options[i] ].Actual_Siz_Mod;
               if t <> 0 then
                 Actual_Size.Value := Actual_Size.Value + Actual_Size.Value * t div 100
          end;

          case Design_Rating of
            1..3: begin Cost.Value := 100*Design_Size; AvailTgt := 2; AvailTime := 7;  Index.Value := 1; end;
            4..6: begin Cost.Value := 200*Design_Size; AvailTgt := 4; AvailTime := 7;  Index.Value := 1.5; end;
            7..9: begin Cost.Value := 500*Design_Size; AvailTgt := 8; AvailTime := 14; Index.Value := 2; end;
          else // >= 10
            Cost.Value := 1000*Design_Size; AvailTgt := 16; AvailTime := 30; Index.Value := 3;
          end;

          if (_type = 'IC') or
             ((_type = 'frame') and (Name.Caption = 'Agent')) then
          begin
               AvailTime := AvailTime * 2;
               AvailTgt := AvailTgt * 2;
          end;

          Availability.Text := Format( '%d/%d days', [AvailTgt, AvailTime] );

          case Properties[ High(Properties)-1 ].Data of
            1 {OCC} : Cost.Value := Cost.Value * 75 div 100;
            2 {Both}: Cost.Value := Cost.Value * 110 div 100;
          end;
     end;
end;

procedure InitProgram( AName : string; BaseOptions : TOptionGroup; Prog : TProgram; AType : string; Reset : boolean = true ); overload;
var i, j : integer;
begin
     for i := 0 to High( ProgramCats ) do
       for j := 0 to ProgramCatHighs[i] do
         if AName = ProgramCats[i, j].Name then
         begin
              InitProgram( ProgramCats[i], j, BaseOptions, Prog, AType, Reset );
              exit;
         end;

     // Load as if it were "Armor", which is a "flat", "generic" utiliy with no special attributes.
     // This is the default program for any unrecognized program
     InitProgram( @DefensiveUtilities, 0, BaseOptions, Prog, AType, Reset );
end;

procedure HandleSpecialOptions( i : integer; var ComboStrings : TStringDynArray );
begin
     case i of
       6:
         begin // Limit
              SetLength( ComboStrings, 6 );
              ComboStrings[0] := 'no';
              ComboStrings[1] := 'Frame';
              ComboStrings[2] := 'IC';
              ComboStrings[3] := 'Persona';
              ComboStrings[4] := 'SK';
              ComboStrings[5] := 'A.I.';
         end;
       19, 20:
         begin // Expert Offense/Defense
              SetLength( ComboStrings, 4 );
              ComboStrings[0] := 'no';
              ComboStrings[1] := '1';
              ComboStrings[2] := '2';
              ComboStrings[3] := '3';
         end;
       25:
         begin // Psychotropy
              SetLength( ComboStrings, 4 );
              ComboStrings[0] := 'Cyberphobia';
              ComboStrings[1] := 'Frenzy';
              ComboStrings[2] := 'Judas';
              ComboStrings[3] := 'Positive Conditioning';
         end;
     end;
end;

procedure InitProgram( Category : PProgramDescriptors; AIndex : integer; BaseOptions : TOptionGroup;
                       Prog : TProgram; AType : string;
                       Reset : boolean = true );
var i : integer;
    OptionNum : integer;
    ActualNum : integer;
begin
     with Prog do
     begin
          OptionNum := 0;
          ActualNum := 10;
          SetLength( Options, 10 );
          SetLength( Properties, 10 );
          for i := 0 to High( ProgramOptions ) do
          begin
               if (i in OptionGroups[Category^[AIndex].Avail_Options]) or (i in BaseOptions) then
               begin
                    inc( OptionNum );
                    if OptionNum = ActualNum then
                    begin
                         SetLength( Properties, ActualNum+4 );
                         SetLength( Options, ActualNum+4 );
                         inc( ActualNum, 4 );
                    end;

                    Options[OptionNum-1] := i;

                    with Properties[OptionNum-1] do
                    begin
                         Name := ProgramOptions[i].Name;
                         DataType := ProgramOptions[i].DataType;
                         case DataType of
                           varInteger: MinValue := 0;
                           varString:  New( PString(Data) );
                           varArray:   begin
                                            SetLength( ComboStrings, 2 );
                                            ComboStrings[0] := 'no';
                                            ComboStrings[1] := 'yes';
                                       end;
                         end;

                         HandleSpecialOptions( i, ComboStrings );
                    end;
               end;
          end;

          SetLength( Options, OptionNum );

          inc( OptionNum );
          SetLength( Properties, OptionNum );
          with Properties[OptionNum-1] do
          begin
               Name := 'Packaging';
               DataType := varArray;

               SetLength( ComboStrings, 3 );
               ComboStrings[0] := 'Source-code';
               ComboStrings[1] := 'OCC';
               ComboStrings[2] := 'Source + OCC';
          end;

          inc( OptionNum );
          SetLength( Properties, OptionNum );
          with Properties[OptionNum-1] do
          begin
               Name := 'Alias';
               DataType := varString;
               New( PString(Data) );
          end;
          
          if Reset then
          begin
               _Type := AType;
               Name.Caption := Category^[AIndex].Name;
               Actual_Rating.Value := 1;
               Actual_Size.Value := 0;
          end;
          Design_Rating := 0;
          Multiplier := Category^[AIndex].Multiplier;
     end;
end;

procedure DestroyProgram( Prog : TProgram );
var i : integer;
begin
     with Prog do
     begin
          for i := 0 to Length( Properties )-1 do
          begin
               if Properties[i].DataType = varString then
                 Dispose( PString(Properties[i].Data) )
               else
               if Properties[i].DataType = varArray  then
                 Finalize( Properties[i].ComboStrings );
          end;
     end;
     Finalize( Prog.Options );
     Finalize( Prog.Properties );
end;

{ TUtilityItem }

constructor TProgram.Create;
begin
     Name := TFlatLabel.Create( nil );
     Actual_Size := TFlatEditN.Create( nil );
     Actual_Rating := TFlatEditN.Create( nil );
     Cost := TFlatEditN.Create( nil );
     Availability := TFlatEdit.Create( nil );
     Legality := TFlatEdit.Create( nil );
     Index := TFlatEditF.Create( nil );
     Remove := TFlatButton.Create( nil );
     Remove.FCaption := 'X';
     More   := TFlatButton.Create( nil );
     More.Visible := false;

     Cost.FMaxValue := MaxInt;
     Actual_Size.FMaxValue := MaxInt;

     Actual_Rating.FOnChange := Recalculate;
     Actual_Rating.FMinValue := 1;
end;

destructor TProgram.Destroy;
begin
     Name.Free;
     Actual_Size.Free;
     Actual_Rating.Free;
     Cost.Free;
     Availability.Free;
     Legality.Free;
     Index.Free;
     Remove.Free;
     More.Free;

     DestroyProgram( Self );
     inherited;
end;

procedure TProgram.Recalculate(Sender: TObject);
begin
     Recalculate;
end;

procedure TProgram.OnEditorClose;
begin
     Editor := nil;
end;

procedure TProgram.Recalculate;
var b : boolean;
begin
     b := Editor = nil;
     if CorrectOptions( Self, b ) and not b then
     begin
          Editor.RefreshData;
     end;
     CalculateProgram( Self );
end;

{ TFrame }

constructor TFrame.Create;
begin
     inherited;
     LoadedUtilities := TObjectList.Create;
end;

destructor TFrame.Destroy;
begin
     LoadedUtilities.Free;
     inherited;
end;

end.
