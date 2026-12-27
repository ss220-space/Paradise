# Agent setup

## Repository instructions and skills

- Read the root [`AGENTS.md`](../../AGENTS.md) and the guides it points to for the files and interfaces you are changing. Each `CLAUDE.md` imports the `AGENTS.md` in the same directory.
- Shared skills live in [`.agents/skills/`](../../.agents/skills/). When adding a shared skill, add the matching directory symlink under `.claude/skills/` for Claude Code.
- On Windows, check `git config --get core.symlinks`. With symlink checkout disabled, Git writes the link target as text. Read `.agents/skills/<name>/SKILL.md` directly in that checkout. To clone with real links, enable Windows symlink creation (Developer Mode or equivalent privileges) and clone with `git -c core.symlinks=true clone`.

## Context7

- The project config is [`.codex/config.toml`](../../.codex/config.toml) for Codex and [`.mcp.json`](../../.mcp.json) for Claude Code. Check project trust and MCP availability if the tool is missing.
- The project configuration works without a key at lower rate limits. Keep personal keys in local settings. For Codex use `~/.codex/config.toml`. In Claude Code register a keyed `context7` with `claude mcp add --scope local` so it takes precedence over the same name in `.mcp.json`.
