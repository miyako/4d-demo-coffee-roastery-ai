# Validation record

Environment: macOS arm64, 4D 21.3 LTS build 100719, `tool4d` build
21.100719, project compatibility version 2100.

| Gate | Command / harness | Result |
|---|---|---|
| Catalog XML | `xmllint --noout --nonet --dtdvalid <4dcatalog>/base.dtd Project/Sources/catalog.4DCatalog` | pass, exit 0 |
| Form schema | `boon <4dform>/formsSchema.json <form.4DForm>` for both forms | pass |
| Syntax | `tool4d-lsp-stdio check-syntax --workspace Project --tool <tool4d>` | 0 diagnostics |
| Whole-project compile | `tool4d --startup-method=CR_Compile --dataless --skip-onstartup` | `success:true`, 0 errors |
| Acceptance (fresh data) | `tool4d --data test-data/acceptance/acceptance.4DD --create-data --startup-method=CR_TestAcceptance --skip-onstartup` | 16/16 PASS, `PASS acceptance` |
| Reopen (second process) | same data file, `--startup-method=CR_TestReopen --skip-onstartup` | 8/8 PASS, `PASS reopen` |
| Seed and tour | `tool4d --data test-data/seed/seed.4DD --create-data --startup-method=CR_TestSeed --skip-onstartup` | 9/9 PASS, `PASS seed-tutorial` |
| Form binding smoke | `tool4d --startup-method=CR_TestForm --skip-onstartup` | form loads; bindings show batch, lot, 5.00/4.00 kg, 80.0 %, 16 bags, 16 allocated, 0 remain; tutorial step 1 of 5 |
| Static render | `fourdform form.4DForm -o preview.webp` | 1320×860 render; OCR text present |
| Real GUI launch | `/Applications/.../4D.app/Contents/MacOS/4D --project ...` | not run: another 4D GUI instance was holding the single GUI slot on this host. No runtime screenshot is claimed. |
| Second launch safety | `CR_Seed` returns early when `seedVersion` is set; tested indirectly by the reopen process | pass |

Acceptance checks (all PASS): sample lot 20 kg; roast created (5 kg in,
4 kg out); lot 15 kg; pack 16 × 250 g; packing uses all 4 kg; 10 allocated,
6 remain; 7 more rejected; rejected allocation saved nothing; exact-fit 6
accepted; reports reconcile: lot 20 / 5 / 15 kg, yield 4 kg, 0 kg unpacked,
16 packed / 16 allocated / 0 remaining; 0 ledger issues.

These are 4D interpreted (`tool4d`) checks with a real data file. No
compiled standalone application was produced or launched; "compile" refers to
the whole-project compile command above.
