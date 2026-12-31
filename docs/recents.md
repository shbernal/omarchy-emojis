# Emoji picker settings

Edit `~/.config/omarchy/emoji-picker.json` (or `$XDG_CONFIG_HOME/omarchy/emoji-picker.json`). The picker watches the file for changes. These are the defaults.

```json
{
  "recentLimit": 48,
  "recentRows": 3,
  "useAppleEmojis": false,
  "touchpadScrollFactor": 3.0,
  "wheelScrollRows": 3
}
```

- `recentLimit` sets how many distinct emojis to keep, newest first. Lowering it immediately limits the display. The next pick trims the saved history. Set it to zero to disable history and clear it on the next pick.
- `recentRows` caps the rows shown when the search is empty. Set it to zero to hide recents while still recording picks.
- Add `"emojiSize": 32` to set the grid emoji size in pixels before Omarchy scaling. Use a whole number from 12 to 96. Cells resize with the emojis. Omit the setting to follow the theme’s display font size.
- `useAppleEmojis` uses Apple Color Emoji in the grid when set to `true` and the font is installed. Otherwise the picker uses the theme’s usual font. Apps render inserted emojis with their own fonts.
- `touchpadScrollFactor` multiplies pixel scroll distances. It defaults to the Omarchy shell factor (currently 3). Higher values scroll faster.
- `wheelScrollRows` sets the number of grid rows per mouse wheel notch.

Use nonnegative integers for the recent emoji limits and positive numbers for scrolling. Decimals work for both scroll settings. Missing or invalid settings fall back to their defaults.
