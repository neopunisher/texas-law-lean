import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1588783

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the offense was committed (voir dire followed)" (date 1998 9 13)
def ruled : Day := date 1998 9 13

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- Would always find mitigation so as to give life. -/
def blanchetteScruples : Juror := { stances := [.neverDeath] }

/-- Admitted a bias against men of the defendant's group that would affect her. -/
def blanchetteBias : Juror := { biasTowardDefendant := true }

/-- Went back and forth (Crawford; Budewig likewise). -/
def crawford : Juror := { stances := [.neverDeath], vacillates := true }
def budewig : Juror := { stances := [.neverDeath], vacillates := true }

#rules capitalTrial blanchetteScruples ruled
#rules capitalTrial blanchetteBias ruled
#rules capitalTrial crawford ruled

#claim "Blanchette was properly excused: could not follow the law on punishment" :
  challengeableOn ruled capitalTrial blanchetteScruples .state = some true

#claim "Blanchette was properly excused: bias against the defendant" :
  challengeableOn ruled capitalTrial blanchetteBias .state = some true

#claim "No abuse of discretion in granting the challenge to Crawford" :
  rulingUpheld capitalTrial crawford .state true = true

#claim "No abuse of discretion in granting the challenge to Budewig" :
  rulingUpheld capitalTrial budewig .state true = true

end Cases.C1588783
