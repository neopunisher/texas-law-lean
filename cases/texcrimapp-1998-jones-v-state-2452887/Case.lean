import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
import TxLaw.Rules.CR.StatementsAndSuppression
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1998-jones-v-state-2452887/case.md`, formalized. -/

namespace Cases.C2452887

#date "the challenge was ruled on (trial in March 1995)" (date 1995 3 1)
def ruled : Day := date 1995 3 1

def snyder : CR.AppealsArrestAndStrikes.Juror := { stances := [.slightlyFavorsWitnessClass] }

def trial : CR.AppealsArrestAndStrikes.Trial := { capital := true, stateSeeksDeath := true }

#rules trial snyder

#claim "Skepticism of accomplices did not make her challengeable by the State" :
  CR.AppealsArrestAndStrikes.challengeableOn ruled trial snyder .state = some false

#claim "Granting the State's challenge was error" :
  CR.AppealsArrestAndStrikes.rulingUpheld trial snyder .state true = false

#date "the offense was committed (13 April 1993)" (date 1993 4 13)

def martin : CR.StatementsAndSuppression.Witness :=
  { onlyExtraneousAtPunishment := true, affirmativeAct := true, sharedIntent := true }

#rules martin

#claim "No corroboration requirement for extraneous-offense testimony at punishment" :
  CR.StatementsAndSuppression.corroborationRequired martin = false

#claim "No accomplice instruction at punishment" :
  CR.StatementsAndSuppression.accompliceCharge martin = .none

end Cases.C2452887
