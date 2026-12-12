import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-2004-patterson-v-state-2936195/case.md`, formalized. -/

namespace Cases.C2936195

-- The opinion gives no offense date; see case.md.
#date "the offense was committed (assumed)" (date 2000 1 1)
def committed : Day := date 2000 1 1

/-- Count I: penetration of the anus of an eleven-year-old. -/
def penetration : Facts :=
  { victimAge := 11, penetratedAnus := true, monthsActorOlder := 240 }

/-- Count II: the child's anus in contact with his genitals. -/
def contact : Facts :=
  { victimAge := 11, victimAnusContact := true, monthsActorOlder := 240 }

/-- Count III: he exposed his genitals to her. -/
def exposure : Facts :=
  { victimAge := 11, actorExposed := true, knewChildPresent := true,
    intentToArouse := true, monthsActorOlder := 240 }

/-- The penetration. -/
def penetrated : Act := .penetration .anus .sexualOrgan
/-- The exposure, only a step in the penetration. -/
def exposed : Act := .exposure true
/-- Contact of the anus with the genitals on the way to penetrating it. -/
def touched : Act := .contact .anus .sexualOrgan true

#rules penetration committed
#rules exposure committed

#claim "Count I: aggravated sexual assault by penetration, first degree" :
  offense22021On committed penetration = some true ∧
    grade22021On committed penetration = some .first

#claim "Count II: aggravated sexual assault by contact" :
  offense22021On committed contact = some true

#claim "The exposure taken alone is indecency with a child by exposure" :
  offense2111On committed exposure = some true ∧ grade2111On committed exposure = some .third

#claim "The exposure was subsumed by the aggravated sexual assault" :
  separateOffenses exposed penetrated = some false

#claim "Penetration required contact: the contact is not a second offense" :
  separateOffenses penetrated touched = some false

#rejected "State: the exposure was a distinct offense" :
  separateOffenses exposed penetrated = some true

end Cases.C2936195
