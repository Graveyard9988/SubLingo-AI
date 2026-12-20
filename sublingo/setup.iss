[Setup]
AppName=SubLingo AI
AppVersion=0.2.0
DefaultDirName={localappdata}\Programs\SubLingo
PrivilegesRequired=lowest
OutputDir=..
OutputBaseFilename=SubLingo-Windows-Setup
ArchitecturesAllowed=x64compatible
[Files]
Source: "build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion
[Icons]
Name: "{userprograms}\SubLingo AI"; Filename: "{app}\sublingo.exe"
