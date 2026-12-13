---
name: agent-habit-proof
description: "Turn fails unless ast-grep or CGC ran."
version: 0.1.0
author: Mohsen Esmaeili (m-esm), Hermes Agent
license: MIT
platforms: [linux, macos]
metadata:
  hermes:
    tags: [habit, ast-grep, CGC]
---

# agent-habit-proof

In-turn gate. A tool that exists but does not appear in the transcript was not used.
This is not a retro (that is the improve-agents cron). This is not do-it-properly
(that names the bar). This fails the turn when the search never ran.

## When to Use

Load on any repo task, rename, find-usages, or review.

Don't use for: one-shot questions, live Telegram/UI steering, commits you must
do as supervisor, logs/transcripts/markdown prose (`rg` is correct there).

## Procedure

1. **Pick the lane.** Code look-up → `ast-grep`. Callers/blast radius →
   `cgc-ctx.py` or an explicit CGC skip. Say the skip in the reply if the lane does not apply.
2. **Run it.** `ast-grep run -p '…' --lang <lang> <path>`. Or
   `python3 $HOME/.claude/scripts/cgc-ctx.py <Symbol>`.
   No-match on ast-grep is exit 1 and counts as a run. Do not fall back to `rg`
   on source.
3. **Check the transcript before you claim done.** The command (or the skip
   sentence) is in this turn. If it is missing, run it now. Do not describe
   what you would have searched.

## Pitfalls

- Installing the binary is not a run.
- `search_files` on `.py`/`.ts`/`.go` is a miss even if it found the string.
- A CGC index from yesterday is not a pack for this symbol.
- improve-agents reviews last night. It does not excuse this turn.

## Verification

The first code-search command in the transcript is `ast-grep`, or the reply
names a CGC pack/skip. Otherwise
the turn is not done.
