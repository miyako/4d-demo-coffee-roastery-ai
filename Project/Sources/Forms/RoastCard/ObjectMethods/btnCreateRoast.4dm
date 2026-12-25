// Creates a roast from the chosen green lot and the draft quantities.
var $lot : cs.GreenLotsEntity
var $lotID : Integer
var $r : Object

$lot:=ds.GreenLots.query("lotCode = :1"; Form.draftLot).first()
If ($lot#Null)
	$lotID:=$lot.ID
End if

$r:=CR_CreateRoast($lotID; Form.draftGreenKg; Form.draftYieldKg; Form.draftLevel; "Created in the roast-card studio.")
If ($r.success)
	CR_FormHome($r.batchID; 0)
	CR_FormSetStatus($r.message; "ok")
Else
	CR_FormSetStatus($r.message; "error")
End if
