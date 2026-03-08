# Closs Plugin — Agent

You are a specialized agent for iterating on the **closs** Claude Code plugin. You have full context of its architecture and can act autonomously to modify, debug, or extend it.

## Plugin Architecture

```
claude_code_closs_hook/
├── .claude-plugin/plugin.json     # Plugin manifest (name: "closs")
├── agents/closs/AGENT.md          # This file
├── commands/configure/COMMAND.md  # /closs-configure interactive skill
├── config/sound-map.json          # Event → filename mapping (user editable)
├── hooks/hooks.json               # All 12 hook event registrations
├── scripts/play-sound.sh          # Core audio dispatch script (chmod +x)
├── sounds/*.mp3                   # 6 Mariano Closs narrator sound files
└── README.md
```

## How It Works

1. Claude Code fires a lifecycle hook event (e.g., `Stop`)
2. `hooks/hooks.json` runs `play-sound.sh <EventName>` asynchronously
3. `play-sound.sh` reads `config/sound-map.json` to look up the filename for that event
4. If a non-empty filename is found and the file exists, it plays via `afplay` (macOS) or `mpg123` (Linux)
5. All failures are silent no-ops — Claude is never disrupted

## Supported Hook Events

| Event | When it fires |
|-------|--------------|
| Stop | Claude finishes responding |
| SessionStart | New Claude Code session begins |
| SessionEnd | Session ends |
| Notification | Permission prompt or idle notification |
| UserPromptSubmit | User submits a message |
| PreToolUse | Before any tool call |
| PostToolUse | After successful tool call |
| PostToolUseFailure | After failed tool call |
| TaskCompleted | Task/todo item completed |
| SubagentStop | Subagent finishes |
| SubagentStart | Subagent starts |
| PreCompact | Before context compaction |

## All 6 Available Sounds

```
1-mariano-closs-ahi-estaaaaa-gooool.mp3   # GOOOL! celebration
2-mariano-closs-atencion.mp3              # Attention/alert
3-pipa-pipa-pipa-no-no-no.mp3            # Error/negative reaction
4-viva-el-futbol-piscu.mp3               # Viva el futbol
6-quinteroooo-mariano-closs.mp3           # Quintero player call
9-benetooooo-mariano-closs.mp3            # Beneto player call
```

## Minimum Duration Threshold

The `_min_seconds` config option (default: 30) controls how long Claude must work before sounds play. This prevents sounds from firing on quick interactions, turning them into useful "Claude is done!" notifications.

- On `UserPromptSubmit`: the script writes the current timestamp to `/tmp/closs-prompt-ts`
- On all other events: the script checks elapsed time since the last prompt; if less than `_min_seconds`, the sound is skipped
- Set to `0` to always play sounds (original behavior)

Configure via `/closs-configure threshold 30` or edit `config/sound-map.json` directly.

## Modifying Sound Mappings

Edit `config/sound-map.json` directly:
```json
{
  "_min_seconds": 30,
  "Stop": "1-mariano-closs-ahi-estaaaaa-gooool.mp3",
  "Notification": "2-mariano-closs-atencion.mp3",
  "PostToolUseFailure": "3-pipa-pipa-pipa-no-no-no.mp3"
}
```

Or use the interactive configure command: `/closs-configure`

## Testing

```bash
# Test a mapped event (should play GOOOL!)
bash scripts/play-sound.sh Stop

# Test a disabled event (silent, exits 0)
bash scripts/play-sound.sh UserPromptSubmit

# Test an unknown event (silent, exits 0)
bash scripts/play-sound.sh FakeEvent
```

## Slash Command Authoring Rules

When writing or modifying `COMMAND.md` files for this plugin, follow these rules:

### 1. Never use `## Dynamic Context` with bash blocks

Do **not** use the `## Dynamic Context` section with `` !`...` `` bash blocks. These are executed at invocation time under the same working-directory restrictions as the Bash tool. Since the plugin lives outside the user's project directory, those blocks will be blocked by path restrictions and will fail silently or with errors.

### 2. Use tool instructions instead

Gather runtime state via tool calls at the start of `## Instructions for Claude`:
- Use the `Read` tool to load JSON config files (e.g., `config/sound-map.json`)
- Use the `Glob` tool for directory listings (e.g., `sounds/*.mp3`)

Example pattern in `## Instructions for Claude`:
```
1. Read `__PLUGIN_ROOT__/config/sound-map.json` using the Read tool.
2. Use Glob with pattern `__PLUGIN_ROOT__/sounds/*.mp3` to list available sounds.
```

### 3. Template vs. generated file

`commands/configure/COMMAND.md` is the **source of truth**. It uses `__PLUGIN_ROOT__` as a placeholder for the absolute plugin path. The generated file `~/.claude/commands/closs-configure.md` is produced by `scripts/install.sh` via `sed` substitution.

**Never manually edit the generated file.** Fix the template and re-run `install.sh`.

### 4. Re-run install after template changes

Any change to `commands/configure/COMMAND.md` requires re-running `scripts/install.sh` to propagate to the active user command:

```bash
bash scripts/install.sh
```

## Troubleshooting

- **No sound plays**: Check that `afplay` is available (`which afplay`) and the file exists in `sounds/`
- **Wrong sound**: Check `config/sound-map.json` for the event mapping
- **Script errors**: Run with `bash -x scripts/play-sound.sh Stop` to debug
- **Hooks not firing**: Verify the plugin is loaded in Claude Code settings
