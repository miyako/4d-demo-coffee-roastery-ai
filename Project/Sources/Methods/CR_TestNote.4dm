// Appends one labelled check to a test result collection.
#DECLARE($checks : Collection; $label : Text; $ok : Boolean; $detail : Text)

var $tone : Text
If ($ok)
	$tone:="PASS"
Else
	$tone:="FAIL"
End if
$checks.push(New object("label"; $label; "ok"; $ok; "detail"; $detail))
LOG EVENT(Into system standard outputs; "["+$tone+"] "+$label+" — "+$detail+Char(Line feed))
