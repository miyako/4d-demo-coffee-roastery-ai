// Second-process verification: the acceptance ledger is reopened from disk
// and all three reports must still reconcile.
#DECLARE()

var $checks : Collection
var $lot : cs.GreenLotsEntity
var $batch : cs.RoastBatchesEntity
var $packRun : cs.PackRunsEntity
var $rep : Object
var $row : Object
var $foundLot : Object
var $foundRoast : Object
var $foundPack : Object
var $failures : Integer
var $report : Object

$checks:=New collection
$failures:=0

$lot:=ds.GreenLots.query("lotCode = :1"; "L-2026-001").first()
CR_TestNote($checks; "lot reopens with 15 kg remaining after 5 kg consumed"; (($lot#Null) & ($lot.remainingKg=15) & ($lot.receivedKg=20)); "received="+CR_FmtKg($lot.receivedKg)+" remaining="+CR_FmtKg($lot.remainingKg))

$batch:=ds.RoastBatches.query("greenLotID = :1 AND greenKg = 5 AND yieldKg = 4"; $lot.ID).first()
CR_TestNote($checks; "roast batch reopens with 5 kg green and 4 kg yield"; ($batch#Null); "batch="+$batch.batchCode)

$packRun:=ds.PackRuns.query("roastBatchID = :1 AND bagGrams = 250 AND bagCount = 16"; $batch.ID).first()
CR_TestNote($checks; "pack run reopens as 16 × 250 g"; ($packRun#Null); "pack="+$packRun.packCode)
CR_TestNote($checks; "pack run has 16 bags allocated after reopening"; ($packRun.allocations.sum("bagCount")=16); "allocated="+String($packRun.allocations.sum("bagCount")))

$rep:=CR_Reports()
$foundLot:=Null
$foundRoast:=Null
$foundPack:=Null
For each ($row; $rep.lotRows)
	If ($row.lotCode="L-2026-001")
		$foundLot:=$row
	End if
End for each
For each ($row; $rep.roastRows)
	If ($row.batchCode=$batch.batchCode)
		$foundRoast:=$row
	End if
End for each
For each ($row; $rep.packRows)
	If ($row.packCode=$packRun.packCode)
		$foundPack:=$row
	End if
End for each
CR_TestNote($checks; "lot report still shows 20, 5, 15 kg"; (($foundLot#Null) & ($foundLot.receivedText="20.00 kg") & ($foundLot.consumedText="5.00 kg") & ($foundLot.remainingText="15.00 kg") & $foundLot.ok); $foundLot.receivedText+" / "+$foundLot.consumedText+" / "+$foundLot.remainingText)
CR_TestNote($checks; "yield report still shows 4 kg yield, 4 kg packed, 0 kg unpacked"; (($foundRoast#Null) & ($foundRoast.yieldText="4.00 kg") & ($foundRoast.packedText="4.00 kg") & ($foundRoast.unpackedText="0.00 kg") & $foundRoast.ok); $foundRoast.yieldText+" / "+$foundRoast.packedText+" / "+$foundRoast.unpackedText)
CR_TestNote($checks; "pack report still shows 16 bags allocated and 0 remaining"; (($foundPack#Null) & ($foundPack.allocatedText="16 bags") & ($foundPack.remainingText="0 bags") & $foundPack.ok); $foundPack.allocatedText+" allocated, "+$foundPack.remainingText+" remaining")
CR_TestNote($checks; "no ledger issue after reopening"; ($rep.issues=0); $rep.statusText)

For each ($row; $checks)
	If (Not($row.ok))
		$failures:=$failures+1
	End if
End for each
$report:=New object("suite"; "reopen"; "failures"; $failures; "checks"; $checks; "issues"; $rep.issues)
File("/PACKAGE/test-results/reopen.json").setText(JSON Stringify($report; *))
If ($failures=0)
	LOG EVENT(Into system standard outputs; "PASS reopen" + Char(Line feed))
Else
	LOG EVENT(Into system standard outputs; "FAIL reopen ("+String($failures)+")" + Char(Line feed))
End if
QUIT 4D
