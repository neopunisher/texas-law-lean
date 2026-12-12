import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1982-duwe-v-state-1798673/case.md`, formalized. -/

namespace Cases.C1798673

#date "the offense was committed" (date 1977 8 30)
def committed : Day := date 1977 8 30

/-- What the application paragraph of the charge required the jury to find. -/
def asCharged : Facts :=
  { victimAge := 12, touchedAnusOrGenitals := true, intentionallyOrKnowingly := true,
    intentToArouse := false, monthsActorOlder := 240 }

/-- What the indictment alleged: the same, with the intent to arouse. -/
def asIndicted : Facts := { asCharged with intentToArouse := true }

#rules asCharged committed

#claim "The conduct the charge authorized a conviction for is not an offense" :
  ∀ n, n < 17 → offense2111On committed { asCharged with victimAge := n } = some false

#claim "The indictment alleged indecency with a child" :
  offense2111On committed asIndicted = some true

end Cases.C1798673
