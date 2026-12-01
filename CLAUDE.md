# Number Our Days — instructions for Claude

A Godot 4.7 daily-shift decision game, built mostly by unattended agent runs. Read docs/AUTOMATION.md before changing anything; it is binding. Design source of truth: docs/DESIGN.md. Work queue: docs/BACKLOG.md.

- `main` is owner-only. Work on `auto/...` branches, merge to `dev` only when tools/test.sh is green.
- Game rules live in scripts/sim (pure, deterministic, seeded). Content lives in data/*.json. UI lives in scripts/ui and is built in code.
- Tests: `GODOT=<path> tools/test.sh` must end "N passed, 0 failed". Never weaken a test.
- WALL-E and Evangelion are mood references only: never use or mention their names, characters, designs or lines.
- The team lives in .claude/agents/. Every agent consults the others before recommending a change; the streamliner applies the 80/20 rule and must get sign-off as described in its file.
- Commit messages end with: Co-Authored-By: Claude <noreply@anthropic.com>
