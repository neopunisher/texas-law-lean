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
  tiered-seat screen (`hundred_is_neither`). The gap is in article II only:
  such a premises may still need an article III permit as a sexually oriented
  business (an "adult movie theatre" if it has tiers or rows of seats).
* **§ 28-84(a) repeats its per-day sentence**, once garbled ("shall constitute
  and be punishable as provided by Section 243.010(b)"); read as one rule.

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
persons"; a mini-theatre device "for the viewing of more than five persons but
less than 100 persons". An anthropomorphic device used for entertainment is
an arcade device whatever its audience. -/
def deviceKind (viewers : Nat) (anthropomorphic : Bool) : DeviceKind :=
  if anthropomorphic || viewers ≤ 5 then .arcade
  else if viewers < 100 then .miniTheatre
  else .neither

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

/-- § 28-85(b): removing a posted notice is unlawful, except a hearing notice
after the hearing, or with the director's prior express consent. -/
def noticeRemoval (hearingNotice hearingHeld directorConsent : Bool) : Bool :=
  !(hearingNotice && hearingHeld) && !directorConsent

/-! ## 3. The permit: §§ 28-91 to 28-99 -/

/-- § 28-91: operating needs an article II permit (a), a sexually oriented
business permit (b), and the permit posted (c); (d) presumes no permit unless posted. -/
structure Premises where
  arcadePermit : Bool
  sobPermit : Bool
  posted : Bool

/-- § 28-91(d): what a court presumes about the article II permit. -/
def presumedPermit (p : Premises) : Bool := p.arcadePermit && p.posted

def operatingOffense (p : Premises) : Bool :=
  !presumedPermit p || !p.sobPermit || !p.posted

/-- § 28-92(a)(5): the liaison must come "upon one hour's notice given between
the hours of 8:00 a.m. and 4:00 p.m., on Monday through Friday". -/
def liaisonCallWindow (weekday : Bool) (minute : Nat) : Bool :=
  weekday && inWindow (hm 8 0) (hm 16 0) minute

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
day" if the inspection could not be scheduled by the nineteenth. -/
def decisionDeadline (extended : Bool) : Nat := if extended then 30 else 20

/-- § 28-93(b): grant unless the premises fails the division 3 inspection, no
inspection could be scheduled, or the operator lost a permit for the same
premises "within the 180-day period next preceding" the application. -/
def mustGrant (passesInspection inspectionScheduled : Bool)
    (daysSinceRevocation : Option Nat) : Bool :=
  passesInspection && inspectionScheduled &&
    (match daysSinceRevocation with
     | some d => 180 < d
     | none => true)

/-- § 28-93(e): late notice entitles the applicant, on written demand, to a
temporary permit. -/
def temporaryPermitDue (actedOnDay : Nat) (extended : Bool) : Bool :=
  decisionDeadline extended < actedOnDay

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
clock "as of the date the director receives the amendment". Day numbers. -/
def deadlineDay (receivedDay lastAmendmentDay : Option Nat) (extended : Bool) : Option Nat :=
  match lastAmendmentDay, receivedDay with
  | some a, _ => some (a + decisionDeadline extended)
  | none, some r => some (r + decisionDeadline extended)
  | none, none => none

/-- § 28-96: no patron may use devices in an altered or added portion until a
new permit issues. -/
def alterationOffense (patronUsesAlteredPortion newPermit : Bool) : Bool :=
  patronUsesAlteredPortion && !newPermit

/-- § 28-97: a responsible person in every manager's station whenever a patron
is present. -/
def stationsStaffedOk (patronPresent : Bool) (stations staffed : Nat) : Bool :=
  !patronPresent || stations ≤ staffed

/-- § 28-98: knowingly allowing the listed sexual acts or solicitation. -/
def conductOffense (knowingly actOccurred : Bool) : Bool := knowingly && actOccurred

/-- § 28-99(a): a hearing request must be received "within 15 days"; the
appellant gets "three days' notice" of the hearing. (b): a temporary permit if
the appeal cannot be heard and resolved "within ten days". -/
def appealTimely (days : Nat) : Bool := days ≤ 15
def hearingNoticeOk (days : Nat) : Bool := 3 ≤ days
def appealTemporaryPermit (daysToResolve : Nat) : Bool := 10 < daysToResolve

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
period of six (6) months". Violations as day numbers; **A choice:** six months
is 183 days. -/
def fourInSixMonths (days : List Nat) : Bool := windowHas 4 183 days

/-- § 28-111(a)(3): knowledge is presumed on convictions "for four or more
offenses arising on separate occasions ... within a continuous period of one
year". Deferred adjudications count; appeals do not stop counting. -/
def knowledgePresumed (convictionDays : List Nat) : Bool := windowHas 4 365 convictionDays

/-- § 28-111(a): the grounds. -/
def revocable (designChanged : Bool) (violationDays : List Nat) (knowinglyAllowed : Bool) : Bool :=
  designChanged || fourInSixMonths violationDays || knowinglyAllowed

/-- § 28-112: written notice "at least 14 days prior" to the hearing; posting
and publication "at least ten days prior". -/
def hearingNoticesOk (writtenDays postedDays publishedDays : Nat) : Bool :=
  14 ≤ writtenDays && 10 ≤ postedDays && 10 ≤ publishedDays

/-- § 28-114: a suspension "not to exceed two months". Days; **A choice:** two
months is at most 62 days. -/
def suspensionOk (days : Nat) : Bool := days ≤ 62

/-- § 28-115(b): refusing to surrender a suspended or revoked permit after notice. -/
def surrenderOffense (noticeGiven refuses : Bool) : Bool := noticeGiven && refuses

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

/-- An anthropomorphic device is an arcade device for any audience. -/
theorem anthropomorphic_always_arcade (n : Nat) : deviceKind n true = .arcade := by
  simp [deviceKind]

/-- A renewal filed exactly 20 days before expiry and decided, timely, on the
30th day after an extension leaves ten days without a permit, and no
temporary permit is due. -/
theorem renewal_gap :
    renewalTimely 20 = true ∧ temporaryPermitDue 30 true = false ∧
    daysUnpermitted 20 30 = 10 := by decide

/-- Even without an extension, a renewal filed exactly 20 days ahead and
decided on the 20th day lapses for no days; so the gap comes only from the extension. -/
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

/-- § 28-95(c): an amendment on day 15 moves a day-0 application's deadline
from day 20 to day 35. -/
example : deadlineDay (some 0) none false = some 20 ∧ deadlineDay (some 0) (some 15) false = some 35 := by
  decide

/-- § 28-111(a)(2): four violations within 182 days revoke; spread over 183 they do not. -/
theorem four_in_six_boundary :
    fourInSixMonths [0, 60, 120, 182] = true ∧ fourInSixMonths [0, 60, 120, 183] = false ∧
    fourInSixMonths [0, 1, 2] = false := by decide

/-- Fewer than four violations are never a ground under (a)(2). -/
theorem three_never_enough (a b c : Nat) : fourInSixMonths [a, b, c] = false := by
  simp only [fourInSixMonths, windowHas, List.any_eq_false]
  intro x _
  have : ([a, b, c].filter fun d => x ≤ d && d < x + 183).length ≤ 3 := by
    have := List.length_filter_le (fun d => x ≤ d && d < x + 183) [a, b, c]
    simpa using this
  simp; omega

/-- § 28-103: 0.9 footcandle fails; 1.0 passes. -/
example : lightingOk 9 = false ∧ lightingOk 10 = true := by decide

/-- § 28-112: 13 days' written notice is short. -/
example : hearingNoticesOk 13 10 10 = false ∧ hearingNoticesOk 14 10 10 = true := by decide

/-- § 28-91(d): a permit that exists but is not posted is presumed absent. -/
example : operatingOffense ⟨true, true, false⟩ = true ∧ operatingOffense ⟨true, true, true⟩ = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def renewalLapse : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code §§ 28-93(a), 28-94: does a permit whose renewal was filed on \
    time stay in force until the director acts, if he acts on an extended (day 30) schedule \
    after the permit's anniversary?"
  assumed := "No: the text keeps no permit alive past its anniversary (`renewal_gap`)."

def sixMonths : OpenQuestion where
  sections := [(.LG, "243.010")]
  question := "Houston Code § 28-111(a)(2): is 'a consecutive period of six (6) months' \
    measured in calendar months or a fixed count of days?"
  assumed := "183 days (`fourInSixMonths`)."

theorem renewalLapse_settled : Settled renewalLapse := sorry
theorem sixMonths_settled : Settled sixMonths := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28AdultArcades
