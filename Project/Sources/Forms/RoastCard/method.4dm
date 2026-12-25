// Main window form method. Initialises the draft values, loads the lists and
// shows the persisted guided-tour state.
Case of
	: (Form event code=On Load)
		Form.draftGreenKg:=5
		Form.draftYieldKg:=4
		Form.draftLevel:="Medium"
		Form.packGrams:=250
		Form.packCount:=16
		Form.allocCustomer:=""
		Form.allocBags:=10
		Form.draftLot:=""
		Form.statusMessage:="Ready."
		Form.statusTone:="info"
		CR_FormHome(0; 0)
		CR_FormSetStatus("Ready. Lot L-2026-001 holds 20.00 kg — the draft consumes 5.00 kg and yields 4.00 kg."; "info")
		CR_FormTutorial(CR_TutorialState())
End case
