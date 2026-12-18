unit NeoUI.SmartQRCode;

{ ============================================================================ }
{ TNeoSmartQRCode — Componente Especializado para Tipos de QR Code Semânticos    }
{                                                                              }
{ Estilo Fluente, Herança Limpa de TNeoQRCode e Suporte a Padrões da Indústria  }
{ ============================================================================ }

interface

uses
   System.SysUtils,
   System.Classes,
   System.Math,
   NeoUI.QRCode;

type
   TNeoSmartQRCode = class;

   INeoDSLSmartQRCode = interface
      ['{C0E1002C-5A10-4E21-9B01-00000000002C}']
      Function ConfigureWiFi(const aSSID, aPassword : String; const aEncryption : String = 'WPA') : TNeoSmartQRCode;
      Function ConfigureVCard(const aName, aPhone, aEmail, aOrg : String) : TNeoSmartQRCode;
      Function ConfigureURL(const aURL : String) : TNeoSmartQRCode;
      Function ConfigureEmail(const aTo, aSubject, aBody : String) : TNeoSmartQRCode;
      Function ConfigureSMS(const aPhone, aMessage : String) : TNeoSmartQRCode;
      Function ConfigureGeolocation(const aLatitude, aLongitude : Single) : TNeoSmartQRCode;
      Function ConfigurePix(const aChave, aBeneficiario, aCidade, aValor : String; const aTxId : String = '') : TNeoSmartQRCode;
   End;

   TNeoSmartQRCode = class(TNeoQRCode, INeoDSLSmartQRCode)
   private
      Function FormatEMV(const aTag, aValue : String) : String;
      Function CalculateCRC16Pix(const aData : String) : String;
   public
      Constructor Create; Override;

      { Configurações Semânticas Fluentes (Top-Down UI) }
      Function ConfigureWiFi(const aSSID, aPassword : String; const aEncryption : String = 'WPA') : TNeoSmartQRCode;
      Function ConfigureVCard(const aName, aPhone, aEmail, aOrg : String) : TNeoSmartQRCode;
      Function ConfigureURL(const aURL : String) : TNeoSmartQRCode;
      Function ConfigureEmail(const aTo, aSubject, aBody : String) : TNeoSmartQRCode;
      Function ConfigureSMS(const aPhone, aMessage : String) : TNeoSmartQRCode;
      Function ConfigureGeolocation(const aLatitude, aLongitude : Single) : TNeoSmartQRCode;
      
      { Pix Banco Central do Brasil (BR Code 100% Válido) }
      Function ConfigurePix(const aChave, aBeneficiario, aCidade, aValor : String; const aTxId : String = '') : TNeoSmartQRCode;
   end;

implementation

{ TNeoSmartQRCode }

Constructor TNeoSmartQRCode.Create;
Begin
Inherited Create;
// Inicia com um payload semântico padrão (URL da Antigravity)
ConfigureURL('https://github.com/Antigravity');
End;

Function TNeoSmartQRCode.FormatEMV(const aTag, aValue : String) : String;
Begin
Result := aTag + FormatFloat('00', Length(aValue)) + aValue;
End;

Function TNeoSmartQRCode.CalculateCRC16Pix(const aData : String) : String;
Var
   I, J  : Integer;
   LCRC  : Cardinal;
   LChar : Byte;
Begin
LCRC := $FFFF;
For I := 1 To Length(aData) Do
   Begin
   LChar := Ord(aData[I]);
   LCRC  := LCRC Xor (LChar Shl 8);
   For J := 0 To 7 Do
      Begin
      If (LCRC And $8000) <> 0 Then
         LCRC := ((LCRC Shl 1) Xor $1021) And $FFFF
      Else
         LCRC := (LCRC Shl 1) And $FFFF;
      End;
   End;
Result := UpperCase(IntToHex(LCRC, 4));
End;

Function TNeoSmartQRCode.ConfigureWiFi(const aSSID, aPassword : String; const aEncryption : String) : TNeoSmartQRCode;
Var
   LPayload : String;
Begin
// WIFI:S:ssid;T:WPA;P:password;;
LPayload := 'WIFI:S:' + aSSID + ';T:' + aEncryption + ';P:' + aPassword + ';;';
Data(LPayload);
Result := Self;
End;

Function TNeoSmartQRCode.ConfigureVCard(const aName, aPhone, aEmail, aOrg : String) : TNeoSmartQRCode;
Var
   LBuilder : TStringBuilder;
   LPayload : String;
Begin
LBuilder := TStringBuilder.Create;
Try
   LBuilder.AppendLine('BEGIN:VCARD');
   LBuilder.AppendLine('VERSION:3.0');
   LBuilder.AppendLine('FN:' + aName);
   If aPhone <> '' Then
      LBuilder.AppendLine('TEL;TYPE=CELL:' + aPhone);
   If aEmail <> '' Then
      LBuilder.AppendLine('EMAIL:' + aEmail);
   If aOrg <> '' Then
      LBuilder.AppendLine('ORG:' + aOrg);
   LBuilder.Append('END:VCARD');
   LPayload := LBuilder.ToString;
Finally
   LBuilder.Free;
   End;
Data(LPayload);
Result := Self;
End;

Function TNeoSmartQRCode.ConfigureURL(const aURL : String) : TNeoSmartQRCode;
Var
   LPayload : String;
Begin
LPayload := aURL;
// Se não contiver protocolo, força https
If Not (LPayload.StartsWith('http://', True) Or LPayload.StartsWith('https://', True)) Then
   LPayload := 'https://' + LPayload;
Data(LPayload);
Result := Self;
End;

Function TNeoSmartQRCode.ConfigureEmail(const aTo, aSubject, aBody : String) : TNeoSmartQRCode;
Var
   LPayload : String;
Begin
// MATMSG:TO:email;SUB:assunto;BODY:mensagem;;
LPayload := 'MATMSG:TO:' + aTo + ';SUB:' + aSubject + ';BODY:' + aBody + ';;';
Data(LPayload);
Result := Self;
End;

Function TNeoSmartQRCode.ConfigureSMS(const aPhone, aMessage : String) : TNeoSmartQRCode;
Var
   LPayload : String;
Begin
// SMSTO:telefone:mensagem
LPayload := 'SMSTO:' + aPhone + ':' + aMessage;
Data(LPayload);
Result := Self;
End;

Function TNeoSmartQRCode.ConfigureGeolocation(const aLatitude, aLongitude : Single) : TNeoSmartQRCode;
Var
   LPayload : String;
Begin
// geo:lat,lon
LPayload := 'geo:' + FormatFloat('0.000000', aLatitude) + ',' + FormatFloat('0.000000', aLongitude);
Data(LPayload);
Result := Self;
End;

Function TNeoSmartQRCode.ConfigurePix(const aChave, aBeneficiario, aCidade, aValor : String; const aTxId : String) : TNeoSmartQRCode;
Var
   LSub26          : String;
   LMerchant       : String;
   LAdditionalData : String;
   LPayload        : String;
   LCRCInput       : String;
   LCRCValue       : String;
   LValFloat       : Double;
   LValStr         : String;
   LSettings       : TFormatSettings;
Begin
LSub26 := FormatEMV('00', 'br.gov.bcb.pix') + FormatEMV('01', aChave);

LMerchant :=
   FormatEMV('00', '01') + // Payload Format Indicator
   FormatEMV('26', LSub26) + // Merchant Account Info
   FormatEMV('52', '0000') + // Merchant Category Code
   FormatEMV('53', '986') + // Currency: BRL (986)
   FormatEMV('58', 'BR') + // Country Code: BR
   FormatEMV('59', Copy(aBeneficiario, 1, 25)) + // Nome (máx 25)
   FormatEMV('60', Copy(aCidade, 1, 15)); // Cidade (máx 15)

// Valor se fornecido e válido (força ponto como separador decimal para o padrão EMV)
LValStr   := aValor.Replace(',', '.');
LSettings := TFormatSettings.Invariant;
If (LValStr <> '') And TryStrToFloat(LValStr, LValFloat, LSettings) Then
   Begin
   If LValFloat > 0 Then
      LMerchant := LMerchant + FormatEMV('54', FormatFloat('0.00', LValFloat, LSettings));
   End;

// TxId
If aTxId <> '' Then
   LAdditionalData := FormatEMV('05', Copy(aTxId, 1, 25))
Else
   LAdditionalData := FormatEMV('05', '***'); // Sem TxId (Padrão Pix Banco Central)

LMerchant := LMerchant + FormatEMV('62', LAdditionalData);

// Tag 63 (CRC16) - O CRC16 é calculado com a tag 63 + tamanho da tag 63 ("04"), mas sem o valor final
LCRCInput := LMerchant + '6304';
LCRCValue := CalculateCRC16Pix(LCRCInput);

LPayload := LCRCInput + LCRCValue;
Data(LPayload);

// Configura o nível de ECC para Q por segurança para transações Pix
ECCLevel.Q;

Result := Self;
End;

end.
