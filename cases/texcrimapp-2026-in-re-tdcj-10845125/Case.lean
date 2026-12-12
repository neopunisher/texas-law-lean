import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2026-in-re-tdcj-10845125/case.md`, formalized. -/

namespace Cases.C10845125

#date "the trial court entered the order" (date 2026 1 29)

/-- TDCJ, a non-party, ordered ex parte to remove restraints. -/
def request : CR.HabeasCorpus.ExParteRequest := .orderToNonparty

#rules request

#claim "The trial court had no authority to enter the ex parte unshackling order" :
  CR.HabeasCorpus.exParteAuthorized request = false

#claim "An ex parte request to prepay expenses is authorized" :
  CR.HabeasCorpus.exParteAuthorized .prepayment = true

end Cases.C10845125
