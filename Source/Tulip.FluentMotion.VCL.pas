{*******************************************************************************
  TulipFluentMotion VCL - Standalone Fluent Animation Library for Delphi VCL

  Unit:      Tulip.FluentMotion.VCL
  Author:    Samer Assil
  Copyright: (c) 2026 Samer Assil
  License:   MPL-2.0 (SPDX-License-Identifier: MPL-2.0)
*******************************************************************************}
unit Tulip.FluentMotion.VCL;

interface

uses
  Vcl.Controls,
  Vcl.Forms,
  Tulip.FluentMotion.VCL.Types,
  Tulip.FluentMotion.VCL.Interfaces,
  Tulip.FluentMotion.VCL.Phase,
  Tulip.FluentMotion.VCL.Engine,
  Tulip.FluentMotion.VCL.Driver,
  Tulip.FluentMotion.VCL.FormDriver,
  Tulip.FluentMotion.VCL.Builder,
  Tulip.FluentMotion.VCL.Helper,
  Tulip.FluentMotion.VCL.Effect.Base,
  Tulip.FluentMotion.VCL.Effect.Translate,
  Tulip.FluentMotion.VCL.Effect.Resize,
  Tulip.FluentMotion.VCL.Effect.Shake,
  Tulip.FluentMotion.VCL.Effect.ColorTransition,
  Tulip.FluentMotion.VCL.Effect.Transition,
  Tulip.FluentMotion.VCL.Effect.Wait;

const
  TULIP_FLUENT_MOTION_VCL_VERSION       = '1.2.0';
  TULIP_FLUENT_MOTION_VCL_VERSION_MAJOR = 1;
  TULIP_FLUENT_MOTION_VCL_VERSION_MINOR = 2;
  TULIP_FLUENT_MOTION_VCL_VERSION_PATCH = 0;
  TULIP_FLUENT_MOTION_VCL_EDITION       = 'VCL-CE';

type
  { Re-export Core VCL Types for convenient single-unit uses clause }
  TFluentEase = Tulip.FluentMotion.VCL.Types.TFluentEase;
  TFluentSpring = Tulip.FluentMotion.VCL.Types.TFluentSpring;
  TTransitionDirection = Tulip.FluentMotion.VCL.Types.TTransitionDirection;
  TMotionAnchor = Tulip.FluentMotion.VCL.Types.TMotionAnchor;
  TResizeAnchor = Tulip.FluentMotion.VCL.Types.TResizeAnchor;
  TFluentColorHelper = Tulip.FluentMotion.VCL.Types.TFluentColorHelper;

  TMotionCallback = Tulip.FluentMotion.VCL.Interfaces.TMotionCallback;
  TMotionProgressCallback = Tulip.FluentMotion.VCL.Interfaces.TMotionProgressCallback;
  IMotionEffect = Tulip.FluentMotion.VCL.Interfaces.IMotionEffect;
  IAnchorableEffect = Tulip.FluentMotion.VCL.Interfaces.IAnchorableEffect;
  IMotionPhase = Tulip.FluentMotion.VCL.Interfaces.IMotionPhase;
  IMotionDriver = Tulip.FluentMotion.VCL.Interfaces.IMotionDriver;
  IMotionBuilder = Tulip.FluentMotion.VCL.Interfaces.IMotionBuilder;

  TFluentMotionDriver = Tulip.FluentMotion.VCL.Driver.TFluentMotionDriver;
  TFluentMotionFormDriver = Tulip.FluentMotion.VCL.FormDriver.TFluentMotionFormDriver;
  TFluentMotionEngine = Tulip.FluentMotion.VCL.Engine.TFluentMotionEngine;

  TFluentMotionControlHelper = class helper(Tulip.FluentMotion.VCL.Helper.TFluentMotionControlHelper) for TControl end;
  TFluentMotionFormHelper = class helper(Tulip.FluentMotion.VCL.Helper.TFluentMotionFormHelper) for TCustomForm end;

implementation

end.
