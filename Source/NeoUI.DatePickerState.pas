unit NeoUI.DatePickerState;

interface

uses
   System.SysUtils, System.Classes, System.DateUtils, System.Math;

type
   TNeoDatePickerViewMode = (vmDays, vmMonths, vmYears);

   { Componente arquitetural: Delegação Customizada para Quaisquer Dias/Anos Livres na Tela }
   INeoSelectableDates = interface
      ['{8E1A7CD4-1B59-42E1-BA37-97DF8AC83808}']
      Function IsSelectableDate(const aDate: TDateTime): Boolean;
      Function IsSelectableYear(const aYear: Integer): Boolean;
   end;

   { O Cérebro Invisível de Interações do Calendário Unitário }
   TNeoDatePickerState = class
   private
      FSelectedDate    : TDateTime;
      FDisplayedMonth  : TDateTime;
      FSelectableDates : INeoSelectableDates;
      FViewMode        : TNeoDatePickerViewMode;
      FOnStateChange   : TNotifyEvent;
      
      Procedure SetSelectedDate(const aValue: TDateTime);
      Procedure SetViewMode    (const aValue: TNeoDatePickerViewMode);
   public
      Constructor Create;
      Destructor  Destroy; Override;

      Procedure NavigateToMonth(const aDate: TDateTime);
      Function  IsDateSelectable(const aDate: TDateTime): Boolean;

      Property SelectedDate    : TDateTime          Read FSelectedDate    Write SetSelectedDate;
      Property DisplayedMonth  : TDateTime             Read FDisplayedMonth  Write FDisplayedMonth;
      Property SelectableDates : INeoSelectableDates    Read FSelectableDates Write FSelectableDates;
      Property ViewMode        : TNeoDatePickerViewMode Read FViewMode        Write SetViewMode;
      Property OnStateChange   : TNotifyEvent          Read FOnStateChange   Write FOnStateChange;
   end;

   { O Cérebro Invisível para Seleções em Bloco (Range) }
   TNeoDateRangePickerState = class
   private
      FSelectedStartDate : TDateTime;
      FSelectedEndDate   : TDateTime;
      FDisplayedMonth    : TDateTime;
      FSelectableDates   : INeoSelectableDates;
      FViewMode          : TNeoDatePickerViewMode;
      FOnStateChange     : TNotifyEvent;
      
      Procedure SetSelectedStartDate(const aValue: TDateTime);
      Procedure SetSelectedEndDate  (const aValue: TDateTime);
      Procedure SetViewMode         (const aValue: TNeoDatePickerViewMode);
   public
      Constructor Create;
      Destructor  Destroy; Override;

      Procedure SetSelection    (const aStartDate, aEndDate: TDateTime);
      Procedure NavigateToMonth (const aDate: TDateTime);
      Function  IsDateSelectable(const aDate: TDateTime): Boolean;

      Property SelectedStartDate : TDateTime          Read FSelectedStartDate Write SetSelectedStartDate;
      Property SelectedEndDate   : TDateTime             Read FSelectedEndDate   Write SetSelectedEndDate;
      Property DisplayedMonth    : TDateTime             Read FDisplayedMonth    Write FDisplayedMonth;
      Property SelectableDates   : INeoSelectableDates    Read FSelectableDates   Write FSelectableDates;
      Property ViewMode          : TNeoDatePickerViewMode Read FViewMode          Write SetViewMode;
      Property OnStateChange     : TNotifyEvent          Read FOnStateChange     Write FOnStateChange;
   end;

   TNeoDefaultSelectableDates = class(TInterfacedObject, INeoSelectableDates)
   public
      Function IsSelectableDate(const aDate: TDateTime): Boolean;
      Function IsSelectableYear(const aYear: Integer): Boolean;
   end;

implementation

{ TNeoDefaultSelectableDates }

Function TNeoDefaultSelectableDates.IsSelectableDate(const aDate: TDateTime): Boolean;
Begin
Result := True;
End;

Function TNeoDefaultSelectableDates.IsSelectableYear(const aYear: Integer): Boolean;
Begin
Result := True;
End;

{ TNeoDatePickerState }

Constructor TNeoDatePickerState.Create;
Begin
Inherited Create;
FSelectedDate    := 0;
FDisplayedMonth  := StartOfTheMonth(Now);
FViewMode        := vmDays;
FSelectableDates := TNeoDefaultSelectableDates.Create;
End;

Destructor TNeoDatePickerState.Destroy;
Begin
FSelectableDates := Nil;
Inherited;
End;

Procedure TNeoDatePickerState.NavigateToMonth(const aDate: TDateTime);
Begin
FDisplayedMonth := StartOfTheMonth(aDate);
If Assigned(FOnStateChange) Then
   Begin
   FOnStateChange(Self);
   End;
End;

Function TNeoDatePickerState.IsDateSelectable(const aDate: TDateTime): Boolean;
Begin
If Assigned(FSelectableDates) Then
   Begin
   Result := FSelectableDates.IsSelectableDate(aDate);
   End
Else
   Begin
   Result := True;
   End;
End;

Procedure TNeoDatePickerState.SetSelectedDate(const aValue: TDateTime);
Begin
If Not System.Math.SameValue(FSelectedDate, aValue, 0.001) Then
   Begin
   FSelectedDate := aValue;
   If Assigned(FOnStateChange) Then
      Begin
      FOnStateChange(Self);
      End;
   End;
End;

Procedure TNeoDatePickerState.SetViewMode(const aValue: TNeoDatePickerViewMode);
Begin
If FViewMode <> aValue Then
   Begin
   FViewMode := aValue;
   If Assigned(FOnStateChange) Then FOnStateChange(Self);
   End;
End;

{ TNeoDateRangePickerState }

Constructor TNeoDateRangePickerState.Create;
Begin
Inherited Create;
FSelectedStartDate := 0;
FSelectedEndDate   := 0;
FDisplayedMonth    := StartOfTheMonth(Now);
FViewMode          := vmDays;
FSelectableDates   := TNeoDefaultSelectableDates.Create;
End;

Destructor TNeoDateRangePickerState.Destroy;
Begin
FSelectableDates := Nil;
Inherited;
End;

Procedure TNeoDateRangePickerState.SetViewMode(const aValue: TNeoDatePickerViewMode);
Begin
If FViewMode <> aValue Then
   Begin
   FViewMode := aValue;
   If Assigned(FOnStateChange) Then FOnStateChange(Self);
   End;
End;

Procedure TNeoDateRangePickerState.SetSelection(const aStartDate, aEndDate: TDateTime);
Begin
FSelectedStartDate := aStartDate;
FSelectedEndDate   := aEndDate;
If Assigned(FOnStateChange) Then
   Begin
   FOnStateChange(Self);
   End;
End;

Procedure TNeoDateRangePickerState.SetSelectedStartDate(const aValue: TDateTime);
Begin
If Not System.Math.SameValue(FSelectedStartDate, aValue, 0.001) Then
   Begin
   FSelectedStartDate := aValue;
   If Assigned(FOnStateChange) Then
      Begin
      FOnStateChange(Self);
      End;
   End;
End;

Procedure TNeoDateRangePickerState.SetSelectedEndDate(const aValue: TDateTime);
Begin
If Not System.Math.SameValue(FSelectedEndDate, aValue, 0.001) Then
   Begin
   FSelectedEndDate := aValue;
   If Assigned(FOnStateChange) Then
      Begin
      FOnStateChange(Self);
      End;
   End;
End;

Procedure TNeoDateRangePickerState.NavigateToMonth(const aDate: TDateTime);
Begin
FDisplayedMonth := StartOfTheMonth(aDate);
If Assigned(FOnStateChange) Then
   Begin
   FOnStateChange(Self);
   End;
End;

Function TNeoDateRangePickerState.IsDateSelectable(const aDate: TDateTime): Boolean;
Begin
If Assigned(FSelectableDates) Then
   Begin
   Result := FSelectableDates.IsSelectableDate(aDate);
   End
Else
   Begin
   Result := True;
   End;
End;

end.
