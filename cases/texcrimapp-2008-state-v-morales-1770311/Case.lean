import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2008-state-v-morales-1770311/case.md`, formalized. -/

namespace Cases.C1770311

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial court ruled on the challenge (stand-in)" (date 2005 3 1)
def ruled : Day := date 2005 3 1

def trial : Trial := {}

/-- An assistant district attorney in the prosecuting office, not working on the
case, not shown to be biased, related to no one in it. -/
def wyatt : Juror := {}

#rules wyatt trial Side.defense ruled

#claim "No ground of art. 35.16 required excusing the assistant district attorney" :
  challengeableOn ruled trial wyatt .defense = some false

end Cases.C1770311
