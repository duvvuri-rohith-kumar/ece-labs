# Electronics and communication engineering labs

Two reproducible experiments explore how digital systems handle limits. The ALU signals when a result exceeds its word size. The receiver measures how often noise changes a bit decision.

## [16-bit arithmetic logic unit](alu/alu16.v)

The combinational circuit accepts two 16-bit operands and a 3-bit opcode. Opcodes 0 through 7 select add, subtract, AND, OR, XOR, invert A, logical left shift and logical right shift. Both shifts move A by one bit.

Zero and negative describe the result. Carry reports unsigned carry for addition, no borrow for subtraction and the discarded bit for shifts. Overflow reports signed arithmetic overflow. For example, 0x7FFF + 1 produces 0x8000 with overflow set and carry clear.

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
