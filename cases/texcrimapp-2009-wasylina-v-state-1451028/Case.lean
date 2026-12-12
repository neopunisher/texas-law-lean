import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CulpabilityAndParties
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2009-wasylina-v-state-1451028/case.md`, formalized. -/

namespace Cases.C1451028

open TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules.PE

#date "the appeal was decided" (date 2009 1 28)

def manslaughter : Offense := { mental := .reckless, injury := 3, victim := "Guthrie" }

def negligentHomicide : Offense :=
  { mental := .criminalNegligence, injury := 3, victim := "Guthrie" }

#rules negligentHomicide manslaughter

#claim "Criminally negligent homicide is a lesser included offense of manslaughter" :
  lesserIncluded negligentHomicide manslaughter = true

#claim "Proof of recklessness proves criminal negligence" :
  CulpabilityAndParties.s6_02e .reckless .criminalNegligence = true

#rejected "Proof of recklessness is no proof of criminal negligence (court of appeals)" :
  CulpabilityAndParties.s6_02e .reckless .criminalNegligence = false

end Cases.C1451028
