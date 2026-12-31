# Emoji search

The picker searches English and Spanish together. Try `fire`, `fuego`, `heart red`, or `corazon rojo`. Capitalization and accents do not matter.

Results start with exact names, then name prefixes, complete name words in any order, whole keywords, and partial matches. Every search term must match. Words with at least four characters also allow one insertion, deletion, substitution, or adjacent letter swap. These suggestions come last, with close matches to the full name first. Within each group, the most recently picked emojis come first, followed by catalog order.

## Updating the catalog

The picker reads the bundled `emojis.json` offline. Each row has an emoji (`e`), its English name (`name`), its Spanish name (`es`), and combined keywords. Edit the inputs and regenerate the file.

1. Keep the original emoji order and aliases in `scripts/omarchy.json`. To include new emoji, add their sequences and any extra keywords there.
2. To upgrade CLDR, update the version and SHA-256 digests in `scripts/generate.py` for the Unicode packages `cldr-annotations-full` and `cldr-annotations-derived-full`.
3. Run `python3 scripts/generate.py` with network access. It extracts English and Spanish names and keywords, preserving the original emoji sequences. Missing names stop generation.
4. Run `node --test tests/search.test.mjs` and review the generated changes.

Unicode CLDR data is covered by [Unicode License v3](../UNICODE-LICENSE.txt).
