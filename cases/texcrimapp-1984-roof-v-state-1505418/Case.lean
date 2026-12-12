import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1984-roof-v-state-1505418/case.md`, formalized. -/

namespace Cases.C1505418

#date "the offense was committed (date not stated; stand-in)" (date 1982 1 1)
def committed : Day := date 1982 1 1

def exposure : Facts :=
  { victimAge := 12, actorExposed := true, knewChildPresent := true, intentToArouse := true,
    actorBelievedVictimAdult := true, monthsActorOlder := 240 }

#rules exposure committed

#claim "Indecency by exposure although the actor did not know the child was under 17" :
  ∀ n, n < 17 → offense2111On committed { exposure with victimAge := n } = some true

#claim "Knowledge that the child is present is required" :
  offense2111On committed { exposure with knewChildPresent := false } = some false

#rejected "Without knowledge that the victim is under 17 there is no offense (appellant)" :
  offense2111On committed exposure = some false

end Cases.C1505418
