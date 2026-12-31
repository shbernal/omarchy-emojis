# AI project guidelines

`omarchy-emojis` is the live `shb.emojis` overlay, derived from Omarchy’s built-in emoji picker.

- Validate with `omarchy plugin validate "$PWD"` from the repository root.
- Check activation with `omarchy plugin list | grep emojis`.

- Iron Laws
  - State of the art AI models/harnesses need minimal guidance. Don't repeat yourself, don't babysit, don't be over-specific.
  - Only document items here when model diverges repeatedly from expected behavior. Don't document behaviors implemented without errors.
  - No journaling: code comments / documentation describe current state, they don't carry a log of their own edit history.
