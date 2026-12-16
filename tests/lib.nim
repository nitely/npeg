import unittest
import strutils
import unicode
import npeg
import npeg/lib/types
import npeg/lib/utf8
import libdefs

{.push warning[Spacing]: off.}


suite "unit tests":

  test "types":
    doAssert     patt(types.uint8).match("0").ok
    doAssert     patt(types.uint8).match("255").ok
    doAssert not patt(types.uint8).match("256").ok

    doAssert     patt(types.int8).match("-128").ok
    doAssert     patt(types.int8).match("127").ok
    doAssert not patt(types.int8).match("-129").ok
    doAssert not patt(types.int8).match("128").ok
    
    when defined(cpu64):
      doAssert     patt(types.uint32).match("4294967295").ok
      doAssert not patt(types.uint32).match("4294967296").ok


  test "utf8 runes":
    doAssert     patt(utf8.any[4] * !1).match("abcd").ok
    doAssert     patt(utf8.any[4] * !1).match("ａｂｃｄ").ok
    doAssert     patt(utf8.any[4] * !1).match("всех").ok
    doAssert     patt(utf8.any[4] * !1).match("乪乫乬乭").ok

  test "utf8 character classes":
    doAssert     patt(utf8.upper).match("Ɵ").ok
    doAssert not patt(utf8.upper).match("ë").ok
    doAssert not patt(utf8.lower).match("Ɵ").ok
    doAssert     patt(utf8.lower).match("ë").ok

  test "library from another module":
    doAssert     patt(testlib.word * !1).match("abc").ok
    doAssert not patt(testlib.word * !1).match("abc1").ok
    doAssert     patt(testlib.pair(testlib.word, testlib.number) * !1).match("a=1").ok
    doAssert not patt(testlib.pair(testlib.word, testlib.number) * !1).match("a=b").ok
    doAssert     patt(testlib.item * !1).match("a=1").ok
    doAssert not patt(testlib.item * !1).match("no=1").ok

  test "library rule shadowing from another module":
    doAssert     patt(testlibGreeting * !1).match("hello").ok
    doAssert     patt(testlibGreeting * !1).match("hello!").ok
    doAssert not patt(testlibGreeting * !1).match("hello?").ok

    # Shadow the library rule again; it already shadows a rule itself
    let p = peg "line":
      testlibGreeting <- >testlibGreeting
      line <- testlibGreeting * ',' * >testlib.word * !1
    doAssert p.match("hello!,world").captures == @["hello!", "world"]
