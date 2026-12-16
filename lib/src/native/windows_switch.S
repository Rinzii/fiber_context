#include "windows_teb.h"

#if defined(__i386__)
#define WIN_SYMBOL(name) _##name
#else
#define WIN_SYMBOL(name) name
#endif

.text
.p2align 4
.globl WIN_SYMBOL(fiber_context_windows_read_control)
WIN_SYMBOL(fiber_context_windows_read_control):
#if defined(__aarch64__)
    mrs x9, fpcr
    str x9, [x0]
#elif defined(__x86_64__)
    stmxcsr 0(%rcx)
    fnstcw 4(%rcx)
#elif defined(__i386__)
    movl 4(%esp), %eax
    stmxcsr 0(%eax)
    fnstcw 4(%eax)
#endif
    ret

.p2align 4
.globl WIN_SYMBOL(fiber_context_windows_jump)
WIN_SYMBOL(fiber_context_windows_jump):
#if defined(__aarch64__)
    mov x9, sp
    stp x9, x30, [x0]
#if FIBER_CONTEXT_ASM_CANARIES
    eor x10, x9, x0
    eor x11, x30, x0
    stp x10, x11, [x0, #48]
#endif
    mrs x10, fpcr
    str x10, [x0, #64]
    stp x19, x20, [x0, #72]
    stp x21, x22, [x0, #88]
    stp x23, x24, [x0, #104]
    stp x25, x26, [x0, #120]
    stp x27, x28, [x0, #136]
    str x29, [x0, #152]
    stp d8, d9, [x0, #160]
    stp d10, d11, [x0, #176]
    stp d12, d13, [x0, #192]
    stp d14, d15, [x0, #208]

    ldp x9, x10, [x18, #TEB_STACK_BASE]
    ldr x11, [x18, #TEB_DEALLOCATION_STACK]
    stp x9, x10, [x0, #16]
    str x11, [x0, #32]

    ldp x19, x20, [x1, #72]
    ldp x21, x22, [x1, #88]
    ldp x23, x24, [x1, #104]
    ldp x25, x26, [x1, #120]
    ldp x27, x28, [x1, #136]
    ldr x29, [x1, #152]
    ldp d8, d9, [x1, #160]
    ldp d10, d11, [x1, #176]
    ldp d12, d13, [x1, #192]
    ldp d14, d15, [x1, #208]
    ldr x10, [x1, #64]
    msr fpcr, x10

    ldp x9, x10, [x1, #16]
    ldr x11, [x1, #32]
    ldp x12, x16, [x1]
    stp x9, x10, [x18, #TEB_STACK_BASE]
    str x11, [x18, #TEB_DEALLOCATION_STACK]
    mov x30, xzr
    mov sp, x12
    ret x16

#elif defined(__x86_64__)
    movq %rsp, 0(%rcx)
    movq (%rsp), %rax
    movq %rax, 8(%rcx)
#if FIBER_CONTEXT_ASM_CANARIES
    movq %rsp, %r8
    xorq %rcx, %r8
    xorq %rcx, %rax
    movq %r8, 48(%rcx)
    movq %rax, 56(%rcx)
#endif
    stmxcsr 64(%rcx)
    fnstcw 68(%rcx)
    movq %rbp, 72(%rcx)
    movq %rbx, 80(%rcx)
    movq %rsi, 88(%rcx)
    movq %rdi, 96(%rcx)
    movq %r12, 104(%rcx)
    movq %r13, 112(%rcx)
    movq %r14, 120(%rcx)
    movq %r15, 128(%rcx)
    movaps %xmm6, 144(%rcx)
    movaps %xmm7, 160(%rcx)
    movaps %xmm8, 176(%rcx)
    movaps %xmm9, 192(%rcx)
    movaps %xmm10, 208(%rcx)
    movaps %xmm11, 224(%rcx)
    movaps %xmm12, 240(%rcx)
    movaps %xmm13, 256(%rcx)
    movaps %xmm14, 272(%rcx)
    movaps %xmm15, 288(%rcx)

    movq %gs:TEB_STACK_BASE, %rax
    movq %rax, 16(%rcx)
    movq %gs:TEB_STACK_LIMIT, %rax
    movq %rax, 24(%rcx)
    movq %gs:TEB_DEALLOCATION_STACK, %rax
    movq %rax, 32(%rcx)

    ldmxcsr 64(%rdx)
    fldcw 68(%rdx)
    movq 72(%rdx), %rbp
    movq 80(%rdx), %rbx
    movq 88(%rdx), %rsi
    movq 96(%rdx), %rdi
    movq 104(%rdx), %r12
    movq 112(%rdx), %r13
    movq 120(%rdx), %r14
    movq 128(%rdx), %r15
    movaps 144(%rdx), %xmm6
    movaps 160(%rdx), %xmm7
    movaps 176(%rdx), %xmm8
    movaps 192(%rdx), %xmm9
    movaps 208(%rdx), %xmm10
    movaps 224(%rdx), %xmm11
    movaps 240(%rdx), %xmm12
    movaps 256(%rdx), %xmm13
    movaps 272(%rdx), %xmm14
    movaps 288(%rdx), %xmm15

    movq 16(%rdx), %rax
    movq %rax, %gs:TEB_STACK_BASE
    movq 24(%rdx), %rax
    movq %rax, %gs:TEB_STACK_LIMIT
    movq 32(%rdx), %rax
    movq %rax, %gs:TEB_DEALLOCATION_STACK
    movq 8(%rdx), %rax
    movq 0(%rdx), %rsp
    movq %rax, (%rsp)
    ret

#elif defined(__i386__)
    movl 4(%esp), %ecx
    movl 8(%esp), %edx
    movl %esp, 0(%ecx)
    movl (%esp), %eax
    movl %eax, 4(%ecx)
#if FIBER_CONTEXT_ASM_CANARIES
    xorl %ecx, %eax
    movl %eax, 28(%ecx)
    movl %esp, %eax
    xorl %ecx, %eax
    movl %eax, 24(%ecx)
#endif
    stmxcsr 32(%ecx)
    fnstcw 36(%ecx)
    movl %ebp, 40(%ecx)
    movl %ebx, 44(%ecx)
    movl %esi, 48(%ecx)
    movl %edi, 52(%ecx)

    movl %fs:TEB_STACK_BASE, %eax
    movl %eax, 8(%ecx)
    movl %fs:TEB_STACK_LIMIT, %eax
    movl %eax, 12(%ecx)
    movl %fs:TEB_DEALLOCATION_STACK, %eax
    movl %eax, 16(%ecx)
    movl %fs:TEB_EXCEPTION_LIST, %eax
    movl %eax, 20(%ecx)

    ldmxcsr 32(%edx)
    fldcw 36(%edx)
    movl 40(%edx), %ebp
    movl 44(%edx), %ebx
    movl 48(%edx), %esi
    movl 52(%edx), %edi

    movl 8(%edx), %eax
    movl %eax, %fs:TEB_STACK_BASE
    movl 12(%edx), %eax
    movl %eax, %fs:TEB_STACK_LIMIT
    movl 16(%edx), %eax
    movl %eax, %fs:TEB_DEALLOCATION_STACK
    movl 20(%edx), %eax
    movl %eax, %fs:TEB_EXCEPTION_LIST
    movl 4(%edx), %eax
    movl 0(%edx), %esp
    movl %eax, (%esp)
    ret
#if defined(_MSC_VER)
    .set @feat.00, 1
#endif
#else
#error Unsupported Windows fiber architecture
#endif
