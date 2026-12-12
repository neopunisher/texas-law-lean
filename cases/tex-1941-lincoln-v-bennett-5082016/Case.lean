import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C5082016

#date "the deed of trust in suit was given" (date 1927 5 31)
def lienDay : Day := date 1927 5 31

/-- A renewal and extension of an earlier note that was not for purchase money,
taxes or improvements. -/
def renewal : DebtKind := .refinanceOfLien

#rules renewal lienDay

#claim "The designation of other property does not defeat the homestead protection" :
  disclaimerBinds lienDay true true false = false

#claim "No lien for the renewal may stand against the homestead" :
  debtMaySecureHomestead lienDay true false renewal = false

#claim "Nor for the debt it renewed" :
  debtMaySecureHomestead lienDay true false .other = false

#rejected "Courts below: the designation lets Bennett foreclose" :
  disclaimerBinds lienDay true true false = true

end Cases.C5082016
