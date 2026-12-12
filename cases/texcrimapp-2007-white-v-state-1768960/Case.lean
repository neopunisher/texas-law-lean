import TxLaw.Cases.Harness
import TxLaw.Rules.CR.AppealsArrestAndStrikes
open TxLaw.Rules TxLaw.Cases

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1768960

open TxLaw.Rules.CR.AppealsArrestAndStrikes

#date "the trial (jury service)" (date 2004 12 31)
def ruled : Day := date 2004 12 31

def trial : Trial := {}

/-- Theft by check pending at the time of service (Jones; Giddings likewise). -/
def jones : Juror := { matters := [⟨.misdemeanorTheft, .charged⟩] }

#rules trial jones ruled

#claim "A juror with a pending theft charge was absolutely disqualified" :
  absolutelyDisqualified trial jones = true

#claim "Either side could have challenged her or him for cause" :
  challengeableOn ruled trial jones .defense = some true

end Cases.C1768960
