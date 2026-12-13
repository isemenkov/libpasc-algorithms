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

unit container.hashtable;

{$IFDEF FPC}
  {$mode objfpc}{$H+}
{$ENDIF}
{$IFOPT D+}
  {$DEFINE DEBUG}
{$ENDIF}

interface

uses
  SysUtils, utils.pair, utils.enumerate
  {$IFDEF USE_OPTIONAL}, utils.optional{$ENDIF}
  {$IFNDEF FPC}, utils.functor{$ENDIF};

type
  {$IFNDEF USE_OPTIONAL}
  { Key not exists in hash table. }
  EKeyNotExistsException = class(Exception);
  {$ENDIF}

  { A hash table stores a set of values which can be addressed by a key. Given
    the key, the corresponding value can be looked up quickly. }
  {$IFDEF FPC}generic{$ENDIF} THashTable<K; V; KeyBinaryCompareFunctor
    {$IFNDEF FPC}: constructor, utils.functor.TBinaryFunctor<K,
    Integer>{$ENDIF}> = class
  protected
    type
      { Internal hash table entry. }
      PHashTableEntry = ^THashTableEntry;
      THashTableEntry = record
        key : K;
        value : V;
        next : PHashTableEntry;
      end;

      THashTableEntries = array of PHashTableEntry;

      { Internal hash table data. }
      PHashTableStruct = ^THashTableStruct;
      THashTableStruct = record
        table : THashTableEntries;
        entries : Cardinal;
        prime_index : Cardinal;
      end;

    const
      HashTableNumPrimes : Cardinal = 24;

      { This is a set of good hash table prime numbers, from:
        http://planetmath.org/encyclopedia/GoodHashTablePrimes.html
        Each prime is roughly double the previous value, and as far as
        possible from the nearest powers of two. }
      HashTablePrimes : array [0 .. 23] of Cardinal =
      (
        193, 389, 769, 1543, 3079, 6151, 12289, 24593, 49157, 98317, 196613,
        393241, 786433, 1572869, 3145739, 6291469, 12582917, 25165843, 50331653,
        100663319, 201326611, 402653189, 805306457, 1610612741
      );
  public
    type
      { Hash function used to generate hash values for keys used in a hash
        table. }
      THashTableHashFunc = function (Key : K) : Cardinal;

      {$IFDEF USE_OPTIONAL}
      TOptionalValue = {$IFDEF FPC}specialize{$ENDIF} TOptional<V>;
      {$ENDIF}

      TKeyValuePair = {$IFDEF FPC}specialize{$ENDIF} TPair<K, V>;

      { THashTable iterator. }
      TIterator = class;
      TIterator = class ({$IFDEF FPC}specialize{$ENDIF}
        TForwardIterator<TKeyValuePair, TIterator>)
      protected
        { Create new iterator for hashtable item entry. }
        {%H-}constructor Create (HashTable : PHashTableStruct;
          Entry : PHashTableEntry; Chain : Cardinal);

        { Find first non-empty chain starting from AChain. }
        procedure SeekChain (AChain : Cardinal);

        { Get item key. }
        function GetKey : K;

        { Get item value. }
        function GetValue : V; reintroduce;

        { Return current item and move iterator to next. The returned pair is
          owned by the iterator and is valid until the iterator is moved or
          destroyed. }
        function GetCurrent : TKeyValuePair;
          {$IFNDEF USE_OPTIONAL}override;{$ELSE}reintroduce;{$ENDIF}
      public
        destructor Destroy; override;

        { Return true if iterator has correct value }
        function HasValue : Boolean; override;

        { Retrieve the next entry in a hashtable. }
        function Next : TIterator; override;

        { Return True if we can move to next element. }
        function MoveNext : Boolean; override;

        { Return enumerator for in operator. }
        function GetEnumerator : TIterator; override;

        { Move iterator to the next entry in place. }
        procedure Advance; override;

        { Reuturn key value. }
        property Key : K read GetKey;

        { Return value. }
        property Value : V read GetValue;

        property Current : TKeyValuePair read GetCurrent;
      protected
        var
          FHashTable : PHashTableStruct;
          FEntry : PHashTableEntry;
          FChain : Cardinal;
          FPair : TKeyValuePair;
      end;
  public
    { Create a new hash table. }
    constructor Create (HashFunc : THashTableHashFunc);

    { Destroy a hash table. }
    destructor Destroy; override;

    { Insert a value into a hash table, overwriting any existing entry using the
      same key. }
    function Insert (Key : K; Value : V) : Boolean;

    { Look up a value in a hash table by key. }
    function Search (Key : K) : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue
      {$ENDIF};

    { Look up a value in a hash table by key. Return default value if Key not
      exists. }
    function SearchDefault (Key : K; ADefault : V) : V;

    { Return true if key exists in hash table. }
    function HasKey (Key : K) : Boolean;

    { Remove a value from a hash table. }
    function Remove (Key : K) : Boolean;

    { Remove all entries from a hash table. }
    procedure Clear;

    { Return true if container is empty. }
    function IsEmpty : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Retrieve the number of entries in a hash table. }
    function NumEntries : Cardinal;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Retrive the first entry in hashtable. }
    function FirstEntry : TIterator;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Return enumerator for in operator. }
    function GetEnumerator : TIterator;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    { Internal function used to allocate the table on hash table creation and
      when enlarging the table. }
    function HashTableAllocateTable : Boolean;

    { Enlarge the table and rehash all entries. }
    function HashTableEnlarge : Boolean;

    { Find the entry for a key. Return nil if key not exists. }
    function SearchEntry (Key : K) : PHashTableEntry;
  protected
    FHashFunc : THashTableHashFunc;
    FHashTable : PHashTableStruct;
    FCompareFunctor : KeyBinaryCompareFunctor;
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
{$IFDEF HASH_OVERFLOW_CHECKS}{$Q+}{$ENDIF}
{$IFDEF HASH_RANGE_CHECKS}{$R+}{$ENDIF}

{ THashTable.TIterator }

constructor THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.Create (HashTable : PHashTableStruct; Entry : PHashTableEntry;
  Chain : Cardinal);
begin
  FHashTable := HashTable;
  FEntry := Entry;
  FChain := Chain;
  FPair := nil;
end;

destructor THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.Destroy;
begin
  FreeAndNil(FPair);
  inherited Destroy;
end;

procedure THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.SeekChain (AChain : Cardinal);
begin
  FEntry := nil;
  while AChain < Cardinal(System.Length(FHashTable^.table)) do
  begin
    if FHashTable^.table[AChain] <> nil then
    begin
      FEntry := FHashTable^.table[AChain];
      Break;
    end;
    Inc(AChain);
  end;
  FChain := AChain;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.HasValue : Boolean;
begin
  Result := FEntry <> nil;
end;

procedure THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.Advance;
begin
  if FEntry = nil then
    Exit;

  if FEntry^.next <> nil then
    FEntry := FEntry^.next
  else
    SeekChain(FChain + 1);
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.Next : TIterator;
begin
  Result := TIterator.Create(FHashTable, FEntry, FChain);
  Result.Advance;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.MoveNext : Boolean;
begin
  Result := FEntry <> nil;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.GetCurrent : TKeyValuePair;
begin
  if FEntry = nil then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EKeyNotExistsException.Create('Key not exists.');
    {$ELSE}
    Exit(nil);
    {$ENDIF}
  end;

  if FPair = nil then
    FPair := TKeyValuePair.Create(FEntry^.key, FEntry^.value)
  else
  begin
    FPair.First := FEntry^.key;
    FPair.Second := FEntry^.value;
  end;

  Result := FPair;
  Advance;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.GetKey : K;
begin
  if FEntry = nil then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EKeyNotExistsException.Create('Key not exists.');
    {$ELSE}
    Exit(Default(K));
    {$ENDIF}
  end;

  Result := FEntry^.key;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.GetValue : V;
begin
  if FEntry = nil then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EKeyNotExistsException.Create('Key not exists.');
    {$ELSE}
    Exit(Default(V));
    {$ENDIF}
  end;

  Result := FEntry^.value;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .TIterator.GetEnumerator : TIterator;
begin
  Result := TIterator.Create(FHashTable, FEntry, FChain);
end;

{ THashTable }

constructor THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .Create(HashFunc : THashTableHashFunc);
begin
  FHashFunc := HashFunc;
  FCompareFunctor := KeyBinaryCompareFunctor.Create;

  New(FHashTable);
  FHashTable^.entries := 0;
  FHashTable^.prime_index := 0;
  HashTableAllocateTable;
end;

destructor THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .Destroy;
begin
  Clear;
  Dispose(FHashTable);
  FHashTable := nil;
  FreeAndNil(FCompareFunctor);

  inherited Destroy;
end;

procedure THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .Clear;
var
  rover, next : PHashTableEntry;
  i : Cardinal;
begin
  for i := 0 to Cardinal(System.Length(FHashTable^.table)) - 1 do
  begin
    rover := FHashTable^.table[i];
    while rover <> nil do
    begin
      next := rover^.next;
      Dispose(rover);
      rover := next;
    end;
    FHashTable^.table[i] := nil;
  end;
  FHashTable^.entries := 0;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .HashTableAllocateTable : Boolean;
var
  new_table_size : Cardinal;
begin
  { Determine the table size based on the current prime index. An attempt is
    made here to ensure sensible behavior if the maximum prime is exceeded, but
    in practice other things are likely to break long before that happens. }
  if FHashTable^.prime_index < HashTableNumPrimes then
  begin
    new_table_size := HashTablePrimes[FHashTable^.prime_index];
  end else
  begin
    new_table_size := FHashTable^.entries * 10;
  end;

  FHashTable^.table := nil;
  SetLength(FHashTable^.table, new_table_size);
  Result := True;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .HashTableEnlarge : Boolean;
var
  old_table : THashTableEntries;
  rover, next : PHashTableEntry;
  index, i : Cardinal;
begin
  old_table := FHashTable^.table;
  Inc(FHashTable^.prime_index);
  HashTableAllocateTable;

  for i := 0 to Cardinal(System.Length(old_table)) - 1 do
  begin
    rover := old_table[i];
    while rover <> nil do
    begin
      next := rover^.next;
      index := FHashFunc(rover^.key) mod
        Cardinal(System.Length(FHashTable^.table));
      rover^.next := FHashTable^.table[index];
      FHashTable^.table[index] := rover;
      rover := next;
    end;
  end;

  Result := True;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .SearchEntry (Key : K) : PHashTableEntry;
begin
  Result := FHashTable^.table[FHashFunc(Key) mod
    Cardinal(System.Length(FHashTable^.table))];
  while Result <> nil do
  begin
    if FCompareFunctor.Call(Result^.key, Key) = 0 then
      Exit;
    Result := Result^.next;
  end;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .Insert (Key : K; Value : V) : Boolean;
var
  entry : PHashTableEntry;
  index : Cardinal;
begin
  entry := SearchEntry(Key);
  if entry <> nil then
  begin
    entry^.value := Value;
    Exit(True);
  end;

  { If there are too many items in the table with respect to the table size, the
    number of hash collisions increases and performance decreases. Enlarge the
    table size to prevent this happening }
  if (QWord(FHashTable^.entries) * 3) >=
    QWord(System.Length(FHashTable^.table)) then
  begin
    if not HashTableEnlarge then
    begin
      Exit(False);
    end;
  end;

  index := FHashFunc(Key) mod Cardinal(System.Length(FHashTable^.table));

  New(entry);
  entry^.key := Key;
  entry^.value := Value;
  entry^.next := FHashTable^.table[index];
  FHashTable^.table[index] := entry;
  Inc(FHashTable^.entries);

  Result := True;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .Search (Key : K) : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue{$ENDIF};
var
  entry : PHashTableEntry;
begin
  entry := SearchEntry(Key);
  if entry = nil then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EKeyNotExistsException.Create('Key not exists.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFDEF USE_OPTIONAL}TOptionalValue.Create({$ENDIF}entry^.value
    {$IFDEF USE_OPTIONAL}){$ENDIF};
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .SearchDefault (Key : K; ADefault : V) : V;
var
  entry : PHashTableEntry;
begin
  entry := SearchEntry(Key);
  if entry = nil then
    Exit(ADefault);

  Result := entry^.value;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .HasKey (Key : K) : Boolean;
begin
  Result := SearchEntry(Key) <> nil;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .Remove (Key : K) : Boolean;
var
  rover : ^PHashTableEntry;
  entry : PHashTableEntry;
begin
  rover := @FHashTable^.table[FHashFunc(Key) mod
    Cardinal(System.Length(FHashTable^.table))];
  while rover^ <> nil do
  begin
    if FCompareFunctor.Call(rover^^.key, Key) = 0 then
    begin
      entry := rover^;
      rover^ := entry^.next;
      Dispose(entry);
      Dec(FHashTable^.entries);
      Exit(True);
    end;
    rover := @rover^^.next;
  end;

  Result := False;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .NumEntries : Cardinal;
begin
  Result := FHashTable^.entries;
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .IsEmpty : Boolean;
begin
  Result := (FHashTable^.entries = 0);
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .FirstEntry : TIterator;
begin
  Result := TIterator.Create(FHashTable, nil, 0);
  Result.SeekChain(0);
end;

function THashTable{$IFNDEF FPC}<K, V, KeyBinaryCompareFunctor>{$ENDIF}
  .GetEnumerator : TIterator;
begin
  Result := FirstEntry;
end;

end.
