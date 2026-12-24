# Windows ARM64 setup.exe build record

This document records the first from-source build of the fork's Windows ARM64 installer.
It supplements [installer/README.md](../installer/README.md), which explains the packaging
design and the local prototype check.

## Build provenance

- Upstream source tag: `v1.9.1`
- Fork branch: `woa-installer`
- Packaging commit: `c0a01cd069159163b14783aa4bbb9739294d47a3`
- GitHub Actions run: <https://github.com/yeweimei/EZ4Connect/actions/runs/51587586319>
- Runner: `windows-11-arm`
- Qt: `6.10.3`, `win64_msvc2022_arm64`
- Compiler: MSVC Release via CMake, run 51587586319 succeeded
- Installer compiler: Inno Setup 7.1.1 x64

## Released asset

- Name: `EZ4Connect-1.9.1-windows-arm64-setup.exe`
- Size: 100,141,703 bytes
- SHA-256: `8b5846673de32d1db0e9e7bf31d0742980742449f2917130d615b9f3a9375d50`
- Release: <https://github.com/yeweimei/EZ4Connect/releases/tag/v1.9.1-woa.1>
- Authenticode: `NotSigned` (no commercial signing certificate)

The workflow's own "Show installer hash" step and the GitHub Release asset digest both
equal the SHA-256 above.

## Architecture

The build script validated every EXE/DLL in the deployed application directory (48 files)
as `IMAGE_FILE_MACHINE_ARM64` before compiling the installer. The installed application
files are ARM64. The only x64 executables in a fresh installation are the Inno Setup
installer/uninstaller mechanics, not the application.

Inno Setup 7.1.1 supports only x86 and x64 setup bootstrappers. The setup.exe is therefore
an x64 bootstrapper using Windows 11 ARM64's built-in x64 emulation. This does not change
the architecture of the installed application. A setup.exe that is itself native ARM64
would require a different installer bootstrapper, not Inno Setup.

## Install verification on Windows 11 ARM64

The downloaded workflow artifact was installed silently on Windows 11 ARM64 (build 28020)
into a temporary test directory. The installer exited 0. Its log recorded:

```text
Windows architecture: Arm64 (64-bit)
64-bit install mode: Yes
Installation process succeeded.
Process exit code: 0        (Microsoft VC++ ARM64 runtime)
```

The application directory contained the expected 139 payload files plus `LICENSE` and
the standard uninstaller files. The installed `EZ4Connect.exe` started and showed its
`EZ4Connect` main window with a responding process. The uninstaller exited 0 and removed
the test directory, Start Menu folder, and uninstall registration.

## Not verified

No VPN account, certificate, or gateway was provided, so login, tunnel setup, DNS/routing,
and real traffic through a campus VPN were not exercised. SmartScreen/code-signing trust
was not tested because the artifact is unsigned. These remain user-side acceptance items.
