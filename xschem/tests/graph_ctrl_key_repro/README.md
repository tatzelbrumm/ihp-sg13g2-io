<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# xschem graph commands with and without Ctrl

Reproduces how xschem's graph zoom and pan commands behave with `graph_use_ctrl_key`, which IIC-OSIC-TOOLS 2026.10
and later set to 1 system-wide. That's why `f`, the arrow keys and right-drag do nothing to a graph there unless Ctrl is
held. `repro.sh` runs xschem under Xvfb, sends the gestures with xdotool, and reads the graph's `x1/x2/y1/y2` back
through a small Tcl driver (`drv.tcl`, `q.sh`). It uses a graph of an RC step (`rc.spice`, `g.sch`).

```
./repro.sh stock      # xschem defaults (graph_use_ctrl_key 0)
./repro.sh iic        # emulates the IIC-OSIC-TOOLS setting
./repro.sh override   # IIC setting, then the project-level fix
./repro.sh userfix    # only the fix: run inside the container
```

The fix for a project, in its `xschemrc`: `append postinit_commands { set graph_use_ctrl_key 0 }`.

`repro_output_2026-11-27*.txt` are the outputs from a cloud container with the 2026.10 xschem build (`d76e6cc7`). The
second file was made with IIC's system-rc blocks appended verbatim. Issue drafts for xschem and IIC-OSIC-TOOLS that cite
these files are on the `sudel_buecher` branch, `sudelbuecher/issue_drafts/xschem_graph_ctrl_key/`.
