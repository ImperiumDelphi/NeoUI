Unit uFrameCamera;

{ Vitrine da Câmera NeoUI com Vision (QRCode, Código de Barras e OCR):
  Multi-detecção em tempo real com Bounds/Corners, Smart Parsers BR (Pix,
  Boleto, CPF, CNPJ, Placa, R$) e toque direto sobre as caixas na tela. }

Interface

Uses
   NeoUI.FrameBase;

Type
   TFrameCamera = Class(TNeoFrameBase)
   Private
      FLastBar : String;
      FLastOcr : String;
      Procedure RefreshSummary;
   Protected
      Procedure DoShow; Override;
      Procedure DoHide; Override;
   Public
      Constructor Create; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.UITypes,
   NeoUI.Interfaces,
   NeoUI.CoreControl,
   NeoUI.Layouts,
   NeoUI.Buttons,
   NeoUI.PillSelect,
   NeoUI.Dialogs,
   NeoUI.Widget,
   NeoUI.Camera,
   NeoUI.Text,
   NeoUI.FrameManager,
   NeoUI.Camera.Vision,
   NeoUI.Camera.Vision.Types;

Constructor TFrameCamera.Create;
Begin
Inherited Create;
UseTheme(True);
Role.Main;
Panel.Main;
TitleBar.Visible(False).Done;
FLastBar := 'Aponte para um QR Code, código de barras ou texto...';
FLastOcr := '';

Children([
   { 1. Barra superior }
   Widget.Layout.Simple
      .Role.Primary
      .Align.Top
      .Height(54)
      .Children([
         Widget.IconButton
            .Icon.Name('ArrowLeft').Size(0.55).Done
            .ClickClose('Camera')
            .Align.Left
            .Width(46)
            .Margins(6, 4, 4, 4),
         {$IF Not Defined(ANDROID) And Not Defined(IOS)}
         Widget.IconTextButton
            .Icon.Name('Refresh').Size(0.50).Done
            .Caption('Cena')
            .OnClick(Procedure(aSender : TObject)
               Begin
               Widget.Camera('DemoCamera').Scanner.NextSimulatedScene;
               End)
            .Role.Accent
            .Align.Right
            .Width(86)
            .Margins(4, 8, 8, 8),
         {$ENDIF}
         Widget.Text
            .Text.Font.Size(15).Weight.Bold.Done.Done
            .Caption('Câmera · QR & OCR')
            .Align.Client
            .Margins(6, 16, 8, 8)]),

   { 2. Seletor de Modo Vision }
   Widget.Layout.Simple
      .Role.Primary
      .Align.Top
      .Height(62)
      .Children([
         Widget.PillSelect
            .AddValue('all', 'Tudo')
            .AddValue('qr',  'QR+Bar')
            .AddValue('ocr', 'OCR')
            .AddValue('off', 'Off')
            .Index(0)
            .OnChange(Procedure(aSender : TObject)
               Var
                  LV : String;
               Begin
               LV := TNeoPillSelect(aSender).PropValue;
               FLastBar := '';
               FLastOcr := '';
               If LV = 'qr' Then
                  Widget.Camera('DemoCamera').Scanner.Mode.BarcodeAndQR
               Else If LV = 'ocr' Then
                  Widget.Camera('DemoCamera').Scanner.Mode.OCR
               Else If LV = 'off' Then
                  Widget.Camera('DemoCamera').Scanner.Mode.Off
               Else
                  Widget.Camera('DemoCamera').Scanner.Mode.All;
               RefreshSummary;
               End)
            .Align.Client
            .Margins(10, 2, 10, 2)]),

   { 3. Painel inferior de resultados em tempo real }
   Widget.Layout.Simple
      .Role.Primary
      .Align.Bottom
      .Height(112)
      .Padding(12, 8, 12, 8)
      .Children([
         Widget.Text('CamResultTxt')
            .Caption(FLastBar)
            .Text.Font.Size(12.5).Weight.SemiBold.Done.Done
            .Align.Top
            .Height(46),
         Widget.Text('CamInfoTxt')
            .Caption('Toque diretamente em qualquer caixa verde ou azul na câmera para inspecionar.')
            .Text.Font.Size(11).Done.Done
            .Align.Client]),

   { 4. Câmera com Scanner Vision acoplado }
   Widget.Camera('DemoCamera')
      .Aspect9x16
      .Align.Client]);

Widget.Camera('DemoCamera').Scanner
   .OnError(Procedure(aMsg : String)
      Begin
      FLastOcr := 'Leitura: ' + aMsg;
      RefreshSummary;
      End)
   .Mode.All
   .Overlay.ReticleLaser
   .HighlightDetected(True)
   .ThrottleMs(240)
   .CooldownMs(2500)
   .OnBarcodes(Procedure(Const aItems : TNeoBarcodeArray)
      Var
         Li   : Integer;
         LPix : TNeoPixInfo;
         LBol : TNeoBoletoInfo;
         LBuf : String;
      Begin
      LBuf := Format('%d código(s): ', [Length(aItems)]);
      For Li := 0 To High(aItems) Do
         Begin
         If Li > 0 Then LBuf := LBuf + ' | ';
         If aItems[Li].IsPix Then
            Begin
            LPix := aItems[Li].ParsePix;
            LBuf := LBuf + Format('Pix %s (R$ %.2f)', [LPix.MerchantName, LPix.Amount]);
            End
         Else If aItems[Li].IsBoleto Then
            Begin
            LBol := aItems[Li].ParseBoleto;
            LBuf := LBuf + Format('Boleto %s (R$ %.2f)', [LBol.BankCode, LBol.Amount]);
            End
         Else
            LBuf := LBuf + Format('%s: %s', [aItems[Li].FormatName, Copy(aItems[Li].DisplayValue, 1, 18)]);
         End;
      FLastBar := LBuf;
      RefreshSummary;
      End)
   .OnBarcodeTap(Procedure(Const aItem : TNeoBarcodeItem)
      Var
         LPix : TNeoPixInfo;
         LMsg : String;
      Begin
      If aItem.IsPix Then
         Begin
         LPix := aItem.ParsePix;
         LMsg := Format('Pix Detectado!' + sLineBreak +
            'Recebedor: %s (%s)' + sLineBreak +
            'Chave: %s' + sLineBreak +
            'Valor: R$ %.2f' + sLineBreak +
            'TxId: %s',
            [LPix.MerchantName, LPix.MerchantCity, LPix.PixKey, LPix.Amount, LPix.TxId]);
         End
      Else
         LMsg := Format('Formato: %s (%s)' + sLineBreak + 'Valor: %s',
            [aItem.FormatName, aItem.KindName, aItem.RawValue]);
      Dialogs.ShowMessage.Title('Código Selecionado').Text(LMsg).Show;
      End)
   .OnOCR(Procedure(Const aRes : TNeoOCRResult)
      Var
         LCPFs   : TArray<String>;
         LPlates : TArray<String>;
         LMoney  : TArray<String>;
         LParts  : String;
      Begin
      LCPFs   := aRes.ExtractCPFs;
      LPlates := aRes.ExtractPlates;
      LMoney  := aRes.ExtractMoney;
      LParts  := Format('OCR (%d blocos)', [Length(aRes.Blocks)]);
      If Length(LMoney) > 0 Then
         LParts := LParts + ' · ' + LMoney[0];
      If Length(LCPFs) > 0 Then
         LParts := LParts + ' · CPF ' + LCPFs[0];
      If Length(LPlates) > 0 Then
         LParts := LParts + ' · Placa ' + LPlates[0];
      FLastOcr := LParts;
      RefreshSummary;
      End)
   .OnOCRBlockTap(Procedure(Const aBlock : TNeoOCRBlock)
      Begin
      Dialogs.ShowMessage
         .Title('Texto OCR Capturado')
         .Text(aBlock.Text)
         .Show;
      End);
End;

Procedure TFrameCamera.RefreshSummary;
Begin
If FLastBar <> '' Then
   Widget.Text('CamResultTxt').Caption(FLastBar)
Else
   Widget.Text('CamResultTxt').Caption('Scanner pronto — aponte para QR, código de barras ou texto.');

If FLastOcr <> '' Then
   Widget.Text('CamInfoTxt').Caption(FLastOcr + ' (toque nas caixas para copiar/ver)')
Else
   Widget.Text('CamInfoTxt').Caption('Toque diretamente em qualquer caixa verde ou azul na câmera para inspecionar.');
End;

Procedure TFrameCamera.DoShow;
Begin
Inherited;
Widget.Camera('DemoCamera').Start;
If Widget.Camera('DemoCamera').Scanner.PropMode <> TNeoVisionMode.vmOff Then
   Widget.Camera('DemoCamera').Scanner.Start;
End;

Procedure TFrameCamera.DoHide;
Begin
Widget.Camera('DemoCamera').Scanner.Stop;
Widget.Camera('DemoCamera').Stop;
Inherited;
End;

Initialization
TNeoFrameManager.Register('Camera', TFrameCamera);

End.
