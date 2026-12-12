import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1998-johnson-v-state-2433456/case.md`, formalized. -/

namespace Cases.C2433456

#date "the offense was committed (date not stated; stand-in)" (date 1995 1 1)
def committed : Day := date 1995 1 1

def intercourse : Facts :=
  { victimAge := 12, consented := true, penetratedSexualOrgan := true,
    touchedAnusOrGenitals := true, intentionallyOrKnowingly := true, intentToArouse := true,
    actorBelievedVictimAdult := true, monthsActorOlder := 84 }

#rules intercourse committed

#claim "Indecency with a child although he believed she was seventeen" :
  offense2111On committed intercourse = some true

#claim "Second degree by contact" :
  grade2111On committed intercourse = some .second

#rejected "His belief that she was seventeen defeats the offense (appellant; dissent)" :
  offense2111On committed intercourse = some false

end Cases.C2433456
