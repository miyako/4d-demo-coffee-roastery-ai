// Reports window form method: builds the three reconciled ledgers on load.
Case of
	: (Form event code=On Load)
		var $r : Object:=CR_Reports()
		Form.lotRows:=$r.lotRows
		Form.roastRows:=$r.roastRows
		Form.packRows:=$r.packRows
		Form.statusText:=$r.statusText
		Form.statusBadge:=$r.statusBadge
		Form.checkedAtText:="Reconciled "+$r.checkedAtText+" · "+String($r.lotsChecked)+" lots · "+String($r.roastsChecked)+" roasts · "+String($r.packsChecked)+" pack runs"
End case
