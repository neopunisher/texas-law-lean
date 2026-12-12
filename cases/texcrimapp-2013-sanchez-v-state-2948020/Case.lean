import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2013-sanchez-v-state-2948020/case.md`, formalized. -/

namespace Cases.C2948020

#date "the April 2004 solicitation" (date 2004 4 30)
def committed : Day := date 2004 4 30

/-- The solicited conduct on the facts as the actor was told them: intercourse
with a girl of fifteen, 35 months younger than he. -/
def solicited : Facts :=
  { victimAge := 15, penetratedSexualOrgan := true, monthsActorOlder := 35 }

#rules solicited committed

#claim "The April 2004 facts meet the three-year defense of § 22.011(e)" :
  ageDefense22011On committed solicited = some true

#claim "So the solicited intercourse would not be sexual assault of a child" :
  offense22011On committed solicited = some false

#rejected "Court of appeals: no defense, so the solicited act would be an offense" :
  offense22011On committed solicited = some true

end Cases.C2948020
