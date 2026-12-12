import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2008-farrakhan-v-state-1876593/case.md`, formalized. -/

namespace Cases.C1876593

open TxLaw.Rules.CR.JuryChargeAndPunishment

#date "the offense was committed" (date 2004 6 11)
def decided : Day := date 2008 3 12

/-- Penal Code § 38.04, as charged: with a motor vehicle. -/
def evading : Offense :=
  { mental := .intentional,
    elements := ["flees", "knows the person is a peace officer",
      "officer lawfully attempting to arrest or detain", "motor vehicle"] }

/-- Transp. Code § 545.421(a), (b). -/
def fleeing : Offense :=
  { mental := .knowing,
    elements := ["flees", "motor vehicle", "pursuing police vehicle",
      "visual or audible signal to stop", "officer in uniform displaying badge",
      "police vehicle bears insignia"] }

#rules fleeing evading decided

#claim "Fleeing is not a lesser included offense of evading detention as charged" :
  lesserIncluded fleeing evading = false

#claim "The State could not have fleeing submitted as a lesser offense" :
  stateMaySubmit decided fleeing evading [] = some false

end Cases.C1876593
