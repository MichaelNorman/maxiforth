\ This file is for custom Forth code that represents the program state that you want at startup,
\ beyond the base language. It's just a Forth file. You can implement your customizations directly
\ in this file, `include` them, or both.

include @MAXIFORTH_ROOT@\init\heap-strings.forth

include @MAXIFORTH_ROOT@\init\dll.forth
include @MAXIFORTH_ROOT@\explore\mba.forth


include @MAXIFORTH_ROOT@\windows\windows.forth

\ For testing purposes
include C:\Users\mknor\ClionProjects\core_forth\windows\win-app.forth

\ include @MAXIFORTH_ROOT@\explore\forthpad.forth

