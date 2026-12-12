import TxLaw.Cases.Harness
import TxLaw.Rules.CR.ReleaseBecauseOfDelay
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2021-ex-parte-lanclos-4897401/case.md`, formalized. -/

namespace Cases.C4897401

#date "the 91st day of detention" (date 2020 11 22)

/-- Held on a felony since 23 August 2020, not indicted. -/
def lanclos : CR.ReleaseBecauseOfDelay.Facts :=
  { accusation := .felony, day := 91, readyOn := none }

#rules lanclos

#claim "A felony accusation carries the 90-day period" :
  CR.ReleaseBecauseOfDelay.period lanclos.accusation = 90

#claim "He was entitled to release under art. 17.151" :
  CR.ReleaseBecauseOfDelay.owed lanclos = true

#claim "Release by reducing bail is available" :
  .reducedBail ∈ CR.ReleaseBecauseOfDelay.remedies lanclos

end Cases.C4897401
