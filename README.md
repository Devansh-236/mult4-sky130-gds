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

Parts B to D are run inside the IIC-OSIC-TOOLS container, from `/foss/designs`
(this repository is mounted there).

```sh
# start the container with this repository as the designs folder (on the host)
DESIGNS=$PWD ./start_vnc.sh        # start_vnc.sh from the IIC-OSIC-TOOLS repo
```

### Part B: Logic synthesis

```sh
yosys -c synth/synth.tcl
# -> synth/mult_array_netlist.v, synth/mult_array_stat.rpt

# Gate-level simulation of the netlist
CELLS=$PDK_ROOT/sky130A/libs.ref/sky130_fd_sc_hd/verilog
iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY=#1 -o gls \
  tb/tb_mult.v $CELLS/primitives.v $CELLS/sky130_fd_sc_hd.v synth/mult_array_netlist.v
vvp gls
# -> PASS: 256 vectors checked, 0 errors
```

### Part C: Static timing analysis

```sh
T=10 sta sta/sta.tcl
# -> worst slack max 7.02   =>  Tmin = 10 - 7.02 = 2.98 ns

T=2.98 sta sta/sta.tcl
# -> worst slack max 0.00   (sta/mult_array_timing.rpt is from this run)
```
