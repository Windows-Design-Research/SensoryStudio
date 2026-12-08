# Building installers

These are local, unsigned installers, not a published release. Building them
does not establish permission to redistribute the app, its assets, or its
third-party components. Review [the notices](../THIRD-PARTY-NOTICES.txt)
before distributing any binaries.

On Windows, install the .NET 10 SDK, PowerShell 7.4 or newer, Node.js, and
[Inno Setup](https://jrsoftware.org/isinfo.php). From the repository root,
restore and publish each architecture separately:

```powershell
dotnet restore .\SensoryStudio.sln -p:Configuration=Release -p:Platform=x64 -p:SelfContained=true --source https://www.nuget.org/api/v2/
dotnet publish .\src\SensoryStudio.WinUI\SensoryStudio.WinUI.csproj -c Release -p:Platform=x64 --self-contained true --no-restore -o .\artifacts\payloads\x64

dotnet restore .\SensoryStudio.sln -p:Configuration=Release -p:Platform=ARM64 -p:SelfContained=true --source https://www.nuget.org/api/v2/
dotnet publish .\src\SensoryStudio.WinUI\SensoryStudio.WinUI.csproj -c Release -p:Platform=ARM64 --self-contained true --no-restore -o .\artifacts\payloads\ARM64
```

Use fresh, empty publish directories so old files cannot be included. If either
restore fails, do not run its publish command. The alternative NuGet endpoint
does not establish that package vulnerability checks passed; see the
[setup guide](../docs/SetupGuide.md#package-vulnerability-checks).

Run the packaging script, replacing the compiler path if necessary:

```powershell
.\installer\Build-Installers.ps1 `
  -X64Payload .\artifacts\payloads\x64 `
  -Arm64Payload .\artifacts\payloads\ARM64 `
  -InnoSetupDirectory "${env:LOCALAPPDATA}\Programs\Inno Setup 6"
```

The script validates both payloads and writes
`installer\downloads\SensoryStudio-Setup-x64.exe` and
`installer\downloads\SensoryStudio-Setup-ARM64.exe`. It embeds the app's
third-party notices and the Inno Setup license. These unsigned files may
trigger Windows SmartScreen warnings. They include the .NET and Windows App
SDK runtimes, but Zen Garden separately needs the
[WebView2 Evergreen Runtime](https://developer.microsoft.com/microsoft-edge/webview2/).
Neither installer downloads it.

The script refuses to overwrite an existing installer. To build again, pass
`-OutputDirectory` with a different, empty directory.
