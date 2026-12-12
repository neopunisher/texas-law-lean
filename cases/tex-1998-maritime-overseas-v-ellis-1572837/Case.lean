import TxLaw.Cases.Harness
import TxLaw.Rules.CP.AppellateJurisdiction
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1998-maritime-overseas-v-ellis-1572837/case.md`, formalized. -/

namespace Cases.C1572837

open TxLaw.Rules.CP.AppellateJurisdiction

#date "the Supreme Court of Texas decided the case" (date 1998 7 3)
def decided : Day := date 1998 7 3

def standardComplaint : Issue := .standardUsedForFactualSufficiency
def excessiveness : Issue := .factualSufficiency

#rules standardComplaint

#claim "The Court may decide whether the right standard was used" :
  a_supremeCourtMayDecide standardComplaint = true

#claim "It may not decide whether the damages were excessive on the facts" :
  a_supremeCourtMayDecide excessiveness = false

end Cases.C1572837
