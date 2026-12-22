


\ d" We ran dll.forth! JetBrains sucks!" 10 emit type 10 emit

\ Runtime DLL loading

\ The arg1-arg4 primitives read their input from r10b.
\ `rr10` and `lr10` are the new register manipulation words for r10.

\ ( callee signature -- <takes word off of input, creates dictionary entry for word that calls callee with args
\                       marshaled a la signature> )

\ bind signature can be represented by: [vqdufF](\|[ifF]*)?
\ A return code is mandatory; the optional |-suffix lists argument codes, one per
\ argument, in call order.
\ _______________________________________________________________________________________
\ | Code | Meaning                                                     | Valid position |
\ |------|-------------------------------------------------------------|----------------|
\ |  v   | void. No return value. Push nothing.                        | return only    |
\ |  q   | qword. Full 64 bits of rax. Pushed.                         | return only    |
\ |  d   | dword. eax, sign-extended to a cell. Pushed.                | return only    |
\ |  u   | dword. eax, zero-extended to a cell. Pushed.                | return only    |
\ |  i   | integer or pointer, any width. Cell moved whole to the      | argument only  |
\ |      | parameter register; upper bits are the callee's business.   |                |
\ |  f   | 32-bit float. Returned in xmm0, passed in xmmN. Pushed.     | return/arg     |
\ |  F   | 64-bit float. Returned in xmm0, passed in xmmN. Pushed.     | return/arg     |
\ |______|_____________________________________________________________|________________|
\
\ Narrowing, masking, and boolean conversion (Forth true is -1, not 1) are the
\ caller's job, done in Forth before the call.

\ construct a number string from the bits after the pointer, presuming it's a null-terminated string

var numstr 32 allot \ guess that the dictionary is already aligned to 16 bytes

var x

: inc-x 1 x @ + x ! ;
: get-cstr-char dup x @ + c@ ;
: write-numstr-char numstr x @ + c! ;
: write-numstr-len x @ numstr c! ;
: cstr2numstr
    0 x !
    begin
        x @ 31 <
        over x @ + c@ 0 <>
        and
    while       \ less than 31 and we haven't encountered `0`.
        get-cstr-char
        inc-x
        write-numstr-char
    repeat
    write-numstr-len
    drop
    numstr
;

: ?num-fail-abort if exit then abort ;
\ ( psigspec -- psigspec argcount )
: countargs
    dup
    @ 2 - \ get the length from "X|xxxxN"
    4 > if
        dup 14 + cstr2numstr >number
        ?num-fail-abort
        4 +
    else
        dup @ 2 -
    then
;

: max dup rot dup rot - 0 < if drop else swap drop then ;
: min dup rot dup rot - 0 < if swap drop else drop then ;

: make-offset dup 2 mod + 3 << 32 max ;


var offset
var stackargs
var regargs


\ ( psigspec -- psigspec < regargs, stackargs, and offset calculated and stored> )
: config-bind
    countargs
    dup 4 <
    if
        dup regargs !
        0 stackargs !
    else
        4 regargs !
        dup 4 - stackargs !
    then
    make-offset offset !
;

\ runtime stack argument copier. Reads the number of argument to copy from the next cell
\ ( arg1 [arg2 [arg3 [arg4] ] ] -- < args loaded onto stack > )
: movsargs
    r>                 \ get the return address, which is the address of the next cell
    dup 8 + >r         \ put the skipped return slot back
    @                  \ get the number of bytes to shave off the stack (The number of bytes to copy.)
    sp@ over - 8 -     \ set up the stack for cmove
    dup >r
    rsp 32 + rot
    cmove
    r> sp!            \ set top of data stack below args that were just copied
;

\ ( argcount -- < XT(movsargs) and the number of arguments to move laid into bound word > )
\ This is a run-time word and so does not affect `bind`'s stack picture.
: bindsargs
    ['] movsargs ,
    3 << ,
;

: rettype 8 + c@ ;

\ ( pfunc psigspec - < binding created for for pfunc with the dictionary entry supplied by the user> )
: bind
    :
    config-bind \ ( psigspec -- psigspec )
    ['] movrsp ,
    offset @ ,

    stackargs @ 0 >
    if
       stackargs @ bindsargs
    then

    regargs @ 0 >
    if
        dup regargs @ bindrargs
    then

    [ ' do_call ] literal ,

    swap , \ get the function address on top and comma it in

    \ dup rettype \ consume psigspec (config-bind is a no-op on the stack)
    \ 118 <>
    \ if
        rettype
        bindret
    \ then

    ['] movrsp ,
    0 offset @ - ,
    ['] ; run

    0 regargs !
    0 stackargs !
    0 offset !
;
