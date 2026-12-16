#ifndef FIBER_CONTEXT_ASM_CANARIES
#define FIBER_CONTEXT_ASM_CANARIES 0
#endif

#include "i386_layout.h"
#include "fiber_context_asm_symbols.h"

    .text
    .p2align 4
    .globl FIBER_CONTEXT_SYM_SWITCH_CONTEXT
    .hidden FIBER_CONTEXT_SYM_SWITCH_CONTEXT
    .type FIBER_CONTEXT_SYM_SWITCH_CONTEXT, @function
FIBER_CONTEXT_SYM_SWITCH_CONTEXT:
    .cfi_startproc
#if FIBER_CONTEXT_ASM_CANARIES
    check_contexts
#endif

    movl    4(%esp), %edx
    movl    %ebx, FIBER_CONTEXT_CTX_EBX(%edx)
    movl    %ebp, FIBER_CONTEXT_CTX_EBP(%edx)
    movl    %esi, FIBER_CONTEXT_CTX_ESI(%edx)
    movl    %edi, FIBER_CONTEXT_CTX_EDI(%edx)
    movl    %esp, FIBER_CONTEXT_CTX_SP(%edx)
    movl    (%esp), %eax
    movl    %eax, FIBER_CONTEXT_CTX_PC(%edx)
    stmxcsr FIBER_CONTEXT_CTX_MXCSR(%edx)
    fnstcw  FIBER_CONTEXT_CTX_X87CW(%edx)

#if FIBER_CONTEXT_ASM_CANARIES
    xorl    %edx, %eax
    movl    %eax, FIBER_CONTEXT_CTX_PC_WITNESS(%edx)
    movl    %esp, %eax
    xorl    %edx, %eax
    movl    %eax, FIBER_CONTEXT_CTX_SP_WITNESS(%edx)
#endif

    movl    8(%esp), %edx
    .cfi_undefined %eip
    ldmxcsr FIBER_CONTEXT_CTX_MXCSR(%edx)
    fldcw   FIBER_CONTEXT_CTX_X87CW(%edx)
    movl    FIBER_CONTEXT_CTX_EBX(%edx), %ebx
    movl    FIBER_CONTEXT_CTX_EBP(%edx), %ebp
    movl    FIBER_CONTEXT_CTX_ESI(%edx), %esi
    movl    FIBER_CONTEXT_CTX_EDI(%edx), %edi
    movl    FIBER_CONTEXT_CTX_PC(%edx), %eax
    movl    FIBER_CONTEXT_CTX_SP(%edx), %esp
    movl    %eax, (%esp)
    ret
    .cfi_endproc
    .size FIBER_CONTEXT_SYM_SWITCH_CONTEXT, .-FIBER_CONTEXT_SYM_SWITCH_CONTEXT

    .p2align 4
    .globl FIBER_CONTEXT_SYM_X86_BOOTSTRAP
    .hidden FIBER_CONTEXT_SYM_X86_BOOTSTRAP
    .type FIBER_CONTEXT_SYM_X86_BOOTSTRAP, @function
FIBER_CONTEXT_SYM_X86_BOOTSTRAP:
    .cfi_startproc
    .cfi_undefined %eip
    call    *%esi
    ud2
    .cfi_endproc
    .size FIBER_CONTEXT_SYM_X86_BOOTSTRAP, .-FIBER_CONTEXT_SYM_X86_BOOTSTRAP

    .p2align 4
    .globl fiber_context_i386_read_fp_control
    .hidden fiber_context_i386_read_fp_control
    .type fiber_context_i386_read_fp_control, @function
fiber_context_i386_read_fp_control:
    .cfi_startproc
    movl    4(%esp), %eax
    movl    8(%esp), %edx
    stmxcsr (%eax)
    fnstcw  (%edx)
    ret
    .cfi_endproc
    .size fiber_context_i386_read_fp_control, .-fiber_context_i386_read_fp_control

    .section .note.GNU-stack,"",@progbits
