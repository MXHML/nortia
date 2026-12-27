# Agent instructions

- Before working on a host, read `hosts/<name>/facts.yaml`. The rules are in `docs/facts.md`.
- Never guess a fact. If a value is missing, ask or leave it out.
- If a fact looks wrong, report it. Do not change it without confirmation.
- Only update `core.verified` after every entry in the file has been checked.
- This repo is public. Never commit secrets or anything excluded by `docs/facts.md`.
