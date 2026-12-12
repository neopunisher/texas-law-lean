import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2457322

#date "the offense was committed" (date 1974 9 23)

def trial : Trial := { capital := true, stateSeeksDeath := true }

def shaw : Juror := { stances := [.neverDeath] }

def beachum : Juror := { stances := [.neverDeath] }

#rules shaw trial

#claim "Shaw met art. 35.16(b)(3)" :
  groundApplies trial shaw .b3 = true

#claim "Shaw was not absolutely disqualified" :
  absolutelyDisqualified trial shaw = false

#claim "Beachum, who would not vote for death, was subject to the State's challenge" :
  challengeable trial beachum .state = true

end Cases.C2457322
