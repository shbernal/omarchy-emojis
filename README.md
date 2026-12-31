<div align="center">

# Emojis+

Search 1,870 emojis offline in English and Spanish with Omarchy’s usual shortcut.

[![Release][version-badge]][release]
[![License][license-badge]](LICENSE)
[![Omarchy][omarchy-badge]][plugins]

---

[Install](#install) • [Quickstart](#quickstart) • [Settings](#settings) • [Update or remove](#update-or-remove)

---

<img src="assets/picker.png" width="46%" alt="Emojis+ showing recent picks above the full grid">
<img src="assets/search.png" width="46%" alt="Searching for corazon without an accent brings up the red heart first">

</div>

Emojis+ replaces Omarchy’s built-in picker and keeps <kbd>Super</kbd> + <kbd>Ctrl</kbd> + <kbd>E</kbd>.
Your recent picks appear above the grid and break ties in search results.

## Install

You need an Omarchy installation with [shell plugin support][plugins].
Plugins run inside your desktop shell with your user permissions. Review the code before enabling.

```sh
omarchy plugin add https://github.com/shbernal/omarchy-emojis.git --enable
```

## Quickstart

1. Focus a text field and press **Super + Ctrl + E**.
2. Type `red heart` or `corazon rojo`. Both bring up ❤️ first.
3. Use the arrow keys to select an emoji and press **Enter** to paste it. **Esc** closes the picker.

Forgot the spelling? Try `fier` for 🔥. [How search ranks matches](docs/search.md)

## Settings

Edit `~/.config/omarchy/emoji-picker.json` to change emoji size, scrolling speed or how many recent picks appear.
Changes apply as soon as you save. [See all settings and defaults](docs/recents.md).

The picker saves up to 48 recent emojis locally in `~/.local/state/omarchy/emoji-recents.json` by default.
Set `recentLimit` to `0` to disable history and clear it on your next pick.

## Update or remove

Update to the latest commit.

```sh
omarchy plugin update shb.emojis
```

Remove Emojis+ and restore the built-in picker.

```sh
omarchy plugin remove shb.emojis
```

## Lineage

Emojis+ builds on [Omarchy’s emoji picker](https://github.com/omacom/omarchy/tree/quattro/shell/plugins/emojis).
The bundled search catalog uses [Unicode CLDR](https://cldr.unicode.org/) annotations under the [Unicode license](UNICODE-LICENSE.txt).

[plugins]: https://omarchy.org/manual/shell-plugins/
[release]: https://github.com/shbernal/omarchy-emojis/releases/latest
[version-badge]: https://img.shields.io/github/v/release/shbernal/omarchy-emojis?style=for-the-badge&labelColor=111315&color=f8c555
[license-badge]: https://img.shields.io/github/license/shbernal/omarchy-emojis?style=for-the-badge&labelColor=111315&color=ff8188
[omarchy-badge]: https://img.shields.io/badge/Omarchy-Shell%20plugin-81d4fa?style=for-the-badge&labelColor=111315
