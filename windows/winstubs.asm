bits 64
%include "defines.ninc"
%include "macros.ninc"

FFAE equ 7
default rel
section .data start=0
frame_data:
rtrn_tos:                  dq 0 ; patched by Forth word that calls into Windows
data_tos:                  dq 0 ; patched by Forth word that calls into Windows
ptr_printf:                dq 0 ; patched by Forth at Windows load time
ptr_fflush:                dq 0 ; patched by Forth at Windows load time
slot_cb_handler:           dq thunk_template.cb_handler
slot_xt_cb_ret:            dq thunk_template.xt_cb_ret
loc_cb_throw:              dq cb_throw ; patched by Forth with base addr at Windows load time
; used to get abs address at callback registration time
slot_xt_handler_thunk_rel: dq thunk_template.cb_thread - thunk_template
thunk_size:                dq thunk_template.end - thunk_template


; The thunk template must be copied to a new location and patched (in either order).
; The copied+patched value becomes the callback to register.
thunk_template:
    enter_call
    lea r10, [rel .cb_thread]
    jmp [rel .cb_handler]
.cb_handler:
    dq cb_handler ; patched by Forth with base address at Windows load time
.cb_thread:
    dq 0xefbeadde ; patched by Forth with XT of handler at thunk registration (copy-bless step) time
.xt_cb_ret:
    dq cb_ret     ; patched by Forth with base address at Windows load time
.end:

cb_handler:
; enter_call. It leaves rcx, rdx, r8, and r9 untouched.
; push_frame_data, push in_callback, then subtract 8 more bytes for the pad. rsp is 16-aligned again.
; Load DATA_TOS_REG from frame_data+8 and RTRN_TOS_REG from frame_data+0.
; Store 1 in in_callback.
; Point IP_REG at thread cell 0.
; _NEXT.
    ; Stash the pointer to the bottom of any stack arguments we might have.
    push qword 112
    mov r11, [frame_data]
    mov RTRN_TOS_REG, [r11]
    push RTRN_TOS_REG   ; minimum value for underflow checks, exact value for return check
    mov DATA_TOS_REG, [r11 + 8]
    push DATA_TOS_REG   ; minimum value for underflow checks, exact value for return check
    lea rax, [cb_throw]
    push rax  ; rsp>|<*cb_throw><data_tos><rtrn_tos><*sargs><NULL?><state...><pushed_rbp><sargs...>
    xor rax, rax
    ; set IP_REG and _NEXT
    mov IP_REG, r10
    _NEXT

cb_ret:
    ds_underflow 1
    stack_popq rax, DATA_TOS_REG
    leave_call
    ret

cb_throw: ; Don't reset the Forth runtime because rtrn_stack must correspond with machine stack frame info
    sub rsp, 32
    call [rel ptr_printf]
    call [rel ptr_fflush]
    add rsp, 32
    mov rax, FFAE
    int 0x29

; words for pushing the addresses of WndProc and cb_thread

; _wp_thunk_addr:
;     ds_overflow 1
;     lea r8, [rel wp_thunk]
;     stack_pushq r8, DATA_TOS_REG
;     _NEXT
; 
; wp_thunk:
;     mov rax, rsp
;     lea r10, [rel _wp_thunk_addr]
;     jmp WndProc
; 
; _cb_thread:
;     ds_overflow 1
;     lea r8, [rel cb_thread]
;     stack_pushq r8, DATA_TOS_REG
;     _NEXT
; 
; _test_thunk_addr:
;     ds_overflow 1
;     lea r8, [rel test_thunk]
;     stack_pushq r8, DATA_TOS_REG
;     _NEXT
; 
; test_thunk:
;     mov rax, rsp
;     lea r10, [rel cb_testthread]
;     jmp WndProc
; 
; WndProc:
;     mov rax, rsp
;     mov r10, qword wp_thread
;     jmp cb_handler
;

section .text follows=.data align=16
%include "errors.ninc"
; ************************ Museum ***************************** ;

; section .data
;     hello_dynamic:      db "Hello, Dynamic World!", 10, 0
;     align 16
;     printf_ptr:          dq 0xefbeadde; 0xDEADBEEF
; section .text
;     ; extern printf
;     print_message:
;         push rbp
;         mov rbp, rsp
;         sub rsp, 32
;         lea rcx, [hello_dynamic]
;         call [printf_ptr]
;         add rsp, 32
;         mov rsp, rbp
;         pop rbp
;         ret
;