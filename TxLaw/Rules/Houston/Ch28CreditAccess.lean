import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XV: credit access businesses

Written from the printed code (Supplement No. 92), §§ 28-481 to 28-504: the
registration, its deadlines, the loan limits (20 percent of monthly income for
payday loans; the lesser of 3 percent of annual income and 70 percent of the
car's value for title loans), the installment and renewal rules, records and
language rules, and the § 1-6 penalty.

What the text leaves open, each stated as a theorem:

* **§ 28-501(a)(5) points at "section 29-502"** for the income documentation;
  chapter 29 has nothing of the kind, and the rule is § 28-502(c)
  (`income_rule_is_28_502`).
* **The repayment rules add up.** Four installments of at least 25 percent
  each repay the loan (`installments_cover_principal`); three renewals of at
  least 25 percent each leave at most a quarter of the original principal
  (`renewals_leave_a_quarter`).
* **Which income cap binds.** 3 percent of annual income is 36 percent of
  monthly income, so a title loan may be larger than a payday loan to the same
  borrower unless the car is worth little (`title_cap_vs_payday_cap`).

**A choice:** a registration issued on 29 February expires, at the latest, on
28 February of the next year (`plusYears`).

Not modelled: the director's form (§ 28-504) and the reading of agreements to
borrowers who cannot read (§ 28-503(b), (c)), beyond the language rule.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28CreditAccess

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The Finance Code definitions the article borrows. -/
def cites : List (Code × String) := [(.FI, "393.601"), (.FI, "393.001"), (.FI, "393.627")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-481", "28-482", "28-483", "28-491", "28-492", "28-494", "28-501",
   "28-502", "28-503"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Registration: §§ 28-482 to 28-495 -/

/-- § 28-491: operating without a registration; § 28-483: a defense if no
state license was required. -/
def registrationOffense (operates registered stateLicenseRequired : Bool) : Bool :=
  operates && !registered && stateLicenseRequired

/-- § 28-492(b): material changes reported "within 45 days". -/
def changeTimely (days : Nat) : Bool := days ≤ 45

/-- § 28-494(a): expires "on the earliest of" "One year after the date of
issuance" or the end of the state license. § 1-2 "Year, month": a calendar
year, so 366 days when it spans a 29 February. **A choice:** from 29 February
it ends on 28 February (`plusYears`). -/
def expiresOn (issued : Day) (stateLicenseEnds : Option Day) : Day :=
  match stateLicenseEnds with
  | some d => d.earlier (plusYears issued 1)
  | none => plusYears issued 1

/-- § 28-494(b): renewal "at least 30 days before the expiration". -/
def renewalTimely (daysBefore : Nat) : Bool := 30 ≤ daysBefore

/-- § 28-482: each violation tied to a loan and each day is an offense; § 1-6
caps each at $500 (`Common.generalFineCap`); (c) no culpable mental state. In cents. -/
def maxFine (violations days : Nat) : Cents := perDay (generalFineCap * violations) days

/-! ## 2. Loan limits: § 28-502 -/

/-- In cents. -/
structure Loan where
  cash : Cents
  grossMonthlyIncome : Cents
  grossAnnualIncome : Cents
  vehicleRetailValue : Cents

/-- § 28-502(a): a deferred presentment loan "may not exceed 20 percent of the
consumer's gross monthly income". -/
def paydayOk (l : Loan) : Bool := 5 * l.cash ≤ l.grossMonthlyIncome

/-- § 28-502(b): a title loan "may not exceed the lesser of" 3 percent of gross
annual income and 70 percent of the vehicle's retail value. -/
def titleCap (l : Loan) : Cents := min (l.grossAnnualIncome * 3 / 100) (l.vehicleRetailValue * 70 / 100)
def titleOk (l : Loan) : Bool := l.cash ≤ titleCap l

/-- § 28-502(d): installments: "not ... more than four installments", each
repaying "at least 25 percent of the principal". Amounts are principal paid by
each installment. The ban on refinancing is `installmentNotRefinanced`. -/
def installmentPlanOk (principal : Cents) (payments : List Cents) : Bool :=
  payments.length ≤ 4 && payments.all (fun p => principal ≤ 4 * p)

/-- § 28-502(e): a lump-sum loan "may not be refinanced or renewed more than
three times", each renewal repaying "at least 25 percent of the principal
amount of the original" loan. -/
def renewalsOk (principal : Cents) (renewalPayments : List Cents) : Bool :=
  renewalPayments.length ≤ 3 && renewalPayments.all (fun p => principal ≤ 4 * p)

/-- § 28-502(f): a loan "within seven days after" a prior one is paid is a renewal. -/
def isRenewal (daysSincePaid : Nat) : Bool := daysSincePaid ≤ 7

/-- § 28-502(d), (f): an installment loan "may not be refinanced or renewed",
and a loan made "within seven days after" the previous one is paid "will
constitute a refinancing or renewal". `newLoanDaysAfterPaid`: days from payoff
to the consumer's next loan, if there is one. -/
def installmentNotRefinanced (refinancedOrRenewed : Bool) (newLoanDaysAfterPaid : Option Nat) : Bool :=
  !refinancedOrRenewed && !(newLoanDaysAfterPaid.any isRenewal)

/-- § 28-501(d): records "for at least three years". -/
def recordsOk (years : Nat) : Bool := 3 ≤ years

/-- § 28-503(a): the agreement in the consumer's language of preference;
English and Spanish forms on hand. -/
def languageOk (agreementLanguage preferred : String) (englishAndSpanishOnHand : Bool) : Bool :=
  agreementLanguage == preferred && englishAndSpanishOnHand

/-- The section § 28-501(a)(5) names, and the one that holds the rule. -/
def incomeRuleCited : String := "29-502"
def incomeRuleActual : String := "28-502"

/-! ## 3. Statements and proofs -/

theorem income_rule_is_28_502 : incomeRuleCited ≠ incomeRuleActual := by decide

/-! § 28-502 is in the Code; there is no § 29-502. -/
#guard TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == incomeRuleActual
#guard !(TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == incomeRuleCited)

/-- Four payments of at least a quarter each repay the principal. -/
theorem installments_cover_principal (p a b c d : Cents)
    (h : installmentPlanOk p [a, b, c, d] = true) : p ≤ a + b + c + d := by
  simp [installmentPlanOk] at h; simp only [Cents] at *; omega

/-- Three renewals of at least a quarter each leave at most a quarter unpaid. -/
theorem renewals_leave_a_quarter (p a b c : Cents) (h : renewalsOk p [a, b, c] = true) :
    3 * p ≤ 4 * (a + b + c) := by
  simp [renewalsOk] at h; simp only [Cents] at *; omega

/-- A five-installment loan is never allowed. -/
theorem five_installments_barred (p : Cents) (xs : List Cents) (h : xs.length = 5) :
    installmentPlanOk p xs = false := by
  simp [installmentPlanOk, h]

/-- A borrower earning $3,000 a month ($36,000 a year): payday cap $600; title
cap $1,080 with a $10,000 car, but $700 with a $1,000 car. -/
theorem title_cap_vs_payday_cap :
    paydayOk ⟨dollars 600, dollars 3_000, dollars 36_000, dollars 10_000⟩ = true ∧
    paydayOk ⟨dollars 600 + 1, dollars 3_000, dollars 36_000, dollars 10_000⟩ = false ∧
    titleCap ⟨0, dollars 3_000, dollars 36_000, dollars 10_000⟩ = dollars 1_080 ∧
    titleCap ⟨0, dollars 3_000, dollars 36_000, dollars 1_000⟩ = dollars 700 := by decide

/-- A registration expires with the state license, if sooner; otherwise one
calendar year after issuance, here 366 days. -/
example : expiresOn (date 2027 3 1) (some (date 2027 9 17)) = date 2027 9 17 ∧
    expiresOn (date 2027 3 1) none = date 2028 3 1 ∧
    expiresOn (date 2027 3 1) (some (date 2028 4 5)) = date 2028 3 1 := by decide

/-- An installment borrower's new loan three days after payoff is barred; eight
days after, it is not. -/
example : installmentNotRefinanced false (some 3) = false ∧
    installmentNotRefinanced false (some 8) = true ∧ installmentNotRefinanced false none = true ∧
    installmentNotRefinanced true none = false := by decide

/-- A new loan eight days after payoff is new; seven days after, a renewal. -/
example : isRenewal 7 = true ∧ isRenewal 8 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def leapDayExpiry : OpenQuestion where
  sections := [(.FI, "393.601")]
  question := "Houston Code § 28-494(a)(1): for a certificate issued on 29 February, is 'one \
    year after the date of issuance' 28 February or 1 March of the next year?"
  assumed := "28 February (`plusYears`)."

theorem leapDayExpiry_settled : Settled leapDayExpiry := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28CreditAccess
