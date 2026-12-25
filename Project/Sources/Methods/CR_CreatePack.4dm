// Registers a packing run for a roast batch. The bag weight and count must
// fit within the roasted coffee not yet packed.
#DECLARE($batchID : Integer; $bagGrams : Integer; $bagCount : Integer; $notes : Text) -> $result : Object

var $batch : cs.RoastBatchesEntity
var $pack : cs.PackRunsEntity
var $st : Object
var $packedGrams : Integer
var $neededGrams : Integer
var $availableGrams : Integer
var $p : cs.PackRunsEntity

$result:=New object("success"; False; "message"; ""; "packID"; 0)

$batch:=ds.RoastBatches.get($batchID)
If ($batch=Null)
	$result.message:="Select a roast batch before packing."
	Return $result
End if
If ($bagGrams<50)
	$result.message:="A bag must hold at least 50 g."
	Return $result
End if
If ($bagCount<1)
	$result.message:="Pack at least one bag."
	Return $result
End if

$packedGrams:=0
For each ($p; $batch.packRuns)
	$packedGrams:=$packedGrams+($p.bagGrams*$p.bagCount)
End for each

$neededGrams:=$bagGrams*$bagCount
$availableGrams:=Round($batch.yieldKg*1000; 0)-$packedGrams

If ($neededGrams>$availableGrams)
	$result.message:="This pack run needs "+String($neededGrams)+" g but only "+String($availableGrams)+" g of roasted coffee is unpacked."
	Return $result
End if

$pack:=ds.PackRuns.new()
$pack.packCode:=CR_NextCode("pack")
$pack.roastBatch:=$batch
$pack.packedOn:=Current date
$pack.bagGrams:=$bagGrams
$pack.bagCount:=$bagCount
$pack.notes:=$notes
$st:=$pack.save()

If ($st.success)
	$result.success:=True
	$result.packID:=$pack.ID
	$result.message:="Packed "+String($bagCount)+" bags of "+String($bagGrams)+" g ("+CR_FmtKg($neededGrams/1000)+" kg) as "+$pack.packCode+"."
Else
	$result.message:="The pack run could not be saved. No stock was changed."
End if
Return $result
