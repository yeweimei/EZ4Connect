; Native ARM64 application payload packaged for Windows 11 on ARM.
; Build with installer/build-installer.ps1 (Inno Setup 7.1.1 or newer).

#ifndef AppDir
  #error AppDir must point to the deployed EZ4Connect application directory.
#endif
#ifndef AppVersion
  #define AppVersion "1.9.1"
#endif
#ifndef VersionInfo
  #define VersionInfo "1.9.1.0"
#endif
#ifndef OutputDir
  #define OutputDir "..\dist"
#endif
#ifndef IconFile
  #define IconFile "..\resource\icon.ico"
#endif
#ifndef LicenseFile
  #define LicenseFile "..\LICENSE"
#endif
#ifndef ChineseIsl
  #define ChineseIsl "languages\ChineseSimplified.isl"
#endif
#ifndef VCRedist
  #error VCRedist must point to Microsoft's official vc_redist.arm64.exe.
#endif

[Setup]
AppId={{4293A9D0-956F-44F7-8A62-ABCC97024279}
AppName=EZ4Connect
AppVersion={#AppVersion}
AppVerName=EZ4Connect {#AppVersion} (ARM64)
AppPublisher=EZ4Connect contributors
AppPublisherURL=https://github.com/chenx-dust/EZ4Connect
AppSupportURL=https://github.com/chenx-dust/EZ4Connect/issues
AppUpdatesURL=https://github.com/chenx-dust/EZ4Connect/releases
AppCopyright=Copyright (C) EZ4Connect contributors
AppComments=Native ARM64 installation of EZ4Connect
DefaultDirName={autopf}\EZ4Connect
DefaultGroupName=EZ4Connect
DisableProgramGroupPage=yes
PrivilegesRequired=admin
MinVersion=10.0.22000
ArchitecturesAllowed=arm64 and x64compatible
ArchitecturesInstallIn64BitMode=arm64 and x64compatible
SetupArchitecture=x64
OutputDir={#OutputDir}
OutputBaseFilename=EZ4Connect-{#AppVersion}-windows-arm64-setup
SetupIconFile={#IconFile}
UninstallDisplayIcon={app}\EZ4Connect.exe
UninstallDisplayName=EZ4Connect (ARM64)
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=yes
RestartApplications=no
VersionInfoVersion={#VersionInfo}
VersionInfoProductVersion={#VersionInfo}
VersionInfoTextVersion={#AppVersion}
VersionInfoProductName=EZ4Connect
VersionInfoDescription=EZ4Connect (ARM64) Setup
VersionInfoCompany=EZ4Connect contributors

[Languages]
Name: "chinesesimplified"; MessagesFile: "{#ChineseIsl}"

[Files]
Source: "{#AppDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#LicenseFile}"; DestDir: "{app}"; DestName: "LICENSE"; Flags: ignoreversion
Source: "{#VCRedist}"; DestDir: "{tmp}"; DestName: "vc_redist.arm64.exe"; Flags: deleteafterinstall ignoreversion

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Icons]
Name: "{group}\EZ4Connect"; Filename: "{app}\EZ4Connect.exe"; WorkingDir: "{app}"
Name: "{group}\Uninstall EZ4Connect"; Filename: "{uninstallexe}"
Name: "{autodesktop}\EZ4Connect"; Filename: "{app}\EZ4Connect.exe"; WorkingDir: "{app}"; Tasks: desktopicon

[Run]
Filename: "{tmp}\vc_redist.arm64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "正在安装 Microsoft Visual C++ ARM64 运行库..."; Flags: waituntilterminated runhidden
Filename: "{app}\EZ4Connect.exe"; Description: "{cm:LaunchProgram,EZ4Connect}"; Flags: nowait postinstall skipifsilent runasoriginaluser
