
true const windows-forth
var sigstr
var fstr
var errstr
var hlib
d" Could not find " const nf-msg

\ If h_u32 isn't present, find mba.forth and copy the code here, or use lla to get it.

\ Model for calling gpa: h_u32 @ mba @ cstr gpa
    h_u32 @ const cu32

\ ATOM is a 16-bit unsigned value. BOOL is a 32-bit signed int.
\ HMODULE, HWND, HMENU, HINSTANCE, LPCSTR, LPVOID, LPMSG, WPARAM, LPARAM, and LRESULT are all 64 bits wide.


\ Convenience word for binding with sigstr
    : sigbind sigstr @ bind ;

\ ( p -- p ) abort, naming fstr, if the lookup returned null
    : ?found dup 0= if nf-msg type fstr @ type lf abort then ;

\ ( -- ) fstr holds a DLL name. lla returns the existing handle if the DLL is already loaded.
    : uselib fstr @ cstr lla ?found hlib ! fstr var-free ;

\ ( -- <name> ) bind fstr's function from hlib using sigstr\ frees both strings
    : frezbind hlib @ fstr @ cstr gpa ?found fstr var-free sigbind sigstr var-free ;


\ GetModuleHandleA	kernel32	HMODULE GetModuleHandleA(LPCSTR lpModuleName);
\ use `gmha`


\ ================================ user32.dll ================================ \
    h" user32.dll" fstr !  uselib

\ LoadCursorA	user32	HCURSOR LoadCursorA(HINSTANCE hInstance, LPCSTR lpCursorName);
    h" q|ii" sigstr ! h" LoadCursorA" fstr ! frezbind loadcursor

\ CreateWindowExA	user32	HWND CreateWindowExA(DWORD dwExStyle, LPCSTR lpClassName, LPCSTR lpWindowName, DWORD dwStyle, int X, int Y, int nWidth, int nHeight, HWND hWndParent, HMENU hMenu, HINSTANCE hInstance, LPVOID lpParam);
    h" q|iiii8" sigstr !  h" CreateWindowExA" fstr !  frezbind createwndex

\ RegisterClassA	user32	ATOM RegisterClassA(const WNDCLASSA *lpWndClass);
\ ATOM is 16 bits\ `2` zero-extends ax.
    h" 2|i" sigstr !  h" RegisterClassA" fstr !  frezbind registerclass

\ GetMessageA	user32	BOOL GetMessageA(LPMSG lpMsg, HWND hWnd, UINT wMsgFilterMin, UINT wMsgFilterMax);
\ Signed: returns -1 on error.
    h" d|iiii" sigstr !  h" GetMessageA" fstr !  frezbind getmsg

\ TranslateMessage	user32	BOOL TranslateMessage(const MSG *lpMsg);
    h" d|i" sigstr !  h" TranslateMessage" fstr !  frezbind translatemsg

\ DispatchMessageA	user32	LRESULT DispatchMessageA(const MSG *lpMsg);
    h" q|i" sigstr !  h" DispatchMessageA" fstr !  frezbind dispatchmsg

\ PostQuitMessage	user32	void PostQuitMessage(int nExitCode);
    h" v|i" sigstr !  h" PostQuitMessage" fstr !  frezbind postquitmsg

\ DefWindowProcA	user32	LRESULT DefWindowProcA(HWND hWnd, UINT Msg, WPARAM wParam, LPARAM lParam);
    h" q|iiii" sigstr !  h" DefWindowProcA" fstr !  frezbind defwndproc

\ SetWindowPos	user32	BOOL SetWindowPos(HWND hWnd, HWND hWndInsertAfter, int X, int Y, int cx, int cy, UINT uFlags);
    h" d|iiii3" sigstr !  h" SetWindowPos" fstr !  frezbind setwndpos

\ SetWindowTextA	user32	BOOL SetWindowTextA(HWND hWnd, LPCSTR lpString);
    h" d|ii" sigstr !  h" SetWindowTextA" fstr !  frezbind setwndtext

\ GetSystemMenu	user32	HMENU GetSystemMenu(HWND hWnd, BOOL bRevert);
    h" q|ii" sigstr !  h" GetSystemMenu" fstr !  frezbind getsysmenu

\ AppendMenuA	user32	BOOL AppendMenuA(HMENU hMenu, UINT uFlags, UINT_PTR uIDNewItem, LPCSTR lpNewItem);
    h" d|iiii" sigstr !  h" AppendMenuA" fstr !  frezbind appendmenu

\ CreateMenu	user32	HMENU CreateMenu(void);
    h" q|" sigstr !  h" CreateMenu" fstr !  frezbind createmenu

\ CreatePopupMenu	user32	HMENU CreatePopupMenu(void);
    h" q|" sigstr !  h" CreatePopupMenu" fstr !  frezbind createpopupmenu

\ SetMenu	user32	BOOL SetMenu(HWND hWnd, HMENU hMenu);
    h" d|ii" sigstr !  h" SetMenu" fstr !  frezbind setmenu

\ DestroyWindow	user32	BOOL DestroyWindow(HWND hWnd);
    h" d|i" sigstr !  h" DestroyWindow" fstr !  frezbind destroywnd

\ MessageBoxA	user32	int MessageBoxA(HWND hWnd, LPCSTR lpText, LPCSTR lpCaption, UINT uType);
    h" d|iiii" sigstr !  h" MessageBoxA" fstr !  frezbind msgbox

\ TrackPopupMenu	user32	BOOL TrackPopupMenu(HMENU hMenu, UINT uFlags, int x, int y, int nReserved, HWND hWnd, const RECT *prcRect);
    h" d|iiii3" sigstr !  h" TrackPopupMenu" fstr !  frezbind trackpopupmenu

\ DestroyMenu	user32	BOOL DestroyMenu(HMENU hMenu);
    h" d|i" sigstr !  h" DestroyMenu" fstr !  frezbind destroymenu

\ GetMessagePos	user32	DWORD GetMessagePos(void);
\ x in the low word, y in the high word, each a signed 16-bit value.
    h" u|" sigstr !  h" GetMessagePos" fstr !  frezbind getmsgpos

\ GetKeyState	user32	SHORT GetKeyState(int nVirtKey);
\ `2` zero-extends ax\ the key is down when bit 15 is set.
    h" 2|i" sigstr !  h" GetKeyState" fstr !  frezbind getkeystate

\ SendMessageA	user32	LRESULT SendMessageA(HWND hWnd, UINT Msg, WPARAM wParam, LPARAM lParam);
    h" q|iiii" sigstr !  h" SendMessageA" fstr !  frezbind sendmsg

\ RegisterWindowMessageA	user32	UINT RegisterWindowMessageA(LPCSTR lpString);
    h" u|i" sigstr !  h" RegisterWindowMessageA" fstr !  frezbind registerwndmsg

\ IsDialogMessageA	user32	BOOL IsDialogMessageA(HWND hDlg, LPMSG lpMsg);
    h" d|ii" sigstr !  h" IsDialogMessageA" fstr !  frezbind isdialogmsg

\ ShowWindow	user32	BOOL ShowWindow(HWND hWnd, int nCmdShow);
    h" d|ii" sigstr !  h" ShowWindow" fstr !  frezbind showwindow

\ GetClientRect	user32	BOOL GetClientRect(HWND hWnd, LPRECT lpRect);
    h" d|ii" sigstr !  h" GetClientRect" fstr !  frezbind getclientrect

\ wsprintfA	user32	int wsprintfA(LPSTR unnamedParam1, LPCSTR unnamedParam2, ...);
\ Variadic, bound at fixed arity 4: ( buf fmt n1 n2 -- len ), enough for "Ln %d, Col %d".
\ wsprintfA has no float conversions, so the Win64 varargs rule (floats mirrored into
\ integer registers) never applies\ an all-integer fixed-arity call is the same call.
    h" d|iiii" sigstr !  h" wsprintfA" fstr !  frezbind wsprintf4

\ DialogBoxIndirectParamA	user32	INT_PTR DialogBoxIndirectParamA(HINSTANCE hInstance, LPCDLGTEMPLATEA hDialogTemplate, HWND hWndParent, DLGPROC lpDialogFunc, LPARAM dwInitParam);
    h" q|iiii1" sigstr !  h" DialogBoxIndirectParamA" fstr !  frezbind dialogboxindirectparam

\ GetDlgItemInt	user32	UINT GetDlgItemInt(HWND hDlg, int nIDDlgItem, BOOL *lpTranslated, BOOL bSigned);
    h" u|iiii" sigstr !  h" GetDlgItemInt" fstr !  frezbind getdlgitemint

\ EndDialog	user32	BOOL EndDialog(HWND hDlg, INT_PTR nResult);
    h" d|ii" sigstr !  h" EndDialog" fstr !  frezbind enddialog

\ SetFocus	user32	HWND SetFocus(HWND hWnd);
    h" q|i" sigstr !  h" SetFocus" fstr !  frezbind setfocus


\ =============================== kernel32.dll =============================== \
    h" kernel32.dll" fstr !  uselib

\ GetModuleHandleA	kernel32	HMODULE GetModuleHandleA(LPCSTR lpModuleName);
    h" q|i" sigstr !  h" GetModuleHandleA" fstr !  frezbind getmodulehandle

\ LoadLibraryA	kernel32	HMODULE LoadLibraryA(LPCSTR lpLibFileName);
    h" q|i" sigstr !  h" LoadLibraryA" fstr !  frezbind loadlibrary

\ GetCommandLineA	kernel32	LPSTR GetCommandLineA(void);
    h" q|" sigstr !  h" GetCommandLineA" fstr !  frezbind getcommandline

\ CreateFileA	kernel32	HANDLE CreateFileA(LPCSTR lpFileName, DWORD dwDesiredAccess, DWORD dwShareMode, LPSECURITY_ATTRIBUTES lpSecurityAttributes, DWORD dwCreationDisposition, DWORD dwFlagsAndAttributes, HANDLE hTemplateFile);
    h" q|iiii3" sigstr !  h" CreateFileA" fstr !  frezbind createfile

\ GetFileSize	kernel32	DWORD GetFileSize(HANDLE hFile, LPDWORD lpFileSizeHigh);
    h" u|ii" sigstr !  h" GetFileSize" fstr !  frezbind getfilesize

\ GlobalAlloc	kernel32	HGLOBAL GlobalAlloc(UINT uFlags, SIZE_T dwBytes);
    h" q|ii" sigstr !  h" GlobalAlloc" fstr !  frezbind globalalloc

\ GlobalFree	kernel32	HGLOBAL GlobalFree(HGLOBAL hMem);
    h" q|i" sigstr !  h" GlobalFree" fstr !  frezbind globalfree

\ ReadFile	kernel32	BOOL ReadFile(HANDLE hFile, LPVOID lpBuffer, DWORD nNumberOfBytesToRead, LPDWORD lpNumberOfBytesRead, LPOVERLAPPED lpOverlapped);
    h" d|iiii1" sigstr !  h" ReadFile" fstr !  frezbind readfile

\ WriteFile	kernel32	BOOL WriteFile(HANDLE hFile, LPCVOID lpBuffer, DWORD nNumberOfBytesToWrite, LPDWORD lpNumberOfBytesWritten, LPOVERLAPPED lpOverlapped);
    h" d|iiii1" sigstr !  h" WriteFile" fstr !  frezbind writefile

\ CloseHandle	kernel32	BOOL CloseHandle(HANDLE hObject);
    h" d|i" sigstr !  h" CloseHandle" fstr !  frezbind closehandle

\ GetLocalTime	kernel32	void GetLocalTime(LPSYSTEMTIME lpSystemTime);
    h" v|i" sigstr !  h" GetLocalTime" fstr !  frezbind getlocaltime

\ GetDateFormatA	kernel32	int GetDateFormatA(LCID Locale, DWORD dwFlags, const SYSTEMTIME *lpDate, LPCSTR lpFormat, LPSTR lpDateStr, int cchDate);
    h" d|iiii2" sigstr !  h" GetDateFormatA" fstr !  frezbind getdateformat

\ GetTimeFormatA	kernel32	int GetTimeFormatA(LCID Locale, DWORD dwFlags, const SYSTEMTIME *lpTime, LPCSTR lpFormat, LPSTR lpTimeStr, int cchTime);
    h" d|iiii2" sigstr !  h" GetTimeFormatA" fstr !  frezbind gettimeformat

\ ExitProcess	kernel32	void ExitProcess(UINT uExitCode);
    h" v|i" sigstr !  h" ExitProcess" fstr !  frezbind exitprocess


\ =============================== comdlg32.dll =============================== \
    h" comdlg32.dll" fstr !  uselib

\ GetOpenFileNameA	comdlg32	BOOL GetOpenFileNameA(LPOPENFILENAMEA unnamedParam1);
    h" d|i" sigstr !  h" GetOpenFileNameA" fstr !  frezbind getopenfilename

\ GetSaveFileNameA	comdlg32	BOOL GetSaveFileNameA(LPOPENFILENAMEA unnamedParam1);
    h" d|i" sigstr !  h" GetSaveFileNameA" fstr !  frezbind getsavefilename

\ ChooseFontW	comdlg32	BOOL ChooseFontW(LPCHOOSEFONTW unnamedParam1);
    h" d|i" sigstr !  h" ChooseFontW" fstr !  frezbind choosefontw

\ FindTextA	comdlg32	HWND FindTextA(LPFINDREPLACEA unnamedParam1);
    h" q|i" sigstr !  h" FindTextA" fstr !  frezbind findtext

\ ReplaceTextA	comdlg32	HWND ReplaceTextA(LPFINDREPLACEA unnamedParam1);
    h" q|i" sigstr !  h" ReplaceTextA" fstr !  frezbind replacetext

\ PrintDlgA	comdlg32	BOOL PrintDlgA(LPPRINTDLGA pPD);
    h" d|i" sigstr !  h" PrintDlgA" fstr !  frezbind printdlg

\ PageSetupDlgA	comdlg32	BOOL PageSetupDlgA(LPPAGESETUPDLGA unnamedParam1);
    h" d|i" sigstr !  h" PageSetupDlgA" fstr !  frezbind pagesetupdlg


\ ================================ gdi32.dll ================================= \
    h" gdi32.dll" fstr !  uselib

\ StartDocA	gdi32	int StartDocA(HDC hdc, const DOCINFOA *lpdi);
    h" d|ii" sigstr !  h" StartDocA" fstr !  frezbind startdoc

\ StartPage	gdi32	int StartPage(HDC hdc);
    h" d|i" sigstr !  h" StartPage" fstr !  frezbind startpage

\ EndPage	gdi32	int EndPage(HDC hdc);
    h" d|i" sigstr !  h" EndPage" fstr !  frezbind endpage

\ EndDoc	gdi32	int EndDoc(HDC hdc);
    h" d|i" sigstr !  h" EndDoc" fstr !  frezbind enddoc

\ GetDeviceCaps	gdi32	int GetDeviceCaps(HDC hdc, int index);
    h" d|ii" sigstr !  h" GetDeviceCaps" fstr !  frezbind getdevicecaps

\ DeleteDC	gdi32	BOOL DeleteDC(HDC hdc);
    h" d|i" sigstr !  h" DeleteDC" fstr !  frezbind deletedc


\ =============================== shell32.dll ================================ \
    h" shell32.dll" fstr !  uselib

\ ShellExecuteA	shell32	HINSTANCE ShellExecuteA(HWND hwnd, LPCSTR lpOperation, LPCSTR lpFile, LPCSTR lpParameters, LPCSTR lpDirectory, INT nShowCmd);
\ Returns a value greater than 32 on success.
    h" q|iiii2" sigstr !  h" ShellExecuteA" fstr !  frezbind shellexecute

include @MAXIFORTH_ROOT@\windows\windows-constants.forth

\ ============= Proof of concept for "Hello, dynamic world!" ================= \

\ ================ Load virtual memory functions from kernel32.dll =========== \
    h" kernel32.dll" fstr ! uselib
\
\ LPVOID VirtualAlloc(
\     LPVOID lpAddress,          // NULL = let the system choose
\     SIZE_T dwSize,
\     DWORD  flAllocationType,   // MEM_COMMIT | MEM_RESERVE = 0x3000
\     DWORD  flProtect           // PAGE_READWRITE = 0x04, PAGE_EXECUTE_READWRITE = 0x40
\ );
     h" q|iiii" sigstr ! h" VirtualAlloc" fstr ! frezbind virtualalloc

\
\ BOOL VirtualProtect(
\     LPVOID lpAddress,
\     SIZE_T dwSize,
\     DWORD  flNewProtect,       // PAGE_EXECUTE_READ = 0x20
\     PDWORD lpflOldProtect      // must be non-NULL, points to a writable DWORD
\ );
    h" d|iiii" sigstr ! h" VirtualProtect" fstr ! frezbind virtualprotect

\ BOOL FlushInstructionCache(
\     HANDLE  hProcess,          // GetCurrentProcess() = (HANDLE)-1
\     LPCVOID lpBaseAddress,
\     SIZE_T  dwSize
\ );
    h" d|iii" sigstr ! h" FlushInstructionCache" fstr ! frezbind flushicache

\ BOOL VirtualFree(
\     LPVOID lpAddress,
\     SIZE_T dwSize,             // must be 0 with MEM_RELEASE
\     DWORD  dwFreeType          // MEM_RELEASE = 0x8000
\ );
    h" d|iii" sigstr ! h" VirtualFree" fstr ! frezbind virtualfree

\ HANDLE CreateThread(
\     LPSECURITY_ATTRIBUTES  lpThreadAttributes,  // NULL
\     SIZE_T                 dwStackSize,         // 0 = default
\     LPTHREAD_START_ROUTINE lpStartAddress,      // DWORD WINAPI fn(LPVOID)
\     LPVOID                 lpParameter,
\     DWORD                  dwCreationFlags,     // 0 = run immediately
\     LPDWORD                lpThreadId           // may be NULL
\ );

    h" q|iiii2" sigstr ! h" CreateThread" fstr ! frezbind createthread \ maxiForth is single-threaded!

\ get-cb-mem ( size -- address)
\ This will pass the correct protection and allocation type
\ Getting the memory twice will return the same address, unless you futz with cb-mem. (DO NOT FUTZ WITH cb-mem!!!)
var old-protect
var cb-mem
>hex 40 >dec const PAGE_EXECUTE_READWRITE
: get-cb-mem
    cb-mem @ 0 =
    if
        0                      \ lpAddress
        1 12 <<                \ dwSize
        >hex 3000 >dec         \ flAllocationType, given in hex for the constant
        PAGE_EXECUTE_READWRITE \ flProtect
        virtualalloc
        dup cb-mem !
    else
        cb-mem @
    then
;

var len-stubs
\ TODO: Installation configuration needed if this will be distributed
var winstubs-bin h" C:\\Users\\mknor\\CLionProjects\\core_forth\\windows\\winstubs.bin" winstubs-bin !
var mode-read-binary h" rb" mode-read-binary !

\ ( file-handle -- file-handle length )
: get-file-length
    dup 0 2 fseek
    0 <>
    if
        false exit
    then
    dup dup ftell
    swap rewind
;

var last-stubs-file

\ get and store printf
var lp-printf
h" printf" const nm-printf
h" msvcrt.dll" const nm-msvcrt
nm-msvcrt cstr lla const hndl-msvcrt \ TODO: We assume this succeeds
hndl-msvcrt nm-printf cstr gpa lp-printf ! \ TODO: We assume this succeeds
\ ditto for fflush so that fatal errors get flushed from the correct stream
var lp-fflush
h" fflush" const nm-fflush
hndl-msvcrt nm-fflush cstr gpa lp-fflush !
var dummy

\ * this is the actual offset of the thunk template, not a slot for it. It must be resolved
\ at copy-time with cb-mem or get-cb-mem

\ ( offset base -- abs )
: resolve-addr @ + ;

\ Resolve initialized slot. An initialized slot contains the base-relative
\ offset of a location inside the binary. res-ptr! "resolves" these slots
\ by adding the base address to the value in the slot, producing an
\ absolute address, and writing the value back into the slot.
\ ( offset var-base -- <ptr at offset from var-base is absolute> )

: res-ptr!
    \ get ptr absolute address:
    resolve-addr                                  \ ( offset -- abs-ptr-addr )
    \ get value
    dup @                                         \ ( abs-ptr-addr -- abs-ptr-addr ptr-value )
    \ resolve address from ptr
    cb-mem resolve-addr                           \ ( abs-ptr-addr ptr-value -- abs-ptr-addr abs-ptr-value )
    \ replace value in ptr with resolved address
    swap !                                        \ ( ptr-addr abs-ptr-value -- <abs addr written to ptr)
;



\ Run res-ptr! on a slot before running res-thru! on it. res-thru! reads the absolute address
\ stored at base + offset and then does res-ptr! on that address

\ pre: val at base+offset is abs address of final slot, final slot contains a base-relative offset

\ ( offset var-base -- <indirected slot is updated> )
: res-thru!
    dup rot swap resolve-addr @ dup \ ( offset var-base -- var-base ptr-final-slot ptr-final-slot)
    @                               \ ( var-base ptr-final-slot ptr-final-slot -- var-base ptr-final-slot final-offset )
    rot                             \ ( var-base ptr-final-slot final-offset -- ptr-final-slot final-offset var-base )
    @ +                             \ ( ptr-final-slot final-offset var-base -- ptr-final-slot ptr-final )
    swap !                          \ ( ptr-final-slot ptr-final -- <abs-final value written to ptr-final-slot> )
;

\ ( -- )
: forth-open @ cstr swap @ cstr swap fopen ;

var va-here
var winstubs-loaded
\ ( -- [true|false] <attempt was made to initialize windows block> )
: init-win-block
    winstubs-bin mode-read-binary forth-open  \ ( -- fh )
    dup 0 =
    if
        false winstubs-loaded ! \ keep our promise from above
        exit \ false already on stack ( fh(0) -- false)
    then

    get-file-length                     \ ( fh -- fh len )
    dup 0 =                             \ ( fh len -- fh len bool )
    if                                  \ ( fh len bool -- fh len )
        false winstubs-loaded !         \ ( fh len -- <winstubs-loaded indicates failure> ) keep our promise from above
        swap fclose exit                \ ( fh len(0) -- false )
    then

    len-stubs !                         \ ( fh len -- fh )
    get-cb-mem                          \ ( fh -- fh [cb-mem|false] )
    dup 0 =                             \ ( fh [cb-mem|false] -- fh [cb-mem|false] [true|false] )
    if                                  \ ( fh [cb-mem|false] -- fh [cb-mem|false] )
        winstubs-loaded !               \ ( fh false -- fh ) keep our promise from above
        fclose drop false exit          \ ( fh -- 0 )
    then

    va-here !                           \ (fh cb-mem -- fh )

    \ fread ( pbuffer size count fpointer -- count )
    last-stubs-file !                   \ ( fh -- <stub file handle preserved> )
    va-here @           \ ( pbuffer     \ ( -- ptr-to-free )
    1                   \ size          \ ( ptr-to-free -- ptr-to-free 1 )
    len-stubs @         \ count         \ ( ptr-to-free 1 -- ptr-to-free 1 size-winstubs-bin )
    last-stubs-file @   \ fpointer      \ ( ptr-to-free 1 size-winstubs-bin -- ptr-to-free 1 size-winstubs-bin stub-handle )
    fread               \ -- count )    \ ( ptr-to-free 1 size-winstubs-bin stub-handle -- count )

    dup 0 =
    if                                  \ ( count -- count)
        drop false winstubs-loaded !    \ ( 0 -- 0 <promise kept> )
        last-stubs-file @ fclose        \ ( 0 -- 0 status <stubs file closed> )
        drop exit                       \ ( 0 status -- false )
    then

    cb-mem @ + va-here !                \ ( count -- <va-here moved to start of free memory>
    true
;

>hex
    00 const OS_PTR_PRINTF             \ [x] windows load, write
    08 const OS_PTR_FFLUSH             \ [x] windows load, write
    10 const OS_TOS_RECORD             \ --- alias, not sure if will keep
    10 const OS_DATA_TOS               \ [-] windows call, write
    18 const OS_RTRN_TOS               \ [-] windows call, write
    20 const OS_PTR_XT_CB_RET          \ [x] windows load, resolve [+] and resolve through [+]
    28 const OS_THROW_ADDR_THUNK       \ [+] windows load, resolve [+] and resolve through [+]
    30 const OS_XT_HNDLR_THUNK_REL     \ [+] callback patch, write XT, do not resolve cb global [ ]
    38 const OS_PTR_TOS_REC_THUNK      \ [+] windows load, resolve [+] and resolve through [+]
    40 const OS_PTR_TOS_REC_CB_RET     \ [+] windows loud, resolve [+] and resolve through [+]
    48 const OS_THUNK_SIZE             \ [+] callback stamp time, don't patch
    50 const OS_CFA_CB_RET             \ [ ] code field address for cb_ret in trampoline
    58 const OS_THUNK_TEMPLATE         \ [+] callback stamp time, template to copy, value
>dec

: save-tods! sp@ cb-mem @ OS_DATA_TOS + ! ;
: save-tors! rp@ cb-mem @ OS_RTRN_TOS + ! ;

\ ( value offset -- <value written to cb-mem + offset> )
: cb-mem-rel! cb-mem resolve-addr ! ;

: resolve-win-block
    \ insert printf and fflush into their slots

    lp-printf @ OS_PTR_PRINTF cb-mem-rel!
    lp-fflush @ OS_PTR_FFLUSH cb-mem-rel!

    \ cb-mem res-ptr!
    \ cb-mem res-thru!
    OS_PTR_XT_CB_RET cb-mem res-ptr!
    OS_PTR_XT_CB_RET cb-mem res-thru!

    OS_THROW_ADDR_THUNK cb-mem res-ptr!
    OS_THROW_ADDR_THUNK cb-mem res-thru!

    OS_PTR_TOS_REC_THUNK cb-mem res-ptr!
    OS_PTR_TOS_REC_THUNK cb-mem res-thru!

    OS_PTR_TOS_REC_CB_RET cb-mem res-ptr!
    OS_PTR_TOS_REC_CB_RET cb-mem res-thru!

    OS_CFA_CB_RET cb-mem res-ptr!
;

: load-winstubs
    winstubs-loaded @
    if
        true exit
    then

    true winstubs-loaded !   \ making a promise!

    init-win-block

    dup
    if
        resolve-win-block
    else
        dup winstubs-loaded ! \ false
    then
;

var new-thunk-addr

\ ( <cb-mem must be initialized> -- va-here-old-val )
: stamp-thunk
    cb-mem @ OS_THUNK_TEMPLATE +    \ src
    va-here @                       \ dest
    cb-mem @ OS_THUNK_SIZE + @      \ count
    cmove                           \ ( src dest count -- <thunk is copied to va-here> )
    va-here @ dup                   \ ( -- va-here-old-val va-here-old-val )
    cb-mem @ OS_THUNK_SIZE + @ +    \ ( va-here-old-val va-here-old-val -- va-here-old-val va-here-new-val )
    va-here !                       \ ( va-here-old-val va-here-new-val -- va-here-old-val <va-here contains va-here-new-val> )
;

\ Copies the thunk to a new memory location and patches the thread with the XT for the handler word.
\ Leaves the address of the callback on the stack.
\ Typical usage: ... ' my_handler_word creat-callback <stash for later> ... registerclass

\ ( xt -- [va-here-old / cb-addr] < callback thunk is created at cb-addr> )
: create-callback
    stamp-thunk dup                               \ ( xt -- xt cb-addr cb-addr <callback stamped at cb-addr> )
    cb-mem @ OS_XT_HNDLR_THUNK_REL + @ +          \ ( xt cb-addr cb-addr -- xt cb-addr xt-slot-addr )
    rot swap !                                    \ ( xt cb-addr xt-slot-addr -- cb-addr <thunk is patched> )
;