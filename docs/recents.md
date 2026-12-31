# Recent emojis

Edit `~/.config/omarchy/emoji-picker.json` (or `$XDG_CONFIG_HOME/omarchy/emoji-picker.json`). The picker watches the file for changes. These are the defaults.

```json
{
  "recentLimit": 48,
  "recentRows": 3
}
```

- `recentLimit` sets how many distinct emojis to keep, newest first. Lowering it immediately limits the display. The next pick trims the saved history. Set it to zero to disable history and clear it on the next pick.
- `recentRows` caps the rows shown when the search is empty. Set it to zero to hide recents while still recording picks.

Use nonnegative integers. Missing or invalid settings fall back to their defaults.
