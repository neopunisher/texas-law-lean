import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2017-arteaga-v-state-5448502/case.md`, formalized. -/

namespace Cases.C5448502

#date "the offense was committed" (date 2011 9 25)
def committed : Day := date 2011 9 25

def doe : Facts :=
  { victimAge := 13, penetratedSexualOrgan := true, kin := .ancestorOrDescendant,
    monthsActorOlder := 240 }

/-- Supposition: the same, by an actor married to someone else. -/
def ifMarried : Facts := { doe with actorMarriedToAnother := true }

#rules doe committed

#claim "Sexual assault of a child, second degree: consanguinity does not enhance" :
  grade22011On committed doe = some .second

#rejected "Court of appeals: first degree because he could not marry his daughter" :
  grade22011On committed doe = some .first

#claim "Facts that would be bigamy (he married to another) would make it first degree" :
  grade22011On committed ifMarried = some .first

#claim "Under fourteen: could have been charged as first-degree aggravated sexual assault" :
  grade22021On committed doe = some .first

end Cases.C5448502
