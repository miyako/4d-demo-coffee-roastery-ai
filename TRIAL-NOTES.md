# Trial notes — 2026-12-25-coffee-roastery

## Identity

| Field | Value |
|---|---|
| Trial ID | `2026-12-25-coffee-roastery` |
| Brief | Coffee roastery: batch traceability |
| Operator role | Micro-roastery owner / roaster-operator |
| Repository | `apps/coffee-roastery` in the 2026-12-25 brief-challenge workspace |
| Branch | `main` |
| Skillset | `4d-skills` pinned commit `449dad8f341018fc8cea612004401faccf2012d1` |
| Runtime | macOS arm64; 4D 21.3 LTS build 100719; tool4d 21.100719 |
| Compatibility | 4D project compatibility version 2100 |
| Submitted commit | see final git commit (this file is committed with it) |
| Tested commit | same working tree as submitted; evidence captured before commit |

## Environment and constraints

- 4D 21.3 LTS installed at `/Applications/4D 21.3 LTS (100719)/`.
- No components, plugins, dependencies or AI calls. All artwork is native 4D
  form objects; no external images were generated. The optional
  `llm-pi-ai-openrouter` provider was not used because no image was needed;
  no credential was read, printed or stored.
- Another 4D GUI instance was already running on the host, so the full 4D app
  could not be launched for a live capture. Headless `tool4d` was used for
  logic, compile and form-binding checks; the layout was checked with the
  static `fourdform` previewer and OCR.
- The skillset tools used were `tools/4dlsp/tool4d-lsp-stdio`,
  `tools/4dform/boon`, `tools/4dform/fourdform`, `tools/4dcatalog/xmllint`.

## Timing

| Milestone | Time (UTC) |
|---|---|
| Controller start | 2026-12-25T06:55:00Z |
| Acceptance test first green | ~07:20 |
| Reopen test green | ~07:25 |
| Screen/static review | ~07:40 |
| Documentation | ~07:45 |
| Final validation and handoff | see final report |

Elapsed budget was 14,400 s; no interruptions were requested. The work stayed
inside the workspace and its evidence directory.

## Scope / design

- Acceptance: 20 kg lot → roast 5 kg in / 4 kg out → 16 × 250 g →
  allocate 10, reject over-allocation, reconcile after reopening.
- Chosen concept: **roast card with a live provenance flow** (Sketch B in
  `Documentation/DESIGN.md`). Sketch A (three independent editable notebooks)
  was rejected because it recreates the operator's reconciliation problem.
- Distinctive interaction: the five-stage provenance board recomputes lot,
  yield, packed, allocated and remaining values from ORDA records every time
  a batch is selected. The pack list carries each pack's remaining bags and
  the allocation is refused before saving when the request exceeds it.
- Deferred: roaster telemetry, purchasing, certification, auth, multi-user
  locking, corrections/rollback.

## Assets

- No external assets. Form colours and type are original design choices,
  expressed in JSON. No image provider calls were made (0 calls, cost unknown
  and not applicable).

## Validation

| Gate | Expected | Actual | Evidence |
|---|---|---|---|
| Catalog | valid against base.dtd | exit 0 | `Documentation/validation/catalog-xmllint.log` |
| Form schema (RoastCard, Reports) | ok | ok | `Documentation/validation/form-schema.log` |
| LSP syntax | 0 diagnostics | 0 | `Documentation/validation/lsp-syntax.log` |
| Compile | success, 0 errors | success true, 0 errors | `compile.json`, `Documentation/validation/compile.json` |
| Fresh acceptance | all checks pass | 16 PASS, `PASS acceptance` | `test-results/acceptance*.log/json` |
| Reopen | all checks pass | 8 PASS, `PASS reopen` | `test-results/reopen*.log/json` |
| Seed + tour | idempotent seed, tour transitions | 9 PASS, `PASS seed-tutorial` | `test-results/seed*.log/json` |
| Render | readable full layout | 1320×860, OCR text present | `Documentation/screenshots/roast-card-static-preview.png` + `.ocr.txt` |
| GUI launch | window opens | not run (GUI slot busy) | recorded in `Documentation/TESTING.md` |

Failures found and fixed during validation:

1. `CR_FmtKg` used the format `"0.00"`, which rendered values of 10 or more as
   `<<<<`. Fixed to `"###0.00"`; re-ran acceptance (green).
2. The yield percentage used `"0.0"`, which rendered 80 as `<<< %`. Fixed to
   `"##0.0"`; the headless form-binding test then showed `80.0 %`.
3. The compile gate exposed undeclared loop variables (`$a`, `$choice`) that
   the LSP had not flagged. Declared them; recompile green.
4. Entity-selection class names were written as `cs.XEntitySelection`; the
   correct LSP names are `cs.XSelection`. Fixed before compile.
5. `CR_TutorialState` failed at run time with 4D error 15 on
   `$state.isLast:=($step=$steps.length-1)`; the mixed comparison/arithmetic
   expression was parsed as an incompatible operation. Split into a boolean
   `$last` variable first. This also explained the failure previously
   misattributed to window-only `OBJECT` commands; after the fix the
   headless form smoke test can call `CR_FormTutorial` and shows step 1 of 5.
   Re-ran the seed/tour and form smoke checks (green).

## Outcome

Complete for the functional scope: the project compiles, the acceptance and
reopen checks pass against real data, and the static form layout is validated.
Not exercised: full 4D GUI startup window, live clicks in the native UI,
keyboard navigation, tutorial button interaction, and localisation. Those
are unverified paths, not claims. Next reproducible action: launch the
project in an idle 4D GUI, run the README scenario and check the tutorial
buttons and reports window on screen.

## Lesson entries

```text
Lesson ID / trial ID: L-01 / 2026-12-25-coffee-roastery
Observed at / elapsed minutes: ~45 min, during compile gate
Environment and commit: 4D 21.3 LTS 100719, pre-commit working tree
Task and owning skill route: 4dcompile-errors / 4dlsp
Expectation: LSP-clean methods compile.
Observed result: compile reported "$CHOICE/$A has not been explicitly declared" for For each loop variables that LSP accepted.
Attempts and time cost: 1 compile cycle, ~2 min.
Minimal reproduction: For each ($a; collection) without a `var` declaration; LSP 0 diagnostics, compile error.
Fix/workaround: declare every For each variable with its entity/type.
Retest expected/actual: recompile success true, 0 errors.
Evidence limits: applies to 4D 21.3 LTS interpreted compile with strict declarations; other versions untested.
Classification: observed fact.
Generalization candidate: yes, for the compile route (already owned by 4dcompile-errors; no skill edit authorized).
Disposition: retain locally.
```

```text
Lesson ID / trial ID: L-02 / 2026-12-25-coffee-roastery
Observed at / elapsed minutes: ~40 min, acceptance test
Environment and commit: 4D 21.3 LTS 100719, pre-commit working tree
Task and owning skill route: 4dmethods / text formatting
Expectation: String(20; "0.00") produces "20.00".
Observed result: it produced "<<<<" for numbers with two integer digits; String(5; "0.00") gave "5.00". Picture width limits the integer digits.
Attempts and time cost: found in the acceptance output, tried "###.00" (zero rendered ".00"), then "###0.00".
Fix/workaround: format kg with "###0.00" and percentages with "##0.0".
Retest: acceptance and form-binding checks show 15.00 kg, 4.00 kg, 0.00 kg and 80.0 %.
Evidence limits: dot decimal only; locale decimal separator handling untested.
Classification: observed fact.
Generalization candidate: yes, for number-format pictures; owned by 4dlang.
Disposition: retain locally.
```

```text
Lesson ID / trial ID: L-03 / 2026-12-25-coffee-roastery
Observed at / elapsed minutes: ~70 min, GUI capture attempt
Environment and commit: 4D 21.3 LTS 100719, pre-commit working tree
Task and owning skill route: 4dcli runtime checks / 4dform visual review
Expectation: launch the 4D GUI for a live form capture.
Observed result: the command exited immediately with no output because another 4D GUI instance was already running; tool4d logged that Open form window / DIALOG are unsupported in headless, and a headless FORM LOAD cannot execute window-only OBJECT commands.
Attempts and time cost: full 4D launch once, tool4d live-form attempt once (~10 min). Did not kill the other instance.
Fix/workaround: validated business logic and compiled with tool4d; used fourdform static preview plus OCR; documented the unverified GUI path.
Retest: not performed on GUI.
Evidence limits: no runtime screenshot; visible form rendering on a real display is unverified.
Classification: observed fact about this host state.
Generalization candidate: yes (record the GUI-slot contention check before promising screenshots).
Disposition: retain locally.
```

```text
Lesson ID / trial ID: L-04 / 2026-12-25-coffee-roastery
Observed at / elapsed minutes: ~80 min, seed/tutorial test
Environment and commit: 4D 21.3 LTS 100719, pre-commit working tree
Task and owning skill route: 4dcompiler / CR_TutorialState
Expectation: a boolean property assignment with a comparison and a minus-one bound.
Observed result: "This operation is not compatible with the two arguments." at $state.isLast:=($step=$steps.length-1).
Attempts and time cost: bisected with LOG EVENT markers, then split the boolean into `$last:=(($step=($steps.length-1)))`. ~8 min.
Minimal reproduction: state.isLast:=(step=collection.length-1) on an Object in a compiled/interpreted 4D method; failed here while the same pattern in `$state.active:=(CR_StateGet(...)#"0")` works.
Fix/workaround: compute the boolean in a local variable before assigning it.
Retest expected/actual: tutorial state returns step 0, isLast works; seed/tutorial check 9/9 PASS; form smoke shows step 1 of 5.
Evidence limits: one host/version. Whether parentheses alone would have fixed it was not tested.
Classification: observed fact.
Generalization candidate: yes — comparisons overlapping arithmetic precedences in object-property assignments.
Disposition: retain locally.
```
