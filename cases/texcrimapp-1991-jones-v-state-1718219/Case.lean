import TxLaw.Cases.Harness
import TxLaw.Rules.CR.ReleaseBecauseOfDelay
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1991-jones-v-state-1718219/case.md`, formalized. -/

namespace Cases.C1718219

#date "the habeas hearing on article 17.151" (date 1989 4 10)

/-- Held on capital murder and murder since 7 October 1988; readiness first
declared in court on 10 April 1989. -/
def declaredLate : CR.ReleaseBecauseOfDelay.Facts :=
  { accusation := .felony,
    day := day 1989 4 10 - day 1988 10 7,
    readyOn := some (day 1989 4 10 - day 1988 10 7),
    others := [{ accusation := .felony, day := day 1989 4 10 - day 1988 10 7 }] }

/-- The same, taking the declaration to relate back to the indictments of
8 November 1988. -/
def relatedBack : CR.ReleaseBecauseOfDelay.Facts :=
  { declaredLate with readyOn := some (day 1988 11 8 - day 1988 10 7) }

#rules declaredLate

#claim "A felony accusation carries the 90-day period" :
  CR.ReleaseBecauseOfDelay.period declaredLate.accusation = 90

#claim "Readiness first declared after the 90 days does not defeat release" :
  CR.ReleaseBecauseOfDelay.owed declaredLate = true

#claim "Release is on personal bond or by reducing bail" :
  CR.ReleaseBecauseOfDelay.remedies declaredLate = [.personalBond, .reducedBail]

#claim "Readiness relating back to 8 November 1988 would be within the period" :
  CR.ReleaseBecauseOfDelay.owed relatedBack = false

end Cases.C1718219
