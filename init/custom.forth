\ This file is for custom Forth code that represents the program state that you want at startup,
\ beyond the base language. It's just a Forth file. You can implement your customizations directly
\ in this file, `include` them, or both.

include @MAXIFORTH_ROOT@\init\heap-strings.forth

include @MAXIFORTH_ROOT@\init\dll.forth
include @MAXIFORTH_ROOT@\explore\mba.forth

\ for testing purposes
var words-msg
h" First words." words-msg ! words-msg @ type
words-msg var-free
words
include @MAXIFORTH_ROOT@\windows\windows.forth
h" Second words." words-msg ! words-msg @ type
words-msg var-free
words
\ For testing purposes
include C:\Users\mknor\ClionProjects\core_forth\windows\win-app.forth

\ include @MAXIFORTH_ROOT@\explore\forthpad.forth

