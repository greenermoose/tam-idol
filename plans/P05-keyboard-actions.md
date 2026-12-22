# P05 — Specify keyboard actions shared by the desktop and applications

**Status** — Planned, 2026-12-21. No version assigned.
[The existing standard](../keys/keybindings.md) still governs bindings.

## Goal

Let a user recognize one action across search, a held or assembled chord,
an ordered sequence, Compose and a typed abbreviation. Keep application
commands local and reserve Meta+Alt keyboard chords for user macros.

## Work and acceptance

1. Define a stable ID, title, owner, contexts, typed triggers and one
   action per entry. Identify literal text, templates, commands, forwarded
   keys and modes distinctly. Only text can expand from typed tokens.
   Document physical names, codes, layout symbols and console aliases.
2. Agree with libtam and tam-keys on versioned data and diagnostics.
   Reconcile the proposed `bind` lines and tam-clif's `binds.ini` as
   inputs to the same model before standardizing a spelling. Require
   explicit unbind or replacement and preserve unrelated user entries.
3. Supply fixtures for held and built macro chords, a search-only entry,
   a Compose sequence, a token and app-local commands. Include an alias
   collision, overlapping prefixes, a disjoint context, an emergency key,
   a pointer button and terminal-reserved keys. Verify matching results
   from the checker, explorer and dispatch tests. No runtime dependency
   on the standards checker.
4. Before revising defaults, publish old and new gestures, any transition,
   help and regression tests. Keep the three-key ceiling per default
   chord, regular Caps letters, AltGr and one-handed access without timing.

## Dependencies, risks and open points

Tamlinux P40 coordinates the consumers. Reuse libtam fixtures to prevent
a second binding database. Settle sequence entry, cancellation including
composable Escape, the user-facing name and file grammar before adoption.
An example in a plan does not reserve keys.
