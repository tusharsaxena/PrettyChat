# Decisions: LibKa0s v1.150.0 -> v1.151.0

Nothing was asked. The save box was accepted by the ruling `02_CANDIDATES.md` names.

- **How it is adopted:** as a `dialogControl = "EditBox"` row with its own `get` and `set`, drawn by `O.RenderField`, and
  not through `O.SaveBox`. `O.SaveBox` trims the text, and the spaces at the ends of a chat format count: six shipped
  defaults end in one. A row's text is compared and stored as typed.
- **Icons line:** kept, routine.
- **Forever line:** `no.` kept, routine.
