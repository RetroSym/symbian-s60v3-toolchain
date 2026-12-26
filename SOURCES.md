# Sources, licences and checksums

Every archive `setup.sh` uses, where it came from, and under which terms. The
openly licensed archives are attached to the GitHub Release **`archives`**; the
Nokia ones are downloaded from archive.org, or from RetroArchive if that fails. `fetch.sh` checks every file against
[`SHA256SUMS`](SHA256SUMS).

| File | Upstream (checked working 2026-11-22) | Licence | In the GitHub release |
|---|---|---|---|
| `gnu-csl-arm-2005Q1C-arm-none-symbianelf-i686-pc-linux-gnu.tar.bz2` | https://www.martin.st/symbian/ (orig. CodeSourcery) | GPL (GCC, binutils) | yes |
| `gnupoc-package-1.22.tar.gz` | https://www.martin.st/symbian/ | GPL v2 (its COPYING); bundled tool sources keep their own notices | yes |
| `PyS60_1.4.5.zip` | https://archive.org/download/nokia_sdks_n_dev_tools/PyS60_1.4.5.zip (orig. sourceforge.net/projects/pys60) | Apache 2.0 + Python licence (Nokia open-sourced PyS60) | yes |
| `S60_3rd_FP2_SDK_v1_1_1.zip` | https://archive.org/download/nokia_sdks_n_dev_tools/S60_3rd_FP2_SDK_v1_1_1.zip (orig. Forum Nokia) | Nokia SDK EULA (proprietary) | no, from archive.org |
| `S60_3rd_sdk_fp1.zip` | https://archive.org/download/nokia_sdks_n_dev_tools/S60_3rd_sdk_fp1.zip (orig. Forum Nokia; SHA-1 `4a7916977056832506994af445bca680a6c24ea8`, 371828742 bytes) | Nokia SDK EULA (proprietary) | no, from archive.org |
| `S60_3rd_Ed_SDK_FP2_API_Plug-In_Pack_LLA_1_3.zip` | https://archive.org/download/nokia_sdks_n_dev_tools/S60_3rd_Ed_SDK_FP2_API_Plug-In_Pack_LLA_1_3.zip (orig. Forum Nokia) | Nokia Limited Licence Agreement (proprietary) | no, from archive.org |
| `Nokia_Symbian_Belle_SDK_v1.0.zip` | https://archive.org/download/nokia_sdks_n_dev_tools/nokia_symbian_belle_v1.0.zip (orig. Nokia Developer; SHA-1 `e3af650cbfd88ab9c5cc778841445998c1ed6fda`, 848423310 bytes; InstallShield setup, for Symbian Belle / Nokia 808 PureView) | Nokia SDK EULA (proprietary) | no, from archive.org |

The archive.org copies were checked against the archive.org SHA-1s and are
byte-for-byte identical to the files used here:

| File | SHA-1 | Size (bytes) |
|---|---|---|
| `S60_3rd_FP2_SDK_v1_1_1.zip` (also listed there as `S60_SDK_3.2_v1.1.1_en.zip`) | `53995d55bd8227647759d208a450501629295342` | 488537175 |
| `S60_3rd_Ed_SDK_FP2_API_Plug-In_Pack_LLA_1_3.zip` | `03a57ab6df56c127f30729b82429820d8eaf3251` | 22710328 |
| `PyS60_1.4.5.zip` | `9c52029ef1ee44fb94ac132469a7c991168d77bf` | 27326587 |

SHA-256 of every file: [`SHA256SUMS`](SHA256SUMS).

## Why the Nokia files are not in the release

Giving credit does not give permission to redistribute. The S60 SDK and the API
Plug-In Pack were free downloads, but their licences do not allow re-hosting.
`fetch.sh` downloads them from archive.org (or from RetroArchive if that fails) and checks them against `SHA256SUMS`.

## What is inside, briefly

- **CSL GCCE 2005Q1C**: `arm-none-symbianelf-gcc` 3.4.3, prebuilt for i686 Linux. This is the
  compiler Nokia supported for S60 3rd Edition (the free alternative to ARM RVCT).
- **GnuPoc 1.22**: `sdks/install_gnupoc_s60_32` (unpacks and patches the SDK),
  `sdks/install_wrapper` (bldmake/abld wrappers), `tools/` (sources of elf2e32,
  petran, bmconv, rcomp, mifconv, makesis, genstubs ...).
- **S60 3rd FP2 SDK v1.1.1**: a Windows InstallShield setup (`data1/2.cab`),
  unpacked with `unshield`. It contains `epoc32/` (headers, libs, perl build tools)
  and the Windows emulator, which is unused here.
- **FP2 API Plug-In Pack 1.3**: about 50 extra API zips. `setup.sh` uses only
  `SymbianOnboardCameraAdvancedSettingsAPI.zip`. The rest stay in the archive
  for later use (unzip `downloads/S60_3rd_Ed_SDK_FP2_API_Plug-In_Pack_LLA_1_3.zip`
  and copy an API's `epoc32/` over `s60_32/epoc32/`).
- **PyS60 1.4.5**: phone runtimes (`.sis`) for 2nd and 3rd Edition, SDK plugins,
  full source (`pys60-1.4.5_src.zip`) and documentation (PDF).
