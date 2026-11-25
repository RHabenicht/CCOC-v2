unit ccoc_routines;

interface

{$I ccoc_includes.inc}

uses SysUtils, Types, XML_Support, ccoc_types, ccoc_consts{$IFDEF USE_MSXML}, Variants{$ENDIF};

function FormatCur (Num : integer) : string;
function DivUp( x, y : integer ) : integer;

procedure Attr( Element : TdomElement; Name : widestring; Value : widestring; Default : widestring = '' ); overload;
procedure Attr( Element : TdomElement; Name : widestring; Value : integer; Default : integer = 0 ); overload;
procedure Attr( Element : TdomElement; Name : widestring; Value : extended; Default : extended = 0 ); overload;
procedure LoadAttr( Element : TdomElement; Name : widestring; var Data : integer ); overload;
procedure LoadAttr( Element : TdomElement; Name : widestring; var Data : widestring ); overload;
procedure LoadAttr( Element : TdomElement; Name : widestring; var Data : string ); overload;
function  LoadAttr( Element : TdomElement; Name : widestring ) : widestring; overload;
function  findFirstChildElement( el : TdomElement ) : TdomElement;
function  findNextSiblingElement( el : TdomElement ) : TdomElement;
function  ReturnElement( Root : TdomElement; TagName : string ) : TdomElement;
function  ReturnTextNode( Root : TdomElement ) : TdomText;
procedure DeleteElement( Parent : TdomElement; Name : widestring );

function IndexOfString( s : string; Strings : array of string; NotFoundValue : integer = 0 ) : integer;
procedure ReplaceStr( var s : string; oldS, newS : string );

procedure TrackPopupForm( var p : TPoint; w, h : integer; Work, DontHide : TRect );

procedure SetSingleTest( var Tests : TTests; Skill : integer; BaseTgt : integer );
procedure AddTest( var Tests : TTests; Skill : integer; BaseTgt : integer );
procedure SetSingleTool( var Tools : TTools; Tool : integer; Rating : integer );
procedure AddTestStep( var Steps : TTestSteps; Name : string; Modifier : integer );
procedure StrToTimeUnit( var Time : TSRTime; var s : string );
function  StrToMicrotronicsTool( s : string ) : integer;
function  SumTestSteps( Steps : TTestSteps ) : integer;
function  ToolsToStr( Tools : TTools ) : string;
function  TestsToStr( Tests : TTests ) : string;
function  SRTimeToStr( Time : TSRTime ) : string;
procedure DuplicateTask( var Dest : TTask; Src : TTask );
function  GetRealizationTime( Units : TSRTimeUnit ) : TSRTime;
procedure FreeTask( var Task : TTask );

//function Evaluate( Exp : TExpression; MPCP, Rating : integer ) : integer;

var
  EditedElement : TdomElement;
  EditedDoc     : TdomDocument;

implementation

uses Character_Engine, RTLConsts;

{$IFDEF USE_MSXML}
function SafeOleVariant( v : OleVariant ) : variant;
begin
     if VarIsNull(v) then
       Result := Unassigned
     else
       Result := v;
end;
{$ENDIF}

function findNextSiblingElement( el : TdomElement ) : TdomElement;
{.$IFDEF USE_MSXML}
var
  nodeToTest: TdomNode;
{.$ENDIF}
begin
     {.$IFDEF USE_MSXML}
     result:= nil;
     nodeToTest:= el.nextSibling;
     while assigned(nodeToTest) do begin
       if IsElement(nodeToTest) then begin
         result:= (nodeToTest as TdomElement);
         exit;
       end;
       nodeToTest:= nodeToTest.nextSibling;
     end;
     {.$ELSE
     Result := el.findNextSiblingElement;
     {$ENDIF}
end;

function findFirstChildElement( el : TdomElement ) : TdomElement;
{.$IFDEF USE_MSXML}
var
  nodeToTest: TdomNode;
{.$ENDIF}
begin
     {.$IFDEF USE_MSXML}
     result:= nil;
     nodeToTest:= el.firstChild;
     while assigned(nodeToTest) do begin
       if IsElement(nodeToTest) then begin
         result:= (nodeToTest as TdomElement);
         exit;
       end;
       nodeToTest:= nodeToTest.nextSibling;
     end;
     {.$ELSE
     Result := el.findFirstChildElement;
     {$ENDIF}
end;

function IndexOfString( s : string; Strings : array of string; NotFoundValue : integer = 0 ) : integer;
var i : integer;
begin
     Result := NotFoundValue;
     for i := 0 to High( Strings ) do
       if Strings[i] = s then
       begin
            Result := i;
            exit;
       end;
end;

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

procedure LoadAttr( Element : TdomElement; Name : widestring; var Data : integer );
var Code : integer;
begin
     {$IFDEF USE_MSXML}
     Val( SafeOleVariant( Element.getAttribute(Name) ), Data, Code );
     {$ELSE}
     Val( Element.GetAttribute{getAttributeLiteralValue}(Name), Data, Code );
     {$ENDIF}
end;

procedure LoadAttr( Element : TdomElement; Name : widestring; var Data : widestring ); overload;
begin
     {$IFDEF USE_MSXML}
     Data := SafeOleVariant( Element.getAttribute( Name ) );
     {$ELSE}
     Data := Element.GetAttribute{getAttributeLiteralValue}( Name );
     {$ENDIF}
end;

function LoadAttr( Element : TdomElement; Name : widestring ) : widestring; overload;
begin
     {$IFDEF USE_MSXML}
     Result := SafeOleVariant( Element.getAttribute( Name ) );
     {$ELSE}
     Result := Element.GetAttribute{getAttributeLiteralValue}( Name );
     {$ENDIF}
end;

procedure LoadAttr( Element : TdomElement; Name : widestring; var Data : string ); overload;
begin
     {$IFDEF USE_MSXML}
     Data := SafeOleVariant( Element.getAttribute( Name ) );
     {$ELSE}
     Data := Element.GetAttribute{getAttributeLiteralValue}( Name );
     {$ENDIF}
end;

procedure Attr( Element : TdomElement; Name : widestring; Value : widestring; Default : widestring = '' ); overload;
begin
     if Value = Default then
     begin
       if Assigned( Element.getAttributeNode( Name ) ) then
         Element.removeAttribute( Name )
     end
     else
       Element.setAttribute( Name, Value );
end;

procedure Attr( Element : TdomElement; Name : widestring; Value : integer; Default : integer = 0 ); overload;
begin
     if Value = Default then
     begin
       if Assigned( Element.getAttributeNode( Name ) ) then
         Element.removeAttribute( Name )
     end
     else
       Element.setAttribute( Name, IntToStr(Value) )
end;

procedure Attr( Element : TdomElement; Name : widestring; Value : extended; Default : extended = 0 ); overload;
begin
     if Value = Default then
     begin
       if Assigned( Element.getAttributeNode( Name ) ) then
         Element.removeAttribute( Name )
     end
     else
       Element.setAttribute( Name, FloatToStr(Value) )
end;

procedure TrackPopupForm( var p : TPoint; w, h : integer; Work, DontHide : TRect );
begin
     if p.y + h > Work.Bottom then
       p.y := DontHide.Top-h;
     if p.y < Work.Top then
     begin
          p.y := (Work.Bottom - Work.Top) div 2 - h div 2;
          p.x := (Work.Right - Work.Left) div 2 - w div 2;
     end;

     if p.x + w > Work.Right then
       p.x := DontHide.Left-w;
     if p.x < Work.Left then
     begin
          p.y := (Work.Bottom - Work.Top) div 2 - h div 2;
          p.x := (Work.Right - Work.Left) div 2 - w div 2;
     end;
end;

function ReturnElement( Root : TdomElement; TagName : string ) : TdomElement;
var tempNode : TdomNode;
begin
     Result := findFirstChildElement( Root );
     while Assigned( Result ) do
     begin
          if Result.tagName = TagName then
            exit;
          Result := findNextSiblingElement( Result );
     end;

     tempNode := Root.ownerDocument.createElement( TagName );
     Root.appendChild( tempNode );
     Result := tempNode as TdomElement;
end;

function ReturnTextNode( Root : TdomElement ) : TdomText;
var node : TdomNode;
begin
     node := Root.firstChild;
     while Assigned( node ) do
     begin
          if IsText( node ) then
          begin
               Result := node as TdomText;
               exit;
          end;
          node := node.nextSibling;
     end;

     node := Root.ownerDocument.createTextNode('');
     Root.appendChild( node );
     Result := node as TdomText;
end;

procedure DeleteElement( Parent : TdomElement; Name : widestring );
var el : TdomElement;
begin
     el := findFirstChildElement( EditedElement );
     while assigned(el) do
     begin
          if el.TagName = Name then
          begin
               EditedElement.RemoveChild( el );
               Break;
          end;
          el := findNextSiblingElement( el );
     end;
end;

procedure SetSingleTest( var Tests : TTests; Skill : integer; BaseTgt : integer );
begin
     SetLength( Tests, 1 );
     Tests[0].Skill := Skill;
     Tests[0].BaseTgt := BaseTgt;
end;

procedure AddTest( var Tests : TTests; Skill : integer; BaseTgt : integer );
var i : integer;
begin
     i := Length(Tests);
     SetLength( Tests, i+1 );
     Tests[i].Skill := Skill;
     Tests[i].BaseTgt := BaseTgt;
end;

procedure SetSingleTool( var Tools : TTools; Tool : integer; Rating : integer );
begin
     SetLength( Tools, 1 );
     Tools[0].Tool := Tool;
     Tools[0].Rating := Rating;
end;

procedure AddTestStep( var Steps : TTestSteps; Name : string; Modifier : integer );
var l : integer;
begin
     l := Length(Steps);
     SetLength( Steps, l+1 );
     Steps[l].Name := Name;
     Steps[l].Modifier := Modifier;
end;

procedure StrToTimeUnit( var Time : TSRTime; var s : string );
var i : integer;
begin
     i := Pos( ' Hours', s ); if i <> 0 then begin Delete( s, i, MaxInt ); Time.Units := tuHours; end;
     i := Pos( ' Days', s ); if i <> 0 then begin Delete( s, i, MaxInt ); Time.Units := tuDays; end;
     i := Pos( ' Months', s ); if i <> 0 then begin Delete( s, i, MaxInt ); Time.Units := tuMonths; end;
end;

procedure ReplaceStr( var s : string; oldS, newS : string );
var i : integer;
begin
     i := pos( oldS, s );
     while( i <> 0 ) do
     begin
          if i = 0 then
            exit;
          Delete( s, i, Length(oldS) );
          Insert( newS, s, i );

          i := pos( oldS, s );
     end;
end;

function StrToMicrotronicsTool( s : string ) : integer;
var i : integer;
begin
     for i := 0 to High( ToolCats ) do
       if Pos( 'Microtronics '+ToolCats[i], s ) <> 0 then
       begin
            Result := i;
            exit;
       end;
     Result := -1;
end;

function ToolsToStr( Tools : TTools ) : string;
var i : integer;
begin
     for i := 0 to High(Tools) do
     begin
          Result := Result + '; ' + ToolStrings[Tools[i].Tool] + ' (' + IntToStr(Tools[i].Rating) + ')';
     end;
     Delete( Result, 1, 2 );
end;

function  SumTestSteps( Steps : TTestSteps ) : integer;
var i : integer;
begin
     Result := 0;
     for i := 0 to High(Steps) do
       inc( Result, Steps[i].Modifier );
end;

function TestsToStr( Tests : TTests ) : string;
var i : integer;
begin
     for i := 0 to High(Tests) do
     begin
          Result := Result + '; ' + SkillStrings[Tests[i].Skill] + ' (' + IntToStr(Tests[i].BaseTgt + SumTestSteps(Tests[i].Steps)) + ')';
     end;
     Delete( Result, 1, 2 );
end;

function  SRTimeToStr( Time : TSRTime ) : string;
const
  UnitStrings : array[0..2] of string = ( 'Hours', 'Days', 'Months' );
begin
     with Time do
       Result := IntToStr( Time.n ) + ' ' + UnitStrings[integer(Units)];
end;

procedure FreeTask( var Task : TTask );
begin
     with Task do
     begin
          Finalize( Tools );
          Finalize( Tests );
          Parts := '';
     end;
end;

function GetRealizationTime( Units : TSRTimeUnit ) : TSRTime;
begin
     Randomize;
     Result.n := Random(6)+Random(6)+2;
     Result.Units := Units;
end;

procedure DuplicateTask( var Dest : TTask; Src : TTask );
var i : integer;
begin
     Dest.BaseTime := Src.BaseTime;
     Dest.Parts := Src.Parts;
     SetLength( Dest.Tools, Length(Src.Tools) );
     for i := 0 to High(Src.Tools) do
       Dest.Tools[i] := Src.Tools[i];
end;

{function Evaluate( Exp : TExpression; MPCP, Rating : integer ) : integer;
var i : integer;

  function Short( i : integer ) : integer;
  begin
       case i of
         esMPCP: Result := MPCP;
         esRating: Result := Rating;
       else
         Result := i;
       end;
  end;

begin
     Result := Exp[0];
     for i := 1 to High(Exp) do
     begin
          case Exp[i] of
            esPlus:     inc( Result, Short(Exp[i+1]) );
            esMinus:    dec( Result, Short(Exp[i+1]) );
            esMultiply: Result := Result * Short(Exp[i+1]);
            esDivide:   Result := Result div Short(Exp[i+1]);
          end;
     end;
end;}

function DivUp( x, y : integer ) : integer;
begin
     Result := x div y;
     if x mod y <> 0 then
       inc( Result );
end;

end.
