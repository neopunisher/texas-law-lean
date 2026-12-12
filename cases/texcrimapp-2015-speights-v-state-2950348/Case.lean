import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2015-speights-v-state-2950348/case.md`, formalized. -/

namespace Cases.C2950348

#date "the offense was committed" (date 2007 6 1)
def committed : Day := date 2007 6 1

/-- Causing S.O. to touch his penis. -/
def contact : Facts :=
  { victimAge := 16, victimMale := true, sameSex := true, intentToArouse := true,
    touchedChildWithIntimatePart := true, monthsActorOlder := 120 }

/-- Exposing his penis knowing S.O. was present. -/
def exposure : Facts :=
  { victimAge := 16, victimMale := true, sameSex := true, intentToArouse := true,
    actorExposed := true, knewChildPresent := true, monthsActorOlder := 120 }

def exposed : Act := .exposure false
def handOnGenitals : Act := .contact .hand .sexualOrgan false

#rules contact committed
#rules exposure committed

#claim "Indecency by contact, second degree" :
  offense2111On committed contact = some true ∧ grade2111On committed contact = some .second

#claim "Indecency by exposure, third degree" :
  offense2111On committed exposure = some true ∧ grade2111On committed exposure = some .third

#claim "Exposure and contact are separate offenses" :
  separateOffenses exposed handOnGenitals = some true

#rejected "Court of appeals: exposure is necessarily subsumed within contact" :
  separateOffenses exposed handOnGenitals = some false

end Cases.C2950348
