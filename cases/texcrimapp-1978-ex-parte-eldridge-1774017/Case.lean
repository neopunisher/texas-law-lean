import TxLaw.Cases.Harness
import TxLaw.Rules.CR.PleasAndWaivers
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-1978-ex-parte-eldridge-1774017/case.md`, formalized. -/

namespace Cases.C1774017

open CR.PleasAndWaivers

#date "the information was presented (day not in the opinion; after 21 September 1974)" (date 1974 10 1)

/-- The felony information under former § 46.05: it does not allege possession
away from the premises where appellant lived, nor that the prior rape involved
violence. No objection before trial is mentioned. -/
def information : Charging :=
  { presented := date 1974 10 1, defect := .missingElement, trialDay := date 1975 1 1 }

#rules information

#claim "The missing element could still be complained of on post-conviction habeas: not forfeited" :
  forfeited information = false

end Cases.C1774017
