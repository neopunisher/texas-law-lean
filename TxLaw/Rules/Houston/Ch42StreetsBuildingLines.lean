import TxLaw.Rules.Core
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 42, Article III, Divisions 1–3: streets, shared driveways and building lines

Written from the printed code (Supplement No. 92; Chapter 42 as rewritten by
Ord. No. 2013-343 and amended through Ord. No. 2023-801), in three passes:

1. **Types** – kinds of street, a shared driveway, a tract's frontage and use.
2. **The text, clause by clause** – where TIRZ rules and chapter 26 control
   (§§ 42-100, 42-101); alleys (§ 42-120(b)); right-of-way dedication and
   widths (§§ 42-121 to 42-123); thoroughfare alignment (§ 42-125);
   intersection spacing (§§ 42-126 to 42-130); culs-de-sac (§ 42-131); curves
   (§ 42-132); stub street extension (§ 42-134); shared driveways (§§ 42-145
   to 42-147); building lines and their exceptions (§§ 42-150 to 42-165); and
   the special minimum building line block (§§ 42-170 to 42-179), including the
   § 42-173 formula.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **A building line equal to the special minimum is refused.** § 42-179(b):
  a plat or permit "shall not be approved if it provides for a building line
  that is less than or equal to the special minimum building line
  requirement", though § 42-170 calls it a "minimum"
  (`equal_to_minimum_is_refused`).
* **Completed on 24 July 2015.** § 42-178(a) gives 40 years to requirements
  from applications complete "after July 24, 2015" and 20 years to those
  complete "before July 24, 2015"; one complete on that day gets neither
  (`july_24_2015_has_no_term`).
* **Casualty with enlargement.** § 42-162(a) requires compliance when the cost
  to rebuild exceeds 75 percent; (b) excuses it when it is 75 percent or less
  *and* the floor area and use do not change. Rebuilding at 75 percent or less
  while enlarging falls under neither (`casualty_gap`); the general rule of
  § 42-150(a) then applies and compliance is required.
* **"Between 80 and 90 degrees".** § 42-129(b) gives a 20-foot radius at 90
  degrees and (c) a 25-foot radius "between 80 and 90 degrees"; read inclusively,
  90 degrees gets both (`ninety_degrees_two_radii`). § 42-145(c)(2), written
  later for shared driveways, says "less than 90 degrees but equal to or
  greater than 80", which suggests the exclusive reading.
* **Street width exception areas with less than 50 feet.** § 42-123(b) requires
  no widening "unless the existing right-of-way is less than 50 feet"; it does
  not say whether the widening then goes to 50 feet or to the § 42-122 width
  (`exception_area_two_readings`).
* **The § 42-150(d) chart differs from the text** in three places. § 42-150(d)
  itself says the chart is "for illustrative purposes only" and "the text shall
  control", so these are errors in the chart, not conflicts in the law: it gives "zero feet" along a shared driveway under 18 feet where
  § 42-159(b) gives four feet for a garage (`chart_shared_driveway_differs`);
  it uses "10 feet or more" where § 42-155(b) says "greater than ten feet"
  (harmless: `chart_ten_feet_harmless`); and it cites "52-153(c)" for
  § 42-153(c).
* **§ 42-172(b)(1)b.** asks the director to post "the location of the minimum
  lot size block" in the building line procedure; read as the building line
  block.

Choices, each marked "**A choice:**" where made: lengths in feet (inches where
the text uses them); "between" is inclusive unless noted; business days are
counted as given.

Not modelled: design manual geometry (§§ 42-124, 42-126 beyond measuring
centerline to centerline, 42-131(b)); the judgments of § 42-120(a) and
§ 42-175(a) (inputs); street naming (§ 42-133, which applies § 41-22). A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch42StreetsBuildingLines

open TxLaw.Rules

/-- The state authority chapter 42 relies on for plats (Local Government Code ch. 212) and
§ 42-100's tax increment reinvestment zones (Tax Code ch. 311). -/
def cites : List (Code × String) := [(.LG, "212.002"), (.TX, "311.008")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["42-100", "42-101", "42-120", "42-121", "42-122", "42-123", "42-125", "42-126", "42-127",
   "42-128", "42-129", "42-130", "42-131", "42-132", "42-134", "42-145", "42-146", "42-147",
   "42-150", "42-151", "42-152", "42-153", "42-154", "42-155", "42-156", "42-157", "42-158",
   "42-159", "42-160", "42-161", "42-162", "42-163", "42-164", "42-165", "42-170", "42-172",
   "42-173", "42-174", "42-177", "42-178", "42-179"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 2. The text -/

/-! ### §§ 42-100, 42-101, 42-120 -/

/-- § 42-100: "land use regulations adopted by a tax increment reinvestment zone ... shall govern
all property in the [zone] to the extent of a conflict"; otherwise article III. Which governs. -/
def governs (inTIRZWithRules conflict : Bool) : String :=
  if inTIRZWithRules && conflict then "TIRZ" else "Chapter 42"

/-- § 42-101: "Requirements to provide off-street parking contained in this chapter shall not
apply in the central business district"; in a conflict, chapter 26's rules apply, but chapter 42
parking requirements chapter 26 does not mention are additional. Spaces required. -/
def parkingRequired (inCBD conflict : Bool) (ch42 ch26 : Nat) (mentionedIn26 : Bool) : Nat :=
  if inCBD then 0
  else if conflict then (if mentionedIn26 then ch26 else ch26 + ch42)
  else max ch42 ch26

/-- § 42-120(b): an alley is allowed if "(1) Each alley will be drained in accordance with the
design manual; and (2) The alley shall not provide access to any property outside the subdivision
plat boundaries unless the alley was part of an earlier subdivision plat." -/
def alleyOk (drained accessOutside earlierPlat : Bool) : Bool :=
  drained && (!accessOutside || earlierPlat)

/-! ### §§ 42-121 to 42-123: rights-of-way -/

/-- Kinds of street, for § 42-122. -/
inductive StreetKind where
  /-- the MTFP hierarchy width, if one is established -/
  | majorThoroughfare (mtfpWidth : Option Nat)
  | mtfpCollector (mtfpWidth : Nat)
  /-- all properties on both sides single-family lots without driveway access to it -/
  | otherCollector (allSFNoDriveway : Bool)
  /-- adjacent exclusively to single-family lots, MURs and § 42-190 uses -/
  | localStreet (onlySForMUR : Bool)
  | todStreet
  | walkable (planWidth : Option Nat) (otherwise : Nat)
  | alley
  | pae1 (publicStreetWidth : Nat)
  | pae2
  deriving DecidableEq, Repr

/-- § 42-122, the table of minimum right-of-way widths in feet. -/
def minROW : StreetKind → Nat
  | .majorThoroughfare (some w) => min 100 w   -- "The lesser of 100 feet or the ... hierarchy"
  | .majorThoroughfare none => 100              -- "100 feet ... for which a ... classification is not established"
  | .mtfpCollector w => w                       -- "The right-of-way width established by the [MTFP]"
  | .otherCollector b => if b then 50 else 60  -- "(1) 60 feet; or (2) 50 feet if ..."
  | .localStreet b => if b then 50 else 60     -- "(1) 50 feet if adjacent to exclusively ...; (2) 60 feet"
  | .todStreet => 60
  | .walkable (some w) _ => w
  | .walkable none w => w
  | .alley => 20
  | .pae1 w => w                                -- "The width required if the [PAE] were a public street"
  | .pae2 => 28

/-- § 42-121(b): the owner "shall dedicate sufficient additional right-of-way ... to provide
one-half of the total right-of-way width necessary". **A choice:** the existing right-of-way is
centred on the centreline, so the owner gives half the shortfall. -/
def dedication (existing required : Nat) : Nat := (required - existing) / 2

/-- § 42-123(b): in a street width exception area "additional widening is not required unless the
existing right-of-way is less than 50 feet". Reading A: then widen to the § 42-122 width. -/
def exceptionDedicationToStandard (existing required : Nat) : Nat :=
  if existing < 50 then dedication existing required else 0

/-- Reading B: widen only to 50 feet. -/
def exceptionDedicationTo50 (existing _required : Nat) : Nat :=
  if existing < 50 then dedication existing 50 else 0

/-- § 42-123(d): an area is eligible for designation if it "has block lengths that are generally
600 feet or less ... and paved public streets with rights-of-way of not less than 50 feet". -/
def exceptionAreaEligible (blockLengths rows : List Nat) : Bool :=
  blockLengths.all (· ≤ 600) && rows.all (50 ≤ ·)

/-- § 42-125(a): an alignment "completely within the boundaries of the proposed subdivision,
that does not change any intersecting points and that does not affect properties outside ... shall
not be considered a 'change in the location or alignment'"; any change needs council to adopt a
new MTFP first. -/
def alignmentApprovable (within keepsIntersections noOutsideEffect councilAdopted : Bool) : Bool :=
  (within && keepsIntersections && noOutsideEffect) || councilAdopted

/-! ### §§ 42-126 to 42-130: intersections -/

/-- Gaps between consecutive positions along a street (§ 42-126: "measured along the centerline
from blockface to blockface"). -/
def gaps : List Nat → List Nat
  | a :: b :: rest => (b - a) :: gaps (b :: rest)
  | _ => []

/-- § 42-127(a) "A major thoroughfare shall intersect with a public local street, a collector
street or another major thoroughfare at least every 2,600 feet"; (b) "spaced a minimum of 600 feet
apart". Positions in feet, increasing. -/
def mtSpacingOk (positions : List Nat) : Bool := (gaps positions).all fun g => 600 ≤ g && g ≤ 2600

/-- § 42-127(c) "An intersection with a major thoroughfare shall not be within 400 feet of the
intersection of two major thoroughfares." **A choice:** "within 400 feet" includes 400. -/
def clearOfMTCrossing (pos mtCrossing : Nat) : Bool :=
  let d := max (pos - mtCrossing) (mtCrossing - pos)
  d == 0 || 400 < d

/-- § 42-128(a)(1) each local street intersects a qualifying street "at least every 1,400 feet",
or (2) collectors connect at two points; (c) "spaced a minimum of 75 feet apart". -/
def localSpacingOk (positions : List Nat) (twoCollectorConnections : Bool) : Bool :=
  (gaps positions).all (75 ≤ ·) && ((gaps positions).all (· ≤ 1400) || twoCollectorConnections)

/-- § 42-129(b) "at a 90-degree angle, ... a 20-foot radius"; (c) "at an angle of between 80 and
90 degrees each acute angle shall have a 25-foot radius". The radii required, reading "between"
inclusively; (a) no angle below 80 degrees. -/
def pae2Radii (angle : Nat) : List Nat :=
  (if angle = 90 then [20] else []) ++ (if 80 ≤ angle && angle ≤ 90 then [25] else [])

def pae2AngleOk (angle : Nat) : Bool := 80 ≤ angle

/-- § 42-145(c)(2) for shared driveways: "a 10-foot turning radius at every 90-degree angle ... and
... a 15-foot turning radius at every angle less than 90 degrees but equal to or greater than 80". -/
def sharedDrivewayRadii (angle : Nat) : List Nat :=
  (if angle = 90 then [10] else []) ++ (if 80 ≤ angle && angle < 90 then [15] else [])

/-- § 42-130(a): obstacles a street need not cross more often than stated (feet), or at all
(`none`) except by a major thoroughfare. -/
inductive Obstacle where
  | singlePipeline | multiplePipelines
  /-- railroad (not an industrial lead), or a major creek or bayou in an easement 300 feet or wider -/
  | railOrWideBayou
  /-- a flood-control drainage channel, its required easement width -/
  | channel (width : Nat)
  | detention
  | reservoirOrShipChannel
  /-- a golf course with 60 feet of frontage at each would-be intersection (local streets) -/
  | golfCourse
  deriving DecidableEq, Repr

/-- § 42-130(a)(1)–(8): the longest interval between required crossings. `some none`: no crossing
required (except by a major thoroughfare); `none`: no exception. -/
def crossingCap : Obstacle → Option (Option Nat)
  | .singlePipeline => some (some 2000)
  | .multiplePipelines => some (some 2640)      -- "once every 1/2 mile"
  | .railOrWideBayou => some none
  | .channel w => if 220 ≤ w then some (some 2640) else if 100 < w then some (some 2000) else none
  | .detention => some (some 2000)
  | .reservoirOrShipChannel => some none
  | .golfCourse => some (some 2800)

/-! ### §§ 42-131, 42-132, 42-134 -/

/-- § 42-131(a) "each dwelling unit type shall be deemed to generate ... Detached units 10 trips
per unit; Attached units 8 trips per unit"; a cul-de-sac "shall not serve a single-family
residential development that will generate more than 350 vehicle trips a day". -/
def trips (detached attached : Nat) : Nat := 10 * detached + 8 * attached
def culDeSacOk (detached attached : Nat) : Bool := trips detached attached ≤ 350

/-- § 42-131(a) a cul-de-sac exclusively serving single-family development "that has a length of
not more than 350 feet ... shall have a paving width of at least 24 feet". `none`: no width stated. -/
def culDeSacMinPaving (lengthFt : Nat) : Option Nat := if lengthFt ≤ 350 then some 24 else none

/-- A street for § 42-132. -/
inductive CurveStreet where
  | majorThoroughfare | collectorOrLocal | pae2OrPrivate
  deriving DecidableEq, Repr

/-- § 42-132: (a) major thoroughfare curves "a centerline radius of at least 2,000 feet. Reverse
curves shall be separated by a tangent distance of not less than 100 feet"; (b) collector and
local "Reverse curves with a tangent distance of 100 feet or less ... a centerline radius of at
least 300 feet ... separated by a tangent distance of not less than 50 feet"; (c) type 2 PAE or
private street: reverse curve radius not less than 65 feet, tangent not less than 25 feet. For a
reverse curve with this radius and tangent. -/
def reverseCurveOk : CurveStreet → Nat → Nat → Bool
  | .majorThoroughfare, r, t => 2000 ≤ r && 100 ≤ t
  | .collectorOrLocal, r, t => 50 ≤ t && (100 < t || 300 ≤ r)
  | .pae2OrPrivate, r, t => 65 ≤ r && 25 ≤ t

/-- § 42-134(a): a stub street "shall be extended ... unless: (1) [it] is a local street ...;
(2) [it] is not shown as a through street on a current general plan ...; (3) [it] is only one lot
in depth; (4) The proposed subdivision will not extend residential development; and (5) The
extension ... is not required to meet the intersection spacing requirements ... If each of these
criteria is met, the stub street is not required to be extended." -/
def mustExtend (localOnly notThroughOnGP oneLotDeep noResidentialExtension notNeededForSpacing : Bool) :
    Bool :=
  !(localOnly && notThroughOnGP && oneLotDeep && noResidentialExtension && notNeededForSpacing)

/-- § 42-134(b): a stub not extended gets a screening fence "with a minimum height of six feet". -/
def stubFenceOk (heightFt : Nat) : Bool := 6 ≤ heightFt

/-! ### §§ 42-145 to 42-147: shared driveways -/

/-- A shared driveway and the subdivision it serves, in feet. -/
structure SharedDriveway where
  width : Nat
  /-- the farthest point from a type 1 PAE or public street, along the centreline -/
  farthestFt : Nat
  /-- "all lots ... have frontage in the amount of the minimum lot width ... on a [street]" -/
  allLotsFrontStreet : Bool
  /-- the longest connecting driveway -/
  connectingDrivewayFt : Nat
  /-- the longest connecting driveway plus shared driveway, excluding a garage building line -/
  totalFt : Nat
  dwellingUnits : Nat
  /-- (42-146(a)(2)) depth of the subdivision from the street -/
  depthFt : Nat
  /-- (42-146(a)(3)) garage set back enough to turn around (a judgment) -/
  garageTurnaround : Bool
  /-- (42-146(b)(1)) a straight driveway of 100 feet or less with a T turnaround: branch length,
  lots served from the T -/
  tTurnaround : Option (Nat × Nat)
  /-- (42-146(b)(2)b.) connects two public streets with no turns -/
  throughStraight : Bool
  /-- (42-146(b)(2)a.) every lot fronts a public street and takes access only from the driveway -/
  lotsFrontAndAccessOnlyHere : Bool
  deriving DecidableEq, Repr

/-- §§ 42-145(a)(1), 42-146: the least width allowed. "A shared driveway shall have a minimum width
of 18 feet except as provided in section 42-146"; 42-146(a) 12 feet if "No more than six dwelling
units", depth "does not exceed 150 feet", garage turnaround; (b) 16 feet if (1) 100 feet or less with
a T whose branches extend "exactly 16 feet" and serve "Not more than four lots", or (2) longer than
100 feet and a. or b. -/
def reduced16 (s : SharedDriveway) : Bool :=
  (match s.tTurnaround with
   | some (branch, lots) => s.totalFt ≤ 100 && branch == 16 && lots ≤ 4
   | none => false) ||
  (100 < s.totalFt && (s.lotsFrontAndAccessOnlyHere || s.throughStraight))

def reduced12 (s : SharedDriveway) : Bool :=
  s.dwellingUnits ≤ 6 && s.depthFt ≤ 150 && s.garageTurnaround

def minWidth (s : SharedDriveway) : Nat :=
  if reduced12 s then 12 else if reduced16 s then 16 else 18

/-- § 42-145(a)(2)–(4): "No part of a shared driveway shall be more than 200 feet from a type 1
permanent access easement or a public street" unless every lot fronts a street; "The length of a
driveway that connects to a shared driveway shall be 20 feet or less"; "The total length ... may
not exceed 200 feet". -/
def layoutOk (s : SharedDriveway) : Bool :=
  minWidth s ≤ s.width && (s.farthestFt ≤ 200 || s.allLotsFrontStreet) &&
  s.connectingDrivewayFt ≤ 20 && s.totalFt ≤ 200

/-- § 42-145(e): a garage door perpendicular to the shared driveway only if "(1) No more than six
lots take access ... and no more than one lot has a garage perpendicular ...; (2) [no] major
thoroughfare or collector ...; and (3) ... less than or equal to 100 feet in length". -/
def perpendicularGarageOk (lots perpendicular : Nat) (meetsMTorCollector : Bool) (lengthFt : Nat) :
    Bool :=
  lots ≤ 6 && perpendicular ≤ 1 && !meetsMTorCollector && lengthFt ≤ 100

/-- § 42-145(a)(7) a gate on a shared driveway meeting a major thoroughfare must be "set back 25
feet or more from the right-of-way"; (b)(3) "set back at least four feet from the boundary";
(c)(1) intersections "a minimum of 65 feet apart"; (d) "a three-foot wide emergency access
easement". -/
def gateOk (setbackFt : Nat) : Bool := 25 ≤ setbackFt

/-- § 42-147: a building over a shared driveway: "(1) ... set back not more than 20 feet from the
intersection ... and ... not more than 30 feet in length ...; (2) ... clearance of 14 feet or
more"; sprinklered and one-hour fire rated. -/
def buildingOverDrivewayOk (setback length clearance : Nat) (sprinklered oneHour : Bool) : Bool :=
  setback ≤ 20 && length ≤ 30 && 14 ≤ clearance && sprinklered && oneHour

/-! ### §§ 42-150 to 42-165: building lines -/

/-- The street or way a tract is beside. -/
inductive Way where
  | majorThoroughfare (plannedROW : Nat)
  | collector
  | localStreet
  | privateStreetOrPAE2
  | sharedDriveway (width : Nat)
  | primaryStreet
  deriving DecidableEq, Repr

/-- The tract. -/
inductive TractUse where
  | singleFamily
  | multiUnit
  | retailCenter
  | otherUse
  deriving DecidableEq, Repr

/-- The facts a building line turns on. -/
structure Tract where
  inCBD : Bool := false
  use : TractUse
  /-- which side of the lot faces the way -/
  front : Bool := true
  /-- single-family lot backing onto a major thoroughfare with the § 42-152(b) notations -/
  backsOntoMTWithNotes : Bool := false
  /-- meets the § 42-153 or § 42-154 performance standards (`some 15`, `some 5`, `some 0`) -/
  mtOption : Option Nat := none
  /-- greatest platted building line of single-family lots across the street -/
  acrossSF : Option Nat := none
  /-- § 42-156(b)(2) typical lot layout with notations -/
  typicalLayout : Bool := false
  /-- § 42-157 option elected: `some 10`, `some 5`, `some 0` -/
  sfOption : Option Nat := none
  /-- a garage or carport facing the street -/
  garageFacing : Bool := false
  /-- habitable structure -/
  habitable : Bool := true
  deriving DecidableEq, Repr

/-- §§ 42-150 to 42-159, 42-164: the building line requirement in feet; `none` when the text sets
none (central business district; non-garage structures along a narrow shared driveway). -/
def buildingLine (w : Way) (t : Tract) : Option Nat :=
  if t.inCBD then none else                                            -- 42-151(a)
  match w with
  | .primaryStreet => some 0                                             -- 42-164(b)
  | .majorThoroughfare row =>
    if t.use == .singleFamily && t.backsOntoMTWithNotes then some 10     -- 42-152(b)
    else match t.mtOption with
      | some o => if row ≤ 80 then some o else some 25                   -- 42-153, 42-154
      | none => some 25                                                  -- 42-152(a)
  | .collector =>
    match t.use with
    | .singleFamily =>
      match t.sfOption with
      | some o => if t.garageFacing then some 19 else some o             -- 42-157(b)–(d)
      | none => if t.garageFacing then some (if t.front then 25 else 20)  -- 42-156(c)
                else some (if t.front then 25 else 10)                   -- 42-156(a)
    | _ => match t.acrossSF with                                         -- 42-155
      | some a => if 10 < a then some (min 25 a) else some 10
      | none => some 10
  | .localStreet =>
    match t.use with
    | .singleFamily =>
      match t.sfOption with
      | some o => if t.garageFacing then some 19 else some o
      | none =>
        if t.garageFacing then some 20                                   -- 42-156(c)
        else if t.typicalLayout then some 10                             -- 42-156(b)(2)
        else some (if t.front then 20 else 10)                           -- 42-156(b)(1)
    | _ => match t.acrossSF with
      | some a => if 10 < a then some (min 25 a) else some 10
      | none => some 10
  | .privateStreetOrPAE2 => if t.habitable then some 5 else none         -- 42-158
  | .sharedDriveway wd =>
    if 18 ≤ wd then some 3                                               -- 42-159(a)
    else if t.garageFacing then some 4 else none                         -- 42-159(b)

/-- The § 42-150(d) chart's entry for a shared driveway: "3 feet, if the lot meets the standards
of section 42-159(a) zero feet, if the lot meets the standards of section 42-159(b)". -/
def chartSharedDriveway (wd : Nat) : Nat := if 18 ≤ wd then 3 else 0

/-- The chart's § 42-155(b) row: "with a platted building line of 10 feet or more". -/
def chartAcross (a : Nat) : Nat := if 10 ≤ a then min 25 a else 10

/-- § 42-150(b) "Where deed restrictions provide for a greater building line ..., the deed
restrictions shall control"; (c) a special minimum building line "shall control over all other
provisions"; § 42-164(d) the transit/walkable rule prevails except over a special minimum line. -/
def effectiveLine (chapterLine : Nat) (deed special : Option Nat) : Nat :=
  let base := match special with | some s => s | none => chapterLine
  match deed with
  | some d => max d base
  | none => base

/-- § 42-151(b)(1), (c): a cantilevered encroachment "of up to 30 inches", its lowest point "at least
nine feet higher than the highest point of the building foundation", habitable area per floor not
"greater than 50 percent of the total area of the building façade for that floor"; (c) also "not
within ten feet of aboveground utility lines". Lengths in inches; areas in square feet. -/
def cantileverOk (lineFt : Nat) (alongCollectorOrLocal : Bool) (encroachIn heightAboveFoundationIn
    habitableArea facadeArea utilityDistIn : Nat) (cantilevered : Bool) : Bool :=
  cantilevered && encroachIn ≤ 30 && 108 ≤ heightAboveFoundationIn &&
  2 * habitableArea ≤ facadeArea &&
  (10 ≤ lineFt || (alongCollectorOrLocal && 120 ≤ utilityDistIn))

/-- § 42-151(b)(2) "An encroachment of up to five feet ... for open stairways and wheelchair ramps"
(building lines of ten feet or more). -/
def stairOk (lineFt encroachFt : Nat) : Bool := 10 ≤ lineFt && encroachFt ≤ 5

/-- § 42-152(b): the 10-foot line for a single-family lot backing onto a major thoroughfare needs
notations that "The area 15 feet behind the building line ... is restricted to use as a one-story,
uninhabited garage" and no access from the thoroughfare. The depth from the property line within
which only such a garage may stand. -/
def garageOnlyZone : Nat × Nat := (10, 10 + 15)

/-- § 42-153(a)(5) "The height of any building within 15 feet behind the building line is restricted
to not more than 75 feet"; (8) fences within the building line "36 inches" at most (nonresidential);
(10) shrubs "equal to the number of required street trees multiplied by five". -/
def heightOk153 (distBehindLine heightFt : Nat) : Bool := !(distBehindLine ≤ 15) || heightFt ≤ 75
def fenceOk153 (heightIn : Nat) : Bool := heightIn ≤ 36
def shrubs (streetTrees : Nat) : Nat := 5 * streetTrees

/-- § 42-154(a)(3), (b)(3): a driveway to the side of a retail center: "a. Not more than one driveway
with two bays of parking comprising a maximum of 62 feet in width ... provided that the combination
... does not exceed 1/3 of the total frontage"; "b. Not more than one two-way driveway of not more
than 24 feet"; or "c. Not more than two one-way driveways of 15 feet each"; (5) the building on the
reduced line "contains 90 percent of the gross floor area". -/
inductive SideDriveway where
  | bays (widthFt : Nat)
  | twoWay (widthFt : Nat)
  | oneWayPair (w1 w2 : Nat)
  deriving DecidableEq, Repr

def sideDrivewayOk (frontage : Nat) : SideDriveway → Bool
  | .bays w => w ≤ 62 && 3 * w ≤ frontage
  | .twoWay w => w ≤ 24
  | .oneWayPair a b => a ≤ 15 && b ≤ 15

def gfaOk (onLine total : Nat) : Bool := 9 * total ≤ 10 * onLine

/-- § 42-157(b) "(1) Ten feet for the principal structure; (2) ... 19 feet for a garage or carport
facing the street. An occupiable space above the garage or carport may overhang the building line
up to nine feet". The nearest an occupiable overhang may come. -/
def overhangReach : Nat := 19 - 9

/-- § 42-160 "15 feet from the centerline of the pipeline"; § 42-163 "ten feet from the end of the
stub street". -/
def pipelineLine : Nat := 15
def stubStreetLine : Nat := 10

/-- § 42-161: the visibility triangle is measured "15 feet from the point of intersection of two
streets along the right-of-way of each"; its height is 20 feet, and for qualifying 5-foot lots an
encroachment "is allowed above 10 feet". A point `x` and `y` feet along the two right-of-way lines
(meeting at a right angle) and `z` feet high. -/
def inTriangle (x y : Nat) : Bool := x + y ≤ 15

def encroachesTriangle (x y z : Nat) (reducedFiveFoot : Bool) : Bool :=
  inTriangle x y && z ≤ 20 && !(reducedFiveFoot && 10 < z)

/-- § 42-162: (a) compliance required "if the estimated cost to rebuild the damaged portion ...
exceeds 75 percent of the estimated replacement cost of the entire building, exclusive of ... the
foundation"; (b) not required if "75 percent or less ... and ... would not result in an increase in
the floor area ... or a change in the use". `some true`: required; `some false`: excused; `none`:
neither subsection speaks. -/
def casualtyRule (rebuild replacementLessFoundation : Nat) (enlargesOrChangesUse : Bool) : Option Bool :=
  if 75 * replacementLessFoundation < 100 * rebuild then some true
  else if !enlargesOrChangesUse then some false
  else none

/-- § 42-165(5)–(7): the entry feature has "a minimum 3-foot wide pedestrian connection", and "A
porch or stoop may encroach up to 4 feet into the required building line"; § 42-151(d)(2) "no more
than 4 feet ... on the first floor". -/
def entryFeatureOk (connectionFt encroachFt : Nat) : Bool := 3 ≤ connectionFt && encroachFt ≤ 4

/-! ### §§ 42-170 to 42-179: special minimum building line blocks -/

/-- § 42-170(b): eligible if "(1) ... not less than one blockface and no more than two opposing
blockfaces; (2) Contains every lot on each blockface ...; (3) ... contiguous ...; (4) ... at least 60
percent of which are developed for or restricted to single-family residential use ...; and (5) ... at
least one lot that does not have a building line established by deed restrictions". -/
def blockEligible (blockfaces : Nat) (allLots contiguous : Bool) (sfLots countedLots : Nat)
    (lotsWithoutDeedLine : Nat) : Bool :=
  1 ≤ blockfaces && blockfaces ≤ 2 && allLots && contiguous && 60 * countedLots ≤ 100 * sfLots &&
  1 ≤ lotsWithoutDeedLine

/-- Insertion into a list kept in descending order. -/
def insertDesc (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if y ≤ x then x :: y :: ys else y :: insertDesc x ys

/-- § 42-173(a)(1) "List all of the lots ... in descending order of building lines." -/
def sortDesc : List Nat → List Nat
  | [] => []
  | x :: xs => insertDesc x (sortDesc xs)

/-- § 42-173(a)(3)–(4): walk the list adding each line's share of the total "until the cumulative
sum of the percentages reaches 70 percent or greater"; that lot's line is the requirement. -/
def walk (total pct : Nat) : Nat → List Nat → Option Nat
  | _, [] => none
  | acc, x :: xs => if pct * total ≤ 100 * (acc + x) then some x else walk total pct (acc + x) xs

/-- § 42-173(a): 70 percent, or "within a historic district designated by city council, 60 percent". -/
def specialLine (lines : List Nat) (historic : Bool) : Option Nat :=
  let s := sortDesc lines
  walk s.sum (if historic then 60 else 70) 0 s

/-- § 42-172: the director's deadlines, in business days from receipt: accept or reject "within two
business days"; post online "Within two business days"; review "Within 30 business days"; mail
notice "within 15 business days of receipt of a complete application"; owners may protest "within
30 days of the date of the notice". -/
def acceptDeadlineBD : Nat := 2
def reviewDeadlineBD : Nat := 30
def noticeDeadlineBD : Nat := 15
def protestWindowDays : Nat := 30

/-- § 42-172(f): the director approves and refers straight to council if the application is "signed
by the owners of 51 percent or more of the land", no timely protest, and the § 42-175 criteria are met;
(g) otherwise to the commission. -/
def directToCouncil (signedArea totalArea : Nat) (protest criteria : Bool) : Bool :=
  51 * totalArea ≤ 100 * signedArea && !protest && criteria

/-- § 42-174(a) mailed notice "not later than 15 days before the date of the public hearing". -/
def hearingNoticeOk (mailed hearing : Day) : Bool := mailed.n + 15 ≤ hearing.n

/-- § 42-177(a) a lot in a denied application "is ineligible for inclusion in a new application for a
period of one year from the date of the final action"; (b) unless new information. Days. -/
def mayIncludeAgain (denied today : Day) (newInfo : Bool) : Bool :=
  newInfo || (date ((denied.ymd).1 + 1) (denied.ymd).2.1 (denied.ymd).2.2).n ≤ today.n

/-- § 42-178(a): the term in years, by the day the application was determined complete:
"after July 24, 2015 shall terminate 40 years after"; "before July 24, 2015 shall terminate 20 years
after". -/
def termYears (complete : Day) : Option Nat :=
  if (date 2015 7 24).n < complete.n then some 40
  else if complete.n < (date 2015 7 24).n then some 20
  else none

/-- § 42-178(b)–(c): an application to rescind is accepted "no earlier than five years after the
effective date" and five years after the last attempt (unless new information); it fails unless
"signed by the property owners of 67 percent of the area". Years since. -/
def rescindAcceptable (yearsSinceOrdinance yearsSinceLastAttempt : Nat) (newInfo : Bool) : Bool :=
  newInfo || (5 ≤ yearsSinceOrdinance && 5 ≤ yearsSinceLastAttempt)

def rescindSignaturesOk (signedArea totalArea : Nat) : Bool := 67 * totalArea ≤ 100 * signedArea

/-- § 42-178(d) a renewal application is accepted "no earlier than two years before the expiration".
Days before expiration (730 for two years). -/
def renewalAcceptable (daysBeforeExpiry : Nat) : Bool := daysBeforeExpiry ≤ 730

/-- § 42-179(a): a filing is subject to the special line "only if it is filed after the seventh day
following the date an application ... is published online"; (c) not if council has not acted within
180 business days. Days after publication; business days since completeness. -/
def subjectToSpecial (daysAfterPublication businessDaysPending : Nat) (councilActed : Bool) : Bool :=
  7 < daysAfterPublication && (councilActed || businessDaysPending ≤ 180)

/-- § 42-179(b) "shall not be approved if it provides for a building line that is less than or equal
to the special minimum building line requirement". As written. -/
def approvableAsWritten (proposed special : Nat) : Bool := special < proposed

/-- As a minimum is ordinarily read: equal to the minimum suffices. -/
def approvableAsMinimum (proposed special : Nat) : Bool := special ≤ proposed

/-! ## 3. Statements and proofs -/

/-- An unclassified major thoroughfare needs 100 feet; one classified at 120 still needs only 100;
at 80, 80. -/
example : minROW (.majorThoroughfare none) = 100 ∧ minROW (.majorThoroughfare (some 120)) = 100 ∧
    minROW (.majorThoroughfare (some 80)) = 80 := by decide

/-- No major thoroughfare needs more than 100 feet. -/
theorem mt_at_most_100 (w : Option Nat) : minROW (.majorThoroughfare w) ≤ 100 := by
  cases w <;> simp only [minROW] <;> omega

/-- The table agrees with § 42-1: a type 2 PAE needs 28 feet, the width its definition requires; a
type 1 PAE built like a local street needs at least the 50 feet its definition requires. -/
theorem pae_widths_agree (b : Bool) :
    minROW .pae2 = 28 ∧ 50 ≤ minROW (.pae1 (minROW (.localStreet b))) := by
  cases b <;> decide

/-- A 40-foot street that must be 60: the owner gives 10 feet. -/
example : dedication 40 60 = 10 := rfl

/-- In an exception area, a 40-foot street that would need 60: 10 feet by one reading, 5 by the other;
a 50-foot street needs nothing by either. -/
theorem exception_area_two_readings :
    exceptionDedicationToStandard 40 60 = 10 ∧ exceptionDedicationTo50 40 60 = 5 ∧
    exceptionDedicationToStandard 50 60 = 0 ∧ exceptionDedicationTo50 50 60 = 0 := by decide

/-- The readings agree whenever the standard width is 50. -/
theorem readings_agree_at_50 (e : Nat) :
    exceptionDedicationToStandard e 50 = exceptionDedicationTo50 e 50 := rfl

/-- Intersections every 1,300 feet meet § 42-127; at 2,700 or 500 they do not. -/
example : mtSpacingOk [0, 1300, 2600, 3900] = true ∧ mtSpacingOk [0, 2700] = false ∧
    mtSpacingOk [0, 500] = false := by decide

/-- A local street meeting the thoroughfare 401 feet from a thoroughfare crossing is clear; at 400
feet it is not. -/
example : clearOfMTCrossing 1401 1000 = true ∧ clearOfMTCrossing 600 1000 = false ∧
    clearOfMTCrossing 1000 1000 = true := by decide

/-- The § 42-127 window is never empty: any gap in [600, 2600] satisfies both (a) and (b). -/
theorem mt_window_nonempty : ∃ g, 600 ≤ g ∧ g ≤ 2600 := ⟨600, by decide, by decide⟩

/-- Read inclusively, a 90-degree PAE intersection needs both a 20- and a 25-foot radius. -/
theorem ninety_degrees_two_radii : pae2Radii 90 = [20, 25] := by decide

/-- The shared driveway text has no such overlap: every angle from 80 to 90 gets exactly one radius. -/
theorem shared_driveway_one_radius (a : Nat) (h1 : 80 ≤ a) (h2 : a ≤ 90) :
    (sharedDrivewayRadii a).length = 1 := by
  unfold sharedDrivewayRadii
  by_cases h : a = 90
  · subst h; decide
  · have : a < 90 := by omega
    simp [h, h1, this]

/-- A channel in a 220-foot easement may be crossed every half mile; in a 150-foot easement every
2,000 feet; in a 100-foot easement the exception does not apply. -/
example : crossingCap (.channel 220) = some (some 2640) ∧ crossingCap (.channel 150) = some (some 2000) ∧
    crossingCap (.channel 100) = none := by decide

/-- Every channel wider than 100 feet has some cap. -/
theorem channel_caps (w : Nat) (h : 100 < w) : (crossingCap (.channel w)).isSome := by
  simp only [crossingCap]
  by_cases h1 : 220 ≤ w
  · simp [h1]
  · simp [h1, h]

/-- A cul-de-sac may serve 35 detached homes or 43 attached, not 36 or 44. -/
theorem cul_de_sac_limits :
    culDeSacOk 35 0 = true ∧ culDeSacOk 36 0 = false ∧ culDeSacOk 0 43 = true ∧
    culDeSacOk 0 44 = false := by decide

/-- A cul-de-sac longer than 350 feet has no paving width stated in § 42-131; § 42-131(b) sends
its terminus design to the design manual, which is not modelled, so this is not shown to be a gap. -/
example : culDeSacMinPaving 351 = none ∧ culDeSacMinPaving 350 = some 24 := by decide

/-- On a local street, reverse curves 120 feet apart may have any radius; 80 feet apart need 300 feet. -/
example : reverseCurveOk .collectorOrLocal 100 120 = true ∧ reverseCurveOk .collectorOrLocal 100 80 = false ∧
    reverseCurveOk .collectorOrLocal 300 80 = true ∧ reverseCurveOk .collectorOrLocal 300 40 = false := by
  decide

/-- A stub street need not be extended only when all five criteria hold. -/
theorem one_failed_criterion_extends (a b c d : Bool) : mustExtend a b c d false = true := by
  cases a <;> cases b <;> cases c <;> cases d <;> rfl

/-- A six-home, 140-foot-deep subdivision with room to turn may use a 12-foot shared driveway; a
seven-home one needs 18 unless a § 42-146(b) option applies. -/
example :
    minWidth ⟨12, 140, false, 10, 150, 6, 140, true, none, false, false⟩ = 12 ∧
    minWidth ⟨18, 140, false, 10, 150, 7, 140, true, none, false, false⟩ = 18 ∧
    minWidth ⟨16, 90, false, 10, 90, 7, 140, true, some (16, 4), false, false⟩ = 16 ∧
    minWidth ⟨16, 90, false, 10, 90, 7, 140, true, some (17, 4), false, false⟩ = 18 := by decide

/-- The least width is always 12, 16 or 18. -/
theorem min_width_values (s : SharedDriveway) :
    minWidth s = 12 ∨ minWidth s = 16 ∨ minWidth s = 18 := by
  unfold minWidth
  cases reduced12 s <;> cases reduced16 s <;> simp

/-- A shared driveway 210 feet long fails unless every lot fronts a street; even then the total
length with its driveway may not exceed 200. -/
example : layoutOk ⟨18, 210, true, 10, 200, 7, 210, true, none, false, false⟩ = true ∧
    layoutOk ⟨18, 210, false, 10, 200, 7, 210, true, none, false, false⟩ = false ∧
    layoutOk ⟨18, 190, false, 21, 200, 7, 190, true, none, false, false⟩ = false := by decide

/-- A bridge-house over a shared driveway: 20 feet back, 30 long, 14 feet clear. -/
example : buildingOverDrivewayOk 20 30 14 true true = true ∧
    buildingOverDrivewayOk 20 31 14 true true = false := by decide

/-- No building line in the central business district, on any street. -/
theorem cbd_none (w : Way) (t : Tract) (h : t.inCBD = true) : buildingLine w t = none := by
  simp [buildingLine, h]

/-- 25 feet on a major thoroughfare; 10 for a single-family lot backing onto it with the notations;
15 or 5 or 0 with the § 42-153/154 options on a road of 80 feet or less, but 25 on a wider one. -/
example :
    buildingLine (.majorThoroughfare 100) { use := .otherUse } = some 25 ∧
    buildingLine (.majorThoroughfare 100) { use := .singleFamily, backsOntoMTWithNotes := true } = some 10 ∧
    buildingLine (.majorThoroughfare 80) { use := .retailCenter, mtOption := some 0 } = some 0 ∧
    buildingLine (.majorThoroughfare 100) { use := .retailCenter, mtOption := some 0 } = some 25 := by
  decide

/-- A store across a local street from homes with 30-foot platted lines: 25 feet; with 20-foot lines:
20; with 10-foot lines: the ordinary 10. -/
example :
    buildingLine .localStreet { use := .otherUse, acrossSF := some 30 } = some 25 ∧
    buildingLine .localStreet { use := .otherUse, acrossSF := some 20 } = some 20 ∧
    buildingLine .localStreet { use := .otherUse, acrossSF := some 10 } = some 10 := by decide

/-- The chart's "10 feet or more" and the text's "greater than ten feet" give the same line. -/
theorem chart_ten_feet_harmless (a : Nat) :
    chartAcross a = (if 10 < a then min 25 a else 10) := by
  unfold chartAcross
  by_cases h : a = 10
  · subst h; decide
  · by_cases h2 : 10 < a
    · have : 10 ≤ a := by omega
      simp [h2, this]
    · have : ¬ 10 ≤ a := by omega
      simp [h2, this]

/-- Along a 16-foot shared driveway the chart says zero; § 42-159(b) says four feet for a garage. -/
theorem chart_shared_driveway_differs :
    chartSharedDriveway 16 = 0 ∧
    buildingLine (.sharedDriveway 16) { use := .singleFamily, garageFacing := true } = some 4 := by
  decide

/-- A front-loading house on a local street: 20 feet for the garage, 20 for the house; with the
§ 42-157 option: 19 for the garage, 10 for the house. -/
example :
    buildingLine .localStreet { use := .singleFamily, garageFacing := true } = some 20 ∧
    buildingLine .localStreet { use := .singleFamily, garageFacing := true, sfOption := some 10 } =
      some 19 ∧
    buildingLine .localStreet { use := .singleFamily, sfOption := some 10 } = some 10 := by decide

/-- The overhang allowed above a garage reaches exactly the principal structure's 10-foot line. -/
theorem overhang_meets_principal_line : overhangReach = 10 := rfl

/-- Deed restrictions with a greater line control; a special minimum replaces the chapter line. -/
example : effectiveLine 10 (some 25) none = 25 ∧ effectiveLine 10 none (some 22) = 22 ∧
    effectiveLine 25 (some 20) (some 30) = 30 := by decide

/-- A 30-inch cantilevered bay window nine feet up is allowed under a 20-foot line; 31 inches is not;
under a 5-foot line on a local street it also needs ten feet from power lines. -/
example :
    cantileverOk 20 false 30 108 10 100 0 true = true ∧
    cantileverOk 20 false 31 108 10 100 0 true = false ∧
    cantileverOk 5 true 30 108 10 100 119 true = false ∧
    cantileverOk 5 true 30 108 10 100 120 true = true := by decide

/-- Under a 5-foot line on a major thoroughfare (§ 42-154(a)) no cantilever is allowed at all. -/
example : cantileverOk 5 false 30 108 10 100 500 true = false := by decide

/-- A three-bay retail driveway of 62 feet needs 186 feet of frontage. -/
example : sideDrivewayOk 186 (.bays 62) = true ∧ sideDrivewayOk 185 (.bays 62) = false := by decide

/-- A point 7 feet along one street and 8 along the other is in the triangle; at 12 feet high it
encroaches unless the lot qualifies for the 10-foot allowance. -/
example : encroachesTriangle 7 8 12 false = true ∧ encroachesTriangle 7 8 12 true = false ∧
    encroachesTriangle 8 8 5 false = false := by decide

/-- A rebuild at exactly 75 percent with no enlargement is excused; at 76 percent it must comply; at
70 percent with an addition neither subsection speaks. -/
theorem casualty_gap :
    casualtyRule 75 100 false = some false ∧ casualtyRule 76 100 false = some true ∧
    casualtyRule 70 100 true = none := by decide

/-- The § 42-162 rules never both apply. -/
theorem casualty_no_overlap (r c : Nat) (e : Bool) :
    casualtyRule r c e = some true → 75 * c < 100 * r := by
  unfold casualtyRule; split
  · intro _; assumption
  · split <;> simp

/-- 60 percent single-family is enough; 59 percent is not. -/
example : blockEligible 2 true true 6 10 1 = true ∧ blockEligible 2 true true 59 100 1 = false ∧
    blockEligible 3 true true 10 10 1 = false := by decide

/-- The § 42-173 formula. Lines 25, 25, 20, 20, 10 (total 100): the running shares are 25, 50, 70,
so the requirement is 20 feet; in a historic district (60 percent), also 20. -/
example : specialLine [20, 10, 25, 20, 25] false = some 20 ∧ specialLine [20, 10, 25, 20, 25] true = some 20 := by
  decide

/-- Lines 40, 20, 20, 10, 10: 40 percent, then 60 percent. The historic district stops at 20 feet
and the ordinary block at 20 feet too; with 40, 25, 15, 10, 10 the two differ (25 and 15). -/
example : specialLine [40, 25, 15, 10, 10] true = some 25 ∧ specialLine [40, 25, 15, 10, 10] false = some 15 := by
  decide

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

/-- The requirement is always the line of some lot in the block. -/
theorem special_line_is_a_lot_line (lines : List Nat) (b : Bool) (x : Nat)
    (h : specialLine lines b = some x) : x ∈ lines :=
  (mem_sortDesc x lines).mp (walk_mem _ _ _ _ _ h)

/-- A plat on a block whose special line is 20 feet is refused at exactly 20 feet as written, though
20 meets the minimum as ordinarily read. -/
theorem equal_to_minimum_is_refused :
    approvableAsWritten 20 20 = false ∧ approvableAsMinimum 20 20 = true := by decide

/-- The two readings differ only at equality. -/
theorem readings_differ_only_at_equality (p s : Nat) (h : p ≠ s) :
    approvableAsWritten p s = approvableAsMinimum p s := by
  simp only [approvableAsWritten, approvableAsMinimum]
  by_cases h1 : s < p
  · have : s ≤ p := by omega
    simp [h1, this]
  · have : ¬ s ≤ p := by omega
    simp [h1, this]

/-- An application determined complete on 24 July 2015 has no stated term. -/
theorem july_24_2015_has_no_term :
    termYears (date 2015 7 24) = none ∧ termYears (date 2015 7 25) = some 40 ∧
    termYears (date 2015 7 23) = some 20 := by decide

/-- A filing on the seventh day after publication is not subject to the special line; on the eighth
it is, until council has sat on it for more than 180 business days. -/
example : subjectToSpecial 7 0 false = false ∧ subjectToSpecial 8 100 false = true ∧
    subjectToSpecial 8 181 false = false := by decide

/-- Rescission needs 67 percent of the area: 2 of 3 equal lots fall short. -/
example : rescindSignaturesOk 2 3 = false ∧ rescindSignaturesOk 67 100 = true := by decide

/-- Hearing notice mailed 15 days ahead suffices. -/
example : hearingNoticeOk (date 2026 5 1) (date 2026 5 16) = true ∧
    hearingNoticeOk (date 2026 5 2) (date 2026 5 16) = false := by decide

/-- Denied 1 March 2026: the lot may be included again from 1 March 2027. -/
example : mayIncludeAgain (date 2026 3 1) (date 2027 2 28) false = false ∧
    mayIncludeAgain (date 2026 3 1) (date 2027 3 1) false = true := by decide

/-- 51 percent of the land, no protest: straight to council. -/
example : directToCouncil 51 100 false true = true ∧ directToCouncil 50 100 false true = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def equalToMinimum : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-179(b): is a plat or permit whose building line equals the special \
    minimum building line requirement refused ('less than or equal to'), though the requirement is \
    called a minimum?"
  assumed := "Both readings are modelled (`approvableAsWritten`, `approvableAsMinimum`)."

def july24 : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-178(a): what term applies to a special minimum building line \
    requirement whose application was determined complete on 24 July 2015 itself?"
  assumed := "The text gives none (`july_24_2015_has_no_term`)."

def exceptionAreaWidth : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-123(b): in a street width exception area, where the existing \
    right-of-way is under 50 feet, is widening required to 50 feet or to the full § 42-122 width?"
  assumed := "Both readings are modelled."

theorem equalToMinimum_settled : Settled equalToMinimum := sorry
theorem july24_settled : Settled july24 := sorry
theorem exceptionAreaWidth_settled : Settled exceptionAreaWidth := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch42StreetsBuildingLines
