#include "runtime.h"

#include <cstddef>
#include <cstring>

extern "C" void **__cdecl __current_exception();

STDX_FIBER_CONTEXT_NAMESPACE::_runtime
{
    void switch_exceptions(exception_state &from, const exception_state &to) noexcept
    {
        static_assert(offsetof(exception_state, uncaught) == 2 * sizeof(void *));
        static_assert(sizeof(exception_state) == (sizeof(void *) == 4 ? 24 : 96));

        void *globals = __current_exception();
        std::memcpy(&from, globals, sizeof(from));
        std::memcpy(globals, &to, sizeof(to));
    }
}
