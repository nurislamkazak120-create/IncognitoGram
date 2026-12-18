; IncognitoGram Windows x64 Installer (Inno Setup 6)
; Automatically built by GitHub Actions into IncognitoGram-Setup-x64.exe

#define MyAppName "IncognitoGram"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "@IncognitoStudio"
#define MyAppURL "https://t.me/IncognitoStudio"
#define MyAppExeName "IncognitoGram.exe"

[Setup]
AppId={{8D4F2E91-9A6B-4C3E-B712-9C4F8E2A1B50}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}
DefaultDirName={localappdata}\Programs\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=output
OutputBaseFilename=IncognitoGram-Setup-x64
SetupIconFile=..\artifact\icons\IncognitoGram.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2/normal
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "russian"; MessagesFile: "compiler:Languages\Russian.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checkedonce
Name: "pluginsicon"; Description: "Создать ярлык «Менеджер плагинов IncognitoGram»"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checkedonce

[Files]
Source: "..\artifact\IncognitoGram.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\artifact\themes\*"; DestDir: "{app}\themes"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\artifact\filters\*"; DestDir: "{app}\filters"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\artifact\plugins\*"; DestDir: "{app}\plugins"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\artifact\icons\*"; DestDir: "{app}\icons"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{autoprograms}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\icons\IncognitoGram.ico"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\icons\IncognitoGram.ico"; Tasks: desktopicon
Name: "{autoprograms}\IncognitoGram Плагины"; Filename: "powershell.exe"; Parameters: "-ExecutionPolicy Bypass -WindowStyle Hidden -File ""{app}\plugins\IncognitoPluginsManager.ps1"""; IconFilename: "{app}\icons\IncognitoGram.ico"
Name: "{autodesktop}\IncognitoGram Плагины"; Filename: "powershell.exe"; Parameters: "-ExecutionPolicy Bypass -WindowStyle Hidden -File ""{app}\plugins\IncognitoPluginsManager.ps1"""; IconFilename: "{app}\icons\IncognitoGram.ico"; Tasks: pluginsicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent
