import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2013-loving-v-state-2947957/case.md`, formalized. -/

namespace Cases.C2947957

-- The opinion gives no offense date; see case.md.
#date "the offense was committed (assumed)" (date 2010 1 1)
def committed : Day := date 2010 1 1

/-- The older girl's punch to his penis, at his request. -/
def contact : Facts :=
  { victimAge := 9, intentToArouse := true, touchedChildWithIntimatePart := true,
    monthsActorOlder := 120 }

/-- His exposure in her presence. -/
def exposure : Facts :=
  { victimAge := 9, intentToArouse := true, actorExposed := true, knewChildPresent := true,
    monthsActorOlder := 120 }

def exposed : Act := .exposure false
/-- Contact of the child's hand with the actor's genitals. -/
def handOnGenitals : Act := .contact .hand .sexualOrgan false

#rules contact committed
#rules exposure committed

#claim "Causing her to touch his genitals is indecency by contact, second degree" :
  offense2111On committed contact = some true ∧ grade2111On committed contact = some .second

#claim "The exposure is indecency by exposure, third degree" :
  offense2111On committed exposure = some true ∧ grade2111On committed exposure = some .third

#claim "Exposure and contact are separate offenses" :
  separateOffenses exposed handOnGenitals = some true

#rejected "Court of appeals: the exposure is subsumed in the contact" :
  separateOffenses exposed handOnGenitals = some false

end Cases.C2947957
