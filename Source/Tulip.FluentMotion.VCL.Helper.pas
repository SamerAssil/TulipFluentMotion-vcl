{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Helper
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Helper;

interface

uses
  System.SysUtils,
  System.Types,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Graphics,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Builder,
  Tulip.FluentMotion.VCL.FormDriver;

type
  { Class Helper for Vcl.Controls.TControl }
  TFluentMotionControlHelper = class helper for TControl
  public
    function Motion: IMotionBuilder;
    procedure StopMotion;
    procedure ResetMotion;
    procedure PauseMotion;
    procedure ResumeMotion;

    { One-Liners }
    procedure Shake(const AIntensity: Integer = 8; const ADurationMs: Cardinal = 320);
    procedure Bounce(const AHeight: Integer = 16; const ADurationMs: Cardinal = 320);
    procedure Move(const ADeltaX, ADeltaY: Integer; const ADurationMs: Cardinal = 250);
    procedure MoveTo(const ATargetX, ATargetY: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft);
    procedure SnapTo(const ATargetX, ATargetY: Integer; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft); overload;
    procedure SnapTo(const ATargetControl: TControl; const AAnchor: TMotionAnchor = TMotionAnchor.Center); overload;
    procedure ResizeTo(const ATargetWidth, ATargetHeight: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.TopLeft);
    procedure ResizeWidth(const ATargetWidth: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.TopLeft);
    procedure ResizeHeight(const ATargetHeight: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.TopLeft);
    procedure ColorTo(const ATargetColor: TColor; const ADurationMs: Cardinal = 250);
    procedure SlideIn(const ADirection: TTransitionDirection = TTransitionDirection.FromLeft; const ADurationMs: Cardinal = 300);
    procedure SlideOut(const ADirection: TTransitionDirection = TTransitionDirection.FromRight; const ADurationMs: Cardinal = 300);

    { Anchor Geometry Helpers }
    function GetAnchorPoint(const AAnchor: TMotionAnchor; const AIncludePosition: Boolean = True): TPoint;
  end;

  { Class Helper for Vcl.Forms.TCustomForm }
  TFluentMotionFormHelper = class helper for TCustomForm
  public
    procedure FormFadeIn(const ADurationMs: Cardinal = 250; const AOnComplete: TMotionCallback = nil);
    procedure FormFadeOut(const ADurationMs: Cardinal = 250; const AOnComplete: TMotionCallback = nil);
    procedure FormShake(const AIntensity: Integer = 10; const ADurationMs: Cardinal = 350; const AOnComplete: TMotionCallback = nil);
  end;

implementation

{ TFluentMotionControlHelper }

function TFluentMotionControlHelper.Motion: IMotionBuilder;
begin
  Result := TFluentMotionBuilder.Create(Self);
end;

procedure TFluentMotionControlHelper.StopMotion;
begin
  Motion.Stop;
end;

procedure TFluentMotionControlHelper.ResetMotion;
begin
  Motion.Reset;
end;

procedure TFluentMotionControlHelper.PauseMotion;
begin
  Motion.Pause;
end;

procedure TFluentMotionControlHelper.ResumeMotion;
begin
  Motion.Resume;
end;

procedure TFluentMotionControlHelper.Shake(const AIntensity: Integer; const ADurationMs: Cardinal);
begin
  Motion.Shake(AIntensity, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.Bounce(const AHeight: Integer; const ADurationMs: Cardinal);
begin
  Motion.Bounce(AHeight, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.Move(const ADeltaX, ADeltaY: Integer; const ADurationMs: Cardinal);
begin
  Motion.Move(ADeltaX, ADeltaY, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.MoveTo(const ATargetX, ATargetY: Integer; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  Motion.MoveTo(ATargetX, ATargetY, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.SnapTo(const ATargetX, ATargetY: Integer; const AAnchor: TMotionAnchor);
begin
  Motion.SnapTo(ATargetX, ATargetY, AAnchor);
end;

procedure TFluentMotionControlHelper.SnapTo(const ATargetControl: TControl; const AAnchor: TMotionAnchor);
begin
  Motion.SnapTo(ATargetControl, AAnchor);
end;

procedure TFluentMotionControlHelper.ResizeTo(const ATargetWidth, ATargetHeight: Integer; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor);
begin
  Motion.ResizeTo(ATargetWidth, ATargetHeight, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.ResizeWidth(const ATargetWidth: Integer; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor);
begin
  Motion.ResizeWidth(ATargetWidth, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.ResizeHeight(const ATargetHeight: Integer; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor);
begin
  Motion.ResizeHeight(ATargetHeight, ADurationMs, AAnchor).Start;
end;

procedure TFluentMotionControlHelper.ColorTo(const ATargetColor: TColor; const ADurationMs: Cardinal);
begin
  Motion.ColorTo(ATargetColor, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.SlideIn(const ADirection: TTransitionDirection; const ADurationMs: Cardinal);
begin
  Motion.SlideIn(ADirection, 0, ADurationMs).Start;
end;

procedure TFluentMotionControlHelper.SlideOut(const ADirection: TTransitionDirection; const ADurationMs: Cardinal);
begin
  Motion.SlideOut(ADirection, 0, ADurationMs).Start;
end;

function TFluentMotionControlHelper.GetAnchorPoint(const AAnchor: TMotionAnchor; const AIncludePosition: Boolean): TPoint;
var
  LNorm: TPointF;
begin
  LNorm := AAnchor.ToPointF;
  if AIncludePosition then
    Result := Point(Left + Round(Width * LNorm.X), Top + Round(Height * LNorm.Y))
  else
    Result := Point(Round(Width * LNorm.X), Round(Height * LNorm.Y));
end;

{ TFluentMotionFormHelper }

procedure TFluentMotionFormHelper.FormFadeIn(const ADurationMs: Cardinal; const AOnComplete: TMotionCallback);
begin
  TFluentMotionFormDriver.GetOrCreate(Self).FadeIn(ADurationMs, AOnComplete);
end;

procedure TFluentMotionFormHelper.FormFadeOut(const ADurationMs: Cardinal; const AOnComplete: TMotionCallback);
begin
  TFluentMotionFormDriver.GetOrCreate(Self).FadeOut(ADurationMs, AOnComplete);
end;

procedure TFluentMotionFormHelper.FormShake(const AIntensity: Integer; const ADurationMs: Cardinal; const AOnComplete: TMotionCallback);
begin
  TFluentMotionFormDriver.GetOrCreate(Self).Shake(AIntensity, ADurationMs, AOnComplete);
end;

end.
