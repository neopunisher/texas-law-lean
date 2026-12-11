import TxLaw.Rules.Core
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 28, Article XI: the adult establishment fee

Written from the printed code (Supplement No. 92), §§ 28-321 to 28-325: which
establishments owe the $5 fee, how entries are counted, the quarterly
deadline, interest and civil penalty, record keeping and the misdemeanor.

What the text leaves open, each stated as a theorem:

* **"15 percent of the total amount".** § 28-325(b) adds interest at ten
  percent a year "and a civil penalty equal to 15 percent of the total
  amount"; whether the total includes the interest changes the penalty
  (`penalty_base_matters`). Both readings are modelled.
* **Re-entry counts once a day.** § 28-322(a) speaks of "the same day";
  (b) defines a "business day" (opening to close) "for purposes of this
  article" though (a) never uses that term. **A choice:** "day" in (a) is the
  business day, so a customer who comes before and after midnight in one
  business day owes one fee (`one_fee_across_midnight`); on a calendar-day
  reading the same visits would owe two.

Not modelled: the director's rules (§ 28-323(c)) and audits (§ 28-324(b)).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28AdultEstablishmentFee

open TxLaw.Rules

/-- The state fee whose record-keeping § 28-322(c) borrows. -/
def cites : List (Code × String) := [(.BC, "102.052"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String := ["28-321", "28-322", "28-323", "28-324", "28-325"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Who owes: § 28-321 -/

/-- "Adult establishment": live nude or semi-nude entertainment "for an
audience of two or more individuals" and on-premises alcohol, licensed or not. -/
def isAdultEstablishment (audience : Nat) (nudeEntertainment alcoholAllowed : Bool) : Bool :=
  2 ≤ audience && nudeEntertainment && alcoholAllowed

/-- "Customer": anyone on the premises during a performance except owners,
staff, contractors, and repair or delivery people. -/
def isCustomer (staff repairOrDelivery : Bool) : Bool := !staff && !repairOrDelivery

/-! ## 2. The fee: §§ 28-322, 28-323 -/

/-- § 28-322(a): "$5.00 fee ... for each entry", with entries by one customer
on one business day at one place counted as one. In cents. Entries are
(customer, businessDay) pairs. -/
def feeCents (entries : List (Nat × Nat)) : Nat := 500 * entries.eraseDups.length

/-- § 28-322(e): an occasional host owes the fee only for the days it provides
the entertainment. -/
def owesForDay (entertainmentThatDay : Bool) : Bool := entertainmentThatDay

/-- § 28-323(b): "no later than the 20th day of the month following the end of
the quarter". -/
def remittanceTimely (dayOfFollowingMonth : Nat) : Bool := dayOfFollowingMonth ≤ 20

/-- § 28-324(a): records kept "at least four years". -/
def recordsKept (years : Nat) : Bool := 4 ≤ years

/-! ## 3. Late payment: § 28-325 -/

/-- § 28-325(b): interest "at the rate of ten percent per annum", simple, on
the principal, for `days` days (365 to the year). Cents, rounded down. -/
def interestCents (principal days : Nat) : Nat := principal * days / 3650

/-- Penalty of 15 percent on the fee only. -/
def penaltyOnFee (principal _days : Nat) : Nat := principal * 15 / 100

/-- Penalty of 15 percent on fee plus interest. -/
def penaltyOnTotal (principal days : Nat) : Nat := (principal + interestCents principal days) * 15 / 100

/-- § 28-325(c): the misdemeanor, "not less than $100.00 nor more than
$500.00", each day separate. -/
def misdemeanorLo : Nat := 100
def misdemeanorHi : Nat := 500

/-! ## 4. Statements and proofs -/

/-- $10,000 owed a year late: interest $1,000; penalty $1,500 or $1,650. -/
theorem penalty_base_matters :
    interestCents 1_000_000 365 = 100_000 ∧
    penaltyOnFee 1_000_000 365 = 150_000 ∧ penaltyOnTotal 1_000_000 365 = 165_000 := by decide

/-- On time, the two readings agree. -/
theorem readings_agree_on_day_zero (p : Nat) : penaltyOnFee p 0 = penaltyOnTotal p 0 := by
  simp [penaltyOnFee, penaltyOnTotal, interestCents]

/-- One customer entering three times in one business day (before and after
midnight) owes $5; on two business days, $10. -/
theorem one_fee_across_midnight :
    feeCents [(1, 7), (1, 7), (1, 7)] = 500 ∧ feeCents [(1, 7), (1, 8)] = 1_000 := by decide

/-- A solo performance for one person is not an adult establishment. -/
example : isAdultEstablishment 1 true true = false ∧ isAdultEstablishment 2 true true = true := by decide

/-- The misdemeanor fine fits the $500 ordinary state cap. -/
theorem misdemeanor_within_cap : misdemeanorHi ≤ 500 := by decide

end TxLaw.Rules.Houston.Ch28AdultEstablishmentFee
