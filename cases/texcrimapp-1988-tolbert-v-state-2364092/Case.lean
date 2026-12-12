import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1988-tolbert-v-state-2364092/case.md`, formalized. -/

namespace Cases.C2364092

#date "the offense was committed (stand-in)" (date 1984 1 1)
def committed : Day := date 1984 1 1

def complainant : Facts :=
  { victimAge := 11, actorOrganPenetratedMouth := true, monthsActorOlder := 240 }

#rules complainant committed

#claim "Evidence proved aggravated sexual assault of a child (current text)" :
  grade22021 complainant = some .first

#claim "Aggravated sexual assault under the text in force at the offense" :
  offense22021On committed complainant = some true

end Cases.C2364092
