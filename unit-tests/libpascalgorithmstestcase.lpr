program libpascalgorithmstestcase;

{$mode objfpc}{$H+}

uses
  Classes, consoletestrunner, testcase_arraylist,
  testcase_arraylist_performance, testcase_multiarray, testcase_avltree,
  testcase_avltree_performance, testcase_binaryheap, testcase_hashtable,
  testcase_hashtable_performance, testcase_multihash, testcase_list,
  testcase_list_performance, testcase_memorybuffer, testcase_orderedset,
  testcase_orderedset_performance, testcase_queue, testcase_queue_performance,
  testcase_sortedarray, testcase_sortedarray_performance, testcase_trie,
  testcase_regressions;

var
  App : TTestRunner;

begin
  DefaultFormat := fPlain;
  DefaultRunAllTests := True;
  App := TTestRunner.Create(nil);
  App.Initialize;
  App.Title := 'libPasC-Algorithms unit tests';
  App.Run;
  App.Free;
end.
