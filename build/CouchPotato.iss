; CouchPotato Inno Setup Script
; Installs to %LOCALAPPDATA%\CouchPotato (no admin required)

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
PrivilegesRequired=lowest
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

[Files]
; Main application
Source: "dist\CouchPotato\CouchPotato.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\CouchPotato\CouchPotato.ico"; DestDir: "{app}"; Flags: ignoreversion

; Whisper server (onedir = folder)
Source: "dist\CouchPotato\whisper_server\*"; DestDir: "{app}\whisper_server"; Flags: ignoreversion recursesubdirs createallsubdirs

; Single-file executables
Source: "dist\CouchPotato\media_control.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\CouchPotato\block_controller_keys.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "dist\CouchPotato\model_downloader.exe"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\CouchPotato.ico"
Name: "{group}\Uninstall {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; IconFilename: "{app}\CouchPotato.ico"; Tasks: desktopicon

[Registry]
; Auto-start on boot (only if task selected)
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "{#MyAppName}"; ValueData: """{app}\{#MyAppExeName}"""; Flags: uninsdeletevalue; Tasks: autostart

[Run]
; Launch after install
Filename: "{app}\{#MyAppExeName}"; Description: "Launch {#MyAppName}"; Flags: nowait postinstall skipifsilent

[UninstallRun]
; Kill running instance before uninstall
Filename: "taskkill"; Parameters: "/F /IM CouchPotato.exe"; Flags: runhidden; RunOnceId: "KillApp"
Filename: "taskkill"; Parameters: "/F /IM whisper_server.exe"; Flags: runhidden; RunOnceId: "KillWhisper"

[Messages]
WelcomeLabel2=This will install [name/ver] on your computer.%n%nCouchPotato turns any game controller into a full desktop mouse with AI voice commands.%n%nNote: The AI voice model (~3 GB) will be downloaded on first launch.
