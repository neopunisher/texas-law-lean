import TxLaw.Cases.Harness
import TxLaw.Rules.LA.EmploymentDiscriminationRemedies
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.LA.EmploymentDiscriminationRemedies

/-! The facts of `case.md`, formalized. -/

namespace Cases.C3008272

#date "the complaint was filed" (date 2006 9 1)

def filed : Day := date 2006 9 1

/-- From the 2004 pay decision, taken at the latest day of 2004. -/
def fromDecision : Complaint :=
  { filed := filed, allegations := [{ occurred := date 2004 12 31 }] }

/-- From the last discrimination the charge alleges, September 2005. -/
def fromSeptember2005 : Complaint :=
  { filed := filed, allegations := [{ occurred := date 2005 9 30 }] }

#rules fromDecision

#claim "Untimely from the 2004 pay decision" :
  s202b fromDecision = fromDecision.allegations

#claim "Untimely even from September 2005" :
  s202b fromSeptember2005 = fromSeptember2005.allegations

#rejected "Court of appeals: the pay claim was timely" :
  s202b fromDecision = []

end Cases.C3008272
