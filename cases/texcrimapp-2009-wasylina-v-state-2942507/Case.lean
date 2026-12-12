import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.CR.JuryChargeAndPunishment
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! Wasylina v. State (2009): see case.md. -/

namespace Cases.C2942507

#date "the death (date not stated; stand-in)" (date 2006 1 1)

/-- Aware of a substantial, unjustifiable risk of death and consciously
disregarding it; nothing about failing to perceive it. -/
def recklessMind : Mind :=
  { awareOfRisk := true, disregardedRisk := true, riskSubstantialUnjustifiable := true,
    grossDeviation := true }

/-- § 19.04: "recklessly causes the death of an individual". -/
def manslaughter : CR.JuryChargeAndPunishment.Offense :=
  { mental := .reckless, injury := 3, victim := "the deceased" }

/-- § 19.05: "causes the death of an individual by criminal negligence". -/
def negligentHomicide : CR.JuryChargeAndPunishment.Offense :=
  { mental := .criminalNegligence, injury := 3, victim := "the deceased" }

#rules recklessMind
#rules negligentHomicide manslaughter

#claim "Proof of recklessness proves the lesser state of criminal negligence" :
  s6_02e .reckless .criminalNegligence = true ∧
  s6_02a (some .criminalNegligence) (some .reckless) = true

#claim "Conscious disregard of the risk is enough for criminally negligent homicide" :
  actsWith .criminalNegligence .result recklessMind = true

#claim "Criminally negligent homicide is a lesser-included offense of manslaughter" :
  CR.JuryChargeAndPunishment.lesserIncluded negligentHomicide manslaughter = true

#rejected "Court of appeals: proof of only recklessness is no proof of criminal negligence" :
  actsWith .criminalNegligence .result recklessMind = false

end Cases.C2942507
