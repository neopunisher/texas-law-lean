import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1993-hernandez-v-state-1750852/case.md`, formalized. -/

namespace Cases.C1750852

open PE.SexualOffenses

def committed : Day := date 1985 2 8
#date "the offense was committed" committed

/-- Penetration of a girl under seventeen who is not the actor's spouse; consent
not put in issue; the proffered evidence of promiscuity taken as true. The exact
age is not given (14 to 16 give the same result). -/
def consentNotRaised : Facts :=
  { victimAge := 14, penetratedSexualOrgan := true, childPromiscuous := true, consented := false,
    monthsActorOlder := 48 }

/-- The same with the complainant's consent asserted. -/
def consentRaised : Facts := { consentNotRaised with consented := true }

#rules consentNotRaised committed

#claim "Promiscuity defense of § 22.011(d)(1) is open whether or not consent is raised" :
  promiscuityOn committed consentNotRaised = true ∧ promiscuityOn committed consentRaised = true

end Cases.C1750852
