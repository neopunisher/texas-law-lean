import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XIX: donation boxes

Written from the printed code (Supplement No. 92), §§ 28-631 to 28-657: the
permit for each unattended donation box, the placement rules (25 feet from the
right-of-way, 125 cubic feet, one box per property or two with more than 300
feet of frontage), revocation and appeal, abatement on five business days'
notice, emergency abatement without notice, and the two fines ($100–$500,
and up to $2,000 for the emergency nuisances).

What the text leaves open, each stated as a theorem:

* **Who must act "within 30 calendar days"?** § 28-643(d): "The hearing shall
  be conducted by a hearing officer appointed by the administrator within 30
  calendar days after receipt of a request." The limit can bind the hearing
  or only the appointment (`CaseLaw.hearingDeadline`;
  `hearing_readings_differ`). The parallel § 28-657(b) says plainly that the
  hearing "shall be scheduled not later than 30 calendar days after receipt",
  which favours the reading that binds the hearing.
* **The fines fit state caps** only because the emergency nuisances are public
  health and sanitation rules (Local Government Code § 54.001(b)(1))
  (`emergency_fine_fits_health_cap`).
* **The right-of-way rule is subsumed.** A box at least 25 feet from the
  adjacent right-of-way (§ 28-651(7)) is never in it (§ 28-651(4))
  (`setback_implies_off_row`).

Not modelled: the application contents (§ 28-641(a)), indemnity (§ 28-644),
the liens (§ 28-656(d)), and judgment calls such as whether a box is "a hazard
for drivers" (Bool inputs). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28DonationBoxes

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State law the article relies on. -/
def cites : List (Code × String) := [(.BC, "17.922"), (.HS, "342.006"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-631", "28-632", "28-633", "28-634", "28-641", "28-643", "28-651", "28-656", "28-657"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Offenses and fines: §§ 28-632 to 28-634, 28-657(c) -/

/-- §§ 28-632, 28-633: placing, maintaining, or allowing an unpermitted box. -/
def offense (placesOrAllows permitted : Bool) : Bool := placesOrAllows && !permitted

/-- § 28-634(a): "not less than $100.00 nor more than $500.00", each day. -/
def ordinaryFineOk (d : Cents) : Bool := dollars 100 ≤ d && d ≤ dollars 500
/-- § 28-657(c): "a fine up to $2,000.00". -/
def emergencyMax : Cents := dollars 2_000

-- Local Government Code § 54.001(b): $500 in general; $2,000 for public
-- health and sanitation: `Common.stateCap`.

/-! ## 2. Placement: § 28-651 -/

/-- § 28-651(8): where "No donation box shall be permitted". -/
inductive Area8 where
  | landscapeBuffer | buildingSetback | drainageEasement | floodplain | driveway | utilityEasement
  | fireLane
  deriving DecidableEq, Repr

/-- Box facts. Distances in feet, volume in cubic feet, area in square feet. -/
structure Box where
  contactShown : Bool
  decalVisible : Bool
  itemsListed : Bool
  inRightOfWay : Bool
  parkingSpace : Bool
  paved : Bool
  feetFromRow : Nat
  /-- the § 28-651(8) place the box is in, if any -/
  area8 : Option Area8
  inVisibilityTriangle : Bool
  volumeCuFt : Nat
  footprintSqFt : Nat
  metal : Bool
  itemsOutside : Bool
  /-- insurance, in cents -/
  insurance : Cents
  /-- § 28-651(17): "The city shall be listed as an additional insured" -/
  cityAdditionalInsured : Bool
  /-- § 28-651(14): an "other material that will reduce the possibility of
  arson, degradation resulting from exposure to the elements, and vandalism" -/
  otherMaterialReducesRisks : Bool := false

/-- § 28-651(1)–(10), (14), (15), (17). -/
def placementOk (b : Box) : Bool :=
  b.contactShown && b.decalVisible && b.itemsListed && !b.inRightOfWay && b.parkingSpace && b.paved &&
    25 ≤ b.feetFromRow && b.area8.isNone && !b.inVisibilityTriangle && b.volumeCuFt ≤ 125 &&
    b.footprintSqFt ≤ 50 && (b.metal || b.otherMaterialReducesRisks) && !b.itemsOutside &&
    dollars 1_000_000 ≤ b.insurance && b.cityAdditionalInsured

/-- § 28-651(11): one box per property; two with "more than 300 feet of road
frontage", side by side "no more than 12 inches" apart. -/
def countOk (boxes frontageFt separationIn : Nat) : Bool :=
  boxes ≤ 1 || (boxes == 2 && 300 < frontageFt && separationIn ≤ 12)

/-- Distance from the right-of-way, 0 if inside it. -/
def inRowByDistance (feetFromRow : Nat) : Bool := feetFromRow == 0

/-! ## 3. Permits: §§ 28-641 to 28-643 -/

/-- § 28-641(b): changes reported "within ten days". -/
def supplementTimely (days : Nat) : Bool := days ≤ 10

/-- § 28-643(b)(4): revocable after 180 days of disuse. -/
def revocableForDisuse (days : Nat) : Bool := 180 ≤ days

/-- § 28-643(e): a permit revoked "for violation of this article ... shall not
be reissued within the one-year period following the date that the permit was
revoked". § 1-2: a calendar year; the day of revocation is not in it, so the
anniversary still is. **A choice:** after a revocation on 29 February the
period ends 28 February (`plusYears`). -/
def reissueAllowed (revoked : Day) (forViolation : Bool) (reissue : Day) : Bool :=
  !forViolation || decide (plusYears revoked 1 < reissue)

/-- § 28-643(d): request "within 20 calendar days"; decision mailed "in no event
more than 30 calendar days" after the hearing. -/
def appealTimely (days : Nat) : Bool := days ≤ 20

/-- The two readings of § 28-643(d)'s 30 days: day of the hearing allowed. -/
def hearingTimelyStrict (hearingDay : Nat) : Bool := hearingDay ≤ 30
def hearingTimelyLoose (appointmentDay _hearingDay : Nat) : Bool := appointmentDay ≤ 30

/-! ## 4. Abatement: §§ 28-656, 28-657 -/

/-- § 28-656(b): the city may abate if "a landowner or operator fails to remove
or abate a violation of this article within five business days" of notice;
(c) at once for a box without the landowner's consent or blocking the
right-of-way; § 28-657 at once for an emergency nuisance.
`abatedOnBusinessDay`: the business day after notice on which the landowner or
operator removed or abated it, if they have. -/
def cityMayAbate (businessDaysSinceNotice : Nat) (noConsentOrBlocking emergency : Bool)
    (abatedOnBusinessDay : Option Nat) : Bool :=
  noConsentOrBlocking || emergency ||
    (5 < businessDaysSinceNotice && !(abatedOnBusinessDay.any (· ≤ 5)))

/-- § 28-656(e), 28-657(e): unclaimed 30 days after removal, disposal. -/
def mayDispose (daysSinceRemoval : Nat) (retrievedAndPaid : Bool) : Bool :=
  !retrievedAndPaid && 30 < daysSinceRemoval

/-- § 28-657(b): notice within ten business days after emergency abatement;
hearing request within 20 days; hearing within 30 days. -/
def emergencyNoticeTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-! ## 5. Statements and proofs -/

theorem hearing_readings_differ : hearingTimelyLoose 10 45 = true ∧ hearingTimelyStrict 45 = false := by
  decide

theorem emergency_fine_fits_health_cap :
    emergencyMax ≤ stateCap .publicHealthSanitation ∧ ¬ emergencyMax ≤ stateCap .ordinary := by
  decide

theorem ordinary_fine_fits (d : Cents) (h : ordinaryFineOk d = true) : d ≤ stateCap .ordinary := by
  simp only [ordinaryFineOk, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.2

theorem setback_implies_off_row (d : Nat) (h : 25 ≤ d) : inRowByDistance d = false := by
  simp [inRowByDistance]; omega

/-- Two boxes need more than 300 feet of frontage; three are never allowed. -/
example : countOk 2 301 12 = true ∧ countOk 2 300 12 = false ∧ countOk 2 400 13 = false := by decide

theorem three_never (f s : Nat) : countOk 3 f s = false := by simp [countOk]

/-- A box that meets every modelled requirement. -/
def compliantBox : Box :=
  ⟨true, true, true, false, true, true, 25, none, false, 125, 50, true, false,
    dollars 1_000_000, true, false⟩

/-- A compliant box; 24 feet from the right-of-way, in a fire lane, or with a
policy that does not name the city, it is not. -/
example :
    placementOk compliantBox = true ∧
    placementOk { compliantBox with feetFromRow := 24 } = false ∧
    placementOk { compliantBox with area8 := some .fireLane } = false ∧
    placementOk { compliantBox with cityAdditionalInsured := false } = false := by
  decide

/-- § 28-651(14): a box need not be metal if its material reduces the risks. -/
example : placementOk { compliantBox with metal := false } = false ∧
    placementOk { compliantBox with metal := false, otherMaterialReducesRisks := true } = true := by
  decide

/-- § 28-656(b): fixed on business day 2, no abatement on day 6; unfixed, or
fixed only on day 7, the city may abate. -/
example : cityMayAbate 6 false false (some 2) = false ∧ cityMayAbate 6 false false none = true ∧
    cityMayAbate 8 false false (some 7) = true ∧ cityMayAbate 5 false false none = false := by decide

/-- § 28-643(e): revoked for violation on 1 March 2027, no reissue through 1
March 2028 (366 days later); a revocation for disuse carries no bar. -/
example : reissueAllowed (date 2027 3 1) true (date 2028 3 1) = false ∧
    reissueAllowed (date 2027 3 1) true (date 2028 3 2) = true ∧
    reissueAllowed (date 2027 3 1) false (date 2027 3 31) = true := by decide

namespace CaseLaw

def hearingDeadline : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-643(d): must the revocation hearing be held within 30 calendar \
    days of the request, or need only the hearing officer be appointed in that time?"
  assumed := "Both readings are modelled (`hearingTimelyStrict`, `hearingTimelyLoose`)."

theorem hearingDeadline_settled : Settled hearingDeadline := sorry

def leapDayReissue : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-643(e): after a revocation on 29 February, does the 'one-year \
    period following' it end on 28 February or 1 March of the next year?"
  assumed := "28 February (`plusYears`), so reissue is allowed from 1 March."

theorem leapDayReissue_settled : Settled leapDayReissue := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28DonationBoxes
