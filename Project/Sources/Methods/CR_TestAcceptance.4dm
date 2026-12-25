// Acceptance scenario from a fresh datastore. Run with tool4d and a scratch
// data file: --startup-method=CR_TestAcceptance --skip-onstartup.
#DECLARE()

var $checks : Collection
var $lot : cs.GreenLotsEntity
var $batch : cs.RoastBatchesEntity
var $packRun : cs.PackRunsEntity
var $r : Object
var $ws : Object
var $rep : Object
var $row : Object
var $failures : Integer
var $foundLot : Object
var $foundRoast : Object
var $foundPack : Object
var $batchID : Integer
var $packID : Integer
var $lotID : Integer
var $allocCount : Integer
var $report : Object

$checks:=New collection
$failures:=0
$report:=New object

CR_Seed()
$lot:=ds.GreenLots.query("lotCode = :1"; "L-2026-001").first()
CR_TestNote($checks; "sample lot starts with 20 kg available"; (($lot#Null) & ($lot.remainingKg=20)); "remaining="+CR_FmtKg($lot.remainingKg))

$lotID:=$lot.ID
$r:=CR_CreateRoast($lotID; 5; 4; "Medium"; "acceptance")
CR_TestNote($checks; "roast of 5 kg green yielding 4 kg is created"; $r.success; $r.message)
$batchID:=$r.batchID
$lot:=ds.GreenLots.get($lotID)
CR_TestNote($checks; "lot stock drops from 20 kg to 15 kg"; ($lot.remainingKg=15); "remaining="+CR_FmtKg($lot.remainingKg))
$batch:=ds.RoastBatches.get($batchID)
CR_TestNote($checks; "batch stores 5 kg in and 4 kg out"; (($batch#Null) & ($batch.greenKg=5) & ($batch.yieldKg=4)); "green="+CR_FmtKg($batch.greenKg)+" yield="+CR_FmtKg($batch.yieldKg))

$r:=CR_CreatePack($batchID; 250; 16; "acceptance")
CR_TestNote($checks; "sixteen 250 g bags are packed"; $r.success; $r.message)
$packID:=$r.packID
$ws:=CR_Workspace($batchID; 0)
CR_TestNote($checks; "packing uses the whole 4 kg yield"; (($ws.totalPackedText="4.00 kg") & ($ws.unpackedText="0.00 kg") & ($ws.totalBags=16)); "packed="+$ws.totalPackedText+" unpacked="+$ws.unpackedText+" bags="+String($ws.totalBags))

$r:=CR_CreateAllocation($packID; "Harbor Café"; 10)
CR_TestNote($checks; "ten bags are allocated"; $r.success; $r.message)
$ws:=CR_Workspace($batchID; $packID)
CR_TestNote($checks; "six bags remain after allocation"; (($ws.remainingBags=6) & ($ws.totalAllocated=10)); "remaining="+String($ws.remainingBags)+" allocated="+String($ws.totalAllocated))

$r:=CR_CreateAllocation($packID; "Over order"; 7)
CR_TestNote($checks; "allocation above remaining stock is rejected"; (Not($r.success)) & (Position("Only 6"; $r.message)>0); $r.message)
$packRun:=ds.PackRuns.get($packID)
$allocCount:=$packRun.allocations.length
CR_TestNote($checks; "rejected allocation saved nothing"; ($allocCount=1); "saved allocations="+String($allocCount))
$r:=CR_CreateAllocation($packID; "Exact fit"; 6)
CR_TestNote($checks; "allocation equal to remaining stock is accepted"; $r.success; $r.message)
$ws:=CR_Workspace($batchID; $packID)
CR_TestNote($checks; "remaining bags reach zero without going negative"; ($ws.remainingBags=0); "remaining="+String($ws.remainingBags))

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
CR_TestNote($checks; "lot report reconciles 20 - 5 = 15 kg"; (($foundLot#Null) & ($foundLot.receivedText="20.00 kg") & ($foundLot.consumedText="5.00 kg") & ($foundLot.remainingText="15.00 kg") & $foundLot.ok); "received="+$foundLot.receivedText+" consumed="+$foundLot.consumedText+" remaining="+$foundLot.remainingText)
CR_TestNote($checks; "yield report reconciles 4 kg out and 4 kg packed"; (($foundRoast#Null) & ($foundRoast.yieldText="4.00 kg") & ($foundRoast.packedText="4.00 kg") & ($foundRoast.unpackedText="0.00 kg") & $foundRoast.ok); "yield="+$foundRoast.yieldText+" packed="+$foundRoast.packedText)
CR_TestNote($checks; "remaining-bag report shows 16 packed, 16 allocated, 0 left"; (($foundPack#Null) & ($foundPack.bagText="16 × 250 g") & ($foundPack.allocatedText="16 bags") & ($foundPack.remainingText="0 bags") & $foundPack.ok); "packed="+$foundPack.bagText+" allocated="+$foundPack.allocatedText+" remaining="+$foundPack.remainingText)
CR_TestNote($checks; "whole ledger reports no issues"; ($rep.issues=0); $rep.statusText)

For each ($row; $checks)
	If (Not($row.ok))
		$failures:=$failures+1
	End if
End for each
$report:=New object("suite"; "acceptance"; "failures"; $failures; "checks"; $checks; "lot"; $foundLot; "roast"; $foundRoast; "pack"; $foundPack; "issues"; $rep.issues)
File("/PACKAGE/test-results/acceptance.json").setText(JSON Stringify($report; *))
If ($failures=0)
	LOG EVENT(Into system standard outputs; "PASS acceptance" + Char(Line feed))
Else
	LOG EVENT(Into system standard outputs; "FAIL acceptance ("+String($failures)+")" + Char(Line feed))
End if
QUIT 4D
