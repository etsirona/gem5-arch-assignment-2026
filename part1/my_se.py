# my_se.py - ARM σύστημα με τη gem5 standard library (Μέρος 1, ερώτημα 4)
# MinorCPU + ιδιωτικές L1 + κοινή L2 + DDR3, παράμετροι από τη γραμμή εντολών
import argparse, shlex                      # argparse: ορίσματα, shlex: σπάσιμο string σε λίστα

from gem5.components.boards.simple_board import SimpleBoard
from gem5.components.cachehierarchies.classic.private_l1_shared_l2_cache_hierarchy import (
    PrivateL1SharedL2CacheHierarchy)
from gem5.components.memory import SingleChannelDDR3_1600
from gem5.components.processors.cpu_types import CPUTypes
from gem5.components.processors.simple_processor import SimpleProcessor
from gem5.isas import ISA
from gem5.resources.resource import BinaryResource
from gem5.simulate.simulator import Simulator

# --- 1. Ορίσματα γραμμής εντολών (defaults = ίδια με το se.py) ---
p = argparse.ArgumentParser(description="My ARM SE system (stdlib)")
p.add_argument("--binary", required=True, help="τοπικό AArch64 binary")
p.add_argument("--args", default="", help='ορίσματα του binary, π.χ. "28093"')
p.add_argument("--cpu-freq", default="2GHz")
p.add_argument("--l1i-size", default="32KiB")
p.add_argument("--l1d-size", default="64KiB")
p.add_argument("--l2-size", default="2MiB")
p.add_argument("--l1i-assoc", type=int, default=2)
p.add_argument("--l1d-assoc", type=int, default=2)
p.add_argument("--l2-assoc", type=int, default=8)
a = p.parse_args()

# --- 2. Caches: ιδιωτικές L1I/L1D ανά πυρήνα, κοινή L2 ---
caches = PrivateL1SharedL2CacheHierarchy(
    l1i_size=a.l1i_size, l1d_size=a.l1d_size, l2_size=a.l2_size,
    l1i_assoc=a.l1i_assoc, l1d_assoc=a.l1d_assoc, l2_assoc=a.l2_assoc)

# --- 3. Μνήμη: 1 κανάλι DDR3-1600, 512 MiB ---
memory = SingleChannelDDR3_1600(size="512MiB")

# --- 4. Επεξεργαστής: 1 πυρήνας MinorCPU, ARM ---
cpu = SimpleProcessor(cpu_type=CPUTypes.MINOR, isa=ISA.ARM,
                      num_cores=1, clk_freq=a.cpu_freq)

# --- 5. Board: ενώνει CPU, caches, μνήμη (ρολόι board = ρολόι CPU) ---
board = SimpleBoard(clk_freq=a.cpu_freq, processor=cpu,
                    memory=memory, cache_hierarchy=caches)

# --- 6. Workload: δικό μας τοπικό binary + ορίσματα ---
board.set_se_binary_workload(BinaryResource(local_path=a.binary),
                             arguments=shlex.split(a.args))

# --- 7. Εκτέλεση ---
Simulator(board=board).run()
