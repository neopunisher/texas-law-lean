import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2020-lopez-v-state-4749765/case.md`, formalized. -/

namespace Cases.C4749765

#date "the offenses were committed (stand-in: the opinion gives no dates)" (date 2012 1 1)
def committed : Day := date 2012 1 1

def victim : Facts :=
  { victimAge := 14, penetratedSexualOrgan := true, monthsActorOlder := 240,
    actorMarriedToAnother := true, kin := .step }

#rules victim committed

#claim "Married to another, no bigamy committed: first-degree sexual assault" :
  grade22011On committed victim = some .first

#rejected "Court of appeals: no facts constituting bigamy, so second degree" :
  grade22011On committed victim = some .second

end Cases.C4749765
