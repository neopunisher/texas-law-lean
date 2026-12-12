import TxLaw.Cases.Harness
import TxLaw.Rules.CR.HabeasCorpus
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/texcrimapp-2023-in-re-tdcj-9407424/case.md`, formalized. -/

namespace Cases.C9407424

#date "the trial court entered the order" (date 2020 4 23)

/-- TDCJ, a non-party, ordered on an ex parte motion to give up records. -/
def request : CR.HabeasCorpus.ExParteRequest := .orderToNonparty

#rules request

#claim "The trial court had no authority to enter the ex parte records order" :
  CR.HabeasCorpus.exParteAuthorized request = false

end Cases.C9407424
