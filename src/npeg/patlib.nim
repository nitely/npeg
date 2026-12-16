
import macros
import macrocache
import npeg/[common,grammar,parsepatt]

#
# The pattern library is filled by the `grammar` macro in one module and used
# by the `peg` macro in another. Compile-time variables do not carry state from
# one module to the next when each module is compiled by its own process
# (--ic:on), so the library grammars are stored in the macrocache, and every
# macro call parses them into its own library.
#

const libSources = CacheSeq"npeg.libSources"

# Parse the library grammars, in the order they were defined

proc pegLibLoad*(): Grammar =
  result = new Grammar
  for n in libSources:
    result.libStore(n[0].strVal, parseGrammar(n[1], dumpRailroad = false, lib = result))

# Add a grammar to the library of this module and of all modules importing it.
# It is parsed here as well, to report errors where it is defined.

proc pegLibDefine*(libName: string, n: NimNode) =
  discard parseGrammar(n, dumpRailroad = libName != "", lib = pegLibLoad())
  libSources.add newTree(nnkPar, newLit(libName), n)
