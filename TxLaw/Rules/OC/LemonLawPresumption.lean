import TxLaw.Rules.Core

/-!
# Occupations Code §§ 2301.604–2301.605: the lemon-law presumption and remedy

When a "reasonable number of attempts" to repair a new motor vehicle is
presumed (§ 2301.605), and what the manufacturer, converter or distributor then
owes (§ 2301.604). Written from the official text as downloaded (current
through 2025): types, then the text clause by clause, then statements and proofs.

Days are counted from the date of original delivery, which is day 0. Miles are
miles driven since that date. Money is in cents.

Left open by the words, and stated as theorems instead of settled quietly:

* § 2301.605(b) extends "a period or a number of days or miles". The 30 days of
  (a)(3) are a number of days, so the same strike that lengthens the owner's
  window raises the 30-day bar (`b_cuts_both_ways`). It extends the 24,000
  miles "for any period" without saying how many miles a period is worth
  (`b_miles_need_a_conversion`). (b) names periods and numbers; (a)(1)(A)
  names "the date the express warranty expires", which this file leaves fixed
  (`aA`; the other reading is `inWindowExtended`).
* Gov't Code § 311.014(b) carries the last day of "any period" past a weekend or
  holiday. `factsOn` applies it to the 24 months, from the delivery date;
  `day24Months` left as given or at its default is not moved.
* § 2301.605(a)(3) ends "the attempts were made before" but sets no number of
  attempts and does not say "the same nonconformity" for its 30 days
  (`a3_one_visit_suffices`, `a3_counts_days_for_other_nonconformities`).
* "the attempts were made before" may speak of every attempt; this file counts
  only the attempts made in time (`attemptsCounted`), and on the other reading
  a late attempt can defeat (a)(1) (`late_attempt_defeats_on_every_attempt_reading`).
* § 2301.605(c) speaks of a loan by "the manufacturer or distributor" and a
  repair "by a franchised dealer"; the loaner of a converter that is not also a
  manufacturer is outside its words (`c_does_not_reach_a_converters_loaner`).
* § 2301.605(a)(1) asks nothing about how bad the nonconformity is, but
  § 2301.604(a) does (`a1_leaves_severity_open`). The presumption concerns only
  the number of attempts; § 2301.606(b)(2) separately lets the manufacturer
  prove lack of substantial impairment as a defense. Who bears the burden on
  severity is left open, since § 2301.604(a) states it as an element.
* § 2301.604(a)(2) "less a reasonable allowance ..., and any other allowances
  or refunds payable to the owner" parses two ways (`a2_readings_agree_iff`).

Not modelled: who is an "owner" or what is a "serious safety hazard"
(§ 2301.601, taken as facts); what rebuts the presumption; who elects between
replacement and refund, which § 2301.604(a) does not say; incidental costs and
the board's rules under § 2301.604(c); notice, cure, defenses and the filing
deadline of § 2301.606; exhaustion under § 2301.607; the continuing duty to
repair under § 2301.603(b). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.OC.LemonLawPresumption

/-! ## 1. Types -/

/-- Who made a repair attempt. § 2301.605(a)(1)–(2) list the first five. -/
inductive Repairer where
  | manufacturer | converter | distributor | authorizedAgent | franchisedDealer | other
  deriving DecidableEq, Repr

/-- Who lent the owner a comparable vehicle. § 2301.605(c) names the first two.
Whether a dealer's own loaner is the manufacturer's is a question of fact. -/
inductive Lender where
  | manufacturer | distributor | converter | other
  deriving DecidableEq, Repr

/-- One repair visit: an "attempt", and a stretch "out of service for repair". -/
structure Attempt where
  /-- Day the attempt was made, counting the date of original delivery as day 0. (a)(1)–(3)(A), (B) -/
  day : Nat
  /-- Miles driven since original delivery when the attempt was made. (a)(1)–(3)(B) -/
  miles : Nat
  /-- Who repaired. (a)(1), (a)(2), (c) -/
  repairer : Repairer := .franchisedDealer
  /-- The attempt was for "the same nonconformity" the owner complains of. (a)(1), (a)(2) -/
  sameNonconformity : Bool := true
  /-- The visit was an attempt "to conform a motor vehicle to an applicable
  express warranty" (lead-in of (a)), not, say, a collision repair. (a)(3) -/
  toConformWarranty : Bool := true
  /-- Days the vehicle was "out of service for repair" on this visit. (a)(3) -/
  daysOut : Nat := 0
  /-- Of those days, how many the owner had the loan of "a comparable motor vehicle". (c) -/
  loanerDays : Nat := 0
  /-- Who lent it. (c) -/
  lender : Lender := .manufacturer
  deriving DecidableEq, Repr

/-- The vehicle and the nonconformity, as § 2301.605 asks about them. -/
structure Facts where
  /-- Day on which "the express warranty expires". (a)(1)–(3)(A) -/
  warrantyExpiresDay : Nat
  /-- Last day of the "24 months ... following the date of original delivery".
  Gov't Code § 311.014(c) (applied by § 1.002) ends a period of months "on the
  same numerical day in the concluding month", or on the last day of a short
  month: day 730, or 731 when the period crosses a February 29. Delivery on
  February 29 ends the period on February 28 two years on, which is still day
  730. When that day is a weekend or holiday, § 311.014(b) moves it: `factsOn`
  computes this field with that rule, and the default of 730 does not.
  (a)(1)–(3)(B) -/
  day24Months : Nat := 730
  /-- Days in "any period that repair services are not available to the owner
  because of" war, invasion, strike, fire, flood or other natural disaster. (b) -/
  unavailableDays : Nat := 0
  /-- Miles by which the 24,000 are extended for the same periods. (b) says a
  number of miles "is extended for any period" without saying how many miles a
  period is worth, so the figure is taken as found. (b) -/
  unavailableMiles : Nat := 0
  /-- The nonconformity "continues to exist" (a)(1), (a)(2); "still exists" (a)(3). -/
  stillExists : Bool := true
  /-- It "creates a serious safety hazard" (§ 2301.601(4)). (a)(2); § 2301.604(a) -/
  seriousSafetyHazard : Bool := false
  /-- It "substantially impairs the vehicle's use or market value". (a)(3); § 2301.604(a) -/
  substantiallyImpairs : Bool := false
  deriving DecidableEq, Repr

/-- The money § 2301.604(a)(2) speaks of, in cents. -/
structure Purchase where
  /-- "the full purchase price" -/
  price : Cents
  /-- "a reasonable allowance for the owner's use of the vehicle" (§ 2301.601(3)) -/
  useAllowance : Cents
  /-- "any other allowances or refunds payable to the owner" -/
  other : Cents := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

Definitions without a prefix are subdivisions of § 2301.605; those of
§ 2301.604 are prefixed `S604`. -/

/-- (a)(1), (a)(2): "by the manufacturer, converter, or distributor or an
authorized agent or franchised dealer of a manufacturer, converter, or distributor" -/
def Repairer.listed : Repairer → Bool
  | .other => false
  | _ => true

/-- (b), for periods and days: a period or number of days "is extended for any
period that repair services are not available to the owner". -/
def bDays (f : Facts) (n : Nat) : Nat := n + f.unavailableDays

/-- (b), for miles: "a number of ... miles described by Subsection (a) is extended". -/
def bMiles (f : Facts) (n : Nat) : Nat := n + f.unavailableMiles

/-- (a)(1)(A), (a)(2)(A), (a)(3)(A): made before "the date the express warranty
expires". **A choice:** (b) reaches "a period or a number of days or miles";
(A) names a date, so the date stays where the warranty puts it. The purposive
reading, that the time allowed for attempts is a period (b) extends, is
`aAExtended`. -/
def aA (f : Facts) (a : Attempt) : Bool := a.day < f.warrantyExpiresDay

/-- (A) on the purposive reading: the warranty date moved by (b). -/
def aAExtended (f : Facts) (a : Attempt) : Bool := a.day < bDays f f.warrantyExpiresDay

/-- (a)(1)(B), (a)(2)(B), (a)(3)(B): made before "24 months or 24,000 miles,
whichever occurs first, following the date of original delivery", each as
extended by (b). Before whichever occurs first is before both.
**A choice:** an attempt on the last day of the 24 months is in time
(`≤ day24Months`), because § 311.014(c) puts that day inside the period; an
attempt at exactly 24,000 miles is not "before" them (`<`). -/
def aB (f : Facts) (a : Attempt) : Bool :=
  a.day ≤ bDays f f.day24Months && a.miles < bMiles f 24_000

/-- (a)(1)(B)–(3)(B) with Gov't Code § 311.014(b) (applied by § 1.002): "If the
last day of any period is a Saturday, Sunday, or legal holiday, the period is
extended to include the next day that is not" one. `f` with `day24Months` found
from the delivery date: 24 months on (§ 311.014(c)), extended by
§ 2301.605(b), and then, if that last day is a weekend or holiday, carried to
the next day that is not. `day24Months` is stored without the (b) days, which
`aB` adds back. The warranty date is the contract's and is not moved.
**A choice:** the 24 months are a "period" within § 311.014(b), though they
bound when attempts were made rather than give a deadline to act; see
`CaseLaw.windowEndingOnAWeekend`. -/
def factsOn (holiday : Holidays) (delivered : Day) (f : Facts) : Facts :=
  let last := ((plusMonths delivered 24).plus f.unavailableDays).rollPast
    fun d => isWeekend d || holiday d
  { f with day24Months := last.n - delivered.n - f.unavailableDays }

/-- "the attempts were made before the earlier of" (A) or (B). -/
def inWindow (f : Facts) (a : Attempt) : Bool := aA f a && aB f a

/-- The same with (A) extended by (b). -/
def inWindowExtended (f : Facts) (a : Attempt) : Bool := aAExtended f a && aB f a

/-- An attempt that (a)(1) and (a)(2) count: for the same nonconformity, by a
listed repairer, made in time. -/
def counts (f : Facts) (a : Attempt) : Bool :=
  a.sameNonconformity && a.repairer.listed && inWindow f a

/-- Times the nonconformity was "subject to repair" within (a)(1)–(2).
**A choice:** an attempt made too late is left out of the count; it does not
undo the presumption, though "the attempts were made before" could be read to
speak of every attempt. -/
def attemptsCounted (f : Facts) : List Attempt → Nat
  | [] => 0
  | a :: rest => (if counts f a then 1 else 0) + attemptsCounted f rest

/-- (a)(1): "the same nonconformity continues to exist after being subject to
repair four or more times" by a listed repairer, the attempts made in time. -/
def a1 (f : Facts) (as : List Attempt) : Bool := f.stillExists && 4 ≤ attemptsCounted f as

/-- (a)(1) on the other reading of "the attempts were made before": four
counted attempts, and every attempt by a listed repairer at the same
nonconformity made in time. -/
def a1Every (f : Facts) (as : List Attempt) : Bool :=
  a1 f as && as.all (fun a => !(a.sameNonconformity && a.repairer.listed) || inWindow f a)

/-- (a)(2): it "creates a serious safety hazard and continues to exist after
causing the vehicle to have been subject to repair two or more times". -/
def a2 (f : Facts) (as : List Attempt) : Bool :=
  f.seriousSafetyHazard && f.stillExists && 2 ≤ attemptsCounted f as

/-- (c): the 30 days "do not include any period during which the manufacturer
or distributor lends the owner a comparable motor vehicle while the owner's
vehicle is being repaired by a franchised dealer". Days of one visit left out. -/
def c (a : Attempt) : Nat :=
  if (a.lender == .manufacturer || a.lender == .distributor) && a.repairer == .franchisedDealer
  then min a.loanerDays a.daysOut else 0

/-- (a)(3), (c): the "cumulative total" of days out of service for repair.
**A choice:** "the attempts" in (a)(3) are read as the visits that put the
vehicle out of service, and a visit begun in time is counted for all its days.
Those attempts are the lead-in's attempts "to conform a motor vehicle to an
applicable express warranty", so only such visits count. (a)(3) names no
repairer and does not say "the same nonconformity", so neither is tested; see
`a3_counts_days_for_other_nonconformities`. -/
def daysCounted (f : Facts) : List Attempt → Nat
  | [] => 0
  | a :: rest =>
    (if inWindow f a && a.toConformWarranty then a.daysOut - c a else 0) + daysCounted f rest

/-- (a)(3): "a nonconformity still exists that substantially impairs the
vehicle's use or market value, the vehicle is out of service for repair for a
cumulative total of 30 or more days".
**A choice:** the 30 is "a number of days ... described by Subsection (a)", so (b)
raises it by the days repair services were unavailable. The other reading
leaves strike days out of the shop-day count instead, tying the rise to days
the vehicle was actually in the shop; the two differ as `b_cuts_both_ways`
describes. -/
def a3 (f : Facts) (as : List Attempt) : Bool :=
  f.stillExists && f.substantiallyImpairs && bDays f 30 ≤ daysCounted f as

/-- (a): the rebuttable presumption "is established if" (1), (2) "or" (3). -/
def presumption (f : Facts) (as : List Attempt) : Bool := a1 f as || a2 f as || a3 f as

/-- The loans (c) speaks of, taken away. -/
def noLoaner (a : Attempt) : Attempt := { a with loanerDays := 0 }

/-- § 2301.604(a), opening words: unable to conform the vehicle "by repairing
or correcting a defect or condition that creates a serious safety hazard or
substantially impairs the use or market value of the motor vehicle after a
reasonable number of attempts". Whether the number was reasonable is an input:
§ 2301.605 presumes it, rebuttably, and is not said to be the only proof. -/
def S604.a (f : Facts) (reasonableAttempts : Bool) : Bool :=
  f.stillExists && (f.seriousSafetyHazard || f.substantiallyImpairs) && reasonableAttempts

/-- § 2301.604(a)(2), first reading: the price "less a reasonable allowance for
the owner's use ..., and [less] any other allowances or refunds". -/
def S604.a2Less (p : Purchase) : Cents := p.price - p.useAllowance - p.other

/-- § 2301.604(a)(2), second reading: refund the price less the use allowance,
"and [refund] any other allowances or refunds payable to the owner". -/
def S604.a2Plus (p : Purchase) : Cents := p.price - p.useAllowance + p.other

/-- § 2301.604(b): the lienholder's part of a refund made "in proportion to
each person's interest in the vehicle". **A choice:** a fraction of a cent goes
to the owner. -/
def S604.bLienholder (refund ownerInterest lienInterest : Cents) : Cents :=
  refund * lienInterest / (ownerInterest + lienInterest)

/-- § 2301.604(b): the owner's part is the rest. -/
def S604.bOwner (refund ownerInterest lienInterest : Cents) : Cents :=
  refund - S604.bLienholder refund ownerInterest lienInterest

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.OC, "2301.604"), (.OC, "2301.605"), (.OC, "2301.601"), (.OC, "2301.002"), (.OC, "2301.603"),
   (.OC, "2301.606"), (.OC, "2301.607"), (.OC, "1.002"), (.GV, "311.012"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- A new car under a three-year warranty; nothing else found. -/
def car : Facts := { warrantyExpiresDay := 1095 }

/-! ### The window -/

/-- "The earlier of" (A) or (B), with (B) itself "whichever occurs first", is
the least of three bounds: an attempt is in time exactly when it is before the
earlier of the warranty date and the day after the (extended) 24 months, and
under the (extended) mileage. -/
theorem window_is_least_of_three (f : Facts) (a : Attempt) :
    inWindow f a = true ↔
      a.day < min f.warrantyExpiresDay (f.day24Months + f.unavailableDays + 1)
        ∧ a.miles < 24_000 + f.unavailableMiles := by
  simp only [inWindow, aA, aB, Bool.and_eq_true, decide_eq_true_eq]
  simp only [bDays, bMiles]
  omega

/-- A warranty that outlasts the (extended) 24 months buys no more time for the
presumption: once (B) is the earlier bound, a longer warranty changes nothing. -/
theorem long_warranty_adds_nothing (f : Facts) (w : Nat) (a : Attempt)
    (h : f.day24Months + f.unavailableDays < f.warrantyExpiresDay) (hw : f.warrantyExpiresDay ≤ w) :
    inWindow { f with warrantyExpiresDay := w } a = inWindow f a := by
  rw [Bool.eq_iff_iff]
  simp only [inWindow, aA, aB, Bool.and_eq_true, decide_eq_true_eq]
  simp only [bDays, bMiles]
  omega

/-- **(b) gives no rate for miles.** It extends "a number of ... miles" "for any
period that repair services are not available", but says nothing of how many
miles a period is worth, so the figure is an input, and it decides cases: the
same 30-day strike, an attempt at 24,500 miles, late with no miles added and in
time with 1,000. -/
theorem b_miles_need_a_conversion :
    ∃ (f : Facts) (a : Attempt), f.unavailableDays = 30 ∧
      inWindow { f with unavailableMiles := 0 } a = false ∧
      inWindow { f with unavailableMiles := 1_000 } a = true :=
  ⟨{ car with unavailableDays := 30 }, { day := 500, miles := 24_500 }, rfl, by decide⟩

/-- What is at stake in the choice made in `aA`: a one-year warranty, a 30-day
strike, an attempt on day 380 is late on the plain words (a date is not
extended) and in time on the purposive reading. -/
theorem extended_date_reading_differs :
    ∃ (f : Facts) (a : Attempt), inWindow f a = false ∧ inWindowExtended f a = true :=
  ⟨{ warrantyExpiresDay := 365, unavailableDays := 30 }, { day := 380, miles := 9_000 }, by decide⟩

/-- The fixed-date reading is the narrower one. -/
theorem fixed_date_is_narrower (f : Facts) (a : Attempt) (h : inWindow f a = true) :
    inWindowExtended f a = true := by
  simp only [inWindow, inWindowExtended, aA, aAExtended, aB, Bool.and_eq_true,
    decide_eq_true_eq] at *
  simp only [bDays, bMiles] at *
  omega

/-- An attempt on the last day of the 24 months is in time; one the next day is
not (a two-year-plus warranty, so (B) is the earlier bound). -/
example : inWindow car { day := 730, miles := 20_000 } = true
    ∧ inWindow car { day := 731, miles := 20_000 } = false := by decide

/-! ### The three limbs -/

/-- Every limb needs a nonconformity that is still there: a repair that works
ends the presumption, however many attempts it took. -/
theorem presumption_needs_a_live_nonconformity (f : Facts) (as : List Attempt)
    (h : presumption f as = true) : f.stillExists = true := by
  cases hs : f.stillExists <;> simp_all [presumption, a1, a2, a3]

/-- Four counted attempts at a serious safety hazard satisfy (a)(2) as well:
its count is the lower one. -/
theorem a1_with_hazard_gives_a2 (f : Facts) (as : List Attempt)
    (h : a1 f as = true) (hz : f.seriousSafetyHazard = true) : a2 f as = true := by
  simp_all [a1, a2]
  omega

/-- Not conversely: two attempts at a hazard meet (a)(2) and not (a)(1). -/
theorem a2_without_a1 : ∃ (f : Facts) (as : List Attempt), a2 f as = true ∧ a1 f as = false :=
  ⟨{ car with seriousSafetyHazard := true },
   [{ day := 40, miles := 2_000 }, { day := 90, miles := 5_000 }], by decide⟩

/-- A further repair visit never takes the presumption away. This holds
because of the choice in `attemptsCounted` and `daysCounted` to ignore late
attempts; on the reading that every attempt must be in time it fails
(`late_attempt_defeats_on_every_attempt_reading`). -/
theorem more_attempts_never_hurt (f : Facts) (as : List Attempt) (a : Attempt)
    (h : presumption f as = true) : presumption f (a :: as) = true := by
  have h1 : attemptsCounted f as ≤ attemptsCounted f (a :: as) := by
    simp only [attemptsCounted]; omega
  have h2 : daysCounted f as ≤ daysCounted f (a :: as) := by
    simp only [daysCounted]; omega
  cases hs : f.stillExists <;> cases hz : f.seriousSafetyHazard <;>
    cases hi : f.substantiallyImpairs <;> simp_all [presumption, a1, a2, a3] <;> omega

/-- On the other reading of "the attempts were made before", a fifth attempt
after the window takes (a)(1) away, though four in time had met it. -/
theorem late_attempt_defeats_on_every_attempt_reading :
    ∃ (f : Facts) (as : List Attempt) (a : Attempt),
      a1Every f as = true ∧ a1Every f (a :: as) = false ∧ a1 f (a :: as) = true :=
  ⟨car, [{ day := 30, miles := 1_000 }, { day := 90, miles := 4_000 },
         { day := 200, miles := 9_000 }, { day := 330, miles := 14_000 }],
   { day := 800, miles := 26_000 }, by decide⟩

/-- **(a)(3) sets no number of attempts.** One visit of 30 days establishes a
presumption that "a reasonable number of attempts" was made; (a)(1) and (a)(2)
are not met. "The attempts" is plural, but Gov't Code § 311.012(b) ("the
plural includes the singular"), applied by § 1.002, lets one visit be them. -/
theorem a3_one_visit_suffices :
    ∃ (f : Facts) (a : Attempt), a3 f [a] = true ∧ a1 f [a] = false ∧ a2 f [a] = false :=
  ⟨{ car with substantiallyImpairs := true, seriousSafetyHazard := true },
   { day := 200, miles := 8_000, daysOut := 30 }, by decide⟩

/-- **(a)(3) does not say "the same nonconformity".** As written, days spent
repairing other nonconformities under the warranty fill its 30 days, while
under (a)(1) the same visits count for nothing. -/
theorem a3_counts_days_for_other_nonconformities :
    ∃ (f : Facts) (as : List Attempt),
      as.all (fun a => !a.sameNonconformity) = true ∧ a3 f as = true ∧ attemptsCounted f as = 0 :=
  ⟨{ car with substantiallyImpairs := true },
   [{ day := 50, miles := 1_000, daysOut := 16, sameNonconformity := false },
    { day := 120, miles := 4_000, daysOut := 14, sameNonconformity := false }], by decide⟩

/-! ### Subsections (b) and (c) -/

/-- **(b) cuts both ways.** Twenty days of strike bring a fourth attempt on
day 740 inside the window, so (a)(1) is met; the same twenty days raise the 30
of (a)(3) to 50, so 35 days out of service no longer meet it. Raising the 30
works like leaving strike days out of the count, but (b) does not tie the
extension to days the vehicle was in the shop: on its words the bar rises
whenever repair services were unavailable. -/
theorem b_cuts_both_ways :
    ∃ (f g : Facts) (as₁ as₂ : List Attempt), g = { f with unavailableDays := 20 } ∧
      a1 f as₁ = false ∧ a1 g as₁ = true ∧ a3 f as₂ = true ∧ a3 g as₂ = false :=
  ⟨{ car with substantiallyImpairs := true }, _,
   [{ day := 100, miles := 3_000 }, { day := 300, miles := 9_000 },
    { day := 500, miles := 15_000 }, { day := 740, miles := 21_000 }],
   [{ day := 100, miles := 3_000, daysOut := 35 }], rfl, by decide⟩

/-- A loaner never lowers the count of attempts, and never raises the days. -/
theorem loaners_touch_only_the_days (f : Facts) (as : List Attempt) :
    attemptsCounted f (as.map noLoaner) = attemptsCounted f as
      ∧ daysCounted f as ≤ daysCounted f (as.map noLoaner) := by
  induction as with
  | nil => simp [attemptsCounted, daysCounted]
  | cons a rest ih =>
    have hw : inWindow f (noLoaner a) = inWindow f a := rfl
    have hc : counts f (noLoaner a) = counts f a := rfl
    have ht : (noLoaner a).toConformWarranty = a.toConformWarranty := rfl
    have hd : (noLoaner a).daysOut - c (noLoaner a) = a.daysOut := by
      simp [noLoaner, c]
    simp only [List.map, attemptsCounted, daysCounted, hw, hc, hd, ht]
    constructor
    · omega
    · split <;> omega

/-- So loaner days can only defeat limb (3): (a)(1) and (a)(2) are the same
with or without them, and (a)(3), if met with the loans, is met without. -/
theorem loaners_can_only_defeat_a3 (f : Facts) (as : List Attempt) :
    a1 f (as.map noLoaner) = a1 f as ∧ a2 f (as.map noLoaner) = a2 f as
      ∧ (a3 f as = true → a3 f (as.map noLoaner) = true) := by
  have ⟨hn, hd⟩ := loaners_touch_only_the_days f as
  refine ⟨by simp [a1, hn], by simp [a2, hn], ?_⟩
  simp only [a3, Bool.and_eq_true, decide_eq_true_eq]
  intro ⟨h1, h2⟩
  exact ⟨h1, Nat.le_trans h2 hd⟩

/-- And they can defeat it: 40 days in the dealer's shop, 15 of them in the
manufacturer's loaner, leave 25. -/
theorem loaner_defeats_a3 :
    ∃ (f : Facts) (as : List Attempt), a3 f as = false ∧ a3 f (as.map noLoaner) = true :=
  ⟨{ car with substantiallyImpairs := true },
   [{ day := 60, miles := 2_000, daysOut := 40, loanerDays := 15 }], by decide⟩

/-- **(c) names "the manufacturer or distributor", not the converter**, though
(a)(1) and (a)(2) name all three. The same 40 days with the same 15-day loan:
lent by the manufacturer the days fall to 25; lent by a converter all 40 count,
on the words of (c). This reaches only a converter that is not also a
"manufacturer": one who "assembles ... a body ... to a chassis"
(§ 2301.002(6)(A)) may also be one who "assembles new motor vehicles"
(§ 2301.002(19)); one who only modifies a finished vehicle (§ 2301.002(6)(B))
does not. -/
theorem c_does_not_reach_a_converters_loaner :
    ∃ (f : Facts) (a : Attempt),
      a3 f [{ a with lender := .manufacturer }] = false ∧ a3 f [{ a with lender := .converter }] = true :=
  ⟨{ car with substantiallyImpairs := true },
   { day := 60, miles := 2_000, daysOut := 40, loanerDays := 15 }, by decide⟩

/-! ### § 2301.604 -/

/-- Limbs (2) and (3) carry the kind of defect § 2301.604(a) asks for. -/
theorem a2_a3_carry_severity (f : Facts) (as : List Attempt)
    (h : a2 f as = true ∨ a3 f as = true) : S604.a f true = true := by
  cases hs : f.stillExists <;> cases hz : f.seriousSafetyHazard <;>
    cases hi : f.substantiallyImpairs <;> simp_all [a2, a3, S604.a]

/-- **Limb (1) does not.** Four attempts at a nonconformity that is neither a
serious safety hazard nor a substantial impairment raise the presumption, and
§ 2301.604(a) still gives no replacement or refund. This is not a conflict: the
presumption concerns only the number of attempts. § 2301.606(b)(2) separately
lets the manufacturer plead and prove that a nonconformity "does not
substantially impair the use or market value" as a defense; it says nothing of
safety hazards, and who bears the burden on severity is left open, since
§ 2301.604(a) states it as an element. -/
theorem a1_leaves_severity_open :
    ∃ (f : Facts) (as : List Attempt), a1 f as = true ∧ S604.a f true = false :=
  ⟨car, [{ day := 30, miles := 1_000 }, { day := 60, miles := 2_000 },
         { day := 90, miles := 3_000 }, { day := 120, miles := 4_000 }], by decide⟩

/-- **§ 2301.604(a)(2) reads two ways,** and the readings give the same refund
only when there are no "other allowances or refunds payable to the owner". -/
theorem a2_readings_agree_iff (p : Purchase) : S604.a2Less p = S604.a2Plus p ↔ p.other = 0 := by
  have key : ∀ x y z : Nat, x - y - z = x - y + z ↔ z = 0 := by intros; omega
  exact key _ _ _

/-- § 2301.604(b): the two parts make up the whole refund; no cent is lost. -/
theorem b_split_loses_nothing (refund o l : Cents) :
    S604.bOwner refund o l + S604.bLienholder refund o l = refund := by
  have h : S604.bLienholder refund o l ≤ refund := by
    unfold S604.bLienholder
    apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm]
    exact Nat.mul_le_mul_right refund (Nat.le_add_left l o)
  have key : ∀ r b : Nat, b ≤ r → r - b + b = r := by intros; omega
  exact key _ _ h

/-- With no lienholder's interest, the owner takes it all. -/
theorem b_no_lien_all_to_owner (refund o : Cents) : S604.bOwner refund o 0 = refund := by
  simp [S604.bOwner, S604.bLienholder]

/-! ### Worked cases -/

-- Four attempts in the first year, defect still there: (a)(1).
example : a1 car [{ day := 30, miles := 1_000 }, { day := 90, miles := 4_000 },
    { day := 200, miles := 9_000 }, { day := 330, miles := 14_000 }] = true := by decide
-- The fourth made at 24,000 miles is not "before" 24,000 miles: three count.
example : a1 car [{ day := 30, miles := 1_000 }, { day := 90, miles := 4_000 },
    { day := 200, miles := 9_000 }, { day := 330, miles := 24_000 }] = false := by decide
-- A one-year warranty closes the window on day 365, well short of 24 months.
example : inWindow { warrantyExpiresDay := 365 } { day := 400, miles := 10_000 } = false := by decide
-- Delivered Wednesday 3 January 2024: the 24 months end on Saturday 3 January 2026
-- (day 731), so § 311.014(b) carries them to Monday the 5th (day 733), and a fourth
-- attempt made that Monday counts. A five-day strike under § 2301.605(b) moves the
-- end to Thursday the 8th, which needs no further extension.
example :
    let as : List Attempt := [{ day := 30, miles := 1_000 }, { day := 90, miles := 4_000 },
      { day := 200, miles := 9_000 }, { day := 733, miles := 22_000 }]
    presumption { car with day24Months := 731 } as = false
      ∧ presumption (factsOn noHolidays (date 2024 1 3) car) as = true
      ∧ (factsOn noHolidays (date 2024 1 3) car).day24Months = 733
      ∧ (factsOn noHolidays (date 2024 1 3) { car with unavailableDays := 5 }).day24Months = 731
      := by decide
-- An independent shop is not a listed repairer.
example : counts car { day := 30, miles := 1_000, repairer := .other } = false := by decide
-- $40,000 paid, $3,500 for use, $500 of other allowances: $36,000 or $37,000.
example : S604.a2Less { price := 40_000_00, useAllowance := 3_500_00, other := 500_00 } = 36_000_00
    ∧ S604.a2Plus { price := 40_000_00, useAllowance := 3_500_00, other := 500_00 } = 37_000_00 := by
  decide
-- A $36,000 refund where the lienholder holds $30,000 of a $40,000 vehicle.
example : S604.bLienholder 36_000_00 10_000_00 30_000_00 = 27_000_00
    ∧ S604.bOwner 36_000_00 10_000_00 30_000_00 = 9_000_00 := by decide

namespace CaseLaw

/-- `aA`, `inWindow`, and every count built on them; the other reading is `aAExtended`, `inWindowExtended`. -/
def warrantyDateExtended : OpenQuestion where
  sections := [(.OC, "2301.605")]
  question := "Does § 2301.605(b), which extends \"a period or a number of days or miles\", also move \
    \"the date the express warranty expires\" in (a)(1)(A), (a)(2)(A) and (a)(3)(A)?"
  assumed := "No: the warranty date stays fixed (`aA`, `inWindow`); (b) moves only the 24 months, \
    the 24,000 miles and the 30 days."

/-- `aB`, and so `inWindow`, `counts`, `attemptsCounted`, `daysCounted`. -/
def windowBoundaries : OpenQuestion where
  sections := [(.OC, "2301.605"), (.GV, "311.014")]
  question := "Under § 2301.605(a)(1)(B)–(3)(B), is an attempt made on the last day of the 24 months, \
    or at exactly 24,000 miles, made \"before\" 24 months or 24,000 miles?"
  assumed := "An attempt on the last day of the 24 months (day 730, or 731 across a February 29, \
    or later under `factsOn`) is in time, because Gov't Code § 311.014(c) places that day inside \
    the period; an attempt at exactly 24,000 miles is not (`aB`)."

/-- `factsOn`, and so every count made on its result. -/
def windowEndingOnAWeekend : OpenQuestion where
  sections := [(.OC, "2301.605"), (.OC, "1.002"), (.GV, "311.014")]
  question := "When the last day of the 24 months of § 2301.605(a)(1)(B)–(3)(B) is a Saturday, \
    Sunday or legal holiday, does Gov't Code § 311.014(b) extend the time for repair attempts to \
    the next day that is not one?"
  assumed := "Yes (`factsOn`): the 24 months are a \"period\" within § 311.014(b). The case law \
    has not been searched for this."

/-- `attemptsCounted`, `a1`, `a2`, `daysCounted`; the other reading is `a1Every`. -/
def lateAttempts : OpenQuestion where
  sections := [(.OC, "2301.605")]
  question := "When § 2301.605(a) says \"the attempts were made before\" the earlier of (A) or (B), \
    does an attempt made after that time defeat the presumption, or is it only left out of the count?"
  assumed := "It is only left out of the count (`attemptsCounted`, `daysCounted`); the other reading \
    is `a1Every`."

/-- `daysCounted`, `a3`, `a3_one_visit_suffices`, `a3_counts_days_for_other_nonconformities`. -/
def thirtyDaysWhichVisits : OpenQuestion where
  sections := [(.OC, "2301.605")]
  question := "Which days out of service count toward the \"cumulative total of 30 or more days\" \
    of § 2301.605(a)(3): must they be for the same nonconformity, by a listed repairer, and are days \
    of a visit begun in time but ending after the window counted?"
  assumed := "Every day of each visit that is an attempt to conform the vehicle to an applicable \
    express warranty (the lead-in of (a)) and was begun within (A) and (B), whatever the \
    nonconformity or repairer, less the loaner days of (c) (`daysCounted`)."

/-- `a3`, `bDays`, `b_cuts_both_ways`. -/
def thirtyDaysExtendedByB : OpenQuestion where
  sections := [(.OC, "2301.605")]
  question := "Does § 2301.605(b), extending \"a number of days ... described by Subsection (a)\", \
    raise the 30-day bar of (a)(3) by the days repair services were unavailable, or instead leave \
    those days out of the count of days out of service?"
  assumed := "It raises the 30-day bar by the unavailable days (`a3` uses `bDays f 30`)."

theorem warrantyDateExtended_settled : Settled warrantyDateExtended := sorry
theorem windowBoundaries_settled : Settled windowBoundaries := sorry
theorem windowEndingOnAWeekend_settled : Settled windowEndingOnAWeekend := sorry
theorem lateAttempts_settled : Settled lateAttempts := sorry
theorem thirtyDaysWhichVisits_settled : Settled thirtyDaysWhichVisits := sorry
theorem thirtyDaysExtendedByB_settled : Settled thirtyDaysExtendedByB := sorry

end CaseLaw

end TxLaw.Rules.OC.LemonLawPresumption
