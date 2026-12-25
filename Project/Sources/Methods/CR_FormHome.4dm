// Reloads the two ledger lists and selects a batch + pack. Form context only.
#DECLARE($preferBatchID : Integer; $preferPackID : Integer)

var $state : Object
var $choice : Text
$state:=CR_BuildHome($preferBatchID)
Form.lots:=$state.lots
Form.batches:=$state.batches
Form.lotChoices:=$state.lotChoices
Form.selectedBatch:=Null

// Keep the operator's chosen lot unless it no longer exists.
var $found : Boolean:=False
For each ($choice; Form.lotChoices)
	If ($choice=Form.draftLot)
		$found:=True
	End if
End for each
If (Not($found))
	Form.draftLot:=$state.draftLot
End if

CR_FormShowBatch($state.selectBatch; $preferPackID)
