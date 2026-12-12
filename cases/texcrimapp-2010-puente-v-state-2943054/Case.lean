import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2010-puente-v-state-2943054/case.md`. -/

namespace Cases.C2943054

#date "the offense was committed (not stated; after 1 September 2007)" (date 2008 1 1)
def committed : Day := date 2008 1 1

/-- As indicted: finger penetration of the anus of a child younger than six. -/
def asIndicted : Facts := { victimAge := 5, penetratedAnus := true, monthsActorOlder := 240 }

/-- The unenhanced offense: the same act, a child younger than 14 but not under six. -/
def unenhanced : Facts := { victimAge := 13, penetratedAnus := true, monthsActorOlder := 240 }

/-- The same act against a child not shown to be under 14. -/
def childNotUnder14 : Facts := { victimAge := 16, penetratedAnus := true, monthsActorOlder := 240 }

/-- The confession's wording as altered: no child and no lack of consent alleged. -/
def asAltered : Facts := { penetratedAnus := true, monthsActorOlder := 240 }

#rules asIndicted committed
#rules unenhanced committed
#rules childNotUnder14 committed
#rules asAltered committed

#claim "As indicted (under six): a 25-year minimum, so 21 years was not available" :
  minYears22021On committed asIndicted = some 25

#claim "Unenhanced (under 14): first degree felony" :
  grade22021On committed unenhanced = some .first

#claim "Unenhanced: 5-year minimum, so the 21-year sentence is authorized" :
  minYears22021On committed unenhanced = some 5

#claim "A child not under 14: only second-degree sexual assault" :
  grade22011On committed childNotUnder14 = some .second ∧
    grade22021On committed childNotUnder14 = none

#claim "As altered (no child, no lack of consent): no complete offense" :
  offense22011On committed asAltered = some false ∧
    offense22021On committed asAltered = some false

end Cases.C2943054
