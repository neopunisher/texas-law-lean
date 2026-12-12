import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1979-ortiz-v-state-2444767/case.md`, formalized. -/

namespace Cases.C2444767

open TxLaw.Rules.PE.CulpabilityAndParties

#date "the offense was committed" (date 1976 12 8)

/-- What Ortiz did before and during the shooting: he was there. The intent is
granted to the State, to show that the absence of an act decides it. -/
def presentOnly : Complicity := { present := true, acts := [], wantedOffense := true }

/-- The State's get-away reading: an act of aid, but no evidence of the intent. -/
def aidWithoutIntent : Complicity := { present := true, acts := [.aided], wantedOffense := false }

def ortiz : Party := { complicity := some presentOnly }
def ortizGetaway : Party := { complicity := some aidWithoutIntent }

#rules ortiz presentOnly

#claim "Ortiz is not a party: presence, and flight afterwards, are not enough" :
  s7_01a ortiz = false

#claim "Nor is he one without evidence that he wanted the shooting, even if standing by is aid" :
  s7_01a ortizGetaway = false

#rejected "Jury: Ortiz is guilty as a party on this evidence" :
  s7_02a presentOnly = true

end Cases.C2444767
