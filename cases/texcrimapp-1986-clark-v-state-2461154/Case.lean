import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2461154

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the offense was committed (voir dire followed)" (date 1981 4 4)

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- In the end could not answer the special issues yes whatever the evidence. -/
def hall : Juror := { stances := [.neverDeath] }

/-- Against the death penalty, moving between answers. -/
def scott : Juror := { stances := [.neverDeath], vacillates := true }

/-- Strongly for death, would follow instructions, ended "I don't know anymore". -/
def thornton : Juror := { stances := [.alwaysDeath], vacillates := true }

#rules capitalTrial hall
#rules capitalTrial scott
#rules capitalTrial thornton

#claim "No error in sustaining the State's challenge to Hall" :
  challengeable capitalTrial hall .state = true ∧ rulingUpheld capitalTrial hall .state true = true

#claim "No error in sustaining the State's challenge to Scott" :
  rulingUpheld capitalTrial scott .state true = true

#claim "No error in overruling the defense challenge to Thornton" :
  rulingUpheld capitalTrial thornton .defense false = true

end Cases.C2461154
