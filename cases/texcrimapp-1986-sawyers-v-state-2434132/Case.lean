import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2434132

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the offense was committed (voir dire followed)" (date 1983 2 4)

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- Would answer a special issue no to prevent a death sentence. -/
def walling : Juror := { stances := [.neverDeath] }
def plummer : Juror := { stances := [.neverDeath] }

/-- Could not fairly judge a police officer's credibility. -/
def meadows : Juror := { stances := [.fixedOnWitnessCredibility] }

#rules capitalTrial walling
#rules capitalTrial meadows

#claim "No error in excluding Walling" :
  challengeable capitalTrial walling .state = true

#claim "Plummer was properly excused" :
  challengeable capitalTrial plummer .state = true

#claim "Meadows was properly excused: bias established as a matter of law" :
  challengeable capitalTrial meadows .state = true

end Cases.C2434132
