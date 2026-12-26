# The standard layout

This is the set `tools/idol-check` checks. The script keeps its own copy
of these lists; change both in the same commit.

## Required in every repository

    README              plain text; ends WHERE THINGS ARE; names the
                        tam-idol version it follows
    COPYRIGHT           our notice, and the notices of code we took
    LICENSE             GNU GPL version 3, unchanged
    VERSION             one line, the current version
    ROADMAP.md          milestones with version numbers
    UPSTREAM.md         code taken from other projects
    AI-BLAME.md         how AI work is recorded
    .gitignore          build output

    arch/README-arch
    bugs/README-bugs
    ideas/README-ideas
    plans/README-plans
    reviews/README-reviews
    work/README-work
    work/WHATNOW

No repository has a docs/ai/ folder. Records written before the
work/ cutover live in work/history/, read-only and not indexed.

## Required where the repository keeps reference clones

    ideas/sources            one clone per line
    tools/pull-references    clones or updates them

## Required in a repository with code

    Makefile        targets: all (the default), test, install,
                    uninstall, clean; PREFIX defaults to $HOME/.local;
                    exposes TIMING ?= 1 per arch/make-standard.md
    src/            the source (corpus repositories with knowledge/
                    and Makefile need tests/ but not src/ or playpen/)
    tests/          what make test runs
                    tools/idol-check --waits lists possible pauses for review
    playpen/        fun ways to test and play with the program
                    (with playpen/README-playpen; compiled binaries are
                    built locally and gitignored, never tracked in Git)

`include/` and `tools/` are added when the project needs them. When
`playpen/` exists, it has `playpen/README-playpen`, and compiled demo
binaries are kept out of Git via `.gitignore`. Legacy `sandbox/`
directories are renamed to `playpen/`.

## Shared keybinding standard

tam-idol maintains the shared standard in `keys/keybindings.md`, with
`keys/README-keys` describing the folder. Each Tamlinux program with
keyboard bindings documents its program-specific bindings in
`keys/keybindings.md` (with `keys/README-keys`) and links to the
standard there. `tools/check-keys.lua`, run by `tools/idol-check`, checks
this and the banned keys listed under "What the checker reads" in the
standard.

## Roadmap standard

`arch/roadmap.md` defines the standard `ROADMAP.md` structure: a header
with `- **Current version:**` and `- **Progress:**`, a `## Phase summary`
table, optional `## Decided`, `## Phases and milestones` with per-phase
`### Phase PHxx:` headings linking to `plans/Pxx-<name>.md` and
`Version | Milestone | Status` tables, and `## How a milestone is done`.
`tools/idol-check` verifies the required sections and that every linked
phase plan exists.

## Records

    bugs/B<n>-<name>.md      one bug
    plans/Pxx-<name>.md      one phase or supporting plan
    reviews/R<n>-<name>.md   one review
    work/W<n>-<name>         one work session (plain text)
    work/ai-blame-standard.md optional; the public AI blame standard
                             (hosted in tamlinux)
    work/history/            records from before the cutover,
                             read-only; links may be repaired

## Branches

    dev     where work happens; agents push it freely
    main    moves only on Fred's word, as do tags and releases

## The README-<folder> rule

Everything above the line `IN THIS REPOSITORY` in a repository's
`README-<folder>` is the same as in tam-idol, word for word.
The section from that line on is the repository's own. Repositories
with legacy roadmap headings may still use the previous plans README
preamble, kept in `arch/legacy-plans-readme`.
