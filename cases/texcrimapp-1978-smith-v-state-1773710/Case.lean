import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1773710

#date "the ruling under review (trial date not given; decision day stands in)" (date 1977 12 7)

def trial : Trial := { capital := true, stateSeeksDeath := true }

/-- Would not consider life; equivocal when the court tried to rehabilitate. -/
def payne : Juror :=
  { stances := [.alwaysDeath, .wouldNotConsiderMinimum], vacillates := true }

/-- Fifteen strikes and one more used; Payne sat; no further request reported. -/
def defense : Preservation :=
  { usedAllPeremptories := true, askedForMore := true, refusedMore := false,
    objectionableJurorSat := true }

#rules payne trial defense

#claim "Payne was subject to the defense's challenge under art. 35.16(c)(2)" :
  groundApplies trial payne .c2 = true

#claim "Overruling the challenge to Payne was error" :
  rulingUpheld trial payne .defense false = false

#claim "The denial reversed the conviction" :
  denialReverses trial payne defense .defense = true

end Cases.C1773710
