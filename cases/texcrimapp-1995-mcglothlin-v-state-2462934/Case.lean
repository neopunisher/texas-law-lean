import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1995-mcglothlin-v-state-2462934/case.md`, formalized. -/

namespace Cases.C2462934

#date "the offense was committed" (date 1988 12 20)
def committed : Day := date 1988 12 20

/-- The admitted act: intercourse with a girl of twelve. -/
def admitted : Facts := { victimAge := 12, penetratedSexualOrgan := true }

#rules admitted committed

#claim "The admitted intercourse is the charged aggravated sexual assault" :
  offense22021On committed admitted = some true

#claim "Aggravated sexual assault is a first degree felony" :
  grade22021On committed admitted = some .first

end Cases.C2462934
