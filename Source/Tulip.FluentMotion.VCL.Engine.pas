{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Engine
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Engine;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  System.Diagnostics,
  System.SyncObjs,
  Winapi.Windows,
  Winapi.Dwmapi,
  Vcl.ExtCtrls,
  Tulip.FluentMotion.VCL.Interfaces;

const
  { Runtime BPL / API compatibility level (Major*10000 + Minor*100 + Patch).
    10001 = v1.0.1+ (shared runtime BPL + TFluentVCLWinVSyncThread startup fix). }
  TULIP_FLUENT_MOTION_VCL_API_VERSION = 10001;

type
  TFluentMotionEngine = class;

  { Background VSync waiter using DwmFlush (0% CPU when idle, 60/120/144Hz monitor sync) }
  TFluentVCLWinVSyncThread = class(TThread)
  private
    FEngine: TFluentMotionEngine;
    FWakeEvent: TEvent;
    FActive: Integer;
  protected
    procedure Execute; override;
  public
    constructor Create(const AEngine: TFluentMotionEngine);
    destructor Destroy; override;
    procedure SetActive(const AEnabled: Boolean);
    procedure SignalStop;
  end;

  { Central VCL Animation Ticker Singleton (DwmFlush VSync + TTimer Fallback) }
  TFluentMotionEngine = class
  private
    class var FInstance: TFluentMotionEngine;
    class var FIsTerminated: Boolean;
    class procedure FinalizeEngine;
  private
    FActiveDrivers: TList<IMotionDriver>;
    FTickSnapshot: TArray<IMotionDriver>;
    FTimer: TTimer;
    FVSyncThread: TFluentVCLWinVSyncThread;
    FUseVSync: Boolean;
    FVSyncAvailable: Boolean;
    FVSyncQueued: Integer;
    FStopwatch: TStopwatch;
    FTimeScale: Single;
    FIsRunning: Boolean;
    FIsDestroying: Boolean;
    procedure ProcessFrame;
    procedure OnTimerTick(Sender: TObject);
    procedure OnVSyncWakeup;
    procedure StartHeartbeat;
    procedure StopHeartbeat;
    procedure SetUseVSync(const AValue: Boolean);
  public
    constructor Create;
    destructor Destroy; override;

    class function Instance: TFluentMotionEngine;
    class procedure Shutdown;

    procedure RegisterDriver(const ADriver: IMotionDriver);
    procedure UnregisterDriver(const ADriver: IMotionDriver);
    function ActiveDriverCount: Integer;

    property TimeScale: Single read FTimeScale write FTimeScale;
    property UseVSync: Boolean read FUseVSync write SetUseVSync;
  end;

function TulipFluentMotionVCL_GetApiVersion: Integer; stdcall;

implementation

uses
  System.Math;

{ TFluentVCLWinVSyncThread }

constructor TFluentVCLWinVSyncThread.Create(const AEngine: TFluentMotionEngine);
begin
  inherited Create(False);
  FreeOnTerminate := False;
  FEngine := AEngine;
  FActive := 0;
  FWakeEvent := TEvent.Create(nil, True, False, '');
end;

destructor TFluentVCLWinVSyncThread.Destroy;
begin
  SignalStop;
  WaitFor;
  FreeAndNil(FWakeEvent);
  inherited Destroy;
end;

procedure TFluentVCLWinVSyncThread.SetActive(const AEnabled: Boolean);
begin
  if AEnabled then
  begin
    TInterlocked.Exchange(FActive, 1);
    if Assigned(FWakeEvent) then
      FWakeEvent.SetEvent;
  end
  else
  begin
    TInterlocked.Exchange(FActive, 0);
    if Assigned(FWakeEvent) then
      FWakeEvent.ResetEvent;
  end;
end;

procedure TFluentVCLWinVSyncThread.SignalStop;
begin
  Terminate;
  TInterlocked.Exchange(FActive, 0);
  if Assigned(FWakeEvent) then
    FWakeEvent.SetEvent;
end;

procedure TFluentVCLWinVSyncThread.Execute;
var
  HR: HRESULT;
begin
  while not Terminated do
  begin
    if TInterlocked.CompareExchange(FActive, 0, 0) = 0 then
    begin
      if Assigned(FWakeEvent) then
        FWakeEvent.WaitFor(INFINITE);
      Continue;
    end;

    HR := DwmFlush;
    if Terminated then
      Break;

    if Succeeded(HR) then
    begin
      if Assigned(FEngine) and (TInterlocked.CompareExchange(FEngine.FVSyncQueued, 1, 0) = 0) then
        TThread.Queue(nil, FEngine.OnVSyncWakeup);
    end
    else
    begin
      Sleep(16);
      if Assigned(FEngine) and (TInterlocked.CompareExchange(FEngine.FVSyncQueued, 1, 0) = 0) then
        TThread.Queue(nil, FEngine.OnVSyncWakeup);
    end;
  end;
end;

{ TFluentMotionEngine }

constructor TFluentMotionEngine.Create;
var
  DwmEnabled: BOOL;
begin
  inherited Create;
  FActiveDrivers := TList<IMotionDriver>.Create;
  FStopwatch := TStopwatch.Create;
  FTimeScale := 1.0;
  FIsRunning := False;
  FIsDestroying := False;
  FVSyncQueued := 0;
  FUseVSync := True;

  DwmEnabled := False;
  FVSyncAvailable := Succeeded(DwmIsCompositionEnabled(DwmEnabled)) and DwmEnabled;
  if FVSyncAvailable then
    FVSyncThread := TFluentVCLWinVSyncThread.Create(Self)
  else
    FVSyncThread := nil;

  FTimer := TTimer.Create(nil);
  FTimer.Enabled := False;
  FTimer.Interval := 16;
  FTimer.OnTimer := OnTimerTick;
end;

destructor TFluentMotionEngine.Destroy;
begin
  FIsDestroying := True;
  StopHeartbeat;
  FreeAndNil(FVSyncThread);
  TThread.RemoveQueuedEvents(nil, OnVSyncWakeup);
  FreeAndNil(FTimer);
  FreeAndNil(FActiveDrivers);
  FTickSnapshot := nil;
  inherited Destroy;
end;

class function TFluentMotionEngine.Instance: TFluentMotionEngine;
begin
  if FIsTerminated then
    Exit(nil);

  if not Assigned(FInstance) then
    FInstance := TFluentMotionEngine.Create;
  Result := FInstance;
end;

class procedure TFluentMotionEngine.Shutdown;
begin
  // Safe for shared runtime BPLs: when multiple IDE plugins share this package,
  // a single plugin calling Shutdown must not terminate active animations owned
  // by other plugins or permanently block future Instance calls. Unconditional
  // teardown runs in FinalizeEngine when the BPL itself is unloaded.
  if Assigned(FInstance) and (FInstance.ActiveDriverCount = 0) then
    FreeAndNil(FInstance);
end;

class procedure TFluentMotionEngine.FinalizeEngine;
begin
  FIsTerminated := True;
  FreeAndNil(FInstance);
end;

procedure TFluentMotionEngine.SetUseVSync(const AValue: Boolean);
var
  WasRunning: Boolean;
begin
  if FUseVSync = AValue then
    Exit;

  WasRunning := FIsRunning;
  if WasRunning then
    StopHeartbeat;

  FUseVSync := AValue;

  if WasRunning then
    StartHeartbeat;
end;

procedure TFluentMotionEngine.StartHeartbeat;
begin
  if FIsDestroying or FIsRunning then
    Exit;

  FIsRunning := True;
  FStopwatch := TStopwatch.StartNew;

  if FUseVSync and FVSyncAvailable and Assigned(FVSyncThread) then
    FVSyncThread.SetActive(True)
  else if Assigned(FTimer) then
    FTimer.Enabled := True;
end;

procedure TFluentMotionEngine.StopHeartbeat;
begin
  FIsRunning := False;
  if Assigned(FVSyncThread) then
    FVSyncThread.SetActive(False);
  if Assigned(FTimer) then
    FTimer.Enabled := False;
end;

procedure TFluentMotionEngine.RegisterDriver(const ADriver: IMotionDriver);
begin
  if FIsDestroying or not Assigned(ADriver) then
    Exit;

  if FActiveDrivers.IndexOf(ADriver) < 0 then
    FActiveDrivers.Add(ADriver);

  if (FActiveDrivers.Count > 0) and not FIsRunning then
    StartHeartbeat;
end;

procedure TFluentMotionEngine.UnregisterDriver(const ADriver: IMotionDriver);
begin
  if FIsDestroying or not Assigned(ADriver) or not Assigned(FActiveDrivers) then
    Exit;

  FActiveDrivers.Remove(ADriver);
  if FActiveDrivers.Count = 0 then
    StopHeartbeat;
end;

function TFluentMotionEngine.ActiveDriverCount: Integer;
begin
  if Assigned(FActiveDrivers) then
    Result := FActiveDrivers.Count
  else
    Result := 0;
end;

procedure TFluentMotionEngine.OnVSyncWakeup;
begin
  TInterlocked.Exchange(FVSyncQueued, 0);
  if FIsDestroying then
    Exit;
  ProcessFrame;
end;

procedure TFluentMotionEngine.OnTimerTick(Sender: TObject);
begin
  if FIsDestroying then
    Exit;
  ProcessFrame;
end;

procedure TFluentMotionEngine.ProcessFrame;
var
  DeltaSec: Single;
  I, Count: Integer;
  Driver: IMotionDriver;
begin
  if FIsDestroying or not FIsRunning then
    Exit;

  if FActiveDrivers.Count = 0 then
  begin
    StopHeartbeat;
    Exit;
  end;

  DeltaSec := FStopwatch.Elapsed.TotalSeconds * Max(0.01, FTimeScale);
  FStopwatch := TStopwatch.StartNew;

  // Clamp delta time to avoid jumps after breakpoints or window drags
  DeltaSec := EnsureRange(DeltaSec, 0.001, 0.05);

  Count := FActiveDrivers.Count;
  if Length(FTickSnapshot) < Count then
    SetLength(FTickSnapshot, Count);

  for I := 0 to Count - 1 do
    FTickSnapshot[I] := FActiveDrivers[I];

  for I := 0 to Count - 1 do
  begin
    Driver := FTickSnapshot[I];
    FTickSnapshot[I] := nil;
    if Assigned(Driver) and Driver.IsRunning and not Driver.IsPaused then
    begin
      try
        Driver.Tick(DeltaSec);
      except
        // Isolate individual driver exceptions
      end;
    end;
  end;

  if FActiveDrivers.Count = 0 then
    StopHeartbeat;
end;

function TulipFluentMotionVCL_GetApiVersion: Integer; stdcall;
begin
  Result := TULIP_FLUENT_MOTION_VCL_API_VERSION;
end;

exports
  TulipFluentMotionVCL_GetApiVersion;

initialization

finalization
  TFluentMotionEngine.FinalizeEngine;

end.
