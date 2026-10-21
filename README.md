# 4-bit Array Multiplier: RTL to GDSII (SKY130)

## Team

| Name | Roll number |
|------|-------------|
| Devansh Varshney | 2023102042 |
| Vansh Agarwal    | 2023102043 |

## Commands (in order)

All commands are run from the repository root unless stated otherwise.

### Part A: RTL design and verification

```sh
# RTL simulation (exhaustive, self-checking)
iverilog -g2012 -o sim tb/tb_mult.v rtl/full_adder.v rtl/mult_array.v
vvp sim
# -> PASS: 256 vectors checked, 0 errors

# View waveform
gtkwave mult.vcd

# Error-injection check: in rtl/full_adder.v temporarily change
#   assign sum = a ^ b ^ cin;   ->   assign sum = a ^ b;
iverilog -g2012 -o sim tb/tb_mult.v rtl/full_adder.v rtl/mult_array.v
vvp sim
# -> FAIL: 256 vectors checked, 95 errors
# (change reverted afterwards)
```
