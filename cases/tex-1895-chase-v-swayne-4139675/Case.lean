import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases

/-! The facts of `cases/tex-1895-chase-v-swayne-4139675/case.md`, formalized. -/

namespace Cases.C4139675

open TxLaw.Rules.CN.BillOfRightsAndProperty

#date "the garnishment of the insurance on the homestead was decided" (date 1895 5 6)
def decided : Day := date 1895 5 6

/-- Swayne's $22,000 judgment: not for purchase money, taxes or improvements. -/
def swaynesDebt : DebtKind := .judgment

#rules swaynesDebt decided true false

#claim "The family homestead may not be sold for the judgment debt" :
  debtMaySecureHomestead decided true false swaynesDebt = false

#rejected "Money put into the home to defraud creditors may be reached for the debt" :
  debtMaySecureHomestead decided true false swaynesDebt = true

end Cases.C4139675
