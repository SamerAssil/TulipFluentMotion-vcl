{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Builder
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Builder;

interface

uses
  System.SysUtils,
  System.Math,
  System.Types,
  System.Generics.Collections,
  Vcl.Controls,
  Vcl.Graphics,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Phase,
  Tulip.FluentMotion.VCL.Driver,
  Tulip.FluentMotion.VCL.Effect.Base;

type
  { Declarative Fluent Builder for VCL Controls }
  TFluentMotionBuilder = class(TInterfacedObject, IMotionBuilder)
  private
    FControl: TControl;
    FPhases: TList<IMotionPhase>;
    FCurrentPhase: IMotionPhase;
    FLastEffect: TFluentMotionEffectBase;
    FCurrentEase: TFluentEase;
    FUseSpring: Boolean;
    FCurrentSpring: TFluentSpring;
    FCurrentDelayMs: Cardinal;
    FCurrentAnchor: TMotionAnchor;
    FCustomAnchorPoint: TPointF;
    FHasExplicitAnchor: Boolean;
    FRepeatCount: Integer;
    FAutoreverse: Boolean;
    FSpeed: Single;
    FOnProgress: TMotionProgressCallback;
    FOnComplete: TMotionCallback;
    procedure EnsurePhase;
    procedure AddEffectToPhase(const AEffect: TFluentMotionEffectBase);
    function PrepareDriver: TFluentMotionDriver;
  public
    constructor Create(const AControl: TControl);
    destructor Destroy; override;

    { Timing, Physics & Playback }
    function Duration(const ADurationMs: Cardinal): IMotionBuilder;
    function Delay(const ADelayMs: Cardinal): IMotionBuilder;
    function Speed(const ASpeed: Single): IMotionBuilder;
    function WithEase(const AEase: TFluentEase): IMotionBuilder;
    function WithSpring(const ASpring: TFluentSpring): IMotionBuilder;
    function PhaseEase(const AEase: TFluentEase): IMotionBuilder;
    function PhaseSpring(const ASpring: TFluentSpring): IMotionBuilder;
    function RepeatCount(const ACount: Integer): IMotionBuilder;
    function RepeatForever(const AAutoreverse: Boolean = True): IMotionBuilder;
    function Autoreverse(const AEnabled: Boolean = True): IMotionBuilder;
    function Anchor(const AAnchor: TMotionAnchor): IMotionBuilder; overload;
    function Anchor(const ACustomPoint: TPointF): IMotionBuilder; overload;

    { Position & Layout Motion }
    function Move(const ADeltaX, ADeltaY: Integer; const ADurationMs: Cardinal = 250): IMotionBuilder;
    function MoveX(const ADeltaX: Integer; const ADurationMs: Cardinal = 250): IMotionBuilder;
    function MoveY(const ADeltaY: Integer; const ADurationMs: Cardinal = 250): IMotionBuilder;
    function MoveTo(const ATargetX, ATargetY: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft): IMotionBuilder; overload;
    function MoveTo(const ATargetPoint: TPoint; const ADurationMs: Cardinal = 250; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft): IMotionBuilder; overload;
    function SnapTo(const ATargetX, ATargetY: Integer; const AAnchor: TMotionAnchor = TMotionAnchor.TopLeft): IMotionBuilder; overload;
    function SnapTo(const ATargetControl: TControl; const AAnchor: TMotionAnchor = TMotionAnchor.Center): IMotionBuilder; overload;

    function ResizeTo(const ATargetWidth, ATargetHeight: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.TopLeft): IMotionBuilder;
    function ResizeWidth(const ATargetWidth: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.TopLeft): IMotionBuilder;
    function ResizeHeight(const ATargetHeight: Integer; const ADurationMs: Cardinal = 250; const AAnchor: TResizeAnchor = TResizeAnchor.TopLeft): IMotionBuilder;

    { Color & VCL-Native Micro-Interactions }
    function ColorTo(const ATargetColor: TColor; const ADurationMs: Cardinal = 250): IMotionBuilder; overload;
    function ColorTo(const AFromColor, ATargetColor: TColor; const ADurationMs: Cardinal): IMotionBuilder; overload;
    function ColorFromTo(const AFromColor, ATargetColor: TColor; const ADurationMs: Cardinal = 250): IMotionBuilder;

    function Shake(const AIntensity: Integer = 8; const ADurationMs: Cardinal = 320): IMotionBuilder;
    function Bounce(const AHeight: Integer = 16; const ADurationMs: Cardinal = 320): IMotionBuilder;
    function SlideIn(const ADirection: TTransitionDirection = TTransitionDirection.FromLeft; const ADistance: Integer = 0; const ADurationMs: Cardinal = 300): IMotionBuilder;
    function SlideOut(const ADirection: TTransitionDirection = TTransitionDirection.FromRight; const ADistance: Integer = 0; const ADurationMs: Cardinal = 300): IMotionBuilder;

    { Sequencing & Callbacks }
    function Wait(const AWaitMs: Cardinal): IMotionBuilder;
    function &Then: IMotionBuilder;
    function ThenDo(const ACallback: TMotionCallback): IMotionBuilder;
    function OnProgress(const ACallback: TMotionProgressCallback): IMotionBuilder;
    function OnComplete(const ACallback: TMotionCallback): IMotionBuilder;

    { Lifecycle }
    function Start: IMotionBuilder;
    function Stop: IMotionBuilder;
    function Reset: IMotionBuilder;
    function Pause: IMotionBuilder;
    function Resume: IMotionBuilder;
    function Seek(const AProgress: Single): IMotionBuilder;
  end;

implementation

uses
  Tulip.FluentMotion.VCL.Effect.Translate,
  Tulip.FluentMotion.VCL.Effect.Resize,
  Tulip.FluentMotion.VCL.Effect.Shake,
  Tulip.FluentMotion.VCL.Effect.ColorTransition,
  Tulip.FluentMotion.VCL.Effect.Transition,
  Tulip.FluentMotion.VCL.Effect.Wait;

{ TFluentMotionBuilder }

constructor TFluentMotionBuilder.Create(const AControl: TControl);
begin
  inherited Create;
  FControl := AControl;
  FPhases := TList<IMotionPhase>.Create;
  FCurrentPhase := nil;
  FLastEffect := nil;
  FCurrentEase := TFluentEase.OutCubic;
  FUseSpring := False;
  FCurrentSpring := TFluentSpring.Smooth;
  FCurrentDelayMs := 0;
  FCurrentAnchor := TMotionAnchor.TopLeft;
  FCustomAnchorPoint := PointF(0.0, 0.0);
  FHasExplicitAnchor := False;
  FRepeatCount := 0;
  FAutoreverse := False;
  FSpeed := 1.0;
  FOnProgress := nil;
  FOnComplete := nil;
end;

destructor TFluentMotionBuilder.Destroy;
begin
  FCurrentPhase := nil;
  FreeAndNil(FPhases);
  inherited Destroy;
end;

procedure TFluentMotionBuilder.EnsurePhase;
begin
  if not Assigned(FCurrentPhase) then
  begin
    FCurrentPhase := TFluentMotionPhase.Create;
    FPhases.Add(FCurrentPhase);
  end;
end;

procedure TFluentMotionBuilder.AddEffectToPhase(const AEffect: TFluentMotionEffectBase);
var
  LEffIntf: IMotionEffect;
begin
  EnsurePhase;
  AEffect.Attach(FControl);
  if FUseSpring then
    AEffect.SetSpring(FCurrentSpring)
  else
    AEffect.SetEase(FCurrentEase);

  if FCurrentDelayMs > 0 then
    AEffect.SetDelay(FCurrentDelayMs);

  LEffIntf := AEffect;
  FCurrentPhase.AddEffect(LEffIntf);
  FLastEffect := AEffect;
end;

function TFluentMotionBuilder.PrepareDriver: TFluentMotionDriver;
var
  Phase: IMotionPhase;
begin
  Result := nil;
  if not Assigned(FControl) or (FPhases.Count = 0) then
    Exit;

  Result := TFluentMotionDriver.GetOrCreate(FControl);
  Result.ClearPhases;
  Result.SetRepeatCount(FRepeatCount);
  Result.SetAutoreverse(FAutoreverse);
  Result.SetSpeed(FSpeed);
  Result.OnProgress := FOnProgress;
  Result.OnComplete := FOnComplete;

  for Phase in FPhases do
    Result.AddPhase(Phase);
end;

function TFluentMotionBuilder.Duration(const ADurationMs: Cardinal): IMotionBuilder;
begin
  if Assigned(FLastEffect) then
    FLastEffect.SetDuration(ADurationMs);
  Result := Self;
end;

function TFluentMotionBuilder.Delay(const ADelayMs: Cardinal): IMotionBuilder;
begin
  FCurrentDelayMs := ADelayMs;
  if Assigned(FLastEffect) then
    FLastEffect.SetDelay(ADelayMs);
  Result := Self;
end;

function TFluentMotionBuilder.Speed(const ASpeed: Single): IMotionBuilder;
begin
  FSpeed := Max(0.05, ASpeed);
  Result := Self;
end;

function TFluentMotionBuilder.WithEase(const AEase: TFluentEase): IMotionBuilder;
begin
  if Assigned(FLastEffect) then
    FLastEffect.SetEase(AEase)
  else
  begin
    FCurrentEase := AEase;
    FUseSpring := False;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.WithSpring(const ASpring: TFluentSpring): IMotionBuilder;
begin
  if Assigned(FLastEffect) then
    FLastEffect.SetSpring(ASpring)
  else
  begin
    FCurrentSpring := ASpring;
    FUseSpring := True;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.PhaseEase(const AEase: TFluentEase): IMotionBuilder;
var
  I: Integer;
  Eff: IMotionEffect;
begin
  FCurrentEase := AEase;
  FUseSpring := False;
  if Assigned(FCurrentPhase) then
  begin
    for I := 0 to FCurrentPhase.GetEffectsCount - 1 do
    begin
      Eff := FCurrentPhase.GetEffect(I);
      if Eff is TFluentMotionEffectBase then
        TFluentMotionEffectBase(Eff).SetEase(AEase);
    end;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.PhaseSpring(const ASpring: TFluentSpring): IMotionBuilder;
var
  I: Integer;
  Eff: IMotionEffect;
begin
  FCurrentSpring := ASpring;
  FUseSpring := True;
  if Assigned(FCurrentPhase) then
  begin
    for I := 0 to FCurrentPhase.GetEffectsCount - 1 do
    begin
      Eff := FCurrentPhase.GetEffect(I);
      if Eff is TFluentMotionEffectBase then
        TFluentMotionEffectBase(Eff).SetSpring(ASpring);
    end;
  end;
  Result := Self;
end;

function TFluentMotionBuilder.RepeatCount(const ACount: Integer): IMotionBuilder;
begin
  FRepeatCount := ACount;
  Result := Self;
end;

function TFluentMotionBuilder.RepeatForever(const AAutoreverse: Boolean): IMotionBuilder;
begin
  FRepeatCount := -1;
  FAutoreverse := AAutoreverse;
  Result := Self;
end;

function TFluentMotionBuilder.Autoreverse(const AEnabled: Boolean): IMotionBuilder;
begin
  FAutoreverse := AEnabled;
  Result := Self;
end;

function TFluentMotionBuilder.Anchor(const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  FCurrentAnchor := AAnchor;
  FHasExplicitAnchor := True;
  if Assigned(FLastEffect) then
    FLastEffect.SetAnchor(AAnchor, FCustomAnchorPoint);
  Result := Self;
end;

function TFluentMotionBuilder.Anchor(const ACustomPoint: TPointF): IMotionBuilder;
begin
  FCurrentAnchor := TMotionAnchor.Custom;
  FCustomAnchorPoint := ACustomPoint;
  FHasExplicitAnchor := True;
  if Assigned(FLastEffect) then
    FLastEffect.SetAnchor(TMotionAnchor.Custom, ACustomPoint);
  Result := Self;
end;

function TFluentMotionBuilder.Move(const ADeltaX, ADeltaY: Integer; const ADurationMs: Cardinal): IMotionBuilder;
begin
  AddEffectToPhase(TFluentTranslateEffect.CreateRelative(ADeltaX, ADeltaY, ADurationMs));
  Result := Self;
end;

function TFluentMotionBuilder.MoveX(const ADeltaX: Integer; const ADurationMs: Cardinal): IMotionBuilder;
begin
  Result := Move(ADeltaX, 0, ADurationMs);
end;

function TFluentMotionBuilder.MoveY(const ADeltaY: Integer; const ADurationMs: Cardinal): IMotionBuilder;
begin
  Result := Move(0, ADeltaY, ADurationMs);
end;

function TFluentMotionBuilder.MoveTo(const ATargetX, ATargetY: Integer; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  Eff: TFluentTranslateEffect;
  UseAnchor: TMotionAnchor;
begin
  if (AAnchor = TMotionAnchor.TopLeft) and FHasExplicitAnchor then
    UseAnchor := FCurrentAnchor
  else
    UseAnchor := AAnchor;

  Eff := TFluentTranslateEffect.CreateAbsolute(ATargetX, ATargetY, ADurationMs, UseAnchor);
  if UseAnchor = TMotionAnchor.Custom then
    Eff.SetAnchor(TMotionAnchor.Custom, FCustomAnchorPoint);
  AddEffectToPhase(Eff);
  Result := Self;
end;

function TFluentMotionBuilder.MoveTo(const ATargetPoint: TPoint; const ADurationMs: Cardinal; const AAnchor: TMotionAnchor): IMotionBuilder;
begin
  Result := MoveTo(ATargetPoint.X, ATargetPoint.Y, ADurationMs, AAnchor);
end;

function TFluentMotionBuilder.SnapTo(const ATargetX, ATargetY: Integer; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  LNorm: TPointF;
begin
  if Assigned(FControl) then
  begin
    LNorm := AAnchor.ToPointF(FCustomAnchorPoint);
    FControl.SetBounds(
      ATargetX - Round(FControl.Width * LNorm.X),
      ATargetY - Round(FControl.Height * LNorm.Y),
      FControl.Width,
      FControl.Height
    );
  end;
  Result := Self;
end;

function TFluentMotionBuilder.SnapTo(const ATargetControl: TControl; const AAnchor: TMotionAnchor): IMotionBuilder;
var
  LNorm: TPointF;
  LScreenPt, LLocalPt: TPoint;
begin
  if Assigned(FControl) and Assigned(ATargetControl) and Assigned(ATargetControl.Parent) then
  begin
    LNorm := AAnchor.ToPointF(FCustomAnchorPoint);
    LScreenPt := ATargetControl.Parent.ClientToScreen(
      Point(
        ATargetControl.Left + Round(ATargetControl.Width * LNorm.X),
        ATargetControl.Top + Round(ATargetControl.Height * LNorm.Y)
      )
    );
    if Assigned(FControl.Parent) then
      LLocalPt := FControl.Parent.ScreenToClient(LScreenPt)
    else
      LLocalPt := LScreenPt;

    SnapTo(LLocalPt.X, LLocalPt.Y, AAnchor);
  end;
  Result := Self;
end;

function TFluentMotionBuilder.ResizeTo(const ATargetWidth, ATargetHeight: Integer; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor): IMotionBuilder;
begin
  AddEffectToPhase(TFluentResizeEffect.CreateSize(ATargetWidth, ATargetHeight, True, True, ADurationMs, AAnchor));
  Result := Self;
end;

function TFluentMotionBuilder.ResizeWidth(const ATargetWidth: Integer; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor): IMotionBuilder;
begin
  AddEffectToPhase(TFluentResizeEffect.CreateSize(ATargetWidth, 0, True, False, ADurationMs, AAnchor));
  Result := Self;
end;

function TFluentMotionBuilder.ResizeHeight(const ATargetHeight: Integer; const ADurationMs: Cardinal; const AAnchor: TResizeAnchor): IMotionBuilder;
begin
  AddEffectToPhase(TFluentResizeEffect.CreateSize(0, ATargetHeight, False, True, ADurationMs, AAnchor));
  Result := Self;
end;

function TFluentMotionBuilder.ColorTo(const ATargetColor: TColor; const ADurationMs: Cardinal): IMotionBuilder;
begin
  AddEffectToPhase(TFluentColorTransitionEffect.CreateColor(ATargetColor, ADurationMs));
  Result := Self;
end;

function TFluentMotionBuilder.ColorTo(const AFromColor, ATargetColor: TColor; const ADurationMs: Cardinal): IMotionBuilder;
begin
  Result := ColorFromTo(AFromColor, ATargetColor, ADurationMs);
end;

function TFluentMotionBuilder.ColorFromTo(const AFromColor, ATargetColor: TColor; const ADurationMs: Cardinal): IMotionBuilder;
begin
  AddEffectToPhase(TFluentColorTransitionEffect.CreateFromTo(AFromColor, ATargetColor, ADurationMs));
  Result := Self;
end;

function TFluentMotionBuilder.Shake(const AIntensity: Integer; const ADurationMs: Cardinal): IMotionBuilder;
begin
  AddEffectToPhase(TFluentShakeEffect.CreateShake(AIntensity, ADurationMs));
  Result := Self;
end;

function TFluentMotionBuilder.Bounce(const AHeight: Integer; const ADurationMs: Cardinal): IMotionBuilder;
begin
  AddEffectToPhase(TFluentTranslateEffect.CreateBounce(AHeight, ADurationMs));
  Result := Self;
end;

function TFluentMotionBuilder.SlideIn(const ADirection: TTransitionDirection; const ADistance: Integer; const ADurationMs: Cardinal): IMotionBuilder;
begin
  AddEffectToPhase(TFluentSlideEffect.CreateSlide(True, ADirection, ADistance, ADurationMs));
  Result := Self;
end;

function TFluentMotionBuilder.SlideOut(const ADirection: TTransitionDirection; const ADistance: Integer; const ADurationMs: Cardinal): IMotionBuilder;
begin
  AddEffectToPhase(TFluentSlideEffect.CreateSlide(False, ADirection, ADistance, ADurationMs));
  Result := Self;
end;

function TFluentMotionBuilder.Wait(const AWaitMs: Cardinal): IMotionBuilder;
begin
  AddEffectToPhase(TFluentWaitEffect.CreateWait(AWaitMs));
  Result := Self;
end;

function TFluentMotionBuilder.&Then: IMotionBuilder;
begin
  FCurrentPhase := nil;
  FLastEffect := nil;
  FCurrentDelayMs := 0;
  Result := Self;
end;

function TFluentMotionBuilder.ThenDo(const ACallback: TMotionCallback): IMotionBuilder;
begin
  &Then;
  AddEffectToPhase(TFluentWaitEffect.CreateCallback(ACallback));
  &Then;
  Result := Self;
end;

function TFluentMotionBuilder.OnProgress(const ACallback: TMotionProgressCallback): IMotionBuilder;
begin
  FOnProgress := ACallback;
  Result := Self;
end;

function TFluentMotionBuilder.OnComplete(const ACallback: TMotionCallback): IMotionBuilder;
begin
  FOnComplete := ACallback;
  Result := Self;
end;

function TFluentMotionBuilder.Start: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  Result := Self;
  Driver := PrepareDriver;
  if Assigned(Driver) then
    Driver.Start;
end;

function TFluentMotionBuilder.Stop: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  Result := Self;
  if Assigned(FControl) then
  begin
    Driver := TFluentMotionDriver.FindDriver(FControl);
    if Assigned(Driver) then
      Driver.Stop;
  end;
end;

function TFluentMotionBuilder.Reset: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  Result := Self;
  if Assigned(FControl) then
  begin
    Driver := TFluentMotionDriver.FindDriver(FControl);
    if Assigned(Driver) then
      Driver.Reset;
  end;
end;

function TFluentMotionBuilder.Pause: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  Result := Self;
  if Assigned(FControl) then
  begin
    Driver := TFluentMotionDriver.FindDriver(FControl);
    if Assigned(Driver) then
      Driver.Pause;
  end;
end;

function TFluentMotionBuilder.Resume: IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  Result := Self;
  if Assigned(FControl) then
  begin
    Driver := TFluentMotionDriver.FindDriver(FControl);
    if Assigned(Driver) then
      Driver.Resume;
  end;
end;

function TFluentMotionBuilder.Seek(const AProgress: Single): IMotionBuilder;
var
  Driver: TFluentMotionDriver;
begin
  Result := Self;
  if not Assigned(FControl) then
    Exit;

  if FPhases.Count > 0 then
    Driver := PrepareDriver
  else
    Driver := TFluentMotionDriver.FindDriver(FControl);

  if Assigned(Driver) then
    Driver.Seek(AProgress);
end;

end.
