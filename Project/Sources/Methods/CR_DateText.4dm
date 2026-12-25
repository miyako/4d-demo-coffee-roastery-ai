// Formats a date as YYYY-MM-DD without relying on the machine locale.
#DECLARE($d : Date) -> $text : Text

If ($d=!00-00-00!)
	$text:=""
Else
	$text:=String(Year of($d))+"-"+String(Month of($d); "00")+"-"+String(Day of($d); "00")
End if
