import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2938932

#date "the interrogation" (date 2003 1 15)
def questioned : Day := date 2003 1 15

/-- 15 January 2003, aggravated robbery: he asked for appointed counsel. -/
def magistration : Magistration :=
  { takenBeforeMagistrate := true,
    warnings := [.accusationAndAffidavit, .rightToCounsel, .rightToSilence,
      .counselAtInterview] }

#rules magistration

#claim "Police could question him about the capital murder after he asked the magistrate for a lawyer on the robbery" :
  policeMayApproach questioned true false false false = true

end Cases.C2938932
