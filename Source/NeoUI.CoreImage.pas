{*******************************************************************************
   NeoUI - Framework para Desenvolvimento Mobile em Delphi
   Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
   https://github.com/ImperiumDelphi
   https://imperiumdelphi.wordpress.com
   Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
Unit NeoUI.CoreImage;

Interface

Uses
   System.SysUtils,
   System.Classes,
   System.Types,
   System.UITypes,
   System.Generics.Collections,
   System.SyncObjs,
   System.Net.HttpClient,
   System.Net.URLClient,
   System.NetEncoding,
   FMX.Graphics,
   System.Skia,
   FMX.Skia,
   NeoUI.Threads;

Type
   TNeoBeforeDownloadEvent = Procedure(Const aClient : THTTPClient; Const aURL : String) Of Object;

   TNeoImageItem = Class(TCollectionItem)
   Private
      FName   : String;
      FBase64 : String;
      Procedure SetPropName  (Const aValue : String);
      Procedure SetPropBase64(Const aValue : String);
   Protected
      Function GetDisplayName : String; Override;
   Public
      Procedure Assign(aSource : TPersistent); Override;
   Published
      Property PropName   : String Read FName   Write SetPropName;
      Property PropBase64 : String Read FBase64 Write SetPropBase64;
   End;

   TNeoCollectionImages = Class(TOwnedCollection)
   Private
      Function  GetItem(aIndex : Integer) : TNeoImageItem;
      Procedure SetItem(aIndex : Integer; Const aValue : TNeoImageItem);
   Public
      Constructor Create(aOwner : TPersistent);
      Function  Add : TNeoImageItem;
      Procedure Assign(aSource : TPersistent); Override;
      Function  FindImage(Const aName : String) : TNeoImageItem;
      Property  Items[Index : Integer] : TNeoImageItem Read GetItem Write SetItem; Default;
   End;

   { TNeoImageRegistry - Singleton Manager for Image Resources }
   TNeoImageRegistry = Class
   Private
      FCache         : TDictionary<String, ISkImage>;
      FListeners     : TDictionary<String, TList<TProc<ISkImage>>>;
      FActiveClients : TList<THTTPClient>;
      FLock          : TCriticalSection;
      FOnBefore      : TNeoBeforeDownloadEvent;
      FIsDestroying  : Boolean;
      FFinalRelease  : Boolean;
      FActiveCount   : Integer;
      Procedure Revive;

      Procedure DoImageLoaded   (Const aSource : String; Const aImage : ISkImage);
      Procedure ProcessDownload (Const aSource : String);
      Procedure ProcessLocalFile(Const aName, aFilePath : String);
      Procedure ProcessScaleTask(Const aScaledKey : String; Const aSource : ISkImage; Const aMaxDim : Integer);
      Function  CleanPath       (Const aPath : String) : String;
      Class Function DecodeToRaster(Const aSource : ISkImage; Const aMaxDim : Integer = 0) : ISkImage; Static;
      Class Procedure ReceiveData(Const Sender: TObject; aContentLength, aReadCount: Int64; Var aAbort: Boolean);
   Public
      Constructor Create;
      Destructor  Destroy; Override;

      Class Function Instance : TNeoImageRegistry;

      { Main API }
      Function GetImage(Const aSource : String; aOnLoaded : TProc<ISkImage> = Nil) : ISkImage;
      Function GetImageScaled(Const aSource : String; Const aMaxDim : Integer; aOnLoaded : TProc<ISkImage> = Nil) : ISkImage;

      { Fluent Registration API }
      Function AddImage(Const aName : String; Const aImage  : ISkImage) : TNeoImageRegistry; Overload;
      Function AddImage(Const aName : String; Const aSource : String)   : TNeoImageRegistry; Overload;
      Function AddImage(Const aName : String; Const aStream : TStream)  : TNeoImageRegistry; Overload;
      Function AddImageFromBase64(Const aName : String; Const aBase64 : String) : TNeoImageRegistry;

      Function RemoveImage   (Const aName : String) : TNeoImageRegistry;
      Function ClearCache    : TNeoImageRegistry;
      Function BeforeDownload(Const aEvent : TNeoBeforeDownloadEvent) : TNeoImageRegistry;

      { Cancela callbacks e downloads pendentes sem bloquear no encerramento do processo }
      Procedure PrepareShutdown;

   End;

   TNeoImages = Class
   Public
      Class Function Image (Const aName : String) : ISkImage; Static;
      Class Function Bitmap(Const aName : String) : TBitmap; Static;
      { Avatar circular com até 2 iniciais (DisplayName / e-mail) — fallback sem foto }
      Class Function MakeInitialsAvatar(Const aDisplayName : String;
         Const aSize : Integer = 256; Const aEmail : String = '') : ISkImage; Static;
      Class Procedure PrepareShutdown; Static;
   End;

   TNeoImagens = TNeoImages;

Function NeoImages : TNeoImageRegistry;

Implementation

Uses
   System.Diagnostics,
   System.Math;

Var
   _GlobalImages       : TNeoImageRegistry = Nil;
   _RegistryDestroying : Boolean          = False;
   _ActiveCount        : Integer          = 0;

Function DecodeImageFromBase64(Const aBase64 : String) : ISkImage; Forward;

Function NeoImages : TNeoImageRegistry;
Begin
If _GlobalImages = Nil Then
   _GlobalImages := TNeoImageRegistry.Create
Else
   _GlobalImages.Revive;
Result := _GlobalImages;
End;

{ TNeoImageRegistry }

Const
   CImageDownloadGroup = 'NeoImageDownload';
   CImageDownloadMax   = 6;
   CImageDecodeGroup   = 'NeoImageDecode';
   CImageDecodeMax     = 2;

Constructor TNeoImageRegistry.Create;
Begin
Inherited Create;
FCache         := TDictionary<String, ISkImage>.Create;
FListeners     := TDictionary<String, TList<TProc<ISkImage>>>.Create;
FActiveClients := TList<THTTPClient>.Create;
FLock          := TCriticalSection.Create;
FIsDestroying  := False;
FActiveCount   := 0;
TNeoThreads.RegisterGroup(CImageDownloadGroup, CImageDownloadMax);
TNeoThreads.RegisterGroup(CImageDecodeGroup, CImageDecodeMax);
End;

Procedure TNeoImageRegistry.Revive;
Begin
If FFinalRelease Or Not FIsDestroying Then Exit;
FLock.Enter;
Try
   FIsDestroying       := False;
   _RegistryDestroying := False;
Finally
   FLock.Leave;
   End;
TNeoThreads.Resume;
End;

Procedure TNeoImageRegistry.PrepareShutdown;
Var
   LPair : TPair<String, TList<TProc<ISkImage>>>;
Begin
If _RegistryDestroying Then Exit;
_RegistryDestroying := True;
FIsDestroying       := True;
FLock.Enter;
Try
   For LPair In FListeners Do
      LPair.Value.Free;
   FListeners.Clear;
   FActiveClients.Clear;
Finally
   FLock.Leave;
   End;
End;

Destructor TNeoImageRegistry.Destroy;
Var
   LPair  : TPair<String, TList<TProc<ISkImage>>>;
   LStopwatch : TStopwatch;
Begin
FFinalRelease := True;
PrepareShutdown;
{ Breve espera para workers saírem do Get/lock; não bloqueia ~10s como antes }
LStopwatch := TStopwatch.StartNew;
While (_ActiveCount > 0) And (LStopwatch.ElapsedMilliseconds < 500) Do
   Begin
   CheckSynchronize(1);
   TThread.Sleep(1);
   End;

FLock.Enter;
Try
   For LPair In FListeners Do
      Begin
      LPair.Value.Free;
      End;
   FListeners.Clear;
   FCache.Clear;
Finally
   FLock.Leave;
   End;
FreeAndNil(FCache);
FreeAndNil(FListeners);
FreeAndNil(FActiveClients);
FreeAndNil(FLock);
Inherited;
End;

Class Function TNeoImageRegistry.Instance : TNeoImageRegistry;
Begin
Result := NeoImages;
End;

Function TNeoImageRegistry.CleanPath(Const aPath : String) : String;
Begin
Result := aPath;
If Result.StartsWith('file://', True) Then
   Result := Result.Substring(7);
End;

Function TNeoImageRegistry.AddImage(Const aName : String; Const aImage : ISkImage) : TNeoImageRegistry;
Begin
FLock.Enter;
Try
   FCache.AddOrSetValue(aName.ToLower, aImage);
Finally
   FLock.Leave;
   End;
Result := Self;
End;

Function TNeoImageRegistry.AddImage(Const aName, aSource : String) : TNeoImageRegistry;
Begin
If aSource.StartsWith('http', True) Then
   Begin
   GetImage(aSource,
      Procedure(aImg : ISkImage)
      Begin
      AddImage(aName, aImg);
      End);
   End
Else
   Begin
   If FileExists(CleanPath(aSource)) Then
      Begin
      TNeoThreads.AddTask('LoadFile_' + aName,
         Procedure
         Begin
         ProcessLocalFile(aName, CleanPath(aSource));
         End);
      End;
   End;
Result := Self;
End;

Function TNeoImageRegistry.AddImage(Const aName : String; Const aStream : TStream) : TNeoImageRegistry;
Var
   LImage : ISkImage;
Begin
If Assigned(aStream) Then
   Begin
   aStream.Position := 0;
   LImage := TSkImage.MakeFromEncodedStream(aStream);
   If LImage <> Nil Then
      AddImage(aName, LImage);
   End;
Result := Self;
End;

Function TNeoImageRegistry.RemoveImage(Const aName : String) : TNeoImageRegistry;
Begin
FLock.Enter;
Try
   FCache.Remove(aName.ToLower);
Finally
   FLock.Leave;
   End;
Result := Self;
End;

Function TNeoImageRegistry.ClearCache : TNeoImageRegistry;
Begin
FLock.Enter;
Try
   FCache.Clear;
Finally
   FLock.Leave;
   End;
Result := Self;
End;

Function TNeoImageRegistry.BeforeDownload(Const aEvent : TNeoBeforeDownloadEvent) : TNeoImageRegistry;
Begin
FOnBefore := aEvent;
Result    := Self;
End;

Function TNeoImageRegistry.GetImage(Const aSource : String; aOnLoaded : TProc<ISkImage>) : ISkImage;
Var
   LSourceLower : String;
   LListeners   : TList<TProc<ISkImage>>;
   LPath        : String;
   LFound       : Boolean;
Begin
Result := Nil;
LFound := False;
If aSource.IsEmpty Or FFinalRelease Then Exit;
If FIsDestroying Then Revive;
If FIsDestroying Then Exit;

LSourceLower := aSource.ToLower;

FLock.Enter;
Try
   If FCache.TryGetValue(LSourceLower, Result) Then
      LFound := True
   Else If aSource.StartsWith('http', True) Then
      Begin
      If Not FListeners.TryGetValue(LSourceLower, LListeners) Then
         Begin
         LListeners := TList<TProc<ISkImage>>.Create;
         FListeners.Add(LSourceLower, LListeners);
         If Assigned(aOnLoaded) Then LListeners.Add(aOnLoaded);

         TNeoThreads.AddTask(CImageDownloadGroup, 'Download_' + LSourceLower,
            Procedure
            Begin
            ProcessDownload(aSource);
            End);
         End
      Else
         Begin
         If Assigned(aOnLoaded) Then LListeners.Add(aOnLoaded);
         End;
      End
   Else
      Begin
      LPath := CleanPath(aSource);
      If FileExists(LPath) Then
         Begin
         If Not FListeners.TryGetValue(LSourceLower, LListeners) Then
            Begin
            LListeners := TList<TProc<ISkImage>>.Create;
            FListeners.Add(LSourceLower, LListeners);
            If Assigned(aOnLoaded) Then LListeners.Add(aOnLoaded);

            TNeoThreads.AddTask('LoadFile_' + LSourceLower,
               Procedure
               Begin
               ProcessLocalFile(aSource, LPath);
               End);
            End
         Else
            Begin
            If Assigned(aOnLoaded) Then LListeners.Add(aOnLoaded);
            End;
         End;
      End;
Finally
   FLock.Leave;
   End;

If LFound Then
   Begin
   If Assigned(aOnLoaded) Then aOnLoaded(Result);
   Exit;
   End;

If Result = Nil Then
   Begin
   Result := DecodeImageFromBase64(aSource);
   If Result <> Nil Then
      Begin
      AddImage(aSource, Result);
      If Assigned(aOnLoaded) Then aOnLoaded(Result);
      End;
   End;
End;

Class Function TNeoImageRegistry.DecodeToRaster(Const aSource : ISkImage; Const aMaxDim : Integer) : ISkImage;
Var
   LW       : Integer;
   LH       : Integer;
   LInfo    : TSkImageInfo;
   LSurface : ISkSurface;
   LSamp    : TSkSamplingOptions;
Begin
Result := Nil;
If aSource = Nil Then Exit;

LW := aSource.Width;
LH := aSource.Height;
If (LW <= 0) Or (LH <= 0) Then Exit;

If (aMaxDim > 0) And ((LW > aMaxDim) Or (LH > aMaxDim)) Then
   Begin
   If LW >= LH Then
      Begin
      LH := Max(1, Round(LH * (aMaxDim / LW)));
      LW := aMaxDim;
      End
   Else
      Begin
      LW := Max(1, Round(LW * (aMaxDim / LH)));
      LH := aMaxDim;
      End;
   LSamp := TSkSamplingOptions.Medium;
   End
Else
   LSamp := TSkSamplingOptions.Low;

LInfo    := TSkImageInfo.Create(LW, LH, TSkColorType.BGRA8888, TSkAlphaType.Premul);
LSurface := TSkSurface.MakeRaster(LInfo);
If LSurface = Nil Then
   Begin
   Result := aSource;
   Exit;
   End;

LSurface.Canvas.Clear(TAlphaColors.Null);
LSurface.Canvas.DrawImageRect(aSource, RectF(0, 0, aSource.Width, aSource.Height), RectF(0, 0, LW, LH), LSamp);
Result := LSurface.MakeImageSnapshot;
End;

Procedure TNeoImageRegistry.ProcessScaleTask(Const aScaledKey : String; Const aSource : ISkImage; Const aMaxDim : Integer);
Var
   LScaled : ISkImage;
Begin
LScaled := Nil;
TInterlocked.Increment(_ActiveCount);
Try
   Try
      If Not _RegistryDestroying Then
         LScaled := DecodeToRaster(aSource, aMaxDim);
      If (LScaled <> Nil) And Not _RegistryDestroying Then
         Begin
         FLock.Enter;
         Try
            If Not _RegistryDestroying Then
               FCache.AddOrSetValue(aScaledKey, LScaled);
         Finally
            FLock.Leave;
            End;
         End;
   Except
      LScaled := Nil;
      End;

   If Not _RegistryDestroying Then
      TThread.Queue(Nil,
         Procedure
         Begin
         If Not _RegistryDestroying Then DoImageLoaded(aScaledKey, LScaled);
         End);
Finally
   TInterlocked.Decrement(_ActiveCount);
   End;
End;

Function TNeoImageRegistry.GetImageScaled(Const aSource : String; Const aMaxDim : Integer; aOnLoaded : TProc<ISkImage>) : ISkImage;
Var
   LScaledKey : String;
   LBaseKey   : String;
   LBaseImg   : ISkImage;
   LListeners : TList<TProc<ISkImage>>;
   LFound     : Boolean;
   LQueueTask : Boolean;
Begin
Result := Nil;
If aMaxDim <= 0 Then
   Begin
   Result := GetImage(aSource, aOnLoaded);
   Exit;
   End;
If aSource.IsEmpty Or FFinalRelease Then Exit;
If FIsDestroying Then Revive;
If FIsDestroying Then Exit;

LBaseKey   := aSource.ToLower;
LScaledKey := LBaseKey + '#dim=' + IntToStr(aMaxDim);
LFound     := False;
LQueueTask := False;
LBaseImg   := Nil;

FLock.Enter;
Try
   If FCache.TryGetValue(LScaledKey, Result) Then
      LFound := True
   Else If FCache.TryGetValue(LBaseKey, LBaseImg) Then
      Begin
      If (LBaseImg <> Nil) And (LBaseImg.Width <= aMaxDim) And (LBaseImg.Height <= aMaxDim) Then
         Begin
         FCache.AddOrSetValue(LScaledKey, LBaseImg);
         Result := LBaseImg;
         LFound := True;
         End
      Else If LBaseImg <> Nil Then
         Begin
         If Not FListeners.TryGetValue(LScaledKey, LListeners) Then
            Begin
            LListeners := TList<TProc<ISkImage>>.Create;
            FListeners.Add(LScaledKey, LListeners);
            LQueueTask := True;
            End;
         If Assigned(aOnLoaded) Then LListeners.Add(aOnLoaded);
         End;
      End;
Finally
   FLock.Leave;
   End;

If LFound Then
   Begin
   If Assigned(aOnLoaded) Then aOnLoaded(Result);
   Exit;
   End;

If LQueueTask Then
   Begin
   TNeoThreads.AddTask(CImageDecodeGroup, 'Scale_' + LScaledKey,
      Procedure
      Begin
      ProcessScaleTask(LScaledKey, LBaseImg, aMaxDim);
      End);
   Exit;
   End;

{ Ainda não baixada: inicia download da original e, ao terminar, faz downscale em background }
GetImage(aSource,
   Procedure(aImg : ISkImage)
   Var
      LLst       : TList<TProc<ISkImage>>;
      LRunScale  : Boolean;
      LReady     : ISkImage;
   Begin
   If _RegistryDestroying Or (aImg = Nil) Then
      Begin
      If Assigned(aOnLoaded) Then aOnLoaded(Nil);
      Exit;
      End;
   If (aImg.Width <= aMaxDim) And (aImg.Height <= aMaxDim) Then
      Begin
      FLock.Enter;
      Try
         If Not _RegistryDestroying Then
            FCache.AddOrSetValue(LScaledKey, aImg);
      Finally
         FLock.Leave;
         End;
      If Assigned(aOnLoaded) Then aOnLoaded(aImg);
      Exit;
      End;

   LReady    := Nil;
   LRunScale := False;
   FLock.Enter;
   Try
      If FCache.TryGetValue(LScaledKey, LReady) Then
         { já escalada por outra requisição }
      Else
         Begin
         If Not FListeners.TryGetValue(LScaledKey, LLst) Then
            Begin
            LLst := TList<TProc<ISkImage>>.Create;
            FListeners.Add(LScaledKey, LLst);
            LRunScale := True;
            End;
         If Assigned(aOnLoaded) Then LLst.Add(aOnLoaded);
         End;
   Finally
      FLock.Leave;
      End;

   If LReady <> Nil Then
      Begin
      If Assigned(aOnLoaded) Then aOnLoaded(LReady);
      Exit;
      End;

   If LRunScale Then
      TNeoThreads.AddTask(CImageDecodeGroup, 'Scale_' + LScaledKey,
         Procedure
         Begin
         ProcessScaleTask(LScaledKey, aImg, aMaxDim);
         End);
   End);
End;

Procedure TNeoImageRegistry.ProcessLocalFile(Const aName, aFilePath : String);
Var
   LImage : ISkImage;
Begin
LImage := Nil;
TInterlocked.Increment(_ActiveCount);
Try
   Try
      LImage := TSkImage.MakeFromEncodedFile(aFilePath);
      If (LImage <> Nil) And Not _RegistryDestroying Then
         LImage := DecodeToRaster(LImage);
      If (LImage <> Nil) And Not _RegistryDestroying Then
         Begin
         If _RegistryDestroying Then Exit;
         FLock.Enter;
         Try
            If Not _RegistryDestroying Then
               FCache.AddOrSetValue(aName.ToLower, LImage);
         Finally
            FLock.Leave;
            End;
         End
      Else
         LImage := Nil;
   Except
      LImage := Nil;
      End;

   If Not _RegistryDestroying Then
      TThread.Queue(Nil,
         Procedure
         Begin
         If Not _RegistryDestroying Then DoImageLoaded(aName, LImage);
         End);
Finally
   TInterlocked.Decrement(_ActiveCount);
   End;
End;

Class Procedure TNeoImageRegistry.ReceiveData(Const Sender: TObject; aContentLength, aReadCount: Int64; Var aAbort: Boolean);
Begin
aAbort := _RegistryDestroying;
End;

Type
   TNeoImageDownloadBridge = Class
   Private
      FStream  : TMemoryStream;
      FSizeSet : Boolean;
   Public
      Constructor Create(aStream : TMemoryStream);
      Procedure OnReceiveData(Const Sender: TObject; aContentLength, aReadCount: Int64; Var aAbort: Boolean);
   End;

Constructor TNeoImageDownloadBridge.Create(aStream : TMemoryStream);
Begin
FStream  := aStream;
FSizeSet := False;
End;

Procedure TNeoImageDownloadBridge.OnReceiveData(Const Sender: TObject; aContentLength, aReadCount: Int64; Var aAbort: Boolean);
Begin
aAbort := _RegistryDestroying;
If Not aAbort And Not FSizeSet And (aContentLength > 0) Then
   Begin
   FStream.Size := aContentLength;
   FSizeSet     := True;
   End;
End;

Procedure TNeoImageRegistry.ProcessDownload(Const aSource : String);
Var
   LClient   : THTTPClient;
   LResponse : IHTTPResponse;
   LStream   : TMemoryStream;
   LImage    : ISkImage;
   LBridge   : TNeoImageDownloadBridge;
Begin
LImage := Nil;
TInterlocked.Increment(_ActiveCount);
Try
   LClient := THTTPClient.Create;
   LStream := TMemoryStream.Create;
   LBridge := TNeoImageDownloadBridge.Create(LStream);
   Try
      { Timeouts curtos: evita ~10s de bloqueio no encerramento se o servidor não responder }
      LClient.ConnectionTimeout := 5000;
      LClient.ResponseTimeout   := 8000;

      { Callback para abortar download se o App fechar e pré-alocar stream }
      LClient.OnReceiveData := LBridge.OnReceiveData;

      If Not _RegistryDestroying Then
         Begin
         FLock.Enter;
         Try
            FActiveClients.Add(LClient);
         Finally
            FLock.Leave;
            End;

         Try
            If Assigned(FOnBefore) Then FOnBefore(LClient, aSource);

            If Not _RegistryDestroying Then
               Begin
               LResponse := LClient.Get(aSource, LStream);
               If (Not _RegistryDestroying) And (LResponse.StatusCode = 200) Then
                  Begin
                  LStream.Position := 0;
                  LImage := TSkImage.MakeFromEncodedStream(LStream);
                  If (LImage <> Nil) And Not _RegistryDestroying Then
                     LImage := DecodeToRaster(LImage);
                  If (LImage <> Nil) Then
                     Begin
                     FLock.Enter;
                     Try
                        FCache.AddOrSetValue(aSource.ToLower, LImage);
                     Finally
                        FLock.Leave;
                        End;
                     End
                  Else
                     LImage := Nil;
                  End;
               End;
         Except
            LImage := Nil;
            End;
         End;
   Finally
      LBridge.Free;
      { Proteção contra destruição precoce do Lock }
      If Not _RegistryDestroying Then
         Begin
         FLock.Enter;
         Try
            If Not _RegistryDestroying Then
               FActiveClients.Remove(LClient);
         Finally
            FLock.Leave;
            End;
         End;
      LStream.Free;
      LClient.Free;
      End;

   If Not _RegistryDestroying Then
      TThread.Queue(Nil,
         Procedure
         Begin
         If Not _RegistryDestroying Then DoImageLoaded(aSource, LImage);
         End);
Finally
   TInterlocked.Decrement(_ActiveCount);
   End;
End;

Procedure TNeoImageRegistry.DoImageLoaded(Const aSource : String; Const aImage : ISkImage);
Var
   LListeners : TList<TProc<ISkImage>>;
   LProcs     : TArray<TProc<ISkImage>>;
   LProc      : TProc<ISkImage>;
   LKey       : String;
Begin
If FIsDestroying Then Exit;
LKey   := aSource.ToLower;
LProcs := Nil;
FLock.Enter;
Try
   If FListeners.TryGetValue(LKey, LListeners) Then
      Begin
      LProcs := LListeners.ToArray;
      FListeners.Remove(LKey);
      LListeners.Free;
      End;
Finally
   FLock.Leave;
   End;

For LProc In LProcs Do
   If Assigned(LProc) Then
      LProc(aImage);
End;

{ TNeoImageItem }

Procedure TNeoImageItem.SetPropName(Const aValue : String);
Begin
If FName <> aValue Then
   FName := aValue;
End;

Procedure TNeoImageItem.SetPropBase64(Const aValue : String);
Begin
If FBase64 <> aValue Then
   FBase64 := aValue;
End;

Function TNeoImageItem.GetDisplayName : String;
Begin
If FName.IsEmpty Then
   Result := 'ImageItem'
Else
   Result := FName;
End;

Procedure TNeoImageItem.Assign(aSource : TPersistent);
Begin
If aSource Is TNeoImageItem Then
   Begin
   FName   := TNeoImageItem(aSource).FName;
   FBase64 := TNeoImageItem(aSource).FBase64;
   End
Else
   Inherited;
End;

{ TNeoCollectionImages }

Constructor TNeoCollectionImages.Create(aOwner : TPersistent);
Begin
Inherited Create(aOwner, TNeoImageItem);
End;

Function TNeoCollectionImages.Add : TNeoImageItem;
Begin
Result := TNeoImageItem(Inherited Add);
End;

Function TNeoCollectionImages.GetItem(aIndex : Integer) : TNeoImageItem;
Begin
Result := TNeoImageItem(Inherited GetItem(aIndex));
End;

Procedure TNeoCollectionImages.SetItem(aIndex : Integer; Const aValue : TNeoImageItem);
Begin
Inherited SetItem(aIndex, aValue);
End;

Procedure TNeoCollectionImages.Assign(aSource : TPersistent);
Begin
Inherited Assign(aSource);
End;

Function TNeoCollectionImages.FindImage(Const aName : String) : TNeoImageItem;
Var
   Li    : Integer;
   LItem : TNeoImageItem;
Begin
Result := Nil;
For Li := 0 To Count - 1 Do
   Begin
   LItem := Items[Li];
   If SameText(LItem.PropName, aName) Then
      Begin
      Result := LItem;
      Break;
      End;
   End;
End;

{ TNeoImageRegistry Extension }

Function DecodeImageFromBase64(Const aBase64 : String) : ISkImage;
Var
   LPayload : String;
   LComma   : Integer;
   LBytes   : TBytes;
   LStream  : TBytesStream;
Begin
Result := Nil;
LPayload := aBase64.Trim;
If LPayload.StartsWith('b64:', True) Then
   LPayload := LPayload.Substring(4).Trim
Else If LPayload.StartsWith('data:image', True) Then
   Begin
   LComma := LPayload.IndexOf(',');
   If LComma < 0 Then Exit;
   LPayload := LPayload.Substring(LComma + 1);
   End
Else If LPayload.Length < 128 Then
   Exit;
LPayload := LPayload.Replace(#13, '').Replace(#10, '').Replace(' ', '');
If LPayload.Length < 32 Then Exit;
Try
   LBytes := TNetEncoding.Base64.DecodeStringToBytes(LPayload);
   If Length(LBytes) = 0 Then Exit;
   LStream := TBytesStream.Create(LBytes);
   Try
      Result := TSkImage.MakeFromEncodedStream(LStream);
   Finally
      LStream.Free;
      End;
Except
   Result := Nil;
   End;
End;

Function TNeoImageRegistry.AddImageFromBase64(Const aName : String; Const aBase64 : String) : TNeoImageRegistry;
Var
   LImage : ISkImage;
Begin
Result := Self;
If aName.IsEmpty Or aBase64.IsEmpty Then Exit;
LImage := DecodeImageFromBase64(aBase64);
If LImage <> Nil Then
   AddImage(aName, LImage);
End;

{ TNeoImages }

Class Function TNeoImages.Image(Const aName : String) : ISkImage;
Begin
Result := NeoImages.GetImage(aName);
End;

Class Function TNeoImages.Bitmap(Const aName : String) : TBitmap;
Var
   LImage : ISkImage;
Begin
Result := Nil;
LImage := NeoImages.GetImage(aName);
If LImage <> Nil Then
   Result := SkImageToBitmap(LImage);
End;

Class Function TNeoImages.MakeInitialsAvatar(Const aDisplayName : String;
   Const aSize : Integer; Const aEmail : String) : ISkImage;
Const
   CPalette : Array[0..7] Of TAlphaColor = (
      $FF1E88E5, $FF43A047, $FFFB8C00, $FFE53935,
      $FF8E24AA, $FF00897B, $FF3949AB, $FF6D4C41);
Var
   LSurf      : ISkSurface;
   LCanvas    : ISkCanvas;
   LBgPaint   : ISkPaint;
   LTextPaint : ISkPaint;
   LFont      : ISkFont;
   LInitials  : String;
   LSrc       : String;
   LParts     : TArray<String>;
   LBounds    : TRectF;
   LHash      : Cardinal;
   I          : Integer;
   LAt        : Integer;
   LX, LY     : Single;
   LSz        : Integer;
Begin
Result := Nil;
LSz := aSize;
If LSz < 32 Then LSz := 32;

LSrc := aDisplayName.Trim;
If LSrc = '' Then
   Begin
   LSrc := aEmail.Trim;
   LAt := Pos('@', LSrc);
   If LAt > 1 Then
      LSrc := Copy(LSrc, 1, LAt - 1);
   End;

LParts := LSrc.Split([' ', #9], TStringSplitOptions.ExcludeEmpty);
If Length(LParts) >= 2 Then
   LInitials := AnsiUpperCase(Copy(LParts[0], 1, 1) + Copy(LParts[High(LParts)], 1, 1))
Else If LSrc <> '' Then
   LInitials := AnsiUpperCase(Copy(LSrc, 1, Min(2, Length(LSrc))))
Else
   LInitials := '?';

LHash := 2166136261;
{$Q-}
For I := 1 To Length(LSrc) Do
   LHash := (LHash Xor Cardinal(Ord(LSrc[I]))) * 16777619;
{$Q+}

LSurf := TSkSurface.MakeRaster(LSz, LSz);
If LSurf = Nil Then Exit;
LCanvas := LSurf.Canvas;
LCanvas.Clear(TAlphaColors.Null);

LBgPaint := TSkPaint.Create;
LBgPaint.AntiAlias := True;
LBgPaint.Color := CPalette[LHash Mod Cardinal(Length(CPalette))];
LCanvas.DrawCircle(LSz * 0.5, LSz * 0.5, LSz * 0.5, LBgPaint);

LFont := TSkFont.Create(TSkTypeface.MakeDefault, LSz * 0.38);
LFont.Edging := TSkFontEdging.Antialias;
LTextPaint := TSkPaint.Create;
LTextPaint.AntiAlias := True;
LTextPaint.Color := TAlphaColors.White;

LFont.MeasureText(LInitials, LBounds);
LX := (LSz - LBounds.Width) * 0.5 - LBounds.Left;
LY := (LSz - LBounds.Height) * 0.5 - LBounds.Top;
LCanvas.DrawSimpleText(LInitials, LX, LY, LFont, LTextPaint);

Result := LSurf.MakeImageSnapshot;
End;

Class Procedure TNeoImages.PrepareShutdown;
Begin
If _GlobalImages <> Nil Then
   _GlobalImages.PrepareShutdown;
End;

Initialization

Finalization
If _GlobalImages <> Nil Then
   FreeAndNil(_GlobalImages);

End.
