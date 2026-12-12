import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1984-lewis-v-state-1484143/case.md`, formalized. -/

namespace Cases.C1484143

#date "the offense was committed" (date 1977 7 6)
def committed : Day := date 1977 7 6

def touching : Facts :=
  { victimAge := 12, touchedAnusOrGenitals := true, intentionallyOrKnowingly := true,
    intentToArouse := true, monthsActorOlder := 240 }

#rules touching committed

#claim "Touching the genitals of a twelve year old with the intent is indecency" :
  offense2111On committed touching = some true

#claim "A third degree felony when committed" :
  grade2111On committed touching = some .third

#claim "Ten years was the maximum for that grade" :
  (grade2111On committed touching).map maxConfinement = some (Term.years 10)

end Cases.C1484143
