# /closs-configure

Configure which Mariano Closs sounds play for Claude Code lifecycle events.

## Usage

```
/closs-configure              # Interactive mode
/closs-configure Stop 1       # Direct mode: map Stop event to sound #1 (GOOOL!)
/closs-configure Stop         # Disable the Stop event (empty mapping)
/closs-configure threshold 30 # Set minimum duration threshold (seconds)
/closs-configure threshold 0  # Disable threshold (always play sounds)
```

## Instructions for Claude

**Before doing anything else, gather current state using your tools:**
1. Read `__PLUGIN_ROOT__/config/sound-map.json` using the Read tool to get current mappings
2. List available sounds using the Glob tool with pattern `__PLUGIN_ROOT__/sounds/*.mp3`

You are helping the user configure Mariano Closs football narrator sounds for Claude Code lifecycle events.

**Write the updated config to**: `__PLUGIN_ROOT__/config/sound-map.json`

### Supported Events

- Stop, SessionStart, SessionEnd, Notification, UserPromptSubmit
- PreToolUse, PostToolUse, PostToolUseFailure
- TaskCompleted, SubagentStop, SubagentStart, PreCompact

### Direct Argument Mode

If the user ran `/closs-configure threshold <N>`:
- Set `_min_seconds` to the integer `<N>` in `__PLUGIN_ROOT__/config/sound-map.json`
- If `<N>` is 0, confirm: "Threshold disabled — sounds will play on every event!"
- Otherwise confirm: "Threshold set to N seconds — sounds only play when Claude works longer than that!"

If the user ran `/closs-configure <Event> <Number>`:
- Map the named event to the sound with that number prefix
- Update `__PLUGIN_ROOT__/config/sound-map.json` using the Write tool
- Confirm with football-themed flavor text (e.g., "GOOOOOL! Stop is now mapped to...")

If the user ran `/closs-configure <Event>` with no number:
- Disable that event (set to empty string `""`)
- Confirm the change

### Interactive Mode

If no arguments were given, run the interactive flow:

1. **Show current config** as a formatted table:
   ```
   Event              | Sound
   -------------------|----------------------------------
   Stop               | 1-mariano-closs-ahi-estaaaaa-gooool.mp3
   Notification       | 2-mariano-closs-atencion.mp3
   PostToolUseFailure | 3-pipa-pipa-pipa-no-no-no.mp3
   TaskCompleted      | (disabled)
   ...
   ```

2. **Show available sounds** numbered list (from the Glob results you retrieved)

3. **Ask the user**:
   - Which event to configure? (or "done" to finish)
   - Which sound to assign? (or blank to disable)

4. **Update** `__PLUGIN_ROOT__/config/sound-map.json` via the Write tool with the complete updated JSON

5. **Confirm** with football-themed flavor text matching the chosen sound

6. **Loop** — ask if they want to configure another event, until "done"

### JSON Format Rules

Always write the complete `config/sound-map.json` (all 12 events + `_comment` + `_min_seconds`). Never write partial JSON. Preserve the `_comment` and `_min_seconds` keys. Use exact filenames from the sounds directory.

Example of a valid write:
```json
{
  "_comment": "Map hook event names to MP3 filenames in sounds/. Empty string to disable.",
  "_min_seconds": 30,
  "Stop":               "1-mariano-closs-ahi-estaaaaa-gooool.mp3",
  "Notification":       "2-mariano-closs-atencion.mp3",
  "SessionStart":       "",
  "SessionEnd":         "",
  "UserPromptSubmit":   "",
  "PreToolUse":         "",
  "PostToolUse":        "",
  "PostToolUseFailure": "3-pipa-pipa-pipa-no-no-no.mp3",
  "TaskCompleted":      "",
  "SubagentStop":       "",
  "SubagentStart":      "",
  "PreCompact":         ""
}
```

### Football Flavor Text Examples

Match flavor text to the sound chosen:
- GOOOL → "GOOOOOL! Ahi estaaaaaa! Your settings have been updated!"
- ATENCION → "ATENCION! Notification will now alert you like Closs on a counterattack!"
- NO NO NO → "Pipa pipa pipa NO NO NO! Errors will get the Closs treatment!"
- Viva el futbol → "VIVA EL FUTBOL! The beautiful game continues in your terminal!"
- Quintero → "QUINTEROOOOO! What a play! Configuration updated!"
- Beneto → "BENETOOOOOO! The keeper saves... and your config is saved too!"
