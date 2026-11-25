#define AppName "CCOC-v2"
#define AppVersion "0.9.0-preview"
[Setup]
AppId={{597D5729-710C-4711-9BC2-3DBE7F075498}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=RHabenicht
VersionInfoCompany=RHabenicht
VersionInfoDescription=CCOC-v2 for Shadowrun Third Edition
VersionInfoProductName=CCOC-v2
VersionInfoVersion=0.9.0.0
AppPublisherURL=https://github.com/RHabenicht/CCOC-v2
DefaultDirName={localappdata}\Programs\CCOC-v2
DefaultGroupName=CCOC-v2
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
OutputDir=..\dist-installer
OutputBaseFilename=CCOC-v2-0.9.0-preview-Setup-x64
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\CCOC-v2.exe
DisableProgramGroupPage=yes
LicenseFile=..\upstream\1.61\Source\License (MPL 1.1).txt

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: unchecked

[Files]
Source: "..\dist\CCOC-v2\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\upstream\1.61\Source\License (MPL 1.1).txt"; DestDir: "{app}\licenses"; Flags: ignoreversion

[Icons]
Name: "{group}\CCOC-v2"; Filename: "{app}\CCOC-v2.exe"
Name: "{autodesktop}\CCOC-v2"; Filename: "{app}\CCOC-v2.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\CCOC-v2.exe"; Description: "Launch CCOC-v2"; Flags: nowait postinstall skipifsilent
