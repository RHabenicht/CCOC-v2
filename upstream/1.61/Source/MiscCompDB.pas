unit MiscCompDB;

interface

{$J-}

type
  TMiscCompEntry = record
    Name : string;
    Cost : integer;
    Availability : string;
    Index : extended;
    Legality : string;
  end;

const
  MiscComponents : array[0..33] of TMiscCompEntry = (
{0} (Name:'Audio Speakers';                Cost:25;   Availability:'';          Index:1;   Legality:'Legal'),
    (Name:'Battery Pack';                  Cost:25;   Availability:'Always';    Index:1;   Legality:'Legal'),
{2} (Name:'Camera (Trideo)';               Cost:200;  Availability:'Always';    Index:1;   Legality:'Legal'),
{3} (Name:'Camera (Video)';                Cost:100;  Availability:'Always';    Index:1;   Legality:'Legal'),
{4} (Name:''{Casing};                      Cost:100;  Availability:'2/12 hrs';  Index:0.5; Legality:'Legal'),
    (Name:'Chip Reader';                   Cost:200;  Availability:'Always';    Index:0.75;Legality:'Legal'),
    (Name:'Credstick Slot';                Cost:50;   Availability:'Always';    Index:1;   Legality:'Legal'),
    (Name:'Disk Drive';                    Cost:200;  Availability:'Always';    Index:0.75;Legality:'Legal'),
    (Name:'Display Screen';                Cost:100;  Availability:'2/24 hrs';  Index:1;   Legality:'Legal'),
{9} (Name:''{Fiberoptic Cable};            Cost:0;    Availability:'Always';    Index:1;   Legality:'Legal'),
    (Name:'Hitcher Jack';                  Cost:250;  Availability:'2/48 hrs';  Index:1;   Legality:'Legal'),
    (Name:'Keyboard';                      Cost:50;   Availability:'Always';    Index:0.5; Legality:'Legal'),
    (Name:'Micro-Camcorder';               Cost:2500; Availability:'6/48 hrs';  Index:2;   Legality:'8P-U'),
    (Name:'Microphone';                    Cost:50;   Availability:'Always';    Index:0.5; Legality:'Legal'),
{14}(Name:'Monitor';                       Cost:100;  Availability:'';          Index:0.5; Legality:'Legal'),
{15}(Name:''{Offline Storage};             Cost:0;    Availability:'2/24 hrs';  Index:1;   Legality:'Legal'),
    (Name:'Passkey Reader';                Cost:250;  Availability:'2/24 hrs';  Index:2;   Legality:'9P-V'),
    (Name:'Power Cord';                    Cost:15;   Availability:'4/48 hrs';  Index:1;   Legality:'Legal'),
    (Name:'Printer';                       Cost:100;  Availability:'Always';    Index:1;   Legality:'Legal'),
{   (Name:'Scanner (Fingerprint)';   Cost:0;    Availability:'';          Index:1;   Legality:'Legal'),
    (Name:'Scanner (Palmprint)';           Cost:0;    Availability:'';          Index:2;   Legality:'Legal'),
    (Name:'Scanner (Retinal)';             Cost:0;    Availability:'';          Index:3;   Legality:'Legal'),
    (Name:'Scanner (Text/Picture)';        Cost:100;  Availability:'Always';    Index:1;   Legality:'Legal'),
   (Name:'Signal Locator (Standard)';     Cost:0;    Availability:'';          Index:1.5; Legality:'8P-U'),
   (Name:'Signal Locator (AOD)';          Cost:0;    Availability:'';          Index:1.5; Legality:'8P-U'),
{19}(Name:'Simlink';                       Cost:0;    Availability:'8/2 wks';   Index:2;   Legality:'8P-U'),
{20}(Name:'Touchpad';                      Cost:50;   Availability:'Always';    Index:0;    Legality:'Legal'),
//  (Name:'Transceiver';                   Cost:0;    Availability:'';          Index:2;   Legality:'8P-U'),
    (Name:'Trode Jack';                    Cost:500;  Availability:'Always';    Index:0;   Legality:'Legal'),
{22}(Name:'Vid-link Transmitter';          Cost:0;    Availability:'4/1 wk';    Index:2;   Legality:'8P-U'),
    (Name:'VR Kit';                        Cost:250;  Availability:'Always';    Index:1;   Legality:'Legal'),
{24}(Name:'Microwave Dish (Standard portable)';Cost:5000; Availability:'6/1 wk';    Index:1;   Legality:'Legal'),
    (Name:'Microwave Dish (Large portable)';Cost:10000;Availability:'8/2 wks';   Index:1;   Legality:'Legal'),
    (Name:'Microwave Dish (Fixed-base)';   Cost:2500; Availability:'8/1 mo';    Index:1;   Legality:'Legal'),
{27}(Name:'Satellite Dish (Standard portable)';Cost:800;  Availability:'5/48 hrs';  Index:1;   Legality:'Legal'),
    (Name:'Satellite Dish (Large portable)';Cost:1200; Availability:'6/48 hrs';  Index:1;   Legality:'Legal'),
    (Name:'Satellite Dish (Fixed-base)';   Cost:900;  Availability:'5/1 wk';    Index:1;   Legality:'Legal'),
    (Name:'Temp. Sat. Dish (Electronics)';Cost:1000; Availability:'4/24 hrs';  Index:0.5; Legality:'Legal'),
    (Name:'Temp. Sat. Dish (Plastic webbing)';Cost:5;    Availability:'4/24 hrs';  Index:0.5; Legality:'Legal'),
    (Name:'Temp. Sat. Dish (Spray polymer)';Cost:1;    Availability:'4/24 hrs';  Index:0.5; Legality:'Legal'),
    (Name:'Custom';                        Cost:0;    Availability:'Always';    Index:1;   Legality:'Legal') );

implementation

end.
