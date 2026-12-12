import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1981-williams-v-state-1796934/case.md`, formalized. -/

namespace Cases.C1796934

/-- The trial date is not stated; some day in 1977 is assumed. -/
def tried : Day := date 1977 6 1
#date "the case was tried (assumed; the robbery was in January 1977)" tried

/-- The application paragraph left out "without the owner's effective consent". -/
def omitted : Instruction := { subject := .lawOfTheCase }

/-- No objection was made to the charge. The abstract part did define unlawful
appropriation; the fault is in the application paragraph, so `abstractOnly` is
false. -/
def williams : Review :=
  { trial := tried, appealDecided := date 1981 6 10, elementOmitted := true }

#rules omitted
#rules williams

#claim "Leaving an element out of the application paragraph is error without any request" :
  isError omitted = true

#claim "Reversed for fundamental error, with no objection" :
  reversal williams = some true

end Cases.C1796934
