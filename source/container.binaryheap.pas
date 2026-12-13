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

unit container.binaryheap;

{$IFDEF FPC}
  {$mode objfpc}{$H+}
{$ENDIF}
{$IFOPT D+}
  {$DEFINE DEBUG}
{$ENDIF}

interface

uses
  SysUtils{$IFDEF USE_OPTIONAL}, utils.optional{$ENDIF}
  {$IFNDEF FPC}, utils.functor{$ENDIF};

type
  {$IFNDEF USE_OPTIONAL}
  { TBinaryHeap is empty. }
  EHeapEmptyException = class(Exception);
  {$ENDIF}

  { Heap type. If a heap is a min heap, the values with the lowest priority are
    stored at the top of the heap and will be the first returned. If a heap is a 
    max heap, the values with the greatest priority are stored at the top of 
    the heap. }
  {$IFDEF FPC}generic{$ENDIF} TMinBinaryHeap<T; BinaryCompareFunctor
    {$IFNDEF FPC}: constructor, utils.functor.TBinaryFunctor<T,
    Integer>{$ENDIF}> = class
  public
    type
      {$IFDEF USE_OPTIONAL}
      TOptionalValue = {$IFDEF FPC}specialize{$ENDIF} TOptional<T>;
      {$ENDIF}
  public
    constructor Create (ALength : Cardinal = 0);
    destructor Destroy; override;

    { Insert a value into a binary heap. }
    function Append (AValue : T) : Boolean;

    { Remove the first value from a binary heap. }
    function Pop : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};

    { Read the first value of a binary heap without removing it. }
    function Peek : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};

    { Find the number of values stored in a binary heap. }
    function NumEntries : Cardinal;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Return true if container is empty. }
    function IsEmpty : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    { Return true if AValue1 must be closer to the top than AValue2. }
    function Before (AValue1, AValue2 : T) : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    FData : array of T;
    FLength : Cardinal;
    FAlloced : Cardinal;
    FCompareFunctor : BinaryCompareFunctor;
  end;

  {$IFDEF FPC}generic{$ENDIF} TMaxBinaryHeap<T; BinaryCompareFunctor
    {$IFNDEF FPC}: constructor, utils.functor.TBinaryFunctor<T,
    Integer>{$ENDIF}> = class
  public
    type
      {$IFDEF USE_OPTIONAL}
      TOptionalValue = {$IFDEF FPC}specialize{$ENDIF} TOptional<T>;
      {$ENDIF}
  public
    constructor Create (ALength : Cardinal = 0);
    destructor Destroy; override;

    { Insert a value into a binary heap. }
    function Append (AValue : T) : Boolean;

    { Remove the first value from a binary heap. }
    function Pop : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};

    { Read the first value of a binary heap without removing it. }
    function Peek : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};

    { Find the number of values stored in a binary heap. }
    function NumEntries : Cardinal;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Return true if container is empty. }
    function IsEmpty : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    { Return true if AValue1 must be closer to the top than AValue2. }
    function Before (AValue1, AValue2 : T) : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    FData : array of T;
    FLength : Cardinal;
    FAlloced : Cardinal;
    FCompareFunctor : BinaryCompareFunctor;
  end;

implementation

{ TMinBinaryHeap }

constructor TMinBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Create (ALength : Cardinal);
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

destructor TMinBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Destroy;
begin
  SetLength(FData, 0);
  FreeAndNil(FCompareFunctor);
  inherited Destroy;
end;

function TMinBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Before (AValue1, AValue2 : T) : Boolean;
begin
  Result := FCompareFunctor.Call(AValue1, AValue2) < 0;
end;

function TMinBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Append (AValue : T) : Boolean;
var
  index, parent : Cardinal;
begin
  if FLength + 1 > FAlloced then
  begin
    FAlloced := FAlloced * 2;
    SetLength(FData, FAlloced);
  end;

  index := FLength;
  Inc(FLength);

  while index > 0 do
  begin
    parent := (index - 1) div 2;
    if not Before(AValue, FData[parent]) then
    begin
      Break;
    end;

    FData[index] := FData[parent];
    index := parent;
  end;

  FData[index] := AValue;
  Result := True;
end;

function TMinBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Pop : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
var
  NewValue : T;
  index, child : Cardinal;
begin
  if FLength = 0 then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EHeapEmptyException.Create('BinaryHeap is empty.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFNDEF USE_OPTIONAL}FData[0]{$ELSE}
    TOptionalValue.Create(FData[0]){$ENDIF};

  Dec(FLength);
  NewValue := FData[FLength];
  FData[FLength] := Default(T);

  if FLength = 0 then
    Exit;

  index := 0;
  while True do
  begin
    child := index * 2 + 1;
    if child >= FLength then
      Break;

    if (child + 1 < FLength) and Before(FData[child + 1], FData[child]) then
      Inc(child);

    if not Before(FData[child], NewValue) then
      Break;

    FData[index] := FData[child];
    index := child;
  end;

  FData[index] := NewValue;
end;

function TMinBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Peek : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
begin
  if FLength = 0 then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EHeapEmptyException.Create('BinaryHeap is empty.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFNDEF USE_OPTIONAL}FData[0]{$ELSE}
    TOptionalValue.Create(FData[0]){$ENDIF};
end;

function TMinBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .NumEntries : Cardinal;
begin
  Result := FLength;
end;

function TMinBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .IsEmpty : Boolean;
begin
  Result := (FLength = 0);
end;

{ TMaxBinaryHeap }

constructor TMaxBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Create (ALength : Cardinal);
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

destructor TMaxBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Destroy;
begin
  SetLength(FData, 0);
  FreeAndNil(FCompareFunctor);
  inherited Destroy;
end;

function TMaxBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Before (AValue1, AValue2 : T) : Boolean;
begin
  Result := FCompareFunctor.Call(AValue1, AValue2) > 0;
end;

function TMaxBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Append (AValue : T) : Boolean;
var
  index, parent : Cardinal;
begin
  if FLength + 1 > FAlloced then
  begin
    FAlloced := FAlloced * 2;
    SetLength(FData, FAlloced);
  end;

  index := FLength;
  Inc(FLength);

  while index > 0 do
  begin
    parent := (index - 1) div 2;
    if not Before(AValue, FData[parent]) then
    begin
      Break;
    end;

    FData[index] := FData[parent];
    index := parent;
  end;

  FData[index] := AValue;
  Result := True;
end;

function TMaxBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Pop : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
var
  NewValue : T;
  index, child : Cardinal;
begin
  if FLength = 0 then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EHeapEmptyException.Create('BinaryHeap is empty.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFNDEF USE_OPTIONAL}FData[0]{$ELSE}
    TOptionalValue.Create(FData[0]){$ENDIF};

  Dec(FLength);
  NewValue := FData[FLength];
  FData[FLength] := Default(T);

  if FLength = 0 then
    Exit;

  index := 0;
  while True do
  begin
    child := index * 2 + 1;
    if child >= FLength then
      Break;

    if (child + 1 < FLength) and Before(FData[child + 1], FData[child]) then
      Inc(child);

    if not Before(FData[child], NewValue) then
      Break;

    FData[index] := FData[child];
    index := child;
  end;

  FData[index] := NewValue;
end;

function TMaxBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .Peek : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
begin
  if FLength = 0 then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EHeapEmptyException.Create('BinaryHeap is empty.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFNDEF USE_OPTIONAL}FData[0]{$ELSE}
    TOptionalValue.Create(FData[0]){$ENDIF};
end;

function TMaxBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .NumEntries : Cardinal;
begin
  Result := FLength;
end;

function TMaxBinaryHeap{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .IsEmpty : Boolean;
begin
  Result := (FLength = 0);
end;

end.
