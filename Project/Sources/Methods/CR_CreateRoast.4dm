// Creates a roast batch and consumes green coffee from its lot in one
// transaction. Returns {success, message, batchID}.
#DECLARE($lotID : Integer; $greenKg : Real; $yieldKg : Real; $roastLevel : Text; $notes : Text) -> $result : Object

var $lot : cs.GreenLotsEntity
var $roast : cs.RoastBatchesEntity
var $st : Object
var $ok : Boolean

$result:=New object("success"; False; "message"; ""; "batchID"; 0)

$lot:=ds.GreenLots.get($lotID)
If ($lot=Null)
	$result.message:="The chosen green lot no longer exists. Refresh and try again."
	Return $result
End if
If ($greenKg<=0)
	$result.message:="Green coffee used must be greater than 0 kg."
	Return $result
End if
If ($yieldKg<=0)
	$result.message:="Roasted yield must be greater than 0 kg."
	Return $result
End if
If ($yieldKg>$greenKg)
	$result.message:="Roasted yield cannot exceed the green coffee charged."
	Return $result
End if
If ($greenKg>($lot.remainingKg+0.0005))
	$result.message:="Only "+CR_FmtKg($lot.remainingKg)+" kg of "+$lot.beanName+" remains in "+$lot.lotCode+". This roast needs "+CR_FmtKg($greenKg)+" kg."
	Return $result
End if

ds.startTransaction()
$lot.remainingKg:=Round($lot.remainingKg-$greenKg; 3)
$st:=$lot.save()
$ok:=$st.success

If ($ok)
	$roast:=ds.RoastBatches.new()
	$roast.batchCode:=CR_NextCode("roast")
	$roast.greenLot:=$lot
	$roast.roastDate:=Current date
	$roast.greenKg:=Round($greenKg; 3)
	$roast.yieldKg:=Round($yieldKg; 3)
	If ($roastLevel="")
		$roast.roastLevel:="Medium"
	Else
		$roast.roastLevel:=$roastLevel
	End if
	$roast.notes:=$notes
	$st:=$roast.save()
	$ok:=$st.success
End if

If ($ok)
	ds.validateTransaction()
	$result.success:=True
	$result.batchID:=$roast.ID
	$result.message:="Roast "+$roast.batchCode+" created: "+CR_FmtKg($greenKg)+" kg green in, "+CR_FmtKg($yieldKg)+" kg roasted out."
Else
	ds.cancelTransaction()
	$result.message:="The roast could not be saved. No stock was changed."
End if
Return $result
