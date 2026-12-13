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

unit testcase_regressions;

{$IFDEF FPC}
  {$mode objfpc}{$H+}
{$ENDIF}

interface

uses
  Classes, SysUtils, utils.functor, container.arraylist, container.list,
  container.avltree, container.binaryheap, container.queue,
  container.hashtable, container.orderedset, container.sortedarray,
  container.trie, container.memorybuffer, container.multiarray,
  container.multihash
  {$IFDEF FPC}, fpcunit, testregistry{$ELSE}, TestFramework{$ENDIF};

type
  { Fails a test which leaves heap memory allocated. }
  TLeakCheckTestCase = class(TTestCase)
  protected
    procedure SetUp; override;
    {$IFDEF FPC}
    procedure RunTest; override;
    {$ENDIF}
  public
    {$IFNDEF FPC}
    procedure AssertTrue (ACondition : Boolean);
    procedure AssertFalse (ACondition : Boolean);
    procedure AssertEquals (Expected, Actual : Integer); overload;
    procedure AssertEquals (Expected, Actual : String); overload;
    {$ENDIF}
  end;

  TArrayListRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure Sort_Random_IsSorted;
    procedure Sort_SortedAndReversed_IsSorted;
    procedure Sort_AllEqual_KeepsValues;
    procedure Strings_InsertRemoveClear_KeepValues;
    procedure Value_IndexEqualsLength_Raises;
    procedure SetValue_IndexEqualsLength_Raises;
    procedure Iterator_PastEnd_Raises;
    procedure RemoveRange_InvalidRange_ReturnFalse;
    procedure Iterator_SeesAppendedItems;
  end;

  TListRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure IteratorRemove_SingleItem_ClearsLastEntry;
    procedure Sort_UpdatesLastEntryAndPrevLinks;
    procedure Sort_LargeSortedInput_IsSorted;
    procedure Sort_IsStable;
    procedure Remove_AllOccurrences_UpdatesEnds;
    procedure Insert_OnEmptyIterator_DoesNothing;
    procedure Strings_AppendSortClear;
  end;

  TAvlTreeRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure Remove_RandomOrder_KeepsTreeValid;
    procedure Insert_ExistingKey_ReplacesValue;
    procedure Iterator_InOrder_IsSorted;
    procedure Iterator_PrevNext_Navigate;
    procedure Strings_InsertRemove;
  end;

  TBinaryHeapRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure MinHeap_PopRandom_IsAscending;
    procedure MaxHeap_PopRandom_IsDescending;
    procedure Strings_PushPop;
    procedure Peek_ReturnsTopWithoutRemoving;
  end;

  TQueueRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure Destroy_NonEmptyStrings_FreesEntries;
  end;

  THashTableRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure Insert_ManyItems_SearchAll;
    procedure Insert_ExistingKey_KeepsNumEntries;
    procedure Iterator_VisitsEveryEntryOnce;
    procedure HashString_EmptyAndCase;
    procedure StringKeys_InsertSearchRemove;
    procedure Clear_RemovesEverything;
  end;

  TOrderedSetRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure Insert_ManyItems_IterateAll;
    procedure UnionIntersection_ManyItems;
    procedure Iterator_Empty_HasNoValue;
  end;

  TSortedArrayRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure Append_Random_IsSorted;
    procedure IndexOf_PresentAndAbsent;
    procedure IndexOf_Duplicates_ReturnFirst;
    procedure Value_IndexEqualsLength_Raises;
    procedure RemoveRange_InvalidRange_Ignored;
    procedure Strings_AppendRemove;
  end;

  TTrieRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure Prefix_IsNotAKey;
    procedure Prefix_InsertedAfterLongerKey;
    procedure Remove_Prefix_KeepsLongerKey;
    procedure Insert_ExistingKey_KeepsNumEntries;
    procedure EmptyKey_InsertSearchRemove;
    procedure BinaryKey_WithZeroBytes;
    procedure StringValues_InsertRemove;
  end;

  TMemoryBufferRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure SetBufferAllocSize_GrowAndShrink;
    procedure SetBufferDataSize_BeyondAlloc_Grows;
    procedure AppendData_GrowsFromZeroAlloc;
  end;

  TMultiArrayRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure RemoveAndClear_FreeInnerArrays;
    procedure Insert_InvalidIndex_ReturnFalse;
  end;

  TMultiHashRegressionTestCase = class(TLeakCheckTestCase)
  published
    procedure Insert_ReturnTrue;
    procedure Remove_FreesValues;
    procedure SearchDefault_MissingKey_ReturnsDefault;
  end;

implementation

type
  TIntArrayList = {$IFDEF FPC}specialize{$ENDIF} TArrayList<Integer,
    TCompareFunctorInteger>;
  TStrArrayList = {$IFDEF FPC}specialize{$ENDIF} TArrayList<String,
    TCompareFunctorString>;
  TIntList = {$IFDEF FPC}specialize{$ENDIF} TList<Integer,
    TCompareFunctorInteger>;
  TStrList = {$IFDEF FPC}specialize{$ENDIF} TList<String,
    TCompareFunctorString>;
  TIntAvlTree = {$IFDEF FPC}specialize{$ENDIF} TAvlTree<Integer, Integer,
    TCompareFunctorInteger>;
  TStrAvlTree = {$IFDEF FPC}specialize{$ENDIF} TAvlTree<String, String,
    TCompareFunctorString>;
  TIntMinHeap = {$IFDEF FPC}specialize{$ENDIF} TMinBinaryHeap<Integer,
    TCompareFunctorInteger>;
  TIntMaxHeap = {$IFDEF FPC}specialize{$ENDIF} TMaxBinaryHeap<Integer,
    TCompareFunctorInteger>;
  TStrMinHeap = {$IFDEF FPC}specialize{$ENDIF} TMinBinaryHeap<String,
    TCompareFunctorString>;
  TStrQueue = {$IFDEF FPC}specialize{$ENDIF} TQueue<String>;
  TIntHashTable = {$IFDEF FPC}specialize{$ENDIF} THashTable<Integer, Integer,
    TCompareFunctorInteger>;
  TStrHashTable = {$IFDEF FPC}specialize{$ENDIF} THashTable<String, String,
    TCompareFunctorString>;
  TIntOrderedSet = {$IFDEF FPC}specialize{$ENDIF} TOrderedSet<Integer,
    TCompareFunctorInteger>;
  TIntSortedArray = {$IFDEF FPC}specialize{$ENDIF} TSortedArray<Integer,
    TCompareFunctorInteger>;
  TStrSortedArray = {$IFDEF FPC}specialize{$ENDIF} TSortedArray<String,
    TCompareFunctorString>;
  TIntTrie = {$IFDEF FPC}specialize{$ENDIF} TTrie<Integer>;
  TStrTrie = {$IFDEF FPC}specialize{$ENDIF} TTrie<String>;
  TIntMultiArray = {$IFDEF FPC}specialize{$ENDIF} TMultiArray<Integer,
    TCompareFunctorInteger>;
  TIntMultiHash = {$IFDEF FPC}specialize{$ENDIF} TMultiHash<Integer, Integer,
    TCompareFunctorInteger, TCompareFunctorInteger>;

  { Compares only the tens of a value, so values with equal tens are equal. }
  TTensCompareFunctor = class
    ({$IFDEF FPC}specialize{$ENDIF} TBinaryFunctor<Integer, Integer>)
  public
    function Call (AValue1, AValue2 : Integer) : Integer; override;
  end;

  TTensList = {$IFDEF FPC}specialize{$ENDIF} TList<Integer,
    TTensCompareFunctor>;

function TTensCompareFunctor.Call (AValue1, AValue2 : Integer) : Integer;
begin
  Result := (AValue1 div 10) - (AValue2 div 10);
end;

function HashIntegerKey (AValue : Integer) : Cardinal;
begin
  Result := container.hashtable.HashInteger(AValue);
end;

function HashStringKey (AValue : String) : Cardinal;
begin
  Result := container.hashtable.HashString(AValue);
end;

function HashSetInteger (AValue : Integer) : Cardinal;
begin
  Result := container.orderedset.HashInteger(AValue);
end;

procedure Shuffle (var AValues : array of Integer);
var
  i, j, tmp : Integer;
begin
  for i := High(AValues) downto 1 do
  begin
    j := Random(i + 1);
    tmp := AValues[i];
    AValues[i] := AValues[j];
    AValues[j] := tmp;
  end;
end;

{ TLeakCheckTestCase }

procedure TLeakCheckTestCase.SetUp;
begin
  inherited SetUp;
  RandSeed := 20201213;
end;

{$IFDEF FPC}
procedure TLeakCheckTestCase.RunTest;
var
  HeapUsed : PtrUInt;
begin
  HeapUsed := GetFPCHeapStatus.CurrHeapUsed;
  inherited RunTest;
  if GetFPCHeapStatus.CurrHeapUsed <> HeapUsed then
    Fail(Format('Heap leak: %d bytes', 
      [PtrInt(GetFPCHeapStatus.CurrHeapUsed) - PtrInt(HeapUsed)]));
end;
{$ENDIF}

{$IFNDEF FPC}
procedure TLeakCheckTestCase.AssertTrue (ACondition : Boolean);
begin
  CheckTrue(ACondition);
end;

procedure TLeakCheckTestCase.AssertFalse (ACondition : Boolean);
begin
  CheckFalse(ACondition);
end;

procedure TLeakCheckTestCase.AssertEquals (Expected, Actual : Integer);
begin
  CheckEquals(Expected, Actual);
end;

procedure TLeakCheckTestCase.AssertEquals (Expected, Actual : String);
begin
  CheckEquals(Expected, Actual);
end;
{$ENDIF}

{ TArrayListRegressionTestCase }

procedure TArrayListRegressionTestCase.Sort_Random_IsSorted;
var
  List : TIntArrayList;
  i : Integer;
begin
  List := TIntArrayList.Create;
  try
    for i := 0 to 9999 do
      List.Append(Random(1000));

    List.Sort;

    AssertEquals(10000, List.Length);
    for i := 1 to List.Length - 1 do
      AssertTrue(List.Value[i - 1] <= List.Value[i]);
  finally
    List.Free;
  end;
end;

procedure TArrayListRegressionTestCase.Sort_SortedAndReversed_IsSorted;
var
  List : TIntArrayList;
  i : Integer;
begin
  List := TIntArrayList.Create;
  try
    for i := 0 to 99999 do
      List.Append(i);
    List.Sort;
    for i := 0 to 99999 do
      AssertEquals(i, List.Value[i]);

    List.Clear;
    for i := 99999 downto 0 do
      List.Append(i);
    List.Sort;
    for i := 0 to 99999 do
      AssertEquals(i, List.Value[i]);
  finally
    List.Free;
  end;
end;

procedure TArrayListRegressionTestCase.Sort_AllEqual_KeepsValues;
var
  List : TIntArrayList;
  i : Integer;
begin
  List := TIntArrayList.Create;
  try
    for i := 0 to 9999 do
      List.Append(7);
    List.Sort;
    AssertEquals(10000, List.Length);
    for i := 0 to List.Length - 1 do
      AssertEquals(7, List.Value[i]);
  finally
    List.Free;
  end;
end;

procedure TArrayListRegressionTestCase.Strings_InsertRemoveClear_KeepValues;
var
  List : TStrArrayList;
  i : Integer;
begin
  List := TStrArrayList.Create(2);
  try
    for i := 0 to 99 do
      List.Append(IntToStr(i));
    List.Prepend('first');
    List.Insert(50, 'middle');

    AssertEquals(102, List.Length);
    AssertEquals('first', List.Value[0]);
    AssertEquals('0', List.Value[1]);
    AssertEquals('middle', List.Value[50]);
    AssertEquals('49', List.Value[51]);
    AssertEquals('99', List.Value[101]);

    AssertTrue(List.Remove(50));
    AssertTrue(List.RemoveRange(0, 10));
    AssertEquals(91, List.Length);
    AssertEquals('9', List.Value[0]);
    AssertEquals('99', List.Value[90]);

    List.Value[0] := 'replaced';
    AssertEquals('replaced', List.Value[0]);

    List.Sort;
    AssertEquals('10', List.Value[0]);

    List.Clear;
    AssertTrue(List.IsEmpty);
    List.Append('again');
    AssertEquals('again', List.Value[0]);
  finally
    List.Free;
  end;
end;

procedure TArrayListRegressionTestCase.Value_IndexEqualsLength_Raises;
var
  List : TIntArrayList;
  Raised : Boolean;
begin
  List := TIntArrayList.Create;
  try
    List.Append(1);
    Raised := False;
    try
      AssertEquals(0, List.Value[1]);
    except
      on container.arraylist.EIndexOutOfRangeException do
        Raised := True;
    end;
    AssertTrue(Raised);
  finally
    List.Free;
  end;
end;

procedure TArrayListRegressionTestCase.SetValue_IndexEqualsLength_Raises;
var
  List : TIntArrayList;
  Raised : Boolean;
begin
  List := TIntArrayList.Create;
  try
    List.Append(1);
    Raised := False;
    try
      List.Value[1] := 5;
    except
      on container.arraylist.EIndexOutOfRangeException do
        Raised := True;
    end;
    AssertTrue(Raised);
    AssertEquals(1, List.Length);
  finally
    List.Free;
  end;
end;

procedure TArrayListRegressionTestCase.Iterator_PastEnd_Raises;
var
  List : TIntArrayList;
  Iterator : TIntArrayList.TIterator;
  Raised : Boolean;
begin
  List := TIntArrayList.Create;
  Iterator := nil;
  try
    List.Append(1);
    Iterator := List.FirstEntry;
    Iterator.Advance;
    AssertFalse(Iterator.HasValue);

    Raised := False;
    try
      AssertEquals(0, Iterator.Value);
    except
      on container.arraylist.EIndexOutOfRangeException do
        Raised := True;
    end;
    AssertTrue(Raised);
  finally
    Iterator.Free;
    List.Free;
  end;
end;

procedure TArrayListRegressionTestCase.RemoveRange_InvalidRange_ReturnFalse;
var
  List : TIntArrayList;
begin
  List := TIntArrayList.Create;
  try
    List.Append(1);
    List.Append(2);
    AssertFalse(List.RemoveRange(0, -1));
    AssertFalse(List.RemoveRange(-1, 1));
    AssertFalse(List.RemoveRange(1, 2));
    AssertFalse(List.RemoveRange(2, 0));
    AssertFalse(List.Remove(2));
    AssertEquals(2, List.Length);
  finally
    List.Free;
  end;
end;

procedure TArrayListRegressionTestCase.Iterator_SeesAppendedItems;
var
  List : TIntArrayList;
  Iterator : TIntArrayList.TIterator;
  i, Count : Integer;
begin
  List := TIntArrayList.Create(1);
  Iterator := List.FirstEntry;
  try
    for i := 1 to 100 do
      List.Append(i);

    Count := 0;
    while Iterator.HasValue do
    begin
      Inc(Count);
      AssertEquals(Count, Iterator.Value);
      Iterator.Advance;
    end;
    AssertEquals(100, Count);
  finally
    Iterator.Free;
    List.Free;
  end;
end;

{ TListRegressionTestCase }

procedure TListRegressionTestCase.IteratorRemove_SingleItem_ClearsLastEntry;
var
  List : TIntList;
  Iterator : TIntList.TIterator;
begin
  List := TIntList.Create;
  try
    List.Append(1);
    Iterator := List.FirstEntry;
    Iterator.Remove;
    Iterator.Free;

    AssertTrue(List.IsEmpty);
    Iterator := List.LastEntry;
    AssertFalse(Iterator.HasValue);
    Iterator.Free;

    List.Append(2);
    Iterator := List.LastEntry;
    AssertEquals(2, Iterator.Value);
    Iterator.Free;
    Iterator := List.FirstEntry;
    AssertEquals(2, Iterator.Value);
    Iterator.Free;
  finally
    List.Free;
  end;
end;

procedure TListRegressionTestCase.Sort_UpdatesLastEntryAndPrevLinks;
var
  List : TIntList;
  Iterator, Prev : TIntList.TIterator;
  Expected : Integer;
begin
  List := TIntList.Create;
  try
    List.Append(5);
    List.Append(1);
    List.Append(4);
    List.Append(2);
    List.Append(3);
    List.Sort;

    Expected := 5;
    Iterator := List.LastEntry;
    while Iterator.HasValue do
    begin
      AssertEquals(Expected, Iterator.Value);
      Dec(Expected);
      Prev := Iterator.Prev;
      Iterator.Free;
      Iterator := Prev;
    end;
    Iterator.Free;
    AssertEquals(0, Expected);

    List.Append(6);
    Iterator := List.LastEntry;
    AssertEquals(6, Iterator.Value);
    Iterator.Free;
    AssertEquals(6, Integer(List.Length));
  finally
    List.Free;
  end;
end;

procedure TListRegressionTestCase.Sort_LargeSortedInput_IsSorted;
var
  List : TIntList;
  Iterator : TIntList.TIterator;
  i : Integer;
begin
  List := TIntList.Create;
  try
    for i := 0 to 199999 do
      List.Append(i);
    List.Sort;

    i := 0;
    Iterator := List.FirstEntry;
    while Iterator.HasValue do
    begin
      AssertEquals(i, Iterator.Value);
      Inc(i);
      Iterator.Advance;
    end;
    Iterator.Free;
    AssertEquals(200000, i);
  finally
    List.Free;
  end;
end;

procedure TListRegressionTestCase.Sort_IsStable;
const
  Values : array [0 .. 5] of Integer = (21, 10, 22, 11, 20, 12);
  Expected : array [0 .. 5] of Integer = (10, 11, 12, 21, 22, 20);
var
  List : TTensList;
  Iterator : TTensList.TIterator;
  i : Integer;
begin
  List := TTensList.Create;
  try
    for i := Low(Values) to High(Values) do
      List.Append(Values[i]);
    List.Sort;

    i := 0;
    Iterator := List.FirstEntry;
    while Iterator.HasValue do
    begin
      AssertEquals(Expected[i], Iterator.Value);
      Inc(i);
      Iterator.Advance;
    end;
    Iterator.Free;
    AssertEquals(6, i);
  finally
    List.Free;
  end;
end;

procedure TListRegressionTestCase.Remove_AllOccurrences_UpdatesEnds;
var
  List : TIntList;
  Iterator : TIntList.TIterator;
begin
  List := TIntList.Create;
  try
    List.Append(1);
    List.Append(2);
    List.Append(1);
    List.Append(3);
    List.Append(1);

    AssertEquals(3, Integer(List.Remove(1)));
    AssertEquals(2, Integer(List.Length));

    Iterator := List.FirstEntry;
    AssertEquals(2, Iterator.Value);
    Iterator.Free;
    Iterator := List.LastEntry;
    AssertEquals(3, Iterator.Value);
    Iterator.Free;

    AssertEquals(1, Integer(List.Remove(2)));
    AssertEquals(1, Integer(List.Remove(3)));
    AssertTrue(List.IsEmpty);

    Iterator := List.LastEntry;
    AssertFalse(Iterator.HasValue);
    Iterator.Free;
  finally
    List.Free;
  end;
end;

procedure TListRegressionTestCase.Insert_OnEmptyIterator_DoesNothing;
var
  List : TIntList;
  Iterator : TIntList.TIterator;
begin
  List := TIntList.Create;
  try
    Iterator := List.FirstEntry;
    Iterator.InsertNext(1);
    Iterator.InsertPrev(2);
    Iterator.Remove;
    Iterator.Free;
    AssertTrue(List.IsEmpty);
  finally
    List.Free;
  end;
end;

procedure TListRegressionTestCase.Strings_AppendSortClear;
var
  List : TStrList;
  Value : String;
  Result : String;
begin
  List := TStrList.Create;
  try
    List.Append('c');
    List.Append('a');
    List.Prepend('b');
    List.Sort;

    Result := '';
    for Value in List do
      Result := Result + Value;
    AssertEquals('abc', Result);

    List.Clear;
    AssertTrue(List.IsEmpty);
  finally
    List.Free;
  end;
end;

{ TAvlTreeRegressionTestCase }

procedure TAvlTreeRegressionTestCase.Remove_RandomOrder_KeepsTreeValid;
const
  Count = 5000;
var
  Tree : TIntAvlTree;
  Keys : array of Integer;
  i : Integer;
begin
  SetLength(Keys, Count);
  for i := 0 to Count - 1 do
    Keys[i] := i;
  Shuffle(Keys);

  Tree := TIntAvlTree.Create;
  try
    for i := 0 to Count - 1 do
      Tree.Insert(Keys[i], Keys[i] * 2);
    AssertEquals(Count, Integer(Tree.NumEntries));

    Shuffle(Keys);
    for i := 0 to Count div 2 - 1 do
      AssertTrue(Tree.Remove(Keys[i]));

    AssertEquals(Count - Count div 2, Integer(Tree.NumEntries));
    for i := 0 to Count div 2 - 1 do
    begin
      AssertFalse(Tree.Remove(Keys[i]));
      AssertEquals(-1, Tree.SearchDefault(Keys[i], -1));
    end;
    for i := Count div 2 to Count - 1 do
      AssertEquals(Keys[i] * 2, Tree.Search(Keys[i]));

    for i := Count div 2 to Count - 1 do
      AssertTrue(Tree.Remove(Keys[i]));
    AssertTrue(Tree.IsEmpty);
  finally
    Tree.Free;
  end;
end;

procedure TAvlTreeRegressionTestCase.Insert_ExistingKey_ReplacesValue;
var
  Tree : TIntAvlTree;
begin
  Tree := TIntAvlTree.Create;
  try
    Tree.Insert(1, 10);
    Tree.Insert(1, 20);
    AssertEquals(1, Integer(Tree.NumEntries));
    AssertEquals(20, Tree.Search(1));
    AssertTrue(Tree.Remove(1));
    AssertFalse(Tree.Remove(1));
    AssertTrue(Tree.IsEmpty);
  finally
    Tree.Free;
  end;
end;

procedure TAvlTreeRegressionTestCase.Iterator_InOrder_IsSorted;
var
  Tree : TIntAvlTree;
  Pair : TIntAvlTree.TAvlKeyValuePair;
  Keys : array of Integer;
  i, Expected : Integer;
begin
  SetLength(Keys, 1000);
  for i := 0 to 999 do
    Keys[i] := i;
  Shuffle(Keys);

  Tree := TIntAvlTree.Create;
  try
    for i := 0 to 999 do
      Tree.Insert(Keys[i], -Keys[i]);

    Expected := 0;
    for Pair in Tree do
    begin
      AssertEquals(Expected, Pair.First);
      AssertEquals(-Expected, Pair.Second);
      Inc(Expected);
    end;
    AssertEquals(1000, Expected);
  finally
    Tree.Free;
  end;
end;

procedure TAvlTreeRegressionTestCase.Iterator_PrevNext_Navigate;
var
  Tree : TIntAvlTree;
  First, Second, Back : TIntAvlTree.TIterator;
begin
  Tree := TIntAvlTree.Create;
  try
    Tree.Insert(2, 20);
    Tree.Insert(1, 10);
    Tree.Insert(3, 30);

    First := Tree.FirstEntry;
    Second := First.Next;
    Back := Second.Prev;
    try
      AssertEquals(1, First.Key);
      AssertEquals(10, First.Value);
      AssertEquals(2, Second.Key);
      AssertEquals(1, Back.Key);
    finally
      First.Free;
      Second.Free;
      Back.Free;
    end;
  finally
    Tree.Free;
  end;
end;

procedure TAvlTreeRegressionTestCase.Strings_InsertRemove;
var
  Tree : TStrAvlTree;
  i : Integer;
begin
  Tree := TStrAvlTree.Create;
  try
    for i := 0 to 499 do
      Tree.Insert('key' + IntToStr(i), 'value' + IntToStr(i));
    for i := 0 to 499 do
      if Odd(i) then
        AssertTrue(Tree.Remove('key' + IntToStr(i)));
    AssertEquals(250, Integer(Tree.NumEntries));
    AssertEquals('value10', Tree.Search('key10'));
    AssertEquals('none', Tree.SearchDefault('key11', 'none'));
  finally
    Tree.Free;
  end;
end;

{ TBinaryHeapRegressionTestCase }

procedure TBinaryHeapRegressionTestCase.MinHeap_PopRandom_IsAscending;
var
  Heap : TIntMinHeap;
  i, Prev, Value : Integer;
begin
  Heap := TIntMinHeap.Create;
  try
    for i := 0 to 9999 do
      Heap.Append(Random(1000));

    Prev := Low(Integer);
    for i := 0 to 9999 do
    begin
      Value := Heap.Pop;
      AssertTrue(Prev <= Value);
      Prev := Value;
    end;
    AssertTrue(Heap.IsEmpty);
  finally
    Heap.Free;
  end;
end;

procedure TBinaryHeapRegressionTestCase.MaxHeap_PopRandom_IsDescending;
var
  Heap : TIntMaxHeap;
  i, Prev, Value : Integer;
begin
  Heap := TIntMaxHeap.Create;
  try
    for i := 0 to 9999 do
      Heap.Append(Random(1000));

    Prev := High(Integer);
    for i := 0 to 9999 do
    begin
      Value := Heap.Pop;
      AssertTrue(Prev >= Value);
      Prev := Value;
    end;
    AssertTrue(Heap.IsEmpty);
  finally
    Heap.Free;
  end;
end;

procedure TBinaryHeapRegressionTestCase.Strings_PushPop;
var
  Heap : TStrMinHeap;
begin
  Heap := TStrMinHeap.Create(1);
  try
    Heap.Append('pear');
    Heap.Append('apple');
    Heap.Append('orange');
    Heap.Append('banana');
    AssertEquals('apple', Heap.Pop);
    AssertEquals('banana', Heap.Pop);
    AssertEquals(2, Integer(Heap.NumEntries));
  finally
    Heap.Free;
  end;
end;

procedure TBinaryHeapRegressionTestCase.Peek_ReturnsTopWithoutRemoving;
var
  Heap : TIntMinHeap;
  Raised : Boolean;
begin
  Heap := TIntMinHeap.Create;
  try
    Raised := False;
    try
      Heap.Peek;
    except
      on EHeapEmptyException do
        Raised := True;
    end;
    AssertTrue(Raised);

    Heap.Append(3);
    Heap.Append(1);
    AssertEquals(1, Heap.Peek);
    AssertEquals(2, Integer(Heap.NumEntries));
  finally
    Heap.Free;
  end;
end;

{ TQueueRegressionTestCase }

procedure TQueueRegressionTestCase.Destroy_NonEmptyStrings_FreesEntries;
var
  Queue : TStrQueue;
  i : Integer;
begin
  Queue := TStrQueue.Create;
  try
    for i := 0 to 99 do
    begin
      Queue.PushTail(IntToStr(i));
      Queue.PushHead(IntToStr(-i));
    end;
    AssertEquals('-99', Queue.PeekHead);
    AssertEquals('99', Queue.PeekTail);
  finally
    Queue.Free;
  end;
end;

{ THashTableRegressionTestCase }

procedure THashTableRegressionTestCase.Insert_ManyItems_SearchAll;
var
  Table : TIntHashTable;
  i : Integer;
begin
  Table := TIntHashTable.Create(@HashIntegerKey);
  try
    for i := 0 to 49999 do
      AssertTrue(Table.Insert(i * 7, i));
    AssertEquals(50000, Integer(Table.NumEntries));

    for i := 0 to 49999 do
      AssertEquals(i, Table.Search(i * 7));
    AssertFalse(Table.HasKey(1));

    for i := 0 to 49999 do
      AssertTrue(Table.Remove(i * 7));
    AssertTrue(Table.IsEmpty);
  finally
    Table.Free;
  end;
end;

procedure THashTableRegressionTestCase.Insert_ExistingKey_KeepsNumEntries;
var
  Table : TIntHashTable;
begin
  Table := TIntHashTable.Create(@HashIntegerKey);
  try
    Table.Insert(5, 1);
    Table.Insert(5, 2);
    AssertEquals(1, Integer(Table.NumEntries));
    AssertEquals(2, Table.Search(5));
  finally
    Table.Free;
  end;
end;

procedure THashTableRegressionTestCase.Iterator_VisitsEveryEntryOnce;
var
  Table : TIntHashTable;
  Pair : TIntHashTable.TKeyValuePair;
  Seen : array of Boolean;
  i, Count : Integer;
begin
  SetLength(Seen, 5000);
  Table := TIntHashTable.Create(@HashIntegerKey);
  try
    for i := 0 to 4999 do
      Table.Insert(i, i * 3);

    Count := 0;
    for Pair in Table do
    begin
      AssertFalse(Seen[Pair.First]);
      AssertEquals(Pair.First * 3, Pair.Second);
      Seen[Pair.First] := True;
      Inc(Count);
    end;
    AssertEquals(5000, Count);
  finally
    Table.Free;
  end;
end;

procedure THashTableRegressionTestCase.HashString_EmptyAndCase;
begin
  AssertEquals(5381, Integer(HashString('')));
  AssertTrue(HashString('a') <> HashString('b'));
  AssertTrue(HashString('ab') <> HashString('ba'));
  AssertTrue(HashString('ABC') <> HashString('abc'));
  AssertTrue(HashStringNoCase('ABC') = HashStringNoCase('abc'));
  AssertTrue(HashStringNoCase('ABC') <> HashStringNoCase('abd'));
  AssertTrue(container.orderedset.HashString('abc') = HashString('abc'));
end;

procedure THashTableRegressionTestCase.StringKeys_InsertSearchRemove;
var
  Table : TStrHashTable;
  i : Integer;
begin
  Table := TStrHashTable.Create(@HashStringKey);
  try
    for i := 0 to 999 do
      Table.Insert('key' + IntToStr(i), 'value' + IntToStr(i));
    AssertEquals(1000, Integer(Table.NumEntries));
    AssertEquals('value500', Table.Search('key500'));
    AssertTrue(Table.Remove('key500'));
    AssertEquals('none', Table.SearchDefault('key500', 'none'));
  finally
    Table.Free;
  end;
end;

procedure THashTableRegressionTestCase.Clear_RemovesEverything;
var
  Table : TIntHashTable;
  Iterator : TIntHashTable.TIterator;
  i : Integer;
begin
  Table := TIntHashTable.Create(@HashIntegerKey);
  try
    for i := 0 to 999 do
      Table.Insert(i, i);
    Table.Clear;
    AssertTrue(Table.IsEmpty);
    Iterator := Table.FirstEntry;
    AssertFalse(Iterator.HasValue);
    Iterator.Free;
    Table.Insert(1, 1);
    AssertEquals(1, Table.Search(1));
  finally
    Table.Free;
  end;
end;

{ TOrderedSetRegressionTestCase }

procedure TOrderedSetRegressionTestCase.Insert_ManyItems_IterateAll;
var
  OrderedSet : TIntOrderedSet;
  Value, Count : Integer;
  Sum : Int64;
  i : Integer;
begin
  OrderedSet := TIntOrderedSet.Create(@HashSetInteger);
  try
    for i := 1 to 10000 do
      AssertTrue(OrderedSet.Insert(i));
    AssertFalse(OrderedSet.Insert(1));
    AssertEquals(10000, Integer(OrderedSet.NumEntries));

    Count := 0;
    Sum := 0;
    for Value in OrderedSet do
    begin
      Inc(Count);
      Inc(Sum, Value);
    end;
    AssertEquals(10000, Count);
    AssertTrue(Sum = 50005000);
  finally
    OrderedSet.Free;
  end;
end;

procedure TOrderedSetRegressionTestCase.UnionIntersection_ManyItems;
var
  A, B, U, I : TIntOrderedSet;
  Value : Integer;
begin
  A := TIntOrderedSet.Create(@HashSetInteger);
  B := TIntOrderedSet.Create(@HashSetInteger);
  U := nil;
  I := nil;
  try
    for Value := 0 to 999 do
      A.Insert(Value);
    for Value := 500 to 1499 do
      B.Insert(Value);

    U := A.Union(B);
    I := A.Intersection(B);

    AssertEquals(1500, Integer(U.NumEntries));
    AssertEquals(500, Integer(I.NumEntries));
    AssertTrue(I.HasValue(500));
    AssertTrue(I.HasValue(999));
    AssertFalse(I.HasValue(499));
  finally
    A.Free;
    B.Free;
    U.Free;
    I.Free;
  end;
end;

procedure TOrderedSetRegressionTestCase.Iterator_Empty_HasNoValue;
var
  OrderedSet : TIntOrderedSet;
  Iterator : TIntOrderedSet.TIterator;
begin
  OrderedSet := TIntOrderedSet.Create(@HashSetInteger);
  try
    Iterator := OrderedSet.FirstEntry;
    AssertFalse(Iterator.HasValue);
    Iterator.Free;
  finally
    OrderedSet.Free;
  end;
end;

{ TSortedArrayRegressionTestCase }

procedure TSortedArrayRegressionTestCase.Append_Random_IsSorted;
var
  SortedArray : TIntSortedArray;
  i : Integer;
begin
  SortedArray := TIntSortedArray.Create;
  try
    for i := 0 to 4999 do
      SortedArray.Append(Random(500));
    AssertEquals(5000, SortedArray.Length);
    for i := 1 to SortedArray.Length - 1 do
      AssertTrue(SortedArray.Value[i - 1] <= SortedArray.Value[i]);
  finally
    SortedArray.Free;
  end;
end;

procedure TSortedArrayRegressionTestCase.IndexOf_PresentAndAbsent;
var
  SortedArray : TIntSortedArray;
  i : Integer;
begin
  SortedArray := TIntSortedArray.Create;
  try
    AssertEquals(-1, SortedArray.IndexOf(1));
    for i := 0 to 999 do
      SortedArray.Append(i * 2);
    for i := 0 to 999 do
    begin
      AssertEquals(i, SortedArray.IndexOf(i * 2));
      AssertEquals(-1, SortedArray.IndexOf(i * 2 + 1));
    end;
    AssertEquals(-1, SortedArray.IndexOf(-1));
    AssertEquals(-1, SortedArray.IndexOf(5000));
  finally
    SortedArray.Free;
  end;
end;

procedure TSortedArrayRegressionTestCase.IndexOf_Duplicates_ReturnFirst;
var
  SortedArray : TIntSortedArray;
begin
  SortedArray := TIntSortedArray.Create;
  try
    SortedArray.Append(3);
    SortedArray.Append(1);
    SortedArray.Append(3);
    SortedArray.Append(3);
    SortedArray.Append(5);
    AssertEquals(1, SortedArray.IndexOf(3));
    AssertEquals(4, SortedArray.IndexOf(5));
  finally
    SortedArray.Free;
  end;
end;

procedure TSortedArrayRegressionTestCase.Value_IndexEqualsLength_Raises;
var
  SortedArray : TIntSortedArray;
  Raised : Boolean;
begin
  SortedArray := TIntSortedArray.Create;
  try
    SortedArray.Append(1);
    Raised := False;
    try
      AssertEquals(0, SortedArray.Value[1]);
    except
      on container.sortedarray.EIndexOutOfRangeException do
        Raised := True;
    end;
    AssertTrue(Raised);
  finally
    SortedArray.Free;
  end;
end;

procedure TSortedArrayRegressionTestCase.RemoveRange_InvalidRange_Ignored;
var
  SortedArray : TIntSortedArray;
begin
  SortedArray := TIntSortedArray.Create;
  try
    SortedArray.Append(1);
    SortedArray.Append(2);
    SortedArray.RemoveRange(-1, 1);
    SortedArray.RemoveRange(1, 5);
    SortedArray.RemoveRange(0, -1);
    SortedArray.Remove(2);
    AssertEquals(2, SortedArray.Length);
    SortedArray.RemoveRange(0, 2);
    AssertTrue(SortedArray.IsEmpty);
  finally
    SortedArray.Free;
  end;
end;

procedure TSortedArrayRegressionTestCase.Strings_AppendRemove;
var
  SortedArray : TStrSortedArray;
begin
  SortedArray := TStrSortedArray.Create(1);
  try
    SortedArray.Append('c');
    SortedArray.Append('a');
    SortedArray.Append('b');
    SortedArray.Append('d');
    AssertEquals('a', SortedArray.Value[0]);
    AssertEquals('d', SortedArray.Value[3]);
    SortedArray.Remove(1);
    AssertEquals('c', SortedArray.Value[1]);
    AssertEquals(2, SortedArray.IndexOf('d'));
    SortedArray.Clear;
    AssertTrue(SortedArray.IsEmpty);
  finally
    SortedArray.Free;
  end;
end;

{ TTrieRegressionTestCase }

procedure TTrieRegressionTestCase.Prefix_IsNotAKey;
var
  Trie : TIntTrie;
  Raised : Boolean;
begin
  Trie := TIntTrie.Create;
  try
    Trie.Insert('abc', 1);
    AssertFalse(Trie.HasKey('ab'));
    AssertEquals(-1, Trie.SearchDefault('ab', -1));
    AssertFalse(Trie.Remove('ab'));
    AssertFalse(Trie.Remove('abcd'));
    AssertEquals(1, Integer(Trie.NumEntries));

    Raised := False;
    try
      Trie.Search('a');
    except
      on container.trie.EKeyNotExistsException do
        Raised := True;
    end;
    AssertTrue(Raised);
  finally
    Trie.Free;
  end;
end;

procedure TTrieRegressionTestCase.Prefix_InsertedAfterLongerKey;
var
  Trie : TIntTrie;
begin
  Trie := TIntTrie.Create;
  try
    Trie.Insert('abc', 1);
    Trie.Insert('ab', 2);
    AssertEquals(2, Integer(Trie.NumEntries));
    AssertEquals(1, Trie.Search('abc'));
    AssertEquals(2, Trie.Search('ab'));

    AssertTrue(Trie.Remove('ab'));
    AssertEquals(1, Integer(Trie.NumEntries));
    AssertEquals(1, Trie.Search('abc'));
    AssertTrue(Trie.Remove('abc'));
    AssertTrue(Trie.IsEmpty);
  finally
    Trie.Free;
  end;
end;

procedure TTrieRegressionTestCase.Remove_Prefix_KeepsLongerKey;
var
  Trie : TIntTrie;
begin
  Trie := TIntTrie.Create;
  try
    Trie.Insert('ab', 2);
    Trie.Insert('abc', 1);
    Trie.Insert('abd', 3);
    AssertTrue(Trie.Remove('abc'));
    AssertEquals(2, Trie.Search('ab'));
    AssertEquals(3, Trie.Search('abd'));
    AssertFalse(Trie.HasKey('abc'));
    AssertEquals(2, Integer(Trie.NumEntries));
  finally
    Trie.Free;
  end;
end;

procedure TTrieRegressionTestCase.Insert_ExistingKey_KeepsNumEntries;
var
  Trie : TIntTrie;
begin
  Trie := TIntTrie.Create;
  try
    Trie.Insert('key', 1);
    Trie.Insert('key', 2);
    AssertEquals(1, Integer(Trie.NumEntries));
    AssertEquals(2, Trie.Search('key'));
  finally
    Trie.Free;
  end;
end;

procedure TTrieRegressionTestCase.EmptyKey_InsertSearchRemove;
var
  Trie : TIntTrie;
begin
  Trie := TIntTrie.Create;
  try
    AssertFalse(Trie.HasKey(''));
    Trie.Insert('', 7);
    Trie.Insert('x', 8);
    AssertEquals(7, Trie.Search(''));
    AssertEquals(2, Integer(Trie.NumEntries));
    AssertTrue(Trie.Remove(''));
    AssertFalse(Trie.HasKey(''));
    AssertEquals(8, Trie.Search('x'));
  finally
    Trie.Free;
  end;
end;

procedure TTrieRegressionTestCase.BinaryKey_WithZeroBytes;
const
  Key1 : array [0 .. 2] of Byte = (1, 0, 2);
  Key2 : array [0 .. 2] of Byte = (1, 0, 3);
var
  Trie : TIntTrie;
begin
  Trie := TIntTrie.Create;
  try
    AssertTrue(Trie.InsertBinary(@Key1[0], 3, 10));
    AssertTrue(Trie.InsertBinary(@Key2[0], 3, 20));
    AssertEquals(10, Trie.SearchBinary(@Key1[0], 3));
    AssertEquals(20, Trie.SearchBinary(@Key2[0], 3));
    AssertEquals(-1, Trie.SearchBinaryDefault(@Key1[0], 2, -1));
    AssertTrue(Trie.RemoveBinary(@Key1[0], 3));
    AssertEquals(-1, Trie.SearchBinaryDefault(@Key1[0], 3, -1));
    AssertEquals(20, Trie.SearchBinary(@Key2[0], 3));
    AssertEquals(1, Integer(Trie.NumEntries));
  finally
    Trie.Free;
  end;
end;

procedure TTrieRegressionTestCase.StringValues_InsertRemove;
var
  Trie : TStrTrie;
  i : Integer;
begin
  Trie := TStrTrie.Create;
  try
    for i := 0 to 99 do
      Trie.Insert('k' + IntToStr(i), 'v' + IntToStr(i));
    AssertEquals('v42', Trie.Search('k42'));
    for i := 0 to 49 do
      AssertTrue(Trie.Remove('k' + IntToStr(i)));
    AssertEquals(50, Integer(Trie.NumEntries));
    AssertEquals('v99', Trie.Search('k99'));
  finally
    Trie.Free;
  end;
end;

{ TMemoryBufferRegressionTestCase }

procedure TMemoryBufferRegressionTestCase.SetBufferAllocSize_GrowAndShrink;
var
  Buffer : TMemoryBuffer;
begin
  Buffer := TMemoryBuffer.Create(16);
  try
    Buffer.SetBufferAllocSize(4096);
    AssertEquals(4096, Integer(Buffer.GetBufferAllocSize));

    Buffer.SetBufferDataSize(100);
    Buffer.SetBufferAllocSize(10);
    AssertEquals(10, Integer(Buffer.GetBufferAllocSize));
    AssertEquals(10, Integer(Buffer.GetBufferDataSize));

    Buffer.SetBufferAllocSize(0);
    AssertTrue(Buffer.GetBufferData = nil);
    AssertTrue(Buffer.IsEmpty);
  finally
    Buffer.Free;
  end;
end;

procedure TMemoryBufferRegressionTestCase.SetBufferDataSize_BeyondAlloc_Grows;
var
  Buffer : TMemoryBuffer;
begin
  Buffer := TMemoryBuffer.Create(16);
  try
    Buffer.SetBufferDataSize(1000);
    AssertEquals(1000, Integer(Buffer.GetBufferDataSize));
    AssertTrue(Buffer.GetBufferAllocSize >= 1000);
    Buffer.SetBufferDataSize(-5);
    AssertTrue(Buffer.IsEmpty);
  finally
    Buffer.Free;
  end;
end;

procedure TMemoryBufferRegressionTestCase.AppendData_GrowsFromZeroAlloc;
var
  Buffer : TMemoryBuffer;
  Value : Int64;
begin
  Buffer := TMemoryBuffer.Create(16);
  try
    Buffer.SetBufferAllocSize(0);
    Value := $0102030405060708;
    Buffer.AppendData(Value, SizeOf(Value));
    Buffer.AppendByte(9);
    AssertEquals(9, Integer(Buffer.GetBufferDataSize));
    AssertTrue(PInt64(Buffer.GetBufferData)^ = Value);
    AssertEquals(9, PByte(Buffer.GetBufferData)[8]);
  finally
    Buffer.Free;
  end;
end;

{ TMultiArrayRegressionTestCase }

procedure TMultiArrayRegressionTestCase.RemoveAndClear_FreeInnerArrays;
var
  MultiArray : TIntMultiArray;
  i : Integer;
begin
  MultiArray := TIntMultiArray.Create;
  try
    for i := 0 to 9 do
    begin
      MultiArray.Append;
      MultiArray.Value[i].Append(i);
    end;
    AssertTrue(MultiArray.Remove(0));
    AssertTrue(MultiArray.RemoveRange(0, 3));
    AssertEquals(6, MultiArray.Length);
    AssertEquals(4, MultiArray.Value[0].Value[0]);
    MultiArray.Clear;
    AssertTrue(MultiArray.IsEmpty);
    MultiArray.Append;
  finally
    MultiArray.Free;
  end;
end;

procedure TMultiArrayRegressionTestCase.Insert_InvalidIndex_ReturnFalse;
var
  MultiArray : TIntMultiArray;
begin
  MultiArray := TIntMultiArray.Create;
  try
    AssertFalse(MultiArray.Insert(1));
    AssertFalse(MultiArray.Insert(-1));
    AssertFalse(MultiArray.Remove(0));
    AssertTrue(MultiArray.IsEmpty);
  finally
    MultiArray.Free;
  end;
end;

{ TMultiHashRegressionTestCase }

procedure TMultiHashRegressionTestCase.Insert_ReturnTrue;
var
  MultiHash : TIntMultiHash;
begin
  MultiHash := TIntMultiHash.Create(@HashIntegerKey);
  try
    AssertTrue(MultiHash.Insert(1, 1));
    AssertTrue(MultiHash.Insert(1, 2));
    AssertEquals(1, Integer(MultiHash.NumEntries));
    AssertEquals(2, Integer(MultiHash.Search(1).Length));
  finally
    MultiHash.Free;
  end;
end;

procedure TMultiHashRegressionTestCase.Remove_FreesValues;
var
  MultiHash : TIntMultiHash;
  i : Integer;
begin
  MultiHash := TIntMultiHash.Create(@HashIntegerKey);
  try
    for i := 0 to 99 do
    begin
      MultiHash.Insert(i mod 10, i);
    end;
    AssertTrue(MultiHash.Remove(3));
    AssertFalse(MultiHash.Remove(3));
    AssertEquals(9, Integer(MultiHash.NumEntries));
  finally
    MultiHash.Free;
  end;
end;

procedure TMultiHashRegressionTestCase.SearchDefault_MissingKey_ReturnsDefault;
var
  MultiHash : TIntMultiHash;
begin
  MultiHash := TIntMultiHash.Create(@HashIntegerKey);
  try
    MultiHash.Insert(1, 10);
    AssertEquals(1, Integer(MultiHash.SearchDefault(1, 0).Length));
    AssertEquals(1, Integer(MultiHash.SearchDefault(2, 5).Length));
    AssertEquals(1, Integer(MultiHash.SearchDefault(3, 6).Length));
    AssertEquals(1, Integer(MultiHash.NumEntries));
  finally
    MultiHash.Free;
  end;
end;

initialization
  RegisterTest('Regressions', TArrayListRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TListRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TAvlTreeRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TBinaryHeapRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TQueueRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', THashTableRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TOrderedSetRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TSortedArrayRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TTrieRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TMemoryBufferRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TMultiArrayRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
  RegisterTest('Regressions', TMultiHashRegressionTestCase
    {$IFNDEF FPC}.Suite{$ENDIF});
end.
