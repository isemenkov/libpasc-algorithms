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

unit container.trie;

{$IFDEF FPC}
  {$mode objfpc}{$H+}
{$ENDIF}
{$IFOPT D+}
  {$DEFINE DEBUG}
{$ENDIF}

interface

uses
  SysUtils{$IFDEF USE_OPTIONAL}, utils.optional{$ENDIF};

type
  {$IFNDEF USE_OPTIONAL}
  { Item key value not exists. }
  EKeyNotExistsException = class(Exception);
  {$ENDIF}

  { A trie is a data structure which provides fast mappings from strings to
    values. }
  {$IFDEF FPC}generic{$ENDIF} TTrie<V> = class
  {$IFDEF USE_OPTIONAL}
  public
    type
      TOptionalValue = {$IFDEF FPC}specialize{$ENDIF} TOptional<V>;
  {$ENDIF}
  public
    { Create a new trie. }
    constructor Create;

    { Destroy a trie. }
    destructor Destroy; override;

    { Insert a new key-value pair into a trie, overwriting the value of an
      existing key. Return true if the value was inserted successfully. }
    function Insert (Key : AnsiString; Value : V) : Boolean;

    { Insert a new key-value pair into a trie. The key is a sequence of bytes. }
    function InsertBinary (Key : PByte; KeyLength : Integer; Value : V) :
      Boolean;

    { Look up a value from its key in a trie. }
    function Search (Key : AnsiString) : {$IFNDEF USE_OPTIONAL}V{$ELSE}
      TOptionalValue{$ENDIF};
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Look up a value from its key in a trie. Return default value if Key not
      exists. }
    function SearchDefault (Key : AnsiString; ADefault : V) : V;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Look up a value from its key in a trie. The key is a sequence of bytes. }
    function SearchBinary (Key : PByte; KeyLength : Integer) :
      {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue{$ENDIF};

    { Look up a value from its key in a trie. The key is a sequence of bytes.
      Return default value if Key not exists. }
    function SearchBinaryDefault (Key : PByte; KeyLength : Integer; ADefault :
      V) : V;

    { Return true if key exists in a trie. }
    function HasKey (Key : AnsiString) : Boolean;

    { Remove an entry from a trie. }
    function Remove (Key : AnsiString) : Boolean;

    { Remove an entry from a trie. The key is a sequence of bytes. }
    function RemoveBinary (Key : PByte; KeyLength : Integer) : Boolean;

    { Find the number of entries in a trie. }
    function NumEntries : Cardinal;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Return true if container is empty. }
    function IsEmpty : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  protected
    type
      PPTrieNode = ^PTrieNode;
      PTrieNode = ^TTrieNode;
      TTrieNode = record
        data : V;
        has_value : Boolean;
        ptr : Pointer;
        { Number of keys stored in this node and its subtree. }
        use_count : Cardinal;
        next : array [0 .. 255] of PTrieNode;
      end;

      PTrieStruct = ^TTrieStruct;
      TTrieStruct = record
        root_node : PTrieNode;
      end;
  protected
    FTrie : PTrieStruct;
  protected
    { Find the node that stores the key value. Return nil if the key not
      exists. }
    function FindEnd (Key : AnsiString) : PTrieNode;
    function FindEndBinary (Key : PByte; KeyLength : Integer) : PTrieNode;
  private
    procedure ListPush (list : PPTrieNode; node : PTrieNode);
      {$IFNDEF DEBUG}inline;{$ENDIF}
    function ListPop (list : PPTrieNode) : PTrieNode;
      {$IFNDEF DEBUG}inline;{$ENDIF}
  end;

implementation

procedure TTrie{$IFNDEF FPC}<V>{$ENDIF}.ListPush (list : PPTrieNode;
  node : PTrieNode);
begin
  node^.ptr := list^;
  list^ := node;
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.ListPop (list : PPTrieNode) :
  PTrieNode;
begin
  Result := list^;
  list^ := Result^.ptr;
end;

constructor TTrie{$IFNDEF FPC}<V>{$ENDIF}.Create;
begin
  New(FTrie);
  FTrie^.root_node := nil;
end;

destructor TTrie{$IFNDEF FPC}<V>{$ENDIF}.Destroy;
var
  free_list, node : PTrieNode;
  i : Integer;
begin
  free_list := nil;

  if FTrie^.root_node <> nil then
    ListPush(@free_list, FTrie^.root_node);

  while free_list <> nil do
  begin
    node := ListPop(@free_list);

    for i := 0 to 255 do
    begin
      if node^.next[i] <> nil then
        ListPush(@free_list, node^.next[i]);
    end;

    Dispose(node);
  end;

  Dispose(FTrie);
  inherited Destroy;
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.FindEnd (Key : AnsiString) : PTrieNode;
begin
  Result := FindEndBinary(PByte(PAnsiChar(Key)), System.Length(Key));
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.FindEndBinary (Key : PByte; KeyLength :
  Integer) : PTrieNode;
var
  i : Integer;
begin
  Result := FTrie^.root_node;
  i := 0;
  while (Result <> nil) and (i < KeyLength) do
  begin
    Result := Result^.next[Key[i]];
    Inc(i);
  end;

  if (Result <> nil) and (not Result^.has_value) then
    Result := nil;
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.Insert (Key : AnsiString; Value : V) :
  Boolean;
begin
  Result := InsertBinary(PByte(PAnsiChar(Key)), System.Length(Key), Value);
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.InsertBinary (Key : PByte; KeyLength :
  Integer; Value : V) : Boolean;
var
  rover : PPTrieNode;
  node : PTrieNode;
  i : Integer;
begin
  if KeyLength < 0 then
    Exit(False);

  node := FindEndBinary(Key, KeyLength);
  if node <> nil then
  begin
    node^.data := Value;
    Exit(True);
  end;

  rover := @(FTrie^.root_node);
  for i := 0 to KeyLength do
  begin
    node := rover^;
    if node = nil then
    begin
      New(node);
      node^.has_value := False;
      node^.ptr := nil;
      node^.use_count := 0;
      FillChar(node^.next, SizeOf(node^.next), 0);
      rover^ := node;
    end;

    Inc(node^.use_count);

    if i = KeyLength then
    begin
      node^.data := Value;
      node^.has_value := True;
    end else
    begin
      rover := @(node^.next[Key[i]]);
    end;
  end;

  Result := True;
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.Remove (Key : AnsiString) : Boolean;
begin
  Result := RemoveBinary(PByte(PAnsiChar(Key)), System.Length(Key));
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.RemoveBinary (Key : PByte; KeyLength :
  Integer) : Boolean;
var
  node, next : PTrieNode;
  last_next_ptr : PPTrieNode;
  i : Integer;
begin
  if (KeyLength < 0) or (FindEndBinary(Key, KeyLength) = nil) then
    Exit(False);

  { Once a node use count drops to zero all following nodes on the path are
    freed too, so only the first freed node has to be unlinked. }
  node := FTrie^.root_node;
  last_next_ptr := @(FTrie^.root_node);
  for i := 0 to KeyLength do
  begin
    if i < KeyLength then
      next := node^.next[Key[i]]
    else
    begin
      next := nil;
      node^.has_value := False;
      node^.data := Default(V);
    end;

    Dec(node^.use_count);

    if node^.use_count = 0 then
    begin
      if last_next_ptr <> nil then
      begin
        last_next_ptr^ := nil;
        last_next_ptr := nil;
      end;
      Dispose(node);
    end else if i < KeyLength then
    begin
      last_next_ptr := @(node^.next[Key[i]]);
    end;

    node := next;
  end;

  Result := True;
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.Search (Key : AnsiString) :
  {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue{$ENDIF};
begin
  Result := SearchBinary(PByte(PAnsiChar(Key)), System.Length(Key));
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.SearchDefault (Key : AnsiString;
  ADefault : V) : V;
begin
  Result := SearchBinaryDefault(PByte(PAnsiChar(Key)), System.Length(Key),
    ADefault);
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.SearchBinary (Key : PByte; KeyLength :
  Integer) : {$IFNDEF USE_OPTIONAL}V{$ELSE}TOptionalValue{$ENDIF};
var
  node : PTrieNode;
begin
  node := FindEndBinary(Key, KeyLength);
  if node = nil then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EKeyNotExistsException.Create('Key not exists.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFDEF USE_OPTIONAL}TOptionalValue.Create({$ENDIF}node^.data
    {$IFDEF USE_OPTIONAL}){$ENDIF};
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.SearchBinaryDefault (Key : PByte;
  KeyLength : Integer; ADefault : V) : V;
var
  node : PTrieNode;
begin
  node := FindEndBinary(Key, KeyLength);
  if node = nil then
    Exit(ADefault);

  Result := node^.data;
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.HasKey (Key : AnsiString) : Boolean;
begin
  Result := FindEnd(Key) <> nil;
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.NumEntries : Cardinal;
begin
  if FTrie^.root_node <> nil then
    Result := FTrie^.root_node^.use_count
  else
    Result := 0;
end;

function TTrie{$IFNDEF FPC}<V>{$ENDIF}.IsEmpty : Boolean;
begin
  Result := (NumEntries = 0);
end;

end.
