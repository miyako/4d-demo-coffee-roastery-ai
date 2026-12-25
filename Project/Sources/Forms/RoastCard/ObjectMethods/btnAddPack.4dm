// Adds a packing run to the batch currently on the roast card.
var $r : Object
var $batchID : Integer
If (Form.workspace.hasBatch)
	$batchID:=Form.workspace.batchID
	$r:=CR_CreatePack($batchID; Num(Form.packGrams); Num(Form.packCount); "Packed in the roast-card studio.")
	If ($r.success)
		CR_FormShowBatch($batchID; $r.packID)
		CR_FormSetStatus($r.message; "ok")
	Else
		CR_FormSetStatus($r.message; "error")
	End if
Else
	CR_FormSetStatus("Select or create a roast batch before packing."; "error")
End if
