<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# 2026-11-27: IO pad port order, ESD models, IIC-OSIC-TOOLS 2026.11

A summary written by the assistant, not verbatim. The session's chat log is in `../chatlog/`.

## The testbenches' pad symbols don't match the current IHP netlist

IHP's IO update of 2026-05-19 (IHP-Open-PDK `1a29eb49`, `877a33db`) reordered the ports of the pad cells and renamed
`sg13g2_io.spi` to `sg13g2_io.spice`. IIC-OSIC-TOOLS keeps the old name as a symlink.

| cell | before 2026-05-19 | since |
|---|---|---|
| `sg13g2_IOPadAnalog` | vss vdd iovss iovdd pad padres | pad padres vdd vss iovdd iovss |
| `sg13g2_IOPadIOVdd`, `IOVss`, `Vdd`, `Vss` | vss vdd iovss iovdd | vdd vss iovdd iovss |
| `sg13g2_IOPadIn` | vss vdd iovss iovdd p2c pad | pad p2c vdd vss iovdd iovss |

The primitive symbols `xschem/sg13g2_IOPad*.sym` on `master` (2026-03) write the old order. Netlisted with the PDK of
2026.10, `esd_test_iopadanalog` gives `x1 GND vdd GND iovdd pad padres sg13g2_IOPadAnalog`. The current subcircuit
receives this as pad=GND, padres=vdd, vdd=GND, vss=iovdd, iovdd=pad, iovss=padres. In `esd_test_iovdd`, the cell's
iovdd lands on GND and its iovss on the testbench's iovdd. The simulations run, but the pulse goes into the wrong pins.
Not fixed yet: that is the user's decision. The fix is a new pin order in the six `format=` lines, or IHP's symbols
(see below).

## Where the ESD-relevant models are

- The pad diodes are antenna diodes (`dantenna`, `dpantenna` in `diodes.lib`). They're fitted for the reverse
  direction and have kΩ of series resistance. Measured with ngspice, the pad's 27.78u × 1.26u `dantenna` passes 37 µA
  at 1 V forward and 2.2 mA at 12 V forward.
- In simulation, the ESD current flows through the HV MOSFETs of the clamps (PSP103 junctions with soft avalanche,
  `vbrbot = 10 V`). There's no snapback and no self-heating.
- The dedicated ESD models, `sg13g2_esd.lib` (`diodevdd/vss_2kv/4kv`) and `nmoscl_2/4` (in `sg13g2_moslv_mod.lib`),
  are used by neither `sg13g2_io` nor these testbenches.
- ngspice and Xyce read different diode files (`libs.tech/xyce/models/diodes.lib` has `ibvl/nbvl` and a different
  `vj`). Different switch models were also used in the two runs (SW with hysteresis vs. VSWITCH). Compare those before
  comparing the simulators.

## What IIC-OSIC-TOOLS 2026.11 changes for sg13g2

- The PDK is still the head of IHP's `dev` at build time, now passed as `IHP_PDK_COMMIT`. Head at the build of
  2026-11-23 was `63b8b4c4`.
- `sg13g2_io.spice` is unchanged since 2026.10.
- **New: IHP's own xschem views of all IO cells** (`libs.ref/sg13g2_io/sch/xschem`, `sym/xschem`, PR #1297). The PDK
  `xschemrc` puts them on the library path, before the project directory. Netlisted against that tree, the
  testbenches of this repository pick up IHP's hierarchical symbols in place of their own primitives. Their pins sit
  elsewhere, so `x1` ends up on floating nets `net3…net6`, with both pad pins on `padres`.
- Compared with `check.py`, IHP's schematics equal IHP's netlist in topology. They differ in three ways: a different
  port order in every cell (e.g. IOPadAnalog `vss vdd padres pad iovss iovdd`), no `ad/as/pd/ps` on the 220 MOSFETs,
  and `mm_ok=1`.
- `diodes.lib`: the antenna diodes are now level 3 with corrected breakdown. At 12 V reverse, the pad's `dantenna`
  passes 54 µA (2026.10: 3.0 µA, the same for any size; breakdown current didn't scale with area). Forward current is
  unchanged. Instance `l`/`w` were honored in both versions.
- Also changed: the resistor models (`resistors_mod.lib`, `cornerRES.lib` restructured, statistical parameters) and
  the HBT models (mismatch fix).
- xschem moves to `f36d748b`; `graph_use_ctrl_key 1` stays.
- Unrelated to the analog pads: LibreLane PAD_LIBS for the 1.5 V corners, `.lib` Liberty files removed (only
  `.lib.gz`), LibMan renamed DOOR, klayout-pex 0.11.1.

## Delivered

- `master`, `xschem/sg13g2_io_cells/`: schematics and symbols of `IOPadAnalog` and `IOPadIOVdd` with all their
  subcells, drawn from IHP's netlist. `check.py` passes for all ten cells. The README there covers the comparison
  with IHP's own views.
- This branch, `issue_drafts/xschem_graph_ctrl_key/`: issue drafts for xschem and IIC-OSIC-TOOLS (graph commands
  need Ctrl in 2026.10), not posted.
