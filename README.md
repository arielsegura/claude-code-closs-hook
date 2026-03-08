# Closs — Claude Code Football Narrator Hook Plugin

Play Mariano Closs (legendary Argentine football narrator) sounds when Claude Code lifecycle events fire. Hear **GOOOOOL!** every time Claude finishes responding.

## Installation

### 1. Clone the repo

```bash
git clone https://github.com/arielsegura/claude-code-closs-hook.git ~/claude-code-closs-hook
```

### 2. Install into a project

```bash
cd /your/project
~/claude-code-closs-hook/scripts/install.sh
```

This writes absolute-path hook entries into `.claude/settings.json` in your project directory. Existing settings are preserved.

### 3. Restart Claude Code

Hooks activate on next session start. You'll get:
- **GOOOOOL!** on every response (and more, as configured)
- `/closs-configure` — interactive command to change sound mappings

### Uninstall from a project

```bash
~/claude-code-closs-hook/scripts/install.sh --uninstall
# or for a specific directory:
~/claude-code-closs-hook/scripts/install.sh --uninstall /your/project
```

---

## Quick Start

1. Install the plugin in Claude Code (add this directory as a plugin)
2. GOOOOOL! plays automatically when Claude finishes any response
3. Run `/closs-configure` to customize which sounds play for which events

## Default Sound Mappings

| Event | Sound | When |
|-------|-------|------|
| Stop | 1-mariano-closs-ahi-estaaaaa-gooool.mp3 | Claude finishes responding |
| Notification | 2-mariano-closs-atencion.mp3 | Permission prompts / idle alerts |
| PostToolUseFailure | 3-pipa-pipa-pipa-no-no-no.mp3 | After a failed tool call |

All other events are disabled by default. Enable them via `/closs-configure`.

## Supported Events

| Event | Description |
|-------|-------------|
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

## Interactive Configuration

```
/closs-configure
```

This command lets you:
- View current event → sound mappings
- Browse all 6 available sounds
- Interactively assign sounds to events
- Disable events by setting them to empty

**Direct mode** (skip the interactive flow):
```
/closs-configure Stop 1           # Map Stop to GOOOL!
/closs-configure PostToolUseFailure 3  # Map errors to NO NO NO
/closs-configure PreToolUse        # Disable PreToolUse
```

## Minimum Duration Threshold

By default, sounds only play when Claude has been working for **30+ seconds**. This prevents constant noise on quick interactions and turns sounds into useful "Claude is done!" notifications.

Configure the threshold:
```
/closs-configure threshold 30   # Only play after 30+ seconds (default)
/closs-configure threshold 60   # Only play after 60+ seconds
/closs-configure threshold 0    # Always play sounds (no threshold)
```

Or edit `_min_seconds` in `config/sound-map.json` directly.

## Manual Configuration

Edit `config/sound-map.json` directly:

```json
{
  "_comment": "Map hook event names to MP3 filenames in sounds/. Empty string to disable.",
  "_min_seconds": 30,
  "Stop": "1-mariano-closs-ahi-estaaaaa-gooool.mp3",
  "Notification": "2-mariano-closs-atencion.mp3",
  "PostToolUseFailure": "3-pipa-pipa-pipa-no-no-no.mp3",
  "SessionStart": ""
}
```

Use the exact filename from the `sounds/` directory.

## All 6 Sounds

| # | Sound | Description |
|---|-------|-------------|
| 1 | mariano-closs-ahi-estaaaaa-gooool | GOOOL! celebration |
| 2 | mariano-closs-atencion | Attention/alert |
| 3 | pipa-pipa-pipa-no-no-no | Error/negative reaction |
| 4 | viva-el-futbol-piscu | Viva el futbol |
| 6 | quinteroooo-mariano-closs | Quintero player call |
| 9 | benetooooo-mariano-closs | Beneto player call |

## Platform Requirements

- **macOS**: Uses `afplay` (built-in, no install required)
- **Linux**: Uses `mpg123` (`sudo apt install mpg123` or `brew install mpg123`)

## How It Works

1. Claude Code fires a lifecycle hook event
2. `hooks/hooks.json` runs `scripts/play-sound.sh <EventName>` asynchronously
3. The script reads `config/sound-map.json` for the filename
4. Plays via `afplay` or `mpg123` in a detached background process
5. All failures are silent — Claude is never blocked or disrupted

Hooks run with `async: true`, so audio playback never delays Claude's response.

## Troubleshooting

**No sound plays:**
- Check `afplay` is available: `which afplay`
- Verify the file exists: `ls sounds/`
- Test the script: `bash scripts/play-sound.sh Stop`

**Sound plays but wrong one:**
- Check `config/sound-map.json` for the event mapping
- Verify the filename matches exactly (case-sensitive)

**Script errors:**
- Debug mode: `bash -x scripts/play-sound.sh Stop`

**Hooks not firing:**
- Verify the plugin is loaded in Claude Code settings
- Check `hooks/hooks.json` is correctly formatted

## Verification

```bash
# Should play GOOOL! immediately
bash scripts/play-sound.sh Stop

# Should be silent, exit 0
bash scripts/play-sound.sh UserPromptSubmit
```
