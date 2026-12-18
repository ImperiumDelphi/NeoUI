Unit uFramePokedex;

{ Vitrine do Widget.DataCardList em 2 colunas consumindo a API aberta PokéAPI:
  - Grade em 2 colunas (Template.Columns(2)) com paginação infinita (PullBottom)
  - Fundo de cada card em gradiente radial pastel centralizado atrás da imagem do Pokémon
  - Pílulas coloridas por tipo real (grass, poison, fire, water, etc.) à esquerda + arte oficial PNG à direita
  - Busca em tempo real (nome, número ou tipo)
  - PopUp de detalhes com imagem transparente sobre o gradiente pastel e atributos em Charts.ProgressGrid }

Interface

Uses
   System.UITypes,
   System.Generics.Collections,
   NeoUI.FrameBase,
   NeoUI.Interfaces,
   NeoUI.DataCard;

Type
   TPokemonCacheItem = Record
      Id       : Integer;
      Name     : String;
      Type1    : String;
      Type2    : String;
      HeightM  : Double;
      WeightKg : Double;
      BaseExp  : Integer;
      StatName : TArray<String>;
      StatVal  : TArray<Double>;
   End;

   TFramePokedex = Class(TNeoFrameBase)
   Private
      FOffset      : Integer;
      FLoadingPage : Boolean;
      FActive      : Boolean;
      FCache       : TDictionary<Integer, TPokemonCacheItem>;
      Class Procedure GetPastelColors(Const aPokemonId : Integer; Out aCenter, aOuter : TAlphaColor); Static;
      Class Function  PokemonTypeColor(Const aTypeName : String) : TAlphaColor; Static;
      Class Function  CapitalizeName(Const aRaw : String) : String; Static;
      Class Function  ExtractPokemonId(Const aUrl : String; Const aFallback : Integer) : Integer; Static;
      Class Function  FetchPokemonDetailSync(Const aId : Integer; Const aFallbackName : String) : TPokemonCacheItem; Static;
      Procedure ApplyCardStyle(aCard : TNeoDataCard);
      Procedure LoadNextPage(Const aReset : Boolean = False);
      Procedure ReloadPokedex;
      Procedure OpenPokemonDetail(Const aItem : TNeoDataItemRecord);
   Protected
      Procedure DoShow; Override;
      Procedure DoHide; Override;
   Public
      Constructor Create; Override;
      Destructor  Destroy; Override;
   End;

Implementation

Uses
   System.SysUtils,
   System.StrUtils,
   System.Classes,
   System.SyncObjs,
   System.Math,
   System.JSON,
   System.Net.HttpClient,
   FMX.Types,
   NeoUI.Threads,
   NeoUI.Core,
   NeoUI.CoreControl,
   NeoUI.Theme,
   NeoUI.Layouts,
   NeoUI.Text,
   NeoUI.Buttons,
   NeoUI.Edit,
   NeoUI.Image,
   NeoUI.WaitWidget,
   NeoUI.DataCardList,
   NeoUI.Chart.ProgressGrid,
   NeoUI.Charts,
   NeoUI.Widget,
   NeoUI.Dialogs,
   NeoUI.FrameManager;

Const
   C_PAGE_SIZE    = 16;
   C_THREAD_GROUP = 'PokedexAPI';
   C_API_LIST     = 'https://pokeapi.co/api/v2/pokemon?limit=%d&offset=%d';
   C_API_ITEM  = 'https://pokeapi.co/api/v2/pokemon/%d';
   C_ART_URL   = 'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/official-artwork/%d.png';

Class Procedure TFramePokedex.GetPastelColors(Const aPokemonId : Integer; Out aCenter, aOuter : TAlphaColor);
Type
   TPastelPair = Record
      Center : TAlphaColor;
      Outer  : TAlphaColor;
   End;
Const
   C_PASTELS : Array[0..11] Of TPastelPair = (
      (Center: $FFAEEFD2; Outer: $FFF2FCF7),  { Mint }
      (Center: $FFFFCBA8; Outer: $FFFFF7F1),  { Peach }
      (Center: $FFB2DFFF; Outer: $FFF2F9FF),  { Sky }
      (Center: $FFD9C2FF; Outer: $FFF8F4FF),  { Lavender }
      (Center: $FFFFEB9E; Outer: $FFFFFCF0),  { Butter }
      (Center: $FFFFBED6; Outer: $FFFFF4F8),  { Rose }
      (Center: $FFAEEEEE; Outer: $FFF2FCFC),  { Aqua }
      (Center: $FFFFD8A8; Outer: $FFFFF8F0),  { Apricot }
      (Center: $FFE2C6FF; Outer: $FFFAF4FF),  { Lilac }
      (Center: $FFC4E8B6; Outer: $FFF5FBF2),  { Sage }
      (Center: $FFFFC4C0; Outer: $FFFFF5F4),  { Blush }
      (Center: $FFC2D0FF; Outer: $FFF3F6FF)   { Periwinkle }
   );
Var
   LIdx : Integer;
Begin
LIdx := Abs(aPokemonId * 7 + 3) Mod Length(C_PASTELS);
If NeoTheme.Mode = TNeoThemeMode.tmDark Then
   Begin
   aCenter := TNeoColors.Blend(C_PASTELS[LIdx].Center, $FF1E2430, 0.55);
   aOuter  := $FF1B202B;
   End
Else
   Begin
   aCenter := C_PASTELS[LIdx].Center;
   aOuter  := C_PASTELS[LIdx].Outer;
   End;
End;

Class Function TFramePokedex.PokemonTypeColor(Const aTypeName : String) : TAlphaColor;
Var
   LT : String;
Begin
LT := LowerCase(Trim(aTypeName));
If LT = 'grass'         Then Exit($FF5DB854);
If LT = 'poison'        Then Exit($FFA44EC7);
If LT = 'fire'          Then Exit($FFEC7C38);
If LT = 'water'         Then Exit($FF4A90DA);
If LT = 'bug'           Then Exit($FF8CB230);
If LT = 'flying'        Then Exit($FF748FC9);
If LT = 'normal'        Then Exit($FF959AA6);
If LT = 'electric'      Then Exit($FFD9B21E);
If LT = 'ground'        Then Exit($FFD47844);
If LT = 'fairy'         Then Exit($FFE66BBF);
If LT = 'fighting'      Then Exit($FFCE4363);
If LT = 'psychic'       Then Exit($FFE85D75);
If LT = 'rock'          Then Exit($FFB5A370);
If LT = 'ghost'         Then Exit($FF5E6AAE);
If LT = 'ice'           Then Exit($FF4DBCC0);
If LT = 'dragon'        Then Exit($FF286AC2);
If LT = 'steel'         Then Exit($FF4C809B);
If LT = 'dark'          Then Exit($FF585764);
Result := $FF64748B;
End;

Class Function TFramePokedex.CapitalizeName(Const aRaw : String) : String;
Var
   LS : String;
Begin
LS := Trim(aRaw).Replace('-', ' ');
If LS = '' Then
   Exit('');
Result := UpperCase(LS.Chars[0]) + LS.Substring(1);
End;

Class Function TFramePokedex.ExtractPokemonId(Const aUrl : String; Const aFallback : Integer) : Integer;
Var
   LParts : TArray<String>;
   Li     : Integer;
Begin
LParts := aUrl.Split(['/']);
For Li := High(LParts) DownTo 0 Do
   If TryStrToInt(LParts[Li], Result) And (Result > 0) Then
      Exit;
Result := aFallback;
End;

Class Function TFramePokedex.FetchPokemonDetailSync(Const aId : Integer; Const aFallbackName : String) : TPokemonCacheItem;
Var
   LHttp  : THTTPClient;
   LResp  : IHTTPResponse;
   LRoot  : TJSONObject;
   LTypes : TJSONArray;
   LStats : TJSONArray;
   Li     : Integer;
   LObj   : TJSONObject;
   LSub   : TJSONObject;
   LSName : String;
Begin
Result          := Default(TPokemonCacheItem);
Result.Id       := aId;
Result.Name     := aFallbackName;
Result.Type1    := 'normal';
Result.Type2    := '';
LHttp := THTTPClient.Create;
Try
   LHttp.ConnectionTimeout := 8000;
   LHttp.ResponseTimeout   := 10000;
   Try
      LResp := LHttp.Get(Format(C_API_ITEM, [aId]));
      If LResp.StatusCode = 200 Then
         Begin
         LRoot := TJSONObject.ParseJSONValue(LResp.ContentAsString(TEncoding.UTF8)) As TJSONObject;
         If LRoot <> Nil Then
            Try
               Result.HeightM  := LRoot.GetValue<Integer>('height', 0) / 10.0;
               Result.WeightKg := LRoot.GetValue<Integer>('weight', 0) / 10.0;
               Result.BaseExp  := LRoot.GetValue<Integer>('base_experience', 0);

               LTypes := LRoot.GetValue<TJSONArray>('types');
               If LTypes <> Nil Then
                  Begin
                  Result.Type1 := '';
                  Result.Type2 := '';
                  For Li := 0 To Min(1, LTypes.Count - 1) Do
                     Begin
                     LObj := LTypes.Items[Li] As TJSONObject;
                     LSub := LObj.GetValue<TJSONObject>('type');
                     If LSub <> Nil Then
                        Begin
                        If Li = 0 Then
                           Result.Type1 := LowerCase(LSub.GetValue<String>('name'))
                        Else
                           Result.Type2 := LowerCase(LSub.GetValue<String>('name'));
                        End;
                     End;
                  End;

               LStats := LRoot.GetValue<TJSONArray>('stats');
               If LStats <> Nil Then
                  Begin
                  SetLength(Result.StatName, LStats.Count);
                  SetLength(Result.StatVal, LStats.Count);
                  For Li := 0 To LStats.Count - 1 Do
                     Begin
                     LObj   := LStats.Items[Li] As TJSONObject;
                     LSub   := LObj.GetValue<TJSONObject>('stat');
                     LSName := LSub.GetValue<String>('name');
                     If LSName = 'hp' Then LSName := 'HP'
                     Else If LSName = 'attack' Then LSName := 'Ataque'
                     Else If LSName = 'defense' Then LSName := 'Defesa'
                     Else If LSName = 'special-attack' Then LSName := 'Atq. Especial'
                     Else If LSName = 'special-defense' Then LSName := 'Def. Especial'
                     Else If LSName = 'speed' Then LSName := 'Velocidade'
                     Else LSName := CapitalizeName(LSName);
                     Result.StatName[Li] := LSName;
                     Result.StatVal[Li]  := Min(100.0, (LObj.GetValue<Integer>('base_stat', 0) / 180.0) * 100.0);
                     End;
                  End;
            Finally
               LRoot.Free;
               End;
         End;
   Except
      End;
Finally
   LHttp.Free;
   End;
End;

Constructor TFramePokedex.Create;
Begin
Inherited Create;
UseTheme(True);
Role.Main;
Background.Radius(0).BorderNone.Done;
TitleBar.Visible(False).Done;

FOffset      := 0;
FLoadingPage := False;
FActive      := False;
FCache       := TDictionary<Integer, TPokemonCacheItem>.Create;

Children([
   { Barra superior }
   Widget.Layout.Simple
      .Role.Primary
      .Align.Top
      .Height(54)
      .Children([
         Widget.IconButton
            .Icon.Name('ArrowLeft').Size(0.55).Done
            .ClickClose('Pokedex')
            .Align.Left
            .Width(46)
            .Margins(6, 4, 2, 4),
         Widget.Text('PokedexTitleTxt')
            .Text.Font.Size(15).Weight.Bold.Done.Done
            .Caption('Pokédex · 2 Colunas')
            .Align.Client
            .Margins(6, 15, 6, 8),
         Widget.IconButton
            .Icon.Name('Refresh').Size(0.48).Done
            .OnClick(ReloadPokedex)
            .Role.Accent
            .Align.Right
            .Width(44)
            .Margins(4, 6, 8, 6)
      ]),

   { Busca em tempo real }
   Widget.Edit('PokedexSearch')
      .TextPrompt('Filtrar por nome, # ou tipo (ex: fire, grass)...')
      .Prompt.Inner
      .OnChange(Procedure(aSender : TObject)
         Begin
         Widget.DataCardList('PokedexList').Search(Widget.Edit('PokedexSearch').PropText);
         End)
      .Align.Top
      .Height(46)
      .Margins(12, 8, 12, 4),

   { Grade em 2 colunas virtualizada (fundo transparente integrado ao frame) }
   Widget.DataCardList('PokedexList')
      .ItemHeight(124)
      .Spacing(10)
      .TopMargin(6)
      .BottomMargin(18)
      .PullTop(True)
      .PullBottom(True)
      .PullBottomInertial
      .SelectionNone
      .OnPullTop(Procedure(aList : TNeoDataCardList)
         Begin
         ReloadPokedex;
         End)
      .OnPullBottom(Procedure(aList : TNeoDataCardList)
         Begin
         LoadNextPage(False);
         End)
      .OnCardClick(Procedure(aItem : TNeoDataItemRecord)
         Begin
         OpenPokemonDetail(aItem);
         End)
      .UseThemeBackground(False)
      .UseThemeBorder(False)
      .UseThemeShadows(False)
      .Bg(TAlphaColors.Null)
      .Background.Radius(0).BorderNone.Done
      .Align.Client
      .Margins(12, 2, 12, 12),

   { Indicador Widget.Wait flutuante durante requisições HTTP }
   Widget.Panel('PokedexWaitCard')
      .Role.Primary
      .Background.Radius(18).Done
      .Align.Center
      .Width(210)
      .Height(112)
      .Visible(False)
      .Children([
         Widget.Wait('PokedexWait')
            .WaitType.DualRing
            .Align.Top
            .Size(44, 44)
            .Margins(83, 18, 83, 6),
         Widget.Text('PokedexWaitLabel')
            .Text.Font.Size(12.5).Weight.SemiBold.Done.Align.HorizontalCenter.Done
            .Caption('Carregando Pokédex...')
            .Align.Top
            .Height(24)
            .Margins(10, 0, 10, 10)
      ])
]);

{ Template em 2 colunas inspirado no layout clássico de Pokédex:
  - Topo: Nome (esquerda) + #ID (direita)
  - Baixo esquerda: pílulas coloridas dos tipos
  - Baixo direita: arte oficial PNG sobre o centro do gradiente radial pastel }
Widget.DataCardList('PokedexList').Template('')
   .Columns(2)
   .Background.Radius(16).Done
   .OnCalculate(Procedure(aCard : TNeoDataCard)
      Begin
      ApplyCardStyle(aCard);
      End)
   .AddFieldGroup('topo')
      .Align.Top.Height(30).Margins(10, 8, 10, 0)
      .AddFieldText('nome')
         .FontSize(14.5).Weight.Bold.HorzAlignLeading.VertAlignCenter
         .Align.Client
         .DoneGroup
      .AddFieldText('numero')
         .FontSize(11).Weight.Bold.HorzAlignTrailing.VertAlignCenter
         .Align.Right.Width(36)
         .DoneGroup
      .Done
   .AddFieldGroup('corpo')
      .Align.Client.Margins(10, 2, 6, 8)
      .AddFieldGroup('pilulas')
         .Align.Left.Width(68)
         .AddFieldText('tipo1')
            .Background.Radius(11).Done
            .FontSize(10).Weight.Bold.FontColor(TAlphaColors.White)
            .HorzAlign.Center.VertAlign.Center
            .Align.Top.Height(22).Margins(0, 8, 0, 5)
            .DoneGroup
         .AddFieldText('tipo2')
            .Background.Radius(11).Done
            .FontSize(10).Weight.Bold.FontColor(TAlphaColors.White)
            .HorzAlign.Center.VertAlign.Center
            .Align.Top.Height(22).Margins(0, 0, 0, 0)
            .DoneGroup
         .DoneGroup
      .AddFieldImage('foto')
         .ScaleFit
         .Align.Client.Margins(2, 0, 2, 0)
         .DoneGroup
      .Done;
End;

Destructor TFramePokedex.Destroy;
Begin
FActive := False;
FreeAndNil(FCache);
Inherited Destroy;
End;

Procedure TFramePokedex.ApplyCardStyle(aCard : TNeoDataCard);
Var
   LC1   : TAlphaColor;
   LC2   : TAlphaColor;
   LT1   : String;
   LT2   : String;
   LTxt1 : TNeoDataCardFieldText;
   LTxt2 : TNeoDataCardFieldText;
Begin
GetPastelColors(aCard.PropItemContext.TagInteger, LC1, LC2);
{ Centro do gradiente radial posicionado atrás da imagem do Pokémon (direita inferior) }
aCard.RadialGradient(LC1, LC2, 0.75, 0.65);

LT1 := '';
LT2 := '';
If Length(aCard.PropItemContext.Values) >= 4 Then
   Begin
   LT1 := aCard.PropItemContext.Values[2];
   LT2 := aCard.PropItemContext.Values[3];
   End;

LTxt1 := aCard.Field('tipo1') As TNeoDataCardFieldText;
If LTxt1 <> Nil Then
   Begin
   LTxt1.Visible(LT1 <> '');
   If LT1 <> '' Then
      LTxt1.Background.Color(PokemonTypeColor(LT1)).Done;
   End;

LTxt2 := aCard.Field('tipo2') As TNeoDataCardFieldText;
If LTxt2 <> Nil Then
   Begin
   LTxt2.Visible(LT2 <> '');
   If LT2 <> '' Then
      LTxt2.Background.Color(PokemonTypeColor(LT2)).Done;
   End;
End;

Procedure TFramePokedex.ReloadPokedex;
Begin
Widget.Edit('PokedexSearch').Text('');
Widget.DataCardList('PokedexList').Search('');
LoadNextPage(True);
End;

Procedure TFramePokedex.LoadNextPage(Const aReset : Boolean);
Var
   LReqOffset : Integer;
Begin
If FLoadingPage Then
   Exit;
FLoadingPage := True;
If aReset Then
   Begin
   FOffset := 0;
   FCache.Clear;
   Widget.DataCardList('PokedexList').Clear;
   End;
LReqOffset := FOffset;
Widget.Text('PokedexWaitLabel').Caption(
   IfThen(LReqOffset = 0, 'Carregando Pokédex...', 'Carregando mais Pokémons...'));
Widget.Panel('PokedexWaitCard').Visible(True);
Widget.Wait('PokedexWait').Start;
Widget.DataCardList('PokedexList').Loading(True);

TNeoThreads.RegisterGroup(C_THREAD_GROUP, 4);
TNeoThreads.AddTask(C_THREAD_GROUP, 'PokedexList_' + IntToStr(LReqOffset), Procedure
   Var
      LHttp      : THTTPClient;
      LResp      : IHTTPResponse;
      LRoot      : TJSONObject;
      LArr       : TJSONArray;
      Li         : Integer;
      LObj       : TJSONObject;
      LNames     : TArray<String>;
      LIds       : TArray<Integer>;
      LItems     : TArray<TPokemonCacheItem>;
      LErrMsg    : String;
      LRemaining : Integer;
      LCount     : Integer;
      LFinishUI  : TProc;
      LQueueItem : TProc<Integer, Integer, String>;
   Begin
   LErrMsg := '';
   LHttp   := THTTPClient.Create;
   Try
      LHttp.ConnectionTimeout := 10000;
      LHttp.ResponseTimeout   := 12000;
      Try
         LResp := LHttp.Get(Format(C_API_LIST, [C_PAGE_SIZE, LReqOffset]));
         If LResp.StatusCode = 200 Then
            Begin
            LRoot := TJSONObject.ParseJSONValue(LResp.ContentAsString(TEncoding.UTF8)) As TJSONObject;
            If LRoot <> Nil Then
               Try
                  LArr := LRoot.GetValue<TJSONArray>('results');
                  If LArr <> Nil Then
                     Begin
                     SetLength(LNames, LArr.Count);
                     SetLength(LIds, LArr.Count);
                     For Li := 0 To LArr.Count - 1 Do
                        Begin
                        LObj       := LArr.Items[Li] As TJSONObject;
                        LNames[Li] := CapitalizeName(LObj.GetValue<String>('name'));
                        LIds[Li]   := ExtractPokemonId(LObj.GetValue<String>('url'), LReqOffset + Li + 1);
                        End;
                     End;
               Finally
                  LRoot.Free;
                  End;
            End
         Else
            LErrMsg := Format('Erro HTTP %d ao consultar PokéAPI.', [LResp.StatusCode]);
      Except
         On E : Exception Do
            LErrMsg := 'Sem conexão com a PokéAPI: ' + E.Message;
         End;
   Finally
      LHttp.Free;
      End;

   LFinishUI := Procedure
      Begin
      TThread.Queue(Nil, TThreadProcedure(Procedure
         Var
            Lk    : Integer;
            LDet  : TPokemonCacheItem;
            LList : TNeoDataCardList;
         Begin
         If Not FActive Then
            Exit;
         FLoadingPage := False;
         Widget.Wait('PokedexWait').Stop;
         Widget.Panel('PokedexWaitCard').Visible(False);
         LList := Widget.DataCardList('PokedexList');
         LList.Loading(False).StopPull;

         If LErrMsg <> '' Then
            Begin
            Widget.Text('PokedexTitleTxt').Caption('Pokédex · Offline');
            Dialogs.Warning.Text(LErrMsg).Show;
            Exit;
            End;

         LList.BeginUpdate;
         Try
            For Lk := 0 To High(LItems) Do
               Begin
               LDet := LItems[Lk];
               FCache.AddOrSetValue(LDet.Id, LDet);
               LList.AddData([
                  LDet.Name,
                  Format('#%d', [LDet.Id]),
                  LDet.Type1,
                  LDet.Type2,
                  Format(C_ART_URL, [LDet.Id])
               ]).TagInteger(LDet.Id);
               End;
         Finally
            LList.EndUpdate;
            End;

         FOffset := LReqOffset + Length(LItems);
         Widget.Text('PokedexTitleTxt').Caption(Format('Pokédex · %d carregados', [LList.Count]));
         End));
      End;

   LCount := Length(LIds);
   If (LErrMsg <> '') Or (LCount = 0) Then
      Begin
      LFinishUI();
      Exit;
      End;

   { Busca detalhes/tipos usando exclusivamente o pool TNeoThreads (grupo limitado a 4) }
   SetLength(LItems, LCount);
   LRemaining := LCount;
   LQueueItem := Procedure(aIdx, aId : Integer; aName : String)
      Begin
      TNeoThreads.AddTask(C_THREAD_GROUP, Format('PokedexItem_%d', [aId]), Procedure
         Begin
         LItems[aIdx] := FetchPokemonDetailSync(aId, aName);
         If TInterlocked.Decrement(LRemaining) = 0 Then
            LFinishUI();
         End);
      End;
   For Li := 0 To LCount - 1 Do
      LQueueItem(Li, LIds[Li], LNames[Li]);
   End);
End;

Procedure TFramePokedex.OpenPokemonDetail(Const aItem : TNeoDataItemRecord);
Var
   LId      : Integer;
   LDet     : TPokemonCacheItem;
   LHasDet  : Boolean;
   LName    : String;
   LImgUrl  : String;
   LC1      : TAlphaColor;
   LC2      : TAlphaColor;
   LGlassBg : TAlphaColor;
   LGlassBd : TAlphaColor;
   LTypeStr : String;
   Lk       : Integer;
Begin
LId := aItem.TagInteger;
If LId <= 0 Then
   Exit;

LHasDet := FCache.TryGetValue(LId, LDet);
If LHasDet Then
   LName := LDet.Name
Else If Length(aItem.Values) >= 1 Then
   LName := aItem.Values[0]
Else
   LName := Format('Pokémon #%d', [LId]);

LImgUrl := Format(C_ART_URL, [LId]);
GetPastelColors(LId, LC1, LC2);
If NeoTheme.Mode = TNeoThemeMode.tmDark Then
   Begin
   LGlassBg := $941B202B;
   LGlassBd := $44FFFFFF;
   End
Else
   Begin
   LGlassBg := $8CFFFFFF;
   LGlassBd := $AAFFFFFF;
   End;

LTypeStr := CapitalizeName(LDet.Type1);
If LDet.Type2 <> '' Then
   LTypeStr := LTypeStr + ' · ' + CapitalizeName(LDet.Type2);

{ PopUp efêmero centralizado com Fade, gradiente pastel em todo o painel e container branco translúcido }
Dialogs.PopUp('PokedexDetailPop')
   .Presentation
      .Center
      .Fade
      .DimmerColor(TAlphaColors.Black, 0.52)
      .DimmerFade(True)
      .Radius(22)
      .BorderWidth(1.5)
      .BorderColor(LC1)
      .Width(346)
      .Height(540)
      .Done
   .Child(
      Widget.Panel
         .Background
            .GradientRadial(LC1, LC2, 0.50, 0.22)
            .Radius(21)
            .Done
         .Align.Client
         .Children([
            { Topo transparente sobre o gradiente: título + botão fechar + arte oficial }
            Widget.Text
               .Text.Font.Size(18).Weight.Bold.Done.Done
               .Caption(Format('%s  #%d', [LName, LId]))
               .Align.Top.Height(40).Margins(16, 10, 12, 0)
               .Child(
                  Widget.IconButton
                     .Icon.Name('Cancel').Size(0.50).Done
                     .OnClick(TProc(Procedure Begin Dialogs.PopUp('PokedexDetailPop').Hide; End))
                     .Align.Right.Width(34).Margins(0, 2, 0, 2)),
            Widget.Image
               .LoadFromURL(LImgUrl)
               .ScaleFit
               .UseTheme(False)
               .Bg(TAlphaColors.Null)
               .Align.Top.Height(138).Margins(16, 0, 16, 8),

            { Container branco translúcido com margens para os dados e atributos }
            Widget.Panel
               .UseTheme(False)
               .Bg(LGlassBg)
               .Background
                  .Radius(16)
                  .BorderColor(LGlassBd)
                  .Done
               .Align.Client.Margins(12, 2, 12, 12)
               .Children([
                  Widget.Text('PokeDetailMeta')
                     .Text.Font.Size(12.5).Weight.SemiBold.Done.WordWrap.Done
                     .Caption(Format('Tipos: %s' + sLineBreak + 'Altura: %.1f m · Peso: %.1f kg · XP Base: %d',
                        [LTypeStr, LDet.HeightM, LDet.WeightKg, LDet.BaseExp]))
                     .Align.Top.Height(44).Margins(14, 12, 14, 4),
                  Charts.ProgressGrid('PokeDetailStats')
                     .Cols(1)
                     .BarHeight(8)
                     .RowHeight(36)
                     .Title('Atributos Base')
                     .UseThemeBackground(False)
                     .UseThemeBorder(False)
                     .UseThemeShadows(False)
                     .Bg(TAlphaColors.Null)
                     .Background.BorderNone.Done
                     .Align.Client.Margins(8, 0, 8, 8)
               ])
         ]))
   .Show;

If LHasDet Then
   Begin
   Charts.ProgressGrid('PokeDetailStats').ClearData;
   For Lk := 0 To High(LDet.StatName) Do
      Charts.ProgressGrid('PokeDetailStats').Add(LDet.StatName[Lk], LDet.StatVal[Lk]);
   End;
End;

Procedure TFramePokedex.DoShow;
Begin
Inherited DoShow;
FActive := True;
If Widget.DataCardList('PokedexList').Count = 0 Then
   LoadNextPage(True);
End;

Procedure TFramePokedex.DoHide;
Begin
FActive := False;
Inherited DoHide;
End;

Initialization
TNeoFrameManager.Register('Pokedex', TFramePokedex);

End.
