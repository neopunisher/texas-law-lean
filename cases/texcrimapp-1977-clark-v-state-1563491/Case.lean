import TxLaw.Cases.Harness
import TxLaw.Rules.PE.SexualOffenses
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.PE.SexualOffenses

/-! The facts of `cases/texcrimapp-1977-clark-v-state-1563491/case.md`, formalized. -/

namespace Cases.C1563491

#date "the offense was committed" (date 1975 12 20)
def committed : Day := date 1975 12 20

/-- The indictment: intent to arouse, no "intentionally or knowingly". -/
def asIndicted : Facts :=
  { victimAge := 5, touchedAnusOrGenitals := true, intentToArouse := true,
    intentionallyOrKnowingly := false, monthsActorOlder := 240 }

#rules asIndicted committed

#claim "The indictment states an offense without alleging intentionally or knowingly (child aged five)" :
  offense2111On committed asIndicted = some true

#claim "The same if she was six" :
  offense2111On committed { asIndicted with victimAge := 6 } = some true

end Cases.C1563491
