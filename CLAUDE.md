<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# CLAUDE.md — `sudel_buecher` branch of `ihp-sg13g2-io`

Orphan branch (no history in common with `master`), checked out as a git worktree `../ihp-sg13g2-io_sudelbuecher`.
It holds the record around the design: notes, run logs, issue drafts. Design data (schematics, layouts) stays on
`master`. The same scheme as the `sudel_buecher` branch of `tatzelbrumm/claude-cloud-config`.

- `sudelbuecher/issue_drafts/<topic>/` — drafts of issues for other projects, with their repro material. Drafts are
  not posted; posting is the user's decision. `sudelbuecher/issue_drafts/README.md` lists each one and its status.
- `sudelbuecher/notes/` — summaries of findings, written by the assistant, never chat logs.
- `sudelbuecher/pdk_cell_schematics/<cell>/` — reference schematics of PDK cells that IHP ships without schematics,
  drawn from IHP's netlists and verified against them. Not design data of this project; they move to `master` only
  if the user wants to descend into them from the design.

Chat-log rule: never create a chat log unless the user explicitly asks; when asked, it is verbatim, built by script
from the session's raw transcript (tools on the `sudel_buecher` branch of `claude-cloud-config`), never retyped.

Setup: `git fetch origin sudel_buecher && git worktree add ../ihp-sg13g2-io_sudelbuecher sudel_buecher`.
