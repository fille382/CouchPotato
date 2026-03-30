; CouchPotato Inno Setup Script
; All-in-one installer: CouchPotato + embedded Python + HidHide

#define MyAppName "CouchPotato"
#define MyAppVersion "1.0.0"
#define MyAppPublisher "fille382"
#define MyAppURL "https://github.com/fille382/CouchPotato"
#define MyAppExeName "CouchPotato.exe"

[Setup]
AppId={{A1B2C3D4-E5F6-7890-ABCD-EF1234567890}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
AppPublisherURL={#MyAppURL}
AppSupportURL={#MyAppURL}/issues
DefaultDirName={localappdata}\{#MyAppName}
DefaultGroupName={#MyAppName}
DisableProgramGroupPage=yes
; Need admin for HidHide install and GameInputSvc disable
PrivilegesRequired=admin
OutputDir=installer
OutputBaseFilename=CouchPotato-Setup-{#MyAppVersion}
SetupIconFile=..\CouchPotato.ico
UninstallDisplayIcon={app}\CouchPotato.ico
Compression=lzma2/ultra64
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"
Name: "autostart"; Description: "Start CouchPotato when Windows starts"; GroupDescription: "Startup:"
Name: "hidhide"; Description: "Install HidHide (recommended — prevents controller from navigating Windows UI)"; GroupDescription: "Controller isolation:"; Flags: checkedonce
Name: "disablegameinput"; Description: "Disable Windows GameInput service (recommended)"; GroupDescription: "Controller isolation:"; Flags: checkedonce

[Files]
; Main application
Source: "dist\CouchPotato\CouchPotato.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\CouchPotato\CouchPotato.ahk"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\CouchPotato\CouchPotato.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\CouchPotato\whisper_server.py"; DestDir: "{app}"; Flags: ignoreversion

; Embedded Python (with CUDA DLLs and all dependencies)
Source: "dist\CouchPotato\python\*"; DestDir: "{app}\python"; Flags: ignoreversion recursesubdirs createallsubdirs

; Helper executables
Source: "dist\CouchPotato\media_control.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\CouchPotato\block_controller_keys.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\CouchPotato\model_downloader.exe"; DestDir: "{app}"; Flags: ignoreversion

; HidHide installer (bundled, installed if task selected)
Source: "deps\HidHide_1.5.230_x64.exe"; DestDir: "{tmp}"; Flags: ignoreversion deleteafterinstall; Tasks: hidhide

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\CouchPotato.ico"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\CouchPotato.ico"; Tasks: desktopicon

[Registry]
; Auto-start on boot (only if task selected)
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "{#MyAppName}"; ValueData: """{app}\{#MyAppExeName}"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
; Install HidHide silently (requires admin)
Filename: "{tmp}\HidHide_1.5.230_x64.exe"; Parameters: "/quiet"; StatusMsg: "Installing HidHide controller isolation driver..."; Flags: waituntilterminated; Tasks: hidhide
; Disable GameInput service
Filename: "sc.exe"; Parameters: "stop GameInputSvc"; StatusMsg: "Disabling GameInput service..."; Flags: runhidden waituntilterminated; Tasks: disablegameinput
Filename: "sc.exe"; Parameters: "config GameInputSvc start= disabled"; Flags: runhidden waituntilterminated; Tasks: disablegameinput
; Launch after install
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent shellexec

[UninstallRun]
; Kill running instance before uninstall
Filename: "taskkill"; Parameters: "/F /IM CouchPotato.exe"; Flags: runhidden; RunOnceId: "KillApp"
Filename: "taskkill"; Parameters: "/F /IM whisper_server.exe"; Flags: runhidden; RunOnceId: "KillWhisper"
; Re-enable GameInput on uninstall
Filename: "sc.exe"; Parameters: "config GameInputSvc start= demand"; Flags: runhidden; RunOnceId: "EnableGameInput"

[Messages]
WelcomeLabel2=This will install [name/ver] on your computer.%n%nCouchPotato turns any game controller into a full desktop mouse with AI voice commands.%n%nNote: The AI voice model (~3 GB) will be downloaded on first launch.
