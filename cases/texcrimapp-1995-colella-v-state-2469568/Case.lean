import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2469568

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the offense was committed (voir dire followed)" (date 1991 9 14)
def ruled : Day := date 1991 9 14

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- Would never answer so as to give a death sentence (Vermaas, Baughman,
Esparza). -/
def vermaas : Juror := { stances := [.neverDeath] }

/-- Said both that he could follow the scheme and that he could not kill. -/
def bristol : Juror := { stances := [.neverDeath], vacillates := true }

/-- The defense used ten of its fifteen strikes. -/
def defenseSteps : Preservation :=
  { usedAllPeremptories := false, askedForMore := true, refusedMore := true,
    objectionableJurorSat := true }

#rules capitalTrial vermaas ruled
#rules capitalTrial bristol ruled
#rules defenseSteps

#claim "No error in granting the State's challenges to Vermaas, Baughman and Esparza" :
  challengeableOn ruled capitalTrial vermaas .state = some true

#claim "No abuse of discretion in granting the State's challenge to Bristol" :
  rulingUpheld capitalTrial bristol .state true = true

#claim "Error in denying the defense challenges was not preserved" :
  preserved defenseSteps = false

end Cases.C2469568
