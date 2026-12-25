// Reconciles the three ledgers: green lots, roast yields and remaining bags.
#DECLARE() -> $report : Object

var $lot : cs.GreenLotsEntity
var $roast : cs.RoastBatchesEntity
var $pack : cs.PackRunsEntity
var $a : cs.AllocationsEntity
var $lotRows : Collection
var $roastRows : Collection
var $packRows : Collection
var $issues : Integer
var $consumed : Real
var $expected : Real
var $packedGrams : Integer
var $allocated : Integer
var $bags : Integer
var $roastCount : Integer
var $packCount : Integer
var $row : Object
var $ok : Boolean

$lotRows:=New collection
$roastRows:=New collection
$packRows:=New collection
$issues:=0
$roastCount:=0
$packCount:=0

For each ($lot; ds.GreenLots.all().orderBy("lotCode asc"))
	$consumed:=0
	For each ($roast; $lot.roastBatches)
		$consumed:=$consumed+$roast.greenKg
	End for each
	$expected:=Round($lot.receivedKg-$consumed; 3)
	$ok:=Abs($expected-$lot.remainingKg)<0.005
	If (Not($ok))
		$issues:=$issues+1
	End if
	If ($ok)
		$row:=New object("lotCode"; $lot.lotCode; "beanName"; $lot.beanName; "receivedText"; CR_FmtKg($lot.receivedKg)+" kg"; "consumedText"; CR_FmtKg($consumed)+" kg"; "remainingText"; CR_FmtKg($lot.remainingKg)+" kg"; "statusText"; "Balanced"; "ok"; True)
	Else
		$row:=New object("lotCode"; $lot.lotCode; "beanName"; $lot.beanName; "receivedText"; CR_FmtKg($lot.receivedKg)+" kg"; "consumedText"; CR_FmtKg($consumed)+" kg"; "remainingText"; CR_FmtKg($lot.remainingKg)+" kg"; "statusText"; "Check"; "ok"; False)
	End if
	$lotRows.push($row)
End for each

For each ($roast; ds.RoastBatches.all().orderBy("batchCode asc"))
	$roastCount:=$roastCount+1
	$packedGrams:=0
	For each ($pack; $roast.packRuns)
		$packedGrams:=$packedGrams+($pack.bagGrams*$pack.bagCount)
	End for each
	$ok:=$packedGrams<=Round($roast.yieldKg*1000; 0)
	If (Not($ok))
		$issues:=$issues+1
	End if
	$row:=New object
	$row.batchCode:=$roast.batchCode
	$row.roastDateText:=CR_DateText($roast.roastDate)
	$row.greenText:=CR_FmtKg($roast.greenKg)+" kg"
	$row.yieldText:=CR_FmtKg($roast.yieldKg)+" kg"
	$row.yieldPctText:=String(Round($roast.yieldKg/$roast.greenKg*100; 1); "##0.0")+" %"
	$row.packedText:=CR_FmtKg($packedGrams/1000)+" kg"
	$row.unpackedText:=CR_FmtKg((Round($roast.yieldKg*1000; 0)-$packedGrams)/1000)+" kg"
	If ($ok)
		$row.statusText:="Balanced"
	Else
		$row.statusText:="Check"
	End if
	$row.ok:=$ok
	$roastRows.push($row)
End for each

For each ($pack; ds.PackRuns.all().orderBy("packCode asc"))
	$packCount:=$packCount+1
	$allocated:=0
	For each ($a; $pack.allocations)
		$allocated:=$allocated+$a.bagCount
	End for each
	$bags:=$pack.bagCount-$allocated
	$ok:=($bags>=0)
	If (Not($ok))
		$issues:=$issues+1
	End if
	$row:=New object
	$row.packCode:=$pack.packCode
	$row.bagText:=String($pack.bagCount)+" × "+String($pack.bagGrams)+" g"
	$row.packedText:=CR_FmtKg($pack.bagGrams*$pack.bagCount/1000)+" kg"
	$row.allocatedText:=String($allocated)+" bags"
	$row.remainingText:=String($bags)+" bags"
	If ($ok)
		$row.statusText:="Balanced"
	Else
		$row.statusText:="Over-allocated"
	End if
	$row.ok:=$ok
	$packRows.push($row)
End for each

$report:=New object
$report.lotRows:=$lotRows
$report.roastRows:=$roastRows
$report.packRows:=$packRows
$report.issues:=$issues
$report.lotsChecked:=$lotRows.length
$report.roastsChecked:=$roastCount
$report.packsChecked:=$packCount
$report.checkedAtText:=CR_DateText(Current date)+" "+String(Current time; "HH:mm")
If ($issues=0)
	$report.statusText:="All stock ledgers balance."
	$report.statusBadge:="RECONCILED"
Else
	$report.statusText:=String($issues)+" ledger issue(s) need attention."
	$report.statusBadge:="CHECK"
End if
Return $report
