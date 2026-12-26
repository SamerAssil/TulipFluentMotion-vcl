# TulipFluentMotion-VCL (CE) `v1.0.1`

[![Version](https://img.shields.io/badge/Version-1.0.1-FF6F00)](https://github.com/SamerAssil/TulipFluentMotion-vcl/releases)
[![License: MPL 2.0](https://img.shields.io/badge/License-MPL%202.0-brightgreen.svg)](LICENSE)

A standalone, zero-dependency, declarative fluent animation & physics library for **Delphi VCL**.

Built with a **DwmFlush VSync engine** (synced to monitor refresh rate with automatic `TTimer` fallback), **SwiftUI-compatible Spring Physics**, **31 mathematical easing curves**, and **zero component dropping**.

> Full API reference & guide: **[DOCUMENTATION.md](DOCUMENTATION.md)**

---

## Features

- **Zero Component Dropping:** No design-time components required — animate any VCL `TControl` or `TCustomForm` directly in code via `.Motion` or instant one-liners.
- **DwmFlush VSync Heartbeat:** Smooth monitor-synchronized animation loop with automatic `TTimer` fallback, suspending its tick loop when no animations are active.
- **SwiftUI-Parity Spring Physics:** Pre-tuned presets (`TFluentSpring.Smooth`, `Bouncy`, `Snappy`, `Interactive`) plus custom spring parameters (`Response`, `DampingFraction`, `Mass`).
- **31 Easing Curves:** Full mathematical easing suite (`TFluentEase`).
- **Parallel & Sequential Phases:** Chained effects in a phase run in parallel; `.&Then` starts the next sequential phase.
- **Native VCL Effects:** `Move`, `MoveTo`, `SnapTo`, `ResizeTo`, `ResizeWidth`, `ResizeHeight`, `ColorTo`, `Shake`, `Bounce`, `SlideIn`, `SlideOut`, `Wait`, plus Form helpers (`FormFadeIn`, `FormFadeOut`, `FormShake`).
- **Pure Math & Color Helpers:** Use `TFluentSpring`, `TFluentEaseEvaluator`, and `TFluentColorHelper.Lerp` directly in custom `TCanvas` painting (ideal for IDE plugins and custom VCL controls).

---

## Setup

1. Add the following paths to your project's **Search Path** (or IDE Library Path):
   - `Source`
   - `Source\Effects`
2. Add a single unit to your `uses` clause:
   ```pascal
   uses
     Tulip.FluentMotion.VCL;
   ```

---

## Quick Examples

### Instant One-Liners
```pascal
EditPassword.Shake(8, 320);
ButtonSave.Bounce(12, 300);
PanelCard.ColorTo($00F0F8FF, 220);
PanelSidebar.SlideIn(TTransitionDirection.FromLeft, 280);
```

### Declarative Fluent Builder (`.Motion`)
```pascal
PanelPreview.Motion
  .ColorTo($00E8F5E9, 180)
  .MoveTo(120, PanelPreview.Top, 240)
  .WithSpring(TFluentSpring.Snappy)
  .&Then
  .Wait(500)
  .&Then
  .ColorTo(clBtnFace, 200)
  .WithEase(TFluentEase.OutCubic)
  .OnComplete(procedure
    begin
      // Done!
    end)
  .Start;
```

### Form Helpers
```pascal
FormDialog.FormFadeIn(220);
FormDialog.FormShake(10, 320);
```

### Shared Runtime Package (`BPL`) for IDE Plugins & Multi-Package Apps

> [!IMPORTANT]
> **Minimum Version for IDE Plugins (`>= v1.0.1`):** Delphi IDE plugins such as **TulipAwesomeIDE** and **Tulip Error Inline** require **TulipFluentMotion-VCL `v1.0.1` or newer** (which includes the shared `TulipFluentMotionVCL` runtime package and the `TFluentVCLWinVSyncThread` startup fix). If you already have an older copy installed, run `git pull` (or download `v1.0.1+`) and **rebuild `Packages\TulipFluentMotionVCL.dproj`** before building or loading dependent plugins.

When multiple Delphi IDE plugins (e.g., `TulipAwesomeIDE`, `TulipErrorInline`) or modular apps share **TulipFluentMotion-VCL**, build it once as a shared **Runtime-only package** so all packages reference the same units without duplicate-unit conflicts (`Cannot load package ... contains unit ...`):

1. **Build the Runtime Package** (`Win32` and/or `Win64`, `Debug` or `Release`):
   - In RAD Studio: open `Packages\TulipFluentMotionVCL.dproj` and run **Build**.
   - Or via `msbuild` (from a RAD Studio Command Prompt):
     ```bat
     msbuild Packages\TulipFluentMotionVCL.dproj /t:Build /p:Config=Release /p:Platform=Win32
     msbuild Packages\TulipFluentMotionVCL.dproj /t:Build /p:Config=Release /p:Platform=Win64
     ```
   - `{$LIBSUFFIX AUTO}` automatically appends the Delphi version suffix to the output `.bpl` (e.g., `TulipFluentMotionVCL370.bpl`) while keeping the package reference name constant (`TulipFluentMotionVCL`).

2. **Reference in Other Packages:**
   Add `TulipFluentMotionVCL` to your plugin or package `requires` clause instead of compiling the `Source\*.pas` units directly:
   ```pascal
   requires
     rtl,
     vcl,
     TulipFluentMotionVCL;
   ```

3. **Shared Lifecycle Safety:**
   `TFluentMotionEngine` is shared safely across all loaded plugins in the same process (`bds.exe`). Teardown and VSync thread shutdown run automatically in `finalization` when the last dependent package unloads (manual `TFluentMotionEngine.Shutdown` calls are safe no-ops while other plugins still have active animations).

---

## Example Project

Open `examples\01_VCLShowcase\VCLShowcase.dproj` in RAD Studio to explore all built-in animations and physics presets.

---

## License

Licensed under the **Mozilla Public License Version 2.0 (MPL-2.0)**. See [LICENSE](LICENSE) for details.

---

## Author

**Samer Assil** — [github.com/SAMERASSIL](https://github.com/SAMERASSIL)
