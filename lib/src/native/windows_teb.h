#pragma once

#if defined(_WIN64)
    #define TEB_STACK_BASE 8
    #define TEB_STACK_LIMIT 16
    #define TEB_DEALLOCATION_STACK 0x1478
#else
    #define TEB_EXCEPTION_LIST 0
    #define TEB_STACK_BASE 4
    #define TEB_STACK_LIMIT 8
    #define TEB_DEALLOCATION_STACK 0xe0c
#endif

#ifdef __cplusplus
    #include <cstddef>
    #include <windows.h>
    #include <winternl.h>

    #ifndef _WIN64
static_assert(offsetof(NT_TIB, ExceptionList) == TEB_EXCEPTION_LIST);
    #endif
static_assert(offsetof(NT_TIB, StackBase) == TEB_STACK_BASE);
static_assert(offsetof(NT_TIB, StackLimit) == TEB_STACK_LIMIT);
static_assert(offsetof(TEB, TlsSlots) == TEB_DEALLOCATION_STACK + sizeof(void *));
#endif
