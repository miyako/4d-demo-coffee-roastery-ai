# Ember & Oak — Roast Batch Traceability

> `4d-demo-coffee-roastery-ai` — a fully automated 4D back-office demo built from a business brief.

A 4D back-office app for a micro-roastery: the Roast Card studio links green-coffee lots, roast batches, packing runs and wholesale allocations, with live reconciliation of lot, yield and remaining bags.

**Challenge commit:** `e5c1c5ea` (original application commit before this README was assembled)
**Brief:** Coffee roastery: batch traceability
**Built:** 2026-12-25 on macOS arm64 with 4D 21.3 LTS (build 100719)

## Screenshots

![Static 4D form preview of the Roast Card studio (runtime screenshot not captured for this run).](docs/screenshots/roast-card-static-preview.png)

*Static 4D form preview of the Roast Card studio (runtime screenshot not captured for this run).*

## Business brief

## 3. Coffee roastery: batch traceability

A micro-roastery tracks green beans, roast batches and wholesale allocations
in disconnected notebooks. Build one batch from ingredient lots to packed
units and allocation. Consider a roast-card studio with linked provenance
and an inventory flow diagram.

**Acceptance:** With 20 kg available in a sample lot, create a roast consuming
5 kg and yielding 4 kg, pack sixteen 250 g bags and allocate ten; lot,
yield and remaining-bag reports reconcile after reopening. Reject allocations
above the remaining stock.
**Defer:** Roaster telemetry, purchasing and regulatory certification.
**Learning focus:** Units, reconciliation and transactional stock changes.

## How this project was created — fully automated, from brief to 4D app

This application was produced in one autonomous run of the **`create-new-application-from-brief`** challenge. A human organizer selected the brief, fixed the isolated workspace, pinned the skillset commit, supplied the runtime, deadline, evidence destination and (optionally) an image-generation provider. From that point, the agent did the design, coding, schema, sample data, tutorial, validation and evidence without manual code edits.

The run followed the challenge's own contract:

1. **Preflight** — initialize Git, inspect the target 4D runtime, record the skillset commit and the supported 4D version.
2. **Sketch and design** — summarize the operator and daily pain, sketch two interaction concepts, pick one, and define the smallest valuable end-to-end workflow.
3. **Build** — create the 4D project (catalog, ORDA data layer, forms, startup method, methods, CSS/SVG), deterministic synthetic sample data, non-destructive startup seeding, and an in-app tutorial.
4. **Validate** — run syntax diagnostics, schema/form checks, a real whole-project compile, and runtime acceptance/reopen tests. Each gate is recorded separately; static previews are labelled as previews.
5. **Hand off** — commit source and trial notes, retain sanitized evidence outside the workspace, and report defects, untested paths and limitations honestly.

### Agent and harness

- **Model:** Particle-1 (`freepi/particle`), served by the FreePi provider. One autonomous agent session per brief.
- **Agent harness:** DeepSeek Harness, FreePi Desktop profile (web GUI session).
- **Independence:** the challenge agent was the sole designer and developer. No coding or design was delegated to other agents or models. The optional image-only endpoint was the only permitted external model use; **0 image-generation calls were made** — all artwork is original local SVG/form design.
- **Run date:** 2026-12-25.
- **Skillset:** `miyako/skills` at commit `449dad8f341018fc8cea612004401faccf2012d1` (branch `miyako-application-brief-skill`).

### Skills referenced

The run was governed by `create-new-application-from-brief` and routed implementation and validation through the canonical 4D skills named in its route table, including:

`create-new-application-from-brief`, `4dproject`, `4dtools`, `4dcomponents`, `4dcatalog`, `4dorda`, `4dstartup`, `4dform`, `4dmethods`, `4dcss`, `polish-ui-pass`, `4dlang`, `4dlsp`, `4dcompile-errors`, `4dcli`, `4dlocalise`, `demo-sample-data`, `demo-data-distribution`, `demo-shareable-repo`.

### Run statistics

Measured from the harness session record for this brief (a single turn):

| Metric | Value |
|---|---|
| Total tokens processed | 11,403,902 |
| — uncached input tokens | 317,511 |
| — cached input tokens (cache read) | 10,983,936 |
| — output tokens | 102,455 |
| Actual working time | 19m 41s (model 16m 58s + tools 2m 42s) |
| Agent steps | 126 |
| Agent turns | 1 |

The **actual working time** is the agent's model time plus tool execution time from the harness statistics, not the elapsed wall-clock duration. Token counts include cached prompt reads that dominate long autonomous runs.

### Validation at handoff

- Zero LSP diagnostics; whole-project compile succeeded with 0 errors.
- Acceptance test 16/16 PASS (lot 20→15 kg, yield 4 kg, 16 bags packed, 10 allocated, 6 remaining).
- Reopen test 8/8 PASS in a separate process on the same data file.
- Seed/tour test 9/9 PASS (idempotent seed, no duplicate rows, tour skip/replay).
- No live GUI screenshot was available in this run; the included screenshot is a labelled static form preview.

The application documentation, launch instructions, tutorial, design notes and full validation evidence are preserved in this repository. The original project README follows below.

---

# Ember & Oak — Roast Batch Traceability

A 4D 21.3 LTS back-office application for a micro-roastery. One roast batch is
tracked from the green-coffee lot through the roast, the packing run and the
wholesale allocation. Every report is rebuilt from the stored records, so the
lot balance, the roast yield and the remaining-bag count reconcile by
construction.

## Run it

Requirements: 4D 21.3 LTS (build 100719) or a compatible 4D 21 release, macOS.
No plugins, components, network access or AI credentials are needed.

1. Open `Project/CoffeeRoastery.4DProject` in 4D.
2. Choose **Create a new data file** if 4D asks which data file to use (the
   project ships without a data file; the database structure is in the
   catalog and the data file is created by 4D).
3. The startup method seeds the sample data once and opens the **Roast Card**
   studio. The guided reconciliation panel is visible on the right.

The launch from the shell (for a machine where 4D is not already open) is:

```bash
"/Applications/4D 21.3 LTS (100719)/4D.app/Contents/MacOS/4D" \
  --project "$PWD/Project/CoffeeRoastery.4DProject" \
  --data "$PWD/Data/coffee-roastery.4DD"
```

Use a fresh data file for a clean first launch. The seed is versioned and
non-destructive: it only runs against an empty datastore, and never
overwrites existing rows.

## The acceptance scenario (in the app)

The sample lot `L-2026-001` starts at **20.00 kg**. The draft form is
pre-filled with the brief's numbers.

1. In **Start a roast from a green lot**, choose `L-2026-001`, keep green
   `5` kg, yield `4` kg, and press **Create roast**.
   The lot goes to 15.00 kg and a new batch card opens.
2. With the new batch selected, keep `250` g and `16` bags and press
   **Add pack run**. The pack consumes the whole 4.00 kg yield.
3. Select the pack row, enter a customer and `10` bags, and press
   **Allocate**. Six bags remain.
4. Try `7` more bags against the same pack. The allocation is rejected
   before anything is written, and the message names the six bags that
   remain.
5. Press **Reports**. Check the three ledgers:
   - lot: 20.00 kg received, 5.00 kg consumed, 15.00 kg remaining;
   - yield: 5.00 kg green in, 4.00 kg roasted out, 4.00 kg packed,
     0.00 kg unpacked;
   - pack run: 16 × 250 g, 16 bags allocated, 0 bags remaining
     (after step 4's exact-fit allocation; with only the 10-bag allocation
     it reads 6 remaining).
6. Close and reopen the application. The same records and totals are still
   there.

The **Guide** button in the header opens the five-step in-app tutorial. It
can be advanced with **Next step**, hidden with **Hide tour**, and resumed
later; the current step is stored in the database. The tutorial walks through
the same scenario and names the expected numbers.

## Design and the distinctive interaction

The central interaction is the **roast card**: a provenance flow that turns
each record into a live ledger entry. Selecting any roast batch rebuilds its
chain (green lot → roast batch → pack runs → allocations) and the right-hand
board shows the resulting equations as editable-looking statements:
`20.00 kg − 5.00 kg = 15.00 kg left`, `5.00 kg in → 4.00 kg out`,
`4.00 kg packed + 0.00 kg unpacked`, and `16 bags = 10 + 6`.

Nothing on the right is a stored total. `CR_Workspace` and `CR_Reports`
recompute every figure from the ORDA records each time the card opens. The
pack list carries the pack's own remaining quantity, and allocation validation
runs inside a transaction on the server-side entity before any save.

Visual identity: an espresso-dark header and flow board, cream paper cards,
ember-orange accents, Georgia display type and a quiet sans-serif for data.
The layout is a fixed 1320×860 studio: lots and batches on the left, the roast
card and actions in the centre, and the provenance flow on the right. The
guarded/validation behaviour is visible in the status banner directly beneath
the roast card, in text and colour.

Two design concepts were sketched before coding and are preserved in
[Documentation/DESIGN.md](Documentation/DESIGN.md); the static form preview is
in [Documentation/screenshots/roast-card-static-preview.png](Documentation/screenshots/roast-card-static-preview.png)
(that is a design-time preview rendered by `fourdform`, **not** a runtime
screenshot).

## Structure

```
Project/
  CoffeeRoastery.4DProject
  Sources/
    catalog.4DCatalog            # 5 tables, 3 relations
    Forms/RoastCard/             # main studio
    Forms/Reports/               # reconciliation reports
    Methods/                     # CR_* logic, seed, tests
    DatabaseMethods/onStartup.4dm
Documentation/                   # design, test notes, previews
TRIAL-NOTES.md                   # challenge trial record
```

### Data model (catalog `CoffeeRoastery`)

| Table | Purpose | Key fields |
|---|---|---|
| `GreenLots` | purchased green coffee in kilograms | `lotCode`, `beanName`, `receivedKg`, `remainingKg` |
| `RoastBatches` | a roast consuming a green lot | `batchCode`, `greenLot` (relation), `greenKg`, `yieldKg` |
| `PackRuns` | a packing run from a roast | `packCode`, `roastBatch` (relation), `bagGrams`, `bagCount` |
| `Allocations` | bags allocated from a pack run | `allocCode`, `packRun` (relation), `customer`, `bagCount` |
| `SeedState` | seed/tutorial state | `stateKey`, `stateValue` |

Relations are real 4D relations with integrity rejection, so allocations
cannot point at a missing pack run. Stock changes happen in project methods
under `ds.startTransaction()` / `ds.validateTransaction()` /
`ds.cancelTransaction()`. Allocations above the remaining stock are rejected
before any entity is saved.

Business rules (in `CR_CreateRoast`, `CR_CreatePack`, `CR_CreateAllocation`):

- green kg consumed must be positive and no more than the lot's remaining kg;
- roast yield must be positive and no more than the green consumed;
- packed grams must not exceed the roast's remaining unpacked yield;
- allocated bags must not exceed the selected pack run's remaining bags;
- pack capacity and allocation are always derived from saved rows, never from
  a mutable counter.

### Methods

- `CR_Seed` — versioned, idempotent, transactional sample data; writes
  `seedVersion`, `tutorialStep`, `tutorialActive` in `SeedState`.
- `CR_Workspace`, `CR_Reports`, `CR_BuildHome` — read models and
  reconciliation.
- `CR_CreateRoast`, `CR_CreatePack`, `CR_CreateAllocation` — stock-changing
  operations returning `{success, message, ...}`.
- `CR_FormShowBatch`, `CR_FormHome`, `CR_FormTutorial`, `CR_FormSetStatus` —
  form-state helpers.
- `CR_Tutorial*` — the five-step guided tour.
- `CR_TestAcceptance`, `CR_TestReopen`, `CR_TestForm`, `CR_Compile` —
  development and evidence gates.

## Validate

```bash
# 1. syntax (0 diagnostics)
tools/4dlsp/tool4d-lsp-stdio check-syntax --workspace Project \
  --tool "/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"

# 2. form schema
tools/4dform/boon <skillset>/schemas/4dform/formsSchema.json \
  Project/Sources/Forms/RoastCard/form.4DForm

# 3. whole-project compile
"/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d" \
  --project "$PWD/Project/CoffeeRoastery.4DProject" \
  --startup-method=CR_Compile --dataless --skip-onstartup

# 4. acceptance scenario on a fresh data file
rm -rf test-data/acceptance && mkdir -p test-data/acceptance
"/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d" \
  --project "$PWD/Project/CoffeeRoastery.4DProject" \
  --data "$PWD/test-data/acceptance/acceptance.4DD" --create-data \
  --startup-method=CR_TestAcceptance --skip-onstartup

# 5. reopen the same data file and reconcile
"/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d" \
  --project "$PWD/Project/CoffeeRoastery.4DProject" \
  --data "$PWD/test-data/acceptance/acceptance.4DD" \
  --startup-method=CR_TestReopen --skip-onstartup

# 6. headless form-binding smoke test (no window)
"/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d" \
  --project "$PWD/Project/CoffeeRoastery.4DProject" \
  --data "$PWD/test-data/acceptance/acceptance.4DD" \
  --startup-method=CR_TestForm --skip-onstartup
```

Results are written under `test-results/`; the compile result is
`compile.json` in the project root. `test-results/` and `test-data/` are
scratch and git-ignored; sanitized copies of the evidence are in
`Documentation/validation/` and in the organizer's durable evidence
directory. The XML catalog is validated with
`xmllint --noout --nonet --dtdvalid <skillset>/schemas/4dcatalog/base.dtd Project/Sources/catalog.4DCatalog`.

## Current limits

- The UI is English-only and its display strings are inline in form JSON and
  `CR_*` methods; XLIFF externalisation and locale-aware number formatting
  beyond the dot-decimal presentation are not implemented.
- The window is designed for a fixed 1320×860 studio; it does not reflow to
  small screens.
- There is no rollback/correction workflow for a mistaken roast or allocation,
  and no delete action (and therefore no destructive-action confirmation).
- There is no demo-data reset command. Clearing a data file is the only way to
  return to the seed, deliberately so.
- Roaster telemetry, purchasing, certifications, authentication and multi-user
  locking are out of scope per the brief.
- The full 4D GUI could not be launched for a runtime screenshot because
  another 4D instance was already using the GUI slot on this host. Runtime
  logic was exercised with headless `tool4d`; the visible layout was checked
  with the static previewer. See `TRIAL-NOTES.md` for the exact evidence.

## Tests and evidence

- `CR_TestAcceptance`: 16 checks, all PASS, covering the full brief including
  rejection of an over-allocation and persistence.
- `CR_TestReopen`: 8 checks, all PASS, from a second process on the same data
  file.
- `CR_TestSeed`: 9 checks, all PASS, covering idempotent seeding, no duplicates
  on a second seed, and tutorial advance / finish / restart / hide state.
- `CR_TestForm`: headless form load plus populated field values and the
  tutorial text (no window).
- Syntax: 0 diagnostics; compile: `success:true`, 0 errors.
- Preview: 1320×860 static render; OCR confirms the full layout text.

See [Documentation/TESTING.md](Documentation/TESTING.md) and
[TRIAL-NOTES.md](TRIAL-NOTES.md).
