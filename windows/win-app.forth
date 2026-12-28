\ ' windows-forth 0 =
\ if
\     include @MAXIFORTH_ROOT@\windows\windows.forth
\ then

1 const IDM_EXIT
: wndproc
    \ pick out msg from the stack
    \ pause
    >r >r dup r> r> rot

    switch
        WM_COMMAND case
            >r dup r> swap \ wParam
            IDM_EXIT =
            save-tors! save-tods!
            if
                 drop drop drop destroywnd drop \ assume it works
            else
                drop drop drop drop
            then
            0 exit
            break
        WM_DESTROY case
            save-tors!
            save-tods!
            drop drop drop drop
            0 postquitmsg
            0 exit
            break
    end-switch
    save-tors!
    save-tods!
    defwndproc
;

var ptr-wnd-proc
\ typedef struct tagWNDCLASSA {
\   UINT      style;          // 4 bytes, offset  0 (0x00)
\                             // 4 bytes padding, offset 4 (0x04)
\   WNDPROC   lpfnWndProc;    // 8 bytes, offset  8 (0x08)
\   int       cbClsExtra;     // 4 bytes, offset 16 (0x10)
\   int       cbWndExtra;     // 4 bytes, offset 20 (0x14)
\   HINSTANCE hInstance;      // 8 bytes, offset 24 (0x18)
\   HICON     hIcon;          // 8 bytes, offset 32 (0x20)
\   HCURSOR   hCursor;        // 8 bytes, offset 40 (0x28)
\   HBRUSH    hbrBackground;  // 8 bytes, offset 48 (0x30)
\   LPCSTR    lpszMenuName;   // 8 bytes, offset 56 (0x38)
\   LPCSTR    lpszClassName;  // 8 bytes, offset 64 (0x40)
\ } WNDCLASSA, *PWNDCLASSA, *NPWNDCLASSA, *LPWNDCLASSA;

>hex
0  const OS_WNDC_STYLE
4  const 0S_WNDC_PAD
8  const OS_WNDC_WNDPR
10 const OS_WNDC_CLSE
14 const OS_WNDC_WNDE
18 const OS_WNDC_HINST
20 const OS_WNDC_HICON
28 const OS_WNDC_HCURS
30 const OS_WNDC_HBRBG
38 const OS_WNDC_MNUNM
40 const OS_WNDC_CLSNM
>dec

: h-wndclass 72 1 calloc ;

\ ( value base-addr offset -- <value stored at base-addr offset +> )
: struct!
    +
    !
;
var wndclass
var 0-msg
h" \nVariable that was required to be non-null was null.\n" 0-msg !
: require-nz
    @ 0=
    if
        0-msg type
        abort
    then
;
>hex
7f00 const IDC_ARROW
0006 const COLOR_WINDOW
>dec

var class-name
h" ForthWin" class-name !
var window-name
h" firstWin" window-name !
\ ( h-inst -- ?? )
var wnd-bar
var wnd-file

var exit-str
h" E&xit" exit-str !
var file-str
h" F&ile" file-str !

var wnd-msg
48 malloc wnd-msg !
var hwnd
var show-error
h" ShowWindow failed." show-error !
var cwex-fail-msg
h" CreateWindowEx failed." cwex-fail-msg !
var sw-ran-msg
h" ShowWindow succeeded!" sw-ran-msg !
var cwex-ran-msg
h" CreateWindowEx succeeded!" cwex-ran-msg !

\ NOTE: call load-winstubs before calling first-win
: first-win
    \     WNDCLASSA wc = {0};
    \ allocate space for wndclass and save it
    h-wndclass wndclass !
    wndclass require-nz

    \ wc.lpfnWndProc   = WndProc;
    ['] wndproc create-callback ptr-wnd-proc !
    wndclass @ ptr-wnd-proc @ swap OS_WNDC_WNDPR struct! \ ptr-wnd-proc might be overkill

    \ wc.hInstance     = hInst;
    0 gmha wndclass @ OS_WNDC_HINST struct!

    \ wc.hCursor       = LoadCursorA(NULL, (LPCSTR)IDC_ARROW);
    0 IDC_ARROW loadcursor wndclass @ OS_WNDC_HCURS struct!

    \ wc.hbrBackground = (HBRUSH)(COLOR_WINDOW + 1);
    COLOR_WINDOW 1 + wndclass @ OS_WNDC_HBRBG struct!

    \ wc.lpszClassName = "MinWin";
    class-name @ cstr wndclass @ OS_WNDC_CLSNM struct!

    wndclass @ registerclass

    \ HMENU bar  = CreateMenu();
    \ HMENU file = CreatePopupMenu();
    \ AppendMenuA(file, MF_STRING, IDM_EXIT, "E&xit");
    \ AppendMenuA(bar,  MF_POPUP,  (UINT_PTR)file, "&File");
    createmenu wnd-bar !
    createpopupmenu wnd-file !
    .s
    wnd-file @ MF_STRING IDM_EXIT exit-str @ cstr appendmenu drop
    wnd-bar @ MF_POPUP wnd-file @ file-str @ cstr appendmenu drop
    save-tors!
    save-tods!
    0
    class-name @ cstr
    window-name @ cstr
    WS_OVERLAPPEDWINDOW WS_VISIBLE or
    CW_USEDEFAULT
    CW_USEDEFAULT
    640
    480
    0
    wnd-bar @
    wndclass @ OS_WNDC_HINST + @
    0
    createwndex
    dup 0=
    if
        \ "CreateWindowEx failed."
        cwex-fail-msg @ type
        abort
    else
        \ "CreateWindowEx succeeded!"
        cwex-ran-msg @ type
    then
    hwnd !
    hwnd @ 1 showwindow
    0=
    if
        show-error @ type
        abort
    else
        sw-ran-msg @ type
    then

    wnd-msg require-nz

    begin
        save-tors!
        save-tods!
        wnd-msg @ 0 0 0 getmsg 0 >
    while
        save-tors! save-tods!
        wnd-msg @ dup
        translatemsg drop
        save-tors! save-tods!
        dispatchmsg drop
    repeat
    wnd-msg @ 2 cells + @
;

var load-fail-msg
h" Loading windows environment failed.\n" load-fail-msg !
: load-and-run
    load-winstubs
    if
        first-win
    else
        load-fail-msg type
    then
;

\ Example:
\ #include <windows.h>
\
\ #define IDM_EXIT 1
\
\ static LRESULT CALLBACK WndProc(HWND hwnd, UINT msg, WPARAM wParam, LPARAM lParam)
\ {
\     switch (msg) {
\     case WM_COMMAND:
\         if (LOWORD(wParam) == IDM_EXIT)
\             DestroyWindow(hwnd);
\         return 0;
\     case WM_DESTROY:
\         PostQuitMessage(0);
\         return 0;
\     }
\     return DefWindowProcA(hwnd, msg, wParam, lParam);
\ }
\
\ int WINAPI WinMain(HINSTANCE hInst, HINSTANCE hPrev, LPSTR cmdLine, int nShow)
\ {
\     WNDCLASSA wc = {0};
\     wc.lpfnWndProc   = WndProc;
\     wc.hInstance     = hInst;
\     wc.hCursor       = LoadCursorA(NULL, (LPCSTR)IDC_ARROW);
\     wc.hbrBackground = (HBRUSH)(COLOR_WINDOW + 1);
\     wc.lpszClassName = "MinWin";
\     RegisterClassA(&wc);
\
\     HMENU bar  = CreateMenu();
\     HMENU file = CreatePopupMenu();
\     AppendMenuA(file, MF_STRING, IDM_EXIT, "E&xit");
\     AppendMenuA(bar,  MF_POPUP,  (UINT_PTR)file, "&File");
\
\     CreateWindowExA(0, "MinWin", "Minimal", WS_OVERLAPPEDWINDOW | WS_VISIBLE,
\                   CW_USEDEFAULT, CW_USEDEFAULT, 640, 480,
\                   NULL, bar, hInst, NULL);
\
\     MSG m;
\     while (GetMessageA(&m, NULL, 0, 0) > 0) {
\         TranslateMessage(&m);
\         DispatchMessageA(&m);
\     }
\     return (int)m.wParam;
\ }