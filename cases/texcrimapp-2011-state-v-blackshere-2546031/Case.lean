import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CR.AppealsArrestAndStrikes

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2546031

#date "the written order was signed and filed" (date 2007 2 23)
def entered : Day := date 2007 2 23

/-- The grant of the motion to suppress, ruled on after the jury was sworn. -/
def suppression : Order := { kind := .grantsSuppression, jurySworn := true }

/-- The termination of the prosecution, read as a dismissal. -/
def asDismissal : Order :=
  { kind := .dismissesCharge, findsEvidenceInsufficient := true, jurySworn := true }

/-- The termination read as a grant of a new trial. -/
def asNewTrial : Order :=
  { kind := .grantsNewTrial, findsEvidenceInsufficient := true, jurySworn := true }

/-- The State's notice (date not stated), with a certification assumed. -/
def notice : Notice := { filed := date 2007 3 1, certified := some (date 2007 3 1) }

#rules suppression notice entered
#rules asDismissal notice entered

#claim "No State appeal of a suppression ruling made after jeopardy attached" :
  appealableOrder entered suppression notice = false

#claim "No State appeal of the termination read as a dismissal: it was an acquittal" :
  appealableOrder entered asDismissal notice = false

#claim "No State appeal of the termination read as a grant of a new trial" :
  appealableOrder entered asNewTrial notice = false

#rejected "Court of appeals: the suppression ruling could be reviewed on the State's appeal" :
  appealableOrder entered suppression notice = true

end Cases.C2546031
