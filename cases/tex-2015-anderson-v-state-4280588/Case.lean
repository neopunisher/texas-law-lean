import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/tex-2015-anderson-v-state-4280588/case.md`, formalized. -/

namespace Cases.C4280588

#date "count 1 was committed" (date 2008 2 14)
def committed : Day := date 2008 2 14

def count1 : Facts :=
  { victimAge := 7, penetratedSexualOrgan := true, monthsActorOlder := 240 }

/-- Supposition: the same facts had she been his spouse. -/
def asSpouse : Facts := { count1 with married := true }

#rules count1 committed

#claim "Aggravated sexual assault of a child" :
  offense22021On committed count1 = some true

#claim "A first-degree felony" :
  grade22021On committed count1 = some .first

#claim "Before 1 September 2009 a spouse was not a child: no offense if married" :
  offense22021On committed asSpouse = some false

end Cases.C4280588
