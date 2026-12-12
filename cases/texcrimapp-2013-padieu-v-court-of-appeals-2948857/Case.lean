import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2013-padieu-v-court-of-appeals-2948857/case.md`, formalized. -/

namespace Cases.C2948857

open TxLaw.Rules.CR.HabeasCorpus

#date "the court of appeals dismissed the petitions" (date 2011 7 19)

/-- No art. 11.07 application was pending when the mandamus was filed. -/
def applicationPending : Bool := false

#claim "The court of appeals may hear the mandamus" :
  appealsCourtMayHearMandamus applicationPending = true

#rejected "Court of appeals: it has no jurisdiction" :
  appealsCourtMayHearMandamus applicationPending = false

end Cases.C2948857
