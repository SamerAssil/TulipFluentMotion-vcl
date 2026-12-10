{*******************************************************************************
  TulipFluentMotion VCL - Lightweight Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Effect.Transition
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Effect.Transition;

interface

uses
  System.SysUtils,
  Vcl.Controls,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Effect.Base;

type
  { SlideIn / SlideOut transition for VCL controls }
  TFluentSlideEffect = class(TFluentMotionEffectBase)
  private
    FIsSlideIn: Boolean;
    FDirection: TTransitionDirection;
    FDistance: Integer;
    FOriginX: Integer;
    FOriginY: Integer;
    FStartX: Integer;
    FStartY: Integer;
    FEndX: Integer;
    FEndY: Integer;
    function ResolveDistance: Integer;
  protected
    procedure DoStart; override;
    procedure DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single); override;
    procedure DoFinish; override;
    procedure DoReset; override;
  public
    constructor CreateSlide(const AIsSlideIn: Boolean; const ADirection: TTransitionDirection;
      const ADistance: Integer = 0; const ADurationMs: Cardinal = 300);
  end;

implementation

{ TFluentSlideEffect }

constructor TFluentSlideEffect.CreateSlide(const AIsSlideIn: Boolean;
  const ADirection: TTransitionDirection; const ADistance: Integer; const ADurationMs: Cardinal);
begin
  inherited Create(ADurationMs);
  FIsSlideIn := AIsSlideIn;
  FDirection := ADirection;
  FDistance := ADistance;
end;

function TFluentSlideEffect.ResolveDistance: Integer;
begin
  if FDistance > 0 then
    Exit(FDistance);

  if not Assigned(FControl) then
    Exit(80);

  case FDirection of
    TTransitionDirection.FromLeft,
    TTransitionDirection.FromRight:
      Result := FControl.Width + 24;
    TTransitionDirection.FromTop,
    TTransitionDirection.FromBottom:
      Result := FControl.Height + 24;
  else
    Result := 80;
  end;
end;

procedure TFluentSlideEffect.DoStart;
var
  Dist, DX, DY: Integer;
begin
  if not Assigned(FControl) then
    Exit;

  PrepareLayoutOverride;
  FOriginX := FControl.Left;
  FOriginY := FControl.Top;

  Dist := ResolveDistance;
  DX := 0;
  DY := 0;

  case FDirection of
    TTransitionDirection.FromLeft:   DX := -Dist;
    TTransitionDirection.FromRight:  DX := Dist;
    TTransitionDirection.FromTop:    DY := -Dist;
    TTransitionDirection.FromBottom: DY := Dist;
  end;

  if FIsSlideIn then
  begin
    FStartX := FOriginX + DX;
    FStartY := FOriginY + DY;
    FEndX := FOriginX;
    FEndY := FOriginY;
    FControl.SetBounds(FStartX, FStartY, FControl.Width, FControl.Height);
    FControl.Visible := True;
  end
  else
  begin
    FStartX := FOriginX;
    FStartY := FOriginY;
    FEndX := FOriginX + DX;
    FEndY := FOriginY + DY;
  end;
end;

procedure TFluentSlideEffect.DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single);
var
  NewX, NewY: Integer;
begin
  if not Assigned(FControl) then
    Exit;

  NewX := Round(FStartX + (FEndX - FStartX) * AProgress);
  NewY := Round(FStartY + (FEndY - FStartY) * AProgress);
  FControl.SetBounds(NewX, NewY, FControl.Width, FControl.Height);
end;

procedure TFluentSlideEffect.DoFinish;
begin
  if not Assigned(FControl) then
    Exit;

  if FIsSlideIn then
  begin
    FControl.SetBounds(FEndX, FEndY, FControl.Width, FControl.Height);
    RestoreLayoutOverride;
  end
  else
  begin
    FControl.Visible := False;
    FControl.SetBounds(FOriginX, FOriginY, FControl.Width, FControl.Height);
    RestoreLayoutOverride;
  end;
end;

procedure TFluentSlideEffect.DoReset;
begin
  if Assigned(FControl) then
    FControl.SetBounds(FOriginX, FOriginY, FControl.Width, FControl.Height);
  inherited DoReset;
end;

end.
