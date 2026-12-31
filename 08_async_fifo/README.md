# Dual-Clock Asynchronous FIFO (Verilog)

Educational 8-entry, 8-bit asynchronous FIFO lab built with separate 100 MHz write and 40 MHz read clock domains.

## Design

- `fifo_mem.v`: eight-word storage, write permission gated by `w_inc && !w_full`, asynchronous combinational read
- `DF_SYNC.v`: two-stage, per-bit Gray-pointer synchronizer
- `FIFO_WR.v`: binary write pointer, Gray conversion, write address and registered FULL flag
- `FIFO_RD.v`: binary read pointer, Gray conversion, read address and registered EMPTY flag
- `ASYNC_FIFO.v`: top-level wiring, including one synchronizer per pointer-crossing direction

The example uses `A_SIZE=3`, `P_SIZE=4` and `F_DEPTH=8`. Parameters assume a power-of-two depth and `P_SIZE=A_SIZE+1`.

## Testbench

`tb/tb_async_fifo.v` is a self-checking directed simulation intended to write nine bytes (A0–A8), then check their FIFO ordering while reads and writes run on different clocks.

**Verification status:** RTL and testbench have been added, but a successful compile or passing ModelSim run for this FIFO has **not** been documented in this repository. The testbench has not been independently executed here. It does **not** contribute to the existing 127/127 verified-check tally.

### Run in ModelSim

From this folder:

```tcl
vlib work
vlog rtl/fifo_mem.v rtl/DF_SYNC.v rtl/FIFO_WR.v rtl/FIFO_RD.v rtl/ASYNC_FIFO.v tb/tb_async_fifo.v
vsim work.tb_async_fifo
add wave -r sim:/tb_async_fifo/*
run -all
```

The testbench intentionally uses `$stop`, not `$finish`, so ModelSim pauses for waveform inspection.

## Limitations

- This is an educational CDC/FIFO example, not production-ready IP.
- Reset of the complete storage array was used for the lab; real SRAM macros commonly use separate validity/pointer resets rather than resetting every data bit.
- The read output is combinational and is only valid for consumption when `r_empty=0`.
- Pointer synchronizers alone are not a complete CDC signoff; physical Gray-bus timing constraints, reset sequencing, formal properties and broader directed/random verification remain necessary.
- Synthesis, timing closure, post-route, and fabrication have not been demonstrated for this lab.
