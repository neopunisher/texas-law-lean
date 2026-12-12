import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2014-fleming-v-state-2949438/case.md`. -/

namespace Cases.C2949438

#date "the offenses were committed" (date 2007 4 15)
def committed : Day := date 2007 4 15

/-- A willing 13-year-old, a 25-year-old who believed she was an adult. -/
def fleming : Facts :=
  { victimAge := 13, victimOrganContact := true, consented := true,
    actorBelievedVictimAdult := true, monthsActorOlder := 144 }

#rules fleming committed

#claim "Aggravated sexual assault of a child, first degree" :
  grade22021On committed fleming = some .first

#claim "The belief that she was an adult makes no difference" :
  offense22021On committed fleming =
    offense22021On committed { fleming with actorBelievedVictimAdult := false }

#claim "Also sexual assault of a child under § 22.011(a)(2)" :
  offense22011On committed fleming = some true

#rejected "Fleming: a reasonable mistake about age is a defense" :
  offense22021On committed fleming = some false

end Cases.C2949438
