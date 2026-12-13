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

unit container.orderedset;

{$IFDEF FPC}
  {$mode objfpc}{$H+}
{$ENDIF}
{$IFOPT D+}
  {$DEFINE DEBUG}
{$ENDIF}

interface

uses
  SysUtils, utils.enumerate {$IFDEF USE_OPTIONAL}, utils.optional{$ENDIF}
  {$IFNDEF FPC}, utils.functor{$ENDIF};

type
  {$IFNDEF USE_OPTIONAL}
  { Value not exists. }
  EValueNotExistsException = class(Exception);
  {$ENDIF}

  { A set stores a collection of values.  Each value can only exist once in the 
    set. }
  {$IFDEF FPC}generic{$ENDIF} TOrderedSet<V; BinaryCompareFunctor
    {$IFNDEF FPC}: constructor, utils.functor.TBinaryFunctor<V, 
    Integer>{$ENDIF}> = class
  protected
    type
      { Internal set entry. }
      POrderedSetEntry = ^TOrderedSetEntry;
      TOrderedSetEntry = record
        data : V;
        next : POrderedSetEntry;
      end;

      TOrderedSetEntries = array of POrderedSetEntry;

      { Internal set data. }
      POrderedSetStruct = ^TOrderedSetStruct;
      TOrderedSetStruct = record
        table : TOrderedSetEntries;
        entries : Cardinal;
        prime_index : Cardinal;
      end;

    const
      OrderedSetNumPrimes : Cardinal = 24;

      { This is a set of good hash table prime numbers, from:
        http://planetmath.org/encyclopedia/GoodHashTablePrimes.html
        Each prime is roughly double the previous value, and as far as possible 
        from the nearest powers of two. }
      OrderedSetPrimes : array [0 .. 23] of Cardinal =
      (
        193, 389, 769, 1543, 3079, 6151, 12289, 24593, 49157, 98317, 196613, 
        393241, 786433, 1572869, 3145739, 6291469, 12582917, 25165843, 50331653, 
        100663319, 201326611, 402653189, 805306457, 1610612741
      ); 
  public
    type
      { Hash function used to generate hash values for values. }
      THashOrderedSetFunc = function (Value : V) : Cardinal;

      {$IFDEF USE_OPTIONAL}
      TOptionalValue = {$IFDEF FPC}specialize{$ENDIF} TOptional<V>;
      {$ENDIF}  

      { TOrderedSet iterator. }
      TIterator = class; { Fix for FreePascal compiler. }
      TIterator = class({$IFDEF FPC}specialize{$ENDIF} 
        TForwardIterator<V, TIterator>)
      protected
        { Create new iterator for orderedset item entry. }
        {%H-}constructor Create (OrderedSet : POrderedSetStruct; 
          Entry : POrderedSetEntry; Chain : Cardinal);

        { Find first non-empty chain starting from AChain. }
        procedure SeekChain (AChain : Cardinal);
      public
        { Return true if iterator has correct value }
        function HasValue : Boolean; override;

        { Retrieve the next entry in a orderedset. }
        function Next : TIterator; override;

        { Move iterator to the next entry in place. }
        procedure Advance; override;
      protected
        { Get item value. }
        function GetValue : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue
          {$ENDIF}; override;

        { Return current item iterator and move it to next. }
        function GetCurrent : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue
          {$ENDIF};  override;
      public
        { Return True if we can move to next element. }
        function MoveNext : Boolean; override;

        { Return enumerator for in operator. }
        function GetEnumerator : TIterator; override;

        { Get value. If value not exists raise EValueNotExistsException. }
        property Value : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue{$ENDIF}
          read GetValue;

        property Current : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue{$ENDIF}
          read GetCurrent;
      protected
        var
          FOrderedSet : POrderedSetStruct;
          FEntry : POrderedSetEntry;
          FChain : Cardinal;
      end;

      TEnumerator = {$IFDEF FPC}specialize{$ENDIF} TEnumerator<V, TIterator>;
  public
    { Create a new set. }
    constructor Create (HashFunc : THashOrderedSetFunc);

    { Destroy a set. }
    destructor Destroy; override;

    { Add a value to a set. Return true if the value was added, false if it 
      already exists in the set. }
    function Insert (Value : V) : Boolean;

    { Remove a value from a set. Return true if the value was removed, false if 
      the value was not found in the set. }
    function Remove (Value : V) : Boolean;

    { Remove all values from a set. }
    procedure Clear;

    { Retrieve the number of entries in a set. }
    function NumEntries : Cardinal;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Query if a particular value is in a set. }
    function HasValue (Value : V) : Boolean;

    { Return true if container is empty. }
    function IsEmpty : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Perform a union of two sets.
      A new set containing all values which are in the first or second sets, or 
      nil if it was not possible to allocate memory for the new set. }
    function Union (OrderedSet : {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<V, BinaryCompareFunctor>) : {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<V, BinaryCompareFunctor>;

    { Perform an intersection of two sets.
      A new set containing all values which are in both set, or nil if it 
      was not possible to allocate memory for the new set. }
    function Intersection (OrderedSet : {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<V, BinaryCompareFunctor>) : {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<V, BinaryCompareFunctor>;

    { Retrive the first entry in orderedset. }
    function FirstEntry : TIterator; 
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Return enumerator for in operator. }
    function GetEnumerator : TIterator; 
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    { Internal function used to allocate the ordered set on creation and when 
      enlarging the table. }
    function OrderedSetAllocateTable : Boolean;

    { Enlarge the table and rehash all entries. }
    function OrderedSetEnlarge : Boolean;

    { Return bucket index for a value. }
    function BucketIndex (Value : V) : Cardinal;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    FHashFunc : THashOrderedSetFunc;
    FOrderedSet : POrderedSetStruct;
    FCompareFunctor : BinaryCompareFunctor;
  end;

  { Generate a hash key for a pointer. The value pointed at by the pointer is 
    not used, only the pointer itself. }
  function HashPointer(location : Pointer) : Cardinal;

  { Generate a hash key for an integer. }
  function HashInteger(location : Integer) : Cardinal;

  { Generate a hash key from a string. }
  function HashString(location : String) : Cardinal;

  { Generate a hash key from a string, ignoring the case of letters. }
  function HashStringNoCase(location : String) : Cardinal;

implementation

{$IFOPT Q+}{$DEFINE HASH_OVERFLOW_CHECKS}{$ENDIF}
{$IFOPT R+}{$DEFINE HASH_RANGE_CHECKS}{$ENDIF}
{$Q-}{$R-}
function HashPointer(location : Pointer) : Cardinal;
begin
  {$IFDEF CPU64}
  Result := Cardinal(PtrUInt(location) xor (PtrUInt(location) shr 32));
  {$ELSE}
  Result := Cardinal(PtrUInt(location));
  {$ENDIF}
end;

function HashInteger(location : Integer) : Cardinal;
begin
  Result := Cardinal(location);
end;

function HashString(location : String) : Cardinal;
var
  i : Integer;
begin
  Result := 5381;
  for i := 1 to Length(location) do
  begin
    Result := (Result shl 5) + Result + Ord(location[i]);
  end;
end;

function HashStringNoCase(location : String) : Cardinal;
begin
  Result := HashString(AnsiLowerCase(location));
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .BucketIndex (Value : V) : Cardinal;
begin
  Result := FHashFunc(Value) mod Cardinal(System.Length(FOrderedSet^.table));
end;
{$IFDEF HASH_OVERFLOW_CHECKS}{$Q+}{$ENDIF}
{$IFDEF HASH_RANGE_CHECKS}{$R+}{$ENDIF}

{ TOrderedSet.TIterator }

constructor TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Create (OrderedSet : POrderedSetStruct; Entry : POrderedSetEntry;
  Chain : Cardinal);
begin
  FOrderedSet := OrderedSet;
  FEntry := Entry;
  FChain := Chain;
end;

procedure TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.SeekChain (AChain : Cardinal);
begin
  FEntry := nil;
  while AChain < Cardinal(System.Length(FOrderedSet^.table)) do
  begin
    if FOrderedSet^.table[AChain] <> nil then
    begin
      FEntry := FOrderedSet^.table[AChain];
      Break;
    end;
    Inc(AChain);
  end;
  FChain := AChain;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.HasValue : Boolean;
begin
  Result := FEntry <> nil;
end;

procedure TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Advance;
begin
  if FEntry = nil then
    Exit;

  if FEntry^.next <> nil then
    FEntry := FEntry^.next
  else
    SeekChain(FChain + 1);
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Next : TIterator;
begin
  Result := TIterator.Create(FOrderedSet, FEntry, FChain);
  Result.Advance;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.MoveNext : Boolean;
begin
  Result := FEntry <> nil;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetCurrent : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue{$ENDIF};
begin
  Result := GetValue;
  Advance;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetValue : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue{$ENDIF};
begin
  if FEntry = nil then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EValueNotExistsException.Create('Value not exists.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFDEF USE_OPTIONAL}TOptionalValue.Create({$ENDIF}FEntry^.data
    {$IFDEF USE_OPTIONAL}){$ENDIF};
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetEnumerator : TIterator;
begin
  Result := TIterator.Create(FOrderedSet, FEntry, FChain);
end;

{ TOrderedSet }

constructor TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}.Create 
  (HashFunc : THashOrderedSetFunc);
begin
  FHashFunc := HashFunc;
  FCompareFunctor := BinaryCompareFunctor.Create;

  New(FOrderedSet);
  FOrderedSet^.entries := 0;
  FOrderedSet^.prime_index := 0;
  OrderedSetAllocateTable;
end;

destructor TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}.Destroy;
begin
  Clear;
  Dispose(FOrderedSet);
  FOrderedSet := nil;
  FreeAndNil(FCompareFunctor);

  inherited Destroy;
end;

procedure TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}.Clear;
var
  rover, next : POrderedSetEntry;
  i : Cardinal;
begin
  for i := 0 to Cardinal(System.Length(FOrderedSet^.table)) - 1 do
  begin
    rover := FOrderedSet^.table[i];
    while rover <> nil do
    begin
      next := rover^.next;
      Dispose(rover);
      rover := next;
    end;
    FOrderedSet^.table[i] := nil;
  end;
  FOrderedSet^.entries := 0;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .OrderedSetAllocateTable : Boolean;
var
  new_table_size : Cardinal;
begin
  { Determine the table size based on the current prime index. An attempt is 
    made here to ensure sensible behavior if the maximum prime is exceeded, but 
    in practice other things are likely to break long before that happens. }
  if FOrderedSet^.prime_index < OrderedSetNumPrimes then
  begin
    new_table_size := OrderedSetPrimes[FOrderedSet^.prime_index];
  end else
  begin
    new_table_size := FOrderedSet^.entries * 10;
  end;

  FOrderedSet^.table := nil;
  SetLength(FOrderedSet^.table, new_table_size);
  Result := True;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .OrderedSetEnlarge : Boolean;
var
  old_table : TOrderedSetEntries;
  rover, next : POrderedSetEntry;
  index, i : Cardinal;
begin
  old_table := FOrderedSet^.table;
  Inc(FOrderedSet^.prime_index);
  OrderedSetAllocateTable;

  for i := 0 to Cardinal(System.Length(old_table)) - 1 do
  begin
    rover := old_table[i];
    while rover <> nil do
    begin
      next := rover^.next;
      index := BucketIndex(rover^.data);
      rover^.next := FOrderedSet^.table[index];
      FOrderedSet^.table[index] := rover;
      rover := next;
    end;
  end;

  Result := True;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .Insert (Value : V) : Boolean;
var
  newentry : POrderedSetEntry;
  index : Cardinal;
begin
  if HasValue(Value) then
  begin
    Exit(False);
  end;

  { The hash table becomes less efficient as the number of entries increases. 
    Check if the percentage used becomes large. }
  if (QWord(FOrderedSet^.entries) * 3) >= 
    QWord(System.Length(FOrderedSet^.table)) then
  begin
    if not OrderedSetEnlarge then
    begin
      Exit(False);
    end;
  end;

  index := BucketIndex(Value);

  New(newentry);
  newentry^.data := Value;
  newentry^.next := FOrderedSet^.table[index];
  FOrderedSet^.table[index] := newentry;
  Inc(FOrderedSet^.entries);

  Result := True;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}.Remove 
  (Value : V) : Boolean;
var
  rover : ^POrderedSetEntry;
  entry : POrderedSetEntry;
begin
  rover := @FOrderedSet^.table[BucketIndex(Value)];
  while rover^ <> nil do
  begin
    if FCompareFunctor.Call(rover^^.data, Value) = 0 then
    begin
      entry := rover^;
      rover^ := entry^.next;
      Dec(FOrderedSet^.entries);
      Dispose(entry);
      Exit(True);
    end;
    rover := @rover^^.next;
  end;

  Result := False;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}.HasValue 
  (Value : V) : Boolean;
var 
  rover : POrderedSetEntry;
begin
  rover := FOrderedSet^.table[BucketIndex(Value)];
  while rover <> nil do
  begin
    if FCompareFunctor.Call(rover^.data, Value) = 0 then
    begin
      Exit(True);
    end;
    rover := rover^.next;
  end;

  Result := False;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}.NumEntries : 
  Cardinal;
begin
  Result := FOrderedSet^.entries;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}.IsEmpty :
  Boolean;
begin
  Result := (FOrderedSet^.entries = 0);
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}.FirstEntry : 
  TIterator;
begin
  Result := TIterator.Create(FOrderedSet, nil, 0);
  Result.SeekChain(0);
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .GetEnumerator : TIterator;
begin
  Result := FirstEntry;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .Union (OrderedSet : {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<V, BinaryCompareFunctor>) : {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<V, BinaryCompareFunctor>;
var
  i : Cardinal;
  rover : POrderedSetEntry;
begin
  Result := TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
    .Create(FHashFunc);

  for i := 0 to Cardinal(System.Length(FOrderedSet^.table)) - 1 do
  begin
    rover := FOrderedSet^.table[i];
    while rover <> nil do
    begin
      Result.Insert(rover^.data);
      rover := rover^.next;
    end;
  end;

  for i := 0 to Cardinal(System.Length(OrderedSet.FOrderedSet^.table)) - 1 do
  begin
    rover := OrderedSet.FOrderedSet^.table[i];
    while rover <> nil do
    begin
      Result.Insert(rover^.data);
      rover := rover^.next;
    end;
  end;
end;

function TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
  .Intersection (OrderedSet : {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<V, BinaryCompareFunctor>) : {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<V, BinaryCompareFunctor>;
var
  i : Cardinal;
  rover : POrderedSetEntry;
begin
  Result := TOrderedSet{$IFNDEF FPC}<V, BinaryCompareFunctor>{$ENDIF}
    .Create(FHashFunc);

  for i := 0 to Cardinal(System.Length(FOrderedSet^.table)) - 1 do
  begin
    rover := FOrderedSet^.table[i];
    while rover <> nil do
    begin
      if OrderedSet.HasValue(rover^.data) then
        Result.Insert(rover^.data);
      rover := rover^.next;
    end;
  end;
end;

end.
