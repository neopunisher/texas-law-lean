import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2018-estes-v-state-6241591/case.md`, formalized. -/

namespace Cases.C6241591

#date "the offenses were committed (stand-in: the opinion gives no dates)" (date 2013 6 1)
def committed : Day := date 2013 6 1

def ka : Facts :=
  { victimAge := 14, penetratedSexualOrgan := true, monthsActorOlder := 240,
    actorMarriedToAnother := true }

def unmarried : Facts := { ka with actorMarriedToAnother := false }

#rules ka committed

#claim "Sexual assault of a child enhanced to a first-degree felony" :
  grade22011On committed ka = some .first

#rejected "Court of appeals: the enhancement cannot apply to him, so second degree" :
  grade22011On committed ka = some .second

#claim "An unmarried offender on the same facts commits a second-degree felony" :
  grade22011On committed unmarried = some .second

end Cases.C6241591
