import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `cases/texcrimapp-1995-castillo-v-state-2405723/case.md`, formalized. -/

namespace Cases.C2405723

#date "the trial court ruled on the challenge (trial in July 1992)" (date 1992 7 1)
def ruled : Day := date 1992 7 1

/-- Would not convict on one police officer's testimony alone, as a matter of his
own threshold for reasonable doubt. -/
def blaydes : Juror := { stances := [.ownThresholdOfReasonableDoubt] }

def trial : Trial := {}

#rules trial blaydes

#claim "A higher reasonable-doubt threshold alone does not let the State challenge him" :
  challengeableOn ruled trial blaydes .state = some false

end Cases.C2405723
