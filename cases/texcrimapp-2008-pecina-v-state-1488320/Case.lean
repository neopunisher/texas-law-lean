import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1488320

#date "the questioning (day not given; a day before trial stands in)" (date 2005 1 1)
def questioned : Day := date 2005 1 1

/-- In the hospital room: art. 15.17 rights read for the murder. -/
def magistration : Magistration :=
  { takenBeforeMagistrate := true,
    warnings := [.accusationAndAffidavit, .rightToCounsel, .rightToSilence,
      .counselAtInterview] }

#rules magistration

#claim "The Sixth Amendment right attached at the magistration" :
  sixthAmendmentAttaches magistration = true

#claim "He should not have been questioned without an attorney" :
  policeMayApproach questioned true true false false = false

#rejected "Court of appeals: the police-initiated questioning was proper" :
  policeMayApproach questioned true true false false = true

end Cases.C1488320
