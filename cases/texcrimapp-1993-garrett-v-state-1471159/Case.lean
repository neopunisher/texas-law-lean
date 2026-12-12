import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1471159

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the offense was committed (voir dire followed)" (date 1983 6 13)

def capitalTrial : Trial := { capital := true, stateSeeksDeath := true }

/-- Would want more than the facts of the offense before finding future
dangerousness. -/
def bradley : Juror := { stances := [.wantsMoreProofOfDangerousness] }

#rules capitalTrial bradley

#claim "The State had no challenge for cause against Bradley" :
  challengeable capitalTrial bradley .state = false

#claim "Granting the State's challenge was error" :
  rulingUpheld capitalTrial bradley .state true = false

#rejected "Requiring more than the facts of the offense is a ground for the State's challenge" :
  challengeable capitalTrial bradley .state = true

end Cases.C1471159
