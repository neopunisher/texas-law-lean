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
  hotel (§ 28-211) excludes "lodging facilities as defined in section 28-601",
  so the two definitions alone let a rooming house be called either
  (`circular_definitions`). That loop decides nothing for one that takes the
  public for pay: § 28-603(11) exempts "A hotel as defined by Texas Tax Code
  Section 156.001", which names rooming houses, so the article does not reach
  it (`rooming_house_exempt`); read literally, (11) reaches nearly any building
  where the public sleeps for pay. Article VI's other hotel (§ 28-201) is narrower:
  "transient" accommodations, not "properties that are residential in
  character".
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
unrelated to the owner", but not "a boarding home", "a hotel or bed and
breakfast facility", or "a single-family residential building, condominium, or
townhouse that is owneroccupied for at least three months of the year".
§ 28-603 adds eighteen exemptions (a count here). -/
def isLodgingFacility (unrelatedLodgers : Nat)
    (boardingHome hotelOrBedAndBreakfast singleFamilyCondoOrTownhouse : Bool)
    (monthsOwnerOccupied exemptions : Nat) : Bool :=
  3 ≤ unrelatedLodgers && !boardingHome && !hotelOrBedAndBreakfast &&
    !(singleFamilyCondoOrTownhouse && 3 ≤ monthsOwnerOccupied) && exemptions == 0

/-- § 28-211 "Hotel" (article VI, division 2): rooms for a consideration, but
not "lodging facilities as defined in section 28-601". -/
def isHotel211 (roomsForPay lodging : Bool) : Bool := roomsForPay && !lodging

/-- A labelling of one rooming house with `exemptions` under § 28-603: is it a
hotel, is it a lodging facility. -/
def consistent (exemptions : Nat) (hotel lodging : Bool) : Bool :=
  hotel == isHotel211 true lodging && lodging == isLodgingFacility 5 false hotel false 0 exemptions

/-! ## 2. Permit and requirements: §§ 28-611 to 28-617 -/

/-- § 28-611(a): a permit; § 28-606 "a fine of $500.00", each day separate. -/
def operatingOffense (lodging permit : Bool) : Bool := lodging && !permit
def fineForDays (days : Nat) : Cents := perDay (dollars 500) days

/-- § 28-611(c), (e): ownership change "within ten business days"; renewal
"not more than 90 days prior". -/
def ownershipChangeTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def renewalTimely (daysBefore : Nat) : Bool := daysBefore ≤ 90

/-- § 28-614(c): ten business days to cure. -/
def cureTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 28-615(b): "a separate framed bed at least six feet long and three feet
wide equipped with supportive springs and clean supportive mattresses 24 hours
a day for each resident". `ownAllDay`: the resident's separate bed, all 24
hours. -/
def bedOk (lengthIn widthIn : Nat) (framed springs cleanMattress ownAllDay : Bool) : Bool :=
  72 ≤ lengthIn && 36 ≤ widthIn && framed && springs && cleanMattress && ownAllDay

/-- A mattress on the floor is not a framed bed, and a bed shared by shifts is
not the resident's all day. -/
example : bedOk 80 40 true true true true = true ∧ bedOk 80 40 false false true true = false ∧
    bedOk 80 40 true true true false = false := by decide

/-- § 28-617(a)(1): notice of "more than five violations ... in a one-year
period", by the days of the notices. § 1-2: a "year" is a calendar year, so the
year from 1 March 2027 takes in 29 February 2028. **A choice:** the period
starts on any notice and runs up to the same date a year later; it is not
January to December. -/
def moreThanFiveInYear (days : List Day) : Bool :=
  days.any fun s => 6 ≤ (days.filter fun d => s.n ≤ d.n && d.n < (plusYears s 1).n).length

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

/-- By §§ 28-601 and 28-211 alone, before any § 28-603 exemption, both
labellings are consistent: hotel and not lodging, or lodging and not hotel. -/
theorem circular_definitions : consistent 0 true false = true ∧ consistent 0 false true = true ∧
    consistent 0 true true = false ∧ consistent 0 false false = false := by decide

/-- A rooming house taking the public for pay has exemption (11), so it cannot
be a lodging facility. -/
theorem rooming_house_exempt : consistent 1 true false = true ∧ consistent 1 false true = false := by
  decide

/-- A house its owner lives in four months a year is outside the article; a
building of another kind is not, whoever lives there. -/
example : isLodgingFacility 4 false false true 4 0 = false ∧
    isLodgingFacility 4 false false true 2 0 = true ∧
    isLodgingFacility 8 false false false 4 0 = true := by decide

/-- Two lodgers do not make a lodging facility. -/
example : isLodgingFacility 2 false false false 0 0 = false := by decide

/-- Six notices in the year from 1 March 2027 allow revocation, the sixth on
29 February 2028 included; on 1 March 2028 it is too late. -/
example :
    let first := [date 2027 3 1, date 2027 3 2, date 2027 3 3, date 2027 3 4, date 2027 3 5]
    moreThanFiveInYear (first ++ [date 2028 2 29]) = true ∧
      moreThanFiveInYear (first ++ [date 2028 3 1]) = false := by decide

namespace CaseLaw

def oneYearPeriod : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-617(a)(1): is 'a one-year period' any year running from a \
    notice, or a January-to-December calendar year?"
  assumed := "Any year running from a notice (`moreThanFiveInYear`)."

theorem oneYearPeriod_settled : Settled oneYearPeriod := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28LodgingFacilities
