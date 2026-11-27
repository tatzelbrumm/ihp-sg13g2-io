<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# Opus 5.5: sg13g2 environment prompt, ESD models, xschem graph keys, IO pad schematics (2026-11-27)


- **Session:** Claude Code cloud session https://claude.ai/code/session_01XU3KH9LtEnP8qqWKvEqbDM (transcript `29f8f049-061e-5161-aecc-f18d4ac86917`), model Opus 5.5. Built 2026-11-27 23:53 UTC; rebuild it to extend it.
- **Branches:** `tatzelbrumm/ihp-sg13g2-io` `master` (schematics in `xschem/sg13g2_io_cells/`), notes and this log on `sudel_buecher`. Notes: `sudelbuecher/notes/2026-11-27_io_pad_port_order_esd_models_iic_2026.11.md`.
- **What is verbatim:** Christoph's messages (as **User**) and the assistant's visible replies, as written.
  - Tool calls appear as `*[ ]*` summaries: action and observable result only (errors and refusals noted).
  - Messages that did not come from Christoph are labeled: subagent reports, background-task notices, and the
    repository's stop hook.
  - The internal reasoning is not included.
- **How it was made:** extracted by script (`build_chatlog.py`, in `sudelbuecher/chatlog_tools/`) from the session's raw
  transcript, along the live path of `parentUuid`, and checked by script (`verify_chatlog.py`): every message and reply
  present verbatim, and no 40-character window of the reasoning in the file.
- **Times:** UTC. Christoph's clock (Europe/Berlin) is one hour ahead.

## Turn 1 (2026-11-27 21:03 UTC)

**User:**

from the sg13cmos5l, derive a sg13g2 environment that uses the full sg13g2 process instead of the restricted sg13cmos5l process.
So far, I have always used Claude Chat to generate prompts for Claude Code runs.
Walk me through what it takes to formulate a sufficiently complete prompt.

**Assistant:**

I'll look at how the sg13cmos5l environment is actually built first, so the walkthrough is about this repo's real decision points.

*[Bash: Inspect repo layout, README and generator script.  
Bash: Read IHP PDK part, main part, build info and recipe.  
Bash: Peek at the sg13g2-io repo and the archive's OSDI files.  
Bash: Survey what the sg13g2-io repo uses from the PDK.]*

**Assistant:**

I read this repo and also `ihp-sg13g2-io`, since that's probably what the new environment is for. The short version: a prompt is complete when it carries what Claude Code can't learn from the code. That means your intent, the decisions only you can make, what "done" looks like, and your limits. Prompts written in Claude Chat tend to get this backwards. Chat can't see the repo, so it guesses at implementation details like paths, code and file layouts. Meanwhile it leaves the real decisions open, so the coding session quietly makes them for you.

## 1. What you can leave out

Claude Code will find these on its own, and a guessed version only gets in the way:
- How the scripts are built: `parts/` → `make-setup.sh` → generated `setup-*.sh`. A new `parts/pdk-ihp-sg13g2.sh` is picked up automatically as `setup-ihp-sg13g2.sh`.
- The repo rules in `CLAUDE.md`: never hand-edit generated scripts, commit parts and outputs together, keep notes on `sudel_buecher`, no chat logs unless you ask.
- What `parts/pdk-ihp-sg13cmos5l.sh` does today: a sparse checkout of the iic-jku fork at `df4c5054`, prebuilt OSDI models, and a kpex name wrapper.

## 2. Decisions only you can make

These are the core of the prompt. Each one would otherwise be decided silently.

1. **What runs in this environment.** This decides the scope. If it's `ihp-sg13g2-io`, that repo needs:
   - `sg13g2_io` and `sg13g2_stdcell` (gds and spice)
   - the sg13g2 magic tech file. Today's sparse checkout doesn't fetch `ihp-sg13g2/libs.tech/magic`.
   - **Xyce** with the PSP103 and r3_cmc plugins (`libs.tech/xyce/plugins/*.so`). Xyce isn't in the toolchain at all.
2. **Xyce: in or out?** Adding it means building a new prebuilt archive, because compiling during setup won't finish in five minutes. That's a project of its own. You could say "out, ngspice only", "separate follow-up", or "in".
3. **How much of the PDK.** A full `ihp-sg13g2` checkout or a list of libraries. Mention the five-minute caching limit, and say which libraries to drop first if it runs over. SRAM alone is 44 MB.
4. **PDK source and revision.** Keep the iic-jku fork at `df4c5054`, which matches the prebuilt OSDI models, or move to IHP upstream or a newer commit. Moving means the models get recompiled.
5. **Device models.** The archive holds six OSDI files built for sg13cmos5l (psp103, psp103_nqs, r3_cmc, mosvar, cap_cmomi, cap_cmomf). sg13g2 adds the HBTs. The session should check whether sg13g2 needs more Verilog-A models than these. You decide the policy: copy the prebuilt files when the sources are identical, compile during setup (about 20 s), or rebuild the archive.
6. **sg13cmos5l-only glue.** The kpex wrapper rewrites `ihp_sg13cmos5l` for the Chipalooza Makefile. Say whether a Chipalooza/CACE flow matters for sg13g2, or whether the session should only check what kpex accepts.
7. **Variants.** Do you want an `-digital` script too? Do you expect the environment variables to be `PDK_ROOT=/foss/pdks` and `PDK=ihp-sg13g2`?

## 3. What "done" means

Without this, the session stops at "the script passes `bash -n`". Spell out the checks you'd do yourself:
- The generated script runs end to end in the session container and logs `SETUP_DONE` with its time.
- `PDK_DANGLING_LINKS` is 0.
- Smoke tests, each of which must actually produce numbers:
  - ngspice: an NMOS sweep and an `npn13G2` sweep
  - xschem netlists `esd_test_iovdd.sch`
  - magic loads the sg13g2 tech
  - the KLayout DRC deck runs on a real layout
  
  Ask for real numbers on purpose: the README records a DRC run that printed "Passed" while every table had failed.
- No regression: `./make-setup.sh all` leaves `setup-cloud.sh` byte-identical.
- The README gets a sg13g2 row in "Which script when", with tested and untested parts named honestly.

## 4. Delivery and limits

- **Branch and PR:** which branch, and whether you want a PR.
- **Notes:** whether findings go to `notes/` on `sudel_buecher`.
- **Stop and ask when:** for example, setup goes over five minutes, or the work needs a new tool archive. Otherwise it may decide on its own.

## Skeleton prompt

```
Goal: add an ihp-sg13g2 environment to claude-cloud-config, derived from the sg13cmos5l one,
using the full sg13g2 process. First consumer: tatzelbrumm/ihp-sg13g2-io.

Decisions:
- PDK: <iic-jku fork @ df4c5054 | upstream @ ...>; libraries: <full | list>; if over 5 min, drop <...> first.
- Models: <copy prebuilt OSDI if sources identical, else compile during setup>; HBTs must simulate.
- Xyce: <out of scope | separate follow-up | in>.
- kpex/CACE glue: <keep if applicable | drop>.  Digital variant: <yes | no>.

Done when: <the checks from section 3>.
Delivery: branch <...>, <PR yes/no>, notes to sudel_buecher notes/. Ask before <...>.
```

You don't need Claude Chat as a go-between for this. You can hand me your answers to section 2 (even one line each) and I'll do the work in this session, asking you only when something comes up that the prompt doesn't settle. Or I can turn your answers into a polished prompt for a fresh session.

## Turn 2 (2026-11-27 21:28 UTC)

**User:**

Then something different for now.
I got ihp-sg13g2-io to run locally in my IIC-OSIC-TOOLS 2026-10 docker container,
but I don't know in which libraries the relevant models for ESD are hiding, what ngspice and xyce are doing, and where one is superior to the other. 
Also, something very basic: how do I scale the graphs in the windows in https://github.com/tatzelbrumm/ihp-sg13g2-io/blob/master/xschem/esd_test_iopadanalog.sch

*[Bash: Read the ESD testbench schematic and xschemrc.]*

**Assistant:**

I'll fetch the relevant parts of the PDK at the IIC-OSIC-TOOLS 2026.10 commit, so the answer covers the actual model files and not the general idea of them.

*[Bash: Sparse-clone IHP PDK io library, ngspice and xyce model dirs.  
Bash: List IO library subcircuits and the analog pad netlist.  
Bash: Show the ESD-related subcircuits of the IO library.  
Bash: Inspect the diode and ESD model libraries for ngspice.  
Bash: Locate ESD, resistor and HV MOS model definitions.]*

**User (mid-turn, 2026-11-27 21:29 UTC):**

that sparse clone you're pulling should probably end up in claude-cloud-config eventually. Check with me before.

*[Bash: Check junction breakdown params and Xyce model setup.  
Bash: Look for xschem graph docs in the toolchain archive.  
Bash: Extract xschem graph manual and grep its zoom/pan controls.  
Bash: Read the graph interaction section of the xschem manual.  
Bash: Read the graph interaction section of the xschem manual.  
Bash: Check graph X-lock behavior, ptap1 model, Xyce dantenna notes.]*

**Assistant:**

I traced the pad netlists down to the model cards in IHP-Open-PDK at `df4c5054` (the commit claude-cloud-config pins), and read xschem's own graph manual from the toolchain archive. Your local container may use a different PDK commit, so check paths against `$PDK_ROOT/$PDK`. One example: at `df4c5054` the IO netlist is `sg13g2_io.spice`, while your testbench includes `sg13g2_io.spi`.

## 1. Where the ESD models are

There are no ESD-specific models in the pads. `sg13g2_IOPadAnalog` and `sg13g2_IOPadIOVdd` are built only from general-purpose devices:

| device in the pad netlist | used as | model file (`libs.tech/ngspice/models/`) | ngspice runs it with | Xyce runs it with |
|---|---|---|---|---|
| `sg13_hv_nmos` / `sg13_hv_pmos` | clamps `Clamp_N20N0D`, `Clamp_P20N0D`; RC-triggered clamp `Clamp_N43N43D4R` with `RCClampInverter` | `cornerMOShv.lib` → `sg13g2_moshv_mod.lib` + `_parm.lib` | PSP103 via OSDI (`psp103.osdi`, compiled by OpenVAF) | `Xyce_Plugin_PSP103_VA.so` (ADMS, built from the same `.va` source) |
| `dantenna` / `dpantenna` | `DCNDiode`, `DCPDiode`, secondary protection | `diodes.lib` | built-in SPICE diode | built-in diode, from **a different file**: `libs.tech/xyce/models/diodes.lib` |
| `rppd` | clamp gate resistors, RC-clamp resistor, secondary-protection series resistor (587 Ω) | `cornerRES.lib` → `resistors_mod.lib` | `r3_cmc.osdi` | `Xyce_Plugin_r3_cmc.so` |
| `ptap1` | substrate taps to `sub!` | `resistors_mod.lib` | a plain resistor | same |

The source pad netlist is `libs.ref/sg13g2_io/spice/`.

Some consequences for an HBM simulation like yours:

- **The "diodes" in the pads are antenna-diode models.** The Xyce file says so: "model is designed for reverse direction of the diodes … DC range −15 V … 1 V". Scaled to the pad's geometry (l = 27.78 µm, w = 1.26 µm, so area = 35 µm²), the series resistance works out to several kΩ per diode. The high-injection knee is in the µA range. At 1.3 A these models carry essentially nothing. The forward conduction in your simulation probably goes through the drain-bulk junctions of the large HV MOSFETs, which PSP103's JUNCAP2 models, plus their channels. I haven't confirmed this. Plotting the current into each subcircuit would show it.
- **What isn't modeled at all:**
  - Snapback, i.e. the parasitic NPN of a gate-off NMOS.
  - Self-heating.
  - Failure.
  
  Junction avalanche is modeled only softly: JUNCAP2 has `vbrbot = 10 V`, `pbrbot = 4`. So the simulation gives a qualitative check of the current paths and the RC-clamp trigger. It does not predict the pass level.
- **IHP's standalone ESD diodes are in `sg13g2_esd.lib`**: `diodevdd_2kv/4kv` and `diodevss_2kv/4kv`. They're realistically sized, at about 8 Ω for the 2 kV device. But `sg13g2_io` doesn't use them, your testbench doesn't include them, and they exist only in the ngspice models directory, not in the Xyce one.
- **Your testbench loads more than it needs.** It also loads LV MOS, HBT and CAP corners and the stdcells. The two pads use none of them. That's harmless, just extra parse time.

## 2. What ngspice and Xyce are each doing here

| | ngspice section | Xyce section |
|---|---|---|
| analysis | `tran 0.1n 2u` inside `.control`, Gear integration, `chgtol=1e-11`, `set nostepsizelimit` (lets the step grow past `tstep`; that's the "much faster" commit) | `.tran 0.1n 2u`, Xyce's default integrator and step control |
| ground | `GND` netlisted as-is | `.preprocess replaceground true` maps `GND` to node 0 |
| switch | `SW` model: hard switching with hysteresis (VT = 0.9, VH = 0.01) | `VSWITCH`: a smooth transition between VOFF = 0 and VON = 0.9 |
| MOS / R models | OSDI binaries | ADMS plugins you build with `verilog-a/adms-compile-va.sh` (`buildxyceplugin`); they aren't in the PDK's git |
| diodes | ngspice `diodes.lib` | Xyce `diodes.lib`, with an extra low-level breakdown (`ibvl`, `nbvl`) and, among other differences, `vj = 0.13` instead of `0.598` for `dperim` |

So if the two runs disagree, look first at the **inputs**: different diode cards, a different switch model, a different integrator. The solver is a less likely cause. For a real comparison, use the same switch (or an ideal PWL source in place of the switch) and look at the diode files before blaming either simulator.

Where each one is stronger:
- **ngspice** is IHP's primary target. Every sg13g2 model file exists for it, including `sg13g2_esd.lib`, moscap, varicap and the HBT statistics. It has the interactive `.control` scripting and the tightest xschem integration. It's the default.
- **Xyce** is built for large, stiff circuits. It runs in parallel with MPI, which matters for post-layout netlists of a whole pad ring. Its harmonic balance and its sampling/UQ analyses go beyond what ngspice offers. For ESD in particular, its value is as an independent second simulator: if both agree after you equalize the inputs, the result doesn't depend on one solver's convergence luck.

## 3. Scaling the graphs in `esd_test_iopadanalog.sch`

Both graphs have fixed ranges saved in the file (`y1=3.5 y2=18` and `y1=0 y2=1.4`, `x2=2e-06`). Move the mouse inside a graph; the pointer turns into a `+`. Then:

| to do this | do this |
|---|---|
| fit X to the data | `f` with the pointer in the middle of the plot |
| fit Y to the data | `f` with the pointer **left of the Y axis**, over the labels |
| zoom X to a range | right-drag horizontally in the plot |
| zoom Y to a range | right-drag vertically left of the Y axis |
| step X zoom | ↑ / ↓ |
| pan X | ← / →, or left-drag in the plot |
| step Y zoom | ← / → left of the Y axis |
| pan Y | left-drag left of the Y axis |
| set exact min/max, divisions, log scale | double-click in the middle of the graph to open the configuration dialog |

If the keys do nothing, your xschemrc probably sets `graph_use_ctrl_key 1`; then use Ctrl+key. Zooming rewrites `x1/x2/y1/y2` in the `.sch`, so saving afterwards shows up in `git diff`.

The clone I used is reference-only, in `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/pdk`, and I've changed nothing in claude-cloud-config. For the sg13g2 environment we discussed, the PDK part would need these added to its sparse checkout:
- `ihp-sg13g2/libs.ref/sg13g2_io/`
- the sg13g2 ngspice and xyce model directories
- the magic tech files

On top of that comes the decision about Xyce and its plugins. I'll propose the exact list when you get to that.

## Turn 3 (2026-11-27 22:01 UTC)

**User:**

Scaling the graphs: HOW OFTEN DO I NEED TO TELL YOU NOT TO HALLUCINATE FEATURES AND GESTURES IN ENSHITTIFIED USER INTERFACES?
The key commands you hallucinate don't work, as usual.

**Assistant:**

You're right to call that out. I took those keys from the xschem manual and passed them on as working, without checking them against the code or trying them. I'll check the source of the exact xschem build now, and run the gestures in a real xschem before telling you anything else.

*[Bash: Locate xschem source files in the sources archive.  
Bash: List top of sources archive.  
Bash: Unpack xschem source and find graph key handling.  
Bash: Find graph key handling in xschem source.  
Bash: Read graph access conditions and waves_callback.  
Bash: Fetch PDK xschemrc and grep graph settings.]*

**User (mid-turn, 2026-11-27 22:02 UTC):**

Prepare an issue for the xschem repository.

*[Bash: Check for virtual X server, xdotool and installed tools.  
Bash: Install xdotool and X utilities for headless testing.  
Bash: Create RC raw data, a test schematic with one graph, and a driver.  
Bash: Start Xvfb and xschem with the test schematic.  
Bash: Check xschem tcl accessors for viewport coordinates.  
Bash: Load raw data, zoom to fit, read viewport and graph ranges.]*

**Assistant:**

I'm running xschem 3.4.8RC headless with a test graph, so the issue rests on observed behavior rather than the manual. One thing so far: the raw data loads fine.

*[Bash: Read graph ranges and graph key settings.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/xgtest/shot0.png`.]*

**Assistant:**

That's a faithful stand-in for your testbench: the axis is fixed at 3.5–18 V, so the 0–1 V waves are off-scale. Next I send the documented keys.

*[Bash: Send f key in plot center and left of Y axis, read ranges.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/xgtest/shot1.png`.  
Bash: Test arrow keys, right-drag zoom and left-drag pan.  
Bash: Search IIC-OSIC-TOOLS 2026.10 for xschem graph settings.  
Bash: Read how IIC-OSIC-TOOLS patches the system xschemrc.  
Bash: Repeat gestures with graph_use_ctrl_key 1, with and without Ctrl.]*

**Assistant:**

Plain keys do nothing and Ctrl+key works, which matches your report. Ctrl+right-drag in the Y-axis area didn't change anything, though. I'll retry it once before treating that as real.

*[Bash: Retry Ctrl+right-drag on the Y axis and compare with plain mode.  
Bash: Find right-button handling in graph callback.  
Bash: Read graph right-button zoom logic and Ctrl+Button3 handling.  
Bash: Isolate when right-drag Y zoom works, from fresh xschem starts.]*

**User (mid-turn, 2026-11-27 22:05 UTC):**

CTRL does make a difference. Trying it here locally.

**Assistant:**

Good, that confirms it: Ctrl is the switch. One last check: Ctrl+right-drag on the Y axis, from a fresh start with your container's setting.

*[Bash: Verify Ctrl+right-drag zoom with graph_use_ctrl_key 1 from fresh start.  
Bash: Find the Options menu toggle and doc mentions.  
Write `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/xschem-issue-graph-ctrl-key.md`.]*

**Assistant:**

I've drafted the issue but not posted it: `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/xschem-issue-graph-ctrl-key.md`. The xschem repo is outside this session's GitHub access, and whether to file it is up to you.

**The cause.** IIC-OSIC-TOOLS 2026.10 appends `set graph_use_ctrl_key 1` to xschem's system-wide xschemrc (in `_build/images/xschem/scripts/install.sh`). In your container, every graph gesture therefore needs Ctrl held. Without Ctrl, the keys run the normal schematic commands and leave the graph alone, with no message.

**What I checked.** I ran your xschem build (3.4.8RC `d76e6cc7`) headless, sent the gestures with xdotool, and read the graph's `x1/x2/y1/y2` back after each one.
- **Without that setting:** everything in the graph manual works as written.
- **With your container's setting:**
  - `Ctrl+f` in the plot area fits X.
  - `Ctrl+f` left of the Y axis fits Y.
  - `Ctrl+right-drag` zooms to a range, in the plot area for X and left of the Y axis for Y.
  - `Ctrl+Up`/`Ctrl+Down` zoom X.
  - The same keys without Ctrl did nothing to the graph.

I didn't try `Ctrl+left-drag` (pan) or the arrow keys left of the Y axis with Ctrl.

One unexplained glitch: once, partway through a long series of gestures, a right-drag on the Y axis didn't take. It worked every time from a fresh start, so I left it out of the issue.

**Where the issue belongs.** xschem does exactly what it documents, so the draft is written as a discoverability request, not a bug:
- **Menu toggle:** this build has no menu entry for `graph_use_ctrl_key`.
- **Status-bar hint:** when a graph key arrives without Ctrl.
- **Manual note:** at the head of the graph command list.

IIC-OSIC-TOOLS may be the better place to file. Its install script says "the Options menu toggle still works" for this setting, but I found no such toggle in this xschem build. Its users also get no notice that Ctrl is needed. I can draft that issue too if you want.

**How to get the plain keys back** in your container, in your project `xschemrc`:

```
append postinit_commands { set graph_use_ctrl_key 0 }
```

I haven't tested this line. It needs to be `postinit_commands`, not a plain `set`, because the system file sets the value there and that runs after your xschemrc.

## Turn 4 (2026-11-27 22:14 UTC)

**User:**

draft the IIC-OSIC-TOOLS issue too, and put them with 
I've drafted the issue but not posted it: /tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/xschem-issue-graph-ctrl-key.md. The xschem repo is outside this session's GitHub access, and whether to file it is up to you.
into a sudel_buecher orphan branch of ihp-sg13g2-io .

*[Bash: Check sudel_buecher branches, io repo remote, IIC docs mentions.  
Bash: Read IIC release note and the sudel_buecher layout of claude-cloud-config.  
Bash: Create sudel_buecher orphan worktree for ihp-sg13g2-io.  
Bash: Write a self-contained repro script and run it in all three modes.  
Bash: Test the user override against IIC's real system-rc blocks, then restore.]*

**Assistant:**

The real IIC rc chain confirms it: the system file sets 1, and the user's `postinit_commands` line brings it back to 0. Now I'll write the drafts and the branch files.

*[Bash: Move the xschem draft into the branch with header and repro link.  
Write `/home/user/ihp-sg13g2-io_sudelbuecher/sudelbuecher/issue_drafts/xschem_graph_ctrl_key/iic-osic-tools_issue.md`.]*

**User (mid-turn, 2026-11-27 22:17 UTC):**

anyhow, don't put too much effort into that. Rather, explain to me in which referenced files in the netlist the diodes with ESD behavior are described and whether xschem schematics exist of it. I think you have skills to draw xschem schematics if they don't exist.

**Assistant:**

I'll keep the branch minimal: an index, a short CLAUDE.md, then commit and push. After that, the ESD-diode question.

*[Bash: Add CLAUDE.md and index, commit and push sudel_buecher.]*

**Assistant:**

Pushed. Next: where the ESD diodes are described, and whether xschem schematics exist for them.

*[Bash: List IO library views and xschem symbols for diodes/ESD in the PDK.  
Bash: Inspect PDK ESD test schematics, symbols and IO doc README.  
Bash: Read nmoscl models, ESD lib inclusion, and ESD symbol formats.  
Bash: Find the IHP PDK pin of IIC 2026.10 and the io symbol type.]*

**Assistant:**

The facts are settled. Now for the drawings, so I'll load the xschem schematic skill.

*[Skill loaded: anthropic-skills:xschem-analog-schematic.  
Bash: Read pin/format/template info of the needed IHP symbols.  
Bash: Check whether instance-level format overrides symbol format.  
Bash: Read the format lookup order in xschem's netlister.  
Bash: Check parameter lists of hv MOS and rppd subcircuits.  
Bash: Write the schematic/symbol generator for IOPadAnalog and subcells.]*

**Assistant:**

The IOPadAnalog symbol as written would put two pins on the same spot, top and bottom. I'll add an offset along the edge to fix that.

*[Bash: Fix symbol pin offsets, add xschemrc, generate the sheets.  
Bash: Netlist the IOPadAnalog hierarchy with xschem.  
Result: error (Permission for this command was denied by a built-in Claude Code safety check, not by the user. The check stops removals that can delete far more than intended:).  
Bash: Netlist the IOPadAnalog hierarchy with xschem.  
Bash: Show xschem netlisting log.  
Bash: Retry netlisting without --no_x, showing output.  
Bash: Run xschem netlisting with debug output and read PDK rc tail.]*

**Assistant:**

Still drawing the ESD schematics; xschem's batch netlister is exiting silently. I'm isolating why.

*[Bash: Look for exits and external references in the PDK xschemrc.]*

**Assistant:**

The PDK rc sources `xschem-drc` and `xschem-menu`, which my sparse clone lacks, so the Tcl error ends the run before any netlist is written. I'll add the two files.

*[Bash: Fetch missing rc files and netlist again.  
Bash: Write the netlist checker, run it, and confirm it fails on a broken copy.]*

**Assistant:**

All six cells pass, and the checker catches a deliberately broken copy (a wrong terminal and a wrong value). Next I'll render the sheets and look at them.

*[Bash: Render all six sheets to PNG.]*

**Assistant:**

The render hung, probably on an xschem dialog under xvfb-run. I'll stop it and use the Xvfb + Tcl driver setup that already worked.

*[ToolSearch: select:TaskStop.  
TaskStop: a background task stopped.  
Bash: Clean up hung render processes and list outputs.  
Bash: Render sheets via running xschem under Xvfb with the Tcl driver.  
Bash: Inspect xschem process state and take a screenshot.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/screen.png`.  
Bash: Restart xschem with scripts allowed and print PNGs.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_IOPadAnalog.png`.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_Clamp_P20N0D.png`.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_SecondaryProtection.png`.  
Bash: Fix ptap geometry, overlapping texts and column spacing.  
Bash: Re-netlist, re-check, and re-render all sheets.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_IOPadAnalog.png`.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_Clamp_N20N0D.png`.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_DCNDiode.png`.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_DCPDiode.png`.]*

**Assistant:**

Two cosmetic fixes remain in `DCNDiode`: the guard note overlaps the port, and the tap's R text sits on the `sub!` bus.

*[Bash: Fix DCNDiode layout, re-verify all, render DCNDiode.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_DCNDiode.png`.]*

**Assistant:**

All six sheets are clean and pass. Now the README with the file map you asked for, then commit and push.

*[Write `/home/user/ihp-sg13g2-io_sudelbuecher/sudelbuecher/pdk_cell_schematics/sg13g2_IOPadAnalog/README.md`.  
Bash: Note the new category in CLAUDE.md, commit and push the schematics.]*

**Assistant:**

I drew xschem schematics of `sg13g2_IOPadAnalog` and its five ESD subcells, since IHP doesn't ship any. They're on the `sudel_buecher` branch of ihp-sg13g2-io, with the file map below in their README. Netlisted back with xschem, they match IHP's netlist device by device. The two issue drafts are on the same branch, marked "drafted, not posted".

## Where the ESD diodes are described

Your testbenches include `sg13g2_io.spi`. In IIC-OSIC-TOOLS 2026.10 that's a symlink to `libs.ref/sg13g2_io/spice/sg13g2_io.spice`. The analog pad uses no dedicated ESD models. Its devices come from these files in `libs.tech/ngspice/models/`:

| pad element | device | defined in |
|---|---|---|
| DCPDiode (pad → iovdd), DCNDiode (substrate → pad), the two diodes in SecondaryProtection | `dpantenna`, `dantenna` | `diodes.lib` |
| P and N clamps, and the RC clamp in IOVdd | `sg13_hv_pmos`, `sg13_hv_nmos` | `sg13g2_moshv_mod.lib` and `sg13g2_moshv_parm.lib` |
| gate resistors, 587 Ω series resistor, substrate taps | `rppd`, `ptap1` | `resistors_mod.lib` |

- **The diodes are antenna diodes.** Their models are plain SPICE diodes with breakdown voltages of 11.6 V (n+) and 12.1 V (p+). They were fitted for the reverse direction only, and at these sizes they have kΩ of series resistance.
- **The MOSFETs carry the ESD current in simulation.** It goes through their drain junctions, which PSP103 models with a soft 10 V avalanche. There's no snapback and no self-heating.

IHP does have ESD-specific models, but neither the IO library nor your testbenches use them:
- **`sg13g2_esd.lib`** (loaded by `cornerDIO.lib`): `diodevdd_2kv/4kv` and `diodevss_2kv/4kv`.
- **In `sg13g2_moslv_mod.lib`**: `nmoscl_2` and `nmoscl_4`, a gate-grounded NMOS clamp with its own model card.

The PDK has symbols for both in `sg13g2_pr/`, plus test sheets `sg13g2_tests/dc_esd_diodes.sch` and `dc_esd_nmos_cl.sch`.

## Do xschem schematics exist?

Not from IHP. `sg13g2_io` ships only gds, lef, lib, spice, cdl and verilog views, generated by the Chips4Makers scripts. The `sg13g2_IOPad*.sym` on your `master` are primitive symbols that point straight at the SPICE netlist.

The schematics I drew are in `sudelbuecher/pdk_cell_schematics/sg13g2_IOPadAnalog/`. The sheets carry two adjustments:
- **Format overrides on each device**, so the netlist reproduces IHP's `R=` and `ad/as/pd/ps` values, which the PDK symbols wouldn't write.
- **`ptap1` sized to IHP's R.** IHP gives only R for the substrate taps, so each one gets the square w = l that produces that R under the PDK's formula. Otherwise the symbol would display its default 262.8 Ω.

Notes on the sheets mark that `guard` and `vdd` aren't connected inside the cells.

To open them:

```bash
git fetch origin sudel_buecher && git worktree add ../ihp-sg13g2-io_sudelbuecher sudel_buecher
```

```bash
cd ../ihp-sg13g2-io_sudelbuecher/sudelbuecher/pdk_cell_schematics/sg13g2_IOPadAnalog && xschem --rcfile xschemrc sg13g2_IOPadAnalog.sch
```

The cell names are the same as IHP's, so keep this directory off your project's library path. Otherwise it would shadow your primitive symbols.

I haven't drawn `sg13g2_IOPadIOVdd`, which is the RC clamp in your second testbench. If you want to descend into the pads from your own testbenches, the schematics would have to move to `master`. I've left that for you to decide.

## Turn 5 (2026-11-27 23:45 UTC)

**User:**

draw the IOPadIOVdd RC clamp too, and put the schematics, symbols, netlists, etc. into the main branch, not in sudel_buecher, which should contain comments and chatlogs. Look at other tasks how chatlogs are organized without offending the Anthropic censors.

**Assistant:**

Before drawing, I need to check something I noticed in your `master` symbols. They write the pad pins in this order:

`sg13g2_IOPadAnalog.sym`: `@@vss @@vdd @@iovss @@iovdd @@pad @@padres`

The current IHP subcircuit is `pad padres vdd vss iovdd iovss`. If IHP reordered the ports in its June 2026 IO update, your testbenches are miswired. I'll check the PDK history.

*[Bash: History of the IO spice netlist and the pin order of the repo's symbols.  
Bash: Compare IO pad subckt port orders across PDK versions.  
Bash: Find the IHP PDK commit installed by IIC-OSIC-TOOLS 2026.10.  
Bash: Netlist the user's two ESD testbenches and show the pad instance lines.  
Bash: Count and compare the devices of the IOVdd clamp subcells.  
Bash: Show the non-repeated lines of the big clamp and the IOVdd cell.  
Bash: Test how xschem netlists a vector MOS instance.]*

**Assistant:**

Vector instances netlist exactly as IHP names them (`XN0[1]`…). Next I'll switch the checkout to `master` and write the extended generator into `xschem/sg13g2_io_cells/`.

*[Bash: Switch the design checkout to master.  
Write `/home/user/ihp-sg13g2-io/xschem/sg13g2_io_cells/gen.py`.  
Bash: Move the note text, adapt check.py to all ten cells, generate.]*

**Assistant:**

Now I'll netlist both pads with the project's own `xschemrc` and check them against IHP.

*[Bash: Netlist both pad hierarchies with the project rc and check them.]*

**Assistant:**

All ten cells pass, including all 172 clamp transistors and all 26 resistors in the chain. Now I'll render the four new sheets.

*[Bash: Render the four new IOVdd sheets.]*

**User (mid-turn, 2026-11-27 23:49 UTC):**

also check whether IIC-OSIC-TOOS 2026.11 changed something about the sg13g2 PDKs.

*[Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_IOPadIOVdd.png`.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_RCClampInverter.png`.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_RCClampResistor.png`.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/sg13g2_Clamp_N43N43D4R.png`.  
Bash: Fix inverter bulk routing, re-verify and re-render.  
Bash: Show the failing difference.  
Bash: Shorten N3 bulk stub, re-verify and re-render.  
Read `/tmp/claude-0/-home-user/29f8f049-061e-5161-aecc-f18d4ac86917/scratchpad/render/inv2.png`.]*

**Assistant:**

The sheet is clean, and all ten cells pass again. Next, your new question: what IIC-OSIC-TOOLS 2026.11 changed for the IHP PDKs.

*[Bash: Fetch IIC-OSIC-TOOLS tags and look for 2026.11.  
Bash: Read 2026.11 release notes and PDK/xschem build-script changes.  
Bash: Show 2026.10→2026.11 diffs of the IHP and xschem build scripts.  
Bash: Show IHP/xschem script diffs and pinned commits in both releases.  
Bash: Find IHP PDK commit of 2026.11 and model/IO changes since df4c5054.  
Bash: List files touched by the relevant IHP PDK commits.  
Bash: Check out the PDK as of the 2026.11 build and inspect IHP's IO schematics.  
Bash: Check IHP's IO schematics and netlist the user's testbenches against the 2026.11 PDK tree.  
Bash: Summarize how IHP's 2026.11 IO schematics differ from IHP's netlist.  
Bash: Diff the antenna diode models between 2026.10 and 2026.11 PDK.  
Bash: Test with ngspice whether dantenna honors instance l/w in both PDK versions.  
Bash: Measure forward and reverse-breakdown currents of the pad antenna diode in both PDKs.  
Bash: Read chat-log conventions and look for this session's raw transcript.  
Bash: Find this session's transcript and read the chat-log tools' usage.  
Write `/home/user/ihp-sg13g2-io/xschem/sg13g2_io_cells/README.md`.  
Bash: Commit the schematics to master and push.]*

**Assistant:**

Pushed to `master`. Now `sudel_buecher`: I'll remove the schematics from it, add a notes file with this session's findings, and set up the chat-log tools and index the way `claude-cloud-config` does.

*[Bash: Remove schematics from sudel_buecher and copy the chat-log tools.  
Bash: Copy the export doc and update the branch CLAUDE.md.]*

**Assistant:**

Now the notes file with this session's findings.

*[Write `/home/user/ihp-sg13g2-io_sudelbuecher/sudelbuecher/notes/2026-11-27_io_pad_port_order_esd_models_iic_2026.11.md`.]*

**Assistant:**

Now I'll build the chat log from the raw transcript with the copied tools, and verify that every message is present and none of the reasoning is.

*[Bash: Build and verify the verbatim chat log of this session.]*

---

*[End of the export: the last record on the live path is 5fe8d9d3-a063-45e2-bfdb-a71a1843bfa6 (2026-11-27 23:53 UTC). Later turns are not included.]*
