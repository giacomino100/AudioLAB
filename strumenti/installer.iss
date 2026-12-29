; Ricetta di Inno Setup 6 per creare l'installer di Karaoke Studio.
; Si usa con strumenti\crea_programma.bat, dopo che il programma è stato creato in dist.
; Installa solo per l'utente attuale: non serve la password di amministratore.

#define Programma "..\dist\Karaoke Studio"
#define Versione GetStringFileInfo(Programma + "\Karaoke Studio.exe", "ProductVersion")

[Setup]
; AppId identifica il programma: non va mai cambiato, serve ad aggiornare le versioni installate
AppId={{04C9A776-8144-415C-9CB3-79B2688FE336}
AppName=Karaoke Studio
AppVersion={#Versione}
AppVerName=Karaoke Studio {#Versione}
VersionInfoVersion={#Versione}
PrivilegesRequired=lowest
DefaultDirName={autopf}\Karaoke Studio
DisableProgramGroupPage=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
SetupIconFile=..\risorse\icona.ico
UninstallDisplayIcon={app}\Karaoke Studio.exe
WizardStyle=modern
Compression=lzma2
SolidCompression=yes
OutputDir=..\dist
OutputBaseFilename=KaraokeStudio-Setup-{#Versione}

[Languages]
Name: "italiano"; MessagesFile: "compiler:Languages\Italian.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"

[InstallDelete]
; in un aggiornamento toglie le librerie della versione precedente
Type: filesandordirs; Name: "{app}\_internal"

[Files]
Source: "{#Programma}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{autoprograms}\Karaoke Studio"; Filename: "{app}\Karaoke Studio.exe"
Name: "{autodesktop}\Karaoke Studio"; Filename: "{app}\Karaoke Studio.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\Karaoke Studio.exe"; Description: "{cm:LaunchProgram,Karaoke Studio}"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; il modello MDX-Net scaricato dall'app (quelli di Demucs sono in una cartella condivisa)
Type: filesandordirs; Name: "{localappdata}\KaraokeStudio\models"
Type: dirifempty; Name: "{localappdata}\KaraokeStudio"
