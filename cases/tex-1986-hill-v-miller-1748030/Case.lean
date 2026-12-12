import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1986-hill-v-miller-1748030/case.md`, formalized. -/

namespace Cases.C1748030

open TxLaw.Rules.CP.AppellateJurisdiction

def signed : Day := date 1985 3 1
def filed : Day := date 1984 12 1

#date "the trial court voided the election (placeholder day)" (date 1985 3 1)

def review (d : Day) : Review :=
  { orderSigned := d, actionFiled := filed, localElectionContest := true,
    statuteConstruction := true, validityQuestioned := false,
    conflict := some { wouldOverrule := false } }

#rules (review signed)

#claim "A local election contest: the court of appeals' judgment is final" :
  finalInCourtOfAppeals (review signed) = true

#claim "Construing a statute does not give the Supreme Court the appeal" :
  supremeCourtHasJurisdiction (review signed) = false

end Cases.C1748030
