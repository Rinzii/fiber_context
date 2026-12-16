    .text
    .p2align 4
    .globl fiber_context_test_preserved_registers
    .type fiber_context_test_preserved_registers, @function
fiber_context_test_preserved_registers:
    .cfi_startproc
    pushl   %ebx
    .cfi_adjust_cfa_offset 4
    .cfi_offset %ebx, -8
    pushl   %ebp
    .cfi_adjust_cfa_offset 4
    .cfi_offset %ebp, -12
    pushl   %esi
    .cfi_adjust_cfa_offset 4
    .cfi_offset %esi, -16
    pushl   %edi
    .cfi_adjust_cfa_offset 4
    .cfi_offset %edi, -20
    subl    $28, %esp
    .cfi_adjust_cfa_offset 28

    stmxcsr (%esp)
    movl    (%esp), %eax
    xorl    $0x2000, %eax
    movl    %eax, 8(%esp)
    ldmxcsr 8(%esp)
    fnstcw  4(%esp)
    movzwl  4(%esp), %eax
    xorl    $0x0400, %eax
    movw    %ax, 12(%esp)
    fldcw   12(%esp)

    movl    $0xe790a55a, %ebx
    movl    $0x072de618, %ebp
    movl    $0x10c38a7b, %esi
    movl    $0x719f68c4, %edi
    xorl    %esp, %ebx
    xorl    %esp, %ebp
    xorl    %esp, %esi
    xorl    %esp, %edi
    call    *48(%esp)

    .macro check_gpr reg, pattern, mask
    movl    $\pattern, %edx
    xorl    %esp, %edx
    cmpl    %edx, \reg
    je      1f
    orl     $\mask, %eax
1:
    .endm

    xorl    %eax, %eax
    check_gpr %ebx, 0xe790a55a, 1
    check_gpr %ebp, 0x072de618, 2
    check_gpr %esi, 0x10c38a7b, 4
    check_gpr %edi, 0x719f68c4, 8

    stmxcsr 16(%esp)
    movl    16(%esp), %edx
    xorl    8(%esp), %edx
    testl   $0xffc0, %edx
    je      2f
    orl     $16, %eax
2:
    fnstcw  20(%esp)
    movzwl  20(%esp), %edx
    cmpw    12(%esp), %dx
    je      3f
    orl     $32, %eax
3:
    ldmxcsr (%esp)
    fldcw   4(%esp)
    addl    $28, %esp
    .cfi_adjust_cfa_offset -28
    popl    %edi
    .cfi_restore %edi
    .cfi_adjust_cfa_offset -4
    popl    %esi
    .cfi_restore %esi
    .cfi_adjust_cfa_offset -4
    popl    %ebp
    .cfi_restore %ebp
    .cfi_adjust_cfa_offset -4
    popl    %ebx
    .cfi_restore %ebx
    .cfi_adjust_cfa_offset -4
    ret
    .cfi_endproc
    .size fiber_context_test_preserved_registers, .-fiber_context_test_preserved_registers

    .section .note.GNU-stack,"",@progbits
