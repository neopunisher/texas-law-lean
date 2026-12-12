import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C2456529

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial (not later than the decision)" (date 1990 10 3)

def capitalTrial : Trial := { capital := true }

def tonroy : Juror :=
  { matters := [⟨.felony, .deferredRunning⟩, ⟨.misdemeanorTheft, .charged⟩] }

#rules capitalTrial tonroy

#claim "The juror was absolutely disqualified" :
  absolutelyDisqualified capitalTrial tonroy = true

#rejected "Deferred adjudication for felony theft does not disqualify" :
  absolutelyDisqualified capitalTrial { matters := [⟨.felony, .deferredRunning⟩] } = false

#rejected "A pending misdemeanor theft accusation does not disqualify" :
  absolutelyDisqualified capitalTrial { matters := [⟨.misdemeanorTheft, .charged⟩] } = false

end Cases.C2456529
