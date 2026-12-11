import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 26, Article VIII: off-street parking and loading

Written from the printed code (Supplement No. 92), §§ 26-471 to 26-588: when the
article applies, how many parking spaces, bicycle spaces and loading berths a
building needs, the reductions and off-site and shared parking allowed, the
grace periods when leased or valet parking is lost, special parking areas,
variances, and design standards.

1. **Types** – requirements are counted in thousandths of a space ("milli-
   spaces"), so the table's 1.333 and 0.75 are exact; floor areas in square
   feet (or tenths of a square foot where the gap matters).
2. **The text** – § 26-491 rounding, the § 26-492 table for the uses written
   out, the § 26-495 shopping-center increment, § 26-496 bicycle spaces, the
   reductions of §§ 26-497, 26-498, 26-503, 26-504, off-site distances
   (§ 26-499), the shared-parking formula (§ 26-500), grace periods (§§ 26-501,
   26-502), loading berths (§ 26-522), procedure deadlines, design limits.
3. **Statements and proofs.**

Findings, each stated as a theorem:

* **Square feet between the rows.** § 26-492 sets a second dwelling unit at "+0
  parking space if the unit is 1,000 sf or less" and "+1 parking space if the unit
  is 1,001 sf—1,500 sf"; a unit of 1,000.5 square feet is in neither row
  (`fractional_square_feet_gap`). Courtyard lots ("1,000 sf or less" /
  "1,001—1,800 sf") have the same gap. Minor: floor areas are ordinarily
  measured in whole square feet, and § 26-491 does not round areas.
* **No row above the top.** A second dwelling unit over 1,500 square feet, and a
  courtyard-style unit over 1,800, have no row (`no_row_above_top`). For the
  courtyard unit the general single-family row (2.0) is a natural fallback; for
  the second unit, § 26-493 (unspecified uses, the director decides).
* **The table's shopping-center labels and the definitions disagree at the
  edges.** § 26-492 labels strip centers "up to 25,000", neighborhood
  "25,000—100,000" and regional "over 100,000"; § 26-472 defines strip as "below
  25,000", neighborhood "greater than or equal to 25,000 ... and less than
  100,000" and regional "greater than or equal to 100,000". At exactly 25,000 and
  100,000 square feet they classify differently (`shopping_center_edges`). The
  base rate is the same 4.0, so only the § 26-495 increment turns on it. (§ 26-471(d)
  does not settle it: it speaks of conflicts between this article and "any other
  provision of this Code"; the natural reading is that the defined terms govern
  and the table's parentheticals only describe them.)
* **Bicycle spaces fall at exactly 25,000 square feet.** § 26-496 requires "one
  bicycle space ... for a use that contains more than 5,000 ... and less than
  25,000 square feet of GFA" and "An additional bicycle parking space ... for
  each incremental 25,000 square feet ... between 25,000 ... and 150,000".
  § 26-491(b) rounds any fractional bicycle requirement up, so a part of an
  increment counts as a space. Read literally (no base space at or above
  25,000), a use of exactly 25,000 square feet needs none while 24,999 and
  25,001 each need one (`literal_bicycle_drop`); the drop is confined to that
  one area. Read as one base space plus increments ("additional"), the count
  never falls (`cumulative_bicycle_monotone`). Above 150,000 no more are added.
* **Loading berths for part of an increment.** § 26-522 adds a berth for "Each
  additional 50,000 square feet" (food) or "60,000" (retail); a 60,000 square-
  foot restaurant needs one berth or two by reading (`partial_increment_readings`).
  § 26-491's rounding speaks of parking and bicycle spaces, not berths.
* **"Up to" versus "up to and including".** § 26-522's office rows read "Up to
  300,000 ... None; 300,000 up to 750,000 ... 1.0; 750,000 up to and including
  1,500,000 ... 2.0". Taking "up to" as exclusive (as the contrast with "up to
  and including" suggests) gives one answer for every area
  (`office_rows_exclusive_ok`); taking it as inclusive gives two at 300,000 and
  750,000 (`office_rows_inclusive_overlap`).
* **The longest grace period** for lost leased parking is 330 days (120 + 120 + 90)
  and for lost valet parking 30 days (`lease_grace_max`, `valet_grace_max`).
* **Restaurant and bar classes never drop at a size boundary**
  (`food_classes_rise_at_boundaries`).

Not modelled: the shared-parking percentages of § 26-500(b) (the table is
garbled in the source; the formula is written out with the percentages as
input), uses of § 26-492 other than those written out, site plan contents,
special-parking-area findings and variance criteria (Bool inputs where used),
the construction code. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch26OffStreet

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Article VIII cites: "the Texas Transportation Code,
section 551.201" (in its definitions), and Property Code chapters on
condominiums (in its definitions); with the general enforcement authority. -/
def cites : List (Code × String) := [(.TN, "551.201"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["26-471", "26-472", "26-474", "26-475", "26-476", "26-489", "26-490", "26-491", "26-492",
   "26-494", "26-495", "26-496", "26-497", "26-498", "26-499", "26-500", "26-501", "26-502",
   "26-503", "26-504", "26-511", "26-512", "26-513", "26-519", "26-521", "26-522", "26-523",
   "26-561", "26-562", "26-564", "26-565", "26-582", "26-583", "26-584", "26-585", "26-586",
   "26-587", "26-588"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Applicability and penalty -/

/-- § 26-471(b): the article applies to "(1) The construction of a new building;
(2) The alteration of an existing building or tract where the alteration results
in an increase in the parking factor; (3) A change of use classification; (4) The
modification of a parking facility that results in the elimination of any
parking space, loading berth, or bicycle space otherwise required ...; (5) An
alteration of a shopping center ... that results in the addition or alteration
of a class 6 or 7 use". -/
def triggered (newBuilding factorUp useChange removesRequired shoppingClass67 : Bool) : Bool :=
  newBuilding || factorUp || useChange || removesRequired || shoppingClass67

/-- § 26-471(c): not applicable to a public school's temporary classroom if the
construction necessitating it is reasonably likely not to "continue for more
than five years" (and it serves state student/teacher ratios). Years. -/
def tempClassroomExempt (years : Nat) (ratios : Bool) : Bool := years ≤ 5 && ratios

/-- § 26-476(a): "fined an amount not less than $100.00 and not more than $500.00.
Each day that a violation continues shall constitute a separate offense."
(b): fees doubled when work precedes compliance. -/
def fineRange (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)
def feeDue (fee : Cents) (builtFirst : Bool) : Cents := if builtFirst then 2 * fee else fee

/-- § 26-475(d): a title report or abstractor's certificate "prepared within 30
days prior to the date submitted". -/
def titleReportFresh (daysOld : Nat) : Bool := daysOld ≤ 30

/-! ## 2. Rounding and the table -/

/-- § 26-491(a): "If the parking space requirements ... result in a fractional
requirement that is 0.5 or greater, the applicant ... shall provide parking
spaces equal to the next higher whole number." **A choice:** a fraction below
0.5 is dropped (the text says nothing of it). Milli-spaces in, spaces out. -/
def roundParking (milli : Nat) : Nat := (milli + 500) / 1000

/-- § 26-491(b): "If the bicycle space requirements ... result in a fractional
requirement, the applicant ... shall provide bicycle spaces equal to the next
higher whole number." -/
def roundBicycle (milli : Nat) : Nat := (milli + 999) / 1000

/-- A rate per 1,000 square feet, given in milli-spaces per 1,000 square feet,
applied to an area: `perThousand 2500 gfa` is "2.5 parking spaces for every
1,000 square feet". -/
def perThousand (rateMilli sqft : Nat) : Nat := rateMilli * sqft / 1000

/-- § 26-492 Class 1 a.: "Office 2.5 parking spaces for every 1,000 square feet of
GFA or 2.75 ... of UFA"; b. "Financial facility 4.0". -/
def officeMilli (gfa : Nat) : Nat := perThousand 2500 gfa
def financialMilli (gfa : Nat) : Nat := perThousand 4000 gfa

/-- § 26-492 Class 2 a.: apartments, "1.250 parking spaces for each efficiency
dwelling unit 1.333 ... one-bedroom ... 1.666 ... two-bedroom ... 2.0 ... 3 or more
bedrooms". Bedrooms (0 for an efficiency). -/
def apartmentUnitMilli (bedrooms : Nat) : Nat :=
  match bedrooms with
  | 0 => 1250
  | 1 => 1333
  | 2 => 1666
  | _ => 2000

/-- § 26-492 Class 2 b.: single-family, "2.0 parking spaces for each dwelling
unit, except 1.0 parking space per dwelling unit that is 1,500 sf or less".
Area in tenths of a square foot. -/
def singleFamilyMilli (tenthsSf : Nat) : Nat := if tenthsSf ≤ 15000 then 1000 else 2000

/-- § 26-492 Class 2 b.: a second dwelling unit "needs +0 parking space if the
unit is 1,000 sf or less +1 parking space if the unit is 1,001 sf—1,500 sf".
Tenths of a square foot; `none` where no row applies. -/
def secondUnitMilli (tenthsSf : Nat) : Option Nat :=
  if tenthsSf ≤ 10000 then some 0
  else if 10010 ≤ tenthsSf ∧ tenthsSf ≤ 15000 then some 1000
  else none

/-- § 26-492 Class 2 b.: courtyard-style lots, "1.0 parking space per dwelling
unit 1,000 sf or less", "2.00 parking spaces per dwelling unit is 1,001—1,800 sf".
Tenths of a square foot. -/
def courtyardMilli (tenthsSf : Nat) : Option Nat :=
  if tenthsSf ≤ 10000 then some 1000
  else if 10010 ≤ tenthsSf ∧ tenthsSf ≤ 18000 then some 2000
  else none

/-- § 26-492 Class 2 f.: hotel or motel, "1.0 parking space for each sleeping room
up and including 250 rooms; 0.75 ... from 251 rooms to 500 rooms; 0.50 ... in
excess of 500 rooms". Read as tiers, each rate on the rooms in its tier. -/
def hotelMilli (rooms : Nat) : Nat :=
  1000 * min rooms 250 + 750 * (min rooms 500 - min rooms 250) + 500 * (rooms - min rooms 500)

/-- § 26-492 Class 2 g.: multi-unit residential, "1.0 Parking space per dwelling
unit 1,000 sf or less 2.0 parking spaces per dwelling unit greater than 1,000 sf". -/
def murUnitMilli (sqft : Nat) : Nat := if sqft ≤ 1000 then 1000 else 2000

/-- Restaurant and bar classes of § 26-472, by size. GFA plus counted outdoor
area, in square feet. -/
inductive Food where
  | small | neighborhood | restaurant | tavern | smallBar | bar
  deriving DecidableEq, Repr

/-- § 26-472: a small restaurant is "less than or equal in size to 3,000 square
feet" (plus 15% outdoor), a neighborhood restaurant "greater ... than 3,000 ...
but less than or equal to 4,500"; a tavern or pub "less than or equal ... to 2,500"
(plus outdoor), a small bar "greater ... than 2,500 ... but less than or equal to
4,000". -/
def restaurantClass (size : Nat) : Food :=
  if size ≤ 3000 then .small else if size ≤ 4500 then .neighborhood else .restaurant

def barClass (size : Nat) : Food :=
  if size ≤ 2500 then .tavern else if size ≤ 4000 then .smallBar else .bar

/-- § 26-492 Class 7: per 1,000 square feet, "Small restaurant 8.0", "Neighborhood
restaurant 9.0", "Restaurant 10.0", "Tavern or pub 10.0", "Small bar 12.0", "Bar,
club or lounge 14.0". -/
def foodRate : Food → Nat
  | .small => 8000 | .neighborhood => 9000 | .restaurant => 10000
  | .tavern => 10000 | .smallBar => 12000 | .bar => 14000

def restaurantMilli (size : Nat) : Nat := perThousand (foodRate (restaurantClass size)) size
def barMilli (size : Nat) : Nat := perThousand (foodRate (barClass size)) size

/-- Shopping-center classes. -/
inductive Center where
  | strip | neighborhood | regional
  deriving DecidableEq, Repr

/-- § 26-472's definitions: strip "below 25,000", neighborhood "greater than or
equal to 25,000 square feet and less than 100,000", regional "greater than or
equal to 100,000". -/
def centerByDefinition (gfa : Nat) : Center :=
  if gfa < 25000 then .strip else if gfa < 100000 then .neighborhood else .regional

/-- § 26-492's labels: strip "(up to 25,000 square feet of GFA)", neighborhood
"(25,000—100,000 ...)", regional "(over 100,000 ...)". The labels that fit. -/
def centerByTable (gfa : Nat) : List Center :=
  (if gfa ≤ 25000 then [.strip] else []) ++
  (if 25000 ≤ gfa ∧ gfa ≤ 100000 then [.neighborhood] else []) ++
  (if 100000 < gfa then [.regional] else [])

/-- § 26-495: a strip or neighborhood center with "20 percent or more of its GFA
as a class 6 or 7 use" provides "the incremental increase in the number of
parking spaces required for the class 6 or 7 use classification in excess of the
20 percent of its GFA". **A choice:** the increment is the class 6/7 rate less
the center's 4.0, on the class 6/7 area beyond 20 percent. (A strip center with a
tavern, small bar or bar provides the increment on all of it.) -/
def centerIncrementMilli (c : Center) (total gfa67 rate67 : Nat) (hasBar : Bool) : Nat :=
  match c with
  | .regional => 0
  | .strip | .neighborhood =>
    let over := if c == .strip && hasBar then gfa67 else gfa67 - total / 5
    if 5 * gfa67 < total && !(c == .strip && hasBar) then 0
    else perThousand (rate67 - 4000) over

/-! ### Bicycle spaces -/

/-- The § 26-496 increments: "for each incremental 25,000 square feet of GFA
between 25,000 ... and 150,000", a part of an increment rounded up as
§ 26-491(b) requires ("shall provide bicycle spaces equal to the next higher
whole number"). -/
def bicycleIncrements (gfa : Nat) : Nat :=
  if 25000 ≤ gfa then (min gfa 150000 - 25000 + 24999) / 25000 else 0

/-- § 26-496 read literally: one space for "more than 5,000 ... and less than
25,000 square feet", and the increments above. -/
def bicycleLiteral (gfa : Nat) : Nat :=
  (if 5000 < gfa ∧ gfa < 25000 then 1 else 0) + bicycleIncrements gfa

/-- § 26-496 read cumulatively: the one space applies to every use over 5,000,
and the increments add to it. -/
def bicycleCumulative (gfa : Nat) : Nat :=
  (if 5000 < gfa then 1 else 0) + bicycleIncrements gfa

/-! ### Reductions -/

/-- § 26-497: "a reduction of one parking space for every four additional bicycle
spaces", at most "ten percent of the number of parking spaces required by
section 26-492", not for single-family or multi-unit residential. -/
def bicycleReduction (required extraBikes : Nat) (residential : Bool) : Nat :=
  if residential then 0 else min (extraBikes / 4) (required / 10)

/-- § 26-498: a protected landmark or contributing structure: "the total number of
parking spaces required ... shall be reduced by 40 percent", unless altered
without a certificate of appropriateness. -/
def historicRequired (required : Nat) (certificateOk : Bool) : Nat :=
  if certificateOk then required - required * 40 / 100 else required

/-- § 26-503(a): on a secondary transit-oriented development street, "reduced by 50
percent if ... (2) The applicant does not receive an additional reduction ... by
section 26-497 or 26-498". -/
def todRequired (required : Nat) (otherReduction : Bool) : Nat :=
  if otherReduction then required else required - required / 2

/-- § 26-504(a), (g): the director may approve "a reduction of up to five parking
spaces", never to a use previously granted a variance (f). -/
def adminModification (requested : Nat) (priorVariance : Bool) : Nat :=
  if priorVariance then 0 else min requested 5

/-- § 26-504(b)–(e): post the application "Within five business days"; comments
open "not less than 30 days" after mailing; decide "On or before the 15th day after
the close of the public comment period or the date of the most recent submittal
... whichever date is longer". Day numbers. -/
def adminDecisionDue (commentClose lastSubmittal : Nat) : Nat := max commentClose lastSubmittal + 15

/-! ### Off-site parking -/

/-- § 26-499(a): how much of the requirement may be off site at a walking distance
`feet`, in percent. (1) "less than 500 feet": all; (2) up to 25 percent "Less than
800 feet" (building under 30,000 sf) or "Less than 1,000 feet" with pedestrian
amenities; (3) a freestanding class 7 use: up to 75 percent "up to 1,000 feet" if
valet-only, valet all hours, 25 percent within 250 feet, and annual
certification. -/
def offSitePercent (feet gfa : Nat) (amenities class7Valet : Bool) : Nat :=
  if feet < 500 then 100
  else if class7Valet && feet ≤ 1000 then 75
  else if gfa < 30000 && (feet < 800 || (feet < 1000 && amenities)) then 25
  else 0

/-! ### Shared parking -/

/-- § 26-500(b): "(1) Determine the number of parking spaces required ... for each
use classification individually; (2) Multiply ... by the corresponding percentage
... for each time period ...; (3) Add ... This is the column total for each
column; and (4) Determine the largest column total. This is the shared parking
space requirement." Each use: its requirement and its percentages per period. -/
def sharedRequirement (uses : List (Nat × List Nat)) (periods : Nat) : Nat :=
  ((List.range periods).map fun p =>
    (uses.map fun (req, pcts) => req * pcts.getD p 0 / 100).sum).foldl max 0

/-- § 26-500(d): the director "may approve an additional reduction of up to ten
percent of the required number of shared parking spaces". -/
def sharedFloor (shared : Nat) : Nat := shared - shared / 10

/-! ### Grace periods -/

/-- § 26-501(b): leased parking lost: 90 days, or 120 "through no fault"; the
director "shall grant an additional 120 day extension" on a showing; the
commission "an additional 90 day extension". -/
def leaseGrace (noFault directorExt commissionExt : Bool) : Nat :=
  (if noFault then 120 else 90) + (if directorExt then 120 else 0) + (if commissionExt then 90 else 0)

/-- § 26-502(b): valet services lost: "a 15 day grace period" and "an additional
15 day extension". -/
def valetGrace (ext : Bool) : Nat := 15 + (if ext then 15 else 0)

/-- § 26-501(a)(7): a memorandum of lease must show "an effective term of at
least one year"; (c) annual certification "not more than one year" after the
last approval. Days. -/
def leaseTermOk (days : Nat) : Bool := 365 ≤ days
def certificationTimely (daysSince : Nat) : Bool := daysSince ≤ 365

/-! ### Special parking areas and variances: deadlines -/

/-- § 26-513(a): notice to owners "within 500 feet" by mail "no later than 20 days
before" the hearing; § 26-519(a): the commission reviews "Within 60 days" of the
planning official's report; § 26-512(b)(2): facilities "with more than 40
parking spaces" are listed. -/
def spaNoticeOk (feet daysBefore : Nat) : Bool := feet ≤ 500 && 20 ≤ daysBefore
def spaReviewTimely (days : Nat) : Bool := days ≤ 60
def listedFacility (spaces : Nat) : Bool := 40 < spaces

/-- § 26-511(a): a management entity with "a demonstrated perpetual commitment"
may apply; the application carries a fee, notice costs, a plan and a map. -/
def spaApplicationComplete (entity fee noticeCosts plan map : Bool) : Bool :=
  entity && fee && noticeCosts && plan && map

/-- § 26-561(b): the director forwards a complete variance application "Within
seven days"; § 26-562(a), (d): mail notice and posted signs "not later than 20
days" / "not less than 20 days" before the meeting; signs "a minimum of four by
eight feet" and "no more than 15 feet from the public right-of-way"; more than
four signs may be replaced by an approved alternative. -/
def varianceForwardTimely (days : Nat) : Bool := days ≤ 7
def varianceNoticeOk (mailDays signDays : Nat) : Bool := 20 ≤ mailDays && 20 ≤ signDays
def varianceSignOk (hFt wFt ftFromRow : Nat) : Bool :=
  ((4 ≤ hFt && 8 ≤ wFt) || (8 ≤ hFt && 4 ≤ wFt)) && ftFromRow ≤ 15
def signsRequired (streetsBordering : Nat) (alternativeApproved : Bool) : Nat :=
  if 4 < streetsBordering && alternativeApproved then 4 else streetsBordering

/-- § 26-564: the commission grants (if the § 26-563 criteria are met), denies, or
defers; § 26-565: a variance applies "only to the specific building or tract and
use classification". -/
def varianceApplies (granted sameTractAndUse : Bool) : Bool := granted && sameTractAndUse

/-! ### Loading berths -/

/-- § 26-522 Category 1, office, with "up to" exclusive: none below 300,000; one
from 300,000 below 750,000; two from 750,000 to 1,500,000 inclusive; three above. -/
def officeBerths (gfa : Nat) : Nat :=
  if gfa < 300000 then 0 else if gfa < 750000 then 1 else if gfa ≤ 1500000 then 2 else 3

/-- The office rows that fit an area, with "up to" read as inclusive. -/
def officeRowsInclusive (gfa : Nat) : List Nat :=
  (if gfa ≤ 300000 then [0] else []) ++ (if 300000 ≤ gfa ∧ gfa ≤ 750000 then [1] else []) ++
  (if 750000 ≤ gfa ∧ gfa ≤ 1500000 then [2] else []) ++ (if 1500000 < gfa then [3] else [])

/-- § 26-522 Categories 5 and 6: food, "Up to 25,000 ... None; 25,000 up to and
including 50,000 ... 1.0; Each additional 50,000 square feet ... beyond 50,000 ...
1.0"; retail, "Up to 10,000 ... None; 10,000 up to and including 60,000 ... 1.0;
Each additional 60,000 ... beyond 60,000 ... 1.0". `partial` counts a part of an
increment as a berth. -/
def incrementBerths (step gfa : Nat) (part : Bool) : Nat :=
  let beyond := gfa - step
  if part then (beyond + step - 1) / step else beyond / step

def foodBerths (gfa : Nat) (part : Bool) : Nat :=
  if gfa < 25000 then 0 else 1 + incrementBerths 50000 gfa part

def retailBerths (gfa : Nat) (part : Bool) : Nat :=
  if gfa < 10000 then 0 else 1 + incrementBerths 60000 gfa part

/-- § 26-522 Category 2: apartments "With More Than 50 Total Dwelling Units":
none up to 30 units per acre; above that one berth, "minimum size of 10' × 40'". -/
def apartmentBerths (units unitsPerAcre : Nat) : Nat :=
  if 50 < units && 30 < unitsPerAcre then 1 else 0

/-- § 26-523(a): "minimum dimensions of ten feet wide and 55 feet long". Feet. -/
def berthOk (w l : Nat) : Bool := 10 ≤ w && 55 ≤ l

/-! ### Design -/

/-- § 26-582(c): "A parking space shall not be in tandem unless the tandem parking
space is reserved for use by occupants of the same residential unit". -/
def tandemOk (tandem sameUnit : Bool) : Bool := !tandem || sameUnit

/-- § 26-583(b)(2): a rack lets a U-lock reach "locking points between one foot and
three feet from the ground". Inches. -/
def lockPointOk (inches : Nat) : Bool := 12 ≤ inches && inches ≤ 36

/-- § 26-585: "A maximum of 35 percent of the parking spaces required ... may be
designed and reserved for small or compact cars"; none "in any building or tract
designed to be used for residential purposes or in parking facilities with less
than 40 parking spaces". -/
def compactAllowed (required facilitySpaces : Nat) (residential : Bool) : Nat :=
  if residential || facilitySpaces < 40 then 0 else required * 35 / 100

/-- § 26-586(a)–(b): a lift only in a special parking area whose plan provides
for it, or inside a multi-story garage with screening and maintenance the
director accepts; never over or blocking a required space. -/
def liftOk (inSpaWithPlan inGarageApproved overRequired : Bool) : Bool :=
  (inSpaWithPlan || inGarageApproved) && !overRequired

/-- § 26-584(a)(5) (and § 26-499(a)(3)b.): required spaces in a valet-only plan
need valet "during all operating hours of the use classification". -/
def valetCoverageOk (valetHours operatingHours : Nat) : Bool := operatingHours ≤ valetHours

/-- § 26-587: "When only one parking space is required under this article,
accessible parking requirements shall be in addition to the one". Spaces to
build given the required count and the accessible count state law sets. -/
def withAccessible (required accessible : Nat) : Nat :=
  if required = 1 then 1 + accessible else max required accessible

/-- § 26-588: no new parking for rebuilding after a casualty "not intentionally
caused by the owner" if "the estimated cost to rebuild is less than 75 percent of
the estimated replacement cost", with no rise in the parking factor or use
change. -/
def casualtyExempt (intentional : Bool) (rebuild replacement : Nat) (factorUp : Bool) : Bool :=
  !intentional && decide (100 * rebuild < 75 * replacement) && !factorUp

/-- § 26-489: parking "on the same tract as the use classification ... except as
otherwise provided"; § 26-490(2): only excess spaces may be used for other
purposes. Spaces free for other uses. -/
def freeForOtherUse (provided required : Nat) : Nat := provided - required

/-- § 26-494: a change of use in a grandfathered building needs no more parking
if spaces are maintained, the new use needs fewer than the current use would,
and a change into class 7 is only to a take-out restaurant. -/
def grandfatherOk (maintained lowerRequirement intoClass7 takeOut : Bool) : Bool :=
  maintained && lowerRequirement && (!intoClass7 || takeOut)

/-- § 26-474(c): a plan or permit issued on erroneous documentation "is void ...
without the necessity of any action". -/
def permitStands (issued erroneous : Bool) : Bool := issued && !erroneous

/-! ## 3. Statements and proofs -/

/-- 2.4 spaces round to 2, 2.5 to 3; any fraction of a bicycle space rounds up. -/
example : roundParking 2400 = 2 ∧ roundParking 2500 = 3 ∧ roundBicycle 1001 = 2 ∧ roundBicycle 1000 = 1 := by
  decide

/-- A 10,000 square-foot office needs 25 spaces; a 3,000 square-foot small
restaurant 24; a 4,000 square-foot small bar 48. -/
example : roundParking (officeMilli 10000) = 25 ∧ roundParking (restaurantMilli 3000) = 24 ∧
    roundParking (barMilli 4000) = 48 := by decide

/-- A 1,000.5 square-foot second unit has no row. -/
theorem fractional_square_feet_gap :
    secondUnitMilli 10005 = none ∧ courtyardMilli 10005 = none ∧
    secondUnitMilli 10000 = some 0 ∧ secondUnitMilli 10010 = some 1000 := by decide

/-- No second-unit row above 1,500 square feet; no courtyard row above 1,800. -/
theorem no_row_above_top (t : Nat) :
    (15000 < t → secondUnitMilli t = none) ∧ (18000 < t → courtyardMilli t = none) := by
  constructor <;> intro h
  · have h1 : ¬ t ≤ 10000 := by omega
    have h2 : ¬ (10010 ≤ t ∧ t ≤ 15000) := by omega
    simp [secondUnitMilli, h1, h2]
  · have h1 : ¬ t ≤ 10000 := by omega
    have h2 : ¬ (10010 ≤ t ∧ t ≤ 18000) := by omega
    simp [courtyardMilli, h1, h2]

/-- A 600-room hotel: 250 + 187.5 + 50 = 487.5, so 488 spaces. -/
example : hotelMilli 600 = 487500 ∧ roundParking (hotelMilli 600) = 488 := by decide

/-- The hotel tiers never make a bigger hotel need fewer spaces. -/
theorem hotel_monotone (r : Nat) : hotelMilli r ≤ hotelMilli (r + 1) := by
  simp only [hotelMilli]
  omega

/-- Apartments: a building of 10 one-bedroom units needs 13.33, so 13 spaces. -/
example : roundParking (10 * apartmentUnitMilli 1) = 13 := by decide

/-- At every class boundary the larger class needs at least as much. -/
theorem food_classes_rise_at_boundaries :
    restaurantMilli 3000 ≤ restaurantMilli 3001 ∧ restaurantMilli 4500 ≤ restaurantMilli 4501 ∧
    barMilli 2500 ≤ barMilli 2501 ∧ barMilli 4000 ≤ barMilli 4001 := by decide

/-- At exactly 25,000 and 100,000 square feet the table's labels and the
definitions part ways. -/
theorem shopping_center_edges :
    centerByDefinition 25000 = .neighborhood ∧ centerByTable 25000 = [.strip, .neighborhood] ∧
    centerByDefinition 100000 = .regional ∧ centerByTable 100000 = [.neighborhood] := by decide

/-- Away from the edges they agree. -/
example : centerByTable 24999 = [centerByDefinition 24999] ∧ centerByTable 50000 = [centerByDefinition 50000] ∧
    centerByTable 100001 = [centerByDefinition 100001] := by decide

/-- A 20,000 square-foot strip center with 6,000 square feet of restaurant (10.0):
the 2,000 beyond 20 percent add 12 spaces; with only 3,000 of restaurant,
nothing. -/
example : centerIncrementMilli .strip 20000 6000 10000 false = 12000 ∧
    centerIncrementMilli .strip 20000 3000 10000 false = 0 := by decide

/-- Read literally, § 26-496 asks one bicycle space of a 24,999 square-foot use,
none of a 25,000 one, and (with § 26-491(b)'s rounding) one again of 25,001. -/
theorem literal_bicycle_drop :
    bicycleLiteral 24999 = 1 ∧ bicycleLiteral 25000 = 0 ∧ bicycleLiteral 25001 = 1 ∧
    bicycleLiteral 30000 = 1 := by decide

/-- Read cumulatively, the count never falls as the building grows. -/
theorem cumulative_bicycle_monotone (g : Nat) : bicycleCumulative g ≤ bicycleCumulative (g + 1) := by
  simp only [bicycleCumulative, bicycleIncrements]
  split <;> split <;> split <;> split <;> omega

/-- Neither reading adds spaces past 150,000. -/
example : bicycleCumulative 150000 = 6 ∧ bicycleCumulative 400000 = 6 := by decide

/-- Twenty extra bicycle spaces would save five parking spaces, but the 10 percent
cap on a 30-space requirement allows three. -/
example : bicycleReduction 30 20 false = 3 ∧ bicycleReduction 30 20 true = 0 := by decide

/-- A landmark needing 50 spaces needs 30; on a TOD street with no other
reduction, 25. The TOD cut is refused if another was taken. -/
example : historicRequired 50 true = 30 ∧ todRequired 50 false = 25 ∧ todRequired 50 true = 50 := by
  decide

/-- The administrative modification is capped at five and barred after a variance. -/
example : adminModification 8 false = 5 ∧ adminModification 3 true = 0 := by decide

/-- Off-site: 450 feet, all; 750 feet for a small building, a quarter; 900 feet
with amenities, a quarter; a valet-only restaurant lot at 1,000 feet, three
quarters. -/
example : offSitePercent 450 50000 false false = 100 ∧ offSitePercent 750 20000 false false = 25 ∧
    offSitePercent 900 20000 true false = 25 ∧ offSitePercent 900 20000 false false = 0 ∧
    offSitePercent 1000 5000 false true = 75 ∧ offSitePercent 750 40000 false false = 0 := by decide

/-- The shared formula: an office needing 100 and an apartment needing 100, with
illustrative day/night percentages (office 100/10; apartment 60/100, then 10/100)
share 160, then 110, not 200. (The percentages are not the § 26-500(b) table's.) -/
example : sharedRequirement [(100, [100, 10]), (100, [60, 100])] 2 = 160 ∧
    sharedRequirement [(100, [100, 10]), (100, [10, 100])] 2 = 110 := by decide

/-- § 26-500(d): a further 10 percent off a shared requirement of 110 leaves 99. -/
example : sharedFloor 110 = 99 := by decide

/-- The longest grace for lost leased parking is 330 days; the shortest 90. -/
theorem lease_grace_max (a b c : Bool) : 90 ≤ leaseGrace a b c ∧ leaseGrace a b c ≤ 330 := by
  cases a <;> cases b <;> cases c <;> decide

/-- Valet parking lost: 30 days at most. -/
theorem valet_grace_max (e : Bool) : valetGrace e ≤ 30 := by cases e <;> decide

/-- With "up to" exclusive the office rows give one answer everywhere. -/
theorem office_rows_exclusive_ok :
    officeBerths 299999 = 0 ∧ officeBerths 300000 = 1 ∧ officeBerths 750000 = 2 ∧
    officeBerths 1500000 = 2 ∧ officeBerths 1500001 = 3 := by decide

/-- With "up to" inclusive, 300,000 and 750,000 square feet fit two rows each. -/
theorem office_rows_inclusive_overlap :
    officeRowsInclusive 300000 = [0, 1] ∧ officeRowsInclusive 750000 = [1, 2] ∧
    officeRowsInclusive 500000 = [1] := by decide

/-- A 60,000 square-foot restaurant: one berth or two; at exactly 100,000, two
either way. -/
theorem partial_increment_readings :
    foodBerths 60000 false = 1 ∧ foodBerths 60000 true = 2 ∧
    foodBerths 100000 false = 2 ∧ foodBerths 100000 true = 2 := by decide

/-- Retail: 10,000 square feet, one berth; 9,999, none. -/
example : retailBerths 9999 false = 0 ∧ retailBerths 10000 false = 1 ∧ retailBerths 120000 false = 2 := by
  decide

/-- A 60-unit apartment complex at 40 units an acre needs a berth; at 30, none. -/
example : apartmentBerths 60 40 = 1 ∧ apartmentBerths 60 30 = 0 ∧ apartmentBerths 50 100 = 0 := by decide

/-- A berth 10 by 54 feet is too short. -/
example : berthOk 10 55 = true ∧ berthOk 10 54 = false := by decide

/-- Compact spaces: 35 of 100 at a 120-space garage; none at a 39-space lot. -/
example : compactAllowed 100 120 false = 35 ∧ compactAllowed 100 39 false = 0 := by decide

/-- One required space and one accessible space: build two. -/
example : withAccessible 1 1 = 2 ∧ withAccessible 10 1 = 10 := by decide

/-- Rebuilding at 74 percent of replacement cost is exempt; at 75 percent it is
not. -/
example : casualtyExempt false 74 100 false = true ∧ casualtyExempt false 75 100 false = false := by decide

/-- Fines for three days: $300 to $1,500; a fee paid after building first is
doubled. -/
example : fineRange 3 = (dollars 300, dollars 1_500) ∧ feeDue (dollars 500) true = dollars 1_000 := by
  decide

/-- A grandfathered retail building may become a take-out restaurant without new
parking, not a sit-down one. -/
example : grandfatherOk true true true true = true ∧ grandfatherOk true true true false = false := by decide

/-- A variance decision is due 15 days after the later of the comment close and
the last submittal. -/
example : adminDecisionDue 30 40 = 55 := by decide

/-- Five bordering streets need five signs unless the director approves fewer. -/
example : signsRequired 5 false = 5 ∧ signsRequired 5 true = 4 ∧ varianceSignOk 4 8 15 = true ∧
    varianceSignOk 4 8 16 = false := by decide

/-- A U-lock point at 11 inches is too low. -/
example : lockPointOk 11 = false ∧ lockPointOk 12 = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def bicycleBase : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-496: does a use of 25,000 square feet or more need the one \
    bicycle space required for uses 'more than 5,000 ... and less than 25,000 square feet', \
    with the additional spaces on top?"
  assumed := "Both readings modelled (`bicycleLiteral`, `bicycleCumulative`); the cumulative \
    one avoids the drop at 25,000 (`literal_bicycle_drop`)."

def berthIncrement : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-522: does 'Each additional 50,000 square feet' (60,000 for \
    retail) require a berth for a part of an increment?"
  assumed := "Both readings modelled (`foodBerths`, `retailBerths` with `part`)."

def secondUnitAbove1500 : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 26-492: how much parking does a second dwelling unit over \
    1,500 square feet need, and a courtyard-style unit over 1,800?"
  assumed := "No row applies (`no_row_above_top`); § 26-493 or the general single-family \
    row would fill the gap."

theorem bicycleBase_settled : Settled bicycleBase := sorry
theorem berthIncrement_settled : Settled berthIncrement := sorry
theorem secondUnitAbove1500_settled : Settled secondUnitAbove1500 := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch26OffStreet
