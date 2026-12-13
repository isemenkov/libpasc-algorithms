(******************************************************************************)
(*                             libPasC-Algorithms                             *)
(* delphi and object pascal library of  common data structures and algorithms *)
(*                 https://github.com/fragglet/c-algorithms                   *)
(*                                                                            *)
(* Copyright (c) 2021                                       Ivan Semenkov     *)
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

unit container.sortedarray;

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
  { SortedArray index is not exists. }
  EIndexOutOfRangeException = class(Exception);
  {$ENDIF}

  { A sorted array structure. 
    The TSortedArray is an automatically resizing array which stores its 
    elements in sorted order. Userdefined functions determine the sorting order.
    All operations on a TSortedArray maintain the sorted property. Most 
    operations are done in O(n) time, but searching can be done in O(log n)
    worst case. }
  {$IFDEF FPC}generic{$ENDIF} TSortedArray<T; BinaryCompareFunctor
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
      { TSortedArray iterator. }
      TIterator = class; { Fix for FreePascal compiler. }
      TIterator = class ({$IFDEF FPC}specialize{$ENDIF}
        TBidirectionalIterator<T, TIterator>)
      protected
        { Create new iterator for sorted array item entry. }
        {%H-}constructor Create (Arr : PDynArray; Len : PLength; Pos : 
          LongInt);
      public
        { Return true if iterator has correct value }
        function HasValue : Boolean; override;

        { Retrieve the previous entry in a sorted array. }
        function Prev : TIterator; override;

        { Retrieve the next entry in a sorted array. }
        function Next : TIterator; override;

        { Return True if we can move to next element. }
        function MoveNext : Boolean; override;

        { Return enumerator for in operator. }
        function GetEnumerator : TIterator; override;

        { Move iterator to the next entry in place. }
        procedure Advance; override;
      protected
        { Get item value. }
        function GetValue : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF}; override;

        { Get item index. }
        function GetItemIndex : {$IFNDEF USE_OPTIONAL}LongInt{$ELSE}
          TOptionalIndex{$ENDIF};

        { Return current item iterator and move it to next. }
        function GetCurrent : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF}; override;
      public
        { Read sorted array item value. If value not exists raise 
          EIndexOutOfRangeException. }
        property Value : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF} read GetValue;

        { Get current item index. If value not exists raise 
          EIndexOutOfRangeException. }
        property Index : {$IFNDEF USE_OPTIONAL}LongInt{$ELSE}TOptionalIndex
          {$ENDIF} read GetItemIndex;

        property Current : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF} read GetCurrent;
      protected
        FArray : PDynArray;
        FLength : PLength;
        FPosition : LongInt;
      end;
  public
    constructor Create (ALength : Cardinal = 0);
    destructor Destroy; override;

    { Insert a value into a sorted array while maintaining the sorted 
      property. Equal values are inserted after the existing ones. }
    function Append (AData : T) : Boolean;
      
    { Remove a value from a TSortedArray at a specified index while maintaining 
      the sorted property. }
    procedure Remove (AIndex: Cardinal);
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Remove a range of entities from a TSortedArray while maintaining the 
      sorted property. Invalid ranges are ignored. }
    procedure RemoveRange (AIndex : LongInt; ALength : LongInt);

    { Find the index of the first value equal to AData in a TSortedArray. 
      Return -1 if not found. }
    function IndexOf (AData : T) : Integer;

    { Remove all values from a TSortedArray. }
    procedure Clear;

    { Return true if container is empty. }
    function IsEmpty : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Retrive the first entry in a TSortedArray. }
    function FirstEntry : TIterator;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Retrive the last entry in a TSortedArray. }
    function LastEntry : TIterator;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Return enumerator for in operator. }
    function GetEnumerator : TIterator;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    { Return the first index whose value is not less than AData. }
    function LowerBound (AData : T) : LongInt;

    { Return the first index whose value is greater than AData. }
    function UpperBound (AData : T) : LongInt;

    { Get value by index. }
    function GetValue (AIndex : LongInt) : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    var
      FData : TDynArray;
      FLength : LongInt;
      FAlloced : LongInt;
      FCompareFunctor : BinaryCompareFunctor;
  public
    { Read value in an SortedArray. If index not exists raise
      EIndexOutOfRangeException. }
    property Value [AIndex : LongInt] : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF} read GetValue;

    { Get SortedArray length. }
    property Length : LongInt read FLength;
  end;

implementation

{ TSortedArray.TIterator }

constructor TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Create (Arr : PDynArray; Len : PLength; Pos : LongInt);
begin
  FArray := Arr;
  FLength := Len;
  FPosition := Pos;
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.HasValue : Boolean;
begin
  Result := (FPosition >= 0) and (FPosition < FLength^);
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Prev : TIterator;
begin
  Result := TIterator.Create(FArray, FLength, FPosition - 1);
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Next : TIterator;
begin
  Result := TIterator.Create(FArray, FLength, FPosition + 1); 
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.MoveNext : Boolean;
begin
  Result := HasValue;
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetEnumerator : TIterator;
begin
  Result := TIterator.Create(FArray, FLength, FPosition);
end;

procedure TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Advance;
begin
  Inc(FPosition);
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetValue : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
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

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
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

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetCurrent : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
begin
  Result := GetValue;
  Inc(FPosition);
end;

{ TSortedArray }

constructor TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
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

destructor TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Destroy;
begin
  SetLength(FData, 0);
  FreeAndNil(FCompareFunctor);
  inherited Destroy;
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .GetValue (AIndex : LongInt) : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
begin
  if (AIndex < 0) or (AIndex >= FLength) then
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

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .LowerBound (AData : T) : LongInt;
var
  left, right, middle : LongInt;
begin
  left := 0;
  right := FLength;
  while left < right do
  begin
    middle := left + (right - left) div 2;
    if FCompareFunctor.Call(FData[middle], AData) < 0 then
      left := middle + 1
    else
      right := middle;
  end;
  Result := left;
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .UpperBound (AData : T) : LongInt;
var
  left, right, middle : LongInt;
begin
  left := 0;
  right := FLength;
  while left < right do
  begin
    middle := left + (right - left) div 2;
    if FCompareFunctor.Call(AData, FData[middle]) < 0 then
      right := middle
    else
      left := middle + 1;
  end;
  Result := left;
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Append (AData : T) : Boolean;
var
  index : LongInt;
begin
  index := UpperBound(AData);

  if FLength + 1 > FAlloced then
  begin
    if FAlloced < 8 then
      FAlloced := 16
    else
      FAlloced := FAlloced * 2;
    SetLength(FData, FAlloced);
  end;

  if index < FLength then
  begin
    { Slots past FLength are always zeroed, so moving raw bytes keeps managed
      types reference counts intact once the gap is zeroed again. }
    System.Move(FData[index], FData[index + 1], (FLength - index) * 
      SizeOf(T));
    FillChar(FData[index], SizeOf(T), 0);
  end;

  FData[index] := AData;
  Inc(FLength);
  Result := True;  
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .IndexOf (AData : T) : Integer;
var
  index : LongInt;
begin
  index := LowerBound(AData);
  if (index < FLength) and (FCompareFunctor.Call(FData[index], AData) = 0) then
    Result := index
  else
    Result := -1;
end;

procedure TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Remove (AIndex : Cardinal);
begin
  if AIndex < Cardinal(FLength) then
    RemoveRange(LongInt(AIndex), 1);
end;

procedure TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .RemoveRange (AIndex : LongInt; ALength : LongInt);
begin
  if (AIndex < 0) or (ALength <= 0) or (AIndex >= FLength) or 
    (ALength > FLength - AIndex) then
  begin
    Exit;
  end;

  Finalize(FData[AIndex], ALength);
  if AIndex + ALength < FLength then
  begin
    System.Move(FData[AIndex + ALength], FData[AIndex],
      (FLength - (AIndex + ALength)) * SizeOf(T));
  end;
  FillChar(FData[FLength - ALength], ALength * SizeOf(T), 0);
  Dec(FLength, ALength);
end;

procedure TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Clear;
begin
  if FLength > 0 then
  begin
    Finalize(FData[0], FLength);
    FillChar(FData[0], FLength * SizeOf(T), 0);
  end;
  FLength := 0;
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .FirstEntry : TIterator;
begin
  Result := TIterator.Create(@FData, @FLength, 0);
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .LastEntry : TIterator;
begin
  Result := TIterator.Create(@FData, @FLength, FLength - 1);
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .GetEnumerator : TIterator;
begin
  Result := TIterator.Create(@FData, @FLength, 0);
end;

function TSortedArray{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .IsEmpty : Boolean;
begin
  Result := (FLength = 0);
end;

end.
