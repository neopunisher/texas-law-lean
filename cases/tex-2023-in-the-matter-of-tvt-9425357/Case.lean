import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/tex-2023-in-the-matter-of-tvt-9425357/case.md`. -/

namespace Cases.C9425357

#date "the offense was committed (between February 2017 and February 2018)" (date 2017 6 1)
def committed : Day := date 2017 6 1

/-- A 13-year-old and a 12-year-old; oral penetration by the accused. -/
def tvt : Facts :=
  { victimAge := 12, victimMale := true, actorOrganPenetratedMouth := true, consented := true,
    monthsActorOlder := 12 }

#rules tvt committed

#claim "Aggravated sexual assault, first degree" :
  grade22021On committed tvt = some .first

#claim "The complainant's consent makes no difference" :
  offense22021On committed tvt = offense22021On committed { tvt with consented := false }

#claim "No close-in-age defense for a victim under 14, to sexual assault either" :
  offense22011On committed tvt = some true

#rejected "Court of appeals: a child under 14 could not have committed this as a matter of law" :
  offense22021On committed tvt = some false

end Cases.C9425357
