// Advances the guided tour one step; the last step ends the tour.
#DECLARE() -> $state : Object

var $steps : Collection
var $step : Integer
$steps:=CR_TutorialSteps()
$step:=Num(CR_StateGet("tutorialStep"))
If ($step<0)
	$step:=0
End if
If ($step>=($steps.length-1))
	CR_StateSet("tutorialStep"; String($steps.length-1))
	CR_StateSet("tutorialActive"; "0")
Else
	CR_StateSet("tutorialStep"; String($step+1))
End if
$state:=CR_TutorialState()
Return $state
