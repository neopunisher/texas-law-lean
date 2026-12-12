import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1976-bayona-v-state-1512490/case.md`, formalized. -/

namespace Cases.C1512490

open TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules.PE.CulpabilityAndParties

#date "the offense was committed" (date 1974 7 27)
def committed : Day := date 1974 7 27

/-- § 19.07: causes death by criminal negligence (the offense charged). -/
def negligentHomicide : Offense :=
  { mental := .criminalNegligence, injury := 3, victim := "David Martinez" }

/-- § 22.01(a)(1): intentionally, knowingly or recklessly causes bodily injury. -/
def assault : Offense :=
  { mental := .reckless, injury := 1, victim := "David Martinez" }

/-- The same two definitions as § 6.02 reads them. -/
def negligentHomicideMens : Definition := { prescribes := some .criminalNegligence }
def assaultMens : Definition := { prescribes := some .reckless }

#rules assault negligentHomicide
#rules assaultMens committed

#claim "Assault is not a lesser included offense of criminally negligent homicide" :
  lesserIncluded assault negligentHomicide = false

#claim "Proof of criminal negligence is not the culpability assault requires" :
  s6_02a (requiredMensOn committed assaultMens)
    (requiredMensOn committed negligentHomicideMens) = false

#rejected "Trial court: assault was an included offense of the charge" :
  lesserIncluded assault negligentHomicide = true

end Cases.C1512490
