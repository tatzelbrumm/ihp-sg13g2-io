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
Fixed on 2026-11-28 by adopting 2026.11 (see the last section).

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
  and `mm_ok=1`. The missing junction sizes make no difference: the `sg13_hv_*` subcircuits compute them with the
  same pre-layout formula that produced IHP's netlist values, and the RC-clamp testbench gives identical results to
  the last printed digit either way. (A remark on 2026-11-27 that this was worth an issue to IHP was wrong.)
- IHP's primitive pad symbols in `libs.tech/xschem/sg13g2_io/` (2026-09-15), used by IHP's own
  `sg13g2_tests/sg13g2_IOPad_tb.sch`, still write the pre-May pin order. That testbench is miswired the same way.
  Issue draft in `../issue_drafts/ihp_io_symbol_pin_order/`.
- `diodes.lib`: the antenna diodes are now level 3 with corrected breakdown. At 12 V reverse, the pad's `dantenna`
  passes 54 µA (2026.10: 3.0 µA, the same for any size; breakdown current didn't scale with area). Forward current is
  unchanged. Instance `l`/`w` were honored in both versions.
- Also changed: the resistor models (`resistors_mod.lib`, `cornerRES.lib` restructured, statistical parameters) and
  the HBT models (mismatch fix).
- xschem moves to `f36d748b`; `graph_use_ctrl_key 1` stays.
- Unrelated to the analog pads: LibreLane PAD_LIBS for the 1.5 V corners, `.lib` Liberty files removed (only
  `.lib.gz`), LibMan renamed DOOR, klayout-pex 0.11.1.

## Adapted to 2026.11 (2026-11-28)

- The project's six primitive pad symbols are removed. `esd_test_iopadanalog` and `esd_test_iovdd` place IHP's
  hierarchical symbols (bare names, from `libs.ref/sg13g2_io/sym/xschem`), rewired, without `.include sg13g2_io.spi`.
  The netlist against PDK `63b8b4c4` gives `x1 GND vdd padres pad GND iovdd` (IHP's order: vss vdd padres pad iovss
  iovdd) and `x2 GND vdd GND iovdd` (vss vdd iovss iovdd). The rest of both netlists is unchanged. The testbenches
  need 2026.11 or later.
- With correct wiring, the RC-clamp testbench doesn't converge with Gear (timestep too small at the clamp's RC node
  when the switch closes). It does converge with trap, and it fails with Gear in the same way with IHP's netlist or
  with the 2026.10 models. Both testbenches now use `method=trap`. On the Analog pad, Gear and trap agree to 0.3 %.
- ngspice-47, PDK `63b8b4c4`: peak discharge current −1.31 A in both. IOPadAnalog: pad 17.8 V, padres 15.9 V peak.
  IOPadIOVdd: iovdd 8.05 V peak, below 6 V after 82 ns, 1.90 V at 1.9 µs.
- My redrawn pad schematics (`xschem/sg13g2_io_cells/`, committed on 2026-11-27) are removed from `master` in favour of
  IHP's. `xschem/sg13g2_io_check/` keeps the checker and its comparison of IHP's schematics with the netlist.

## Xyce (2026-11-28)

Built in this cloud container like IIC-OSIC-TOOLS 2026.11 (`_build/images/xyce`): ADMS, Trilinos 12.12.1, Xyce
7.10.0 with MPI. That took about 25 min on 4 cores, plus 2 min for the PDK's `adms-compile-va.sh`
(`Xyce_Plugin_PSP103_VA.so`, `_r3_cmc.so`, `_mosvar.so`). Both testbenches run unchanged with the Xyce launcher
command they already contain.

| | ngspice-47 | Xyce 7.10 |
|---|---|---|
| IOPadAnalog peak current | −1.310 A | −1.315 A |
| IOPadAnalog peak pad / padres | 17.8 V / 15.9 V | 4.59 V / 4.58 V |
| IOPadAnalog pad at 1.9 µs | 3.5 V | 3.7 V |
| IOPadIOVdd peak current | −1.314 A | −1.312 A |
| IOPadIOVdd peak iovdd | 8.05 V | 8.53 V |
| iovdd below 6 V after | 82 ns | 83 ns |
| iovdd at 1.9 µs | 1.90 V | 2.87 V |

The difference in pad voltage comes from IHP's model cards, not from the simulators. The ngspice card of the HV
MOSFETs always has the PSP junction, well and bulk resistances (`rjundo/rjunso = 5000·l/w`, `rwello`, `rbulko`); the
Xyce card multiplies them by `rfmode` (default 0). The P clamp's drain junction, forward biased when the pad is above
iovdd, therefore has series resistance in ngspice and none in Xyce. With those four parameters zeroed, ngspice
reproduces Xyce to four digits (pad at 4.5/5/10 V: 0.997/2.989/22.97 A). Neither card is calibrated for ESD. Issue
draft: `../issue_drafts/ihp_xyce_ngspice_moshv_resistances/`.

## Delivered

- `master`: the testbenches adapted to 2026.11 (see above), `xschem/sg13g2_io_check/`.
- This branch, `issue_drafts/xschem_graph_ctrl_key/`: issue drafts for xschem and IIC-OSIC-TOOLS (graph commands
  need Ctrl in 2026.10), not posted.
