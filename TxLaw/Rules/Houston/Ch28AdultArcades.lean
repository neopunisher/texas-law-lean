import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article II: adult arcades and adult mini-theatres

Written from the printed code (Supplement No. 92), §§ 28-81 to 28-116: the
device definitions that sort a premises into arcade or mini-theatre, the
permit and its deadlines, the design rules (view, wall openings, lighting),
the revocation grounds and their counts, and the penalty, which § 28-84 takes
from Local Government Code § 243.010(b): a Class A misdemeanor, each day a
separate offense.

What the text leaves open, each stated as a theorem:

* **A renewal can lapse while timely.** § 28-94 requires a renewal "at least
  20 days prior to the expiration date"; § 28-93(a) gives the director twenty
  days to act and lets him extend to the thirtieth. A renewal filed exactly 20
  days ahead and decided, on time, on day 30 leaves the operator ten days
  without a permit, and § 28-93(e)'s temporary permit only follows *untimely*
  action (`renewal_gap`).
* **§ 28-92(c) points at § 28-91(b) for posting; posting is § 28-91(c)**
  (`posting_reference_is_c`).
* **A device for 100 or more viewers is neither kind.** An arcade device is
  for "five or fewer persons", a mini-theatre device for "more than five
  persons but less than 100" (`device_classes_partition`); one for 100 or
  more is regulated by neither definition even when it is not a conventional
  tiered-seat screen (`hundred_is_neither`); an anthropomorphic device is an
  arcade device for any audience. The gap is in article II only:
  such a premises may still need an article III permit as a sexually oriented
  business (an "adult movie theatre" if it has tiers or rows of seats).
* **§ 28-84(a) repeats its per-day sentence**, once garbled ("shall constitute
  and be punishable as provided by Section 243.010(b)"); read as one rule.

Two more readings are chosen and recorded in `CaseLaw`. § 28-93(f) borrows
§ 1-2's computation of time, whose words reach time "before any proceedings".
**A choice:** its Sunday-and-holiday extension applies to the periods after an
event for the director to act and for an appeal too (§§ 28-93(a), 28-99;
`decisionLastDay`, `appealTimely`); the § 28-95(a) expiry is counted without it
(`stillValidAfterChange`). "Within a continuous
period of one year" (§ 28-111(a)(3)) may date the offenses or the convictions.
**A choice:** the offenses (`knowledgePresumed`).

The penalty tops $500, so § 1-6(b) adds knowledge to the offenses that state
no mental state (`mentalStateMet`).

Not modelled: the contents of the application form (§ 28-92(a), (b), (d),
(e), (g), (h)), the hearing's conduct (§ 28-113), judicial review (§ 28-116,
which adopts § 28-135), the remedial and supplemental-effect clauses
(§§ 28-82, 28-83) and the city attorney's suit (§ 28-100).
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28AdultArcades

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Local Government Code ch. 243, which § 28-81 uses to define the premises
and § 28-84 borrows its penalty from. -/
def cites : List (Code × String) := [(.LG, "243.010"), (.LG, "243.002")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-81", "28-84", "28-85", "28-91", "28-92", "28-93", "28-94", "28-95", "28-96",
   "28-97", "28-98", "28-99", "28-101", "28-102", "28-103", "28-111", "28-112",
   "28-114", "28-115"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: § 28-81 -/

/-- What a device is, by § 28-81. -/
inductive DeviceKind where
  | arcade | miniTheatre | neither
  deriving DecidableEq, Repr

/-- § 28-81: an arcade device is "intended for the viewing of five or fewer
persons in exchange for any payment of any consideration"; a mini-theatre
device "for the viewing of more than five persons but less than 100 persons in
exchange for any payment of any consideration". An anthropomorphic device
"utilized for entertainment with one or more persons" is an arcade device
whatever its audience, and that sentence asks for no payment. -/
def deviceKind (viewers : Nat) (anthropomorphic : Bool) (forPayment : Bool := true) : DeviceKind :=
  if anthropomorphic then .arcade
  else if !forPayment then .neither
  else if viewers ≤ 5 then .arcade
  else if viewers < 100 then .miniTheatre
  else .neither

/-- A free viewing machine is neither kind; a free anthropomorphic one is an
arcade device. -/
example : deviceKind 1 false false = .neither ∧ deviceKind 1 true false = .arcade := by decide

/-- § 28-81 "Owner": a corporation's owners include "persons holding 50
percent or more of the outstanding shares". Shares in basis points of 10,000. -/
def isCorporateOwner (officerOrDirector : Bool) (basisPoints : Nat) : Bool :=
  officerOrDirector || 5_000 ≤ basisPoints

/-! ## 2. Penalty and notices: §§ 28-84, 28-85 -/

/-- § 28-84(a): "punishable as provided by Section 243.010(b)", a Class A
misdemeanor; "Each day that any violation shall continue shall constitute ...
a separate offense". -/
def penaltyGrade : Grade := .classA

/-- In cents (`Core.maxFine` is in dollars). -/
def maxFineForDays (days : Nat) : Cents := perDay (dollars (maxFine penaltyGrade)) days

/-- § 28-85(a): mailed notice is "presumed to have been received on the third
regular postal delivery day thereafter". Delivery days counted from deposit. -/
def presumedReceived (deliveryDaysSinceDeposit : Nat) : Bool := 3 ≤ deliveryDaysSinceDeposit

/-- § 1-6(b): the penalty tops $500 and §§ 28-85(b), 28-91, 28-96 and
28-115(b) prescribe no mental state, so each of those offenses needs that the
actor "acted with knowledge with respect to the nature of his conduct or to
circumstances surrounding his conduct". `knew` is that finding. (§ 28-98 says
"knowingly" itself. The duties in §§ 28-97, 28-101(b), 28-102(b) and 28-103(b)
state no mental state either; they are written here as compliance tests, not
offenses.) -/
def mentalStateMet (knew : Bool) : Bool :=
  !knowledgeRequired (dollars (maxFine penaltyGrade)) false || knew

example : mentalStateMet false = false ∧ mentalStateMet true = true := by decide

/-- § 28-85(b): removing a posted notice is unlawful, except a hearing notice
after the hearing, or with the director's prior express consent. -/
def noticeRemoval (hearingNotice hearingHeld directorConsent knew : Bool) : Bool :=
  !(hearingNotice && hearingHeld) && !directorConsent && mentalStateMet knew

/-! ## 3. The permit: §§ 28-91 to 28-99 -/

/-- § 28-91: operating needs an article II permit (a), a sexually oriented
business permit (b), and the permit posted (c); (d) presumes no permit unless posted. -/
structure Premises where
  arcadePermit : Bool
  sobPermit : Bool
  posted : Bool

/-- § 28-91(d): what a court presumes about the article II permit. -/
def presumedPermit (p : Premises) : Bool := p.arcadePermit && p.posted

/-- § 28-91(a) to (c), with the § 1-6(b) knowledge element. -/
def operatingOffense (p : Premises) (knew : Bool) : Bool :=
  (!presumedPermit p || !p.sobPermit || !p.posted) && mentalStateMet knew

/-- § 28-92(a)(5): the liaison must come "upon one hour's notice given between
the hours of 8:00 a.m. and 4:00 p.m., on Monday through Friday (holidays
excepted)". `weekday`: Monday through Friday. -/
def liaisonCallWindow (weekday holiday : Bool) (minute : Nat) : Bool :=
  weekday && !holiday && inWindow (hm 8 0) (hm 16 0) minute

/-- 10:00 a.m. on a Thursday counts; on a holiday Thursday it does not. -/
example : liaisonCallWindow true false 600 = true ∧ liaisonCallWindow true true 600 = false := by decide

/-- § 28-92(c): "A manager's station may not exceed 32 square feet of floor
area"; dimensions to "plus or minus six inches". -/
def stationOk (sqFt : Nat) : Bool := sqFt ≤ 32

/-- The subsections of § 28-91. -/
inductive Sub91 where
  | a | b | c | d
  deriving DecidableEq, Repr

/-- What § 28-91(b) and (c) require. -/
def sub91Is : Sub91 → String
  | .a => "article II permit" | .b => "sexually oriented business permit"
  | .c => "posting at the designated place" | .d => "presumption"

/-- § 28-92(c): "the place at which the permit will be posted pursuant to
section 28-91(b)". -/
def postingRef92 : Sub91 := .b

/-- § 28-93(a): notice of issuance or denial "by the twentieth day next
following" receipt of a complete application; extendable "to the thirtieth
day" if the inspection could not be scheduled by the nineteenth. The number of
the day, before § 1-2 carries it past a Sunday or holiday (`decisionLastDay`). -/
def decisionDeadline (extended : Bool) : Nat := if extended then 30 else 20

/-- § 28-93(a): the period "may also be extended to a date mutually agreeable
to the director and the applicant or his inspection liaison person if the
applicant or liaison person has requested that any inspection or reinspection
be delayed for the applicant's convenience"; `agreed` is that date, if one was
agreed on such a request. § 28-93(f): periods are computed "as provided in
section 1-2". **A choice:** so a last day on a Sunday or holiday runs on. -/
def decisionLastDay (holiday : Holidays) (received : Day) (extended : Bool)
    (agreed : Option Day := none) : Day :=
  let stated := received.plus (decisionDeadline extended)
  let last := match agreed with
    | some a => stated.later a
    | none => stated
  rollPastSunday holiday last 31

/-- § 28-93(b): grant unless the premises fails the division 3 inspection, no
inspection could be scheduled, or the operator lost a permit for the same
premises "within the 180-day period next preceding" the application. -/
def mustGrant (passesInspection inspectionScheduled : Bool)
    (daysSinceRevocation : Option Nat) : Bool :=
  passesInspection && inspectionScheduled &&
    (match daysSinceRevocation with
     | some d => 180 < d
     | none => true)

/-- § 28-93(e): failure to give notice within the time in (a) "or any
extension authorized pursuant thereto" entitles the applicant, on written
demand, to a temporary permit. -/
def temporaryPermitDue (holiday : Holidays) (received acted : Day) (extended : Bool)
    (agreed : Option Day := none) : Bool :=
  (decisionLastDay holiday received extended agreed).n < acted.n

/-- Received Monday 4 January 2027: day 20 is Sunday the 24th, so Monday the
25th is in time. With a date agreed for day 45 (18 February), acting on day 40
gives no temporary permit. -/
example :
    temporaryPermitDue noHolidays (date 2027 1 4) (date 2027 1 25) false = false ∧
    temporaryPermitDue noHolidays (date 2027 1 4) (date 2027 1 26) false = true ∧
    temporaryPermitDue noHolidays (date 2027 1 4) (date 2027 2 13) false (some (date 2027 2 18)) = false ∧
    temporaryPermitDue noHolidays (date 2027 1 4) (date 2027 2 13) false = true := by decide

/-- § 28-94: valid "for a period of one year"; a renewal "must be filed at
least 20 days prior to the expiration date". -/
def renewalTimely (daysBeforeExpiry : Nat) : Bool := 20 ≤ daysBeforeExpiry

/-- Days without a permit between expiry and a timely decision on a renewal
filed `filedDaysBefore` days before expiry and decided on `decidedOnDay`. -/
def daysUnpermitted (filedDaysBefore decidedOnDay : Nat) : Nat := decidedOnDay - filedDaysBefore

/-- § 28-95(a): the permit "shall expire on the tenth day next following" a
change of address, operator or owners, unless transferred or amended. -/
def stillValidAfterChange (daysSinceChange : Nat) (amended : Bool) : Bool :=
  amended || daysSinceChange < 10

/-- § 28-95(c): an amendment to a pending application restarts the § 28-93(a)
clock "as of the date the director receives the amendment". -/
def deadlineDay (holiday : Holidays) (received lastAmendment : Option Day) (extended : Bool)
    (agreed : Option Day := none) : Option Day :=
  match lastAmendment, received with
  | some a, _ => some (decisionLastDay holiday a extended agreed)
  | none, some r => some (decisionLastDay holiday r extended agreed)
  | none, none => none

/-- § 28-96: no patron may use devices in an altered or added portion until a
new permit issues. -/
def alterationOffense (patronUsesAlteredPortion newPermit knew : Bool) : Bool :=
  patronUsesAlteredPortion && !newPermit && mentalStateMet knew

/-- § 28-97: a responsible person in every manager's station whenever a patron
is present. -/
def stationsStaffedOk (patronPresent : Bool) (stations staffed : Nat) : Bool :=
  !patronPresent || stations ≤ staffed

/-- § 28-98: knowingly allowing the listed sexual acts or solicitation. -/
def conductOffense (knowingly actOccurred : Bool) : Bool := knowingly && actOccurred

/-- § 28-99(a): a hearing request must be received "within 15 days" of notice
of the action (computed under § 1-2, as in `decisionLastDay`); the appellant
gets "three days' notice" of the hearing. (b): a temporary permit if the
appeal cannot be heard and resolved "within ten days". -/
def appealTimely (holiday : Holidays) (noticed received : Day) : Bool :=
  withinDays holiday noticed received 15
def hearingNoticeOk (days : Nat) : Bool := 3 ≤ days
def appealTemporaryPermit (holiday : Holidays) (received resolvable : Day) : Bool :=
  !withinDays holiday received resolvable 10

/-- Notice Friday 1 January 2027: day 15 is Saturday the 16th, which is not
skipped. Notice Saturday the 2nd: day 15 is Sunday the 17th, so Monday the
18th is in time. -/
example :
    appealTimely noHolidays (date 2027 1 1) (date 2027 1 17) = false ∧
    appealTimely noHolidays (date 2027 1 2) (date 2027 1 18) = true ∧
    appealTimely noHolidays (date 2027 1 2) (date 2027 1 19) = false := by decide

/-- Appeal received Thursday 7 January 2027: day 10 is Sunday the 17th. -/
example :
    appealTemporaryPermit noHolidays (date 2027 1 7) (date 2027 1 18) = false ∧
    appealTemporaryPermit noHolidays (date 2027 1 7) (date 2027 1 19) = true := by decide

/-! ## 4. Design: §§ 28-101 to 28-103 -/

/-- § 28-101(a): every patron area must be in direct line of sight from some
manager's station (from the only one, if one). `seen a` lists the stations
that see area `a`. -/
def viewOk (areas : List (List Nat)) : Bool := areas.all fun seenBy => !seenBy.isEmpty

/-- § 28-102(a): no opening between viewing areas, except screened conduits. -/
def wallOk (openings unscreenedConduits : Nat) : Bool := openings == 0 && unscreenedConduits == 0

/-- § 28-103(a): "not less than one (1.0) footcandle as measured at four feet
above the floor level". Tenths of a footcandle. -/
def lightingOk (tenthsFootcandle : Nat) : Bool := 10 ≤ tenthsFootcandle

/-! ## 5. Revocation: §§ 28-111 to 28-115 -/

/-- § 28-111(a)(2): "a cumulative total of four or more violations of any of
sections 28-97, 28-98, 28-101(b), 28-102(b) or 28-103(b) ... in a consecutive
period of six (6) months". § 1-2 "Year, month": a month is a calendar month,
so a period opened by a violation ends before the same date six months on.
Violations as the days they occurred. -/
def fourInSixMonths (days : List Day) : Bool :=
  days.any fun s => 4 ≤ (days.filter fun d => s.n ≤ d.n && d.n < (plusMonths s 6).n).length

/-- An offense for which there is a conviction (or deferred adjudication) in a
court of original jurisdiction, not since reversed or set aside. -/
structure Conviction where
  /-- the occasion it arose on: offenses from one raid or visit share it -/
  occasion : Nat
  /-- the day the offense arose -/
  arose : Day

/-- § 28-111(a)(3): knowledge is presumed on convictions "for four or more
offenses arising on separate occasions ... within a continuous period of one
year". A year is a calendar year (§ 1-2). Appeals do not stop counting.
**A choice:** the year is measured over the days the offenses arose, not the
days of conviction. -/
def knowledgePresumed (cs : List Conviction) : Bool :=
  cs.any fun s =>
    4 ≤ ((cs.filter fun c => s.arose.n ≤ c.arose.n && c.arose.n < (plusYears s.arose 1).n).map
      (·.occasion)).eraseDups.length

/-- Four offenses from one raid are one occasion; four nights in a month are
four; the fourth a full year after the first is outside the year. -/
example :
    knowledgePresumed [⟨1, date 2027 3 1⟩, ⟨1, date 2027 3 1⟩, ⟨1, date 2027 3 1⟩,
      ⟨1, date 2027 3 1⟩] = false ∧
    knowledgePresumed [⟨1, date 2027 3 1⟩, ⟨2, date 2027 3 8⟩, ⟨3, date 2027 3 15⟩,
      ⟨4, date 2027 3 22⟩] = true ∧
    knowledgePresumed [⟨1, date 2027 1 1⟩, ⟨2, date 2027 5 1⟩, ⟨3, date 2027 9 1⟩,
      ⟨4, date 2028 1 1⟩] = false := by decide

/-- § 28-111(a): the grounds. -/
def revocable (designChanged : Bool) (violationDays : List Day) (knowinglyAllowed : Bool) : Bool :=
  designChanged || fourInSixMonths violationDays || knowinglyAllowed

/-- § 28-112: written notice "at least 14 days prior" to the hearing; posting
and publication "at least ten days prior". -/
def hearingNoticesOk (writtenDays postedDays publishedDays : Nat) : Bool :=
  14 ≤ writtenDays && 10 ≤ postedDays && 10 ≤ publishedDays

/-- § 28-114: a suspension "not to exceed two months", calendar months by
§ 1-2. Suspended from `start` until, not including, `reinstated`. -/
def suspensionOk (start reinstated : Day) : Bool := reinstated.n ≤ (plusMonths start 2).n

/-- From 1 February 2027 two months run to 1 April (59 days); 62 days is too long. -/
example : suspensionOk (date 2027 2 1) (date 2027 4 1) = true ∧
    suspensionOk (date 2027 2 1) ((date 2027 2 1).plus 62) = false := by decide

/-- § 28-115(b): refusing to surrender a suspended or revoked permit after notice. -/
def surrenderOffense (noticeGiven refuses knew : Bool) : Bool :=
  noticeGiven && refuses && mentalStateMet knew

/-! ## 6. Statements and proofs -/

/-- Every audience size gets exactly one class, and the three classes are the
ranges 0–5, 6–99 and 100 up. -/
theorem device_classes_partition (n : Nat) :
    (deviceKind n false = .arcade ↔ n ≤ 5) ∧
    (deviceKind n false = .miniTheatre ↔ 5 < n ∧ n < 100) ∧
    (deviceKind n false = .neither ↔ 100 ≤ n) := by
  unfold deviceKind
  by_cases h1 : n ≤ 5 <;> by_cases h2 : n < 100 <;> simp [h1, h2] <;> omega

theorem hundred_is_neither : deviceKind 100 false = .neither ∧ deviceKind 99 false = .miniTheatre := by
  decide

/-- An anthropomorphic device is an arcade device for any audience, paid or not. -/
theorem anthropomorphic_always_arcade (n : Nat) (paid : Bool) :
    deviceKind n true paid = .arcade := by
  simp [deviceKind]

/-- A renewal filed exactly 20 days before expiry and decided, timely, on the
30th day after an extension leaves ten days without a permit, and no
temporary permit is due. -/
theorem renewal_gap (received : Day) :
    renewalTimely 20 = true ∧
    temporaryPermitDue noHolidays received (received.plus 30) true = false ∧
    daysUnpermitted 20 30 = 10 := by
  refine ⟨by decide, ?_, by decide⟩
  exact decide_eq_false (Nat.not_lt.mpr (rollPastSunday_ge noHolidays (received.plus 30) 31))

/-- Without an extension the § 1-2 roll can still open a gap: filed Monday
7 December 2026, day 20 is a Sunday and day 21 is in time. -/
example : temporaryPermitDue noHolidays (date 2026 12 7) (date 2026 12 28) false = false ∧
    daysUnpermitted 20 21 = 1 := by decide

/-- A renewal filed 20 or more days ahead and decided by the 20th day lapses
for no days. -/
theorem no_gap_without_extension (filed day : Nat) (hf : 20 ≤ filed) (hd : day ≤ decisionDeadline false) :
    daysUnpermitted filed day = 0 := by
  simp [daysUnpermitted, decisionDeadline] at *; omega

theorem posting_reference_is_c :
    sub91Is postingRef92 = "sexually oriented business permit" ∧ postingRef92 ≠ .c := by decide

/-- Class A, per day: three days of operating without a permit can reach $12,000. -/
example : maxFineForDays 3 = dollars 12_000 := by decide

/-- § 28-93(b)(3): a revocation 180 days before the application bars it; 181 does not. -/
example : mustGrant true true (some 180) = false ∧ mustGrant true true (some 181) = true := by decide

/-- § 28-95: the change on day 0 leaves the permit good through day 9. -/
example : stillValidAfterChange 9 false = true ∧ stillValidAfterChange 10 false = false := by decide

/-- § 28-95(c): an amendment on day 15 moves the deadline of an application
received 4 January 2027 from day 20 (a Sunday, so 25 January) to day 35. -/
example :
    deadlineDay noHolidays (some (date 2027 1 4)) none false = some (date 2027 1 25) ∧
    deadlineDay noHolidays (some (date 2027 1 4)) (some (date 2027 1 19)) false =
      some (date 2027 2 8) := by decide

/-- § 28-111(a)(2): four violations from 1 January to 30 June are within six
months; a fourth on 1 or 2 July is not. -/
theorem four_in_six_boundary :
    fourInSixMonths [date 2027 1 1, date 2027 2 1, date 2027 3 1, date 2027 6 30] = true ∧
    fourInSixMonths [date 2027 1 1, date 2027 2 1, date 2027 3 1, date 2027 7 1] = false ∧
    fourInSixMonths [date 2027 1 1, date 2027 2 1, date 2027 3 1, date 2027 7 2] = false := by decide

/-- Fewer than four violations are never a ground under (a)(2). -/
theorem three_never_enough (a b c : Day) : fourInSixMonths [a, b, c] = false := by
  simp only [fourInSixMonths, List.any_eq_false]
  intro x _
  have := List.length_filter_le (fun d => decide (x.n ≤ d.n) && decide (d.n < (plusMonths x 6).n))
    [a, b, c]
  simp only [List.length_cons, List.length_nil] at this
  simp only [decide_eq_true_eq]; omega

/-- § 28-103: 0.9 footcandle fails; 1.0 passes. -/
example : lightingOk 9 = false ∧ lightingOk 10 = true := by decide

/-- § 28-112: 13 days' written notice is short. -/
example : hearingNoticesOk 13 10 10 = false ∧ hearingNoticesOk 14 10 10 = true := by decide

/-- § 28-91(d): a permit that exists but is not posted is presumed absent. -/
example : operatingOffense ⟨true, true, false⟩ true = true ∧
    operatingOffense ⟨true, true, true⟩ true = false := by
  decide

/-- § 1-6(b): without knowledge there is no offense. -/
example : operatingOffense ⟨false, true, true⟩ false = false ∧
    alterationOffense true false false = false ∧ noticeRemoval false false false false = false ∧
    surrenderOffense true true false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def renewalLapse : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code §§ 28-93(a), 28-94: does a permit whose renewal was filed on \
    time stay in force until the director acts, if he acts on an extended (day 30) schedule \
    after the permit's anniversary?"
  assumed := "No: the text keeps no permit alive past its anniversary (`renewal_gap`)."

def art2Computation : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code § 28-93(f) computes article II periods 'as provided in section \
    1-2', whose extension is written for time 'before any proceedings'. Does a period \
    running after an event (§§ 28-93(a), 28-99) extend past a Sunday or holiday?"
  assumed := "Yes for §§ 28-93(a) and 28-99 (`decisionLastDay`, `appealTimely`); \
    `Common.withinDaysStrict` is the other count. The § 28-95(a) expiry is counted \
    without the extension (`stillValidAfterChange`)."

def knowledgeYear : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code § 28-111(a)(3): must the four offenses arise within one year, \
    or the four convictions be had within one year?"
  assumed := "The offenses arise within one year (`knowledgePresumed`)."

theorem renewalLapse_settled : Settled renewalLapse := sorry
theorem art2Computation_settled : Settled art2Computation := sorry
theorem knowledgeYear_settled : Settled knowledgeYear := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28AdultArcades
