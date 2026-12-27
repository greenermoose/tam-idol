# Tamlinux keyboard actions file format

This document specifies the shared, versioned, line-oriented file format
for Tamlinux keyboard actions. Every Tamlinux program that reads or writes
keyboard actions (`tam-pane`, `tam-macro`, `tam-input`, `tam-keys`,
`tam-clam`, `tam-clif`, and other applications) parses, checks, and writes
this format through `libtam` (`libtam-actions`). There are no generated
copies to fall out of step.

An action is defined once with a stable ID, a human-readable title, a
context, zero or more triggers, and one action payload. A user can reach
the same action by holding a chord, building it one-handed in the
composer, typing a sequence, using Compose, typing an abbreviation token,
or searching by title or ID.

## Terminology

- **Chord:** simultaneous keys, even when the one-handed composer builds
  the chord one key at a time (for example `Meta+Alt+m` or `Ctrl+S`).
- **Sequence:** ordered steps entered one after another (for example
  `m s`).
- **Compose:** ordered keysyms or dead keys converted to a UTF-8 string.
- **Token:** a typed abbreviation matched at word boundaries in an
  eligible non-sensitive editor (for example `:sig`).
- **Macro:** an action that inserts named literal text or a template.
  `Meta+Alt` chords remain reserved for user text macros.

## File locations, shadowing, and layering

Programs load action files from two drop-in directories and one user file:

1. **System drop-in folder:** `<prefix>/share/tamlinux/actions.d/`
   (`*.actions`), where `<prefix>` is the installed Tamlinux prefix
   (`/usr/lib/tamlinux/current` when packaged, so
   `/usr/lib/tamlinux/current/share/tamlinux/actions.d/`; `$HOME/.local`
   for a local development install).
2. **Local data drop-in folder:** `$XDG_DATA_HOME/tamlinux/actions.d/`
   (`*.actions`, defaulting to `$HOME/.local/share/tamlinux/actions.d/`).
3. **User file:** `$XDG_CONFIG_HOME/tamlinux/actions` (defaulting to
   `$HOME/.config/tamlinux/actions`). Tests and tools may override the
   user file path with `TAMLINUX_ACTIONS_FILE`.

### Drop-in shadowing and precedence

- Drop-in files are matched by basename (`*.actions`) across the system
  and local data folders.
- A file in `$XDG_DATA_HOME/tamlinux/actions.d/<name>.actions` with the
  same basename as a file in `<prefix>/share/tamlinux/actions.d/<name>.actions`
  **hides the system file completely** rather than merging with it.
- The effective drop-in files are loaded in lexicographical basename
  order (for example `10-desktop.actions` before `20-tam-clif.actions`).
- The user file `$XDG_CONFIG_HOME/tamlinux/actions` loads last and has the
  highest precedence.
- A higher-precedence file overrides an entry or trigger from a
  lower-precedence file only with explicit `replace` or `unbind`.

### Atomic activation and preservation

- Every consumer validates the complete merged set before activating it.
- If any file has an error, the program keeps its last good action set
  and reports the file name and 1-based line number (both sides for
  conflicts). A bad edit never changes active bindings.
- Programs expose a SHA-256 content hash over the loaded files so stale
  reloads are visible.
- Writers (`libtam-actions`) edit one entry at a time and preserve
  comments, blank lines, entry order, and unknown extension or newer
  minor-version fields byte-for-byte in all untouched entries.

## Lexical rules and bounds

- Encoding is UTF-8 with no NUL bytes (`0x00`).
- Line endings are LF (`\n`). Readers normalize CRLF (`\r\n`) to LF;
  writers always emit LF.
- **Bounds** (exceeding any limit is a `limit-exceeded` error):
  - File size: at most 1,048,576 bytes (1 MiB).
  - Action ID: 1 to 64 bytes (`[a-z0-9][a-z0-9._-]*`).
  - Title: 1 to 512 bytes, single line, no ASCII control bytes.
  - Token: 1 to 64 bytes, no whitespace or ASCII control bytes.
  - Sequence or Compose steps: 1 to 8 steps for `sequence`; 2 to 8
    symbols for `compose`.
  - Text or template body: 1 to 40,000 bytes (UTF-8; macro UI may
    enforce a stricter 10,000-character limit).

### Comments, `#`, and quoting

- **Comments:** `#` begins a comment **only** when it is the first
  non-whitespace character on a line outside a heredoc block. Inline `#`
  is never a comment delimiter.
- **Blank lines:** lines containing only spaces or tabs are ignored
  outside heredoc blocks and preserved by writers.
- **`title <text>`:** everything after the separating horizontal
  whitespace to end of line, trimmed of trailing spaces and tabs. No
  quoting or escaping is performed: `#`, quotes, and spaces are literal
  (for example `title Issue #42 "ready"`).
- **`token <word> [replace]`:** a single non-whitespace UTF-8 word; `#`
  and quotes are literal characters (for example `token #todo`). If a
  second whitespace-separated word `replace` follows, it is the override
  modifier.
- **`compose <sym1> <sym2> ... [replace]`:** space-separated tokens.
  Each token is either an XKB keysym name (`numbersign`, `quotedbl`,
  `apostrophe`, `space`, `dead_acute`, `minus`) or a single
  non-whitespace printable character (`#`, `"`, `'`, `:`, `-`). `#` and
  quotes are literal symbols, not comments or string delimiters. Use
  `space` for a space keysym. A trailing `replace` token is the override
  modifier.
- **`command <handler> [arg ...]`:** space-separated tokens. Arguments
  that contain spaces, tabs, or `"` are enclosed in `"..."` with `\"`
  and `\\` as the only escapes. Inline `#` is literal. Command lines are
  never passed to `/bin/sh`.

## Versioning and forward compatibility

The first non-blank, non-comment line of every file must be a `version`
directive:

```text
version 1
```

- `version 1` and `version 1.0` are equivalent.
- A file without a leading `version` directive fails with
  `missing-version`.
- Any major version other than `1` (for example `version 2` or
  `version 99`) fails with `unknown-version`.
- A `version` line appearing after another directive is a `syntax-error`.
- **Forward compatibility:**
  - Inside `action ... end`, extension fields named `x-<ns>.<key> <value>`
    are always accepted and preserved verbatim by writers.
  - If a file declares `version 1.<minor>` where `<minor>` is newer than
    the reader's known minor version, unknown lines inside `action ... end`
    are preserved verbatim rather than rejected.
  - Under `version 1` (`1.0`), any unrecognized field keyword is an
    `unknown-field` error so typos are caught early.

## Directives

Every top-level non-comment, non-blank line after `version` is one of:

- `action <id> [replace]` ... `end`
- `bind <context> <chord> <command> [replace]`
- `unbind <context> <kind> <trigger>`

### `action <id> [replace]` ... `end`

Defines one action entry:

```text
action signature
  title Signature
  context editor
  chord Meta+Alt+m
  sequence m s
  token :sig
  text <<END
Best wishes,
Sam
END
end
```

Fields inside an `action` block (indentation is optional and preserved):

- **`title <text>`** — human-readable title used in search, the composer
  menu, and `tam-keys`. Optional; when omitted, defaults to `<id>`.
- **`context <scope>`** — required. Missing `context` is a
  `missing-context` error.
- **Triggers** — zero or more trigger lines. An entry with zero triggers
  is a **search-only entry** reachable by title or ID.
  - `chord <keyspec> [replace]`
  - `sequence <step1> [<step2> ...] [replace]`
  - `compose <sym1> <sym2> [<sym3> ...] [replace]`
  - `token <word> [replace]`
- **Action payload** — exactly one of the four payloads below. Zero
  payloads is `missing-action`; more than one is `multiple-actions`.
  - `text <single-line>` or `text <<MARKER` ... `MARKER`
  - `template <single-line>` or `template <<MARKER` ... `MARKER`
  - `command <handler> [arg ...]`
  - `forward <keyspec>`
- **`disabled`** — optional flag line marking the action inactive (used
  for imported commands pending user review).

### Multiline text and template blocks (heredoc)

```text
text <<END
Line one
# literal hash, not a comment
Line three
END
```

- `MARKER` is any non-empty ASCII identifier (`[A-Za-z0-9_.-]+`) chosen by
  the author so arbitrary UTF-8 text needs no escaping.
- Every line after the header line up to a line matching `MARKER`
  verbatim (no leading or trailing whitespace) is literal UTF-8.
- **The newline immediately before the closing `MARKER` is not part of
  the text.** To include a trailing newline, place an empty line before
  `MARKER`.
- Reaching end of file before `MARKER` is an `unterminated-block` error.
- An empty body (0 bytes) is a `syntax-error`.
- `text` is strictly literal: it is never interpreted, expanded, or run.

### Templates

`template` uses the same single-line and heredoc syntax as `text`, plus
bounded placeholders interpreted only by `tam-input`:

- Tabstops with optional default: `${1:default}`, `${2}`
- Choice field: `${2|option one,option two|}`
- Mirrored field: repeating `${1}` mirrors field 1
- Final cursor position: `${0}`
- Closed variable list: `${date}` and `${time}` only. Any other variable
  name (for example `${clipboard}`, `${selection}`, or `${env}`) is an
  `unknown-variable` error.
- Templates never run shell code or external programs.

### `bind` and `unbind` shorthands

Concise one-line directives extend the original `bind` proposal for
straightforward application keymaps:

```text
bind tam-clif.messages Up line-up
bind tam-clif.messages k line-up
bind tam-clif.compose Tab field-next replace
unbind tam-clif.messages chord q
```

- **`bind <context> <chord> <command> [replace]`** defines or extends a
  chord-triggered `command` entry:
  - **Canonical ID:** `<context>.<command>` (for example
    `tam-clif.messages.line-up`).
  - **Default title:** `<command>` with hyphens (`-`) replaced by spaces
    and the first ASCII letter capitalized (for example `line-up` becomes
    `Line up`, `open-in-editor` becomes `Open in editor`). If an explicit
    `action <context>.<command>` block defines a title, that title wins.
  - **Multiple keys for one command:** repeated `bind` lines with the same
    `<context>` and `<command>` merge into **one entry with several
    triggers** rather than producing a `duplicate-id` error.
- **`unbind <context> <kind> <trigger>`** removes a trigger inherited from
  an earlier layer or from `<app>.default`. `<kind>` is one of `chord`,
  `sequence`, `compose`, or `token`.

## Contexts, overlap, and `replace`

### Standard contexts

| Context | Scope |
| --- | --- |
| `desktop` | Global compositor (`tam-pane`): windows, workspaces, launchers, system menus |
| `editor` | Non-sensitive text inputs: text macros (`Meta+Alt`), typed tokens, templates |
| `compose` | Compose / dead-key symbol-to-string rules (`tam-input`, `libtam-keymap`) |
| `prompt` | Shell prompt (`tam-clam`) |
| `terminal` | Terminal emulator (`tam-last`) |
| `<app>.default` | Global default context for an application |
| `<app>.<subcontext>` | Subcontext within `<app>` |

### `tam-clif` contexts

`tam-clif` uses five contexts under this namespace:

- `tam-clif.default` — global across tabs, sidebar, and panes
- `tam-clif.messages` — folder sidebar and message list
- `tam-clif.view` — MIME message pager
- `tam-clif.compose` — header editor, attachments, and `$EDITOR` handoff
- `tam-clif.prompt` — `:` ex-command bar and search prompt

### Overlap rules

Two contexts overlap when a key event can be dispatched to both:

1. Any context overlaps itself.
2. `<app>.default` overlaps every `<app>.<subcontext>`.
3. **`desktop` chords overlap with every other context (`<app>.*`,
   `editor`, `terminal`, `prompt`) whether or not the `desktop` chord uses
   `Meta`**, because `tam-pane` intercepts `desktop` chords globally before
   focused applications see them.
4. Disjoint subcontexts of the same application (for example
   `tam-clif.messages` and `tam-clif.view`) do **not** overlap and may
   bind the same key independently.

### Explicit `replace` and `unbind`

Silent overrides are forbidden. An override requires either `unbind` or
`replace`:

- **Cross-layer `replace`:** a higher-precedence file may replace an
  action ID (`action <id> replace`) or a trigger (`chord ... replace`,
  `sequence ... replace`, `compose ... replace`, `token ... replace`,
  `bind ... replace`) defined in a lower-precedence file or built-in
  Compose table.
- **Intra-file context specialization:** within a single file, a specific
  subcontext (`<app>.<subcontext>`) may override a trigger bound in its
  own `<app>.default` using `replace` (for example `tam-clif.compose`
  overriding `Tab` from `tam-clif.default`).
- **Same-file, same-context duplicates:** binding the same normalized
  trigger twice in the same context within the same file is always a
  `trigger-conflict` error.

## Key normalization and safety rules

- **Canonical modifier order:** `Meta+Ctrl+Alt+Shift+<Key>`. Modifiers are
  case-insensitive on input and normalized to canonical order.
- **Physical codes vs. layout symbols vs. text:**
  - `code:<N>` names a physical XKB keycode (for example `code:38`).
  - Named keys and single characters normalize through
    `tam_keysym_from_name` so aliases resolve to one key (for example `/`
    and `slash`, `Enter` and `Return`, `Backspace` and `BackSpace`).
  - `text` and `token` hold UTF-8 text, distinct from physical keys and
    layout keysyms.
- **Modifier ownership:**
  - `Meta+Alt+<Key>` is reserved for user macros in `editor` (`text` or
    `template` actions).
  - Other `Meta` chords belong exclusively to `desktop`. Binding `Meta`
    in an application, `terminal`, or `prompt` context is a `meta-in-app`
    error.
- **Three-physical-key ceiling:** a chord with more than two modifiers
  plus one primary key emits a **`too-many-modifiers` warning** (the file
  still loads so deliberate user overrides are not blocked).
- **Reserved keys (`reserved-key` error):**
  - Linux kernel VT switches: `Alt+Left`, `Alt+Right`, `Alt+F1`–`Alt+F12`,
    `Ctrl+Alt+F1`–`Ctrl+Alt+F12`, `XF86Switch_VT_1`–`XF86Switch_VT_12`.
  - Emergency / system keys: `Ctrl+Alt+Delete`, `Alt+SysRq`, `Alt+Print`.
  - Terminal CSI/OSC escape prefixes: `Alt+[`, `Alt+]`.
  - Legacy ASCII `Ctrl` collisions in terminal and application contexts:
    `Ctrl+H` (`Backspace`), `Ctrl+I` (`Tab`), `Ctrl+J` / `Ctrl+M`
    (`Enter`), `Ctrl+[` (`Escape`).
- **Trigger/payload restrictions:**
  - `token` triggers are valid only in `editor` context and only with
    `text` or `template` payloads (`token-requires-text` error otherwise).
    Typed text never runs a command.
  - `compose` triggers are valid only with `text` payloads
    (`compose-requires-text` error otherwise).
- **Prefix-free sequences and Compose rules:** within overlapping
  contexts, no `sequence` or `compose` trigger may be a prefix of (or
  extend) another unless `replace` explicitly replaces a lower-layer or
  built-in rule (`ambiguous-prefix` error).

## Diagnostics reference

Every diagnostic includes the code, file path, and 1-based line number.
Conflict diagnostics (`duplicate-id`, `trigger-conflict`,
`ambiguous-prefix`) report both the offending site and the earlier
conflicting site.

### Warnings

| Code | Meaning |
| --- | --- |
| `too-many-modifiers` | Chord uses more than two modifiers plus one primary key |

### Errors

| Code | Meaning |
| --- | --- |
| `missing-version` | First non-blank, non-comment line is not `version` |
| `unknown-version` | Major version is not `1` |
| `syntax-error` | Malformed directive, missing argument, empty body, or stray `end` |
| `unknown-field` | Unrecognized field inside `action ... end` under `version 1` |
| `unterminated-block` | Missing `end` or closing heredoc `MARKER` before EOF |
| `missing-context` | `action` block omits `context` |
| `missing-action` | `action` block omits `text`, `template`, `command`, and `forward` |
| `multiple-actions` | `action` block declares more than one payload |
| `duplicate-id` | Two `action` blocks share an ID without cross-layer `replace` |
| `trigger-conflict` | Two triggers match the same normalized key/token in overlapping contexts without `unbind` or permitted `replace` |
| `ambiguous-prefix` | A `sequence` or `compose` trigger is a prefix of another in overlapping contexts without `replace` |
| `reserved-key` | Chord uses a kernel VT, emergency, terminal escape, or legacy ASCII `Ctrl` collision key |
| `meta-in-app` | `Meta` chord used outside `desktop` (or `Meta+Alt` macro in `editor`) |
| `token-requires-text` | `token` used with `command`/`forward` or outside `editor` |
| `compose-requires-text` | `compose` used with a payload other than `text` |
| `unknown-variable` | `template` references a variable outside `${date}`, `${time}` |
| `limit-exceeded` | File, ID, title, token, step count, or body exceeds its bound, or contains NUL |

## Key files

Key files are the plain way to change keys. Action files, above, stay for
macros and everything else.

A program reads them once when it starts, between its built-in keys and
the action files:

1. `<prefix>/share/tamlinux/keys/<name>.keys`, shipped;
2. `$XDG_CONFIG_HOME/tamlinux/keys/<name>.keys`, yours, read after it.

`<name>` is the program's name. A program with no file of its own reads
`standard`.

```text
include standard
bind any F5 update
unbind any Ctrl+U
bind tam-file.browser F6 sort
```

- `include NAME` reads the shipped and then your `NAME.keys`, as if written
  at that spot. A file of your own for a program gets the standard keys
  only if it includes them.
- `bind PROGRAM KEY COMMAND` and `unbind PROGRAM KEY`. `PROGRAM` is `any`
  or a program name; `PROGRAM.view` names one view. Lines for other
  programs are ignored.
- **The last definition of a key wins.** No `replace` is needed.
- Your key for a whole program also takes that key from its views.
  Shipped lines do not.
- A line for `any` naming a command the program lacks is skipped. A line
  naming the program is an error. `guidance` and `help` are one command,
  as are `execute` and `commands`.
- A bad line is reported with its file and line, and the whole set of key
  files is refused: a reload keeps the old keys, a launch uses the
  built-in ones.
- Key files hold single keys, not sequences. `version 1` is optional.

**Reload.** A running program reads its files again when told:
`tam-keys reload [PROGRAM]`, or "Reload keys" in its commands. The signal
is a file named for the program, or `all`, written in
`$XDG_RUNTIME_DIR/tamlinux/keys-reload/`, which programs watch. No timers,
daemon or process signals.

## Shared fixtures

Normative valid and invalid fixtures live in `keys/fixtures/`:

- `keys/fixtures/valid/` — valid single-file, warning, layered-override,
  and same-basename shadowing cases.
- `keys/fixtures/invalid/` — one file per error case, with exactly one
  error per file, covering all 17 error codes above.
- `keys/fixtures/expected.txt` — machine-readable manifest listing each
  single, layered (`+`), and shadowed (`sys:` / `local:`) case and its
  expected `ok`, `warn`, or `error` result with file and line numbers.
