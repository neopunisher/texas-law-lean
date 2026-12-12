import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C5175180

#date "the homestead owner died" (date 1908 5 3)
def died : Day := date 1908 5 3

/-- A guardian's debt to his ward: not for purchase money, taxes or
improvements. -/
def guardianDebt : DebtKind := .other

#rules guardianDebt died

#claim "The father's guardianship debt could not be enforced against the family homestead" :
  debtMaySecureHomestead died true false guardianDebt = false

#rejected "Surety: the debt may be charged against the homestead share" :
  debtMaySecureHomestead died true false guardianDebt = true

end Cases.C5175180
