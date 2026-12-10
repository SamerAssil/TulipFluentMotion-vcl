{*******************************************************************************
  TulipFluentMotion VCL - Lightweight Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Effect.Wait
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Effect.Wait;

interface

uses
  System.SysUtils,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Effect.Base;

type
  { Silent pause / inline callback effect for sequential chaining }
  TFluentWaitEffect = class(TFluentMotionEffectBase)
  private
    FCallback: TMotionCallback;
    FCallbackFired: Boolean;
  protected
    procedure DoStart; override;
    procedure DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single); override;
    procedure DoFinish; override;
  public
    constructor CreateWait(const AWaitMs: Cardinal);
    constructor CreateCallback(const ACallback: TMotionCallback);
  end;

implementation

{ TFluentWaitEffect }

constructor TFluentWaitEffect.CreateWait(const AWaitMs: Cardinal);
begin
  inherited Create(AWaitMs);
  FCallback := nil;
  FCallbackFired := False;
end;

constructor TFluentWaitEffect.CreateCallback(const ACallback: TMotionCallback);
begin
  inherited Create(1);
  FCallback := ACallback;
  FCallbackFired := False;
end;

procedure TFluentWaitEffect.DoStart;
begin
  FCallbackFired := False;
end;

procedure TFluentWaitEffect.DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single);
begin
  // Nothing to animate during Wait
end;

procedure TFluentWaitEffect.DoFinish;
begin
  if Assigned(FCallback) and not FCallbackFired then
  begin
    FCallbackFired := True;
    FCallback();
  end;
end;

end.
