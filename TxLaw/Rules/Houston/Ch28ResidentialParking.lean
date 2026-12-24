import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article X: parking on residential front and side yards

Written from the printed code (Supplement No. 92), §§ 28-301 to 28-305: the
offense of parking on an unimproved front or side yard in a designated area,
how an area is designated (application or petition, notice, protest,
hearing, council), its 20-year term, and the $150 daily fine.

What the text leaves open, each stated as a theorem:

* **§ 28-303(h)(3)b. refers to "subsection (1) of this section"** for referral
  to a hearing officer; the referral is subsection (l) (`hearing_reference_is_l`).
* **The 60-day limit leaves room for the whole process.** The director's
  notice comes within 10 days, protests within 20 days of it, and the hearing
  may not be held until that window closes. With the 15-day hearing notice
  sent during the window, final action can come on day 31; if the notice
  waits for the window to close, on day 46 (`sixty_days_feasible`). A
  continuance (up to 15 days) would push the late-notice schedule to day 61,
  but § 28-303(n)(3) itself lifts the 60-day limit when "the hearing date is
  extended pursuant to subsection (o)", so there is no overrun
  (`continuance_is_excepted`). The "written request" the 60 days run from is
  not defined; counted from filing here.
* **The size qualifiers in "vehicle or equipment" do no work.** The list
  already names every "truck", "trailer", "mobile home" and "motor home", so
  "any truck with more than two axles or any trailer ... exceeding 20 feet"
  adds nothing (`size_qualifiers_vacuous`).

Not modelled: whether parking "has caused" a loss of value or harm to
infrastructure (§ 28-303(m), a Bool input); the director's temporary permits
(§ 28-303(t)); enforcement officers (§ 28-304). Vehicles subject to chapter
10, article XIII or Transportation Code chapter 683 are outside the article
(§ 28-301). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28ResidentialParking

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The Transportation Code chapter § 28-301 excludes, and the fine cap. -/
def cites : List (Code × String) := [(.TN, "683.001"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String := ["28-301", "28-302", "28-303", "28-305"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: § 28-302 -/

/-- "Residential area": "not less than 60% of the lots are developed and used
for single-family residential". -/
def isResidentialArea (singleFamilyLots lots : Nat) : Bool := 0 < lots && 3 * lots ≤ 5 * singleFamilyLots

/-- "Vehicle or equipment": the listed kinds, and "any truck with more than two
axles or any trailer, mobile home or motor home with a length exceeding 20 feet". -/
def isVehicleOrEquipment (listedKind : Bool) (axles lengthFt : Nat) (truck trailerLike : Bool) : Bool :=
  listedKind || (truck && 2 < axles) || (trailerLike && 20 < lengthFt)

/-! ## 2. The offense: §§ 28-301, 28-303(b), 28-305 -/

/-- Where a vehicle is parked on the lot. -/
inductive Spot where
  | driveway | improvedSurface | frontYardUnimproved | sideYardUnimproved | backYard
  deriving DecidableEq, Repr

/-- § 28-303(b): parking on a surface "that is not an improved surface ...
within any front or side yard", in a designated area; § 28-301 excludes
chapter 683 vehicles. -/
def parkingOffense (designated excluded : Bool) (s : Spot) : Bool :=
  designated && !excluded && (s == .frontYardUnimproved || s == .sideYardUnimproved)

/-- § 28-305: "a fine not to exceed $150.00", each day separate. -/
def maxFine : Cents := dollars 150
def maxFineForDays (days : Nat) : Cents := perDay maxFine days

/-! ## 3. Designation: § 28-303(c)–(s) -/

/-- § 28-303(c): an association's application, or a petition "signed by at
least 60% of the owners". -/
def petitionOk (signers owners : Nat) : Bool := 0 < owners && 3 * owners ≤ 5 * signers

/-- § 28-303(d): filed "no later than 5:00 p.m. on either of the first two
business days of each month". -/
def filingAccepted (businessDayOfMonth minute : Nat) : Bool :=
  1 ≤ businessDayOfMonth && businessDayOfMonth ≤ 2 && minute ≤ hm 17 0

/-- § 28-303(f), (m)(2): "at least five contiguous blockfaces". -/
def sizeOk (blockfaces : Nat) : Bool := 5 ≤ blockfaces

/-- § 28-303(h), (i), (j): the applicant's notice and the director's notice
"within ten days" of filing; protests "within 20 days after the date of the
director's notice letter". -/
def noticeTimely (days : Nat) : Bool := days ≤ 10
def protestTimely (daysAfterDirectorNotice : Nat) : Bool := daysAfterDirectorNotice ≤ 20

/-- § 28-303(k): with timely notice and no protest the director refers it to
council; with a protest, to a hearing officer. -/
inductive Route where
  | toCouncil | toHearing | stalled
  deriving DecidableEq, Repr

def route (noticesDone protestFiled : Bool) : Route :=
  if protestFiled then .toHearing else if noticesDone then .toCouncil else .stalled

/-- § 28-303(m): the hearing officer recommends if the filing, size and
curbside-parking criteria are met and harm is shown. -/
def recommend (filingOk : Bool) (blockfaces : Nat) (curbsideEnough harmShown : Bool) : Bool :=
  filingOk && sizeOk blockfaces && curbsideEnough && harmShown

/-- § 28-303(n), (o): hearing notice "at least 15 days prior"; one continuance
"not ... more than 15 days"; final action "not later than the sixtieth day". -/
def hearingNoticeOk (days : Nat) : Bool := 15 ≤ days
def continuanceOk (days : Nat) : Bool := days ≤ 15

/-- Days from filing to final action when the director's notice takes its full
10 days and the protest window its full 20: the hearing the day after the
window closes, its notice sent within the window. -/
def earlyNoticeFinalAction : Nat := 10 + 20 + 1

/-- The same when the 15-day hearing notice is only sent once the window closes. -/
def lateNoticeFinalAction : Nat := 10 + 20 + 1 + 15

/-- § 28-303(n)(3): final action "not later than the sixtieth day ... unless
the hearing date is extended pursuant to subsection (o)". -/
def withinSixty (day : Nat) (continued : Bool) : Bool := continued || day ≤ 60

/-- § 28-303(r): in force for 20 years. -/
def designationInForce (yearsSinceEffective : Nat) (repealed : Bool) : Bool :=
  yearsSinceEffective < 20 && !repealed

/-- § 28-303(s): no refiling "within the six months following the date of such
denial", unless the director waives it. § 1-2: calendar months; the same date
six months on is still within. -/
def refilingAllowed (denied filed : Day) (waived : Bool) : Bool :=
  (plusMonths denied 6).n < filed.n || waived

/-- Denied 1 January 2027, refiling opens on 2 July; denied 1 July, 31 December
is still too soon. -/
example : refilingAllowed (date 2027 1 1) (date 2027 7 1) false = false ∧
    refilingAllowed (date 2027 1 1) (date 2027 7 2) false = true ∧
    refilingAllowed (date 2027 7 1) (date 2027 12 31) false = false ∧
    refilingAllowed (date 2027 7 1) (date 2027 12 31) true = true := by decide

/-- Subsection letters of § 28-303 near the reference. -/
inductive Sub303 where
  | k | l | m
  deriving DecidableEq, Repr

def sub303Is : Sub303 → String
  | .k => "approval by director" | .l => "public hearing; hearing officer" | .m => "approval criteria"

/-- § 28-303(h)(3)b. says "subsection (1)"; there is no subsection (1), and the
letter that names referral to a hearing officer is (l). -/
def referralIntended : Sub303 := .l
def referralAsPrinted : String := "(1)"

/-! ## 4. Statements and proofs -/

theorem hearing_reference_is_l :
    sub303Is referralIntended = "public hearing; hearing officer" ∧ referralAsPrinted ≠ "(l)" := by
  decide

theorem sixty_days_feasible :
    earlyNoticeFinalAction = 31 ∧ lateNoticeFinalAction = 46 ∧
    withinSixty lateNoticeFinalAction false = true := by decide

/-- A 15-day continuance takes the late schedule to day 61, which (n)(3) allows. -/
theorem continuance_is_excepted :
    lateNoticeFinalAction + 15 = 61 ∧ withinSixty 61 true = true ∧ withinSixty 61 false = false := by
  decide

/-- With "truck" and "trailer" on the list, every truck and trailer is a
vehicle or equipment whatever its axles or length. -/
theorem size_qualifiers_vacuous (axles len : Nat) (truck trailer : Bool) (h : (truck || trailer) = true) :
    isVehicleOrEquipment (truck || trailer) axles len truck trailer = true := by
  simp [isVehicleOrEquipment, h]

/-- A pickup on the side lawn in a designated area is an offense; on the
driveway it is not. -/
example : parkingOffense true false .sideYardUnimproved = true ∧
    parkingOffense true false .driveway = false ∧ parkingOffense false false .frontYardUnimproved = false := by
  decide

/-- 60 of 100 owners is enough; 59 is not. -/
example : petitionOk 60 100 = true ∧ petitionOk 59 100 = false := by decide

/-- The size clauses alone: a three-axle truck is covered; a 20-foot trailer
would not be by size alone (but trailers are listed). -/
example : isVehicleOrEquipment false 3 0 true false = true ∧
    isVehicleOrEquipment false 0 20 false true = false ∧ isVehicleOrEquipment false 0 21 false true = true := by
  decide

/-- A month on the lawn: up to $4,500. -/
example : maxFineForDays 30 = dollars 4_500 := by decide

/-- A protest sends the matter to a hearing whatever else happened. -/
theorem protest_means_hearing (n : Bool) : route n true = .toHearing := by
  simp [route]

end TxLaw.Rules.Houston.Ch28ResidentialParking
