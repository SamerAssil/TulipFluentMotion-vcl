{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Effect.Base
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Effect.Base;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Math,
  System.Types,
  Vcl.Controls,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Interfaces;

type
  { Base Interfaced Class for all VCL Motion Effects }
  TFluentMotionEffectBase = class(TInterfacedObject, IMotionEffect, IAnchorableEffect)
  protected
    FControl: TControl;
    FDurationMs: Cardinal;
    FDelayMs: Cardinal;
    FEase: TFluentEase;
    FUseSpring: Boolean;
    FSpring: TFluentSpring;
    FElapsedTimeSec: Single;
    FIsFinished: Boolean;
    FIsReversed: Boolean;
    FAnchor: TMotionAnchor;
    FCustomAnchorPoint: TPointF;
    FOriginalAlign: TAlign;
    FOriginalAnchors: TAnchors;
    FHasLayoutOverride: Boolean;

    procedure PrepareLayoutOverride;
    procedure RestoreLayoutOverride;

    procedure DoAttach; virtual;
    procedure DoDetach; virtual;
    procedure DoStart; virtual;
    procedure DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single); virtual; abstract;
    procedure DoFinish; virtual;
    procedure DoReset; virtual;

    function CalculateProgress(const AElapsedSec: Single): Single; virtual;
  public
    constructor Create(const ADurationMs: Cardinal = 250); virtual;

    { IMotionEffect }
    procedure Attach(const AControl: TControl);
    procedure Detach;
    procedure Start;
    procedure Update(const AProgress: Single; const AElapsedTimeSec: Single);
    procedure Finish;
    procedure Reset;
    function GetDurationMs: Cardinal;
    function GetDelayMs: Cardinal;
    function IsFinished: Boolean;

    { Cycle & Scrubbing Helpers }
    procedure SetReversed(const AReversed: Boolean);
    procedure RestartForCycle;
    procedure SeekUpdate(const AProgress: Single; const AElapsedTimeSec: Single);

    { Configuration }
    function SetDuration(const ADurationMs: Cardinal): TFluentMotionEffectBase;
    function SetDelay(const ADelayMs: Cardinal): TFluentMotionEffectBase;
    function SetEase(const AEase: TFluentEase): TFluentMotionEffectBase;
    function SetSpring(const ASpring: TFluentSpring): TFluentMotionEffectBase;

    { IAnchorableEffect }
    procedure SetAnchor(const AAnchor: TMotionAnchor; const ACustomPoint: TPointF);
    function GetAnchor: TMotionAnchor;
    function GetAnchorPoint: TPointF;

    property Control: TControl read FControl;
    property DurationMs: Cardinal read FDurationMs write FDurationMs;
    property DelayMs: Cardinal read FDelayMs write FDelayMs;
    property Ease: TFluentEase read FEase write FEase;
    property UseSpring: Boolean read FUseSpring write FUseSpring;
    property Spring: TFluentSpring read FSpring write FSpring;
    property Anchor: TMotionAnchor read FAnchor write FAnchor;
    property CustomAnchorPoint: TPointF read FCustomAnchorPoint write FCustomAnchorPoint;
  end;

implementation

{ TFluentMotionEffectBase }

constructor TFluentMotionEffectBase.Create(const ADurationMs: Cardinal);
begin
  inherited Create;
  FDurationMs := Max(1, ADurationMs);
  FDelayMs := 0;
  FEase := TFluentEase.OutCubic;
  FUseSpring := False;
  FSpring := TFluentSpring.Smooth;
  FElapsedTimeSec := 0.0;
  FIsFinished := False;
  FIsReversed := False;
  FAnchor := TMotionAnchor.TopLeft;
  FCustomAnchorPoint := PointF(0.0, 0.0);
  FHasLayoutOverride := False;
  FControl := nil;
end;

procedure TFluentMotionEffectBase.Attach(const AControl: TControl);
begin
  FControl := AControl;
  DoAttach;
end;

procedure TFluentMotionEffectBase.Detach;
begin
  DoDetach;
  FControl := nil;
end;

procedure TFluentMotionEffectBase.PrepareLayoutOverride;
begin
  if Assigned(FControl) and (FControl.Align <> alNone) then
  begin
    if Assigned(FControl.Parent) then
      FControl.Parent.Realign;

    FOriginalAlign := FControl.Align;
    FOriginalAnchors := FControl.Anchors;
    FHasLayoutOverride := True;
    FControl.Align := alNone;
    FControl.Anchors := [akLeft, akTop];
  end;
end;

procedure TFluentMotionEffectBase.RestoreLayoutOverride;
begin
  if FHasLayoutOverride and Assigned(FControl) then
  begin
    FControl.Align := FOriginalAlign;
    FControl.Anchors := FOriginalAnchors;
    FHasLayoutOverride := False;
  end;
end;

procedure TFluentMotionEffectBase.DoAttach;
begin
end;

procedure TFluentMotionEffectBase.DoDetach;
begin
  RestoreLayoutOverride;
end;

procedure TFluentMotionEffectBase.DoStart;
begin
end;

procedure TFluentMotionEffectBase.DoFinish;
begin
end;

procedure TFluentMotionEffectBase.DoReset;
begin
  RestoreLayoutOverride;
end;

procedure TFluentMotionEffectBase.Start;
begin
  FElapsedTimeSec := 0.0;
  FIsFinished := False;
  DoStart;
end;

procedure TFluentMotionEffectBase.Finish;
begin
  if not FIsFinished then
  begin
    FIsFinished := True;
    if FIsReversed then
      DoUpdate(0.0, 0.0)
    else
      DoUpdate(1.0, FDurationMs / 1000.0);
    DoFinish;
  end;
end;

procedure TFluentMotionEffectBase.Reset;
begin
  FElapsedTimeSec := 0.0;
  FIsFinished := False;
  DoReset;
end;

function TFluentMotionEffectBase.GetDurationMs: Cardinal;
begin
  Result := FDurationMs;
end;

function TFluentMotionEffectBase.GetDelayMs: Cardinal;
begin
  Result := FDelayMs;
end;

function TFluentMotionEffectBase.IsFinished: Boolean;
begin
  Result := FIsFinished;
end;

procedure TFluentMotionEffectBase.SetReversed(const AReversed: Boolean);
begin
  FIsReversed := AReversed;
end;

procedure TFluentMotionEffectBase.RestartForCycle;
begin
  FElapsedTimeSec := 0.0;
  FIsFinished := False;
end;

function TFluentMotionEffectBase.CalculateProgress(const AElapsedSec: Single): Single;
var
  TotalSec, RawProgress, SpringVal: Single;
begin
  TotalSec := Max(0.001, FDurationMs / 1000.0);
  RawProgress := EnsureRange(AElapsedSec / TotalSec, 0.0, 1.0);

  if FUseSpring then
  begin
    SpringVal := FSpring.Solve(AElapsedSec);
    if FIsReversed then
      Result := 1.0 - SpringVal
    else
      Result := SpringVal;
  end
  else
  begin
    if FIsReversed then
      RawProgress := 1.0 - RawProgress;
    Result := TFluentEaseEvaluator.Evaluate(FEase, RawProgress);
  end;
end;

procedure TFluentMotionEffectBase.Update(const AProgress: Single; const AElapsedTimeSec: Single);
var
  DelaySec, EffectiveElapsed, Prog: Single;
begin
  if FIsFinished then
    Exit;

  FElapsedTimeSec := AElapsedTimeSec;
  DelaySec := FDelayMs / 1000.0;
  if FElapsedTimeSec < DelaySec then
    Exit;

  EffectiveElapsed := FElapsedTimeSec - DelaySec;
  Prog := CalculateProgress(EffectiveElapsed);
  DoUpdate(Prog, EffectiveElapsed);

  if EffectiveElapsed >= (FDurationMs / 1000.0) then
  begin
    FIsFinished := True;
    if FIsReversed then
      DoUpdate(0.0, 0.0)
    else
      DoUpdate(1.0, FDurationMs / 1000.0);
    DoFinish;
  end;
end;

procedure TFluentMotionEffectBase.SeekUpdate(const AProgress: Single; const AElapsedTimeSec: Single);
var
  DelaySec, EffectiveElapsed, Prog: Single;
begin
  FElapsedTimeSec := AElapsedTimeSec;
  DelaySec := FDelayMs / 1000.0;
  if FElapsedTimeSec < DelaySec then
    EffectiveElapsed := 0.0
  else
    EffectiveElapsed := Min(FDurationMs / 1000.0, FElapsedTimeSec - DelaySec);

  Prog := CalculateProgress(EffectiveElapsed);
  DoUpdate(Prog, EffectiveElapsed);
  FIsFinished := (AProgress >= 1.0);
end;

function TFluentMotionEffectBase.SetDuration(const ADurationMs: Cardinal): TFluentMotionEffectBase;
begin
  FDurationMs := Max(1, ADurationMs);
  Result := Self;
end;

function TFluentMotionEffectBase.SetDelay(const ADelayMs: Cardinal): TFluentMotionEffectBase;
begin
  FDelayMs := ADelayMs;
  Result := Self;
end;

function TFluentMotionEffectBase.SetEase(const AEase: TFluentEase): TFluentMotionEffectBase;
begin
  FEase := AEase;
  FUseSpring := False;
  Result := Self;
end;

function TFluentMotionEffectBase.SetSpring(const ASpring: TFluentSpring): TFluentMotionEffectBase;
begin
  FSpring := ASpring;
  FUseSpring := True;
  Result := Self;
end;

procedure TFluentMotionEffectBase.SetAnchor(const AAnchor: TMotionAnchor; const ACustomPoint: TPointF);
begin
  FAnchor := AAnchor;
  FCustomAnchorPoint := ACustomPoint;
end;

function TFluentMotionEffectBase.GetAnchor: TMotionAnchor;
begin
  Result := FAnchor;
end;

function TFluentMotionEffectBase.GetAnchorPoint: TPointF;
begin
  Result := FAnchor.ToPointF(FCustomAnchorPoint);
end;

end.
