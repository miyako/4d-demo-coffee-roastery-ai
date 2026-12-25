// Headless form smoke test: load the form, run the same initialisation as its
// On Load, verify the bindings got populated and capture the offscreen form.
#DECLARE()

CR_Seed()
FORM LOAD("RoastCard")

Form.draftYieldKg:=4
Form.draftLevel:="Medium"
Form.packGrams:=250
Form.packCount:=16
Form.allocCustomer:=""
Form.allocBags:=10
Form.draftLot:=""
Form.statusMessage:="Ready."
Form.statusTone:="info"
CR_FormHome(0; 0)

CR_FormSetStatus("Headless form smoke test."; "info")
CR_FormTutorial(CR_TutorialState())


var $state : Object:=Form
var $file : 4D.File
$file:=File("/PACKAGE/test-results/form-state.json")
$file.parent.create()
$file.setText(JSON Stringify($state; *))


FORM UNLOAD
QUIT 4D
