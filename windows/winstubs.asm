bits 64
%include "defines.ninc"
%include "macros.ninc"

FFAE equ 7
default rel
section .data start=0

ptr_printf:                dq 0     ; patched by Forth at Windows load time
ptr_fflush:                dq 0     ; patched by Forth at Windows load time
tos_record:
    data_tos:              dq 0     ; patched by Forth at Window entry/re-entry, pushed to stack on callback entry
    rtrn_tos:              dq 0     ; patched by Forth at Window entry/re-entry, pushed to stack on callback entry
ptr_xt_cb_ret:             dq thunk_template.xt_cb_ret ; resolved and resolved through at Windows load time
cb_throw_addr_thunk:       dq thunk_template.cb_throw_addr ; patched at callback patch time
xt_handler_thunk_rel:      dq thunk_template.cb_thread - thunk_template ; patched at callback registration time
ptr_tos_record_thunk:      dq thunk_template.tos_record
ptr_tos_record_cb_ret:     dq cb_ret.tos_record
thunk_size:                dq thunk_template.end - thunk_template
cfa_cb_ret:                dq cb_ret
; The thunk template must be copied to a new location and patched (in either order).
; The copied+patched value becomes the callback to register.
thunk_template:
    ; enter_call. It leaves rcx, rdx, r8, and r9 untouched.
    enter_call
    lea r10, [.cb_thread] ; so the template can be relocatable and we can jump

    ; copy rtrn_tos through RTRN_TOS_REG and push it onto the machine stack
    mov rax, [.tos_record]
    mov RTRN_TOS_REG, [rax + 8]
    push RTRN_TOS_REG ; so cb_ret can find it

    ; copy data_tos through DATA_TOS_REG and push it onto the machine stack
    mov DATA_TOS_REG, [rax]
    push DATA_TOS_REG   ; so cb_ret can find it

    ; push address of cb_throw onto the machine stack
    push qword  [.cb_throw_addr] ; rsp->|<*cb_throw><data_tos><rtrn_tos><enter_call state...><pushed_rbp><sargs...>
    ; TODO: Implement underflow and overflow checks in maxiForth.
    ; TODO: Use them to guarantee headroom before calling into Windows

    ; push args onto Forth stack
    mov [DATA_TOS_REG], rcx
    mov edx, edx
    mov [DATA_TOS_REG + CELL_SIZE], rdx
    mov [DATA_TOS_REG + 2*CELL_SIZE], r8
    mov [DATA_TOS_REG + 3*CELL_SIZE], r9
    add DATA_TOS_REG, 32
    ; set IP_REG and _NEXT
    mov IP_REG, r10
    _NEXT
    .cb_thread:
        .handler_xt:    dq 0            ; patched by Forth with XT of handler at callback patch time
        .xt_cb_ret:     dq cfa_cb_ret   ; patched by Forth with base address at Windows load time
    .tos_record:    dq tos_record       ; patched by forth with base address at Windows load time
    .cb_throw_addr: dq cb_throw         ; patched by Forth with base address at Windows load time
.end:

; TODO: cb_ret must ensure that DATA_TOS_REG matches the saved stack value

cb_ret:
    ; check that DATA_TOS_REG is [rsp + 0x08] + 8 and RTRN_TOS_REG matches the value at [rsp+0x10]
    ; maxiForth caller must guarantee one cell is available on the data stack.
    mov rax, [rsp + 0x08]
    add rax, qword 8
    cmp rax, DATA_TOS_REG
    je .data_clear
    lea rcx, [msg_data_unbalanced]
    jmp [rsp]
    .data_clear:
    mov rax, [rsp + 0x10]
    cmp rax, RTRN_TOS_REG
    je .rtrn_clear
    lea rcx, [msg_rtrn_unbalanced]
    .rtrn_clear:
    movups xmm0, [rsp+8]
    mov rax, [.tos_record]
    movups [rax], xmm0

    stack_popq rax, DATA_TOS_REG
    ; move rsp over *cb_throw, data_tos, and rtrn_tos
    add rsp, 24
    leave_call
    ret
    .tos_record: dq tos_record

cb_throw: ; Don't reset the Forth runtime because rtrn_stack must correspond with machine stack frame info
    sub rsp, 32
    call [rel ptr_printf]
    call [rel ptr_fflush]
    add rsp, 32
    mov rax, FFAE
    int 0x29
    msg_data_unbalanced: db "Unbalanced data stack after handling callback.", 10, 0
    msg_rtrn_unbalanced: db "Unbalanced return stack after handling callback.", 10, 0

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