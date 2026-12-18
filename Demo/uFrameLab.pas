Unit uFrameLab;

{ Laboratório Mobile-First de Hardware, Áudio Procedural (NeoUI.Sound),
  Feedback Tátil (Haptics), SecureStorage, Câmera, Mapa, WebView, PDF e Sensores.
  100% declarativo e desacoplado (zero variáveis de referência a widgets —
  widgets acessados globalmente pelo nome via Widget.<Tipo>('Nome')). }

Interface

Uses
   NeoUI.FrameBase;

Type
   TFrameLab = Class(TNeoFrameBase)
   Private
      Procedure PlayRetroTheme;
      Procedure SaveSecret;
      Procedure LoadSecret;
      Procedure ClearSecret;
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.UITypes,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Sound,
   NeoUI.Hardware,
   NeoUI.Widget,
   NeoUI.FrameManager,
   uFrameCamera,
   uFrameMapa,
   uFrameWebView,
   uFrameReport,
   uFrameSensores,
   uDemoHelpers;

Constructor TFrameLab.Create;
Begin
Inherited Create;
Role.Main;

Child(
   Widget.Layout.Scroll
      .ScrollVertical
      .Align.Client
      .Children([
         MakeDemoHeader('Hardware & Sound Lab', 'Áudio 100% Pascal · Haptics · Câmera · Mapa'),

         { 1. Áudio Procedural (NeoUI.Sound — Zero MP3/WAV!) }
         MakeDemoCard(
            'Áudio Procedural 100% Pascal',
            'NeoUI.Sound: efeitos de UI + sintetizador FM/PSG + MML',
            [
               Widget.Layout.Simple.Align.Top.Height(42).Margins(14, 4, 14, 6).Children([
                  Widget.TextButton.Caption('Tap')
                     .OnClick(Procedure Begin Sound.UI.Tap.Play; End)
                     .Role.Primary
                     .Align.Left.Width(80).Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Sucesso')
                     .OnClick(Procedure Begin Sound.UI.Success.Play; End)
                     .Role.Primary
                     .Align.Client.Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Erro')
                     .OnClick(Procedure Begin Sound.UI.Error.Play; End)
                     .Role.Primary
                     .Align.Right.Width(80).Margins(0, 2, 0, 2)
               ]),
               Widget.Layout.Simple.Align.Top.Height(44).Margins(14, 2, 14, 14).Children([
                  Widget.IconTextButton
                     .Icon.Name('Play').Size(0.50).Done
                     .Caption('Tocar Tema MSX (FM)')
                     .OnClick(PlayRetroTheme)
                     .Role.Accent
                     .Align.Client.Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Parar')
                     .OnClick(Procedure Begin Sound.StopAll; End)
                     .Role.Secondary
                     .Align.Right.Width(72).Margins(0, 2, 0, 2)
               ])
            ],
            166),

         { 2. Feedback Tátil (Hardware.Haptics) }
         MakeDemoCard(
            'Haptics Nativo (Vibração Tátil)',
            'Android VibrationEffect · iOS CoreHaptics',
            [
               Widget.Layout.Simple.Align.Top.Height(40).Margins(14, 4, 14, 6).Children([
                  Widget.TextButton.Caption('Tick')
                     .OnClick(Procedure Begin Hardware.Haptics.Tick; End)
                     .Role.Primary
                     .Align.Left.Width(84).Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Medium')
                     .OnClick(Procedure Begin Hardware.Haptics.Medium; End)
                     .Role.Primary
                     .Align.Client.Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Heavy')
                     .OnClick(Procedure Begin Hardware.Haptics.Heavy; End)
                     .Role.Primary
                     .Align.Right.Width(84).Margins(0, 2, 0, 2)
               ]),
               Widget.Layout.Simple.Align.Top.Height(40).Margins(14, 2, 14, 14).Children([
                  Widget.TextButton.Caption('Success')
                     .OnClick(Procedure Begin Hardware.Haptics.Success; End)
                     .Role.Secondary
                     .Align.Left.Width(96).Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Warning')
                     .OnClick(Procedure Begin Hardware.Haptics.Warning; End)
                     .Role.Secondary
                     .Align.Client.Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Error')
                     .OnClick(Procedure Begin Hardware.Haptics.Error; End)
                     .Role.Secondary
                     .Align.Right.Width(84).Margins(0, 2, 0, 2)
               ])
            ],
            162),

         { 3. Armazenamento Seguro (DPAPI / Keystore / Keychain) }
         MakeDemoCard(
            'SecureStorage Nativo',
            'Windows DPAPI · AndroidKeyStore AES-256 · iOS Keychain',
            [
               Widget.Edit('LabSecretEdit')
                  .TextPrompt('Segredo ou Token')
                  .Text('neoui_token_2026')
                  .Prompt.Inner
                  .Align.Top.Height(48).Margins(14, 4, 14, 6),
               Widget.Text('LabSecretStatus')
                  .Text.Font.Size(11.5).Done.Done
                  .Caption('Pronto para gravar com criptografia nativa do SO.')
                  .Align.Top.Height(22).Margins(14, 2, 14, 6),
               Widget.Layout.Simple.Align.Top.Height(40).Margins(14, 0, 14, 14).Children([
                  Widget.TextButton.Caption('Salvar')
                     .OnClick(SaveSecret)
                     .Role.Accent
                     .Align.Left.Width(92).Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Ler')
                     .OnClick(LoadSecret)
                     .Role.Primary
                     .Align.Client.Margins(0, 2, 6, 2),
                  Widget.TextButton.Caption('Limpar')
                     .OnClick(ClearSecret)
                     .Role.Secondary
                     .Align.Right.Width(84).Margins(0, 2, 0, 2)
               ])
            ],
            194),

         { 4. Câmera, Mapa, WebView, PDF & Sensores (abertos via ClickOpen — Regra 16!) }
         MakeDemoCard(
            'Câmera, Mapa, WebView, PDF & Sensores',
            'Hardware nativo, instrumentos Skia, navegador embarcado e gerador PDF',
            [
               Widget.Layout.Simple.Align.Top.Height(46).Margins(14, 4, 14, 6).Children([
                  Widget.IconTextButton
                     .Icon.Name('Camera').Size(0.50).Done
                     .Caption('Abrir Câmera')
                     .ClickOpen('Camera')
                     .Role.Accent
                     .Align.Left.Width(154).Margins(0, 2, 6, 2),
                  Widget.IconTextButton
                     .Icon.Name('Map').Size(0.50).Done
                     .Caption('Abrir Mapa')
                     .ClickOpen('Mapa')
                     .Role.Primary
                     .Align.Client.Margins(0, 2, 0, 2)
               ]),
               Widget.Layout.Simple.Align.Top.Height(46).Margins(14, 2, 14, 6).Children([
                  Widget.IconTextButton
                     .Icon.Name('Globe').Size(0.50).Done
                     .Caption('Abrir WebView')
                     .ClickOpen('WebView')
                     .Role.Primary
                     .Align.Left.Width(154).Margins(0, 2, 6, 2),
                  Widget.IconTextButton
                     .Icon.Name('ListgridOutline').Size(0.50).Done
                     .Caption('Relatórios PDF')
                     .ClickOpen('Report')
                     .Role.Accent
                     .Align.Client.Margins(0, 2, 0, 2)
               ]),
               Widget.Layout.Simple.Align.Top.Height(46).Margins(14, 2, 14, 14).Children([
                  Widget.IconTextButton
                     .Icon.Name('Settings').Size(0.50).Done
                     .Caption('Sensores')
                     .ClickOpen('Sensores')
                     .Role.Accent
                     .Align.Left.Width(154).Margins(0, 2, 6, 2),
                  Widget.IconTextButton
                     .Icon.Name('Star').Size(0.50).Done
                     .Caption('Pokédex Cards')
                     .ClickOpen('Pokedex')
                     .Role.Primary
                     .Align.Client.Margins(0, 2, 0, 2)
               ])
            ],
            228),

         Widget.Layout.Simple.Align.Top.Height(16)
      ]));
End;

Procedure TFrameLab.PlayRetroTheme;
Begin
Sound.FM
   .Tempo(136)
   .Channel('@3  V12 Q7 O4 L8 C E G B > C4 < G E C4').Left
   .Channel('@15 V11 Q7 O4 L8 E G B > D E4 < B G E4').Right
   .Channel('@13 V10 O2 L4 C G C G C2').Both
   .Rhythm('L8 B H S H B B S H B H S H B4').Both
   .Play;
End;

Procedure TFrameLab.SaveSecret;
Begin
Hardware.SecureStorage.Namespace('NeoUIDemo')
   .SetString('demo_secret', Widget.Edit('LabSecretEdit').PropText);
Widget.Text('LabSecretStatus').Caption('Gravado com segurança no cofre do sistema!');
End;

Procedure TFrameLab.LoadSecret;
Var
   LVal : String;
Begin
LVal := Hardware.SecureStorage.Namespace('NeoUIDemo').GetString('demo_secret', '');
If LVal <> '' Then
   Widget.Text('LabSecretStatus').Caption('Lido do cofre: ' + LVal)
Else
   Widget.Text('LabSecretStatus').Caption('Nenhum segredo salvo no cofre.');
End;

Procedure TFrameLab.ClearSecret;
Begin
Hardware.SecureStorage.Namespace('NeoUIDemo').Remove('demo_secret');
Widget.Text('LabSecretStatus').Caption('Segredo removido do cofre.');
End;

Initialization
TNeoFrameManager.Register('Lab', TFrameLab);

End.
