#include "native/context.h"

#include <new>
#include <system_error>
#include <windows.h>

STDX_FIBER_CONTEXT_NAMESPACE::_native
{
    stack::stack()
    {
        SYSTEM_INFO system{};
        GetSystemInfo(&system);
        constexpr std::size_t usable = 512 * 1024;
        m_mapping_size               = usable + system.dwPageSize;
        m_mapping                    = VirtualAlloc(nullptr, m_mapping_size, MEM_RESERVE, PAGE_NOACCESS);
        if (!m_mapping)
        {
            throw std::bad_alloc{};
        }

        auto *base = static_cast<std::byte *>(m_mapping) + system.dwPageSize;
        if (!VirtualAlloc(base, usable, MEM_COMMIT, PAGE_READWRITE))
        {
            const auto error = static_cast<int>(GetLastError());
            VirtualFree(m_mapping, 0, MEM_RELEASE);
            throw std::system_error(error, std::system_category(), "VirtualAlloc fiber stack");
        }

        m_bytes = {base, usable};
    }

    stack::~stack() { VirtualFree(m_mapping, 0, MEM_RELEASE); }
}
