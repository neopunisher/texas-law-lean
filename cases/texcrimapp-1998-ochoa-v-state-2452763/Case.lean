import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1998-ochoa-v-state-2452763/case.md`, formalized. -/

namespace Cases.C2452763

#date "the offense was committed" (date 1994 6 16)
def committed : Day := date 1994 6 16

/-- The act read as penetration of the child's anus. -/
def asPenetration : Facts :=
  { victimAge := 6, penetratedAnus := true, monthsActorOlder := 144 }

/-- The act read as contact only, with intent to arouse or gratify. -/
def asContact : Facts :=
  { victimAge := 6, touchedAnusOrGenitals := true, intentToArouse := true, monthsActorOlder := 144 }

/-- The penetration as charged. -/
def penetration : Act := .penetration .anus .sexualOrgan
/-- The touching inherent in that same act. -/
def contact : Act := .contact .anus .sexualOrgan true

#rules asPenetration committed penetration contact

#claim "Read as penetration, the act is aggravated sexual assault" :
  offense22021On committed asPenetration = some true

#claim "Read as contact only, it is indecency with a child and not aggravated sexual assault" :
  offense2111On committed asContact = some true ∧ offense22021On committed asContact = some false

#claim "One act: only one offense" :
  separateOffenses penetration contact = some false

#rejected "State: convictions for both offenses on the one act" :
  separateOffenses penetration contact = some true

end Cases.C2452763
