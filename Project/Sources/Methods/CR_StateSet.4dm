// Writes an application state value, creating the row on first use.
#DECLARE($key : Text; $value : Text)

var $row : cs.SeedStateEntity
$row:=ds.SeedState.query("stateKey = :1"; $key).first()
If ($row=Null)
	$row:=ds.SeedState.new()
	$row.stateKey:=$key
End if
$row.stateValue:=$value
var $status : Object:=$row.save()
If (Not($status.success))
	// State is advisory (seeding and tutorial); a failed write must not stop work.
End if
