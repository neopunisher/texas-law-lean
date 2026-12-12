import TxLaw.Cases.Harness
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.AssaultGrading
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.JuryChargeAndPunishment

/-! The facts of `cases/texcrimapp-2013-wortham-v-state-2947463/case.md`, formalized. -/

namespace Cases.C2947463

#date "the offense was committed" (date 2010 3 10)
def committed : Day := date 2010 3 10

/-- The offense as indicted. -/
def charged : Offense :=
  { mental := .knowing, injury := 2, victim := "C.B.",
    elements := ["a child", "by act", "by shaking", "by restricting her airflow"] }

def recklessInjury : Offense :=
  { mental := .reckless, injury := 2, victim := "C.B.", elements := ["a child", "by act"] }

def negligentInjury : Offense := { recklessInjury with mental := .criminalNegligence }

/-- He shook her to revive her: at most reckless, or at most negligent. -/
def shookToRevive : Account := { mentalShown := some .reckless }
def shookToReviveNegligently : Account := { mentalShown := some .criminalNegligence }

/-- C.B.'s injury, with the mental state charged. -/
def cb : TxLaw.Rules.PE.AssaultGrading.Facts :=
  { injury := { substantialRiskOfDeath := true, impairment := true }
    injuryMens := some .knowing
    victim := { age := 2 } }

def cbReckless : TxLaw.Rules.PE.AssaultGrading.Facts := { cb with injuryMens := some .reckless }

def cbNegligent : TxLaw.Rules.PE.AssaultGrading.Facts :=
  { cb with injuryMens := some .criminalNegligence }

#rules recklessInjury charged
#rules cb committed

#claim "Reckless injury to a child by act is a lesser included offense" :
  lesserIncluded recklessInjury charged = true

#claim "Criminally negligent injury to a child by act is a lesser included offense" :
  lesserIncluded negligentInjury charged = true

#rejected "Court of appeals: not a lesser included offense of the offense charged" :
  lesserIncluded recklessInjury charged = false

#claim "Entitled to the reckless instruction on request" :
  defenseEntitled true recklessInjury charged [shookToRevive] = true

#claim "Entitled to the criminal negligence instruction on request" :
  defenseEntitled true negligentInjury charged [shookToReviveNegligently] = true

#claim "Charged offense: first degree felony" :
  TxLaw.Rules.PE.AssaultGrading.injuryGradeOn committed cb = .offense .first

#claim "Reckless: second degree" :
  TxLaw.Rules.PE.AssaultGrading.injuryGradeOn committed cbReckless = .offense .second

#claim "Criminally negligent: state jail felony" :
  TxLaw.Rules.PE.AssaultGrading.injuryGradeOn committed cbNegligent = .offense .stateJail

end Cases.C2947463
