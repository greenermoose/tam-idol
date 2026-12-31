# P06 — Handing a Workshop design to another agent

**Proposed 2026-12-30.** The current standard remains 1.17.1. No version
is reserved. Try the workflow in a second component and bring the results
to Fred for confirmation before changing the standard.

## Goal

Fred can plan a comparison with Codex or Claude, have one agent build the
first pass and let another finish it from the checkout alone. The receiving
agent should know what to try, what is simulated and where to stop.

## Proposed convention

| Location | Responsibility |
| --- | --- |
| `plans/Pnn-subject.md` | Keep the design question, alternatives, shared tasks, acceptance criteria, gaps and dated decisions together. |
| `playpen/workshop/` | Optional home for runnable trials, instructions, common samples and local checks. Each subject has its own Workshop manifest and design folders. |
| `work/WHATNOW` | Point to the plan and name the first unfinished task. |
| `work/Wn-subject` | Record the session's results, failures and handoff. |

Use the existing playpen because the trial is a runnable demo with its
own build. A paper proposal needs only a plan. Avoid adding a general
top-level design folder or requiring empty directories. Link to existing
shipped Workshop catalogs in place.

## How to confirm it

1. **First pilot.** tam-file P07 at commit `24a6017` contains the first
   pass. See `plans/P07-file-viewer.md` and `playpen/workshop/WORKFLOW.md`
   in that checkout. The four designs ran in Workshop. The receiving
   agent's experience and Fred's evaluation remain open.
2. **Repeat in a second component.** When Fred requests another Workshop,
   use the same structure. Compare today's behavior with alternatives
   using identical samples. Commit the first pass and release claims.
   Give the next agent the repository, branch, revision, plan and stopping
   point. Keep the list of unfinished work in the plan.
3. **Test the handoff.** A different agent should be able to build and run
   the comparison, reproduce a gap, finish a task, repeat the checks and
   update the handoff without asking Fred to reconstruct the conversation.
   Record what was missing or duplicated and what had to change between
   components. Bring both pilots' results here for review.
4. **Ask Fred to confirm the convention.** Record his decision and date
   here. Choosing a UI design, authorizing product integration and adopting
   this repository convention are separate decisions.

## If confirmed

- Update `arch/layout.md` and the playpen, plan and work templates.
  Include one example handoff and a small baseline and variant sharing
  fixtures, with local Makefile targets for check, run and clean.
- Reuse Workshop's manifest format and validators. Have `tools/idol-check`
  check plan links, instructions, manifest paths and tracked binaries only
  where applicable. Keep graphical execution optional. Test a repository
  without trials, a valid example and broken examples.
- Version the change as a minor standard update and record it in the
  roadmap. Let repositories adopt the templates on their normal schedule.
