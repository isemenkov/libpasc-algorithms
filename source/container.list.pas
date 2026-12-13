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

unit container.list;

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
  { List item value not exists. }
  EValueNotExistsException = class(Exception);
  {$ENDIF}

  { Doubly-linked list.
    A doubly-linked list stores a collection of values. Each entry in the list 
    (represented by a pointer a @ref ListEntry structure) contains a link to the 
    next entry and the previous entry. It is therefore possible to iterate over 
    entries in the list in either direction. }
  {$IFDEF FPC}generic{$ENDIF} TList<T; BinaryCompareFunctor
    {$IFNDEF FPC}: constructor, utils.functor.TBinaryFunctor<T, 
    Integer>{$ENDIF}> = class
  protected
    type
      { TList item entry type. }
      PPListEntry = ^PListEntry;
      PListEntry = ^TListEntry;
      TListEntry = record
        Value : T;
        Prev : PListEntry;
        Next : PListEntry; 
      end;
  public
    type
      {$IFDEF USE_OPTIONAL}
      TOptionalValue = {$IFDEF FPC}specialize{$ENDIF} TOptional<T>;
      {$ENDIF}

      { TList iterator. }
      TIterator = class; { Fix for FreePascal compiler. }
      TIterator = class({$IFDEF FPC}specialize{$ENDIF}
        TBidirectionalIterator<T, TIterator>)
      protected
        { Create new iterator for list item entry. }
        {%H-}constructor Create (APFirstNode : PPListEntry; APLastNode : 
          PPListEntry; APLength : PLongWord; AItem : PListEntry);
      public
        { Return true if iterator has correct value }
        function HasValue : Boolean; override;

        { Retrieve the previous entry in a list. }
        function Prev : TIterator; override;

        { Retrieve the next entry in a list. }
        function Next : TIterator; override;

        { Remove an entry from a list. }
        procedure Remove;

        { Insert new entry in prev position. }
        procedure InsertPrev (AData : T);

        { Insert new entry in next position. }
        procedure InsertNext (AData : T);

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

        { Return current item iterator and move it to next. }
        function GetCurrent : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue
          {$ENDIF}; override;
      protected
        var
          { We cann't store pointer to list because generics in pascal it is
            not "real" class see: https://wiki.freepascal.org/Generics 
            
            Other Points
            ============
            1. The compiler parses a generic, but instead of generating code it 
            stores all tokens in a token buffer inside the PPU file.
            2. The compiler parses a specialization; for this it loads the token 
            buffer from the PPU file and parses that again. It replaces the 
            generic parameters (in most examples "T") by the particular given 
            type (e.g. LongInt, TObject).
              The code basically appears as if the same class had been written 
            as the generic but with T replaced by the given type. 
              Therefore in theory there should be no speed differences between a
            "normal" class and a generic one.  

            In this reason we cann't take pointer to list class inside TIterator
            class. But in some methods we need modify original list data, so we
            store pointers to list data. }
          FPFirstNode : PPListEntry;
          FPLastNode : PPListEntry;
          FPLength : PLongWord;

          FItem : PListEntry;
      public
        { Read/Write list item value. If value not exists raise 
          EValueNotExistsException. }
        property Value : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF} 
          read GetValue write SetValue;

        property Current : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF}
          read GetCurrent;
      end;

      TEnumerator = {$IFDEF FPC}specialize{$ENDIF} TEnumerator<T, TIterator>;
  public
    { Create new list. }
    constructor Create;
    { Free an entire list. }
    destructor Destroy; override;

    { Prepend a value to the start of a list.
      Return true if the request was successful, false if it was not possible to 
      allocate more memory for the new entry. }
    function Prepend (AData : T) : Boolean;

    { Append a value to the end of a list. 
      Return true if the request was successful, false if it was not possible to 
      allocate more memory for the new entry. }
    function Append (AData : T) : Boolean;

    { Remove all occurrences of a particular value from a list. Return the 
      number of entries removed from the list. }
    function Remove (AData : T) : Cardinal;

    { Return true if container is empty. }
    function IsEmpty : Boolean;
      {$IFNDEF DEBUG}inline;{$ENDIF}

    { Retrive the first entry in a list. }
    function FirstEntry : TIterator;

    { Retrive the last entry in a list. }
    function LastEntry : TIterator;

    { Retrieve the entry at a specified index in a list. }
    function NthEntry (AIndex : Cardinal) : TIterator;

    { Find the entry for a particular value in a list. }
    function FindEntry (AData : T) : TIterator;

    { Sort a list. }
    procedure Sort;

    { Clear the list. }
    procedure Clear;

    { Return enumerator for in operator. }
    function GetEnumerator : TIterator;
  protected
    { Merge sort ACount entries starting at AList by Next links. Returns the
      first entry of the sorted chain; Prev links are not maintained. }
    function SortInternal (AList : PListEntry; ACount : Cardinal) : PListEntry;
  protected
    var
      FFirstNode : PListEntry;
      FLastNode : PListEntry;     
      FLength : Cardinal;
      FCompareFunctor : BinaryCompareFunctor;
  public
    { Get List length. }
    property Length : Cardinal read FLength;
  end;

implementation

constructor TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Create (APFirstNode : PPListEntry; APLastNode : 
  PPListEntry; APLength : PLongWord; AItem : PListEntry);
begin
  FPFirstNode := APFirstNode;
  FPLastNode := APLastNode;
  FPLength := APLength;
  FItem := AItem;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.HasValue : Boolean;
begin
  Result := FItem <> nil;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Prev : TIterator;
begin
  if FItem = nil then
  begin
    Result := TIterator.Create(FPFirstNode, FPLastNode, FPLength, nil);
    Exit;
  end;

  Result := TIterator.Create(FPFirstNode, FPLastNode, FPLength, FItem^.Prev);
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Next : TIterator;
begin
  if FItem = nil then
  begin
    Result := TIterator.Create(FPFirstNode, FPLastNode, FPLength, nil);
    Exit;
  end;

  Result := TIterator.Create(FPFirstNode, FPLastNode, FPLength, FItem^.Next);
end;

procedure TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Remove;
begin
  if FItem = nil then
  begin
    Exit;
  end;

  if FItem^.Prev = nil then
    FPFirstNode^ := FItem^.Next
  else
    FItem^.Prev^.Next := FItem^.Next;

  if FItem^.Next = nil then
    FPLastNode^ := FItem^.Prev
  else
    FItem^.Next^.Prev := FItem^.Prev;

  Dec(FPLength^);
  Dispose(FItem);
  FItem := nil;
end;

procedure TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.Advance;
begin
  if FItem <> nil then
    FItem := FItem^.Next;
end;

procedure TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.InsertPrev (AData : T);
var
  NewItem : PListEntry;
begin
  if FItem = nil then
    Exit;

  New(NewItem);

  { Insert new entry in list first position. }
  if FItem^.Prev = nil then
  begin
    FItem^.Prev := NewItem;
    NewItem^.Prev := nil;
    NewItem^.Next := FItem;
    FPFirstNode^ := NewItem;
  end else
  { Insert new entry in custom list position }
  begin
    FItem^.Prev^.Next := NewItem;
    NewItem^.Prev := FItem^.Prev;
    FItem^.Prev := NewItem;
    NewItem^.Next := FItem;
  end;
  NewItem^.Value := AData;
  Inc(FPLength^);
end;

procedure TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.InsertNext (AData : T);
var
  NewItem : PListEntry;
begin
  if FItem = nil then
    Exit;

  New(NewItem);

  { Insert new entry is list last position. }
  if FItem^.Next = nil then
  begin
    FItem^.Next := NewItem;
    NewItem^.Prev := FItem;
    NewItem^.Next := nil;
    FPLastNode^ := NewItem;
  end else
  { Insert new entry in custom list position }
  begin
    NewItem^.Next := FItem^.Next;
    FItem^.Next^.Prev := NewItem;
    FItem^.Next := NewItem;
    NewItem^.Prev := FItem;
  end;
  NewItem^.Value := AData;
  Inc(FPLength^);
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.MoveNext : Boolean;
begin
  Result := FItem <> nil;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetEnumerator : TIterator;
begin
  Result := TIterator.Create(FPFirstNode, FPLastNode, FPLength, FItem);
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetValue : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
begin
  if FItem = nil then
  begin
    {$IFNDEF USE_OPTIONAL}
    raise EValueNotExistsException.Create('Value not exists.');
    {$ELSE}
    Exit(TOptionalValue.Create);
    {$ENDIF}
  end;

  Result := {$IFDEF USE_OPTIONAL}TOptionalValue.Create({$ENDIF}FItem^.Value
    {$IFDEF USE_OPTIONAL}){$ENDIF};
end;

procedure TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.SetValue (AValue : {$IFNDEF USE_OPTIONAL}T{$ELSE}
  TOptionalValue{$ENDIF});
begin
  if FItem <> nil then
  begin
    FItem^.Value := {$IFNDEF USE_OPTIONAL}AValue{$ELSE}AValue.Unwrap{$ENDIF};
  end;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .TIterator.GetCurrent : {$IFNDEF USE_OPTIONAL}T{$ELSE}TOptionalValue{$ENDIF};
begin
  Result := GetValue;
  FItem := FItem^.Next;
end;

constructor TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.Create;
begin
  FFirstNode := nil;
  FLastNode := nil;
  FLength := 0;
  FCompareFunctor := BinaryCompareFunctor.Create;
end;

destructor TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.Destroy;
begin
  Clear;
  FreeAndNil(FCompareFunctor);
  inherited Destroy;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.GetEnumerator : 
  TIterator;
begin
  Result := FirstEntry;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.FirstEntry : 
  TIterator;
begin
  Result := TIterator.Create(@FFirstNode, @FLastNode, @FLength, FFirstNode);
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.LastEntry : 
  TIterator;
begin
  Result := TIterator.Create(@FFirstNode, @FLastNode, @FLength, FLastNode);
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.Prepend (AData : 
  T) : Boolean;
var
  NewItem : PListEntry;
begin
  { Create new entry }
  New(NewItem);
  NewItem^.Value := AData;

  { Hook into the list start }
  if FFirstNode <> nil then
  begin
    FFirstNode^.Prev := NewItem;
  end;
  NewItem^.Prev := nil;
  NewItem^.Next := FFirstNode;
  FFirstNode := NewItem;

  { If list is empty, first and last node are the same }
  if FLastNode = nil then
  begin
    FLastNode := FFirstNode;
  end;

  Inc(FLength);
  Result := True;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.Append (AData : 
  T) : Boolean;
var
  NewItem : PListEntry;
begin
  { Create new entry }
  New(NewItem);
  NewItem^.Value := AData;

  if FLastNode <> nil then
  begin
    FLastNode^.Next := NewItem;
  end;
  NewItem^.Prev := FLastNode;
  NewItem^.Next := nil;
  FLastNode := NewItem;

  { If list is empty, first and last node are the same }
  if FFirstNode = nil then
  begin
    FFirstNode := FLastNode;
  end;

  Inc(FLength);
  Result := True;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.NthEntry (AIndex : 
  Cardinal) : TIterator;
var
  Entry : PListEntry;
  i : Cardinal;
begin  
  { Iterate through n list entries to reach the desired entry. Make sure we do 
    not reach the end of the list. }
  Entry := FFirstNode;
  i := 0;
  while (i < AIndex) do
  begin
    if Entry = nil then
    begin
      Result := TIterator.Create(@FFirstNode, @FLastNode, @FLength, nil);
      Exit;
    end;
    Entry := Entry^.Next;
    Inc(i);
  end;

  Result := TIterator.Create(@FFirstNode, @FLastNode, @FLength, Entry);
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.Remove (AData : 
  T) : Cardinal;
var
  Entry, NextEntry : PListEntry;
begin
  Result := 0;
  Entry := FFirstNode;
  while Entry <> nil do
  begin
    NextEntry := Entry^.Next;
    if FCompareFunctor.Call(Entry^.Value, AData) = 0 then
    begin
      if Entry^.Prev = nil then
        FFirstNode := NextEntry
      else
        Entry^.Prev^.Next := NextEntry;

      if NextEntry = nil then
        FLastNode := Entry^.Prev
      else
        NextEntry^.Prev := Entry^.Prev;

      Dispose(Entry);
      Dec(FLength);
      Inc(Result);
    end;
    Entry := NextEntry;
  end;
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.FindEntry (AData : 
  T) : TIterator;
var
  Entry : PListEntry;
begin  
  { Iterate through list entries to find the desired entry. Make sure we do 
    not reach the end of the list. }
  Entry := FFirstNode;
  while (Entry <> nil) do
  begin
    if FCompareFunctor.Call(Entry^.Value, AData) = 0 then
    begin
      Result := TIterator.Create(@FFirstNode, @FLastNode, @FLength, Entry);
      Exit;
    end;
    Entry := Entry^.Next;
  end;

  Result := TIterator.Create(@FFirstNode, @FLastNode, @FLength, nil);
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.IsEmpty : Boolean;
begin
  Result := (Length = 0);
end;

function TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}
  .SortInternal (AList : PListEntry; ACount : Cardinal) : PListEntry;
var
  LeftCount : Cardinal;
  Left, Right, Tail : PListEntry;
  Head : TListEntry;
begin
  if ACount <= 1 then
  begin
    if AList <> nil then
      AList^.Next := nil;
    Exit(AList);
  end;

  LeftCount := ACount div 2;
  Right := AList;
  while LeftCount > 0 do
  begin
    Right := Right^.Next;
    Dec(LeftCount);
  end;

  Left := SortInternal(AList, ACount div 2);
  Right := SortInternal(Right, ACount - ACount div 2);

  Tail := @Head;
  while (Left <> nil) and (Right <> nil) do
  begin
    if FCompareFunctor.Call(Right^.Value, Left^.Value) < 0 then
    begin
      Tail^.Next := Right;
      Right := Right^.Next;
    end else
    begin
      Tail^.Next := Left;
      Left := Left^.Next;
    end;
    Tail := Tail^.Next;
  end;

  if Left <> nil then
    Tail^.Next := Left
  else
    Tail^.Next := Right;

  Result := Head.Next;
end;

procedure TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.Sort;
var
  Prev, Entry : PListEntry;
begin
  if FLength <= 1 then
    Exit;

  FFirstNode := SortInternal(FFirstNode, FLength);

  Prev := nil;
  Entry := FFirstNode;
  while Entry <> nil do
  begin
    Entry^.Prev := Prev;
    Prev := Entry;
    Entry := Entry^.Next;
  end;
  FLastNode := Prev;
end;

procedure TList{$IFNDEF FPC}<T, BinaryCompareFunctor>{$ENDIF}.Clear;
var
  CurrItem, NextItem : PListEntry;
begin
  { Iterate over each entry, freeing each list entry, until the end is reached }
  CurrItem := FFirstNode;
  while CurrItem <> nil do
  begin
    NextItem := CurrItem^.Next;
    Dispose(CurrItem);
    CurrItem := NextItem;
  end;
  
  FFirstNode := nil;
  FLastNode := nil;
  FLength := 0;
end;

end.
