<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
Draft for https://github.com/StefanSchippers/xschem/issues, not posted. Strip this comment before posting.
-->
# Graph zoom/pan keys silently do schematic actions when `graph_use_ctrl_key` is set by the installation; no way to see or toggle the mode in the GUI

## Summary

With `graph_use_ctrl_key 1`, the graph commands in the manual (`f`, arrow keys, right-drag, left-drag inside a
graph) do nothing to the graph without Ctrl. Instead they run the normal schematic commands, with no message. A user
whose installation sets this variable has no visible indication of it: the variable isn't in any menu, and the
graph manual lists the plain-key commands, with Ctrl mentioned only in a paragraph above them.

This is a real situation, not a hypothetical one: IIC-OSIC-TOOLS 2026.10 appends `set graph_use_ctrl_key 1` (via
`postinit_commands`) to the system-wide `share/xschem/xschemrc` of its xschem build
(`_build/images/xschem/scripts/install.sh`). Its users follow the xschem manual, the graph doesn't respond, and the
cause is hidden in a file they never edited.

## Version

xschem 3.4.8RC, commit `d76e6cc74fdfa5de573a8ba14124ef00c611a9b6` (the IIC-OSIC-TOOLS 2026.10 pin), Linux x86_64.

## Steps to reproduce

1. Run any transient simulation and place a graph with a fixed range that doesn't fit the data, e.g. `y1=3.5
   y2=18` for 0–1 V signals.
2. Put `set graph_use_ctrl_key 1` in the xschemrc (or start inside the IIC-OSIC-TOOLS 2026.10 container, which
   does this already).
3. Load the raw file, put the mouse in the middle of the graph and press `f`. Then put it left of the Y axis and
   press `f`.

**Expected** (by the manual's command list): full X zoom, then full Y zoom of the graph.

**Actual**: the graph's `x1/x2/y1/y2` don't change, and the key acts on the schematic instead. `Ctrl+f` works.

Measured with xschem driven by xdotool under Xvfb, reading the graph attributes back with `xschem getprop rect 2 0 …`
after every gesture:

| gesture in the graph | `graph_use_ctrl_key 0` | `graph_use_ctrl_key 1` |
|---|---|---|
| `f`, plot area / left of Y axis | X / Y fit to data | no change to the graph |
| `Ctrl+f`, plot area / left of Y axis | — | X / Y fit to data |
| `Up` in plot area | X zoom | no change to the graph |
| `Ctrl+Up` in plot area | — | X zoom |
| right-drag in plot area / left of Y axis | X / Y range zoom | — |
| Ctrl+right-drag in plot area / left of Y axis | — | X / Y range zoom |

Repro script (Xvfb + xdotool, reads the graph attributes back through a small Tcl driver) and its full output:
https://github.com/tatzelbrumm/ihp-sg13g2-io/tree/sudel_buecher/sudelbuecher/issue_drafts/xschem_graph_ctrl_key

So xschem behaves as `graph_use_ctrl_key` is documented to. What's missing is any way for a user to find out that
the mode is on.

## Suggestions

Any one of these would have avoided the confusion:

1. An **Options** (or Waves) menu checkbutton bound to `graph_use_ctrl_key`, and one for `graph_select_to_zoom`. In
   3.4.8RC `xschem.tcl` only declares and defaults the variable (`set_ne graph_use_ctrl_key 0`); no menu entry
   refers to it.
2. A one-time status-bar hint when a graph key arrives without Ctrl while the pointer is inside a graph and the mode
   is on, e.g. "graph commands need Ctrl (graph_use_ctrl_key = 1)".
3. In `doc/xschem_man/graphs.html`, a short note at the head of the command list ("if your installation sets
   `graph_use_ctrl_key`, prefix every key and mouse command below with Ctrl"). Today the caveat comes before the
   list and is easy to miss.
