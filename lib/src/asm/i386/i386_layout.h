#pragma once

#if FIBER_CONTEXT_ASM_CANARIES
    #define FIBER_CONTEXT_CTX_HEAD 0
    #define FIBER_CONTEXT_CTX_EBX 4
    #define FIBER_CONTEXT_CTX_SP_WITNESS 36
    #define FIBER_CONTEXT_CTX_PC_WITNESS 40
    #define FIBER_CONTEXT_CTX_LOW 44
    #define FIBER_CONTEXT_CTX_HIGH 48
    #define FIBER_CONTEXT_CTX_BAND 52
    #define FIBER_CONTEXT_CTX_BAND_WITNESS 56
    #define FIBER_CONTEXT_CTX_BOUNDS_WITNESS 60
    #define FIBER_CONTEXT_CTX_TAIL 64
    #define FIBER_CONTEXT_CTX_SIZE 80
#else
    #define FIBER_CONTEXT_CTX_EBX 0
    #define FIBER_CONTEXT_CTX_SIZE 32
#endif

#define FIBER_CONTEXT_CTX_EBP (FIBER_CONTEXT_CTX_EBX + 4)
#define FIBER_CONTEXT_CTX_ESI (FIBER_CONTEXT_CTX_EBX + 8)
#define FIBER_CONTEXT_CTX_EDI (FIBER_CONTEXT_CTX_EBX + 12)
#define FIBER_CONTEXT_CTX_SP (FIBER_CONTEXT_CTX_EBX + 16)
#define FIBER_CONTEXT_CTX_PC (FIBER_CONTEXT_CTX_EBX + 20)
#define FIBER_CONTEXT_CTX_MXCSR (FIBER_CONTEXT_CTX_EBX + 24)
#define FIBER_CONTEXT_CTX_X87CW (FIBER_CONTEXT_CTX_EBX + 28)

#ifndef __ASSEMBLER__
    #include <__fiber_context/config.h>

    #include "asm/symbols.h"

    #include <cstddef>
    #include <cstdint>
    #include <cstring>

struct alignas(16) fiber_context_i386_record
{
    #if FIBER_CONTEXT_ASM_CANARIES
    std::uintptr_t head;
    #endif

    std::uintptr_t ebx;
    std::uintptr_t ebp;
    std::uintptr_t esi;
    std::uintptr_t edi;
    std::uintptr_t sp;
    std::uintptr_t pc;
    std::uint32_t mxcsr;
    std::uint16_t x87cw;

    #if FIBER_CONTEXT_ASM_CANARIES
    std::uintptr_t sp_witness;
    std::uintptr_t pc_witness;
    std::uintptr_t low;
    std::uintptr_t high;
    std::uintptr_t band;
    std::uintptr_t band_witness;
    std::uintptr_t bounds_witness;
    std::uintptr_t tail;
    #endif
};

    #define FIBER_CONTEXT_I386_OFFSET(field, value) static_assert(offsetof(fiber_context_i386_record, field) == (value))

FIBER_CONTEXT_I386_OFFSET(ebx, FIBER_CONTEXT_CTX_EBX);
FIBER_CONTEXT_I386_OFFSET(ebp, FIBER_CONTEXT_CTX_EBP);
FIBER_CONTEXT_I386_OFFSET(esi, FIBER_CONTEXT_CTX_ESI);
FIBER_CONTEXT_I386_OFFSET(edi, FIBER_CONTEXT_CTX_EDI);
FIBER_CONTEXT_I386_OFFSET(sp, FIBER_CONTEXT_CTX_SP);
FIBER_CONTEXT_I386_OFFSET(pc, FIBER_CONTEXT_CTX_PC);
FIBER_CONTEXT_I386_OFFSET(mxcsr, FIBER_CONTEXT_CTX_MXCSR);
FIBER_CONTEXT_I386_OFFSET(x87cw, FIBER_CONTEXT_CTX_X87CW);

    #if FIBER_CONTEXT_ASM_CANARIES
FIBER_CONTEXT_I386_OFFSET(head, FIBER_CONTEXT_CTX_HEAD);
FIBER_CONTEXT_I386_OFFSET(sp_witness, FIBER_CONTEXT_CTX_SP_WITNESS);
FIBER_CONTEXT_I386_OFFSET(pc_witness, FIBER_CONTEXT_CTX_PC_WITNESS);
FIBER_CONTEXT_I386_OFFSET(low, FIBER_CONTEXT_CTX_LOW);
FIBER_CONTEXT_I386_OFFSET(high, FIBER_CONTEXT_CTX_HIGH);
FIBER_CONTEXT_I386_OFFSET(band, FIBER_CONTEXT_CTX_BAND);
FIBER_CONTEXT_I386_OFFSET(band_witness, FIBER_CONTEXT_CTX_BAND_WITNESS);
FIBER_CONTEXT_I386_OFFSET(bounds_witness, FIBER_CONTEXT_CTX_BOUNDS_WITNESS);
FIBER_CONTEXT_I386_OFFSET(tail, FIBER_CONTEXT_CTX_TAIL);
    #endif

    #undef FIBER_CONTEXT_I386_OFFSET

static_assert(sizeof(fiber_context_i386_record) == FIBER_CONTEXT_CTX_SIZE);

extern "C" void fiber_context_i386_read_fp_control(std::uint32_t *mxcsr, std::uint16_t *x87cw) noexcept;

STDX_FIBER_CONTEXT_NAMESPACE::_native
{
    inline void fiber_context_i386_initialize(fiber_context_i386_record &record, void (*entry)(), void *sp, [[maybe_unused]] void *low,
        [[maybe_unused]] void *high, [[maybe_unused]] std::uintptr_t *band) noexcept
    {
        record = {};
        if (entry != nullptr)
        {
            record.sp  = reinterpret_cast<std::uintptr_t>(sp);
            record.pc  = reinterpret_cast<std::uintptr_t>(&_asm_bridge::x86_bootstrap);
            record.esi = reinterpret_cast<std::uintptr_t>(entry);
        }

        fiber_context_i386_read_fp_control(&record.mxcsr, &record.x87cw);

    #if FIBER_CONTEXT_ASM_CANARIES
        const auto address    = reinterpret_cast<std::uintptr_t>(&record);
        record.head           = address;
        record.tail           = ~address;
        record.sp_witness     = record.sp ^ address;
        record.pc_witness     = record.pc ^ address;
        record.low            = reinterpret_cast<std::uintptr_t>(low);
        record.high           = reinterpret_cast<std::uintptr_t>(high);
        record.band           = reinterpret_cast<std::uintptr_t>(band);
        record.band_witness   = record.band ^ address;
        record.bounds_witness = record.low ^ record.high ^ address;
        if (band != nullptr)
        {
            const std::uintptr_t markers[] = {record.band, ~record.band};
            std::memcpy(band, markers, sizeof(markers));
        }
    #endif
    }
}
#endif
