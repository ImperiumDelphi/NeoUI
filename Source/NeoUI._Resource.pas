unit NeoUI.Resource;

interface

uses
   System.Classes, System.SysUtils, System.Types, System.UITypes, System.Variants,
   System.TypInfo, System.Rtti, FMX.Types, NeoUI.CoreControl;

type
   TNeoResourceParser = class
   private
      Class Procedure ConvertValue   (aReader : TReader; aControl : TNeoCoreControl; const aPropName : String);
      Class Procedure InjectValue    (aTarget : TObject; const aPropName : String; const aValue : TValue);
   public
      Class Procedure LoadFromResource(const aResourceName : String; aRoot : TNeoCoreControl);
   end;

implementation

{ TNeoResourceParser }

class procedure TNeoResourceParser.LoadFromResource(const aResourceName : String; aRoot : TNeoCoreControl);
Var
   LStream : TResourceStream;
   LReader : TReader;
Begin
LStream := TResourceStream.Create(HInstance, aResourceName, RT_RCDATA);
Try
   LReader := TReader.Create(LStream, 4096);
   Try
      LReader.ReadSignature;
      ConvertObject(LReader, aRoot);
   Finally
      LReader.Free;
      End;
Finally
   LStream.Free;
   End;
End;

class procedure TNeoResourceParser.ConvertObject(aReader : TReader; aParent : TNeoCoreControl);
Var
   LFlags      : TFilerFlags;
   LPosition   : Integer;
   LClassName  : String;
   LObjectName : String;
   LControl    : TNeoCoreControl;
Begin
aReader.ReadPrefix(LFlags, LPosition);
LClassName  := aReader.ReadStr;
LObjectName := aReader.ReadStr;

// Se for a raiz, usamos o objeto já existente. Caso contrário, criamos um novo.
If Assigned(aParent) And (aParent.Parent <> Nil) Then
   Begin
   LControl := TNeoCoreControl.Create;
   LControl.Parent := aParent;
   End
Else
   Begin
   LControl := aParent;
   End;

// Processa propriedades do componente atual
While Not aReader.EndOfList Do
   Begin
   ConvertProperty(aReader, LControl);
   End;
aReader.ReadListEnd;

// Processa sub-componentes (filhos)
While Not aReader.EndOfList Do
   Begin
   ConvertObject(aReader, LControl);
   End;
aReader.ReadListEnd;
End;

class procedure TNeoResourceParser.ConvertProperty(aReader : TReader; aControl : TNeoCoreControl);
Var
   LPropName : String;
Begin
LPropName := aReader.ReadStr;
ConvertValue(aReader, aControl, LPropName);
End;

class procedure TNeoResourceParser.ConvertValue(aReader : TReader; aControl : TNeoCoreControl; const aPropName : String);
Var
   LInt   : Integer;
   LFloat : Single;
   LIdent : String;
Begin
Case aReader.NextValue Of
   TValueType.vaInt8, TValueType.vaInt16, TValueType.vaInt32 :
      Begin
      LInt := aReader.ReadInteger;
         If (aControl <> Nil) Then
            Begin
            If SameText(aPropName, 'Position.X')  Then aControl.X        := LInt Else
            If SameText(aPropName, 'Position.Y')  Then aControl.Y        := LInt Else
            If SameText(aPropName, 'Size.Width')  Then aControl.Width    := LInt Else
            If SameText(aPropName, 'Size.Height') Then aControl.Height   := LInt Else
            If SameText(aPropName, 'Tag')         Then aControl.Tag      := LInt Else
            If (aControl is TNeoFocusedControl) And SameText(aPropName, 'TabOrder') Then
               TNeoFocusedControl(aControl).TabOrder := LInt
            Else
               InjectValue(aControl, aPropName, LInt);
            End;
      End;
      
   TValueType.vaExtended, TValueType.vaDouble, TValueType.vaSingle :
      Begin
      LFloat := aReader.ReadSingle;
      If (aControl <> Nil) Then
         Begin
         If SameText(aPropName, 'Position.X')  Then aControl.X      := LFloat Else
         If SameText(aPropName, 'Position.Y')  Then aControl.Y      := LFloat Else
         If SameText(aPropName, 'Size.Width')  Then aControl.Width  := LFloat Else
         If SameText(aPropName, 'Size.Height') Then aControl.Height := LFloat
         Else
            InjectValue(aControl, aPropName, LFloat);
         End;
      End;

   TValueType.vaIdent, TValueType.vaFalse, TValueType.vaTrue :
      Begin
      LIdent := aReader.ReadIdent;
      If (aControl <> Nil) Then
         Begin
         If SameText(aPropName, 'Align')        Then aControl.Align        := TNeoAlign(GetEnumValue(TypeInfo(TNeoAlign), LIdent)) Else
         If SameText(aPropName, 'Layer')        Then aControl.Layer        := TNeoLayer(GetEnumValue(TypeInfo(TNeoLayer), LIdent)) Else
         If SameText(aPropName, 'Visible')      Then aControl.Visible      := SameText(LIdent, 'True') Else
         If SameText(aPropName, 'Enabled')      Then aControl.Enabled      := SameText(LIdent, 'True') Else
         If SameText(aPropName, 'ClipChildren') Then aControl.ClipChildren := SameText(LIdent, 'True') Else
         If (aControl is TNeoFocusedControl) Then
            Begin
            If SameText(aPropName, 'TabStop')  Then TNeoFocusedControl(aControl).TabStop      := SameText(LIdent, 'True') Else
            If SameText(aPropName, 'CanFocus') Then TNeoFocusedControl(aControl).CanFocusProp := SameText(LIdent, 'True')
            Else
               InjectValue(aControl, aPropName, LIdent);
            End
         Else
            InjectValue(aControl, aPropName, LIdent);
         End;
      End;
   
   TValueType.vaString, TValueType.vaLString, TValueType.vaWString, TValueType.vaUTF8String : 
      Begin
      LIdent := aReader.ReadString; 
      If (aControl <> Nil) And SameText(aPropName, 'Name') Then aControl.Name := LIdent;
      End;

   Else
      Begin
      aReader.SkipValue;
      End;
   End;
End;

Class Procedure TNeoResourceParser.InjectValue(aTarget : TObject; const aPropName : String; const aValue : TValue);
Var
   LContext : TRttiContext;
   LType    : TRttiType;
   LProp    : TRttiProperty;
   LDotPos  : Integer;
   LBase    : String;
   LNext    : String;
   LSubObj  : TValue;
Begin
If aTarget = Nil Then Exit;
LDotPos := Pos('.', aPropName);
If LDotPos > 0 Then
   Begin
   LBase := Copy(aPropName, 1, LDotPos - 1);
   LNext := Copy(aPropName, LDotPos + 1, MaxInt);
   LType := LContext.GetType(aTarget.ClassType);
   LProp := LType.GetProperty(LBase);
   If (LProp <> Nil) And (LProp.IsReadable) Then
      Begin
      LSubObj := LProp.GetValue(aTarget);
      If LSubObj.IsObject Then InjectValue(LSubObj.AsObject, LNext, aValue);
      End;
   End
Else
   Begin
   LType := LContext.GetType(aTarget.ClassType);
   LProp := LType.GetProperty(aPropName);
   If (LProp <> Nil) And (LProp.IsWritable) Then
      Begin
      If (LProp.PropertyType.TypeKind = tkEnumeration) And (aValue.Kind = tkUString) Then
         LProp.SetValue(aTarget, TValue.FromOrdinal(LProp.PropertyType.Handle, GetEnumValue(LProp.PropertyType.Handle, aValue.AsString)))
      Else
         LProp.SetValue(aTarget, aValue);
      End;
   End;
End;

end.
