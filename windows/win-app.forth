' windows-forth 0 =
if
    include @MAXIFORTH_ROOT@\windows\windows.forth
then

\ build the menu

\ register a new class

\ create and show

\ run the message loop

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

1 const IDM_EXIT
: wndproc
    \ pick out msg from the stack
    >r >r dup r> r> rot

    switch
        WM_COMMAND case
            >r dup r> swap \ wParam TODO: verify proper conversion to 32-bit by binding
            IDM_EXIT =
            if
                >r >r dup r> r> rot destroywnd
            then
            0 exit
            break
        WM_DESTROY case
            0 postquitmsg
            0 exit
            break
    end-switch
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

: h-wndclass 72 calloc ;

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
: first-win
    \     WNDCLASSA wc = {0};
    h-wndclass var wndclass !
    wndclass require-nz

    \ wc.lpfnWndProc   = WndProc;
    ' wndproc create-callback ptr-wnd-proc !
    wndclass @ ptr-wnd-proc @ swap OS_WNDC_WNDPR struct! \ ptr-wnd-proc might be overkill

    \ wc.hInstance     = hInst;
    0 gmha wndclass @ OS_WNDC_HINST struct!

    \ wc.hCursor       = LoadCursorA(NULL, (LPCSTR)IDC_ARROW);
    0 IDC_ARROW loadcursor wndclass @ OS_WNDC_HCURS struct!

    \ wc.hbrBackground = (HBRUSH)(COLOR_WINDOW + 1);
    COLOR_WINDOW 1 + wndclass @ OS_WNDC_HBRBG struct!

    \ wc.lpszClassName = "MinWin";
    class-name @ wndclass @ OS_WNDC_CLSNM

    wndclass registerclass

    \ HMENU bar  = CreateMenu();
    \ HMENU file = CreatePopupMenu();
    \ AppendMenuA(file, MF_STRING, IDM_EXIT, "E&xit");
    \ AppendMenuA(bar,  MF_POPUP,  (UINT_PTR)file, "&File");
    createmenu wnd-bar !
    createpopupmenu wnd-file !
    wnd-file @ MF_STRING IDM_EXIT exit-str appendmenu
    wnd-bar @ MF_POPUP wnd-file @ appendmenu

    0
    class-name @
    window-name @
    WS_OVERLAPPEDWINDOW WS_VISIBLE or
    CW_USEDEFAULT
    dup
    640
    480
    0
    wnd-bar @
    wndclass @ OS_WNDC_HINST + @
    0
    createwndex

    wnd-msg require-nz
    begin
        wnd-msg @ 0 0 0 getmsg 0 >
    while
        wnd-msg @ dup
        translatemsg
        dispatchmsg
    repeat
    wnd-msg @ 2 cells + @
;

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