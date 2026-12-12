import TxLaw.Cases.Harness
import TxLaw.Rules.PE.CulpabilityAndParties
import TxLaw.Rules.CR.StatementsAndSuppression
import TxLaw.Rules.CR.JuryChargeAndPunishment
import TxLaw.Rules.PE.CapitalMurder
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.CulpabilityAndParties

/-! Contreras v. State (2010): see case.md. -/

namespace Cases.C2943418

#date "the offense was committed" (date 2003 11 28)
def committed : Day := date 2003 11 28

/-- Testimony before the jury of a police threat to arrest his wife. -/
def threatIssue : CR.StatementsAndSuppression.JuryIssue :=
  { voluntarinessQuestioned := true, voluntarinessRaisedByEvidence := true,
    coercionRaisedByEvidence := true }

/-- Lack of sleep not caused by police misconduct. -/
def sleepIssue : CR.StatementsAndSuppression.JuryIssue :=
  { voluntarinessQuestioned := true, voluntarinessRaisedByEvidence := true,
    coercionRaisedByEvidence := false }

/-- Injury to a child, bodily injury, with mental state `m`. -/
def injuryToChild (m : CR.JuryChargeAndPunishment.Mental) : CR.JuryChargeAndPunishment.Offense :=
  { mental := m, injury := 1, victim := "Jazmine", elements := ["child younger than 15", "by act"] }

def felonyMurderDef : Definition := { offense := .felonyMurder }

def jazmine : PE.CapitalMurder.Death :=
  { age := 1, intentionally := false, dangerousActInFelony := true }

def charge : PE.CapitalMurder.Charge := { deaths := [jazmine], actorAge := 25 }

#rules threatIssue
#rules (injuryToChild .criminalNegligence) (injuryToChild .intentional)
#rules felonyMurderDef committed
#rules charge committed

#claim "The threat evidence called for an art. 38.23 voluntariness instruction" :
  CR.StatementsAndSuppression.voluntariness3823_instruction threatIssue = true

#claim "Lack of sleep alone called for none" :
  CR.StatementsAndSuppression.voluntariness3823_instruction sleepIssue = false

#claim "Proof of intent, knowledge or recklessness proves criminal negligence" :
  s6_02e .intentional .criminalNegligence = true ∧
  s6_02e .knowing .criminalNegligence = true ∧
  s6_02e .reckless .criminalNegligence = true

#claim "Negligent injury to a child is included in each of the graver three" :
  CR.JuryChargeAndPunishment.lesserIncluded
    (injuryToChild .criminalNegligence) (injuryToChild .intentional) = true ∧
  CR.JuryChargeAndPunishment.lesserIncluded
    (injuryToChild .criminalNegligence) (injuryToChild .knowing) = true ∧
  CR.JuryChargeAndPunishment.lesserIncluded
    (injuryToChild .criminalNegligence) (injuryToChild .reckless) = true

#claim "Felony murder itself needs no culpable mental state" :
  requiredMensOn committed felonyMurderDef = none

#claim "The offense of conviction is murder in the first degree" :
  PE.CapitalMurder.gradeOn committed charge = some .first

#rejected "Court of appeals: no art. 38.23 instruction was due on the threat" :
  CR.StatementsAndSuppression.voluntariness3823_instruction threatIssue = false

end Cases.C2943418
