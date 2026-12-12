# Dev workflow: TDD + code review + security review

Applies to every code change in this project: inside /feat-dev-loop, after /jira-plan-ticket,
and in plain conversation. Pure docs/config/typo changes may skip steps 2–4, never the test run.

1. **Understand** — read the acceptance criteria and test scenarios (feature doc in
   `docs/features/`, ticket, or the user's request). For a bug: first write a test that reproduces it.
2. **Red** — write tests derived from the acceptance criteria, including the unhappy paths. Run the
   project's `Test command:` (see CLAUDE.md). They must fail *for the right reason* — missing
   behaviour, not a syntax or import error.
3. **Green** — write the smallest code that makes them pass. Run the full suite.
4. **Refactor** — clean up; the suite stays green.
5. **Code review** — run `/code-review` on the uncommitted changes. Fix real findings, re-run tests.
6. **Security review** — run `/security-review`. If it does not pick up the uncommitted changes,
   review the diff yourself against the Security section of `code_guidelines.md` (if the project
   has none: input validation, authorization, secrets, injection, file paths, shell calls).
   Fix findings, re-run tests.
7. **Commit** — one commit per feature with tests + code, only when green. Report: tests added,
   review findings and how each was handled.

## User-facing changes (UI)

A change is user-facing when it adds or changes something people see or touch: a page, screen,
component, widget, layout, styles, copy, or a landing/marketing page. Decide from the request and
the files involved (e.g. `src/ui`, `lib/ui`, `components/`, `*.tsx`, `*.vue`, `*.svelte`, Flutter
widgets, CSS/Tailwind). Pure logic, API or data changes are not.

For user-facing changes, before step 2:
- **Find the design system:** `DESIGN.md` (project root, or e.g. `design/DESIGN.md`) and `PRODUCT.md`.
- **Missing?** Tell the user in one line: "No DESIGN.md here — UI changes have no design system to
  align to. You could run `/impeccable init` to create one." Ask whether to continue without it.
  In an autonomous run (/feat-dev-loop) don't stop: follow the existing styles and flag it in the summary.
- **Present?** Read the token section and the parts relevant to this change (it can be long — don't
  load all of it). Then:
  - use only its colours, fonts, spacing, radii and components — no new off-system values;
  - reuse existing components before creating new ones; a genuinely new pattern gets added to
    `DESIGN.md` in the same commit;
  - keep it accessible (contrast, focus states, labels) and responsive.

After step 4, for user-facing changes: look at the rendered result (browser or screenshot, at mobile
and desktop width). In step 5, also run `/impeccable audit` on the changed screens and fix real
findings. Use the full `/impeccable` flow only for new pages or redesigns, not for every feature.

## Rules
- Never weaken, skip or delete an assertion to get green. If a test contradicts the spec, stop and ask.
- A feature is not done without tests and both reviews.
- **Implementation style — ponytail:** if the `ponytail` skill is installed, use it for steps 3–4
  (smallest complete change, reuse before adding, no speculative code). This workflow overrides its
  test minimum: every acceptance criterion gets its test. Not installed? Same principle anyway:
  keep the implementation minimal, never the tests.
- Report honestly: if a step was skipped, say which one and why.
