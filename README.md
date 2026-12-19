# Larpaholic - Windows perf-stack build (Intel / AMD x86-64-v3) + weather fix

Full Windows build of `larp` (branch `local/perf-stack`, commit `dfe8e2d8`) with the play launchers and the weather fix.

## In this repo

- `bin\` - `larp.exe`, `larp.release.exe`, `larp-diag.exe`, `larp-drawn-only.exe`, runtime DLLs, `D3D12\`, `dlss\`, `fsr\`, `shader-replace\`
- Launchers, `controls.ini`, `BUILD.txt` (hashes and build notes)

## Not in this repo (fresh on your PC)

- Game files, saves, settings, logs
- `cache\` - compiled pipelines, PSO files, shaders and images. The build creates this folder and fills it on first start. The first start takes longer because pipelines compile fresh.


## Weather fix

The stock title keeps weather on one preset and holds the season on the first chapter's winter. This build includes the weather fix (`apps/larp/src/weather.rs`, from `sov87/larp-weather-fix`, backported onto `dfe8e2d8`). All play launchers set `LARP_WEATHER_FIX=1`; set `LARP_WEATHER_FIX=0` to turn it off.

Weather changes within 1-2 in-game days (about 48 real minutes per in-game day). Early winter stays mostly clear by design.

## Quick start

1. Extract this repo into a folder (for example `Larp\`). Do not copy someone else's `cache\`, `logs\`, `data\` or `game-dir.txt` into it.
2. Run `1-Select-Game-Folder.bat` and pick the folder with `game_scarlett_master.exe`.
3. NVIDIA GPUs: run `2-Fix-NVIDIA-ShaderHeap-RunAsAdmin.bat` once as Administrator.
4. Run the launcher for your console and input device (`3-` KB+M, `4-` Xbox pad, `5-` PlayStation pad).

---

## Windows Launcher Templates (KB+M, Xbox, PlayStation)

Ready-to-use, pure-ASCII `.bat` launchers for the root of a LarpCity `Larp\` runtime folder (next to `bin\`, `controls.ini`, `cache\`, and `data\`).

Each launcher pairs the right input mode (`LARP_CONTROLS`) with matching on-screen button prompts (`LARP_PROMPTS`) and writes timestamped logs under `logs\`. The console window of each play launcher is titled `LarpCity - Series S/X (...)`; folder, file and `LARP_*` variable names are unchanged.

### Quick Usage

Copy the `.bat` files from this folder into the root of your `Larp\` folder, then:

1. **`1-Select-Game-Folder.bat`** — opens a folder picker for the directory containing `game_scarlett_master.exe` and writes `game-dir.txt`.
   - *Creating `game-dir.txt` by hand:* put the full path of the game folder on the first line and save the file as UTF-8 without a BOM (Notepad: **UTF-8**, not *UTF-8 with BOM* or *ANSI*), the same way the folder picker writes it. With another encoding, letters outside English (e.g. Cyrillic) can be misread, and older copies of these launchers reject any path saved with a BOM.
2. **`2-Fix-NVIDIA-ShaderHeap-RunAsAdmin.bat`** *(NVIDIA GPUs only, run once as Administrator)* — sets the NVIDIA driver shader heap (`2048 MiB` for 12 GB+ VRAM or `1024 MiB` for 8–10 GB VRAM) via `larp.exe nv-profile`.
   - *Optional:* **`2b-Optional-Defender-Exclusion-RunAsAdmin.bat`** *(run as Administrator)* - excludes only `cache\pipelines` from Windows Defender real-time scanning, or removes that exclusion again. The first start writes about 75,000 small files there; Defender used about 4.5% of all processor time during a measured first compilation, so the gain is a few percent at most.
3. **Launch normally (NOT as Administrator)** using the file that matches your console profile and controller:

| Launcher | Profile | Input Mode | On-Screen Prompts | Notes |
|---|---|---|---|---|
| `3-Play-SeriesS-KBM.bat` / `3-Play-SeriesX-KBM.bat` | Series S / X | `LARP_CONTROLS=mnk` | PC key caps (`LARP_PROMPTS=keys`) | Direct 1:1 mouse (`LARP_MOUSE_CAMERA=direct`), `LARP_KEYBOARD_DRIVING=1`, `LARP_VEHICLE_AUTO_CENTER=0`, uses `controls.ini` |
| `4-Play-SeriesS-Gamepad-Xbox.bat` / `4-Play-SeriesX-Gamepad-Xbox.bat` | Series S / X | `LARP_CONTROLS=pad` | Xbox (`A/B/X/Y`, `LARP_PROMPTS=xbox`) | Pure gamepad mode, mouse cursor stays free |
| `5-Play-SeriesS-Gamepad-PS.bat` / `5-Play-SeriesX-Gamepad-PS.bat` | Series S / X | `LARP_CONTROLS=pad` | PlayStation (`LARP_PROMPTS=playstation`) | Native DualSense / DualShock 4 over USB & Bluetooth (no DS4Windows needed) + `LARP_DS_TRIGGERS=1` adaptive triggers |

### Optional: External MFG Unlocker (RTX 20/30)

RTX 40 (Ada) and RTX 50 (Blackwell) GPUs use `larp`'s built-in MFG unlocker (`LARP_MFG_UNLOCKER=1` or `F10` -> **MFG Unlocker**) without any external DLL.

If you use a third-party `MFGUnlocker.dll` or `winmm.dll` (for example on RTX 20/30 alongside NVIDIA Streamline DLLs in `bin\streamline\`):

1. **Auto-discovery (recommended):** Place `MFGUnlocker.dll` or `winmm.dll` in `Larp\mfg\`, `Larp\bin\mfg\`, or `%LOCALAPPDATA%\larp\mfg-unlocker\`, and enable `LARP_MFG_UNLOCKER=1` (or `F10` -> **MFG Unlocker**).
2. **Custom folder via `LARP_MFG_UNLOCKER_DLL`:** If you place the DLL at `Larp\bin\mfg-unlocker\MFGUnlocker.dll`, use a launcher-relative path rather than a hardcoded drive letter:
   - In `bin\launch.ps1`:
     ```powershell
     $env:LARP_MFG_UNLOCKER = '1'
     $env:LARP_MFG_UNLOCKER_DLL = Join-Path $bin 'mfg-unlocker\MFGUnlocker.dll'
     ```
   - In any `.bat` launcher from this folder (before `pushd "%LARP_ROOT%"`):
     ```bat
     set "LARP_MFG_UNLOCKER=1"
     set "LARP_MFG_UNLOCKER_DLL=%LARP_ROOT%\bin\mfg-unlocker\MFGUnlocker.dll"
     ```

> [!NOTE]
> On RTX 20/30, an external unlocker's NGX detours can break DLSS SuperSampling (`0xBAD00004`, `#818`/`#1080`) while Streamline Frame Generation continues to work; see [docs/environment-variables.md](../environment-variables.md) for details.
