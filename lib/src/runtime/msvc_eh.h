#pragma once

#include <__fiber_context/config.h>

#include <cstdint>

STDX_FIBER_CONTEXT_NAMESPACE::_runtime
{
    struct exception_state
    {
        void *caught{};
        void *context{};
        int uncaught{};
        void *specification{};
        int rethrow{};

#if defined(_M_IX86)
        void *frame_chain{};
#else
        void *exit_context{};
        void *unwind_context{};
        void *frame_chain{};
        std::uintptr_t image_base{};
        std::uintptr_t throw_image_base{};
        void *foreign_exception{};
        int catch_state_in_parent{-2};
#endif
    };

    void switch_exceptions(exception_state &from, const exception_state &to) noexcept;
}
