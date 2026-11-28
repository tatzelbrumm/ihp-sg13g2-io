<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
Draft for https://github.com/IHP-GmbH/IHP-Open-PDK/issues, not posted. Strip this comment before posting.
-->
# sg13g2: the ngspice and Xyce HV MOS model cards disagree on the PSP junction/well resistances (factor 100 in forward junction current)

## Summary

`libs.tech/ngspice/models/sg13g2_moshv_parm.lib` and `libs.tech/xyce/models/sg13g2_moshv_parm.lib` differ in 20
parameters of `sg13g2_hv_pmos_psp` and `sg13g2_hv_nmos_psp`. Four of them decide the forward current of the
drain/source junctions:

| parameter | ngspice card | Xyce card |
|---|---|---|
| `rjundo`, `rjunso` | `5000.0 * l/w` | `rfmode * 5000.0 * l/w` |
| `rwello` | `0.001 * ng/w` (pmos) | `rfmode * 0.001 * ng/w` |
| `rbulko` | `0.002 * ng/w` | `rfmode * 0.002 * ng/w` |

With the default `rfmode=0`, the Xyce card has no junction, well or bulk resistance, while the ngspice card always
has them. (`rgo` and `rshg` are gated the same way.)

## Measured

PDK `63b8b4c4` (iic-jku fork, as in IIC-OSIC-TOOLS 2026.11); ngspice-47 with OSDI models from OpenVAF; Xyce 7.10.0
with plugins built by `adms-compile-va.sh`.

One `sg13_hv_pmos` w=133.2u l=0.6u ng=20 (as in `sg13g2_Clamp_P20N0D`), gate, source and bulk at 3.3 V, drain swept
above it, so the drain junction is forward biased:

| drain | ngspice | Xyce | ngspice with the four resistances set to 0 |
|---|---|---|---|
| 4.0 V | 0.850 mA | 0.850 mA | 0.850 mA |
| 4.5 V | 5.82 mA | 498 mA | 498 mA |

The whole `sg13g2_IOPadAnalog` (iovdd 3.3 V, pad swept) gives 11.8 mA at 4.5 V and 0.22 A at 10 V with ngspice,
against 0.997 A and 23.0 A with Xyce. With the resistances set to 0, ngspice reproduces Xyce to four digits. In an
HBM-style test (100 pF at 2 kV through 1.5 kΩ into the pad), the peak pad voltage is 17.8 V with ngspice and 4.6 V
with Xyce.

## Question

Which is intended? If the resistance network is meant for RF only, the ngspice card should gate it by `rfmode` too.
If it's meant always, the Xyce card shouldn't. Either way the two simulators should agree on the default.
