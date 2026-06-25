# APB SRAM Controller

## Project Overview

This project implements and verifies a small AMBA APB-based memory subsystem in Verilog. The design includes an APB master, an APB slave controller, and a SKY130 256x4 single-port write / single-port read SRAM macro integration. The testbench writes a 256-sample sinc-like waveform into memory through APB transactions and reads the data back for waveform inspection.

The repository has been organized for Digital IC Design portfolio review, with RTL, verification, macro views, scripts, configuration files, and selected synthesis reports separated into clear folders.

## Features

- APB-style finite state machines for master and slave transfer control.
- Parameterized slave wait-state support through `NWAIT`.
- 16-bit APB data path built from four 4-bit SKY130 SRAM macro instances.
- Verilog testbench with APB write and read transfer tasks.
- VCD waveform generation for GTKWave or other waveform viewers.
- OpenLane/Yosys configuration files for SKY130-based synthesis and macro integration.
- Selected synthesis reports included for quick review.

## Architecture

The design contains two main RTL blocks:

- `apb_master`: Generates APB control, address, write data, and write/read direction from simple host-side transfer inputs.
- `apb_slave`: Implements the APB slave FSM, wait-state handling, and SRAM access enable generation.

Memory is implemented using four instances of `sky130_sram_256x4_1r1w`, combined into a 256-depth, 16-bit-wide memory interface:

```text
Host stimulus
    |
    v
apb_master
    |
    | paddr, pwdata, pwrite, psel, penable, pready
    v
apb_slave
    |
    +-- mem_i0: bits [3:0]
    +-- mem_i1: bits [7:4]
    +-- mem_i2: bits [11:8]
    +-- mem_i3: bits [15:12]
```

## Folder Structure

```text
.
|-- rtl/                         # Synthesizable Verilog RTL
|-- tb/                          # Simulation testbench
|-- scripts/                     # Helper scripts
|-- config/                      # OpenLane/Yosys configuration files
|-- macros/                      # SKY130 SRAM macro models and physical views
|-- reports/                     # Selected synthesis/check reports
|-- docs/                        # Project report and documentation assets
|-- Makefile                     # Simulation entry points
|-- README.md
`-- .gitignore
```

The original extracted folder `apb-205_v2/` and archive `apb-205_v2.zip` are intentionally ignored by Git to keep the portfolio repository clean.

## Tools Used

- Verilog/SystemVerilog
- Icarus Verilog for RTL simulation
- GTKWave for waveform viewing
- Yosys for synthesis reporting
- OpenLane/OpenROAD flow for SKY130 physical-design configuration
- SKY130 SRAM macro views: Verilog, LEF, GDS, LIB, SPICE

## How to Run Simulation

Install Icarus Verilog and GTKWave if needed:

```bash
sudo apt install iverilog gtkwave
```

Run the RTL simulation:

```bash
make sim
```

Open the generated waveform:

```bash
make view
```

The generated simulation binary and waveform are written under `build/`.

Equivalent helper script:

```bash
./scripts/run_sim.sh
```

## Physical Design / Synthesis Configuration

OpenLane configuration files are provided in `config/`:

- `config/openlane_apb_slave.json`: APB slave configuration with four placed SRAM macro instances.
- `config/openlane_apb_slave_compact.json`: Compact reference configuration.

Example OpenLane run:

```bash
openlane config/openlane_apb_slave.json
```

## Results

Selected synthesis reports are stored in `reports/synthesis/`.

From the included Yosys synthesis report for `apb_slave`:

- Check pass reported 0 obvious design problems.
- Synthesized APB slave logic contains 18 standard-cell instances plus 4 SRAM macro instances.
- Reported standard-cell area is 145.1392 square microns, excluding the SRAM macro area.
- Sequential elements account for 78.8256 square microns of the reported standard-cell area.

## Notes

- RTL functionality was not modified during repository cleanup.
- Generated waveforms, simulator outputs, OpenLane run directories, logs, and the original extracted archive are ignored to avoid uploading unnecessary build artifacts.
