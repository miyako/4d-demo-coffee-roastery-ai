// Guided-tour content, kept separate from form bindings so tests can read it.
#DECLARE() -> $steps : Collection

$steps:=New collection
$steps.push(New object("title"; "1 of 5 — Start with the sample lot"; "body"; "The Green lots list shows L-2026-001 with 20.00 kg available. The roast draft below is pre-filled to consume 5 kg and yield 4 kg. Choose that lot (or any lot with stock), then press Create roast."))
$steps.push(New object("title"; "2 of 5 — Roast the batch"; "body"; "Press Create roast. The lot drops from 20.00 kg to 15.00 kg and the new batch card opens. The ledger consumed exactly 5.00 kg of green coffee and produced 4.00 kg of roasted coffee."))
$steps.push(New object("title"; "3 of 5 — Pack the yield"; "body"; "With the new batch selected, set 250 g and 16 bags, then press Add pack run. That packs 4.00 kg, leaving 0.00 kg of roasted coffee unpacked. Sixteen bags are now on the shelf."))
$steps.push(New object("title"; "4 of 5 — Allocate only what exists"; "body"; "Select the pack row, enter a customer and 10 bags, then press Allocate. Six bags remain. Try allocating 7 more: the ledger rejects it and saves nothing."))
$steps.push(New object("title"; "5 of 5 — Reconcile after reopening"; "body"; "Press Reports. The lot report shows 20.00 kg received, 5.00 kg consumed and 15.00 kg remaining; the yield report shows 4.00 kg out; the bag report shows 16 packed, 10 allocated and 6 remaining. Close and relaunch the app: the same numbers persist."))
Return $steps
