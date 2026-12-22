true const windows-constants-forth
\ =============================== Windows constants  ================================ \

\ comments in this section adopted from TinyRetroPad source
>dec
800        const WindowWidth         \ window startup size
640        const WindowHeight
1001       const IDC_EDIT            \ WinAPI EDIT control from WinAPI
>hex
400 const WM_USER
>dec
WM_USER 53 + const EM_EXLIMITTEXT      \ Rich Edit: raise user editing text limit
WM_USER 68 + const EM_SETCHARFORMAT    \ Rich Edit: set text format
WM_USER 69 + const EM_SETEVENTMASK     \ Rich Edit: choose which notifications parent gets
WM_USER 72 + const EM_SETTARGETDEVICE  \ Rich Edit: wrapping target width

>hex
4  const SCF_ALL             \ Rich Edit: apply format to all text
1  const ENM_CHANGE          \ Rich Edit: send EN_CHANGE notifications
20000000  const CFM_FACE            \ Rich Edit: use font face name

>dec
128        const MAX_CMD_PATH        \ holds startup file path from dropped file
128        const MAX_TITLE           \ holds window title text (file name and if dirty * )

>hex
0E100     const IDM_SAVE            \ Save menu ID (WM_SYSCOMMAND)
0E200     const IDM_FILE_NEW
0E201     const IDM_FILE_EXIT
0E202     const IDM_FILE_OPEN
0E203     const IDM_FILE_SAVEAS
0E204     const IDM_FILE_PRINT
0E205     const IDM_FILE_PAGESETUP
0E210     const IDM_EDIT_UNDO
0E211     const IDM_EDIT_CUT
0E212     const IDM_EDIT_COPY
0E213     const IDM_EDIT_PASTE
0E214     const IDM_EDIT_DELETE
0E215     const IDM_EDIT_SELALL
0E216     const IDM_EDIT_TIME
0E217     const IDM_EDIT_FIND
0E218     const IDM_EDIT_FINDNEXT
0E219     const IDM_EDIT_REPLACE
0E21A     const IDM_EDIT_GOTO
0E220     const IDM_FMT_WRAP
0E221     const IDM_FMT_FONT
0E230     const IDM_VIEW_STATUS
0E240     const IDM_HELP_ABOUT
0E241     const IDM_HELP_VIEWHELP

>dec
1000         const IDC_GOEDIT          \ Go To dialog edit field id
WM_USER 57 + const EM_FORMATRANGE      \ Rich Edit: render text to a DC (printing)
20           const SBHEIGHT

\ ====================== application constants ======================= \
>hex
0001 const WM_CREATE
0002 const WM_DESTROY
0005 const WM_SIZE
000D const WM_GETTEXT
000E const WM_GETTEXTLENGTH
004E const WM_NOTIFY
0100 const WM_KEYDOWN
0110 const WM_INITDIALOG
0111 const WM_COMMAND
0112 const WM_SYSCOMMAND
0300 const WM_CUT
0301 const WM_COPY
0302 const WM_PASTE
0303 const WM_CLEAR
0304 const WM_UNDO
0400 const WM_USER
00B1 const EM_SETSEL
00B7 const EM_SCROLLCARET
00BB const EM_LINEINDEX
00C2 const EM_REPLACESEL
0434 const EM_EXGETSEL
0436 const EM_EXLINEFROMCHAR
0437 const EM_EXSETSEL
044F const EM_FINDTEXTEXA
0300 const EN_CHANGE
0702 const EN_SELCHANGE
00020000 const ENM_MOUSEEVENTS
00080000 const ENM_SELCHANGE
00000001 const CFM_BOLD
00000002 const CFM_ITALIC
80000000 const CFM_SIZE
00000001 const CFE_BOLD
00000002 const CFE_ITALIC
00CF0000 const WS_OVERLAPPEDWINDOW
80000000 const WS_POPUP
40000000 const WS_CHILD
10000000 const WS_VISIBLE
00C00000 const WS_CAPTION
00800000 const WS_BORDER
00200000 const WS_VSCROLL
00080000 const WS_SYSMENU
00010000 const WS_TABSTOP
00020000 const WS_EX_STATICEDGE
0000 const ES_LEFT
0004 const ES_MULTILINE
0040 const ES_AUTOVSCROLL
2000 const ES_NUMBER
00000001 const BS_DEFPUSHBUTTON
80 const DS_MODALFRAME
80000000 const CW_USEDEFAULT
0000 const MF_STRING
0001 const MF_GRAYED
0010 const MF_POPUP
0800 const MF_SEPARATOR
0000 const MB_OK
0003 const MB_YESNOCANCEL
0020 const MB_ICONQUESTION
0040 const MB_ICONINFORMATION
0004 const SWP_NOZORDER
10 const VK_SHIFT
11 const VK_CONTROL
72 const VK_F3
74 const VK_F5
80000000 const GENERIC_READ
40000000 const GENERIC_WRITE
00000001 const FILE_SHARE_READ
00000080 const FILE_ATTRIBUTE_NORMAL
0000 const GMEM_FIXED
0400 const LOCALE_USER_DEFAULT
00000001 const DATE_SHORTDATE
0002 const OFN_OVERWRITEPROMPT
0004 const OFN_HIDEREADONLY
0800 const OFN_PATHMUSTEXIST
1000 const OFN_FILEMUSTEXIST
0001 const CF_SCREENFONTS
0100 const CF_EFFECTS
0001 const FR_DOWN
0004 const FR_MATCHCASE
0010 const FR_REPLACE
0020 const FR_REPLACEALL
0040 const FR_DIALOGTERM
0004 const PD_NOSELECTION
0008 const PD_NOPAGENUMS
0100 const PD_RETURNDC
>dec
1 const IDOK
2 const IDCANCEL
7 const IDNO
0 const SW_HIDE
1 const SW_SHOWNORMAL
5 const SW_SHOW
2 const CREATE_ALWAYS
3 const OPEN_EXISTING
-1 const INVALID_HANDLE_VALUE
32 const LF_FACESIZE
8 const HORZRES
10 const VERTRES
88 const LOGPIXELSX
90 const LOGPIXELSY
0 const NULL
0 const FALSE
1 const TRUE

h" CreateWindowExA" const CreateWindowExA                 \ create main window \ EDIT control
h" GetModuleHandleA" const GetModuleHandleA               \ get HINSTANCE
h" LoadLibraryA" const LoadLibraryA                       \ load modern Rich Edit DLL
h" RegisterClassA" const RegisterClassA                   \ rgstr wndw class (was RegisterClassExA@4)
h" GetMessageA" const GetMessageA                         \ message loop get
h" TranslateMessage" const TranslateMessage               \ translate keys
h" DispatchMessageA" const DispatchMessageA               \ dispatch to WndProc
h" PostQuitMessage" const PostQuitMessage                 \ exit message loop
h" DefWindowProcA" const DefWindowProcA                   \ default window handling
h" SetWindowPos" const SetWindowPos                       \ resize EDIT control
h" GetCommandLineA" const GetCommandLineA                 \ get startup file path
h" CreateFileA" const CreateFileA                         \ open file (read/write)
h" GetFileSize" const GetFileSize                         \ get file size
h" GlobalAlloc" const GlobalAlloc                         \ allocate buffer
h" GlobalFree" const GlobalFree                           \ free buffer
h" ReadFile" const ReadFile                               \ read file into EDIT
h" WriteFile" const WriteFile                             \ save EDIT to file
h" CloseHandle" const CloseHandle                         \ close file handle
h" SetWindowTextA" const SetWindowTextA                   \ set title / EDIT text
h" GetSystemMenu" const GetSystemMenu                     \ get system menu
h" AppendMenuA" const AppendMenuA                         \ add Save menu item
h" CreateMenu" const CreateMenu                           \ create main menu bar
h" CreatePopupMenu" const CreatePopupMenu                 \ create each drop-down menu
h" SetMenu" const SetMenu                                 \ attach menu bar to main window
h" DestroyWindow" const DestroyWindow                     \ close main window
h" GetOpenFileNameA" const GetOpenFileNameA               \ common file open dialog
h" GetSaveFileNameA" const GetSaveFileNameA               \ common file save dialog
h" GetLocalTime" const GetLocalTime                       \ current local time
h" GetDateFormatA" const GetDateFormatA                   \ date formatting
h" GetTimeFormatA" const GetTimeFormatA                   \ time formatting
h" MessageBoxA" const MessageBoxA                         \ simple About dialog
h" TrackPopupMenu" const TrackPopupMenu                   \ show context popup menu
h" DestroyMenu" const DestroyMenu                         \ free a menu handle
h" GetMessagePos" const GetMessagePos                     \ screen coords of last msg
h" GetKeyState" const GetKeyState                         \ shortcut modifier state
h" SendMessageA" const SendMessageA                       \ talk to EDIT control
h" ChooseFontW" const ChooseFontW                         \ common font picker dialog
h" FindTextA" const FindTextA                             \ common Find dialog
h" ReplaceTextA" const ReplaceTextA                       \ common Replace dialog
h" RegisterWindowMessageA" const RegisterWindowMessageA   \ FINDMSGSTRING message id
h" IsDialogMessageA" const IsDialogMessageA               \ route keys to find dialog
h" PrintDlgA" const PrintDlgA                             \ common Print dialog (returns DC)
h" StartDocA" const StartDocA                             \ begin print job
h" StartPage" const StartPage                             \ begin a printed page
h" EndPage" const EndPage                                 \ finish a printed page
h" EndDoc" const EndDoc                                   \ finish print job
h" GetDeviceCaps" const GetDeviceCaps                     \ printer resolution/size
h" DeleteDC" const DeleteDC                               \ release printer DC
h" ShowWindow" const ShowWindow                           \ show/hide status bar
h" GetClientRect" const GetClientRect                     \ client size for relayout
h" wsprintfA" const wsprintfA                             \ format Ln/Col string
h" ShellExecuteA" const ShellExecuteA                     \ open help URL in browser
h" PageSetupDlgA" const PageSetupDlgA                     \ common Page Setup dialog
h" DialogBoxIndirectParamA" const DialogBoxIndirectParamA \ in-memory Go To dialog
h" GetDlgItemInt" const GetDlgItemInt                     \ read Go To line number
h" EndDialog" const EndDialog                             \ close Go To dialog
h" SetFocus" const SetFocus                               \ focus edit control after commands
h" ExitProcess" const ExitProcess                         \ terminate process cleanly