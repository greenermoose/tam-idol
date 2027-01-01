# Tamlinux keybinding standard

This standard applies to every Tamlinux program with keybindings,
across graphical interfaces, terminal applications, and the Linux
console. Each program follows the shared bindings for the actions it
provides as it implements or updates its input layer. The standards for
the compositor, terminal, shell, and applications describe which layer
handles each key.

Each program's `keys/keybindings.md` links to this standard and documents its
program-specific bindings. The
[cross-system keybinding survey](https://github.com/greenermoose/tamlinux/blob/dev/ideas/keybindings/synthesis.md)
records the design research.

## Design principles

- **First principles, not UNIX inertia.** Keybindings are chosen to be
  ergonomic, mnemonic, and consistent across every Tamlinux program,
  rather than copying readline or traditional UNIX control codes.
- **No double-acting `Ctrl` codes.** Every `Ctrl` key has **one** single
  meaning everywhere in Tamlinux. If an action does not apply on a given
  surface (for example `Ctrl+R` Replace on a read-only page), it is a
  no-op rather than taking on an unrelated second meaning.
- **Universal editing anchors everywhere.** `Ctrl+Z` (Undo), `Ctrl+X`
  (Cut), `Ctrl+C` (Copy), `Ctrl+V` (Paste), and `Ctrl+G` (Guidance) mean
  the same thing in graphical apps, `tam-last`, `tam-clam`, `tam-edit`,
  `tam-file`, `tam-view`, and `tam`.
- **`g` always means "guide me".** A plain `g` opens the guide wherever
  letters are not typed. Where they are, `Ctrl+G` opens it. `Meta+G`
  opens it everywhere on the desktop. No program gives `g` another
  meaning. Likewise a plain `q` quits or goes back, and `Ctrl+Q` does
  where letters are typed.
- **Our own keys, not Vim's.** Choose the key a new user would guess.
  Vim habits are no reason for a binding: `g g`, `G`, `h` and `l` do not
  move. `j` and `k` do, beside `Down` and `Up`, because they move through
  a list without leaving the letter keys.
- **Three-physical-key ceiling.** No default keyboard chord requires more
  than two modifier keys plus one primary key (including any `Shift`
  needed to type a symbol; see [keybinding usability plan](https://github.com/greenermoose/tamlinux/blob/dev/plans/P14-keybinding-usability.md)).
- **Physical key names only.** Documentation and configuration always name
  the physical key (`Meta`, `Ctrl`, `Alt`, `Shift`, a letter, or a named
  key such as `Enter`, `Backspace`, `Delete`, `Tab`, `Escape`, `Left`,
  `Home`), never legacy notation such as `C-`, `M-`, or `^X`. Tamlinux
  spells the desktop modifier **`Meta`**.
- **Every action has a canonical name.** Every bindable command has a
  lowercase hyphenated widget name (for example `copy`, `undo`, `update`,
  `word-left`, `guidance`), so users can inspect, search, run by name
  (`Ctrl+E`), or rebind any key.
- **Works on both graphical terminals and the Linux console.** Primary
  bindings work in `tam-last` (and other ANSI/xterm terminals), and every
  essential action remains reachable on the Linux text console
  (`TERM=linux`).
- **One standard map, expressive rebinding.** Tamlinux ships one default
  key map (no built-in vi or readline modes). The binding format can
  express multi-key chords so an optional user-supplied map (such as a
  readline file) remains possible without adding built-in modes.

## Modifier contract (one meaning per modifier)

Every modifier key carries one consistent semantic role across every
Tamlinux surface:

| Modifier | Universal meaning in Tamlinux | Rules and examples |
| --- | --- | --- |
| **`Meta`** | **The Desktop (`tam-pane`)** — windows, workspaces, monitors, launchers, system menus | Owned exclusively by `tam-pane`. Applications never bind `Meta`, and `tam-pane` never steals non-`Meta` chords from applications. **`Meta+Alt` is reserved for user text macros** ([text macros plan](https://github.com/greenermoose/tamlinux/blob/dev/plans/P29-text-macros-and-meta.md)), so compositor bindings live on `Meta`, `Meta+Shift`, and `Meta+Ctrl`. Examples: `Meta+Arrows` focus window, `Meta+Shift+Arrows` move window, `Meta+1..0` switch workspace, `Meta+Space` menu, `Meta+K` keybindings explorer. |
| **`Ctrl`** | **Primary Action / Fine Control** — the main verb inside the focused app, word/document navigation, or **smaller / tighter control** when scaling magnitude | Uses the 22 ASCII-clean letters plus `Ctrl+\` (Break) and non-letter terminal zoom chords (`Ctrl+=`, `Ctrl+-`, `Ctrl+0`). When adjusting magnitude (such as resizing), `Ctrl` means tighter, smaller increments. Examples: `Ctrl+Z/X/C/V/G`, `Ctrl+Left/Right` word jump, `Ctrl+Home/End` buffer start/end, `Ctrl+Backspace/Delete` word delete, `Meta+Ctrl` small resize. |
| **`Shift`** | **Bigger / Extend / Reverse / Carry** — makes things larger (like uppercase letters), extends selection on navigation, reverses direction on cycling/search, or carries the active window (`Meta+Shift`) | Composes cleanly with `Ctrl`, `Alt`, and `Meta`: when adjusting magnitude (such as resizing or jumping from word `Alt+,/.` to buffer `Alt+</>`), `Shift` means **bigger**. Examples: `Shift+Left` select char, `Ctrl+Shift+Left` select word, `Shift+Tab` reverse Tab, `Shift+PageUp/Down` terminal scrollback, `Meta+Shift+1..0` move window to workspace, `Meta+Shift` large resize. |
| **`Alt`** | **Secondary / Alternate & `TERM=linux` Fallback** — secondary app commands, multiline newline, and `TERM=linux` equivalents where `Ctrl+Nav`/`Shift+Nav` are not distinguished | Never bind `Alt+Left/Right` or `Alt+F1`-`F12` in the default map (captured by the Linux kernel VT to switch virtual consoles). Examples: `Alt+Enter` insert newline, `Alt+E` open prompt in `tam-edit`. |

## Key ownership across layers

A key press travels through four layers (see [terminal key path](https://github.com/greenermoose/tam-last/blob/dev/arch/key-path.md)).
Separating ownership prevents collisions:

1. **Compositor (`tam-pane` / Hyprland) owns `Meta`.**
   Window management, workspaces, launchers, and desktop controls use
   `Meta` (`Meta`, `Meta+Shift`, `Meta+Ctrl`; `Meta+Alt` reserved for
   text macros). Applications never bind `Meta`.
2. **Terminal (`tam-last`) passes application keys through cleanly.**
   Terminal-level actions avoid stepping on application `Ctrl+<letter>`
   bindings:
   - Font zoom uses non-letter chords: `Ctrl+=`, `Ctrl+-`, `Ctrl+0`.
   - Scrollback uses `Shift+PageUp` / `Shift+PageDown` (and `Shift+Home`
     / `Shift+End`).
   - When a Tamlinux raw-mode program (`tam-clam`, `tam-edit`, `tam-file`,
     `tam-view`, `tam`) is active, `tam-last` passes `Ctrl+Z/X/C/V`
     straight to the program, which handles selection, undo, and clipboard
     (syncing with Wayland via OSC 52).
   - When a cooked-mode child command (`make`, `grep`, `ping`, `cat`) is
     running, `tam-last` handles `Ctrl+C` (copy terminal selection) and
     `Ctrl+V` (bracketed paste into the PTY) directly.
   - **External compatibility (remote SSH and third-party raw TUIs):**
     Over SSH to a remote host whose PTY still expects `0x03` (`Ctrl+C`)
     for interrupt, or inside a third-party raw TUI (`vim`, `htop`),
     `tam-last` copies if text is selected in the terminal grid and
     otherwise passes `0x03` cleanly so remote and third-party tools keep
     working without fighting the user.
3. **Interactive Tamlinux programs (`tam-clam`, `tam-edit`, `tam-file`,
   `tam-view`, `tam`) own `Ctrl`, `Alt`, `Shift+Navigation`, and plain
   keys.**
   They run in raw mode (`ISIG` and `IXON` disabled via `libtam`'s
   `tam_tty`), so `Ctrl+C`, `Ctrl+Z`, `Ctrl+S`, `Ctrl+Q`, and `Ctrl+P`
   arrive as ordinary keystrokes.
4. **Running foreground child commands (`termios` `n_tty` line
   discipline).**
   POSIX `termios` allows the shell to configure which single-byte
   control characters trigger kernel signals:
   - `tam-clam` configures **`VINTR` = `Ctrl+\` (`0x1C`)** -> **`SIGINT`**
     (**Break**), and disables `VQUIT` (`_POSIX_VDISABLE`) so `Ctrl+\`
     interrupts cleanly without dumping core.
   - `tam-clam` configures **`VSUSP` = `Ctrl+P` (`0x10`)** -> **`SIGTSTP`**
     (**Pause**).
   - Every local child process (`make`, `grep`, `ping`, `sleep`, `python`)
     inherits this PTY `termios` automatically with zero patches required.
     `Ctrl+C` and `Ctrl+Z` are **never** kernel signals locally; they
     belong to Copy and Undo everywhere.

## Hardware and console constraints

| Key class | Graphical terminal (`tam-last`, `foot`, `xterm`) | Linux console (`TERM=linux`) | Role in Tamlinux |
| --- | --- | --- | --- |
| **Plain special keys** (`Arrows`, `Home`, `End`, `Backspace`, `Delete`, `Tab`, `Enter`, `Escape`, `PageUp/Down`, `F1`-`F12`) | Reliable | Reliable | Everyday single-step navigation, delete, submit, complete, dismiss |
| **`Shift` + navigation** (`Shift+Left/Right/Home/End`, `Shift+Tab`) | Reliable | Not distinguished from unmodified arrows | Text selection (and reverse-Tab); `Alt` fallbacks on `TERM=linux` |
| **`Ctrl` + letter / `Ctrl+\`** | Reliable (22 clean letters + `Ctrl+\`) | Reliable (same 22 letters + `Ctrl+\`) | Primary command tier and `termios` Break/Pause |
| **`Ctrl` + navigation** (`Ctrl+Left/Right/Home/End`, `Ctrl+Backspace/Delete`) | Reliable | Not distinguished | Word and buffer jumps, word delete; `Alt` fallbacks on `TERM=linux` |
| **`Alt` + letter / `Enter` / `Backspace` / punct** | Reliable (`ESC <char>`) | Reliable (`ESC <char>`) | Secondary / program-specific commands and `TERM=linux` equivalents |
| **`Ctrl+Shift` + letter** | Collides with `Ctrl+<letter>` in legacy encoding | Collides with `Ctrl+<letter>` | Avoid in default map (available via Kitty keyboard protocol later) |
| **`Alt` + `Left`/`Right`/`F1`-`F12`** | Reliable | Captured by Linux kernel (switches VTs) | Never bind in default map |
| **`Meta`** | Captured by compositor | Not sent | Compositor (`tam-pane`) only |

**The four legacy ASCII `Ctrl` collisions** (true on `TERM=linux` and in
legacy xterm encoding; `tam-last` can distinguish them later when Kitty
keyboard protocol is enabled):

- `Ctrl+H` == `Backspace` (`0x08`)
- `Ctrl+I` == `Tab` (`0x09`)
- `Ctrl+J` and `Ctrl+M` == `Enter` (`0x0A` / `0x0D`)
- `Ctrl+[` == `Escape` (`0x1B`)

That leaves **22 clean `Ctrl+<letter>` slots** across every terminal and
the Linux console:

`A B C D E F G K L N O P Q R S T U V W X Y Z`

### Physical keyboard availability (every key across keyboard classes)

Tamlinux targets everything from full-size 104/105-key desktop keyboards
to compact laptops, Macs, Chromebooks, and vintage hardware. The table
below shows which physical keys can be relied on everywhere versus which
should be treated as optional aliases:

| Key / key group | Full-size PC (104/105) | TKL (87/88) | PC Laptop (13–15") | Mac / MacBook | Chromebook | 60% Compact | Pre-1995 (Model M) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **`A`-`Z`, `0`-`9`, punct, `Space`, `Enter`, `Tab`, `Backspace`, `Escape`** | Yes | Yes | Yes | Yes | Yes | Yes | Yes |
| **`Left Shift` / `Right Shift`** | Yes | Yes | Yes | Yes | Yes | Yes | Yes |
| **`Left Ctrl`** | Yes | Yes | Yes | Yes | Yes | Yes | Yes |
| **`Right Ctrl`** | Yes | Yes | Usually | Often no | Yes | Usually | Yes |
| **`Left Alt`** (`Option` on Mac) | Yes | Yes | Yes | Yes | Yes | Yes | Yes |
| **`Right Alt`** (`AltGr` on ISO) | Yes (`AltGr` ISO) | Yes (`AltGr` ISO) | Yes (`AltGr` ISO) | Yes (`Option`) | Yes | Usually | Yes |
| **`Left Meta`** (`Win` / `Cmd` / `Search`) | Yes | Yes | Yes | Yes (`Command`) | Yes (`Search` in Caps slot) | Yes | **No** |
| **`Right Meta`** (`Win` / `Cmd`) | Usually | Usually | **Rare** | Yes (`Command`) | **No** | Often no (`Fn`) | **No** |
| **`Caps Lock`** | Yes | Yes | Yes | Yes | **No** (`Search`) | Yes | Yes |
| **`Menu`** (`KEY_COMPOSE`, between Right Alt & Right Ctrl) | Common | Common | **Rare** | **No** | **No** | **No** | **No** |
| **`Arrows`** (`Up`, `Down`, `Left`, `Right`) | Yes | Yes | Yes | Yes | Yes | `Fn` layer | Yes |
| **`Delete`** (forward delete) | Yes | Yes | Yes | `Fn+Backspace` | `Alt+Backspace` | `Fn` layer | Yes |
| **`Insert`** | Yes | Yes | Often `Fn`/no | **No** | **No** | **No** | Yes |
| **`Home`, `End`, `PageUp`, `PageDown`** | Yes | Yes | Mixed (dedicated or `Fn`) | `Fn+Arrows` | `Alt/Search+Arrows` | `Fn` layer | Yes |
| **`F1`-`F12`** | Yes | Yes | Yes (often `Fn`-locked) | Yes (`Fn`-locked) | `Search+1..=` | `Fn` layer | Yes |
| **`PrtSc`** (Print Screen) | Yes | Yes | Usually | **No** | Dedicated key | **No** | Yes |
| **`ScrLk`**, **`Pause` / `Break`** | Yes | Yes | **Rare** | **No** | **No** | **No** | Yes |
| **Numeric Keypad** (`NumLock`, `KP_0`-`KP_9`, `KP_*`, `KP_Enter`) | Yes | **No** | Only 15–17" | Full-size only | **No** | **No** | Yes |
| **Media / Hardware** (`XF86Audio*`, `XF86MonBrightness*`) | Mixed | Mixed | Yes | Yes | Yes | `Fn` layer | **No** |

**What this means for Tamlinux:**

- **Universal core baseline:** Every essential default binding relies
  only on keys present across PC, Mac, Chromebook, and laptop keyboards:
  letters, digits, punctuation, `Space`, `Enter`, `Tab`, `Backspace`,
  `Escape`, `Left Ctrl`, `Left Alt`, `Shift`, `Arrows`, and `Left Meta`
  (compositor only).
- **Never require right-side modifiers:** Do not require `Right Meta`,
  `Right Ctrl`, or `Right Alt` (which is `AltGr` on international ISO
  layouts and needed to type `@`, `{`, `}`, `\`, `|`).
- **Standard nav & function keys (`Delete`, `Home`, `End`, `PageUp`,
  `PageDown`, `F1`-`F12`):** Great for primary ergonomic bindings on
  full-size, TKL, and PC laptops, paired with `Ctrl`/`Alt` equivalents so
  MacBook, Chromebook, 60%, and `TERM=linux` users are never stranded.
- **Full-size-only keys (`Keypad`, `Menu`, `PrtSc`, `Insert`, `ScrLk`,
  `Pause`):** Valuable as convenient **optional aliases** (such as keypad
  workspace switching, `PrtSc` screenshot, or `Menu` for context/Tamlinux
  menu), never the sole binding for an essential action.
- **Never require `Meta` on `TERM=linux`:** The kernel console does not
  transmit `Meta` to applications, matching our rule that `Meta` belongs
  solely to `tam-pane`.
- **Optional `Caps Lock` -> `Meta` remap:** Covers pre-1995 keyboards
  (such as the IBM Model M) cleanly and matches Chromebook ergonomics.
- **Touch Bar MacBooks (2016–2020) and Chromebooks:** Touch Bar MacBooks
  have no physical `F1`–`F12` row (and a touch-strip `Escape`), while
  Chromebooks have no `Caps Lock` (`Search` occupies that slot). One-handed
  chord composing therefore never requires `F1`–`F12` and provides both
  `Caps Lock` (primary) and solo `Right Alt` tap (secondary).

## One-handed chord composing and sequences

To make every desktop and application shortcut reachable with one hand,
Tamlinux provides a sequential **Chord Composer, Sequences & Command Menu**
in both `tam-pane` (compositor-wide) and `tam-clam` (standalone on
`TERM=linux` or other compositors). In `tam-pane`, tap the **Chord key**,
then build a chord one key at a time, filter the menu, or enter a
sequence.

In a sequence, unmodified `Enter` at the untouched composer opens it,
unmodified `Backspace` goes back one step and unmodified `Escape` cancels
it. Fred settled `Enter` and `Escape` by trial on 2026-12-25 (KT4).
`tam-keys` is where a user finds and edits sequences.

| Role | Default physical key | Notes |
| --- | --- | --- |
| **Primary Chord key** | `Caps Lock` | Opens **Pluripotent** from `idle`; works on PCs, laptops, all MacBooks (including Touch Bar), and 60% boards. Configurable. |
| **Secondary Chord key** | Solo `Right Alt` (`Option`) tap | Press and release with no intervening key. Enters untouched **Chord Builder** directly (never toggles Caps Lock); covers Chromebooks and preserves `AltGr` when held with another key. Configurable. |

### Composer states (`tam-pane`)

The composer has five states (`idle`, `pluripotent`, `building`,
`sequence`, and `caps_lock`). **There are no timeouts in any state:** the
composer waits indefinitely until the user completes, steps back, cancels,
or a context reset occurs. Shared transition fixtures live in
[keys/fixtures/sequences/](fixtures/sequences/cases.txt).

| State | How it is entered | Next keys | Way out |
| --- | --- | --- | --- |
| **`idle`** | Startup, or after leaving the composer | All ordinary keys and held chords pass through normally. `Caps Lock` opens `pluripotent`. Solo `Right Alt` tap opens untouched `building`. | `Caps Lock` → `pluripotent`; solo `Right Alt` tap → untouched `building`. |
| **`pluripotent`** | `Caps Lock` from `idle`, or `Backspace` from `sequence` at depth 0 (when opened by `Caps Lock`) | **Unmodified `Enter` (`Return` / `KP_Enter`)** → opens `sequence` at depth 0. **`a`–`z`** → enters `caps_lock` and sends that letter uppercase. **Modifier (`Meta`, `Ctrl`, `Alt`, `Shift`)** → enters `building` and latches it. **`Up`/`Down`/`PageUp`/`PageDown`** → enters `building` and selects a menu command. **Mark/punctuation + typing key** → Compose handoff. **Other key (including unmodified `Escape`)** → enters `building` as pending key. **`Backspace`** → no-op. | `Caps Lock` (nothing ready) → `idle` (cancel); `a`–`z` → `caps_lock`; `Enter` → `sequence`; context reset → `idle`. |
| **`building`** | Solo `Right Alt` tap from `idle` or `caps_lock` (untouched), from `pluripotent` via modifier/nav/key, or `Backspace` from `sequence` at depth 0 (when opened by `Right Alt`) | **Unmodified `Enter` when untouched** (no latched modifier, no pending key, no filter, no selection) → opens `sequence` at depth 0. **Unmodified `Enter` when touched** → consumed no-op. **Modifier** → toggles latched modifier (`Ctrl+Esc` built here is a chord). **`Up`/`Down`/`PageUp`/`PageDown`** (no latched modifier) → moves menu selection. **Printable key** (no latched modifier) → appends to menu filter (or Compose handoff after a mark). **`Backspace`** (no latched modifier) → deletes one filter char, or clears pending key/selection. **Any key with a latched modifier** (including `Enter` or `Escape`) → sets pending chord primary key. | Opening key (`Caps Lock` or solo `Right Alt` tap): finishes a pending chord (checked in `tam-pane` first, forwarded to the focused app if unbound), runs a selected/filtered menu command, or cancels if nothing is ready; returns to `idle` (or `caps_lock` if opened from `caps_lock`). Context reset → `idle` (or `caps_lock`). |
| **`sequence`** | Unmodified `Enter` (`Return` / `KP_Enter`) at the untouched composer (`pluripotent` or untouched `building`) | **Matching prefix step** → appends the step and displays the next valid keys with their titles (or action ID if non-ASCII cannot be drawn). **Matching leaf step** → runs the action immediately and exits (sequences are prefix-free, so no extra confirmation tap is needed). **Unmatched key** → consumed no-op; stays at the current prefix with next keys visible so nothing leaks to the focused app. **Unmodified `Backspace`** → pops the last step; at depth 0, returns to the untouched composer (`pluripotent` if opened by `Caps Lock`, untouched `building` if opened by `Right Alt`). **Held modifier + `Escape`** (for example physical `Ctrl+Escape`) → exits `sequence` and dispatches/forwards as a chord, never as a sequence cancel. | Leaf completion → runs action and returns to `idle` (or `caps_lock`); **unmodified `Escape`** → cancels and returns to `idle` (or `caps_lock`); opening key (`Caps Lock` or solo `Right Alt` tap) → cancels and returns to `idle` (or `caps_lock`); `Backspace` at depth 0 → untouched composer; context reset → cancels to `idle` (or `caps_lock`). After any cancel or completion, the next key types normally. |
| **`caps_lock`** | `a`–`z` from `pluripotent` | `a`–`z` (unmodified) behave as if `Shift` were held; all other keys pass through normally. Solo `Right Alt` tap opens untouched `building` while remembering to return to `caps_lock`. | `Caps Lock` → `idle`. |

### Context resets and safety invariants

- **The mouse does not close it:** Moving the mouse while the composer is
  open changes neither the focused window nor the display. Clicking another
  window closes the composer.
- **`PrtSc` photographs it:** Without a modifier, `PrtSc` takes a screenshot
  at once with the composer in the picture, and the composer stays as it was.
  It is the one key that does not wait for the opening key. With a modifier
  it is a chord to confirm.
- **Context resets:** Focus change, screen lock, keymap change, or
  action-file reload clears `pluripotent`, `building`, and `sequence`
  immediately without firing any action, returning to `idle` (or
  `caps_lock` if opened from `caps_lock` via solo `Right Alt`).
- **Modified `Escape` is always a chord:** Whether held physically
  (`Ctrl+Escape`) or latched in `building` (`Caps Lock → Ctrl → Escape →
  Caps Lock`), a modified `Escape` is never treated as a sequence cancel.
- **No timeouts:** Neither chords nor sequences expire on a timer.
- **Caps Lock stays Caps Lock:** `Caps Lock` followed by `a`–`z` in
  `pluripotent` still enters `caps_lock` and types an uppercase letter.

### Rule changes from 1.9.0

Compared with the 1.9.0 three-state composer:

- **Changed:** Unmodified `Enter` (`Return` / `KP_Enter`) at the
  *untouched* composer (`pluripotent` or untouched `building`) now enters
  **Sequence** mode instead of doing nothing. When the composer is already
  touched (filter, selection, or pending key), unmodified `Enter` remains
  a no-op; with a latched modifier, `Enter` still supplies the chord key.
- **Added:** The `sequence` state, with unmodified `Escape` to
  cancel, unmodified `Backspace` to step up (and return to the untouched
  composer from depth 0), opening-key cancel, immediate completion on
  prefix-free leaves, and stay-at-prefix on unmatched keys.
- **Unchanged:** `Caps Lock` + `a`–`z` for Regular Caps Lock, solo
  `Right Alt` tap, held `AltGr`, shifted marks / Compose handoff, menu
  navigation and filtering, modified `Escape` as a chord, opening-key
  confirm/cancel in `building`, and zero timeouts.

### Standalone `tam-clam` (`TERM=linux` / SSH)

Over a plain TTY, bare modifier presses send no bytes. Inside `tam-clam`'s
unified chord composer and command menu (`chord-compose` / `Ctrl+E`),
**`Tab`** cycles latched modifiers (`Ctrl+`, `Alt+`, `Shift+`, `Ctrl+Shift+`,
`Alt+Shift+`, none) without relying on function keys, while `Up`/`Down` +
`Enter` or substring filtering runs any named widget. Eligible text
actions and sequences from this machine's action files also appear in the
`Ctrl+E` menu; `Tab`, arrows, `Enter`, `Escape`, and empty `Backspace`
keep their existing prompt and menu behavior.

## Standard `Ctrl` map (decided 2026-11-23)

Every `Ctrl` chord has **one** meaning across all Tamlinux programs (no
double-acting `Ctrl` codes).

| Key | Action | Mnemonic | Meaning across Tamlinux |
| --- | --- | --- | --- |
| `Ctrl+A` | `select-all` | **A**ll | Select entire prompt, buffer, or list |
| `Ctrl+B` | *(reserved)* | — | Reserved for future universal action |
| `Ctrl+C` | `copy` | **C**opy | Copy selection (or current line if nothing selected); terminal selection in `tam-last` |
| `Ctrl+D` | `close` | **D**one | Close current buffer, pane, or tab |
| `Ctrl+E` | `execute` | **E**xecute | Open named-command palette to search and run any action by name |
| `Ctrl+F` | `find` | **F**ind | Find in current surface (buffer, page, file list, or `tam-clam` history) |
| `Ctrl+G` | `guidance` | **G**uidance | Show contextual keybinding guidance / help everywhere; a plain `g` does too where letters are not typed |
| `Ctrl+K` | `kill-line` | **K**ill line | Discard current line (clears current prompt in `tam-clam`; deletes line in `tam-edit`) |
| `Ctrl+L` | `clear-screen` | c**L**ear | Clear / redraw screen |
| `Ctrl+N` | `new` | **N**ew | New file, buffer, or item |
| `Ctrl+O` | `open` | **O**pen | Open file or item |
| `Ctrl+P` | `pause` | **P**ause | Suspend running foreground child (`termios` `VSUSP` -> `SIGTSTP`) |
| `Ctrl+Q` | `quit` | **Q**uit | Quit current Tamlinux program (including `tam-clam` on an empty prompt) |
| `Ctrl+R` | `replace` | **R**eplace | Find and replace (editable surfaces only; never reload) |
| `Ctrl+S` | `save` | **S**ave | Save current buffer or document (`IXON` disabled in raw mode) |
| `Ctrl+T` | *(reserved)* | — | Reserved for future universal action |
| `Ctrl+U` | `update` | **U**pdate | Reload / refresh current view from disk or source (`tam-file`, `tam-view`, `tam`, etc.) |
| `Ctrl+V` | `paste` | paste (**V**) | Paste from clipboard (replacing selection if any; bracketed paste in `tam-last`) |
| `Ctrl+W` | *(reserved)* | — | Reserved for future universal action |
| `Ctrl+X` | `cut` | cut (**X**) | Cut selection (or current line if nothing selected) |
| `Ctrl+Y` | `redo` | redo (**Y**) | Redo last undone edit (works on `TERM=linux` where `Ctrl+Shift+Z` collides with `Ctrl+Z`) |
| `Ctrl+Z` | `undo` | undo (**Z**) | Undo last edit |
| `Ctrl+\` | `break` | break (`\`) | Interrupt running foreground child (`termios` `VINTR` -> `SIGINT`; `VQUIT` disabled) |

## Complete command inventory

### 1. Universal editing and navigation (shell, editor, inputs, pager)

- **Cursor movement:**
  `char-left` (`Left`), `char-right` (`Right`),
  `word-left` (`Ctrl+Left`), `word-right` (`Ctrl+Right`),
  `line-start` (`Home`), `line-end` (`End`),
  `buffer-start` (`Ctrl+Home`), `buffer-end` (`Ctrl+End`),
  `line-up` (`Up`), `line-down` (`Down`),
  `page-up` (`PageUp`), `page-down` (`PageDown`)
- **Selection:**
  `select-char-left` (`Shift+Left`), `select-char-right` (`Shift+Right`),
  `select-word-left` (`Ctrl+Shift+Left`), `select-word-right` (`Ctrl+Shift+Right`),
  `select-line-start` (`Shift+Home`), `select-line-end` (`Shift+End`),
  `select-all` (`Ctrl+A`), `toggle-mark` (`Alt+M`, selection toggle for
  `TERM=linux` and keyboard-only selection)
- **Clipboard and undo:**
  `cut` (`Ctrl+X`), `copy` (`Ctrl+C`), `paste` (`Ctrl+V`),
  `paste-prev` (cycle clipboard history),
  `undo` (`Ctrl+Z`), `redo` (`Ctrl+Y`).
  In terminal programs (`tam-clam`, `tam-edit`, `tam-view`, `tam-file`),
  `cut` and `copy` always sync to the Wayland system clipboard via **OSC 52
  write** (when running under `tam-last` / `foot`) and fall back to an
  internal clipboard buffer on `TERM=linux`. `tam-last` keeps **OSC 52
  read** disabled by default; pasting into a terminal uses bracketed paste
  from `tam-last`.
- **Direct deletion:**
  `delete-char-left` (`Backspace`), `delete-char-right` (`Delete`),
  `delete-word-left` (`Ctrl+Backspace`), `delete-word-right` (`Ctrl+Delete`),
  `kill-line` (`Ctrl+K`),
  `delete-to-line-start`, `delete-to-line-end`
- **Search, refresh, palette, guidance, and mode control:**
  `find` (`Ctrl+F`), `find-next`, `find-prev`,
  `replace` (`Ctrl+R`), `update` (`Ctrl+U`),
  `execute` (`Ctrl+E`), `guidance` (`Ctrl+G`),
  `cancel-mode` (`Escape`)

### 2. Shell-specific (`tam-clam`)

- **Line and prompt control:**
  `accept-line` (`Enter`), `insert-newline` (`Alt+Enter`),
  `kill-line` (`Ctrl+K`, clears current prompt buffer),
  `quit` (`Ctrl+Q`, exits `tam-clam` on empty prompt),
  `clear-screen` (`Ctrl+L`), `open-in-editor` (`Alt+E`),
  `comment-line`, `insert-verbatim`
- **Foreground child control (`termios`):**
  `break` (`Ctrl+\` -> `VINTR` / `SIGINT`; `VQUIT` disabled),
  `pause` (`Ctrl+P` -> `VSUSP` / `SIGTSTP`)
- **History:**
  `up-or-history-prev` (`Up`), `down-or-history-next` (`Down`),
  `find` (`Ctrl+F`, history search), `insert-last-arg`
- **Completion and suggestions:**
  `complete-next` (`Tab`), `complete-prev` (`Shift+Tab`),
  `accept-suggestion` (`Right` at end of line),
  `accept-suggestion-word` (`Ctrl+Right` at end of line)

### 3. Editor, file manager, and viewer actions (`tam-edit`, `tam-file`, `tam-view`, `tam`)

- **Shared document actions:** `save` (`Ctrl+S`), `save-as`,
  `open` (`Ctrl+O`), `new` (`Ctrl+N`), `close` (`Ctrl+D`),
  `quit` (`Ctrl+Q`), `update` (`Ctrl+U`), `replace` (`Ctrl+R`),
  `goto-line`, `duplicate-line`, `toggle-comment`
- **Read-only single-key shortcuts (`tam`, `tam-view`):** Alongside
  `PageUp`/`PageDown`, `Arrows`, `Home`/`End`, and all universal `Ctrl`
  bindings, read-only surfaces support:
  - `Space` — page down (`page-down`)
  - `b` — page up / **b**ack (`page-up`)
  - `/` — find (`find`, alias for `Ctrl+F`)
  - `n` / `Shift+n` (`N`) — next / previous search match (`find-next` / `find-prev`)
  - `g` — guide (`guidance`, alias for `Ctrl+G`)
  - `q` — quit (`quit`, alias for `Ctrl+Q`)
  - `g` and `q` work the same in every program that types text only in
    a find, filter or prompt, such as `tam-file`

### 4. `TERM=linux` and compact-keyboard `Alt` fallbacks

Because `TERM=linux` cannot distinguish `Ctrl+Nav` or `Shift+Nav` from
plain navigation (and MacBook, Chromebook, and 60% keyboards lack
dedicated `Delete`/`Home`/`End` keys), every Tamlinux text program also
supports these `Alt` equivalents everywhere:

| Action | Graphical primary | `Alt` fallback | Mnemonic |
| --- | --- | --- | --- |
| `word-left` / `word-right` | `Ctrl+Left` / `Ctrl+Right` | `Alt+,` / `Alt+.` | `<` / `>` physical keys |
| `buffer-start` / `buffer-end` | `Ctrl+Home` / `Ctrl+End` | `Alt+<` / `Alt+>` | Same keys with `Shift` |
| `delete-word-left` / `delete-word-right` | `Ctrl+Backspace` / `Ctrl+Delete` | `Alt+Backspace` / `Alt+D` | Backspace / **D**elete word |
| `toggle-mark` (selection) | `Shift+Nav` | `Alt+M` | **M**ark selection anchor |

### 5. Terminal actions (`tam-last`)

- **Scrollback:** `scroll-page-up` (`Shift+PageUp`),
  `scroll-page-down` (`Shift+PageDown`), `scroll-up`, `scroll-down`
- **Zoom:** `zoom-in` (`Ctrl+=`), `zoom-out` (`Ctrl+-`),
  `zoom-reset` (`Ctrl+0`)
- **Clipboard & search:** `copy` (`Ctrl+C`, when cooked child runs or
  terminal selection active), `paste` (`Ctrl+V`, when cooked child runs,
  using bracketed paste), `terminal-search`

### 6. Compositor actions (`tam-pane`)

All compositor bindings live on `Meta`, `Meta+Shift`, and `Meta+Ctrl`
(`Meta+Alt` stays reserved for text macros per P29). Window resizing
supports **both** non-conflicting styles:

- **Modal Resize mode (`Meta+R`):** Enters a visibly highlighted resize
  mode where `Arrows` resize in normal increments, `Shift+Arrows` in
  **large** increments (bigger, like uppercase), and `Ctrl+Arrows` in
  **small** increments (tighter control); `Enter` or `Escape` exits
  Resize mode.
- **Direct punctuation chords:** `Meta+,`/`.` (horizontal) and
  `Meta+;`/`'` (vertical) for normal increments, `Meta+Shift+,`/`.`/`;`/`'`
  for **large** increments, and `Meta+Ctrl+,`/`.`/`;`/`'` for **small**
  increments.

## Terminal interface rules

Fred approved these on 2026-12-26, and changed the bottom row and questions
on 2026-12-27. They came with the design of the shared terminal
interface ([libtam P12](https://github.com/greenermoose/libtam/blob/dev/plans/P12-terminal-interface.md)).
They apply to the lists, views, menus and prompts of Tamlinux terminal
programs, as each program moves to the shared library.

### Screen and color

- One title row: program name, then the location or tabs.
- One bottom row: key hints at the left edge, the program's name and
  version (`tam-file v0.3.11`) at the right edge, and state after the
  hints. Prompts, questions and errors take this row. The hints begin
  `g Guide` and `q Quit`, or `Ctrl+G Guide` and `Ctrl+Q Quit` where
  letters are typed text; the guide holds the rest. In a narrow window
  the name goes first, then hints from the last one.
- Panes are divided by one line. Boxes are only for menus and help.
- The focused pane's current row is reverse video with `>`; other panes
  show `>` only. Marked rows have `*`. Color is never the only sign.
- Side panes close before text is cut. Below 20 by 5 the program says
  the window is too small.
- Programs name a color role, never a color: text, dim, title, current,
  marked, accent, warning, error, match, border. There are sets for 256
  colors, the eight console colors, and none (`NO_COLOR`).

### Keys in every list and view

| Key | Action |
| --- | --- |
| `Up` `Down`, `k` `j` | move one row |
| `PageUp` `PageDown`, `b` `Space` | move one page |
| `Home` `End` | first, last |
| `Enter` | open |
| `Right` `Left` | open or close a branch; else next or previous column |
| `v` | mark or unmark the row |
| `Ctrl+F`, `/`, then `n` `N` | find; next and previous |
| `Tab`, `Shift+Tab` or `Alt+I` | next or previous pane |
| `Alt+1` to `Alt+0`, `Alt+P` `Alt+N` | choose a tab |
| `g`; `Ctrl+G` where `g` is typed text | guide, over whatever is in front; again closes it |
| `Ctrl+E` | commands |
| `Escape` | close the overlay, prompt or search; never quits |
| `q`; `Ctrl+Q` where `q` is typed text | leave the view in front; quit from the first one |

Plain letters act only where no text is being typed. `Alt+[` and `Alt+]`
are never bound: they begin terminal control sequences.

### The guide key on the desktop

`Meta+G` belongs to the desktop, like every `Meta` key: `tam-pane` and,
on the console, `tam-balm`. A window or terminal program that takes part
opens its own Guide; otherwise the desktop or the host opens its own, and
a program that is not ours is sent no key. A locked cover does not answer
`Meta+G`. A bare console has no `Meta`; `g` and `Ctrl+G` serve there.

### What a Guide is

Every interactive program has one, drawn by `libtam-tui` in a terminal
and `atom_guide_open` in a window, not by code of its own.

- It goes over whatever is in front and changes nothing under it. Closing
  it gives back the prompt, dialog, focus and typed text as they were.
- Its header says "Guide", the task in hand, the program and its version,
  and has a close X.
- It teaches before it lists: a sentence or two on the task, then the keys
  in use, as rebound by the user. Choosing an entry runs nothing; `Ctrl+E`
  is the command menu.
- `/` or `Ctrl+F` searches it. `Enter` reads the program's offline User
  Guide page inside it. `Escape` goes back one step; `q`, `g`, `Ctrl+G` or
  the X close it.
- A lock or password surface keeps its Guide to itself: no offline page,
  no file read and no program started.

### Mouse

- Every visible control takes a click: rows, tabs, menu entries, hints
  and buttons.
- A click moves the current row; a click on the current row opens it.
  There is no timed double click.
- A right click opens the row's menu. In a text field it pastes.
- The wheel scrolls what is under the pointer.
- There is no middle click.
- A short document that returns to the shell leaves the mouse alone.

### Prompts and questions

- One line editor: cursor movement, word jumps, `Ctrl+A`, copy, cut,
  paste, undo, redo, `Ctrl+K`, history on `Up` and `Down`, completion on
  `Tab`.
- A question takes `y`, `n`, `Enter` for the marked answer, or `Escape`.
  `Tab` and the arrows move the mark between Yes and No.
  Where data can be lost or mail sent, `No` is marked. Pasted text never
  answers a question.

## Exceptions

Fred approved these on 2026-12-26. Review them before the first beta, at
the end of Tamlinux 0.9.

| Where | Keys | Reason |
| --- | --- | --- |
| desktop session | `Alt+Tab`, `Alt+Shift+Tab`, `Ctrl+F3`, `Ctrl+F4`, `Ctrl+F8`, `Ctrl+F12` | habit; no program receives them |
| `tam-balm` | `Meta` chords | it is the desktop layer on the console |
| `tam-pane` | `Ctrl+Alt+Shift+Backspace` (emergency quit) | hard to press by accident |
| `tam-clam` | `Ctrl+\` also discards the line at the prompt | "break" works with or without a command running |

## What the checker reads

`tools/idol-check` requires `keys/keybindings.md` where the source reads
keys, with `keys/README-keys` and a link to this standard. In that file
it reads the key columns of tables (headed `Key`, `Keys`, `Gesture`,
`Primary` or a fallback), list items that begin with a key, and `bind`
lines. It reports:

- `Meta` outside `tam-pane`, `tam-stem`, `tam-twig`, `tamlinux` and
  `tam-balm`;
- more than two modifiers, `Super`, or `C-`, `M-` and `^` notation;
- `Alt+Left`, `Alt+Right`, `Alt+F1` to `Alt+F12`, `Alt+[` and `Alt+]`;
- `Ctrl+H`, `Ctrl+I`, `Ctrl+J`, `Ctrl+M`, `Ctrl+[` and `Ctrl+Shift` with
  a letter;
- a `Ctrl` letter whose named action differs from the standard map, or a
  reserved letter that runs an action.

A program that prints its keys with `--binds` can be checked against what
it really does: `program --binds | lua tools/check-keys.lua --binds program`.
The checker does not otherwise compare the documents with the source.

## Action and binding file format

Every Tamlinux program shares one versioned, line-oriented actions file
format parsed, checked, and written through `libtam` (`libtam-actions`).
There are no generated copies. The complete normative specification lives
in [arch/keyboard-actions.md](../arch/keyboard-actions.md), and shared
valid/invalid test fixtures live in [keys/fixtures/](fixtures/expected.txt).

### Terms

- **Chord:** simultaneous keys, even when the one-handed composer builds
  it one key at a time (`Meta+Alt+m`, `Ctrl+S`).
- **Sequence:** ordered steps entered one after another (`m s`).
- **Compose:** ordered keysyms or dead keys converted to a UTF-8 string.
- **Macro:** an action that inserts named literal text or a template.

### File locations and precedence

1. System drop-ins: `<prefix>/share/tamlinux/actions.d/*.actions`
   (`/usr/lib/tamlinux/current/share/tamlinux/actions.d/` when packaged).
2. Local data drop-ins: `$XDG_DATA_HOME/tamlinux/actions.d/*.actions`. A
   same-named file here hides the system file completely.
3. User file: `$XDG_CONFIG_HOME/tamlinux/actions` (default
   `~/.config/tamlinux/actions`).

Drop-ins load in lexicographical basename order, followed by the user
file. Overrides require explicit `replace` or `unbind`.

### Syntax summary

```text
# Tamlinux keyboard actions
version 1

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

bind tam-clif.messages Up line-up
bind tam-clif.messages k line-up
bind tam-clif.compose Tab field-next replace
unbind tam-clif.messages chord q
```

- Canonical modifier order: `Meta+Ctrl+Alt+Shift+<Key>`.
- An `action <id> ... end` block has one `context`, zero or more triggers
  (`chord`, `sequence`, `compose`, `token`; zero triggers makes a
  search-only entry), and one payload (`text`, `template`, `command`, or
  `forward`).
- `text <<MARKER` ... `MARKER` holds literal multiline UTF-8; the newline
  before `MARKER` is not part of the text. Text is never executed, and
  typed `token` triggers only expand `text` or `template` in `editor`.
- `bind <context> <chord> <command> [replace]` is a shorthand whose ID is
  `<context>.<command>`; multiple `bind` lines for the same context and
  command merge into one entry with several triggers.
- `desktop` chords conflict with application chords whether or not they
  use `Meta`. More than two modifiers on a chord produces a warning; all
  structural, conflict, prefix, reserved-key, and version violations are
  errors that keep the last good action set active.

## Next steps

All initial standard-level decisions (modifier contract, physical keyboard
baseline, universal `Ctrl` map, `Ctrl+\` Break / `Ctrl+P` Pause, `Alt`
fallbacks, read-only single-key shortcuts, OSC 52 clipboard policy, and
`tam-pane` resize styles) are settled as of 2026-11-23. Individual
programs (`tam-pane`, `tam-last`, `tam-clam`, `tam`, `tam-edit`,
`tam-file`, `tam-view`) can now reference this standard from their own
`keys/keybindings.md` files and implement the shared `libtam` binding parser and
standard action map.
