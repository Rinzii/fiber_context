#define FIBER_CONTEXT_ASM_CANARIES 1
#include "i386_layout.h"

    .macro check_markers
    cmpl    %edx, FIBER_CONTEXT_CTX_HEAD(%edx)
    jne     .Lbad_head
    movl    %edx, %eax
    notl    %eax
    cmpl    %eax, FIBER_CONTEXT_CTX_TAIL(%edx)
    jne     .Lbad_tail

    movl    FIBER_CONTEXT_CTX_BAND(%edx), %ecx
    movl    %ecx, %eax
    xorl    %edx, %eax
    cmpl    %eax, FIBER_CONTEXT_CTX_BAND_WITNESS(%edx)
    jne     .Lbad_band
    testl   %ecx, %ecx
    je      1f
    cmpl    %ecx, (%ecx)
    jne     .Lbad_band
    movl    %ecx, %eax
    notl    %eax
    cmpl    %eax, 4(%ecx)
    jne     .Lbad_band
1:
    .endm

    .macro check_sp
    movl    %ecx, %eax
    andl    $15, %eax
    cmpl    $12, %eax
    jne     .Lbad_alignment

    movl    FIBER_CONTEXT_CTX_HIGH(%edx), %eax
    xorl    FIBER_CONTEXT_CTX_LOW(%edx), %eax
    xorl    %edx, %eax
    cmpl    %eax, FIBER_CONTEXT_CTX_BOUNDS_WITNESS(%edx)
    jne     .Lbad_bounds

    movl    FIBER_CONTEXT_CTX_HIGH(%edx), %eax
    testl   %eax, %eax
    jne     2f
    cmpl    $0, FIBER_CONTEXT_CTX_LOW(%edx)
    je      3f
2:
    cmpl    FIBER_CONTEXT_CTX_LOW(%edx), %ecx
    jb      .Lbad_bounds
    subl    %ecx, %eax
    jb      .Lbad_bounds
    cmpl    $4, %eax
    jb      .Lbad_bounds
3:
    .endm

    .macro check_contexts
    movl    4(%esp), %edx
    check_markers
    movl    %esp, %ecx
    check_sp

    movl    8(%esp), %edx
    check_markers
    movl    FIBER_CONTEXT_CTX_SP(%edx), %ecx
    movl    %ecx, %eax
    xorl    %edx, %eax
    cmpl    %eax, FIBER_CONTEXT_CTX_SP_WITNESS(%edx)
    jne     .Lbad_sp
    movl    FIBER_CONTEXT_CTX_PC(%edx), %eax
    xorl    %edx, %eax
    cmpl    %eax, FIBER_CONTEXT_CTX_PC_WITNESS(%edx)
    jne     .Lbad_pc
    check_sp
    .endm

#include "i386_sysv.S"

    .text
    .macro trap setup, name, reason
    .globl \name
    .hidden \name
    .type \name, @function
\setup:
    movl    $\reason, %eax
\name:
    ud2
    .size \name, .-\name
    .endm

    trap .Lbad_head,      FIBER_CONTEXT_SYM_TRAP_BEGIN_MARKER, 1
    trap .Lbad_tail,      FIBER_CONTEXT_SYM_TRAP_END_MARKER,   2
    trap .Lbad_sp,        FIBER_CONTEXT_SYM_TRAP_SP_WITNESS,   3
    trap .Lbad_pc,        FIBER_CONTEXT_SYM_TRAP_PC_WITNESS,   4
    trap .Lbad_alignment, FIBER_CONTEXT_SYM_TRAP_SP_ALIGNMENT, 5
    trap .Lbad_bounds,    FIBER_CONTEXT_SYM_TRAP_SP_BOUNDS,    6
    trap .Lbad_band,      FIBER_CONTEXT_SYM_TRAP_STACK_BAND,   7
