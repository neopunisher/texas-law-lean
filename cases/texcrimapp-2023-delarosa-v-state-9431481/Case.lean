import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2023-delarosa-v-state-9431481/case.md`, formalized. -/

namespace Cases.C9431481

#date "the offenses were committed (stand-in: the opinion gives no dates)" (date 2017 1 1)
def committed : Day := date 2017 1 1

/-- Contact at age 14, with nothing in evidence about consent, force or
incapacity beyond her age. -/
def at14 : Facts :=
  { victimAge := 14, victimOrganContact := true, monthsActorOlder := 240 }
def at15 : Facts := { at14 with victimAge := 15 }
def at16 : Facts := { at14 with victimAge := 16 }

#rules at14 committed

#claim "CCA: no lack of consent proven, so no sexual assault under (a)(1) at 14, 15 or 16" :
  s22011a1On committed at14 = some false ∧ s22011a1On committed at15 = some false ∧
    s22011a1On committed at16 = some false

#rejected "Court of appeals: her age and his knowledge of it proved lack of consent" :
  s22011a1On committed at14 = some true

#claim "The same contact is sexual assault of a child under (a)(2), which was not alleged" :
  s22011a2On committed at14 = some true ∧ s22011a2On committed at15 = some true ∧
    s22011a2On committed at16 = some true

end Cases.C9431481
