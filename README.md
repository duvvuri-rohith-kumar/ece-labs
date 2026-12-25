# Electronics and communication engineering labs

Two reproducible experiments explore how digital systems handle limits. The ALU signals when a result exceeds its word size. The receiver measures how often noise changes a bit decision.

## [16-bit arithmetic logic unit](alu/alu16.v)

The combinational circuit accepts two 16-bit operands and a 3-bit opcode. Opcodes 0 through 7 select add, subtract, AND, OR, XOR, invert A, logical left shift and logical right shift. Both shifts move A by one bit.

Zero and negative describe the result. Carry reports unsigned carry for addition, no borrow for subtraction and the discarded bit for shifts. Overflow reports signed arithmetic overflow. For example, 0x7FFF + 1 produces 0x8000 with overflow set and carry clear.

### Vivado synthesis and timing

Vivado 2025.2 ran synthesis, placement and routing out of context for the Artix-7 **xc7a35tcpg236-1**. The [benchmark constraints](alu/reports/benchmark.xdc) use a 10 ns virtual clock because this circuit has no clock input. Input and output delays each range from 0 to 1 ns. That leaves 8 ns for the input-to-output path before clock uncertainty.

| Stage | LUTs | Registers | Block RAM tiles | DSPs | Worst setup slack | Worst hold slack |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Synthesis | 80 | 0 | 0 | 0 | +1.845 ns | +0.840 ns |
| Routing | 80 | 0 | 0 | 0 | +1.942 ns | +0.840 ns |

The slowest routed path runs from `b[1]` to `zero`. Its 6.033 ns delay includes 2.078 ns of logic and 3.955 ns of routing. All 20 output endpoints passed setup and hold checks. Vivado used 11 CARRY4 primitives and routed all 66 routable nets. The virtual clock sets a delay budget for this combinational circuit and does not establish a maximum clock frequency.

**Scope.** Vivado [warned](alu/reports/implementation_warnings.rpt) that block ports lack fixed partition pin locations. Port delays are estimates and some connectivity checks are limited. These runs exclude board wiring and physical I/O buffers. Recheck timing in the complete FPGA design.

[Read the synthesis log](alu/reports/synthesis.rpt) · [Route status](alu/reports/route_status.rpt) · [Reproduction script](alu/reports/run.tcl)

| Report | After synthesis | After routing |
| --- | --- | --- |
| Utilization | [Resource counts](alu/reports/synth_utilization.rpt) | [Placed resources](alu/reports/routed_utilization.rpt) |
| Static timing | [Estimated paths](alu/reports/synth_timing.rpt) | [Routed paths](alu/reports/routed_timing.rpt) |
| Constraint coverage | [Synthesis checks](alu/reports/synth_checks.rpt) | [Routing checks](alu/reports/routed_checks.rpt) |

To reproduce the reports, run `vivado -mode batch -source /absolute/path/to/alu/reports/run.tcl` from a scratch directory. The script refreshes the timing, utilization, constraint and routing reports beside it. The synthesis transcript and warning list are excerpts from the Vivado log. Local paths and host details have been removed.

### RTL schematic and waveforms

[Zoomable Vivado RTL schematic](alu/results/rtl.pdf) · [Full XSim trace (VCD)](alu/results/trace.vcd)

![Elaborated ALU datapath and flag logic](alu/results/rtl.png)

![ALU outputs and flags across all eleven vectors](alu/results/waveform.png)

Compare the first two intervals. At 0 ns, FFFF + 0001 wraps to zero and raises carry. At 1 ns, 7FFF + 0001 produces 8000 and raises signed overflow. Each vector lasts 1 ns. The spacing comes from the testbench and does not measure propagation delay.

### Reproduce the simulation

Run the [11 test vectors](alu/tb.sv) from the repository root in a Vivado command shell. The script writes trace.vcd in the working directory.

```sh
xvlog -sv alu/alu16.v alu/tb.sv
xelab tb -debug typical -s check_alu
xsim check_alu -tclbatch alu/results/trace.tcl
```

Expected output is `PASS: 11 vectors`. Tested in Vivado Simulator 2025.2.

## [BPSK over a Gaussian noise channel](bpsk/ber.py)

Run `python bpsk/ber.py` with Python 3. The script maps bits to -1 and +1, adds Gaussian noise and decides each bit at a zero threshold. A fixed seed repeats the same bits and standardized noise at each energy ratio.

| Eb/N0 (dB) | Error rate over 100,000 bits | Theoretical rate |
| ---: | ---: | ---: |
| 0 | 0.078350 | 0.078650 |
| 2 | 0.037260 | 0.037506 |
| 4 | 0.012720 | 0.012501 |
| 6 | 0.002250 | 0.002388 |
| 8 | 0.000140 | 0.000191 |

The script checks each result against five standard errors of the theoretical rate. At 8 dB only 14 errors occurred, so a few extra errors would noticeably change the estimate. Increase the sample count to study that variation.
