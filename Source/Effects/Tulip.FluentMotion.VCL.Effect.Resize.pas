{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Effect.Resize
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Effect.Resize;

interface

uses
  System.SysUtils,
  System.Math,
  System.Types,
  Vcl.Controls,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Effect.Base;

type
  { Animates Width and/or Height of a VCL TControl around a TResizeAnchor }
  TFluentResizeEffect = class(TFluentMotionEffectBase)
  private
    FAnimateWidth: Boolean;
    FAnimateHeight: Boolean;
    FResizeAnchor: TResizeAnchor;
    FSuppressPositionUpdate: Boolean;
    FTargetWidth: Integer;
    FTargetHeight: Integer;
    FStartLeft: Integer;
    FStartTop: Integer;
    FStartWidth: Integer;
    FStartHeight: Integer;
  protected
    procedure DoStart; override;
    procedure DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single); override;
    procedure DoFinish; override;
    procedure DoReset; override;
  public
    constructor CreateSize(const ATargetWidth, ATargetHeight: Integer; const AAnimateWidth, AAnimateHeight: Boolean;
      const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.TopLeft);

    property SuppressPositionUpdate: Boolean read FSuppressPositionUpdate write FSuppressPositionUpdate;
  end;

implementation

{ TFluentResizeEffect }

constructor TFluentResizeEffect.CreateSize(const ATargetWidth, ATargetHeight: Integer;
  const AAnimateWidth, AAnimateHeight: Boolean; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor);
begin
  inherited Create(ADurationMs);
  FTargetWidth := Max(0, ATargetWidth);
  FTargetHeight := Max(0, ATargetHeight);
  FAnimateWidth := AAnimateWidth;
  FAnimateHeight := AAnimateHeight;
  FResizeAnchor := AAnchor;
  FAnchor := AAnchor.ToMotionAnchor;
  FSuppressPositionUpdate := False;
end;

procedure TFluentResizeEffect.DoStart;
begin
  if not Assigned(FControl) then
    Exit;

  FStartLeft := FControl.Left;
  FStartTop := FControl.Top;
  FStartWidth := FControl.Width;
  FStartHeight := FControl.Height;
end;

procedure TFluentResizeEffect.DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single);
var
  NewW, NewH, NewL, NewT: Integer;
  LNorm: TPointF;
begin
  if not Assigned(FControl) then
    Exit;

  if FAnimateWidth then
    NewW := Max(0, Round(FStartWidth + (FTargetWidth - FStartWidth) * AProgress))
  else
    NewW := FControl.Width;

  if FAnimateHeight then
    NewH := Max(0, Round(FStartHeight + (FTargetHeight - FStartHeight) * AProgress))
  else
    NewH := FControl.Height;

  if FSuppressPositionUpdate then
  begin
    NewL := FControl.Left;
    NewT := FControl.Top;
  end
  else
  begin
    LNorm := FResizeAnchor.ToPointF;
    NewL := FStartLeft - Round((NewW - FStartWidth) * LNorm.X);
    NewT := FStartTop - Round((NewH - FStartHeight) * LNorm.Y);
  end;

  FControl.SetBounds(NewL, NewT, NewW, NewH);
end;

procedure TFluentResizeEffect.DoFinish;
begin
  if not Assigned(FControl) then
    Exit;

  if FIsReversed then
    DoUpdate(0.0, 0.0)
  else
    DoUpdate(1.0, FDurationMs / 1000.0);
end;

procedure TFluentResizeEffect.DoReset;
begin
  if Assigned(FControl) then
    FControl.SetBounds(FStartLeft, FStartTop, FStartWidth, FStartHeight);
  inherited DoReset;
end;

end.
