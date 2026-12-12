import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.PleasAndWaivers

/-! The facts of `cases/texcrimapp-1967-morales-v-state-2445419/case.md`, formalized. -/

namespace Cases.C2445419

#date "the pleas were taken" (date 1966 9 13)
def pleaded : Day := date 1966 9 13

/-- The burglary: a felony less than capital. -/
def burglary : Waiver := { charge := .felony }

/-- The companion robbery with firearms: capital, death waived by the State. -/
def robbery : Waiver := { charge := .capitalDeathWaived }

#rules robbery pleaded

#claim "No separate punishment stage on a guilty plea before the court" :
  TxLaw.Rules.CR.JuryChargeAndPunishment.bifurcated false false false = false

#rejected "Appellant: art. 37.07 § 2(b) gave him a separate punishment hearing" :
  TxLaw.Rules.CR.JuryChargeAndPunishment.bifurcated false false false = true

#claim "Robbery: with death waived, the capital jury could be waived on a guilty plea" :
  validWaiver robbery pleaded = true

end Cases.C2445419
