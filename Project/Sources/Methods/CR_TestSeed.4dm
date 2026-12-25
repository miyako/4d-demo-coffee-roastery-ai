// Seed idempotency and guided-tour state transitions, from a fresh datastore.
#DECLARE()

var $checks : Collection
var $row : Object
var $st : Object
var $failures : Integer
var $seed : Boolean
var $lots; $roasts; $packs; $allocs : Integer
var $report : Object

$checks:=New collection
$failures:=0

$seed:=CR_Seed()
CR_TestNote($checks; "first seed creates the sample chain"; ($seed & (ds.GreenLots.all().length=4) & (ds.RoastBatches.all().length=1) & (ds.PackRuns.all().length=1) & (ds.Allocations.all().length=1)); "lots="+String(ds.GreenLots.all().length))
$lots:=ds.GreenLots.all().length
$roasts:=ds.RoastBatches.all().length
$packs:=ds.PackRuns.all().length
$allocs:=ds.Allocations.all().length
$seed:=CR_Seed()
CR_TestNote($checks; "second seed is a no-op and duplicates nothing"; ((Not($seed)) & (ds.GreenLots.all().length=$lots) & (ds.RoastBatches.all().length=$roasts) & (ds.PackRuns.all().length=$packs) & (ds.Allocations.all().length=$allocs)); "returned="+String($seed)+" lots="+String(ds.GreenLots.all().length))
$row:=ds.GreenLots.query("lotCode = :1"; "L-2026-001").first()
CR_TestNote($checks; "the sample lot is left untouched at 20 kg"; ($row.remainingKg=20); "remaining="+CR_FmtKg($row.remainingKg))

$st:=CR_TutorialState()
CR_TestNote($checks; "first launch starts the tour at step 1 of 5"; (($st.steps=5) & ($st.step=0) & $st.active); $st.progress)
CR_TutorialNext()
CR_TutorialNext()
CR_TutorialNext()
CR_TutorialNext()
$st:=CR_TutorialState()
CR_TestNote($checks; "advancing reaches step 5 of 5"; (($st.step=4) & $st.active & $st.isLast); $st.progress)
CR_TutorialNext()
$st:=CR_TutorialState()
CR_TestNote($checks; "finishing the tour hides it"; (Not($st.active) & ($st.step=4)); "active="+String($st.active))
$st:=CR_TutorialOpen()
CR_TestNote($checks; "reopening a finished tour restarts at step 1"; (($st.step=0) & $st.active); $st.progress)
CR_TutorialNext()
$st:=CR_TutorialClose()
$st:=CR_TutorialOpen()
CR_TestNote($checks; "hide then resume keeps the current step"; (($st.step=1) & $st.active); $st.progress)
CR_TutorialClose()
$st:=CR_TutorialState()
CR_TestNote($checks; "closing the tour persists its hidden state"; (Not($st.active)); "active="+String($st.active))

For each ($row; $checks)
	If (Not($row.ok))
		$failures:=$failures+1
	End if
End for each
$report:=New object("suite"; "seed-tutorial"; "failures"; $failures; "checks"; $checks)
File("/PACKAGE/test-results/seed-tutorial.json").setText(JSON Stringify($report; *))
If ($failures=0)
	LOG EVENT(Into system standard outputs; "PASS seed-tutorial" + Char(Line feed))
Else
	LOG EVENT(Into system standard outputs; "FAIL seed-tutorial ("+String($failures)+")" + Char(Line feed))
End if
QUIT 4D
