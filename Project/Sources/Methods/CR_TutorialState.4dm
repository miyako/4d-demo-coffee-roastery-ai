// Returns the persisted guided-tour step and its rendered text.
#DECLARE() -> $state : Object

var $steps : Collection
var $step : Integer
var $active : Boolean
var $last : Boolean

$steps:=CR_TutorialSteps()
$step:=Num(CR_StateGet("tutorialStep"))
If ($step<0)
	$step:=0
End if
If ($step>=$steps.length)
	$step:=$steps.length-1
End if
$active:=(CR_StateGet("tutorialActive")#"0")
$state:=New object
$state.steps:=$steps.length
$state.step:=$step
$state.active:=$active
$last:=($step=($steps.length-1))
$state.isLast:=$last
$state.title:=$steps[$step].title
$state.body:=$steps[$step].body
$state.progress:="STEP "+String($step+1)+" OF "+String($steps.length)
Return $state
