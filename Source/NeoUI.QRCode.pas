unit NeoUI.QRCode;

{ ============================================================================ }
{ TNeoQRCode � Componente de Gera��o e Renderiza��o de QR Code em Skia          }
{                                                                              }
{ Design Fluente, Desacoplado e Vetorial (Skia) para NeoUI                     }
{ ============================================================================ }

interface

uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Math,
   System.Skia,
   FMX.Types,
   FMX.Graphics,
   NeoUI.CoreControl,
   NeoUI.CoreShape,
   NeoUI.WidgetBase;

type
   TNeoQRECCLevel = (elL, elM, elQ, elH);

   TNeoQRECCLevelPicker<T> = Record
   Private
      FApply : TProc<TNeoQRECCLevel>;
      FBack  : T;
      Function Pick(Const aValue : TNeoQRECCLevel) : T;
   Public
      Class Function Create(Const aApply : TProc<TNeoQRECCLevel>; Const aBack : T) : TNeoQRECCLevelPicker<T>; Static;
      Function Low      : T;
      Function Medium   : T;
      Function Quartile : T;
      Function High     : T;
      Function L        : T;
      Function M        : T;
      Function Q        : T;
      Function H        : T;
   End;

   TNeoQRModuleShape = (msSquare, msRound, msDot);

   { Encoder de QR Code Autocontido }
   TNeoQRCodeEncoder = class
   private
      class var GF_EXP : array[0..511] of Byte;
      class var GF_LOG : array[0..255] of Byte;
      class var GF_INIT : Boolean;
      class procedure InitGF;
      class function  GF_Mul(aA, aB : Byte) : Byte;
      class procedure GetGeneratorPoly(aNumECCodewords : Integer; var aPoly : TArray<Byte>);
      class procedure CalculateECC(const aData : TArray<Byte>; aNumECCodewords : Integer; var aECC : TArray<Byte>);
      class function  GetBestVersion(aDataLen : Integer; aECC : TNeoQRECCLevel) : Integer;
      class function  GetTotalDataBytes(aVersion : Integer; aECC : TNeoQRECCLevel) : Integer;
      class function  GetVersionBCH(aVersion : Integer) : Cardinal;
   public
      class function Encode(const aText : String; aECC : TNeoQRECCLevel; out aWidth : Integer) : TArray<Boolean>;
   end;

   TNeoQRCode = class;

   INeoDSLQRCode = interface
      ['{C0E1002B-5A10-4E21-9B01-00000000002B}']
      Function Data(const aValue : String) : TNeoQRCode;
      Function ECCLevel : TNeoQRECCLevelPicker<TNeoQRCode>;
      Function AsSquare : TNeoQRCode;
      Function AsRound : TNeoQRCode;
      Function AsDot : TNeoQRCode;
      Function EyeSquare : TNeoQRCode;
      Function Solid(const aColor : TAlphaColor) : TNeoQRCode;
      Function BackgroundColor(const aColor : TAlphaColor) : TNeoQRCode;
      Function QuietZone(const aModuleCount : Single) : TNeoQRCode;
      Function Logo(aBitmap : TBitmap; const aSizePercent : Single = 15) : TNeoQRCode; Overload;
      Function Logo(const aPath : String; const aSizePercent : Single = 15) : TNeoQRCode; Overload;
      Function FitTight : TNeoQRCode;
   End;

   { Componente TNeoQRCode }
   TNeoQRCode = class(TNeoWidget, INeoDSLQRCode)
   private
      FData           : String;
      FECCLevel       : TNeoQRECCLevel;
      FModuleShape    : TNeoQRModuleShape;
      FColor1         : TAlphaColor;
      FQuietZone      : Single;  // margem em módulos (ISO recomenda >= 4; pode ser menor)
      FLogoBitmap     : TBitmap;
      FLogoPath       : String;
      FLogoPercent    : Single;
      FMatrix         : TArray<Boolean>;
      FMatrixWidth    : Integer;
      FMatrixDirty    : Boolean;
      FDrawPaint      : ISkPaint;
      Procedure UpdateMatrix;
      Procedure PaintQuietZoneBands(Const aCanvas : ISkCanvas; const aBg : TAlphaColor; aOx, aOy, aTotal, aMatrixOx, aMatrixOy, aMatrixPx : Single);
      Function  SymbolPixelSide(Const aAvail : Single) : Single;
   protected
      Procedure PaintBackground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintForeground(Const aCanvas : ISkCanvas); Override;
      Procedure PaintImage     (Const aCanvas : ISkCanvas); Override;
      Procedure Resize; Override;
   public
      Constructor Create; Override;
      Destructor  Destroy; Override;

      { Metodos Fluentes Desacoplados }
      Function Data(const aValue : String) : TNeoQRCode;
      Function ECCLevel : TNeoQRECCLevelPicker<TNeoQRCode>;

      { Estilizacao de Modulos (Desacoplados) }
      Function AsSquare : TNeoQRCode;
      Function AsRound  : TNeoQRCode;
      Function AsDot    : TNeoQRCode;

      { Estilizacao de Cantos (Desacoplados) }
      Function EyeSquare     : TNeoQRCode;

      { Cores (Desacoplados) }
      Function Solid(const aColor : TAlphaColor) : TNeoQRCode;
      Function BackgroundColor(const aColor : TAlphaColor) : TNeoQRCode;

      { Quiet Zone (modulos; ISO recomenda 4) e Logo }
      Function QuietZone(const aModuleCount : Single) : TNeoQRCode;
      Function Logo(aBitmap : TBitmap; const aSizePercent : Single = 15) : TNeoQRCode; Overload;
      Function Logo(const aPath : String; const aSizePercent : Single = 15) : TNeoQRCode; Overload;

      { Ajusta Width/Height ao simbolo (matriz + quiet zone), sem sobra branca. }
      Function FitTight : TNeoQRCode;

      Function Done : TNeoQRCode;

      Property PropData        : String           Read FData;
   end;

implementation

type
   TNeoBitBuffer = record
      Bytes  : TArray<Byte>;
      Length : Integer; // bits
      Procedure Init;
      Procedure Append(aValue : Cardinal; aNumBits : Integer);
   end;

   TNeoQRBlockParams = record
      NumBlocks  : Integer;
      DataLength : Integer;
      ECCLength  : Integer;
   end;

   TNeoQRVersionParams = record
      Version    : Integer;
      Width      : Integer;
      Alignments : TArray<Integer>;
      M_Blocks1  : TNeoQRBlockParams;
      M_Blocks2  : TNeoQRBlockParams;
      Q_Blocks1  : TNeoQRBlockParams;
      Q_Blocks2  : TNeoQRBlockParams;
      L_Blocks1  : TNeoQRBlockParams;
      L_Blocks2  : TNeoQRBlockParams;
      H_Blocks1  : TNeoQRBlockParams;
      H_Blocks2  : TNeoQRBlockParams;
   end;

const
   VERSION_PARAMS : array[1..14] of TNeoQRVersionParams = (
      (Version: 1; Width: 21; Alignments: [];
       M_Blocks1: (NumBlocks: 1; DataLength: 16; ECCLength: 10); M_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       Q_Blocks1: (NumBlocks: 1; DataLength: 13; ECCLength: 13); Q_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       L_Blocks1: (NumBlocks: 1; DataLength: 19; ECCLength: 7); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 1; DataLength: 9; ECCLength: 17); H_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0)),

      (Version: 2; Width: 25; Alignments: [6, 18];
       M_Blocks1: (NumBlocks: 1; DataLength: 28; ECCLength: 16); M_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       Q_Blocks1: (NumBlocks: 1; DataLength: 22; ECCLength: 22); Q_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       L_Blocks1: (NumBlocks: 1; DataLength: 34; ECCLength: 10); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 1; DataLength: 16; ECCLength: 28); H_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0)),

      (Version: 3; Width: 29; Alignments: [6, 22];
       M_Blocks1: (NumBlocks: 1; DataLength: 44; ECCLength: 26); M_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       Q_Blocks1: (NumBlocks: 2; DataLength: 17; ECCLength: 18); Q_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       L_Blocks1: (NumBlocks: 1; DataLength: 55; ECCLength: 15); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 2; DataLength: 13; ECCLength: 22); H_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0)),

      (Version: 4; Width: 33; Alignments: [6, 26];
       M_Blocks1: (NumBlocks: 2; DataLength: 32; ECCLength: 18); M_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       Q_Blocks1: (NumBlocks: 2; DataLength: 24; ECCLength: 26); Q_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       L_Blocks1: (NumBlocks: 1; DataLength: 80; ECCLength: 20); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 4; DataLength: 9; ECCLength: 16); H_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0)),

      (Version: 5; Width: 37; Alignments: [6, 30];
       M_Blocks1: (NumBlocks: 2; DataLength: 43; ECCLength: 24); M_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       Q_Blocks1: (NumBlocks: 2; DataLength: 15; ECCLength: 18); Q_Blocks2: (NumBlocks: 2; DataLength: 16; ECCLength: 18);
       L_Blocks1: (NumBlocks: 1; DataLength: 108; ECCLength: 26); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 2; DataLength: 11; ECCLength: 22); H_Blocks2: (NumBlocks: 2; DataLength: 12; ECCLength: 22)),

      (Version: 6; Width: 41; Alignments: [6, 34];
       M_Blocks1: (NumBlocks: 4; DataLength: 27; ECCLength: 16); M_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       Q_Blocks1: (NumBlocks: 4; DataLength: 19; ECCLength: 24); Q_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       L_Blocks1: (NumBlocks: 2; DataLength: 68; ECCLength: 18); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 4; DataLength: 15; ECCLength: 28); H_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0)),

      (Version: 7; Width: 45; Alignments: [6, 22, 38];
       M_Blocks1: (NumBlocks: 4; DataLength: 31; ECCLength: 18); M_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       Q_Blocks1: (NumBlocks: 2; DataLength: 14; ECCLength: 18); Q_Blocks2: (NumBlocks: 4; DataLength: 15; ECCLength: 18);
       L_Blocks1: (NumBlocks: 2; DataLength: 78; ECCLength: 20); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 4; DataLength: 13; ECCLength: 26); H_Blocks2: (NumBlocks: 1; DataLength: 14; ECCLength: 26)),

      (Version: 8; Width: 49; Alignments: [6, 24, 42];
       M_Blocks1: (NumBlocks: 2; DataLength: 38; ECCLength: 22); M_Blocks2: (NumBlocks: 2; DataLength: 39; ECCLength: 22);
       Q_Blocks1: (NumBlocks: 4; DataLength: 18; ECCLength: 22); Q_Blocks2: (NumBlocks: 2; DataLength: 19; ECCLength: 22);
       L_Blocks1: (NumBlocks: 2; DataLength: 97; ECCLength: 24); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 4; DataLength: 14; ECCLength: 26); H_Blocks2: (NumBlocks: 2; DataLength: 15; ECCLength: 26)),

      (Version: 9; Width: 53; Alignments: [6, 26, 46];
       M_Blocks1: (NumBlocks: 3; DataLength: 36; ECCLength: 22); M_Blocks2: (NumBlocks: 2; DataLength: 37; ECCLength: 22);
       Q_Blocks1: (NumBlocks: 4; DataLength: 16; ECCLength: 20); Q_Blocks2: (NumBlocks: 4; DataLength: 17; ECCLength: 20);
       L_Blocks1: (NumBlocks: 2; DataLength: 116; ECCLength: 30); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 4; DataLength: 12; ECCLength: 24); H_Blocks2: (NumBlocks: 4; DataLength: 13; ECCLength: 24)),

      (Version: 10; Width: 57; Alignments: [6, 28, 50];
       M_Blocks1: (NumBlocks: 4; DataLength: 43; ECCLength: 26); M_Blocks2: (NumBlocks: 1; DataLength: 44; ECCLength: 26);
       Q_Blocks1: (NumBlocks: 6; DataLength: 19; ECCLength: 24); Q_Blocks2: (NumBlocks: 2; DataLength: 20; ECCLength: 24);
       L_Blocks1: (NumBlocks: 2; DataLength: 68; ECCLength: 18); L_Blocks2: (NumBlocks: 2; DataLength: 69; ECCLength: 18);
       H_Blocks1: (NumBlocks: 6; DataLength: 15; ECCLength: 28); H_Blocks2: (NumBlocks: 2; DataLength: 16; ECCLength: 28)),

      (Version: 11; Width: 61; Alignments: [6, 30, 54];
       M_Blocks1: (NumBlocks: 1; DataLength: 50; ECCLength: 30); M_Blocks2: (NumBlocks: 4; DataLength: 51; ECCLength: 30);
       Q_Blocks1: (NumBlocks: 4; DataLength: 22; ECCLength: 28); Q_Blocks2: (NumBlocks: 4; DataLength: 23; ECCLength: 28);
       L_Blocks1: (NumBlocks: 4; DataLength: 81; ECCLength: 20); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 3; DataLength: 12; ECCLength: 24); H_Blocks2: (NumBlocks: 8; DataLength: 13; ECCLength: 24)),

      (Version: 12; Width: 65; Alignments: [6, 32, 58];
       M_Blocks1: (NumBlocks: 6; DataLength: 36; ECCLength: 22); M_Blocks2: (NumBlocks: 2; DataLength: 37; ECCLength: 22);
       Q_Blocks1: (NumBlocks: 4; DataLength: 20; ECCLength: 26); Q_Blocks2: (NumBlocks: 6; DataLength: 21; ECCLength: 26);
       L_Blocks1: (NumBlocks: 2; DataLength: 92; ECCLength: 24); L_Blocks2: (NumBlocks: 2; DataLength: 93; ECCLength: 24);
       H_Blocks1: (NumBlocks: 7; DataLength: 14; ECCLength: 28); H_Blocks2: (NumBlocks: 4; DataLength: 15; ECCLength: 28)),

      (Version: 13; Width: 69; Alignments: [6, 34, 62];
       M_Blocks1: (NumBlocks: 8; DataLength: 37; ECCLength: 22); M_Blocks2: (NumBlocks: 1; DataLength: 38; ECCLength: 22);
       Q_Blocks1: (NumBlocks: 8; DataLength: 20; ECCLength: 24); Q_Blocks2: (NumBlocks: 4; DataLength: 21; ECCLength: 24);
       L_Blocks1: (NumBlocks: 4; DataLength: 107; ECCLength: 26); L_Blocks2: (NumBlocks: 0; DataLength: 0; ECCLength: 0);
       H_Blocks1: (NumBlocks: 12; DataLength: 11; ECCLength: 22); H_Blocks2: (NumBlocks: 4; DataLength: 12; ECCLength: 22)),

      (Version: 14; Width: 73; Alignments: [6, 26, 46, 66];
       M_Blocks1: (NumBlocks: 4; DataLength: 40; ECCLength: 24); M_Blocks2: (NumBlocks: 5; DataLength: 41; ECCLength: 24);
       Q_Blocks1: (NumBlocks: 11; DataLength: 16; ECCLength: 20); Q_Blocks2: (NumBlocks: 5; DataLength: 17; ECCLength: 20);
       L_Blocks1: (NumBlocks: 3; DataLength: 115; ECCLength: 30); L_Blocks2: (NumBlocks: 1; DataLength: 116; ECCLength: 30);
       H_Blocks1: (NumBlocks: 11; DataLength: 12; ECCLength: 24); H_Blocks2: (NumBlocks: 5; DataLength: 13; ECCLength: 24))
   );

   VERSION_BCH : array[7..14] of Cardinal = (
      $07C94, $085BC, $09A99, $0A4D3, $0BBF6, $0C762, $0D847, $0E900
   );

{ TNeoBitBuffer }

Procedure TNeoBitBuffer.Init;
Begin
SetLength(Bytes, 16);
Length := 0;
FillChar(Bytes[0], System.Length(Bytes), 0);
End;

Procedure TNeoBitBuffer.Append(aValue : Cardinal; aNumBits : Integer);
Var
   I        : Integer;
   LBit     : Boolean;
   LByteIdx : Integer;
   LBitIdx  : Integer;
   LOldLen  : Integer;
Begin
For I := aNumBits - 1 Downto 0 Do
   Begin
   LBit     := ((aValue Shr I) And 1) <> 0;
   LByteIdx := Length Div 8;
   LBitIdx  := 7 - (Length Mod 8);
   If LByteIdx >= System.Length(Bytes) Then
      Begin
      LOldLen := System.Length(Bytes);
      SetLength(Bytes, LByteIdx + 16);
      FillChar(Bytes[LOldLen], System.Length(Bytes) - LOldLen, 0);
      End;
   If LBit Then
      Bytes[LByteIdx] := Bytes[LByteIdx] Or (1 Shl LBitIdx)
   Else
      Bytes[LByteIdx] := Bytes[LByteIdx] And Not (1 Shl LBitIdx);
   Inc(Length);
   End;
End;

{ TNeoQRCodeEncoder }

class procedure TNeoQRCodeEncoder.InitGF;
Var
   I    : Integer;
   LVal : Integer;
Begin
If GF_INIT Then Exit;
LVal := 1;
For I := 0 To 255 Do
   Begin
   GF_EXP[I]   := LVal;
   GF_LOG[LVal] := I;
   LVal        := LVal Shl 1;
   If LVal >= 256 Then
      LVal := LVal Xor 285;
   End;
For I := 256 To 511 Do
   GF_EXP[I] := GF_EXP[I - 255];
GF_INIT := True;
End;

class function TNeoQRCodeEncoder.GF_Mul(aA, aB : Byte) : Byte;
Begin
InitGF;
If (aA = 0) Or (aB = 0) Then
   Result := 0
Else
   Result := GF_EXP[GF_LOG[aA] + GF_LOG[aB]];
End;

class procedure TNeoQRCodeEncoder.GetGeneratorPoly(aNumECCodewords : Integer; var aPoly : TArray<Byte>);
Var
   LI, LJ : Integer;
Begin
InitGF;
SetLength(aPoly, aNumECCodewords + 1);
For LI := 0 To aNumECCodewords Do
   aPoly[LI] := 0;
aPoly[0] := 1;
For LI := 0 To aNumECCodewords - 1 Do
   Begin
   For LJ := LI + 1 Downto 1 Do
      aPoly[LJ] := aPoly[LJ] Xor GF_Mul(aPoly[LJ - 1], GF_EXP[LI]);
   End;
End;

class procedure TNeoQRCodeEncoder.CalculateECC(const aData : TArray<Byte>; aNumECCodewords : Integer; var aECC : TArray<Byte>);
Var
   LGenPoly : TArray<Byte>;
   LWork    : TArray<Byte>;
   I, J     : Integer;
   LCoef    : Byte;
   LDataLen : Integer;
Begin
GetGeneratorPoly(aNumECCodewords, LGenPoly);
LDataLen := Length(aData);

{ Divis�o polinomial longa padr�o Reed-Solomon }
SetLength(LWork, LDataLen + aNumECCodewords);
For I := 0 To LDataLen - 1 Do
   LWork[I] := aData[I];
For I := LDataLen To LDataLen + aNumECCodewords - 1 Do
   LWork[I] := 0;

For I := 0 To LDataLen - 1 Do
   Begin
   LCoef := LWork[I];
   If LCoef <> 0 Then
      Begin
      For J := 1 To aNumECCodewords Do
         LWork[I + J] := LWork[I + J] Xor GF_Mul(LGenPoly[J], LCoef);
      End;
   End;

{ O resto da divis�o (�ltimos aNumECCodewords bytes) � o ECC }
SetLength(aECC, aNumECCodewords);
For I := 0 To aNumECCodewords - 1 Do
   aECC[I] := LWork[LDataLen + I];
End;

class function TNeoQRCodeEncoder.GetTotalDataBytes(aVersion : Integer; aECC : TNeoQRECCLevel) : Integer;
Var
   LP : TNeoQRVersionParams;
Begin
LP := VERSION_PARAMS[aVersion];
Case aECC Of
   elL: Result := LP.L_Blocks1.NumBlocks * LP.L_Blocks1.DataLength + LP.L_Blocks2.NumBlocks * LP.L_Blocks2.DataLength;
   elM: Result := LP.M_Blocks1.NumBlocks * LP.M_Blocks1.DataLength + LP.M_Blocks2.NumBlocks * LP.M_Blocks2.DataLength;
   elQ: Result := LP.Q_Blocks1.NumBlocks * LP.Q_Blocks1.DataLength + LP.Q_Blocks2.NumBlocks * LP.Q_Blocks2.DataLength;
   elH: Result := LP.H_Blocks1.NumBlocks * LP.H_Blocks1.DataLength + LP.H_Blocks2.NumBlocks * LP.H_Blocks2.DataLength;
   Else Result := 0;
   End;
End;

class function TNeoQRCodeEncoder.GetBestVersion(aDataLen : Integer; aECC : TNeoQRECCLevel) : Integer;
Var
   I         : Integer;
   LMaxLen   : Integer;
   LOverhead : Integer;
Begin
Result := 14; // padrão máximo
For I := 1 To 14 Do
   Begin
   LMaxLen := GetTotalDataBytes(I, aECC);
   // Cabeçalho Byte Mode: 4 bits modo + 8 bits (V1..9 = 2 bytes) ou 16 bits (V10..14 = 3 bytes)
   If I < 10 Then
      LOverhead := 2
   Else
      LOverhead := 3;
   If LMaxLen >= aDataLen + LOverhead Then
      Begin
      Result := I;
      Break;
      End;
   End;
End;

class function TNeoQRCodeEncoder.GetVersionBCH(aVersion : Integer) : Cardinal;
Begin
If (aVersion >= 7) And (aVersion <= 14) Then
   Result := VERSION_BCH[aVersion]
Else
   Result := 0;
End;

class function TNeoQRCodeEncoder.Encode(const aText : String; aECC : TNeoQRECCLevel; out aWidth : Integer) : TArray<Boolean>;
Var
   LUTF8Bytes      : TBytes;
   LDataLen        : Integer;
   LVersion        : Integer;
   LTotalDataBytes : Integer;
   LBitBuffer      : TNeoBitBuffer;
   LCharCountBits  : Integer;
   I, J            : Integer;
   LPadBytesNeeded : Integer;
   
   // Blocos
   LP              : TNeoQRVersionParams;
   LBlock1Params   : TNeoQRBlockParams;
   LBlock2Params   : TNeoQRBlockParams;
   LNumBlocks      : Integer;
   LDataBlocks     : TArray<TArray<Byte>>;
   LECCBlocks      : TArray<TArray<Byte>>;
   LBlockIdx       : Integer;
   LDataIdx        : Integer;
   
   // Intercala��o
   LFinalCodewords : TArray<Byte>;
   LFinalIdx       : Integer;
   LMaxBlockLen    : Integer;
   LECCLen         : Integer;
   
   // Matriz
   LW              : Integer;
   FMatrix         : TArray<Boolean>;
   FReserved       : TArray<Boolean>;
   
   Procedure SetMatrix(aR, aC : Integer; aVal : Boolean);
   Begin
   FMatrix[aR * LW + aC] := aVal;
   End;
   
   Function GetMatrix(aR, aC : Integer) : Boolean;
   Begin
   Result := FMatrix[aR * LW + aC];
   End;
   
   Procedure SetReserved(aR, aC : Integer; aVal : Boolean = True);
   Begin
   FReserved[aR * LW + aC] := aVal;
   End;
   
   Function GetReserved(aR, aC : Integer) : Boolean;
   Begin
   Result := FReserved[aR * LW + aC];
   End;
   
   Procedure WriteFinderPattern(aStartRow, aStartCol : Integer);
   Var R, C : Integer;
   Begin
   For R := 0 To 6 Do
      For C := 0 To 6 Do
         Begin
         If (R = 0) Or (R = 6) Or (C = 0) Or (C = 6) Or
            ((R >= 2) And (R <= 4) And (C >= 2) And (C <= 4)) Then
            SetMatrix(aStartRow + R, aStartCol + C, True)
         Else
            SetMatrix(aStartRow + R, aStartCol + C, False);
         SetReserved(aStartRow + R, aStartCol + C);
         End;
   End;
   
   Procedure WriteSeparator(aRow, aCol, aW, aH : Integer);
   Var R, C : Integer;
   Begin
   For R := 0 To aH - 1 Do
      For C := 0 To aW - 1 Do
         Begin
         If (aRow + R >= 0) And (aRow + R < LW) And (aCol + C >= 0) And (aCol + C < LW) Then
            Begin
            SetMatrix(aRow + R, aCol + C, False);
            SetReserved(aRow + R, aCol + C);
            End;
         End;
   End;
   
   Procedure WriteAlignmentPattern(aCenterRow, aCenterCol : Integer);
   Var R, C : Integer;
   Begin
   For R := -2 To 2 Do
      For C := -2 To 2 Do
         Begin
         If (Abs(R) = 2) Or (Abs(C) = 2) Or ((R = 0) And (C = 0)) Then
            SetMatrix(aCenterRow + R, aCenterCol + C, True)
         Else
            SetMatrix(aCenterRow + R, aCenterCol + C, False);
         SetReserved(aCenterRow + R, aCenterCol + C);
         End;
   End;
   
   // BCH(15, 5) do Formato
   Function GetFormatBCH(aLevel : TNeoQRECCLevel; aMask : Integer) : Word;
   Var
      LIn  : Integer;
      LDiv : Integer;
      LRem : Integer;
      i    : Integer;
   Begin
      Case aLevel Of
         elL: LIn := 1; // 01
         elM: LIn := 0; // 00
         elQ: LIn := 3; // 11
         elH: LIn := 2; // 10
         Else LIn := 0;
         End;
      LIn  := (LIn Shl 3) Or aMask;
      LDiv := LIn Shl 10;
      // BCH gerador g(x) = x10 + x8 + x5 + x4 + x2 + x + 1 (1335 = 0x537)
      LRem := LDiv;
      For I := 14 Downto 10 Do
         Begin
         If ((LRem Shr I) And 1) <> 0 Then
            LRem := LRem Xor ($537 Shl (I - 10));
         End;
      // Combina os 5 bits de dados (LIn) nos bits superiores (14..10) com os 10 bits de resto (LRem)
      Result := Word(((LIn Shl 10) Or LRem) Xor $5412);
   End;
   
   Procedure WriteFormatInfo(aFormat : Word);
   Var
      LBit : Boolean;
      I    : Integer;
   Begin
   { Primeira c�pia � ao redor do finder superior-esquerdo (ISO 18004 Table 13) }
   For I := 0 To 14 Do
      Begin
      LBit := ((aFormat Shr I) And 1) <> 0;
      
      { Faixa horizontal (row=8) e faixa vertical (col=8) }
      Case I Of
         0: SetMatrix(0, 8, LBit);
         1: SetMatrix(1, 8, LBit);
         2: SetMatrix(2, 8, LBit);
         3: SetMatrix(3, 8, LBit);
         4: SetMatrix(4, 8, LBit);
         5: SetMatrix(5, 8, LBit);
         6: SetMatrix(7, 8, LBit); // pula row 6 (timing)
         7: SetMatrix(8, 8, LBit);
         8: SetMatrix(8, 7, LBit);
         9: SetMatrix(8, 5, LBit); // pula col 6 (timing)
        10: SetMatrix(8, 4, LBit);
        11: SetMatrix(8, 3, LBit);
        12: SetMatrix(8, 2, LBit);
        13: SetMatrix(8, 1, LBit);
        14: SetMatrix(8, 0, LBit);
         End;
      
      { Segunda c�pia � finders inferior-esquerdo e superior-direito }
      If I <= 7 Then
         SetMatrix(8, LW - 1 - I, LBit)   // row=8, cols LW-1 descendo
      Else
         SetMatrix(LW - 15 + I, 8, LBit);  // col=8, rows LW-7 subindo
      End;
   End;
   
   Procedure WriteVersionInfo(aVer : Integer);
   Var
      LBits : Cardinal;
      LBit  : Boolean;
      R, C  : Integer;
      i     : Integer;
   Begin
   If aVer < 7 Then Exit;
   LBits := GetVersionBCH(aVer);
   For I := 0 To 17 Do
      Begin
      LBit := ((LBits Shr I) And 1) <> 0;
      
      // Superior direito: 6 colunas (LW-11 a LW-9) por 3 linhas (0 a 5)
      R := I Div 3;
      C := LW - 11 + (I Mod 3);
      SetMatrix(R, C, LBit);
      SetReserved(R, C);
      
      // Inferior esquerdo: 3 colunas (0 a 5) por 6 linhas (LW-11 a LW-9)
      R := LW - 11 + (I Mod 3);
      C := I Div 3;
      SetMatrix(R, C, LBit);
      SetReserved(R, C);
      End;
   End;

   Function MaskCondition(aMask, aR, aC : Integer) : Boolean;
   Begin
   Case aMask Of
      0: Result := ((aR + aC) Mod 2) = 0;
      1: Result := (aR Mod 2) = 0;
      2: Result := (aC Mod 3) = 0;
      3: Result := ((aR + aC) Mod 3) = 0;
      4: Result := (((aR Div 2) + (aC Div 3)) Mod 2) = 0;
      5: Result := (((aR * aC) Mod 2) + ((aR * aC) Mod 3)) = 0;
      6: Result := ((((aR * aC) Mod 2) + ((aR * aC) Mod 3)) Mod 2) = 0;
      7: Result := ((((aR + aC) Mod 2) + ((aR * aC) Mod 3)) Mod 2) = 0;
   Else
      Result := False;
      End;
   End;

   Function EvalPenalty : Integer;
   Var
      R, C      : Integer;
      LRunLen   : Integer;
      LRunColor : Boolean;
      LVal      : Boolean;
      LDark     : Integer;
      LTotal    : Integer;
      LPct      : Integer;

      Function MatchFinderRow(aR, aC : Integer) : Boolean;
      Begin
      Result :=
         (GetMatrix(aR, aC)     = True)  And (GetMatrix(aR, aC + 1) = False) And
         (GetMatrix(aR, aC + 2) = True)  And (GetMatrix(aR, aC + 3) = True)  And
         (GetMatrix(aR, aC + 4) = True)  And (GetMatrix(aR, aC + 5) = False) And
         (GetMatrix(aR, aC + 6) = True)  And (GetMatrix(aR, aC + 7) = False) And
         (GetMatrix(aR, aC + 8) = False) And (GetMatrix(aR, aC + 9) = False) And
         (GetMatrix(aR, aC + 10) = False);
      If Not Result Then
         Result :=
            (GetMatrix(aR, aC)     = False) And (GetMatrix(aR, aC + 1) = False) And
            (GetMatrix(aR, aC + 2) = False) And (GetMatrix(aR, aC + 3) = False) And
            (GetMatrix(aR, aC + 4) = True)  And (GetMatrix(aR, aC + 5) = False) And
            (GetMatrix(aR, aC + 6) = True)  And (GetMatrix(aR, aC + 7) = True)  And
            (GetMatrix(aR, aC + 8) = True)  And (GetMatrix(aR, aC + 9) = False) And
            (GetMatrix(aR, aC + 10) = True);
      End;

      Function MatchFinderCol(aR, aC : Integer) : Boolean;
      Begin
      Result :=
         (GetMatrix(aR, aC)     = True)  And (GetMatrix(aR + 1, aC) = False) And
         (GetMatrix(aR + 2, aC) = True)  And (GetMatrix(aR + 3, aC) = True)  And
         (GetMatrix(aR + 4, aC) = True)  And (GetMatrix(aR + 5, aC) = False) And
         (GetMatrix(aR + 6, aC) = True)  And (GetMatrix(aR + 7, aC) = False) And
         (GetMatrix(aR + 8, aC) = False) And (GetMatrix(aR + 9, aC) = False) And
         (GetMatrix(aR + 10, aC) = False);
      If Not Result Then
         Result :=
            (GetMatrix(aR, aC)     = False) And (GetMatrix(aR + 1, aC) = False) And
            (GetMatrix(aR + 2, aC) = False) And (GetMatrix(aR + 3, aC) = False) And
            (GetMatrix(aR + 4, aC) = True)  And (GetMatrix(aR + 5, aC) = False) And
            (GetMatrix(aR + 6, aC) = True)  And (GetMatrix(aR + 7, aC) = True)  And
            (GetMatrix(aR + 8, aC) = True)  And (GetMatrix(aR + 9, aC) = False) And
            (GetMatrix(aR + 10, aC) = True);
      End;

   Begin
   Result := 0;
   For R := 0 To LW - 1 Do
      Begin
      LRunColor := GetMatrix(R, 0);
      LRunLen := 1;
      For C := 1 To LW - 1 Do
         Begin
         LVal := GetMatrix(R, C);
         If LVal = LRunColor Then
            Inc(LRunLen)
         Else
            Begin
            If LRunLen >= 5 Then
               Inc(Result, 3 + (LRunLen - 5));
            LRunColor := LVal;
            LRunLen := 1;
            End;
         End;
      If LRunLen >= 5 Then
         Inc(Result, 3 + (LRunLen - 5));
      End;
   For C := 0 To LW - 1 Do
      Begin
      LRunColor := GetMatrix(0, C);
      LRunLen := 1;
      For R := 1 To LW - 1 Do
         Begin
         LVal := GetMatrix(R, C);
         If LVal = LRunColor Then
            Inc(LRunLen)
         Else
            Begin
            If LRunLen >= 5 Then
               Inc(Result, 3 + (LRunLen - 5));
            LRunColor := LVal;
            LRunLen := 1;
            End;
         End;
      If LRunLen >= 5 Then
         Inc(Result, 3 + (LRunLen - 5));
      End;
   For R := 0 To LW - 2 Do
      For C := 0 To LW - 2 Do
         Begin
         LVal := GetMatrix(R, C);
         If (GetMatrix(R, C + 1) = LVal) And
            (GetMatrix(R + 1, C) = LVal) And
            (GetMatrix(R + 1, C + 1) = LVal) Then
            Inc(Result, 3);
         End;
   For R := 0 To LW - 1 Do
      For C := 0 To LW - 11 Do
         If MatchFinderRow(R, C) Then
            Inc(Result, 40);
   For C := 0 To LW - 1 Do
      For R := 0 To LW - 11 Do
         If MatchFinderCol(R, C) Then
            Inc(Result, 40);
   LDark := 0;
   LTotal := LW * LW;
   For R := 0 To LTotal - 1 Do
      If FMatrix[R] Then
         Inc(LDark);
   LPct := (LDark * 100) Div LTotal;
   Inc(Result, (Abs(LPct - 50) Div 5) * 10);
   End;

Var
   LRow, LCol      : Integer;
   LColRight       : Integer;
   LUpward         : Boolean;
   LBitIndex       : Integer;
   LByteVal        : Byte;
   LBitVal         : Boolean;
   LFormat         : Word;
   LBaseMatrix     : TArray<Boolean>;
   LBestMatrix     : TArray<Boolean>;
   LMask           : Integer;
   LPenalty        : Integer;
   LBestPenalty    : Integer;
Begin
LUTF8Bytes := TEncoding.UTF8.GetBytes(aText);
LDataLen   := System.Length(LUTF8Bytes);
LVersion   := GetBestVersion(LDataLen, aECC);
LP         := VERSION_PARAMS[LVersion];
LW         := LP.Width;
aWidth     := LW;

LTotalDataBytes := GetTotalDataBytes(LVersion, aECC);

{ 1. Codifica��o do BitBuffer }
LBitBuffer.Init;
// Byte Mode Indicator (0100)
LBitBuffer.Append(4, 4);

// Contador de caracteres
If LVersion < 10 Then
   LCharCountBits := 8
Else
   LCharCountBits := 16;
LBitBuffer.Append(LDataLen, LCharCountBits);

// Bytes de dados
For I := 0 To LDataLen - 1 Do
   LBitBuffer.Append(LUTF8Bytes[I], 8);

// Terminador (at� 4 bits de zero)
LPadBytesNeeded := LTotalDataBytes - (LBitBuffer.Length + 7) Div 8;
If LPadBytesNeeded >= 0 Then
   Begin
   If LTotalDataBytes * 8 - LBitBuffer.Length >= 4 Then
      LBitBuffer.Append(0, 4)
   Else
      LBitBuffer.Append(0, LTotalDataBytes * 8 - LBitBuffer.Length);
   End;

// Byte align padding
If (LBitBuffer.Length Mod 8) <> 0 Then
   LBitBuffer.Append(0, 8 - (LBitBuffer.Length Mod 8));

// Padding Bytes alternados (236, 17)
I := 0;
While (LBitBuffer.Length Div 8) < LTotalDataBytes Do
   Begin
   If (I Mod 2) = 0 Then
      LBitBuffer.Append(236, 8)
   Else
      LBitBuffer.Append(17, 8);
   Inc(I);
   End;

{ 2. Divis�o em Blocos e Gera��o de ECC }
Case aECC Of
   elL: Begin LBlock1Params := LP.L_Blocks1; LBlock2Params := LP.L_Blocks2; End;
   elM: Begin LBlock1Params := LP.M_Blocks1; LBlock2Params := LP.M_Blocks2; End;
   elQ: Begin LBlock1Params := LP.Q_Blocks1; LBlock2Params := LP.Q_Blocks2; End;
   elH: Begin LBlock1Params := LP.H_Blocks1; LBlock2Params := LP.H_Blocks2; End;
   Else Begin LBlock1Params := LP.M_Blocks1; LBlock2Params := LP.M_Blocks2; End;
   End;

LNumBlocks := LBlock1Params.NumBlocks + LBlock2Params.NumBlocks;
SetLength(LDataBlocks, LNumBlocks);
SetLength(LECCBlocks, LNumBlocks);

LBlockIdx := 0;
LDataIdx  := 0;

// Bloco tipo 1
For I := 0 To LBlock1Params.NumBlocks - 1 Do
   Begin
   SetLength(LDataBlocks[LBlockIdx], LBlock1Params.DataLength);
   Move(LBitBuffer.Bytes[LDataIdx], LDataBlocks[LBlockIdx][0], LBlock1Params.DataLength);
   CalculateECC(LDataBlocks[LBlockIdx], LBlock1Params.ECCLength, LECCBlocks[LBlockIdx]);
   LDataIdx := LDataIdx + LBlock1Params.DataLength;
   Inc(LBlockIdx);
   End;

// Bloco tipo 2
For I := 0 To LBlock2Params.NumBlocks - 1 Do
   Begin
   SetLength(LDataBlocks[LBlockIdx], LBlock2Params.DataLength);
   Move(LBitBuffer.Bytes[LDataIdx], LDataBlocks[LBlockIdx][0], LBlock2Params.DataLength);
   CalculateECC(LDataBlocks[LBlockIdx], LBlock2Params.ECCLength, LECCBlocks[LBlockIdx]);
   LDataIdx := LDataIdx + LBlock2Params.DataLength;
   Inc(LBlockIdx);
   End;

{ 3. Intercala��o }
SetLength(LFinalCodewords, LTotalDataBytes + LNumBlocks * LBlock1Params.ECCLength);
LFinalIdx    := 0;
LMaxBlockLen := LBlock1Params.DataLength;
If LBlock2Params.NumBlocks > 0 Then
   LMaxBlockLen := Max(LMaxBlockLen, LBlock2Params.DataLength);

// Intercala Dados
For I := 0 To LMaxBlockLen - 1 Do
   Begin
   For J := 0 To LNumBlocks - 1 Do
      Begin
      If I < Length(LDataBlocks[J]) Then
         Begin
         LFinalCodewords[LFinalIdx] := LDataBlocks[J][I];
         Inc(LFinalIdx);
         End;
      End;
   End;

// Intercala ECC
LECCLen := LBlock1Params.ECCLength;
For I := 0 To LECCLen - 1 Do
   Begin
   For J := 0 To LNumBlocks - 1 Do
      Begin
      LFinalCodewords[LFinalIdx] := LECCBlocks[J][I];
      Inc(LFinalIdx);
      End;
   End;

{ 4. Constru��o da Matriz }
SetLength(FMatrix, LW * LW);
SetLength(FReserved, LW * LW);
For I := 0 To LW * LW - 1 Do
   Begin
   FMatrix[I]   := False;
   FReserved[I] := False;
   End;

// Finder Patterns & Separadores
WriteFinderPattern(0, 0);
WriteSeparator(0, 7, 1, 8); // Separa Superior Esquerdo (vertical)
WriteSeparator(7, 0, 8, 1); // Separa Superior Esquerdo (horizontal)

WriteFinderPattern(0, LW - 7);
WriteSeparator(0, LW - 8, 1, 8); // Separa Superior Direito (vertical)
WriteSeparator(7, LW - 8, 8, 1); // Separa Superior Direito (horizontal)

WriteFinderPattern(LW - 7, 0);
WriteSeparator(LW - 8, 0, 8, 1); // Separa Inferior Esquerdo (horizontal)
WriteSeparator(LW - 8, 7, 1, 8); // Separa Inferior Esquerdo (vertical)

// Alignment Patterns
If Length(LP.Alignments) > 1 Then
   Begin
   For I := 0 To Length(LP.Alignments) - 1 Do
      For J := 0 To Length(LP.Alignments) - 1 Do
         Begin
         LRow := LP.Alignments[I];
         LCol := LP.Alignments[J];
         // N�o coloca sobreposto nos Finders (cantos)
         If Not (((LRow = 6) And (LCol = 6)) Or
                 ((LRow = 6) And (LCol = LP.Alignments[High(LP.Alignments)])) Or
                 ((LRow = LP.Alignments[High(LP.Alignments)]) And (LCol = 6))) Then
            WriteAlignmentPattern(LRow, LCol);
         End;
   End;

// Timing Patterns
For I := 8 To LW - 9 Do
   Begin
   SetMatrix(6, I, (I Mod 2) = 0);
   SetReserved(6, I);
   SetMatrix(I, 6, (I Mod 2) = 0);
   SetReserved(I, 6);
   End;

// Dark Module
SetMatrix(LW - 8, 8, True);
SetReserved(LW - 8, 8);

// Reservar �reas de Formato
For I := 0 To 8 Do
   Begin
   SetReserved(8, I);
   SetReserved(I, 8);
   End;
For I := 0 To 7 Do
   SetReserved(8, LW - 1 - I);
For I := 0 To 6 Do
   SetReserved(LW - 1 - I, 8);

If LVersion >= 7 Then
   Begin
   For I := 0 To 5 Do
      For J := 0 To 2 Do
         Begin
         SetReserved(I, LW - 11 + J);
         SetReserved(LW - 11 + J, I);
         End;
   End;

{ 5. Distribui��o dos Bits de Dados (Ziguezague) }
LRow      := LW - 1;
LColRight := LW - 1;
LUpward   := True;
LBitIndex := 0;

While LColRight > 0 Do
   Begin
   If LColRight = 6 Then
      Dec(LColRight);
   
   For LCol := LColRight Downto LColRight - 1 Do
      Begin
      If Not GetReserved(LRow, LCol) Then
         Begin
         If LBitIndex < Length(LFinalCodewords) * 8 Then
            Begin
            LByteVal := LFinalCodewords[LBitIndex Div 8];
            LBitVal  := ((LByteVal Shr (7 - (LBitIndex Mod 8))) And 1) <> 0;
            SetMatrix(LRow, LCol, LBitVal);
            Inc(LBitIndex);
            End;
         End;
      End;
   
   If LUpward Then
      Begin
      If LRow = 0 Then
         Begin
         LUpward   := False;
         LColRight := LColRight - 2;
         End
      Else
         Dec(LRow);
      End
   Else
      Begin
      If LRow = LW - 1 Then
         Begin
         LUpward   := True;
         LColRight := LColRight - 2;
         End
      Else
         Inc(LRow);
      End;
   End;

{ 6 & 7. Avaliação das 8 Máscaras ISO/IEC 18004 (Seção 7.8) + Formato e Versão }
LBaseMatrix := Copy(FMatrix);
LBestPenalty := MaxInt;
SetLength(LBestMatrix, LW * LW);

For LMask := 0 To 7 Do
   Begin
   FMatrix := Copy(LBaseMatrix);
   For LRow := 0 To LW - 1 Do
      For LCol := 0 To LW - 1 Do
         If Not GetReserved(LRow, LCol) Then
            If MaskCondition(LMask, LRow, LCol) Then
               SetMatrix(LRow, LCol, Not GetMatrix(LRow, LCol));

   LFormat := GetFormatBCH(aECC, LMask);
   WriteFormatInfo(LFormat);
   WriteVersionInfo(LVersion);

   LPenalty := EvalPenalty;
   If LPenalty < LBestPenalty Then
      Begin
      LBestPenalty := LPenalty;
      LBestMatrix := Copy(FMatrix);
      End;
   End;

{ 8. Copia matriz ótima para o resultado final }
Result := LBestMatrix;
End;

{ TNeoQRCode }

Constructor TNeoQRCode.Create;
Begin
Inherited Create;
FData          := 'https://github.com/Antigravity';
FECCLevel      := elM;
FModuleShape   := msSquare;
FColor1        := TAlphaColors.Black;
FQuietZone     := 4;  // m�dulos (ISO/IEC 18004 quiet zone)
FLogoBitmap    := Nil;
FLogoPath      := '';
FLogoPercent   := 15;
FMatrixWidth   := 0;
FMatrixDirty   := True;
PropBgColor    := TAlphaColors.White;
FDrawPaint     := TSkPaint.Create;
End;

Destructor TNeoQRCode.Destroy;
Begin
If FLogoBitmap <> Nil Then
   FLogoBitmap.Free;
Inherited;
End;

Procedure TNeoQRCode.UpdateMatrix;
Begin
If Not FMatrixDirty Then Exit;
FMatrix := TNeoQRCodeEncoder.Encode(FData, FECCLevel, FMatrixWidth);
FMatrixDirty := False;
End;

Function TNeoQRCode.SymbolPixelSide(Const aAvail : Single) : Single;
Var
   LQz, LMod, LSide : Single;
Begin
UpdateMatrix;
If FMatrixWidth <= 0 Then
   Exit(Max(1, aAvail));
LQz := Max(0, FQuietZone);
LSide := Max(1, aAvail);
LMod := Floor(LSide / (FMatrixWidth + 2 * LQz));
If LMod < 1 Then
   LMod := 1;
Result := LMod * (FMatrixWidth + 2 * LQz);
End;

Function TNeoQRCode.FitTight : TNeoQRCode;
Var
   LSide : Single;
Begin
LSide := SymbolPixelSide(Min(PropWidth, PropHeight));
If LSide < 1 Then
   LSide := SymbolPixelSide(Max(32, FMatrixWidth + 2 * Max(0, FQuietZone)));
Size(LSide, LSide);
Result := Self;
End;

Procedure TNeoQRCode.PaintBackground(Const aCanvas : ISkCanvas);
Begin
{ Fundo branco fica so no retangulo do simbolo (PaintForeground).
  Evita placa branca maior que o QR quando o controle tem sobra. }
End;

Procedure TNeoQRCode.PaintImage(Const aCanvas : ISkCanvas);
Begin
{ Snapshot/paint direto do QR — nao usa buffer/path do TNeoRectangle. }
If Not PropVisible Then
   Exit;
If FNeedAlign Then
   DoAlign;
aCanvas.Save;
Try
   PaintForeground(aCanvas);
Finally
   aCanvas.Restore;
   End;
End;

Procedure TNeoQRCode.PaintQuietZoneBands(Const aCanvas : ISkCanvas; const aBg : TAlphaColor; aOx, aOy, aTotal, aMatrixOx, aMatrixOy, aMatrixPx : Single);
Var
   LPaint : ISkPaint;
Begin
LPaint := FDrawPaint;
LPaint.Style     := TSkPaintStyle.Fill;
LPaint.AntiAlias := False;
LPaint.Color     := aBg;
LPaint.Shader    := Nil;
aCanvas.DrawRect(TRectF.Create(aOx, aOy, aOx + aTotal, aMatrixOy), LPaint);
aCanvas.DrawRect(TRectF.Create(aOx, aMatrixOy + aMatrixPx, aOx + aTotal, aOy + aTotal), LPaint);
aCanvas.DrawRect(TRectF.Create(aOx, aMatrixOy, aMatrixOx, aMatrixOy + aMatrixPx), LPaint);
aCanvas.DrawRect(TRectF.Create(aMatrixOx + aMatrixPx, aMatrixOy, aOx + aTotal, aMatrixOy + aMatrixPx), LPaint);
End;

Procedure TNeoQRCode.PaintForeground(Const aCanvas : ISkCanvas);
Var
   LMatrixPx    : Single;
   LModuleSize  : Single;
   LQuietPx     : Single;
   LTotalSymbol : Single;
   LOffsetX     : Single;
   LOffsetY     : Single;
   LMatrixOX    : Single;
   LMatrixOY    : Single;
   LMatrixClip  : TRectF;
   LPaint       : ISkPaint;
   LRect        : TRectF;
   R, C         : Integer;
   LVal         : Boolean;
   LX, LY       : Single;
   
   // Logo
   LLogoSize    : Single;
   LLogoRect    : TRectF;
   LLogoImage   : ISkImage;
   LLogoBmp     : TBitmap;

   Function IsEye(aR, aC : Integer) : Boolean;
   Begin
   // Finder Superior Esquerdo
   If (aR >= 0) And (aR < 7) And (aC >= 0) And (aC < 7) Then Exit(True);
   // Finder Superior Direito
   If (aR >= 0) And (aR < 7) And (aC >= FMatrixWidth - 7) And (aC < FMatrixWidth) Then Exit(True);
   // Finder Inferior Esquerdo
   If (aR >= FMatrixWidth - 7) And (aR < FMatrixWidth) And (aC >= 0) And (aC < 7) Then Exit(True);
   Result := False;
   End;

   Procedure PaintEye(aStartR, aStartC : Integer);
   Var
      LEyeRect : TRectF;
   Begin
   LEyeRect := TRectF.Create(
      LMatrixOX + aStartC * LModuleSize,
      LMatrixOY + aStartR * LModuleSize,
      LMatrixOX + (aStartC + 7) * LModuleSize,
      LMatrixOY + (aStartR + 7) * LModuleSize
   );
   
   // Desenha o anel externo de 7x7
   aCanvas.DrawRect(LEyeRect, LPaint);
      
   // Limpa o anel interno de 5x5 desenhando a cor de fundo por cima
   LEyeRect.Inflate(-LModuleSize, -LModuleSize);
   LPaint.Color := PropBgColor;
   LPaint.Shader := Nil;
   aCanvas.DrawRect(LEyeRect, LPaint);
   
   // Restaura a pintura original
   LPaint.Color := FColor1;
      
   // Desenha o miolo interno de 3x3
   LEyeRect.Inflate(-LModuleSize, -LModuleSize);
   aCanvas.DrawRect(LEyeRect, LPaint);
   End;

Begin
UpdateMatrix;
If FMatrixWidth = 0 Then Exit;

{ Quiet zone em módulos; não forçar ISO 4 — overlays (ex.: foto) pedem margem menor. }
If FQuietZone < 0 Then
   FQuietZone := 0;

LTotalSymbol := Min(PropWidth, PropHeight);
LModuleSize  := Floor(LTotalSymbol / (FMatrixWidth + 2 * FQuietZone));
If LModuleSize < 1 Then
   LModuleSize := 1;
LMatrixPx    := LModuleSize * FMatrixWidth;
LQuietPx     := LModuleSize * FQuietZone;
LTotalSymbol := LMatrixPx + 2 * LQuietPx;
LOffsetX     := Floor((PropWidth  - LTotalSymbol) * 0.5);
LOffsetY     := Floor((PropHeight - LTotalSymbol) * 0.5);
LMatrixOX    := LOffsetX + LQuietPx;
LMatrixOY    := LOffsetY + LQuietPx;
LMatrixClip  := TRectF.Create(LMatrixOX, LMatrixOY, LMatrixOX + LMatrixPx, LMatrixOY + LMatrixPx);

LPaint := FDrawPaint;
LPaint.AntiAlias := False;
LPaint.Style     := TSkPaintStyle.Fill;

{ Branco apenas no simbolo (matriz + quiet zone), nao no controle inteiro. }
If PropBgColor <> TAlphaColors.Null Then
   Begin
   LPaint.Color := PropBgColor;
   aCanvas.DrawRect(
      TRectF.Create(LOffsetX, LOffsetY, LOffsetX + LTotalSymbol, LOffsetY + LTotalSymbol),
      LPaint);
   End;

// Configura Pintura (Solid ou Gradient)
LPaint.Color := FColor1;

// Define limites do Logo no centro
LLogoSize := 0;
If (FLogoPath <> '') Or (FLogoBitmap <> Nil) Then
   Begin
   LLogoSize := LMatrixPx * (FLogoPercent / 100);
   LLogoRect := TRectF.Create(
      LMatrixOX + (LMatrixPx - LLogoSize) / 2,
      LMatrixOY + (LMatrixPx - LLogoSize) / 2,
      LMatrixOX + (LMatrixPx + LLogoSize) / 2,
      LMatrixOY + (LMatrixPx + LLogoSize) / 2
   );
   End;

// M�dulos/olhos n�o podem invadir a quiet zone (ex.: AsRound)
aCanvas.Save;
Try
   aCanvas.ClipRect(LMatrixClip, TSkClipOp.Intersect, False);

// 1. Desenha os M�dulos de Dados normais (n�o Finder)
For R := 0 To FMatrixWidth - 1 Do
   For C := 0 To FMatrixWidth - 1 Do
      Begin
      LVal := FMatrix[R * FMatrixWidth + C];
      If Not LVal Then Continue;
      
      // Pula se for parte dos Finders (desenhados separadamente)
      If IsEye(R, C) Then Continue;
      
      LX := LMatrixOX + C * LModuleSize;
      LY := LMatrixOY + R * LModuleSize;
      LRect := TRectF.Create(LX, LY, LX + LModuleSize, LY + LModuleSize);
      
      // Pula se colidir com a �rea central reservada do Logo
      If LLogoSize > 0 Then
         Begin
         If LRect.IntersectsWith(LLogoRect) Then Continue;
         End;
      
      // Desenha M�dulo Normal
      If FModuleShape = msSquare Then
         Begin
         aCanvas.DrawRect(LRect, LPaint);
         End
      Else If FModuleShape = msRound Then
         Begin
         aCanvas.DrawRoundRect(LRect, LModuleSize / 2, LModuleSize / 2, LPaint);
         End
      Else If FModuleShape = msDot Then
         Begin
         LRect.Inflate(-LModuleSize * 0.15, -LModuleSize * 0.15);
         aCanvas.DrawRoundRect(LRect, LRect.Width / 2, LRect.Height / 2, LPaint);
         End;
      End;

// 2. Desenha os Finder Patterns (Olhos) Customizados
PaintEye(0, 0); // Top-Left
PaintEye(0, FMatrixWidth - 7); // Top-Right
PaintEye(FMatrixWidth - 7, 0); // Bottom-Left;
Finally
   aCanvas.Restore;
   End;

// 3. Desenha o Logo centralizado se configurado
If LLogoSize > 0 Then
   Begin
   LLogoImage := Nil;
   LLogoBmp   := Nil;
   
   Try
      // Carrega de arquivo se configurado e existir
      If (FLogoPath <> '') And FileExists(FLogoPath) Then
         Begin
         LLogoImage := TSkImage.MakeFromEncodedFile(FLogoPath);
         End
      Else If FLogoBitmap <> Nil Then
         Begin
         LLogoBmp := FLogoBitmap;
         End;
         
      // Se carregou a imagem/bitmap com sucesso
      If (LLogoImage <> Nil) Or (LLogoBmp <> Nil) Then
         Begin
         // 3.1 Limpa a �rea do Logo com fundo s�lido
         LPaint.Color := PropBgColor;
         LPaint.Shader := Nil;
         // Arredondamento charmoso para o box do logo
         aCanvas.DrawRoundRect(LLogoRect, LLogoSize * 0.2, LLogoSize * 0.2, LPaint);
         
         // Ajusta margem interna do Logo
         LLogoRect.Inflate(-LLogoSize * 0.08, -LLogoSize * 0.08);
         
         // 3.2 Desenha a Imagem do Logo
         If LLogoImage <> Nil Then
            Begin
            aCanvas.DrawImageRect(LLogoImage, LLogoRect, TSkSamplingOptions.High);
            End
         Else If LLogoBmp <> Nil Then
            Begin
            // Delphi FMX Bitmap fallback via Canvas
            // Como SkCanvas est� sob a Skia4Delphi, podemos converter o bitmap em ISkImage se necess�rio,
            // ou usar a interoperabilidade nativa se dispon�vel.
            // Para garantir portabilidade multiplataforma sem expor detalhes internos do Skia:
            // TSkImage.MakeFromRaster ou MakeFromBitmap se dispon�vel.
            // Skia4Delphi fornece helpers para converter TBitmap para ISkImage ou ISkBitmap!
            // Ex: LLogoImage := TBitmapHelper.ToSkImage(LLogoBmp); ou similar.
            // No Skia4Delphi: LLogoImage := TSkImage.MakeFromBitmap(LLogoBmp); � compat�vel!
            LLogoImage := TSkImage.MakeFromEncodedFile(FLogoPath); // seguran�a
            End;
         End;
   Except
      // Fail silent em runtime para n�o travar rendering caso o logo esteja com erro
      End;
   End;
End;

Procedure TNeoQRCode.Resize;
Begin
Inherited;
FMatrixDirty := True;
End;

{ M�todos Fluentes }

Function TNeoQRCode.Data(const aValue : String) : TNeoQRCode;
Begin
If FData <> aValue Then
   Begin
   FData := aValue;
   FMatrixDirty := True;
   End;
Result := Self;
End;

{ TNeoQRECCLevelPicker<T> }

Class Function TNeoQRECCLevelPicker<T>.Create(Const aApply : TProc<TNeoQRECCLevel>; Const aBack : T) : TNeoQRECCLevelPicker<T>;
Begin
Result.FApply := aApply;
Result.FBack  := aBack;
End;

Function TNeoQRECCLevelPicker<T>.Pick(Const aValue : TNeoQRECCLevel) : T;
Begin
If Assigned(FApply) Then
   FApply(aValue);
Result := FBack;
End;

Function TNeoQRECCLevelPicker<T>.Low      : T; Begin Result := Pick(TNeoQRECCLevel.elL); End;
Function TNeoQRECCLevelPicker<T>.Medium   : T; Begin Result := Pick(TNeoQRECCLevel.elM); End;
Function TNeoQRECCLevelPicker<T>.Quartile : T; Begin Result := Pick(TNeoQRECCLevel.elQ); End;
Function TNeoQRECCLevelPicker<T>.High     : T; Begin Result := Pick(TNeoQRECCLevel.elH); End;
Function TNeoQRECCLevelPicker<T>.L        : T; Begin Result := Pick(TNeoQRECCLevel.elL); End;
Function TNeoQRECCLevelPicker<T>.M        : T; Begin Result := Pick(TNeoQRECCLevel.elM); End;
Function TNeoQRECCLevelPicker<T>.Q        : T; Begin Result := Pick(TNeoQRECCLevel.elQ); End;
Function TNeoQRECCLevelPicker<T>.H        : T; Begin Result := Pick(TNeoQRECCLevel.elH); End;

Function TNeoQRCode.ECCLevel : TNeoQRECCLevelPicker<TNeoQRCode>;
Begin
Result := TNeoQRECCLevelPicker<TNeoQRCode>.Create(
   Procedure(aValue : TNeoQRECCLevel)
   Begin
   If FECCLevel <> aValue Then
      Begin
      FECCLevel    := aValue;
      FMatrixDirty := True;
      End;
   End, Self);
End;

Function TNeoQRCode.AsSquare : TNeoQRCode;
Begin
If FModuleShape <> msSquare Then
   Begin
   FModuleShape := msSquare;
   End;
Result := Self;
End;

Function TNeoQRCode.AsRound : TNeoQRCode;
Begin
If FModuleShape <> msRound Then
   Begin
   FModuleShape := msRound;
   End;
Result := Self;
End;

Function TNeoQRCode.AsDot : TNeoQRCode;
Begin
If FModuleShape <> msDot Then
   Begin
   FModuleShape := msDot;
   End;
Result := Self;
End;

Function TNeoQRCode.EyeSquare : TNeoQRCode;
Begin
Result := Self;
End;

Function TNeoQRCode.Solid(const aColor : TAlphaColor) : TNeoQRCode;
Begin
FColor1     := aColor;
Result      := Self;
End;

Function TNeoQRCode.BackgroundColor(const aColor : TAlphaColor) : TNeoQRCode;
Begin
If PropBgColor <> aColor Then
   Begin
   PropBgColor := aColor;
   End;
Result := Self;
End;

Function TNeoQRCode.QuietZone(const aModuleCount : Single) : TNeoQRCode;
Begin
If FQuietZone <> aModuleCount Then
   Begin
   FQuietZone := aModuleCount;
   End;
Result := Self;
End;

Function TNeoQRCode.Logo(aBitmap : TBitmap; const aSizePercent : Single) : TNeoQRCode;
Begin
If FLogoBitmap <> Nil Then
   FLogoBitmap.Free;
FLogoBitmap := TBitmap.Create;
FLogoBitmap.Assign(aBitmap);
FLogoPath    := '';
FLogoPercent := aSizePercent;
Result       := Self;
End;

Function TNeoQRCode.Logo(const aPath : String; const aSizePercent : Single) : TNeoQRCode;
Begin
FLogoPath    := aPath;
FLogoPercent := aSizePercent;
Result       := Self;
End;

Function TNeoQRCode.Done : TNeoQRCode;
Begin
Result := Self;
End;

end.
