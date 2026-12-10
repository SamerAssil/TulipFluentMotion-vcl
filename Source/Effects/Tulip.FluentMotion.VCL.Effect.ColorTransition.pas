{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Effect.ColorTransition
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Effect.ColorTransition;

interface

uses
  System.SysUtils,
  System.TypInfo,
  System.UITypes,
  Vcl.Controls,
  Vcl.Graphics,
  Vcl.ExtCtrls,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Effect.Base;

type
  { Smooth TColor transition for VCL controls (TPanel, TShape, TForm, or any Color property) }
  TFluentColorTransitionEffect = class(TFluentMotionEffectBase)
  private
    FHasExplicitFrom: Boolean;
    FStartColor: TColor;
    FTargetColor: TColor;
    function ReadControlColor: TColor;
    procedure WriteControlColor(const AColor: TColor);
  protected
    procedure DoStart; override;
    procedure DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single); override;
    procedure DoFinish; override;
    procedure DoReset; override;
  public
    constructor CreateColor(const ATargetColor: TColor; const ADurationMs: Cardinal = 250);
    constructor CreateFromTo(const AFromColor, ATargetColor: TColor; const ADurationMs: Cardinal = 250);
  end;

implementation

{ TFluentColorTransitionEffect }

constructor TFluentColorTransitionEffect.CreateColor(const ATargetColor: TColor; const ADurationMs: Cardinal);
begin
  inherited Create(ADurationMs);
  FHasExplicitFrom := False;
  FTargetColor := ATargetColor;
  FStartColor := clBtnFace;
end;

constructor TFluentColorTransitionEffect.CreateFromTo(const AFromColor, ATargetColor: TColor; const ADurationMs: Cardinal);
begin
  inherited Create(ADurationMs);
  FHasExplicitFrom := True;
  FStartColor := AFromColor;
  FTargetColor := ATargetColor;
end;

function TFluentColorTransitionEffect.ReadControlColor: TColor;
var
  PropInfo: PPropInfo;
begin
  Result := clBtnFace;
  if not Assigned(FControl) then
    Exit;

  if FControl is TShape then
    Exit(TShape(FControl).Brush.Color);

  PropInfo := GetPropInfo(FControl, 'Color');
  if Assigned(PropInfo) then
    Result := TColor(GetOrdProp(FControl, PropInfo));
end;

procedure TFluentColorTransitionEffect.WriteControlColor(const AColor: TColor);
var
  PropInfo: PPropInfo;
begin
  if not Assigned(FControl) then
    Exit;

  if FControl is TShape then
  begin
    TShape(FControl).Brush.Color := AColor;
    Exit;
  end;

  if FControl is TCustomPanel then
    TCustomPanel(FControl).ParentBackground := False;

  PropInfo := GetPropInfo(FControl, 'Color');
  if Assigned(PropInfo) then
    SetOrdProp(FControl, PropInfo, Longint(AColor));
end;

procedure TFluentColorTransitionEffect.DoStart;
begin
  if not FHasExplicitFrom then
    FStartColor := ReadControlColor
  else
    WriteControlColor(FStartColor);
end;

procedure TFluentColorTransitionEffect.DoUpdate(const AProgress: Single; const AElapsedTimeSec: Single);
begin
  WriteControlColor(TFluentColorHelper.Lerp(FStartColor, FTargetColor, AProgress));
end;

procedure TFluentColorTransitionEffect.DoFinish;
begin
  if FIsReversed then
    WriteControlColor(FStartColor)
  else
    WriteControlColor(FTargetColor);
end;

procedure TFluentColorTransitionEffect.DoReset;
begin
  WriteControlColor(FStartColor);
  inherited DoReset;
end;

end.
