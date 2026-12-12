import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2450508

#date "the offense was committed" (date 1985 6 19)
def june25 : Day := date 1985 6 25
def july4 : Day := date 1985 7 4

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

#claim "25 June statement: police could not initiate with a represented defendant" :
  policeMayApproach june25 false true false false = false

#claim "4 July statement: police could not initiate with a represented defendant" :
  policeMayApproach july4 false true false false = false

end Cases.C2450508
