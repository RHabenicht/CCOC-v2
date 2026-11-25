unit SIFF_TLB;

// ************************************************************************ //
// WARNING                                                                    
// -------                                                                    
// The types declared in this file were generated from data read from a       
// Type Library. If this type library is explicitly or indirectly (via        
// another type library referring to this type library) re-imported, or the   
// 'Refresh' command of the Type Library Editor activated while editing the   
// Type Library, the contents of this file will be regenerated and all        
// manual modifications will be lost.                                         
// ************************************************************************ //

// PASTLWTR : 1.2
// File generated on 5/30/2004 08:47:37 from Type Library described below.

// ************************************************************************  //
// Type Lib: E:\ccoc\Source\SIFF.tlb (1)
// LIBID: {6079A803-3EEC-4BEF-9C4A-742F849DA500}
// LCID: 0
// Helpfile: 
// HelpString: SIFF 1.0 Type Library
// DepndLst: 
//   (1) v2.0 stdole, (E:\WINDOWS\System32\stdole2.tlb)
// ************************************************************************ //
{$TYPEDADDRESS OFF} // Unit must be compiled without type-checked pointers. 
{$WARN SYMBOL_PLATFORM OFF}
{$WRITEABLECONST ON}
{$VARPROPSETTER ON}
interface

uses Windows, ActiveX, Classes, Graphics, StdVCL, Variants;
  

// *********************************************************************//
// GUIDS declared in the TypeLibrary. Following prefixes are used:        
//   Type Libraries     : LIBID_xxxx                                      
//   CoClasses          : CLASS_xxxx                                      
//   DISPInterfaces     : DIID_xxxx                                       
//   Non-DISP interfaces: IID_xxxx                                        
// *********************************************************************//
const
  // TypeLibrary Major and minor versions
  SIFFMajorVersion = 1;
  SIFFMinorVersion = 0;

  LIBID_SIFF: TGUID = '{6079A803-3EEC-4BEF-9C4A-742F849DA500}';

  IID_ISiffEditRequest: TGUID = '{F3D3C0DF-A2C5-4E36-9FE6-F6BDF2A61494}';
  DIID_ISiffEditRequestEvents: TGUID = '{C008BF4D-90F5-4AD7-A952-3E96F9DAE6C1}';
type

// *********************************************************************//
// Forward declaration of types defined in TypeLibrary                    
// *********************************************************************//
  ISiffEditRequest = interface;
  ISiffEditRequestDisp = dispinterface;
  ISiffEditRequestEvents = dispinterface;

// *********************************************************************//
// Interface: ISiffEditRequest
// Flags:     (4416) Dual OleAutomation Dispatchable
// GUID:      {F3D3C0DF-A2C5-4E36-9FE6-F6BDF2A61494}
// *********************************************************************//
  ISiffEditRequest = interface(IDispatch)
    ['{F3D3C0DF-A2C5-4E36-9FE6-F6BDF2A61494}']
    procedure SetType(const AType: WideString); safecall;
    procedure SetData(AData: OleVariant); safecall;
    procedure StartEdit; safecall;
    procedure GetData(var AData: OleVariant); safecall;
    procedure GetDataProperties(const Wanted: WideString; out Values: WideString); safecall;
    procedure GetDataProperty(const Wanted: WideString; out Value: WideString); safecall;
    procedure Render(const AFormat: WideString; out Result: WideString); safecall;
  end;

// *********************************************************************//
// DispIntf:  ISiffEditRequestDisp
// Flags:     (4416) Dual OleAutomation Dispatchable
// GUID:      {F3D3C0DF-A2C5-4E36-9FE6-F6BDF2A61494}
// *********************************************************************//
  ISiffEditRequestDisp = dispinterface
    ['{F3D3C0DF-A2C5-4E36-9FE6-F6BDF2A61494}']
    procedure SetType(const AType: WideString); dispid 101;
    procedure SetData(AData: OleVariant); dispid 102;
    procedure StartEdit; dispid 104;
    procedure GetData(var AData: OleVariant); dispid 105;
    procedure GetDataProperties(const Wanted: WideString; out Values: WideString); dispid 106;
    procedure GetDataProperty(const Wanted: WideString; out Value: WideString); dispid 201;
    procedure Render(const AFormat: WideString; out Result: WideString); dispid 202;
  end;

// *********************************************************************//
// DispIntf:  ISiffEditRequestEvents
// Flags:     (4096) Dispatchable
// GUID:      {C008BF4D-90F5-4AD7-A952-3E96F9DAE6C1}
// *********************************************************************//
  ISiffEditRequestEvents = dispinterface
    ['{C008BF4D-90F5-4AD7-A952-3E96F9DAE6C1}']
    procedure OnClose; dispid 201;
    procedure OnChange; dispid 202;
  end;

implementation

uses ComObj;

end.
