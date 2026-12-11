import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article IV: correctional and alternate housing facilities

Written from the printed code (Supplement No. 92), §§ 28-151 to 28-165, as
rewritten by Ord. No. 2018-227: what a facility is, the permit and its
location rules, the business-day deadlines, the operating requirements, and
the $500 fine.

Business days (§ 28-151): Monday to Friday, less city holidays. Here a
business day is a weekday; holidays only lengthen the spans below.

What the text leaves open, each stated as a theorem:

* **35 days or 35 business days.** § 28-156(b) gives the director "35 business
  days" to review a complete application; (d) requires the reasons for a
  denial "within 35 days after the receipt". 35 business days are seven weeks,
  49 calendar days, so a director who denies on the last day of his review
  period has already missed the notice deadline (`review_outlasts_denial_notice`).
* **A timely renewal can lapse.** § 28-153(h) only says a renewal may be filed
  "not more than 90 days prior to the expiration date"; nothing sets a latest
  day. A renewal filed a week ahead is timely, yet review may take 49 days,
  and the facility then runs without a permit. A pre-2018 facility that does
  so loses its exemption from the distance and 75-resident rules, which lasts
  only while it operates "without termination, revocation, or lapse"
  (`late_renewal_loses_exemption`).
* **§ 28-156(b)(2)f. refers to a permit "revoked for the same enterprise"**;
  Article IV speaks of facilities, not enterprises (a term of Article III).
  Read as "facility".

Not modelled: the application contents (§ 28-155), rules and forms
(§ 28-161), the police review of security plans (§ 28-164) and the annual
report (§ 28-165). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28CorrectionalFacilities

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state cap on city fines and the general ordinance power. -/
def cites : List (Code × String) := [(.LG, "54.001"), (.LG, "51.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-151", "28-152", "28-153", "28-154", "28-156", "28-157", "28-158", "28-159",
   "28-160", "28-162", "28-163"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Days -/

/-- A calendar day whose weekday is `dow` (Monday `0` to Sunday `6`, as
`Day.weekday` in Core): `Day` 5 is a Monday. -/
def dayWithWeekday (dow : Nat) : Day := ⟨dow + 5⟩

example : (dayWithWeekday 0).weekday = 0 ∧ (dayWithWeekday 6).weekday = 6 := by decide

/-- Calendar days needed to pass `k` business days (`Common.businessDaysBetween`,
no holidays) after a day whose weekday is `dow` (searching up to `k * 2 + 7`). -/
def calendarSpan (dow k : Nat) : Nat :=
  ((List.range (k * 2 + 8)).find? fun n =>
    k ≤ businessDaysBetween noHolidays (dayWithWeekday dow) ((dayWithWeekday dow).plus n)).getD 0

/-! ## 2. Definitions: § 28-151 -/

/-- § 28-151 "Alternate housing facility": "a residence in which three or more
unrelated parolees reside", privately owned, not run by or for TDCJ, and
operated under TDCJ approval. -/
def isAlternateHousing (unrelatedParolees : Nat) (private_ tdcjRun : Bool) : Bool :=
  3 ≤ unrelatedParolees && private_ && !tdcjRun

/-- § 28-151 "Correctional facility": housing adults on release, except
temporary holding, misdemeanor, court-side and transfer facilities. -/
def isCorrectional (housesReleasees temporary misdemeanor nearCourt awaitingTransfer : Bool) : Bool :=
  housesReleasees && !(temporary || misdemeanor || nearCourt || awaitingTransfer)

/-! ## 3. Permit: §§ 28-152, 28-153, 28-156 -/

/-- § 28-153(a)–(c): a posted permit; an unposted one is presumed absent. -/
def operatingOffense (permit posted : Bool) : Bool := !(permit && posted)

/-- § 28-153(e): a new application "within ten business days following the
effective date of the change" of ownership. -/
def ownershipChangeTimely (businessDaysAfter : Nat) : Bool := businessDaysAfter ≤ 10

/-- § 28-153(h): renewal "not more than 90 days prior to the expiration date". -/
def renewalTimely (daysBefore : Nat) : Bool := daysBefore ≤ 90

/-- § 28-156(a-1): posted on the internet "within five business days". -/
def postingTimely (businessDays : Nat) : Bool := businessDays ≤ 5

/-- § 28-156(b)(2): the facts for denial. Distances in feet. -/
structure FacilityApp where
  distToProtectedFt : Nat
  distToFacilityFt : Nat
  complete : Bool
  falseInfo : Bool
  otherRequirementsOk : Bool
  daysSinceRevocation : Option Nat
  releasees : Nat
  compliesWithLaw : Bool
  /-- operating on 22 March 2018 and continuously permitted since 1 October 2019 -/
  grandfatheredCorrectional : Bool
  grandfatheredAlternate : Bool

/-- § 28-156(b)(2) a.–h. with the grandfather clauses. **A choice:** "within
1,000 feet" includes 1,000. -/
def mustDeny (a : FacilityApp) : Bool :=
  let exemptDistance := a.grandfatheredCorrectional || a.grandfatheredAlternate
  (!exemptDistance && a.distToProtectedFt ≤ 1_000) ||                 -- a.
  (!exemptDistance && a.distToFacilityFt ≤ 1_000) ||                  -- b.
  !a.complete || a.falseInfo || !a.otherRequirementsOk ||             -- c.–e.
  (match a.daysSinceRevocation with                                   -- f.
   | some d => d ≤ 180
   | none => false) ||
  (!a.grandfatheredCorrectional && 75 < a.releasees) ||               -- g.
  !a.compliesWithLaw                                                  -- h.

/-- § 28-156(b): review "within 35 business days". -/
def reviewBusinessDays : Nat := 35

/-- § 28-156(d): denial reasons "within 35 days after the receipt". -/
def denialNoticeCalendarDays : Nat := 35

/-- § 28-156(d): cure "within ten business days after the date of the notice letter". -/
def cureTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 28-152: existing facilities comply "by October 1, 2019". -/
def complianceDeadline : Day := date 2019 10 1

/-! ## 4. Operating requirements, inspections, revocation: §§ 28-157 to 28-159 -/

/-- § 28-157(b): "a separate framed bed at least six feet long and three feet
wide" for each resident. Inches. -/
def bedOk (lengthIn widthIn : Nat) (framed : Bool) : Bool := framed && 72 ≤ lengthIn && 36 ≤ widthIn

/-- § 28-157(c): a new alternate housing facility obtains TDCJ approval
"within 45 days after obtaining a permit" (also § 28-151). -/
def tdcjApprovalTimely (days : Nat) : Bool := days ≤ 45

/-- § 28-157(d): resident and employee records "for a period of at least five
years after" they leave; other records while operating "and two years after". -/
def recordsKeptLongEnough (yearsAfterDeparture : Nat) : Bool := 5 ≤ yearsAfterDeparture

/-- § 28-157(g)(1), (3): exit training "within 24 hours after arrival";
employee evacuation training "at least two times per year". -/
def safetyTrainingOk (hoursToExitTraining trainingsThisYear : Nat) : Bool :=
  hoursToExitTraining ≤ 24 && 2 ≤ trainingsThisYear

/-- § 28-159(a): grounds to revoke. (4): "notice of more than five violations
of this Code ... in a one-year period". **A choice:** a year is 365 days. -/
def moreThanFiveInYear (days : List Nat) : Bool := windowHas 6 365 days

def revocable (falseInfo : Bool) (daysClosed : Nat) (beyondControl erroneous : Bool)
    (violationDays : List Nat) (noncompliant : Bool) : Bool :=
  falseInfo || (30 ≤ daysClosed && !beyondControl) || erroneous ||
    moreThanFiveInYear violationDays || noncompliant

/-! ## 5. Appeals and penalty: §§ 28-160, 28-162, 28-163 -/

/-- § 28-160(a): appeal "within ten business days"; otherwise the denial is
final "on the eleventh business day". (b): a hearing "within 20 business days",
lasting "no longer than eight hours". (d): decision "not more than 30 business
days" after the hearing. -/
def appealTimely (businessDays : Nat) : Bool := businessDays ≤ 10
def finalOnBusinessDay : Nat := 11
def hearingOk (businessDaysToHearing hours : Nat) : Bool := businessDaysToHearing ≤ 20 && hours ≤ 8
def decisionTimely (businessDays : Nat) : Bool := businessDays ≤ 30

/-- § 28-162(a): mailed notice is "deemed given upon ... deposit"; (b) notice
to the director only when received. -/
def noticeToOperatorGivenDay (depositDay : Nat) : Nat := depositDay

/-- § 28-163(a): "a fine of $500.00. Each day ... a separate offense." -/
def fine28_163 : Cents := dollars 500
def fineForDays (days : Nat) : Cents := perDay fine28_163 days

/-! ## 6. Statements and proofs -/

/-- 35 business days after a Monday end 49 calendar days later, past the 35
calendar days for a denial notice. -/
theorem review_outlasts_denial_notice :
    calendarSpan 0 reviewBusinessDays = 49 ∧ denialNoticeCalendarDays < calendarSpan 0 reviewBusinessDays := by
  decide

/-- Received on any business day, 35 business days take 49 calendar days. -/
theorem thirtyfive_business_is_49 : ∀ d, d < 5 → calendarSpan d 35 = 49 := by decide

/-- A renewal filed seven days ahead is timely under § 28-153(h), and the
review period runs past expiry; a grandfathered facility that lapses is then
judged on the distance and 75-resident rules. -/
theorem late_renewal_loses_exemption :
    renewalTimely 7 = true ∧ 7 < calendarSpan 0 reviewBusinessDays ∧
    let a : FacilityApp := ⟨500, 5_000, true, false, true, none, 100, true, true, false⟩
    mustDeny a = false ∧ mustDeny { a with grandfatheredCorrectional := false } = true := by decide

/-- 91 days ahead is too early to renew. -/
example : renewalTimely 91 = false ∧ renewalTimely 90 = true := by decide

/-- Boundaries: 1,000 feet denies, 1,001 does not; 75 residents is allowed, 76 is not. -/
theorem facility_boundaries :
    let a : FacilityApp := ⟨1_001, 1_001, true, false, true, none, 75, true, false, false⟩
    mustDeny a = false ∧ mustDeny { a with distToProtectedFt := 1_000 } = true ∧
    mustDeny { a with releasees := 76 } = true ∧
    mustDeny { a with grandfatheredAlternate := true, releasees := 76 } = true := by decide

/-- An alternate housing facility's grandfathering covers distances only, not
the 75-resident cap. -/
theorem alternate_exemption_is_distance_only (a : FacilityApp)
    (h : a.grandfatheredAlternate = true) (hc : a.grandfatheredCorrectional = false)
    (hr : 75 < a.releasees) : mustDeny a = true := by
  simp [mustDeny, h, hc, hr]

/-- § 28-159(a)(4): five notices in a year are not grounds; six are. -/
example : moreThanFiveInYear [1, 2, 3, 4, 5] = false ∧ moreThanFiveInYear [1, 2, 3, 4, 5, 6] = true := by
  decide

/-- Two parolees do not make an alternate housing facility; three do. -/
example : isAlternateHousing 2 true false = false ∧ isAlternateHousing 3 true false = true := by decide

/-- § 28-157(b): a 6 by 3 foot bed is enough; 71 inches is short. -/
example : bedOk 72 36 true = true ∧ bedOk 71 36 true = false := by decide

/-- A month without a permit: $15,000. -/
example : fineForDays 30 = dollars 15_000 := by decide

/-- The fixed fine fits the Local Government Code § 54.001 ordinary cap of $500. -/
theorem fine_within_state_cap :
    fine28_163 ≤ stateCap .ordinary ∧ withinStateCap .ordinary fine28_163 = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def thirtyFiveDays : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-156(d): are the '35 days' for notice of denial calendar \
    days, or the '35 business days' of § 28-156(b)?"
  assumed := "Calendar days as written; the two periods are compared \
    (`review_outlasts_denial_notice`)."

theorem thirtyFiveDays_settled : Settled thirtyFiveDays := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28CorrectionalFacilities
