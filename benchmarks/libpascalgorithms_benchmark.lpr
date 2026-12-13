program libpascalgorithms_benchmark;

{$mode objfpc}{$H+}

uses
  SysUtils, DateUtils, utils.functor, container.arraylist, container.list,
  container.avltree, container.binaryheap, container.queue,
  container.hashtable, container.orderedset, container.sortedarray,
  container.trie, container.memorybuffer
  {$IFDEF USE_OPTIONAL}, utils.optional{$ENDIF};

type
  TIntArrayList = specialize TArrayList<Integer, TCompareFunctorInteger>;
  TIntList = specialize TList<Integer, TCompareFunctorInteger>;
  TIntAvlTree = specialize TAvlTree<Integer, Integer, TCompareFunctorInteger>;
  TIntMinHeap = specialize TMinBinaryHeap<Integer, TCompareFunctorInteger>;
  TIntQueue = specialize TQueue<Integer>;
  TIntHashTable = specialize THashTable<Integer, Integer,
    TCompareFunctorInteger>;
  TIntOrderedSet = specialize TOrderedSet<Integer, TCompareFunctorInteger>;
  TIntSortedArray = specialize TSortedArray<Integer, TCompareFunctorInteger>;
  TIntTrie = specialize TTrie<Integer>;

  TBenchProc = procedure (N : Integer);

  TIntValue = {$IFDEF USE_OPTIONAL}specialize TOptional<Integer>{$ELSE}Integer
    {$ENDIF};

var
  OldMM, CountingMM : TMemoryManager;
  AllocCount : QWord = 0;
  Sink : Int64 = 0;
  Keys : array of Integer;

function CountingGetMem(Size : PtrUInt) : Pointer;
begin
  Inc(AllocCount);
  Result := OldMM.GetMem(Size);
end;

function CountingAllocMem(Size : PtrUInt) : Pointer;
begin
  Inc(AllocCount);
  Result := OldMM.AllocMem(Size);
end;

function Take(AValue : TIntValue) : Integer;
begin
  {$IFDEF USE_OPTIONAL}
  Result := AValue.Unwrap;
  AValue.Free;
  {$ELSE}
  Result := AValue;
  {$ENDIF}
end;

function HashTableKey(AValue : Integer) : Cardinal;
begin
  Result := container.hashtable.HashInteger(AValue);
end;

function OrderedSetKey(AValue : Integer) : Cardinal;
begin
  Result := container.orderedset.HashInteger(AValue);
end;

procedure MakeKeys(N : Integer);
var
  i, j, tmp : Integer;
begin
  if Length(Keys) >= N then
    Exit;

  SetLength(Keys, N);
  for i := 0 to N - 1 do
    Keys[i] := i;
  RandSeed := 42;
  for i := N - 1 downto 1 do
  begin
    j := Random(i + 1);
    tmp := Keys[i];
    Keys[i] := Keys[j];
    Keys[j] := tmp;
  end;
end;

procedure BenchArrayListAppend(N : Integer);
var
  l : TIntArrayList;
  i : Integer;
begin
  l := TIntArrayList.Create;
  for i := 1 to N do
    l.Append(i);
  l.Free;
end;

procedure BenchArrayListValue(N : Integer);
var
  l : TIntArrayList;
  i : Integer;
begin
  l := TIntArrayList.Create(N);
  for i := 1 to N do
    l.Append(i);
  for i := 0 to N - 1 do
    Inc(Sink, Take(l.Value[i]));
  l.Free;
end;

procedure BenchArrayListForIn(N : Integer);
var
  l : TIntArrayList;
  v : TIntValue;
  i : Integer;
begin
  l := TIntArrayList.Create(N);
  for i := 1 to N do
    l.Append(i);
  for v in l do
    Inc(Sink, Take(v));
  l.Free;
end;

procedure BenchArrayListSort(N : Integer);
var
  l : TIntArrayList;
  i : Integer;
begin
  MakeKeys(N);
  l := TIntArrayList.Create(N);
  for i := 0 to N - 1 do
    l.Append(Keys[i]);
  l.Sort;
  l.Free;
end;

procedure BenchListAppend(N : Integer);
var
  l : TIntList;
  i : Integer;
begin
  l := TIntList.Create;
  for i := 1 to N do
    l.Append(i);
  l.Free;
end;

procedure BenchListForIn(N : Integer);
var
  l : TIntList;
  v : TIntValue;
  i : Integer;
begin
  l := TIntList.Create;
  for i := 1 to N do
    l.Append(i);
  for v in l do
    Inc(Sink, Take(v));
  l.Free;
end;

procedure BenchListSort(N : Integer);
var
  l : TIntList;
  i : Integer;
begin
  MakeKeys(N);
  l := TIntList.Create;
  for i := 0 to N - 1 do
    l.Append(Keys[i]);
  l.Sort;
  l.Free;
end;

procedure BenchAvlTreeInsert(N : Integer);
var
  t : TIntAvlTree;
  i : Integer;
begin
  MakeKeys(N);
  t := TIntAvlTree.Create;
  for i := 0 to N - 1 do
    t.Insert(Keys[i], i);
  t.Free;
end;

procedure BenchAvlTreeSearch(N : Integer);
var
  t : TIntAvlTree;
  i : Integer;
begin
  MakeKeys(N);
  t := TIntAvlTree.Create;
  for i := 0 to N - 1 do
    t.Insert(Keys[i], i);
  for i := 0 to N - 1 do
    Inc(Sink, t.SearchDefault(i, 0));
  t.Free;
end;

procedure BenchAvlTreeRemove(N : Integer);
var
  t : TIntAvlTree;
  i : Integer;
begin
  MakeKeys(N);
  t := TIntAvlTree.Create;
  for i := 0 to N - 1 do
    t.Insert(i, i);
  for i := 0 to N - 1 do
    t.Remove(Keys[i]);
  t.Free;
end;

procedure BenchAvlTreeForIn(N : Integer);
var
  t : TIntAvlTree;
  p : TIntAvlTree.TAvlKeyValuePair;
  i : Integer;
begin
  t := TIntAvlTree.Create;
  for i := 0 to N - 1 do
    t.Insert(i, i);
  for p in t do
    Inc(Sink, p.Second);
  t.Free;
end;

procedure BenchBinaryHeap(N : Integer);
var
  h : TIntMinHeap;
  i : Integer;
begin
  MakeKeys(N);
  h := TIntMinHeap.Create;
  for i := 0 to N - 1 do
    h.Append(Keys[i]);
  for i := 0 to N - 1 do
    Inc(Sink, Take(h.Pop));
  h.Free;
end;

procedure BenchQueue(N : Integer);
var
  q : TIntQueue;
  i : Integer;
begin
  q := TIntQueue.Create;
  for i := 1 to N do
    q.PushTail(i);
  for i := 1 to N do
    Inc(Sink, Take(q.PopHead));
  q.Free;
end;

procedure BenchHashTableInsert(N : Integer);
var
  t : TIntHashTable;
  i : Integer;
begin
  MakeKeys(N);
  t := TIntHashTable.Create(@HashTableKey);
  for i := 0 to N - 1 do
    t.Insert(Keys[i], i);
  t.Free;
end;

procedure BenchHashTableSearch(N : Integer);
var
  t : TIntHashTable;
  i : Integer;
begin
  MakeKeys(N);
  t := TIntHashTable.Create(@HashTableKey);
  for i := 0 to N - 1 do
    t.Insert(Keys[i], i);
  for i := 0 to N - 1 do
    Inc(Sink, t.SearchDefault(i, 0));
  t.Free;
end;

procedure BenchHashTableRemove(N : Integer);
var
  t : TIntHashTable;
  i : Integer;
begin
  MakeKeys(N);
  t := TIntHashTable.Create(@HashTableKey);
  for i := 0 to N - 1 do
    t.Insert(i, i);
  for i := 0 to N - 1 do
    t.Remove(Keys[i]);
  t.Free;
end;

procedure BenchHashTableForIn(N : Integer);
var
  t : TIntHashTable;
  p : TIntHashTable.TKeyValuePair;
  i : Integer;
begin
  t := TIntHashTable.Create(@HashTableKey);
  for i := 0 to N - 1 do
    t.Insert(i, i);
  for p in t do
    Inc(Sink, p.Second);
  t.Free;
end;

procedure BenchOrderedSet(N : Integer);
var
  s : TIntOrderedSet;
  i : Integer;
begin
  MakeKeys(N);
  s := TIntOrderedSet.Create(@OrderedSetKey);
  for i := 0 to N - 1 do
    s.Insert(Keys[i]);
  for i := 0 to N - 1 do
    if s.HasValue(i) then
      Inc(Sink);
  s.Free;
end;

procedure BenchSortedArrayAppend(N : Integer);
var
  a : TIntSortedArray;
  i : Integer;
begin
  MakeKeys(N);
  a := TIntSortedArray.Create(N);
  for i := 0 to N - 1 do
    a.Append(Keys[i]);
  a.Free;
end;

procedure BenchSortedArrayIndexOf(N : Integer);
var
  a : TIntSortedArray;
  i : Integer;
begin
  a := TIntSortedArray.Create(N);
  for i := 0 to N - 1 do
    a.Append(i);
  for i := 0 to N - 1 do
    Inc(Sink, a.IndexOf(i));
  a.Free;
end;

procedure BenchTrie(N : Integer);
var
  t : TIntTrie;
  i : Integer;
begin
  t := TIntTrie.Create;
  for i := 0 to N - 1 do
    t.Insert(IntToStr(i), i);
  for i := 0 to N - 1 do
    Inc(Sink, t.SearchDefault(IntToStr(i), 0));
  for i := 0 to N - 1 do
    t.Remove(IntToStr(i));
  t.Free;
end;

procedure BenchMemoryBuffer(N : Integer);
var
  b : TMemoryBuffer;
  i : Integer;
begin
  b := TMemoryBuffer.Create;
  for i := 1 to N do
    b.AppendByte(Byte(i));
  for i := 1 to N div 8 do
    b.AppendData(i, SizeOf(i));
  Inc(Sink, b.GetBufferDataSize);
  b.Free;
end;

procedure Run(const AName : String; AProc : TBenchProc; N : Integer);
var
  start : TDateTime;
  ms : Int64;
  allocs : QWord;
  heapBefore, leaked : PtrInt;
begin
  AProc(N div 100);
  heapBefore := GetFPCHeapStatus.CurrHeapUsed;
  AllocCount := 0;
  start := Now;
  AProc(N);
  ms := MilliSecondsBetween(Now, start);
  allocs := AllocCount;
  leaked := PtrInt(GetFPCHeapStatus.CurrHeapUsed) - heapBefore;
  WriteLn(Format('%-26s %10d %8d %12.1f %10.2f %14d',
    [AName, N, ms, ms * 1e6 / N, allocs / N, leaked]));
end;

var
  Scale : Integer = 1;

begin
  if ParamCount > 0 then
    Scale := StrToIntDef(ParamStr(1), 1);

  MakeKeys(1000000 * Scale);

  GetMemoryManager(OldMM);
  CountingMM := OldMM;
  CountingMM.GetMem := @CountingGetMem;
  CountingMM.AllocMem := @CountingAllocMem;
  SetMemoryManager(CountingMM);

  WriteLn(Format('%-26s %10s %8s %12s %10s %14s',
    ['benchmark', 'n', 'ms', 'ns/op', 'allocs/op', 'leaked bytes']));
  Run('TArrayList.Append', @BenchArrayListAppend, 2000000 * Scale);
  Run('TArrayList.Value', @BenchArrayListValue, 2000000 * Scale);
  Run('TArrayList for-in', @BenchArrayListForIn, 2000000 * Scale);
  Run('TArrayList.Sort', @BenchArrayListSort, 1000000 * Scale);
  Run('TList.Append', @BenchListAppend, 2000000 * Scale);
  Run('TList for-in', @BenchListForIn, 2000000 * Scale);
  Run('TList.Sort', @BenchListSort, 1000000 * Scale);
  Run('TAvlTree.Insert', @BenchAvlTreeInsert, 1000000 * Scale);
  Run('TAvlTree.SearchDefault', @BenchAvlTreeSearch, 1000000 * Scale);
  Run('TAvlTree.Remove', @BenchAvlTreeRemove, 1000000 * Scale);
  Run('TAvlTree for-in', @BenchAvlTreeForIn, 1000000 * Scale);
  Run('TMinBinaryHeap push/pop', @BenchBinaryHeap, 1000000 * Scale);
  Run('TQueue push/pop', @BenchQueue, 2000000 * Scale);
  Run('THashTable.Insert', @BenchHashTableInsert, 1000000 * Scale);
  Run('THashTable.SearchDefault', @BenchHashTableSearch, 1000000 * Scale);
  Run('THashTable.Remove', @BenchHashTableRemove, 1000000 * Scale);
  Run('THashTable for-in', @BenchHashTableForIn, 1000000 * Scale);
  Run('TOrderedSet insert/has', @BenchOrderedSet, 1000000 * Scale);
  Run('TSortedArray.Append', @BenchSortedArrayAppend, 50000 * Scale);
  Run('TSortedArray.IndexOf', @BenchSortedArrayIndexOf, 1000000 * Scale);
  Run('TTrie insert/search/remove', @BenchTrie, 100000 * Scale);
  Run('TMemoryBuffer append', @BenchMemoryBuffer, 4000000 * Scale);

  SetMemoryManager(OldMM);
  if Sink = 0 then
    WriteLn;
end.
