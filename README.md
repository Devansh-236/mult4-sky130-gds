# 4-bit Array Multiplier: RTL to GDSII (SKY130)

## Team: Team_GET_A1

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

### Part D: Physical design

```sh
# the container defaults to the IHP PDK; switch PDK and cell library to SKY130 first
sak-pdk sky130A sky130_fd_sc_hd

cd pnr
librelane config.json
```

Each run after the first was started with `librelane --run-tag runN_cpX config.json`
so the run folders are easy to tell apart. Setup slack is `timing__setup__ws` (worst
over all corners); the typical-corner value is shown for comparison with Part C.

| Run | CLOCK_PERIOD (ns) | Setup slack, all corners (ns) | Setup slack, tt (ns) | DRC | LVS | Result |
|-----|-------------------|-------------------------------|----------------------|-----|-----|--------|
| 1 | 4.0 | -1.953 (max_ss_100C_1v60) | 0.883 | 0 | 0 | Failed: setup violations in ss corners |
| 2 | 4.5 | -1.453 | 1.383 | 0 | 0 | Failed: setup violations in ss corners |
| 3 | 5.0 | -0.953 | 1.883 | 0 | 0 | Failed: setup violations in ss corners |
| 4 | 5.5 | -0.456 | 2.382 | 0 | 0 | Failed: setup violations in ss corners |
| 5 | 6.0 | -0.128 | 2.818 | 0 | 0 | Failed: setup violations in ss corners |
| 6 | 6.5 | -0.157 | 3.089 | 0 | 0 | Failed: setup violations in ss corners |
| 7 | 7.0 | 0.089 | 3.528 | 0 | 0 | **Passed** (final run) |

Run 1 used 1.2 × Tmin = 3.576 ns, rounded up to 4.0 ns. `pnr/config.json` is left at the
passing value (7.0 ns). Final outputs were copied from the passing run:

```sh
cp runs/run7_cp7.0/final/metrics.json metrics.json
cp runs/run7_cp7.0/final/gds/mult_array.gds mult_array.gds
klayout mult_array.gds
```
