# TulipFluentMotion-VCL (CE)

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

### Clean Shutdown in Design-Time Packages (BPL)
If used inside a RAD Studio IDE plugin (`{$DESIGNONLY}`), call `TFluentMotionEngine.Shutdown;` in your package's `finalization` / `Unregister` routine so the VSync thread exits cleanly on BPL unload.

---

## Example Project

Open `examples\01_VCLShowcase\VCLShowcase.dproj` in RAD Studio to explore all built-in animations and physics presets.

---

## License

Licensed under the **Mozilla Public License Version 2.0 (MPL-2.0)**. See [LICENSE](LICENSE) for details.

---

## Author

**Samer Assil** — [github.com/SAMERASSIL](https://github.com/SAMERASSIL)
