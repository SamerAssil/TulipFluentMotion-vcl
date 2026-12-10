{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Types
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Types;

interface

uses
  System.SysUtils,
  System.Math,
  System.Types,
  Winapi.Windows,
  Vcl.Graphics;

type
  {$SCOPEDENUMS ON}
  { Standard Easing Curves (All 31 Curves) }
  TFluentEase = (
    Linear,
    InQuad,
    OutQuad,
    InOutQuad,
    InCubic,
    OutCubic,
    InOutCubic,
    InQuart,
    OutQuart,
    InOutQuart,
    InQuint,
    OutQuint,
    InOutQuint,
    InSine,
    OutSine,
    InOutSine,
    InExpo,
    OutExpo,
    InOutExpo,
    InCirc,
    OutCirc,
    InOutCirc,
    InBack,
    OutBack,
    InOutBack,
    InElastic,
    OutElastic,
    InOutElastic,
    InBounce,
    OutBounce,
    InOutBounce
  );

  { Spring Physics Configuration (SwiftUI-compatible response & dampingFraction) }
  TFluentSpring = record
  private
    FResponse: Single;
    FDampingFraction: Single;
    FStiffness: Single;
    FDamping: Single;
    FMass: Single;
    FW0: Single;
    FDampedW: Single;
    FDecayRate: Single;
    FSinCoeff: Single;
    FDampingRegime: Byte; // 0=Under, 1=Critical, 2=Over
  public
    constructor Create(const AResponse: Single; const ADampingFraction: Single; const AMass: Single = 1.0);

    class function Smooth: TFluentSpring; static;
    class function Bouncy: TFluentSpring; static;
    class function Snappy: TFluentSpring; static;
    class function Interactive: TFluentSpring; static;

    { Solves the spring position at elapsed time t (seconds) from 0.0 to 1.0 target }
    function Solve(const AElapsedTimeSec: Single): Single;

    property Response: Single read FResponse;
    property DampingFraction: Single read FDampingFraction;
    property Stiffness: Single read FStiffness;
    property Damping: Single read FDamping;
    property Mass: Single read FMass;
  end;

  { Slide Transition Direction }
  TTransitionDirection = (
    FromLeft,
    FromRight,
    FromTop,
    FromBottom
  );

  { Motion Anchor Points (for MoveTo, SnapTo, ResizeTo) }
  TMotionAnchor = (
    TopLeft,
    TopCenter,
    TopRight,
    CenterLeft,
    Center,
    CenterRight,
    BottomLeft,
    BottomCenter,
    BottomRight,
    Custom
  );

  TMotionAnchorHelper = record helper for TMotionAnchor
    function ToPointF(const ACustomPoint: TPointF): TPointF; overload;
    function ToPointF: TPointF; overload;
    function GetPoint(const ARect: TRectF; const ACustomPoint: TPointF): TPointF; overload;
    function GetPoint(const ARect: TRectF): TPointF; overload;
  end;

  { Resize Anchor Points }
  TResizeAnchor = (
    TopLeft,
    TopCenter,
    TopRight,
    CenterLeft,
    Center,
    CenterRight,
    BottomLeft,
    BottomCenter,
    BottomRight
  );

  TResizeAnchorHelper = record helper for TResizeAnchor
    function ToMotionAnchor: TMotionAnchor;
    function ToPointF: TPointF;
  end;

  { Mathematical Easing Evaluator }
  TFluentEaseEvaluator = class
  public
    class function Evaluate(const AEase: TFluentEase; const T: Single): Single; static;
  end;

  { Native VCL TColor Interpolation Helper }
  TFluentColorHelper = class
  public
    class function Lerp(const AFrom, ATo: TColor; const T: Single): TColor; static;
  end;

implementation

const
  PI_VAL = 3.14159265358979323846;

{ TFluentSpring }

constructor TFluentSpring.Create(const AResponse, ADampingFraction, AMass: Single);
begin
  FResponse := Max(0.05, AResponse);
  FDampingFraction := Max(0.01, ADampingFraction);
  FMass := Max(0.1, AMass);

  FW0 := (2.0 * PI_VAL) / FResponse;
  FStiffness := FW0 * FW0 * FMass;
  FDamping := 2.0 * FDampingFraction * FW0 * FMass;

  if FDampingFraction < 0.999 then
  begin
    FDampingRegime := 0;
    FDampedW := FW0 * Sqrt(1.0 - (FDampingFraction * FDampingFraction));
    FDecayRate := -FDampingFraction * FW0;
    FSinCoeff := (FDampingFraction * FW0) / FDampedW;
  end
  else if FDampingFraction <= 1.001 then
  begin
    FDampingRegime := 1;
    FDampedW := 0.0;
    FDecayRate := -FW0;
    FSinCoeff := 0.0;
  end
  else
  begin
    FDampingRegime := 2;
    FDampedW := FW0 * Sqrt((FDampingFraction * FDampingFraction) - 1.0);
    FDecayRate := -FDampingFraction * FW0;
    FSinCoeff := (FDampingFraction * FW0) / FDampedW;
  end;
end;

class function TFluentSpring.Smooth: TFluentSpring;
begin
  Result := TFluentSpring.Create(0.45, 0.82, 1.0);
end;

class function TFluentSpring.Bouncy: TFluentSpring;
begin
  Result := TFluentSpring.Create(0.38, 0.52, 1.0);
end;

class function TFluentSpring.Snappy: TFluentSpring;
begin
  Result := TFluentSpring.Create(0.25, 0.90, 1.0);
end;

class function TFluentSpring.Interactive: TFluentSpring;
begin
  Result := TFluentSpring.Create(0.15, 0.86, 1.0);
end;

function TFluentSpring.Solve(const AElapsedTimeSec: Single): Single;
var
  T, Decay, Angle, R1, R2, C1, C2: Single;
begin
  if AElapsedTimeSec <= 0.0 then
    Exit(0.0);

  if FW0 <= 0.0 then
    Exit(1.0);

  T := AElapsedTimeSec;
  case FDampingRegime of
    0:
      begin
        Decay := Exp(FDecayRate * T);
        Angle := FDampedW * T;
        Result := 1.0 - Decay * (Cos(Angle) + FSinCoeff * Sin(Angle));
      end;
    1:
      begin
        Decay := Exp(FDecayRate * T);
        Result := 1.0 - Decay * (1.0 + FW0 * T);
      end;
  else
    begin
      R1 := FDecayRate + FDampedW;
      R2 := FDecayRate - FDampedW;
      C1 := R2 / (R2 - R1);
      C2 := -R1 / (R2 - R1);
      Result := 1.0 - (C1 * Exp(R1 * T) + C2 * Exp(R2 * T));
    end;
  end;
end;

{ TMotionAnchorHelper }

function TMotionAnchorHelper.ToPointF(const ACustomPoint: TPointF): TPointF;
begin
  case Self of
    TMotionAnchor.TopLeft:      Result := PointF(0.0, 0.0);
    TMotionAnchor.TopCenter:    Result := PointF(0.5, 0.0);
    TMotionAnchor.TopRight:     Result := PointF(1.0, 0.0);
    TMotionAnchor.CenterLeft:   Result := PointF(0.0, 0.5);
    TMotionAnchor.Center:       Result := PointF(0.5, 0.5);
    TMotionAnchor.CenterRight:  Result := PointF(1.0, 0.5);
    TMotionAnchor.BottomLeft:   Result := PointF(0.0, 1.0);
    TMotionAnchor.BottomCenter: Result := PointF(0.5, 1.0);
    TMotionAnchor.BottomRight:  Result := PointF(1.0, 1.0);
    TMotionAnchor.Custom:       Result := ACustomPoint;
  else
    Result := PointF(0.5, 0.5);
  end;
end;

function TMotionAnchorHelper.ToPointF: TPointF;
begin
  Result := ToPointF(PointF(0.5, 0.5));
end;

function TMotionAnchorHelper.GetPoint(const ARect: TRectF; const ACustomPoint: TPointF): TPointF;
var
  LNorm: TPointF;
begin
  LNorm := ToPointF(ACustomPoint);
  Result := PointF(
    ARect.Left + (ARect.Width * LNorm.X),
    ARect.Top + (ARect.Height * LNorm.Y)
  );
end;

function TMotionAnchorHelper.GetPoint(const ARect: TRectF): TPointF;
begin
  Result := GetPoint(ARect, PointF(0.5, 0.5));
end;

{ TResizeAnchorHelper }

function TResizeAnchorHelper.ToMotionAnchor: TMotionAnchor;
begin
  case Self of
    TResizeAnchor.TopLeft:      Result := TMotionAnchor.TopLeft;
    TResizeAnchor.TopCenter:    Result := TMotionAnchor.TopCenter;
    TResizeAnchor.TopRight:     Result := TMotionAnchor.TopRight;
    TResizeAnchor.CenterLeft:   Result := TMotionAnchor.CenterLeft;
    TResizeAnchor.Center:       Result := TMotionAnchor.Center;
    TResizeAnchor.CenterRight:  Result := TMotionAnchor.CenterRight;
    TResizeAnchor.BottomLeft:   Result := TMotionAnchor.BottomLeft;
    TResizeAnchor.BottomCenter: Result := TMotionAnchor.BottomCenter;
    TResizeAnchor.BottomRight:  Result := TMotionAnchor.BottomRight;
  else
    Result := TMotionAnchor.Center;
  end;
end;

function TResizeAnchorHelper.ToPointF: TPointF;
begin
  Result := ToMotionAnchor.ToPointF;
end;

{ TFluentEaseEvaluator }

class function TFluentEaseEvaluator.Evaluate(const AEase: TFluentEase; const T: Single): Single;
const
  C1 = 1.70158;
  C2 = C1 * 1.525;
  C3 = C1 + 1.0;
  C4 = (2.0 * PI_VAL) / 3.0;
  C5 = (2.0 * PI_VAL) / 4.5;
  N1 = 7.5625;
  D1 = 2.75;
var
  X, X2: Single;

  function BounceOut(V: Single): Single;
  begin
    if V < (1.0 / D1) then
      Result := N1 * V * V
    else if V < (2.0 / D1) then
    begin
      V := V - (1.5 / D1);
      Result := N1 * V * V + 0.75;
    end
    else if V < (2.5 / D1) then
    begin
      V := V - (2.25 / D1);
      Result := N1 * V * V + 0.9375;
    end
    else
    begin
      V := V - (2.625 / D1);
      Result := N1 * V * V + 0.984375;
    end;
  end;

begin
  X := EnsureRange(T, 0.0, 1.0);
  case AEase of
    TFluentEase.Linear:
      Result := X;

    TFluentEase.InQuad:
      Result := X * X;
    TFluentEase.OutQuad:
      Result := 1.0 - (1.0 - X) * (1.0 - X);
    TFluentEase.InOutQuad:
      if X < 0.5 then Result := 2.0 * X * X
      else Result := 1.0 - Power(-2.0 * X + 2.0, 2.0) / 2.0;

    TFluentEase.InCubic:
      Result := X * X * X;
    TFluentEase.OutCubic:
      Result := 1.0 - Power(1.0 - X, 3.0);
    TFluentEase.InOutCubic:
      if X < 0.5 then Result := 4.0 * X * X * X
      else Result := 1.0 - Power(-2.0 * X + 2.0, 3.0) / 2.0;

    TFluentEase.InQuart:
      Result := X * X * X * X;
    TFluentEase.OutQuart:
      Result := 1.0 - Power(1.0 - X, 4.0);
    TFluentEase.InOutQuart:
      if X < 0.5 then Result := 8.0 * X * X * X * X
      else Result := 1.0 - Power(-2.0 * X + 2.0, 4.0) / 2.0;

    TFluentEase.InQuint:
      Result := X * X * X * X * X;
    TFluentEase.OutQuint:
      Result := 1.0 - Power(1.0 - X, 5.0);
    TFluentEase.InOutQuint:
      if X < 0.5 then Result := 16.0 * X * X * X * X * X
      else Result := 1.0 - Power(-2.0 * X + 2.0, 5.0) / 2.0;

    TFluentEase.InSine:
      Result := 1.0 - Cos((X * PI_VAL) / 2.0);
    TFluentEase.OutSine:
      Result := Sin((X * PI_VAL) / 2.0);
    TFluentEase.InOutSine:
      Result := -(Cos(PI_VAL * X) - 1.0) / 2.0;

    TFluentEase.InExpo:
      if X <= 0.0 then Result := 0.0
      else Result := Power(2.0, 10.0 * X - 10.0);
    TFluentEase.OutExpo:
      if X >= 1.0 then Result := 1.0
      else Result := 1.0 - Power(2.0, -10.0 * X);
    TFluentEase.InOutExpo:
      if X <= 0.0 then Result := 0.0
      else if X >= 1.0 then Result := 1.0
      else if X < 0.5 then Result := Power(2.0, 20.0 * X - 10.0) / 2.0
      else Result := (2.0 - Power(2.0, -20.0 * X + 10.0)) / 2.0;

    TFluentEase.InCirc:
      Result := 1.0 - Sqrt(Max(0.0, 1.0 - X * X));
    TFluentEase.OutCirc:
      Result := Sqrt(Max(0.0, 1.0 - Power(X - 1.0, 2.0)));
    TFluentEase.InOutCirc:
      if X < 0.5 then
        Result := (1.0 - Sqrt(Max(0.0, 1.0 - Power(2.0 * X, 2.0)))) / 2.0
      else
        Result := (Sqrt(Max(0.0, 1.0 - Power(-2.0 * X + 2.0, 2.0))) + 1.0) / 2.0;

    TFluentEase.InBack:
      Result := C3 * X * X * X - C1 * X * X;
    TFluentEase.OutBack:
      begin
        X2 := X - 1.0;
        Result := 1.0 + C3 * X2 * X2 * X2 + C1 * X2 * X2;
      end;
    TFluentEase.InOutBack:
      if X < 0.5 then
        Result := (Power(2.0 * X, 2.0) * ((C2 + 1.0) * 2.0 * X - C2)) / 2.0
      else
        Result := (Power(2.0 * X - 2.0, 2.0) * ((C2 + 1.0) * (X * 2.0 - 2.0) + C2) + 2.0) / 2.0;

    TFluentEase.InElastic:
      if X <= 0.0 then Result := 0.0
      else if X >= 1.0 then Result := 1.0
      else Result := -Power(2.0, 10.0 * X - 10.0) * Sin((X * 10.0 - 10.75) * C4);
    TFluentEase.OutElastic:
      if X <= 0.0 then Result := 0.0
      else if X >= 1.0 then Result := 1.0
      else Result := Power(2.0, -10.0 * X) * Sin((X * 10.0 - 0.75) * C4) + 1.0;
    TFluentEase.InOutElastic:
      if X <= 0.0 then Result := 0.0
      else if X >= 1.0 then Result := 1.0
      else if X < 0.5 then
        Result := -(Power(2.0, 20.0 * X - 10.0) * Sin((20.0 * X - 11.125) * C5)) / 2.0
      else
        Result := (Power(2.0, -20.0 * X + 10.0) * Sin((20.0 * X - 11.125) * C5)) / 2.0 + 1.0;

    TFluentEase.InBounce:
      Result := 1.0 - BounceOut(1.0 - X);
    TFluentEase.OutBounce:
      Result := BounceOut(X);
    TFluentEase.InOutBounce:
      if X < 0.5 then
        Result := (1.0 - BounceOut(1.0 - 2.0 * X)) / 2.0
      else
        Result := (1.0 + BounceOut(2.0 * X - 1.0)) / 2.0;
  else
    Result := X;
  end;
end;

{ TFluentColorHelper }

class function TFluentColorHelper.Lerp(const AFrom, ATo: TColor; const T: Single): TColor;
var
  LFromRGB, LToRGB: Longint;
  R1, G1, B1, R2, G2, B2: Byte;
  R, G, B: Byte;
  P: Single;
begin
  P := EnsureRange(T, 0.0, 1.0);
  LFromRGB := ColorToRGB(AFrom);
  LToRGB := ColorToRGB(ATo);

  R1 := GetRValue(LFromRGB);
  G1 := GetGValue(LFromRGB);
  B1 := GetBValue(LFromRGB);

  R2 := GetRValue(LToRGB);
  G2 := GetGValue(LToRGB);
  B2 := GetBValue(LToRGB);

  R := EnsureRange(Round(R1 + (R2 - R1) * P), 0, 255);
  G := EnsureRange(Round(G1 + (G2 - G1) * P), 0, 255);
  B := EnsureRange(Round(B1 + (B2 - B1) * P), 0, 255);

  Result := RGB(R, G, B);
end;

end.
