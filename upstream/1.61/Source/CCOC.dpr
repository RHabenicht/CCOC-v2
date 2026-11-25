program ccoc;

uses
  Forms,
  dialogs,
  ComObj,
  ComServ,
  main in 'main.pas' {Form1},
  Terminal_Engine in 'Terminal_Engine.pas',
  G_Engine in 'G_Engine.pas',
  Edit_Deck_Engine in 'Edit_Deck_Engine.pas',
  ccoc_consts in 'ccoc_consts.pas',
  Edit_CC_Engine in 'Edit_CC_Engine.pas',
  ccoc_types in 'ccoc_types.pas',
  UI in 'UI.pas',
  MiscCompDB in 'MiscCompDB.pas',
  MiscComp_Engine in 'MiscComp_engine.pas',
  Edit_MiscComp_Engine in 'Edit_MiscComp_Engine.pas',
  MoreForm in 'MoreForm.pas',
  Software_Engine in 'Software_Engine.pas',
  Software_DB in 'Software_DB.pas',
  Edit_Utility_Engine in 'Edit_Utility_Engine.pas',
  ccoc_routines in 'ccoc_routines.pas',
  Edit_IC_Engine in 'Edit_IC_Engine.pas',
  Edit_Software_Engine in 'Edit_Software_Engine.pas',
  Edit_Worm_Engine in 'Edit_Worm_Engine.pas',
  FrameEditForm in 'FrameEditForm.pas',
  SoftwareLoader in 'SoftwareLoader.pas',
  Edit_Frame_Engine in 'Edit_Frame_Engine.pas',
  XML_Support in 'XML_Support.pas',
  xslt_form in 'xslt_form.pas' {XSLTDialog},
  Programming_Engine in 'Programming_Engine.pas',
  Character_Engine in 'Character_Engine.pas' {CharacterEditForm},
  Rolling_Engine in 'Rolling_Engine.pas',
  Cyberterminal_Construction_Engine in 'Cyberterminal_Construction_Engine.pas' {Form2},
  Task_Display_Engine in 'Task_Display_Engine.pas',
  CCOC_TLB in 'CCOC_TLB.pas',
  CCOC_Server in 'CCOC_Server.pas',
  SIFF_TLB in 'SIFF_TLB.pas',
  xslt_transformator in 'xslt_transformator.pas',
  SplashUnit in 'SplashUnit.pas' {SplashForm},
  About in 'About.pas' {AboutForm};

{$R *.RES}
{$R 'typelibs.res' 'typelibs.rc'}
{$R 'splash-resource.res' 'splash-resource.rc'}

begin
  case ComServer.StartMode of
    smAutomation:  TAutoObjectFactory.Create(ComServer, TCcocServer, Class_CcocServer, ciSingleInstance, tmApartment);
    smRegServer:   begin RegisterTypeLibs; halt; end;
    smUnregServer: begin UnregisterTypeLibs; halt; end;
  end;

  Application.Initialize;
  Application.Title := 'Cybercat''s Cyberdecks Online Catalog';

  { Creating and displaying the splash screen }
  with TSplashForm.Create( Application ) do
  begin
       Show;
       Repaint;
       Application.CreateForm(TForm1, Form1);
  end;

  Application.Run;
end.
