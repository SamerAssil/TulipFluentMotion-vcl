{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.FormDriver
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.FormDriver;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Math,
  Winapi.Windows,
  Vcl.Controls,
  Vcl.Forms,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Interfaces;

type
  TFormMotionType = (
    fmtNone,
    fmtFade,
    fmtShake
  );

  { Lightweight Companion Driver for VCL TCustomForm (FadeIn, FadeOut, Shake) }
  TFluentMotionFormDriver = class(TComponent, IMotionDriver)
  private
    FHostForm: TCustomForm;
    FMotionType: TFormMotionType;
    FIsRunning: Boolean;
    FIsPaused: Boolean;
    FIsDestroying: Boolean;
    FElapsedSec: Single;
    FDurationSec: Single;
    FSpeed: Single;
    FFromAlpha: Byte;
    FTargetAlpha: Byte;
    FShakeIntensity: Integer;
    FInitialLeft: Integer;
    FOnComplete: TMotionCallback;
  protected
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
  public
    constructor Create(AOwner: TComponent); override;
    constructor CreateForForm(AForm: TCustomForm); reintroduce;
    destructor Destroy; override;

    class function FindDriver(const AForm: TCustomForm): TFluentMotionFormDriver; static;
    class function GetOrCreate(const AForm: TCustomForm): TFluentMotionFormDriver; static;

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

    { Form Actions }
    procedure FadeIn(const ADurationMs: Cardinal = 250; const AOnComplete: TMotionCallback = nil);
    procedure FadeOut(const ADurationMs: Cardinal = 250; const AOnComplete: TMotionCallback = nil);
    procedure Shake(const AIntensity: Integer = 10; const ADurationMs: Cardinal = 350; const AOnComplete: TMotionCallback = nil);
  end;

implementation

uses
  Tulip.FluentMotion.VCL.Engine;

type
  TCustomFormAccess = class(TCustomForm);

{ TFluentMotionFormDriver }

constructor TFluentMotionFormDriver.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FMotionType := fmtNone;
  FIsRunning := False;
  FIsPaused := False;
  FIsDestroying := False;
  FSpeed := 1.0;
end;

constructor TFluentMotionFormDriver.CreateForForm(AForm: TCustomForm);
begin
  Create(AForm);
  FHostForm := AForm;
  if Assigned(AForm) then
    AForm.FreeNotification(Self);
end;

destructor TFluentMotionFormDriver.Destroy;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  FIsDestroying := True;
  FIsRunning := False;

  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
    LEngine.UnregisterDriver(LDriver);

  inherited Destroy;
end;

procedure TFluentMotionFormDriver.Notification(AComponent: TComponent; Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FHostForm) then
  begin
    FHostForm := nil;
    Stop;
  end;
end;

class function TFluentMotionFormDriver.FindDriver(const AForm: TCustomForm): TFluentMotionFormDriver;
var
  I: Integer;
begin
  Result := nil;
  if not Assigned(AForm) then
    Exit;

  for I := 0 to AForm.ComponentCount - 1 do
  begin
    if AForm.Components[I] is TFluentMotionFormDriver then
      Exit(TFluentMotionFormDriver(AForm.Components[I]));
  end;
end;

class function TFluentMotionFormDriver.GetOrCreate(const AForm: TCustomForm): TFluentMotionFormDriver;
begin
  Result := FindDriver(AForm);
  if not Assigned(Result) then
    Result := TFluentMotionFormDriver.CreateForForm(AForm);
end;

function TFluentMotionFormDriver.GetControl: TControl;
begin
  Result := FHostForm;
end;

procedure TFluentMotionFormDriver.AddPhase(const APhase: IMotionPhase);
begin
end;

procedure TFluentMotionFormDriver.ClearPhases;
begin
  Stop;
end;

procedure TFluentMotionFormDriver.Start;
var
  LDriver: IMotionDriver;
  LEngine: TFluentMotionEngine;
begin
  if FIsDestroying or not Assigned(FHostForm) then
    Exit;

  FElapsedSec := 0.0;
  FIsPaused := False;
  FIsRunning := True;

  LEngine := TFluentMotionEngine.Instance;
  if Assigned(LEngine) and Supports(Self, IMotionDriver, LDriver) then
    LEngine.RegisterDriver(LDriver);
end;

procedure TFluentMotionFormDriver.Stop;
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

procedure TFluentMotionFormDriver.Reset;
begin
  Stop;
  if Assigned(FHostForm) and (FMotionType = fmtShake) then
    FHostForm.Left := FInitialLeft;
  FMotionType := fmtNone;
end;

procedure TFluentMotionFormDriver.Pause;
begin
  if FIsRunning then
    FIsPaused := True;
end;

procedure TFluentMotionFormDriver.Resume;
begin
  if FIsRunning then
    FIsPaused := False;
end;

function TFluentMotionFormDriver.IsRunning: Boolean;
begin
  Result := FIsRunning;
end;

function TFluentMotionFormDriver.IsPaused: Boolean;
begin
  Result := FIsPaused;
end;

procedure TFluentMotionFormDriver.SetRepeatCount(const ACount: Integer);
begin
end;

procedure TFluentMotionFormDriver.SetAutoreverse(const AEnabled: Boolean);
begin
end;

procedure TFluentMotionFormDriver.SetSpeed(const ASpeed: Single);
begin
  FSpeed := Max(0.05, ASpeed);
end;

function TFluentMotionFormDriver.GetSpeed: Single;
begin
  Result := FSpeed;
end;

procedure TFluentMotionFormDriver.Seek(const AProgress: Single);
begin
end;

procedure TFluentMotionFormDriver.FadeIn(const ADurationMs: Cardinal; const AOnComplete: TMotionCallback);
begin
  if not Assigned(FHostForm) then
    Exit;

  Stop;
  TCustomFormAccess(FHostForm).AlphaBlend := True;
  TCustomFormAccess(FHostForm).AlphaBlendValue := 0;
  FFromAlpha := 0;
  FTargetAlpha := 255;
  FDurationSec := Max(0.01, ADurationMs / 1000.0);
  FMotionType := fmtFade;
  FOnComplete := AOnComplete;
  Start;
end;

procedure TFluentMotionFormDriver.FadeOut(const ADurationMs: Cardinal; const AOnComplete: TMotionCallback);
begin
  if not Assigned(FHostForm) then
    Exit;

  Stop;
  TCustomFormAccess(FHostForm).AlphaBlend := True;
  FFromAlpha := TCustomFormAccess(FHostForm).AlphaBlendValue;
  FTargetAlpha := 0;
  FDurationSec := Max(0.01, ADurationMs / 1000.0);
  FMotionType := fmtFade;
  FOnComplete := AOnComplete;
  Start;
end;

procedure TFluentMotionFormDriver.Shake(const AIntensity: Integer; const ADurationMs: Cardinal; const AOnComplete: TMotionCallback);
begin
  if not Assigned(FHostForm) then
    Exit;

  if FIsRunning and (FMotionType = fmtShake) then
    FHostForm.Left := FInitialLeft;

  Stop;
  FInitialLeft := FHostForm.Left;
  FShakeIntensity := AIntensity;
  FDurationSec := Max(0.01, ADurationMs / 1000.0);
  FMotionType := fmtShake;
  FOnComplete := AOnComplete;
  Start;
end;

procedure TFluentMotionFormDriver.Tick(const ADeltaTimeSec: Single);
var
  RawT, EasedT, Damp, Offset: Single;
  NewAlpha: Integer;
  PendingComplete: TMotionCallback;
begin
  if not FIsRunning or FIsPaused or FIsDestroying or not Assigned(FHostForm) then
  begin
    if not FIsPaused then
      Stop;
    Exit;
  end;

  FElapsedSec := FElapsedSec + (ADeltaTimeSec * FSpeed);
  RawT := EnsureRange(FElapsedSec / FDurationSec, 0.0, 1.0);

  case FMotionType of
    fmtFade:
      begin
        EasedT := TFluentEaseEvaluator.Evaluate(TFluentEase.OutCubic, RawT);
        NewAlpha := EnsureRange(Round(FFromAlpha + (FTargetAlpha - FFromAlpha) * EasedT), 0, 255);
        TCustomFormAccess(FHostForm).AlphaBlendValue := Byte(NewAlpha);
      end;

    fmtShake:
      begin
        Damp := 1.0 - RawT;
        Offset := Sin(RawT * Pi * 6.0) * FShakeIntensity * Damp;
        if FHostForm.HandleAllocated then
          SetWindowPos(FHostForm.Handle, 0, FInitialLeft + Round(Offset), FHostForm.Top, 0, 0,
            SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE)
        else
          FHostForm.Left := FInitialLeft + Round(Offset);
      end;
  end;

  if RawT >= 1.0 then
  begin
    if FMotionType = fmtShake then
    begin
      if FHostForm.HandleAllocated then
        SetWindowPos(FHostForm.Handle, 0, FInitialLeft, FHostForm.Top, 0, 0,
          SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE)
      else
        FHostForm.Left := FInitialLeft;
    end
    else if (FMotionType = fmtFade) and (FTargetAlpha = 255) then
    begin
      TCustomFormAccess(FHostForm).AlphaBlendValue := 255;
    end;

    PendingComplete := FOnComplete;
    FOnComplete := nil;
    FMotionType := fmtNone;
    Stop;

    if Assigned(PendingComplete) then
      PendingComplete();
  end;
end;

end.
