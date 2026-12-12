import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules.CR.StatementsAndSuppression

/-! The facts of `cases/texcrimapp-1971-denny-v-state-1728547/case.md`, formalized. -/

namespace Cases.C1728547

#date "the stop and search" (date 1969 4 25)
def searched : Day := date 1969 4 25

/-- The unlit license plate light, seen by the officers. -/
def plateLight : Arrest :=
  { peaceOfficer := true, offense := .classC, perceived := .theOffense }

/-- The stop of the car. -/
def stop : Evidence := { act := .stop, sawTrafficViolation := true, offenseInView := true }

/-- The search of the car after an officer smelled burned marihuana. -/
def carSearch : Evidence := { act := .vehicleSearch, sawOrSmelledContraband := true }

#rules plateLight
#rules carSearch searched

#claim "Art. 14.01(b): the officers could arrest for the plate light offense committed in their view" :
  date 1967 8 28 ≤ searched ∧ authorized1401 plateLight = true

#claim "The stop did not make the evidence excludable" :
  excludedOn searched stop = false

#claim "The search on the smell of marihuana was supported; the evidence was admissible" :
  excludedOn searched carSearch = false

end Cases.C1728547
