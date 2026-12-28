# Asynchronous CDC Handshake Synchronizer with UVM Verification

## Overview
This project implements an asynchronous Clock Domain Crossing (CDC) handshake synchronizer using Verilog and verifies its functionality using SystemVerilog and UVM.

The design enables reliable data transfer between two independent clock domains using a four-phase request-acknowledgment handshake protocol.

## Architecture
The design consists of:
- Source clock domain
- Destination clock domain
- Request and acknowledgment synchronization using two-flop synchronizers
- Four-phase handshake control logic
- UVM-based verification environment

## RTL Design
The RTL is implemented using Verilog and consists of:

| File | Description |
|---|---|
| `cdc_handshake.v` | Handshake control logic |
| `cdc_top.v` | Top-level CDC module |
| `sync_2ff.v` | Two-flop synchronizer |

## Verification
The design is verified using SystemVerilog and UVM.

The UVM environment includes:
- Driver
- Monitor / Checker
- Randomized stimulus
- Scoreboard-based data checking

## Simulation Results

**Simulator:** Synopsys VCS 2025.06 
**UVM Version:** UVM 1.2

| Metric | Result |
|---|---:|
| Transfers checked | 200 |
| Matched transfers | 200 |
| Errors | 0 |
| UVM Errors | 0 |
| UVM Warnings | 0 |

All 200 data transfers were successfully checked with zero mismatches in the simulation.

## Repository Structure

```text
.
├── RTL/
│   ├── cdc_handshake.v
│   ├── cdc_top.v
│   └── sync_2ff.v
├── Testbench/
│   ├── uvm_tb.sv
│   └── tb_cdc.v
├── Results/
│   ├── cdc_tb.png
│   ├── Idea.png
│   ├── Simulation.png
│   └── uvm.png
└── README.md
```

## Tools Used
- Verilog
- SystemVerilog
- Universal Verification Methodology (UVM)
- Synopsys VCS 2025.06

## UVM TB (EDA Playground):
https://www.edaplayground.com/x/ckZ2
