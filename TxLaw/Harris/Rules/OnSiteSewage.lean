import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42: on-site sewage facility (OSSF) rules

The county's OSSF order (Order of 5-5-2009), which adopts the state's
30 TAC ch. 285 text section by section, with Harris County insertions marked
"Adopted May 5, 2009 - Effective July 1, 2009". Written only from the text in
`data/derived/harris/text.jsonl` (chapter 42), in three passes:

1. **Types** – soil classes, disposal and treatment methods, the features
   Table X measures from, a design's few switches.
2. **The text, clause by clause** – §§ 285.3 (permits, exemptions,
   exclusions, deadlines), 285.7 (maintenance), 285.10 (delegation notice
   windows), 285.21 (fees), 285.32 (tanks, sand filters, effluent quality),
   285.33 (drainfield sizing and disposal methods), and Tables I, II, III,
   IV, V, VII, VIII, X, XII and XIII of § 285.91.
3. **Statements and proofs** – sizing is monotone, Table VIII is the
   § 285.33 formula rounded to the nearest foot, Table XIII agrees with
   § 285.33 on depths, and where text and tables pull apart.

**Units.** Flows `Q` in gallons per day. Soil application rates `Ra` in
*hundredths* of a gallon per square foot per day (`0.38` is `38`). Excavation
widths in *tenths of a foot* (`1.5 ft` is `15`); excavation lengths and
separation distances in whole feet; small dimensions and vertical
separations in inches; slopes in tenths of a percent (`2.0%` is `20`); net
evaporation in hundredths of an inch per day; septic tank volumes from
Table II in hundredths of a gallon (so `2.5 Q` and `0.75 Q` are exact); areas
in square feet, **rounded up** where a division leaves a remainder (the text
does not say how to round; up is the reading that never undersizes); money
in cents.

**Scope.** The Sec 46xx provisions and "I Definitions" that sit near these
rules in chapter 42 are the on-premise *sign* code (Subchapter 42D and the
Houston sign code), not sewage rules, so they are left out. The OSSF
definitions are § 285.2, cited where used.

**Not modelled:** site evaluation (§ 285.30) and the soil classes themselves
(Table VI arrives empty in the text, so a site's class is an input); planning
material contents (§§ 285.4–285.5); Figure 1's surface application rates
(§ 285.90(1) arrives as a title only, so `Ri` is a parameter); licensing
(§§ 285.50–285.65), enforcement (§§ 285.70–285.71), greywater (§§ 285.80–
285.81), the Edwards Aquifer rules (§§ 285.40–285.42), and the county's fee
schedule, which § 285.3 leaves to Commissioners Court. This is a reading aid,
not legal or engineering advice.

Findings stated as theorems or comments:
* The state text requires five working days' notice of an inspection; the
  Harris insertion right after it requires 24 hours; both stand
  (`inspection_notice_conflict`).
* § 285.21 makes fees payable to the TCEQ; the Harris insertion in § 285.3
  makes them payable to the Harris County Treasurer (`fee_payee_conflict`).
* Exactly 5,000 gallons a day of borehole, cesspool or seepage pit flow is
  neither "less than" nor "exceed[s]" 5,000 (`cesspool_5000_gap`).
* Table III sizes a single family dwelling by bedrooms *and* by floor area
  without saying which governs (`sfd_readings_differ`); exactly 5,500 sq ft
  has no row (`sfd_5500_gap`); seven or more bedrooms have no row.
* Every Table VIII cell is `Q / (Ra (W + 2))` rounded to the *nearest* foot
  (`tableVIII_is_formula`), so some cells give slightly less absorptive area
  than § 285.33's own formula requires (`tableVIII_rounds_short`), and many
  exceed the 150-foot limit on a single excavation (`tableVIII_over_150`).
* § 285.33(c)(2) bars leaching chambers in Class Ia soil; Table XIII marks
  leaching chambers after secondary treatment "S(5)" in Class Ia
  (`leaching_chamber_Ia_conflict`).
* Table X's stream distance for drip irrigation can be read two ways
  (`drip_stream_readings_differ`).
* The figure tags under each table say "§ 285.91(n+1)" for Table n
  (Table I is tagged (2), Table XII (13)), while every cross-reference in the
  sections (e.g. "§ 285.91(2)" for Table II, "§ 285.91(12)" for Table XII,
  "§ 285.91(11)" for Table XI) uses the order of the § 285.91 list. The
  sections are read by the list.
* § 285.7(e) cites "§185.591(14)", which does not exist; § 285.7(b) once says
  "Prior to September 11, 2009" where every other clause says September 1.
* § 285.32(c)(4) gives the TSS range as "between 010 mg/l and 350 mg/l".
* Table XIII marks surface application after non-standard treatment plain
  "S" for Class Ib–III where every other cell in that row is "S(6)".
* Table IX names systems "Aerobic Treatment & …"; Table XII names the same
  rows "Secondary Treatment & …".
-/

namespace TxLaw.Harris.Rules.OnSiteSewage

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Soil classes of Table I (Table VI, which defines them, is empty in the text). -/
inductive SoilClass where
  | Ia | Ib | II | III | IV
  deriving DecidableEq, Repr

/-- The four columns of Table XIII: a soil class, or fractured (incl. fissured) rock. -/
inductive Ground where
  | soil (c : SoilClass)
  | fracturedRock
  deriving DecidableEq, Repr

/-- Disposal methods, the rows of Table XIII. -/
inductive Disposal where
  | absorptive | linedET | unlinedET | pumpedEffluent | leachingChamber
  | gravellessPipe | drip | lowPressureDosing | mound | surfaceApplication
  | soilSubstitution
  deriving DecidableEq, Repr

/-- Treatment ahead of the disposal method (Table XIII's second column).
For drip irrigation, `septicTank` is Table XIII's "Septic tank/ filter" and
`secondary` its "Secondary treatment/ filter". -/
inductive Treatment where
  | septicTank | secondary | nonStandard
  deriving DecidableEq, Repr

/-- A Table XIII cell. `S5`: suitable, but needs disinfection and, in
fractured rock, pressure distribution (note 5). `S6`: suitable, but needs
vegetation cover and disinfection (note 6). -/
inductive Suit where
  | U | S | S5 | S6
  deriving DecidableEq, Repr

def Suit.ok : Suit → Bool
  | .U => false
  | _ => true

/-- The features Table X measures *from*. Its row "Foundations, Buildings,
Surface Improvements, Property Lines, Easements, Swimming Pools, and Other
Structures" is split three ways, because two of its cells single out
property lines and swimming pools. -/
inductive Feature where
  | publicWell | publicWaterLine | wellOrCistern | privateWaterLine | groutedWell
  | surfaceWater | propertyLine | swimmingPool | otherStructure | seepSlope
  | edwardsFeature
  deriving DecidableEq, Repr

/-- The parts of an OSSF Table X measures *to*. `absorption` is "Soil
Absorption Systems, & Unlined ET Beds". -/
inductive Part where
  | tank | absorption | linedET | sewerPipe | surfaceApplication | drip
  deriving DecidableEq, Repr

/-- The few design facts Table X's cells depend on. -/
structure Design where
  /-- Soil application rate, hundredths of gal/sq ft/day. -/
  ra : Nat := 25
  /-- Secondary treatment and disinfection ahead of disposal. -/
  secondaryDisinfected : Bool := false
  /-- Low pressure dosed drainfield. -/
  lowPressureDosed : Bool := false
  /-- Sprinklers run by a commercial timer (Table X note 6). -/
  commercialTimer : Bool := false
  deriving DecidableEq, Repr

/-- Division rounded up, for areas and counts that must not fall short. -/
def ceilDiv (n d : Nat) : Nat := (n + d - 1) / d

/-! ## 2. The text, clause by clause -/

/-! ### § 285.2 Definitions and § 285.3 General Requirements -/

/-- § 285.2, "On-site sewage disposal system": systems that "do not treat or
dispose of more than 5,000 gallons of sewage each day". -/
def isOSSFFlow (q : Nat) : Bool := q ≤ 5000

/-- § 285.3(i)(1), exclusions: systems that "cumulatively treat and dispose of
more than 5,000 gallons of sewage per day on one piece of property". -/
def excludedFlow (q : Nat) : Bool := 5000 < q

/-- § 285.3, unauthorized systems: boreholes, cesspools and seepage pits that
"treat or dispose of less than 5,000 gallons" are closed under § 285.36. -/
def closeUnder285_36 (q : Nat) : Bool := q < 5000

/-- … and those that "exceed 5,000 gallons" are closed as Class V injection wells. -/
def closeAsClassV (q : Nat) : Bool := 5000 < q

/-- § 285.3, exceptions: a tract that needs no planning materials, permit or
inspection. -/
structure Tract where
  /-- Tract size in tenths of an acre. -/
  acresTenths : Nat
  /-- Least distance from any part of the OSSF to the property line, feet. -/
  ossfToLineFt : Nat
  /-- The OSSF serves a single family dwelling. -/
  singleFamily : Bool := true
  effluentOnProperty : Bool := true
  /-- The single family dwelling is the only dwelling on the tract. -/
  onlyDwelling : Bool := true
  nuisanceOrPollution : Bool := false
  deriving DecidableEq, Repr

/-- § 285.3: "a tract of land that is ten acres or larger and … all parts of
the OSSF are at least 100 feet from the property line …". -/
def largeTractExempt (t : Tract) : Bool :=
  t.singleFamily && 100 ≤ t.acresTenths && 100 ≤ t.ossfToLineFt &&
    t.effluentOnProperty && t.onlyDwelling && !t.nuisanceOrPollution

/-- § 285.3, exceptions: an OSSF installed before September 1, 1989, not
altered, not in need of repair and not creating a nuisance. -/
def pre1989Exempt (before1989 altered needsRepair nuisance : Bool) : Bool :=
  before1989 && !altered && !needsRepair && !nuisance

/-- § 285.3: the permitting authority "shall either approve or deny an
application within 30 days". -/
def actionDays : Nat := 30

/-- § 285.3: an authorization to construct "is valid for one calendar year". In months. -/
def atcValidMonths : Nat := 12

/-- § 285.3: a deficiency letter "within seven calendar days after the inspection";
the notice of approval within seven calendar days after passing. -/
def deficiencyLetterDays : Nat := 7
def noticeOfApprovalDays : Nat := 7

/-- § 285.3, state text: "at least five working days … before the date the
OSSF will be ready for inspection". -/
def stateNoticeOk (workingDaysBefore : Nat) : Bool := 5 ≤ workingDaysBefore

/-- § 285.3, Harris insertion: "at least 24 hours before the date the OSSF will
be ready for inspection". -/
def harrisNoticeOk (hoursBefore : Nat) : Bool := 24 ≤ hoursBefore

/-! ### § 285.21 Fees -/

/-- § 285.21(a): "$200 for an OSSF serving a single family dwelling; or $400
for all other types". -/
def permitFee (singleFamily : Bool) : Cents := if singleFamily then 200_00 else 400_00

/-- § 285.21(a): "$10 … for the On-Site Wastewater Treatment Research Council". -/
def researchCouncilFee : Cents := 10_00

/-- What is due at application. -/
def feeAtApplication (singleFamily : Bool) : Cents := permitFee singleFamily + researchCouncilFee

/-- § 285.21(c): "one-half of the permit fee". -/
def reinspectionFee (singleFamily : Bool) : Cents := permitFee singleFamily / 2

/-- Whom fees are payable to. -/
inductive Payee where
  | tceq | harrisCountyTreasurer
  deriving DecidableEq, Repr

/-- § 285.21(b): "Payments shall be made payable to the Texas Commission on
Environmental Quality." -/
def payee_285_21 : Payee := .tceq

/-- § 285.3, Harris insertion: "All fees collected for permits and/or
inspections shall be made payable to the Harris County Treasurer." -/
def payee_285_3 : Payee := .harrisCountyTreasurer

/-! ### § 285.7 Maintenance Requirements and Table IV -/

/-- § 285.7(e)(4)(E), Harris schedule: whose visits. -/
inductive Use where
  | residential | residentialMonitored | commercial
  deriving DecidableEq, Repr

/-- § 285.7: "Residential-4 visits a year; Residential Electronically
Monitored - 2 visits a year; Commercial-12 visits a year unless the system is
essentially a residential system." A commercial system that is essentially
residential is passed in as `residential` (a choice: the text does not say
what schedule it gets). -/
def visitsPerYear : Use → Nat
  | .residential => 4
  | .residentialMonitored => 2
  | .commercial => 12

/-- § 285.7(e): tests "may be reduced to two per year for all systems having
electronic monitoring". -/
def monitoredTestsPerYear : Nat := 2

/-- Table IV, state version: surface application and secondary treatment
systems are visited "At least once every four months". Per year. -/
def stateTableIVPerYear : Nat := 12 / 4

/-- Harris County's Table IV, surface application: "4 per year … (single
family residence)", "12 per year … (non-single family residence &
commercial)". -/
def harrisSurfacePerYear (singleFamily : Bool) : Nat := if singleFamily then 4 else 12

/-- Harris County's Table IV, secondary treatment: "At least once every
three* months". Per year. -/
def harrisSecondaryPerYear : Nat := 12 / 3

/-- § 285.7, Harris insertion: response to a complaint "no longer than 48 hours". -/
def complaintResponseHours : Nat := 48

/-- § 285.7(e)(1)(B): a test report is due "within 14 days after the date the
test is performed". -/
def reportDueDays : Nat := 14

/-- § 285.7(d)(2)–(3): contracts submitted at least 30 days before expiry; a
replacement within 30 days after termination; 30 days' notice of termination. -/
def contractLeadDays : Nat := 30
def replacementContractDays : Nat := 30
def terminationNoticeDays : Nat := 30

/-- § 285.7(c): "The initial two-year service policy". In years. -/
def initialPolicyYears : Nat := 2

/-- § 285.7(d)(4): an owner may maintain the system personally only for a
single family residence, not "commercial, speculative residential, or
multifamily property". -/
def mayMaintainPersonally (singleFamily speculative : Bool) : Bool := singleFamily && !speculative

/-- Table XII, column "Maintenance Contract/Affidavit Required", by treatment.
`none` is note (1), "Determined by the permitting authority". Septic tank
rows are "No"; every "Secondary Treatment &" row is "Yes"; for non-standard
treatment only the surface application row is listed ("Yes"). -/
def contractRequired : Treatment → Disposal → Option Bool
  | .septicTank, _ => some false
  | .secondary, _ => some true
  | .nonStandard, .surfaceApplication => some true
  | .nonStandard, _ => none

/-- § 285.32(c)(3): "Ongoing maintenance contracts are required for all
proprietary treatment systems." -/
def proprietaryNeedsContract : Bool := true

/-! ### § 285.10 Delegation -/

/-- § 285.10(b)(5)(C), (d)(1)(B)(iii): public notice "at least 72 hours before
the public meeting, but not more than 30 days before". In hours. -/
def noticeWindowOk (hoursBefore : Nat) : Bool := 72 ≤ hoursBefore && hoursBefore ≤ 30 * 24

/-- § 285.10(b)(3)(B), (b)(7): the executive director's review periods, days. -/
def draftReviewDays : Nat := 30
def finalReviewDays : Nat := 30

/-- § 285.10(d)(1)(A): certified mail "at least 30 days before publishing
notice of intent to relinquish"; (d)(4): the certified repeal "within ten days". -/
def relinquishLeadDays : Nat := 30
def repealCopyDays : Nat := 10

/-! ### § 285.32 Treatment systems -/

/-- § 285.32(a): pipe slope "no less than 1/8 inch fall per foot", in eighths of an inch per foot. -/
def sewerSlopeOk (eighthsPerFoot : Nat) : Bool := 1 ≤ eighthsPerFoot

/-- § 285.32(a): "minimum inside diameter of three inches"; a cleanout "every
50 feet" and "within five feet of 90 degree bends". -/
def sewerPipeOk (diameterIn runBetweenCleanoutsFt bendToCleanoutFt : Nat) : Bool :=
  3 ≤ diameterIn && runBetweenCleanoutsFt ≤ 50 && bendToCleanoutFt ≤ 5

/-- Table II (§ 285.91(2)): septic tank minimum liquid volume, in hundredths
of a gallon. Rows: `Q ≤ 250`: 750; `251–350`: 1,000; `351–500`: 1,250;
`501–1,000`: `2.5 Q`; `≥ 1,001`: `1,750 + 0.75 Q`. With whole-gallon `Q`
the rows meet; a fractional `Q` such as 250.5 falls between them. -/
def tankVolume (q : Nat) : Nat :=
  if q ≤ 250 then 750_00
  else if q ≤ 350 then 1000_00
  else if q ≤ 500 then 1250_00
  else if q ≤ 1000 then 250 * q
  else 1750_00 + 75 * q

/-- § 285.32(b)(1)(A): "the liquid depth of the tank shall not be less than
30 inches"; (B): inlet flowline "at least three inches higher" than the outlet. -/
def tankShapeOk (liquidDepthIn inletAboveOutletIn : Nat) : Bool :=
  30 ≤ liquidDepthIn && 3 ≤ inletAboveOutletIn

/-- § 285.32(b)(1)(C)(i): a baffle puts "one half to two thirds of the total
tank volume" in the first compartment. -/
def baffleOk (first total : Nat) : Bool := total ≤ 2 * first && 3 * first ≤ 2 * total

/-- § 285.32(b)(1)(C)(ii): tanks in series, listed first to last, against
the required volume. Two tanks: the first holds at least half; three: at
least a third and at least 500 gallons; four or more: the first at least
500 and the last no more than a third. A single tank must be baffled instead. -/
def seriesOk (tanks : List Nat) (required : Nat) : Bool :=
  required ≤ tanks.sum &&
  match tanks with
  | [a, _] => required ≤ 2 * a
  | [a, _, _] => required ≤ 3 * a && 500 ≤ a
  | a :: _ :: _ :: _ :: _ => 500 ≤ a && 3 * tanks.getLastD 0 ≤ required
  | _ => false

/-- § 285.32(b)(1)(D): risers when a tank is "buried more than 12 inches",
reaching to "no more than six inches below the ground"; ports at least 12 inches. -/
def riserOk (buriedIn riserTopBelowGradeIn portIn : Nat) (hasRiser : Bool) : Bool :=
  12 ≤ portIn && (buriedIn ≤ 12 || (hasRiser && riserTopBelowGradeIn ≤ 6))

/-- § 285.32(b)(1)(F): gravity systems need "at least a 12 inch drop" from
the outlet to the bottom of the disposal area, and four inches of bedding. -/
def tankInstallOk (dropIn beddingIn : Nat) : Bool := 12 ≤ dropIn && 4 ≤ beddingIn

/-- § 285.32(b)(2)(C): intermittent sand filter area `Q / 1.2` sq ft. -/
def sandFilterArea (q : Nat) : Nat := ceilDiv (q * 10) 12

/-- § 285.32(b)(2)(D): "a minimum of 24 inches of sand media". -/
def sandDepthOk (inches : Nat) : Bool := 24 ≤ inches

/-- § 285.32(e): BOD and TSS limits for secondary treatment, mg/l: 30-day
average, seven-day average, daily maximum, single grab. -/
def bodLimits : List Nat := [20, 30, 45, 65]

/-- § 285.32(e): CBOD limits for proprietary systems tested after 1996. -/
def cbodLimits : List Nat := [15, 25, 40, 60]

/-- § 285.32(e): pH "6.0 - 9.0", in tenths. -/
def pHOk (tenths : Nat) : Bool := 60 ≤ tenths && tenths ≤ 90

/-- Harris County's Table IV: "BOD5 and TSS Grab Samples Not To Exceed 65 mg/l". -/
def tableIVGrabLimit : Nat := 65

/-- § 285.32(c), Harris insertion: an aerobic unit's pretreatment tank, if
required, is "a minimum of 500 gallons"; access ports at least 12 inches. -/
def aerobicOk (pretreatmentGal accessPortIn : Nat) (pretreatmentRequired : Bool) : Bool :=
  (!pretreatmentRequired || 500 ≤ pretreatmentGal) && 12 ≤ accessPortIn

/-- § 285.32(f): restaurant design strength 1,200 mg/l BOD, reduced to 140
before disposal; residential sewage is "less than 300 mg/l BOD". -/
def restaurantDesignBOD : Nat := 1200
def disposalBOD : Nat := 140
def isResidentialStrength (bod : Nat) : Bool := bod < 300

/-! ### Table I and § 285.33(b)(1): absorptive drainfields -/

/-- Table I (§ 285.91(1)): long-term application rate `Ra`, hundredths.
Class Ia is given only as ">0.50", which is not a rate, so it is `none`. -/
def tableI : SoilClass → Option Nat
  | .Ia => none
  | .Ib => some 38
  | .II => some 25
  | .III => some 20
  | .IV => some 10

/-- § 285.33(b)(1)(A)(vii) and Table I: `A = Q / Ra`, square feet. -/
def absorptiveArea (q ra : Nat) : Nat := ceilDiv (q * 100) ra

/-- § 285.33(b)(1)(A)(vii)(I): area of an excavation, bottom plus one foot of
sidewall, `(L × W) + 2 (L + W) × 1.0 ft`. `L` in feet, `W` in tenths; the
result is in tenths of a square foot. -/
def excavationAreaTenths (l w10 : Nat) : Nat := l * w10 + 2 * (l * 10 + w10)

/-- (vii)(II): `L = (A − 2W) / (W + 2)`, the exact solution. Feet, rounded up. -/
def lengthExact (a w10 : Nat) : Nat := ceilDiv (a * 10 - 2 * w10) (w10 + 20)

/-- (vii)(III): "For excavations three feet wide or less", `L = A / (W + 2)`. -/
def lengthShort (a w10 : Nat) : Nat := ceilDiv (a * 10) (w10 + 20)

/-- § 285.33(b)(1)(A)(ii): depth "at least 18 inches" and not more than
"three feet or six inches below the soil freeze depth, whichever is deeper";
(v): bottom "not less than 18 inches in width". Inches. -/
def excavationOk (depthIn freezeDepthIn widthIn : Nat) : Bool :=
  18 ≤ depthIn && depthIn ≤ max 36 (freezeDepthIn + 6) && 18 ≤ widthIn

/-- § 285.33(b)(1)(A)(ii): "Single excavations shall not exceed 150 feet." -/
def maxSingleExcavationFt : Nat := 150

/-- Table VIII: minimum excavation width "1.5 feet", tenths. -/
def tableVIIIMinWidth10 : Nat := 15

/-- The rate Table VIII's columns use, in order: Ib, II, III. -/
def tableVIIIRates : List Nat := [38, 25, 20]

/-- Table VIII's widths, tenths of a foot: 1.5, 2.0, 3.0. -/
def tableVIIIWidths : List Nat := [15, 20, 30]

/-- Table VIII (§ 285.91(8)): for each daily flow, nine lengths in feet:
Class Ib at 1.5, 2.0, 3.0 ft; Class II at the same; Class III at the same.
The flattened text gives 170 numbers, 17 rows of ten, and every row parses. -/
def tableVIII : List (Nat × List Nat) :=
  [(100, [75, 66, 53, 114, 100, 80, 143, 125, 100]),
   (125, [94, 82, 66, 143, 125, 100, 179, 156, 125]),
   (150, [113, 99, 79, 171, 150, 120, 214, 188, 150]),
   (180, [135, 118, 95, 206, 180, 144, 257, 225, 180]),
   (200, [150, 132, 105, 229, 200, 160, 286, 250, 200]),
   (225, [169, 148, 118, 257, 225, 180, 321, 281, 225]),
   (240, [180, 158, 126, 274, 240, 192, 343, 300, 240]),
   (275, [207, 181, 145, 314, 275, 220, 393, 344, 275]),
   (300, [226, 197, 158, 343, 300, 240, 429, 375, 300]),
   (325, [244, 214, 171, 371, 325, 260, 464, 406, 325]),
   (360, [271, 237, 189, 411, 360, 288, 514, 450, 360]),
   (375, [282, 247, 197, 429, 375, 300, 536, 469, 375]),
   (400, [301, 263, 211, 457, 400, 320, 571, 500, 400]),
   (420, [316, 276, 221, 480, 420, 336, 600, 525, 420]),
   (450, [338, 296, 237, 514, 450, 360, 643, 563, 450]),
   (475, [357, 313, 250, 543, 475, 380, 679, 594, 475]),
   (500, [376, 329, 263, 571, 500, 400, 714, 625, 500])]

/-- `Q / (Ra (W + 2))` in feet, rounded to the nearest foot. -/
def lengthNearest (q ra w10 : Nat) : Nat :=
  (2 * q * 1000 + ra * (w10 + 20)) / (2 * ra * (w10 + 20))

/-- The nine formula values for a flow, in Table VIII's column order. -/
def formulaRow (q : Nat) : List Nat :=
  tableVIIIRates.flatMap fun ra => tableVIIIWidths.map fun w => lengthNearest q ra w

/-! ### § 285.33: other disposal methods -/

/-- § 285.33(b)(2)(B): ET top area `A = 1.6 Q / Ret`, square feet, with
`Ret` in hundredths of an inch per day from Table VII. -/
def etArea (q ret : Nat) : Nat := ceilDiv (160 * q) ret

/-- Table VII: net evaporation for Houston, "0.07" inches per day. -/
def houstonRet : Nat := 7

/-- Table VII, all 22 stations, hundredths of an inch per day. -/
def tableVII : List (String × Nat) :=
  [("Amarillo", 21), ("Austin", 14), ("Beaumont", 4), ("Big Spring", 24),
   ("Brownsville", 15), ("Chilicothe", 20), ("Canyon Lake", 15),
   ("College Station", 12), ("Corpus Christi", 15), ("Daingerfield", 8),
   ("Dallas", 14), ("El Paso", 26), ("Fort Stockton", 25), ("Houston", 7),
   ("Laredo", 23), ("Lubbock", 21), ("Nacogdoches", 6), ("San Antonio", 15),
   ("San Angelo", 23), ("Temple", 15), ("Throckmorton", 19), ("Tyler", 8)]

/-- § 285.33(b)(3)(B): perforated pipe for a pumped effluent drainfield,
"1,000 linear feet … for a two bedroom single family dwelling" and 400 more
per additional bedroom. The text gives nothing for one bedroom; it gets the
two-bedroom figure here (a choice). -/
def pumpedPipeFt (bedrooms : Nat) : Nat := 1000 + 400 * (bedrooms - 2)

/-- … "No individual distribution line shall exceed 70 feet": the fewest lines. -/
def pumpedMinLines (bedrooms : Nat) : Nat := ceilDiv (pumpedPipeFt bedrooms) 70

/-- § 285.33(b)(3)(A): not on slopes "greater than 2.0%"; "may only be used by
single family dwellings". Slope in tenths of a percent. -/
def pumpedAllowed (slope10 : Nat) (singleFamily : Bool) : Bool := slope10 ≤ 20 && singleFamily

/-- § 285.33(c)(1)(D): gravel-less pipe widths, tenths of a foot: 2.0 ft for
8-inch pipe, 2.5 ft for 10-inch. -/
def gravellessWidth10 : Nat → Option Nat
  | 8 => some 20
  | 10 => some 25
  | _ => none

/-- § 285.33(c)(2)(A): leaching chamber length `L = 0.6 A / (W + 2)` without
water saving devices, `0.75 A / (W + 2)` with, in hundredths-scaled form:
the numerator `factor × A` with `factor` 60 or 75. -/
def leachingLength (withSaving : Bool) (a w10 : Nat) : Nat :=
  ceilDiv ((if withSaving then 75 else 60) * a * 10) ((w10 + 20) * 100)

/-- § 285.33(c)(2)(B): "Leaching chambers shall not be used for absorptive
drainfields in Class Ia or IV soils." -/
def leachingChamberAllowedIn : SoilClass → Bool
  | .Ia | .IV => false
  | _ => true

/-- § 285.33(c)(3)(B), (E): drip emitters at most 30 inches apart, each
credited with four square feet. The fewest emitters for an area. -/
def dripEmitters (area : Nat) : Nat := ceilDiv area 4

/-- § 285.33(d)(1)(C)(i)–(ii): low-pressure dosed length. Media depth and
width in tenths of a foot; widths under one foot count as one foot. -/
def lpdLength (a w10 media10 : Nat) : Nat :=
  let w := max w10 10
  if 10 ≤ media10 then ceilDiv (a * 10) (w + 20) else ceilDiv (a * 10) (w + 2 * media10)

/-- § 285.33(d)(2)(G)(iii): sprinklers "controlled by commercial irrigation
timers" when the property line is less than 20 feet from the spray area. -/
def sprinklerTimerRequired (toLineFt : Nat) : Bool := toLineFt < 20

/-- § 285.33(d)(2)(F): surface application area `Q / Ri`, with `Ri` (in
hundredths) from Figure 1, which is not in the text. -/
def surfaceArea (q ri : Nat) : Nat := ceilDiv (q * 100) ri

/-- § 285.33(d)(3)(F): a mound's distribution area must be at least 7:1 on
slopes over 2% with bedrock, saturation or Class IV within two feet; 4:1 on
other slopes over 2%; no ratio at 2% or less. -/
def moundMinRatio (slope10 : Nat) (shallowLimit : Bool) : Option Nat :=
  if slope10 ≤ 20 then none else if shallowLimit then some 7 else some 4

/-- § 285.33(d)(3)(L): "Mounds shall only be installed on sites with less than 10% slope." -/
def moundAllowed (slope10 : Nat) : Bool := slope10 < 100

/-- § 285.33(b)(2)(C) ET systems need water saving devices. -/
def etNeedsWaterSaving : Bool := true

/-- Vertical separations the § 285.33 text sets, in inches, as
(groundwater, restrictive horizon or rock), for comparison with Table XIII. -/
def textDepths : Disposal → Treatment → Option (Nat × Nat)
  | .absorptive, .septicTank => some (24, 24)          -- (b)(1)
  | .pumpedEffluent, .septicTank => some (24, 12)      -- (b)(3)(D)
  | .lowPressureDosing, _ => some (24, 12)             -- (d)(1)(F)
  | .mound, _ => some (24, 18)                         -- (d)(3)(D)
  | .drip, .secondary => some (12, 6)                  -- (c)(3)(F)
  | .drip, .septicTank => some (24, 12)                -- (c)(3)(F), not secondary
  | _, _ => none

/-! ### Table III: wastewater usage rate -/

/-- Table III, single family dwelling by bedrooms, gallons per day without
water saving devices. "One or two bedrooms" is taken to include none. The
table has no row for seven or more bedrooms. -/
def qByBedrooms (br : Nat) : Option Nat :=
  if br ≤ 2 then some 225
  else if br = 3 then some 300
  else if br = 4 then some 375
  else if br = 5 then some 450
  else if br = 6 then some 525
  else none

/-- Table III, single family dwelling by floor area: "less than 1,500 square
feet" … "less than 5,500", then "Greater than 5,500 square feet, each
additional 1,500 square feet or increment thereof", 75 more. Exactly 5,500
square feet matches no row. -/
def qByArea (sf : Nat) : Option Nat :=
  if sf < 1500 then some 225
  else if sf < 2500 then some 300
  else if sf < 3500 then some 375
  else if sf < 4500 then some 450
  else if sf < 5500 then some 525
  else if sf = 5500 then none
  else some (525 + 75 * ceilDiv (sf - 5500) 1500)

/-- The "With Water Saving Devices" column is four fifths of the other. -/
def withSaving (q : Nat) : Nat := q * 4 / 5

/-- Table III, every row other than the single family rows: (facility,
without, with water saving devices). -/
def tableIIIOther : List (String × Nat × Nat) :=
  [("SFD >5,500 sq ft, each additional 1,500", 75, 60),
   ("Condominium/townhouse 1-2 BR", 225, 180), ("Condominium/townhouse each additional BR", 75, 60),
   ("Mobile home 1-2 BR", 225, 180), ("Mobile home each additional BR", 75, 60),
   ("Country clubs per member", 25, 20), ("Apartment houses per bedroom", 125, 100),
   ("Boarding schools per room capacity", 50, 40), ("Day care with kitchen per child", 25, 20),
   ("Day care without kitchen per child", 15, 12), ("Factories per person per shift", 15, 12),
   ("Hospitals per bed", 200, 160), ("Hotels and motels per bed", 75, 60),
   ("Nursing homes per bed", 100, 80), ("Laundries per machine", 250, 200),
   ("Lounges per person", 10, 8), ("Movie theaters per seat", 5, 4),
   ("Offices without food or showers per occupant", 5, 4),
   ("Offices with food service per occupant", 10, 8), ("Parks with bathhouse per person", 15, 12),
   ("Parks without bathhouse per person", 10, 8), ("Restaurants per seat", 35, 28),
   ("Restaurants fast food per seat", 15, 12), ("Schools with food & gym per student", 25, 20),
   ("Schools without food service", 15, 12), ("Service stations per vehicle", 10, 8),
   ("Stores per washroom", 200, 160), ("Swimming pool bathhouses per person", 10, 8),
   ("Travel trailer/RV parks per space", 50, 40), ("Vet clinics per animal", 10, 8),
   ("Construction sites per worker", 50, 40), ("Youth camps per camper", 30, 24)]

/-- The single family rows, (without, with). -/
def tableIIISfd : List (Nat × Nat) := [(225, 180), (300, 240), (375, 300), (450, 360), (525, 420)]

/-! ### Table V and Table XIII: suitability -/

/-- Table V, subsoil texture: suitable is "Soil Class Ib, II, or III". -/
def tableVTexture : SoilClass → Bool
  | .Ib | .II | .III => true
  | _ => false

/-- Table V, topography: "Slopes 0-30%" suitable. Tenths of a percent. -/
def tableVSlope (slope10 : Nat) : Bool := slope10 ≤ 300

/-- A row of Table XIII: the four ground columns, then minimum depth to
groundwater and to a restrictive horizon, in inches, `none` for "N/A". -/
structure XIIIRow where
  ia : Suit
  ibToIII : Suit
  iv : Suit
  rock : Suit
  groundwaterIn : Option Nat
  restrictiveIn : Option Nat
  deriving DecidableEq, Repr

def XIIIRow.at (r : XIIIRow) : Ground → Suit
  | .soil .Ia => r.ia
  | .soil .IV => r.iv
  | .soil _ => r.ibToIII
  | .fracturedRock => r.rock

/-- Table XIII, row by row. Combinations the table does not list are `none`. -/
def tableXIII : Disposal → Treatment → Option XIIIRow
  | .absorptive, .septicTank => some ⟨.U, .S, .U, .U, some 24, some 24⟩
  | .absorptive, .secondary => some ⟨.S5, .S, .U, .S5, some 24, some 24⟩
  | .linedET, .septicTank => some ⟨.S, .S, .S, .S, none, none⟩
  | .linedET, .secondary => some ⟨.S, .S, .S, .S, none, none⟩
  | .unlinedET, .septicTank => some ⟨.U, .S, .S, .U, some 24, some 24⟩
  | .unlinedET, .secondary => some ⟨.S5, .S, .S, .S5, some 24, some 24⟩
  | .pumpedEffluent, .septicTank => some ⟨.U, .S, .S, .U, some 24, some 12⟩
  | .leachingChamber, .septicTank => some ⟨.U, .S, .U, .U, some 24, some 24⟩
  | .leachingChamber, .secondary => some ⟨.S5, .S, .U, .S5, some 24, some 24⟩
  | .gravellessPipe, .septicTank => some ⟨.U, .S, .U, .U, some 24, some 24⟩
  | .gravellessPipe, .secondary => some ⟨.S5, .S, .U, .S5, some 24, some 24⟩
  | .drip, .septicTank => some ⟨.U, .S, .S, .U, some 24, some 12⟩
  | .drip, .secondary => some ⟨.S5, .S, .S, .S5, some 12, some 6⟩
  | .lowPressureDosing, .septicTank => some ⟨.U, .S, .S, .U, some 24, some 12⟩
  | .lowPressureDosing, .secondary => some ⟨.S5, .S, .S, .S5, some 24, some 12⟩
  | .mound, .septicTank => some ⟨.S, .S, .S, .S, some 24, some 18⟩
  | .mound, .secondary => some ⟨.S, .S, .S, .S, some 24, some 18⟩
  | .surfaceApplication, .secondary => some ⟨.S6, .S6, .S6, .S6, none, none⟩
  -- Printed "S(6) S S(6) S(6)": the plain "S" may be a dropped note.
  | .surfaceApplication, .nonStandard => some ⟨.S6, .S, .S6, .S6, none, none⟩
  | .soilSubstitution, .septicTank => some ⟨.S, .S, .U, .S, some 24, some 24⟩
  | .soilSubstitution, .secondary => some ⟨.S, .S, .U, .S, some 24, some 24⟩
  | _, _ => none

/-! ### Table X: separation distances -/

/-- Table X, feet; `none` is "No separation distances". Cells read from the
flattened text: "105 except at connection to structure" is 10 with note 5;
"Property lines - 206" is 20 with note 6 (10 with a commercial timer); the
stream cell for soil absorption "75, LPD (Secondary Treatment & Disinfection)
- 50" is 75, or 50 for a low-pressure dosed field after secondary treatment
and disinfection. Drip cells split at `Ra ≤ 0.1`. The drip stream cell,
"25 when Ra≤0.1 75 when Ra>0.1 (With Secondary Treatment & Disinfection -
50)", is read with the parenthesis qualifying only the 75 (`dripStreamB`
gives the other reading). -/
def separation (f : Feature) (p : Part) (d : Design) : Option Nat :=
  match f, p with
  | .publicWell, .tank => some 50
  | .publicWell, .sewerPipe => some 50
  | .publicWell, _ => some 150
  | .publicWaterLine, _ => some 10
  | .wellOrCistern, .tank => some 50
  | .wellOrCistern, .linedET => some 50
  | .wellOrCistern, .sewerPipe => some 20
  | .wellOrCistern, _ => some 100
  | .privateWaterLine, .linedET => some 5
  | .privateWaterLine, .surfaceApplication => none
  | .privateWaterLine, _ => some 10
  | .groutedWell, .sewerPipe => some 20
  | .groutedWell, _ => some 50
  | .surfaceWater, .absorption => some (if d.lowPressureDosed && d.secondaryDisinfected then 50 else 75)
  | .surfaceWater, .sewerPipe => some 20
  | .surfaceWater, .drip => some (if d.ra ≤ 10 then 25 else if d.secondaryDisinfected then 50 else 75)
  | .surfaceWater, _ => some 50
  | .propertyLine, .surfaceApplication => some (if d.commercialTimer then 10 else 20)
  | .swimmingPool, .surfaceApplication => some 25
  | .otherStructure, .surfaceApplication => none
  | .propertyLine, .drip => some 5
  | .swimmingPool, .drip => none
  | .otherStructure, .drip => none
  | .propertyLine, _ => some 5
  | .swimmingPool, _ => some 5
  | .otherStructure, _ => some 5
  | .seepSlope, .tank => some 0
  | .seepSlope, .linedET => some 5
  | .seepSlope, .sewerPipe => some 10
  | .seepSlope, .drip => some (if d.ra ≤ 10 then 10 else 25)
  | .seepSlope, _ => some 25
  | .edwardsFeature, .linedET => some 50
  | .edwardsFeature, .tank => some 50
  | .edwardsFeature, .sewerPipe => some 50
  | .edwardsFeature, .drip => some (if d.ra ≤ 10 then 100 else 150)
  | .edwardsFeature, _ => some 150

/-- The other reading of the drip stream cell: secondary treatment and
disinfection set 50 feet whatever `Ra` is. -/
def dripStreamB (d : Design) : Nat :=
  if d.secondaryDisinfected then 50 else if d.ra ≤ 10 then 25 else 75

/-! ### Citations -/

def countyCites : List (Nat × String) :=
  [(42, "Section_285.2_Definitions"), (42, "Section_285.3_General_Requirements"),
   (42, "Section_285.7_Maintenance_Requirements"),
   (42, "Section_285.10_Delegation_To_Authorized_Agents"), (42, "Section_285.21_Fees"),
   (42, "Section_285.32_Criteria_For_Sewage_Treatment_Systems"),
   (42, "Section_285.33_Criteria_For_Effluent_Disposal_Systems"),
   (42, "Section_285.91_Tables"),
   (42, "TABLE_I_EFFLUENT_LOADING_REQUIREMENTS_BASED_ON_SOIL_CLASSIFICATION"),
   (42, "Table_II_Septic_Tank_Minimum_Liquid_Capacity"),
   (42, "(3)_Table_III_Wastewater_Usage_Rate"),
   (42, "Table_IV_Required_Testing_And_Reporting_-_Replace_With_Harris_County's_Table_IV_-_Required_Testing_And_Reporting"),
   (42, "Table_V_Criteria_For_Standard_Subsurface_Absorption_Systems"),
   (42, "TABLE_VII_ANNUAL_AVERAGE_NET_EVAPORATION_(EVAPORATION_-_RAINFALL)"),
   (42, "Table_VIII_OSSF_Excavation_Length_(3_Feet_In_Width_Or_Less)"),
   (42, "Table_X_Minimum_Required_Separation_Distances_For_On-Site_Sewage_Facilities"),
   (42, "Table_XII_OSSF_Maintenance_Contracts,_Affidavit,_And_Testing/Reporting_Requirements"),
   (42, "TABLE_XIII:_DISPOSAL_AND_TREATMENT_SELECTION_CRITERIA")]

#guard countyCitesExist countyCites

/-- The state section § 285.10 relies on: what a delegation order must meet. -/
def cites : List (Code × String) := [(.HS, "366.032")]

#guard citesExist cites

/-! ## 3. Statements and proofs -/

/-! ### Flow thresholds and permits -/

/-- § 285.2 and § 285.3(i) split flows cleanly: every flow is an OSSF flow
or excluded, never both. -/
theorem ossf_or_excluded (q : Nat) : isOSSFFlow q = !excludedFlow q := by
  simp only [isOSSFFlow, excludedFlow]
  by_cases h : q ≤ 5000 <;> simp [h] <;> omega

/-- **Exactly 5,000 gallons falls between the closure rules.** A cesspool
disposing of 5,000 gallons a day is neither "less than" nor "exceed[s]"
5,000, so § 285.3 names no closure procedure for it. -/
theorem cesspool_5000_gap : closeUnder285_36 5000 = false ∧ closeAsClassV 5000 = false := by decide

/-- One gallon either side, exactly one rule applies. -/
theorem cesspool_rules_disjoint (q : Nat) :
    ¬ (closeUnder285_36 q = true ∧ closeAsClassV q = true) := by
  simp only [closeUnder285_36, closeAsClassV, decide_eq_true_eq]
  omega

/-- The large-tract exemption counts the edges in: exactly ten acres and
exactly 100 feet qualify; 9.9 acres or 99 feet do not. -/
theorem large_tract_edges :
    largeTractExempt ⟨100, 100, true, true, true, false⟩ = true ∧
    largeTractExempt ⟨99, 100, true, true, true, false⟩ = false ∧
    largeTractExempt ⟨100, 99, true, true, true, false⟩ = false := by decide

/-- **The inspection notice rules conflict.** Two working days (at least 48
hours) satisfies the Harris insertion and fails the state text it follows;
neither clause says it replaces the other. -/
theorem inspection_notice_conflict : harrisNoticeOk 48 = true ∧ stateNoticeOk 2 = false := by decide

/-- **The payee rules conflict.** § 285.21 and the Harris insertion in § 285.3
name different payees. -/
theorem fee_payee_conflict : payee_285_21 ≠ payee_285_3 := by decide

/-- § 285.21: a reinspection costs $100 for a single family dwelling and $200
otherwise; an application costs $210 or $410 with the Research Council fee. -/
theorem fee_amounts :
    reinspectionFee true = 100_00 ∧ reinspectionFee false = 200_00 ∧
    feeAtApplication true = 210_00 ∧ feeAtApplication false = 410_00 := by decide

/-! ### Maintenance -/

/-- Harris County's Table IV never asks for fewer visits than the state's
"once every four months", and matches the § 285.7 schedule. -/
theorem harris_visits_at_least_state (sf : Bool) :
    stateTableIVPerYear ≤ harrisSurfacePerYear sf ∧ stateTableIVPerYear ≤ harrisSecondaryPerYear ∧
    harrisSurfacePerYear sf = visitsPerYear (if sf then .residential else .commercial) := by
  cases sf <;> decide

/-- § 285.7's reduced testing for monitored systems equals the Harris
schedule's two visits for monitored residences. -/
theorem monitored_agrees : monitoredTestsPerYear = visitsPerYear .residentialMonitored := rfl

/-- Table XII agrees with § 285.32(c)(3): every secondary (proprietary
aerobic) row requires a maintenance contract. -/
theorem secondary_needs_contract (d : Disposal) :
    contractRequired .secondary d = some proprietaryNeedsContract := rfl

/-- A speculative or commercial owner can never maintain the system personally. -/
theorem no_self_maintenance_commercial (spec : Bool) : mayMaintainPersonally false spec = false := rfl

/-- The Harris grab-sample limit in Table IV is § 285.32(e)'s single-grab limit. -/
theorem grab_limits_agree : bodLimits.getLast? = some tableIVGrabLimit := rfl

/-- The § 285.10 notice window is open: 72 hours to 30 days. -/
theorem notice_window : noticeWindowOk 72 = true ∧ noticeWindowOk 720 = true ∧
    noticeWindowOk 71 = false ∧ noticeWindowOk 721 = false := by decide

/-! ### Septic tanks -/

/-- Table II never shrinks as the flow grows. -/
theorem tankVolume_monotone {q q' : Nat} (h : q ≤ q') : tankVolume q ≤ tankVolume q' := by
  unfold tankVolume
  repeat' split
  all_goals omega

/-- Table II's smallest tank is 750 gallons. -/
theorem tankVolume_min (q : Nat) : 750_00 ≤ tankVolume q :=
  Nat.le_trans (by decide) (tankVolume_monotone (Nat.zero_le q))

/-- Table II jumps at the formula rows: 1,250 → 1,252.5 gallons at 501, and
2,500 → 2,500.75 at 1,001. The rows meet only because `Q` is whole gallons. -/
theorem tankVolume_steps :
    tankVolume 500 = 1250_00 ∧ tankVolume 501 = 1252_50 ∧
    tankVolume 1000 = 2500_00 ∧ tankVolume 1001 = 2500_75 := by decide

/-- At the smallest Table II tank, the three-tank rule's 500-gallon floor is
exactly the two-thirds ceiling a baffle allows its first compartment. -/
theorem three_tank_floor_meets_baffle_ceiling :
    seriesOk [500, 125, 125] 750 = true ∧ baffleOk 500 750 = true ∧ baffleOk 501 750 = false := by
  decide

/-- **A fourth tank loosens the first.** For 3,000 gallons, a 500-gallon first
tank fails as one of three (it must hold a third) but passes as one of four. -/
theorem four_tanks_weaker_first :
    seriesOk [500, 1250, 1250] 3000 = false ∧ seriesOk [500, 1000, 1000, 500] 3000 = true := by
  decide

/-! ### Absorptive drainfields -/

/-- Table I: the rate falls as the soil gets tighter. -/
theorem tableI_decreasing :
    [SoilClass.Ib, .II, .III, .IV].map (fun c => (tableI c).getD 0) = [38, 25, 20, 10] := rfl

theorem ceilDiv_mono {a b : Nat} (d : Nat) (h : a ≤ b) : ceilDiv a d ≤ ceilDiv b d :=
  Nat.div_le_div_right (by omega)

theorem le_ceilDiv_mul (n d : Nat) (hd : 0 < d) : n ≤ ceilDiv n d * d := by
  unfold ceilDiv
  have h1 := Nat.div_add_mod (n + d - 1) d
  have h2 := Nat.mod_lt (n + d - 1) hd
  rw [Nat.mul_comm]
  omega

/-- More flow never needs less area (§ 285.33(b)(1)(A)(vii)). -/
theorem area_monotone {q q' : Nat} (ra : Nat) (h : q ≤ q') : absorptiveArea q ra ≤ absorptiveArea q' ra :=
  ceilDiv_mono ra (Nat.mul_le_mul_right 100 h)

/-- The short formula `A / (W + 2)` is never shorter than the exact
`(A − 2W) / (W + 2)`: it ignores the end walls, erring long. -/
theorem short_formula_is_longer (a w10 : Nat) : lengthExact a w10 ≤ lengthShort a w10 :=
  ceilDiv_mono _ (Nat.sub_le _ _)

/-- And an excavation of the short formula's length always has at least the
required area. -/
theorem short_formula_covers (a w10 : Nat) : a * 10 ≤ excavationAreaTenths (lengthShort a w10) w10 := by
  have := le_ceilDiv_mul (a * 10) (w10 + 20) (by omega)
  unfold excavationAreaTenths
  simp only [lengthShort] at *
  generalize ceilDiv (a * 10) (w10 + 20) = l at *
  rw [Nat.mul_add] at this
  omega

/-- **Table VIII is the formula, rounded to the nearest foot.** Every one of
its 153 cells equals `Q / (Ra (W + 2))` rounded half up, with Table I's rates. -/
theorem tableVIII_is_formula : tableVIII.all (fun (q, row) => row == formulaRow q) = true := by
  decide

/-- **…so some cells come up short.** 100 gal/day in Class Ib at 1.5 ft wide
needs `100 / 0.38 = 263.2` sq ft; Table VIII's 75 feet gives `75 × 3.5 =
262.5`. (Compared as `L × Ra × (W+2) < Q`, scaled by 1,000.) -/
theorem tableVIII_rounds_short : 75 * 38 * (15 + 20) < 100 * 1000 := by decide

set_option maxRecDepth 10000 in
/-- Many Table VIII lengths exceed the 150-foot limit on a single
excavation, so they can only be built as several excavations at least three
feet apart; the table does not say so. -/
theorem tableVIII_over_150 : (tableVIII.flatMap (·.2)).any (maxSingleExcavationFt < ·) = true ∧
    (tableVIII.flatMap (·.2)).foldl max 0 = 714 := by decide

/-- Table VIII's minimum width (1.5 ft) is § 285.33's 18-inch minimum. -/
theorem min_widths_agree : tableVIIIMinWidth10 * 12 = 18 * 10 := rfl

/-! ### Other disposal methods -/

/-- Table III's with-saving column is four fifths of the other, in every row. -/
theorem tableIII_four_fifths :
    tableIIIOther.all (fun (_, a, b) => 5 * b == 4 * a) = true ∧
    tableIIISfd.all (fun (a, b) => 5 * b == 4 * a) = true := by decide

/-- **Leaching chambers gain nothing from water saving devices.** Since
Table III's saving column is 4/5 of the other, `0.75 × (4/5) = 0.6`: the two
§ 285.33(c)(2)(A) formulas ask for the same length. -/
theorem leaching_formulas_coincide (a aw : Nat) (h : 5 * aw = 4 * a) :
    75 * aw = 60 * a := by omega

/-- **Table III gives a single family dwelling two answers.** Three bedrooms
in 3,000 square feet is 300 gal/day by bedrooms and 375 by area, and the
text does not say which governs. -/
theorem sfd_readings_differ : qByBedrooms 3 = some 300 ∧ qByArea 3000 = some 375 := by decide

/-- **5,500 square feet matches no row**, nor do seven bedrooms. -/
theorem sfd_5500_gap : qByArea 5500 = none ∧ qByArea 5499 = some 525 ∧
    qByArea 5501 = some 600 ∧ qByBedrooms 7 = none := by decide

/-- The two low-pressure dosing formulas meet at one foot of media. -/
theorem lpd_formulas_meet (a w10 : Nat) :
    ceilDiv (a * 10) (max w10 10 + 2 * 10) = lpdLength a w10 10 := by
  simp [lpdLength]

/-- Table X note 6 and § 285.33(d)(2)(G)(iii) agree: the untimed property-line
distance is exactly where § 285.33 stops requiring a timer. -/
theorem timer_rules_agree :
    separation .propertyLine .surfaceApplication {} = some 20 ∧ sprinklerTimerRequired 20 = false ∧
    sprinklerTimerRequired 19 = true ∧
    separation .propertyLine .surfaceApplication { commercialTimer := true } = some 10 := by decide

/-! ### Table V, Table XIII and the § 285.33 text -/

/-- Table XIII's standard absorptive drainfield column agrees with Table V's
subsoil texture: suitable in exactly Ib, II and III. -/
theorem absorptive_matches_tableV (c : SoilClass) :
    ((tableXIII .absorptive .septicTank).map fun r => (r.at (.soil c)).ok) = some (tableVTexture c) := by
  cases c <;> rfl

/-- Table XIII's depth columns agree with § 285.33 wherever the text sets one. -/
theorem tableXIII_depths_match_text :
    [(Disposal.absorptive, Treatment.septicTank), (.pumpedEffluent, .septicTank),
     (.lowPressureDosing, .septicTank), (.lowPressureDosing, .secondary), (.mound, .septicTank),
     (.mound, .secondary), (.drip, .secondary), (.drip, .septicTank)].all
      (fun (d, t) => ((tableXIII d t).bind fun r =>
        match r.groundwaterIn, r.restrictiveIn with
        | some g, some x => some (g, x)
        | _, _ => none) == textDepths d t) = true := by decide

/-- **Leaching chambers in Class Ia: table and text disagree.** Table XIII
marks leaching chambers after secondary treatment "S(5)" in Class Ia;
§ 285.33(c)(2)(B) says they "shall not be used for absorptive drainfields in
Class Ia". -/
theorem leaching_chamber_Ia_conflict :
    ((tableXIII .leachingChamber .secondary).map (·.ia)) = some .S5 ∧
    leachingChamberAllowedIn .Ia = false := by decide

/-- Every listed method is unsuitable in Class IV except where § 285.33 says
otherwise (ET, pumped effluent, drip, LPD, mound, surface application). -/
theorem classIV_unsuitable_for_trench_methods :
    [Disposal.absorptive, .leachingChamber, .gravellessPipe, .soilSubstitution].all
      (fun d => [Treatment.septicTank, .secondary].all fun t =>
        (tableXIII d t).map (·.iv) == some .U) = true := by decide

/-! ### Separation distances -/

/-- A public water well is the farthest-reaching feature in every column of
Table X: no other feature needs more distance from any part. -/
theorem publicWell_is_farthest (f : Feature) (p : Part) (d : Design) :
    (separation f p d).getD 0 ≤ (separation .publicWell p d).getD 0 := by
  rcases d with ⟨ra, s, l, t⟩
  cases f <;> cases p <;> cases s <;> cases l <;> cases t <;> simp only [separation] <;>
    (try split) <;> (try split) <;> simp

/-- A lined ET bed never needs more distance than an unlined one or a soil
absorption system. -/
theorem lined_no_farther (f : Feature) (d : Design) :
    (separation f .linedET d).getD 0 ≤ (separation f .absorption d).getD 0 := by
  rcases d with ⟨ra, s, l, t⟩
  cases f <;> cases s <;> cases l <;> simp [separation]

/-- **The drip stream cell reads two ways.** With secondary treatment and
`Ra ≤ 0.1`, the reading used here gives 25 feet and the other 50 — under
which treating the effluent would *raise* the distance. -/
theorem drip_stream_readings_differ :
    separation .surfaceWater .drip { ra := 10, secondaryDisinfected := true } = some 25 ∧
    dripStreamB { ra := 10, secondaryDisinfected := true } = 50 := by decide

/-! ### Worked cases -/

-- A three-bedroom house with water saving devices: 240 gal/day; Table II tank 750 gallons.
example : withSaving 300 = 240 ∧ tankVolume 240 = 750_00 := by decide
-- Five bedrooms, no saving devices: 450 gal/day, 1,250-gallon tank; 1,200 gal/day: 2,650 gallons.
example : qByBedrooms 5 = some 450 ∧ tankVolume 450 = 1250_00 ∧ tankVolume 1200 = 2650_00 := by decide
-- 300 gal/day in Class III: 1,500 sq ft; 2-ft trench 375 ft long (Table VIII agrees).
example : absorptiveArea 300 20 = 1500 ∧ lengthShort 1500 20 = 375 ∧ lengthExact 1500 20 = 374 := by
  decide
-- ET bed in Houston for 240 gal/day: 1.6 × 240 / 0.07 = 5,485.7, so 5,486 sq ft.
example : etArea 240 houstonRet = 5486 := by decide
-- Pumped effluent, four bedrooms: 1,800 ft of pipe in at least 26 lines of ≤ 70 ft.
example : pumpedPipeFt 4 = 1800 ∧ pumpedMinLines 4 = 26 := by decide
-- Sand filter for 300 gal/day: 250 sq ft; drip field for 1,500 sq ft: 375 emitters.
example : sandFilterArea 300 = 250 ∧ dripEmitters 1500 = 375 := by decide
-- Mounds: 1.5% slope no ratio; 5% slope with shallow rock 7:1; 10% slope not allowed.
example : moundMinRatio 15 true = none ∧ moundMinRatio 50 true = some 7 ∧
    moundMinRatio 50 false = some 4 ∧ moundAllowed 100 = false := by decide
-- A tank and a drip field near a stream on Class IV (Ra 0.10) soil.
example : separation .surfaceWater .tank {} = some 50 ∧
    separation .surfaceWater .drip { ra := 10 } = some 25 := by decide
-- Excavation 24 in deep where frost reaches 40 in: allowed to 46 in; 50 in is too deep.
example : excavationOk 24 40 18 = true ∧ excavationOk 50 40 18 = false := by decide

end TxLaw.Harris.Rules.OnSiteSewage
