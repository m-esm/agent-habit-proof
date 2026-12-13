# agent-habit-proof

In-turn gate for Moshen's agents. If neither ast-grep nor a CGC pack
ran, and the reply names no skip, the turn is not done.

Not a retro. That is the improve-agents cron. Not a bar-namer. That is
[do-it-properly](https://github.com/m-esm/do-it-properly).

## Why

Installing a tool is not using it. This skill makes the transcript the proof.

## Install

```bash
git clone https://github.com/m-esm/agent-habit-proof.git \
  "$HOME/.claude/skills/agent-habit-proof"
ln -sfn "$HOME/.claude/skills/agent-habit-proof" \
  "$HOME/.hermes/skills/software-development/agent-habit-proof"
ln -sfn "$HOME/.claude/skills/agent-habit-proof" \
  "$HOME/.codex/skills/agent-habit-proof"
ln -sfn "$HOME/.claude/skills/agent-habit-proof" \
  "$HOME/.grok/skills/agent-habit-proof"
```

## Check

```bash
bash tests/check-contract.sh
```
