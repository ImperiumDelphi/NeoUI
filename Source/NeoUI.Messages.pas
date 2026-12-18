Unit NeoUI.Messages;

Interface

Uses
   NeoUI.Maps.Marker;

Type
   INeoUIMessages = Interface
      ['{C58B3A4F-66AE-4395-8EE1-A6B1A832A240}']
      // Botões e Ações Genéricas
      Function Ok(const aValue : String): INeoUIMessages;
      Function Cancelar(const aValue : String): INeoUIMessages;
      Function Sim(const aValue : String): INeoUIMessages;
      Function Nao(const aValue : String): INeoUIMessages;
      Function Selecione(const aValue : String): INeoUIMessages;
      Function SelecionePlaceholder(const aValue : String): INeoUIMessages;

      // Biometria
      Function BioNoDeviceWindows(const aValue : String): INeoUIMessages;
      Function BioAuthFailedWindows(const aValue : String): INeoUIMessages;
      Function BioInvokeErrorWindows(const aValue : String): INeoUIMessages;
      Function BioAuthRequired(const aValue : String): INeoUIMessages;
      Function BioInitErrorWindows(const aValue : String): INeoUIMessages;
      Function BioAuthTitle(const aValue : String): INeoUIMessages;

      // Autenticação (Login)
      Function AuthAppleFailed(const aValue : String): INeoUIMessages;
      Function AuthTokenRenewFailed(const aValue : String): INeoUIMessages;
      Function AuthGoogleFailed(const aValue : String): INeoUIMessages;

      // Marcadores de mapa (nomes exibidos na UI)
      Function MapMarkerDisplayName(const aType : TNeoMapMarkerType; const aValue : String): INeoUIMessages;

   End;

   TNeoUIMessages = Class(TInterfacedObject, INeoUIMessages)
   Strict Private
      Class Var FInstance : INeoUIMessages;

      // Campos Privados Estáticos
      Class Var FOk                   : String;
      Class Var FCancelar             : String;
      Class Var FSim                  : String;
      Class Var FNao                  : String;
      Class Var FSelecione            : String;
      Class Var FSelecionePlaceholder : String;
      
      Class Var FBioNoDeviceWindows   : String;
      Class Var FBioAuthFailedWindows : String;
      Class Var FBioInvokeErrorWindows: String;
      Class Var FBioAuthRequired      : String;
      Class Var FBioInitErrorWindows  : String;
      Class Var FBioAuthTitle         : String;

      Class Var FAuthAppleFailed      : String;
      Class Var FAuthTokenRenewFailed : String;
      Class Var FAuthGoogleFailed     : String;

      Class Var FMapMarkerDisplayNames : array[TNeoMapMarkerType] of String;
   Public
      Class Function Config: INeoUIMessages;
      Class Procedure ResetToDefaults;

      // Acesso Estático Direto (Leitura)
      Class Property PropOk                   : String Read FOk;
      Class Property PropCancelar             : String Read FCancelar;
      Class Property PropSim                  : String Read FSim;
      Class Property PropNao                  : String Read FNao;
      Class Property PropSelecione            : String Read FSelecione;
      Class Property PropSelecionePlaceholder : String Read FSelecionePlaceholder;

      Class Property PropBioNoDeviceWindows   : String Read FBioNoDeviceWindows;
      Class Property PropBioAuthFailedWindows : String Read FBioAuthFailedWindows;
      Class Property PropBioInvokeErrorWindows: String Read FBioInvokeErrorWindows;
      Class Property PropBioAuthRequired      : String Read FBioAuthRequired;
      Class Property PropBioInitErrorWindows  : String Read FBioInitErrorWindows;
      Class Property PropBioAuthTitle         : String Read FBioAuthTitle;

      Class Property PropAuthAppleFailed      : String Read FAuthAppleFailed;
      Class Property PropAuthTokenRenewFailed : String Read FAuthTokenRenewFailed;
      Class Property PropAuthGoogleFailed     : String Read FAuthGoogleFailed;

      Class Function PropMapMarkerDisplayName(const aType : TNeoMapMarkerType): String;

      // Implementação INeoUIMessages (Fluente)
      Function Ok(const aValue : String): INeoUIMessages;
      Function Cancelar(const aValue : String): INeoUIMessages;
      Function Sim(const aValue : String): INeoUIMessages;
      Function Nao(const aValue : String): INeoUIMessages;
      Function Selecione(const aValue : String): INeoUIMessages;
      Function SelecionePlaceholder(const aValue : String): INeoUIMessages;

      Function BioNoDeviceWindows(const aValue : String): INeoUIMessages;
      Function BioAuthFailedWindows(const aValue : String): INeoUIMessages;
      Function BioInvokeErrorWindows(const aValue : String): INeoUIMessages;
      Function BioAuthRequired(const aValue : String): INeoUIMessages;
      Function BioInitErrorWindows(const aValue : String): INeoUIMessages;
      Function BioAuthTitle(const aValue : String): INeoUIMessages;

      Function AuthAppleFailed(const aValue : String): INeoUIMessages;
      Function AuthTokenRenewFailed(const aValue : String): INeoUIMessages;
      Function AuthGoogleFailed(const aValue : String): INeoUIMessages;

      Function MapMarkerDisplayName(const aType : TNeoMapMarkerType; const aValue : String): INeoUIMessages;

   End;

Implementation

Class Function TNeoUIMessages.Config: INeoUIMessages;
Begin
If FInstance = Nil Then
   FInstance := TNeoUIMessages.Create;
Result := FInstance;
End;

Function TNeoUIMessages.Ok(const aValue : String): INeoUIMessages;
Begin
FOk := aValue;
Result := Self;
End;

Function TNeoUIMessages.Cancelar(const aValue : String): INeoUIMessages;
Begin
FCancelar := aValue;
Result := Self;
End;

Function TNeoUIMessages.Sim(const aValue : String): INeoUIMessages;
Begin
FSim := aValue;
Result := Self;
End;

Function TNeoUIMessages.Nao(const aValue : String): INeoUIMessages;
Begin
FNao := aValue;
Result := Self;
End;

Function TNeoUIMessages.Selecione(const aValue : String): INeoUIMessages;
Begin
FSelecione := aValue;
Result := Self;
End;

Function TNeoUIMessages.SelecionePlaceholder(const aValue : String): INeoUIMessages;
Begin
FSelecionePlaceholder := aValue;
Result := Self;
End;

Function TNeoUIMessages.BioNoDeviceWindows(const aValue : String): INeoUIMessages;
Begin
FBioNoDeviceWindows := aValue;
Result := Self;
End;

Function TNeoUIMessages.BioAuthFailedWindows(const aValue : String): INeoUIMessages;
Begin
FBioAuthFailedWindows := aValue;
Result := Self;
End;

Function TNeoUIMessages.BioInvokeErrorWindows(const aValue : String): INeoUIMessages;
Begin
FBioInvokeErrorWindows := aValue;
Result := Self;
End;

Function TNeoUIMessages.BioAuthRequired(const aValue : String): INeoUIMessages;
Begin
FBioAuthRequired := aValue;
Result := Self;
End;

Function TNeoUIMessages.BioInitErrorWindows(const aValue : String): INeoUIMessages;
Begin
FBioInitErrorWindows := aValue;
Result := Self;
End;

Function TNeoUIMessages.BioAuthTitle(const aValue : String): INeoUIMessages;
Begin
FBioAuthTitle := aValue;
Result := Self;
End;

Function TNeoUIMessages.AuthAppleFailed(const aValue : String): INeoUIMessages;
Begin
FAuthAppleFailed := aValue;
Result := Self;
End;

Function TNeoUIMessages.AuthTokenRenewFailed(const aValue : String): INeoUIMessages;
Begin
FAuthTokenRenewFailed := aValue;
Result := Self;
End;

Function TNeoUIMessages.AuthGoogleFailed(const aValue : String): INeoUIMessages;
Begin
FAuthGoogleFailed := aValue;
Result := Self;
End;

Class Function TNeoUIMessages.PropMapMarkerDisplayName(const aType : TNeoMapMarkerType): String;
Begin
Result := FMapMarkerDisplayNames[aType];
If Result = '' Then
   Result := FMapMarkerDisplayNames[TNeoMapMarkerType.Simple];
End;

Function TNeoUIMessages.MapMarkerDisplayName(const aType : TNeoMapMarkerType; const aValue : String): INeoUIMessages;
Begin
FMapMarkerDisplayNames[aType] := aValue;
Result := Self;
End;

Class Procedure TNeoUIMessages.ResetToDefaults;
Begin
// Inicialização padrão em PT-BR
FOk                   := 'Ok';
FCancelar             := 'Cancelar';
FSim                  := 'Sim';
FNao                  := 'Não';
FSelecione            := 'Selecione';
FSelecionePlaceholder := 'Selecione...';
FBioNoDeviceWindows   := 'Nenhum dispositivo de biometria configurado no Windows.';
FBioAuthFailedWindows := 'Falha na autenticação do Windows Hello.';
FBioInvokeErrorWindows:= 'Erro ao invocar a biometria do Windows.';
FBioAuthRequired      := 'Autenticação necessária';
FBioInitErrorWindows  := 'Erro ao inicializar o Windows Hello: ';
FBioAuthTitle         := 'Autenticação';
FAuthAppleFailed      := 'Falha ao autenticar com a Apple: ';
FAuthTokenRenewFailed := 'Não foi possível renovar o token silenciosamente.';
FAuthGoogleFailed     := 'Falha ao autenticar com o Google.';

FMapMarkerDisplayNames[TNeoMapMarkerType.Simple]       := 'Simples';
FMapMarkerDisplayNames[TNeoMapMarkerType.Accident]     := 'Acidente';
FMapMarkerDisplayNames[TNeoMapMarkerType.Fauna]        := 'Fauna';
FMapMarkerDisplayNames[TNeoMapMarkerType.Maintenance]  := 'Manutenção';
FMapMarkerDisplayNames[TNeoMapMarkerType.Landslide]    := 'Deslizamento';
FMapMarkerDisplayNames[TNeoMapMarkerType.Flood]        := 'Inundação';
FMapMarkerDisplayNames[TNeoMapMarkerType.Pothole]      := 'Buraco';
FMapMarkerDisplayNames[TNeoMapMarkerType.RoadDefect]   := 'Defeito na via';
FMapMarkerDisplayNames[TNeoMapMarkerType.ObjectOnRoad] := 'Objeto na pista';
FMapMarkerDisplayNames[TNeoMapMarkerType.RoadClosed]   := 'Via interditada';
FMapMarkerDisplayNames[TNeoMapMarkerType.Home]         := 'Residência';
FMapMarkerDisplayNames[TNeoMapMarkerType.Audio]        := 'Áudio';
FMapMarkerDisplayNames[TNeoMapMarkerType.Photo]        := 'Foto';
FMapMarkerDisplayNames[TNeoMapMarkerType.Video]        := 'Vídeo';
FMapMarkerDisplayNames[TNeoMapMarkerType.Custom]       := 'Personalizado';
End;

Initialization
TNeoUIMessages.ResetToDefaults;

End.
