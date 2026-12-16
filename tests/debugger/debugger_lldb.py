#==- debugger_lldb.py - LLDB Fiber Integration Test -------------------------==#
#
# Copyright (c) 2026 Ian Pike
# Part of fiber_context, under the Apache License v2.0 with LLVM Exceptions.
# See LICENSE in the project root for license information.
# SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
#
#===------------------------------------------------------------------------===#
#
# Stops the ping-pong example in LLDB and checks the debugger's summary and
# backtrace for the parked fiber.
#
#===------------------------------------------------------------------------===#

from pathlib import Path
import subprocess
import sys

lldb, example = sys.argv[1:]
root = Path(__file__).resolve().parents[2]
source = (root / "examples/ping_pong.cpp").read_text().splitlines()
stop = next(n for n, line in enumerate(source, 1) if "back in main" in line)
yield_line = next(n for n, line in enumerate(source, 1) if "caller = std::move(caller).resume()" in line)

with subprocess.Popen(
    [lldb, "-b", "-x", example,
     "-o", "settings set target.disable-aslr false",
     "-o", "command script import tools/fiber_context_lldb.py",
     "-o", f"breakpoint set --file ping_pong.cpp --line {stop}",
     "-o", "run", "-o", "frame variable worker", "-o", "fiber-bt worker", "-o", "continue"],
    cwd=root, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
) as run:
    output = []
    for line in run.stdout:
        print(line, end="", flush=True)
        output.append(line)

if run.returncode:
    sys.exit(run.returncode)

frames = [line for line in output if line.startswith("#")]
if not any("worker = parked, fiber stack" in line for line in output) or not any(f"ping_pong.cpp:{yield_line}" in line for line in frames):
    sys.exit("LLDB did not resolve the parked worker's suspension line")
