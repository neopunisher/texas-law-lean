import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! The facts of `cases/texcrimapp-2003-parfait-v-state-1587370/case.md`, formalized. -/

namespace Cases.C1587370

#date "the offense was committed (stand-in; the opinion gives no date)" (date 2001 1 1)

/-- The sections § 3.03(b)(2)(A) listed, as the opinion quotes it. -/
def listed : List String := ["21.11", "22.011", "22.021", "25.02", "43.25"]

/-- The attempt itself, for `#rules` only; no claim rests on it. The act is the
jury's finding, which was not at issue. -/
def assault : Attempt :=
  { intended := .first, mind := { consciousObjective := true }, step := .other true }
def committed : Day := date 2001 1 1

#rules assault committed

#claim "The stacking list does not reach the attempted aggravated sexual assault" :
  attemptIsUnderListed listed = false

#rejected "Court of appeals: an attempt is also a conviction under the section attempted" :
  attemptIsUnderListed listed = true

end Cases.C1587370
