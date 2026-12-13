(******************************************************************************)
(*                             libPasC-Algorithms                             *)
(* delphi and object pascal library of  common data structures and algorithms *)
(*                 https://github.com/fragglet/c-algorithms                   *)
(*                                                                            *)
(* Copyright (c) 2020 - 2021                                Ivan Semenkov     *)
(* https://github.com/isemenkov/libpasc-algorithms          ivan@semenkov.pro *)
(*                                                          Ukraine           *)
(******************************************************************************)
(*                                                                            *)
(* Permission is hereby  granted, free of  charge, to any  person obtaining a *)
(* copy of this software and associated documentation files (the "Software"), *)
(* to deal in the Software without  restriction, including without limitation *)
(* the rights  to use, copy,  modify, merge, publish, distribute, sublicense, *)
(* and/or  sell copies of  the Software,  and to permit  persons to  whom the *)
(* Software  is  furnished  to  do so, subject  to the following  conditions: *)
(*                                                                            *)
(* The above copyright notice and this permission notice shall be included in *)
(* all copies or substantial portions of the Software.                        *)
(*                                                                            *)
(* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR *)
(* IMPLIED, INCLUDING BUT NOT  LIMITED TO THE WARRANTIES  OF MERCHANTABILITY, *)
(* FITNESS FOR A  PARTICULAR PURPOSE AND  NONINFRINGEMENT. IN NO  EVENT SHALL *)
(* THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER *)
(* LIABILITY,  WHETHER IN AN ACTION OF  CONTRACT, TORT OR  OTHERWISE, ARISING *)
(* FROM,  OUT OF OR  IN  CONNECTION WITH THE  SOFTWARE OR  THE  USE  OR OTHER *)
(* DEALINGS IN THE SOFTWARE.                                                  *)
(*                                                                            *)
(******************************************************************************)
unit container.arraylist;

{$IFDEF FPC}
  {$mode objfpc}{$H+}
{$ENDIF}
{$IFOPT D+}
  {$DEFINE DEBUG}
{$ENDIF}

interface

uses
  SysUtils{$IFDEF USE_OPTIONAL}, utils.optional{$ENDIF}, utils.enumerate
  {$IFNDEF FPC}, utils.functor{$ENDIF};

type
  {$IFNDEF USE_OPTIONAL}
  { ArrayList index is not exists. }
  EIndexOutOfRangeException = class(Exception);
  {$ENDIF}

  { Automatically resizing array.
    ArrayLists are generic arrays of T which automatically increase in size. }
  {$IFDEF FPC}generic{$ENDIF} TArrayList<T; BinaryCompareFunctor
    {$IFNDEF FPC}: constructor, utils.functor.TBinaryFunctor<T,
    Integer>{$ENDIF}> = class
  public
    type
      {$IFDEF USE_OPTIONAL}
      TOptionalValue = {$IFDEF FPC}specialize{$ENDIF} TOptional<T>;
      TOptionalIndex = {$IFDEF FPC}specialize{$ENDIF} TOptional<LongInt>;
      {$ENDIF}
  protected
    type
      TDynArray = array of T;
      PDynArray = ^TDynArray;
      PLength = ^LongInt;
  public
    type
      { TArrayList iterator. }
      TIterator = class; { Fix for FreePascal compiler. }
      TIterator = class ({$IFDEF FPC}specialize{$ENDIF}
        TBidirectionalIterator<T, TIterator>)
      protected
        { Create new iterator for arraylist item entry. }
        {%H-}constructor Create (Arr : PDynArray; Len : PLength; Pos :
          LongInt);
      public
        { Return true if iterator has correct value }
        function HasValue : Boolean; override;

        { Retrieve the previous entry in a list. }
        function Prev : TIterator; override;

        { Retrieve the next entry in a list. }
        function Next : TIterator; override;

        { Return True if we can move to next element. }
        function MoveNext : Boolean; override;

        { Return enumerator for in operator. }
        function GetEnumerator : TIterator; override;

        { Move iterator to the next entry in place. }
        procedure Advance; override;
      protected
        { Get item value. }
        function GetValue : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue
          {$ENDIF}; override;

        { Set new item value. }
        procedure SetValue (AValue : {$IFNDEF USE_OPTIONAL}T{$ELSE}
          TOptionalValue{$ENDIF});

        { Get item index. }
        function GetItemIndex : {$IFNDEF USE_OPTIONAL}LongInt{$ELSE}
          TOptionalIndex{$ENDIF};

        { Return current item iterator and move it to next. }
        function GetCurrent : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue
          {$ENDIF}; override;
      public
        { Read/Write arraylist item value. If value not exists raise
          EIndexOutOfRangeException. }
        property Value : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF}
          read GetValue write SetValue;

        { Get current item index. If value not exists raise
          EIndexOutOfRangeException. }
        property Index : {$IFNDEF USE_OPTIONAL}LongInt{$ELSE}TOptionalIndex
          {$ENDIF} read GetItemIndex;

        property Current : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF}
          read GetCurrent;
      protected
        FArray : PDynArray;
        FLength : PLength;
        FPosition : LongInt;
      end;

  public
    constructor Create (ALength : Cardinal = 0);
    destructor Destroy; override;

    { Append a value to the end of an ArrayList.
      Return true if the request was successful, false if it was not possible to
      allocate more memory for the new entry. }
    function Append (AValue : T) : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Prepend a value to the beginning of an ArrayList.
      Return true if the request was successful, false if it was not possible to
      allocate more memory for the new entry. }
    function Prepend (AValue : T) : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Remove the entry at the specified location in an ArrayList.
      Return true if the request was successful, false if index is not exists. }
    function Remove (AIndex: Cardinal) : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Remove a range of entries at the specified location in an ArrayList.
      Return true if the request was successful, false if not. }
    function RemoveRange (AIndex : LongInt; ALength : LongInt) : Boolean;

    { Insert a value at the specified index in an ArrayList.
      The index where the new value can be inserted is limited by the size of
      the ArrayList.
      Returns false if unsuccessful, else true if successful (due to an invalid
      index or if it was impossible to allocate more memory). }
    function Insert (AIndex : LongInt; AData : T) : Boolean;

    { Find the index of a particular value in an ArrayList.
      Return the index of the value if found, or -1 if not found. }
    function IndexOf (AData : T) : Integer;

    { Retrive the first entry in a arraylist. }
    function FirstEntry : TIterator;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Retrive the last entry in a arraylist. }
    function LastEntry : TIterator;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Remove all entries from an ArrayList. }
    procedure Clear;

    { Sort the values in an ArrayList. }
    procedure Sort;

    { Return true if container is empty. }
    function IsEmpty : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Return enumerator for in operator. }
    function GetEnumerator : TIterator;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    { Reallocate the array to the new size }
    function Enlarge : Boolean;

    { Sort the values in range [ALeft, ARight]. }
    procedure SortInternal (ALeft, ARight : LongInt);

    { Get value by index. }
    function GetValue (AIndex : LongInt) : {$IFNDEF USE_OPTIONAL}T{$ELSE}
      TOptionalValue{$ENDIF};
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Set new value by index. }
    procedure SetValue (AIndex : LongInt; AData : {$IFNDEF USE_OPTIONAL}T
      {$ELSE}TOptionalValue{$ENDIF});
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    var
      FData : TDynArray;
      FLength : LongInt;
      FAlloced : LongInt;
      FCompareFunctor : BinaryCompareFunctor;
  public
    { Read/Write value in an ArrayList. If index not exists raise
      EIndexOutOfRangeException. }
    property Value [AIndex : LongInt] : {$IFNDEF USE_OPTIONAL}T{$ELSE}
      TOptionalValue{$ENDIF} read GetValue write SetValue;

    { Get ArrayList length. }
    property Length : LongInt read FLength;
  end;

implementation

{ TArrayList.TIterator }

constructor TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Create (Arr : PDynArray; Len : PLength; Pos : LongInt);
begin
  FArray := Arr;
  FLength := Len;
  FPosition := Pos;
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.HasValue : Boolean;
begin
  Result := (FPosition >= 0) and (FPosition < FLength^);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Prev : TIterator;
begin
  Result := TIterator.Create(FArray, FLength, FPosition - 1);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Next : TIterator;
begin
  Result := TIterator.Create(FArray, FLength, FPosition + 1);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.MoveNext : Boolean;
begin
  Result := HasValue;
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetEnumerator : TIterator;
begin
  Result := TIterator.Create(FArray, FLength, FPosition);
end;

procedure TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Advance;
begin
  Inc(FPosition);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetValue : {$IFNDEF USE_OPTIONAL}T{$ELSE}
  TOptionalValue{$ENDIF};
begin
  if not HasValue then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EIndexOutOfRangeException.Create('Index out of range.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFDEF USE_OPTIONAL}TOptionalValue.Create({$ENDIF}
    FArray^[FPosition]{$IFDEF USE_OPTIONAL}){$ENDIF};
end;

procedure TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.SetValue (AValue : {$IFNDEF USE_OPTIONAL}T{$ELSE}
  TOptionalValue{$ENDIF});
begin
  if not HasValue then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EIndexOutOfRangeException.Create('Index out of range.');
    {$ELSE}
    Exit;
    {$ENDIF}
  end;

  FArray^[FPosition] := AValue{$IFDEF USE_OPTIONAL}.Unwrap{$ENDIF};
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetItemIndex : {$IFNDEF USE_OPTIONAL}LongInt
  {$ELSE}TOptionalIndex{$ENDIF};
begin
  if not HasValue then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EIndexOutOfRangeException.Create('Index out of range.');
    {$ELSE}
    Exit(TOptionalIndex.Create);
    {$ENDIF}
  end;

  Result := {$IFNDEF USE_OPTIONAL}FPosition{$ELSE}
    TOptionalIndex.Create(FPosition){$ENDIF};
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetCurrent : {$IFNDEF USE_OPTIONAL}T{$ELSE}
  TOptionalValue{$ENDIF};
begin
  Result := GetValue;
  Inc(FPosition);
end;

{ TArrayList }

constructor TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Create(ALength : Cardinal);
begin
  if ALength = 0 then
  begin
    ALength := 16;
  end;

  SetLength(FData, ALength);
  FAlloced := ALength;
  FLength := 0;
  FCompareFunctor := BinaryCompareFunctor.Create;
end;

destructor TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Destroy;
begin
  SetLength(FData, 0);
  FreeAndNil(FCompareFunctor);
  inherited Destroy;
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .GetValue (AIndex : LongInt) : {$IFNDEF USE_OPTIONAL}T
  {$ELSE}TOptionalValue{$ENDIF};
begin
  if (AIndex >= FLength) or (AIndex < 0) then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EIndexOutOfRangeException.Create('Index out of range.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFDEF USE_OPTIONAL}TOptionalValue.Create({$ENDIF}FData[AIndex]
    {$IFDEF USE_OPTIONAL}){$ENDIF};
end;

procedure TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .SetValue (AIndex : LongInt; AData : {$IFNDEF USE_OPTIONAL}
  T{$ELSE}TOptionalValue{$ENDIF});
begin
  if (AIndex >= FLength) or (AIndex < 0) then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EIndexOutOfRangeException.Create('Index out of range.');
    {$ELSE}
    Exit;
    {$ENDIF}
  end;

  FData[AIndex] := AData{$IFDEF USE_OPTIONAL}.Unwrap{$ENDIF};
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Enlarge : Boolean;
var
  NewSize : LongInt;
begin
  if FAlloced < 8 then
    NewSize := 16
  else
    NewSize := FAlloced * 2;

  SetLength(FData, NewSize);
  FAlloced := NewSize;
  Result := True;
end;

procedure TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .SortInternal (ALeft, ARight : LongInt);
var
  i, j, Middle : LongInt;
  Pivot, Tmp : T;
begin
  while ARight - ALeft > 16 do
  begin
    Middle := ALeft + (ARight - ALeft) div 2;

    if FCompareFunctor.Call(FData[Middle], FData[ALeft]) < 0 then
    begin
      Tmp := FData[Middle]; FData[Middle] := FData[ALeft]; FData[ALeft] := Tmp;
    end;
    if FCompareFunctor.Call(FData[ARight], FData[ALeft]) < 0 then
    begin
      Tmp := FData[ARight]; FData[ARight] := FData[ALeft]; FData[ALeft] := Tmp;
    end;
    if FCompareFunctor.Call(FData[ARight], FData[Middle]) < 0 then
    begin
      Tmp := FData[ARight]; FData[ARight] := FData[Middle];
      FData[Middle] := Tmp;
    end;

    Pivot := FData[Middle];
    i := ALeft;
    j := ARight;
    repeat
      while FCompareFunctor.Call(FData[i], Pivot) < 0 do
        Inc(i);
      while FCompareFunctor.Call(Pivot, FData[j]) < 0 do
        Dec(j);
      if i <= j then
      begin
        if i < j then
        begin
          Tmp := FData[i]; FData[i] := FData[j]; FData[j] := Tmp;
        end;
        Inc(i);
        Dec(j);
      end;
    until i > j;

    { Recurse into the smaller part to keep stack depth logarithmic. }
    if j - ALeft < ARight - i then
    begin
      SortInternal(ALeft, j);
      ALeft := i;
    end else
    begin
      SortInternal(i, ARight);
      ARight := j;
    end;
  end;

  for i := ALeft + 1 to ARight do
  begin
    Tmp := FData[i];
    j := i - 1;
    while (j >= ALeft) and (FCompareFunctor.Call(Tmp, FData[j]) < 0) do
    begin
      FData[j + 1] := FData[j];
      Dec(j);
    end;
    FData[j + 1] := Tmp;
  end;
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Insert (AIndex : LongInt; AData : T) : Boolean;
begin
  if (AIndex > FLength) or (AIndex < 0) then
  begin
    Exit(False);
  end;

  if FLength + 1 > FAlloced then
  begin
    if not Enlarge then
    begin
      Exit(False);
    end;
  end;

  if AIndex < FLength then
  begin
    { Slots past FLength are always zeroed, so moving raw bytes keeps managed
      types reference counts intact once the gap is zeroed again. }
    System.Move(FData[AIndex], FData[AIndex + 1], (FLength - AIndex) *
      SizeOf(T));
    FillChar(FData[AIndex], SizeOf(T), 0);
  end;

  FData[AIndex] := AData;
  Inc(FLength);
  Result := True;
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Append (AValue : T) : Boolean;
begin
  Result := Insert(FLength, AValue);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Prepend (AValue : T) : Boolean;
begin
  Result := Insert(0, AValue);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .RemoveRange (AIndex : LongInt; ALength : LongInt) : Boolean;
begin
  if (AIndex < 0) or (ALength < 0) or (AIndex >= FLength) or
    (ALength > FLength - AIndex) then
  begin
    Exit(False);
  end;

  if ALength = 0 then
    Exit(True);

  Finalize(FData[AIndex], ALength);
  if AIndex + ALength < FLength then
  begin
    System.Move(FData[AIndex + ALength], FData[AIndex],
      (FLength - (AIndex + ALength)) * SizeOf(T));
  end;
  FillChar(FData[FLength - ALength], ALength * SizeOf(T), 0);
  Dec(FLength, ALength);
  Result := True;
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Remove (AIndex : Cardinal) : Boolean;
begin
  if AIndex >= Cardinal(FLength) then
    Exit(False);

  Result := RemoveRange(LongInt(AIndex), 1);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .IndexOf (AData : T) : Integer;
var
  i : LongInt;
begin
  for i := 0 to FLength - 1 do
  begin
    if FCompareFunctor.Call(FData[i], AData) = 0 then
    begin
      Exit(i);
    end;
  end;

  Result := -1;
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .FirstEntry : TIterator;
begin
  Result := TIterator.Create(@FData, @FLength, 0);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .LastEntry : TIterator;
begin
  Result := TIterator.Create(@FData, @FLength, FLength - 1);
end;

procedure TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Clear;
begin
  if FLength > 0 then
  begin
    Finalize(FData[0], FLength);
    FillChar(FData[0], FLength * SizeOf(T), 0);
  end;
  FLength := 0;
end;

procedure TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Sort;
begin
  if FLength > 1 then
    SortInternal(0, FLength - 1);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .GetEnumerator : TIterator;
begin
  Result := TIterator.Create(@FData, @FLength, 0);
end;

function TArrayList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .IsEmpty : Boolean;
begin
  Result := (FLength = 0);
end;

end.
