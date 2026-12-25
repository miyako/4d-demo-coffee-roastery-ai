// Allocates bags from the selected pack run. Over-allocation is rejected by
// CR_CreateAllocation before anything is written.
var $r : Object
var $batchID : Integer
var $packID : Integer
If (Form.workspace.hasBatch)
	$batchID:=Form.workspace.batchID
	$packID:=Form.selectedPackID
	$r:=CR_CreateAllocation($packID; Form.allocCustomer; Num(Form.allocBags))
	If ($r.success)
		CR_FormShowBatch($batchID; $packID)
		Form.allocCustomer:=""
		CR_FormSetStatus($r.message; "ok")
	Else
		CR_FormSetStatus($r.message; "error")
	End if
Else
	CR_FormSetStatus("Select a roast batch and a pack run before allocating."; "error")
End if
