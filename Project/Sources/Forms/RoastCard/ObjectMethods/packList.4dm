// Selection in the pack-run list becomes the target for allocation.
If (Form.selectedPack#Null)
	Form.selectedPackID:=Form.selectedPack.ID
	Form.wPackFocus:="PACK FOCUS · "+Form.selectedPack.remainingText
End if
