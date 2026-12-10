{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Effect.Translate
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Effect.Translate;

interface

uses
  System.SysUtils,
  System.Math,
  System.Types,
  Vcl.Controls,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Effect.Base;

type
  { Animates Left/Top position of a VCL TControl (Relative, Absolute with Anchor, or Vertical Bounce) }
  TFluentTranslateEffect = class(TFluentMotionEffectBase)
  private
    FIsRelative: Boolean;
    FIsBounce: Boolean;
    FBounceHeight: Integer;
    FTargetX: Integer;
    FTargetY: Integer;
    FStartX: Integer;
    FStartY: Integer;
    FEndX: Integer;
    FEndY: Integer;
  protected
    procedure DoStart; override;
    procedure DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single); override;
    procedure DoFinish; override;
    procedure DoReset; override;
    function CalculateProgress(const AElapsedSec: Single): Single; override;
  public
    constructor CreateRelative(const ADeltaX, ADeltaY: Integer; const ADurationMs: Cardinal = 250);
    constructor CreateAbsolute(const ATargetX, ATargetY: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft);
    constructor CreateBounce(const AHeight: Integer = 16; const ADurationMs: Cardinal = 320);
  end;

implementation

{ TFluentTranslateEffect }

constructor TFluentTranslateEffect.CreateRelative(const ADeltaX, ADeltaY: Integer; const ADurationMs: Cardinal);
begin
  inherited Create(ADurationMs);
  FIsRelative := True;
  FIsBounce := False;
  FTargetX := ADeltaX;
  FTargetY := ADeltaY;
end;

constructor TFluentTranslateEffect.CreateAbsolute(const ATargetX, ATargetY: Integer; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor);
begin
  inherited Create(ADurationMs);
  FIsRelative := False;
  FIsBounce := False;
  FTargetX := ATargetX;
  FTargetY := ATargetY;
  FAnchor := AAnchor;
end;

constructor TFluentTranslateEffect.CreateBounce(const AHeight: Integer; const ADurationMs: Cardinal);
begin
  inherited Create(ADurationMs);
  FIsRelative := True;
  FIsBounce := True;
  FBounceHeight := AHeight;
  FEase := TFluentEase.Linear;
end;

function TFluentTranslateEffect.CalculateProgress(const AElapsedSec: Single): Single;
var
  TotalSec: Single;
begin
  if FIsBounce then
  begin
    TotalSec := Max(0.001, FDurationMs / 1000.0);
    Result := EnsureRange(AElapsedSec / TotalSec, 0.0, 1.0);
  end
  else
    Result := inherited CalculateProgress(AElapsedSec);
end;

procedure TFluentTranslateEffect.DoStart;
var
  LNorm: TPointF;
begin
  if not Assigned(FControl) then
    Exit;

  PrepareLayoutOverride;
  FStartX := FControl.Left;
  FStartY := FControl.Top;

  if FIsBounce then
  begin
    FEndX := FStartX;
    FEndY := FStartY;
  end
  else if FIsRelative then
  begin
    FEndX := FStartX + FTargetX;
    FEndY := FStartY + FTargetY;
  end
  else
  begin
    LNorm := GetAnchorPoint;
    FEndX := FTargetX - Round(FControl.Width * LNorm.X);
    FEndY := FTargetY - Round(FControl.Height * LNorm.Y);
  end;
end;

procedure TFluentTranslateEffect.DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single);
var
  NewX, NewY: Integer;
  JumpOffset: Single;
begin
  if not Assigned(FControl) then
    Exit;

  if FIsBounce then
  begin
    // Smooth parabolic bounce upward and back to baseline
    JumpOffset := Sin(AProgress * Pi) * FBounceHeight;
    FControl.SetBounds(FStartX, FStartY - Round(JumpOffset), FControl.Width, FControl.Height);
  end
  else
  begin
    NewX := Round(FStartX + (FEndX - FStartX) * AProgress);
    NewY := Round(FStartY + (FEndY - FStartY) * AProgress);
    FControl.SetBounds(NewX, NewY, FControl.Width, FControl.Height);
  end;
end;

procedure TFluentTranslateEffect.DoFinish;
begin
  if not Assigned(FControl) then
    Exit;

  if FIsBounce then
  begin
    FControl.SetBounds(FStartX, FStartY, FControl.Width, FControl.Height);
    RestoreLayoutOverride;
  end
  else if FIsReversed then
    FControl.SetBounds(FStartX, FStartY, FControl.Width, FControl.Height)
  else
    FControl.SetBounds(FEndX, FEndY, FControl.Width, FControl.Height);
end;

procedure TFluentTranslateEffect.DoReset;
begin
  if Assigned(FControl) then
    FControl.SetBounds(FStartX, FStartY, FControl.Width, FControl.Height);
  inherited DoReset;
end;

end.
