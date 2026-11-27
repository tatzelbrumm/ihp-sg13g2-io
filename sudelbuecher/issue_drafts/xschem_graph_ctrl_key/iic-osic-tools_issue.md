<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
Draft for https://github.com/iic-jku/IIC-OSIC-TOOLS/issues, not posted. Strip this comment before posting.
-->
# xschem graphs: the Ctrl requirement set in 2026.10 is invisible in the GUI, and the "Options menu toggle" that `install.sh` refers to doesn't exist

## Summary

Since 2026.10, `_build/images/xschem/scripts/install.sh` appends `set graph_use_ctrl_key 1` (via
`postinit_commands`) to xschem's system-wide `xschemrc`. `RELEASE_NOTES.md` lists the change. But inside the
container nothing shows it:

- The xschem manual shipped in the image (`/foss/tools/xschem/share/doc/xschem/xschem_man/graphs.html`) lists the
  graph commands without Ctrl (`f`, arrow keys, right-drag, left-drag). In 2026.10 those keys and drags leave the
  graph untouched and silently run the schematic commands instead.
- The comment in `install.sh` says "the Options menu toggle still works for anyone who wants the default behavior
  back". xschem `d76e6cc7` (the 2026.10 pin) has no such toggle. `graph_use_ctrl_key` appears in `src/xschem.tcl`
  only in the variable list and in its default (`set_ne graph_use_ctrl_key 0`, line 11914), and is read in
  `src/callback.c`. No menu entry refers to it.

A user who follows the xschem manual concludes that graph zooming is broken. That happened to me with the
ESD testbenches of an sg13g2 IO-pad project, whose graphs come with fixed Y ranges.

## Version

IIC-OSIC-TOOLS 2026.10 (`68d3f07e`), xschem `d76e6cc74fdfa5de573a8ba14124ef00c611a9b6` (3.4.8RC).

## Measured

I ran xschem under Xvfb and drove it with xdotool, reading the graph's `x1/x2/y1/y2` back after every gesture.
The system-wide `xschemrc` had the three blocks that `install.sh` appends, copied verbatim:

| gesture in the graph | 2026.10 as shipped | with the user line below |
|---|---|---|
| `f`, plot area / left of Y axis | no change to the graph | X / Y fit to data |
| `Up`, plot area | no change to the graph | X zoom |
| `Ctrl+f`, `Ctrl+Up`, Ctrl+right-drag | work | work |

Repro script and full output:
https://github.com/tatzelbrumm/ihp-sg13g2-io/tree/sudel_buecher/sudelbuecher/issue_drafts/xschem_graph_ctrl_key
(`./repro.sh stock` shows `graph_use_ctrl_key=1` inside the 2026.10 container; `./repro.sh userfix` shows the line
below restoring 0.)

The default can be restored per project or per user, after the system file's `postinit_commands` has run. A
plain `set` doesn't work for this:

```
append postinit_commands { set graph_use_ctrl_key 0 }
```

## Suggestions

1. Fix the comment in `install.sh`: there's no Options-menu toggle in this xschem. Point to the
   `postinit_commands` line above instead.
2. Document the Ctrl requirement where users look while working, not only in the release notes: the xschem section
   of the README/user guide, and possibly a one-line `puts` at xschem startup ("graph commands need Ctrl:
   graph_use_ctrl_key = 1, set by IIC-OSIC-TOOLS").
3. Optionally, ask xschem upstream for a menu checkbutton for `graph_use_ctrl_key` (a draft for that is next to
   this one at the link above). Then the toggle the comment promises would exist.
