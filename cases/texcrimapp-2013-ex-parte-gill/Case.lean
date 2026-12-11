import TxLaw.Cases.Harness
import TxLaw.Rules.CR.ReleaseBecauseOfDelay
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2013-ex-parte-gill/case.md`, formalized. -/

namespace Cases.ExParteGill

#date "the article 17.151 hearing" (date 2013 1 3)

/-- Each Gill: arrested for murder 1 September 2012, held since; at the
3 January 2013 hearing not indicted and the State not ready. -/
def gill : CR.ReleaseBecauseOfDelay.Facts :=
  { detained := true, accusation := .felony,
    day := day 2013 1 3 - day 2012 9 1, readyOn := none }

#rules gill

#claim "Entitled to release: personal bond or bail reduced to an affordable amount" :
  CR.ReleaseBecauseOfDelay.owed gill = true

#claim "Either form of release is available" :
  CR.ReleaseBecauseOfDelay.remedies gill = [.personalBond, .reducedBail]

#rejected "Trial court and court of appeals (reversed): release properly denied" :
  CR.ReleaseBecauseOfDelay.owed gill = false

end Cases.ExParteGill
