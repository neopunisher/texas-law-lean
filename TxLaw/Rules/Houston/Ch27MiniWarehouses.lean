import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 27: mini-warehouses

Written from the printed code (Supplement No. 92; Chapter 27 as amended through
Ord. No. 2011-1168), in three passes:

1. **Types** – a storage unit, a facility, a rental record, calendar days.
2. **The text, clause by clause** – the § 27-1 definition, the per-location
   license and co-licensees (§ 27-2), the appeal of a rejected application
   (§ 27-3), the pro-rated annual fee (§ 27-4), the rental record and its
   retention (§ 27-5), grounds and deadlines for revocation (§ 27-6), and the
   § 1-6 general penalty, since Chapter 27 sets none of its own.
3. **Statements and proofs.**

Deadlines are counted with § 1-2's rule for the computation of time: the first
day is not counted, the last is, and a last day falling on a Sunday or a legal
holiday on which city offices are closed runs to the next day that is neither.

What the text leaves open, each stated as a theorem:

* **The revocation appeal can close before the licensee hears of it.**
  § 27-6(e) lets the decision be sent "in no event more than 30 days" after the
  hearing; § 27-6(f) gives the licensee 14 days "after the revocation" to
  appeal, and makes the decision final on failure to appeal. If the revocation
  is the determination at the hearing, a decision mailed on day 15 or later
  arrives after the window has closed (`appeal_can_close_before_notice`). Read
  as running from the written decision, the window always opens on notice
  (`notice_reading_closes_it`). Compare § 27-3(c), which runs its 30 days "from
  the date of mailing".
* **Which units must be small.** § 27-1 covers a facility "containing multiple
  storage units or rooms which do not exceed 40 feet in length and 20 feet in
  width". Read as requiring at least two such units, a facility with large
  units as well is still a mini-warehouse; read as requiring every unit to be
  that small, one large unit takes the whole facility out of the chapter
  (`one_big_unit_splits_readings`).
* **A pro-rated fee need not be whole cents.** § 27-4 charges "pro rata for
  the balance of the year", counting any part of a month as a month, but says
  nothing of rounding: seven twelfths of an annual fee of $100 is $58.33⅓
  (`pro_rata_can_split_a_cent`). As the text plainly intends by counting "any
  portion of a month" as a month, a license granted on 2 January pays the
  whole year (`january_pays_full_year`) and one granted 31 December pays a
  month for one day (`december_pays_a_month`); these are consequences, not
  defects.

Choices, each marked "**A choice:**" where made.

Not modelled: the application's contents and oath (§ 27-3(a)), the director's
investigation and the conduct of hearings (§ 27-6(a)–(d), (g)), what "just
cause" is; the annual fee amount, which is in the city fee schedule, is a
parameter. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch27MiniWarehouses

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The Penal Code offenses § 27-6(a) names as grounds for revocation, and the
state authority for enforcing ordinances by fine (§ 1-6). -/
def cites : List (Code × String) := [(.PE, "37.09"), (.PE, "37.10"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String := ["27-1", "27-2", "27-3", "27-4", "27-5", "27-6"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- A storage unit or room, in feet. -/
structure Unit' where
  sideA : Nat
  sideB : Nat
  deriving DecidableEq, Repr

/-- A storage facility. -/
structure Facility where
  units : List Unit'
  /-- "available to the general public for rental" -/
  publicRental : Bool
  /-- "the tenant or lessee has sole control over the property that is stored" -/
  tenantSoleControl : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-! ### § 27-1: definition -/

/-- § 27-1: a unit that does "not exceed 40 feet in length and 20 feet in
width". **A choice:** the length is the longer side. -/
def Unit'.small (u : Unit') : Bool :=
  max u.sideA u.sideB ≤ 40 && min u.sideA u.sideB ≤ 20

/-- § 27-1, read as: the facility contains at least two units within the size
limit (others may be larger). -/
def miniWarehouseSome (f : Facility) : Bool :=
  2 ≤ (f.units.filter Unit'.small).length && f.publicRental && f.tenantSoleControl

/-- § 27-1, read as: the facility has multiple units and every one is within the
size limit. -/
def miniWarehouseAll (f : Facility) : Bool :=
  2 ≤ f.units.length && f.units.all Unit'.small && f.publicRental && f.tenantSoleControl

/-! ### § 27-2: license -/

/-- § 27-2: "No person shall own or operate a mini-warehouse without a license";
"a license for each separate location". A violation at one location. -/
def unlicensed (ownsOrOperates licensedHere : Bool) : Bool := ownsOrOperates && !licensedHere

/-- § 27-2: "In the event the operator of any location is not the owner of such
location, both the owner and operator shall be co-licensees". The number of
licensees at a location. -/
def licensees (operatorIsOwner : Bool) : Nat := if operatorIsOwner then 1 else 2

/-- § 27-2: licenses needed for `n` locations, one each. -/
def licensesNeeded (locations : Nat) : Nat := locations

-- § 1-6(a): Chapter 27 provides no specific penalty, so "a fine of not
-- exceeding $500.00", and "Each day any violation ... shall continue shall
-- constitute a separate offense": `Common.generalMaxFine`.

/-! ### § 1-2: computation of time -/

/-- § 1-2 "Computation of time": `n` days from day `start`, not counting
`start`, counting the last; if the last day "is a Sunday or a legal holiday on
which city offices are closed ... the period runs until the end of the next day
which is neither". Common's `periodEnd`, with the closed holidays as a list. -/
def deadline (holidays : List Day) (start : Day) (n : Nat) : Day :=
  periodEnd holidays.contains start n

/-! ### § 27-3: appeal of a rejected application -/

/-- § 27-3(c): "The applicant shall have 30 days from the date of mailing
thereof to appeal the rejection". -/
def rejectionAppealDays : Nat := 30

/-- § 27-3(c): the appeal is timely if filed by the deadline. -/
def rejectionAppealTimely (holidays : List Day) (mailed filed : Day) : Bool :=
  decide (filed ≤ deadline holidays mailed rejectionAppealDays)

/-- § 27-3(c): "The city council shall give written notice of its action within
ten days of its decision". -/
def councilNoticeDays : Nat := 10

/-! ### § 27-4: fee -/

/-- § 27-4: "each such license will expire on December 31st of each year" and
"If a permit is granted subsequent to January first, the fee shall be paid pro
rata for the balance of the year, and any portion of a month shall be considered
as an entire month". Months charged for a license granted in month `m`
(1–12): that month and every later one. -/
def monthsCharged (m : Nat) : Nat := 13 - m

/-- § 27-4: the fee, in hundredths of a cent so no rounding is assumed, for an
annual fee of `annual` cents and a license granted in month `m`. -/
def feeHundredths (annual : Cents) (m : Nat) : Nat := annual * 100 * monthsCharged m / 12

/-! ### § 27-5: records -/

/-- § 27-5: a rental record "listing the date, the number of the unit rented,
the name and address of the lessee, and the lessee's driver's license number".
-/
structure RentalRecord where
  date : Bool
  unitNumber : Bool
  nameAndAddress : Bool
  driversLicense : Bool
  /-- "written legibly in ink" -/
  inInk : Bool
  /-- "shall be kept neat and clean" -/
  neatAndClean : Bool
  /-- "cause to be kept at his place of business" -/
  atPlaceOfBusiness : Bool
  deriving DecidableEq, Repr

/-- § 27-5: the record is kept "as provided": the four listings, in ink, neat
and clean, at the place of business. -/
def RentalRecord.complete (r : RentalRecord) : Bool :=
  r.date && r.unitNumber && r.nameAndAddress && r.driversLicense && r.inInk &&
  r.neatAndClean && r.atPlaceOfBusiness

/-- § 27-5: "All records ... shall be retained for three years". The last day a
record of a transaction on `(y, m, d)` must still be kept. **A choice:** three
years is the same calendar date three years on (29 February rolls to 1 March). -/
def retainUntil (y m d : Nat) : Day := date (y + 3) m d

/-- § 27-5: "It shall be unlawful ... to fail to keep or display the records".
A violation: the record is not kept as provided (`RentalRecord.complete`),
discarded on or before the last day it must be kept (`retainUntil`), or not
shown to the police or the director during business hours. -/
def recordViolation (r : RentalRecord) (txn : Nat × Nat × Nat) (discarded : Option Day)
    (refusedInspection : Bool) : Bool :=
  !r.complete ||
  (match discarded with
   | some x => decide (x ≤ retainUntil txn.1 txn.2.1 txn.2.2)
   | none => false) ||
  refusedInspection

/-! ### § 27-6: revocation -/

/-- § 27-6(a): the grounds a verified complaint may allege. All but falsifying
the application must have happened "since the license was granted". -/
inductive Ground where
  | violatedChapter
  | theftOffense
  /-- Penal Code § 37.09 or § 37.10 -/
  | tamperingOffense
  | falsifiedApplication
  deriving DecidableEq, Repr

/-- § 27-6(a): the ground is one the director must investigate. **A choice:**
"since the license was granted" is read to govern every violation ground,
including the Penal Code §§ 37.09 and 37.10 ground, which the text introduces
with its own "or violated"; only falsifying the original application can
predate the grant. -/
def groundValid (g : Ground) (sinceGrant : Bool) : Bool :=
  match g with
  | .falsifiedApplication => true
  | _ => sinceGrant

/-- § 27-6(e): the written decision is sent "in no event more than 30 days"
after the hearing ends. -/
def decisionSentDays : Nat := 30

/-- § 27-6(f): the licensee may appeal "by notifying the city secretary in
writing within 14 days after the revocation". -/
def revocationAppealDays : Nat := 14

/-- § 27-6(e), (f), read with the revocation on the day the director decides
(the hearing's end): the last day to appeal. -/
def appealDeadlineFromDecision (holidays : List Day) (hearingEnd : Day) : Day :=
  deadline holidays hearingEnd revocationAppealDays

/-- The same, read with the revocation on the day the written decision is sent. -/
def appealDeadlineFromNotice (holidays : List Day) (sent : Day) : Day :=
  deadline holidays sent revocationAppealDays

/-- § 27-6(e): the decision was sent in time: "as soon after the conclusion of
the hearing as practicable but in no event more than 30 days". Whether it went
as soon as practicable is a finding the text leaves undefined. -/
def decisionTimely (hearingEnd sent : Day) (asSoonAsPracticable : Bool) : Bool :=
  asSoonAsPracticable && decide (hearingEnd ≤ sent ∧ sent.n ≤ hearingEnd.n + decisionSentDays)

/-! ## 3. Statements and proofs -/

/-! ### Definition -/

/-- A 10×10 and a 10×20 unit and one 50×100 warehouse bay: a mini-warehouse on
the first reading, not on the second. -/
theorem one_big_unit_splits_readings :
    let f : Facility := ⟨[⟨10, 10⟩, ⟨10, 20⟩, ⟨50, 100⟩], true, true⟩
    miniWarehouseSome f = true ∧ miniWarehouseAll f = false := by decide

/-- The second reading is never wider than the first. -/
theorem all_implies_some (f : Facility) (h : miniWarehouseAll f = true) :
    miniWarehouseSome f = true := by
  simp only [miniWarehouseAll, miniWarehouseSome, Bool.and_eq_true, decide_eq_true_eq,
    List.all_eq_true] at *
  obtain ⟨⟨⟨h2, hall⟩, hp⟩, hs⟩ := h
  refine ⟨⟨?_, hp⟩, hs⟩
  rw [List.filter_eq_self.mpr hall]; exact h2

/-- 20×40 is the largest unit; 21×40, 20×41 and 30×30 are too large. -/
example : Unit'.small ⟨20, 40⟩ = true ∧ Unit'.small ⟨40, 20⟩ = true ∧
    Unit'.small ⟨21, 40⟩ = false ∧ Unit'.small ⟨20, 41⟩ = false ∧
    Unit'.small ⟨30, 30⟩ = false := by decide

/-- One storage unit, however let, is not "multiple". -/
example : miniWarehouseSome ⟨[⟨10, 10⟩], true, true⟩ = false := by decide

/-! ### License and penalty -/

/-- An owner who hires an operator: two licensees at that location. -/
example : licensees false = 2 ∧ licensees true = 1 := by decide

/-- A month without a license at one location: up to $15,000 (30 offenses). -/
example : generalMaxFine 30 = dollars 15_000 := by decide

/-! ### Computation of time -/

/-- Rejection mailed Friday 6 November 2026: thirty days on is Sunday
6 December, so the appeal runs to Monday 7 December. -/
theorem rejection_deadline_rolls_past_sunday :
    isSunday (date 2026 12 6) = true ∧
    deadline [] (date 2026 11 6) rejectionAppealDays = date 2026 12 7 := by decide

/-- With Monday a closed holiday too, it runs to Tuesday. -/
example : deadline [date 2026 12 7] (date 2026 11 6) 30 = date 2026 12 8 := by decide

/-- On these dates `deadline` agrees with `Common.periodEnd`. -/
example : deadline [date 2026 12 7] (date 2026 11 6) 30 =
    periodEnd (fun d => d == date 2026 12 7) (date 2026 11 6) 30 := by decide

example : rejectionAppealTimely [] (date 2026 11 6) (date 2026 12 7) = true := by decide
example : rejectionAppealTimely [] (date 2026 11 6) (date 2026 12 8) = false := by decide

/-! ### Fee -/

/-- The months charged run from 12 (January) to 1 (December). -/
theorem months_charged_range (m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) :
    1 ≤ monthsCharged m ∧ monthsCharged m ≤ 12 := by
  simp only [monthsCharged]; omega

/-- A pro-rated fee never exceeds the annual fee. -/
theorem pro_rata_le_annual (annual : Cents) (m : Nat) (h1 : 1 ≤ m) :
    feeHundredths annual m ≤ annual * 100 := by
  simp only [feeHundredths, monthsCharged]
  have : annual * 100 * (13 - m) ≤ annual * 100 * 12 := Nat.mul_le_mul_left _ (by omega)
  have h := Nat.div_le_div_right (c := 12) this
  rwa [Nat.mul_div_cancel _ (by decide)] at h

/-- Granted any day in January, even 2 January ("subsequent to January
first"): January counts whole, so the whole year's fee. -/
theorem january_pays_full_year (annual : Cents) : feeHundredths annual 1 = annual * 100 := by
  simp only [feeHundredths, monthsCharged, Cents] at *; omega

/-- Granted 31 December, a license that expires that night costs a month's fee. -/
theorem december_pays_a_month : feeHundredths 120_00 12 = 10_00 * 100 := by decide

/-- An annual fee of $100 granted in June: seven months, $58.33⅓ — not a
whole number of cents. -/
theorem pro_rata_can_split_a_cent :
    monthsCharged 6 = 7 ∧ feeHundredths 100_00 6 = 583333 ∧ feeHundredths 100_00 6 % 100 ≠ 0 := by
  decide

/-! ### Records -/

/-- A rental on 29 February 2024 is kept to 1 March 2027. -/
example : retainUntil 2024 2 29 = date 2027 3 1 := by decide

/-- Throwing out a 2024 record in 2026 is a violation, and still one on the last
day of the three years, 1 May 2027; the day after, not. -/
example : recordViolation ⟨true, true, true, true, true, true, true⟩ (2024, 5, 1)
    (some (date 2026 5 1)) false = true := by decide
example : recordViolation ⟨true, true, true, true, true, true, true⟩ (2024, 5, 1)
    (some (date 2027 5 1)) false = true := by decide
example : recordViolation ⟨true, true, true, true, true, true, true⟩ (2024, 5, 1)
    (some (date 2027 5 2)) false = false := by decide
/-- A record without the driver's license number violates § 27-5. -/
example : recordViolation ⟨true, true, true, false, true, true, true⟩ (2024, 5, 1) none false
    = true := by decide
/-- So does a complete ink record left filthy, or kept at the owner's home. -/
example : recordViolation ⟨true, true, true, true, true, false, true⟩ (2024, 5, 1) none false = true ∧
    recordViolation ⟨true, true, true, true, true, true, false⟩ (2024, 5, 1) none false = true := by
  decide

/-! ### Revocation -/

/-- A theft before the license was granted is not a § 27-6(a) ground; a false
application is, whenever discovered. -/
example : groundValid .theftOffense false = false ∧ groundValid .falsifiedApplication false = true := by
  decide

/-- Hearing ends Monday 2 November 2026; the director's written decision goes
out Friday 20 November, on time under § 27-6(e) if that was as soon as
practicable. Counted from the hearing, the
14-day appeal window closed Monday 16 November, four days before the decision
was sent. -/
theorem appeal_can_close_before_notice :
    let heard := date 2026 11 2
    let sent := date 2026 11 20
    decisionTimely heard sent true = true ∧
    appealDeadlineFromDecision [] heard = date 2026 11 16 ∧
    appealDeadlineFromDecision [] heard < sent := by decide

/-- In general: whenever the decision is sent 15 or more days after the
hearing ends (and no Sunday or holiday stretches the window), the window
counted from the hearing has closed. -/
theorem late_notice_misses_window (heard sent : Day) (hs : heard.n + 15 ≤ sent.n)
    (hw : isSunday (heard.plus 14) = false) :
    appealDeadlineFromDecision [] heard < sent := by
  have : appealDeadlineFromDecision [] heard = heard.plus 14 := by
    simp [appealDeadlineFromDecision, deadline, periodEnd, revocationAppealDays, rollPastSunday, hw]
  rw [this]; show heard.n + 14 < sent.n; omega

/-- Counted from the written decision, the window ends at least 14 days after it
is sent. -/
theorem notice_reading_closes_it (sent : Day) :
    sent.n + 14 ≤ (appealDeadlineFromNotice [] sent).n :=
  rollPastSunday_ge _ (sent.plus 14) 31

/-- Within 30 days is not enough: a decision that was not sent as soon as
practicable is late even on day 30. -/
example : decisionTimely (date 2026 11 2) (date 2026 12 2) false = false ∧
    decisionTimely (date 2026 11 2) (date 2026 12 2) true = true := by decide

/-- The two appeal windows in the chapter: 30 days from mailing a rejection,
14 days after a revocation. -/
example : rejectionAppealDays = 30 ∧ revocationAppealDays = 14 ∧ decisionSentDays = 30 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def revocationAppealStart : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 27-6(f): do the 14 days to appeal 'after the revocation' run \
    from the director's determination at the hearing or from the written decision, which \
    § 27-6(e) allows to be sent up to 30 days later?"
  assumed := "Both readings are modelled (`appealDeadlineFromDecision`, \
    `appealDeadlineFromNotice`); neither is taken as the law."

def whichUnitsSmall : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 27-1: must every unit of a 'mini-warehouse' be within 40 by 20 \
    feet, or is it enough that it contains multiple such units?"
  assumed := "Both readings are modelled (`miniWarehouseAll`, `miniWarehouseSome`)."

def computationOfTimeApplies : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 1-2 'Computation of time' speaks of acts done 'a certain \
    length of time before any proceedings'. Does it govern the appeal periods of \
    §§ 27-3(c) and 27-6(f), which run after an event?"
  assumed := "It does: the first day is not counted and a last day on a Sunday or closed \
    holiday rolls forward (`deadline`)."

theorem revocationAppealStart_settled : Settled revocationAppealStart := sorry
theorem whichUnitsSmall_settled : Settled whichUnitsSmall := sorry
theorem computationOfTimeApplies_settled : Settled computationOfTimeApplies := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch27MiniWarehouses
