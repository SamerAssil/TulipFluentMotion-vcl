{*******************************************************************************
  TulipFluentMotion VCL - Lightweight Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Effect.Shake
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Effect.Shake;

interface

uses
  System.SysUtils,
  System.Math,
  Vcl.Controls,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Effect.Base;

type
  { Horizontal damped sine shake micro-interaction for VCL controls }
  TFluentShakeEffect = class(TFluentMotionEffectBase)
  private
    FIntensity: Integer;
    FStartX: Integer;
  protected
    procedure DoStart; override;
    procedure DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single); override;
    procedure DoFinish; override;
    procedure DoReset; override;
    function CalculateProgress(const AElapsedSec: Single): Single; override;
  public
    constructor CreateShake(const AIntensity: Integer = 8; const ADurationMs: Cardinal = 320);
  end;

implementation

{ TFluentShakeEffect }

constructor TFluentShakeEffect.CreateShake(const AIntensity: Integer; const ADurationMs: Cardinal);
begin
  inherited Create(ADurationMs);
  FIntensity := AIntensity;
  FEase := TFluentEase.Linear;
end;

function TFluentShakeEffect.CalculateProgress(const AElapsedSec: Single): Single;
var
  TotalSec: Single;
begin
  TotalSec := Max(0.001, FDurationMs / 1000.0);
  Result := EnsureRange(AElapsedSec / TotalSec, 0.0, 1.0);
end;

procedure TFluentShakeEffect.DoStart;
begin
  if not Assigned(FControl) then
    Exit;

  PrepareLayoutOverride;
  FStartX := FControl.Left;
end;

procedure TFluentShakeEffect.DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single);
var
  Damp, Offset: Single;
begin
  if not Assigned(FControl) then
    Exit;

  Damp := 1.0 - AProgress;
  Offset := Sin(AProgress * Pi * 6.0) * FIntensity * Damp;
  FControl.Left := FStartX + Round(Offset);
end;

procedure TFluentShakeEffect.DoFinish;
begin
  if Assigned(FControl) then
    FControl.Left := FStartX;
  RestoreLayoutOverride;
end;

procedure TFluentShakeEffect.DoReset;
begin
  if Assigned(FControl) then
    FControl.Left := FStartX;
  inherited DoReset;
end;

end.
