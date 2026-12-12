import TxLaw.Cases.Harness
import TxLaw.Rules.CN.BillOfRightsAndProperty
open TxLaw.Rules TxLaw.Cases
open TxLaw.Rules.CN.BillOfRightsAndProperty

/-! The facts of `case.md`, formalized. -/

namespace Cases.C894932

/-- Closing date not stated (1998 to mid-1999). -/
def closed : Day := date 1999 1 1
#date "the home-equity loan closed" (date 1999 1 1)

/-- The value is assumed: it is not in the opinion. -/
def loan : HomeEquityLoan :=
  { closed := date 1999 1 1, principal := 260_000_00, fairMarketValue := 400_000_00,
    agriculturalDesignation := true }

def purchaseMoneyPaid : Cents := 185_010_51
def propertyTaxPaid : Cents := 9_410_96

#rules loan

#claim "The loan was secured by agricultural homestead, contrary to § 50(a)(6)(I)" :
  (defects loan).contains .agricultural = true

#claim "The home-equity lien is invalid" : homeEquityLienValid loan false = false

#claim "The purchase-money and property-tax liens paid off could reach the homestead" :
  debtMaySecureHomestead closed false true .purchaseMoney = true ∧
  debtMaySecureHomestead closed false true .taxes = true

#claim "LaSalle is subrogated for the refinance portion, $194,421.47" :
  recoverableBySubrogation (purchaseMoneyPaid + propertyTaxPaid) = 194_421_47

#rejected "Court of appeals: the Constitution bars subrogation, so the bank recovers nothing" :
  recoverableBySubrogation (purchaseMoneyPaid + propertyTaxPaid) = 0

end Cases.C894932
