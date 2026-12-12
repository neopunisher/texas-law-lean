import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2463268

#date "the offense was committed (trial date not given)" (date 1974 9 26)

def trial : Trial := { capital := true, stateSeeksDeath := true }

def jetter : Juror := { stances := [.neverDeath] }

#rules jetter trial

#claim "The State's challenge to Jetter, who could never vote for death, was good" :
  challengeable trial jetter .state = true

end Cases.C2463268
