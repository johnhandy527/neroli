<p align="center">
  <img src="src/citra_ios/Resources/Assets.xcassets/AppIcon.appiconset/icon-1024.png" width="160" alt="Neroli app icon">
</p>

<h1 align="center">Neroli</h1>

<p align="center">
  <b>A Nintendo 3DS emulator for iPhone and iPad, built on Azahar with a native Metal renderer.</b>
</p>

<p align="center">
  <a href="LICENSE.txt"><img src="https://img.shields.io/badge/license-GPLv3%2B-blue" alt="License: GPLv3 or later"></a>
  <img src="https://img.shields.io/badge/iOS-16%2B-black?logo=apple" alt="iOS 16 or later">
  <img src="https://img.shields.io/badge/renderer-Metal-orange" alt="Metal renderer">
</p>

---

Neroli is an iOS port of [Azahar](https://github.com/azahar-emu/azahar), the open-source 3DS
emulator that continues the work of Citra. It replaces Azahar's desktop and Android frontends with
a SwiftUI app made for iPhone and iPad, and renders through a Metal backend written for Apple GPUs,
with no Vulkan or MoltenVK layer in between.

The name comes from neroli oil, distilled from orange blossoms. *Azahar* is Spanish for orange
blossom.

> [!NOTE]
> Neroli is an independent fork. It is **not affiliated with or endorsed by the Azahar developers
> or by Nintendo**. Please report problems with Neroli here, not to the Azahar project.

## Features

### Graphics

- **Native Metal renderer** tuned for Apple's tile-based GPUs: hidden surface removal, depth-only
  pipelines, hardware scissoring and in-pass clears.
- **Hardware shaders**: the 3DS's vertex programs run on the GPU as Metal shaders.
- **Shader cache** that persists between sessions (a per-game disk cache plus a Metal binary
  archive), with asynchronous compilation, so stutter fades after the first play.
- **Higher internal resolutions**, **MSAA anti-aliasing**, anisotropic filtering, texture
  filters (Anime4K, ScaleForce, xBRZ, MMPX and more) and custom texture packs.
- **MetalFX upscaling** and sharpening, including contrast adaptive sharpening.
- **Post-processing**: built-in effects plus your own `.metal` shaders.
- **3D modes**: side-by-side, anaglyph and interlaced, with per-eye options.

### Smoothness

- **Frame generation** (iOS 26): Apple's VideoToolbox or MetalFX frame interpolation turns 30 FPS
  games into 60 FPS, and 60 FPS games into 120 FPS on ProMotion displays.
  - **Adaptive** sizing, **Pause When Behind**, **Frame Buffer** and **Top Screen Only**.
- **Frame pacing** driven by the display, and a per-game **60 Hz or 120 Hz** refresh rate.
- **Steady 30 FPS**: games that run at 30 have every frame shown for the same time, without the
  judder of frames handed over unevenly. A 30 FPS frame cap can also hold a game at 30.

### Playing

- Game library with grid and list views, per-game settings and play statistics.
- **On-screen controller** you can rearrange, resize and save as layouts.
<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:f466ebcea62e37f636e08dcb40c5435995cfff6caf02f9f7045b0e10ab16f168 -->

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:882b4801d967fb1cba8646b869d5f23ccd09b500a3921e964410c7c5bb116b42 -->

- **Bluetooth and wired game controllers** with button mapping and profiles. Pair a Bluetooth
  controller in iOS Settings › Bluetooth, then check Settings › Controls in Neroli. The app also
  supports motion controls and haptic feedback.

<!-- /coderabbit-ai-generated:v1 -->

<!-- /coderabbit-ai-generated:v1 -->
- **Save states**, save data backup and restore, **cheats**, **amiibo**, movie recording.
- **CIA installation** for games, updates and DLC, plus game compression.
- **Online play** through Azahar's multiplayer rooms, and **Artic** streaming from a real 3DS.
- 3GX plugins, the system keyboard and Mii selector, cameras and microphone.
- **External display** support over AirPlay or a cable.

### iOS

- **JIT** through StikDebug or StosDebug (Universal.js), or the built-in JIT helper. Without JIT,
  Neroli falls back to the slower interpreters.
- Works inside **LiveContainer**.
- Liquid Glass interface on iOS 26, with your data in the Files app.

## Requirements

- An iPhone or iPad on **iOS 16 or later** (arm64).
- **iOS 26** for frame generation and the Liquid Glass design.
- A recent device is strongly recommended. Development and testing happen on an iPhone 16 Pro Max.
- **JIT** for full speed. See [Enabling JIT](#enabling-jit).

## Installing

There are no prebuilt releases yet. [Build the IPA](#building) or use one built by CI, then
install it with a sideloading tool such as SideStore, AltStore or Sideloadly, or add it to
LiveContainer.

Updating keeps your data as long as you install over the existing app: the bundle identifier,
`org.jmillz269.neroli`, does not change between versions.

**Coming from Azahar-iOS:** it had another bundle identifier (`org.azahar-emu.azahar-ios`), so
Neroli installs as a separate app and starts empty. To bring your data along, copy the `Azahar`
folder from **Files › On My iPhone › Azahar-iOS** into **Files › On My iPhone › Neroli** (and the
`ROMs` folder next to it, if you keep games there) before opening Neroli. On its first launch
Neroli moves that `Azahar` folder to `Neroli`. Delete Azahar-iOS once everything is there.

## Enabling JIT

iOS only lets an app generate code while a debugger is attached to it. Neroli needs that for the
CPU recompiler (dynarmic) and the shader JIT. Choose one:

- **StikDebug or StosDebug**: launch Neroli from the debugger app, which attaches and runs the
  Universal.js script.
- **Built-in JIT Helper**: import your device's pairing file in **Settings › General**. Neroli then
  enables JIT itself through a small app extension, using the
  [idevice](https://github.com/jkcoxson/idevice) library.

**Settings › General** shows whether JIT is active.

## Getting started

1. **Dump your games** from your own 3DS. Neroli does not include games, system files or keys, and
   does not help you get them.
2. Import games with the **+** button, or copy them to **Files › On My iPhone › Neroli › ROMs**.
   Supported formats: `.3ds`/`.cci`, `.cxi`, `.3dsx`, `.app`, `.elf`/`.axf`, their compressed
   `.z*` versions, `.bcci`/`.bcxi` bundles (a game with its updates and DLC in one file), and
   `.cia`/`.bcia` to install.
3. Optionally, copy `sysdata`, `nand` and `sdmc` from a desktop Azahar install to
   **Files › Neroli › Neroli**. The folder layout is the same.

Many options can be set per game: open a game's menu in the library and choose **Game Settings**.

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:d8ec75e9073407655e3cd2f2c6a26549706c439afcd875fe276b1ceb1e650781 -->

## Building Neroli 1.2.1 on an Intel Mac

Install CMake 3.25 or later and [Xcode 26.3](https://developer.apple.com/support/xcode/)
on macOS Sequoia 15.6 or later in the 15.x series. If Xcode is installed as `Xcode.app`,
adjust `DEVELOPER_DIR` to match.

```bash
export DEVELOPER_DIR=/Applications/Xcode_26.3.app/Contents/Developer
export BUILD_DIR=build/ios
./.ci/ios.sh verify-toolchain
git submodule update --init --recursive

./.ci/ios.sh configure -DAZAHAR_IOS_VERSION=1.2.1
./.ci/ios.sh build
./.ci/ios.sh package
./.ci/ios.sh verify-ipa 1.2.1
```

This writes `artifacts/Neroli-unsigned.ipa` for arm64 iPhones and iPads on iOS 16 or
later. Sign it before installing. For the built-in JIT helper, run
`./.ci/build-idevice.sh build/idevice-out` before configuration (requires Rust).
If CMake has a cached failed configuration, use a fresh `BUILD_DIR` for all steps.

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:bbfb4d8ebd101dbabd8a6d0fff4db8a488560f33668f0f84cbec5088d8958a4c -->

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:21cfdda825e875b3c9a51d59992cd161747fc4a680f9351a22d09403f1a48162 -->

In GitHub Actions, a branch push builds version `1.2.1`. Download
**ios-unsigned-ipa** after the checks pass. You can also run the **ios** workflow
manually and choose a version. Update the branch build version in the workflow when
the port is updated. The workflow uses `macos-15-intel`, Xcode 26.3, and Apple's
Metal compiler. See the [iOS port's README](src/citra_ios/README.md) for signing details.

<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:430fdf21008f9f37f5bd2393a7c9d6c6f96ca9507a18296a595a455c447398db -->

For a quicker diagnostic, run `./.ci/ios-packaging-probe.sh` on the same Intel Mac
with `DEVELOPER_DIR` set as above. The **iOS packaging probe** GitHub Actions workflow
runs on changes to the probe or packaging script and can be run manually once the
workflow is present on the default branch. It builds a small test app and uses the
same IPA packaging and verification commands. Its temporary IPA is discarded; it does
not build Neroli, validate Metal shaders, or test gameplay.

<!-- /coderabbit-ai-generated:v1 -->

<!-- /coderabbit-ai-generated:v1 -->

<!-- /coderabbit-ai-generated:v1 -->

## Pretendo online multiplayer

In Neroli, open **Settings › System › Online Play Guide** for the iOS setup. You need
your own 3DS system files, Nimbus configured for Pretendo, and a
[Pretendo-supported game](https://pretendo.network/progress). If the game needs
a Pretendo Network ID, use **Open 3DS System Settings** in the guide. Launch the game
<!-- coderabbit-ai-generated:v1 -->

<!-- coderabbit-ai-generated-section:v1:ce24a4fb1c85c00b5cefdbbbdfaadcf10ade0f0a7d0fd85cf269cb8c229ef50e -->

and use its in-game online multiplayer menu.

For local wireless games over the internet, open the game's **Multiplayer** menu. Use
**Browse** with a Citra-compatible HTTPS room directory, or use **Join** with the
host's address and UDP port. A host using **Host** must forward that UDP port to its
device and share its public IPv4 address; some networks cannot accept inbound
connections. Rooms hosted from Neroli are private and are not published to the directory.
Room protocol versions must match.

<!-- /coderabbit-ai-generated:v1 -->

[Pretendo's Azahar guide](https://pretendo.network/docs/install/azahar) covers official
Azahar builds; Neroli is a separate app. To verify on an iPhone or iPad, install your
signed build, complete both Artic Setup passes, select Pretendo in Nimbus, and connect to
a supported game's online mode. Confirm a second player can join and play a match.

<!-- /coderabbit-ai-generated:v1 -->

## Reporting problems

Turn on **Write Log** in **Settings › About**, reproduce the problem, then use **Share Log** and
attach the file to an [issue](https://github.com/JMillz269/Neroli/issues). Include your device,
iOS version, the game, and whether JIT was on.

## Credits

- [Azahar](https://github.com/azahar-emu/azahar) and [Citra](https://github.com/citra-emu/citra)
  and their contributors, whose emulator Neroli is built on.
- [dynarmic](https://github.com/azahar-emu/dynarmic) and
  [oaknut](https://github.com/merryhime/oaknut) by merryhime, the CPU recompiler.
- [idevice](https://github.com/jkcoxson/idevice) by Jackson Coxson, used by the JIT helper.
- [DolphiniOS](https://github.com/OatmealDome/dolphin-ios) and ARMSX3, whose approach the JIT
  helper follows.
- The authors of every library listed in **Settings › About › Licenses**.

## License

Neroli is free software, licensed under the
[GNU General Public License, version 3](LICENSE.txt) or any later version. Some older files from
Azahar and Citra are under the [GPLv2 or later](misc/licenses/gplv2.txt). Third-party components
keep their own licenses, which the app shows under **Settings › About › Licenses**.

Nintendo 3DS is a trademark of Nintendo. Neroli is not affiliated with Nintendo in any way.
