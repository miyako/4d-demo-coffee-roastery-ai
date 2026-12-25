// Non-destructive, idempotent demo seeding. Existing data is never replaced.
// The sample lot L-2026-001 is left at 20 kg so the brief's acceptance
// scenario can be performed from a clean launch.
#DECLARE() -> $seeded : Boolean

var $st : Object
var $lot1 : cs.GreenLotsEntity
var $lot2 : cs.GreenLotsEntity
var $lot3 : cs.GreenLotsEntity
var $lot4 : cs.GreenLotsEntity
var $roast0 : cs.RoastBatchesEntity
var $pack0 : cs.PackRunsEntity
var $alloc0 : cs.AllocationsEntity

$seeded:=False
If (CR_StateGet("seedVersion")="2026.12.1")
	Return $seeded
End if

// Never seed into a datastore that already holds user data.
If ((ds.GreenLots.all().length>0) | (ds.RoastBatches.all().length>0) | (ds.PackRuns.all().length>0) | (ds.Allocations.all().length>0))
	CR_StateSet("seedVersion"; "2026.12.1")
	Return $seeded
End if

ds.startTransaction()

$lot1:=ds.GreenLots.new()
$lot1.lotCode:="L-2026-001"
$lot1.beanName:="Gedeb Washed"
$lot1.origin:="Ethiopia"
$lot1.receivedKg:=20
$lot1.remainingKg:=20
$lot1.receivedOn:=Add to date(Current date; 0; 0; -12)
$lot1.notes:="Sample lot for the acceptance scenario. 20 kg available."
$st:=$lot1.save()

If ($st.success)
	$lot2:=ds.GreenLots.new()
	$lot2.lotCode:="L-2026-002"
	$lot2.beanName:="Huila Anaerobic"
	$lot2.origin:="Colombia"
	$lot2.receivedKg:=30
	$lot2.remainingKg:=30
	$lot2.receivedOn:=Add to date(Current date; 0; 0; -9)
	$lot2.notes:="Honey-processed experimental lot."
	$st:=$lot2.save()
End if

If ($st.success)
	$lot3:=ds.GreenLots.new()
	$lot3.lotCode:="L-2026-003"
	$lot3.beanName:="Kirinyaga AA"
	$lot3.origin:="Kenya"
	$lot3.receivedKg:=18
	$lot3.remainingKg:=8
	$lot3.receivedOn:=Add to date(Current date; 0; 0; -18)
	$lot3.notes:="10 kg already roasted in R-2026-000."
	$st:=$lot3.save()
End if

If ($st.success)
	$lot4:=ds.GreenLots.new()
	$lot4.lotCode:="L-2026-004"
	$lot4.beanName:="Decaf EA"
	$lot4.origin:="Colombia"
	$lot4.receivedKg:=12
	$lot4.remainingKg:=12
	$lot4.receivedOn:=Add to date(Current date; 0; 0; -30)
	$lot4.notes:="Low-stock reorder trigger at 3 kg."
	$st:=$lot4.save()
End if

// A completed batch shows the whole chain in reports before the user starts.
If ($st.success)
	$roast0:=ds.RoastBatches.new()
	$roast0.batchCode:="R-2026-000"
	$roast0.greenLot:=$lot3
	$roast0.roastDate:=Add to date(Current date; 0; 0; -2)
	$roast0.greenKg:=10
	$roast0.yieldKg:=8.2
	$roast0.roastLevel:="Medium"
	$roast0.notes:="Seeded completed batch."
	$st:=$roast0.save()
End if

If ($st.success)
	$pack0:=ds.PackRuns.new()
	$pack0.packCode:="P-2026-000"
	$pack0.roastBatch:=$roast0
	$pack0.packedOn:=Add to date(Current date; 0; 0; -1)
	$pack0.bagGrams:=340
	$pack0.bagCount:=12
	$pack0.notes:="Seeded 340 g retail run."
	$st:=$pack0.save()
End if

If ($st.success)
	$alloc0:=ds.Allocations.new()
	$alloc0.allocCode:="A-2026-000"
	$alloc0.packRun:=$pack0
	$alloc0.allocatedOn:=Current date
	$alloc0.customer:="Juniper Deli"
	$alloc0.bagCount:=8
	$alloc0.notes:="Seeded wholesale allocation."
	$st:=$alloc0.save()
End if

If ($st.success)
	ds.validateTransaction()
	$seeded:=True
	CR_StateSet("seedVersion"; "2026.12.1")
	CR_StateSet("tutorialStep"; "0")
	CR_StateSet("tutorialActive"; "1")
Else
	ds.cancelTransaction()
End if
Return $seeded
