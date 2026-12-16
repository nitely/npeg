#
# Grammar libraries used by lib.nim. They live in their own module to test
# that the library is visible in the modules that import it, also when each
# module is compiled by its own process (--ic:on).
#

import npeg

when defined(nimHasUsed): {.used.}

grammar "testlib":
  word <- +Alpha
  number <- +Digit
  pair(key, val) <- key * '=' * val
  item <- >word * '=' * >number:
    validate $1 != "no"

# Override a rule of the global library and refer to the original, which
# shadows the original under a new name.

grammar "":
  testlibGreeting <- "hello"

grammar "":
  testlibGreeting <- testlibGreeting * ?'!'
