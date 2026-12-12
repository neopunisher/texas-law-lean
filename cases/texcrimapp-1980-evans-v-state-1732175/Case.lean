import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-1980-evans-v-state-1732175/case.md`, formalized. -/

namespace Cases.C1732175

/-- The trial date is not stated; some day in 1977 is assumed. -/
def tried : Day := date 1977 6 1
#date "the case was tried (assumed; the robbery was 14 December 1976)" tried

/-- The application paragraph left out "without the owner's effective consent",
an element the jury had to find. Nobody asked for or objected to anything. -/
def omitted : Instruction := { subject := .lawOfTheCase }

/-- Raised for the first time on appeal. The paragraph did apply law to facts,
and on the theory alleged, so neither of those two flags is set. -/
def evans : Review :=
  { trial := tried, appealDecided := date 1980 9 17, elementOmitted := true }

#rules omitted
#rules evans

#claim "Leaving an element out of the application paragraph is error without any request" :
  isError omitted = true

#claim "Nothing was preserved: the complaint is first made on appeal" :
  preserved tried evans.complaint = false

#claim "Reversed: the charge is fundamentally defective" :
  reversal evans = some true

end Cases.C1732175
