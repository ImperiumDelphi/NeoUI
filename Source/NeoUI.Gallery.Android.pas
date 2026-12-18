{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.Gallery.Android;

interface

{$IFDEF ANDROID}
uses
   System.SysUtils,
   System.Classes,
   System.Messaging,
   System.Generics.Collections,
   System.IOUtils,
   Androidapi.JNIBridge,
   Androidapi.JNI.JavaTypes,
   Androidapi.JNI.GraphicsContentViewText,
   Androidapi.JNI.App,
   Androidapi.JNI.Net,
   Androidapi.Helpers,
   FMX.Platform.Android,
   NeoUI.Gallery;

type
   TNeoAndroidGalleryPicker = class(TInterfacedObject, INeoGalleryPicker)
   private
      FMessageId : Integer;
      FOnResult  : TNeoGalleryResultProc;
      FOnCancel  : TNeoGalleryCancelProc;
      FMaxCount  : Integer;
      procedure HandleActivityResult(const Sender : TObject; const M : TMessage);
      function  MimeForKind(const aKind : TNeoGalleryMediaKind) : String;
      function  ExtForMime(const aMime : String) : String;
      function  CopyUriToTemp(const aUri : Jnet_Uri) : String;
      procedure DeliverPaths(const aPaths : TArray<String>);
      procedure DeliverCancel;
   public
      constructor Create;
      destructor Destroy; override;
      procedure Pick(
         const aKind : TNeoGalleryMediaKind;
         const aMultiSelect : Boolean;
         const aMaxCount : Integer;
         const aOnResult : TNeoGalleryResultProc;
         const aOnCancel : TNeoGalleryCancelProc);
      procedure Cancel;
   end;

const
   NEO_GALLERY_REQUEST = 9142;
{$ENDIF}

implementation

{$IFDEF ANDROID}

{ TNeoAndroidGalleryPicker }

constructor TNeoAndroidGalleryPicker.Create;
begin
inherited Create;
FMessageId := TMessageManager.DefaultManager.SubscribeToMessage(
   TMessageResultNotification, HandleActivityResult);
end;

destructor TNeoAndroidGalleryPicker.Destroy;
begin
TMessageManager.DefaultManager.Unsubscribe(TMessageResultNotification, FMessageId);
inherited;
end;

function TNeoAndroidGalleryPicker.MimeForKind(const aKind : TNeoGalleryMediaKind) : String;
begin
case aKind of
   gmkVideos : Result := 'video/*';
   gmkAny    : Result := '*/*';
else
   Result := 'image/*';
   end;
end;

function TNeoAndroidGalleryPicker.ExtForMime(const aMime : String) : String;
var
   LMime : String;
begin
LMime := aMime.ToLower;
if LMime.Contains('png') then
   Exit('.png');
if LMime.Contains('webp') then
   Exit('.webp');
if LMime.Contains('gif') then
   Exit('.gif');
if LMime.Contains('jpeg') or LMime.Contains('jpg') then
   Exit('.jpg');
if LMime.Contains('mp4') then
   Exit('.mp4');
Result := '.jpg';
end;

function TNeoAndroidGalleryPicker.CopyUriToTemp(const aUri : Jnet_Uri) : String;
var
   LResolver : JContentResolver;
   LStream   : JInputStream;
   LOutPath  : String;
   LFile     : TFileStream;
   LBuffer   : TJavaArray<Byte>;
   LRead     : Integer;
   LMime     : String;
begin
Result := '';
if aUri = nil then
   Exit;

LResolver := TAndroidHelper.Context.getContentResolver;
LMime := '';
try
   if LResolver.getType(aUri) <> nil then
      LMime := JStringToString(LResolver.getType(aUri));
except
   LMime := '';
   end;

LOutPath := TNeoGallery.NewTempFile(ExtForMime(LMime));
LStream := LResolver.openInputStream(aUri);
if LStream = nil then
   Exit;

LFile := TFileStream.Create(LOutPath, fmCreate);
try
   LBuffer := TJavaArray<Byte>.Create(64 * 1024);
   try
      repeat
         LRead := LStream.read(LBuffer);
         if LRead > 0 then
            LFile.Write(LBuffer.Data^, LRead);
      until LRead <= 0;
   finally
      LBuffer.Free;
      end;
finally
   LFile.Free;
   LStream.close;
   end;

if TFile.Exists(LOutPath) and (TFile.GetSize(LOutPath) > 0) then
   Result := LOutPath
else if TFile.Exists(LOutPath) then
   begin
   TFile.Delete(LOutPath);
   Result := '';
   end;
end;

procedure TNeoAndroidGalleryPicker.DeliverPaths(const aPaths : TArray<String>);
var
   LProc : TNeoGalleryResultProc;
begin
LProc := FOnResult;
FOnResult := nil;
FOnCancel := nil;
if Assigned(LProc) then
   LProc(aPaths);
end;

procedure TNeoAndroidGalleryPicker.DeliverCancel;
var
   LProc : TNeoGalleryCancelProc;
begin
LProc := FOnCancel;
FOnResult := nil;
FOnCancel := nil;
if Assigned(LProc) then
   LProc();
end;

procedure TNeoAndroidGalleryPicker.Pick(
   const aKind : TNeoGalleryMediaKind;
   const aMultiSelect : Boolean;
   const aMaxCount : Integer;
   const aOnResult : TNeoGalleryResultProc;
   const aOnCancel : TNeoGalleryCancelProc);
var
   LIntent : JIntent;
begin
FOnResult := aOnResult;
FOnCancel := aOnCancel;
FMaxCount := aMaxCount;
if FMaxCount <= 0 then
   FMaxCount := 20;

LIntent := TJIntent.JavaClass.init(TJIntent.JavaClass.ACTION_GET_CONTENT);
LIntent.addCategory(TJIntent.JavaClass.CATEGORY_OPENABLE);
LIntent.setType(StringToJString(MimeForKind(aKind)));
if aMultiSelect then
   LIntent.putExtra(TJIntent.JavaClass.EXTRA_ALLOW_MULTIPLE, True);

TAndroidHelper.Activity.startActivityForResult(LIntent, NEO_GALLERY_REQUEST);
end;

procedure TNeoAndroidGalleryPicker.Cancel;
begin
DeliverCancel;
end;

procedure TNeoAndroidGalleryPicker.HandleActivityResult(const Sender : TObject; const M : TMessage);
var
   LMsg   : TMessageResultNotification;
   LData  : JIntent;
   LClip  : JClipData;
   LUri   : Jnet_Uri;
   LPaths : TList<String>;
   LPath  : String;
   LI     : Integer;
   LItem  : JClipData_Item;
begin
if not (M is TMessageResultNotification) then
   Exit;
LMsg := TMessageResultNotification(M);
if LMsg.RequestCode <> NEO_GALLERY_REQUEST then
   Exit;

if (LMsg.ResultCode <> TJActivity.JavaClass.RESULT_OK) or (LMsg.Value = nil) then
   begin
   DeliverCancel;
   Exit;
   end;

LData  := LMsg.Value;
LPaths := TList<String>.Create;
try
   LClip := LData.getClipData;
   if LClip <> nil then
      begin
      for LI := 0 to LClip.getItemCount - 1 do
         begin
         if LPaths.Count >= FMaxCount then
            Break;
         LItem := LClip.getItemAt(LI);
         if LItem = nil then
            Continue;
         LUri := LItem.getUri;
         LPath := CopyUriToTemp(LUri);
         if LPath <> '' then
            LPaths.Add(LPath);
         end;
      end
   else
      begin
      LUri := LData.getData;
      LPath := CopyUriToTemp(LUri);
      if LPath <> '' then
         LPaths.Add(LPath);
      end;

   if LPaths.Count = 0 then
      DeliverCancel
   else
      DeliverPaths(LPaths.ToArray);
finally
   LPaths.Free;
   end;
end;

{$ENDIF}

end.
