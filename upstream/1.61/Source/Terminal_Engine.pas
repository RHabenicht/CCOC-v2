unit Terminal_Engine;

interface

uses XML_Support, SysUtils, ccoc_consts, ccoc_types, ccoc_routines;

type
  ///////////////////////
  TCyberterminal = record
    MPCP,
    Bod,
    Evasion,
    Sensor,
    Masking,
    ASIST,
    IO,
    Hardening,
    ICCM,
    R_Filter,
    R_Increase,
    RAS,
    A_Memory,
    S_Memory,
    Matrix_Int,
    FUPs,
    Cell_Int,
    Laser_Int,
    Microwave_Int,
    Radio_Int,
    Satellite_Int,
    Maser_Int,
    Signal_Amp,
    Icon : TRatingPrice;

    SASS,
    R_Filter_Metaphor,
    R_Filter_User,
    Name : string;

    Cost : integer;
  end;

  //////////////////////////////
  TCranialCyberterminal = record
    MPCP,
    Bod,
    Evasion,
    Sensor,
    Masking,
    ASIST,
    IO,

    Hardening,
    ICCM,
    R_Filter,
    R_Increase,

    A_Memory,

    ExternalJackpoint,

    Icon : TRatingPriceEssence;

    SASS,
    R_Filter_Metaphor,
    R_Filter_User,
    Name : string;

    Cost : integer;
    Essence : extended;
  end;

  PCranialCyberterminal = ^TCranialCyberterminal;
  PCyberterminal = ^TCyberterminal;

// Cyberterminals
procedure ResetCyberterminal( var Cyberterminal : TCyberterminal );
procedure Calculate_Cyberterminal( var Cyberterminal : TCyberterminal );
procedure Cyberterminal2XML( var Cyberterminal : TCyberterminal; Element : TdomElement; Doc : TdomDocument );
procedure DOM2Cyberterminal( var Cyberterminal : TCyberterminal; Element : TdomElement );
function  ValidateTerminal( var Cyberterminal : TCyberterminal ) : string; overload;

// Cranial - Cyberterminals
procedure ResetCC( var CC : TCranialCyberterminal );
procedure Calculate_CC( var CC : TCranialCyberterminal );
function CC2XML( var CC : TCranialCyberterminal; Element : TdomElement; Doc : TdomDocument ) : widestring;
procedure DOM2CC( var CC : TCranialCyberterminal; Element : TdomElement );
function  ValidateCC( var CC : TCranialCyberterminal ) : string; overload;

procedure CC2Deck( var CC : TCranialCyberterminal; out Deck : TCyberterminal );

implementation

uses Windows;

function  ValidateCC( var CC : TCranialCyberterminal ) : string; overload;

  procedure AddError( s : string );
  begin
       Result := Result + s + #13#10;
  end;

begin
     Result := '';
     with CC do
     begin
          if Bod.Rating > MPCP.Rating then AddError( 'Bod > MPCP' );
          if Evasion.Rating > MPCP.Rating then AddError( 'Evasion > MPCP' );
          if Masking.Rating > MPCP.Rating then AddError( 'Masking > MPCP' );
          if Sensor.Rating > MPCP.Rating  then AddError( 'Sensor > MPCP' );
          if Bod.Rating + Evasion.Rating + Masking.Rating + Sensor.Rating > MPCP.Rating * 3 then
            AddError( 'B+E+M+S > MPCP x 3' );
          if Icon.Rating > MPCP.Rating then AddError( 'Icon > MPCP' );
          if IO.Rating mod 10 <> 0 then AddError( 'I/O must be built in multiples of 10' );
          if IO.Rating > MPCP.Rating * 100 then AddError( 'I/O > MPCP x 100' );
          if R_Increase.Rating > MPCP.Rating div 4 then AddError( 'Response Increase > MPCP / 4' );
     end;
     if Result = '' then
       Result := SValid;
end;

function  ValidateTerminal( var Cyberterminal : TCyberterminal ) : string; overload;

  procedure AddError( s : string );
  begin
       Result := Result + s + #13#10;
  end;

begin
     Result := '';
     with Cyberterminal do
     begin
          if Bod.Rating > MPCP.Rating then AddError( 'Bod > MPCP' );
          if Evasion.Rating > MPCP.Rating then AddError( 'Evasion > MPCP' );
          if Masking.Rating > MPCP.Rating then AddError( 'Masking > MPCP' );
          if Sensor.Rating > MPCP.Rating  then AddError( 'Sensor > MPCP' );
          if Bod.Rating + Evasion.Rating + Masking.Rating + Sensor.Rating > MPCP.Rating * 3 then
            AddError( 'B+E+M+S > MPCP x 3' );
          if Icon.Rating > MPCP.Rating then AddError( 'Icon > MPCP' );
          if IO.Rating mod 10 <> 0 then AddError( 'I/O must be built in multiples of 10' );
          if IO.Rating > MPCP.Rating * 100 then AddError( 'I/O > MPCP x 100' );
          if R_Increase.Rating > MPCP.Rating div 4 then AddError( 'Response Increase > MPCP / 4' );
          if FUPs.Rating > MPCP.Rating then AddError( 'Additional FUPs > MPCP' );
     end;
     if Result = '' then
       Result := SValid;
end;

function IconCost( Rating : integer ) : integer;
begin
     // Software
     Result := Rating * Rating * 2;
     case Rating of
       1..3: Result := 100 * Result;
       4..6: Result := 200 * Result;
       7..9: Result := 500 * Result;
       10:   Result := 1000 * Result;
     end;
     Result := Result * 110 div 100;  // Add 10% if already burnt into OCC

     // Installation
     Result := Result + (35 * Rating*Rating);
end;

function GetSoftMult( MPCP : integer ) : integer;
begin
     if MPCP < 2 then Result := 10 else
     if MPCP < 3 then Result := 20 else
     if MPCP < 4 then Result := 60 else
     if MPCP < 5 then Result := 65 else
     if MPCP < 6 then Result := 70 else
     if MPCP < 7 then Result := 90 else
     if MPCP < 8 then Result := 100 else
     if MPCP < 9 then Result := 110 else
     if MPCP < 10 then Result := 120 else
       Result := 140;
end;

function Calc_Shortcut( ARating, AMult, MPCP : integer ) : integer;
begin
     if ARating = 0 then
       Result := 0
     else
       Result := (MPCP * MPCP) * (AMult + ARating*GetSoftMult(MPCP) );
end;

procedure Calculate_Cyberterminal( var Cyberterminal : TCyberterminal );
var i : integer;
begin
     with Cyberterminal do
     begin
          i := MPCP.Rating;
          MPCP.Cost := Calc_Shortcut( MPCP.Rating, 8, i );
          Bod.Cost := Calc_Shortcut( Bod.Rating, 1, i );
          Sensor.Cost := Calc_Shortcut( Sensor.Rating, 1, i );
          Masking.Cost := Calc_Shortcut( Masking.Rating, 2+integer(SASS<>''), i );
          Evasion.Cost := Calc_Shortcut( Evasion.Rating, 2, i );
          Icon.Cost := IconCost( Icon.Rating );

          if ASIST.Rating = 0 then
            ASIST.Cost := Calc_Shortcut( MPCP.Rating div 2, 1, i )
          else
            ASIST.Cost := Calc_Shortcut( MPCP.Rating, 2, i );

          Hardening.Cost := Calc_Shortcut( Hardening.Rating, 8, i );

          if ICCM.Rating = 0 then
            ICCM.Cost := 0
          else
            ICCM.Cost := Calc_Shortcut( 8, 4, i );

          R_Filter.Cost := R_Filter.Rating * Calc_Shortcut( MPCP.Rating, 8, i );
          if R_Increase.Rating = 0 then
            R_Increase.Cost := 0
          else
            R_Increase.Cost := Calc_Shortcut( MPCP.Rating, R_Increase.Rating * 2, i );

          A_Memory.Cost := Round( 7.5 * A_Memory.Rating );
          IO.Cost := 35 * IO.Rating;
          Maser_Int.Cost := Maser_Int.Rating * 3000;
          Matrix_Int.Cost := Matrix_Int.Rating * 35;
          FUPs.Cost := FUPs.Rating * 235;
          RAS.Cost := RAS.Rating * (35 * MPCP.Rating + 1000);
          if Signal_Amp.Rating = 0 then
            Signal_Amp.Cost := 0
          else
            Signal_Amp.Cost := 35;
          S_Memory.Cost := 6 * S_Memory.Rating;
          Cell_Int.Cost := 35 * Cell_Int.Rating*Cell_Int.Rating{ + (Cell_Int.Rating*500)};
          Laser_Int.Cost := Laser_Int.Rating * 560;
          Microwave_Int.Cost := Microwave_Int.Rating * 560;
          Radio_Int.Cost := 35 * Radio_Int.Rating*Radio_Int.Rating{ + (Radio_Int.Rating*250)};
          Satellite_Int.Cost := 35 * Satellite_Int.Rating*Satellite_Int.Rating;
{          if Satellite_Int.Rating = 0 then
            Satellite_Int.Cost := 0
          else
            Satellite_Int.Cost := 560;}

          Cost := 0;
          for i := 0 to 23 do
            inc( Cost, PInteger(integer(@Cyberterminal)+i*8+4)^ );
     end;
end;

procedure Shortcut( Name : string; RatingPrice : TRatingPrice );
var el : TdomElement;
begin
     if RatingPrice.Rating = 0 then
     begin
          DeleteElement( EditedElement, Name );
     end else
     begin
          el := ReturnElement( EditedElement, Name );
          Attr( el, 'cost', RatingPrice.Cost );
          Attr( el, 'rating', RatingPrice.Rating );
     end;
end;

function ShortcutCombo( Name : string; RatingPrice : TRatingPrice; Combo : array of string ) : string;
var el : TdomElement;
begin
     if RatingPrice.Rating = 0 then
     begin
          DeleteElement( EditedElement, Name );
     end else
     begin
          el := ReturnElement( EditedElement, Name );
          Attr( el, 'cost', RatingPrice.Cost );
          Attr( el, 'rating', Combo[RatingPrice.Rating], Combo[0] );
     end;
end;

function ShortcutCombo2( Name : string; RatingPrice : TRatingPrice ) : string;
var el : TdomElement;
begin
     if RatingPrice.Rating = 0 then
     begin
          DeleteElement( EditedElement, Name );
     end else
     begin
          el := ReturnElement( EditedElement, Name );
          Attr( el, 'cost', RatingPrice.Cost );
     end;
end;

function ShortcutMasking( Masking : TRatingPrice; SASS : string ) : string;
var el : TdomElement;
begin
     if Masking.Rating = 0 then
     begin
          DeleteElement( EditedElement, 'masking' );
     end else
     begin
          el := ReturnElement( EditedElement, 'masking' );
          Attr( el, 'cost', Masking.Cost );
          Attr( el, 'SASS', SASS );
          Attr( el, 'rating', Masking.Rating );
     end;
end;

function ShortcutCombo2RFilter( R_Filter : TRatingPrice; Metaphor, User : string ) : string;
var el : TdomElement;
begin
     if R_Filter.Rating = 0 then
     begin
          DeleteElement( EditedElement, 'reality_filter' );
     end else
     begin
          el := ReturnElement( EditedElement, 'reality_filter' );
          Attr( el, 'cost', R_Filter.Cost );
          Attr( el, 'metaphor', Metaphor );
          Attr( el, 'user', User );
     end;
end;

function ShortcutASIST( ASIST : TRatingPrice ) : string;
var el : TdomElement;
const Strings : array[0..1] of string = ( 'Cold', 'Hot' );
begin
     if (ASIST.Rating = 0) and (ASIST.Cost = 0) then
     begin
          DeleteElement( EditedElement, 'ASIST' );
     end else
     begin
          el := ReturnElement( EditedElement, 'ASIST' );
          Attr( el, 'cost', ASIST.Cost );
          Attr( el, 'rating', Strings[ASIST.Rating] );
     end;
end;

procedure Cyberterminal2XML( var Cyberterminal : TCyberterminal; Element : TdomElement; Doc : TdomDocument );
begin
     EditedElement := Element;
     EditedDoc := Doc;
     with Cyberterminal, Element do
     begin
          Attr( EditedElement, 'name', Name );
          Attr( EditedElement, 'cost', Cost );

          Shortcut( 'mpcp', MPCP );
          Shortcut( 'bod', Bod );
          Shortcut( 'evasion', Evasion );
          Shortcut( 'sensor', Sensor );
          ShortcutMasking( Masking, SASS );

          Shortcut( 'icon', Icon );
          ShortcutASIST( ASIST );
          Shortcut( 'IO_speed', IO );
          Shortcut( 'hardening', Hardening );
          ShortcutCombo2( 'ICCM', ICCM );
          ShortcutCombo2RFilter( R_Filter, R_Filter_Metaphor, R_Filter_User );

          Shortcut( 'response_increase', R_Increase );
          ShortcutCombo2( 'RAS_override', RAS );
          Shortcut( 'active_memory', A_Memory );
          Shortcut( 'storage_memory', S_Memory );
          ShortcutCombo2( 'matrix_interface', Matrix_Int );
          Shortcut( 'additional_FUPs', FUPs );
          Shortcut( 'cellular_interface', Cell_Int );
          ShortcutCombo2( 'laser_interface', Laser_Int );
          ShortcutCombo2( 'microwave_interface', Microwave_Int );
          Shortcut( 'radio_interface', Radio_Int );
          Shortcut( 'satellite_interface', Satellite_Int );
          ShortcutCombo2( 'maser_interface', Maser_Int );
          Shortcut( 'signal_amplifier', Signal_Amp );
          // Legality of 4P-S is implied
     end;
end;

procedure ResetCyberterminal( var Cyberterminal : TCyberterminal );
begin
     Finalize( Cyberterminal );
     FillChar( Cyberterminal, SizeOf(Cyberterminal), 0 );
     Cyberterminal.Name := 'Untitled';
end;

function Parsing_Shortcut( Node : TdomNode; Name : string; var Rating : integer ) : boolean;
begin
     Result := Node.nodeName = Name;
     if Result then
     begin
          LoadAttr( (Node as TdomElement), 'rating', Rating );
     end;
end;

function Parsing_Shortcut_Masking( Node : TdomNode; var Rating : integer; var SASS : string  ) : boolean;
var ws : widestring;
begin
     Result := Parsing_Shortcut( Node, 'masking', Rating );
     if Result then
     begin
          LoadAttr( (Node as TdomElement), 'SASS', ws );
          SASS := ws;
     end;
end;

function Parsing_Shortcut_Combo( Node : TdomNode; Name : string; var Rating : integer; Combo : array of string ) : boolean;
var i : integer;
    s : widestring;
begin
     Result := Node.nodeName = Name;
     if Result then
     begin
          Rating := 1;  // Makes sure that things like "Matrix Interface", which
                        // don't have a "value" other than that they exist in the XML,
                        // are considered installed once their tag is found.

          if (Length(Combo) = 1) and (Combo[0]='') then
            exit;

          LoadAttr( (Node as TdomElement), 'rating', s );
          for i := 0 to Length( Combo )-1 do
            if Combo[i] = s then
            begin
                 Rating := i;
                 exit;
            end;
     end;
end;

procedure Parsing_Shortcut_RFilter( Node : TdomNode; var Rating : integer; var Metaphor, User : string );
begin
     if Node.nodeName = 'reality_filter' then
     begin
          Rating := 1;
          LoadAttr( (Node as TdomElement), 'metaphor', Metaphor );
          LoadAttr( (Node as TdomElement), 'user', User );
     end;
end;

// Assumes the Cyberterminal is empty
procedure DOM2Cyberterminal( var Cyberterminal : TCyberterminal; Element : TdomElement );
var TempNode : TdomNode;
begin
     if Element.tagName <> 'cyberterminal' then
       raise EParsingException.CreateResFmt( @SNotParsable, ['cyberterminal'] );

     with Cyberterminal do
     begin
          LoadAttr( Element, 'name', Name );

          TempNode := Element.firstChild;
          while Assigned(TempNode) do
          begin
               if IsElement(TempNode) then
               begin
                    if not Parsing_Shortcut( TempNode, 'mpcp', MPCP.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'bod', Bod.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'evasion', Evasion.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'sensor', Sensor.Rating ) then
                    if not Parsing_Shortcut_Masking( TempNode, Masking.Rating, SASS ) then
                    if not Parsing_Shortcut( TempNode, 'icon', Icon.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'IO_speed', IO.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'hardening', Hardening.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'response_increase', R_Increase.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'active_memory', A_Memory.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'storage_memory', S_Memory.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'additional_FUPs', FUPs.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'cellular_interface', Cell_Int.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'radio_interface', Radio_Int.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'satellite_interface', Satellite_Int.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'signal_amplifier', Signal_Amp.Rating ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'ASIST', ASIST.Rating, ['Cold', 'Hot'] ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'ICCM', ICCM.Rating, [''] ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'RAS_override', RAS.Rating, [''] ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'matrix_interface', Matrix_Int.Rating, [''] ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'laser_interface', Laser_Int.Rating, [''] ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'microwave_interface', Microwave_Int.Rating, [''] ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'maser_interface', Maser_Int.Rating, [''] ) then
                           Parsing_Shortcut_RFilter( TempNode, R_Filter.Rating, R_Filter_Metaphor, R_Filter_User );


               end;
               TempNode := TempNode.nextSibling;
          end;
     end;
end;

procedure ResetCC( var CC : TCranialCyberterminal );
begin
     Finalize( CC );
     FillChar( CC, SizeOf(CC), 0 );
     CC.Name := 'Untitled';
end;

procedure Calculate_CC( var CC : TCranialCyberterminal );
var i : integer;
begin
     with CC do
     begin
          i := MPCP.Rating;
          MPCP.Cost := Calc_Shortcut( MPCP.Rating, 8, i ) * 12 div 10;
          MPCP.Essence := MPCP.Rating / 10;
          Bod.Cost := Calc_Shortcut( Bod.Rating, 1, i ) * 12 div 10;
          Bod.Essence := integer(Bod.Rating > 0) * 0.2;
          Sensor.Cost := Calc_Shortcut( Sensor.Rating, 1, i ) * 12 div 10;
          Sensor.Essence := integer(Sensor.Rating > 0) * 0.2;
          Masking.Cost := Calc_Shortcut( Masking.Rating, 2+integer(SASS<>''), i ) * 12 div 10;
          Masking.Essence := integer(Masking.Rating > 0) * 0.2;
          Evasion.Cost := Calc_Shortcut( Evasion.Rating, 2, i ) * 12 div 10;
          Evasion.Essence := integer(Evasion.Rating > 0) * 0.2;
          Icon.Cost := IconCost( Icon.Rating );
          Icon.Essence := integer(Icon.Rating > 0) * 0.1;

          if ASIST.Rating = 0 then
            ASIST.Cost := Calc_Shortcut( MPCP.Rating div 2, 1, i )
          else
            ASIST.Cost := Calc_Shortcut( MPCP.Rating, 2, i ) * 12 div 10;
          ASIST.Essence := 0.2 * ASIST.Rating;

          Hardening.Cost := Calc_Shortcut( Hardening.Rating, 8, i ) * 12 div 10;
          Hardening.Essence := Hardening.Rating / 10;

          if ICCM.Rating = 0 then
          begin
               ICCM.Cost := 0;
               ICCM.Essence := 0;
          end else
          begin
               ICCM.Cost := Calc_Shortcut( 8, 4, i ) * 12 div 10;
               ICCM.Essence := 0.2;
          end;

          R_Filter.Cost := R_Filter.Rating * Calc_Shortcut( MPCP.Rating, 8, i ) * 12 div 10;
          R_Filter.Essence := integer(R_Filter.Rating > 0) * 0.2;
          if R_Increase.Rating = 0 then
          begin
               R_Increase.Cost := 0;
               R_Increase.Essence := 0;
          end else
          begin
               R_Increase.Cost := Calc_Shortcut( MPCP.Rating, R_Increase.Rating * 2, i ) * 12 div 10;
               R_Increase.Essence := 0;
          end;

          A_Memory.Cost := 200 * A_Memory.Rating;
          A_Memory.Essence := A_Memory.Rating / 1000;
          IO.Cost := 35 * IO.Rating * 12 div 10;
          IO.Essence := integer(IO.Rating > 0) * 0.1;
          ExternalJackpoint.Cost := ExternalJackpoint.Rating * 500;
          ExternalJackpoint.Essence := ExternalJackpoint.Rating * 0.1;

          Cost := 0;
          Essence := 0;
          for i := 0 to 13 do
          begin
               inc( Cost, PInteger(integer(@CC)+i*SizeOf(TRatingPriceEssence)+4)^ );
               Essence := Essence + PExtended(integer(@CC)+i*SizeOf(TRatingPriceEssence)+8)^;
          end;
     end;
end;

procedure Shortcut_CC( Name : string; RatingPriceEssence : TRatingPriceEssence );
var el : TdomElement;
begin
     if RatingPriceEssence.Rating = 0 then
       exit;

     el := ReturnElement( EditedElement, Name );
     Attr( el, 'cost', RatingPriceEssence.Cost );
     Attr( el, 'essence', RatingPriceEssence.Essence );
     Attr( el, 'rating', RatingPriceEssence.Rating );
end;

function ShortcutCombo_CC( Name : string; RatingPriceEssence : TRatingPriceEssence; Combo : array of string ) : string;
var el : TdomElement;
begin
     if RatingPriceEssence.Rating = 0 then
       exit;

     el := ReturnElement( EditedElement, Name );
     Attr( el, 'cost', RatingPriceEssence.Cost );
     Attr( el, 'essence', RatingPriceEssence.Essence );
     Attr( el, 'rating', RatingPriceEssence.Rating );
end;

function ShortcutCombo2_CC( Name : string; RatingPriceEssence : TRatingPriceEssence ) : string;
var el : TdomElement;
begin
     if RatingPriceEssence.Rating = 0 then
       exit;

     el := ReturnElement( EditedElement, Name );
     Attr( el, 'cost', RatingPriceEssence.Cost );
     Attr( el, 'essence', RatingPriceEssence.Essence );
end;

function ShortcutMasking_CC( Masking : TRatingPriceEssence; SASS : string ) : string;
var el : TdomElement;
begin
     if Masking.Rating = 0 then
       exit;

     el := ReturnElement( EditedElement, 'masking' );
     Attr( el, 'cost', Masking.Cost );
     Attr( el, 'essence', Masking.Essence );
     Attr( el, 'SASS', SASS );
     Attr( el, 'rating', Masking.Rating );
end;

function ShortcutCombo2RFilter_CC( R_Filter : TRatingPriceEssence; Metaphor, User : string ) : string;
var el : TdomElement;
begin
     if R_Filter.Rating = 0 then
       exit;

     el := ReturnElement( EditedElement, 'reality_filter' );
     Attr( el, 'cost', R_Filter.Cost );
     Attr( el, 'essence', R_Filter.Essence );
     Attr( el, 'metaphor', Metaphor );
     Attr( el, 'user', User );
end;

function ShortcutASIST_CC( ASIST : TRatingPriceEssence ) : string;
var el : TdomElement;
const Strings : array[0..1] of string = ( 'Cold', 'Hot' );
begin
     if (ASIST.Rating = 0) and (ASIST.Cost = 0) and (ASIST.Essence = 0) then
       exit;

     el := ReturnElement( EditedElement, 'ASIST' );
     Attr( el, 'cost', ASIST.Cost );
     Attr( el, 'essence', ASIST.Essence );
     Attr( el, 'rating', Strings[ASIST.Rating] );
end;

function CC2XML( var CC : TCranialCyberterminal; Element : TdomElement; Doc : TdomDocument ) : widestring;
begin
     EditedElement := Element;
     EditedDoc := Doc;
     with CC, Element do
     begin
          Attr( EditedElement, 'type', 'cranial' );
          Attr( EditedElement, 'name', Name );
          Attr( EditedElement, 'cost', Cost );
          Attr( EditedElement, 'essence', Essence );

          Shortcut_CC( 'mpcp', MPCP );
          Shortcut_CC( 'bod', Bod );
          Shortcut_CC( 'evasion', Evasion );
          Shortcut_CC( 'sensor', Sensor );
          ShortcutMasking_CC( Masking, SASS );
          Shortcut_CC( 'icon', Icon );
          ShortcutASIST_CC( ASIST );
          Shortcut_CC( 'IO_speed', IO );

          Shortcut_CC( 'hardening', Hardening );
          ShortcutCombo2_CC( 'ICCM', ICCM );
          ShortcutCombo2RFilter_CC( R_Filter, R_Filter_Metaphor, R_Filter_User );
          Shortcut_CC( 'response_increase', R_Increase );
          Shortcut_CC( 'active_memory', A_Memory );
          ShortcutCombo2_CC( 'external_jackpoint', ExternalJackpoint );
     end;
end;

procedure DOM2CC( var CC : TCranialCyberterminal; Element : TdomElement );
var TempNode : TdomNode;
begin
     if Element.tagName <> 'cyberterminal' then
       raise EParsingException.CreateResFmt( @SNotParsable, ['cyberterminal'] );

     with CC do
     begin
          LoadAttr( Element, 'name', Name );

          TempNode := Element.firstChild;
          while Assigned(TempNode) do
          begin
               if IsElement(TempNode) then
               begin
                    if not Parsing_Shortcut( TempNode, 'mpcp', MPCP.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'bod', Bod.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'evasion', Evasion.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'sensor', Sensor.Rating ) then
                    if not Parsing_Shortcut_Masking( TempNode, Masking.Rating, SASS ) then
                    if not Parsing_Shortcut( TempNode, 'icon', Icon.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'IO_speed', IO.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'hardening', Hardening.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'response_increase', R_Increase.Rating ) then
                    if not Parsing_Shortcut( TempNode, 'active_memory', A_Memory.Rating ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'ASIST', ASIST.Rating, ['Cold', 'Hot'] ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'ICCM', ICCM.Rating, [''] ) then
                    if not Parsing_Shortcut_Combo( TempNode, 'external_jackpoint', ExternalJackpoint.Rating, [''] ) then
                           Parsing_Shortcut_RFilter( TempNode, R_Filter.Rating, R_Filter_Metaphor, R_Filter_User );


               end;
               TempNode := TempNode.nextSibling;
          end;
     end;
end;

procedure CC2Deck( var CC : TCranialCyberterminal; out Deck : TCyberterminal );
begin
     FillChar( Deck, SizeOf(Deck), 0 );
     Deck.MPCP.Rating := CC.MPCP.Rating;
     Deck.Bod.Rating := CC.Bod.Rating;
     Deck.Evasion.Rating := CC.Evasion.Rating;
     Deck.Sensor.Rating := CC.Sensor.Rating;
     Deck.Masking.Rating := CC.Masking.Rating;
     Deck.ASIST.Rating := CC.ASIST.Rating;
     Deck.IO.Rating := CC.IO.Rating;
     Deck.Hardening.Rating := CC.Hardening.Rating;
     Deck.ICCM.Rating := CC.ICCM.Rating;
     Deck.R_Filter.Rating := CC.R_Filter.Rating;
     Deck.R_Increase.Rating := CC.R_Increase.Rating;
     Deck.A_Memory.Rating := CC.A_Memory.Rating;
     Deck.Icon.Rating := CC.Icon.Rating;
end;

end.
