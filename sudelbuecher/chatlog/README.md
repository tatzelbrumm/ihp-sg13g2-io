<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# Chatlog index

One link and one sentence per log. Rules and tools: `CLAUDE.md` at the root of this branch.

- [2026-11-27 Opus 5.5, sg13g2 environment prompt, ESD models, xschem graph keys, IO pads on 2026.11, Xyce](2026-11-27_opus_sg13g2_esd_models_xschem_graphs_io_schematics.md):
  what a prompt for an sg13g2 cloud environment needs, where the ESD-relevant models of the sg13g2 IO pads are, why
  the xschem graph keys need Ctrl in IIC-OSIC-TOOLS 2026.10 (issue drafts), the pad port-order mismatch, adapting the
  ESD testbenches to IHP's pad schematics of 2026.11, Xyce built from source, and why ngspice and Xyce disagree on the
  pad voltage (IHP's model cards). Built from the raw transcript up to 2026-11-28; rebuild it to extend it.
  Check: 71 of 71 messages and replies present verbatim. 5 of 9853 reasoning windows also occur in the log, all inside
  two phrases that are themselves in the log as visible text: "IHP now ships its own xschem schematics" (a reply) and
  "…resistances in a copy of the ngspice card" (a tool-call description). The reasoning used the same wording; no
  reasoning text is in the log.
