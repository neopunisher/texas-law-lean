import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2450508

#date "the offense was committed" (date 1985 6 19)
/-- `policeMayApproach` takes the day of the decision applying the law. -/
def decided : Day := date 1993 4 7

/-- 24 June 1985: arraigned for theft of the car and read art. 15.17 rights. -/
def theftMagistration : Magistration :=
  { takenBeforeMagistrate := true,
    warnings := [.accusationAndAffidavit, .rightToCounsel, .rightToSilence] }

/-- 25 June 1985: arraigned for burglary of a habitation, the same way. -/
def burglaryMagistration : Magistration :=
  { takenBeforeMagistrate := true,
    warnings := [.accusationAndAffidavit, .rightToCounsel, .rightToSilence] }

#rules theftMagistration

#claim "The Sixth Amendment right attached at the theft magistration" :
  sixthAmendmentAttaches theftMagistration = true

#claim "The Sixth Amendment right attached at the burglary magistration" :
  sixthAmendmentAttaches burglaryMagistration = true

/- The 25 June and 4 July questionings are alike in every fact the rule reads, so
one claim covers both. -/
#claim "25 June and 4 July statements: police could not initiate with a represented defendant" :
  policeMayApproach decided false true false false (representedByCounsel := true) = false

end Cases.C2450508
