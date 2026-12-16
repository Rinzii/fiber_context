#if defined(__i386__)
#define PROBE _fiber_context_test_preserved_registers
#else
#define PROBE fiber_context_test_preserved_registers
#endif

.text
.p2align 4
.globl PROBE
#if !defined(__i386__)
.seh_proc PROBE
#endif
PROBE:
#if defined(__aarch64__)
    sub sp, sp, #176
    .seh_stackalloc 176
    stp x19, x20, [sp, #0]
    .seh_save_regp x19, 0
    stp x21, x22, [sp, #16]
    .seh_save_regp x21, 16
    stp x23, x24, [sp, #32]
    .seh_save_regp x23, 32
    stp x25, x26, [sp, #48]
    .seh_save_regp x25, 48
    stp x27, x28, [sp, #64]
    .seh_save_regp x27, 64
    stp x29, x30, [sp, #80]
    .seh_save_fplr 80
    stp d8, d9, [sp, #96]
    .seh_save_fregp d8, 96
    stp d10, d11, [sp, #112]
    .seh_save_fregp d10, 112
    stp d12, d13, [sp, #128]
    .seh_save_fregp d12, 128
    stp d14, d15, [sp, #144]
    .seh_save_fregp d14, 144
    .seh_endprologue

    mrs x9, fpcr
    eor x10, x9, #0x400000
    stp x9, x10, [sp, #160]
    msr fpcr, x10

    .irp n,19,20,21,22,23,24,25,26,27,28,29
    add x9, sp, #\n
    mvn x\n, x9
    .endr
    .irp n,8,9,10,11,12,13,14,15
    add x9, sp, #\n
    mvn x9, x9
    fmov d\n, x9
    .endr

    blr x0

    mov w0, #1
    .irp n,19,20,21,22,23,24,25,26,27,28,29
    add x9, sp, #\n
    mvn x9, x9
    cmp x\n, x9
    b.ne .Lrestore
    .endr
    .irp n,8,9,10,11,12,13,14,15
    add x9, sp, #\n
    mvn x9, x9
    fmov x10, d\n
    cmp x10, x9
    b.ne .Lrestore
    .endr

    mrs x9, fpcr
    ldr x10, [sp, #168]
    cmp x9, x10
    cset w0, ne
.Lrestore:
    ldr x9, [sp, #160]
    msr fpcr, x9
    .seh_startepilogue
    ldp d14, d15, [sp, #144]
    .seh_save_fregp d14, 144
    ldp d12, d13, [sp, #128]
    .seh_save_fregp d12, 128
    ldp d10, d11, [sp, #112]
    .seh_save_fregp d10, 112
    ldp d8, d9, [sp, #96]
    .seh_save_fregp d8, 96
    ldp x29, x30, [sp, #80]
    .seh_save_fplr 80
    ldp x27, x28, [sp, #64]
    .seh_save_regp x27, 64
    ldp x25, x26, [sp, #48]
    .seh_save_regp x25, 48
    ldp x23, x24, [sp, #32]
    .seh_save_regp x23, 32
    ldp x21, x22, [sp, #16]
    .seh_save_regp x21, 16
    ldp x19, x20, [sp, #0]
    .seh_save_regp x19, 0
    add sp, sp, #176
    .seh_stackalloc 176
    .seh_endepilogue
    ret
    .seh_endproc
#else
#if defined(__x86_64__)
#define SP %rsp
#define ACC %rax
#define FP 192
#define GPRS rbx,rbp,rsi,rdi,r12,r13,r14,r15
    .irp reg,GPRS
    pushq %\reg
    .seh_pushreg %\reg
    .endr
    subq $216, %rsp
    .seh_stackalloc 216
    .irp n,6,7,8,9,10,11,12,13,14,15
    movaps %xmm\n, (32 + 16 * (\n - 6))(%rsp)
    .seh_savexmm %xmm\n, (32 + 16 * (\n - 6))
    .endr
    .seh_endprologue
#else
#define SP %esp
#define ACC %eax
#define FP 0
#define GPRS ebx,ebp,esi,edi
    .irp reg,GPRS
    pushl %\reg
    .endr
    subl $24, %esp
#endif

    stmxcsr FP(SP)
    fnstcw FP+4(SP)
    movl FP(SP), %eax
    xorl $0x2000, %eax
    movl %eax, FP+8(SP)
    movzwl FP+4(SP), %eax
    xorl $0x400, %eax
    movw %ax, FP+12(SP)
    ldmxcsr FP+8(SP)
    fldcw FP+12(SP)

    mov SP, ACC
    not ACC
    .irp reg,GPRS
    inc ACC
    mov ACC, %\reg
    .endr
#if defined(__x86_64__)
    .irp n,6,7,8,9,10,11,12,13,14,15
    leaq \n(%rsp), %rax
    notq %rax
    movq %rax, %xmm\n
    pshufd $0x14, %xmm\n, %xmm\n
    .endr
    call *%rcx
#else
    call *44(%esp)
#endif

    mov SP, ACC
    not ACC
    .irp reg,GPRS
    inc ACC
    cmp ACC, %\reg
    jne .Lbad
    .endr
#if defined(__x86_64__)
    .irp n,6,7,8,9,10,11,12,13,14,15
    leaq \n(%rsp), %rax
    notq %rax
    movq %rax, %xmm0
    pshufd $0x14, %xmm0, %xmm0
    pcmpeqb %xmm\n, %xmm0
    pmovmskb %xmm0, %eax
    cmpl $0xffff, %eax
    jne .Lbad
    .endr
#endif

    stmxcsr FP+16(SP)
    fnstcw FP+20(SP)
    movl FP+16(SP), %eax
    xorl FP+8(SP), %eax
    testl $0xffc0, %eax
    jne .Lbad
    movw FP+20(SP), %ax
    cmpw FP+12(SP), %ax
    jne .Lbad
    xorl %eax, %eax
    jmp .Lrestore
.Lbad:
    movl $1, %eax
.Lrestore:
    ldmxcsr FP(SP)
    fldcw FP+4(SP)
#if defined(__x86_64__)
    .irp n,6,7,8,9,10,11,12,13,14,15
    movaps (32 + 16 * (\n - 6))(%rsp), %xmm\n
    .endr
    addq $216, %rsp
    .irp reg,r15,r14,r13,r12,rdi,rsi,rbp,rbx
    popq %\reg
    .endr
    ret
    .seh_endproc
#else
    addl $24, %esp
    .irp reg,edi,esi,ebp,ebx
    popl %\reg
    .endr
    ret
    .set @feat.00, 1
#endif
#endif
