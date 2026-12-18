{*******************************************************************************
  NeoFMX - Framework para Desenvolvimento Mobile em Delphi
  Copyright (c) 2017-2026 Jaques Nascimento - Imperium Delphi
  Licenciado sob LGPL v2.1 - veja LICENSE para detalhes
*******************************************************************************}
unit NeoUI.Gallery.iOS;

interface

{$IFDEF IOS}
uses
   System.SysUtils,
   System.Classes,
   System.Generics.Collections,
   System.IOUtils,
   Macapi.ObjectiveC,
   iOSapi.Foundation,
   iOSapi.UIKit,
   iOSapi.CocoaTypes,
   DW.iOSapi.PhotosUI,
   NeoUI.Gallery;

type
   TNeoIOSGalleryPicker = class;

   INeoGalleryItemHandler = interface(IInterface)
      ['{7C2A9B1E-4D5F-4A8C-9E11-22B3C4D5E6F7}']
   end;

   TNeoPHPickerDelegate = class(TOCLocal, PHPickerViewControllerDelegate)
   private
      [Weak] FOwner : TNeoIOSGalleryPicker;
      FHandlers     : TArray<INeoGalleryItemHandler>;
      procedure RemoveHandler(const aHandler : INeoGalleryItemHandler);
   public
      constructor Create(const aOwner : TNeoIOSGalleryPicker);
      procedure picker(picker : PHPickerViewController; didFinishPicking : NSArray); cdecl;
      procedure HandleUIImage(const aHandler : INeoGalleryItemHandler; const aImage : UIImage);
      procedure NoteEmpty;
   end;

   TNeoIOSGalleryPicker = class(TInterfacedObject, INeoGalleryPicker)
   private
      FDelegate : TNeoPHPickerDelegate;
      FPicker   : PHPickerViewController;
      FOnResult : TNeoGalleryResultProc;
      FOnCancel : TNeoGalleryCancelProc;
      FMaxCount : Integer;
      FPaths    : TList<String>;
      procedure DeliverPaths;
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
      procedure SaveUIImageToTemp(const aImage : UIImage);
      procedure AddPath(const aPath : String);
      procedure FinishIfIdle(const aRemainingHandlers : Integer);
   end;
{$ENDIF}

implementation

{$IFDEF IOS}
uses
   Macapi.Helpers,
   Macapi.ObjCRuntime,
   iOSapi.Helpers,
   DW.iOSapi.Helpers;

type
   TNeoGalleryItemHandler = class(TInterfacedObject, INeoGalleryItemHandler)
   private
      FDelegate : TNeoPHPickerDelegate;
      procedure LoadUIImageDone(AObject : Pointer; AError : NSError);
   public
      constructor Create(const aDelegate : TNeoPHPickerDelegate; const aProvider : NSItemProvider);
   end;

{ TNeoGalleryItemHandler }

constructor TNeoGalleryItemHandler.Create(const aDelegate : TNeoPHPickerDelegate;
   const aProvider : NSItemProvider);
begin
inherited Create;
FDelegate := aDelegate;
if (aProvider <> nil) and aProvider.canLoadObjectOfClass(TUIImage.OCClass.&class) then
   aProvider.loadObjectOfClass(TUIImage.OCClass.&class, LoadUIImageDone)
else if FDelegate <> nil then
   FDelegate.HandleUIImage(Self, nil);
end;

procedure TNeoGalleryItemHandler.LoadUIImageDone(AObject : Pointer; AError : NSError);
var
   LImg : UIImage;
begin
if ((AError = nil) or (AError.code = 0)) and (AObject <> nil) then
   LImg := TUIImage.Wrap(AObject)
else
   LImg := nil;
if FDelegate <> nil then
   FDelegate.HandleUIImage(Self, LImg);
end;

{ TNeoPHPickerDelegate }

constructor TNeoPHPickerDelegate.Create(const aOwner : TNeoIOSGalleryPicker);
begin
inherited Create;
FOwner := aOwner;
end;

procedure TNeoPHPickerDelegate.NoteEmpty;
begin
if FOwner <> nil then
   FOwner.FinishIfIdle(0);
end;

procedure TNeoPHPickerDelegate.RemoveHandler(const aHandler : INeoGalleryItemHandler);
var
   I : Integer;
begin
for I := 0 to High(FHandlers) do
   if FHandlers[I] = aHandler then
      begin
      FHandlers[I] := nil;
      Delete(FHandlers, I, 1);
      Break;
      end;
if FOwner <> nil then
   FOwner.FinishIfIdle(Length(FHandlers));
end;

procedure TNeoPHPickerDelegate.HandleUIImage(const aHandler : INeoGalleryItemHandler;
   const aImage : UIImage);
begin
if (FOwner <> nil) and (aImage <> nil) then
   TThread.Synchronize(nil,
      procedure
      begin
      FOwner.SaveUIImageToTemp(aImage);
      end);
RemoveHandler(aHandler);
end;

procedure TNeoPHPickerDelegate.picker(picker : PHPickerViewController; didFinishPicking : NSArray);
var
   I          : Integer;
   LProvider  : NSItemProvider;
   LCount     : Integer;
begin
picker.dismissViewControllerAnimated(True, nil);
FHandlers := nil;

if (didFinishPicking = nil) or (didFinishPicking.count = 0) then
   begin
   if FOwner <> nil then
      FOwner.FinishIfIdle(0);
   Exit;
   end;

LCount := Integer(didFinishPicking.count);
if (FOwner <> nil) and (FOwner.FMaxCount > 0) and (LCount > FOwner.FMaxCount) then
   LCount := FOwner.FMaxCount;

for I := 0 to LCount - 1 do
   begin
   LProvider := TPHPickerResult.Wrap(didFinishPicking.objectAtIndex(I)).itemProvider;
   FHandlers := FHandlers + [TNeoGalleryItemHandler.Create(Self, LProvider)];
   end;

if Length(FHandlers) = 0 then
   NoteEmpty;
end;

{ TNeoIOSGalleryPicker }

constructor TNeoIOSGalleryPicker.Create;
begin
inherited Create;
FDelegate := TNeoPHPickerDelegate.Create(Self);
FPaths    := TList<String>.Create;
end;

destructor TNeoIOSGalleryPicker.Destroy;
begin
FPicker := nil;
FreeAndNil(FDelegate);
FreeAndNil(FPaths);
inherited;
end;

procedure TNeoIOSGalleryPicker.DeliverPaths;
var
   LProc  : TNeoGalleryResultProc;
   LPaths : TArray<String>;
begin
LPaths := FPaths.ToArray;
FPaths.Clear;
LProc := FOnResult;
FOnResult := nil;
FOnCancel := nil;
FPicker := nil;
if Assigned(LProc) then
   LProc(LPaths);
end;

procedure TNeoIOSGalleryPicker.DeliverCancel;
var
   LProc : TNeoGalleryCancelProc;
begin
FPaths.Clear;
LProc := FOnCancel;
FOnResult := nil;
FOnCancel := nil;
FPicker := nil;
if Assigned(LProc) then
   LProc();
end;

procedure TNeoIOSGalleryPicker.SaveUIImageToTemp(const aImage : UIImage);
var
   LData   : NSData;
   LPath   : String;
   LBytes  : TBytes;
   LStream : TFileStream;
begin
if aImage = nil then
   Exit;

{ Prefer PNG to preserve alpha (logos). }
LData := TUIImage.OCClass.PNGRepresentation(aImage);
if LData = nil then
   LData := TUIImage.OCClass.JPEGRepresentation(aImage, 0.92);
if (LData = nil) or (LData.bytes = nil) or (LData.length = 0) then
   Exit;

SetLength(LBytes, LData.length);
Move(LData.bytes^, LBytes[0], LData.length);

if (Length(LBytes) > 8) and (LBytes[0] = $89) then
   LPath := TNeoGallery.NewTempFile('.png')
else
   LPath := TNeoGallery.NewTempFile('.jpg');

LStream := TFileStream.Create(LPath, fmCreate);
try
   LStream.WriteBuffer(LBytes[0], Length(LBytes));
finally
   LStream.Free;
   end;

AddPath(LPath);
end;

procedure TNeoIOSGalleryPicker.AddPath(const aPath : String);
begin
if (aPath <> '') and TFile.Exists(aPath) then
   FPaths.Add(aPath);
end;

procedure TNeoIOSGalleryPicker.FinishIfIdle(const aRemainingHandlers : Integer);
begin
if aRemainingHandlers > 0 then
   Exit;
if FPaths.Count = 0 then
   DeliverCancel
else
   DeliverPaths;
end;

procedure TNeoIOSGalleryPicker.Pick(
   const aKind : TNeoGalleryMediaKind;
   const aMultiSelect : Boolean;
   const aMaxCount : Integer;
   const aOnResult : TNeoGalleryResultProc;
   const aOnCancel : TNeoGalleryCancelProc);
var
   LConfig : PHPickerConfiguration;
   LRoot   : UIViewController;
begin
FOnResult := aOnResult;
FOnCancel := aOnCancel;
FMaxCount := aMaxCount;
if FMaxCount <= 0 then
   FMaxCount := 20;
FPaths.Clear;

LConfig := TPHPickerConfiguration.Create;
if aMultiSelect then
   LConfig.setSelectionLimit(FMaxCount)
else
   LConfig.setSelectionLimit(1);

case aKind of
   gmkVideos:
      LConfig.setFilter(TPHPickerFilter.OCClass.videosFilter);
else
   LConfig.setFilter(TPHPickerFilter.OCClass.imagesFilter);
   end;

FPicker := TPHPickerViewController.Wrap(
   TPHPickerViewController.Alloc.initWithConfiguration(LConfig));
FPicker.setDelegate(FDelegate.GetObjectID);

LRoot := TiOSHelperEx.SharedApplication.keyWindow.rootViewController;
while (LRoot <> nil) and (LRoot.presentedViewController <> nil) do
   LRoot := LRoot.presentedViewController;
if LRoot <> nil then
   LRoot.presentViewController(FPicker, True, nil)
else
   DeliverCancel;
end;

procedure TNeoIOSGalleryPicker.Cancel;
begin
if FPicker <> nil then
   FPicker.dismissViewControllerAnimated(False, nil);
DeliverCancel;
end;

{$ENDIF}

end.
