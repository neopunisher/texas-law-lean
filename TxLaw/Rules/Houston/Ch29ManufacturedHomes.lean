import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 29, Articles I–II: manufactured homes and recreational vehicles

Written from the printed code (Supplement No. 92; Chapter 29 as amended through
Ord. No. 2021-1037). This file covers Article I (general provisions, the
penalty) and Article II (where a manufactured home may stand, setbacks, smoke
detectors, disaster relief placements, hardship permits, placement permits, and
recreational vehicles). Articles III–VII (parks, subdivisions, sales lots, fees,
appeals) are in `Ch29ParksAndSalesLots.lean`.

Written out:

* § 29-1 the definitions the rules turn on: "sales lot" (with its exception for
  an individual showing no more than two recreational vehicles in twelve
  months), the travel trailer used as "permanent living quarters", and
  "self-contained";
* § 29-4 the ten-day limit on the time to abate; § 29-5 the fine of $100 to
  $500 a day; § 29-6 the deed-restriction declaration;
* § 29-15 the seven authorized locations and their provisos; § 29-16 the
  setbacks; § 29-17 smoke detectors; § 29-18 disaster relief placements for
  volunteer workers and their 30-month limit;
* §§ 29-20 to 29-25 hardship permits: grounds, the one-year limit, extensions,
  the ten-day appeal, the 30-day rule for temporary extensions, the fee, and the
  ten-day notice before a revocation hearing;
* §§ 29-35 to 29-41 placement permits: occupancy and utilities only after
  finalization, reconnection, the 48-hour application window that skips
  weekends and holidays, the 45-day deemed grant, finalization, and the
  reinspection fee count;
* §§ 29-55 to 29-61 recreational vehicles: where they may be, how long each
  kind may stay in a park, the floor areas, the indefinite stay of a travel
  trailer, tie-downs, and the certificate of compliance.

Findings, each stated as a theorem:

* **A small self-contained vehicle has no authorization at all.** § 29-58(a)
  lets a *self-contained* motor home, truck camper or travel trailer stay six
  months if it has 120 square feet; § 29-58(b) lets one that is *not*
  self-contained stay 30 days with only 84. A self-contained one between 84 and
  119 square feet fits neither, so it may not be used in a park at all, while a
  less equipped vehicle of the same size may (`small_self_contained_gap`).
* **A travel trailer kept as permanent quarters holds at most seven people.**
  § 29-1 limits such a trailer to under 8 by under 40 feet; § 29-58(c)(6) asks
  120 square feet for the first occupant and 30 for each other
  (`permanent_trailer_at_most_seven`).
* **A camping trailer may stay longer in a year than a motor home that is not
  self-contained.** § 29-57 allows 30 days in any six-month period; § 29-58(b)
  30 days in any twelve-month period
  (`camping_trailer_outlasts_dependent_motor_home`).
* **The 48 hours of §§ 29-38(a) and 29-61(b) can run five calendar days**, from
  Friday afternoon over a weekend and a Monday holiday to Wednesday afternoon
  (`forty_eight_hours_can_take_five_days`).
* **The penalty fits Local Government Code § 54.001.** § 29-5's $500 top is the
  state's general cap; Chapter 29 rules on public health could carry $2,000 but
  do not (`penalty_within_state_cap`).

Choices, each marked "**A choice:**" where made: periods of days are counted
with the first day left out and the last day in; "one year" in §§ 29-20 and
29-23 is twelve calendar months (§ 1-2 "year" and "month").

Not modelled: what is "safe and sanitary" (§ 29-17(a)), "serious hardship",
"significant danger" and the like, which are Bool inputs; the federal and state
standards the chapter adopts (HUD, NFPA 501-C, ANSI, TDLR); the forms and
contents of applications beyond what a rule turns on. A reading aid, not legal
advice.
-/

namespace TxLaw.Rules.Houston.Ch29ManufacturedHomes

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for enforcing a municipal ordinance and its fine caps,
and the Occupations Code definitions that replaced Article 5221f, which § 29-1
borrows for "manufactured home". -/
def cites : List (Code × String) := [(.LG, "54.001"), (.OC, "1201.003")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["29-1", "29-4", "29-5", "29-6", "29-15", "29-16", "29-17", "29-18",
   "29-20", "29-21", "29-22", "29-23", "29-24", "29-25",
   "29-35", "29-36", "29-37", "29-38", "29-39", "29-40", "29-41",
   "29-55", "29-56", "29-57", "29-58", "29-59", "29-60", "29-61"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## Article I: definitions, abatement, penalty, declaration -/

/-- § 29-1 "Sales lot": premises used by a retailer to show manufactured
homes, or "any tract of land used for showing recreational vehicles ...
excepting premises used and owned by an individual showing a recreational
vehicle which he owns and has used when such individual has not shown or sold
more than two recreational vehicles to potential customers in any twelve-month
period." -/
structure SalesLotFacts where
  retailerShowsManufacturedHomes : Bool
  showsRecreationalVehicles : Bool
  /-- an individual on premises he owns and uses, showing an RV he owns and has used -/
  individualOwnVehicle : Bool
  /-- most RVs shown or sold in any twelve-month period -/
  shownInTwelveMonths : Nat

/-- § 29-1: is it a sales lot? -/
def isSalesLot (f : SalesLotFacts) : Bool :=
  f.retailerShowsManufacturedHomes ||
  (f.showsRecreationalVehicles && !(f.individualOwnVehicle && f.shownInTwelveMonths ≤ 2))

/-- Two in twelve months is the most an individual may show without being a sales lot. -/
example : isSalesLot ⟨false, true, true, 2⟩ = false := by decide
example : isSalesLot ⟨false, true, true, 3⟩ = true := by decide

/-- § 29-1 "Travel trailer", (b) "Permanent living quarters": "(2) Is less
than eight feet in width; (3) is less than 40 feet in length exclusive of
pulling or tow equipment; (4) Has a minimum floor area of 120 square feet";
(1), (5) and (6) (no special highway permit, the amenities of a manufactured
home, NFPA 501-C or ANSI) are Bool inputs. Dimensions in inches, area in
square inches. -/
structure TrailerFacts where
  widthIn : Nat
  lengthIn : Nat
  floorSqIn : Nat
  noSpecialPermit : Bool
  amenitiesOfHome : Bool
  meetsStandard : Bool

/-- § 29-1(b): all six conditions of "permanent living quarters" hold. -/
def isPermanentLivingQuarters (t : TrailerFacts) : Bool :=
  t.noSpecialPermit && t.widthIn < 96 && t.lengthIn < 480 &&
  120 * 144 ≤ t.floorSqIn && t.amenitiesOfHome && t.meetsStandard

/-- § 29-1 "Self-contained": a water-flush toilet, lavatory, tub or shower and
kitchen sink, "all of which are connected to water storage and sewage holding
tanks located within the recreational vehicle" and can also be connected to
outside utilities; all fixtures and outlets can run both ways. "Dependant":
"Not self-contained and not having a water-flush toilet, lavatory and shower
connected to outside utilities." -/
structure Fixtures where
  hasAllFixtures : Bool
  internalTanks : Bool
  canConnectOutside : Bool
  runsIndependently : Bool
  fixturesOnOutsideUtilities : Bool

/-- § 29-1 "Self-contained": every listed fixture on internal tanks, and able to run both ways. -/
def selfContained (x : Fixtures) : Bool :=
  x.hasAllFixtures && x.internalTanks && x.canConnectOutside && x.runsIndependently

/-- § 29-1 "Dependant": "Not self-contained and not having a water-flush toilet, lavatory and shower connected to outside utilities." -/
def dependent (x : Fixtures) : Bool := !selfContained x && !x.fixturesOnOutsideUtilities

/-- A vehicle is never both self-contained and dependent. -/
theorem not_both_selfContained_dependent (x : Fixtures) :
    ¬ (selfContained x = true ∧ dependent x = true) := by
  intro ⟨h1, h2⟩; simp [dependent, h1] at h2

/-- § 29-4: the time specified in the notice "shall not exceed ten days and the
building official may provide for immediate compliance when a serious threat to
life or substantial damage to property may exist." The ten days cap every
notice; a serious threat adds only the power to require compliance at once
(`days = 0`). -/
def abatementTimeValid (days : Nat) (seriousThreat : Bool) : Bool :=
  days ≤ 10 && (0 < days || seriousThreat)

/-- Immediate compliance needs the threat, and the threat does not lift the cap. -/
example : abatementTimeValid 0 true = true ∧ abatementTimeValid 0 false = false ∧
    abatementTimeValid 30 true = false := by decide
example : abatementTimeValid 10 false = true ∧ abatementTimeValid 11 false = false := by decide

/-- § 29-5: "fined not less than $100.00 nor more than $500.00, and each day's
violation shall constitute a separate offense." Dollars for a violation of so
many days: the least and the most, in cents. -/
def fineRange (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)

/-- A three-day violation: $300 to $1,500. -/
example : fineRange 3 = (dollars 300, dollars 1_500) := by decide

/-- § 29-5's highest fine per offense does not exceed Local Government Code
§ 54.001(b)'s general cap of $500, nor the $2,000 cap for public health rules. -/
theorem penalty_within_state_cap :
    (fineRange 1).2 ≤ stateCap .ordinary ∧ (fineRange 1).2 ≤ stateCap .publicHealthSanitation := by decide

/-- The fine grows with every day and the range is never empty. -/
theorem fineRange_ordered (d : Nat) : (fineRange d).1 ≤ (fineRange d).2 := by
  exact Nat.mul_le_mul_right d (by decide : dollars 100 ≤ dollars 500)

/-- § 29-6(a): the permits that need a deed-restriction declaration. -/
inductive PermitKind where
  | hardship
  | parkDevelopment
  /-- a placement permit; `insidePark` says whether the home is in a manufactured home park -/
  | placement (insidePark : Bool)
  | other
  deriving DecidableEq, Repr

/-- § 29-6(a): a declaration is needed for "a hardship permit or a manufactured
home park development permit or for a placement permit appertaining to a
manufactured home which is to be situated outside of the confines of a
manufactured home park", and "The building official may not issue the
requested permit unless such declaration has been duly submitted." -/
def needsDeclaration : PermitKind → Bool
  | .hardship | .parkDevelopment => true
  | .placement inside => !inside
  | .other => false

/-- § 29-6(a): "The building official may not issue the requested permit unless such declaration has been duly submitted." -/
def mayIssue (k : PermitKind) (declared : Bool) : Bool := !needsDeclaration k || declared

example : mayIssue (.placement false) false = false := by decide
example : mayIssue (.placement true) false = true := by decide

/-! ## Article II, Division 1: where a manufactured home may stand -/

/-- § 29-15(a)(1)–(7): the kinds of site on which a manufactured home "may be
placed, or permitted to remain within the city, if and only if" it is situated. -/
inductive Site where
  /-- (1) a park "which the operator is licensed to operate" -/
  | park (licensed : Bool)
  /-- (2) a platted and recorded subdivision meeting article IV -/
  | subdivision (meetsArticleIV : Bool)
  /-- (3) a sales lot -/
  | salesLot
  /-- (4) a site occupied since the given day, lawfully on March 1, 1972 -/
  | since1972 (since : Day) (lawfulThen continuous : Bool)
  /-- (5) a site occupied before annexation, continuously since -/
  | preAnnexation (occupiedBefore continuous : Bool)
  /-- (6) a site under a hardship permit in effect -/
  | hardship (inEffect : Bool)
  /-- (7) a temporary disaster site authorized by the director under § 29-18 -/
  | disaster (authorized : Bool)
  | other
  deriving DecidableEq

/-- § 29-15(a): the site is one of the seven. (4) and (5) also require that
"the continued occupation thereof does not pose a significant danger" (a Bool
input, `danger`). -/
def siteAllowed (s : Site) (danger : Bool) : Bool :=
  match s with
  | .park l => l
  | .subdivision m => m
  | .salesLot => true
  | .since1972 d lawful cont => decide (d ≤ date 1972 3 1) && lawful && cont && !danger
  | .preAnnexation b cont => b && cont && !danger
  | .hardship e => e
  | .disaster a => a
  | .other => false

/-- § 29-15(a), final proviso: never "in violation of any valid and applicable
deed restriction ... or on any site within Districts of Limitations One and
Two"; § 29-15(b) makes any other location unlawful. -/
def locationLawful (s : Site) (danger deedViolation inFireDistrict : Bool) : Bool :=
  siteAllowed s danger && !deedViolation && !inFireDistrict

/-- A home that arrived on March 2, 1972 is not grandfathered by (4). -/
example : locationLawful (.since1972 (date 1972 3 2) true true) false false false = false := by
  decide
example : locationLawful (.since1972 (date 1971 6 1) true true) false false false = true := by
  decide

/-- The provisos govern every site, even a licensed park. -/
theorem proviso_governs_all (s : Site) (d : Bool) :
    locationLawful s d true false = false ∧ locationLawful s d false true = false := by
  simp [locationLawful]

/-- § 29-16(b): placement outside parks "not less than 25 feet from any
property boundary line abutting upon a public street or highway, not less than
ten feet from any private street, not less than five feet from any other
property boundary line and not less than ten feet from any other structure."
Distances in feet; `none` where there is no such line or structure. -/
structure Setbacks where
  publicStreet : Option Nat
  privateStreet : Option Nat
  otherLine : Option Nat
  otherStructure : Option Nat

/-- § 29-16(b) "not less than": a distance meets a minimum; no such line or structure, no limit. -/
def atLeast (min : Nat) : Option Nat → Bool
  | some d => min ≤ d
  | none => true

/-- § 29-16(b): all four setbacks are met. -/
def setbacksOk (s : Setbacks) : Bool :=
  atLeast 25 s.publicStreet && atLeast 10 s.privateStreet &&
  atLeast 5 s.otherLine && atLeast 10 s.otherStructure

example : setbacksOk ⟨some 25, none, some 5, some 10⟩ = true := by decide
example : setbacksOk ⟨some 24, none, some 5, some 10⟩ = false := by decide

/-- § 29-17(b): "No person shall occupy a manufactured home ... unless there is
installed therein smoke detectors conforming to" the TDLR rules in effect on
April 10, 1985, or the stricter construction standard if one applied; no one may
occupy a recreational vehicle without "at least one smoke detector meeting the
requirements of NFPA 501-C". (c): all kept in good working order. -/
inductive Dwelling where
  | manufacturedHome
  | recreationalVehicle
  deriving DecidableEq, Repr

/-- § 29-17(b)–(c): the facts about a unit's smoke detectors. -/
structure DetectorFacts where
  /-- detectors meeting the 1985 TDLR rules (homes) -/
  meetsTdlr1985 : Bool
  /-- a stricter construction standard applied to this home -/
  stricterApplies : Bool
  meetsStricter : Bool
  /-- number of NFPA 501-C detectors (vehicles) -/
  nfpaDetectors : Nat
  workingOrder : Bool

/-- § 29-17(b)–(c): the unit may be occupied. -/
def mayOccupy (u : Dwelling) (f : DetectorFacts) : Bool :=
  f.workingOrder &&
  match u with
  | .manufacturedHome => f.meetsTdlr1985 && (!f.stricterApplies || f.meetsStricter)
  | .recreationalVehicle => 1 ≤ f.nfpaDetectors

/-- § 29-18(a): the director may authorize the placement "as housing and
operational facilities for volunteer workers of not for profit and governmental
agencies who are engaged in rendering disaster relief assistance to residents of
the city"; (4): no authorization "may extend beyond 30 months from the date that
the disaster event commenced"; (1)–(3): no deed restriction or chapter 19
violation, and a local disaster proclaimed by city officials.
`forAgencyVolunteers`: it is for volunteer workers of such an agency;
`relievingCityResidents`: they are giving relief to residents of the city.
`commenced` is the day the disaster event commenced, `through` the last day the
authorization covers; § 1-2: "month" means a calendar month. **A choice:** the
30 months end on the same day of the month, or on the month's last day where
there is none, as `plusMonths` counts, and that day is inside them. -/
def disasterPlacementOk (commenced through : Day) (deedViolation ch19Violation localDisaster
    forAgencyVolunteers relievingCityResidents : Bool) : Bool :=
  forAgencyVolunteers && relievingCityResidents &&
  through ≤ plusMonths commenced 30 && !deedViolation && !ch19Violation && localDisaster

/- 30 months from 31 August 2025 end on 29 February 2028; from 31 August 2027,
on 28 February 2030. -/
example : disasterPlacementOk (date 2025 8 31) (date 2028 2 29) false false true true true = true ∧
    disasterPlacementOk (date 2025 8 31) (date 2028 3 1) false false true true true = false ∧
    disasterPlacementOk (date 2027 8 31) (date 2030 2 28) false false true true true = true ∧
    disasterPlacementOk (date 2027 8 31) (date 2030 3 1) false false true true true = false := by
  decide
/-- Housing for a displaced resident is not a placement § 29-18 authorizes. -/
example : disasterPlacementOk (date 2027 1 1) (date 2027 6 1) false false true false true
    = false := by decide

/-! ## Article II, Division 2: hardship permits -/

/-- § 29-20(a): the grounds. -/
inductive Ground where
  | illness
  | temporaryEconomicHardship
  | businessSecurity
  deriving DecidableEq, Repr

/-- § 29-20(a)–(b): the building official may issue when one of the grounds
exists, "there would be serious hardship if a manufactured home could not be
placed on the site and there is no permanent housing available", shown "by
clear and convincing evidence"; the site is outside a park, sales lot or
subdivision. Judgment standards are Bool inputs. -/
structure HardshipFacts where
  grounds : List Ground
  seriousHardship : Bool
  noPermanentHousing : Bool
  clearAndConvincing : Bool
  outsideParkLotSubdivision : Bool

/-- § 29-20(a)–(b): the building official "may issue a hardship permit". -/
def hardshipMayIssue (f : HardshipFacts) : Bool :=
  !f.grounds.isEmpty && f.seriousHardship && f.noPermanentHousing &&
  f.clearAndConvincing && f.outsideParkLotSubdivision

/-- § 29-20(c): "such permit shall not be valid for more than one year and the
building official shall have no authority to grant any extension". **A
choice:** one year is twelve calendar months (§ 1-2). § 29-23: the general
appeals board may extend "for additional periods not to exceed one year". -/
def hardshipTermOk (months : Nat) : Bool := months ≤ 12

/-- Total months a permit can run after `n` board extensions, at most. -/
def hardshipMaxMonths (extensions : Nat) : Nat := 12 * (1 + extensions)

/-- There is no ceiling on the number of extensions, so no ceiling on the
total; each step adds at most a year. -/
theorem hardship_unbounded (n : Nat) : hardshipMaxMonths n < hardshipMaxMonths (n + 1) := by
  simp only [hardshipMaxMonths]; omega

/-- § 29-20(d): "No rent may be charged for the use of a manufactured home
placed ... pursuant to a hardship permit." -/
def rentViolation (underHardshipPermit chargesRent : Bool) : Bool := underHardshipPermit && chargesRent

/-- § 29-21: appeal "by filing a written notice of appeal with the building
official within ten days after notice is given that the hardship permit has been
denied." **A choice:** the day of notice is not counted, the tenth day is. -/
def hardshipAppealTimely (noticeDay filedDay : Nat) : Bool :=
  noticeDay ≤ filedDay && withinDaysStrict ⟨noticeDay⟩ ⟨filedDay⟩ 10

/-- § 29-22: an appeal to city council lies only "If the denial of the hardship
permit is upheld by the general appeals board". -/
def mayAppealToCouncil (deniedByOfficial upheldByBoard : Bool) : Bool :=
  deniedByOfficial && upheldByBoard

/-- § 29-23(1): notice of an extension application goes to occupants of
dwellings on abutting property "if any such residence ... is located within 25
feet of the property line". -/
def extensionNoticeOwed (abutting : Bool) (feetFromLine : Nat) : Bool :=
  abutting && feetFromLine ≤ 25

/-- § 29-23(5): the board may grant a temporary extension pending the
proceedings "provided that the applicant has filed his application for the
extension at least 30 days prior to the expiration of his then-current permit
... and further provided that no delays in the proceedings are attributable to
actions of the applicant." Days are day numbers. -/
def temporaryExtensionAllowed (filedDay expiryDay : Nat) (applicantDelay : Bool) : Bool :=
  daysBefore 30 ⟨filedDay⟩ ⟨expiryDay⟩ && !applicantDelay

example : temporaryExtensionAllowed 100 130 false = true := by decide
example : temporaryExtensionAllowed 101 130 false = false := by decide

/-- § 29-24: "A hardship permit shall not be issued or extended until the fee
... has been paid for the term of the permit or extension period." One fee per
term. -/
def hardshipFeesDue (extensions : Nat) : Nat := 1 + extensions

/-- § 29-25(a): revocation grounds. -/
def revocationGround (materialFactUntrue groundsNoLongerOperative : Bool) : Bool :=
  materialFactUntrue || groundsNoLongerOperative

/-- § 29-25(b): notice "shall be mailed at least ten days prior to the date of
the hearing". § 1-2: "the day on which such notice is given ... shall not be
counted ..., but the day on which such proceedings are to be had shall be
counted", so the hearing may be no earlier than ten days after mailing. -/
def revocationNoticeTimely (mailedDay hearingDay : Nat) : Bool := daysBefore 10 ⟨mailedDay⟩ ⟨hearingDay⟩

/-- Mailed on day 1, the hearing may be on day 11, not day 10. -/
example : revocationNoticeTimely 1 11 = true ∧ revocationNoticeTimely 1 10 = false := by decide

/-! ## Article II, Division 3: placement permits -/

/-- §§ 29-35, 29-36: no one may "use or occupy" a manufactured home placed or
replaced in the city, nor "make use of any utility service, or ... furnish any
utility service" to it, "until and unless the placement permit therefor has
been issued and finalized". § 29-150: a home on a sales lot that "is not
connected to any utilities other than electricity and is not being used for any
purpose other than display for sale is exempt from the requirements of division
3 of article II" (`exempt`: both conditions, as
`Ch29ParksAndSalesLots.displayExempt`). -/
def occupancyLawful (placedOrReplaced issued finalized : Bool) (exempt : Bool := false) : Bool :=
  exempt || !placedOrReplaced || (issued && finalized)

/-- An exempt display home needs no placement permit; any other placed home does. -/
example : occupancyLawful true false false true = true ∧
    occupancyLawful true false false = false := by decide

/-- § 29-36: using or furnishing utility service is lawful ("Except as otherwise specifically provided", `exempt`). -/
def utilityLawful (placedOrReplaced issued finalized exempt : Bool) : Bool :=
  exempt || !placedOrReplaced || (issued && finalized)

/-- § 29-37(b): a home "which has not been replaced" may be reconnected if
"(1) A placement permit has been previously issued and finalized ... at the
site on which it is located; and (2) A permit has been obtained for
reconnection of any electrical utilities and the building official has found,
upon inspection, that the exterior wiring ... may be safely connected". -/
def mayReconnect (replaced finalizedHere electrical permit safeOnInspection : Bool) : Bool :=
  !replaced && finalizedHere && (!electrical || (permit && safeOnInspection))

/-! ### § 29-38(a): 48 hours, without weekends and holidays

§ 29-38(a) runs in hours, so it is counted in hours since the midnight that
begins Core's day 0; the day an hour falls on is a Core `Day`. -/

/-- Hour `h` of day `d`. -/
def hourOf (d : Day) (h : Nat) : Nat := d.n * 24 + h

/-- § 29-38(a): "Saturdays, Sundays and holidays observed by closure of city
offices are excepted in calculating the said period." An hour counts if its day
is a weekday and not a holiday (Core's `isBusinessDay`). -/
def countsHour (holiday : Holidays) (h : Nat) : Bool := isBusinessDay holiday ⟨h / 24⟩

/-- The hour at which `need` counted hours have run from `start` (fuel bounds the search). -/
def runHours (holiday : Holidays) : Nat → Nat → Nat → Nat
  | 0, h, _ => h
  | _ + 1, h, 0 => h
  | fuel + 1, h, need + 1 =>
    if countsHour holiday h then runHours holiday fuel (h + 1) need
    else runHours holiday fuel (h + 1) (need + 1)

/-- § 29-38(a): "For manufactured homes placed or replaced within manufactured
home parks and manufactured home subdivisions", the application "must be made
within 48 hours from the time of placement or replacement" (elsewhere § 29-38(b)
puts the application before placement); § 29-61(b) uses the same rule for a
certificate of compliance. -/
def deadline48 (holiday : Holidays) (placedAt : Nat) : Nat := runHours holiday 500 placedAt 48

/-- Placed Monday, March 2, 2026, 9 a.m.: due Wednesday, March 4, 9 a.m. -/
example : deadline48 noHolidays (hourOf (date 2026 3 2) 9) = hourOf (date 2026 3 4) 9 := by
  decide +kernel
/-- Placed Friday, March 6, 3 p.m.: due Tuesday, March 10, 3 p.m. -/
example : deadline48 noHolidays (hourOf (date 2026 3 6) 15) = hourOf (date 2026 3 10) 15 := by
  decide +kernel
/-- Placed Saturday, March 7, 10 a.m.: the clock starts Monday, due at the midnight
ending Tuesday, March 10. -/
example : deadline48 noHolidays (hourOf (date 2026 3 7) 10) = hourOf (date 2026 3 11) 0 := by
  decide +kernel

/-- Friday, March 6, 3 p.m. before a Monday holiday: due Wednesday, March 11,
3 p.m., 120 clock hours later. -/
theorem forty_eight_hours_can_take_five_days :
    deadline48 (· == date 2026 3 9) (hourOf (date 2026 3 6) 15) = hourOf (date 2026 3 11) 15 ∧
    hourOf (date 2026 3 11) 15 - hourOf (date 2026 3 6) 15 = 120 := by decide +kernel

/-- § 29-38(b): no home "may be placed or replaced upon a site designated in a
hardship permit ... until and unless application for a placement permit has
first been made therefor", and the "application for a placement permit may not
be made ... until and unless such hardship permit has been issued." Each step is
checked once it has happened. Day numbers; `none` if not yet. -/
def hardshipOrderOk (permitIssued applied placed : Option Nat) : Bool :=
  (match applied with
   | none => true
   | some a => match permitIssued with
     | some i => i ≤ a
     | none => false) &&
  (match placed with
   | none => true
   | some p => match applied with
     | some a => a ≤ p
     | none => false)

/-- An application before, or without, the hardship permit is out of order even
before anything is placed. -/
example : hardshipOrderOk none (some 10) none = false ∧
    hardshipOrderOk (some 20) (some 10) none = false ∧
    hardshipOrderOk (some 5) (some 10) none = true := by decide
example : hardshipOrderOk (some 5) (some 10) (some 12) = true ∧
    hardshipOrderOk (some 5) none (some 12) = false := by decide

/-- § 29-38(c): "No application for a placement permit may be made ... until application has been made for such services and the availability thereof has been established." -/
def publicServiceOrderOk (servicesAppliedAndAvailable : Option Nat) (placementApplied : Nat) : Bool :=
  match servicesAppliedAndAvailable with
  | some s => s ≤ placementApplied
  | none => false

/-- § 29-39(b): signed by the owner of the home or his agent and, outside a
park, by the owner of the land. -/
def applicationSigned (homeOwnerSigned insidePark landOwnerSigned : Bool) : Bool :=
  homeOwnerSigned && (insidePark || landOwnerSigned)

/-- § 29-39(c): for a new HUD-code home, written notice of approval or denial
"within 45 days of the filing ... If the foregoing action is not taken by the
forty-fifth day following the filing of the application, then the permit is
deemed granted." Notice is given when mailed. `today` is the day the question is
asked: nothing is deemed granted until the forty-fifth day has passed. -/
def deemedGranted (newHudCode : Bool) (filedDay : Nat) (noticeMailed : Option Nat)
    (today : Nat) : Bool :=
  newHudCode && !withinDaysStrict ⟨filedDay⟩ ⟨today⟩ 45 &&
  match noticeMailed with
  | some m => !withinDaysStrict ⟨filedDay⟩ ⟨m⟩ 45
  | none => true

example : deemedGranted true 0 (some 45) 60 = false ∧ deemedGranted true 0 (some 46) 60 = true := by
  decide
example : deemedGranted true 0 none 1 = false ∧ deemedGranted true 0 none 45 = false ∧
    deemedGranted true 0 none 46 = true := by decide

/-- § 29-40: finalized "when: (1) The applicant has obtained all applicable
permits and inspections ...; (2) ... complied with all other applicable
provisions ... including ... chapter 19 ...; (3) The building official has
inspected the placement ... and has found its placement is in accordance with
this chapter; and (4) ... the manufactured home and its placement, meet all
applicable requirements". -/
def finalizes (permitsAndInspections otherProvisions placementInspectedOk meetsAll : Bool) : Bool :=
  permitsAndInspections && otherProvisions && placementInspectedOk && meetsAll

/-- § 29-41(a) and § 29-61(c): the fee covers "the original inspection ... and
one reinspection for deficiencies"; an additional fee "for the second and each
subsequent reinspection". Extra fees for a total of `inspections` (the original
included). -/
def extraReinspectionFees (inspections : Nat) : Nat := inspections - 2

example : extraReinspectionFees 1 = 0 ∧ extraReinspectionFees 2 = 0 ∧
    extraReinspectionFees 4 = 2 := by decide

/-! ## Article II, Division 4: recreational vehicles -/

/-- The kinds § 29-1 lists within "recreational vehicle". -/
inductive RVKind where
  | campingTrailer | motorHome | truckCamper | travelTrailer
  deriving DecidableEq, Repr

/-- § 29-56: outside a park an RV may be "parked or stored ... so long as no one
occupies it ..., no utilities are connected ..., the vehicle is not parked on or
extending over public property unless parked on a street or a parking lot in
full compliance with the laws, and" no other law or deed restriction is broken. -/
structure OutsideFacts where
  occupied : Bool
  utilities : Bool
  onPublicProperty : Bool
  lawfulStreetOrLot : Bool
  otherViolation : Bool

/-- § 29-56: every condition for parking or storing an RV outside a park holds. -/
def outsideParkOk (f : OutsideFacts) : Bool :=
  !f.occupied && !f.utilities && (!f.onPublicProperty || f.lawfulStreetOrLot) && !f.otherViolation

/-- The park a vehicle is in. -/
inductive Park where
  | manufacturedHomePark | rvPark
  deriving DecidableEq, Repr

/-- The facts §§ 29-57 and 29-58 turn on. Floor area in square feet; days are
days in the park within the rolling window that applies. -/
structure Stay where
  kind : RVKind
  park : Park
  parkLicensed : Bool
  selfContained : Bool
  floorSqFt : Nat
  lotApprovedForType : Bool
  /-- (b)(2): the park meets the requirements for dependent vehicles -/
  parkTakesDependent : Bool

/-- How long a stay may last, as § 29-57 and § 29-58 state it. -/
inductive Limit where
  /-- so many days in any window of so many calendar months -/
  | days (n : Nat) (windowMonths : Nat)
  /-- so many calendar months in any window of so many calendar months -/
  | months (n : Nat) (windowMonths : Nat)
  /-- no stay is authorized -/
  | none
  deriving DecidableEq, Repr

/-- §§ 29-57, 29-58(a)–(b): the limit for a stay, setting aside the indefinite
stay of § 29-58(c).

* § 29-57(a): a camping trailer in a licensed RV park, "30 days in any
  consecutive six-month period"; (b) never in a manufactured home park.
* § 29-58(a): a motor home, truck camper or travel trailer, "six months within
  any consecutive twelve-month period", if "(1) It is self contained; (2) It has
  at least 120 square feet of floor space; (3) The park ... is licensed ...; and
  (4) It is placed on a lot ... approved ... for use of the specific type".
* § 29-58(b): one "which is not self-contained", "30 days within any
  consecutive twelve-month period", if "(1) It has a minimum of 84 square feet
  ...; (2) The park ... is licensed ... and ... meets the requirements ... for a
  park on which dependent vehicles may be placed; and (3)" an approved lot. -/
def stayLimit (s : Stay) : Limit :=
  match s.kind with
  | .campingTrailer =>
    if s.park = .rvPark && s.parkLicensed then .days 30 6 else .none
  | _ =>
    if s.parkLicensed && s.lotApprovedForType then
      if s.selfContained then
        (if 120 ≤ s.floorSqFt then .months 6 12 else .none)
      else
        (if 84 ≤ s.floorSqFt && s.parkTakesDependent then .days 30 12 else .none)
    else .none

/-- **Finding.** A self-contained motor home of 100 square feet has no stay at
all under § 29-58(a) or (b), though a dependent one of the same size may stay
30 days. -/
theorem small_self_contained_gap :
    stayLimit ⟨.motorHome, .rvPark, true, true, 100, true, true⟩ = .none ∧
    stayLimit ⟨.motorHome, .rvPark, true, false, 100, true, true⟩ = .days 30 12 := by
  decide

/-- The gap is exactly 84 to 119 square feet. -/
theorem small_self_contained_gap_range (k : RVKind) (hk : k ≠ .campingTrailer) (p : Park) (a : Nat) :
    (stayLimit ⟨k, p, true, true, a, true, true⟩ = .none ∧
      stayLimit ⟨k, p, true, false, a, true, true⟩ ≠ .none) ↔ (84 ≤ a ∧ a < 120) := by
  cases k <;> simp at hk <;>
  by_cases h1 : 120 ≤ a <;> by_cases h2 : 84 ≤ a <;> simp [stayLimit, h1, h2] <;> omega

/-- § 29-57(b): "No camping trailer may be placed or used for any purpose within
a manufactured home park." -/
theorem camping_trailer_never_in_mh_park (lic sc lot dep : Bool) (a : Nat) :
    stayLimit ⟨.campingTrailer, .manufacturedHomePark, lic, sc, a, lot, dep⟩ = .none := by
  simp [stayLimit]

/-- Most days in twelve months under a limit, counting whole windows that fit
in twelve months. **A choice:** two disjoint six-month windows fit in a year,
so a 30-days-in-six-months limit allows 60 days in a year. `none` for a limit in
calendar months (§ 1-2), which is no fixed number of days. -/
def daysPerYear : Limit → Option Nat
  | .days n w => some (n * (12 / w))
  | .months _ _ => Option.none
  | .none => some 0

/-- **Finding.** A camping trailer may spend 60 days a year in an RV park; a
motor home that is not self-contained (§ 29-58(b) does not require it to be
"dependant" in § 29-1's sense), only 30. -/
theorem camping_trailer_outlasts_dependent_motor_home :
    daysPerYear (stayLimit ⟨.campingTrailer, .rvPark, true, false, 60, true, true⟩) = some 60 ∧
    daysPerYear (stayLimit ⟨.motorHome, .rvPark, true, false, 90, true, true⟩) = some 30 := by
  decide

/-- § 29-58(c): a travel trailer may stay "without limitation as to the period
of time" if (1) the park is licensed; (2) the lot is approved for travel
trailers connected to utilities; (3) it is connected to water, sewer and
electricity, "and to such a gas system if the travel trailer is designed for
natural gas and has any gas appliances"; (4) hot water "not less than 120
degrees Fahrenheit"; (5) a heating system "in good state of repair of a type
which will not create a serious risk to the safety of the occupants, and which
is capable of providing ... at least 70 degrees Fahrenheit measured at a point
three feet above the floor during ordinary minimum weather conditions"; (6) "at
least 120 square feet of floor space for the first occupant and at least 30
square feet for each additional occupant"; (7) tied down; (8) a certificate of compliance applied for; (9) not occupied until
inspected and the certificate finalized. -/
structure IndefiniteFacts where
  parkLicensed : Bool
  lotApprovedConnected : Bool
  waterSewerElectric : Bool
  designedForNaturalGas : Bool
  hasGasAppliances : Bool
  gasConnected : Bool
  hotWaterF : Nat
  heatF : Nat
  heaterGoodRepair : Bool
  heaterNoSeriousRisk : Bool
  floorSqFt : Nat
  occupants : Nat
  tiedDown : Bool
  certificateApplied : Bool
  certificateFinalized : Bool

/-- § 29-58(c)(6): floor space for so many occupants. -/
def floorNeeded (occupants : Nat) : Nat := 120 + 30 * (occupants - 1)

/-- § 29-58(c)(1)–(9): a travel trailer may stay "without limitation as to the period of time". -/
def indefiniteStayOk (f : IndefiniteFacts) : Bool :=
  f.parkLicensed && f.lotApprovedConnected && f.waterSewerElectric &&
  (!(f.designedForNaturalGas && f.hasGasAppliances) || f.gasConnected) && 120 ≤ f.hotWaterF &&
  70 ≤ f.heatF && f.heaterGoodRepair && f.heaterNoSeriousRisk &&
  floorNeeded f.occupants ≤ f.floorSqFt && f.tiedDown && f.certificateApplied &&
  f.certificateFinalized

example : floorNeeded 1 = 120 ∧ floorNeeded 4 = 210 := by decide

/-- A trailer not designed for natural gas needs no gas connection for its
propane stove; one so designed does. -/
example :
    indefiniteStayOk
      ⟨true, true, true, false, true, false, 120, 72, true, true, 150, 1, true, true, true⟩ = true ∧
    indefiniteStayOk
      ⟨true, true, true, true, true, false, 120, 72, true, true, 150, 1, true, true, true⟩
      = false := by decide
/-- Seventy-two degrees from a broken or dangerous heater is not enough. -/
example :
    indefiniteStayOk
      ⟨true, true, true, false, false, false, 120, 72, false, true, 150, 1, true, true, true⟩
      = false ∧
    indefiniteStayOk
      ⟨true, true, true, false, false, false, 120, 72, true, false, 150, 1, true, true, true⟩
      = false := by decide

/-- **Finding.** A trailer that qualifies as "permanent living quarters" under
§ 29-1 is under 8 by under 40 feet, so its floor is under 320 square feet, and
§ 29-58(c)(6) then allows at most seven occupants. Floor area is measured
inside the outer dimensions. -/
theorem permanent_trailer_at_most_seven (t : TrailerFacts) (n : Nat)
    (hq : isPermanentLivingQuarters t = true) (hfloor : t.floorSqIn ≤ t.widthIn * t.lengthIn)
    (hocc : floorNeeded n * 144 ≤ t.floorSqIn) : n ≤ 7 := by
  simp only [isPermanentLivingQuarters, Bool.and_eq_true, decide_eq_true_eq] at hq
  have hw : t.widthIn ≤ 95 := by omega
  have hl : t.lengthIn ≤ 479 := by omega
  have hwl : t.widthIn * t.lengthIn ≤ 95 * 479 := Nat.mul_le_mul hw hl
  simp only [floorNeeded] at hocc
  omega

/-- Seven fit in a 7'11" by 39'11" trailer; eight do not fit in any. -/
example : floorNeeded 7 * 144 ≤ 95 * 479 ∧ ¬ floorNeeded 8 * 144 ≤ 95 * 479 := by decide

/-- § 29-58(d): "No person may use any truck camper for sleeping or living
purposes if it has been dismounted from the truck unless the camper is tied
down and anchored". -/
def truckCamperUseOk (dismounted tiedDown : Bool) : Bool := !dismounted || tiedDown

/-- § 29-55(a), first sentence: placement, use or occupancy of an RV is unlawful
unless "specifically authorized by this division" (or § 29-18, by (d)); (b): an
authorization for one type "shall not be applicable to any other type". The
authorizations are § 29-56 (outside parks, unoccupied), §§ 29-57–29-58 (in
parks), and § 29-18 (disaster sites). -/
def rvPresenceLawful (outsideOk inParkAuthorized disasterAuthorized : Bool) : Bool :=
  outsideOk || inParkAuthorized || disasterAuthorized

/-- § 29-55(a), second sentence: it is also unlawful to "permit, allow or suffer"
that on property under one's ownership or control unless it "is specifically
authorized by this chapter", which reaches beyond this division.
`elsewhereInChapter`: an authorization outside Division 4. **A choice:**
§ 29-147's permission to connect a display vehicle on a sales lot to electricity
counts as one (`CaseLaw.displayRVOnSalesLot`). -/
def rvSufferingLawful (divisionAuthorized elsewhereInChapter : Bool) : Bool :=
  divisionAuthorized || elsewhereInChapter

/-- The connected display vehicle: no authorization in the division, yet the
owner who permits it is within the chapter. -/
example : rvPresenceLawful false false false = false ∧
    rvSufferingLawful (rvPresenceLawful false false false) true = true := by decide

/-- § 29-55(c): "Any computation of time ... shall commence from the date that
the recreational vehicle is placed in the ... park." Days used so far. -/
def daysUsed (placedDay today : Nat) : Nat := today - placedDay

/-- § 29-59: a park, owner or manager who "shall allow, suffer or permit one or
more persons to use a recreational vehicle in such park in violation" is liable. -/
def parkLiable (useViolates parkPermits : Bool) : Bool := useViolates && parkPermits

/-- § 29-60: a tie-down method must be approved by the building official (a
judgment, a Bool input); for vehicles "approved for permanent occupancy" the
anchoring materials must meet TDLR's rules for manufactured homes. -/
def tieDownOk (approved permanent tdlrMaterials : Bool) : Bool :=
  approved && (!permanent || tdlrMaterials)

/-- § 29-61(b): the application, "signed by the owner of the recreational
vehicle or the owner's agent", is due within the 48 hours of § 29-38's rule.
(c) is `certificateFinalizes`. -/
def certificateTimely (holiday : Holidays) (placedAt appliedAt : Nat) : Bool :=
  appliedAt ≤ deadline48 holiday placedAt

/-- § 29-61(c): not finalized "until the recreational vehicle has been inspected
by the building official and the building official has found that the
recreational vehicle and its placement meet the requirements of this division and
of all applicable ordinances for its use as permanent living quarters." -/
def certificateFinalizes (inspected meetsDivision meetsOrdinances : Bool) : Bool :=
  inspected && meetsDivision && meetsOrdinances

example : certificateFinalizes true true true = true ∧
    certificateFinalizes true true false = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def smallSelfContained : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 29-58(a)–(b): may a self-contained motor home, truck camper or \
    travel trailer with between 84 and 119 square feet of floor space be used in a park for \
    the 30 days § 29-58(b) gives a vehicle that is not self-contained?"
  assumed := "No: (b) applies only to a vehicle 'which is not self-contained', and § 29-55(a) \
    allows only what is 'specifically authorized' (`small_self_contained_gap`)."

theorem smallSelfContained_settled : Settled smallSelfContained := sorry

def displayRVOnSalesLot : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 29-55(a): is a display recreational vehicle connected to \
    electricity under § 29-147 'specifically authorized by this chapter' for the owner who \
    permits it, when nothing 'in this division' authorizes it?"
  assumed := "Yes for the owner (`rvSufferingLawful`); for whoever places or uses it the \
    first sentence asks for the division, which gives nothing (`rvPresenceLawful`)."

theorem displayRVOnSalesLot_settled : Settled displayRVOnSalesLot := sorry

def disasterThirtyMonths : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 29-18(a)(4): when do '30 months from the date that the disaster \
    event commenced' end where the 30th month has no such day, and may an authorization run \
    through that day?"
  assumed := "On the month's last day, and through it (`disasterPlacementOk`)."

theorem disasterThirtyMonths_settled : Settled disasterThirtyMonths := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch29ManufacturedHomes
