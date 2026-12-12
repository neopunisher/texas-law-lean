import TxLaw.Cases.Harness
import TxLaw.Rules.LA.EmploymentDiscriminationRemedies
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.LA.EmploymentDiscriminationRemedies

/-! The facts of `case.md`, formalized. -/

namespace Cases.C895021

#date "the termination" (date 2001 10 5)

def terminated : Nat := (⟨2001, 10, 5⟩ : Date).toDay

/-- A retaliation complaint filed on the day of the Supreme Court's opinion. -/
def lateComplaint : Complaint :=
  { filed := (⟨2008, 7, 11⟩ : Date).toDay, allegations := [{ occurred := terminated }] }

#rules lateComplaint

#claim "The time to file a chapter 21 complaint had passed by the decision" :
  s202b lateComplaint = lateComplaint.allegations

end Cases.C895021
