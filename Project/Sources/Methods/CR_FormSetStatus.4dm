// Writes the operator status banner: tone is "ok", "error" or "info".
#DECLARE($message : Text; $tone : Text)

Form.statusMessage:=$message
Form.statusTone:=$tone
If ($tone="error")
	OBJECT SET RGB COLORS(*; "statusBanner"; 0xFFF1ED; 0x8C1D18; 0x8C1D18)
Else
	If ($tone="ok")
		OBJECT SET RGB COLORS(*; "statusBanner"; 0xEAF3E6; 0x1F4D26; 0x1F4D26)
	Else
		OBJECT SET RGB COLORS(*; "statusBanner"; 0xF3E9DA; 0x4A3525; 0x4A3525)
	End if
End if
