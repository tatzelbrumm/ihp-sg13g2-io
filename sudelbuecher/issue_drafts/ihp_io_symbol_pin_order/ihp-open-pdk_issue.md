<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
Draft for https://github.com/IHP-GmbH/IHP-Open-PDK/issues, not posted. Strip this comment before posting.
-->
# sg13g2: the primitive IO pad symbols in libs.tech/xschem/sg13g2_io write the port order from before the IO update of 2026-05-19

## Summary

The IO update of 2026-05-19 (`1a29eb49`, `877a33db`) changed the port order of the pad subcircuits in
`libs.ref/sg13g2_io/spice/sg13g2_io.spice`, e.g.

| cell | before | since 2026-05-19 |
|---|---|---|
| `sg13g2_IOPadAnalog` | vss vdd iovss iovdd pad padres | pad padres vdd vss iovdd iovss |
| `sg13g2_IOPadIOVdd` (also IOVss, Vdd, Vss) | vss vdd iovss iovdd | vdd vss iovdd iovss |
| `sg13g2_IOPadIn` | vss vdd iovss iovdd p2c pad | pad p2c vdd vss iovdd iovss |

The primitive symbols in `libs.tech/xschem/sg13g2_io/` (added 2026-09-15, `40d29bf7`; `format="@name @pinlist @symname"`)
still list their pins in the old order. Any testbench that places them and includes `sg13g2_io.spi(ce)` is therefore
miswired, without a warning. That includes `libs.tech/xschem/sg13g2_tests/sg13g2_IOPad_tb.sch`.

## Version

dev `c91912b7` (2026-11-26); also `63b8b4c4`, the PDK of IIC-OSIC-TOOLS 2026.11. xschem 3.4.8RC.

## Steps

Netlist `sg13g2_tests/sg13g2_IOPad_tb.sch` with xschem and compare the pad instances with the subcircuits:

```
x1 VSS1V5 VDD1V5 VSS3V3 VDD3V3 pad1 padres1 sg13g2_IOPadAnalog
.subckt sg13g2_IOPadAnalog pad padres vdd vss iovdd iovss
```

So `pad` receives VSS1V5, `iovdd` receives pad1, and so on. The same holds for every pad instance of the testbench.

## Suggestion

Either reorder the `B 5` pin boxes of the symbols in `libs.tech/xschem/sg13g2_io/` (or give them `sim_pinnumber`) to the
current subcircuit order, or drop them in favour of the hierarchical symbols in `libs.ref/sg13g2_io/sym/xschem` (PR
#1297), which are consistent with their own schematics. A netlist-level check of the testbench (pad instance nodes
against the `.subckt` line) would catch the next reordering.

The hierarchical schematics of `libs.ref/sg13g2_io/sch/xschem` match `sg13g2_io.spice` in topology (checked device by
device for IOPadAnalog and IOPadIOVdd with all subcells). Their port order differs from the netlist's, which doesn't
matter as long as they're used together with their own symbols.
