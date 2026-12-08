#ifndef PayloadDir
  #error PayloadDir is required
#endif
#ifndef InstallerOutputDir
  #error InstallerOutputDir is required
#endif
#ifndef Platform
  #error Platform is required
#endif
#ifndef InnoLicense
  #error InnoLicense is required
#endif

#if Platform == "x64"
  #define SupportedArchitecture "x64compatible"
#elif Platform == "ARM64"
  #define SupportedArchitecture "arm64"
#else
  #error Platform must be x64 or ARM64
#endif

[Setup]
AppId={{D90D897F-7C41-4A38-8603-0DFB23D1C77B}
AppName=Sensory Studio
AppVersion=1.0.0
AppPublisher=Windows Design Research
DefaultDirName={autopf}\Sensory Studio
DefaultGroupName=Sensory Studio
PrivilegesRequired=lowest
ArchitecturesAllowed={#SupportedArchitecture}
ArchitecturesInstallIn64BitMode={#SupportedArchitecture}
MinVersion=10.0.17763
OutputDir={#InstallerOutputDir}
OutputBaseFilename=SensoryStudio-Setup-{#Platform}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\SensoryStudio.WinUI.exe
CloseApplications=yes

[Files]
Source: "{#PayloadDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#InnoLicense}"; DestDir: "{app}\ThirdPartyNotices\InnoSetup"; DestName: "LICENSE.txt"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\Sensory Studio"; Filename: "{app}\SensoryStudio.WinUI.exe"; WorkingDir: "{app}"

[Run]
Filename: "{app}\SensoryStudio.WinUI.exe"; Description: "Open Sensory Studio"; Flags: nowait postinstall skipifsilent
