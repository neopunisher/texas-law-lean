import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 35: prisoners and prison farm

Written from the printed code (Supplement No. 92; Chapter 35 as amended through
Ord. No. 2010-846), in three passes:

1. **Types** – a prisoner's commitment: the fine, the hours served, the days
   worked, good-conduct credit granted.
2. **The text, clause by clause** – the § 35-3 record, the § 35-4 offense, who
   may labor and for how long (§ 35-5), the $15 daily credit (§ 35-6), the
   good-conduct credit (§ 35-7) and release (§ 35-8).
3. **Statements and proofs.**

Money is in cents (`TxLaw.Rules.Cents`), time in hours.

What the text leaves open, each stated as a theorem:

* **The daily credit is far below the state floor.** § 35-6 credits "$15.00
  for each day or fraction of a day". Code of Criminal Procedure art.
  45A.262(a)(2) discharges a municipal-court defendant jailed for failure to pay
  once the time served covers the fine "at the rate of not less than $150 for
  each separate period served", a period being 8 to 24 hours (art. 45A.262(b)).
  Counting 24-hour periods from commitment, as `credit` does (the calendar
  reading below can give more):
  over a stay of whole days, § 35-6 credits a tenth of the least the state
  allows (`houston_credit_is_tenth_of_state_floor`); because § 35-6 also pays
  for a fraction of a day, over any stay of at least 24 hours it credits at most
  a fifth (`houston_credit_at_most_fifth_of_state_floor`), and under 24 hours it
  credits $15 where the 24-hour floor gives nothing
  (`fraction_credited_before_state_floor`). A $500 fine, the § 1-6 general
  maximum, takes 34 days under § 35-6 and at most 4 under the state rate
  (`five_hundred_dollar_fine`). The state rate governs a habeas discharge;
  § 35-6 is in that measure superseded.
* **"Day or fraction of a day"** can count 24-hour periods from commitment or
  calendar days touched; a stay of 2 hours across midnight is one day's credit
  or two (`day_or_fraction_can_differ`).
* **Labor earns no rate of its own.** § 35-5 lets a prisoner labor "a
  sufficient number of days to liquidate such fine" but states no rate; the
  only rates are § 35-6's credit for days served and § 35-7's good-conduct
  addition of at most half a day per day's work. A day worked without good
  conduct credit liquidates no more than a day sitting in the cell
  (`labor_alone_adds_nothing`). This leaves no fine unliquidated, since
  § 35-6 credits every day served, worked or not; it means only that § 35-5's
  election to labor buys nothing unless the superintendent grants § 35-7
  credit.

Choices, each marked "**A choice:**" where made.

Not modelled: the creation of the division (§ 35-2); what is "orderly,
industrious and obedient" (§ 35-7), taken as the superintendent's grant;
where prisoners work and the duty not to "come in conflict with the employed
laborers of the city" (§ 35-5(b), (d)). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch35PrisonFarm

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections that govern discharge of municipal fines by jail time,
municipal collection of fines, and enforcement of ordinances. -/
def cites : List (Code × String) :=
  [(.CR, "45A.262"), (.CR, "45A.264"), (.CR, "43.09"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String := ["35-3", "35-4", "35-5", "35-6", "35-7", "35-8"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- § 35-3(a), (b): what the division's record of a prisoner shows. -/
structure PrisonerRecord where
  /-- (a)(1) "The date of commitment and fine." -/
  commitmentAndFine : Bool
  /-- (a)(2) "The date and hour of delivery of the prisoner to such division." -/
  deliveryDateHour : Bool
  /-- (a)(3) "The nature, description and quantity of personal property" -/
  personalProperty : Bool
  /-- (a)(4) "The daily work assignment" -/
  workAssignment : Bool
  /-- (a)(5) "A record of the credit against the fine and sentence" -/
  creditRecord : Bool
  /-- (a)(6) "Such other personal and particular information as may be
  necessary or pertinent" -/
  otherInformation : Bool
  /-- (b) the daily roll: "time served, total credits and release date" -/
  dailyRoll : Bool
  /-- (b) the prisoner has been "released from the custody of the division for
  any reason" -/
  released : Bool
  /-- (b) "a permanent record ... of the date, hour and circumstances of such
  release" -/
  releaseRecord : Bool
  /-- (b) "a copy of such record shall be delivered forthwith to the chief of
  police" -/
  copyToChief : Bool
  deriving DecidableEq, Repr

/-- A prisoner committed for nonpayment of a municipal-court fine. -/
structure Commitment where
  /-- the fine, in cents -/
  fine : Cents
  /-- money paid toward it, in cents -/
  paid : Cents
  /-- hours served since commitment -/
  hoursServed : Nat
  /-- days on which the prisoner worked -/
  daysWorked : Nat
  /-- good-conduct credit the superintendent has granted and not forfeited, in cents -/
  goodConduct : Cents
  /-- a written certificate of the health officer directing immediate release -/
  healthRelease : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-- § 35-3: the record is complete when every listed item is kept. "Such record
shall reflect but shall not be limited to, the following information"; on
release, (b) adds the release record and its copy. How soon "forthwith" is, is
not modelled. -/
def recordComplete (r : PrisonerRecord) : Bool :=
  r.commitmentAndFine && r.deliveryDateHour && r.personalProperty &&
  r.workAssignment && r.creditRecord && r.otherInformation && r.dailyRoll &&
  (!r.released || (r.releaseRecord && r.copyToChief))

/-- § 35-4: "It shall be unlawful for any person on the outside of the municipal
prison farm to hold any conversation with any of the inmates therein confined,
without first obtaining permission from the jailer." -/
def unauthorizedConversation (outside converses permission : Bool) : Bool :=
  outside && converses && !permission

/- § 1-6(a): no specific penalty is provided in Chapter 35, so the general fine
applies, each day a separate offense: Common's `generalMaxFine`. -/

/-- § 35-5(a): who may elect to labor: one "convicted in the municipal court",
"committed to jail in default of the payment of the fine", who elects to; but
"in no event shall any prisoner who is physically unable to labor, as evidenced
by ... a certificate from the city health officer, be permitted to labor". -/
def mayLabor (convictedMunicipal committedInDefault elects unableCertified : Bool) : Bool :=
  convictedMunicipal && committedInDefault && elects && !unableCertified

/-- § 35-5(c): "No prisoner shall be permitted to work more than eight full hours
during one day". **A choice:** eight hours exactly is allowed. -/
def hoursAllowed (h : Nat) : Bool := h ≤ 8

/-- § 35-6: "a credit against such fine of $15.00 for each day or fraction of a
day that he has served". -/
def dailyCredit : Cents := 15_00

/-- Days credited, reading a "day" as each 24-hour period from commitment; any
fraction counts as a day. -/
def daysElapsed (hours : Nat) : Nat := (hours + 23) / 24

/-- Days credited, reading a "day" as each calendar day the stay touches; the
stay runs from hour `a` to hour `b` counted from a midnight (`a < b`). -/
def daysCalendar (a b : Nat) : Nat := (b - 1) / 24 - a / 24 + 1

/-- § 35-7: good-conduct credit "shall not exceed in time more than 1/2 day
credit on his fine for each day's work": half the § 35-6 rate per day worked. -/
def maxGoodConduct (daysWorked : Nat) : Cents := daysWorked * (dailyCredit / 2)

/-- § 35-7 caps the superintendent's grant. **A choice:** a grant above the cap
counts only up to the cap. -/
def goodConductAllowed (c : Commitment) : Cents := min c.goodConduct (maxGoodConduct c.daysWorked)

/-- Credit earned under §§ 35-6 and 35-7, counting 24-hour periods. -/
def credit (c : Commitment) : Cents :=
  dailyCredit * daysElapsed c.hoursServed + goodConductAllowed c

/-- § 35-8: release "Upon the liquidation of the fines ... whether by money
payment or by daily credits ... or by a combination of both, or upon receipt of
a written certificate of the health officer directing immediate release". -/
def mustRelease (c : Commitment) : Bool :=
  decide (c.fine ≤ c.paid + credit c) || c.healthRelease

/-- Code of Criminal Procedure art. 45A.262(a)(2), (b): a defendant jailed for
failure to pay is discharged once time served covers the fine "at the rate of
not less than $150 for each separate period served", a period "not less than
eight hours or more than 24 hours". The least credit the state allows for
`hours` served is $150 for each whole 24 hours. -/
def stateFloorCredit (hours : Nat) : Cents := 150_00 * (hours / 24)

/-- Least whole days to work off `fine` at `perDay` cents a day. -/
def daysToLiquidate (fine perDay : Nat) : Nat := (fine + perDay - 1) / perDay

/-! ## 3. Statements and proofs -/

/-- A stay of any length earns at least one day's credit. -/
theorem fraction_is_a_day (h : Nat) (hp : 0 < h) : 1 ≤ daysElapsed h := by
  simp only [daysElapsed]; omega

/-- Counting calendar days never gives fewer days than counting 24-hour periods
from commitment, and at most one more. -/
theorem calendar_vs_elapsed (a b : Nat) (h : a < b) :
    daysElapsed (b - a) ≤ daysCalendar a b ∧ daysCalendar a b ≤ daysElapsed (b - a) + 1 := by
  simp only [daysElapsed, daysCalendar]; omega

/-- Committed at 11 p.m., released at 1 a.m.: one day by elapsed time, two by
the calendar; $15 of credit or $30. -/
theorem day_or_fraction_can_differ :
    daysElapsed 2 = 1 ∧ daysCalendar 23 25 = 2 ∧
    dailyCredit * daysElapsed 2 = 15_00 ∧ dailyCredit * daysCalendar 23 25 = 30_00 := by
  decide

/-- The good-conduct credit is at most $7.50 a day worked. -/
theorem good_conduct_half_day : maxGoodConduct 1 = 7_50 := by decide

/-- With the full good-conduct credit, a day worked is worth $22.50. -/
theorem best_day_worth : dailyCredit * daysElapsed 24 + maxGoodConduct 1 = 22_50 := by decide

/-- Without a good-conduct grant, the days worked change nothing: labor alone
earns no more than confinement. -/
theorem labor_alone_adds_nothing (c : Commitment) (h : c.goodConduct = 0) :
    credit c = credit { c with daysWorked := 0 } := by
  simp [credit, goodConductAllowed, h]

/-- Over a stay of whole days, § 35-6 credits a tenth of the least credit the
state's art. 45A.262 allows. -/
theorem houston_credit_is_tenth_of_state_floor (days : Nat) :
    10 * (dailyCredit * daysElapsed (24 * days)) = stateFloorCredit (24 * days) := by
  have h1 : daysElapsed (24 * days) = days := by simp only [daysElapsed]; omega
  have h2 : 24 * days / 24 = days := by omega
  rw [h1]
  show 10 * (1500 * days) = 15000 * (24 * days / 24)
  rw [h2]; omega

/-- Over any stay of at least 24 hours, a fraction of a day included, § 35-6
credits at most a fifth of that floor, counting 24-hour periods. -/
theorem houston_credit_at_most_fifth_of_state_floor (hours : Nat) (h : 24 ≤ hours) :
    5 * (dailyCredit * daysElapsed hours) ≤ stateFloorCredit hours := by
  show 5 * (1500 * ((hours + 23) / 24)) ≤ 15000 * (hours / 24)
  omega

/-- 2 hours earn $15 under § 35-6 and nothing at the 24-hour floor; 25 hours
earn $30 against $150, a fifth. -/
theorem fraction_credited_before_state_floor :
    dailyCredit * daysElapsed 2 = 15_00 ∧ stateFloorCredit 2 = 0 ∧
    dailyCredit * daysElapsed 25 = 30_00 ∧ stateFloorCredit 25 = 150_00 := by decide

/-- A $500 fine, the § 1-6 maximum: 34 days at § 35-6's $15, 23 days at the best
§ 35-7 rate of $22.50, and at most 4 days at the state's $150 a 24 hours. -/
theorem five_hundred_dollar_fine :
    daysToLiquidate 500_00 dailyCredit = 34 ∧
    daysToLiquidate 500_00 (dailyCredit + maxGoodConduct 1) = 23 ∧
    daysToLiquidate 500_00 150_00 = 4 := by decide

/-- After 4 days a $500 fine is covered under the state floor but not under
§ 35-6, so § 35-8 would not yet release the prisoner. -/
theorem state_discharges_first :
    let c : Commitment := ⟨500_00, 0, 96, 0, 0, false⟩
    stateFloorCredit c.hoursServed ≥ c.fine ∧ mustRelease c = false := by decide

/-- Money and credits combine: $100 paid and 27 days served discharge $500. -/
example : mustRelease ⟨500_00, 100_00, 27 * 24, 0, 0, false⟩ = true := by decide
example : mustRelease ⟨500_00, 100_00, 26 * 24, 0, 0, false⟩ = false := by decide
/-- The health officer's certificate releases at once. -/
example : mustRelease ⟨500_00, 0, 1, 0, 0, true⟩ = true := by decide
/-- A grant above the § 35-7 cap counts only to the cap. -/
example : goodConductAllowed ⟨500_00, 0, 48, 2, 50_00, false⟩ = 15_00 := by decide
/-- Eight hours of work is allowed, nine is not. -/
example : hoursAllowed 8 = true ∧ hoursAllowed 9 = false := by decide
/-- A certified-unable prisoner may not labor even if he elects to. -/
example : mayLabor true true true true = false := by decide
/-- A visitor with the jailer's permission commits no § 35-4 offense. -/
example : unauthorizedConversation true true true = false := by decide
example : unauthorizedConversation true true false = true := by decide
/-- Three days of unauthorized conversations: up to $1,500. -/
example : generalMaxFine 3 = 1_500_00 := by decide
/-- A record missing the daily roll is incomplete. -/
example : recordComplete ⟨true, true, true, true, true, true, false, false, false, false⟩ = false := by
  decide
/-- While the prisoner is held no release record is due; on release the record
and the chief's copy are. -/
example : recordComplete ⟨true, true, true, true, true, true, true, false, false, false⟩ = true ∧
    recordComplete ⟨true, true, true, true, true, true, true, true, false, false⟩ = false ∧
    recordComplete ⟨true, true, true, true, true, true, true, true, true, false⟩ = false ∧
    recordComplete ⟨true, true, true, true, true, true, true, true, true, true⟩ = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def dayOrFraction : OpenQuestion where
  sections := [(.CR, "45A.262")]
  question := "Houston Code § 35-6: is 'each day or fraction of a day' served a 24-hour \
    period from commitment or each calendar day the stay touches?"
  assumed := "Both readings are modelled (`daysElapsed`, `daysCalendar`); `credit` uses \
    24-hour periods."

def stateRateGoverns : OpenQuestion where
  sections := [(.CR, "45A.262"), (.CR, "45A.264")]
  question := "Houston Code § 35-6 credits $15 a day against a municipal fine; Code of \
    Criminal Procedure art. 45A.262 discharges at not less than $150 a period of 8 to 24 \
    hours. Is § 35-6 preempted to the extent it is lower?"
  assumed := "The state floor governs discharge (`stateFloorCredit`); § 35-6 is modelled \
    as written and compared with it."

theorem dayOrFraction_settled : Settled dayOrFraction := sorry
theorem stateRateGoverns_settled : Settled stateRateGoverns := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch35PrisonFarm
