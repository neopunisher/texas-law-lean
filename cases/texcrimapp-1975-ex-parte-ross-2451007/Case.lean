import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! The facts of `cases/texcrimapp-1975-ex-parte-ross-2451007/case.md`, formalized. -/

namespace Cases.C2451007

#date "the offense was committed (stand-in; the opinion gives no date)" (date 1974 9 1)
def committed : Day := date 1974 9 1

/-- Art. 6701l-1: names no mental state and does not say none is required. -/
def dwi : Definition := { offense := .drivingWhileIntoxicated }

#rules dwi committed

#claim "Driving under the influence requires no culpable mental state" :
  requiredMensOn committed dwi = none

#claim "A conviction without proof of a mental state stands" :
  s6_02a (requiredMensOn committed dwi) none = true

#rejected "Petitioner: § 6.02 requires at least recklessness" :
  requiredMensOn committed dwi = some .reckless

end Cases.C2451007
