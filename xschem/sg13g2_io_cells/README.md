<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# xschem schematics of the IHP sg13g2 IO pads `IOPadAnalog` and `IOPadIOVdd`

Hierarchical schematics and symbols of two cells and their subcells, drawn from IHP's netlist
`libs.ref/sg13g2_io/spice/sg13g2_io.spice` (IHP-Open-PDK, iic-jku fork, `df4c5054`, the PDK of IIC-OSIC-TOOLS
2026.10). That netlist is the same in the PDK of 2026.11 (`63b8b4c4`).

| cell (port order = IHP netlist) | contents |
|---|---|
| `sg13g2_IOPadAnalog` pad padres vdd vss iovdd iovss | `Clamp_P20N0D`, `DCPDiode`, `Clamp_N20N0D`, `DCNDiode`, `SecondaryProtection`, two `ptap1` |
| `sg13g2_Clamp_P20N0D` iovdd iovss pad | 2 × `sg13_hv_pmos` 133.2u/0.6u ng=20, gate to iovdd through `rppd` 6.77 kΩ (body iovdd) |
| `sg13g2_Clamp_N20N0D` iovss pad | `sg13_hv_nmos` 88u/0.6u ng=20, gate to iovss through `rppd` 1.96 kΩ |
| `sg13g2_DCPDiode`, `sg13g2_DCNDiode` anode cathode guard | 2 × `dpantenna` / `dantenna` 27.78u × 1.26u, a `ptap1`; `guard` unconnected |
| `sg13g2_SecondaryProtection` core minus pad plus | `rppd` 587 Ω pad → core, `dpantenna` core → plus, `dantenna` sub! → core |
| `sg13g2_IOPadIOVdd` vdd vss iovdd iovss | RC-triggered clamp: `RCClampResistor`, `RCClampInverter`, `Clamp_N43N43D4R`, two `ptap1` |
| `sg13g2_RCClampResistor` pin1 pin2 | 26 × `rppd` 5.239 kΩ (20u/1u) in series, about 136 kΩ |
| `sg13g2_RCClampInverter` out in iovss supply | MOS capacitors N0, N1 (63u/9.5u) on `in`; inverter P0 350u/0.5u, N2 + N3 54u/0.5u |
| `sg13g2_Clamp_N43N43D4R` gate iovss pad | 172 × `sg13_hv_nmos` 4.4u/0.6u (one vector instance `N0[1:172]`), `dantenna` on the gate |

`vdd` of both pads is a port that connects to nothing inside (IHP netlist). The sheets say so.

## Verified

`gen.py` writes all sheets and symbols. xschem 3.4.8RC (`d76e6cc7`) netlists both hierarchies with the project's
`xschemrc` (`verify/*.spice`). `check.py` compares the result with IHP's netlist cell by cell and device by device:
- port order
- model
- terminals (internal nets mapped one to one)
- every parameter value

Result: **PASS** for all ten cells (`verify/check_output.txt`). A copy with one terminal and one value changed fails, as
it should. While these sheets were being drawn, the check caught a bulk stub that ended on the `in` wire and merged
N3's bulk into `in`.

Every device instance carries its own `format`, so that the netlist reproduces IHP's lines exactly, including the
MOS `ad/as/pd/ps` and the `R=` that the sg13g2_pr symbols don't write. The `ptap1` symbol displays an R computed from
w and l. Each tap therefore has the square w = l that gives IHP's R under the PDK's formula, and the netlist carries
IHP's R itself.

## IHP's own schematics (PDK of IIC-OSIC-TOOLS 2026.11)

Since 2026-11-03 IHP-Open-PDK has its own xschem views of all IO cells, in `libs.ref/sg13g2_io/sch/xschem` and
`sym/xschem` (PR #1297); the PDK `xschemrc` puts the symbol directory on the library path. Checked with `check.py`
against the same netlist, they are equal in topology (no terminal differences). They differ in three ways:
- **Port order of every cell.** For example IOPadAnalog is `vss vdd padres pad iovss iovdd`, while the netlist has
  `pad padres vdd vss iovdd iovss`.
- **No `ad/as/pd/ps` on the MOSFETs.** The model then uses its pre-layout estimate of the drain and source junctions,
  and in an ESD simulation those junctions carry the current.
- **`mm_ok=1`** on the devices.

So their netlist isn't line-for-line IHP's `sg13g2_io.spice`; these sheets are.

## Use

The cells have IHP's names. A testbench that places them must not also `.include sg13g2_io.spi` (the same
subcircuits would be defined twice). Reference them as `sg13g2_io_cells/<cell>.sym`. The project `xschemrc` puts
`xschem/` on the library path.

Regenerate with `python3 gen.py`, then netlist and check:
```
xschem --rcfile ../xschemrc -n -s -q -x --tcl 'set top_is_subckt 1' -o verify sg13g2_IOPadAnalog.sch
xschem --rcfile ../xschemrc -n -s -q -x --tcl 'set top_is_subckt 1' -o verify sg13g2_IOPadIOVdd.sch
python3 check.py $PDK_ROOT/$PDK/libs.ref/sg13g2_io/spice/sg13g2_io.spice verify/sg13g2_IOPadAnalog.spice verify/sg13g2_IOPadIOVdd.spice
```
