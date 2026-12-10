object FormMain: TFormMain
  Left = 0
  Top = 0
  Caption = 'TulipFluentMotion VCL-CE - Comprehensive Showcase'
  ClientHeight = 590
  ClientWidth = 860
  Color = 15987699
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnShow = FormShow
  TextHeight = 17
  object PanelHeader: TPanel
    Left = 0
    Top = 0
    Width = 860
    Height = 64
    Align = alTop
    BevelOuter = bvNone
    Color = 3088922
    ParentBackground = False
    TabOrder = 0
    object LabelTitle: TLabel
      Left = 20
      Top = 10
      Width = 282
      Height = 25
      Caption = 'TulipFluentMotion VCL-CE'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -19
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LabelSubtitle: TLabel
      Left = 20
      Top = 37
      Width = 420
      Height = 17
      Caption = 'Standalone VCL Motion Engine - Springs, 31 Easing Curves, Anchors, DwmFlush VSync'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 13619151
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object CheckVSync: TCheckBox
      Left = 650
      Top = 22
      Width = 195
      Height = 20
      Caption = 'Use DwmFlush VSync'
      Checked = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWhite
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      State = cbChecked
      TabOrder = 0
      OnClick = CheckVSyncClick
    end
  end
  object PageControlMain: TPageControl
    Left = 12
    Top = 76
    Width = 836
    Height = 468
    ActivePage = TabSprings
    TabOrder = 1
    object TabSprings: TTabSheet
      Caption = '1. Springs && Easing'
      object PanelTrack1: TPanel
        Left = 16
        Top = 16
        Width = 796
        Height = 64
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 0
        object PanelRunnerSmooth: TPanel
          Left = 12
          Top = 10
          Width = 140
          Height = 44
          BevelOuter = bvNone
          Caption = 'Spring.Smooth'
          Color = 14055469
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
        end
      end
      object PanelTrack2: TPanel
        Left = 16
        Top = 92
        Width = 796
        Height = 64
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 1
        object PanelRunnerBouncy: TPanel
          Left = 12
          Top = 10
          Width = 140
          Height = 44
          BevelOuter = bvNone
          Caption = 'Spring.Bouncy'
          Color = 5416494
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
        end
      end
      object PanelTrack3: TPanel
        Left = 16
        Top = 168
        Width = 796
        Height = 64
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 2
        object PanelRunnerSnappy: TPanel
          Left = 12
          Top = 10
          Width = 140
          Height = 44
          BevelOuter = bvNone
          Caption = 'Spring.Snappy'
          Color = 12077962
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
        end
      end
      object PanelTrack4: TPanel
        Left = 16
        Top = 244
        Width = 796
        Height = 64
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 3
        object PanelRunnerEase: TPanel
          Left = 12
          Top = 10
          Width = 140
          Height = 44
          BevelOuter = bvNone
          Caption = 'OutBack'
          Color = 5266664
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -13
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
        end
      end
      object LabelEasePick: TLabel
        Left = 16
        Top = 334
        Width = 126
        Height = 17
        Caption = 'Track 4 Easing Curve:'
      end
      object ComboEase: TComboBox
        Left = 152
        Top = 330
        Width = 170
        Height = 25
        Style = csDropDownList
        TabOrder = 4
      end
      object LabelSpeedPick: TLabel
        Left = 344
        Top = 334
        Width = 42
        Height = 17
        Caption = 'Speed:'
      end
      object ComboSpeed: TComboBox
        Left = 396
        Top = 330
        Width = 90
        Height = 25
        Style = csDropDownList
        TabOrder = 5
      end
      object BtnRunRace: TButton
        Left = 520
        Top = 324
        Width = 150
        Height = 38
        Caption = 'Run Race!'
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -13
        Font.Name = 'Segoe UI'
        Font.Style = [fsBold]
        ParentFont = False
        TabOrder = 6
        OnClick = BtnRunRaceClick
      end
      object BtnResetRace: TButton
        Left = 682
        Top = 324
        Width = 130
        Height = 38
        Caption = 'Reset Tracks'
        TabOrder = 7
        OnClick = BtnResetRaceClick
      end
    end
    object TabAnchors: TTabSheet
      Caption = '2. Anchors && Tab Bar'
      object PanelTabBar: TPanel
        Left = 16
        Top = 16
        Width = 796
        Height = 56
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 0
        object BtnTab1: TButton
          Left = 16
          Top = 8
          Width = 130
          Height = 36
          Caption = 'Dashboard'
          TabOrder = 0
          OnClick = TabButtonClick
        end
        object BtnTab2: TButton
          Left = 160
          Top = 8
          Width = 160
          Height = 36
          Caption = 'Orders && Sales'
          TabOrder = 1
          OnClick = TabButtonClick
        end
        object BtnTab3: TButton
          Left = 334
          Top = 8
          Width = 120
          Height = 36
          Caption = 'Reports'
          TabOrder = 2
          OnClick = TabButtonClick
        end
        object BtnTab4: TButton
          Left = 468
          Top = 8
          Width = 150
          Height = 36
          Caption = 'System Settings'
          TabOrder = 3
          OnClick = TabButtonClick
        end
        object PanelTabIndicator: TPanel
          Left = 16
          Top = 48
          Width = 130
          Height = 5
          BevelOuter = bvNone
          Color = 14055469
          ParentBackground = False
          TabOrder = 4
        end
      end
      object LabelTabContent: TLabel
        Left = 16
        Top = 82
        Width = 420
        Height = 17
        Caption = 'Click any tab button above to animate the sliding indicator bar.'
      end
      object PanelAnchorStage: TPanel
        Left = 16
        Top = 112
        Width = 796
        Height = 250
        BevelOuter = bvNone
        Color = clWhite
        ParentBackground = False
        TabOrder = 1
        object PanelAnchorCard: TPanel
          Left = 323
          Top = 85
          Width = 150
          Height = 80
          BevelOuter = bvNone
          Caption = 'Anchor Card'
          Color = 14055469
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -14
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
        end
      end
      object LabelResizeAnchor: TLabel
        Left = 16
        Top = 382
        Width = 88
        Height = 17
        Caption = 'Resize Anchor:'
      end
      object ComboResizeAnchor: TComboBox
        Left = 114
        Top = 378
        Width = 160
        Height = 25
        Style = csDropDownList
        TabOrder = 2
      end
      object BtnAnchorResize: TButton
        Left = 290
        Top = 372
        Width = 220
        Height = 36
        Caption = 'Expand / Collapse Card'
        TabOrder = 3
        OnClick = BtnAnchorResizeClick
      end
    end
    object TabMicro: TTabSheet
      Caption = '3. Micro-Interactions'
      object GroupLogin: TGroupBox
        Left = 16
        Top = 16
        Width = 360
        Height = 395
        Caption = ' Login Error Feedback (Shake + Toast) '
        TabOrder = 0
        object LabelPass: TLabel
          Left = 20
          Top = 36
          Width = 62
          Height = 17
          Caption = 'Password:'
        end
        object EditPassword: TEdit
          Left = 20
          Top = 60
          Width = 220
          Height = 25
          PasswordChar = '*'
          TabOrder = 0
          Text = 'wrong-password'
        end
        object BtnLoginTest: TButton
          Left = 252
          Top = 58
          Width = 88
          Height = 30
          Caption = 'Sign In'
          TabOrder = 1
          OnClick = BtnLoginTestClick
        end
        object PanelErrorToast: TPanel
          Left = 20
          Top = 108
          Width = 310
          Height = 34
          BevelOuter = bvNone
          Caption = 'Invalid password! Please try again.'
          Color = 4474085
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -12
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentBackground = False
          ParentFont = False
          TabOrder = 2
        end
      end
      object GroupCards: TGroupBox
        Left = 392
        Top = 16
        Width = 420
        Height = 395
        Caption = ' ColorTo, Bounce && SlideIn / SlideOut '
        TabOrder = 1
        object PanelMicroCard: TPanel
          Left = 120
          Top = 76
          Width = 180
          Height = 100
          BevelOuter = bvNone
          Caption = 'Interactive Card'
          Color = 14055469
          Font.Charset = DEFAULT_CHARSET
          Font.Color = clWhite
          Font.Height = -14
          Font.Name = 'Segoe UI'
          Font.Style = [fsBold]
          ParentBackground = False
          ParentFont = False
          TabOrder = 0
        end
        object BtnMicroBounce: TButton
          Left = 20
          Top = 224
          Width = 180
          Height = 34
          Caption = 'Bounce Card'
          TabOrder = 1
          OnClick = BtnMicroBounceClick
        end
        object BtnColorBlue: TButton
          Left = 20
          Top = 272
          Width = 88
          Height = 32
          Caption = 'Blue'
          TabOrder = 2
          OnClick = BtnColorBlueClick
        end
        object BtnColorGreen: TButton
          Left = 116
          Top = 272
          Width = 88
          Height = 32
          Caption = 'Emerald'
          TabOrder = 3
          OnClick = BtnColorGreenClick
        end
        object BtnColorCoral: TButton
          Left = 212
          Top = 272
          Width = 88
          Height = 32
          Caption = 'Coral'
          TabOrder = 4
          OnClick = BtnColorCoralClick
        end
        object BtnColorPurple: TButton
          Left = 308
          Top = 272
          Width = 88
          Height = 32
          Caption = 'Purple'
          TabOrder = 5
          OnClick = BtnColorPurpleClick
        end
        object ComboSlideDir: TComboBox
          Left = 20
          Top = 324
          Width = 160
          Height = 25
          Style = csDropDownList
          TabOrder = 6
        end
        object BtnSlideToggle: TButton
          Left = 192
          Top = 320
          Width = 204
          Height = 34
          Caption = 'Toggle SlideIn / SlideOut'
          TabOrder = 7
          OnClick = BtnSlideToggleClick
        end
      end
    end
    object TabPlayback: TTabSheet
      Caption = '4. Chains, Stagger && Seek'
      object GroupStagger: TGroupBox
        Left = 16
        Top = 16
        Width = 370
        Height = 395
        Caption = ' Staggered List Entrance (Delay) '
        TabOrder = 0
        object PanelStaggerBox: TPanel
          Left = 14
          Top = 26
          Width = 342
          Height = 290
          BevelOuter = bvNone
          Color = clWhite
          ParentBackground = False
          TabOrder = 0
          object PanelRow1: TPanel
            Left = 14
            Top = 12
            Width = 314
            Height = 36
            BevelOuter = bvNone
            Caption = 'Order #1042 - Approved'
            Color = 15724527
            ParentBackground = False
            TabOrder = 0
          end
          object PanelRow2: TPanel
            Left = 14
            Top = 56
            Width = 314
            Height = 36
            BevelOuter = bvNone
            Caption = 'Order #1043 - Shipped'
            Color = 15724527
            ParentBackground = False
            TabOrder = 1
          end
          object PanelRow3: TPanel
            Left = 14
            Top = 100
            Width = 314
            Height = 36
            BevelOuter = bvNone
            Caption = 'Order #1044 - In Transit'
            Color = 15724527
            ParentBackground = False
            TabOrder = 2
          end
          object PanelRow4: TPanel
            Left = 14
            Top = 144
            Width = 314
            Height = 36
            BevelOuter = bvNone
            Caption = 'Order #1045 - Out for Delivery'
            Color = 15724527
            ParentBackground = False
            TabOrder = 3
          end
          object PanelRow5: TPanel
            Left = 14
            Top = 188
            Width = 314
            Height = 36
            BevelOuter = bvNone
            Caption = 'Order #1046 - Delivered'
            Color = 15724527
            ParentBackground = False
            TabOrder = 4
          end
        end
        object BtnStaggerPlay: TButton
          Left = 14
          Top = 332
          Width = 342
          Height = 38
          Caption = 'Play Staggered Fly-In'
          TabOrder = 1
          OnClick = BtnStaggerPlayClick
        end
      end
      object GroupPlayback: TGroupBox
        Left = 400
        Top = 16
        Width = 412
        Height = 395
        Caption = ' Chains, RepeatForever, Pause/Resume && Seek '
        TabOrder = 1
        object PanelPlayStage: TPanel
          Left = 14
          Top = 26
          Width = 384
          Height = 160
          BevelOuter = bvNone
          Color = clWhite
          ParentBackground = False
          TabOrder = 0
          object PanelPlayCard: TPanel
            Left = 16
            Top = 20
            Width = 120
            Height = 62
            BevelOuter = bvNone
            Caption = 'Actor'
            Color = 14055469
            Font.Charset = DEFAULT_CHARSET
            Font.Color = clWhite
            Font.Height = -14
            Font.Name = 'Segoe UI'
            Font.Style = [fsBold]
            ParentBackground = False
            ParentFont = False
            TabOrder = 0
          end
        end
        object BtnChainRun: TButton
          Left = 14
          Top = 198
          Width = 186
          Height = 34
          Caption = 'Run 3-Step Chain'
          TabOrder = 1
          OnClick = BtnChainRunClick
        end
        object BtnLoopStart: TButton
          Left = 212
          Top = 198
          Width = 186
          Height = 34
          Caption = 'Start RepeatForever'
          TabOrder = 2
          OnClick = BtnLoopStartClick
        end
        object BtnLoopPause: TButton
          Left = 14
          Top = 240
          Width = 120
          Height = 32
          Caption = 'Pause'
          TabOrder = 3
          OnClick = BtnLoopPauseClick
        end
        object BtnLoopResume: TButton
          Left = 146
          Top = 240
          Width = 120
          Height = 32
          Caption = 'Resume'
          TabOrder = 4
          OnClick = BtnLoopResumeClick
        end
        object BtnLoopStop: TButton
          Left = 278
          Top = 240
          Width = 120
          Height = 32
          Caption = 'Stop'
          TabOrder = 5
          OnClick = BtnLoopStopClick
        end
        object LabelSeek: TLabel
          Left = 14
          Top = 290
          Width = 160
          Height = 17
          Caption = 'Interactive Seek (Scrub):'
        end
        object TrackSeek: TTrackBar
          Left = 14
          Top = 310
          Width = 384
          Height = 30
          Max = 100
          TabOrder = 6
          TickStyle = tsNone
          OnChange = TrackSeekChange
        end
        object ProgressLive: TProgressBar
          Left = 14
          Top = 352
          Width = 384
          Height = 20
          TabOrder = 7
        end
      end
    end
    object TabForm: TTabSheet
      Caption = '5. Form Motion'
      object LabelFormDesc: TLabel
        Left = 24
        Top = 24
        Width = 520
        Height = 17
        Caption = 'Native VCL TForm animations using AlphaBlend and flicker-free SetWindowPos:'
      end
      object BtnFormShake: TButton
        Left = 24
        Top = 64
        Width = 240
        Height = 44
        Caption = 'FormShake (Error Feedback)'
        TabOrder = 0
        OnClick = BtnFormShakeClick
      end
      object BtnFormFadeDemo: TButton
        Left = 24
        Top = 124
        Width = 240
        Height = 44
        Caption = 'FormFadeOut -> FormFadeIn'
        TabOrder = 1
        OnClick = BtnFormFadeDemoClick
      end
      object BtnFormFadeClose: TButton
        Left = 24
        Top = 184
        Width = 240
        Height = 44
        Caption = 'FormFadeOut && Close App'
        TabOrder = 2
        OnClick = BtnFormFadeCloseClick
      end
    end
  end
  object PanelFooter: TPanel
    Left = 0
    Top = 554
    Width = 860
    Height = 36
    Align = alBottom
    BevelOuter = bvNone
    Color = 15132390
    ParentBackground = False
    TabOrder = 2
    object LabelStatus: TLabel
      Left = 16
      Top = 9
      Width = 92
      Height = 17
      Caption = 'Status: Ready'
    end
  end
end
