unit UnitMain;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.TypInfo,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.ComCtrls,
  Tulip.FluentMotion.VCL;

type
  TFormMain = class(TForm)
    PanelHeader: TPanel;
    LabelTitle: TLabel;
    LabelSubtitle: TLabel;
    CheckVSync: TCheckBox;
    PageControlMain: TPageControl;
    { Tab 1: Springs & Easing Race }
    TabSprings: TTabSheet;
    PanelTrack1: TPanel;
    PanelRunnerSmooth: TPanel;
    PanelTrack2: TPanel;
    PanelRunnerBouncy: TPanel;
    PanelTrack3: TPanel;
    PanelRunnerSnappy: TPanel;
    PanelTrack4: TPanel;
    PanelRunnerEase: TPanel;
    LabelEasePick: TLabel;
    ComboEase: TComboBox;
    LabelSpeedPick: TLabel;
    ComboSpeed: TComboBox;
    BtnRunRace: TButton;
    BtnResetRace: TButton;
    { Tab 2: Anchors & Tab Indicator }
    TabAnchors: TTabSheet;
    PanelTabBar: TPanel;
    BtnTab1: TButton;
    BtnTab2: TButton;
    BtnTab3: TButton;
    BtnTab4: TButton;
    PanelTabIndicator: TPanel;
    LabelTabContent: TLabel;
    PanelAnchorStage: TPanel;
    PanelAnchorCard: TPanel;
    LabelResizeAnchor: TLabel;
    ComboResizeAnchor: TComboBox;
    BtnAnchorResize: TButton;
    { Tab 3: Micro-Interactions }
    TabMicro: TTabSheet;
    GroupLogin: TGroupBox;
    LabelPass: TLabel;
    EditPassword: TEdit;
    BtnLoginTest: TButton;
    PanelErrorToast: TPanel;
    GroupCards: TGroupBox;
    PanelMicroCard: TPanel;
    BtnMicroBounce: TButton;
    BtnColorBlue: TButton;
    BtnColorGreen: TButton;
    BtnColorCoral: TButton;
    BtnColorPurple: TButton;
    ComboSlideDir: TComboBox;
    BtnSlideToggle: TButton;
    { Tab 4: Chains, Stagger & Seek }
    TabPlayback: TTabSheet;
    GroupStagger: TGroupBox;
    PanelStaggerBox: TPanel;
    PanelRow1: TPanel;
    PanelRow2: TPanel;
    PanelRow3: TPanel;
    PanelRow4: TPanel;
    PanelRow5: TPanel;
    BtnStaggerPlay: TButton;
    GroupPlayback: TGroupBox;
    PanelPlayStage: TPanel;
    PanelPlayCard: TPanel;
    BtnChainRun: TButton;
    BtnLoopStart: TButton;
    BtnLoopPause: TButton;
    BtnLoopResume: TButton;
    BtnLoopStop: TButton;
    LabelSeek: TLabel;
    TrackSeek: TTrackBar;
    ProgressLive: TProgressBar;
    { Tab 5: Form Motion }
    TabForm: TTabSheet;
    LabelFormDesc: TLabel;
    BtnFormShake: TButton;
    BtnFormFadeDemo: TButton;
    BtnFormFadeClose: TButton;
    { Footer Status }
    PanelFooter: TPanel;
    LabelStatus: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure CheckVSyncClick(Sender: TObject);
    { Tab 1 }
    procedure BtnRunRaceClick(Sender: TObject);
    procedure BtnResetRaceClick(Sender: TObject);
    { Tab 2 }
    procedure TabButtonClick(Sender: TObject);
    procedure BtnAnchorResizeClick(Sender: TObject);
    { Tab 3 }
    procedure BtnLoginTestClick(Sender: TObject);
    procedure BtnMicroBounceClick(Sender: TObject);
    procedure BtnColorBlueClick(Sender: TObject);
    procedure BtnColorGreenClick(Sender: TObject);
    procedure BtnColorCoralClick(Sender: TObject);
    procedure BtnColorPurpleClick(Sender: TObject);
    procedure BtnSlideToggleClick(Sender: TObject);
    { Tab 4 }
    procedure BtnStaggerPlayClick(Sender: TObject);
    procedure BtnChainRunClick(Sender: TObject);
    procedure BtnLoopStartClick(Sender: TObject);
    procedure BtnLoopPauseClick(Sender: TObject);
    procedure BtnLoopResumeClick(Sender: TObject);
    procedure BtnLoopStopClick(Sender: TObject);
    procedure TrackSeekChange(Sender: TObject);
    { Tab 5 }
    procedure BtnFormShakeClick(Sender: TObject);
    procedure BtnFormFadeDemoClick(Sender: TObject);
    procedure BtnFormFadeCloseClick(Sender: TObject);
  private
    FShownOnce: Boolean;
    FRaceAtRight: Boolean;
    FAnchorExpanded: Boolean;
    FMicroVisible: Boolean;
    FSeekBuilder: IMotionBuilder;
    function SelectedEase: TFluentEase;
    function SelectedSpeed: Single;
    function SelectedResizeAnchor: TResizeAnchor;
    function SelectedSlideDirection: TTransitionDirection;
    procedure SetStatus(const AMsg: string);
  end;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

procedure TFormMain.FormCreate(Sender: TObject);
var
  E: TFluentEase;
  RA: TResizeAnchor;
begin
  DoubleBuffered := True;
  PageControlMain.DoubleBuffered := True;
  PanelAnchorStage.DoubleBuffered := True;
  PanelStaggerBox.DoubleBuffered := True;
  PanelPlayStage.DoubleBuffered := True;
  PanelTabBar.DoubleBuffered := True;

  FShownOnce := False;
  FRaceAtRight := False;
  FAnchorExpanded := False;
  FMicroVisible := True;
  FSeekBuilder := nil;

  // Populate all 31 Easing curves
  ComboEase.Items.BeginUpdate;
  try
    ComboEase.Items.Clear;
    for E := Low(TFluentEase) to High(TFluentEase) do
      ComboEase.Items.Add(GetEnumName(TypeInfo(TFluentEase), Ord(E)));
    ComboEase.ItemIndex := Ord(TFluentEase.OutBack);
  finally
    ComboEase.Items.EndUpdate;
  end;

  // Populate Speed presets
  ComboSpeed.Items.CommaText := '0.5x,1.0x,1.5x,2.0x';
  ComboSpeed.ItemIndex := 1;

  // Populate all 9 Resize Anchors
  ComboResizeAnchor.Items.BeginUpdate;
  try
    ComboResizeAnchor.Items.Clear;
    for RA := Low(TResizeAnchor) to High(TResizeAnchor) do
      ComboResizeAnchor.Items.Add(GetEnumName(TypeInfo(TResizeAnchor), Ord(RA)));
    ComboResizeAnchor.ItemIndex := Ord(TResizeAnchor.Center);
  finally
    ComboResizeAnchor.Items.EndUpdate;
  end;

  // Slide directions
  ComboSlideDir.Items.CommaText := 'FromLeft,FromRight,FromTop,FromBottom';
  ComboSlideDir.ItemIndex := 0;

  // Initial hidden error toast
  PanelErrorToast.Visible := False;

  // Snap tab indicator under Tab 1 initially
  PanelTabIndicator.Left := BtnTab1.Left;
  PanelTabIndicator.Width := BtnTab1.Width;

  PageControlMain.ActivePageIndex := 0;
  SetStatus('Ready - Pick any tab to explore TulipFluentMotion VCL-CE');
end;

procedure TFormMain.FormShow(Sender: TObject);
begin
  if not FShownOnce then
  begin
    FShownOnce := True;
    Self.FormFadeIn(260);
  end;
end;

procedure TFormMain.SetStatus(const AMsg: string);
begin
  LabelStatus.Caption := 'Status: ' + AMsg;
end;

procedure TFormMain.CheckVSyncClick(Sender: TObject);
begin
  TFluentMotionEngine.Instance.UseVSync := CheckVSync.Checked;
  if CheckVSync.Checked then
    SetStatus('Engine mode: DwmFlush Hardware VSync (60/120/144Hz)')
  else
    SetStatus('Engine mode: Standard VCL TTimer (~60 FPS)');
end;

function TFormMain.SelectedEase: TFluentEase;
begin
  if (ComboEase.ItemIndex >= 0) and (ComboEase.ItemIndex <= Ord(High(TFluentEase))) then
    Result := TFluentEase(ComboEase.ItemIndex)
  else
    Result := TFluentEase.OutCubic;
end;

function TFormMain.SelectedSpeed: Single;
begin
  case ComboSpeed.ItemIndex of
    0: Result := 0.5;
    2: Result := 1.5;
    3: Result := 2.0;
  else
    Result := 1.0;
  end;
end;

function TFormMain.SelectedResizeAnchor: TResizeAnchor;
begin
  if (ComboResizeAnchor.ItemIndex >= 0) and (ComboResizeAnchor.ItemIndex <= Ord(High(TResizeAnchor))) then
    Result := TResizeAnchor(ComboResizeAnchor.ItemIndex)
  else
    Result := TResizeAnchor.Center;
end;

function TFormMain.SelectedSlideDirection: TTransitionDirection;
begin
  if (ComboSlideDir.ItemIndex >= 0) and (ComboSlideDir.ItemIndex <= Ord(High(TTransitionDirection))) then
    Result := TTransitionDirection(ComboSlideDir.ItemIndex)
  else
    Result := TTransitionDirection.FromLeft;
end;

{ --- TAB 1: SPRINGS & EASING RACE --- }

procedure TFormMain.BtnRunRaceClick(Sender: TObject);
var
  TargetX: Integer;
  Spd: Single;
  EaseCurve: TFluentEase;
begin
  FRaceAtRight := not FRaceAtRight;
  if FRaceAtRight then
    TargetX := PanelTrack1.ClientWidth - PanelRunnerSmooth.Width - 16
  else
    TargetX := 12;

  Spd := SelectedSpeed;
  EaseCurve := SelectedEase;

  PanelRunnerSmooth.Motion
    .MoveTo(TargetX, 10, 750)
    .WithSpring(TFluentSpring.Smooth)
    .Speed(Spd)
    .Start;

  PanelRunnerBouncy.Motion
    .MoveTo(TargetX, 10, 750)
    .WithSpring(TFluentSpring.Bouncy)
    .Speed(Spd)
    .Start;

  PanelRunnerSnappy.Motion
    .MoveTo(TargetX, 10, 750)
    .WithSpring(TFluentSpring.Snappy)
    .Speed(Spd)
    .Start;

  PanelRunnerEase.Caption := ComboEase.Text;
  PanelRunnerEase.Motion
    .MoveTo(TargetX, 10, 750)
    .WithEase(EaseCurve)
    .Speed(Spd)
    .Start;

  SetStatus(Format('Racing Springs vs %s at %.1fx speed', [ComboEase.Text, Spd]));
end;

procedure TFormMain.BtnResetRaceClick(Sender: TObject);
begin
  FRaceAtRight := False;
  PanelRunnerSmooth.StopMotion;
  PanelRunnerBouncy.StopMotion;
  PanelRunnerSnappy.StopMotion;
  PanelRunnerEase.StopMotion;

  PanelRunnerSmooth.Left := 12;
  PanelRunnerBouncy.Left := 12;
  PanelRunnerSnappy.Left := 12;
  PanelRunnerEase.Left := 12;
  SetStatus('Race tracks reset to start');
end;

{ --- TAB 2: ANCHORS & TAB INDICATOR --- }

procedure TFormMain.TabButtonClick(Sender: TObject);
var
  Btn: TButton;
begin
  if not (Sender is TButton) then
    Exit;

  Btn := TButton(Sender);
  PanelTabIndicator.Motion
    .MoveTo(Btn.Left, PanelTabIndicator.Top, 360)
    .ResizeWidth(Btn.Width, 360)
    .PhaseSpring(TFluentSpring.Snappy)
    .Start;

  LabelTabContent.Caption := Format('Active Section: %s  (Indicator animated with MoveTo + ResizeWidth + Snappy Spring)', [Btn.Caption]);
  SetStatus('Switched tab indicator to ' + Btn.Caption);
end;

procedure TFormMain.BtnAnchorResizeClick(Sender: TObject);
var
  AnchorVal: TResizeAnchor;
begin
  FAnchorExpanded := not FAnchorExpanded;
  AnchorVal := SelectedResizeAnchor;

  if FAnchorExpanded then
  begin
    PanelAnchorCard.Motion
      .ResizeTo(280, 150, 420, AnchorVal)
      .WithSpring(TFluentSpring.Bouncy)
      .Start;
    PanelAnchorCard.Caption := Format('Expanded (%s)', [ComboResizeAnchor.Text]);
  end
  else
  begin
    PanelAnchorCard.Motion
      .ResizeTo(150, 80, 360, AnchorVal)
      .WithSpring(TFluentSpring.Smooth)
      .Start;
    PanelAnchorCard.Caption := 'Anchor Card';
  end;

  SetStatus('Resized card anchored to ' + ComboResizeAnchor.Text);
end;

{ --- TAB 3: MICRO-INTERACTIONS --- }

procedure TFormMain.BtnLoginTestClick(Sender: TObject);
begin
  EditPassword.Shake(10, 340);

  PanelErrorToast.StopMotion;
  PanelErrorToast.SetBounds(20, 108, 310, 34);
  PanelErrorToast.Motion
    .SlideIn(TTransitionDirection.FromTop, 28, 260)
    .WithEase(TFluentEase.OutCubic)
    .&Then
    .Wait(1400)
    .&Then
    .SlideOut(TTransitionDirection.FromTop, 28, 220)
    .WithEase(TFluentEase.InCubic)
    .Start;

  SetStatus('Invalid password feedback: Shake + Toast SlideIn -> Wait -> SlideOut');
end;

procedure TFormMain.BtnMicroBounceClick(Sender: TObject);
begin
  PanelMicroCard.Bounce(26, 380);
  SetStatus('Bounce micro-interaction triggered');
end;

procedure TFormMain.BtnColorBlueClick(Sender: TObject);
begin
  PanelMicroCard.ColorTo($00D6782D, 320);
  SetStatus('ColorTo: Fluent Blue');
end;

procedure TFormMain.BtnColorGreenClick(Sender: TObject);
begin
  PanelMicroCard.ColorTo($0052A62E, 320);
  SetStatus('ColorTo: Emerald Green');
end;

procedure TFormMain.BtnColorCoralClick(Sender: TObject);
begin
  PanelMicroCard.ColorTo($00505CE8, 320);
  SetStatus('ColorTo: Warm Coral');
end;

procedure TFormMain.BtnColorPurpleClick(Sender: TObject);
begin
  PanelMicroCard.ColorTo($00B84B8A, 320);
  SetStatus('ColorTo: Royal Purple');
end;

procedure TFormMain.BtnSlideToggleClick(Sender: TObject);
var
  Dir: TTransitionDirection;
begin
  Dir := SelectedSlideDirection;
  FMicroVisible := not FMicroVisible;

  if FMicroVisible then
  begin
    PanelMicroCard.Motion
      .SlideIn(Dir, 60, 320)
      .WithSpring(TFluentSpring.Snappy)
      .Start;
    SetStatus('SlideIn (' + ComboSlideDir.Text + ')');
  end
  else
  begin
    PanelMicroCard.Motion
      .SlideOut(Dir, 60, 260)
      .WithEase(TFluentEase.InCubic)
      .Start;
    SetStatus('SlideOut (' + ComboSlideDir.Text + ')');
  end;
end;

{ --- TAB 4: CHAINS, STAGGER & SEEK --- }

procedure TFormMain.BtnStaggerPlayClick(Sender: TObject);
var
  Rows: array[0..4] of TPanel;
  I: Integer;
begin
  Rows[0] := PanelRow1;
  Rows[1] := PanelRow2;
  Rows[2] := PanelRow3;
  Rows[3] := PanelRow4;
  Rows[4] := PanelRow5;

  for I := 0 to High(Rows) do
  begin
    Rows[I].StopMotion;
    Rows[I].Left := 14;
    Rows[I].Top := 12 + (I * 44);
    Rows[I].Visible := False;
    Rows[I].Motion
      .Delay(Cardinal(I) * 70)
      .SlideIn(TTransitionDirection.FromLeft, 90, 380)
      .WithSpring(TFluentSpring.Snappy)
      .Start;
  end;

  SetStatus('Staggered list entrance (70ms delay per row)');
end;

procedure TFormMain.BtnChainRunClick(Sender: TObject);
begin
  FSeekBuilder := nil;
  PanelPlayCard.StopMotion;
  PanelPlayCard.SetBounds(16, 20, 120, 62);
  PanelPlayCard.Color := $00D6782D;

  SetStatus('Chain Step 1: Moving right + turning Emerald...');
  PanelPlayCard.Motion
    .MoveTo(220, 20, 420)
    .ColorTo($0052A62E, 420)
    .PhaseSpring(TFluentSpring.Smooth)
    .&Then
    .Wait(220)
    .ThenDo(procedure
      begin
        SetStatus('Chain Step 2: Bouncing + turning Purple...');
      end)
    .Bounce(22, 340)
    .ColorTo($00B84B8A, 340)
    .&Then
    .ThenDo(procedure
      begin
        SetStatus('Chain Step 3: Returning home...');
      end)
    .MoveTo(16, 20, 420)
    .ColorTo($00D6782D, 420)
    .PhaseEase(TFluentEase.OutBack)
    .OnProgress(procedure(const AProgress: Single)
      begin
        ProgressLive.Position := Round(AProgress * 100.0);
      end)
    .OnComplete(procedure
      begin
        ProgressLive.Position := 100;
        SetStatus('Sequential Chain completed!');
      end)
    .Start;
end;

procedure TFormMain.BtnLoopStartClick(Sender: TObject);
begin
  FSeekBuilder := nil;
  PanelPlayCard.StopMotion;
  PanelPlayCard.SetBounds(16, 20, 120, 62);
  PanelPlayCard.Color := $00D6782D;

  PanelPlayCard.Motion
    .MoveTo(220, 20, 900)
    .ColorTo($00505CE8, 900)
    .PhaseEase(TFluentEase.InOutSine)
    .RepeatForever(True)
    .OnProgress(procedure(const AProgress: Single)
      begin
        ProgressLive.Position := Round(AProgress * 100.0);
      end)
    .Start;

  SetStatus('RepeatForever + Autoreverse loop started');
end;

procedure TFormMain.BtnLoopPauseClick(Sender: TObject);
begin
  PanelPlayCard.PauseMotion;
  SetStatus('Animation Paused');
end;

procedure TFormMain.BtnLoopResumeClick(Sender: TObject);
begin
  PanelPlayCard.ResumeMotion;
  SetStatus('Animation Resumed');
end;

procedure TFormMain.BtnLoopStopClick(Sender: TObject);
begin
  PanelPlayCard.StopMotion;
  SetStatus('Animation Stopped');
end;

procedure TFormMain.TrackSeekChange(Sender: TObject);
var
  P: Single;
begin
  if not Assigned(FSeekBuilder) then
  begin
    PanelPlayCard.StopMotion;
    PanelPlayCard.SetBounds(16, 20, 120, 62);
    FSeekBuilder := PanelPlayCard.Motion
      .MoveTo(220, 82, 1000)
      .ColorFromTo($00D6782D, $0052A62E, 1000)
      .PhaseEase(TFluentEase.InOutCubic)
      .OnProgress(procedure(const AProgress: Single)
        begin
          ProgressLive.Position := Round(AProgress * 100.0);
        end);
  end;

  P := TrackSeek.Position / 100.0;
  FSeekBuilder.Seek(P);
  SetStatus(Format('Interactive Seek scrubbed to %.0f%%', [P * 100.0]));
end;

{ --- TAB 5: FORM MOTION --- }

procedure TFormMain.BtnFormShakeClick(Sender: TObject);
begin
  Self.FormShake(12, 360);
  SetStatus('FormShake triggered on main window');
end;

procedure TFormMain.BtnFormFadeDemoClick(Sender: TObject);
begin
  SetStatus('FormFadeOut -> FormFadeIn transition...');
  Self.FormFadeOut(250, procedure
    begin
      Self.FormFadeIn(320, procedure
        begin
          SetStatus('Form fade demo completed');
        end);
    end);
end;

procedure TFormMain.BtnFormFadeCloseClick(Sender: TObject);
begin
  Self.FormFadeOut(260, procedure
    begin
      Close;
    end);
end;

end.
