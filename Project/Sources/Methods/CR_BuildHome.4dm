// Returns the list data for the main window. Does not change Form.
#DECLARE($preferBatchID : Integer) -> $state : Object

var $lots : Collection
var $batches : Collection
var $lotChoices : Collection
var $lot : cs.GreenLotsEntity
var $roast : cs.RoastBatchesEntity
var $draftLot : Text
var $selectBatch : Integer
var $stockText : Text

$lots:=New collection
$lotChoices:=New collection
$draftLot:=""
For each ($lot; ds.GreenLots.all().orderBy("lotCode asc"))
	If ($lot.remainingKg>0)
		$stockText:="Available"
	Else
		$stockText:="Depleted"
	End if
	$lots.push(New object("ID"; $lot.ID; "lotCode"; $lot.lotCode; "beanName"; $lot.beanName; "origin"; $lot.origin; "receivedText"; CR_FmtKg($lot.receivedKg)+" kg"; "remainingText"; CR_FmtKg($lot.remainingKg)+" kg"; "remainingKg"; $lot.remainingKg; "stockText"; $stockText))
	$lotChoices.push($lot.lotCode)
	If (($draftLot="") & ($lot.remainingKg>=5))
		$draftLot:=$lot.lotCode
	End if
End for each
If ($draftLot="")
	If ($lotChoices.length>0)
		$draftLot:=$lotChoices[0]
	End if
End if

$batches:=New collection
$selectBatch:=0
For each ($roast; ds.RoastBatches.all().orderBy("batchCode desc"))
	var $roastLot : cs.GreenLotsEntity:=$roast.greenLot
	$batches.push(New object("ID"; $roast.ID; "batchCode"; $roast.batchCode; "roastDateText"; CR_DateText($roast.roastDate); "greenText"; CR_FmtKg($roast.greenKg)+" kg"; "yieldText"; CR_FmtKg($roast.yieldKg)+" kg"; "beanName"; $roastLot.beanName; "lotCode"; $roastLot.lotCode))
End for each
If ($preferBatchID>0)
	$selectBatch:=$preferBatchID
Else
	If ($batches.length>0)
		$selectBatch:=$batches[0].ID
	End if
End if

$state:=New object("lots"; $lots; "batches"; $batches; "lotChoices"; $lotChoices; "draftLot"; $draftLot; "selectBatch"; $selectBatch)
Return $state
