{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Driver
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Driver;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Math,
  System.Generics.Collections,
  Vcl.Controls,
  Tulip.FluentMotion.VCL.Interfaces;

type
  { Non-visual Companion Component owned by a VCL TControl to drive animations }
  TFluentMotionDriver = class(TComponent, IMotionDriver)
  private
    FHostControl: TControl;
    FPhases: TList<IMotionPhase>;
    FCurrentPhaseIndex: Integer;
    FIsRunning: Boolean;
    FIsPaused: Boolean;
    FIsDestroying: Boolean;
    FOnComplete: TMotionCallback;
    FOnProgress: TMotionProgressCallback;
    FTotalEngineDurationMs: Cardinal;
    FElapsedEngineSec: Single;
    FRepeatCount: Integer; // 0 = no repeat, -1 = forever, >0 = N extra repeats
    FAutoreverse: Boolean;
    FCompletedIterations: Integer;
    FIsReversing: Boolean;
    FSpeed: Single;
    procedure RecalculateEngineDuration;
    procedure AdvanceToNextPhase(out APendingComplete: TMotionCallback);
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    constructor CreateForControl(AControl: TControl); reintroduce;
    destructor Destroy; override;

    class function FindDriver(const AControl: TControl): TFluentMotionDriver; static;
    class function GetOrCreate(const AControl: TControl): TFluentMotionDriver; static;

    { IMotionDriver }
    function GetControl: TControl;
    procedure AddPhase(const APhase: IMotionPhase);
    procedure ClearPhases;
    procedure Start;
    procedure Stop;
    procedure Reset;
    procedure Pause;
    procedure Resume;
    function IsRunning: Boolean;
    function IsPaused: Boolean;
    procedure Tick(const ADeltaTimeSec: Single);
    procedure SetRepeatCount(const ACount: Integer);
    procedure SetAutoreverse(const AEnabled: Boolean);
    procedure SetSpeed(const ASpeed: Single);
    function GetSpeed: Single;
    procedure Seek(const AProgress: Single);

    property HostControl: TControl read FHostControl;
    property RepeatCount: Integer read FRepeatCount write FRepeatCount;
    property Autoreverse: Boolean read FAutoreverse write FAutoreverse;
    property Speed: Single read FSpeed write SetSpeed;
    property OnComplete: TMotionCallback read FOnComplete write FOnComplete;
    property OnProgress: TMotionProgressCallback read FOnProgress write FOnProgress;
  end;

implementation

uses
  Tulip.FluentMotion.VCL.Engine;

{ TFluentMotionDriver }

constructor TFluentMotionDriver.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FPhases := TList<IMotionPhase>.Create;
  FCurrentPhaseIndex := -1;
  FIsRunning := False;
  FIsPaused := False;
  FIsDestroying := False;
  FTotalEngineDurationMs := 0;
  FElapsedEngineSec := 0.0;
  FRepeatCount := 0;
  FAutoreverse := False;
  FCompletedIterations := 0;
  FIsReversing := False;
  FSpeed := 1.0;
end;

constructor TFluentMotionDriver.CreateForControl(AControl: TControl);
begin
  Create(AControl);
  FHostControl := AControl;
  if Assigned(AControl) then
    AControl.FreeNotification(Self);
end;

destructor TFluentMotionDriver.Destroy;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  FIsDestroying := True;
  FIsRunning := False;

  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
    LEngine.UnregisterDriver(LDriver);

  FreeAndNil(FPhases);
  inherited Destroy;
end;

procedure TFluentMotionDriver.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FHostControl) then
  begin
    FHostControl := nil;
    Stop;
  end;
end;

class function TFluentMotionDriver.FindDriver(const AControl: TControl): TFluentMotionDriver;
var
  I: Integer;
begin
  Result := nil;
  if not Assigned(AControl) then
    Exit;

  for I := 0 to AControl.ComponentCount - 1 do
  begin
    if AControl.Components[I] is TFluentMotionDriver then
      Exit(TFluentMotionDriver(AControl.Components[I]));
  end;
end;

class function TFluentMotionDriver.GetOrCreate(const AControl: TControl): TFluentMotionDriver;
begin
  Result := FindDriver(AControl);
  if not Assigned(Result) then
    Result := TFluentMotionDriver.CreateForControl(AControl);
end;

function TFluentMotionDriver.GetControl: TControl;
begin
  Result := FHostControl;
end;

procedure TFluentMotionDriver.RecalculateEngineDuration;
var
  Phase: IMotionPhase;
begin
  FTotalEngineDurationMs := 0;
  for Phase in FPhases do
    FTotalEngineDurationMs := FTotalEngineDurationMs + Phase.GetTotalDurationMs;
end;

procedure TFluentMotionDriver.AddPhase(const APhase: IMotionPhase);
begin
  if Assigned(APhase) then
  begin
    FPhases.Add(APhase);
    RecalculateEngineDuration;
  end;
end;

procedure TFluentMotionDriver.ClearPhases;
begin
  Stop;
  if Assigned(FPhases) then
    FPhases.Clear;
  FCurrentPhaseIndex := -1;
  FTotalEngineDurationMs := 0;
  FElapsedEngineSec := 0.0;
end;

procedure TFluentMotionDriver.Start;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
  Phase: IMotionPhase;
begin
  if FIsDestroying or not Assigned(FHostControl) or (FPhases.Count = 0) then
    Exit;

  if Assigned(FHostControl.Parent) then
    FHostControl.Parent.DoubleBuffered := True;

  for Phase in FPhases do
    Phase.SetReversed(False);

  FCurrentPhaseIndex := 0;
  FCompletedIterations := 0;
  FIsReversing := False;
  FElapsedEngineSec := 0.0;
  FIsPaused := False;
  FIsRunning := True;
  FPhases[0].Start;

  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
    LEngine.RegisterDriver(LDriver);
end;

procedure TFluentMotionDriver.Stop;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  if not FIsRunning then
    Exit;

  FIsRunning := False;
  FIsPaused := False;
  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
    LEngine.UnregisterDriver(LDriver);
end;

procedure TFluentMotionDriver.Reset;
var
  Phase: IMotionPhase;
begin
  Stop;
  if Assigned(FPhases) then
  begin
    for Phase in FPhases do
    begin
      Phase.SetReversed(False);
      Phase.Reset;
    end;
  end;
  FCurrentPhaseIndex := -1;
  FElapsedEngineSec := 0.0;
  FCompletedIterations := 0;
  FIsReversing := False;
end;

procedure TFluentMotionDriver.Pause;
begin
  if FIsRunning then
    FIsPaused := True;
end;

procedure TFluentMotionDriver.Resume;
begin
  if FIsRunning then
    FIsPaused := False;
end;

function TFluentMotionDriver.IsRunning: Boolean;
begin
  Result := FIsRunning;
end;

function TFluentMotionDriver.IsPaused: Boolean;
begin
  Result := FIsPaused;
end;

procedure TFluentMotionDriver.SetRepeatCount(const ACount: Integer);
begin
  FRepeatCount := ACount;
end;

procedure TFluentMotionDriver.SetAutoreverse(const AEnabled: Boolean);
begin
  FAutoreverse := AEnabled;
end;

procedure TFluentMotionDriver.SetSpeed(const ASpeed: Single);
begin
  FSpeed := Max(0.05, ASpeed);
end;

function TFluentMotionDriver.GetSpeed: Single;
begin
  Result := FSpeed;
end;

procedure TFluentMotionDriver.Seek(const AProgress: Single);
var
  ClampedProg, TargetMs, AccumMs, PhaseDurMs, LocalProg: Single;
  I: Integer;
begin
  if FIsDestroying or not Assigned(FHostControl) or (FPhases.Count = 0) then
    Exit;

  if Assigned(FHostControl.Parent) then
    FHostControl.Parent.DoubleBuffered := True;

  // Ensure initial states are captured before scrubbing
  if FCurrentPhaseIndex < 0 then
  begin
    for I := 0 to FPhases.Count - 1 do
      FPhases[I].Start;
    FCurrentPhaseIndex := 0;
  end;

  ClampedProg := EnsureRange(AProgress, 0.0, 1.0);
  TargetMs := ClampedProg * Max(1, FTotalEngineDurationMs);
  AccumMs := 0.0;

  for I := 0 to FPhases.Count - 1 do
  begin
    PhaseDurMs := Max(1, FPhases[I].GetTotalDurationMs);
    if TargetMs <= AccumMs then
      FPhases[I].Seek(0.0)
    else if TargetMs >= (AccumMs + PhaseDurMs) then
      FPhases[I].Seek(1.0)
    else
    begin
      LocalProg := (TargetMs - AccumMs) / PhaseDurMs;
      FPhases[I].Seek(LocalProg);
      FCurrentPhaseIndex := I;
    end;
    AccumMs := AccumMs + PhaseDurMs;
  end;

  FElapsedEngineSec := TargetMs / 1000.0;
  if Assigned(FOnProgress) then
    FOnProgress(ClampedProg);
end;

procedure TFluentMotionDriver.AdvanceToNextPhase(out APendingComplete: TMotionCallback);
var
  HasMoreRepeats: Boolean;
begin
  APendingComplete := nil;

  if not FIsReversing then
  begin
    Inc(FCurrentPhaseIndex);
    if FCurrentPhaseIndex < FPhases.Count then
    begin
      FPhases[FCurrentPhaseIndex].SetReversed(False);
      FPhases[FCurrentPhaseIndex].Start;
      Exit;
    end;

    // Reached end of forward pass
    if FAutoreverse then
    begin
      FIsReversing := True;
      FCurrentPhaseIndex := FPhases.Count - 1;
      FPhases[FCurrentPhaseIndex].SetReversed(True);
      FPhases[FCurrentPhaseIndex].Restart;
      Exit;
    end;
  end
  else
  begin
    Dec(FCurrentPhaseIndex);
    if FCurrentPhaseIndex >= 0 then
    begin
      FPhases[FCurrentPhaseIndex].SetReversed(True);
      FPhases[FCurrentPhaseIndex].Restart;
      Exit;
    end;

    // Finished reverse pass
    FIsReversing := False;
  end;

  // Completed one full cycle
  Inc(FCompletedIterations);
  HasMoreRepeats := (FRepeatCount < 0) or (FCompletedIterations <= FRepeatCount);

  if HasMoreRepeats then
  begin
    FCurrentPhaseIndex := 0;
    FElapsedEngineSec := 0.0;
    FPhases[0].SetReversed(False);
    if FAutoreverse then
      FPhases[0].Restart
    else
    begin
      FPhases[0].Reset;
      FPhases[0].Start;
    end;
  end
  else
  begin
    APendingComplete := FOnComplete;
    FOnComplete := nil;
    Stop;
  end;
end;

procedure TFluentMotionDriver.Tick(const ADeltaTimeSec: Single);
var
  ScaledDelta, TotalSec, GlobalProg: Single;
  CurrentPhase: IMotionPhase;
  PendingComplete: TMotionCallback;
begin
  if not FIsRunning or FIsPaused or FIsDestroying or not Assigned(FHostControl) then
  begin
    if not FIsPaused then
      Stop;
    Exit;
  end;

  if (FCurrentPhaseIndex < 0) or (FCurrentPhaseIndex >= FPhases.Count) then
  begin
    Stop;
    Exit;
  end;

  ScaledDelta := ADeltaTimeSec * FSpeed;
  FElapsedEngineSec := FElapsedEngineSec + ScaledDelta;

  CurrentPhase := FPhases[FCurrentPhaseIndex];
  CurrentPhase.Update(ScaledDelta);

  if Assigned(FOnProgress) and (FTotalEngineDurationMs > 0) then
  begin
    TotalSec := Max(0.001, FTotalEngineDurationMs / 1000.0);
    GlobalProg := EnsureRange(FElapsedEngineSec / TotalSec, 0.0, 1.0);
    FOnProgress(GlobalProg);
  end;

  if CurrentPhase.IsFinished then
  begin
    AdvanceToNextPhase(PendingComplete);
    if Assigned(PendingComplete) then
      PendingComplete();
  end;
end;

end.
