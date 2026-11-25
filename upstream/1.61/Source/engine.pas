unit engine;

interface

uses XDOM_3_1, SysUtils, ccoc_consts, ccoc_types;

const
  NewLine = #13#10;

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

//function Calc_Software_Comp( Rating, Multiplier, MPCP : integer ) : integer;

// Cyberterminals
procedure ResetCyberterminal( var Cyberterminal : TCyberterminal );
procedure Calculate_Cyberterminal( var Cyberterminal : TCyberterminal );
function Cyberterminal2XML( var Cyberterminal : TCyberterminal; Indent : integer ) : string;
procedure DOM2Cyberterminal( var Cyberterminal : TCyberterminal; Element : TdomElement );

// Cranial - Cyberterminals
procedure ResetCC( var CC : TCranialCyberterminal );
procedure Calculate_CC( var CC : TCranialCyberterminal );
function CC2XML( var CC : TCranialCyberterminal; Indent : integer ) : string;
procedure DOM2CC( var CC : TCranialCyberterminal; Element : TdomElement );

function FormatCur (Num : integer) : string;

implementation

uses Windows;

function FormatCur (Num : integer) : string;
var temp,s : string;
    i : integer;
begin
     temp := IntToStr (Num);
     s := temp;
     if copy (temp, 0, 1) = '-' then i := 1 else i := 0;
     if length(temp) > 3+i then Insert (',', Temp, Length(s) - 2);
     if length(temp) > 7+i then Insert (',', Temp, Length(s) - 5);
     Result := temp;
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
          Masking.Cost := Calc_Shortcut( Masking.Rating, 2, i );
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
            Signal_Amp.Cost := Signal_Amp.Rating*250 + 35;
          S_Memory.Cost := 6 * S_Memory.Rating;
          Cell_Int.Cost := 35 * Cell_Int.Rating*Cell_Int.Rating + (Cell_Int.Rating*500);
          Laser_Int.Cost := Laser_Int.Rating * 3060;
          Microwave_Int.Cost := Microwave_Int.Rating * 5560;
          Radio_Int.Cost := 35 * Radio_Int.Rating*Radio_Int.Rating + (Radio_Int.Rating*250);
          if Satellite_Int.Rating = 0 then
            Satellite_Int.Cost := 0
          else
            Satellite_Int.Cost := 560 + Satellite_Int.Rating*1000;

          Cost := 0;
          for i := 0 to 23 do
            inc( Cost, PInteger(integer(@Cyberterminal)+i*8+4)^ );
     end;
end;

function Attr( Name, Value : string ) : string; overload;
begin
     if Value <> '' then
       Result := ' ' + Name + '="' + Value + '"';
end;

function Attr( Name : string; Value : integer; Default : integer = 0 ) : string; overload;
begin
     if Value <> Default then
       Result := ' ' + Name + '="' + IntToStr(Value) + '"';
end;

function Attr( Name : string; Value : extended; Default : extended = 0 ) : string; overload;
begin
     if Value <> Default then
       Result := ' ' + Name + '="' + FloatToStr(Value) + '"';
end;

function Shortcut( Name : string; RatingPrice : TRatingPrice; IgnoreEmpty : boolean = false; Indent : integer = 1 ) : string;
begin
     if IgnoreEmpty and (RatingPrice.Rating = 0) then
       exit;
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<' + Name + Attr('cost',RatingPrice.Cost) + '>' + IntToStr(RatingPrice.Rating) + '</' + Name + '>';
end;

function ShortcutCombo( Name : string; RatingPrice : TRatingPrice; Combo : array of string; IgnoreEmpty : boolean = true; Indent : integer = 1 ) : string;
begin
     if IgnoreEmpty and (RatingPrice.Rating = 0) then
       exit;
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<' + Name + Attr('cost',RatingPrice.Cost) + '>' + Combo[RatingPrice.Rating] + '</' + Name + '>';
end;

function ShortcutCombo2( Name : string; RatingPrice : TRatingPrice; IgnoreEmpty : boolean = true; Indent : integer = 1 ) : string;
begin
     if IgnoreEmpty and (RatingPrice.Rating = 0) then
       exit;
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<' + Name + Attr('cost',RatingPrice.Cost) + '/>';
end;

function ShortcutMasking( Masking : TRatingPrice; SASS : string; Indent : integer = 1 ) : string;
begin
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<masking' + Attr('cost',Masking.Cost) + Attr('SASS',SASS) + '>' + IntToStr(Masking.Rating) + '</masking>';
end;

function ShortcutCombo2RFilter( R_Filter : TRatingPrice; Metaphor, User : string; Indent : integer = 1 ) : string;
begin
     if R_Filter.Rating = 0 then
       exit;
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<reality_filter' + Attr('cost',R_Filter.Cost) + Attr('metaphor',Metaphor) + Attr('user',user) + '/>';
end;

function Cyberterminal2XML( var Cyberterminal : TCyberterminal; Indent : integer ) : string;
begin
     with Cyberterminal do
     begin
          Result := StringOfChar( ' ', Indent*3 ) +
                    '<cyberterminal' + Attr('name',Name) + Attr('cost',Cost) + '>' +
                    Shortcut( 'mpcp', MPCP, false, Indent+1 )+
                    Shortcut( 'bod', Bod, false, Indent+1 )+
                    Shortcut( 'evasion', Evasion, false, Indent+1 )+
                    Shortcut( 'sensor', Sensor, false, Indent+1 )+
                    ShortcutMasking( Masking, SASS, Indent+1 )+
                    Shortcut( 'icon', Icon, false, Indent+1 )+
                    ShortcutCombo( 'ASIST', ASIST, ['Cold','Hot'], false, Indent+1 )+
                    Shortcut( 'IO_speed', IO, false, Indent+1 )+

                    Shortcut( 'hardening', Hardening, true, Indent+1 )+
                    ShortcutCombo2( 'ICCM', ICCM, true, Indent+1 )+
                    ShortcutCombo2RFilter( R_Filter, R_Filter_Metaphor, R_Filter_User, Indent+1 )+
                    Shortcut( 'response_increase', R_Increase, true, Indent+1 )+
                    ShortcutCombo2( 'RAS_override', RAS, true, Indent+1 )+
                    Shortcut( 'active_memory', A_Memory, false, Indent+1 )+
                    Shortcut( 'storage_memory', S_Memory, true, Indent+1 )+
                    ShortcutCombo2( 'matrix_interface', Matrix_Int, true, Indent+1 )+
                    Shortcut( 'additional_FUPs', FUPs, true, Indent+1 )+
                    Shortcut( 'cellular_interface', Cell_Int, true, Indent+1 )+
                    ShortcutCombo2( 'laser_interface', Laser_Int, true, Indent+1 )+
                    ShortcutCombo2( 'microwave_interface', Microwave_Int, true, Indent+1 )+
                    Shortcut( 'radio_interface', Radio_Int, true, Indent+1 )+
                    Shortcut( 'satellite_interface', Satellite_Int, true, Indent+1 )+
                    ShortcutCombo2( 'maser_interface', Maser_Int, true, Indent+1 )+
                    Shortcut( 'signal_amplifier', Signal_Amp, true, Indent+1 )+
                    NewLine + StringOfChar( ' ', Indent*3 ) + '</cyberterminal>';
     end;
end;

procedure ResetCyberterminal( var Cyberterminal : TCyberterminal );
begin
     Finalize( Cyberterminal );
     FillChar( Cyberterminal, SizeOf(Cyberterminal), 0 );
end;

function Parsing_Shortcut( Node : TdomNode; Name : string; var Rating : integer ) : boolean;
var TempNode : TdomNode;
begin
     Result := Node.nodeName = Name;
     if Result then
     begin
          TempNode := Node.firstChild;
          while Assigned(TempNode) and (TempNode.nodeType <> ntText_Node) do
            TempNode := TempNode.nextSibling;
          if Assigned(TempNode) then
            Rating := StrToInt( TempNode.nodeValue );
     end;
end;

function Parsing_Shortcut_Masking( Node : TdomNode; var Rating : integer; var SASS : string  ) : boolean;
begin
     Result := Parsing_Shortcut( Node, 'masking', Rating );
     if Result then
        SASS := TdomElement(Node).getAttributeLiteralValue( 'SASS' );
end;

function Parsing_Shortcut_Combo( Node : TdomNode; Name : string; var Rating : integer; Combo : array of string ) : boolean;
var TempNode : TdomNode;
    i : integer;
    s : string;
begin
     Result := Node.nodeName = Name;
     if Result then
     begin
          Rating := 1;
          TempNode := Node.firstChild;
          while Assigned(TempNode) and (TempNode.nodeType <> ntText_Node) do
            TempNode := TempNode.nextSibling;
          if Assigned(TempNode) then
          begin
               s := TempNode.nodeValue;
               for i := 0 to Length( Combo )-1 do
                 if Combo[i] = s then
                 begin
                      Rating := i;
                      exit;
                 end;
          end;
     end;
end;

procedure Parsing_Shortcut_RFilter( Node : TdomNode; var Rating : integer; var Metaphor, User : string );
begin
     if Node.nodeName = 'reality_filter' then
     begin
          Rating := 1;
          Metaphor := TdomElement(Node).getAttributeLiteralValue( 'metaphor' );
          User := TdomElement(Node).getAttributeLiteralValue( 'user' );
     end;
end;

// Assumes the Cyberterminal is empty
procedure DOM2Cyberterminal( var Cyberterminal : TCyberterminal; Element : TdomElement );
var TempNode : TdomNode;
begin
     if Element.tagName <> 'cyberterminal' then
       raise EParsingException.CreateRes( @SNotCyberterminal );

     with Cyberterminal do
     begin
          Name := Element.getAttributeLiteralValue( 'name' );

          TempNode := Element.firstChild;
          while Assigned(TempNode) do
          begin
               if TempNode.nodeType = ntElement_Node then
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
          Masking.Cost := Calc_Shortcut( Masking.Rating, 2, i ) * 12 div 10;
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

function Shortcut_CC( Name : string; RatingPriceEssence : TRatingPriceEssence; IgnoreEmpty : boolean = false; Indent : integer = 1 ) : string;
begin
     if IgnoreEmpty and (RatingPriceEssence.Rating = 0) then
       exit;
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<' + Name + Attr('cost',RatingPriceEssence.Cost) + Attr('essence',RatingPriceEssence.Essence) + '>' + IntToStr(RatingPriceEssence.Rating) + '</' + Name + '>';
end;

function ShortcutCombo_CC( Name : string; RatingPriceEssence : TRatingPriceEssence; Combo : array of string; IgnoreEmpty : boolean = true; Indent : integer = 1 ) : string;
begin
     if IgnoreEmpty and (RatingPriceEssence.Rating = 0) then
       exit;
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<' + Name + Attr('cost',RatingPriceEssence.Cost) + Attr('essence',RatingPriceEssence.Essence) + '>' + Combo[RatingPriceEssence.Rating] + '</' + Name + '>';
end;

function ShortcutCombo2_CC( Name : string; RatingPriceEssence : TRatingPriceEssence; IgnoreEmpty : boolean = true; Indent : integer = 1 ) : string;
begin
     if IgnoreEmpty and (RatingPriceEssence.Rating = 0) then
       exit;
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<' + Name + Attr('cost',RatingPriceEssence.Cost) + Attr('essence',RatingPriceEssence.Essence) + '/>';
end;

function ShortcutMasking_CC( Masking : TRatingPriceEssence; SASS : string; Indent : integer = 1 ) : string;
begin
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<masking' + Attr('cost',Masking.Cost) + Attr('SASS',SASS) + Attr('essence',Masking.Essence) + '>' + IntToStr(Masking.Rating) + '</masking>';
end;

function ShortcutCombo2RFilter_CC( R_Filter : TRatingPriceEssence; Metaphor, User : string; Indent : integer = 1 ) : string;
begin
     if R_Filter.Rating = 0 then
       exit;
     Result := NewLine + StringOfChar( ' ', Indent*3 ) +
               '<reality_filter' + Attr('cost',R_Filter.Cost) + Attr('essence',R_Filter.Essence) + Attr('metaphor',Metaphor) + Attr('user',user) + '/>';
end;

function CC2XML( var CC : TCranialCyberterminal; Indent : integer ) : string;
begin
     with CC do
     begin
          Result := StringOfChar( ' ', Indent*3 ) +
                    '<cyberterminal' + Attr('name',Name) + Attr('cost',Cost) + Attr('essence',Essence) + '>' +
                      Shortcut_CC( 'mpcp', MPCP, false, Indent+1 )+
                      Shortcut_CC( 'bod', Bod, false, Indent+1 )+
                      Shortcut_CC( 'evasion', Evasion, false, Indent+1 )+
                      Shortcut_CC( 'sensor', Sensor, false, Indent+1 )+
                      ShortcutMasking_CC( Masking, SASS, Indent+1 )+
                      Shortcut_CC( 'icon', Icon, false, Indent+1 )+
                      ShortcutCombo_CC( 'ASIST', ASIST, ['Cold','Hot'], false, Indent+1 )+
                      Shortcut_CC( 'IO_speed', IO, false, Indent+1 )+

                      Shortcut_CC( 'hardening', Hardening, true, Indent+1 )+
                      ShortcutCombo2_CC( 'ICCM', ICCM, true, Indent+1 )+
                      ShortcutCombo2RFilter_CC( R_Filter, R_Filter_Metaphor, R_Filter_User, Indent+1 )+
                      Shortcut_CC( 'response_increase', R_Increase, true, Indent+1 )+
                      Shortcut_CC( 'active_memory', A_Memory, false, Indent+1 )+
                      ShortcutCombo2_CC( 'external_jackpoint', ExternalJackpoint, true, Indent+1 )+ 
                      NewLine + StringOfChar( ' ', Indent*3 ) + '</cyberterminal>';
     end;
end;

procedure DOM2CC( var CC : TCranialCyberterminal; Element : TdomElement );
var TempNode : TdomNode;
begin
     if Element.tagName <> 'cyberterminal' then
       raise EParsingException.CreateRes( @SNotCyberterminal );

     with CC do
     begin
          Name := Element.getAttributeLiteralValue( 'name' );

          TempNode := Element.firstChild;
          while Assigned(TempNode) do
          begin
               if TempNode.nodeType = ntElement_Node then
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

end.
