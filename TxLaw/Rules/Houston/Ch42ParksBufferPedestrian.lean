import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 42, Article III, Divisions 7–8, and Article IV: parks, residential buffering, the pedestrian realm

Written from the printed code (Supplement No. 92; Divisions 7 and 8 from Ord. No. 2013-343 as amended
through Ord. No. 2023-801; Article IV from Ord. No. 2020-684), in three passes:

1. **Types** – street classifications, structure heights, park inputs.
2. **The text, clause by clause** – park land dedication, fees and credits (§§ 42-251 to 42-257), the
   park fund (§ 42-255), residential buffering (§§ 42-271, 42-272), major activity center criteria and
   notice (§ 42-273), and the enhanced pedestrian realm: applicability, plans, modifications, widths,
   clearances, automobile uses, façades, entrances, driveways and bicycle parking (§§ 42-601 to 42-654).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Two park size thresholds.** § 42-252(f) lets the parks director require a fee, or accept a pocket
  park, when the requirement is under one-half acre inside Interstate 610 (one acre outside);
  § 42-257(c)(1) sets the minimum dedication at one acre inside (two outside) "Unless determined
  otherwise ... pursuant to subsection (f) of section 42-252". A requirement between the two numbers
  (28 to 55 dwelling units inside the loop) is outside (f), yet below the minimum
  (`thresholds_mismatch`). The owner can still pay the fee (§ 42-252(g)), dedicate more, or rely on
  the director's recommendation under § 42-257(c).
* **Credits over 100 percent.** § 42-254(c) lets credits under items b and d exceed 100 percent, but
  the credits reduce a requirement, which stops at zero; nothing says where an excess goes
  (`excess_credit_has_no_effect`).
* **"Section 52-252".** § 42-254(a)(3)d. sends deferred fees to "subsection (c) of section 52-252";
  the deferral is in § 42-252(c)(5), and there is no § 52-252 (`deferredFeeRef`, checked by `#guard`).
* **A shorter building, a wider buffer.** A high-rise is measured to "the finished floor of the
  highest habitable floor, or to the highest floor of a parking garage", a mid-rise "to the top of
  structure". A 100-foot building with no parking garage whose top floor
  is at 74 feet is a mid-rise (15-foot buffer on a local street); a 77-foot building with a floor at 76
  is a high-rise (40 feet) (`shorter_building_bigger_buffer`).
* **Mid-rises on collectors.** § 42-272(a)(1)c. requires a buffer only for a mid-rise "residential"
  structure on "a local street only"; a mid-rise on a collector, or a non-residential mid-rise, needs
  none (`mid_rise_on_collector_no_buffer`).
* **Overlapping width rows.** § 42-621(a)(1)'s TOD street rows give 15 or 20 feet for a major
  thoroughfare and 10 feet for "Any street that is not curb and gutter"; an uncurbed thoroughfare is in
  both (`tod_rows_overlap`).
* **A qualifier that excludes nothing.** § 42-653(1)'s 300-foot driveway spacing applies "where one or
  more lots on the same street are under one ownership"; every lot is (`spacing_condition_always_met`).
* **Small shops and bicycles.** § 42-654(a) requires "two bicycle spaces ... for each 10,000 square
  feet"; whether 9,000 square feet needs none or two is not said (`bike_fraction_two_readings`).
  Chapter 26's own rule for bicycle spaces, § 26-491(b) ("a fractional requirement ... the next higher
  whole number"), does not by its terms reach chapter 42, but read by analogy it gives a third,
  proportional answer: 2 spaces for 9,000 square feet, 3 for 15,000, and 3 for a 45-unit apartment
  (`bike_proportional_reading`).

Choices, marked "**A choice:**" where made: areas of park land in thousandths of an acre; heights in
feet; percentages as whole numbers.

Not modelled: the location "should" standards of § 42-256 (judgment), acceptance by council
(§ 42-257(a)), park improvement standards (§ 42-258, set by the parks department), administration
(§ 42-259), the verbs of § 42-255(b) ("obligated", "encumbered", "expended") beyond the overall time
limit, and the fee schedule amounts after the initial $700. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch42ParksBufferPedestrian

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for plats (Local Government Code ch. 212), named in § 42-252(c)(3)
(§ 212.0146 replats of private parks). -/
def cites : List (Code × String) := [(.LG, "212.002"), (.LG, "212.015")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["42-251", "42-252", "42-253", "42-254", "42-255", "42-256", "42-257", "42-271", "42-272",
   "42-273", "42-601", "42-603", "42-604", "42-621", "42-622", "42-651", "42-652", "42-653",
   "42-654"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-- The section § 42-254(a)(3)d. names for deferred fees. -/
def deferredFeeRef : String := "52-252"

-- No section of the Houston code bears that label.
#guard !(TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == deferredFeeRef)

/-! ## 2. The text -/

/-! ### §§ 42-251 to 42-257: parks -/

/-- § 42-251: "(a) ... all property within the city limits ... proposed to be developed ... for single
family residential, multi-unit residential or multifamily residential purposes for which a subdivision
plat or development plat is required ... (b) These regulations do not apply to replats of land owned by
a governmental unit." -/
def parksApply (inCity residential platRequired governmentReplat : Bool) : Bool :=
  inCity && residential && platRequired && !governmentReplat

/-- § 42-252(b) "10 ac. × No. of DU × PPDU / 1000 ... PPDU = 1.8": acres = 0.018 × DU. In thousandths
of an acre: 18 × DU. -/
def requiredMilliAcres (du : Nat) : Nat := 18 * du

/-- § 42-252(f): the thresholds, one-half acre inside Interstate 610 and one acre outside. -/
def smallThreshold (inside610 : Bool) : Nat := if inside610 then 500 else 1_000

/-- § 42-257(c)(1)a.–b. "the minimum size of land dedicated for a park in the area within ...
Interstate Highway 610 shall be one acre"; outside "two acres". -/
def minimumPark (inside610 : Bool) : Nat := if inside610 then 1_000 else 2_000

/-- § 42-252(f): when the requirement is under the threshold, the parks director may require the fee,
or approve a smaller pocket park. -/
def fApplies (inside610 : Bool) (du : Nat) : Bool := requiredMilliAcres du < smallThreshold inside610

/-- § 42-257(c)(1): land meets the minimum, or (f) applies and the director approved it. -/
def meetsMinimum (inside610 : Bool) (du land : Nat) (approvedUnderF : Bool) : Bool :=
  minimumPark inside610 ≤ land || (fApplies inside610 du && approvedUnderF)

/-- § 42-253(c) "The initial fee in lieu of dedication shall be $700.00 per dwelling unit"; § 42-254
(a)(2) "multiplying the number of dwelling units ... by the then-current fee". In cents. -/
def initialFee : Cents := dollars 700

def feeInLieu (du : Nat) (feePerUnit : Cents) : Cents := du * feePerUnit

/-- § 42-254(b)(1) "The number of dwelling units shall be based on an incremental increase ... deduct
... the number of dwelling units that ... existed prior". -/
def netUnits (proposed existing : Nat) : Nat := proposed - existing

/-- § 42-254(a)(3) a combination: "(remaining park dedication requirement (total park dedication
requirement) × 100", applied "to the total fee". -/
def combinedFee (total dedicated : Nat) (fullFee : Cents) : Cents :=
  if total = 0 then 0 else fullFee * (total - dedicated) / total

/-- § 42-254(b)(2) reduces the requirement by credits (in percent of the total); (c) "in no case other
than as provided in subitems b and d above shall credits ... exceed 100 percent". -/
def creditPct (a b c d : Nat) : Nat := min 100 (min 100 a + min 100 c) + min 100 b + min 100 d

def reducedRequirement (total pct : Nat) : Nat := total - total * pct / 100

/-- § 42-252(g) "the owner ... may pay a fee in lieu of dedication ..., and the parks director shall not
refuse any payment"; § 42-253(a) the director may require the fee. -/
def feeAccepted (_directorRequiresFee : Bool) (ownerPays : Bool) : Bool := ownerPays

/-- § 42-255(b): funds "must be obligated by the city within three years after the completion",
extendable by "an additional one year", and once more "an additional one year extension". -/
def fundDeadlineYears (extensions : Nat) : Nat := 3 + min 2 extensions

/-- § 42-255(b) an extension request is "submitted in writing ... 60 days prior to the expiration
period"; refunds must be requested "within one year of notice". -/
def extensionTimely (daysBeforeExpiry : Nat) : Bool := 60 ≤ daysBeforeExpiry

/-- § 42-255(d) indirect costs "limited to not more than five percent of total acquisition or
improvement cost". -/
def indirectOk (indirect total : Cents) : Bool := 100 * indirect ≤ 5 * total

/-- § 42-256(4) "access ways of not less than ten feet in width may be required". -/
def accessWayOk (width : Nat) : Bool := 10 ≤ width

/-! ### §§ 42-271, 42-272: residential buffering -/

inductive Street where
  | local | collector | majorThoroughfare | transitCorridor
  deriving DecidableEq, Repr

/-- § 42-272(a): a private roadway is treated as "(i) a major thoroughfare if it intersects a major
thoroughfare; (ii) a collector street if it intersects a collector street and not a major
thoroughfare, or (iii) a local street". -/
def privateRoadwayAs (intersectsMT intersectsCollector : Bool) : Street :=
  if intersectsMT then .majorThoroughfare else if intersectsCollector then .collector else .local

/-- § 42-271(b): the division does not apply to a development "contiguous to or takes access from a
major thoroughfare or transit corridor street" (alone or with a local or collector street), or
"located within a major activity center". -/
def bufferingApplies (streets : List Street) (inMAC : Bool) : Bool :=
  !inMAC && !(streets.any fun s => s == .majorThoroughfare || s == .transitCorridor)

/-- § 42-1: "High-rise means a structure greater than 75 feet in height measured from grade to the
finished floor of the highest habitable floor, or to the highest floor of a parking garage"; "Mid-rise
means a structure 65 feet or greater measured from grade to the top of structure but less than a
high-rise". `floorFt` is the highest habitable floor, `garageFt` the highest parking garage floor (0 if
none); either one above 75 feet makes a high-rise. -/
def highRise (floorFt : Nat) (garageFt : Nat := 0) : Bool := 75 < floorFt || 75 < garageFt
def midRise (floorFt topFt : Nat) (garageFt : Nat := 0) : Bool := 65 ≤ topFt && !highRise floorFt garageFt

/-- § 42-272(a)(1): a buffer is triggered "if the majority of the lots or tracts abutting the shared
side property line are in use for or restricted to single family residential or multi-unit residential
use, and 60% or more of the length of the shared property line" is. -/
def bufferTriggered (abuttingLots residentialLots lineLen residentialLen : Nat) : Bool :=
  abuttingLots < 2 * residentialLots && 100 * residentialLen ≥ 60 * lineLen

/-- § 42-272(a)(1)a.–d.: high-rise on a collector, 30 feet; high-rise on "only local streets", 40 feet;
"mid-rise residential structure ... local street only", 15 feet; "No buffer area is required for
buildings less than 65 feet in height". **A choice:** height in (d) is to the top of structure. -/
def bufferDepth (streets : List Street) (floorFt topFt : Nat) (residential : Bool)
    (garageFt : Nat := 0) : Nat :=
  if topFt < 65 then 0
  else if highRise floorFt garageFt then
    if streets.any (· == .collector) then 30 else if streets.all (· == .local) then 40 else 0
  else if midRise floorFt topFt garageFt && residential && streets.all (· == .local) then 15
  else 0

/-- § 42-272(a)(2): the high-rise landscape buffer: "a ten-foot landscape buffer"; a. "An eight-foot tall
solid masonry wall ... or an eightfoot tall wooden fence if a utility easement runs along the property
line" (`wallFt` is its height; the material is not checked); b. "no paving or other impervious cover"
(`impervious`); c. "No mechanical equipment" (`mechanical`); d. "At least one tree ... for every 20
feet", "minimum caliper of 1.5 inches" (tenths of an inch), but "Compliance with this subsection is not
required where a utility easement runs along, over or on the shared property line" (`utilityEasement`).
**A choice:** whole 20-foot lengths.
**A choice:** "this subsection" in d. is item d., the trees: item a. provides a fence for a line with a
utility easement, so the easement does not lift the whole buffer. -/
def treesForBuffer (lineFt : Nat) : Nat := lineFt / 20

def landscapeOk (bufferFt wallFt trees lineFt caliperTenths : Nat)
    (utilityEasement impervious mechanical : Bool := false) : Bool :=
  10 ≤ bufferFt && 8 ≤ wallFt && !impervious && !mechanical &&
  (utilityEasement || (treesForBuffer lineFt ≤ trees && 15 ≤ caliperTenths))

/-! ### § 42-273: major activity centers -/

/-- § 42-273(a): "(1) ... two or more major thoroughfares or abuts a freeway, tollway, or transit
corridor street; (2) ... at least 400 acres ...; (3) ... at least 10,000,000 square feet of gross floor
area ... other than single-family ...; (4) Not more than three percent ... single-family; (5) ... two
or more of the following uses ...; (6) ... contiguous ... no out tracts" (the director's judgment, an
input). -/
def macEligible (thoroughfares : Nat) (abutsFreeway : Bool) (acres gfa sfAcres uses : Nat)
    (contiguous : Bool) : Bool :=
  (2 ≤ thoroughfares || abutsFreeway) && 400 ≤ acres && 10_000_000 ≤ gfa &&
  100 * sfAcres ≤ 3 * acres && 2 ≤ uses && contiguous

/-- § 42-273(d): mailed notice "no later than 30 days before" the hearing to owners within the area and
single-family owners "within 250 feet"; "at least two signs ... a minimum of four by eight feet". -/
def macNoticeOk (mailDaysBefore signDaysBefore signs signW signH : Nat) : Bool :=
  30 ≤ mailDaysBefore && 30 ≤ signDaysBefore && 2 ≤ signs && 4 ≤ min signW signH && 8 ≤ max signW signH

def mailedOwner (inArea singleFamily : Bool) (distanceFt : Nat) : Bool :=
  inArea || (singleFamily && distanceFt ≤ 250)

/-- § 42-273(e)–(f): after a refusal "the department shall not accept an application for ... the same
or substantially the same area for one year". § 1-2: "year" means a calendar
year. `refused` is the day of the refusal, if there was one. **A choice:** an
application is accepted again on the anniversary (28 February after a
29 February refusal, as `plusYears` counts). -/
def reapplicationAccepted (refused : Option Day) (filed : Day) : Bool :=
  match refused with
  | none => true
  | some d => plusYears d 1 ≤ filed

/- The year from 1 March 2027 takes in 29 February 2028 and is 366 days. -/
example : reapplicationAccepted (some (date 2027 3 1)) (date 2028 2 29) = false ∧
    reapplicationAccepted (some (date 2027 3 1)) (date 2028 3 1) = true ∧
    reapplicationAccepted none (date 2028 2 29) = true := by decide

/-! ### §§ 42-601 to 42-604: the pedestrian realm, in general -/

/-- § 42-601(a): the article applies "along a walkable places street or transit-oriented development
street when one or more of the following is filed: (1) A development plat; (2) A building permit
subject to the code compliance review ...; (3) A sidewalk plan ...; (4) A landscape plan ...; (5) A site
plan ...; or (6) A driveway permit." -/
def pedestrianRealmApplies (wpOrTodStreet : Bool) (filings : Nat) : Bool := wpOrTodStreet && 1 ≤ filings

/-- § 42-603(c) "The building official shall not issue a building permit ... unless the planning
official approves the pedestrian realm plan". -/
def permitMayIssue (applies planApproved : Bool) : Bool := !applies || planApproved

/-- § 42-604(c): approve "if ... (1) Either: a. ... unsafe conditions ...; or b. The standard creates an
impractical design ...; (2) The circumstances ... are not the result of hardship created or imposed by
the applicant; and (3) Approval creates an alternative that furthers the intent". Judgments are
inputs. (d) decision "within 30 days". -/
def modificationApproved (unsafeCond impractical selfCreated furthersIntent : Bool) : Bool :=
  (unsafeCond || impractical) && !selfCreated && furthersIntent

def modificationTimely (days : Nat) : Bool := days ≤ 30

/-! ### §§ 42-621, 42-622: pedestrian realm standards -/

inductive Classification where
  | wp | transitCorridor | tod
  deriving DecidableEq, Repr

/-- The street, as the § 42-621(a)(1) table describes it. -/
structure PStreet where
  oneLaneEachWay : Bool
  majorThoroughfare : Bool
  rowFt : Nat
  curbAndGutter : Bool
  deriving DecidableEq, Repr

/-- The rows of § 42-621(a)(1) that describe the street (feet). `none` for a WP street: "As established
by the walkable places plan". Transit corridor: one lane each way 15, "All others 20 feet". TOD:
"Major thoroughfare with a right-of-way width of 80 feet or less" 15; "All other major thoroughfares"
20; "Any street that is not curb and gutter" 10; "All others 15 feet". -/
def widthRows (c : Classification) (s : PStreet) : List Nat :=
  match c with
  | .wp => []
  | .transitCorridor => [if s.oneLaneEachWay then 15 else 20]
  | .tod =>
    (if s.majorThoroughfare then [if s.rowFt ≤ 80 then 15 else 20] else []) ++
    (if s.curbAndGutter then [] else [10]) ++
    (if s.majorThoroughfare || !s.curbAndGutter then [] else [15])

/-- § 42-621(a)(2) vertical clearance: "a. 8 feet for any uninhabitable shade structure or unenclosed
balcony; and b. 10 feet for all other buildings"; no support columns within the minimum width. -/
def clearanceOk (shadeOrBalcony : Bool) (clearanceFt : Nat) (columnsInMinimum : Bool) : Bool :=
  !columnsInMinimum && (if shadeOrBalcony then 8 else 10) ≤ clearanceFt

/-- § 42-621(a)(3) street tree caliper: "Three inches along each transit corridor street or major
thoroughfare; and b. Two inches along all other streets". -/
def treeCaliper (transitOrMT : Bool) : Nat := if transitOrMT then 3 else 2

/-- § 42-621(a)(4) "The maximum softscape area ... shall be 35% of the surface area ... excluding any
driveways. This requirement shall not apply to single-family residential uses"; (b) "Any fence, wall,
or barrier ... shall be 48 inches or less in height and non-opaque". -/
def softscapeOk (singleFamily : Bool) (softscape realmArea driveways : Nat) : Bool :=
  singleFamily || 100 * softscape ≤ 35 * (realmArea - driveways)

def fenceOk (inches : Nat) (isOpaque : Bool) : Bool := inches ≤ 48 && !isOpaque

/-- § 42-622 automobile-related uses are prohibited except the listed ones: (1) a perpendicular
driveway; (2) a drop-off along a secondary street "that is beyond the minimum pedestrian realm width
required by this division and approved by the traffic engineer"; (3) one along a primary street "that is
beyond the minimum pedestrian realm width" when the planning official, with the traffic engineer, finds
unique traffic circulation conditions (`primaryDropOffApproved` is that finding); (4) cutback parking or
on-street drop-off "approved by the traffic engineer where a minimum pedestrian realm width of ten feet
is maintained behind the back-of-curb"; (5) below-grade uses.
**A choice:** (4)'s approval is required of cutback parking as well as of the drop-off area. -/
inductive AutoUse where
  | perpendicularDriveway
  | secondaryDropOff (beyondMinimum engineerApproved : Bool)
  | primaryDropOffApproved (beyondMinimum : Bool)
  | cutback (realmBehind : Nat) (engineerApproved : Bool)
  | belowGrade | other
  deriving DecidableEq, Repr

def autoUseAllowed : AutoUse → Bool
  | .secondaryDropOff beyond approved => beyond && approved
  | .primaryDropOffApproved beyond => beyond
  | .cutback r approved => approved && 10 ≤ r
  | .other => false
  | _ => true

/-! ### §§ 42-651 to 42-654: building and site design -/

/-- § 42-651: "(1) A minimum of 50% of the ground floor façade ... along a primary street shall be
transparent ... (2) A minimum of 40% ... along a secondary street"; "(3) When a building has facades on
three or more [such] streets, the applicant may designate ... one secondary street frontage to be
exempted". Not for single-family. `exempt`: the frontage is the one designated; a primary frontage
cannot be. -/
def facadeOk (singleFamily primary exempt : Bool) (transparentPct : Nat) : Bool :=
  singleFamily || (!primary && exempt) || (if primary then 50 else 40) ≤ transparentPct

def exemptionAvailable (streetsWithFacades : Nat) : Bool := 3 ≤ streetsWithFacades

/-- § 42-652: "(a) ... at least one public entrance ... (b) No door ..., other than a door used only for
emergency access, shall swing into the minimum unobstructed sidewalk". -/
def entrancesOk (nonSingleFamily : Bool) (publicEntrances : Nat) (nonEmergencyDoorSwingsIn : Bool) :
    Bool :=
  (!nonSingleFamily || 1 ≤ publicEntrances) && !nonEmergencyDoorSwingsIn

/-- § 42-653(1): "The minimum distance between driveways ... shall be 300 feet where one or more lots
on the same street are under one ownership, legal interest, or common control". -/
def spacingApplies (lotsUnderCommonControl : Nat) : Bool := 1 ≤ lotsUnderCommonControl

/-- § 42-653(1)b. "A lot that has linear street frontage along three or more walkable places streets or
transit-oriented development streets may have one nonprimary street that is exempt for the driveway
standards of this section." `chosen`: this is the one street so treated. -/
def exemptStreet (wpOrTodStreets : Nat) (primary chosen : Bool) : Bool :=
  3 ≤ wpOrTodStreets && !primary && chosen

/-- § 42-653(1), with `exempt` the (1)b. exemption (`exemptStreet`). -/
def spacingOk (lotsUnderCommonControl gapFt : Nat) (exempt : Bool := false) : Bool :=
  exempt || !spacingApplies lotsUnderCommonControl || 300 ≤ gapFt

/-- § 42-653(2) "The maximum width of a driveway shall be 30 feet for a two-way driveway or 15 feet wide
for two one-way driveways." Not on the street (1)b. exempts (`exempt`). -/
def drivewayWidthOk (twoWay : Bool) (widthFt : Nat) (exempt : Bool := false) : Bool :=
  exempt || widthFt ≤ (if twoWay then 30 else 15)

/-- § 42-653(1)a. "When a lot has linear street frontage along more than one street, no new driveway
shall be permitted along a primary street. If two or more streets are designated as a primary ...
street, then the applicant may select one street where the driveway standards otherwise required by the
section may apply". `selected`: this primary street is the one selected. -/
def newPrimaryDrivewayOk (frontingStreets : Nat) (onPrimary : Bool) (primaryStreets : Nat)
    (selected : Bool) : Bool :=
  !onPrimary || frontingStreets ≤ 1 || (2 ≤ primaryStreets && selected)

/-- § 42-654(a) "two bicycle spaces ... for each 10,000 square feet of gross floor area up to 150,000
square feet of GFA"; (b) "One bicycle space ... for every 20 dwelling units". Two readings of the
fraction: whole blocks only, or each started block. -/
def bikeSpacesWhole (gfa : Nat) : Nat := 2 * (min gfa 150_000 / 10_000)
def bikeSpacesStarted (gfa : Nat) : Nat := 2 * ((min gfa 150_000 + 9_999) / 10_000)
def bikeSpacesApartments (units : Nat) : Nat := units / 20

/-- A third reading, by analogy to § 26-491(b) "If the bicycle space requirements of this article
result in a fractional requirement, the applicant ... shall provide bicycle spaces equal to the next
higher whole number": the requirement is proportional (0.0002 spaces a square foot; 1/20 a unit),
rounded up. -/
def bikeSpacesProportional (gfa : Nat) : Nat := (2 * min gfa 150_000 + 9_999) / 10_000
def bikeSpacesApartmentsUp (units : Nat) : Nat := (units + 19) / 20

/-! ## 3. Statements and proofs -/

/-- 100 homes: 1.8 acres of park, or $70,000 at the initial fee. -/
example : requiredMilliAcres 100 = 1_800 ∧ feeInLieu 100 initialFee = dollars 70_000 := by decide

/-- Inside the loop, 40 homes need 0.72 acre: above the one-half acre of § 42-252(f), below the one
acre of § 42-257, and (f) does not apply. -/
theorem thresholds_mismatch :
    requiredMilliAcres 40 = 720 ∧ fApplies true 40 = false ∧
    meetsMinimum true 40 720 true = false := by decide

/-- Exactly 28 to 55 homes fall between the thresholds inside the loop. -/
theorem mismatch_band (du : Nat) :
    (fApplies true du = false ∧ requiredMilliAcres du < minimumPark true) ↔ (28 ≤ du ∧ du ≤ 55) := by
  simp only [fApplies, requiredMilliAcres, smallThreshold, minimumPark]
  simp
  omega

/-- Outside the loop, 56 to 111 homes. -/
theorem mismatch_band_outside (du : Nat) :
    (fApplies false du = false ∧ requiredMilliAcres du < minimumPark false) ↔ (56 ≤ du ∧ du ≤ 111) := by
  simp only [fApplies, requiredMilliAcres, smallThreshold, minimumPark]
  simp
  omega

/-- The owner may always pay the fee, whatever the director decides. -/
theorem owner_may_always_pay (d : Bool) : feeAccepted d true = true := rfl

/-- Replacing 10 homes with 30 owes for 20. -/
example : netUnits 30 10 = 20 ∧ netUnits 5 10 = 0 := by decide

/-- Dedicating 1 of 1.8 acres for 100 homes leaves 4/9 of $70,000. -/
example : combinedFee 1_800 1_000 (dollars 70_000) = 31_111_11 ∧
    combinedFee 1_800 1_800 (dollars 70_000) = 0 ∧
    combinedFee 1_800 0 (dollars 70_000) = dollars 70_000 := by decide

/-- The combined fee never exceeds the full fee. -/
theorem combined_le_full (t d : Nat) (f : Cents) : combinedFee t d f ≤ f := by
  unfold combinedFee
  split
  · exact Nat.zero_le _
  · apply Nat.div_le_of_le_mul
    rw [Nat.mul_comm _ f]
    exact Nat.mul_le_mul_left _ (Nat.sub_le _ _)

/-- Items a and c together stop at 100 percent; b and d can take the total past it. -/
example : creditPct 80 0 80 0 = 100 ∧ creditPct 80 60 0 0 = 140 := by decide

/-- Past 100 percent the requirement is already zero: the extra credit changes nothing. -/
theorem excess_credit_has_no_effect (total pct : Nat) (h : 100 ≤ pct) :
    reducedRequirement total pct = 0 := by
  unfold reducedRequirement
  have : total ≤ total * pct / 100 := by
    rw [Nat.le_div_iff_mul_le (by decide)]
    exact Nat.mul_le_mul_left _ h
  omega

/-- At most five years to commit the funds. -/
theorem latest_deadline_five_years (n : Nat) : fundDeadlineYears n ≤ 5 := by
  unfold fundDeadlineYears; omega

/-- $1,000,000 of park work may carry $50,000 of indirect costs, not $50,001. -/
example : indirectOk (dollars 50_000) (dollars 1_000_000) = true ∧
    indirectOk (dollars 50_001) (dollars 1_000_000) = false := by decide

/-- A private roadway meeting both a thoroughfare and a collector counts as a thoroughfare, which
takes the development out of the division. -/
example : privateRoadwayAs true true = .majorThoroughfare ∧
    bufferingApplies [privateRoadwayAs true true] false = false := by decide

/-- Every high-rise is at least 65 feet to the top (the top is at or above the highest habitable and
garage floors). -/
theorem high_rise_is_tall (floor garage top : Nat) (h : floor ≤ top) (hg : garage ≤ top)
    (hr : highRise floor garage = true) : 65 ≤ top := by
  simp [highRise] at hr; omega

/-- The two measures cross: a 100-foot building whose highest floor is at 74 feet is a mid-rise; a
77-foot building with its floor at 76 is a high-rise, and on local streets the shorter building needs
the wider buffer. -/
theorem shorter_building_bigger_buffer :
    midRise 74 100 = true ∧ highRise 76 = true ∧
    bufferDepth [.local] 74 100 true = 15 ∧ bufferDepth [.local] 76 77 true = 40 := by decide

/-- A residential mid-rise on a collector, or an office mid-rise on a local street, needs no buffer. -/
theorem mid_rise_on_collector_no_buffer :
    bufferDepth [.collector] 60 70 true = 0 ∧ bufferDepth [.local] 60 70 false = 0 ∧
    bufferDepth [.local] 60 70 true = 15 := by decide

/-- A top habitable floor at 20 feet, but a parking garage floor at 90: a high-rise, 40 feet on local
streets. -/
example : highRise 20 90 = true ∧ bufferDepth [.local] 20 95 false 90 = 40 := by decide

/-- A high-rise on a collector and a local street: 30 feet. -/
example : bufferDepth [.collector, .local] 100 110 false = 30 := by decide

/-- Three of five abutting lots single-family, 60 percent of the line: buffer triggered; two of four:
not a majority. -/
example : bufferTriggered 5 3 100 60 = true ∧ bufferTriggered 4 2 100 100 = false := by decide

/-- 210 feet of line: ten trees. -/
example : landscapeOk 10 8 10 210 15 = true ∧ landscapeOk 10 8 9 210 15 = false := by decide

/-- No trees are needed over a utility easement; paving or air-conditioning units are never allowed. -/
example : landscapeOk 10 8 0 200 0 true = true ∧ landscapeOk 10 8 10 200 15 false true = false ∧
    landscapeOk 10 8 10 200 15 false false true = false := by decide

/-- 400 acres with 12 acres single-family meets item (4); 13 does not. -/
example : macEligible 2 false 400 10_000_000 12 2 true = true ∧
    macEligible 2 false 400 10_000_000 13 2 true = false := by decide

/-- Two 4 × 8 signs posted 30 days ahead suffice. -/
example : macNoticeOk 30 30 2 4 8 = true ∧ macNoticeOk 30 29 2 4 8 = false := by decide

/-- A permit for a building on a TOD street waits for the plan. -/
example : permitMayIssue (pedestrianRealmApplies true 1) false = false := by decide

/-- A modification needs one of the two conditions, no self-made hardship, and a better alternative. -/
example : modificationApproved false true false true = true ∧
    modificationApproved true true true true = false := by decide

/-- An uncurbed major thoroughfare of 100 feet on a TOD street is described by two rows, 20 and 10
feet. -/
theorem tod_rows_overlap :
    widthRows .tod ⟨false, true, 100, false⟩ = [20, 10] ∧
    widthRows .tod ⟨false, true, 80, true⟩ = [15] ∧
    widthRows .tod ⟨false, false, 60, true⟩ = [15] := by decide

/-- Every TOD street is described by at least one row. -/
theorem tod_rows_cover (s : PStreet) : widthRows .tod s ≠ [] := by
  cases s with
  | mk o m r c => cases m <;> cases c <;> simp [widthRows]

/-- A balcony at 8 feet is fine; a building at 9 feet is not. -/
example : clearanceOk true 8 false = true ∧ clearanceOk false 9 false = false := by decide

/-- 1,000 square feet of realm with 200 of driveway: up to 280 square feet of softscape. -/
example : softscapeOk false 280 1_000 200 = true ∧ softscapeOk false 281 1_000 200 = false := by decide

/-- A 48-inch see-through fence is fine; an opaque one is not. -/
example : fenceOk 48 false = true ∧ fenceOk 48 true = false ∧ fenceOk 49 false = false := by decide

/-- Cutback parking needs ten feet of realm behind the curb and the traffic engineer's approval. -/
example : autoUseAllowed (.cutback 10 true) = true ∧ autoUseAllowed (.cutback 9 true) = false ∧
    autoUseAllowed (.cutback 10 false) = false := by decide

/-- A drop-off inside the minimum realm width is prohibited, on either kind of street. -/
example : autoUseAllowed (.secondaryDropOff false false) = false ∧
    autoUseAllowed (.secondaryDropOff true true) = true ∧
    autoUseAllowed (.primaryDropOffApproved false) = false := by decide

/-- A primary façade at 45 percent fails; a secondary one passes. -/
example : facadeOk false true false 45 = false ∧ facadeOk false false false 45 = true := by decide

/-- A designation exempts a secondary frontage, never a primary one. -/
example : facadeOk false false true 0 = true ∧ facadeOk false true true 0 = false := by decide

/-- Any lot at all is under someone's ownership, so the spacing rule always applies. -/
theorem spacing_condition_always_met (n : Nat) (h : 0 < n) : spacingApplies n = true := by
  simp [spacingApplies]; omega

/-- Two driveways 200 feet apart fail. -/
example : spacingOk 1 200 = false ∧ spacingOk 1 300 = true := by decide

/-- A corner lot may not add a driveway on its primary street. -/
example : newPrimaryDrivewayOk 2 true 1 false = false ∧ newPrimaryDrivewayOk 1 true 1 false = true := by
  decide

/-- Two primary streets and one secondary: the selected primary street may have a driveway. -/
example : newPrimaryDrivewayOk 3 true 2 true = true ∧ newPrimaryDrivewayOk 3 true 2 false = false ∧
    newPrimaryDrivewayOk 2 true 1 true = false := by decide

/-- On a lot on three such streets, one non-primary street is free of the spacing and width limits. -/
example : spacingOk 1 200 (exemptStreet 3 false true) = true ∧
    drivewayWidthOk true 40 (exemptStreet 3 false true) = true ∧
    exemptStreet 2 false true = false ∧ exemptStreet 3 true true = false := by decide

/-- 9,000 square feet: no bicycle spaces, or two. 15,000: two or four. -/
theorem bike_fraction_two_readings :
    bikeSpacesWhole 9_000 = 0 ∧ bikeSpacesStarted 9_000 = 2 ∧
    bikeSpacesWhole 15_000 = 2 ∧ bikeSpacesStarted 15_000 = 4 := by decide

/-- The commercial requirement tops out at 30 spaces under either reading. -/
theorem bike_cap (g : Nat) : bikeSpacesWhole g ≤ 30 ∧ bikeSpacesStarted g ≤ 30 := by
  unfold bikeSpacesWhole bikeSpacesStarted
  have h1 : min g 150_000 ≤ 150_000 := Nat.min_le_right _ _
  constructor <;> omega

/-- A 45-unit apartment: two bicycle spaces counting whole twenties. -/
example : bikeSpacesApartments 45 = 2 := by decide

/-- By the § 26-491(b) analogy: 9,000 square feet, two spaces; 15,000, three; a 45-unit apartment,
three. -/
theorem bike_proportional_reading :
    bikeSpacesProportional 9_000 = 2 ∧ bikeSpacesProportional 15_000 = 3 ∧
    bikeSpacesProportional 150_000 = 30 ∧ bikeSpacesApartmentsUp 45 = 3 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def parkThresholds : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code §§ 42-252(f), 42-257(c)(1): may land under the one-acre (two-acre) minimum \
    be dedicated when the requirement is at least one-half acre (one acre), so that § 42-252(f) does \
    not apply?"
  assumed := "Not without the parks director's recommendation under § 42-257(c) (`thresholds_mismatch`)."

def heightBasis : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-272(a)(1)d.: is 'less than 65 feet in height' measured to the top of \
    the structure (as for a mid-rise) or to the highest floor (as for a high-rise)?"
  assumed := "To the top of the structure."

def bikeFraction : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-654(a): does a part of 10,000 square feet of gross floor area require \
    bicycle spaces?"
  assumed := "Three readings are modelled (`bike_fraction_two_readings`, \
    `bike_proportional_reading`); § 26-491(b), by analogy, favours the proportional one."

def treeExemption : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-272(a)(2)d.: does 'Compliance with this subsection is not required \
    where a utility easement runs along ... the shared property line' lift only the tree requirement, or \
    the whole landscape buffer?"
  assumed := "Only the trees of item d."

def cutbackApproval : OpenQuestion where
  sections := [(.LG, "212.002")]
  question := "Houston Code § 42-622(4): does 'approved by the traffic engineer' reach on-street cutback \
    parking, or only the on-street drop-off and loading area?"
  assumed := "Both need the approval."

def reapplicationYear : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 42-273(e)–(f): is an application filed on the first anniversary \
    of a refusal still barred by 'for one year', and when does the year from a 29 February \
    refusal end?"
  assumed := "Accepted from the anniversary, 28 February for a 29 February refusal \
    (`reapplicationAccepted`)."

theorem reapplicationYear_settled : Settled reapplicationYear := sorry
theorem treeExemption_settled : Settled treeExemption := sorry
theorem cutbackApproval_settled : Settled cutbackApproval := sorry
theorem parkThresholds_settled : Settled parkThresholds := sorry
theorem heightBasis_settled : Settled heightBasis := sorry
theorem bikeFraction_settled : Settled bikeFraction := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch42ParksBufferPedestrian
