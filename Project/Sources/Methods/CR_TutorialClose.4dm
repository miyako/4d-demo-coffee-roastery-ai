// Hides the guided tour but keeps its step so Guide can resume it.
#DECLARE() -> $state : Object

CR_StateSet("tutorialActive"; "0")
$state:=CR_TutorialState()
Return $state
