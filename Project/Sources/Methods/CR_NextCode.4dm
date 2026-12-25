// Generates the next human-readable code for a ledger kind.
#DECLARE($kind : Text) -> $code : Text

var $prefix : Text
var $count : Integer
Case of
	: ($kind="roast")
		$prefix:="R"
		$count:=ds.RoastBatches.all().length
	: ($kind="pack")
		$prefix:="P"
		$count:=ds.PackRuns.all().length
	: ($kind="alloc")
		$prefix:="A"
		$count:=ds.Allocations.all().length
	Else
		$prefix:="X"
		$count:=0
End case
$code:=$prefix+"-"+String(Year of(Current date))+"-"+String($count+1; "000")
