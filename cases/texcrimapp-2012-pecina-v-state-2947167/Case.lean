import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2947167

#date "the questioning (day not given; a day before trial stands in)" (date 2005 1 1)
/-- `policeMayApproach` takes the day of the decision applying the law. -/
def decided : Day := date 2012 1 25

/-- In the hospital room: art. 15.17 rights read for the murder. -/
def magistration : Magistration :=
  { takenBeforeMagistrate := true,
    warnings := [.accusationAndAffidavit, .rightToCounsel, .rightToSilence,
      .counselAtInterview] }

#rules magistration

#claim "The Sixth Amendment right attached at the magistration" :
  sixthAmendmentAttaches magistration = true

#claim "His request to the magistrate did not bar the police questioning" :
  policeMayApproach decided true true false false = true

#rejected "Court of appeals: police could not question him after that request" :
  policeMayApproach decided true true false false = false

end Cases.C2947167
