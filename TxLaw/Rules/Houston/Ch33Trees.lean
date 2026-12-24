import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 33, Articles V–VI: trees, shrubs and screening fences

Written from the printed code (Supplement No. 92; Article V as enacted by
Ord. No. 03-159 and amended by Ord. Nos. 09-84 and 09-1266; Article VI as
amended by Ord. No. 2020-684). Written out:

* § 33-101: caliper and its measuring heights, "tree", the visibility
  triangle, the cost adjustment from January 2002;
* §§ 33-102 to 33-111: who is bound, designated trees, green-corridor
  petitions, removing a protected tree (inch-for-inch replacement or the fund,
  20 days' notice, 30 days or six months to plant, the storm and utility
  defenses), the dripline rule, the $500 penalty, the one-or-two-tree rule for
  new houses, meter screens;
* §§ 33-121 to 33-139: when Division 2 applies, the landscape plan and its
  20-day hold, planting credits and their caps, artificial lots, street trees
  (one per 30 feet, 20 feet apart), parking-lot trees (one per ten spaces) and
  shrubs (ten per street tree), buffers, planting distances, the two-year
  upkeep, conditional certificates, the 125% bond, variances and waivers;
* §§ 33-151 to 33-161: trees in the street, defenses, permission, the
  per-tree penalty, replacement, and the canopy along walkable-places and TOD
  streets.

Lengths are in feet, heights in inches, calipers in tenths of an inch, money
in cents, days numbered.

What the text leaves open, each stated as a theorem:

* **Caliper is measured at a height chosen by the caliper.** § 33-101 (and
  § 33-151) measures at 6, 12 or 54 inches according to the diameter being
  measured. A tapering trunk 4.2" at 6 inches and 3.9" at 12 inches fits no
  rule (`caliper_can_be_undefined`); with a tapering trunk at most one rule
  fits (`caliper_at_most_one`), but a trunk wider higher up can fit two
  (`caliper_can_be_two`). Nursery practice reads it as a cascade
  (measure at 6 inches; if over four, at 12; if over eight there, at 54),
  which always gives an answer (`caliper_cascade_defined`); the text does not
  say so.
* **Appeals go to a reserved section.** § 33-134 sends appeals "in the same
  manner as appeals from development plat disapprovals under section 42-87",
  and § 33-139(d) sends waiver appeals through § 33-134; § 42-87 lies in the
  reserved §§ 42-85—42-99 (`appeal_reference_is_reserved`).
* **Street-tree counts have no rounding rule.** § 33-126 sets T = X/30 per
  frontage; § 33-127 rounds parking trees "to the nearest whole number" but
  says nothing for street trees. A 45-foot frontage needs one tree or two
  (`street_tree_rounding_two_readings`), and the shrub count, ten per street
  tree, follows.
* **…and parking-lot rounding has no tie rule.** Fifteen spaces are 1.5
  trees: "the nearest whole number" is either (`parking_tie_two_readings`).
* **The cost adjustment reaches the parkway fee in one section of three.**
  § 33-105(b)(2) makes the per-inch fee for parkway and corridor trees subject
  to the cost adjustment ("any or all of which"); § 33-122(c)(2) attaches it
  after item b. (corridor trees) only, and § 33-160(a)(2) has none
  (`parkway_fee_three_sections`). Each section's fee is a separate line in the
  city fee schedule ("the fee stated for this provision"), so different
  amounts are not themselves a conflict; the question is only whether the
  adjustment, from January 2002, runs on top of a schedule amount.
* **Two years from which certificate?** § 33-138(a) requires upkeep for two
  years "from the issuance of the final certificate of occupancy";
  § 33-131(c)(1)'s defense begins two years after "the certificate of
  occupancy". Counted from a six-month conditional certificate, the defense
  opens while the duty runs (`defense_opens_before_duty_ends`).
* **"One year ... or between November 1st and April 1st, whichever period is
  less".** The next April 1 always comes within a year of the notice, so the
  year never governs (`april_first_always_sooner`).
* **§ 33-160 points to the wrong requirement.** It applies § 33-138 "to
  trees that are provided in order to satisfy a protected tree replacement
  requirement" – § 33-105's term – while § 33-160's own is a "tree
  replacement requirement" (`mitigation_reference_misses_160`).
* **A green-corridor petition along homes alone needs no signatures.** The
  three-quarters of front footage excludes single-family properties; where
  all abut homes, zero signatures meet it (`petition_vacuous_along_homes`);
  § 33-104(g) lets the council designate without a petition anyway.
* **What a variance reaches.** §§ 33-105(b) and 33-160(a) allow a variance in
  the paragraph on replacement; it is read as excusing replacement, not the
  20-day notice (`variance_leaves_notice`).
* **A big tree once the cap bites.** § 33-123(a)(1) credits a 4-inch tree as
  two, (5) caps that credit with the fund's at half the requirement; read as
  claimed tree by tree, one not claimed still counting once as planted
  (`big_trees_still_count_once`).

Not modelled: the street- and parking-lot tree lists; the appendices and
figures of Ord. No. 91-1701; Chapter 16 of the Infrastructure Design Manual
(a Bool: complied); "reasonable use", hardship and the public interest in
variances and waivers (Bool inputs); the director's judgment on permission
(§ 33-155). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch33Trees

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Property Code chapter 82 (condominiums, in § 33-101 "multifamily
residential"), § 82.003; Local Government Code § 54.001 (enforcement, the $500
of §§ 33-109 and 33-158) and § 212.002 (municipal rules for plats and
development, the frame of § 33-134's appeal). -/
def cites : List (Code × String) := [(.PR, "82.003"), (.LG, "54.001"), (.LG, "212.002")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["33-101", "33-102", "33-103", "33-104", "33-105", "33-106", "33-107", "33-109", "33-110",
   "33-111", "33-121", "33-122", "33-123", "33-124", "33-126", "33-127", "33-128", "33-129",
   "33-130", "33-131", "33-132", "33-133", "33-134", "33-135", "33-136", "33-138", "33-139",
   "33-151", "33-152", "33-153", "33-154", "33-155", "33-157", "33-158", "33-160", "33-161"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

set_option maxRecDepth 100000 in
/-- § 33-134 points to § 42-87, which the Code holds only as part of the
reserved block §§ 42-85—42-99. -/
theorem appeal_reference_is_reserved :
    TxLaw.Houston.Gen.c41.id = "42" ∧
    (TxLaw.Houston.Gen.c41.sections.any fun s => s.label == "42-87") = false ∧
    (TxLaw.Houston.Gen.c41.sections.any fun s => s.label == "42-85") = true := by
  decide

/-! ## § 33-101: definitions -/

/-- A trunk: its diameter (tenths of an inch) at a height (inches) above grade. -/
abbrev Trunk := Nat → Nat

/-- § 33-101 "Caliper means the minimum diameter of a tree as measured six
inches above the ambient grade for trees up to and including four inches in
diameter, 12 inches ... exceeding four inches but not exceeding eight inches
and 54 inches ... greater than eight inches." Each rule is consistent when
the diameter it measures falls in its own band. -/
def rule6 (d : Trunk) : Bool := d 6 ≤ 40
def rule12 (d : Trunk) : Bool := 40 < d 12 && d 12 ≤ 80
def rule54 (d : Trunk) : Bool := 80 < d 54

/-- The caliper, if exactly one rule is consistent; `none` if none is, or two
are. -/
def caliper (d : Trunk) : Option Nat :=
  if rule6 d && !rule12 d && !rule54 d then some (d 6)
  else if !rule6 d && rule12 d && !rule54 d then some (d 12)
  else if !rule6 d && !rule12 d && rule54 d then some (d 54)
  else none

/-- 4.2" at 6 inches, 3.9" at 12 and 54. -/
def taper : Trunk := fun h => if h ≤ 6 then 42 else 39

theorem caliper_can_be_undefined : caliper taper = none := by decide

/-- 4.0" at 6 inches, 5.0" above. -/
def flare : Trunk := fun h => if h ≤ 6 then 40 else 50

/-- The six-inch and twelve-inch rules both fit, with different answers. -/
theorem caliper_can_be_two : rule6 flare = true ∧ rule12 flare = true ∧ caliper flare = none := by
  decide

/-- The cascade reading: measure at 6 inches; over four inches there, measure
at 12; over eight there, at 54. **A choice:** not in the text. -/
def caliperCascade (d : Trunk) : Nat :=
  if d 6 ≤ 40 then d 6 else if d 12 ≤ 80 then d 12 else d 54

theorem caliper_cascade_defined : caliperCascade taper = 39 := by decide

/-- A trunk that does not widen upward fits at most one rule. -/
theorem caliper_at_most_one (d : Trunk) (h1 : d 12 ≤ d 6) (h2 : d 54 ≤ d 12) :
    ¬ (rule6 d = true ∧ rule12 d = true) ∧ ¬ (rule12 d = true ∧ rule54 d = true) ∧
    ¬ (rule6 d = true ∧ rule54 d = true) := by
  simp only [rule6, rule12, rule54, Bool.and_eq_true, decide_eq_true_eq]; omega

/-- § 33-101 "Tree means any ... tree which at the time of planting has a
caliper equal to or greater than 1 1/2 inches as measured six inches above the
root collar, which is not less than six feet in height as measured from the
root collar, and which meets the Standard for Nursery Stock Specifications as
established by the American Association of Nurserymen (1986 ed.)". -/
def plantableTree (caliperAt6 heightIn : Nat) (meetsNurseryStandard : Bool) : Bool :=
  15 ≤ caliperAt6 && 72 ≤ heightIn && meetsNurseryStandard

example : plantableTree 20 96 false = false ∧ plantableTree 15 72 true = true := by decide

/-- Street classes. -/
inductive Street where
  | majorThoroughfare | local_
  deriving DecidableEq, Repr

/-- § 33-101 "Visibility triangle": "45 feet ... of major thoroughfares, and
25 feet ... of local streets". -/
def triangleLeg : Street → Nat
  | .majorThoroughfare => 45
  | .local_ => 25

/-- § 33-101: the triangle "shall not contain any ... obstructions to the
vertical view between 30 inches and seven feet in height". An object spans
heights `lo` to `hi` inches. -/
def obstructsTriangle (lo hi : Nat) : Bool := decide (lo < 84) && decide (30 < hi)

/-- § 33-129(a)(1): in the triangle "trees shall be headed to a minimum height
of seven feet, and shrubs shall be maintained at a maximum height of 30 inches";
such plantings never obstruct. -/
theorem triangle_rules_agree (shrubHeight canopyBottom treeTop : Nat)
    (hs : shrubHeight ≤ 30) (hc : 84 ≤ canopyBottom) :
    obstructsTriangle 0 shrubHeight = false ∧ obstructsTriangle canopyBottom treeTop = false := by
  simp [obstructsTriangle]; omega

/-- § 33-101 "Cost adjustment ... (A/B-1) × Cost subject to adjustment",
"computed to the nearest cent"; `a`, `b` the CPI-U index for the third month
before payment and for January 2002 (any common scale). The adjusted cost.
**A choice:** half a cent rounds up. -/
def costAdjusted (cost : Cents) (a b : Nat) : Cents := cost + (2 * cost * (a - b) + b) / (2 * b)

/-- $500.00 (§ 33-123(a)(2)) with the index at 177.1 for January 2002 and 320.0
now: $903.44. -/
example : costAdjusted (dollars 500) 3200 1771 = 90344 := by decide

/-- Protected trees, § 33-101. -/
inductive Protected where
  /-- street-tree species, caliper 20" or more, in the building setback area along
  a local street or major thoroughfare (not a green corridor) -/
  | corridor
  | designated
  /-- street-tree species, caliper 15" or more, in a green corridor's setback -/
  | greenCorridor
  | parkway
  deriving DecidableEq, Repr

/-- § 33-101: "Corridor tree ... caliper of 20 inches or more"; "Green
corridor tree ... 15 inches or more"; "Parkway tree ... equal to or greater
than 1½ inches" (the printed page; the extracted text garbles the ½). -/
def protectedKind (streetList inSetback inGreenCorridor inParkway designated : Bool)
    (cal : Nat) : Option Protected :=
  if designated then some .designated
  else if streetList && inSetback && inGreenCorridor && 150 ≤ cal then some .greenCorridor
  else if streetList && inSetback && !inGreenCorridor && 200 ≤ cal then some .corridor
  else if streetList && inParkway && 15 ≤ cal then some .parkway
  else none

example : protectedKind true true false false false 199 = none := by decide
example : protectedKind true true true false false 150 = some .greenCorridor := by decide
example : protectedKind true false false true false 30 = some .parkway ∧
    protectedKind true false false true false 14 = none := by decide

/-! ## §§ 33-102 to 33-109: Division 1 -/

/-- § 33-102: the article binds everyone, the city included, "except that its
application shall not extend to real property owned or controlled by the State
of Texas or the United States". -/
def articleApplies (stateOrFederalProperty : Bool) : Bool := !stateOrFederalProperty

/-- § 33-103(c), (e): the historical commission answers "within 45 days", the
parks director "within 15 days"; a disapproved tree "may not be considered for
a period of three years". Days; years in months. -/
def reviewDays (historical : Bool) : Nat := if historical then 45 else 15
def mayReapplyTree (monthsSinceDisapproval : Nat) : Bool := 36 ≤ monthsSinceDisapproval

/-- A green-corridor petition, § 33-104. -/
structure Petition where
  lengthFt : Nat
  /-- front footage abutting the thoroughfare, single-family excluded -/
  eligibleFrontage : Nat
  signedFrontage : Nat
  /-- days from first to last signature -/
  signingDays : Nat
  /-- days from last signature to filing -/
  daysToFile : Nat
  deriving DecidableEq, Repr

/-- § 33-104(c), (e): "not less than one mile long"; signed by owners of "three
quarters of the front footage ..., single-family properties and their owners
excluded"; signatures "within a period of time not exceeding 90 days"; filed
"not later than the fifteenth day after the last date of any ... signature". -/
def petitionValid (p : Petition) : Bool :=
  decide (5280 ≤ p.lengthFt) && decide (3 * p.eligibleFrontage ≤ 4 * p.signedFrontage) &&
  decide (p.signingDays ≤ 90) && decide (p.daysToFile ≤ 15)

theorem petition_vacuous_along_homes : petitionValid ⟨5280, 0, 0, 0, 0⟩ = true := by decide

/-- § 33-104(f): a hearing "within 90 days following the date of its filing";
a disapproved corridor not again "for a period of three years". -/
def hearingTimely (filedDay hearingDay : Nat) : Bool := withinDaysStrict ⟨filedDay⟩ ⟨hearingDay⟩ 90

/-- § 33-104(b): a single-family property in a green corridor "shall not be
subject to any requirement created by the green corridor designation". -/
def corridorBinds (singleFamily : Bool) : Bool := !singleFamily

/-- A removal under § 33-105 or § 33-160. -/
structure Removal where
  removedInches : Nat
  plantedInches : Nat
  /-- inches paid for into the § 33-123(a)(2) fund -/
  paidInches : Nat
  /-- days from notice to removal (negative not allowed: notice first) -/
  noticeDaysBefore : Option Nat
  /-- days from removal to planting -/
  plantingDays : Nat
  assurance : Bool
  withinSixMonths : Bool
  /-- damage from "fire, wind storm, accident or other cause" (§ 33-105(d);
  § 33-160(c): "other natural cause", see `otherCauseNotNatural`) made it an
  immediate threat -/
  emergency : Bool
  /-- days from removal to the after-the-fact notice -/
  afterNoticeDays : Option Nat
  /-- removed by a utility or government, reasonably required -/
  publicUtility : Bool
  /-- the owner "caused the circumstances to be documented" -/
  documented : Bool
  /-- the threat's cause was not fire, wind storm, accident or a natural one -/
  otherCauseNotNatural : Bool
  /-- a variance (§§ 33-135 to 33-137) was granted dispensing with replacement -/
  replacementVariance : Bool
  /-- the planted trees are from the street tree list, in the area adjacent to
  the street (§ 33-160(a)(1)) -/
  plantedStreetListAdjacent : Bool
  deriving DecidableEq, Repr

/-- § 33-105(b): replacement "on the basis of one caliper inch of tree planted
for one caliper inch of tree removed", the fund, "or a combination"; planted
"within 30 days following the removal ... unless a documented assurance ... in
which case ... within six months". -/
def replacementMet (r : Removal) : Bool :=
  decide (r.removedInches ≤ r.plantedInches + r.paidInches) &&
  (r.plantedInches == 0 || decide (r.plantingDays ≤ 30) || (r.assurance && r.withinSixMonths))

/-- § 33-105(c): notice "at least 20 days prior to the removal". -/
def noticeMet (r : Removal) : Bool :=
  match r.noticeDaysBefore with
  | some d => 20 ≤ d
  | none => false

/-- § 33-105(d): affirmative defense: an immediate threat from "fire, wind
storm, accident or other cause", "provided that the owner of the tree caused the
circumstances to be documented and filed written notice of the removal ...
within ten days following the removal"; (e): a utility or government removal
"reasonably required". -/
def removalDefense (r : Removal) : Bool :=
  (r.emergency && r.documented &&
    match r.afterNoticeDays with | some d => d ≤ 10 | none => false) ||
  r.publicUtility

/-- § 33-160(c), (d): the same, but the other cause must be an "other natural
cause". -/
def removalDefense160 (r : Removal) : Bool :=
  removalDefense { r with emergency := r.emergency && !r.otherCauseNotNatural }

/-- § 33-105(a): the section reaches protected trees unless (1) the tree is on
"the site of a construction or enlargement of a building or parking lot such
that division 2 of this article is applicable" (a city street project brings in
Division 2 under § 33-121(a)(4) but is neither), or (2) the tree is not
designated and stands on single-family land. -/
def sec105Applies (division2 buildingOrParkingLot designated singleFamily : Bool) : Bool :=
  !(division2 && buildingOrParkingLot) && (designated || !singleFamily)

/-- A street reconstruction: Division 2 applies, and so does § 33-105. -/
example : sec105Applies true false false false = true ∧ sec105Applies true true false false = false := by
  decide

/-- An offense under § 33-105. § 33-105(b): "A variance may be requested".
**A choice:** a variance granted excuses the replacement it dispenses with, not
the notice of subsection (c). -/
def offense105 (applies : Bool) (r : Removal) : Bool :=
  applies && !((replacementMet r || r.replacementVariance) && noticeMet r) && !removalDefense r

/-- A 20-inch corridor tree removed after 19 days' notice, fully replaced:
an offense for the notice alone. -/
example : offense105 true
    ⟨200, 200, 0, some 19, 10, false, false, false, none, false, false, false, false, true⟩ = true := by
  decide
example : offense105 true
    ⟨200, 120, 80, some 20, 30, false, false, false, none, false, false, false, false, true⟩ = false := by
  decide
/-- Documented storm damage with notice on day 10 after removal is a defense;
day 11 is not, nor is day 5 with nothing documented. -/
example : offense105 true
    ⟨200, 0, 0, none, 0, false, false, true, some 10, false, true, false, false, true⟩ = false := by
  decide
example : offense105 true
    ⟨200, 0, 0, none, 0, false, false, true, some 11, false, true, false, false, true⟩ = true := by
  decide
example : offense105 true
    ⟨200, 0, 0, none, 0, false, false, true, some 5, false, false, false, false, true⟩ = true := by
  decide

/-- A variance from replacement answers the replacement, not late notice. -/
theorem variance_leaves_notice :
    offense105 true
      ⟨200, 0, 0, some 20, 0, false, false, false, none, false, false, false, true, true⟩ = false ∧
    offense105 true
      ⟨200, 0, 0, some 19, 0, false, false, false, none, false, false, false, true, true⟩ = true := by
  decide

/-- Which section a per-inch fee is paid under. -/
inductive FeeSection where
  | sec33_105 | sec33_122 | sec33_160
  deriving DecidableEq, Repr

/-- The per-inch fee for a parkway tree: § 33-105(b)(2) "any or all of which
shall be subject to a cost adjustment"; § 33-122(c)(2) places the adjustment in
item b. (corridor trees); § 33-160(a)(2) states none. `adj` the adjusted
amount of `fee`. The same scheduled amount is used for all three to show the
effect of the adjustment alone; the schedule may set them apart. -/
def parkwayFeePerInch (s : FeeSection) (fee adj : Cents) : Cents :=
  match s with
  | .sec33_105 => adj
  | .sec33_122 => fee
  | .sec33_160 => fee

theorem parkway_fee_three_sections :
    let fee := dollars 100
    let adj := costAdjusted fee 3200 1771
    parkwayFeePerInch .sec33_105 fee adj = 18069 ∧ parkwayFeePerInch .sec33_122 fee adj = 10000 ∧
    parkwayFeePerInch .sec33_160 fee adj = 10000 := by decide

/-- §§ 33-106, 33-157: the articles are cumulative; a tree protected under both
may be removed only if both are satisfied. -/
def cumulativeOk (articleV articleVI : Bool) : Bool := articleV && articleVI

/-- § 33-107: construction "within the dripline circle area of any protected
tree that is not to be removed" must follow Chapter 16 of the Infrastructure
Design Manual; "an emergency repair of utilities" is a defense. -/
def offense107 (inDripline idmComplied emergencyUtility : Bool) : Bool :=
  inDripline && !idmComplied && !emergencyUtility

/-- § 33-109: "a fine of up to $500.00" under § 1-6, each day a separate
offense. § 33-158: "each tree that is unlawfully removed shall constitute a
separate offense". Cents. § 33-109 is Common's `generalMaxFine`. -/
def maxFine158 (trees : Nat) : Cents := generalFineCap * trees

example : generalMaxFine 2 = dollars 1_000 := rfl
example : maxFine158 3 = dollars 1_500 := rfl

/-! ## § 33-110: new single-family houses -/

/-- How the § 33-110 requirement is met. Each option lists trees and where. -/
inductive HouseOption where
  /-- (4) under 5,000 sq ft: one tree, 1.5" or more; planted ones in the right-of-way -/
  | small (preserved inRow : Bool)
  /-- (5)a. two new 1.5" trees, at least one in the right-of-way -/
  | twoNew (inRow : Nat)
  /-- (5)b. one new 4" tree in the right-of-way (or on site with approval) -/
  | oneFourInch (inRowOrApproved : Bool)
  /-- (5)c. one preserved and one new, one of them in the right-of-way -/
  | preservedPlusNew (oneInRow : Bool)
  /-- (5)d. two preserved, both in the right-of-way or setback area -/
  | twoPreserved (bothInRowOrSetback : Bool)
  deriving DecidableEq, Repr

/-- § 33-110(a)(4), (5): "building sites less than 5,000 square feet" need one
tree; "5,000 square feet or greater", one of a.–d. `approvedElsewhere`: the
planning official let a new tree go elsewhere on the site. (a)(3): the trees
"must be of species listed on the street tree list or the parking lot tree
list" (`listedSpecies`). (b): the director may excuse them "and instead
authorize the property owner to purchase credits" where there is no room for
even one (`excusedCreditsBought`: excused, and the credits bought). -/
def houseOk (siteSqFt : Nat) (o : HouseOption) (approvedElsewhere listedSpecies excusedCreditsBought : Bool) :
    Bool :=
  excusedCreditsBought || (listedSpecies &&
    if siteSqFt < 5000 then
      match o with
      | .small preserved inRow => preserved || inRow || approvedElsewhere
      | _ => false
    else
      match o with
      | .small _ _ => false
      | .twoNew inRow => 1 ≤ inRow
      | .oneFourInch ok => ok
      | .preservedPlusNew ok => ok
      | .twoPreserved ok => ok)

theorem house_threshold :
    houseOk 4999 (.small false true) false true false = true ∧
    houseOk 5000 (.small false true) false true false = false ∧
    houseOk 5000 (.twoNew 1) false true false = true := by decide

/-- An unlisted species does not count; an excused owner with credits needs no tree. -/
example : houseOk 4000 (.small true false) false false false = false ∧
    houseOk 4000 (.small false false) false false true = true := by decide

/-! ## § 33-111: electric meters -/

/-- § 33-111: three or more clustered meters visible from the right-of-way need
an opaque screen, tall enough, with "at least three feet of front clearance
... and at least two feet of side clearance ..., or the minimum clearance ...
required by all utility companies". Inches. -/
def meterScreenOk (meters : Nat) (visible isOpaque tallEnough : Bool) (front side : Nat)
    (meetsUtilityMinimum : Bool) : Bool :=
  !(3 ≤ meters && visible) ||
  (isOpaque && tallEnough && ((decide (36 ≤ front) && decide (24 ≤ side)) || meetsUtilityMinimum))

example : meterScreenOk 2 true false false 0 0 false = true := by decide
example : meterScreenOk 3 true true true 36 23 false = false := by decide

/-! ## § 33-121: when Division 2 applies -/

/-- The triggers of § 33-121(a). -/
structure Project where
  newNonresidentialOrMultifamily : Bool
  /-- enlargement of the exterior dimensions of an existing building, square feet -/
  enlargementSqFt : Nat
  /-- the enlarged building is nonresidential or multifamily residential -/
  enlargedNonresidentialOrMultifamily : Bool
  newOrExpandedParkingLot : Bool
  /-- a city street project over the full pavement width; its length -/
  cityStreetLengthFt : Option Nat
  /-- (c)(1): reconstruction after 50% or less was destroyed, no more paving -/
  reconstructionExempt : Bool
  /-- (c)(2): a temporary classroom likely needed no more than five years -/
  temporaryClassroom : Bool
  deriving DecidableEq, Repr

/-- § 33-121(a), (c): "an enlargement exceeding 1,000 square feet in area of
the exterior dimensions of an existing nonresidential or multifamily residential
building"; a city project "at least 30 feet in length". -/
def division2Applies (p : Project) : Bool :=
  (p.newNonresidentialOrMultifamily ||
   (p.enlargedNonresidentialOrMultifamily && decide (1000 < p.enlargementSqFt)) ||
   p.newOrExpandedParkingLot ||
   match p.cityStreetLengthFt with | some l => 30 ≤ l | none => false) &&
  !p.reconstructionExempt && !p.temporaryClassroom

example : division2Applies ⟨false, 1000, true, false, none, false, false⟩ = false := by decide
example : division2Applies ⟨false, 1001, true, false, none, false, false⟩ = true := by decide
/-- A single-family house enlarged by 1,500 square feet. -/
example : division2Applies ⟨false, 1500, false, false, none, false, false⟩ = false := by decide

/-! ## § 33-122: the landscape plan -/

/-- § 33-122(f): "the protected tree may not be removed until the twentieth day
following the date of filing of the landscape plan". -/
def mayRemoveUnderPlan (filedDay day : Nat) : Bool := daysBefore 20 ⟨filedDay⟩ ⟨day⟩

/-- § 33-122(d): no replacement for trees that "must reasonably be removed" for
utilities, drives, streets, sidewalks, visibility, emergency utility repairs,
or that "are in poor condition". -/
def replacementExcused (reasonablyRequired poorCondition : Bool) : Bool :=
  reasonablyRequired || poorCondition

/-! ## § 33-123: credits -/

/-- A Division 2 planting plan against the total tree requirement. -/
structure Plan where
  /-- street and parking trees required (the total tree requirement) -/
  required : Nat
  /-- street trees required by § 33-126, per side or block face -/
  streetRequiredBySide : List Nat
  /-- street trees planted or preserved, per side, same order -/
  streetProvidedBySide : List Nat
  plantedRegular : Nat
  /-- (a)(1) trees of 4" or more, each credited as two -/
  plantedBig : Nat
  /-- (a)(2) trees paid for into the fund -/
  paidTrees : Nat
  /-- (a)(3) total caliper (tenths) of preserved on-site trees of 1.5" or more -/
  preservedTenths : Nat
  /-- (a)(4) preserved right-of-way street trees, per block face, same order as
  `streetRequiredBySide` -/
  preservedStreetBySide : List Nat
  deriving DecidableEq, Repr

/-- § 33-123(a)(1), (2), (5): the credit for big trees and the fund together.
(1): "two trees for each tree with a caliper of four inches or more"; (2): "The
maximum allowable credit under this option shall not exceed 30 percent"; (5):
"The combined credit under items (1) and (2) ... may not exceed 50 percent". The
limits cap the credit; exceeding one does not fail the plan. § 33-123(a): the
credits "may be claimed". **A choice:** both trees of (1) are credit under the
limit, and a 4-inch tree whose credit is not claimed counts once, as planted.
The result is the best number `k` of big trees to claim. -/
def bigAndPaidCredit (p : Plan) : Nat :=
  let paid := min p.paidTrees (3 * p.required / 10)
  ((List.range (p.plantedBig + 1)).map fun k =>
    (p.plantedBig - k) + min (2 * k + paid) (p.required / 2)).foldl max 0

/-- § 33-123(a)(4): "one street tree preserved for each street tree otherwise
required to be planted in the same blockface". -/
def preservedStreetCredit (p : Plan) : Nat :=
  (List.zipWith min p.preservedStreetBySide p.streetRequiredBySide).sum

/-- § 33-123(a): the credit. (3) "one tree ... for each 1 1/2 total caliper
inches". -/
def credited (p : Plan) : Nat :=
  p.plantedRegular + bigAndPaidCredit p + p.preservedTenths / 15 + preservedStreetCredit p

/-- The requirement met, and § 33-123(a)(6): street trees "never ... less than
50 percent of the number required in section 33-126 ... separately to each
side". -/
def planOk (p : Plan) : Bool :=
  decide (p.required ≤ credited p) &&
  (List.zip p.streetRequiredBySide p.streetProvidedBySide).all fun (r, g) => decide (r ≤ 2 * g)

/-- Ten trees required: three big trees and four paid count only seven (one
claimed as two and three paid make the five; two count once), so two regular
trees do not reach ten; three regular, one big (two credits), three paid and
three preserved caliper inches (two credits) do. -/
example : planOk ⟨10, [4], [2], 2, 3, 4, 0, [0]⟩ = false := by decide
example : planOk ⟨10, [4], [2], 3, 1, 3, 30, [0]⟩ = true := by decide
/-- Credit beyond a cap is ignored, not punished. -/
example : planOk ⟨10, [4], [4], 10, 3, 0, 0, [0]⟩ = true ∧
    planOk ⟨10, [4], [4], 10, 0, 4, 0, [0]⟩ = true := by decide
/-- Larger trees never lose the fund's credit: seven 4-inch trees and three paid
meet ten, as seven smaller trees and three paid do. -/
example : planOk ⟨10, [4], [4], 0, 7, 3, 0, [0]⟩ = true ∧
    planOk ⟨10, [4], [4], 7, 0, 3, 0, [0]⟩ = true := by decide
/-- Ten preserved street trees where the block face needs four give four. -/
example : planOk ⟨10, [4], [4], 0, 0, 0, 0, [10]⟩ = false := by decide

theorem big_trees_still_count_once : planOk ⟨10, [4], [4], 0, 10, 0, 0, [0]⟩ = true := by decide

/-- § 33-123(a)(2): the fund's planting cost, "$500.00 per fifteen-gallon
container-grown tree", cost-adjusted from January 2002. -/
def fundCostPerTree (a b : Nat) : Cents := costAdjusted (dollars 500) a b

/-! ## § 33-124: artificial lots -/

/-- § 33-124: if "the building site is over two acres", an artificial lot that
(1) "Wholly includes the area on which the construction work is to be done",
(2) "does not exceed 50 percent of the area of the building site" and (3)
"includes all proposed and existing buildings and structures, access drives,
appurtenant parking ..., and other areas functionally appurtenant". Square
feet. -/
def artificialLotOk (siteSqFt lotSqFt : Nat) (includesWork includesBuildingsAndAppurtenances : Bool) :
    Bool :=
  decide (87120 < siteSqFt) && decide (2 * lotSqFt ≤ siteSqFt) && includesWork &&
  includesBuildingsAndAppurtenances

example : artificialLotOk 130680 50000 true false = false ∧ artificialLotOk 130680 50000 true true = true := by
  decide

/-! ## § 33-126: street trees -/

/-- § 33-126(a): "T = (X/30), where X shall represent the length in linear feet
... along each side". No rounding is stated: three readings. -/
def streetTreesFloor (x : Nat) : Nat := x / 30
def streetTreesCeil (x : Nat) : Nat := (x + 29) / 30
def streetTreesNearest (x : Nat) : Nat := (x + 15) / 30

theorem street_tree_rounding_two_readings :
    streetTreesFloor 45 = 1 ∧ streetTreesCeil 45 = 2 ∧ streetTreesNearest 45 = 2 ∧
    streetTreesFloor 59 = 1 ∧ streetTreesNearest 59 = 2 := by decide

/-- § 33-126(c): "no street tree is planted closer than 20 feet to any other",
or 18 with the director's leave. The most trees that fit on `x` feet. -/
def fitAt (spacing x : Nat) : Nat := x / spacing + 1

/-- Even rounded up, the street-tree count always fits on the frontage at
20-foot spacing (absent existing trees). -/
theorem street_trees_fit (x : Nat) : streetTreesCeil x ≤ fitAt 20 x := by
  simp only [streetTreesCeil, fitAt]; omega

/-! ## § 33-127: parking lots -/

/-- § 33-127(a): "one tree for every ten parking spaces, rounding up or down in
the case of a fraction to the nearest whole number, but in no case less than
one tree". A half rounds down, or up. -/
def parkingTreesHalfDown (spaces : Nat) : Nat := max 1 ((spaces + 4) / 10)
def parkingTreesHalfUp (spaces : Nat) : Nat := max 1 ((spaces + 5) / 10)

theorem parking_tie_two_readings :
    parkingTreesHalfDown 15 = 1 ∧ parkingTreesHalfUp 15 = 2 ∧
    parkingTreesHalfDown 14 = 1 ∧ parkingTreesHalfUp 16 = 2 := by decide

/-- The readings differ only on a half: spaces ending in 5. -/
theorem parking_readings_differ_only_on_halves (s : Nat) (h : s % 10 ≠ 5) :
    parkingTreesHalfDown s = parkingTreesHalfUp s := by
  simp only [parkingTreesHalfDown, parkingTreesHalfUp]; omega

/-- § 33-127(a): "Not fewer than one-half ... shall be large parking lot trees";
"at least one parking lot or street tree within 120 feet of each parking space". -/
def parkingOk (trees large : Nat) (farthestSpaceFt : Nat) : Bool :=
  decide (trees ≤ 2 * large) && decide (farthestSpaceFt ≤ 120)

/-- § 33-127(b): "The number of shrubs ... shall be equal to the total number
of street trees required ... multiplied by ten"; "No less than 75 percent of
the shrubs required" along the street; kept between 18 and 36 inches. -/
def shrubsRequired (streetTrees : Nat) : Nat := 10 * streetTrees

def shrubsOk (streetTrees alongStreet total heightIn : Nat) : Bool :=
  decide (shrubsRequired streetTrees ≤ total) &&
  decide (3 * shrubsRequired streetTrees ≤ 4 * alongStreet) &&
  decide (18 ≤ heightIn) && decide (heightIn ≤ 36)

/-- The shrubs follow the frontage, not the lot: a ten-space lot on 300 feet
of frontage needs 100 shrubs (with ceiling rounding of street trees), one tree
for the lot. -/
example : shrubsRequired (streetTreesCeil 300) = 100 ∧ parkingTreesHalfDown 10 = 1 := by decide

/-- The 18–36 inch band and the 30-inch triangle limit overlap at 18–30, but
§ 33-127(b) excludes triangles from the screening anyway. -/
example : shrubsOk 1 10 10 30 = true := by decide

/-! ## § 33-128: buffers -/

inductive Buffer where
  /-- (1) "wood, concrete or masonry opaque screening fence with a minimum height
  of six feet along the entire property line" -/
  | fence (heightIn : Nat) (entireLine : Bool)
  /-- (2) "a minimum width of 15 feet of green space", a screen "of at least six
  feet in height ... within three annual growing seasons"; "No buildings,
  structures, storage of materials, or parking shall be permitted within the
  buffer area" (`areaClear`) -/
  | evergreen (widthFt : Nat) (heightAfterThreeSeasonsIn : Nat) (areaClear : Bool)
  deriving DecidableEq, Repr

/-- § 33-128: required next to existing single-family property. -/
def bufferOk (adjacentSingleFamily : Bool) : Buffer → Bool
  | .fence h e => !adjacentSingleFamily || (decide (72 ≤ h) && e)
  | .evergreen w h clear => !adjacentSingleFamily || (decide (15 ≤ w) && decide (72 ≤ h) && clear)

example : bufferOk true (.evergreen 15 72 false) = false ∧ bufferOk true (.evergreen 15 72 true) = true := by
  decide

/-! ## § 33-129: planting distances -/

/-- Where a tree goes, for § 33-129. Feet. -/
inductive Spot where
  /-- (a)(2) a curbed street: from the back of curb; city engineer's leave -/
  | curbed (fromCurb : Nat) (engineerReduced : Bool)
  /-- (a)(3) no curb: behind the ditch bank -/
  | ditched (behindDitch : Nat) (engineerReduced : Bool)
  /-- (b)(1)–(3), (5) an esplanade -/
  | esplanade (street : Street) (fromEnd fromOpening fromCurb spacing : Nat)
  /-- (c) in a parking lot: permeable radius, distance to curb or stop -/
  | parkingLot (permeableRadius fromCurb : Nat)
  deriving DecidableEq, Repr

/-- § 33-129: "at least three feet from the back of the ... curb"; "at least four
feet behind the roadside drainage ditch"; esplanade trees not closer to the end
"than 75 feet" (major) or "50 feet" (local), "not closer than 50 feet from any
mid-block opening", "not ... closer than five feet from the back of the curb",
"not ... spaced at intervals of less than 30 feet"; parking-lot trees in "a
permeable area which has a radius of not less than three feet", not "closer
than three feet from a curb or tire stop". -/
def spotOk : Spot → Bool
  | .curbed c r => decide (3 ≤ c) || r
  | .ditched d r => decide (4 ≤ d) || r
  | .esplanade s e o c sp =>
    decide ((match s with | .majorThoroughfare => 75 | .local_ => 50) ≤ e) &&
    decide (50 ≤ o) && decide (5 ≤ c) && decide (30 ≤ sp)
  | .parkingLot r c => decide (3 ≤ r) && decide (3 ≤ c)

/-- An esplanade street tree 25 feet from the next meets § 33-126(c)'s 20 feet
but not § 33-129(b)(5)'s 30; under § 1-2 the greater restriction controls. -/
example : spotOk (.esplanade .local_ 50 50 5 25) = false ∧ 20 ≤ 25 := by decide

/-! ## § 33-130: preservation -/

/-- § 33-130(a)(4): grade "within six feet of or within the dripline of any tree
to be preserved, whichever is greater, shall not be raised or lowered more
than three inches unless compensated for by welling or retaining". -/
def gradeOk (changeIn : Int) (compensated : Bool) : Bool :=
  decide (changeIn.natAbs ≤ 3) || compensated

/-- The protected radius, feet. -/
def gradeRadius (driplineFt : Nat) : Nat := max 6 driplineFt

/-! ## §§ 33-131, 33-132, 33-138: duty, installation, upkeep -/

/-- § 33-132(b): a conditional certificate "for six months" on documented
assurance; § 33-133(a): otherwise "a bond ... in the sum of one and one-quarter
times the proposed cost". Cents. -/
def bondOk (bond cost : Cents) : Bool := decide (5 * cost ≤ 4 * bond)

example : bondOk 125000 100000 = true ∧ bondOk 124999 100000 = false := by decide

/-- § 33-138(a): vegetation must "appear healthy for a minimum of two years from
the issuance of the final certificate of occupancy". § 1-2: "year" is a calendar
year (`plusYears`). -/
def upkeepDuty (finalCO day : Day) : Bool := decide (day.n ≤ (plusYears finalCO 2).n)

/-- § 33-131(c)(1): defense if "The person caused the tree or shrub to be planted
and maintained in accordance with this article, but the tree or shrub died more
than two years after the issuance of the certificate of occupancy", read as the
first (possibly conditional) certificate. Calendar years, as above. -/
def deathDefense (plantedAndMaintained : Bool) (firstCO deathDay : Day) : Bool :=
  plantedAndMaintained && decide ((plusYears firstCO 2).n < deathDay.n)

/-- A conditional certificate on 1 January 2027, the final on 1 July, a tree dead
on 1 March 2029: the defense is open, the duty still runs. -/
theorem defense_opens_before_duty_ends :
    deathDefense true (date 2027 1 1) (date 2029 3 1) = true ∧
    upkeepDuty (date 2027 7 1) (date 2029 3 1) = true := by decide

/-- Two calendar years over 29 February 2028 are 731 days: a death on the
anniversary is not "more than two years after". -/
example : deathDefense true (date 2027 3 1) (date 2029 3 1) = false ∧
    upkeepDuty (date 2027 3 1) (date 2029 3 1) = true := by decide

/-- Never maintained: no defense however late the tree dies. -/
example : deathDefense false (date 2027 1 1) (date 2030 1 1) = false := by decide

/-- § 33-138(b): replace "within one year from receipt of the written notice or
between November 1st and April 1st, whichever period is less". The next April 1
on or after the day the notice is received. -/
def nextApril1 (received : Day) : Day :=
  let y := received.ymd.1
  if received ≤ date y 4 1 then date y 4 1 else date (y + 1) 4 1

/-- The next April 1 is never later than a calendar year (§ 1-2) from receipt. -/
theorem april_first_always_sooner (received : Day) :
    nextApril1 received ≤ plusYears received 1 := by
  obtain ⟨v, nn, e⟩ := Date.ofDay_spec received
  obtain ⟨h1, h2, h3, h4⟩ := (Date.valid_iff _).mp v
  have va : ∀ y, (⟨y, 4, 1⟩ : Date).valid = true := fun y => by
    rw [Date.valid_iff]; have := daysInMonth_bounds y 4; dsimp only; omega
  have na : ∀ y, (⟨y, 4, 1⟩ : Date).numbered := fun _ => Or.inr (show 3 ≤ 4 by omega)
  have hp : plusYears received 1 = ((Date.ofDay received).plusMonths 12).toDay := rfl
  have vp : ((Date.ofDay received).plusMonths 12).valid = true := Date.plusMonths_valid 12 h3
  have year : ((Date.ofDay received).plusMonths 12).year = (Date.ofDay received).year + 1 := by
    simp only [Date.plusMonths, Date.monthIndex]; omega
  have month : ((Date.ofDay received).plusMonths 12).month = (Date.ofDay received).month := by
    simp only [Date.plusMonths, Date.monthIndex]; omega
  have day : 1 ≤ ((Date.ofDay received).plusMonths 12).day := ((Date.valid_iff _).mp vp).2.2.1
  have np : ((Date.ofDay received).plusMonths 12).numbered := Or.inl (by omega)
  show (if received ≤ date (Date.ofDay received).year 4 1
      then date (Date.ofDay received).year 4 1
      else date ((Date.ofDay received).year + 1) 4 1) ≤ plusYears received 1
  rw [hp]
  split
  · refine (Date.toDay_le_iff (va _) vp (na _) np).mpr ?_
    rw [Date.le_iff, year]; exact Or.inl (Nat.lt_succ_self _)
  · rename_i h
    have later : (Date.ofDay received).le ⟨(Date.ofDay received).year, 4, 1⟩ = false := by
      rw [← Bool.not_eq_true]
      intro c
      have c' := (Date.toDay_le_iff v (va _) nn (na _)).mpr c
      rw [e] at c'
      exact h c'
    rw [← Bool.not_eq_true, Date.le_iff] at later
    dsimp only at later
    refine (Date.toDay_le_iff (va _) vp (na _) np).mpr ?_
    rw [Date.le_iff, year, month]
    exact Or.inr ⟨rfl, show 4 < (Date.ofDay received).month ∨
      4 = (Date.ofDay received).month ∧ 1 ≤ ((Date.ofDay received).plusMonths 12).day by omega⟩

/- 29 February 2028 is before that April 1; 2 April 2027 waits 365 days, across it. -/
example : nextApril1 (date 2028 2 29) = date 2028 4 1 ∧
    nextApril1 (date 2027 4 2) = date 2028 4 1 := by decide

/-! ## §§ 33-134 to 33-139: appeals, variances, waivers -/

/-- § 33-135(b): the application goes to the traffic engineer "Within seven
days of the date the application is accepted". -/
def forwardedTimely (acceptedDay forwardedDay : Nat) : Bool := withinDaysStrict ⟨acceptedDay⟩ ⟨forwardedDay⟩ 7

/-- § 33-136: "by majority vote of those members present and voting, when ...
the first four ... conditions exist, and if applicable, the fifth". -/
def varianceGranted (yes voting : Nat) (c1 c2 c3 c4 : Bool) (historic c5 : Bool) : Bool :=
  decide (voting / 2 < yes) && c1 && c2 && c3 && c4 && (!historic || c5)

/-- § 33-139(c): notice of the waiver decision "No later than the thirtieth
calendar day following the filing"; (a): granted when requested if the area "is
too small to accommodate the required planting without damage to existing
utilities, curbs, sidewalks, roadways, street lights or drainage facilities" and
the requirements "may not be otherwise satisfied"; (b): also granted when all
four findings hold. -/
def waiverDecisionTimely (filedDay noticeDay : Nat) : Bool := withinDaysStrict ⟨filedDay⟩ ⟨noticeDay⟩ 30
def waiverGranted (areaTooSmall noOtherWay damage notContrary notDetrimental noViolation : Bool) : Bool :=
  (areaTooSmall && noOtherWay) || (damage && notContrary && notDetrimental && noViolation)

example : waiverGranted true true true false true true = true ∧
    waiverGranted true false true false true true = false := by decide

/-! ## Article VI: trees in the street -/

/-- § 33-151 "Tree means ... (1) Any tree of a size 20 caliper inches or more of
any species; or (2) Any tree of a size of 1 1/2 caliper inches or more of any
species included on the street tree list". -/
def streetArticleTree (cal : Nat) (onStreetList : Bool) : Bool :=
  decide (200 ≤ cal) || (onStreetList && decide (15 ≤ cal))

/-- § 33-152: "in substantial part within a street or pedestrian realm if
one-half or more of the area of the trunk ... is situated in" it. -/
def substantialPart (trunkAreaIn trunkArea : Nat) : Bool := decide (trunkArea ≤ 2 * trunkAreaIn)

/-- §§ 33-153, 33-154: the defenses to § 33-152. The emergency-repair and
house-mover defenses cover only a removal ("reasonably removed the tree",
§ 33-153(3); "removed a tree in order to move a house", § 33-154). `removal`:
the act charged is a removal, not construction within the dripline. -/
def defense152 (idmComplied directorPermission emergencyUtility licensedHouseMoverWithPermission
    removal : Bool) : Bool :=
  idmComplied || directorPermission || (removal && (emergencyUtility || licensedHouseMoverWithPermission))

/-- § 33-152: unlawful to remove such a tree, or to build within its dripline,
without a defense. -/
def offense152 (cal : Nat) (onList : Bool) (inAreaSqIn trunkSqIn : Nat) (removedOrDripline : Bool)
    (defenses : Bool) : Bool :=
  streetArticleTree cal onList && substantialPart inAreaSqIn trunkSqIn && removedOrDripline && !defenses

example : offense152 15 true 50 100 true false = true := by decide
example : offense152 15 true 49 100 true false = false := by decide
/-- An emergency repair defends removing the tree, not digging under it. -/
example : offense152 20 true 100 100 true (defense152 false false true false false) = true ∧
    offense152 20 true 100 100 true (defense152 false false true false true) = false := by decide

/-- § 33-155: "In the event that the director proposes to deny an application,
... the applicant is afforded the opportunity for an informal hearing ...
before the decision to deny ... is made final." -/
def denialFinal (hearingOffered : Bool) : Bool := hearingOffered

/-- § 33-160(a)(1): planted inches count only if "from the street tree list" and
"in the area adjacent to the street"; the fund and the planting times as in
§ 33-105. -/
def replacementMet160 (r : Removal) : Bool :=
  replacementMet (if r.plantedStreetListAdjacent then r else { r with plantedInches := 0 })

/-- § 33-160: "a tree that is situated in whole or in substantial part within a
street" (a § 33-151 tree; substantial part as in § 33-152) removed without the
replacement (or a variance from it, read as in `offense105`) and notice 20 days
before; defenses (c), (d). -/
def offense160 (cal : Nat) (onList : Bool) (inAreaSqIn trunkSqIn : Nat) (r : Removal) : Bool :=
  streetArticleTree cal onList && substantialPart inAreaSqIn trunkSqIn &&
  !((replacementMet160 r || r.replacementVariance) && noticeMet r) && !removalDefense160 r

/-- An unlisted 10-inch tree is not a tree of this article. -/
example : offense160 100 false 100 100
    ⟨100, 0, 0, none, 0, false, false, false, none, false, false, false, false, true⟩ = false := by decide
/-- Replacements off the street tree list do not count. -/
example : offense160 200 false 100 100
    ⟨200, 200, 0, some 20, 30, false, false, false, none, false, false, false, false, false⟩ = true := by
  decide
/-- A threat from a cause that is not natural (and no accident) excuses under
§ 33-105(d) but not under § 33-160(c). -/
example :
    let r : Removal := ⟨200, 0, 0, none, 0, false, false, true, some 5, false, true, true, false, true⟩
    offense105 true r = false ∧ offense160 200 true 100 100 r = true := by decide

/-- The requirement each section names. -/
inductive Requirement where
  | protectedTreeReplacement | treeReplacement
  deriving DecidableEq, Repr

/-- § 33-160(a): "the mitigation provisions of section 33-138 ... shall be
applicable to trees that are provided in order to satisfy a protected tree
replacement requirement"; the section's own is a "tree replacement
requirement". -/
def mitigationReaches : Requirement → Bool
  | .protectedTreeReplacement => true
  | .treeReplacement => false

def requirementOf160 : Requirement := .treeReplacement

theorem mitigation_reference_misses_160 : mitigationReaches requirementOf160 = false := rfl

/-- § 33-161: canopy of a tree "of a size 10 caliper inches or more" within the
right-of-way of a walkable places or TOD street, within ten feet of it (not a
major thoroughfare), or 25 feet (a major thoroughfare). `none`: in the
right-of-way. -/
def canopyProtected (cal : Nat) (major : Bool) (feetFromRow : Option Nat) : Bool :=
  decide (100 ≤ cal) &&
  match feetFromRow with
  | none => true
  | some d => decide (d ≤ if major then 25 else 10)

/-- § 33-161(b): not for an immediate hazard, authorized pruning, or a variance. -/
def offense161 (cal : Nat) (major : Bool) (feetFromRow : Option Nat)
    (hazard authorized variance : Bool) : Bool :=
  canopyProtected cal major feetFromRow && !hazard && !authorized && !variance

example : offense161 100 false (some 10) false false false = true := by decide
example : offense161 100 false (some 11) false false false = false := by decide
example : offense161 100 true (some 25) false false false = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def caliperHeight : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 33-101, 33-151: at what height is the caliper of a tree \
    measured when its diameter crosses four (or eight) inches between the candidate heights?"
  assumed := "Each rule is applied only where self-consistent; a tree fitting none, or two, \
    has no caliper (`caliper_can_be_undefined`, `caliper_can_be_two`). The nursery cascade \
    (`caliperCascade`) is the likely answer."

def streetTreeRounding : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 33-126(a): how is a fractional street-tree count T = X/30 \
    rounded, and how does § 33-127(a) round a half?"
  assumed := "Floor, ceiling and nearest modelled for § 33-126; half-down and half-up for \
    § 33-127."

def feeAdjustmentScope : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 33-105(b)(2), 33-122(c)(2), 33-160(a)(2): is the per-inch \
    parkway-tree fee cost-adjusted from January 2002 under all three, and is the adjustment \
    applied to a fee-schedule amount that is already current?"
  assumed := "Each section read on its words (`parkwayFeePerInch`)."

def whichCertificate : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 33-131(c)(1): do the two years run from the conditional or \
    the final certificate of occupancy?"
  assumed := "From the first certificate issued (`deathDefense`), which can open the \
    defense before § 33-138(a)'s duty ends."

def varianceScope : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 33-105(b), 33-160(a): can a variance excuse the 20-day notice \
    of removal, or only the replacement requirement?"
  assumed := "Only the replacement (`offense105`, `offense160`)."

def bigTreeCredit : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 33-123(a)(1), (5): does the 50 percent limit reach both trees \
    credited for a 4-inch tree, or only the extra one?"
  assumed := "Both, claimed tree by tree; a 4-inch tree not claimed counts once \
    (`bigAndPaidCredit`)."

theorem varianceScope_settled : Settled varianceScope := sorry
theorem bigTreeCredit_settled : Settled bigTreeCredit := sorry
theorem caliperHeight_settled : Settled caliperHeight := sorry
theorem streetTreeRounding_settled : Settled streetTreeRounding := sorry
theorem feeAdjustmentScope_settled : Settled feeAdjustmentScope := sorry
theorem whichCertificate_settled : Settled whichCertificate := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch33Trees
