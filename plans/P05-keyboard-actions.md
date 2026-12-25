# P05 — Specify keyboard actions shared by the desktop and applications

**Status** — Done, 1.9.0 to 1.10.1 (2026-12-25).
[The existing standard](../keys/keybindings.md) still governs bindings.

## Goal

Let a user recognize one action across search, a held or built chord, a
sequence, Compose and a typed abbreviation. Application commands stay
local, and Meta+Alt chords stay reserved for user macros.

## Design

- Extend the standard's proposed `bind` lines. JSON has no comments and
  INI has no multiline text; users need both.
- Every program reads the same file through libtam. There are no
  generated copies to fall out of step.
- An entry has one action and any number of triggers. Only text expands
  from typed tokens. Text is never run.
- Distinguish physical codes, layout symbols and typed text.
- Keep the three-key ceiling, Caps letters, AltGr and one-handed access
  without timing.

## Slices

One prompt does one slice. Take the first `todo` slice whose needs are done.
The [slice
order](https://github.com/greenermoose/tamlinux/blob/dev/plans/P40-keyboard-actions.md#slice-order)
covers the other repositories. If other work has taken a version, use the
next free one and keep the KB number.

### KB07 — Specify actions and their file format (1.9.0)

- **Status:** done 2026-12-24, 1.9.0
- **Who:** agent
- **Needs:** none
- **Claim:** keys/keybindings.md, arch/, tests or fixtures folder, README
- **Do:** Extend the proposed bind lines into one versioned line format:
  comments, stable ID, title, context, triggers (chord, sequence, compose,
  typed token) and one action (text, template, command, forward). Text
  blocks hold literal multiline UTF-8. Require explicit unbind or replace.
  Name the user file and the system folder. Cover tam-clif's contexts.
  Supply good and bad fixtures with expected errors.
- **Check:** tools/idol-check on this repository. Read the example file
  aloud as plain text: every line should explain itself.
- **Done when:** Fixtures cover a held macro chord, a search-only entry, a
  Compose sequence, a token, app contexts, an alias collision, an ambiguous
  prefix, a reserved key and an unknown version. The standard says which are
  errors.

### KB12 — Specify sequences and cancelling (1.10.0)

- **Status:** done 2026-12-24, 1.10.0
- **Who:** agent
- **Needs:** KB07
- **Claim:** keys/keybindings.md, fixtures
- **Do:** Write the trial gestures. Enter at the untouched composer opens
  sequences. Escape cancels a sequence; a held or latched modifier with
  Escape is still a chord. Backspace goes up one step. No timeouts. Caps
  with a letter stays Caps Lock. Mark these as trial defaults until Fred's
  KT4.
- **Check:** tools/idol-check on this repository. Compare with every
  existing composer rule and list any that change.
- **Done when:** Each state names its next keys and its way out. The
  fixtures include entry, step, back, cancel and completion.

## Dependencies, risks and open points

An example in a plan does not reserve keys. No program needs the
standards checker at run time. Fred settled the gestures in KT4 on
2026-12-25: Enter opens a sequence, Escape cancels it, and the program
keeps the name tam-keys. 1.10.1 records it.
