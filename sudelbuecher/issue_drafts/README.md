<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# Issue drafts

| draft | for | status |
|---|---|---|
| [`xschem_graph_ctrl_key/xschem_issue.md`](xschem_graph_ctrl_key/xschem_issue.md) | StefanSchippers/xschem | drafted 2026-11-27, not posted |
| [`xschem_graph_ctrl_key/iic-osic-tools_issue.md`](xschem_graph_ctrl_key/iic-osic-tools_issue.md) | iic-jku/IIC-OSIC-TOOLS | drafted 2026-11-27, not posted |
| [`ihp_io_symbol_pin_order/ihp-open-pdk_issue.md`](ihp_io_symbol_pin_order/ihp-open-pdk_issue.md) | IHP-GmbH/IHP-Open-PDK | drafted 2026-11-28, not posted |
| [`ihp_xyce_ngspice_moshv_resistances/ihp-open-pdk_issue.md`](ihp_xyce_ngspice_moshv_resistances/ihp-open-pdk_issue.md) | IHP-GmbH/IHP-Open-PDK | drafted 2026-11-28, not posted |

`xschem_graph_ctrl_key`: in IIC-OSIC-TOOLS 2026.10 the xschem graph commands need Ctrl (`graph_use_ctrl_key 1`,
set system-wide by the image); nothing in the GUI says so. `repro/repro.sh` (Xvfb + xdotool) measures every gesture;
`repro_output_2026-11-27*.txt` are its outputs from a cloud sandbox with the 2026.10 xschem build, the second one
with IIC's system-rc blocks appended verbatim. Fix for a project: `append postinit_commands { set graph_use_ctrl_key 0 }`
in its `xschemrc`.
