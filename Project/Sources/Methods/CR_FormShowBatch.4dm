// Fills the roast-card form (or any form holding the same bindings) from one
// batch. Called in a form context: reads and writes the current Form object.
#DECLARE($batchID : Integer; $preferPackID : Integer)

var $ws : Object
$ws:=CR_Workspace($batchID; $preferPackID)
Form.workspace:=$ws
Form.packs:=$ws.packs
Form.allocs:=$ws.allocs
Form.selectedPack:=Null
Form.selectedPackID:=$ws.selectedPackID

If ($ws.hasBatch)
	Form.wBatchCode:=$ws.batchCode
	Form.wBatchMeta:=$ws.beanName+" · lot "+$ws.lotCode+" · roasted "+$ws.roastDateText+" · "+$ws.roastLevel
	Form.wGreenText:=$ws.greenText
	Form.wYieldText:=$ws.yieldText
	Form.wYieldPct:=$ws.yieldPctText
	Form.wPackedText:=$ws.totalPackedText
	Form.wUnpackedText:=$ws.unpackedText
	Form.wTotalBagsText:=$ws.totalBagsText
	Form.wAllocatedText:=$ws.allocatedText
	Form.wRemainingBagsText:=$ws.remainingBagsText
	Form.wPackFocus:="PACK FOCUS · "+$ws.packRemainingText
	Form.flowLot:=$ws.flowLot
	Form.flowGreen:=$ws.flowGreen
	Form.flowRoast:=$ws.flowRoast
	Form.flowPack:=$ws.flowPack
	Form.flowAlloc:=$ws.flowAlloc
	Form.flowRemain:=$ws.flowRemain
Else
	Form.wBatchCode:="No batch yet"
	Form.wBatchMeta:="Create a roast to start a traceability chain."
	Form.wGreenText:="—"
	Form.wYieldText:="—"
	Form.wYieldPct:="—"
	Form.wPackedText:="—"
	Form.wUnpackedText:="—"
	Form.wTotalBagsText:="—"
	Form.wAllocatedText:="—"
	Form.wRemainingBagsText:="—"
	Form.wPackFocus:="PACK FOCUS · —"
	Form.flowLot:="No green lot selected"
	Form.flowGreen:=""
	Form.flowRoast:="No roast batch"
	Form.flowPack:="No pack run"
	Form.flowAlloc:="No allocation"
	Form.flowRemain:="—"
End if
