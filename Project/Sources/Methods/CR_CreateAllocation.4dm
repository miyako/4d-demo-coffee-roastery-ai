// Allocates packed bags to a customer. Any request above the remaining bag
// count of the chosen pack run is rejected; nothing is saved.
#DECLARE($packRunID : Integer; $customer : Text; $bagCount : Integer) -> $result : Object

var $pack : cs.PackRunsEntity
var $alloc : cs.AllocationsEntity
var $st : Object
var $allocated : Integer
var $remaining : Integer
var $a : cs.AllocationsEntity

$result:=New object("success"; False; "message"; ""; "allocID"; 0)

$pack:=ds.PackRuns.get($packRunID)
If ($pack=Null)
	$result.message:="Select a pack run before allocating."
	Return $result
End if
If (Trim($customer)="")
	$result.message:="Enter the customer receiving the bags."
	Return $result
End if
If ($bagCount<1)
	$result.message:="Allocate at least one bag."
	Return $result
End if

$allocated:=0
For each ($a; $pack.allocations)
	$allocated:=$allocated+$a.bagCount
End for each
$remaining:=$pack.bagCount-$allocated

If ($bagCount>$remaining)
	$result.message:="Only "+String($remaining)+" bag(s) remain in "+$pack.packCode+". Requested "+String($bagCount)+"; the allocation was rejected and nothing was saved."
	Return $result
End if

$alloc:=ds.Allocations.new()
$alloc.allocCode:=CR_NextCode("alloc")
$alloc.packRun:=$pack
$alloc.allocatedOn:=Current date
$alloc.customer:=Trim($customer)
$alloc.bagCount:=$bagCount
$alloc.notes:=""
$st:=$alloc.save()

If ($st.success)
	$result.success:=True
	$result.allocID:=$alloc.ID
	$result.message:="Allocated "+String($bagCount)+" bag(s) to "+$alloc.customer+" as "+$alloc.allocCode+". "+String($remaining-$bagCount)+" bag(s) remain in "+$pack.packCode+"."
Else
	$result.message:="The allocation could not be saved. No stock was changed."
End if
Return $result
