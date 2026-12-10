# TulipFluentMotion-VCL (CE) — Documentation

Version: **1.2.0** (`VCL-CE`)  
License: **Mozilla Public License Version 2.0 (MPL-2.0)**

---

## 1. Installation & Setup

1. Add the following folders to your project's **Search Path** (or IDE Library Path):
   - `<path-to-repo>\Source`
   - `<path-to-repo>\Source\Effects`
2. Add a single unit to your `uses` clause in any VCL Form or Frame:
   ```pascal
   uses
     Tulip.FluentMotion.VCL;
   ```
   `Tulip.FluentMotion.VCL` re-exports all core types, interfaces, helpers, and engine classes.

---

## 2. Architecture Overview

- **Zero Component Dropping:** No design-time components are required. Calling `.Motion` or any one-liner attaches a lightweight companion driver to the target `TControl` or `TCustomForm`.
- **ARC Interface Lifetime:** Builders (`IMotionBuilder`), phases (`IMotionPhase`), and effects (`IMotionEffect`) are reference-counted interfaces — never free them manually.
- **Display Sync Engine (`TFluentMotionEngine`):** Uses `DwmFlush` VSync on Windows with an automatic `TTimer` fallback when DWM is unavailable, and suspends its tick loop when no animations are active.
- **Parallel vs. Sequential Execution:**
  - Effects chained together run **in parallel** within the same phase.
  - `.&Then` starts a new **sequential** phase that begins after the previous phase finishes.

---

## 3. Instant One-Liners (`TControl` Helper)

Available directly on any `Vcl.Controls.TControl`:

| Method | Signature | Description |
| :--- | :--- | :--- |
| `Shake` | `Shake(AIntensity: Integer = 8; ADurationMs: Cardinal = 320)` | Horizontal validation shake |
| `Bounce` | `Bounce(AHeight: Integer = 16; ADurationMs: Cardinal = 320)` | Vertical bounce micro-interaction |
| `Move` | `Move(ADeltaX, ADeltaY: Integer; ADurationMs: Cardinal = 250)` | Relative translation by delta pixels |
| `MoveTo` | `MoveTo(ATargetX, ATargetY: Integer; ADurationMs: Cardinal = 250; AAnchor: TMotionAnchor = TopLeft)` | Absolute move to target coordinates |
| `SnapTo` | `SnapTo(ATargetX, ATargetY: Integer; AAnchor: TMotionAnchor = TopLeft)` | Instant aligned placement |
| `SnapTo` | `SnapTo(ATargetControl: TControl; AAnchor: TMotionAnchor = Center)` | Instant alignment to another control |
| `ResizeTo` | `ResizeTo(ATargetWidth, ATargetHeight: Integer; ADurationMs: Cardinal = 250; AAnchor: TResizeAnchor = TopLeft)` | Smooth width & height resize |
| `ResizeWidth` | `ResizeWidth(ATargetWidth: Integer; ADurationMs: Cardinal = 250; AAnchor: TResizeAnchor = TopLeft)` | Smooth width resize |
| `ResizeHeight` | `ResizeHeight(ATargetHeight: Integer; ADurationMs: Cardinal = 250; AAnchor: TResizeAnchor = TopLeft)` | Smooth height resize |
| `ColorTo` | `ColorTo(ATargetColor: TColor; ADurationMs: Cardinal = 250)` | Smooth `TColor` transition (`TPanel`, `TShape`, `TForm`, or any control with a `Color` property) |
| `SlideIn` | `SlideIn(ADirection: TTransitionDirection = FromLeft; ADurationMs: Cardinal = 300)` | Slide-in entrance transition |
| `SlideOut` | `SlideOut(ADirection: TTransitionDirection = FromRight; ADurationMs: Cardinal = 300)` | Slide-out exit transition |

### Playback Control Helpers on `TControl`
- `Control.StopMotion;`
- `Control.ResetMotion;`
- `Control.PauseMotion;`
- `Control.ResumeMotion;`

---

## 4. Fluent Builder API (`Control.Motion`)

### Timing, Physics & Playback
- `.Duration(ADurationMs: Cardinal)`
- `.Delay(ADelayMs: Cardinal)`
- `.Speed(ASpeed: Single)` — playback speed multiplier (e.g., `0.5` slow, `2.0` fast)
- `.WithEase(AEase: TFluentEase)` — applies easing to the current effect
- `.WithSpring(ASpring: TFluentSpring)` — applies spring physics to the current effect
- `.PhaseEase(AEase: TFluentEase)` — applies easing to all effects in the current phase
- `.PhaseSpring(ASpring: TFluentSpring)` — applies spring physics to all effects in the current phase
- `.RepeatCount(ACount: Integer)`
- `.RepeatForever(AAutoreverse: Boolean = True)`
- `.Autoreverse(AEnabled: Boolean = True)`
- `.Anchor(AAnchor: TMotionAnchor)` / `.Anchor(ACustomPoint: TPointF)`

### Position, Layout & Effects
- `.Move(ADeltaX, ADeltaY, ADurationMs)` / `.MoveX(ADeltaX, ADurationMs)` / `.MoveY(ADeltaY, ADurationMs)`
- `.MoveTo(ATargetX, ATargetY, ADurationMs, AAnchor)` / `.MoveTo(ATargetPoint, ADurationMs, AAnchor)`
- `.ResizeTo(ATargetWidth, ATargetHeight, ADurationMs, AAnchor)` / `.ResizeWidth(...)` / `.ResizeHeight(...)`
- `.ColorTo(ATargetColor, ADurationMs)` / `.ColorTo(AFromColor, ATargetColor, ADurationMs)` / `.ColorFromTo(...)`
- `.Shake(AIntensity, ADurationMs)` / `.Bounce(AHeight, ADurationMs)`
- `.SlideIn(ADirection, ADistance, ADurationMs)` / `.SlideOut(ADirection, ADistance, ADurationMs)`

### Sequencing & Callbacks
- `.Wait(AWaitMs: Cardinal)` — pause between phases
- `.&Then` — start the next sequential phase
- `.ThenDo(ACallback: TMotionCallback)` — run a procedure at that point in the sequence
- `.OnProgress(ACallback: TMotionProgressCallback)` — receive `0.0 .. 1.0` progress updates
- `.OnComplete(ACallback: TMotionCallback)` — run when the animation completes
- `.Start` / `.Stop` / `.Reset` / `.Pause` / `.Resume` / `.Seek(AProgress: Single)`

### Example: Parallel + Sequential Chain
```pascal
PanelCard.Motion
  // Phase 1 (Parallel): move and change color together
  .MoveTo(220, PanelCard.Top, 260)
  .ColorTo($00E8F5E9, 260)
  .PhaseSpring(TFluentSpring.Snappy)
  .&Then
  // Phase 2: wait 600ms
  .Wait(600)
  .&Then
  // Phase 3: return color smoothly
  .ColorTo(clBtnFace, 220)
  .WithEase(TFluentEase.OutCubic)
  .OnComplete(procedure
    begin
      StatusBar1.SimpleText := 'Animation finished';
    end)
  .Start;
```

> **Tip for `TPanel` and `ColorTo`:** Under VCL Styles, set `Panel.ParentBackground := False` and `Panel.StyleElements := []` (or exclude `seClient`) so Windows themes do not override `Panel.Color`.

---

## 5. Form Helpers (`TCustomForm`)

```pascal
FormDialog.FormFadeIn(220);
FormDialog.FormFadeOut(200, procedure
  begin
    FormDialog.Close;
  end);
FormDialog.FormShake(10, 320);
```

---

## 6. Spring Physics & Easing Curves

### Spring Presets (`TFluentSpring`)
- `TFluentSpring.Smooth` — gentle settle (`response: 0.45, dampingFraction: 0.82`)
- `TFluentSpring.Bouncy` — playful overshoot (`response: 0.38, dampingFraction: 0.52`)
- `TFluentSpring.Snappy` — crisp UI response (`response: 0.25, dampingFraction: 0.90`)
- `TFluentSpring.Interactive` — fast tracking (`response: 0.15, dampingFraction: 0.86`)
- Custom: `TFluentSpring.Create(AResponse, ADampingFraction, AMass)`

### Easing Curves (`TFluentEase` — 31 Curves)
`Linear`, `InQuad`, `OutQuad`, `InOutQuad`, `InCubic`, `OutCubic`, `InOutCubic`, `InQuart`, `OutQuart`, `InOutQuart`, `InQuint`, `OutQuint`, `InOutQuint`, `InSine`, `OutSine`, `InOutSine`, `InExpo`, `OutExpo`, `InOutExpo`, `InCirc`, `OutCirc`, `InOutCirc`, `InBack`, `OutBack`, `InOutBack`, `InElastic`, `OutElastic`, `InOutElastic`, `InBounce`, `OutBounce`, `InOutBounce`.

---

## 7. Pure Math & Color Helpers (For Custom `TCanvas` Painting)

If you paint custom graphics directly on a `TCanvas` (for example in custom VCL controls or RAD Studio IDE plugins), you can use `Tulip.FluentMotion.VCL.Types` directly without starting the animation engine:

```pascal
uses
  Tulip.FluentMotion.VCL.Types;

var
  T: Single;
  BlendedColor: TColor;
begin
  T := TFluentEaseEvaluator.Evaluate(TFluentEase.OutCubic, ElapsedMs / 180.0);
  BlendedColor := TFluentColorHelper.Lerp(clWhite, clRed, T);
end;
```

---

## 8. Engine Settings & Clean BPL Shutdown

```pascal
// Adjust global playback speed (default 1.0)
TFluentMotionEngine.Instance.TimeScale := 1.0;

// Toggle DwmFlush VSync vs TTimer fallback
TFluentMotionEngine.Instance.UseVSync := True;

// In Design-Time IDE packages (BPL), shut down cleanly on unload:
TFluentMotionEngine.Shutdown;
```
