import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-hernandez-v-state-2462438/case.md`, formalized. -/

namespace Cases.C2462438

open CR.AppealsArrestAndStrikes

#date "the offense was committed (trial date not given)" (date 1975 2 22)

def trial : Trial := {}

/-- Venire member Abel. -/
def abel : Juror := { stances := [.fixedOnWitnessCredibility] }

/-- Challenge made and denied; strike used on Abel; all strikes used; one more
asked and refused; Carroll, whom the defense would have struck, sat. -/
def steps : Preservation :=
  { usedAllPeremptories := true, askedForMore := true, refusedMore := true,
    objectionableJurorSat := true }

#rules trial abel steps

#claim "The defense's challenge to Abel for cause was good" :
  challengeable trial abel .defense = true

#claim "The ground was bias: art. 35.16(a)(9), then numbered (a)(8)" :
  groundApplies trial abel .a9 = true

#claim "Overruling the challenge was reversible error" :
  denialReverses trial abel steps .defense = true

end Cases.C2462438
