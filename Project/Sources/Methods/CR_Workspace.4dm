// Builds the roast-card workspace for one batch. All displayed stock is
// derived from the ledger (lot.remainingKg, pack bags, allocation bags).
#DECLARE($batchID : Integer; $preferPackID : Integer) -> $ws : Object

var $batch : cs.RoastBatchesEntity
var $lot : cs.GreenLotsEntity
var $packs : cs.PackRunsSelection
var $allocs : cs.AllocationsSelection
var $pack : cs.PackRunsEntity
var $a : cs.AllocationsEntity
var $row : Object
var $rows : Collection
var $allocRows : Collection
var $packedGrams : Integer
var $allocated : Integer
var $remaining : Integer
var $totalBags : Integer
var $totalAllocated : Integer
var $selectedPackID : Integer
var $chosen : cs.PackRunsEntity

$ws:=New object("hasBatch"; False)
$batch:=ds.RoastBatches.get($batchID)
If ($batch=Null)
	Return $ws
End if

$lot:=$batch.greenLot
$packs:=$batch.packRuns.orderBy("packCode asc")
$rows:=New collection
$allocRows:=New collection
$packedGrams:=0
$totalBags:=0
$totalAllocated:=0
$selectedPackID:=0
$chosen:=Null

For each ($pack; $packs)
	$allocated:=0
	For each ($a; $pack.allocations)
		$allocated:=$allocated+$a.bagCount
	End for each
	$remaining:=$pack.bagCount-$allocated
	$packedGrams:=$packedGrams+($pack.bagGrams*$pack.bagCount)
	$totalBags:=$totalBags+$pack.bagCount
	$totalAllocated:=$totalAllocated+$allocated
	$row:=New object
	$row.ID:=$pack.ID
	$row.packCode:=$pack.packCode
	$row.packedOnText:=CR_DateText($pack.packedOn)
	$row.bagGrams:=$pack.bagGrams
	$row.bagCount:=$pack.bagCount
	$row.bagText:=String($pack.bagCount)+" × "+String($pack.bagGrams)+" g"
	$row.packedText:=CR_FmtKg($pack.bagGrams*$pack.bagCount/1000)+" kg"
	$row.allocated:=$allocated
	$row.remainingBags:=$remaining
	$row.remainingText:=String($remaining)+" of "+String($pack.bagCount)+" bags free"
	$row.remainingBadge:=String($remaining)
	$rows.push($row)

	If (($selectedPackID=0) & (($preferPackID=$pack.ID) | ($preferPackID=0)) & ($remaining>0))
		$selectedPackID:=$pack.ID
	End if
	If (($chosen=Null) & (($preferPackID=$pack.ID) | ($remaining>0)))
		$chosen:=$pack
	End if

	For each ($a; $pack.allocations.orderBy("allocCode asc"))
		$allocRows.push(New object("ID"; $a.ID; "allocCode"; $a.allocCode; "allocatedOnText"; CR_DateText($a.allocatedOn); "customer"; $a.customer; "bagCount"; $a.bagCount; "bagText"; String($a.bagCount)+" bags"; "packCode"; $pack.packCode))
	End for each
End for each

If ($preferPackID>0)
	For each ($row; $rows)
		If ($row.ID=$preferPackID)
			$selectedPackID:=$preferPackID
		End if
	End for each
End if
If ($selectedPackID=0)
	If ($rows.length>0)
		$selectedPackID:=$rows[0].ID
	End if
End if

// Fill the selected-pack panel.
var $packRemaining : Integer:=-1
var $packAllocated : Integer:=0
var $packBags : Integer:=0
For each ($row; $rows)
	If ($row.ID=$selectedPackID)
		$packRemaining:=$row.remainingBags
		$packBags:=$row.bagCount
	End if
End for each
If ($packRemaining>=0)
	$packAllocated:=$packBags-$packRemaining
End if

$ws:=New object
$ws.hasBatch:=True
$ws.batchID:=$batch.ID
$ws.batchCode:=$batch.batchCode
$ws.roastDateText:=CR_DateText($batch.roastDate)
$ws.roastLevel:=$batch.roastLevel
$ws.notes:=$batch.notes
$ws.greenKg:=$batch.greenKg
$ws.yieldKg:=$batch.yieldKg
$ws.greenText:=CR_FmtKg($batch.greenKg)+" kg"
$ws.yieldText:=CR_FmtKg($batch.yieldKg)+" kg"
$ws.yieldPctText:=String(Round($batch.yieldKg/$batch.greenKg*100; 1); "##0.0")+" %"
$ws.packCount:=$rows.length
$ws.packs:=$rows
$ws.allocs:=$allocRows
$ws.totalPackedText:=CR_FmtKg($packedGrams/1000)+" kg"
$ws.unpackedText:=CR_FmtKg((Round($batch.yieldKg*1000; 0)-$packedGrams)/1000)+" kg"
$ws.totalBags:=$totalBags
$ws.totalAllocated:=$totalAllocated
$ws.remainingBags:=$totalBags-$totalAllocated
$ws.totalBagsText:=String($totalBags)+" bags packed"
$ws.allocatedText:=String($totalAllocated)+" bags allocated"
$ws.remainingBagsText:=String($totalBags-$totalAllocated)+" bags remain"
$ws.selectedPackID:=$selectedPackID
$ws.packBags:=$packBags
$ws.packAllocated:=$packAllocated
$ws.packRemaining:=$packRemaining
$ws.packRemainingText:=String($packRemaining)+" of "+String($packBags)+" bag(s) free"
$ws.canAllocate:=($packRemaining>0)
$ws.packSummary:="—"
If ($packRemaining>=0)
	$ws.packSummary:="Selected pack "+String($selectedPackID)+": "+String($packRemaining)+" of "+String($packBags)+" bags free"
End if

If ($lot#Null)
	$ws.beanName:=$lot.beanName
	$ws.origin:=$lot.origin
	$ws.lotCode:=$lot.lotCode
	$ws.lotID:=$lot.ID
	$ws.flowLot:=$lot.lotCode+" · "+$lot.beanName+" · "+CR_FmtKg($lot.remainingKg)+" kg left"
	$ws.flowGreen:=$lot.origin+" · lot "+$lot.lotCode
Else
	$ws.beanName:="(lot missing)"
	$ws.lotCode:="(missing)"
	$ws.lotID:=0
	$ws.flowLot:="Green lot not found"
	$ws.flowGreen:=""
End if
$ws.flowRoast:="Consumed "+CR_FmtKg($batch.greenKg)+" kg → yielded "+CR_FmtKg($batch.yieldKg)+" kg ("+$ws.yieldPctText+")"
$ws.flowPack:="Packed "+CR_FmtKg($packedGrams/1000)+" kg in "+String($totalBags)+" bags · "+CR_FmtKg((Round($batch.yieldKg*1000; 0)-$packedGrams)/1000)+" kg unpacked"
$ws.flowAlloc:=String($totalAllocated)+" bags allocated to wholesale"
$ws.flowRemain:=String($totalBags-$totalAllocated)+" bags remain"
Return $ws
