import TxLaw.Cases.Harness
import TxLaw.Rules.PE.RobberyAndBurglary
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2000-mccain-v-state-1376987/case.md`, formalized. -/

namespace Cases.C1376987

open PE.RobberyAndBurglary

#date "the offense was committed (1995; the day is not given)" (date 1995 6 1)
def committed : Day := date 1995 6 1

/-- The butcher knife: in the back pocket, partly sticking out, seen by the
complainant; never touched, brandished or spoken of. -/
def knifeAsSeen : Weapon := { possessed := true, shown := true }

/-- The same, with the court's first holding taken as a finding: capable of
causing death or serious bodily injury in its intended use. -/
def knife : Weapon := { knifeAsSeen with capableAsUsed := true }

/-- A knife completely hidden by clothing, with nothing more. -/
def hiddenKnife : Weapon := { possessed := true, capableAsUsed := true }

/-- The door kicked in, repeated blows, her car and pager gone. -/
def attack : RobberyFacts :=
  { harm := { physicalPain := true }, harmMental := .intentional, weapon := knife }

#rules attack committed

#claim "The partly exposed knife was used or exhibited" :
  knifeAsSeen.usedOrExhibited = true

#claim "Aggravated robbery, first degree (knife found deadly)" :
  robberyGradeOn committed attack = some .first

#rejected "Court of appeals: only robbery, the knife not used or exhibited" :
  robberyGradeOn committed attack = some .second

#claim "A completely concealed knife would not be used or exhibited without more" :
  hiddenKnife.usedOrExhibited = false

end Cases.C1376987
