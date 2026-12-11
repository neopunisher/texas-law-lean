import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XVIII: lodging facilities

Written from the printed code (Supplement No. 92), §§ 28-601 to 28-619, as
added by Ord. No. 2018-226: what a lodging facility is and its eighteen
exemptions, the permit, operating requirements, revocation, appeals and the
$500 daily fine.

What the text leaves open, each stated as a theorem:

* **A denial becomes final before the time to appeal it ends.** § 28-618(a)
  allows an appeal "within ten business days", but makes an unappealed
  denial "final on the eleventh day", not the eleventh *business* day as
  §§ 28-160(a) and 28-470(a) say. Ten business days always reach past the
  eleventh calendar day (`final_before_appeal_closes`).
* **Hotel and lodging facility define each other.** A lodging facility
  excludes "a hotel ... as defined in article VI"; article VI's division 2
  hotel (§ 28-211) excludes "lodging facilities as defined in section 28-601".
  Read through § 28-211, a rooming house can be called either, consistently
  (`circular_definitions`); read through § 28-201, it is a hotel.
* **§ 28-613(a)(11) refers to "item (8)"** for the owner of the real property;
  it is item (10) (as in § 28-463).
* **The heading "28-611—28-630. Reserved"** repeats § 28-611's number; read as
  §§ 28-620 to 28-630.

Not modelled: application documents (§ 28-613), rules (§ 28-604), inspection
branches (§ 28-616(a)). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28LodgingFacilities

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state definitions § 28-603 relies on. -/
def cites : List (Code × String) :=
  [(.HS, "242.003"), (.HS, "247.004"), (.TX, "156.001"), (.TX, "11.18"), (.HR, "42.002"), (.HR, "51.002")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-601", "28-603", "28-606", "28-611", "28-613", "28-614",
   "28-615", "28-617", "28-618"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: §§ 28-601, 28-603 -/

/-- § 28-601 "Lodging facility": lodging to "three or more persons who are
unrelated to the owner", not a boarding home, hotel or bed and breakfast, nor a
home "owner-occupied for at least three months of the year". § 28-603 adds
eighteen exemptions (a count here). -/
def isLodgingFacility (unrelatedLodgers : Nat) (boardingHome hotel : Bool)
    (monthsOwnerOccupied exemptions : Nat) : Bool :=
  3 ≤ unrelatedLodgers && !boardingHome && !hotel && monthsOwnerOccupied < 3 && exemptions == 0

/-- § 28-211 "Hotel" (article VI, division 2): rooms for a consideration, but
not "lodging facilities as defined in section 28-601". -/
def isHotel211 (roomsForPay lodging : Bool) : Bool := roomsForPay && !lodging

/-- A labelling of one rooming house: is it a hotel, is it a lodging facility. -/
def consistent (hotel lodging : Bool) : Bool :=
  hotel == isHotel211 true lodging && lodging == isLodgingFacility 5 false hotel 0 0

/-! ## 2. Permit and requirements: §§ 28-611 to 28-617 -/

/-- § 28-611(a): a permit; § 28-606 "a fine of $500.00", each day separate. -/
def operatingOffense (lodging permit : Bool) : Bool := lodging && !permit
def fineForDays (days : Nat) : Cents := perDay (dollars 500) days

/-- § 28-611(c), (e): ownership change "within ten business days"; renewal
"not more than 90 days prior". -/
def ownershipChangeTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def renewalTimely (daysBefore : Nat) : Bool := daysBefore ≤ 90

/-- § 28-614(c): ten business days to cure. § 28-615(b): beds six by three feet. -/
def cureTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def bedOk (lengthIn widthIn : Nat) : Bool := 72 ≤ lengthIn && 36 ≤ widthIn

/-- § 28-617(a)(1): "more than five violations ... in a one-year period". -/
-- unlike Common.plusYears, a year is a flat 365 days.
def moreThanFiveInYear (days : List Nat) : Bool := windowHas 6 365 days

/-! ## 3. Appeals: § 28-618 -/

/-- A notice mailed on weekday `dow` (Monday 0): the Monday 7 December 2026
plus `dow` days. -/
def noticeDay (dow : Nat) : Day := (date 2026 12 7).plus dow

/-- Business days among the `n` calendar days after weekday `dow` (Monday 0),
holidays aside. -/
def businessDaysIn (dow n : Nat) : Nat :=
  businessDaysBetween noHolidays (noticeDay dow) ((noticeDay dow).plus n)

example : (List.range 7).all fun d => (noticeDay d).weekday == d := by decide

/-- § 28-618(a): the appeal is timely within ten business days of the notice. -/
def appealTimely (dow calendarDays : Nat) : Bool := businessDaysIn dow calendarDays ≤ 10

/-- § 28-618(a): an unappealed denial is "final on the eleventh day". -/
def finalOnCalendarDay : Nat := 11

/-! ## 4. Statements and proofs -/

/-- Whatever weekday the notice is mailed, an appeal filed on the eleventh
calendar day is still within ten business days, so it comes after the denial
became final. -/
theorem final_before_appeal_closes : ∀ d, d < 7 → appealTimely d finalOnCalendarDay = true := by
  decide

/-- Mailed on a Monday, the ten business days end on day 14. -/
example : appealTimely 0 14 = true ∧ appealTimely 0 15 = false := by decide

/-- Read through § 28-211, both labellings are consistent: hotel and not
lodging, or lodging and not hotel. -/
theorem circular_definitions : consistent true false = true ∧ consistent false true = true ∧
    consistent true true = false ∧ consistent false false = false := by decide

/-- A house its owner lives in four months a year is outside the article. -/
example : isLodgingFacility 4 false false 4 0 = false ∧ isLodgingFacility 4 false false 2 0 = true := by
  decide

/-- Two lodgers do not make a lodging facility. -/
example : isLodgingFacility 2 false false 0 0 = false := by decide

/-- Six notices in a year allow revocation. -/
example : moreThanFiveInYear [1, 30, 60, 90, 120, 150] = true := by decide

end TxLaw.Rules.Houston.Ch28LodgingFacilities
