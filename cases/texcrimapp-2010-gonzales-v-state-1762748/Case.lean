import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2010-gonzales-v-state-1762748/case.md`. -/

namespace Cases.C1762748

#date "the offenses were committed" (date 2005 7 15)
def committed : Day := date 2005 7 15

/-- Count I: anal intercourse with an eight-year-old daughter. -/
def countI : Facts :=
  { victimAge := 8, penetratedAnus := true, kin := .ancestorOrDescendant, monthsActorOlder := 240 }

/-- Count II: vaginal intercourse, same child, same incident. -/
def countII : Facts :=
  { victimAge := 8, penetratedSexualOrgan := true, kin := .ancestorOrDescendant,
    monthsActorOlder := 240 }

def anal : Act := .penetration .anus .sexualOrgan
def vaginal : Act := .penetration .sexualOrgan .sexualOrgan

#rules countI committed
#rules countII committed

#claim "Count I is aggravated sexual assault, first degree" :
  grade22021On committed countI = some .first

#claim "Count II is aggravated sexual assault, first degree" :
  grade22021On committed countII = some .first

#claim "Anal and vaginal penetration in one incident are two offenses: both convictions stand" :
  separateOffenses anal vaginal = some true

#rejected "Court of appeals: the two counts are the same offense" :
  separateOffenses anal vaginal = some false

end Cases.C1762748
