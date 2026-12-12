import TxLaw.Cases.Harness
import TxLaw.Rules.LA.EmploymentDiscriminationRemedies
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.LA.EmploymentDiscriminationRemedies

/-! The facts of `case.md`, formalized. -/

namespace Cases.C3008272

#date "the complaint was filed" (date 2006 9 1)

def filed : Nat := (⟨2006, 9, 1⟩ : Date).toDay

/-- From the 2004 pay decision, taken at the latest day of 2004. -/
def fromDecision : Complaint :=
  { filed := filed, allegations := [{ occurred := (⟨2004, 12, 31⟩ : Date).toDay }] }

/-- From the last discrimination the charge alleges, September 2005. -/
def fromSeptember2005 : Complaint :=
  { filed := filed, allegations := [{ occurred := (⟨2005, 9, 30⟩ : Date).toDay }] }

#rules fromDecision

#claim "Untimely from the 2004 pay decision" :
  s202b fromDecision = fromDecision.allegations

#claim "Untimely even from September 2005" :
  s202b fromSeptember2005 = fromSeptember2005.allegations

#rejected "Court of appeals: the pay claim was timely" :
  s202b fromDecision = []

end Cases.C3008272
