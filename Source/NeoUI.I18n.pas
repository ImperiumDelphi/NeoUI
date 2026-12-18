{*******************************************************************************
  NeoUI - Framework para Desenvolvimento Mobile e Desktop em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1

  NeoUI.I18n — Motor Nativo de Internacionalização (Múltiplos Idiomas):
  - Fallback em 5 níveis: Exato (pt_pt) -> Genérico (pt_) -> Mesma língua
    (pt_br) -> Fallback global -> Texto neutro.
  - Cache O(1) por Version para custo zero no Paint 60fps + Hot-Reload
    instantâneo no próximo frame ao trocar de idioma.
  - Detecção automática do idioma do dispositivo (Android, iOS, Windows).
  - Dicionário global por chave + LoadFromJson / LoadFromJsonFile.
  - Traduções embutidas em 6 idiomas (pt-BR, pt-PT, en, es, fr, it) para
    Diálogos, MainForm, WeekStrip e DataTable.
*******************************************************************************}
Unit NeoUI.I18n;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.IOUtils,
   System.JSON,
   System.Rtti,
   System.Generics.Collections,
   NeoUI.Interfaces;

Type
   { Armazena texto neutro e/ou traduções por idioma com cache O(1) por Version }
   TNeoLocalizedText = Record
   Private
      FNeutral       : String;
      FHasNeutral    : Boolean;
      FEntries       : TNeoLangTextArray;
      FCachedVersion : Integer;
      FCachedValue   : String;
      Function ResolveForLang(Const aTarget : TNeoLang; Out aFound : Boolean) : String;
   Public
      Procedure Clear;
      Procedure SetNeutral(Const aText : String);
      Procedure SetLang(Const aLang : TNeoLang; Const aText : String);
      Procedure SetMany(Const aItems : Array Of TNeoLangText);
      Function  HasTranslations : Boolean;
      Function  IsEmpty         : Boolean;
      Function  VersionChanged  : Boolean;
      Function  Resolve         : String;
      Property  NeutralText     : String Read FNeutral;
   End;

   { Gerenciador Global de Idiomas do NeoUI }
   NeoLang = Class
   Private
      Class Var FCurrent  : TNeoLang;
      Class Var FFallback : TNeoLang;
      Class Var FVersion  : Integer;
      Class Var FDict     : TDictionary<String, TNeoLocalizedText>;
      Class Var FFormat   : TFormatSettings;
      Class Procedure EnsureInit;
      Class Procedure RegisterBuiltInTranslations;
      Class Procedure NotifyChanged;
      Class Procedure RebuildFormat;
      Class Function  NormalizeLang(Const aLang : TNeoLang) : TNeoLang;
   Public
      Class Constructor Create;
      Class Destructor  Destroy;

      { Configuração global do idioma do App }
      Class Procedure SetLanguage(Const aLang : TNeoLang); Overload;
      Class Procedure SetLanguage(Const aCode : String);   Overload;
      Class Procedure SetFallback(Const aLang : TNeoLang); Overload;
      Class Procedure SetFallback(Const aCode : String);   Overload;
      Class Procedure UseDeviceLanguage;
      Class Function  DetectDeviceLanguage : TNeoLang;

      { Leitura de estado }
      Class Function  Current  : TNeoLang;
      Class Function  Fallback : TNeoLang;
      Class Function  Version  : Integer;
      Class Function  FormatSettings : TFormatSettings;

      { Dicionário global por chave + JSON }
      Class Procedure Register(Const aKey : String; Const aItems : Array Of TNeoLangText); Overload;
      Class Procedure Register(Const aKey : String; Const aLang : TNeoLang; Const aText : String); Overload;
      Class Function  Translate(Const aKey : String; Const aDefault : String = '') : String;
      Class Function  T(Const aKey : String; Const aDefault : String = '') : String; Inline;

      // Carregamento de traduções via JSON:
      // Formato 1 (por idioma): { "pt-BR": { "btn_ok": "OK" }, "en": { "btn_ok": "OK" } }
      // Formato 2 (por chave):  { "btn_ok": { "pt-BR": "OK", "en": "OK" } }
      Class Function  LoadFromJson(Const aJsonText : String) : Integer;
      Class Function  LoadFromJsonFile(Const aFilePath : String) : Integer;
   End;

Implementation

Uses
   {$IFDEF MSWINDOWS}
   Winapi.Windows,
   {$ENDIF}
   {$IFDEF ANDROID}
   Androidapi.JNI.JavaTypes,
   Androidapi.Helpers,
   {$ENDIF}
   {$IFDEF IOS}
   iOSapi.Foundation,
   Macapi.Helpers,
   {$ENDIF}
   NeoUI.PubSub,
   NeoUI.CoreControl;

{ TNeoLocalizedText }

Procedure TNeoLocalizedText.Clear;
Begin
FNeutral       := '';
FHasNeutral    := False;
FEntries       := Nil;
FCachedVersion := -1;
FCachedValue   := '';
End;

Procedure TNeoLocalizedText.SetNeutral(Const aText : String);
Begin
FNeutral       := aText;
FHasNeutral    := True;
FCachedVersion := -1;
End;

Procedure TNeoLocalizedText.SetLang(Const aLang : TNeoLang; Const aText : String);
Var
   Li   : Integer;
   LNrm : TNeoLang;
Begin
If aLang.IsEmpty Then
   Begin
   SetNeutral(aText);
   Exit;
   End;

LNrm := NeoLang.NormalizeLang(aLang);
For Li := 0 To High(FEntries) Do
   If FEntries[Li].Lang = LNrm Then
      Begin
      FEntries[Li].Text := aText;
      FCachedVersion    := -1;
      Exit;
      End;

Li := Length(FEntries);
SetLength(FEntries, Li + 1);
FEntries[Li].Lang := LNrm;
FEntries[Li].Text := aText;
FCachedVersion    := -1;
End;

Procedure TNeoLocalizedText.SetMany(Const aItems : Array Of TNeoLangText);
Var
   Li : Integer;
Begin
For Li := Low(aItems) To High(aItems) Do
   SetLang(aItems[Li].Lang, aItems[Li].Text);
End;

Function TNeoLocalizedText.HasTranslations : Boolean;
Begin
Result := Length(FEntries) > 0;
End;

Function TNeoLocalizedText.IsEmpty : Boolean;
Begin
Result := (Not FHasNeutral) And (Length(FEntries) = 0);
End;

Function TNeoLocalizedText.VersionChanged : Boolean;
Begin
Result := (Length(FEntries) > 0) And (FCachedVersion <> NeoLang.Version);
End;

Function TNeoLocalizedText.ResolveForLang(Const aTarget : TNeoLang; Out aFound : Boolean) : String;
Var
   Li        : Integer;
   LBaseLang : String;
Begin
aFound := False;
Result := '';
If aTarget.IsEmpty Or (Length(FEntries) = 0) Then
   Exit;

{ Nível 1: Correspondência exata (idioma + região, ex.: pt-PT) }
For Li := 0 To High(FEntries) Do
   If FEntries[Li].Lang = aTarget Then
      Begin
      aFound := True;
      Exit(FEntries[Li].Text);
      End;

LBaseLang := aTarget.LanguageCode;
If LBaseLang = '' Then
   Exit;

{ Nível 2: Idioma genérico sem região (ex.: pt_) }
For Li := 0 To High(FEntries) Do
   If FEntries[Li].Lang.IsGeneric And SameText(FEntries[Li].Lang.LanguageCode, LBaseLang) Then
      Begin
      aFound := True;
      Exit(FEntries[Li].Text);
      End;

{ Nível 3: Outra região do mesmo idioma (ex.: app em pt-PT usa pt-BR se não houver pt-PT nem pt_) }
For Li := 0 To High(FEntries) Do
   If SameText(FEntries[Li].Lang.LanguageCode, LBaseLang) Then
      Begin
      aFound := True;
      Exit(FEntries[Li].Text);
      End;
End;

Function TNeoLocalizedText.Resolve : String;
Var
   LVer   : Integer;
   LFound : Boolean;
   LVal   : String;
Begin
{ Fast path: texto puramente neutro (sem traduções cadastradas) }
If Length(FEntries) = 0 Then
   Exit(FNeutral);

LVer := NeoLang.Version;
If FCachedVersion = LVer Then
   Exit(FCachedValue);

{ Níveis 1, 2 e 3: idioma atual do app }
LVal := ResolveForLang(NeoLang.Current, LFound);

{ Nível 4: idioma de fallback global do app }
If (Not LFound) And (Not NeoLang.Fallback.IsEmpty) And (NeoLang.Fallback <> NeoLang.Current) Then
   LVal := ResolveForLang(NeoLang.Fallback, LFound);

{ Nível 5: texto neutro (ou primeira tradução cadastrada) }
If Not LFound Then
   Begin
   If FHasNeutral Then
      LVal := FNeutral
   Else If Length(FEntries) > 0 Then
      LVal := FEntries[0].Text
   Else
      LVal := '';
   End;

FCachedValue   := LVal;
FCachedVersion := LVer;
Result         := LVal;
End;

{ NeoLang }

Class Constructor NeoLang.Create;
Begin
FCurrent  := pt_br;
FFallback := en_us;
FVersion  := 1;
FDict     := Nil;
EnsureInit;
End;

Class Destructor NeoLang.Destroy;
Begin
FreeAndNil(FDict);
End;

Class Function NeoLang.NormalizeLang(Const aLang : TNeoLang) : TNeoLang;
Var
   LBase, LReg : String;
Begin
LBase := aLang.LanguageCode;
LReg  := aLang.RegionCode;
If LReg <> '' Then
   Result.Code := LBase + '-' + LReg
Else
   Result.Code := LBase;
End;

Class Procedure NeoLang.EnsureInit;
Begin
If FDict <> Nil Then
   Exit;
FDict := TDictionary<String, TNeoLocalizedText>.Create;
RegisterBuiltInTranslations;
RebuildFormat;
End;

Class Procedure NeoLang.RebuildFormat;
Var
   LCode : String;
Begin
LCode := Trim(FCurrent.Code);
If LCode = '' Then
   LCode := 'pt-BR';
Try
   FFormat := TFormatSettings.Create(LCode);
Except
   FFormat := TFormatSettings.Create('pt-BR');
   End;
End;

Class Procedure NeoLang.NotifyChanged;
Begin
Inc(FVersion);
RebuildFormat;
TNeoMessageBus.Current.Publish('LANGUAGE_CHANGED', TValue.From<String>(FCurrent.Code));
End;

Class Procedure NeoLang.SetLanguage(Const aLang : TNeoLang);
Var
   LNrm : TNeoLang;
Begin
EnsureInit;
LNrm := NormalizeLang(aLang);
If LNrm.IsEmpty Or (LNrm = FCurrent) Then
   Exit;
FCurrent := LNrm;
NotifyChanged;
End;

Class Procedure NeoLang.SetLanguage(Const aCode : String);
Begin
SetLanguage(NeoLangCustom(aCode));
End;

Class Procedure NeoLang.SetFallback(Const aLang : TNeoLang);
Var
   LNrm : TNeoLang;
Begin
EnsureInit;
LNrm := NormalizeLang(aLang);
If LNrm = FFallback Then
   Exit;
FFallback := LNrm;
NotifyChanged;
End;

Class Procedure NeoLang.SetFallback(Const aCode : String);
Begin
SetFallback(NeoLangCustom(aCode));
End;

Class Function NeoLang.DetectDeviceLanguage : TNeoLang;
{$IFDEF MSWINDOWS}
Var
   LBuf : Array[0..LOCALE_NAME_MAX_LENGTH - 1] Of Char;
{$ENDIF}
{$IFDEF ANDROID}
Var
   LLoc : JLocale;
   LLng, LCnt : String;
{$ENDIF}
{$IFDEF IOS}
Var
   LArr : NSArray;
   LStr : NSString;
{$ENDIF}
Begin
Result := pt_br;
{$IFDEF MSWINDOWS}
FillChar(LBuf, SizeOf(LBuf), 0);
If GetUserDefaultLocaleName(@LBuf[0], LOCALE_NAME_MAX_LENGTH) > 0 Then
   Result := NormalizeLang(NeoLangCustom(String(LBuf)));
{$ENDIF}
{$IFDEF ANDROID}
Try
   LLoc := TJLocale.JavaClass.getDefault;
   If LLoc <> Nil Then
      Begin
      LLng := JStringToString(LLoc.getLanguage);
      LCnt := JStringToString(LLoc.getCountry);
      If LCnt <> '' Then
         Result := NormalizeLang(NeoLangCustom(LLng + '-' + LCnt))
      Else If LLng <> '' Then
         Result := NormalizeLang(NeoLangCustom(LLng));
      End;
Except
   End;
{$ENDIF}
{$IFDEF IOS}
Try
   LArr := TNSLocale.OCClass.preferredLanguages;
   If (LArr <> Nil) And (LArr.count > 0) Then
      Begin
      LStr := TNSString.Wrap(LArr.objectAtIndex(0));
      Result := NormalizeLang(NeoLangCustom(NSStrToStr(LStr)));
      End;
Except
   End;
{$ENDIF}
End;

Class Procedure NeoLang.UseDeviceLanguage;
Begin
SetLanguage(DetectDeviceLanguage);
End;

Class Function NeoLang.Current : TNeoLang;
Begin
Result := FCurrent;
End;

Class Function NeoLang.Fallback : TNeoLang;
Begin
Result := FFallback;
End;

Class Function NeoLang.Version : Integer;
Begin
Result := FVersion;
End;

Class Function NeoLang.FormatSettings : TFormatSettings;
Begin
EnsureInit;
Result := FFormat;
End;

Class Procedure NeoLang.Register(Const aKey : String; Const aItems : Array Of TNeoLangText);
Var
   LLoc : TNeoLocalizedText;
   LK   : String;
Begin
EnsureInit;
LK := LowerCase(Trim(aKey));
If LK = '' Then Exit;
If Not FDict.TryGetValue(LK, LLoc) Then
   LLoc.Clear;
LLoc.SetMany(aItems);
FDict.AddOrSetValue(LK, LLoc);
End;

Class Procedure NeoLang.Register(Const aKey : String; Const aLang : TNeoLang; Const aText : String);
Var
   LLoc : TNeoLocalizedText;
   LK   : String;
Begin
EnsureInit;
LK := LowerCase(Trim(aKey));
If LK = '' Then Exit;
If Not FDict.TryGetValue(LK, LLoc) Then
   LLoc.Clear;
LLoc.SetLang(aLang, aText);
FDict.AddOrSetValue(LK, LLoc);
End;

Class Function NeoLang.Translate(Const aKey : String; Const aDefault : String) : String;
Var
   LLoc : TNeoLocalizedText;
   LK   : String;
Begin
EnsureInit;
LK := LowerCase(Trim(aKey));
If FDict.TryGetValue(LK, LLoc) Then
   Begin
   Result := LLoc.Resolve;
   If Result <> '' Then
      Exit;
   End;
If aDefault <> '' Then
   Result := aDefault
Else
   Result := aKey;
End;

Class Function NeoLang.T(Const aKey : String; Const aDefault : String) : String;
Begin
Result := Translate(aKey, aDefault);
End;

Class Function NeoLang.LoadFromJson(Const aJsonText : String) : Integer;
Var
   LRoot  : TJSONObject;
   LPair  : TJSONPair;
   LSub   : TJSONObject;
   LSPair : TJSONPair;
   LKey   : String;
   LSKey  : String;
   LIsLangTop : Boolean;
Begin
EnsureInit;
Result := 0;
If Trim(aJsonText) = '' Then Exit;
LRoot := TJSONObject.ParseJSONValue(aJsonText) As TJSONObject;
If LRoot = Nil Then Exit;
Try
   For LPair In LRoot Do
      Begin
      If Not (LPair.JsonValue Is TJSONObject) Then Continue;
      LKey := Trim(LPair.JsonString.Value);
      LSub := TJSONObject(LPair.JsonValue);
      { Detecta se a chave externa é um código de idioma (2 chars ou xx-YY) }
      LIsLangTop := (Length(LKey) = 2) Or
                    ((Length(LKey) = 5) And ((LKey[3] = '-') Or (LKey[3] = '_')));
      For LSPair In LSub Do
         Begin
         LSKey := Trim(LSPair.JsonString.Value);
         If LIsLangTop Then
            Register(LSKey, NeoLangCustom(LKey), LSPair.JsonValue.Value)
         Else
            Register(LKey, NeoLangCustom(LSKey), LSPair.JsonValue.Value);
         Inc(Result);
         End;
      End;
Finally
   LRoot.Free;
   End;
If Result > 0 Then
   NotifyChanged;
End;

Class Function NeoLang.LoadFromJsonFile(Const aFilePath : String) : Integer;
Begin
Result := 0;
If Not TFile.Exists(aFilePath) Then
   Exit;
Result := LoadFromJson(TFile.ReadAllText(aFilePath, TEncoding.UTF8));
End;

Class Procedure NeoLang.RegisterBuiltInTranslations;
Begin
{ Diálogos padrão (pt-BR, pt-PT, en, es, fr, it) }
Register('dlg.ok', [
   L(pt_, 'OK'), L(en_, 'OK'), L(es_, 'Aceptar'), L(fr_, 'OK'), L(it_, 'OK')]);
Register('dlg.cancel', [
   L(pt_, 'Cancelar'), L(en_, 'Cancel'), L(es_, 'Cancelar'), L(fr_, 'Annuler'), L(it_, 'Annulla')]);
Register('dlg.confirm', [
   L(pt_, 'Confirmar'), L(en_, 'Confirm'), L(es_, 'Confirmar'), L(fr_, 'Confirmer'), L(it_, 'Conferma')]);
Register('dlg.yes', [
   L(pt_, 'Sim'), L(en_, 'Yes'), L(es_, 'Sí'), L(fr_, 'Oui'), L(it_, 'Sì')]);
Register('dlg.no', [
   L(pt_, 'Não'), L(en_, 'No'), L(es_, 'No'), L(fr_, 'Non'), L(it_, 'No')]);
Register('dlg.close', [
   L(pt_, 'Fechar'), L(en_, 'Close'), L(es_, 'Cerrar'), L(fr_, 'Fermer'), L(it_, 'Chiudi')]);
Register('dlg.info', [
   L(pt_br, 'Informação'), L(pt_pt, 'Informação'), L(en_, 'Information'),
   L(es_, 'Información'), L(fr_, 'Information'), L(it_, 'Informazione')]);
Register('dlg.warning', [
   L(pt_, 'Atenção'), L(en_, 'Warning'), L(es_, 'Atención'), L(fr_, 'Attention'), L(it_, 'Attenzione')]);
Register('dlg.success', [
   L(pt_, 'Sucesso'), L(en_, 'Success'), L(es_, 'Éxito'), L(fr_, 'Succès'), L(it_, 'Successo')]);
Register('dlg.error', [
   L(pt_, 'Erro'), L(en_, 'Error'), L(es_, 'Error'), L(fr_, 'Erreur'), L(it_, 'Errore')]);

{ MainForm — Saída na Raiz }
Register('app.exit.title', [
   L(pt_, 'Sair'), L(en_, 'Exit'), L(es_, 'Salir'), L(fr_, 'Quitter'), L(it_, 'Esci')]);
Register('app.exit.confirm', [
   L(pt_br, 'Deseja sair do aplicativo?'),
   L(pt_pt, 'Deseja sair da aplicação?'),
   L(en_,   'Do you want to exit the app?'),
   L(es_,   '¿Desea salir de la aplicación?'),
   L(fr_,   'Voulez-vous quitter l''application ?'),
   L(it_,   'Vuoi uscire dall''applicazione?')]);
Register('app.exit.double_tap', [
   L(pt_br, 'Pressione voltar novamente para sair'),
   L(pt_pt, 'Prima voltar novamente para sair'),
   L(en_,   'Press back again to exit'),
   L(es_,   'Pulse atrás nuevamente para salir'),
   L(fr_,   'Appuyez à nouveau sur retour pour quitter'),
   L(it_,   'Premi ancora indietro per uscire')]);

{ DataTable }
Register('datatable.columns', [
   L(pt_, 'Personalizar Colunas'), L(en_, 'Customize Columns'), L(es_, 'Personalizar Columnas'),
   L(fr_, 'Personnaliser les colonnes'), L(it_, 'Personalizza colonne')]);
Register('datatable.apply', [
   L(pt_, 'Aplicar alteração'), L(en_, 'Apply changes'), L(es_, 'Aplicar cambios'),
   L(fr_, 'Appliquer'), L(it_, 'Applica')]);

{ Dias da semana (WeekStrip / DatePickers — 1=Domingo .. 7=Sábado) }
Register('dow.1', [L(pt_, 'Dom'), L(en_, 'Sun'), L(es_, 'Dom'), L(fr_, 'Dim'), L(it_, 'Dom')]);
Register('dow.2', [L(pt_, 'Seg'), L(en_, 'Mon'), L(es_, 'Lun'), L(fr_, 'Lun'), L(it_, 'Lun')]);
Register('dow.3', [L(pt_, 'Ter'), L(en_, 'Tue'), L(es_, 'Mar'), L(fr_, 'Mar'), L(it_, 'Mar')]);
Register('dow.4', [L(pt_, 'Qua'), L(en_, 'Wed'), L(es_, 'Mié'), L(fr_, 'Mer'), L(it_, 'Mer')]);
Register('dow.5', [L(pt_, 'Qui'), L(en_, 'Thu'), L(es_, 'Jue'), L(fr_, 'Jeu'), L(it_, 'Gio')]);
Register('dow.6', [L(pt_, 'Sex'), L(en_, 'Fri'), L(es_, 'Vie'), L(fr_, 'Ven'), L(it_, 'Ven')]);
Register('dow.7', [L(pt_, 'Sáb'), L(en_, 'Sat'), L(es_, 'Sáb'), L(fr_, 'Sam'), L(it_, 'Sab')]);
End;

End.
