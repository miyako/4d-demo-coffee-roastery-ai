// Opens the roast-card form with a live datastore, lets On Load run and
// chains a capture. Run with the full 4D binary (not --headless).
#DECLARE()

CR_Seed()
var $form : Object
$form:={}
var $window : Integer
$window:=Open form window("RoastCard"; Plain form window)
DIALOG("RoastCard"; $form; *)
CALL FORM($window; Formula(CR_TestSnap))
QUIT 4D
