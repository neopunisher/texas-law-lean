import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 10, Article III: house moving

Written from the printed code (Supplement No. 92), Chapter 10, Article III
(House Moving): Division 1 (Generally, §§ 10-48 to 10-77), Division 2 (Mover's
License, §§ 10-84 to 10-92) and Division 3 (Moving Permit, §§ 10-98 to 10-106).

What is written out: the landowner's agreement, its $3,500 security and its 30-
and 150-day deadlines, and the house repair or resale lot (§ 10-49); the mover's
$10,000 bond and $50-a-day liquidated damages (§ 10-51); the insurance minimums
(§ 10-52); the equipment, marking, lights, barricades and sign dimensions
(§§ 10-53 to 10-57, 10-62); scheduling and cancellation (§ 10-58); the 48-hour
limit (§ 10-59); police escorts (§ 10-61); the duties while moving and after
(§§ 10-65 to 10-75); the exemption (§ 10-76); the $100–$500 daily fine
(§ 10-77); the Class A and Class B licenses and their size limits (§ 10-85); the
license application, fee, inspection, issuance, transfer, expiry and suspension
(§§ 10-86 to 10-92); and the moving permit (§§ 10-98 to 10-106).

Findings, each stated as a theorem:

* **"In excess of 30 feet in width, 40 feet in length and 18 feet in height".**
  Class B covers houses that do not exceed *all three*; Class A covers the rest.
  § 10-85(a)'s special requirements for moves "in excess of" the same three
  figures, read with "and" as written, reach only houses over all three, so a
  house 35 feet wide but 30 long and 15 high needs a Class A license yet falls
  outside the special-requirements clause (`special_requirements_gap`); read
  as "any of", every Class A-only house is covered (`any_reading_matches_classA`).
  The gap has little bite: the clause is discretionary ("when deemed advisable"),
  a Class A move over the Class B size needs the official's approval anyway
  (§ 10-85(a)), and § 10-58(a) lets the official set "such other regulations and
  conditions which he may deem necessary" on any permit.
* **Cancellation at exactly 12 hours.** For a move that needs an inspector,
  § 10-58(b) allows cancellation "not less than 12 hours prior" and charges a fee
  for cancellation "less than 12 hours prior": the two meet exactly, with neither
  gap nor overlap (`cancellation_partition`).
* **The day-rate bond and the 48-hour cap.** § 10-59 caps a move at 48 hours in
  the street, so, counting a permit day as 24 hours (**a choice**: the permit
  could show calendar days, and a 48-hour move can touch three), a permit can
  show at most two days; § 10-51's "$50.00 per day
  for each day or part thereof" in excess of the permit's days then starts at
  the third day, and a house left 49 hours under a two-day permit owes $50
  (`one_hour_over_is_a_day`).
* **The annual license is not annual.** § 10-87 calls the fee "annual", but
  § 10-91 ends every license at the next December 31; a license issued on
  December 15 runs 17 days for the full fee, and the only "no proration" clause
  is the suspension one (`december_license_is_short`).
* **The escort's size test and Class B.** § 10-61 adds an escort for a house over
  22 feet wide or 40 feet long; a Class B house can never exceed 40 feet in
  length, so for Class B only width triggers it (`classB_escort_by_width_only`).

Choices, each marked "**A choice:**" where made. Not modelled: the contents of the
landowner's agreement form and the license application beyond what has a
number in it; the fee amounts (in the city fee schedule, not the Code); route
selection (§ 10-58(a)) and the building official's other judgments, which
appear as Bool inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch10HouseMoving

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for enforcing municipal ordinances, and the state
oversize-load permit § 10-100 makes a prerequisite (Transportation Code
§ 621.001 defines the vehicle terms the axle-load rule of § 10-85(b) refers to). -/
def cites : List (Code × String) := [(.LG, "54.001"), (.TN, "621.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["10-48", "10-49", "10-51", "10-52", "10-53", "10-54", "10-55", "10-56", "10-57", "10-58",
   "10-59", "10-60", "10-61", "10-62", "10-63", "10-64", "10-65", "10-66", "10-67", "10-68",
   "10-69", "10-70", "10-71", "10-72", "10-73", "10-74", "10-75", "10-76", "10-77",
   "10-84", "10-85", "10-86", "10-87", "10-88", "10-89", "10-90", "10-91", "10-92",
   "10-98", "10-99", "10-100", "10-101", "10-102", "10-103", "10-104", "10-105", "10-106"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## The house -/

/-- A house's dimensions as loaded, in feet. § 10-48(1): "House. Any building,
structure or edifice." -/
structure House where
  width : Nat
  length : Nat
  height : Nat
  plumbing : Bool
  /-- "Portable", for § 10-76 -/
  portable : Bool
  deriving DecidableEq, Repr

/-- § 10-48(2): "House moving. The transportation of a house from place to
place along or across any public street within the corporate limits", and
(4) a "street" includes "any part of the street right-of-way, including the
sidewalk area". -/
def isHouseMoving (usesStreetOrSidewalk inCity : Bool) : Bool := usesStreetOrSidewalk && inCity

/-- § 10-76: "Portable houses without plumbing facilities not more than 12 feet
in width and not exceeding 16 feet in height, when loaded for moving, shall be
exempt from the provisions of this article." -/
def exempt (h : House) : Bool :=
  h.portable && !h.plumbing && decide (h.width ≤ 12) && decide (h.height ≤ 16)

/-! ## § 10-85: license classes -/

/-- § 10-85(b): a Class B licensee may move a house that "does not exceed 30
feet in width, 40 feet in length and 18 feet in height", with a lawful axle
load (an input). -/
def withinClassB (h : House) : Bool :=
  decide (h.width ≤ 30) && decide (h.length ≤ 40) && decide (h.height ≤ 18)

inductive LicenseClass where
  | A | B
  deriving DecidableEq, Repr

/-- § 10-85(a), (b): the license may move the house. Class A moves everything
Class B may, and houses over the Class B size "where the building official
approves the move". -/
def mayMove (c : LicenseClass) (h : House) (axleLawful officialApproves : Bool) : Bool :=
  match c with
  | .B => withinClassB h && axleLawful
  | .A => if withinClassB h then axleLawful else officialApproves

/-- § 10-85(a): "Special requirements for moves in excess of 30 feet in width,
40 feet in length and 18 feet in height", read with "and" as written: over all
three. -/
def specialRequirementsAnd (h : House) : Bool :=
  decide (30 < h.width) && decide (40 < h.length) && decide (18 < h.height)

/-- The same, read as "any of the three". -/
def specialRequirementsAny (h : House) : Bool := !withinClassB h

/-- A house 35 feet wide, 30 long and 15 high is over the Class B size, so it
needs a Class A license, but it is not over all three figures. -/
theorem special_requirements_gap :
    let h : House := ⟨35, 30, 15, false, false⟩
    withinClassB h = false ∧ specialRequirementsAnd h = false ∧ specialRequirementsAny h = true := by
  decide

/-- Read as "any of", the special-requirements clause reaches exactly the
houses outside Class B. -/
theorem any_reading_matches_classA (h : House) :
    specialRequirementsAny h = true ↔ withinClassB h = false := by
  simp [specialRequirementsAny]

/-- Read with "and", it never reaches a Class B house. -/
theorem and_reading_never_classB (h : House) (hb : withinClassB h = true) :
    specialRequirementsAnd h = false := by
  simp [withinClassB, specialRequirementsAnd] at *; omega

/-- A Class A license reaches every house a Class B license reaches. -/
theorem classA_covers_classB (h : House) (ax ap : Bool) (hb : mayMove .B h ax ap = true) :
    mayMove .A h ax ap = true := by
  simp [mayMove] at *; simp [hb.1, hb.2]

/-! ## § 10-61: police escorts -/

/-- § 10-61: one off-duty officer for every move, and "one additional off-duty
police officer escort" "When the house to be moved exceeds 22 feet in width or
40 feet in length". -/
def escortsRequired (h : House) : Nat :=
  if 22 < h.width ∨ 40 < h.length then 2 else 1

/-- A Class B house needs a second escort only when it is over 22 feet wide. -/
theorem classB_escort_by_width_only (h : House) (hb : withinClassB h = true) :
    escortsRequired h = 2 ↔ 22 < h.width := by
  simp [withinClassB] at hb
  unfold escortsRequired
  by_cases hw : 22 < h.width <;> simp [hw] <;> omega

example : escortsRequired ⟨22, 40, 18, true, false⟩ = 1 := by decide
example : escortsRequired ⟨23, 30, 12, true, false⟩ = 2 := by decide

/-! ## § 10-49: the landowner's agreement and the house repair or resale lot -/

/-- § 10-49(a): "The bond shall be in the sum of $3,500.00"; a cashier's check
"in lieu" "shall be in the amount of $3,500.00". In cents. -/
def landownerSecurity : Cents := 3_500_00

/-- § 10-49(a)(1): permits applied for "within 30 calendar days after the
building is moved onto the property"; (2) brought into compliance "within 150
calendar days", which no permit extends. Days after the move. -/
def landownerInDefault (daysSinceMove : Nat) (permitsApplied compliant : Bool) : Bool :=
  (30 < daysSinceMove && !permitsApplied) || (150 < daysSinceMove && !compliant)

/-- On day 31 without permits the owner is in default, though 119 days of the
repair period remain. -/
example : landownerInDefault 31 false false = true := by decide
example : landownerInDefault 30 false false = false := by decide
example : landownerInDefault 151 true false = true := by decide

/-- The two deadlines are consistent: 30 days to apply leaves 120 to finish. -/
theorem deadlines_consistent : 30 < 150 ∧ 150 - 30 = 120 := by decide

/-- § 10-49(a)(3): until permanently occupied, a person must not be able to
enter "without the use of force through unlocked doors or unsecured openings",
except when the owner or repairers "are in actual attendance". -/
def unsecuredViolation (permanentlyOccupied enterableWithoutForce attended : Bool) : Bool :=
  !permanentlyOccupied && enterableWithoutForce && !attended

/-- § 10-49(d): a "house repair or resale lot": (1) "15,000 square feet or more
in area"; (2) suitable for repair or display (a judgment, an input); (3) no
deed-restriction violation (an input). -/
def isRepairLot (squareFeet : Nat) (suitable noRestrictionViolation : Bool) : Bool :=
  decide (15_000 ≤ squareFeet) && suitable && noRestrictionViolation

/-- § 10-49(d): the section does not apply to a move onto a licensed repair or
resale lot, or of "portable school buildings moved onto the property of an
independent school district". -/
def section10_49Applies (ontoLicensedLot portableSchoolToISD : Bool) : Bool :=
  !ontoLicensedLot && !portableSchoolToISD

/-- § 10-49(e)(7): "No part of a building on a house repair or resale lot shall
either be closer to any other building on such lot than six feet or be closer
than three feet to any property line." Inches. -/
def lotSpacingOk (inchesToNearestBuilding inchesToPropertyLine : Nat) : Bool :=
  decide (72 ≤ inchesToNearestBuilding) && decide (36 ≤ inchesToPropertyLine)

example : lotSpacingOk 72 36 = true ∧ lotSpacingOk 71 36 = false ∧ lotSpacingOk 72 35 = false := by
  decide

/-- Where the building is going, and what the owner of that land has done. -/
structure Destination where
  ontoLicensedLot : Bool
  portableSchoolToISD : Bool
  /-- the landowner's agreement "on a form approved by the building official" is
  completed -/
  agreementCompleted : Bool
  /-- the amount of the cashier's check delivered to the city, 0 if none -/
  cashiersCheck : Cents
  /-- the sum of the surety bond posted, 0 if none -/
  bond : Cents
  deriving DecidableEq, Repr

/-- § 10-49(a), (d): "No permit shall be issued to move any building, and no
building shall be moved onto any property in the city, unless the owner of the
land ... has completed a landowner's agreement ... and has delivered a cashier's
check ... or has posted a bond", each of $3,500; (d) takes the moves of
`section10_49Applies` out of the section. -/
def Destination.ok (d : Destination) : Bool :=
  !section10_49Applies d.ontoLicensedLot d.portableSchoolToISD ||
  (d.agreementCompleted &&
    (decide (landownerSecurity ≤ d.cashiersCheck) || decide (landownerSecurity ≤ d.bond)))

/-- An agreement with no security, security with no agreement, and two halves of
the security all fail; a bond or a check does; a licensed lot needs neither. -/
example : Destination.ok ⟨false, false, true, 0, 0⟩ = false ∧
    Destination.ok ⟨false, false, false, 0, 3_500_00⟩ = false ∧
    Destination.ok ⟨false, false, true, 1_750_00, 1_750_00⟩ = false ∧
    Destination.ok ⟨false, false, true, 0, 3_500_00⟩ = true ∧
    Destination.ok ⟨false, false, true, 3_500_00, 0⟩ = true ∧
    Destination.ok ⟨true, false, false, 0, 0⟩ = true := by decide

/-- § 10-49(e)(4): a repair-lot license "shall expire one year from the date of
its issuance". § 1-2: "year" means a calendar year. **A choice:** the license
is good through the anniversary of issuance (28 February for one issued on
29 February, as `plusYears` counts). -/
def repairLotLicenseValid (issued today : Day) : Bool :=
  decide (issued ≤ today ∧ today ≤ plusYears issued 1)

/- The year from 1 March 2027 takes in 29 February 2028 and is 366 days. -/
example : repairLotLicenseValid (date 2027 3 1) (date 2028 3 1) = true ∧
    repairLotLicenseValid (date 2027 3 1) (date 2028 3 2) = false ∧
    repairLotLicenseValid (date 2028 2 29) (date 2029 3 1) = false := by decide

/-! ## §§ 10-51, 10-52: the mover's bond and insurance -/

/-- § 10-51(a): the licensee's bond "shall be in the sum of $10,000.00". Cents. -/
def moverBond : Cents := 10_000_00

/-- § 10-51(a): liquidated damages of "$50.00 per day for each day or part
thereof that any house ... shall remain on any street ... in excess of the
number of days shown in the house moving permit". Hours in the street, days on
the permit; result in cents. A minimum: the city may prove more. **A choice:** a
permit day is a 24-hour block from the start of the move, not a calendar day. -/
def liquidatedDamages (hoursInStreet permitDays : Nat) : Cents :=
  let excessHours := hoursInStreet - 24 * permitDays
  50_00 * ((excessHours + 23) / 24)

/-- § 10-59: "No move ... shall last for a period of time in excess of 48 hours". -/
def maxHoursInStreet : Nat := 48

/-- § 10-59 caps the permit at two days. -/
def permitDaysOk (permitDays : Nat) : Bool := 24 * permitDays ≤ maxHoursInStreet

/-- One hour over a two-day permit is a whole day: $50. -/
theorem one_hour_over_is_a_day :
    permitDaysOk 2 = true ∧ permitDaysOk 3 = false ∧
    liquidatedDamages 49 2 = 50_00 ∧ liquidatedDamages 48 2 = 0 ∧ liquidatedDamages 73 2 = 100_00 := by
  decide

/-- No damages accrue within the permit's days. -/
theorem no_damages_within_permit (h d : Nat) (hle : h ≤ 24 * d) : liquidatedDamages h d = 0 := by
  simp only [liquidatedDamages]
  have : h - 24 * d = 0 := by omega
  simp [this]

/-- § 10-52: minimum liability insurance, in cents: $50,000 for one person,
$100,000 for more than one person in one accident, $25,000 property damage;
and "not less than ten days" written notice of cancellation. -/
structure Policy where
  perPerson : Cents
  perAccident : Cents
  property : Cents
  cancellationNoticeDays : Nat
  inForce : Bool
  deriving DecidableEq, Repr

def Policy.sufficient (p : Policy) : Bool :=
  decide (dollars 50_000 ≤ p.perPerson) && decide (dollars 100_000 ≤ p.perAccident) &&
  decide (dollars 25_000 ≤ p.property) && decide (10 ≤ p.cancellationNoticeDays) && p.inForce

/-- The statutory minimums are consistent: the per-accident figure covers two
persons at the per-person figure. -/
theorem insurance_minimums_add_up : 2 * dollars 50_000 = dollars 100_000 := by decide

/-! ## §§ 10-53 to 10-57, 10-62: equipment and warnings -/

/-- § 10-54: equipment "plainly marked in letters not less than four inches in
height". Inches. -/
def markingOk (letterInches : Nat) : Bool := 4 ≤ letterInches

/-- § 10-55: lights "at least four inches in diameter", the rear pair "not less
than three feet nor more than six feet from the ground". Inches. -/
def rearLightOk (diameterInches heightInches : Nat) : Bool :=
  decide (4 ≤ diameterInches) && decide (36 ≤ heightInches) && decide (heightInches ≤ 72)

/-- § 10-55: the lights required: "two units to each side on the back", "one on
each side in the center of the load", and "comparable lights ... across the
front" (at least one). -/
def lightsCountOk (rearPerSide centerPerSide front : Nat) : Bool :=
  decide (2 ≤ rearPerSide) && decide (1 ≤ centerPerSide) && decide (1 ≤ front)

/-- § 10-56: barricades and warning lights wherever the house "is stopped on any
public street right-of-way for any period of time in excess of ten minutes". -/
def barricadesRequired (minutesStopped : Nat) : Bool := 10 < minutesStopped

/-- § 10-53: no move with equipment not "registered with the city and inspected
and a certificate of compliance obtained therefor pursuant to section 10-88". -/
def equipmentOk (registered inspected certified : Bool) : Bool := registered && inspected && certified

/-- § 10-57: the building official may add required safety equipment; the
move must carry what the article and the official require. -/
def safetyEquipmentOk (articleItems officialItems : Bool) : Bool := articleItems && officialItems

/-- § 10-62: the secondary escort's sign: 20 inches wide, 12 high, "more than
six feet above the ground", carried "200 feet to 500 feet behind the house".
Inches above ground; feet behind. -/
def secondarySignOk (widthIn heightIn aboveGroundIn feetBehind : Nat) : Bool :=
  decide (widthIn = 20) && decide (heightIn = 12) && decide (72 < aboveGroundIn) &&
  decide (200 ≤ feetBehind) && decide (feetBehind ≤ 500)

/-- § 10-62: a secondary escort is required where "the contour of the road
requires it, in the opinion of the building official", unless the official
authorizes another procedure. -/
def secondaryEscortRequired (contourRequires otherProcedureAuthorized : Bool) : Bool :=
  contourRequires && !otherProcedureAuthorized

/-- The § 10-55 rear lights stop at six feet, and the § 10-62 sign must be above
six feet: a rear light and the sign never sit at the same height. § 10-55 sets no
height for the center or front lights. -/
theorem light_and_sign_heights_disjoint (h : Nat) :
    ¬ (rearLightOk 4 h = true ∧ secondarySignOk 20 12 h 300 = true) := by
  simp only [rearLightOk, secondarySignOk]; intro ⟨h1, h2⟩; simp at h1 h2; omega

/-! ## § 10-58: scheduling -/

/-! All of § 10-58(b) is about a move "When it is required by the provisions of
this article that an inspector be present" (`inspectorRequired`, § 10-63);
`inspector` says that this is such a move. -/

/-- § 10-58(b): the request for a moving time "shall be made at least 24 hours
prior to the moving time". Hours before. A move with no inspector needs none. -/
def requestTimely (inspector : Bool) (hoursBefore : Nat) : Bool := !inspector || 24 ≤ hoursBefore

/-- § 10-58(b): the additional fee is owed before another time is assigned if "a
scheduled house moving has not been completed within the time assigned", or
"such scheduled house moving is cancelled by the licensee less than 12 hours
prior", unless that "resulted from inclement weather". -/
def rescheduleFeeOwed (inspector notCompleted cancelled : Bool) (hoursBeforeCancel : Nat)
    (weather : Bool) : Bool :=
  inspector && (notCompleted || (cancelled && decide (hoursBeforeCancel < 12))) && !weather

/-- § 10-58(b): a cancellation "given not less than 12 hours prior" is allowed;
the subsection charges nothing for cancelling a move with no inspector. -/
def cancellationFree (inspector : Bool) (hoursBefore : Nat) : Bool := !inspector || 12 ≤ hoursBefore

/-- Every cancellation is either free or charged, never both, with 12 hours
exactly on the free side. -/
theorem cancellation_partition (insp : Bool) (h : Nat) :
    (cancellationFree insp h = true) ≠ (rescheduleFeeOwed insp false true h false = true) := by
  cases insp <;> simp [cancellationFree, rescheduleFeeOwed]; omega

example : rescheduleFeeOwed true false true 11 true = false := by decide
/-- No inspector: a cancellation 5 hours ahead costs nothing. -/
example : rescheduleFeeOwed false false true 5 false = false ∧
    rescheduleFeeOwed true false true 5 false = true := by decide

/-- § 10-58(a): "Any deviation from such routes and hours shall constitute an
offense"; (c) unless the change was authorized and all concerned parties
notified before the deviation. -/
def deviationOffense (deviated authorized partiesNotified : Bool) : Bool :=
  deviated && !(authorized && partiesNotified)

/-! ## § 10-59, §§ 10-65 to 10-67: time in the street -/

/-- § 10-59: the move breaks the 48-hour limit. -/
def overTime (hours : Nat) : Bool := maxHoursInStreet < hours

/-- § 10-65: the licensee "shall make every reasonable effort to keep it
continuously in motion"; stops caused by "accidents, breakdowns for which the
licensee has not been negligent, or acts of God" are excused. `reasonableEffort`
is a judgment, taken as an input. -/
def motionViolation (stopped reasonableEffort excused : Bool) : Bool :=
  stopped && !reasonableEffort && !excused

/-- § 10-66: "No house ... shall be left unattended on any public street". -/
def unattendedViolation (onStreet attended : Bool) : Bool := onStreet && !attended

/-- § 10-67: the building official may remove a house left in the street when
the mover "is not proceeding with all diligence, or without reasonable
likelihood of success"; the licensee pays. Judgments, taken as inputs. -/
def cityMayRemove (leftInStreet diligent likelySuccess : Bool) : Bool :=
  leftInStreet && (!diligent || !likelySuccess)

/-! ## §§ 10-60, 10-63, 10-64, 10-68 to 10-73: duties around the move -/

/-- § 10-60: the route "physically inspected prior to each haul". -/
def routeInspected (inspectedBeforeHaul : Bool) : Bool := inspectedBeforeHaul

/-- § 10-63: an inspector only if "the building official determines that special
circumstances exist". -/
def inspectorRequired (specialCircumstances : Bool) : Bool := specialCircumstances

/-- § 10-64: the police escort, or the inspector "if present", may stop the house
to inspect rigging, trucks and lighting. -/
def mayStopToInspect (isEscort isInspector inspectorPresent : Bool) : Bool :=
  isEscort || (isInspector && inspectorPresent)

/-- §§ 10-68, 10-70, 10-71: disconnecting a utility connection, removing a pole
or wire, or cutting a parkway tree or branch, each unlawful without the owner's
(or the parks director's) consent. -/
def consentViolation (acted consented : Bool) : Bool := acted && !consented

/-- § 10-69: the sewer line disconnected outside the property line and plugged
"by a licensed plumber" "prior to the issuance of a moving permit". -/
def sewerReady (disconnectedOutsideLine plugged byLicensedPlumber : Bool) : Bool :=
  disconnectedOutsideLine && plugged && byLicensedPlumber

/-- §§ 10-72, 10-73: the licensee must remove equipment, cribbing and debris
from the vacated land, and trash deposited on public property. -/
def cleanupDone (vacatedLotClear publicPropertyClear : Bool) : Bool :=
  vacatedLotClear && publicPropertyClear

/-! ## §§ 10-74, 10-75: after the move -/

/-- § 10-74(a): the licensee "shall proceed within two days from the date of
such notification to begin the work of repairing the damage". (b): if not, or if
the work does not go promptly or satisfactorily, the building official may have
the damage repaired and certify the amount, which is then presumed correct.
These are the grounds for that certificate route; days after the notice. -/
def repairOnDefault (daysSinceNotice : Nat) (begun proceedingPromptly satisfactory : Bool) : Bool :=
  (decide (2 < daysSinceNotice) && !begun) || !proceedingPromptly || !satisfactory

/-- § 10-74(c): "Notwithstanding the foregoing provisions, the city may, as an
alternative, and at the city's option, make or cause to be made repairs to its
property damaged by the licensee", at the licensee's reasonable cost. No default
is needed. -/
def cityMayRepair (licenseeDamaged : Bool) : Bool := licenseeDamaged

/-- The day after the notice, work not yet begun and no default: no certificate
route yet, but the city may still make the repairs. -/
example : repairOnDefault 1 false true true = false ∧ cityMayRepair true = true := by decide

/-- § 10-74(d): the escort officers' names are due "On the day following the
moving of a house", or, if that day is "a Saturday, Sunday or holiday", "on the
next regular business day". -/
def escortReportDue (holiday : Holidays) (moveDay : Day) : Day :=
  (moveDay.plus 1).rollPast fun d => !isBusinessDay holiday d

/-- A move on Friday, March 6, 2026: the names are due Monday, March 9. A move on
Tuesday, March 3: Wednesday. -/
example : escortReportDue noHolidays (date 2026 3 6) = date 2026 3 9 ∧
    escortReportDue noHolidays (date 2026 3 3) = date 2026 3 4 := by decide

/-- § 10-75: a move completion certificate only after the move is complete, all
inspections made, approval given, and damaged public property repaired. -/
def completionCertificate (complete inspected approved repaired : Bool) : Bool :=
  complete && inspected && approved && repaired

/-! ## § 10-77: the penalty -/

/-- § 10-77: "fined not less than $100.00 nor more than $500.00 and each day's
violation shall constitute a separate offense". Cents, for `days` days. -/
def fineRange (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)

/-- The § 10-77 ceiling equals the § 1-6(a) general ceiling, so § 1-6(b)'s
culpable-mental-state rule (for fines "exceeding $500.00") does not reach it. -/
theorem fine_within_general (d : Nat) :
    (fineRange d).2 = generalMaxFine d ∧ knowledgeRequired (fineRange 1).2 false = false :=
  ⟨rfl, rfl⟩

example : fineRange 3 = (dollars 300, dollars 1_500) := by decide

/-! ## Division 2: the mover's license -/

/-- § 10-84: unlawful to move a house along or across a public street without
the required classification of license. An exempt house (§ 10-76) needs none. -/
def licenseViolation (h : House) (held : Option LicenseClass) (axle approves : Bool) : Bool :=
  !exempt h &&
  match held with
  | none => true
  | some c => !mayMove c h axle approves

/-- An exempt portable house needs no license at all. -/
example : licenseViolation ⟨12, 30, 16, false, true⟩ none true false = false := by decide
/-- One foot wider and it does. -/
example : licenseViolation ⟨13, 30, 16, false, true⟩ none true false = true := by decide

/-- § 10-86(1)–(5): the application's parts: names and addresses, the statement
of having read the article, the class, the signature by the right person, and
other information required. -/
def applicationComplete (names readStatement classStated signedProperly other : Bool) : Bool :=
  names && readStatement && classStated && signedProperly && other

/-- § 10-87: the fee is paid with the application, and "No part of this fee
shall be refunded whether or not a license is granted". Refund in cents. -/
def licenseFeeRefund (_granted : Bool) : Cents := 0

/-- § 10-88, § 10-89: a license issues only when the equipment is "safe and
adequate and in compliance", the official finds the applicant entitled, the
bond is delivered, and the insurance requirement is met. -/
def licenseIssues (equipmentOk entitled bondDelivered : Bool) (p : Policy) : Bool :=
  equipmentOk && entitled && bondDelivered && p.sufficient

/-- §§ 10-90, 10-105, 10-49(e)(5): licenses and permits are "personal" and
"not transferable". -/
def transferable : Bool := false

/-- § 10-91: a license expires "at midnight the following December thirty-first".
Days of validity, counting the day of issue, of a license issued in `year`.
**A choice:** "the following December thirty-first" is the next December 31 on
or after issue. -/
def licenseDays (year : Nat) (issued : Day) : Nat := daysBetween issued (date year 12 31) + 1

/-- A license issued December 15 lasts 17 days in every year; one issued January 1
lasts the year, 365 days or 366 in a leap year. The fee is the same. -/
theorem december_license_is_short : (∀ y, licenseDays y (date y 12 15) = 17) ∧
    licenseDays 2026 (date 2026 1 1) = 365 ∧ licenseDays 2028 (date 2028 1 1) = 366 := by
  refine ⟨fun y => ?_, by decide, by decide⟩
  have e : (date y 12 31).n = (date y 12 15).n + 16 := by
    simp [Date.date_n]
  simp only [licenseDays, daysBetween]
  omega

/-- § 10-91: renewal requires the license not revoked, not under suspension, the
fee paid, the bond kept in force and the insurance kept. -/
def mayRenew (revoked suspended feePaid bondInForce insured : Bool) : Bool :=
  !revoked && !suspended && feePaid && bondInForce && insured

/-- § 10-92: suspension or revocation after a public hearing, on a "materially
false statement" or a violation of the article; and it "shall not bar a
prosecution for the same offense". -/
def maySuspend (hearingHeld noticeGiven falseStatement violation : Bool) : Bool :=
  hearingHeld && noticeGiven && (falseStatement || violation)

/-! ## Division 3: the moving permit -/

/-- § 10-98: apply "at least three days prior to the date upon which it is
desired to make such move". Days before. -/
def permitApplicationTimely (daysBefore : Nat) : Bool := 3 ≤ daysBefore

/-- The 3-day permit lead time and the 24-hour scheduling request of § 10-58(b)
fit: any timely permit application leaves room for a timely request. -/
theorem lead_times_fit (insp : Bool) (d : Nat) (h : permitApplicationTimely d = true) :
    requestTimely insp (24 * d) = true := by
  cases insp <;> simp [permitApplicationTimely, requestTimely] at *; omega

/-- § 10-99(b): moving "without first having secured a permit", the fee "shall
be doubled"; (c) an emergency move needing an inspector adds a special fee.
Fees in cents, from the fee schedule. -/
def permitFee (base inspectionFee specialFee : Cents) (inspector movedWithoutPermit emergency : Bool) :
    Cents :=
  (if movedWithoutPermit then 2 * base else base) +
  (if inspector then inspectionFee else 0) +
  (if emergency && inspector then specialFee else 0)

/-- §§ 10-100 to 10-102: the permit issues when any required TxDOT permit was
first obtained, fire, police and parks were notified, the application is in
order, the sewer is plugged (§ 10-69), the license holder is insured (§ 10-52),
and the landowner's agreement and security are in (§ 10-49(a), (d)). -/
def permitIssues (txdot notified inOrder sewer : Bool) (p : Policy) (dest : Destination) : Bool :=
  txdot && notified && inOrder && sewer && p.sufficient && dest.ok

/-- Everything else in order: an ordinary lot with no agreement or security gets
no permit (§ 10-49(a)); with them, or onto a licensed lot, it does. -/
example :
    let p : Policy := ⟨dollars 50_000, dollars 100_000, dollars 25_000, 10, true⟩
    permitIssues true true true true p ⟨false, false, false, 0, 0⟩ = false ∧
    permitIssues true true true true p ⟨false, false, true, 0, 3_500_00⟩ = true ∧
    permitIssues true true true true p ⟨true, false, false, 0, 0⟩ = true := by decide

/-- § 10-103(1)–(9): nine things each permit shows. -/
def permitContentsCount : Nat := 9

/-- § 10-104: "no house shall be moved unless such copy and the job card are
posted thereon". -/
def postingOk (permitPosted jobCardPosted : Bool) : Bool := permitPosted && jobCardPosted

/-- § 10-106: accepting a permit is "a binding obligation and contract" to
comply; so a permittee's violation is also a breach. -/
def breachOfPermit (accepted violated : Bool) : Bool := accepted && violated

/-- Insurance lapsed: no permit, whatever else is in order (§ 10-52, last sentence). -/
theorem no_permit_without_insurance (p : Policy) (h : p.inForce = false) (a b c d : Bool)
    (dest : Destination) : permitIssues a b c d p dest = false := by
  simp [permitIssues, Policy.sufficient, h]

/-- Outside the § 10-49(d) moves, no agreement means no permit. -/
theorem no_permit_without_agreement (dest : Destination) (h : dest.agreementCompleted = false)
    (hs : section10_49Applies dest.ontoLicensedLot dest.portableSchoolToISD = true)
    (a b c d : Bool) (p : Policy) : permitIssues a b c d p dest = false := by
  simp [permitIssues, Destination.ok, h, hs]

/-! ### Questions for case law -/

namespace CaseLaw

def specialRequirementsConjunctive : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 10-85(a): do the special requirements for moves 'in excess \
    of 30 feet in width, 40 feet in length and 18 feet in height' reach a house over any \
    one of those figures, or only one over all three?"
  assumed := "Both readings are modelled (`specialRequirementsAnd`, \
    `specialRequirementsAny`); neither is taken as the law."

def followingDecember : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 10-91: does a license issued on December 31 expire that \
    midnight, or at the end of the next year ('the following December thirty-first')?"
  assumed := "The next December 31 on or after issue (`licenseDays`)."

def repairLotYear : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 10-49(e)(4): is a repair-lot license that 'shall expire one year \
    from the date of its issuance' still good on the anniversary, and when does one issued \
    on 29 February expire?"
  assumed := "Good through the anniversary; 28 February for a 29 February license \
    (`repairLotLicenseValid`)."

theorem repairLotYear_settled : Settled repairLotYear := sorry
theorem specialRequirementsConjunctive_settled : Settled specialRequirementsConjunctive := sorry
theorem followingDecember_settled : Settled followingDecember := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch10HouseMoving
