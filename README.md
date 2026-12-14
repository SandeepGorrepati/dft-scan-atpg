# DFT: Scan-Chain Insertion + Stuck-At ATPG

A complete, license-free Design-for-Test mini-project: a small ALU design wrapped
with a **full-scan chain**, plus a from-scratch **stuck-at ATPG + fault simulator**
that generates a compact test set and reports **100% testable fault coverage**.

## Results (reproducible)
- **Scan chain:** 64 functional captures and all eight 3-bit scan patterns checked. A stuck-low scan output triggers a fatal mismatch. The archived scan log covers only the earlier single pattern.
- **ATPG:** 80 stuck-at faults, **0 redundant**, **9 test patterns**, **100% fault coverage** (`atpg/atpg_run_log.txt`).

## What it demonstrates (DFT/ATPG concepts, hands-on)
- **Full-scan insertion:** the 3 state flops are reconfigured as a scan chain (`scan_en`, `scan_in`, `scan_out`) so sequential logic becomes combinationally testable — exactly how DFT makes a design observable/controllable.
- **Stuck-at fault model:** every net gets stuck-at-0 and stuck-at-1 faults.
- **ATPG:** greedy automatic test-pattern generation with **fault dropping**, plus **redundant-fault identification** (untestable faults).
- **Fault simulation & coverage closure:** reports fault coverage and a greedy pattern set for the Python gate model only.

## Files
```
rtl/alu_core.v        combinational ALU (the logic ATPG targets)
rtl/alu_dut.v         functional sequential DUT
rtl/alu_dut_scan.v    full-scan version (scan chain across the flops)
tb/tb_scan.v          scan-chain integrity testbench (Icarus)
atpg/atpg.py          gate-level stuck-at ATPG + fault simulator (pure Python)
*_run_log.txt         captured passing runs
```

## Run it (Ubuntu 22.04)
```bash
sudo apt-get install -y iverilog
python3 atpg/atpg.py                                  # ATPG + coverage
iverilog -o tb_scan.vvp rtl/alu_core.v rtl/alu_dut_scan.v tb/tb_scan.v && vvp tb_scan.vvp
```

## Extend it
- Increase the design size and add **scan compression** (MISR/LFSR) concepts.
- Add **transition-delay** faults alongside stuck-at.
- Map to the open-source **Fault**/OpenLane DFT flow on real standard cells.

> Honest scope: this teaches DFT/ATPG fundamentals with open tools. Commercial scan
> (Tessent/TestMAX) and production ATPG go further — but you can speak to scan
> insertion, stuck-at faults, ATPG, fault dropping, redundancy, and coverage from this.
