%include "../defines.ninc"
%include "../macros.ninc"
bits 64
default rel
section .text

section .data start=0
frame_data:
data_tos:                 dq 0 ; filled by Forth word that calls into Windows
rtrn_tos:                 dq 0 ; filled by Forth word that calls into Windows
ptr_printf:               dq 0 ; Must be filled by Forth to enable printing of error messages
wp_thread:                dq 0, cfa_cb_ret
cb_thread_template:       dq 0, cfa_cb_ret
cfa_cb_ret:               dq _cb_ret


section .text follows=.data align=16

handler_template:
    mov rax, rsp      ; Stash the pointer to the bottom of any stack arguments we might have.
    mov r10, qword 0  ; This is where the handler word's XT goes.
    jmp cb_handler

cb_handler:
; enter_call. It leaves rcx, rdx, r8, and r9 untouched.
; push_frame_data, push in_callback, then subtract 8 more bytes for the pad. rsp is 16-aligned again.
; Load DATA_TOS_REG from frame_data+8 and RTRN_TOS_REG from frame_data+0.
; Store 1 in in_callback.
; Point IP_REG at thread cell 0.
; _NEXT.
    enter_call
    mov r11, [frame_data]
    mov RTRN_TOS_REG, [r11]
    mov DATA_TOS_REG, [r11 + 8]
    add rax, 8          ; move to address of first argument
    push qword 0        ; rsp>|<NULL>
    push rax            ; rsp>|<*sargs><NULL>
    lea rax, [cb_throw]
    push rax            ; rsp>|<*cb_throw><*sargs><NULL>
    xor rax, rax
    ; set IP_REG and _NEXT
    mov IP_REG, r10
    _NEXT

_cb_ret:
    ds_underflow 1
    stack_popq rax, DATA_TOS_REG
    leave_call
    ret

; private word for callback return

cb_throw: ; Don't reset the Forth runtime because rtrn_stack must correspond with machine stack frame info
    sub rsp, 32
    call [rel ptr_printf]
    add rsp, 32
    mov rax, 0 ; A default "failure" value.
    leave_call
    ret

; words for pushing the addresses of WndProc and cb_thread

_wp_thunk_addr:
    ds_overflow 1
    lea r8, [rel wp_thunk]
    stack_pushq r8, DATA_TOS_REG
    _NEXT

wp_thunk:
    mov rax, rsp
    lea r10, [rel _wp_thunk_addr]
    jmp WndProc

_cb_thread:
    ds_overflow 1
    lea r8, [rel cb_thread]
    stack_pushq r8, DATA_TOS_REG
    _NEXT

_test_thunk_addr:
    ds_overflow 1
    lea r8, [rel test_thunk]
    stack_pushq r8, DATA_TOS_REG
    _NEXT

test_thunk:
    mov rax, rsp
    lea r10, [rel cb_testthread]
    jmp WndProc

WndProc:
    mov rax, rsp
    mov r10, qword wp_thread
    jmp cb_handler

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