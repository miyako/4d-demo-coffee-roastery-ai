// Selection in the roast-batch list opens that batch's roast card.
If (Form.selectedBatch#Null)
	CR_FormShowBatch(Form.selectedBatch.ID; 0)
	CR_FormSetStatus("Opened "+Form.selectedBatch.batchCode+". The chain below is rebuilt from the ledger."; "info")
End if
