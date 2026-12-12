import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C1653490

/-- The decree that imposed the lien; not dated in the opinion (1988-1991). -/
def decree : Day := date 1989 1 1
#date "the divorce decree imposed the lien" (date 1989 1 1)

def allKinds : List DebtKind :=
  [.purchaseMoney, .taxes, .owelty, .refinanceOfLien, .improvements, .homeEquity,
   .reverseMortgage, .manufacturedHomeConversion, .specialAssessment, .judgment, .other]

/-- The reimbursement claim as the record showed it: nothing in writing. -/
def onRecord : Improvement :=
  { newConstruction := false, writtenContract := false, familyHomestead := true }

/-- The same, had the work been contracted in writing with both spouses' consent. -/
def ifContracted : Improvement :=
  { newConstruction := false, writtenContract := true, familyHomestead := true,
    bothSpousesConsented := true }

#rules onRecord decree

#claim "The lien securing the $150,000 equalizing judgment cannot reach the homestead" :
  debtMaySecureHomestead decree false true .other = false

#rejected "Court of appeals: the equitable lien stands" :
  debtMaySecureHomestead decree false true .other = true

#claim "Only purchase money, tax and improvement liens were allowed" :
  allKinds.filter (excepted decree) = [.purchaseMoney, .taxes, .improvements]

#claim "On the record it was not a valid improvement lien" :
  improvementLienValid decree onRecord = false

#claim "On remand, a written contract with both spouses' consent would support a lien" :
  improvementLienValid decree ifContracted = true

end Cases.C1653490
