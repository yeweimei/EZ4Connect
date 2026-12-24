# EZ4Connect Windows ARM64 installer

This fork adds a Windows 11 ARM64 installer to EZ4Connect `v1.9.1` without changing the
application source.

## What is native

`EZ4Connect.exe`, the deployed Qt libraries, `zju-connect.exe`, `QtWebEngineProcess.exe`,
and `wintun.dll` are all native ARM64 PE files. `build-installer.ps1` checks every EXE/DLL
before compiling the installer and refuses to produce an "ARM64" package if any PE is not
`IMAGE_FILE_MACHINE_ARM64`.

Inno Setup 7.1.1 is used for packaging. Its `SetupArchitecture` supports only `x86` and
`x64`, not `arm64`. This package uses the x64 Setup bootstrapper, which runs under Windows 11
ARM64's built-in x64 emulation. The installed application remains native ARM64.

## How it is built

`.github/workflows/windows-arm64-installer.yml` runs on GitHub's `windows-11-arm` runner:

1. Install Qt `6.10.3` for `win64_msvc2022_arm64`.
2. Build `EZ4Connect` with CMake/MSVC in Release mode.
3. Run the project's `scripts/deploy-windows.ps1` to collect Qt, `zju-connect`, and `wintun`.
4. Install the pinned Inno Setup 7.1.1 x64 compiler.
5. Download Microsoft's ARM64 VC++ redistributable and check its signature.
6. Run `build-installer.ps1` and upload the setup and SHA-256 file as workflow artifacts.

The workflow can be run manually with a three-part version such as `1.9.1`.

## Installer behavior

- Requires Windows 11 ARM64 and admin rights.
- Installs to `{autopf}\EZ4Connect` (64-bit Program Files on ARM64).
- Keeps the original `EZ4Connect` files byte-for-byte; only adds `LICENSE`,
  the uninstaller, and optionally installs Microsoft's ARM64 VC++ runtime.
- Creates Start Menu shortcuts, an optional desktop shortcut, and a standard uninstaller.
- Does not register file associations, services, or drivers.
- Setup is unsigned, as are the upstream Windows ZIP builds. SmartScreen may warn.

## Local feasibility check

Before using the GitHub runner, a prototype was built on a Windows 11 ARM64 machine from
the official `v1.9.1` ARM64 ZIP. Inno Setup 7.1.1 produced a 100,140,488-byte setup.
Installing it with `/VERYSILENT` logged `Windows architecture: Arm64 (64-bit)` and
`64-bit install mode: Yes`; the GUI started, and the uninstaller removed the test installation
and its shortcuts. This is a packaging check of the official binaries, not a substitute for
the workflow's from-source build.

## Attribution

`languages/ChineseSimplified.isl` is from the maintained
[Inno Setup Chinese translation](https://github.com/kira-96/Inno-Setup-Chinese-Simplified-Translation)
under the MIT license in `languages/MIT-LICENSE.txt`.

The EZ4Connect application and these packaging additions remain under the repository's GPL-3.0
license. This installer is a fork build, not an official EZ4Connect release.
