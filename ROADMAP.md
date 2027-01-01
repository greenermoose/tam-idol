# tam-idol roadmap

`tam-idol` is the exemplar Tamlinux repository defining the standard
layout, folder READMEs, keybinding rules, coding standards, roadmap format, and
`tools/idol-check`.

- **Current version:** `1.14.1` (branch `dev`)
- **Progress:** All 4 phases done. Later versions are described below the phases.
- **Versioning:** `VERSION` is the version of the standard; minor adds to
  or changes the standard, patch fixes wording or `tools/idol-check`
  without changing what a repository must have.

## Proposals awaiting confirmation

- [P06 — Workshop handoff](plans/P06-workshop-handoff.md). Try the
  tam-file approach in a second component and review both pilots with Fred
  before changing the standard.

## Phase summary

| Phase | Versions | Goal | Plan | Status |
| --- | --- | --- | --- | --- |
| **PH01** | 0.1.0–1.0.0 | Write down the standard and bring every Tamlinux repository up to it | [P01-standard.md](plans/P01-standard.md) | Done (2026-11-20) |
| **PH02** | 1.1.0–1.2.1 | Add optional `sandbox/` folder and shared `keys/keybindings.md` standard | [P02-sandbox-and-keybindings.md](plans/P02-sandbox-and-keybindings.md) | Done (2026-11-25) |
| **PH03** | 1.3.0 | Standardize `ROADMAP.md` format, enforce in `idol-check`, and roll out across all repos | [P03-roadmap-standard.md](plans/P03-roadmap-standard.md) | Done (2026-11-26) |
| **PH04** | 1.4.0 | Separate phase and plan IDs while supporting legacy roadmaps | [P04-phase-identifiers.md](plans/P04-phase-identifiers.md) | Done |

## Phases and milestones

### Phase PH01: The standard and initial rollout (0.1.0–1.0.0) — [P01-standard.md](plans/P01-standard.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **0.1.0** | Standard set, six `README-<folder>` templates, procedures in `README`, `tools/idol-check`, and `tam-clif` pilot | Done (2026-11-18) |
| **0.2.0** | Work history moves under `work/` (`W<n>-<name>` and `work/history/`); retire `docs/ai/` | Done (2026-11-20) |
| **0.2.1** | Allow `work/ai-blame-standard.md` in `tamlinux` and `tools/idol-check` | Done (2026-11-20) |
| **1.0.0** | Every Tamlinux repository passes `tools/idol-check`; branches unified on `dev`, `AI-BLAME.md` everywhere, and `tamlinux` reorganized | Done (2026-11-20) |

### Phase PH02: Sandbox and shared keybindings (1.1.0–1.2.1) — [P02-sandbox-and-keybindings.md](plans/P02-sandbox-and-keybindings.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **1.1.0** | Add optional `sandbox/` folder (`sandbox/README-sandbox`) and validate in `tools/idol-check` | Done (2026-11-21) |
| **1.2.0** | Add shared keybinding standard in `keys/keybindings.md` | Done (2026-11-25) |
| **1.2.1** | Move per-program keybinding documentation into `keys/keybindings.md` with `keys/README-keys` | Done (2026-11-25) |

### Phase PH03: Standard ROADMAP.md format (1.3.0) — [P03-roadmap-standard.md](plans/P03-roadmap-standard.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **1.3.0** | Define `arch/roadmap.md`, enforce `ROADMAP.md` structure and plan links in `tools/idol-check`, and update every repository | Done (2026-11-26) |

### Phase PH04: Separate phase and plan IDs (1.4.0) — [P04-phase-identifiers.md](plans/P04-phase-identifiers.md)

| Version | Milestone | Status |
| --- | --- | --- |
| **1.4.0** | Specify PHxx phase order and stable Pxx plan IDs, teach `idol-check` both formats, and migrate tam-idol and tamlinux | Done |

## Keybinding updates

Version 1.5.0 defines confirmation and cancellation by the opening key
for the compositor's one-handed chord composer.

## Playpen update

Version 1.5.1 renames `sandbox/` to `playpen/` (`playpen/README-playpen`)
and makes `playpen/` required in every repository with code. Compiled
playpen demos keep runnable binaries in `playpen/` while tracking only
source in Git (build artifacts are gitignored and removed by `make clean`).
`tools/idol-check` enforces `playpen/`, flags legacy `sandbox/`, and
rejects ELF binaries tracked by Git under `playpen/`.

## Coding standards

Version 1.6.0 adds a Coding Standards section to the README and includes
the [Tamlinux LuaJIT module standard](arch/lua-modules.md).

Version 1.7.0 adds the [Tamlinux C coding standard](arch/c-coding-standard.md).

Version 1.8.0 adds the [Tamlinux Make script standard](arch/make-standard.md)
and the copyable Lua 5.5 helper `tools/make-timer.lua`, requiring live
progress output and a concluding per-stage script timing report
(`TIMING ?= 1` by default, excluding human approval wait time).

Version 1.8.1 adds the `$HOME/.local/lib/lua/5.5/?.so` `package.cpath`
fallback to `tools/make-timer.lua` so stock `lua` works out of the box
on development workstations, teaches `tools/idol-check` to enforce
`TIMING` in Makefiles while allowing retired GitHub plan links and
`knowledge/` corpus repositories, and updates stale LuaJIT wording in
`README`. All 25 public Tamlinux repositories were brought up to 1.8.1
on `dev` (2026-12-18).

## Keyboard slices · [P05](plans/P05-keyboard-actions.md)

Specify actions, their file format and the sequence gestures once for every
program. Say "Do the next work slice for tam-idol" to continue.

| Version | Milestone | Status |
| --- | --- | --- |
| **1.9.0** | Specify actions and their file format (KB07) | Done (2026-12-24) |
| **1.10.0** | Specify sequences and cancelling (KB12) | Done (2026-12-24) |
| **1.11.2** | Let the Makefile template run without the timer when it cannot start (`arch/make-standard.md`) | Done (2026-12-26) |
| **1.11.1** | List test waits for review with `tools/idol-check --waits` | Done (2026-12-25) |
| **1.11.0** | Watch tests for stalls, run them side by side, and allow no fixed pauses (`arch/make-standard.md`) | Done (2026-12-25) |
| **1.10.1** | Settle the sequence keys after Fred's trial (KT4) | Done (2026-12-25) |

## Keybinding check

Tamlinux 0.9 slice NB05. Fred chooses the exceptions.

| Version | Milestone | Status |
| --- | --- | --- |
| **1.14.1** | `G`, `h` and `l` are not movement keys; `j` and `k` are | Done (2026-12-27) |
| **1.14.0** | `g` always means the guide: plain `g`, `Ctrl+G` where letters are typed, `Meta+G` everywhere on the desktop; plain `q` quits | Done (2026-12-27) |
| **1.18.0** | State what a Guide is and check that interactive programs have one | Done (2027-01-01) |
| **1.13.0** | Record the key exceptions Fred approved | Done (2026-12-26) |
| **1.12.0** | State the terminal interface rules and check key files and banned keys (`tools/check-keys.lua`) | Done (2026-12-26) |

## How a milestone is done

A milestone is done when its acceptance checks in the phase plan pass and
Fred has accepted the change. When a milestone lands, bump `VERSION`,
update the phase plan's status, and update this roadmap in the same
change.
