# Design notes — coffee roastery batch traceability

## Brief in one paragraph

A micro-roastery needs one trustworthy chain from a green-coffee lot to a
wholesale allocation. The numbers that matter are kilograms of green coffee
consumed, kilograms of roasted coffee produced, bags packed and bags left on
the shelf. The operator's real pain is that these numbers live in separate
notebooks and do not reconcile.

## Primary operator and daily workflow

The operator is the roaster-owner at the end of a roast day. They open one
screen, pick the lot they roasted, record what went in and what came out,
then pack the yield and record what went to wholesale customers.

## Sketch A — "Three notebooks" (rejected)

Three side-by-side list boxes (lots, batches, packs), each editable inline,
with totals in a footer. Rejected because it reproduces the notebook problem:
the operator still has to compare three separate surfaces, and an
over-allocation is only caught by a generic error on save.

## Sketch B — "Roast card with provenance flow" (selected)

```
┌────────────────────────────────────────────────────────────────────────┐
│ Ember & Oak   [Guide] [Reports]                                        │
├───────────────┬───────────────────────────────┬────────────────────────┤
│ GREEN LOTS    │ ROAST CARD                    │ PROVENANCE FLOW        │
│ ▸ L-2026-001  │ R-2026-002                    │ 01 GREEN LOT           │
│   …           │ 5.00 kg in → 4.00 kg out      │ 02 ROAST BATCH         │
│ ROAST BATCHES │ [draft: lot, kg, kg, level]   │ 03 PACK RUNS           │
│ ▸ R-2026-002  │ → Create roast                │ 04 ALLOCATIONS         │
│   …           │ PACK RUNS                     │ 05 BAGS REMAIN         │
│               │ ▸ pack row (remaining bags)   │ ──────────────────     │
│               │ [customer, bags] → Allocate   │ LEDGER SNAPSHOT        │
│               │ ALLOCATIONS                   │ packed / allocated /   │
│               │ status banner                 │ remaining; kg figures  │
└───────────────┴───────────────────────────────┴────────────────────────┘
```

Why this one fits the operator: the left column is the archive, the centre
is the action, and the right column is always the same set of equations
rewritten for the batch in focus. Selecting a batch on the left rewrites the
whole flow, so the operator never has to mentally join three lists. The
draft form is pre-filled with the brief's numbers, so the acceptance scenario
is a handful of clicks. The right-hand "bags remain" figure is the number
that turns red in words when an allocation exceeds it.

## Distinctive interaction

The provenance flow is a live, recomputed read model, not decoration. Each
of its five stages is bound to a `Form.flow*` text built by `CR_Workspace`
from the selected batch. A batch with no packs says so; a batch with packs
shows the exact kg and bag arithmetic. The guided tour lives in the same
panel and can be advanced through the actual workflow.

## Visual identity

- Espresso `#2B1B12` board and header, cream `#FAF5EC` paper, card
  `#FFFDF9`, sand `#F3E9DA`, ember `#C4622D`.
- Georgia for display text, Helvetica Neue for interface and data.
- Status is always words plus colour ("RECONCILED" / "CHECK" in reports,
  success/error text in the banner).
- Tabular figures use a fixed two-decimal kilogram format.

## Assumptions

- One operator, one machine, desktop-first; no authentication.
- Coffee mass is recorded in kilograms; bag sizes in grams.
- A roast consumes green stock at creation time; no unpicking workflow in the
  MVP.
- Pack runs may be added in several passes, as long as total packed grams do
  not exceed the roast yield.
- All sample records are synthetic.

## Deferred explicitly

Roaster telemetry, purchasing, regulatory certification, authentication,
multi-user locking, invoice export, and a destructive demo reset.
