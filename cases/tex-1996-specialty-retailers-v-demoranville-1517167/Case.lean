import TxLaw.Cases.Harness
import TxLaw.Rules.LA.EmploymentDiscriminationRemedies
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.LA.EmploymentDiscriminationRemedies

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1517167

#date "the complaint was filed" (date 1992 6 2)

def filed : Nat := (⟨1992, 6, 2⟩ : Date).toDay

/-- Measured from the 10 May 1991 notice of the decision. -/
def fromNotice : Complaint :=
  { filed := filed, allegations := [{ occurred := (⟨1991, 5, 10⟩ : Date).toDay }] }

/-- Measured from her last day at work, 8 April 1991. -/
def fromLastDayWorked : Complaint :=
  { filed := filed, allegations := [{ occurred := (⟨1991, 4, 8⟩ : Date).toDay }] }

#rules fromNotice

#claim "Untimely from the 10 May 1991 notice: the complaint is dismissed" :
  s202b fromNotice = fromNotice.allegations

#claim "Untimely from the last day worked, 8 April 1991" :
  s202b fromLastDayWorked = fromLastDayWorked.allegations

#rejected "Court of appeals: the age claim is not shown to be time-barred (notice date)" :
  s202b fromNotice = []

end Cases.C1517167
