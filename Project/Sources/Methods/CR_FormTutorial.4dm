// Renders the guided-tour panel and its buttons from persisted state.
#DECLARE($state : Object)

Form.tutTitle:=$state.title
Form.tutBody:=$state.body
Form.tutProgress:=$state.progress
Form.tutIsLast:=$state.isLast
If ($state.isLast)
	Form.tutNextLabel:="Finish"
Else
	Form.tutNextLabel:="Next step"
End if
OBJECT SET TITLE(*; "tutNext"; Form.tutNextLabel)
OBJECT SET VISIBLE(*; "tutPanel"; $state.active)
OBJECT SET VISIBLE(*; "tutAccent"; $state.active)
OBJECT SET VISIBLE(*; "tutTitle"; $state.active)
OBJECT SET VISIBLE(*; "tutBody"; $state.active)
OBJECT SET VISIBLE(*; "tutProgress"; $state.active)
OBJECT SET VISIBLE(*; "tutNext"; $state.active)
OBJECT SET VISIBLE(*; "tutClose"; $state.active)
