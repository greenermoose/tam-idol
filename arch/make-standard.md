# Tamlinux Make script standard

Apply this standard to every Tamlinux repository with a `Makefile`. Its
purpose is to keep a human developer informed of what is happening while
a target runs and how long each stage took to execute, across every
target in every repository.

## Scope and targets

Cover every developer-facing target in the repository's `Makefile`:

- Standard targets: `all` (the default), `test`, `install`, `uninstall`,
  and `clean`.
- Repository-specific targets that run multi-step work, such as `check`,
  `sanitize`, `corpus`, or `install-data`.

Group work into logical stages (for example: `Generate headers`,
`Compile`, `Link`, `Unit tests`, `Integration tests`, `Install`). Do not
wrap every individual `.o` compilation rule as its own stage; keep the
report short enough to scan at a glance.

## The `TIMING` flag

Every `Makefile` exposes a `TIMING` variable that controls the timing
report and is on by default:

```makefile
TIMING ?= 1
export TIMING
```

- `TIMING=1` (default): prints live progress lines with per-stage script
  run times and prints the concluding timing report at the end of the
  top-level `make` invocation.
- `TIMING=0`: omits the concluding timing report and writes no timing
  ledger. Live start and completion progress lines still print (without
  durations) so the developer can follow what is running.

Export `TIMING` so `make TIMING=0 <target>` propagates to nested
`$(MAKE)` calls.

## Script execution time only (exclude human wait time)

Stage durations and concluding totals measure **how long the scripts
ran**, never time spent waiting for a human to approve or confirm a
step.

- **Between stages (preferred):** Keep interactive approval prompts
  outside timed stages. Because the concluding total is computed from
  the union of active script execution intervals — not raw
  `session_end - session_start` wall clock — any pause waiting for human
  approval between stages contributes `0.00s`.
- **Inside a stage:** When an interactive script must pause mid-stage
  for human approval (such as a confirmation prompt or authorization
  gate), wrap that wait with `tools/make-timer.lua wait <cmd...>`. The
  helper records the excluded wait interval and subtracts it from both
  the stage's duration and the session's active script time.

## Live progress format

Output must be plain ASCII, readable on a kernel console without a
renderer, with no emojis (`arch/principles.md`).

When a stage starts and finishes:

```text
==> [start] Compile tam-last
==> [done]  Compile tam-last (1.42s)
```

When a stage fails with exit status `N`:

```text
==> [failed (2)] Unit tests (0.31s)
```

When `TIMING=0`, omit the `(X.XXs)` suffix.

## Concluding timing report

At the conclusion of the outermost `make` invocation, when `TIMING=1`
and at least one stage ran, print a plain-text summary table fitting
within 76 columns where stage names allow:

```text
============================================================================
Make Timing Summary (tam-last: test)
============================================================================
  Compile tam-last                                                    1.42s
  Build unit tests                                                    0.85s
  Unit tests                                                          0.31s
  Headless compositor check                                           2.18s
----------------------------------------------------------------------------
  Stage sum                                                           4.76s
  Active script time                                                  3.90s
============================================================================
```

Rules for the concluding report:

- **Print on failure too.** If a stage fails, mark it `[FAILED (N)]`,
  still print the summary table so the developer sees where time went
  before the failure, and exit with the failing status.
- **Sequential vs. parallel (`make -j`).** When stages ran sequentially
  (stage sum matches active script time), print a single
  `Total script time` line. When stages overlapped under `make -j`,
  print both `Stage sum` (sum of stage run times) and
  `Active script time` (merged union of active execution intervals).
  Neither figure includes human wait time.
- **Nested `$(MAKE)` invocations.** Only the outermost `make` starts a
  session and prints the concluding report. Sub-makes detect the active
  session environment (`TAM_MAKE_TIMING_FILE`), append their stages to
  the shared ledger, and do not reset it or print intermediate tables.
- **Parallel safety and `make clean`.** Append one short TSV row per
  stage using `O_APPEND` so concurrent `make -j` workers do not corrupt
  the ledger. Keep the session ledger in a temporary file removed on
  session exit, not inside `build/`, so `make clean` can delete `build/`
  without losing its own timing report.

## Tests are watched

A `session` whose label names `test`, `check` or `sanitize` watches its
stages. Nobody has to guess a time limit and wait for it.

- **Quiet.** After 2 seconds in which no process of the stage ran and none
  waited for a disk, the helper prints `[quiet]` and the process tree with
  what each process waits for.
- **Stalled.** After 5 such seconds (`TAM_STALL_LIMIT`) it stops the stage
  and fails it with status 124.
- **Too long.** A stage that is still busy after 300 seconds
  (`TAM_STAGE_LIMIT`) is stopped too.
- `TAM_MAKE_WATCH=0` turns this off, for a debugger.

A test session cannot gain root either: `pkexec` and `sudo` fail inside it.
A test that needs root belongs in a container or a virtual machine.

## Tests do not pause

A fixed wait hides a race. It is too short on a busy computer and wasted on
an idle one. Find what the code waits for and wait for that.

- **For something to happen:** read the pipe, `poll` the descriptor, wait for
  the process, or ask the program for its state. If it cannot say when it is
  idle, give it a way to say so.
- **For nothing to happen:** cause a later event that would arrive after the
  unwanted one, and check the order. Silence proves nothing.
- **For a deadline in the product:** make it a compile-time value
  (`#ifndef ASK_TIMEOUT_MS`) and build the test with a short one, or wrap the
  clock call in the test's link step.
- A polling loop is the last choice. It needs a limit and a failure message
  that says what did not happen.

If a wait in the product makes a test pass, the product has the bug.

Run `tools/idol-check --waits ../tam-balm ../tam-zest` from tam-idol to
find candidates for review. It searches tracked working files under
`tests/` (except `tests/vendor/`) and `src/**/check*.mjs` for common sleep
calls and shell commands. It skips typical comment and declaration lines.
It can miss wrappers and multi-line calls. Inspect each match to see what
the test is waiting for. A sleep inside a child used to test cancellation
may cost only the time it takes to cancel it.

The scan prints matching lines with their locations. It exits 0 with or
without matches and 2 on usage or Git errors. The usual layout check runs
separately.

## Tests run side by side

`each` runs commands at the same time, one per processor, and prints the
output of each when it ends. Use it for every set of test programs that do
not share a file, a port or a display:

```makefile
	@$(RUN_EACH) "Unit tests" $(TEST_BINS) "$(LUA) tests/cli.lua"
```

`JOBS` sets how many. Build stages take `$(PAR)`, which adds `-j` unless
`make` already runs with a job server.

## Reference helper and Makefile wiring

`tam-idol` provides a self-contained Lua 5.5 helper in
`tools/make-timer.lua` (following `arch/lua-modules.md`, with zero
external Lua module dependencies beyond `ffi`/`bit`). Copy
`tools/make-timer.lua` into a repository's `tools/` directory and wire
the `Makefile` using `LUA ?= lua`:

```makefile
LUA ?= lua
TIMING ?= 1
export TIMING

# The timer needs Lua 5.5 with the bit and ffi modules that tam-moon installs.
# Without them, or with "make MAKE_TIMER=", the same stages run without
# progress lines, times, stall checks or the block on sudo and pkexec in tests.
ifneq ($(origin MAKE_TIMER),command line)
MAKE_TIMER  := $(LUA) $(CURDIR)/tools/make-timer.lua
ifneq ($(shell TAM_MAKE_STAGE_WAIT_FILE= $(MAKE_TIMER) wait true >/dev/null 2>&1 && echo yes),yes)
MAKE_TIMER  :=
ifeq ($(MAKELEVEL),0)
$(warning no timing, stall checks or root block: $(LUA) cannot load bit and ffi; install tam-moon)
endif
endif
endif
RUN_SESSION  = $(if $(MAKE_TIMER),$(MAKE_TIMER) session,sh -c 'shift; exec "$$@"' _)
RUN_STAGE    = $(if $(MAKE_TIMER),$(MAKE_TIMER) run,sh -c 'shift; exec "$$@"' _)
RUN_EACH     = $(if $(MAKE_TIMER),$(MAKE_TIMER) each,sh -c 'shift; for c; do sh -c "$$c" || exit 1; done' _)
JOBS        ?= $(shell nproc)
PAR          = $(if $(findstring jobserver,$(MAKEFLAGS)),,-j$(JOBS))

.PHONY: all _all test _test install _install uninstall _uninstall clean _clean

all:
	+@$(RUN_SESSION) "my-repo: all" $(MAKE) --no-print-directory _all

_all:
	@$(RUN_STAGE) "Build binary" $(MAKE) --no-print-directory build/my-bin

test:
	+@$(RUN_SESSION) "my-repo: test" $(MAKE) --no-print-directory _test

_test:
	+@$(RUN_STAGE) "Build tests" $(MAKE) $(PAR) --no-print-directory $(TEST_BINS)
	@$(RUN_EACH) "Unit tests" $(TEST_BINS)

clean:
	+@$(RUN_SESSION) "my-repo: clean" $(MAKE) --no-print-directory _clean

_clean:
	@$(RUN_STAGE) "Remove build output" rm -rf build
```

The timer is optional. `bit` and `ffi` here are the Lua 5.5 modules that
tam-moon installs, not LuaJIT's. When the timer cannot start, `make` prints
one notice and runs the same stages without it, so a missing module never
stops a build. Those runs have no progress lines, times or stall checks,
and tests can reach `sudo` and `pkexec`. `make MAKE_TIMER=` does the same on
purpose, without the notice. Every `RUN_*` variable therefore needs a
fallback that drops the label and runs the command.

Prefixing the session recipe with `+` preserves the GNU Make jobserver
across recursive `$(MAKE)` calls under `make -j`.

A repository that already has its own timing helper (such as a Lua 5.5
helper in `tools/`) may keep it as long as it honors the same contract:
`TIMING ?= 1`, live progress lines, exclusion of human approval wait
time, nested-make propagation, failure reporting, and the concluding
timing summary.
