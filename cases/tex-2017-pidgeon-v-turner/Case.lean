import TxLaw.Cases.Harness
import TxLaw.Rules.CN.MarriageAndSchoolFinance
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-2017-pidgeon-v-turner/case.md`, formalized. -/

namespace Cases.PidgeonVTurner

open TxLaw.Rules.CN.MarriageAndSchoolFinance

#date "the Supreme Court of Texas decided the case" (date 2017 6 30)
def decided : Day := date 2017 6 30
def directive : Day := date 2013 11 19
def obergefellDecided : Day := date 2015 6 26

/-- A City employee and a spouse of the same sex, married in another
jurisdiction: the marriage the Mayor's directive concerned. -/
def employeeAndSpouse : List Sex := [.man, .man]

/-- The status the directive asked the City to give effect to: a marriage. -/
def marriage : Status := { isMarriage := true }

-- `marriage` comes first so that `#rules` runs this block, not the list type's.
#rules marriage employeeAndSpouse decided

#claim "Texas's words remain in place: § 32(a) still does not include this marriage" :
  textRefusesOn decided employeeAndSpouse = some true

#claim "The government may no longer constitutionally enforce them against it" :
  mayRefuseOn decided employeeAndSpouse = some false

#claim "Obergefell, on the day it was decided: the marriage may not be refused recognition" :
  mayRefuseOn obergefellDecided employeeAndSpouse = some false

#claim "When the directive was issued, the words did not include this marriage" :
  textRefusesOn directive employeeAndSpouse = some true

#claim "Whether they could be enforced before Obergefell was not decided" :
  mayRefuseOn directive employeeAndSpouse = none

#claim "A marriage of a man and a woman is not within the refusal" :
  mayRefuseOn decided [.man, .woman] = some false

end Cases.PidgeonVTurner
