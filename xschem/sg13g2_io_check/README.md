<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# IHP's sg13g2_io schematics vs. IHP's netlist

The testbenches in `xschem/` use IHP's own pad symbols and schematics, `libs.ref/sg13g2_io/sym/xschem` and
`sch/xschem`, which are new in the PDK of IIC-OSIC-TOOLS 2026.11 (IHP-Open-PDK PR #1297). So they need 2026.11 or
later. With those hierarchical symbols, xschem writes the pad subcircuits into the netlist itself, and the testbenches
no longer include `sg13g2_io.spi`.

Don't use the primitive pad symbols in `libs.tech/xschem/sg13g2_io/` (referenced as `sg13g2_io/<cell>.sym`, as in
IHP's `sg13g2_tests/sg13g2_IOPad_tb.sch`). They still write the pin order from before IHP's IO update of 2026-05-19
(`vss vdd iovss iovdd pad padres`), while `sg13g2_io.spice` has `pad padres vdd vss iovdd iovss` since then. Netlisted
with the PDK of 2026.11, IHP's own testbench connects `x1 VSS1V5 VDD1V5 VSS3V3 VDD3V3 pad1 padres1` to those ports.
The project's earlier pad symbols had the same problem and have been removed.

`check.py` compares the netlist xschem writes from IHP's schematics with `sg13g2_io.spice`, device by device.
`ihp_2026.11_schematics_vs_netlist.txt` is its output for `IOPadAnalog` and `IOPadIOVdd` with all their subcells (PDK
`63b8b4c4`). Topology: no differences. Other differences:
- **Port order.** IHP's schematics order their ports differently from `sg13g2_io.spice`, e.g. IOPadAnalog
  `vss vdd padres pad iovss iovdd`. That is consistent within the schematics.
- **No `ad/as/pd/ps` on the MOSFETs.** This makes no difference. Without them, the `sg13_hv_*` subcircuits compute
  them with their pre-layout formula (`pre_layout=1`), and IHP's netlist values are that formula's results (e.g.
  4.4u, ng=1: `as = 4.4u × 0.34u = 1.496e-12`). The RC-clamp ESD testbench gives identical results to the last printed
  digit with the schematics and with the netlist: peak current −1.31448 A, iovdd 8.05090 V peak, 1.89867 V at 1.9 µs.
- **`mm_ok=1`** on the devices. That only matters for mismatch simulations.

The ESD testbench of the RC clamp doesn't converge with Gear integration (timestep too small when the switch closes,
at the clamp's RC node), with the schematics and with the netlist alike. It runs with `method=trap`, which both
testbenches use now. On the Analog pad, Gear and trap agree to within 0.3 % in pad voltage and 0.01 % in current.
