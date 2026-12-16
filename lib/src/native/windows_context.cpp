#include "windows_context.h"

#include "asm/symbols.h"
#include "windows_teb.h"

#include <exception>

STDX_FIBER_CONTEXT_NAMESPACE::_native
{
    extern "C" void __cdecl fiber_context_windows_read_control(std::uint64_t *control) noexcept;
    extern "C" void __cdecl fiber_context_windows_jump(register_record *from, register_record *to) noexcept;

    void initialize_registers(register_record &record, void (*entry)(), void *sp, void *low, void *high, [[maybe_unused]] std::uintptr_t *band) noexcept
    {
        record              = {};
        record.sp           = reinterpret_cast<std::uintptr_t>(sp);
        record.pc           = reinterpret_cast<std::uintptr_t>(entry);
        record.low          = reinterpret_cast<std::uintptr_t>(low);
        record.high         = reinterpret_cast<std::uintptr_t>(high);
        record.deallocation = record.low;
        fiber_context_windows_read_control(&record.control);

        if (entry)
        {
#if defined(_M_IX86) || defined(__i386__)
            const auto end = reinterpret_cast<EXCEPTION_REGISTRATION_RECORD *>(UINTPTR_MAX);
            auto *frame    = reinterpret_cast<NT_TIB *>(NtCurrentTeb())->ExceptionList;
            while (frame != end && frame->Next != end)
            {
                frame = frame->Next;
            }

            if (frame != end)
            {
                static_assert(initial_stack_reserve >= 2 * sizeof(std::uintptr_t) + 2 * sizeof(EXCEPTION_REGISTRATION_RECORD));
                auto *terminal = static_cast<EXCEPTION_REGISTRATION_RECORD *>(high) - 2;
                *terminal      = *frame;
                frame          = terminal;
            }

            record.exception_list = reinterpret_cast<std::uintptr_t>(frame);
#endif

            static_cast<std::uintptr_t *>(sp)[1] = 0;
        }

#if FIBER_CONTEXT_ASM_CANARIES
        const auto address    = reinterpret_cast<std::uintptr_t>(&record);
        record.head           = address;
        record.tail           = ~address;
        record.sp_witness     = record.sp ^ address;
        record.pc_witness     = record.pc ^ address;
        record.bounds_witness = record.low ^ record.high ^ address;
        record.band           = reinterpret_cast<std::uintptr_t>(band);
        record.band_witness   = record.band ^ address;

        if (band)
        {
            band[0] = record.band;
            band[1] = ~record.band;
        }
#endif
    }

#if FIBER_CONTEXT_ASM_CANARIES
    namespace
    {
        void check_stack(const register_record &record) noexcept
        {
            const auto address = reinterpret_cast<std::uintptr_t>(&record);
            if (record.head != address || record.tail != ~address || record.band_witness != (record.band ^ address))
            {
                std::terminate();
            }

            if (record.band)
            {
                const auto *band = reinterpret_cast<const std::uintptr_t *>(record.band);
                if (band[0] != record.band || band[1] != ~record.band || record.bounds_witness != (record.low ^ record.high ^ address))
                {
                    std::terminate();
                }
            }
        }

        void check_target(const register_record &record) noexcept
        {
            const auto address = reinterpret_cast<std::uintptr_t>(&record);
            if (record.sp_witness != (record.sp ^ address) || record.pc_witness != (record.pc ^ address))
            {
                std::terminate();
            }

    #if defined(_M_ARM64) || defined(__aarch64__)
            const bool aligned = record.sp % 16 == 0;
    #elif defined(_WIN64)
            const bool aligned = record.sp % 16 == 8 || record.sp == record.high - initial_stack_reserve;
    #else
            const bool aligned = record.sp % 4 == 0;
    #endif
            if (!aligned || record.sp < record.low || record.sp > record.high || record.high - record.sp < sizeof(std::uintptr_t))
            {
                std::terminate();
            }
        }
    }
#endif

    void _asm_bridge::switch_context(void *from, void *to) noexcept
    {
        auto *source = static_cast<register_record *>(from);
        auto *target = static_cast<register_record *>(to);
#if FIBER_CONTEXT_ASM_CANARIES
        check_stack(*source);
        check_stack(*target);
        check_target(*target);
#endif

        fiber_context_windows_jump(source, target);
    }
}
