// Reads an application state value; returns "" when the key is absent.
#DECLARE($key : Text) -> $value : Text

var $row : cs.SeedStateEntity
$row:=ds.SeedState.query("stateKey = :1"; $key).first()
If ($row=Null)
	$value:=""
Else
	$value:=$row.stateValue
End if
