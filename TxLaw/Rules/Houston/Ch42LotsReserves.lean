import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 42, Article III, Divisions 4–6: lots, reserves, easements and multi-family developments

Written from the printed code (Supplement No. 92; Chapter 42 as rewritten by
Ord. No. 2013-343 and amended through Ord. No. 2023-801), in three passes:

1. **Types** – a lot, a subdivision's lots, a courtyard style development, a
   multi-family development's units.
2. **The text, clause by clause** – lot design and access (§§ 42-180,
   42-187 to 42-189), lot size and its reductions (§§ 42-181 to 42-184), lot
   width (§ 42-185), single-family parking (§ 42-186), reserves (§§ 42-190,
   42-191), open space amenities plans (§ 42-192), partial replats (§ 42-193),
   courtyard style development (§ 42-194), the special minimum lot size block
   and area (§§ 42-197 to 42-208, including the § 42-202 formula), utility
   easements (§ 42-210), and multi-family private streets, access, hydrants,
   parking and open space (§§ 42-231 to 42-236), and multi-unit residential
   standards (§ 42-237).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **A hole in the compensating open space table.** § 42-182's city rows run
  "2,999—2,500", then "2,449—2,000"; an average lot of 2,450 to 2,499 square
  feet falls in no row (`cos_table_gap`). Read as the evident typo for
  "2,499", it gets 480 square feet in the city.
* **A lot equal to the special minimum is refused.** § 42-208(b) refuses a lot
  "smaller than or equal to the special minimum lot size"
  (`equal_lot_refused`), as § 42-179(b) does for building lines.
* **Completed on 24 May 2013.** § 42-207(a) gives 40 years after and 20 years
  before that day; the day itself gets neither (`may_24_2013_has_no_term`).
* **Government land in the § 42-202 formula.** The list leaves out lots "owned
  by a governmental entity or utility", but each lot's share is taken of "the
  total area of all lots"; if those lots are counted in the total and exceed 30
  percent of it, the running share never reaches 70 percent and the formula
  names no lot (`formula_can_name_no_lot`).
* **55 percent of the area, or of the lots?** § 42-201(f) measures support by
  "owners of 55 percent of the proposed area", then lets the director redraw
  boundaries "where the owners of 55 percent of the lots support"
  (`area_and_lot_counts_differ`).
* **Dead ends of exactly 500 feet.** § 42-235(1) allows a dead end "if the dead
  end is less than 500 feet" and then says "No dead end may be greater than 500
  feet" (`dead_end_500_two_answers`). The two sentences are worded with
  different boundaries but do not conflict: the first is the only permission
  for a dead end, so a 500-foot dead end is not allowed; the last adds nothing.
* **"A radius of 20 degrees"** for the ends of a § 42-232(e) "P" turnaround
  island states a radius in degrees; no length follows from it.
* **Stacking open space reductions.** § 42-236(c) and (d) each say the
  aggregate requirement "may be reduced"; whether both apply, and how, is not
  said (`reductions_stack_or_not`).

Choices, each marked "**A choice:**" where made: areas in square feet, lengths
in feet; parking fractions per § 42-234(a); "for every 6" counts whole sixes.

Not modelled: the judgments (identifiable character, "reasonably dry and flat", sufficient support)
that are inputs; the rows of § 42-190(c)'s reserve table (printed pp. 2958–2959) other than the
unrestricted reserve, and § 42-190(d)'s temporary access easements; drainage easement and private
easement plat notes (§§ 42-211, 42-212); application contents (§§ 42-198, 42-230). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch42LotsReserves

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for plats (Local Government Code ch. 212, § 212.0146 on replats of private
park land in § 42-252, § 212.015 replats). -/
def cites : List (Code × String) := [(.LG, "212.002"), (.LG, "212.015")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["42-180", "42-181", "42-182", "42-183", "42-184", "42-185", "42-186", "42-187", "42-188",
   "42-188.5", "42-189", "42-190", "42-191", "42-192", "42-193", "42-194", "42-197", "42-198",
   "42-199", "42-200", "42-201", "42-202", "42-203", "42-204", "42-206", "42-207", "42-208",
   "42-210", "42-231", "42-232", "42-233", "42-234", "42-235", "42-236", "42-237"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

inductive Place where
  | city | etj
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-! ### §§ 42-180, 42-181: lot design and size -/

/-- § 42-180(a)(3)–(5): each lot must "Ensure that direct vehicular access is provided from a street,
shared driveway, or alley"; "(4) When proposing a narrow lot, no more than 1 vehicular access from a
street is allowed. (5) No vehicular access is required for lots within a courtyard style development."
A narrow lot has "less than 44 feet of frontage" (§ 42-1). -/
def lotAccessOk (courtyard : Bool) (frontage streetAccesses otherAccesses : Nat) : Bool :=
  courtyard ||
  (1 ≤ streetAccesses + otherAccesses && (44 ≤ frontage || streetAccesses ≤ 1))

/-- § 42-181(a) "The minimum lot size for a single-family residential lot with wastewater collection
service shall be ...: (1) 5,000 square feet for a lot within the extraterritorial jurisdiction; or
(2) 3,500 square feet for a lot within the city." -/
def minLotSize : Place → Nat
  | .etj => 5_000
  | .city => 3_500

/-- § 42-181(c)(2) "The average lot size ... is greater than or equal to 1,400 square feet. A lot
that is larger than 3,500 square feet shall be counted as 3,500 square feet". -/
def cappedAverageOk (lots : List Nat) : Bool :=
  1_400 * lots.length ≤ (lots.map (min 3_500)).sum

/-- § 42-181(c): a plat may include a lot under 1,400 square feet only in the city, with all lots
taking access from a shared driveway or permanent access easement, and the capped average (for the
plat and each whole blockface) at least 1,400. -/
def smallLotsAllowed (p : Place) (allSharedAccess : Bool) (lots : List Nat)
    (wholeBlockfaces : List (List Nat)) : Bool :=
  lots.all (1_400 ≤ ·) ||
  (p == .city && allSharedAccess && cappedAverageOk lots && wholeBlockfaces.all cappedAverageOk)

/-- § 42-182: compensating open space per lot, by average lot size. City: 4,999–3,500 "None";
"3,499—3,000" 240; "2,999—2,500" 360; "2,449—2,000" 480; "1,999—1,400" 600. Extraterritorial
jurisdiction: 100, 200, 300, 400, 500, 600, 720 down the same rows. `none`: in no row. -/
def cosPerLot (p : Place) (avg : Nat) : Option Nat :=
  let row : Option Nat :=
    if 4_500 ≤ avg && avg ≤ 4_999 then some 0
    else if 4_000 ≤ avg && avg ≤ 4_499 then some 1
    else if 3_500 ≤ avg && avg ≤ 3_999 then some 2
    else if 3_000 ≤ avg && avg ≤ 3_499 then some 3
    else if 2_500 ≤ avg && avg ≤ 2_999 then some 4
    else if 2_000 ≤ avg && avg ≤ 2_449 then some 5
    else if 1_400 ≤ avg && avg ≤ 1_999 then some 6
    else none
  row.map fun r => match p with
    | .city => [0, 0, 0, 240, 360, 480, 600].getD r 0
    | .etj => [100, 200, 300, 400, 500, 600, 720].getD r 0

/-- § 42-183(e) "The minimum size of any area used for compensating open space shall be 240 square
feet, with dimensions of 20 feet by 12 feet"; (b)(3) no "Private medians less than 12 feet wide";
(g) courtyards with "at least 20 feet" between opposing faces. -/
def cosAreaOk (length width : Nat) : Bool := 20 ≤ max length width && 12 ≤ min length width

/-- § 42-184: in the city, lots under 3,500 square feet (average at least 1,400) if "(1) More than 60%
of the area of each lot ... is not covered by buildings" (75% for a corner replat); "(2) ... at least
150 square feet of permeable area on each lot ..."; "(3) ... does not exceed an equivalent density of
27 units to the gross acre"; "(4) ... 35 units to the gross acre ... is allowed if all lots ... take
vehicular access from the rear or side". -/
def reducedLotOk (lotArea covered permeable : Nat) (cornerReplat : Bool) : Bool :=
  (if cornerReplat then 75 * lotArea < 100 * (lotArea - covered)
   else 60 * lotArea < 100 * (lotArea - covered)) && 150 ≤ permeable

def densityOk (units grossSqFt : Nat) (rearAccess : Bool) : Bool :=
  units * 43_560 ≤ (if rearAccess then 35 else 27) * grossSqFt

/-! ### § 42-185: width -/

/-- § 42-185(b)(1), (3): the average width "is greater than or equal to 18 feet. A lot with a width
greater than 30 feet shall be counted as 30 feet". -/
def widthAverageOk (widths : List Nat) : Bool := 18 * widths.length ≤ (widths.map (min 30)).sum

/-- § 42-185(a) "The minimum width of any lot ... shall be 20 feet"; (b) 15 feet in the city if all
lots take access from a shared driveway or PAE and "The average width of all lots ... is greater than
or equal to 18 feet. A lot with a width greater than 30 feet shall be counted as 30 feet"; (b)(3) "If
the subdivision plat contains one or more blockfaces in their entirety, the average lot width of each
blockface ... is greater than or equal to 18 feet". The 30-foot cap is "for purposes of the average lot
width calculation of this subsection", so it applies to each blockface too. -/
def widthsOk (p : Place) (allSharedAccess : Bool) (widths : List Nat)
    (wholeBlockfaces : List (List Nat)) : Bool :=
  widths.all (20 ≤ ·) ||
  (p == .city && allSharedAccess && widths.all (15 ≤ ·) && widthAverageOk widths &&
    wholeBlockfaces.all widthAverageOk)

/-! ### § 42-186: single-family parking -/

/-- § 42-186(a): "at least two off-street parking spaces per dwelling unit ... (1) for a dwelling
unit that is not more than 1500 square feet, only one space ...; or (2) for a dwelling unit that is
less than or equal to 1000 square feet, no off-street parking is required when [the lot has less than
33 feet of public street frontage, 100 percent occupiable space fronting the street, and no street
driveway]". -/
def spacesForUnit (sqft frontage : Nat) (allFrontOccupiable noDriveway : Bool) : Nat :=
  if sqft ≤ 1_000 && frontage < 33 && allFrontOccupiable && noDriveway then 0
  else if sqft ≤ 1_500 then 1 else 2

/-- § 42-186(b): "(1) When a second dwelling unit of not more than 1000 gross square feet is
provided, no additional ...; (2) ... greater than 1000 ... but less than or equal to 1500 square feet,
only one additional". Both apply only "If the first unit meets the off-street parking requirements";
otherwise, and for a larger second unit, (a) governs (`spacesForUnit`). The last three arguments are the
facts of (a)(2). -/
def spacesForSecondUnit (sqft : Nat) (firstUnitMeets : Bool := true) (frontage : Nat := 33)
    (allFrontOccupiable noDriveway : Bool := false) : Nat :=
  if !firstUnitMeets then spacesForUnit sqft frontage allFrontOccupiable noDriveway
  else if sqft ≤ 1_000 then 0 else if sqft ≤ 1_500 then 1 else 2

/-- § 42-186(c) courtyard style: "one off-street parking space for every dwelling unit less than or
equal to 1000 square feet and 2 ... if the units are between 1001-1800 square feet"; § 42-194(e) "no
unit on a site can exceed 1800 square feet". `none`: above 1,800. -/
def courtyardSpaces (sqft : Nat) : Option Nat :=
  if sqft ≤ 1_000 then some 1 else if sqft ≤ 1_800 then some 2 else none

/-- § 42-186(e) a plat "on property located within the city that includes a courtyard access drive, a
shared driveway, or a type 2 permanent access easement with six or more dwelling units shall provide
one additional parking space for every six dwelling units". "Dwelling units on a lot that includes a
parking space in excess of the parking requirements of subsection (a) ... shall not be counted":
`units` is the number left to count. -/
def extraSpaces (p : Place) (units : Nat) : Nat := if p == .city && 6 ≤ units then units / 6 else 0

/-! ### §§ 42-187 to 42-189: flag lots and access -/

/-- § 42-187: "(a) ... The maximum number of lots that may take access from a flag staff is 4. (b) The
minimum width of the flag staff shall be 16 feet. ... (c) If the garage is parallel to the length of the
flag staff, the distance between the face of the garage and the farthest edge of the flag staff shall be
20 feet. (d) The total length of the flag staff and driveway cannot be longer than 200 feet".
`parallelGarageFt` is that distance, `none` if no garage is parallel to the staff.
**A choice:** "shall be 20 feet" is read as at least 20 feet. -/
def flagStaffOk (lots width totalLength : Nat) (parallelGarageFt : Option Nat := none) : Bool :=
  lots ≤ 4 && 16 ≤ width && totalLength ≤ 200 && parallelGarageFt.all (20 ≤ ·)

/-- § 42-188(b): a single-family lot may have direct access to a major thoroughfare only through a
qualifying shared driveway, a flag staff with a turnaround, or if "greater than one acre" with a noted
turnaround. "Subsections (b)(2) and (d) through (h) apply only in the city boundary": the flag staff
route is the city's. -/
def mtAccessOk (p : Place) (viaSharedDriveway viaFlagWithTurnaround : Bool) (lotSqFt : Nat)
    (notedTurnaround : Bool) : Bool :=
  viaSharedDriveway || (p == .city && viaFlagWithTurnaround) || (43_560 < lotSqFt && notedTurnaround)

/-- § 42-188(e), (g)2.b. for narrow lots on a mid-block property: (e) a property that abuts a maintained
alley "must take vehicular access from the alley, unless determined by the director to be undevelopable
or inaccessible" (`usableAlley`: it abuts one with no such determination); "(g)2.b. For property less
than or equal to 15,000 square feet, direct vehicular access from a street may be allowed for lots 33
feet or wider but less than 44 feet wide, through a driveway of maximum 12 feet in width." (e) and (g)
"apply only in the city boundary", so outside it they bar nothing. -/
def narrowDirectAccessOk (p : Place) (usableAlley : Bool) (propertySqFt lotWidth drivewayWidth : Nat) :
    Bool :=
  p == .etj ||
  (!usableAlley && propertySqFt ≤ 15_000 && 33 ≤ lotWidth && lotWidth < 44 && drivewayWidth ≤ 12)

/-- § 42-188.5: direct driveway access for lots narrower than 33 feet if "(a) The existing lot was
platted with less than 33 feet width, or the property is of an insufficient width to subdivide into
multiple equal-sized lots of 33 feet or more prior to September 27, 2023", and, among others, "(c) ...
one driveway approach of no more than 12 feet"; "(d) The garage building line ... a minimum of 20 feet";
"(e) ... not within 1,400 feet walking distance ... from the primary entrance of a primary or
secondary school"; "(f) ... not ... a Complete Community". `plattedWidth`: the existing lot's width as
platted; `propertyWidth`: the property's width before that day, too little for two lots of 33 feet if
under 66.
**A choice:** the section opens "for existing lots narrower than 33 feet", but (a)'s second alternative
is given effect for a wider property that can only be split into narrower lots. -/
def under33AccessOk (plattedWidth propertyWidth : Nat) (noSideRear : Bool)
    (drivewayW garageLine schoolWalk : Nat) (completeCommunity : Bool) : Bool :=
  (plattedWidth < 33 || propertyWidth < 2 * 33) && noSideRear && drivewayW ≤ 12 && 20 ≤ garageLine &&
  1_400 < schoolWalk && !completeCommunity

/-- § 42-189 "Any subdivision that includes more than 150 lots shall have at least two points of
access separated from each other by a distance of at least 250 feet". -/
def accessPointsOk (lots : Nat) (separations : List Nat) : Bool :=
  lots ≤ 150 || separations.any (250 ≤ ·)

/-! ### §§ 42-190, 42-191: reserves -/

/-- § 42-190(a) "A tract of land that is not restricted to single-family residential use shall not be
designated ... as a lot but shall be designated as a reserve"; (c) an unrestricted reserve: minimum
5,000 square feet on a 60-foot public street ("50 feet in a street width exception area"), with 60 feet of
street frontage (the table's frontage column has no exception-area figure). -/
def mustBeReserve (sfRestricted : Bool) : Bool := !sfRestricted

def unrestrictedReserveOk (area streetWidth frontage : Nat) (exceptionArea : Bool) : Bool :=
  5_000 ≤ area && (if exceptionArea then 50 else 60) ≤ streetWidth && 60 ≤ frontage

/-- § 42-191 a one-foot reserve is required "when a proposed public street stub ends into adjacent
acreage or where the proposed public street is adjacent to the plat boundary and abutting acreage". -/
def oneFootReserveRequired (stubIntoAcreage alongBoundaryAcreage : Bool) : Bool :=
  stubIntoAcreage || alongBoundaryAcreage

/-! ### § 42-192: open space amenities plans -/

/-- The amenities of § 42-192(b)(1), the optional extras of (c)(1)b. (count), and (b)(2)b. parking. -/
structure Amenities where
  base : Bool
  classSixParking : Bool
  extras : Nat
  deriving DecidableEq, Repr

/-- § 42-192(b)–(c): the share of the plan's area that counts as compensating open space, in percent.
(b) 50 percent: under 3 acres with the base amenities, or 3 acres or more with base and parking;
(c) 100 percent: under 1 acre with base and two extras; 1 to 3 acres with "All of the amenities listed
in item (b)(2)" and four extras; 3 acres or more with base, six extras and parking. Area in square feet. -/
def osapCredit (area : Nat) (a : Amenities) : Nat :=
  let acre := 43_560
  let full :=
    if area < acre then a.base && 2 ≤ a.extras
    else if area < 3 * acre then a.base && a.classSixParking && 4 ≤ a.extras
    else a.base && a.classSixParking && 6 ≤ a.extras
  let half := if area < 3 * acre then a.base else a.base && a.classSixParking
  if full then 100 else if half then 50 else 0

/-- § 42-192(b)(1)c., e.: "One 2.5-inch caliper tree ... for each 30 feet of the boundary"; "One bench
installed for each 500 feet of pathway, with a minimum of one bench". **A choice:** each started 30 or
500 feet counts. -/
def treesRequired (boundaryFt : Nat) : Nat := (boundaryFt + 29) / 30
def benchesRequired (pathFt : Nat) : Nat := max 1 ((pathFt + 499) / 500)

/-! ### § 42-193: partial replats -/

/-- What a plat restriction limits a property to. -/
inductive Restriction where
  | residential | nonresidential | commercial | utility
  deriving DecidableEq, Repr

/-- A proposed new use. -/
inductive NewUse where
  | openSpace | multiFamily | singleFamily | moreSpecificSame | other
  deriving DecidableEq, Repr

/-- § 42-193(c): in a plat with single-family or residential lots, (1) residential may become only
"landscape, park, recreation, drainage, or open space"; (2)–(3) nonresidential or commercial may not
become multi-family "unless ... actually improved and used for multifamily residential purposes prior
to April 3, 1999", may become single-family only if "The typical lot size in the replat is not less
than the typical lot size of lots in the preceding plat" or it "abuts a major thoroughfare", and may
become a more specific use of the same kind; (4) utility land may become amenity use, or single-family
on the lot size condition. Open space is a more specific "nonresidential" use: § 42-1 "Nonresidential
means any use that is not multi-family residential or single-family residential". -/
def replatMayAmend (r : Restriction) (u : NewUse) (mfBefore1999 lotSizeKept abutsMT : Bool) : Bool :=
  match r, u with
  | .residential, .openSpace => true
  | .residential, _ => false
  | .nonresidential, .multiFamily | .commercial, .multiFamily => mfBefore1999
  | .nonresidential, .singleFamily | .commercial, .singleFamily => lotSizeKept || abutsMT
  | .nonresidential, .moreSpecificSame | .commercial, .moreSpecificSame => true
  | .nonresidential, .openSpace => true
  | .utility, .openSpace => true
  | .utility, .singleFamily => lotSizeKept
  | _, _ => false

/-! ### § 42-194: courtyard style development -/

structure Courtyard where
  siteFrontage : Nat
  streetWidth : Nat
  farthestFromStreet : Nat
  lotAreas : List Nat
  unitAreas : List Nat
  mainCourtyard : Nat
  totalCourtyard : Nat
  facadeGap : Nat
  lotsFrontingMainOrStreet : Nat
  fenceHeight : Nat
  drivewayWidth : Nat
  heightFt : Nat
  /-- The smallest width or depth of any courtyard counted, main or additional. -/
  courtyardSide : Nat
  /-- The property abuts an alley meeting § 42-188. -/
  abutsAlley : Bool := false
  deriving DecidableEq, Repr

/-- § 42-194(d)–(p): "(d) ... minimum width of 50-foot frontage on a 50 feet street. No portion of a
site can be more than 150 feet from a street"; "(e) No individual lot can be more than 3,500 square
feet ..., and no unit ... can exceed 1800 square feet"; "(h) ... at least 20 feet between opposing
building facades"; "(i) ... A main courtyard must be a minimum of 480 square feet ... A minimum area of
150 square feet of courtyard space per lot ... Courtyards must have minimum dimensions of 12 feet by 12
feet"; "(j) At least half of all lots must front the main
courtyard or a street"; "(k) ... Fences along the edge of the main courtyard may not exceed 4 feet";
"(l) Where the property abuts an alley ..., all vehicular access is provided from that alley"; "(n) A
driveway to or from a street must be at least 12 feet wide but can be no wider than 18 feet"; "(p) No
building ... may exceed 30 feet". `drivewayWidth` is that of a driveway to or from a street, 0 if there
is none.
**A choice:** a site with no alley access must have a street driveway, for its off-street parking
(§ 42-186(c)); (m) says only that one "is allowed", and (n) sets only its width. -/
def courtyardOk (c : Courtyard) : Bool :=
  50 ≤ c.siteFrontage && 50 ≤ c.streetWidth && c.farthestFromStreet ≤ 150 &&
  c.lotAreas.all (· ≤ 3_500) && c.unitAreas.all (· ≤ 1_800) && 20 ≤ c.facadeGap &&
  480 ≤ c.mainCourtyard && 150 * c.lotAreas.length ≤ c.totalCourtyard &&
  c.lotAreas.length ≤ 2 * c.lotsFrontingMainOrStreet && c.fenceHeight ≤ 4 &&
  (if c.abutsAlley then c.drivewayWidth == 0 else 12 ≤ c.drivewayWidth && c.drivewayWidth ≤ 18) &&
  c.heightFt ≤ 30 && 12 ≤ c.courtyardSide

/-! ### §§ 42-197 to 42-208: special minimum lot size -/

/-- § 42-197(b) a block is eligible with "not less than one blockface and no more than two opposing
blockfaces", all lots, contiguous, "at least 60 percent" single-family, one lot without a deed minimum;
(c) an area with "not less than five blockfaces composed of 5 lots or more on each", "not more than 500
lots within the same subdivision plat or not more than 400 lots within different subdivision plats",
"at least 80 percent" single-family, "at least 10 percent" without a deed minimum.
**A choice:** (c)(1) "not less than five blockfaces composed of 5 lots or more on each blockface" counts
the blockfaces that have five lots; a further, shorter blockface does not disqualify the area. -/
def blockEligible (blockfaces sf counted withoutDeed : Nat) : Bool :=
  1 ≤ blockfaces && blockfaces ≤ 2 && 60 * counted ≤ 100 * sf && 1 ≤ withoutDeed

def areaEligible (lotsPerBlockface : List Nat) (plats sf counted withoutDeed lots : Nat) : Bool :=
  5 ≤ (lotsPerBlockface.filter (5 ≤ ·)).length &&
  (if plats ≤ 1 then lots ≤ 500 else lots ≤ 400) &&
  80 * counted ≤ 100 * sf && 10 * lots ≤ 100 * withoutDeed

/-- § 42-198(a)(1) a block application is signed by one owner; an area application by "the owners of
ten percent of the lots". -/
def areaApplicationSigned (signers lots : Nat) : Bool := 10 * lots ≤ 100 * signers

/-- §§ 42-199, 42-200, 42-201: deadlines in business days (BD) or days. Accept within 2 BD; block
complete within 30 BD, area initially complete within 60 BD; block notice within 15 BD; protest within
30 days; area meeting set within 60 BD and held within 90 BD; meeting notice at least 15 BD before;
response forms mailed within 60 days after; returned within 30 days; determination within 60 BD. -/
def deadlines : List (String × Nat) :=
  [("accept (BD)", 2), ("block complete (BD)", 30), ("area initially complete (BD)", 60),
   ("block notice (BD)", 15), ("protest (days)", 30), ("set meeting (BD)", 60),
   ("hold meeting (BD)", 90), ("meeting notice before (BD)", 15), ("mail forms (days)", 60),
   ("return forms (days)", 30), ("determine support (BD)", 60)]

/-- § 42-201(a): the community meeting is set within 60 business days and held within 90, so a meeting
set on the last allowed day still has room for 15 business days' notice. -/
def meetingScheduleOk (setOn meetingOn noticeOn : Nat) : Bool :=
  setOn ≤ 60 && meetingOn ≤ 90 && noticeOn + 15 ≤ meetingOn && setOn ≤ noticeOn

/-- § 42-200(e) a block goes straight to council if "signed by the owners of 51 percent or more of
the area" with no protest; § 42-201(f) an area needs "owners of 55 percent of the proposed area",
government and utility land that does not respond excluded; the redrawn area needs "owners of 55
percent of the lots". -/
def supportByArea (supportArea countedArea : Nat) : Bool := 55 * countedArea ≤ 100 * supportArea
def supportByLots (supportLots lots : Nat) : Bool := 55 * lots ≤ 100 * supportLots

def walk (total pct : Nat) : Nat → List Nat → Option Nat
  | _, [] => none
  | acc, x :: xs => if pct * total ≤ 100 * (acc + x) then some x else walk total pct (acc + x) xs

/-- § 42-202: "(1) List all of the lots ... that are not owned by a governmental entity or utility in
descending order of lot sizes. (2) Express each lot's area as a percentage of the total area of all
lots within the proposed ... block or area ... (3) ... until the cumulative sum ... reaches 70 percent
or greater [60 in a historic district]. (4) The square footage of the lot at which [it] reaches [that]
is the special minimum lot size requirement." Reading A: the total counts only the listed lots. -/
def specialMinListed (privateLots : List Nat) (historic : Bool) : Option Nat :=
  let s := sortDesc privateLots
  walk s.sum (if historic then 60 else 70) 0 s

/-- Reading B: the total is of "all lots", government and utility lots included. -/
def specialMinAllLots (privateLots govLots : List Nat) (historic : Bool) : Option Nat :=
  let s := sortDesc privateLots
  walk (s.sum + govLots.sum) (if historic then 60 else 70) 0 s

/-- § 42-203(a) notice by first class mail to the applicant and owners "not later than 15 days before
the date of the public hearing". -/
def hearingNoticeOk (mailedDaysBefore : Nat) : Bool := 15 ≤ mailedDaysBefore

/-- § 42-206: after denial, a lot "is ineligible for inclusion in a new application for a period of one
year from the date of the final action", unless "(b) The director may allow" it on new information.
§ 1-2: "year" means a calendar year. `denied` is the day of the final action, if
there was one. **A choice:** the lot is eligible again on the anniversary
(28 February after a 29 February action, as `plusYears` counts). -/
def mayBeIncluded (denied : Option Day) (today : Day) (directorAllows : Bool) : Bool :=
  (match denied with
   | some d => plusYears d 1 ≤ today
   | none => true) || directorAllows

/-- § 42-204(c)(6)a. a perimeter lot "More than ten times the size of the proposed special minimum lot
size requirement" may mark a boundary. -/
def perimeterBoundaryLot (lot requirement : Nat) : Bool := 10 * requirement < lot

/-- § 42-207(a) the term in years by the day the application was determined complete: "after May 24,
2013" 40 years; "before May 24, 2013" 20 years. -/
def termYears (complete : Day) : Option Nat :=
  if (date 2013 5 24).n < complete.n then some 40
  else if complete.n < (date 2013 5 24).n then some 20
  else none

/-- § 42-207(c) rescinding needs owners of "67 percent of the area"; (e)(2) an area renews
administratively if "the owners of less than 10 percent of the special minimum lot size area oppose the
renewal ..., and the director finds that the application meets the approval criteria of 42-204". -/
def rescindOk (signedArea total : Nat) : Bool := 67 * total ≤ 100 * signedArea
def renewAdministratively (opposingArea total : Nat) (meets204 : Bool) : Bool :=
  100 * opposingArea < 10 * total && meets204

/-- § 42-208(b) "A subdivision plat ... shall not be approved if it provides for the creation of a lot
that is smaller than or equal to the special minimum lot size". -/
def lotApprovable (lot special : Nat) : Bool := special < lot

/-- § 42-208(a) subject to the requirement "only if it is filed after the seventh day following the
date an application ... is published online"; (f) not if council has not acted within 180 business
days. -/
def subjectToSpecial (daysAfterPublication businessDaysPending : Nat) (councilActed : Bool) : Bool :=
  7 < daysAfterPublication && (councilActed || businessDaysPending ≤ 180)

/-! ### § 42-210: utility easements -/

/-- § 42-210(b) a boundary utility easement has "the full width required ..., except that one-half of
the required width may be shown and dedicated" when the adjoining plat or owner dedicated a contiguous
easement. -/
def pueWidthOk (required shown : Nat) (adjoiningDedicated : Bool) : Bool :=
  if adjoiningDedicated then required ≤ 2 * shown else required ≤ shown

/-! ### §§ 42-231 to 42-236: multi-family -/

/-- § 42-231(b): "(1) The minimum right-of-way width for a private street shall be 28 feet"; "(2) ...
for a distance of not more than 100 feet from the intersection ..., two paving sections of not less
than 20 feet each, separated by a curbed section of not less than five feet and not more than 20
feet". -/
def privateStreetOk (width : Nat) (split : Option (Nat × Nat × Nat × Nat)) : Bool :=
  match split with
  | none => 28 ≤ width
  | some (a, b, median, dist) => dist ≤ 100 && 20 ≤ a && 20 ≤ b && 5 ≤ median && median ≤ 20

/-- § 42-231(c)(2)–(3): "at a 90-degree angle ... a 20-foot radius"; "at an angle less than 90 degrees,
but more than 80 degrees ... a 25-foot radius". -/
def privateStreetRadius (angle : Nat) : Option Nat :=
  if angle = 90 then some 20 else if 80 < angle && angle < 90 then some 25 else none

/-- § 42-232: more than one point of access; two on the same street count only if the connecting
street "extends into the property 1/3 of the depth"; "(c) ... one acre or less shall not be required to
provide more than one"; "(d) A dead-end private street ... may be extended up to 200 feet without a
turnaround provided that a fire hydrant is located not more than 100 feet from the intersection";
"(e) A private street is exempt from complying with the provisions of subsections (a) and (b) if it
terminates in a 'P' turnaround configuration" (`pTurnaround`: in the configuration (e) describes). -/
def accessOk (acres100 : Nat) (points : Nat) (sameStreet : Bool) (reach depth : Nat)
    (pTurnaround : Bool := false) : Bool :=
  pTurnaround || acres100 ≤ 100 || (2 ≤ points && (!sameStreet || depth ≤ 3 * reach))

def deadEndOk (length hydrantDist : Nat) : Bool := length ≤ 200 && hydrantDist ≤ 100

/-- § 42-233(a): apparatus parks at a hydrant "not more than 300 feet away" and reaches every part of
every building "with a 200-foot long hose"; hydrants "not more than 600 feet apart, unless the fire chief
approves a different configuration" (`chiefApproved`); (b) 14 feet of
clearance under a building over a private street. § 42-235(4)–(5): "drive a maximum of 200 feet from a
fire hydrant and then use a maximum 300 feet hose"; "maximum distance between fire hydrants is 600
feet". -/
def hydrantsOk233 (drive hose spacing : Nat) (chiefApproved : Bool := false) : Bool :=
  drive ≤ 300 && hose ≤ 200 && (spacing ≤ 600 || chiefApproved)
def hydrantsOk235 (drive hose spacing : Nat) : Bool := drive ≤ 200 && hose ≤ 300 && spacing ≤ 600

/-- § 42-235(1) "may terminate at a dead end if the dead end is less than 500 feet. A dead end longer
than 150 feet but less than 500 feet must have an 'L', 'T' or 90-foot diameter circular turnaround ...
No dead end may be greater than 500 feet". The first and last sentences. -/
def deadEndAllowedFirst (len : Nat) : Bool := len < 500
def deadEndAllowedLast (len : Nat) : Bool := len ≤ 500
def turnaroundNeeded (len : Nat) : Bool := 150 < len

/-- § 42-235: the alternative applies at "a density of 30 dwelling units or more per acre". -/
def performanceEligible (units acres100 : Nat) : Bool := 30 * acres100 ≤ 100 * units

/-- Unit types. -/
inductive Unit where
  | efficiency | oneBed | twoBed | threePlus
  deriving DecidableEq, Repr

/-- § 42-234(a) spaces per unit, in thousandths: "1.25 1.333 1.666 2". -/
def perUnit : Unit → Nat
  | .efficiency => 1_250 | .oneBed => 1_333 | .twoBed => 1_666 | .threePlus => 2_000

/-- § 42-234(a) "any fraction of one-half or less shall be counted as the next smaller whole number and
any fraction in excess of one-half shall be counted as the next higher whole number". -/
def roundHalfDown (thousandths : Nat) : Nat :=
  if thousandths % 1000 ≤ 500 then thousandths / 1000 else thousandths / 1000 + 1

def mfSpaces (units : List Unit) : Nat := roundHalfDown (units.map perUnit).sum

/-- § 42-236(a) ETJ open space per unit: "Efficiency 200; 1 Bedroom 240; 2 Bedrooms 320; 3 Bedrooms 440;
4 Bedrooms 500" square feet. -/
def openSpacePerUnit (bedrooms : Nat) : Nat :=
  match bedrooms with
  | 0 => 200 | 1 => 240 | 2 => 320 | 3 => 440 | _ => 500

/-- § 42-236(d) reduction by density: "30—39 units per acre 15%; 40—49 30%; 50—59 45%; 60 units per acre
or more 60%". -/
def densityReduction (unitsPerAcre : Nat) : Nat :=
  if 60 ≤ unitsPerAcre then 60 else if 50 ≤ unitsPerAcre then 45
  else if 40 ≤ unitsPerAcre then 30 else if 30 ≤ unitsPerAcre then 15 else 0

/-- § 42-236(c) "may be reduced by 15 percent" (garages and no parking in the building line), and (d).
Three readings: the larger only; added; one after the other. Square feet. -/
def reducedLarger (base c d : Nat) : Nat := base * (100 - max c d) / 100
def reducedAdded (base c d : Nat) : Nat := base * (100 - min 100 (c + d)) / 100
def reducedCompounded (base c d : Nat) : Nat := base * (100 - c) * (100 - d) / 10_000

/-- § 42-236(b) "In lieu of the requirements of subsection (a)", in the extraterritorial jurisdiction:
"(1) At least ten percent of the total land area ..., exclusive of land within the building line
requirement area, shall be provided as open space; (2) Enclosed amenities ... shall constitute no more
than ten percent of the open space provided; (3) Each area provided as open space is at least 20 feet
wide by 60 feet long; (4) Any street trees required ... are located in the street right-of-way; and
(5) ... sidewalks ... a minimum of five feet in width within the right-of-way of each street that is
adjacent". Areas in square feet; `areas` are the sides of each open space area, `sidewalkWidths` one per
adjacent street. -/
def openSpaceInLieuOk (landSqFt buildingLineSqFt openSqFt enclosedSqFt : Nat) (areas : List (Nat × Nat))
    (treesInRightOfWay : Bool) (sidewalkWidths : List Nat) : Bool :=
  landSqFt - buildingLineSqFt ≤ 10 * openSqFt && 10 * enclosedSqFt ≤ openSqFt &&
  areas.all (fun a => 20 ≤ min a.1 a.2 && 60 ≤ max a.1 a.2) && treesInRightOfWay &&
  sidewalkWidths.all (5 ≤ ·)

/-- § 42-236(a), (e): the square feet the per-unit schedule of (a) requires. (a) applies only in the
extraterritorial jurisdiction; "five or more stories shall not be required to provide open space"; and a
development meeting (b) (`inLieu`) provides it that way instead. -/
def openSpaceRequired (p : Place) (stories base : Nat) (inLieu : Bool := false) : Nat :=
  if p == .etj && stories < 5 && !inLieu then base else 0

/-! ### § 42-237: multi-unit residential -/

structure MUR where
  frontage : Nat
  streetWidth : Nat
  depth : Nat
  siteArea : Nat
  units : Nat
  onLocalStreet : Bool
  fenceHeight : Nat
  drivewayWidth : Nat
  heightFt : Nat
  guestSpaces : Nat
  deriving DecidableEq, Repr

/-- § 42-237(c): "(1) a. ... a minimum of 50' frontage on a 50 feet street. b. ... no more than 150'
deep ... c. The minimum size of a site ... is 3500 square feet. (2) ... at least 3 dwelling units but no
more than 8 ... No more than 4 units ... on a local street. ... (4) A fence ... no more than 4' in height.
(5) d. A driveway ... no wider than 16 feet. (6) ... one guest parking space ... for every 6 dwelling
units. (8) Building height may not exceed 30 feet". -/
def murOk (m : MUR) : Bool :=
  50 ≤ m.frontage && 50 ≤ m.streetWidth && m.depth ≤ 150 && 3_500 ≤ m.siteArea &&
  3 ≤ m.units && m.units ≤ 8 && (!m.onLocalStreet || m.units ≤ 4) && m.fenceHeight ≤ 4 &&
  m.drivewayWidth ≤ 16 && m.units / 6 ≤ m.guestSpaces && m.heightFt ≤ 30

/-! ## 3. Statements and proofs -/

/-- A narrow lot may not have two street driveways; a courtyard lot needs none. -/
example : lotAccessOk false 30 2 0 = false ∧ lotAccessOk false 50 2 0 = true ∧ lotAccessOk true 20 0 0 = true := by
  decide

/-- A lot denied 1 March 2027 stays out 365 days on, over 29 February 2028,
without the director's leave, and is eligible on the anniversary. -/
example : mayBeIncluded (some (date 2027 3 1)) (date 2028 2 29) false = false ∧
    mayBeIncluded (some (date 2027 3 1)) (date 2028 3 1) false = true ∧
    mayBeIncluded (some (date 2027 3 1)) (date 2028 2 29) true = true ∧
    mayBeIncluded none (date 2028 2 29) false = true := by decide

/-- § 42-203's 15 days of mailed notice is shorter than § 42-201's 15 business days for the community
meeting, though both are "15". -/
example : hearingNoticeOk 15 = true ∧ hearingNoticeOk 14 = false := by decide

/-- An average lot of 2,475 square feet is in no row of the § 42-182 table, in the city or the ETJ. -/
theorem cos_table_gap (p : Place) : cosPerLot p 2_475 = none := by cases p <;> decide

/-- Exactly the averages 2,450 to 2,499 are missing between 1,400 and 4,999. -/
theorem cos_gap_exact (avg : Nat) (h1 : 1_400 ≤ avg) (h2 : avg ≤ 4_999) :
    cosPerLot .city avg = none ↔ (2_450 ≤ avg ∧ avg ≤ 2_499) := by
  simp only [cosPerLot]
  repeat' split
  all_goals simp_all
  all_goals omega

/-- The city rows at 3,500 and above require nothing, matching the 3,500 square foot city minimum. -/
example : cosPerLot .city 3_500 = some 0 ∧ cosPerLot .city 3_499 = some 240 ∧
    cosPerLot .etj 4_999 = some 100 ∧ cosPerLot .etj 1_400 = some 720 := by decide

/-- The smallest per-lot amount in the city, 240, is exactly the § 42-183(e) minimum area 20 × 12. -/
theorem cos_minimum_matches : 20 * 12 = 240 ∧ cosPerLot .city 3_000 = some 240 := by decide

/-- Lots of 300, 300 and 5,000 square feet: the large lot counts as 3,500, the total 4,100 is under
3 × 1,400 = 4,200, so the plat fails; 1,000, 1,800 and 5,000 pass. -/
example : cappedAverageOk [300, 300, 5_000] = false ∧ cappedAverageOk [1_000, 1_800, 5_000] = true := by
  decide

/-- Uncapped, a single mansion lot could carry many tiny lots; the cap stops it. -/
theorem cap_matters : cappedAverageOk [500, 500, 500, 10_000] = false ∧
    1_400 * 4 ≤ [500, 500, 500, 10_000].sum := by decide

/-- 27 units on an acre in the city, 35 with rear access. -/
example : densityOk 27 43_560 false = true ∧ densityOk 28 43_560 false = false ∧
    densityOk 35 43_560 true = true := by decide

/-- Lot widths 15, 15, 24: average 18, allowed in the city with shared access; 15, 15, 20 average
under 18; and the 15-foot option is not available in the extraterritorial jurisdiction. -/
example : widthsOk .city true [15, 15, 24] [] = true ∧ widthsOk .city true [15, 15, 20] [] = false ∧
    widthsOk .etj true [15, 15, 24] [] = false := by decide

/-- The whole plat averages 20 capped feet or more, but a whole blockface of three 15-foot lots averages
15. -/
example : widthsOk .city true [15, 15, 15, 30, 30, 30] [] = true ∧
    widthsOk .city true [15, 15, 15, 30, 30, 30] [[15, 15, 15]] = false := by decide

/-- A 1,200 sq ft house needs one space; a 900 sq ft rowhouse on a 30-foot lot with no driveway, none;
a 1,600 sq ft house, two. -/
example : spacesForUnit 1_200 50 false false = 1 ∧ spacesForUnit 900 30 true true = 0 ∧
    spacesForUnit 1_600 50 false false = 2 := by decide

/-- Every courtyard unit the § 42-194 cap allows has a parking rule. -/
theorem courtyard_parking_total (s : Nat) (h : s ≤ 1_800) : (courtyardSpaces s).isSome := by
  simp only [courtyardSpaces]
  repeat' split
  all_goals first | rfl | omega

/-- Twelve units on a shared driveway in the city: two extra spaces; five: none; in the extraterritorial
jurisdiction: none. -/
example : extraSpaces .city 12 = 2 ∧ extraSpaces .city 5 = 0 ∧ extraSpaces .city 11 = 1 ∧
    extraSpaces .etj 12 = 0 := by decide

/-- A 900 sq ft second unit needs no space only if the first unit has its own; otherwise (a) asks one. -/
example : spacesForSecondUnit 900 = 0 ∧ spacesForSecondUnit 900 false = 1 ∧
    spacesForSecondUnit 1_600 = 2 := by decide

/-- A flag staff for five lots fails; four at 16 feet and 200 feet total passes. -/
example : flagStaffOk 4 16 200 = true ∧ flagStaffOk 5 16 200 = false := by decide

/-- A parallel garage 16 feet from the far edge of the staff is too close. -/
example : flagStaffOk 4 16 200 (some 16) = false ∧ flagStaffOk 4 16 200 (some 20) = true := by decide

/-- A two-acre lot with a noted turnaround may take access from a thoroughfare; a half-acre may not. -/
example : mtAccessOk .city false false 87_120 true = true ∧
    mtAccessOk .city false false 21_780 true = false := by decide

/-- The flag staff route to a thoroughfare exists only in the city. -/
example : mtAccessOk .city false true 6_000 false = true ∧ mtAccessOk .etj false true 6_000 false = false := by
  decide

/-- In the city a property on a usable alley takes access from it. -/
example : narrowDirectAccessOk .city false 10_000 35 12 = true ∧
    narrowDirectAccessOk .city true 10_000 35 12 = false ∧
    narrowDirectAccessOk .etj true 10_000 35 12 = true := by decide

/-- A lot platted 60 feet wide cannot be split into two of 33 feet; one 66 feet wide can. -/
example : under33AccessOk 60 60 true 12 20 1_500 false = true ∧
    under33AccessOk 66 66 true 12 20 1_500 false = false ∧
    under33AccessOk 30 30 true 12 20 1_500 false = true := by decide

/-- An unrestricted reserve needs 60 feet of frontage, in an exception area too. -/
example : unrestrictedReserveOk 5_000 60 60 false = true ∧ unrestrictedReserveOk 5_000 60 10 false = false ∧
    unrestrictedReserveOk 5_000 50 50 true = false := by decide

/-- 151 lots need two access points 250 feet apart. -/
example : accessPointsOk 150 [] = true ∧ accessPointsOk 151 [200] = false ∧ accessPointsOk 151 [250] = true := by
  decide

/-- A 2.5-acre plan with base amenities, parking and four extras counts in full; without parking,
half. -/
example : osapCredit 108_900 ⟨true, true, 4⟩ = 100 ∧ osapCredit 108_900 ⟨true, false, 4⟩ = 50 := by decide

/-- More amenities never lower the credit (more extras, same base and parking). -/
theorem osap_monotone_extras (area : Nat) (b p : Bool) (e : Nat) :
    osapCredit area ⟨b, p, e⟩ ≤ osapCredit area ⟨b, p, e + 1⟩ := by
  simp only [osapCredit]
  cases b <;> cases p <;> repeat' split
  all_goals simp_all
  all_goals omega

/-- 300 feet of boundary: ten trees; 120 feet of path: one bench. -/
example : treesRequired 300 = 10 ∧ benchesRequired 120 = 1 ∧ benchesRequired 1_001 = 3 := by decide

/-- Residential land may become a park, never commercial or multi-family. -/
theorem residential_only_open_space (u : NewUse) (a b c : Bool) :
    replatMayAmend .residential u a b c = true ↔ u = .openSpace := by
  cases u <;> simp [replatMayAmend]

/-- Commercial land on a major thoroughfare may become single-family lots of any size. -/
example : replatMayAmend .commercial .singleFamily false false true = true := rfl

/-- A "nonresidential" restriction may be narrowed to open space; a "commercial" one may not. -/
example : replatMayAmend .nonresidential .openSpace false false false = true ∧
    replatMayAmend .commercial .openSpace false false false = false := by decide

/-- A five-lot courtyard development with 750 square feet of courtyard, three lots on the main
courtyard, passes; with 700 it fails. -/
example :
    courtyardOk ⟨50, 50, 140, [2_000, 2_000, 2_000, 2_000, 2_000], [1_500], 480, 750, 20, 3, 4, 12, 30,
      12, false⟩ = true ∧
    courtyardOk ⟨50, 50, 140, [2_000, 2_000, 2_000, 2_000, 2_000], [1_500], 480, 700, 20, 3, 4, 12, 30,
      12, false⟩ = false := by decide

/-- A courtyard only 8 feet across fails whatever its area. -/
example : courtyardOk ⟨50, 50, 140, [2_000], [1_500], 480, 750, 20, 1, 4, 12, 30, 8, false⟩ = false := by
  decide

/-- On an alley all access is from the alley, so there is no street driveway; off an alley one is
needed. -/
example : courtyardOk ⟨50, 50, 140, [2_000], [1_500], 480, 750, 20, 1, 4, 0, 30, 12, true⟩ = true ∧
    courtyardOk ⟨50, 50, 140, [2_000], [1_500], 480, 750, 20, 1, 4, 12, 30, 12, true⟩ = false ∧
    courtyardOk ⟨50, 50, 140, [2_000], [1_500], 480, 750, 20, 1, 4, 0, 30, 12, false⟩ = false := by decide

/-- A block of 2 blockfaces, 6 of 10 lots single-family: eligible; a five-blockface area of 50 lots,
four in five single-family, five without a deed minimum: eligible. -/
example : blockEligible 2 6 10 1 = true ∧ areaEligible [10, 10, 10, 10, 10] 1 40 50 5 50 = true ∧
    areaEligible [10, 10, 10, 10, 4] 1 40 50 5 50 = false := by decide

/-- Five blockfaces of ten lots and a sixth of four: still five blockfaces of five lots or more. -/
example : areaEligible [10, 10, 10, 10, 10, 4] 1 44 54 6 54 = true := by decide

/-- The area meeting can be set on business day 60 and held on business day 90 with 15 business days'
notice; a meeting on day 74 after setting on day 60 cannot. -/
example : meetingScheduleOk 60 90 60 = true ∧ meetingScheduleOk 60 74 60 = false := by decide

/-- Support by area and by lot count can disagree: one owner of a large lot. -/
theorem area_and_lot_counts_differ :
    supportByArea 60 100 = true ∧ supportByLots 1 10 = false ∧
    supportByArea 40 100 = false ∧ supportByLots 9 10 = true := by decide

/-- Lots of 10,000, 8,000, 6,000, 6,000 square feet: shares 34.5, 62, 82.8 percent; the requirement is
6,000 (70 percent), 8,000 in a historic district (60 percent). -/
example : specialMinListed [6_000, 10_000, 6_000, 8_000] false = some 6_000 ∧
    specialMinListed [6_000, 10_000, 6_000, 8_000] true = some 8_000 := by decide

/-- If a school's 20,000 square feet count in the total of 50,000, no private lot is reached. -/
theorem formula_can_name_no_lot :
    specialMinAllLots [10_000, 10_000, 10_000] [20_000] false = none ∧
    specialMinListed [10_000, 10_000, 10_000] false = some 10_000 := by decide

theorem mem_insertDesc (x y : Nat) (l : List Nat) : y ∈ insertDesc x l ↔ y = x ∨ y ∈ l := by
  induction l with
  | nil => simp [insertDesc]
  | cons z zs ih =>
    unfold insertDesc
    split
    · simp
    · simp [ih, or_left_comm]

theorem mem_sortDesc (y : Nat) (l : List Nat) : y ∈ sortDesc l ↔ y ∈ l := by
  induction l with
  | nil => simp [sortDesc]
  | cons z zs ih => simp [sortDesc, mem_insertDesc, ih]

theorem walk_mem (t p a : Nat) (l : List Nat) (x : Nat) (h : walk t p a l = some x) : x ∈ l := by
  induction l generalizing a with
  | nil => simp [walk] at h
  | cons z zs ih =>
    unfold walk at h
    split at h
    · simp at h; simp [h]
    · exact List.mem_cons_of_mem _ (ih _ h)

/-- When the formula names a size, it is the size of one of the listed lots. -/
theorem special_min_is_a_lot (lots : List Nat) (b : Bool) (x : Nat)
    (h : specialMinListed lots b = some x) : x ∈ lots :=
  (mem_sortDesc x lots).mp (walk_mem _ _ _ _ _ h)

/-- A lot exactly at the special minimum is refused. -/
theorem equal_lot_refused : lotApprovable 6_000 6_000 = false ∧ lotApprovable 6_001 6_000 = true := by
  decide

theorem may_24_2013_has_no_term :
    termYears (date 2013 5 24) = none ∧ termYears (date 2013 5 25) = some 40 ∧
    termYears (date 2013 5 23) = some 20 := by decide

/-- Renewal of an area is administrative while opposition is under 10 percent and the § 42-204 criteria
are met. -/
example : renewAdministratively 9 100 true = true ∧ renewAdministratively 10 100 true = false ∧
    renewAdministratively 5 100 false = false := by decide

/-- A half-width boundary easement suffices only beside a dedicated one. -/
example : pueWidthOk 10 5 true = true ∧ pueWidthOk 10 5 false = false := by decide

/-- Half of 15 feet is 7.5: 7 feet is short. -/
example : pueWidthOk 15 7 true = false ∧ pueWidthOk 15 8 true = true := by decide

/-- A divided entrance of two 20-foot lanes and a 10-foot median for 80 feet is allowed; for 120 feet
it is not. -/
example : privateStreetOk 50 (some (20, 20, 10, 80)) = true ∧
    privateStreetOk 50 (some (20, 20, 10, 120)) = false := by decide

/-- Five acres with one point of access: allowed only with the "P" turnaround. -/
example : accessOk 500 1 false 0 0 = false ∧ accessOk 500 1 false 0 0 true = true := by decide

/-- § 42-231 gives no radius for an 80-degree private street intersection, and none below. -/
example : privateStreetRadius 80 = none ∧ privateStreetRadius 85 = some 25 ∧ privateStreetRadius 90 = some 20 := by
  decide

/-- § 42-233 and § 42-235 swap the drive and the hose (300/200 and 200/300), with the same 500-foot
total reach. -/
theorem same_total_reach : 300 + 200 = 200 + 300 ∧ hydrantsOk233 300 200 600 = true ∧
    hydrantsOk235 300 200 600 = false ∧ hydrantsOk235 200 300 600 = true := by decide

/-- Hydrants 700 feet apart need the fire chief's approval. -/
example : hydrantsOk233 300 200 700 = false ∧ hydrantsOk233 300 200 700 true = true := by decide

/-- A 500-foot dead end: not permitted by the first sentence, not barred by the last. Since the
first sentence is the only permission, the answer is still "not allowed"; the last is redundant. -/
theorem dead_end_500_two_answers :
    deadEndAllowedFirst 500 = false ∧ deadEndAllowedLast 500 = true ∧ turnaroundNeeded 500 = true := by
  decide

/-- Three one-bedroom units: 3.999 spaces, counted as 4; two efficiencies: 2.5, counted as 2; three
two-bedrooms: 4.998, counted as 5. -/
example : mfSpaces [.oneBed, .oneBed, .oneBed] = 4 ∧ mfSpaces [.efficiency, .efficiency] = 2 ∧
    mfSpaces [.twoBed, .twoBed, .twoBed] = 5 := by decide

/-- Rounding never moves more than half a space. -/
theorem rounding_close (t : Nat) :
    1000 * roundHalfDown t ≤ t + 500 ∧ t ≤ 1000 * roundHalfDown t + 500 := by
  unfold roundHalfDown; split <;> omega

/-- 10,000 square feet of open space, a 15 percent garage reduction and a 30 percent density
reduction: 7,000, 5,500 or 5,950 square feet by the three readings. -/
theorem reductions_stack_or_not :
    reducedLarger 10_000 15 30 = 7_000 ∧ reducedAdded 10_000 15 30 = 5_500 ∧
    reducedCompounded 10_000 15 30 = 5_950 := by decide

/-- No open space inside the city, or at five stories. -/
example : openSpaceRequired .city 3 1_000 = 0 ∧ openSpaceRequired .etj 5 1_000 = 0 ∧
    openSpaceRequired .etj 4 1_000 = 1_000 := by decide

/-- Ten percent of 100,000 square feet less a 20,000 building line area, in one 80 by 100 area: the
schedule of (a) no longer applies. An area 10 feet wide does not count. -/
example : openSpaceRequired .etj 4 1_000
      (openSpaceInLieuOk 100_000 20_000 8_000 800 [(80, 100)] true [5]) = 0 ∧
    openSpaceInLieuOk 100_000 20_000 8_000 800 [(10, 800)] true [5] = false := by decide

/-- 45 units per acre: 30 percent off. -/
example : densityReduction 45 = 30 ∧ densityReduction 29 = 0 ∧ densityReduction 75 = 60 := by decide

/-- Six units on a collector, one guest space: passes; five units on a local street: fails. -/
example : murOk ⟨50, 50, 150, 3_500, 6, false, 4, 16, 30, 1⟩ = true ∧
    murOk ⟨50, 50, 150, 3_500, 5, true, 4, 16, 30, 0⟩ = false := by decide

/-- Every MUR the standards allow is a "multi-unit residential" development by the § 42-1 count. -/
theorem mur_units_in_definition (m : MUR) (h : murOk m = true) : 3 ≤ m.units ∧ m.units ≤ 8 := by
  simp only [murOk, Bool.and_eq_true, decide_eq_true_eq] at h
  omega

/-! ### Questions for case law -/

namespace CaseLaw

def cosRow : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-182: what compensating open space does an average lot of 2,450 to \
    2,499 square feet need, given the row printed '2,449—2,000'?"
  assumed := "The table as printed gives none (`cos_table_gap`); the evident reading is 2,499."

def governmentLots : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-202: are lots owned by a governmental entity or utility counted in \
    'the total area of all lots' though left off the list?"
  assumed := "Both readings are modelled (`specialMinListed`, `specialMinAllLots`)."

def openSpaceReductions : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-236(c)–(d): do the 15 percent garage reduction and the density \
    reduction combine, and if so how?"
  assumed := "Three readings are modelled; none is taken as the law."

def flagGarageDistance : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-187(c): is the 20 feet between a parallel garage face and the farthest \
    edge of the flag staff a minimum or an exact distance?"
  assumed := "A minimum."

def under33WiderProperty : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-188.5: does (a)'s second alternative reach a property 33 feet or wider, \
    though the section opens 'for existing lots narrower than 33 feet'?"
  assumed := "Yes; a property under 66 feet wide qualifies."

def areaBlockfaces : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-197(c)(1): must every blockface in a special minimum lot size area have \
    5 lots or more, or only five of them?"
  assumed := "At least five blockfaces must; others may be shorter."

def courtyardDriveway : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-194(m)–(n): must a courtyard style development site without alley \
    access have a driveway to or from a street?"
  assumed := "Yes."

def leapDayDenial : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 42-206: when does the 'period of one year from the date of the \
    final action' end for an action taken on 29 February, and is the anniversary inside it?"
  assumed := "The lot is eligible from the anniversary, 28 February for a 29 February action \
    (`mayBeIncluded`)."

theorem leapDayDenial_settled : Settled leapDayDenial := sorry
theorem courtyardDriveway_settled : Settled courtyardDriveway := sorry
theorem flagGarageDistance_settled : Settled flagGarageDistance := sorry
theorem under33WiderProperty_settled : Settled under33WiderProperty := sorry
theorem areaBlockfaces_settled : Settled areaBlockfaces := sorry
theorem cosRow_settled : Settled cosRow := sorry
theorem governmentLots_settled : Settled governmentLots := sorry
theorem openSpaceReductions_settled : Settled openSpaceReductions := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch42LotsReserves
