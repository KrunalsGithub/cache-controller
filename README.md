# COE 758: Memory Hierarchy — Cache Controller

A VHDL cache-controller project for COE 758, Digital Systems Engineering. The design was implemented on a Xilinx Spartan-3E FPGA by Krunal Patel and Rishi Patel.

## Design

The 256-byte direct-mapped cache has eight 32-byte lines. Address bits [7:5] select a line and [4:0] select a byte; the upper eight bits form the tag. Each line has valid and dirty metadata. The controller handles read and write hits, clean misses with refill, and dirty misses with write-back followed by refill.

## Files

`CacheController.vhd` contains the controller. `SRAM.vhd` and `SDRAMController.vhd` model the cache and main-memory sides; `CPU_gen.vhd` and `CPU_gen2.vhd` provide CPU stimulus. `tutorial1.vhd` is the FPGA top level, and `cache_tb.vhd` is a testbench.

`Tutorial1.xise` is the ISE project and `tutorial1.ucf` contains constraints. `ipcore_dir/` contains CoreGen configurations and VHDL wrappers for BRAM and ChipScope ICON, ILA and VIO cores. Generated build products are not included.

## Tools and verification

The project file identifies Xilinx ISE 13.4. Opening and rebuilding the hardware design requires the corresponding ISE/CoreGen and ChipScope tools and a Spartan-3E target; regenerate the IP cores from the included `.xco` files as needed. The source is preserved from the Project1-102026 archive; it has not been rebuilt or simulated as part of this upload.

The project report describes ChipScope captures on the FPGA. At 50 MHz it reports 4 cycles (80 ns) for a hit, 73 cycles (1.46 µs) for a clean miss and 133 cycles (2.66 µs) for a dirty miss. These are reported measurements, not newly reproduced results.
