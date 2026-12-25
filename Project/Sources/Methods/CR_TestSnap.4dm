// CALL FORM chain: waits for the display, dumps the live state, captures the
// form offscreen and then accepts the dialog.
#DECLARE()

DELAY PROCESS(Current process; 500)
var $state : Object:=Form
var $file : 4D.File
$file:=File("/PACKAGE/test-results/form-state.json")
$file.parent.create()
$file.setText(JSON Stringify($state; *))

var $shot : Picture
FORM SCREENSHOT($shot)
var $blob : Blob
PICTURE TO BLOB($shot; $blob; ".png")
BLOB TO DOCUMENT("/PACKAGE/previews/RoastCard-live.png"; $blob)
ACCEPT
