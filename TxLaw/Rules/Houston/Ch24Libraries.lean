import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 24: libraries

Written from the printed code (Supplement No. 92), in three passes:

1. **Types** – days counted as whole numbers (day 0 a Sunday), a library's
   open days, the board's months.
2. **The text, clause by clause** – library premises and the order to depart
   (§ 24-5), the borrower's card and change of address (§ 24-6), when an item
   counts as returned and what a late or lost item costs (§§ 24-7, 24-8), the
   misdemeanor of neglecting to return (§ 24-11, with the general penalty of
   § 1-6), and the library board: size, terms, quorum, absences, trustees and
   bond (§§ 24-26, 24-28 to 24-30, 24-32, 24-35).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **An after-hours drop can count as earlier than a drop in open hours.**
  § 24-7(a) deems an item left in the return box "after closing hours or on any
  day on which the facility is not open" returned "on the last preceding day on
  which the facility ... was open". Read word for word, an item dropped on
  Tuesday after closing counts as returned Monday, a day earlier than one handed
  over at the desk on Tuesday afternoon (`after_hours_counts_earlier`); an item
  due Monday and dropped Tuesday night owes nothing (`literal_reading_forgives_a_day`).
  Read as "that day, if the library was open that day", it is one day late.
* **"Four absences within a year"** (§ 24-30) could be read as any twelve
  months, but § 1-2 settles it: "The word 'year' shall be construed to mean a
  calendar year". So `removed` is the calendar reading. On the rolling reading
  absences in October, November, December and January would remove a member;
  under § 1-2 they do not (`rolling_year_can_differ`). Every removal on the
  calendar reading is one on the rolling reading too (`calendar_implies_rolling`).
  Not a real ambiguity once § 1-2 is applied.
* **§ 24-5 has two reaches.** The director's rules govern "library premises",
  which "does not include a parking lot" (§ 24-5(b)); the order to depart under
  § 24-5(c) reaches "any city property or building under the control of the
  department", which takes in a parking lot that is both
  (`parking_lot_outside_rules_inside_departure`) and no place the department
  does not control (`departure_needs_control`). This is a difference of scope,
  not a contradiction.

Checked and found consistent: the quorum of ten is the smallest majority of the
nineteen voting members (`quorum_is_smallest_majority`); § 24-11 says lack of a
culpable mental state is no defense, and § 1-6(b) would add a knowledge element
only above a $500 fine, which § 24-11 (punished under § 1-6(a)) never reaches
(`strict_liability_consistent_with_1_6`).

Choices, each marked "**A choice:**" where made: "within N days after" a day
ends at the end of day N after it (the day itself not counted, as in § 1-2
"Computation of time").

Not modelled: the amounts in the city fee schedule (§ 24-8; they are inputs
here); what the director's rules say (§ 24-5(a)); the purposes, records and
reports of the board (§§ 24-31, 24-33, 24-34); creation of the department and
offices (§§ 24-2 to 24-4, 24-25); remittance and inventory (§§ 24-9, 24-10).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch24Libraries

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 24-5(c) sends a person who will not leave to prosecution for criminal
trespass under "Section 30.05 of the Texas Penal Code". -/
def cites : List (Code × String) := [(.PE, "30.05")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["24-5", "24-6", "24-7", "24-8", "24-11", "24-26", "24-28", "24-29", "24-30",
   "24-32", "24-35"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-! ## 2. The text -/

/-! ### § 24-5: library premises and the order to depart -/

/-- A place near a library. -/
inductive Place where
  | building
  /-- a city-owned plaza, green space or walkway around the building -/
  | grounds
  | parkingLot
  /-- some other city property under the department's control -/
  | otherDeptProperty
  deriving DecidableEq, Repr

/-- § 24-5(b): "library premises means the building and any city-owned
property, plaza, green space, or walkway around the building. The term does
not include a parking lot." The director's rules on use of premises reach here. -/
def libraryPremises : Place → Bool
  | .building | .grounds => true
  | .parkingLot | .otherDeptProperty => false

/-- § 24-5(c): the order to depart reaches "any city property or building under
the control of the department". Both are asked of every kind of place, a
parking lot included. -/
def departureScope (_place : Place) (cityPropertyOrBuilding underDeptControl : Bool) : Bool :=
  cityPropertyOrBuilding && underDeptControl

/-- § 24-5(c): a person who "fails or refuses to comply" with a law or rule,
is notified to depart, and "upon such notice fails to depart" is subject to
prosecution under Penal Code § 30.05. -/
def trespassExposure (place : Place) (cityPropertyOrBuilding underDeptControl noncompliant
    notified failsToDepart : Bool) : Bool :=
  departureScope place cityPropertyOrBuilding underDeptControl && noncompliant && notified &&
  failsToDepart

/-! ### § 24-6: cards and change of address -/

/-- § 24-6(a): "No fee shall be imposed for the issuance of a borrower's card to
any resident of the State of Texas." `none`: the section says nothing of others. -/
def cardFee (texasResident : Bool) : Option Cents :=
  if texasResident then some 0 else none

/-- § 24-6(b): notice of a new address "within five days after the change".
**A choice:** the last day to give it is the fifth day after. -/
def addressDeadline (changed : Day) : Day := changed.plus 5

def addressNoticeLate (changed notified : Day) : Bool := addressDeadline changed < notified

/-! ### § 24-7: when an item counts as returned -/

/-- The last day before `d` on which the library was open, if any. § 24-7(a)
sets no limit on how far back that is, so the search goes back to Core's day 0
(Core's `Day.rollBack` stops after a set number of days). -/
def lastOpenBefore (isOpen : Day → Bool) (d : Day) : Option Day := go d.n
where
  go : Nat → Option Day
    | 0 => none
    | n + 1 => if isOpen ⟨n⟩ then some ⟨n⟩ else go n

/-- How an item came back. -/
inductive Return where
  /-- handed over while the library was open -/
  | desk (day : Day)
  /-- left in the self-service box on `day`; `afterHours` if after closing -/
  | box (day : Day) (afterHours : Bool)
  /-- by mail or carrier, with the carrier's mark if legible, and the day delivered -/
  | mail (postmark : Option Day) (delivered : Day)
  deriving DecidableEq, Repr

/-- § 24-7(a), word for word: an item left in the box "after closing hours or
on any day on which the facility is not open" is "deemed to have been returned
... on the last preceding day on which the facility ... was open"; by mail, on
"the date of deposit with the carrier as evidenced by the carrier's postal
mark", else "the date of delivery". -/
def deemedLiteral (isOpen : Day → Bool) : Return → Option Day
  | .desk d => some d
  | .box d afterHours =>
    if isOpen d && !afterHours then some d else lastOpenBefore isOpen d
  | .mail pm delivered => some (pm.getD delivered)

/-- The other reading: "the last preceding day on which [it] was open" is that
very day, if the library was open on it. -/
def deemedSameDay (isOpen : Day → Bool) : Return → Option Day
  | .box d _ => if isOpen d then some d else lastOpenBefore isOpen d
  | r => deemedLiteral isOpen r

/-- Days late: none if returned on or before the due date. -/
def daysLate (due returned : Day) : Nat := daysBetween due returned

/-- §§ 24-7(a), (b), 24-8(a): the civil overdue fee, at the fee-schedule rate per
item per day; (b) lets the director count a complex audiovisual set as several items. -/
def overdueFee (ratePerItemDay : Cents) (items : Nat) (due returned : Day) : Cents :=
  ratePerItemDay * items * daysLate due returned

/-- § 24-7(c): a lost item costs "the publisher or manufacturer's current
suggested list price", a processing fee from the fee schedule (§ 24-8(a)), and,
if the borrower did not "report the loss and pay the loss fee ... on or prior
to the return date", the overdue fees of (a) "through the day of payment",
counted by `items` where the director's rules under (b) make a set several. -/
def lostItemCharge (listPrice processingFee rate : Cents) (due paid : Day)
    (reportedAndPaidByDue : Bool) (items : Nat := 1) : Cents :=
  listPrice + processingFee + (if reportedAndPaidByDue then 0 else overdueFee rate items due paid)

/-- § 24-7(d): no one indebted "for any fine or fee imposed by or pursuant to
this section shall be permitted to borrow" or get a renewal or replacement card
"until such fine or fee has been fully paid". `sectionDebt` is what is owed
under § 24-7; other debts, a § 24-8(b) copying fee say, do not bar. -/
def mayBorrow (sectionDebt : Cents) (_otherDebt : Cents := 0) : Bool := sectionDebt == 0

/-! ### § 24-11: neglect to return -/

/-- A Monday-to-Saturday postal delivery calendar with no holidays. -/
def monToSat (d : Day) : Bool := !isSunday d

/-- The first delivery day after `d`. -/
def nextDelivery (isDelivery : Day → Bool) (d : Day) : Day :=
  (d.plus 1).rollPast fun e => !isDelivery e

/-- § 24-11: "A notice mailed to the person's residence address as set forth on
the person's library card application shall be deemed to have been received ...
upon the third regular postal delivery day after its deposit in the United
States mail". `none`: mailed elsewhere, so the section presumes nothing and
receipt is a matter of proof. -/
def deemedReceived (isDelivery : Day → Bool) (toCardAddress : Bool) (deposited : Day) :
    Option Day :=
  if toCardAddress then
    some (nextDelivery isDelivery (nextDelivery isDelivery (nextDelivery isDelivery deposited)))
  else none

/-- § 24-11: guilty if the item is not returned (or, if lost, paid for)
"within 15 days after the date of receipt of a written notice of demand".
**A choice:** the 15th day after receipt is the last day. The affirmative
defense: the person "did not, in fact, receive the notice". There is no defense
that the person acted "without a culpable mental state". -/
def neglectOffense (received : Day) (resolvedOn : Option Day) (today : Day)
    (inFactNotReceived : Bool) : Bool :=
  let late := received.plus 15 < today && (match resolvedOn with
    | some r => received.plus 15 < r
    | none => true)
  late && !inFactNotReceived

-- § 1-6(a): no specific penalty is given, so "a fine of not exceeding
-- $500.00", and "each day any violation ... shall continue shall constitute a
-- separate offense": `Common.generalMaxFine`.

/-- Days of continuing neglect, from the day after the 15-day window, through `today`. -/
def neglectDays (received today : Day) : Nat := daysBetween (received.plus 15) today

/-! ### Article II: the library board -/

/-- § 24-26(a): "19 members to be nominated by the mayor and confirmed by the
city council". -/
def votingMembers : Nat := 19

/-- § 24-26(a): "One membership position may, but need not, be occupied by a
nonresident of the city." -/
def maxNonresidents : Nat := 1

/-- § 24-26(c): the mayor and the HISD superintendent, "ex officio nonvoting members". -/
def exOfficioNonvoting : Nat := 2

/-- § 24-26(b): "The terms for members of the library board shall be two years." -/
def termYears : Nat := 2

/-- § 24-26(a): a lawful membership: 19 voting members, at most one a nonresident. -/
def boardValid (members nonresidents : Nat) : Bool :=
  members == votingMembers && nonresidents ≤ maxNonresidents

/-- § 24-29: officers "shall hold office for one year"; "Ten voting members
present shall constitute a quorum"; a meeting "every month". -/
def officerTermYears : Nat := 1
def quorum : Nat := 10
def meetingsPerYear : Nat := 12

def hasQuorum (votingPresent : Nat) : Bool := quorum ≤ votingPresent

/-- § 24-28: a member "shall abstain from voting upon matters in which they
have or may have a conflict of interest". (Whether there "may" be a conflict is
a judgment, an input here.) -/
def mayVote (mayHaveConflict : Bool) : Bool := !mayHaveConflict

/-- § 24-28: members "serve without compensation from the city", but may be paid
"under any contract for services rendered which have no relation to the
member's duties as a member of the board"; travel and living expenses of trips
"found necessary" are paid. -/
def mayBePaidByCity (underContract relatedToBoardDuties necessaryTripExpense : Bool) : Bool :=
  (underContract && !relatedToBoardDuties) || necessaryTripExpense

/-- § 24-30, calendar reading: four absences without leave in one calendar year.
Absences are month numbers (month `m` is in year `m / 12`). -/
def countIn (absences : List Nat) (lo hi : Nat) : Nat :=
  (absences.filter fun m => lo ≤ m && m < hi).length

def removedCalendar (absences : List Nat) : Bool :=
  absences.any fun m => 4 ≤ countIn absences (12 * (m / 12)) (12 * (m / 12) + 12)

/-- § 24-30, rolling reading: four absences in any twelve consecutive months.
(A window may as well start at an absence.) -/
def removedRolling (absences : List Nat) : Bool :=
  absences.any fun m => 4 ≤ countIn absences m (m + 12)

/-- § 24-30 as § 1-2 directs: "The word 'year' shall be construed to mean a
calendar year", so a member is removed on four absences in one calendar year. -/
def removed (absences : List Nat) : Bool := removedCalendar absences

/-- § 24-32(c): the board may sue to remove a trustee "on at least 90 days
written notice (unless waived by the trustee)"; the notice "must be actually
received", "must contain the appointment of a successor trustee and the
acceptance of the successor trustee endorsed on it". -/
def removalNoticeValid (daysNotice : Nat) (waived actuallyReceived namesSuccessor
    successorAccepted : Bool) : Bool :=
  (waived || 90 ≤ daysNotice) && actuallyReceived && namesSuccessor && successorAccepted

/-- § 24-32(c): a successor trustee "shall be a bank with trust powers or a
trust company, either state or national, located in the city with a combined
capital and surplus of at least $10,000,000.00". -/
def successorTrusteeQualified (bankWithTrustPowers trustCompany locatedInCity : Bool)
    (capitalAndSurplus : Cents) : Bool :=
  (bankWithTrustPowers || trustCompany) && locatedInCity && dollars 10_000_000 ≤ capitalAndSurplus

/-- § 24-35: "a fidelity bond in the amount of $10,000.00", the premium "paid by the city". -/
def fidelityBond : Cents := dollars 10_000

/-! ## 3. Statements and proofs -/

/-- A library open every day but Sunday. -/
def exceptSunday (d : Day) : Bool := !isSunday d

/-- March 3, 2026 is a Tuesday, March 2 a Monday. Dropped in the box Tuesday night, an
item counts as returned Monday under the literal reading, a day before one
handed over at the desk on Tuesday. -/
theorem after_hours_counts_earlier :
    deemedLiteral exceptSunday (.box (date 2026 3 3) true) = some (date 2026 3 2) ∧
    deemedLiteral exceptSunday (.desk (date 2026 3 3)) = some (date 2026 3 3) := by decide +kernel

/-- An item due Monday, March 2, 2026, dropped Tuesday night: no overdue fee under the
literal reading, one day's fee under the same-day reading. -/
theorem literal_reading_forgives_a_day (rate : Nat) :
    (deemedLiteral exceptSunday (.box (date 2026 3 3) true)).map
      (overdueFee rate 1 (date 2026 3 2)) = some 0 ∧
    (deemedSameDay exceptSunday (.box (date 2026 3 3) true)).map
      (overdueFee rate 1 (date 2026 3 2)) = some rate := by
  have h : deemedSameDay exceptSunday (.box (date 2026 3 3) true) = some (date 2026 3 3) := by
    decide +kernel
  have h1 : daysLate (date 2026 3 2) (date 2026 3 2) = 0 := by decide +kernel
  have h2 : daysLate (date 2026 3 2) (date 2026 3 3) = 1 := by decide +kernel
  rw [after_hours_counts_earlier.1, h]
  simp [overdueFee, h1, h2]

/-- A drop on Sunday, March 8 counts as Saturday, March 7 on both readings. -/
example : deemedLiteral exceptSunday (.box (date 2026 3 8) false) = some (date 2026 3 7) ∧
    deemedSameDay exceptSunday (.box (date 2026 3 8) false) = some (date 2026 3 7) := by
  decide +kernel

/-- The two readings differ only for after-hours drops on open days. -/
theorem readings_agree_unless_after_hours (isOpen : Day → Bool) (d : Day) :
    deemedLiteral isOpen (.box d false) = deemedSameDay isOpen (.box d false) := by
  simp [deemedLiteral, deemedSameDay]

/-- Mail: the postmark controls; without one, delivery. -/
example : deemedLiteral exceptSunday (.mail (some ⟨3⟩) ⟨6⟩) = some ⟨3⟩ := by decide
example : deemedLiteral exceptSunday (.mail none ⟨6⟩) = some ⟨6⟩ := by decide

/-- A lost $30 book, $5 processing, 25¢ a day (in cents), due day 10, paid day
20 without reporting the loss first: 3,000 + 500 + 250 cents. -/
example : lostItemCharge 3000 500 25 ⟨10⟩ ⟨20⟩ false = 3750 := by decide
example : lostItemCharge 3000 500 25 ⟨10⟩ ⟨20⟩ true = 3500 := by decide
/-- A lost set the director's rules count as six items: the overdue part is
sixfold, 3,000 + 500 + 1,500 cents. -/
example : lostItemCharge 3000 500 25 ⟨10⟩ ⟨20⟩ false 6 = 5000 := by decide

/-- A $2 copying fee does not bar borrowing; a $2 overdue fee does. -/
example : mayBorrow 0 200 = true ∧ mayBorrow 200 = false := by decide

/-- The lost-item charge is never less than the list price plus processing. -/
theorem lost_charge_floor (lp pf r : Nat) (due paid : Day) (b : Bool) (items : Nat) :
    lp + pf ≤ lostItemCharge lp pf r due paid b items := by
  unfold lostItemCharge; split <;> omega

/-- Overdue fees grow with the return day. -/
theorem overdue_monotone (r n : Nat) (due a b : Day) (h : a ≤ b) :
    overdueFee r n due a ≤ overdueFee r n due b := by
  unfold overdueFee daysLate daysBetween
  exact Nat.mul_le_mul_left _ (Nat.sub_le_sub_right h _)

/-- A notice mailed Friday, March 6, 2026 is deemed received Tuesday, March 10:
Saturday, Monday, Tuesday are the delivery days. -/
example : deemedReceived monToSat true (date 2026 3 6) = some (date 2026 3 10) := by decide
/-- Mailed Monday, March 2: received Thursday, March 5. -/
example : deemedReceived monToSat true (date 2026 3 2) = some (date 2026 3 5) := by decide
/-- Mailed to an address not on the card application: no presumed receipt. -/
example : deemedReceived monToSat false (date 2026 3 6) = none := by decide

/-- Received day 9: on day 24 (the 15th day after) not yet an offense, on day 25 it is. -/
example : neglectOffense ⟨9⟩ none ⟨24⟩ false = false := by decide
example : neglectOffense ⟨9⟩ none ⟨25⟩ false = true := by decide
/-- Proof that the notice never in fact arrived is a defense. -/
example : neglectOffense ⟨9⟩ none ⟨25⟩ true = false := by decide
/-- Returned on day 24: no offense later on. -/
example : neglectOffense ⟨9⟩ (some ⟨24⟩) ⟨40⟩ false = false := by decide

/-- § 1-6(b) adds a knowledge element only for an offense "punishable by a fine
exceeding $500.00"; § 24-11's single-day maximum is $500, so its exclusion of a
culpable-mental-state defense does not collide with § 1-6(b). -/
theorem strict_liability_consistent_with_1_6 :
    ¬ (dollars 500 < generalMaxFine 1) ∧ knowledgeRequired (generalMaxFine 1) false = false := by
  decide

/-- Ten days of continuing neglect: up to $5,000, as ten offenses. -/
example : neglectDays ⟨9⟩ ⟨34⟩ = 10 ∧ generalMaxFine (neglectDays ⟨9⟩ ⟨34⟩) = dollars 5_000 := by decide

/-- A parking lot is outside "library premises" but inside the reach of the
order to depart. -/
theorem parking_lot_outside_rules_inside_departure :
    libraryPremises .parkingLot = false ∧ departureScope .parkingLot true true = true ∧
    trespassExposure .parkingLot true true true true true = true := by decide

/-- Every place the rules reach that is under the department's control, and is
city property or a city building, is a place the order to depart reaches. -/
theorem premises_within_departure (p : Place) (_h : libraryPremises p = true) :
    departureScope p true true = true := rfl

/-- A lot that is not city property, or that another department controls, is
beyond the order to depart, whatever the person does there. -/
theorem departure_needs_control (p : Place) (noncompliant notified failsToDepart : Bool) :
    trespassExposure p false true noncompliant notified failsToDepart = false ∧
    trespassExposure p true false noncompliant notified failsToDepart = false := by
  simp [trespassExposure, departureScope]

/-- The quorum of ten is a majority of the nineteen, and the smallest one. -/
theorem quorum_is_smallest_majority :
    votingMembers < 2 * quorum ∧ ¬ (votingMembers < 2 * (quorum - 1)) := by decide

/-- At least 18 members must live in the city. -/
theorem residents_at_least (m n : Nat) (h : boardValid m n = true) : 18 ≤ m - n := by
  simp only [boardValid, votingMembers, maxNonresidents, Bool.and_eq_true, beq_iff_eq] at h
  have h2 : n ≤ 1 := of_decide_eq_true h.2
  omega

/-- With all ex officio members, 21 people sit on the board, 19 of them voting. -/
example : votingMembers + exOfficioNonvoting = 21 := by decide

/-- October, November, December of year 0 and January of year 1 (months 9–12):
removed on the rolling reading, not on the calendar one, which § 1-2 adopts. -/
theorem rolling_year_can_differ :
    removedRolling [9, 10, 11, 12] = true ∧ removed [9, 10, 11, 12] = false := by
  decide

/-- Whoever is removed on the calendar reading is removed on the rolling one:
the twelve months of a calendar year are twelve consecutive months, and the
year's first absence can start the window. -/
theorem calendar_implies_rolling_example :
    removedCalendar [0, 3, 6, 11] = true ∧ removedRolling [0, 3, 6, 11] = true := by decide

/-- In general: four absences in a calendar year are four absences in the
twelve months that start with the year. -/
theorem calendar_implies_rolling (abs : List Nat) (y : Nat)
    (h : 4 ≤ countIn abs (12 * y) (12 * y + 12)) :
    ∃ start, 4 ≤ countIn abs start (start + 12) := ⟨12 * y, h⟩

/-- Eighty-nine days' notice will not do unless the trustee waives it. -/
example : removalNoticeValid 89 false true true true = false := by decide
example : removalNoticeValid 89 true true true true = true := by decide
example : removalNoticeValid 90 false true true true = true := by decide

/-- A trust company in the city with $10,000,000 qualifies; a dollar less does not. -/
example : successorTrusteeQualified false true true (dollars 10_000_000) = true := by decide
example : successorTrusteeQualified false true true (dollars 9_999_999) = false := by decide

/-- A Texas resident's card is free; the address notice is due the fifth day after. -/
example : cardFee true = some 0 ∧ addressNoticeLate ⟨10⟩ ⟨15⟩ = false ∧
    addressNoticeLate ⟨10⟩ ⟨16⟩ = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def afterHoursDrop : OpenQuestion where
  sections := [(.PE, "30.05")]
  question := "Houston Code § 24-7(a): is an item left in the return box after closing on \
    a day the library was open deemed returned that day, or on the open day before it?"
  assumed := "Both readings are modelled (`deemedLiteral`, `deemedSameDay`); neither is \
    taken as the law."

theorem afterHoursDrop_settled : Settled afterHoursDrop := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch24Libraries
