<!--
SPDX-FileCopyrightText: 2026 Christoph Maier
SPDX-License-Identifier: Apache-2.0
-->
# CLAUDE.md — `sudel_buecher` branch of `ihp-sg13g2-io`

Orphan branch (no history in common with `master`), checked out as a git worktree `../ihp-sg13g2-io_sudelbuecher`.
It holds the record around the design: notes, run logs, issue drafts. Design data (schematics, layouts) stays on
`master`. The same scheme as the `sudel_buecher` branch of `tatzelbrumm/claude-cloud-config`.

- `sudelbuecher/issue_drafts/<topic>/` — drafts of issues for other projects. Drafts are not posted; posting is the
  user's decision. `sudelbuecher/issue_drafts/README.md` lists each one and its status. Their repro material (scripts,
  schematics, netlists) lives on `master`, e.g. `xschem/tests/graph_ctrl_key_repro/`.
- `sudelbuecher/notes/` — summaries of findings and decisions, written by the assistant. **Not verbatim; never a chat
  log.**
- `sudelbuecher/chatlog/` — one verbatim chat log per session, `<date>_<model>_<topic>.md`, indexed in
  `sudelbuecher/chatlog/README.md` (one link and one sentence per log).
- `sudelbuecher/chatlog_tools/` — `build_chatlog.py`, `verify_chatlog.py` and `header.md`, copied unchanged from the
  `sudel_buecher` branch of `claude-cloud-config`.
- `sudelbuecher/verbatim_chatlog_recovery/verbatim-chatlog-export.md` — how to ask for a log without the request
  reading as a request for the reasoning (copied).

Schematics, symbols, netlists and scripts that run them go to `master`, never here. This branch holds comments:
notes, issue drafts and chat logs.

Chat-log rule: never create or append to a chat log unless the user explicitly asks. When asked, it is **verbatim,
never paraphrased**, extracted by script from the session's raw transcript (`~/.claude/projects/<project>/<id>.jsonl`)
with `build_chatlog.py`, and checked with `verify_chatlog.py`. User messages and the visible replies go in verbatim,
and tool calls as `*[ ]*` summaries. **The internal reasoning stays out**, and the check confirms that no 40-character
window of it is in the log. The raw transcript itself is never pushed, because it contains the reasoning. Copy it aside
first, since context compaction rewrites it. If there is no raw transcript, say so instead of reconstructing a log.

Setup: `git fetch origin sudel_buecher && git worktree add ../ihp-sg13g2-io_sudelbuecher sudel_buecher`.
