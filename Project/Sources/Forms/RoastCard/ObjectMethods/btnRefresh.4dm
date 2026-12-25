// Re-reads the ledgers, keeping the current batch and pack where possible.
If (Form.workspace.hasBatch)
	CR_FormHome(Form.workspace.batchID; Form.selectedPackID)
Else
	CR_FormHome(0; 0)
End if
CR_FormSetStatus("Ledgers reloaded from the database."; "info")
