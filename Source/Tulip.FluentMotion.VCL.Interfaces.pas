{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL.Interfaces
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL.Interfaces;

interface

uses
  System.SysUtils,
  System.Types,
  Vcl.Controls,
  Vcl.Graphics,
  Tulip.FluentMotion.VCL.Types;

type
  TMotionCallback = reference to procedure;
  TMotionProgressCallback = reference to procedure(const AProgress: Single);

  IMotionEffect = interface
    ['{1E8A2B9C-4F5E-4D3C-B1A2-9E8D7C6B5A01}']
    procedure Attach(const AControl: TControl);
    procedure Detach;
    procedure Start;
    procedure Update(const AProgress: Single; const AElapsedTimeSec: Single);
    procedure Finish;
    procedure Reset;
    function GetDurationMs: Cardinal;
    function GetDelayMs: Cardinal;
    function IsFinished: Boolean;
  end;

  IAnchorableEffect = interface
    ['{3EB8E2A7-1D45-4E7B-89A0-3C4D5E6F7A03}']
    procedure SetAnchor(const AAnchor: TMotionAnchor; const ACustomPoint: TPointF);
    function GetAnchor: TMotionAnchor;
    function GetAnchorPoint: TPointF;
  end;

  IMotionPhase = interface
    ['{4EBD5E2F-7081-4C6D-E4D5-2FB1AF9E8D04}']
    procedure AddEffect(const AEffect: IMotionEffect);
    procedure Start;
    procedure Update(const ADeltaTimeSec: Single);
    function IsFinished: Boolean;
    procedure Reset;
    procedure Finish;
    function GetTotalDurationMs: Cardinal;
    function GetEffectsCount: Integer;
    function GetEffect(const Index: Integer): IMotionEffect;
    procedure SetReversed(const AReversed: Boolean);
    function IsReversed: Boolean;
    procedure Restart;
    procedure Seek(const AProgress: Single);
  end;

  IMotionDriver = interface
    ['{5ECE6F30-8192-4D7E-F5E6-30C2B0AF9E05}']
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
  end;

  { Declarative Fluent Builder for VCL Controls }
  IMotionBuilder = interface
    ['{6EDF7041-92A3-4E8F-06F7-41D3C1BAAF06}']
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

end.
