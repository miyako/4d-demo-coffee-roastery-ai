// Application startup: seed demo data once, then open the roast-card studio.
CR_Seed()

var $win : Integer
$win:=Open form window("RoastCard"; Plain form window)
DIALOG("RoastCard"; New object)
CLOSE WINDOW($win)
