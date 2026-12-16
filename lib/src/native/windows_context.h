#pragma once

#include <__fiber_context/config.h>

#include <cstddef>
#include <cstdint>

STDX_FIBER_CONTEXT_NAMESPACE::_native
{
#if defined(_M_ARM64) || defined(__aarch64__)
    inline constexpr std::size_t initial_stack_reserve = 16;
#elif defined(_WIN64)
    inline constexpr std::size_t initial_stack_reserve = 48;
#else
    inline constexpr std::size_t initial_stack_reserve = 24;
#endif

    struct alignas(16) register_record
    {
        std::uintptr_t sp;
        std::uintptr_t pc;
        std::uintptr_t high;
        std::uintptr_t low;
        std::uintptr_t deallocation;
        std::uintptr_t exception_list;
        std::uintptr_t sp_witness;
        std::uintptr_t pc_witness;
        std::uint64_t control;

#if defined(_M_ARM64) || defined(__aarch64__)
        std::uintptr_t x19_to_x29[11];
        std::uint64_t d8_to_d15[8];
#else
        std::uintptr_t rbp;
        std::uintptr_t rbx;
        std::uintptr_t rsi;
        std::uintptr_t rdi;
    #if defined(_WIN64)
        std::uintptr_t r12_to_r15[4];
        alignas(16) std::byte xmm6_to_xmm15[160];
    #endif
#endif

#if FIBER_CONTEXT_ASM_CANARIES
        std::uintptr_t head;
        std::uintptr_t band;
        std::uintptr_t band_witness;
        std::uintptr_t bounds_witness;
        std::uintptr_t tail;
#endif
    };

    static_assert(offsetof(register_record, sp) == 0);
    static_assert(offsetof(register_record, pc) == sizeof(std::uintptr_t));
    static_assert(offsetof(register_record, high) == 2 * sizeof(std::uintptr_t));
    static_assert(offsetof(register_record, low) == 3 * sizeof(std::uintptr_t));
    static_assert(offsetof(register_record, deallocation) == 4 * sizeof(std::uintptr_t));
    static_assert(offsetof(register_record, exception_list) == 5 * sizeof(std::uintptr_t));
    static_assert(offsetof(register_record, sp_witness) == 6 * sizeof(std::uintptr_t));
    static_assert(offsetof(register_record, pc_witness) == 7 * sizeof(std::uintptr_t));
    static_assert(offsetof(register_record, control) == 8 * sizeof(std::uintptr_t));
#if defined(_M_ARM64) || defined(__aarch64__)
    static_assert(offsetof(register_record, x19_to_x29) == 72);
    static_assert(offsetof(register_record, d8_to_d15) == 160);
#else
    static_assert(offsetof(register_record, rbp) == 8 * sizeof(std::uintptr_t) + 8);
    static_assert(offsetof(register_record, rbx) == 9 * sizeof(std::uintptr_t) + 8);
    static_assert(offsetof(register_record, rsi) == 10 * sizeof(std::uintptr_t) + 8);
    static_assert(offsetof(register_record, rdi) == 11 * sizeof(std::uintptr_t) + 8);
    #if defined(_WIN64)
    static_assert(offsetof(register_record, r12_to_r15) == 104);
    static_assert(offsetof(register_record, xmm6_to_xmm15) == 144);
    #endif
#endif

    void initialize_registers(register_record &record, void (*entry)(), void *sp, void *low, void *high, std::uintptr_t *band) noexcept;
}
