unit CCOC_TLB;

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
// File generated on 5/3/2004 18:20:02 from Type Library described below.

// ************************************************************************  //
// Type Lib: E:\Carmi's stuff\ShadowRun Programming\ccoc\Source\CCOC.tlb (1)
// LIBID: {6C06551E-3168-4FBC-8557-262367A35CE5}
// LCID: 0
// Helpfile: E:\Carmi's stuff\ShadowRun Programming\ccoc\Source\o
// HelpString: CCOC 1.0 Type Library
// DepndLst: 
//   (1) v1.0 SIFF, (E:\Carmi's stuff\ShadowRun Programming\ccoc\Source\SIFF.tlb)
//   (2) v2.0 stdole, (C:\WINDOWS\System32\stdole2.tlb)
// ************************************************************************ //
{$TYPEDADDRESS OFF} // Unit must be compiled without type-checked pointers. 
{$WARN SYMBOL_PLATFORM OFF}
{$WRITEABLECONST ON}
{$VARPROPSETTER ON}
interface

uses Windows, ActiveX, Classes, Graphics, SIFF_TLB, StdVCL, Variants;
  

// *********************************************************************//
// GUIDS declared in the TypeLibrary. Following prefixes are used:        
//   Type Libraries     : LIBID_xxxx                                      
//   CoClasses          : CLASS_xxxx                                      
//   DISPInterfaces     : DIID_xxxx                                       
//   Non-DISP interfaces: IID_xxxx                                        
// *********************************************************************//
const
  // TypeLibrary Major and minor versions
  CCOCMajorVersion = 1;
  CCOCMinorVersion = 0;

  LIBID_CCOC: TGUID = '{6C06551E-3168-4FBC-8557-262367A35CE5}';

  CLASS_CcocServer: TGUID = '{890F4700-6AB4-4915-BCA7-44619FBDB598}';
type

// *********************************************************************//
// Declaration of CoClasses defined in Type Library                       
// (NOTE: Here we map each CoClass to its Default Interface)              
// *********************************************************************//
  CcocServer = ISiffEditRequest;


// *********************************************************************//
// The Class CoCcocServer provides a Create and CreateRemote method to          
// create instances of the default interface ISiffEditRequest exposed by              
// the CoClass CcocServer. The functions are intended to be used by             
// clients wishing to automate the CoClass objects exposed by the         
// server of this typelibrary.                                            
// *********************************************************************//
  CoCcocServer = class
    class function Create: ISiffEditRequest;
    class function CreateRemote(const MachineName: string): ISiffEditRequest;
  end;

implementation

uses ComObj;

class function CoCcocServer.Create: ISiffEditRequest;
begin
  Result := CreateComObject(CLASS_CcocServer) as ISiffEditRequest;
end;

class function CoCcocServer.CreateRemote(const MachineName: string): ISiffEditRequest;
begin
  Result := CreateRemoteComObject(MachineName, CLASS_CcocServer) as ISiffEditRequest;
end;

end.
