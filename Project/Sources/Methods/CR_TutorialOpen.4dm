// Reopens the guided tour, restarting it when it had already finished.
#DECLARE() -> $state : Object

var $steps : Collection
var $step : Integer
$steps:=CR_TutorialSteps()
$step:=Num(CR_StateGet("tutorialStep"))
If (($step>=($steps.length-1)) | ($step<0))
	$step:=0
End if
CR_StateSet("tutorialStep"; String($step))
CR_StateSet("tutorialActive"; "1")
$state:=CR_TutorialState()
Return $state
