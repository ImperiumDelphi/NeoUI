Unit NeoUI.CoreIDE;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.UITypes,
   FMX.Types,
   FMX.Graphics,
   FMX.Dialogs,
   System.Skia,
   FMX.Skia,
   NeoUI.Interfaces,
   NeoUI.CoreIcon,
   NeoUI.CoreText;

Type
   TNeoIdeIconDefinitions = Class(TPersistent)
   Private
      FDefinitions : TNeoIconDefinitions;
      FOnChanged   : TNotifyEvent;
      Function  GetPropAngle    : Single;
      Function  GetPropColor    : TAlphaColor;
      Function  GetPropSize     : Single;
      Function  GetPropName     : String;
      Function  GetPropFlip     : TNeoFlip;
      Procedure SetPropAngle    (const aValue : Single);
      Procedure SetPropColor    (const aValue : TAlphaColor);
      Procedure SetPropSize     (const aValue : Single);
      Procedure SetPropName     (const aValue : String);
      Procedure SetPropFlip     (const aValue : TNeoFlip);
      Procedure DoChanged(aSender : TObject);
   Public
      Constructor Create (aDefinitions : TNeoIconDefinitions);
      Procedure   Assign (aSource      : TObject); Reintroduce;
      Property    OnChanged   : TNotifyEvent       Read FOnChanged   Write FOnChanged;
      Property    Definitions : TNeoIconDefinitions Read FDefinitions;
   Published
      Property PropName     : String      Read GetPropName    Write SetPropName;
      Property PropSize     : Single      Read GetPropSize    Write SetPropSize;
      Property PropFlip     : TNeoFlip     Read GetPropFlip    Write SetPropFlip;
      Property PropColor    : TAlphaColor Read GetPropColor   Write SetPropColor;
      Property PropAngle    : Single      Read GetPropAngle   Write SetPropAngle;
   End;

   TNeoIdeTextDefinitions = Class(TPersistent)
   Private
      FDefinitions : TNeoTextDefinitions;
      FOnChanged   : TNotifyEvent;
      Function  GetText         : String;
      Procedure SetText         (const aValue : String);
      Function  GetFontFamily   : String;
      Procedure SetFontFamily   (const aValue : String);
      Function  GetFontSize     : Single;
      Procedure SetFontSize     (const aValue : Single);
      Function  GetFontColor    : TAlphaColor;
      Procedure SetFontColor    (const aValue : TAlphaColor);
      Function  GetFontWeight   : TSkFontWeight;
      Procedure SetFontWeight   (const aValue : TSkFontWeight);
      Function  GetFontSlant    : TSkFontSlant;
      Procedure SetFontSlant    (const aValue : TSkFontSlant);
      Function  GetHorzAlign    : TTextAlign;
      Procedure SetHorzAlign    (const aValue : TTextAlign);
      Function  GetVertAlign    : TTextAlign;
      Procedure SetVertAlign    (const aValue : TTextAlign);
      Function  GetWordWrap     : Boolean;
      Procedure SetWordWrap     (const aValue : Boolean);
      Function  GetMaxLines     : Integer;
      Procedure SetMaxLines     (const aValue : Integer);
      Function  GetTrimming     : TTextTrimming;
      Procedure SetTrimming     (const aValue : TTextTrimming);
      Procedure DoChanged(aSender : TObject);
   Public
      Constructor Create (aDefinitions : TNeoTextDefinitions);
      Procedure   Assign (aSource      : TObject); Reintroduce;
      Property    OnChanged : TNotifyEvent Read FOnChanged Write FOnChanged;
   Public
      Property    Definitions : TNeoTextDefinitions Read FDefinitions;
   Published
      Property PropText        : String        Read GetText        Write SetText;
      Property PropFontFamily  : String        Read GetFontFamily  Write SetFontFamily;
      Property PropFontSize    : Single        Read GetFontSize    Write SetFontSize;
      Property PropFontColor   : TAlphaColor   Read GetFontColor   Write SetFontColor;
      Property PropFontWeight  : TSkFontWeight Read GetFontWeight  Write SetFontWeight;
      Property PropFontSlant   : TSkFontSlant  Read GetFontSlant   Write SetFontSlant;
      Property PropHorzAlign   : TTextAlign    Read GetHorzAlign   Write SetHorzAlign;
      Property PropVertAlign   : TTextAlign    Read GetVertAlign   Write SetVertAlign;
      Property PropWordWrap    : Boolean       Read GetWordWrap    Write SetWordWrap;
      Property PropMaxLines    : Integer       Read GetMaxLines    Write SetMaxLines;
      Property PropTrimming    : TTextTrimming Read GetTrimming    Write SetTrimming;
   End;

Implementation

{ TNeoIdeIconDefinitions }

Constructor TNeoIdeIconDefinitions.Create(aDefinitions : TNeoIconDefinitions);
Begin
Inherited Create;
FDefinitions           := aDefinitions;
FDefinitions.OnChanged := DoChanged;
End;

Procedure TNeoIdeIconDefinitions.Assign(aSource : TObject);
Begin
If (aSource Is TNeoIdeIconDefinitions) Then
   Begin
   FDefinitions.Assign(TNeoIdeIconDefinitions(aSource).FDefinitions);
   DoChanged(Self);
   End
Else If (aSource Is TNeoIconDefinitions) Then
   Begin
   FDefinitions.Assign(aSource);
   DoChanged(Self);
   End
Else
   Inherited Assign(aSource As TPersistent);
End;

Procedure TNeoIdeIconDefinitions.DoChanged(aSender : TObject);
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Function TNeoIdeIconDefinitions.GetPropAngle : Single;
Begin
Result := FDefinitions.PropAngle;
End;

Function TNeoIdeIconDefinitions.GetPropColor : TAlphaColor;
Begin
Result := FDefinitions.PropColor;
End;

Function TNeoIdeIconDefinitions.GetPropFlip : TNeoFlip;
Begin
Result := FDefinitions.PropFlip;
End;

Function TNeoIdeIconDefinitions.GetPropName : String;
Begin
Result := FDefinitions.PropName;
End;

Procedure TNeoIdeIconDefinitions.SetPropAngle(const aValue : Single);
Begin
FDefinitions.PropAngle := aValue;
End;

Procedure TNeoIdeIconDefinitions.SetPropColor(const aValue : TAlphaColor);
Begin
FDefinitions.PropColor := aValue;
End;

Procedure TNeoIdeIconDefinitions.SetPropFlip(const aValue : TNeoFlip);
Begin
FDefinitions.PropFlip := aValue;
End;

Function TNeoIdeIconDefinitions.GetPropSize : Single;
Begin
Result := FDefinitions.PropSize;
End;

Procedure TNeoIdeIconDefinitions.SetPropSize(const aValue : Single);
Begin
FDefinitions.PropSize := aValue;
End;

Procedure TNeoIdeIconDefinitions.SetPropName(const aValue : String);
Begin
FDefinitions.PropName := aValue;
End;

{ TNeoIdeTextDefinitions }

Constructor TNeoIdeTextDefinitions.Create(aDefinitions : TNeoTextDefinitions);
Begin
Inherited Create;
FDefinitions := aDefinitions;
FDefinitions.OnChanged := DoChanged;
End;

Procedure TNeoIdeTextDefinitions.Assign(aSource : TObject);
Begin
If (aSource Is TNeoIdeTextDefinitions) Then
   Begin
   FDefinitions.Assign(TNeoIdeTextDefinitions(aSource).FDefinitions);
   DoChanged(Self);
   End
Else If (aSource Is TNeoTextDefinitions) Then
   Begin
   FDefinitions.Assign(aSource);
   DoChanged(Self);
   End
Else
   Inherited Assign(aSource As TPersistent);
End;

Procedure TNeoIdeTextDefinitions.DoChanged(aSender : TObject);
Begin
If Assigned(FOnChanged) Then FOnChanged(Self);
End;

Function TNeoIdeTextDefinitions.GetFontColor : TAlphaColor;
Begin
Result := FDefinitions.PropFontColor;
End;

Function TNeoIdeTextDefinitions.GetFontFamily : String;
Begin
Result := FDefinitions.PropFontFamily;
End;

Function TNeoIdeTextDefinitions.GetFontSize : Single;
Begin
Result := FDefinitions.PropFontSize;
End;

Function TNeoIdeTextDefinitions.GetFontSlant : TSkFontSlant;
Begin
Result := FDefinitions.PropFontSlant;
End;

Function TNeoIdeTextDefinitions.GetFontWeight : TSkFontWeight;
Begin
Result := FDefinitions.PropFontWeight;
End;

Function TNeoIdeTextDefinitions.GetHorzAlign : TTextAlign;
Begin
Result := FDefinitions.PropHorzAlign;
End;

Function TNeoIdeTextDefinitions.GetMaxLines : Integer;
Begin
Result := FDefinitions.PropMaxLines;
End;

Function TNeoIdeTextDefinitions.GetText : String;
Begin
Result := FDefinitions.PropText;
End;

Function TNeoIdeTextDefinitions.GetTrimming : TTextTrimming;
Begin
Result := FDefinitions.PropTrimming;
End;

Function TNeoIdeTextDefinitions.GetVertAlign : TTextAlign;
Begin
Result := FDefinitions.PropVertAlign;
End;

Function TNeoIdeTextDefinitions.GetWordWrap : Boolean;
Begin
Result := FDefinitions.PropWordWrap;
End;

Procedure TNeoIdeTextDefinitions.SetFontColor(const aValue : TAlphaColor);
Begin
FDefinitions.PropFontColor := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetFontFamily(const aValue : String);
Begin
FDefinitions.PropFontFamily := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetFontSize(const aValue : Single);
Begin
FDefinitions.PropFontSize := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetFontSlant(const aValue : TSkFontSlant);
Begin
FDefinitions.PropFontSlant := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetFontWeight(const aValue : TSkFontWeight);
Begin
FDefinitions.PropFontWeight := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetHorzAlign(const aValue : TTextAlign);
Begin
FDefinitions.PropHorzAlign := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetMaxLines(const aValue : Integer);
Begin
FDefinitions.PropMaxLines := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetText(const aValue : String);
Begin
FDefinitions.PropText := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetTrimming(const aValue : TTextTrimming);
Begin
FDefinitions.PropTrimming := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetVertAlign(const aValue : TTextAlign);
Begin
FDefinitions.PropVertAlign := aValue; DoChanged(Self);
End;

Procedure TNeoIdeTextDefinitions.SetWordWrap(const aValue : Boolean);
Begin
FDefinitions.PropWordWrap := aValue; DoChanged(Self);
End;

End.
