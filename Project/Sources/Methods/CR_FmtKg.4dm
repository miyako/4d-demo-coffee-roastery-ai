// Formats kilograms with a fixed two-decimal, dot-separated presentation.
#DECLARE($value : Real) -> $text : Text

$text:=String(Round($value; 2); "###0.00")
