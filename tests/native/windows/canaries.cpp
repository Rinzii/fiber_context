#include "native/context.h"

#include <cstdlib>
#include <exception>
#include <string_view>

namespace
{
    void unexpected_entry() { std::_Exit(2); }
}

int main(int argc, char **argv)
{
    if (argc != 2)
    {
        return EXIT_FAILURE;
    }

    namespace native = stdx::_native;
    native::context from;
    native::context to;
    native::stack stack;
    native::prepare(to, stack.data(), unexpected_entry);

    auto &record                    = to.registers;
    const std::string_view scenario = argv[1];
    if (scenario == "head")
    {
        record.head ^= 1;
    }
    else if (scenario == "tail")
    {
        record.tail ^= 1;
    }
    else if (scenario == "sp")
    {
        record.sp_witness ^= 1;
    }
    else if (scenario == "pc")
    {
        record.pc_witness ^= 1;
    }
    else if (scenario == "alignment" || scenario == "bounds")
    {
        constexpr auto stride = native::initial_stack_reserve == 16 ? 16 : sizeof(std::uintptr_t);
        record.sp             = scenario == "alignment" ? record.sp - 1 : record.low - stride;
        record.sp_witness = record.sp ^ reinterpret_cast<std::uintptr_t>(&record);
    }
    else if (scenario == "bounds_witness")
    {
        record.bounds_witness ^= 1;
    }
    else if (scenario == "band")
    {
        record.band_witness ^= 1;
    }
    else if (scenario == "band_low" || scenario == "band_high")
    {
        reinterpret_cast<std::uintptr_t *>(record.band)[scenario == "band_high"] ^= 1;
    }
    else if (scenario == "source")
    {
        from.registers.head ^= 1;
    }
    else
    {
        return EXIT_FAILURE;
    }

    std::set_terminate([] { std::_Exit(113); });
    native::transfer(from, to);
    return EXIT_FAILURE;
}
