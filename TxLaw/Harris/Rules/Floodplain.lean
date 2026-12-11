import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 19: floodplain permits, elevations, substantial damage

The *Regulations of Harris County, Texas for Floodplain Management* as they
appear in the county code (orders through 8-29-2023). Written from the text in
`data/derived/harris/text.jsonl`, in three passes:

1. **Types** – flood zones, a site, and units.
2. **The text, clause by clause** – which permit class a site gets (§§ 2.38,
   4.05, 4.06, 4.07 opening words); the elevation rules of §§ 4.06 and 4.07;
   fill and mitigation (§ 4.07(b)9, (e)); the floodway, V Zone, critical
   facility, manufactured home park and subdivision rules; the foundation
   minimums of § 4.07(l); substantial improvement and substantial damage
   (§§ 2.45, 2.47, 5.01–5.03); returned checks and fees (§ 9.04).
3. **Statements and proofs**.

**Units.** Elevations and vertical distances are `Nat` in *hundredths of a
foot* (`50_00` is 50.00 ft). Every inch offset the text uses is a multiple of
6 inches, which is a whole number of hundredths: 6 in = `50`, 12 in = `100`,
24 in = `200`, 36 in = `300`. Elevations are taken as non-negative (a datum
below every site). Small dimensions of piles are in *eighths of an inch*;
areas in square feet; subdivision area in hundredths of an acre; money in
cents (`TxLaw.Rules.Cents`).

**Labels.** § 4.07 as published labels its later subsections (c)–(n) but not
the first two. Here the opening paragraph and the floodway sentence are
"(a)" and the numbered list 1–10 is "(b)"; that is a naming choice.

Findings stated as theorems: a site whose ground is exactly at the base flood
elevation fits neither permit class (`no_class_at_the_bfe`), while § 4.01
requires a permit for all development; § 5.01 says both that some houses are
"deemed" substantially damaged and that they "cannot be" (`sec501_conflict`);
the Zone A rule of § 4.07(b)1 and the general rule can each pass where the
other fails, and the text does not say which governs (`zoneA_rules_disagree`);
a 150 sq ft storage area falls between §§ 2.27 and 4.07(l)
(`storage_150_gap`). Cross-reference errors and other open points are named in
comments where they occur.

Not modelled: map changes and CLOMR/LOMR procedure (Part 3), vested rights
(§§ 4.09–4.10), inspections, suspension and revocation (Part 6), appeals and
variances (Part 7), enforcement (Part 8), and the performance standards that
are not quantities (anchoring, materials, "minimize flood damage"). Fee
amounts are set by Commissioners Court outside this text and are parameters.
This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.Floodplain

open TxLaw.Rules

/-! ## 1. Types -/

/-- FIRM zones, § 2.50. -/
inductive Zone where
  | A | AE | AH | AO | A99 | V | VE | shadedX | unshadedX
  deriving DecidableEq, Repr

/-- § 2.50: "Any A Zone" includes A, AE, AH, AO and A99. (§ 2.50 also says
"but not the floodway within these zones"; the floodway is a separate field
of `Site`.) -/
def Zone.isA : Zone → Bool
  | .A | .AE | .AH | .AO | .A99 => true
  | _ => false

/-- § 2.50: "Any V Zone" includes Zone V and Zone VE. -/
def Zone.isV : Zone → Bool
  | .V | .VE => true
  | _ => false

/-- Either X zone. -/
def Zone.isX : Zone → Bool
  | .shadedX | .unshadedX => true
  | _ => false

/-- What § 4.05(1) has the County Engineer determine about a site. -/
structure Site where
  /-- The FIRM zone the land is in. -/
  zone : Zone
  /-- The land is partly in some "A" Zone (§ 4.05(4): "in, or partially in"). -/
  partlyInA : Bool := false
  /-- The development is within the floodway. -/
  floodway : Bool := false
  /-- Ground elevation, taken as the lowest adjacent grade (§ 4.06(b)). -/
  ground : Nat
  /-- 1 percent or 100-year flood elevation (the base flood elevation). -/
  bfe : Nat
  /-- 0.2 percent or 500-year flood elevation. -/
  e500 : Nat
  /-- The County Engineer has topographic data for the ground (§ 4.06(b)).
  Without it, an "Unshaded X" site is presumed above the BFE. -/
  surveyed : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Which permit -/

/-- § 4.01: "All development within the unincorporated areas of Harris County
without first securing a permit is prohibited." -/
def permitRequired (development unincorporated : Bool) : Bool := development && unincorporated

/-- § 2.38: "A Class "I" Permit is issued for any development ... on a property
where the elevation of the ground is above the 1 percent or 100-year elevation." -/
def classI_238 (s : Site) : Bool := s.ground > s.bfe

/-- § 2.38: Class "II" where "the ground elevation is below the 1 percent or
100-year flood elevation or subject to flooding". "Subject to flooding as
determined by these Regulations" is read as the § 4.05(4) list. -/
def classII_238 (s : Site) : Bool :=
  s.ground < s.bfe || s.zone.isA || s.partlyInA || s.floodway || s.zone.isV

/-- § 4.05(2): "within any "X" Zone, above the base flood elevations" — a
Class "I" Permit may be issued. -/
def classI_405 (s : Site) : Bool := s.zone.isX && s.ground > s.bfe

/-- § 4.05(4), and the opening words of § 4.07: "in, or partially in, any "A"
Zone, below the 1 percent or 100-year flood elevation in any Zone, any
floodway, or any "V" Zone" — Class "II". -/
def classII (s : Site) : Bool :=
  s.zone.isA || s.partlyInA || s.ground < s.bfe || s.floodway || s.zone.isV

/-- § 4.06(a)–(b): Class "I" when the land is "entirely outside the mapped 1%
floodplain ... and above the base flood elevations". In "Unshaded X", the
County Engineer presumes the land is above the BFE "in the absence of evidence
to the contrary" (b)(1); in "Shaded X" the lowest adjacent grade "must be
determined" to be above it (b)(2). Survey data showing the ground at or below
the BFE is taken as the evidence to the contrary. -/
def classI_406 (s : Site) : Bool :=
  !s.partlyInA && !s.floodway &&
    match s.zone with
    | .unshadedX => !s.surveyed || s.ground > s.bfe
    | .shadedX => s.surveyed && s.ground > s.bfe
    | _ => false

/-! ### Elevations: § 4.06(d), Non-Conforming Subdivisions (Class I or II) -/

/-- § 4.06(d)(1), single family residence: the finished floor at least 12
inches above the highest adjacent natural grade measured 10 feet from the slab
**and** at least 12 inches above the crown of the adjacent street ("which ever
results in the highest elevation"). The sloping-lot exception to the crown
rule is a parameter. -/
def ncSingleFamily (gradeAt10ft crown floor : Nat) (slopingException : Bool := false) : Bool :=
  floor ≥ gradeAt10ft + 100 && (slopingException || floor ≥ crown + 100)

/-- § 4.06(d)(2), other structures: "a minimum of 6 inches of exposure to
adjacent grade and ... at least 12 inches above the crown of the adjacent street". -/
def ncOther (adjGrade crown slab : Nat) (slopingException : Bool := false) : Bool :=
  slab ≥ adjGrade + 50 && (slopingException || slab ≥ crown + 100)

/-- § 4.06(d)(3): ground "lower than the 0.2 percent or 500-year level but
higher than the 1 percent or 100-year level" — the lowest habitable floor "at
or above the 0.2 percent or 500-year level". Both bounds strict, as written. -/
def nc500 (s : Site) (floor : Nat) : Bool :=
  if s.bfe < s.ground && s.ground < s.e500 then floor ≥ s.e500 else true

/-! ### Elevations: § 4.07(b)1, new construction, Substantial Improvement and
Substantial Damage repair in Class "II" -/

/-- § 4.07(b)1, general rule: the top of the subfloor of the lowest habitable
floor "24 or more inches above the 0.2 percent or 500-year flood elevation or
12 inches above the level of the crown of the nearest public street, whichever
is higher" — i.e. both. -/
def b1General (e500 crown subfloorTop : Nat) : Bool :=
  subfloorTop ≥ e500 + 200 && subfloorTop ≥ crown + 100

/-- § 4.07(b)1, floodway: "the bottom of the lowest supporting member of the
structure shall be elevated 36 or more inches above" the 500-year elevation. -/
def b1Floodway (e500 memberBottom : Nat) : Bool := memberBottom ≥ e500 + 300

/-- § 4.07(b)1, "AO" Zone: the top of the slab of the lowest habitable floor
"36 or more inches above the depth number in feet specified on the FIRM".
**A choice:** the text gives no datum for the depth number; it is measured here
from the highest adjacent grade. -/
def b1AO (hag depthFt slabTop : Nat) : Bool := slabTop ≥ hag + depthFt * 100 + 300

/-- § 4.07(b)1, "A" Zone with no depth number: "at least six feet above highest
adjacent grade (natural ground)". -/
def b1ANoDepth (hag slabTop : Nat) : Bool := slabTop ≥ hag + 600

/-- § 4.07(b)6: mechanical and electrical equipment "at least 24 inches above"
the 500-year elevation. (b)8 uses the same height for tank and duct vents. -/
def b6Equipment (e500 equipment : Nat) : Bool := equipment ≥ e500 + 200

/-- § 4.07(b)7: basements only in nonresidential structures, not in a floodway
or "V" Zone. -/
def b7BasementAllowed (s : Site) (residential : Bool) : Bool :=
  !residential && !s.floodway && !s.zone.isV

/-- § 4.07(b)9: "No fill may be used to elevate structures in the 1 percent or
100-year floodplain", except "in coastal surge zones where floodplain fill
mitigation is not an issue". -/
def b9FillToElevateAllowed (in100yr coastalSurge : Bool) : Bool := !in100yr || coastalSurge

/-- § 4.07(b)10: a three second gust basic wind speed of 120 mph; § 4.07(n):
130 mph in "V" Zones. Miles per hour. -/
def windSpeedRequired (z : Zone) : Nat := if z.isV then 130 else 120

/-! ### Critical facilities, § 4.07(d) -/

/-- § 4.07(d): lowest floor "three feet or more above the 0.2 percent or
500-year elevation, or 24 inches above the crown of the adjacent road, which
ever results in a higher elevation". -/
def dCritical (e500 crown floor : Nat) : Bool := floor ≥ e500 + 300 && floor ≥ crown + 200

/-! ### Mitigation, § 4.07(e), and the floodway, § 4.07(a), (k), (l) -/

/-- The kinds of flood hazard § 4.07(e) distinguishes. -/
inductive Hazard where
  | riverine | coastal | combined
  deriving DecidableEq, Repr

/-- § 4.07(e): a reduction in 500-year floodplain storage or conveyance "must
be offset with a hydraulically equivalent (one-to-one) volume". Not in coastal
areas; in combined areas only "for the portion of fill placed below the
riverine flood hazard elevation". Cubic feet. -/
def eMitigationVolume (h : Hazard) (reduction fillBelowRiverine : Nat) : Nat :=
  match h with
  | .riverine => reduction
  | .coastal => 0
  | .combined => min reduction fillBelowRiverine

/-- § 4.07(a) and (l)(2)(b): no development in a floodway "which will result in
any increase in the base flood elevations". Rise in hundredths of a foot; the
resolution at which "any increase" is measured is a modelling choice. -/
def floodwayRiseOk (rise : Nat) : Bool := rise == 0

/-- § 4.07(l)(1) and (3): in the floodway the lowest supporting member, and the
entire structure exclusive of posts or pilings, 36 inches above the 500-year
elevation. -/
def lFloodwayElevation (e500 memberBottom : Nat) : Bool := memberBottom ≥ e500 + 300

/-- § 4.07(l)(3): minimum pile embedment "10 feet below the historical scour
depth" and, from the design requirements, 20 feet below natural grade "if the
computed allowable axial capacity ... is equal to or greater than the design
axial load". Depths below natural grade in hundredths of a foot. The text sets
no 20-foot minimum when capacity is short of the load. -/
def lEmbedment (scourDepth embedment : Nat) (capacityMeetsLoad : Bool) : Bool :=
  embedment ≥ scourDepth + 10_00 && (!capacityMeetsLoad || embedment ≥ 20_00)

/-- The scour depth the § 4.07(l) design requirements "assume": "as great as
10 feet below natural grade". -/
def assumedScour : Nat := 10_00

/-- Pile and pier types, § 4.07(l). Sizes in eighths of an inch. -/
inductive Foundation where
  /-- Pre-stressed concrete pile, side of the square. -/
  | concreteSquare (side : Nat)
  /-- Closed-end steel pipe pile: diameter, closure plate, wall thickness. -/
  | steelPipe (diameter plate wall : Nat)
  /-- Straight-sided drilled pier, diameter. -/
  | drilledPier (diameter : Nat)
  deriving DecidableEq, Repr

/-- § 4.07(l): 12 inch square concrete; 14 inch pipe with a 3/8 inch closure
plate and 1/4 inch wall; 18 inch drilled pier — all minimums. -/
def lFoundationSize : Foundation → Bool
  | .concreteSquare side => side ≥ 12 * 8
  | .steelPipe d plate wall => d ≥ 14 * 8 && plate ≥ 3 && wall ≥ 2
  | .drilledPier d => d ≥ 18 * 8

/-- § 4.07(l), drilled pier concrete: 28-day strength at least 3000 psi,
coarse aggregate at most 3/4 inch (eighths), slump at least seven inches. -/
def lConcrete (psi aggregateEighths slumpIn : Nat) : Bool :=
  psi ≥ 3000 && aggregateEighths ≤ 6 && slumpIn ≥ 7

/-- § 4.07(l): pilot holes for driven piles, "a maximum depth of 10 feet"
(hundredths of a foot), diameter not over the pile's. -/
def lPilotHole (depth holeDia pileDia : Nat) : Bool := depth ≤ 10_00 && holeDia ≤ pileDia

/-- § 4.07(l): below the BFE in the floodway, "a storage area less than 150
square feet may be allowed", walls perpendicular to flow "no greater than 12
feet wide". -/
def lStorageAllowed (sqft wallWidthFt : Nat) : Bool := sqft < 150 && wallWidthFt ≤ 12

/-- § 2.27: a habitable floor includes "storage areas greater than 150 square feet". -/
def habitableStorage (sqft : Nat) : Bool := sqft > 150

/-- § 4.04(5)(a): sealed Plans are not required for "residential accessory
buildings less than 150 square feet". -/
def sealedPlansRequired (accessory : Bool) (sqft : Nat) : Bool := !(accessory && sqft < 150)

/-! ### "V" Zones, § 4.07(n) -/

/-- § 4.07(n)(1): lowest horizontal structural member "36 inches above the 0.2
percent or 500-year flood elevation". -/
def nVElevation (e500 memberBottom : Nat) : Bool := memberBottom ≥ e500 + 300

/-- § 4.07(n)(5): a breakaway wall "shall have a design safe loading resistance
of not less than 10 and no more than 20 pounds per square foot"; over 20 "may
be permitted only if" an engineer or architect certifies. -/
def nBreakawayPermitted (psf : Nat) (certified : Bool) : Bool :=
  (10 ≤ psf && psf ≤ 20) || (psf > 20 && certified)

/-! ### Manufactured home parks and subdivisions, § 4.07(g), (i) -/

/-- § 4.07(g)1: the lowest floor of manufactured homes "above" the 500-year
elevation (strictly, unlike the "at or above" of § 4.06(d)(3)). -/
def g1MHFloor (e500 floor : Nat) : Bool := floor > e500

/-- The park situations § 4.07(g)4 distinguishes. -/
inductive Park where
  | new | expansion | existing
  deriving DecidableEq, Repr

/-- § 4.07(g)4, parenthetical: the anchoring paragraph applies in an expansion,
not in an existing park "except where the repair, reconstruction, or
improvement of the streets, utilities and pads equals or exceeds 50 percent of
the value" of them. **A choice:** a new park is taken to be covered; the
parenthetical does not mention one. Cents. -/
def g4AnchoringApplies (p : Park) (infraWork infraValue : Nat) : Bool :=
  match p with
  | .new | .expansion => true
  | .existing => infraValue ≤ 2 * infraWork

/-- § 4.07(i)(4): flood elevations for each lot when the plan "includes 50 or
more lots or is on an area larger than five acres". Area in hundredths of an acre. -/
def iLotElevationsRequired (lots areaHundredthsAcre : Nat) : Bool :=
  50 ≤ lots || areaHundredthsAcre > 5_00

/-! ### Substantial improvement and substantial damage -/

/-- § 2.45: cost of the improvement "equals or exceeds 50 percent of the value
of the structure" (HCAD market value, or a concurred appraisal). Cents. -/
def substantialImprovement (cost value : Nat) : Bool := value ≤ 2 * cost

/-- § 2.20: an "expansion of a structure" is an attached addition "which is not
a "substantial improvement"". -/
def expansionOfStructure (attachedAddition : Bool) (cost value : Nat) : Bool :=
  attachedAddition && !substantialImprovement cost value

/-- § 2.47: a structure in a Special Flood Hazard Area whose restoration cost
"would equal or exceed 50 percent of the market value of the structure before
the damage occurred". -/
def substantialDamage (inSFHA : Bool) (restoreCost marketValue : Nat) : Bool :=
  inSFHA && marketValue ≤ 2 * restoreCost

/-- § 5.01 ¶2: an insured structure whose payment for damage to the structure
"is over 95 percent of the value of the structure, ... shall be deemed
substantially damaged regardless of any other data submitted", except a
certified appraisal "showing that the structure is valued higher than the HCAD
taxable value". Note the measure: "HCAD taxable value" here and in § 5.03,
"market value" in §§ 2.45, 2.47 and § 5.01 ¶1. -/
def deemedSubstantiallyDamaged (insured : Bool) (payment value : Nat)
    (higherAppraisal : Bool) : Bool :=
  insured && 95 * value < 100 * payment && !higherAppraisal

/-- § 5.01 ¶3: a single family residence with flood damage whose finished floor
"is at or above the 1 percent or 100-year flood level, cannot be substantially
damaged, if they meet the minimum federal elevation requirement" — for flood
damage repairs only. -/
def cannotBeSubstantiallyDamaged (singleFamily floodRepairOnly : Bool) (floor bfe : Nat)
    (meetsFederalMinimum : Bool) : Bool :=
  singleFamily && floodRepairOnly && floor ≥ bfe && meetsFederalMinimum

/-- § 5.02: a substantially damaged structure that is repaired "must be brought
into compliance" and needs a permit first. -/
def mustComply (substantiallyDamaged repaired : Bool) : Bool := substantiallyDamaged && repaired

/-! ### Fees, § 9.04 -/

/-- § 9.04: "If the returned check is not resolved in 90 days, the permit(s)
shall become null and void." **A choice:** void from day 91; the text does not
say whether day 90 itself counts. -/
def permitVoidForReturnedCheck (checkReturned : Bool) (daysUnresolved : Nat) : Bool :=
  checkReturned && daysUnresolved > 90

/-- § 9.04: "Permit fees are not refundable." -/
def permitFeeRefund (_paid : Nat) : Nat := 0

/-- § 9.04: "Inspection fees are charged for each visit to the jobsite." The
rate is set by Commissioners Court. -/
def inspectionFees (visits : Nat) (perVisit : Nat) : Nat := visits * perVisit

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. § 2.43 (Structure) is cited because
§ 4.04 points to it; see `si_cross_reference`. -/
def countyCites : List (Nat × String) :=
  [(19, "Sec_2.20_Expansion"), (19, "Sec_2.27_Habitable_Floor"),
   (19, "Sec_2.38_Permits"), (19, "Sec_2.43_Structure"),
   (19, "Sec_2.45_Substantial_Improvement"), (19, "Sec_2.47_Substantial_Damage"),
   (19, "Sec_2.50_Zones"), (19, "Sec_4.01_Permits_Required"),
   (19, "Sec_4.04_Application_For_Permit"),
   (19, "Sec_4.05_Determination_Of_Permit_Eligibility"),
   (19, "Sec_4.06_Conditions_Of_A_Class_\"I\"_Permit"),
   (19, "Sec_4.07_Conditions_Of_A_Class_\"II\"_Permit"),
   (19, "Sec_5.01_Substantial_Damage_Determinations"),
   (19, "Sec_5.02_No_Repairs_To_A_Substantially_Damaged_Structure_Without_A_Permit"),
   (19, "Sec_5.03_-_Rebutting_The_Substantial_Damage_Finding"),
   (19, "Sec_9.04_Fees")]

#guard countyCitesExist countyCites

/-! ### Permit classes -/

/-- **No permit class at the base flood elevation.** Land in Shaded X whose
ground is exactly at the BFE is not "above" it (Class I, §§ 2.38, 4.05(2),
4.06) and not "below" it or in an A, V or floodway area (Class II, §§ 2.38,
4.05(4), 4.07). Yet § 4.01 prohibits all development without a permit. -/
theorem no_class_at_the_bfe :
    ∃ s : Site, permitRequired true true = true ∧ classI_238 s = false ∧
      classII_238 s = false ∧ classI_405 s = false ∧ classI_406 s = false ∧
      classII s = false :=
  ⟨{ zone := .shadedX, ground := 50_00, bfe := 50_00, e500 := 52_00 }, by decide⟩

/-- Off the BFE, every site gets at least one class under § 4.05 or § 2.38:
the gap is exactly the equality case. -/
theorem some_class_off_the_bfe (s : Site) (h : s.ground ≠ s.bfe) :
    classI_238 s = true ∨ classII s = true := by
  simp [classI_238, classII]
  omega

/-- **§ 4.05 alone lets both classes apply.** X-zone land partly in an A Zone,
ground above the BFE, meets § 4.05(2) and § 4.05(4). § 4.06 settles it: the
land must be "entirely outside" the floodplain. -/
theorem sec405_overlaps :
    ∃ s : Site, classI_405 s = true ∧ classII s = true ∧ classI_406 s = false :=
  ⟨{ zone := .unshadedX, partlyInA := true, ground := 51_00, bfe := 50_00, e500 := 52_00 },
   by decide⟩

/-- Under § 4.06 the two classes never meet when there is survey data. -/
theorem classI_406_excludes_classII (s : Site) (hs : s.surveyed = true)
    (h : classI_406 s = true) : classII s = false := by
  rcases s with ⟨z, pa, fw, g, b, e, sv⟩
  cases z <;> simp_all [classI_406, classII, Zone.isA, Zone.isV] <;> omega

/-- **The Unshaded X presumption reaches below the BFE.** With no survey, an
Unshaded X site gets Class I under § 4.06(b)(1) even if its ground is in fact
below the BFE, so § 4.05(4) would also call for Class II. Shaded X never does. -/
theorem unshaded_presumption :
    (∃ s : Site, classI_406 s = true ∧ classII s = true) ∧
    ∀ s : Site, s.zone = .shadedX → s.surveyed = false → classI_406 s = false := by
  refine ⟨⟨{ zone := .unshadedX, surveyed := false, ground := 49_00, bfe := 50_00, e500 := 52_00 }, by decide⟩, ?_⟩
  intro s hz hs
  simp [classI_406, hz, hs]

/-! ### Elevations -/

/-- A critical facility floor (§ 4.07(d)) always meets the general rule of
§ 4.07(b)1: three feet and 24 inches beat 24 and 12. -/
theorem critical_meets_general (e500 crown floor : Nat) (h : dCritical e500 crown floor = true) :
    b1General e500 crown floor = true := by
  simp [dCritical, b1General] at *
  omega

/-- The general Class II floor also meets the Non-Conforming Subdivision
500-year rule of § 4.06(d)(3), whatever the site. -/
theorem general_meets_nc500 (s : Site) (crown floor : Nat)
    (h : b1General s.e500 crown floor = true) : nc500 s floor = true := by
  simp [b1General, nc500] at *
  omega

/-- **Zone A, no depth number: two rules, neither implies the other.** § 4.07(b)1
gives the general rule (24 in over the 500-year, 12 in over the crown) and then,
"if the land is located in an "A" Zone and no depth number is specified", six
feet over the highest adjacent grade. The text does not say whether the second
replaces or adds to the first, and each can pass where the other fails. -/
theorem zoneA_rules_disagree :
    (∃ e500 crown hag floor : Nat, b1General e500 crown floor = true ∧ b1ANoDepth hag floor = false) ∧
    (∃ e500 crown hag floor : Nat, b1General e500 crown floor = false ∧ b1ANoDepth hag floor = true) :=
  ⟨⟨52_00, 48_00, 50_00, 54_00, by decide⟩, ⟨60_00, 48_00, 50_00, 56_00, by decide⟩⟩

/-- The floodway (§ 4.07(b)1, (l)) and V Zone (§ 4.07(n)) members are held to the
same height: 36 inches over the 500-year elevation. -/
theorem floodway_and_V_same_height (e500 m : Nat) :
    b1Floodway e500 m = lFloodwayElevation e500 m ∧ lFloodwayElevation e500 m = nVElevation e500 m :=
  ⟨rfl, rfl⟩

/-- A manufactured home floor exactly at the 500-year elevation meets § 4.06(d)(3)
("at or above") but not § 4.07(g)1 ("above"). -/
theorem mh_at_500_year (s : Site) (h₁ : s.bfe < s.ground) (h₂ : s.ground < s.e500) :
    nc500 s s.e500 = true ∧ g1MHFloor s.e500 s.e500 = false := by
  simp [nc500, g1MHFloor, h₁, h₂]

/-- V Zone wind design (130 mph) is never below the general 120 mph. -/
theorem wind_V_at_least_general (z : Zone) : 120 ≤ windSpeedRequired z := by
  cases z <;> decide

/-! ### Floodway foundations -/

/-- The § 4.07(l) scour assumption and the 10-foot rule give exactly the
20-foot minimum embedment: the two paragraphs agree. -/
theorem assumed_scour_gives_twenty_feet (e : Nat) (b : Bool) :
    lEmbedment assumedScour e b = true ↔ 20_00 ≤ e := by
  cases b <;> simp [lEmbedment, assumedScour] <;> omega

/-- When computed capacity falls short of the design load, the 20-foot minimum
lapses and only the scour rule remains: 15 feet with 4 feet of scour passes. -/
theorem embedment_gap : lEmbedment 4_00 15_00 false = true ∧ lEmbedment 4_00 15_00 true = false := by
  decide

/-- **150 square feet falls between two rules.** A 150 sq ft storage area is
not habitable (§ 2.27: "greater than 150") yet is not the floodway storage
§ 4.07(l) allows ("less than 150"); and a 150 sq ft accessory building needs
sealed Plans (§ 4.04). -/
theorem storage_150_gap :
    habitableStorage 150 = false ∧ lStorageAllowed 150 12 = false ∧
      sealedPlansRequired true 150 = true := by decide

/-- § 4.07(n): a breakaway wall under 10 psf is never permitted, certified or not. -/
theorem breakaway_below_ten (psf : Nat) (c : Bool) (h : psf < 10) :
    nBreakawayPermitted psf c = false := by
  cases c <;> simp [nBreakawayPermitted] <;> omega

/-! ### Mitigation -/

/-- § 4.07(e): combined coastal–riverine areas never owe more mitigation than
riverine areas, and coastal areas owe none. -/
theorem mitigation_order (r f : Nat) :
    eMitigationVolume .coastal r f ≤ eMitigationVolume .combined r f ∧
    eMitigationVolume .combined r f ≤ eMitigationVolume .riverine r f := by
  simp [eMitigationVolume]
  omega

/-! ### Substantial improvement and damage -/

/-- § 2.20 and § 2.45 split attached additions in two: each is an expansion or
a substantial improvement, never both. -/
theorem expansion_xor_si (cost value : Nat) :
    expansionOfStructure true cost value = !substantialImprovement cost value := rfl

/-- More cost never undoes a substantial improvement (§ 2.45). -/
theorem si_monotone (c₁ c₂ v : Nat) (h : c₁ ≤ c₂)
    (h₁ : substantialImprovement c₁ v = true) : substantialImprovement c₂ v = true := by
  simp only [substantialImprovement, decide_eq_true_eq] at h₁ ⊢
  omega

/-- The 95% rule of § 5.01 only ever catches structures the 50% test of § 2.47
would also catch, if the payment is taken as the restoration cost: what it adds
is that no other data can rebut it. -/
theorem deemed_implies_fifty_percent (p v : Nat) (a : Bool)
    (h : deemedSubstantiallyDamaged true p v a = true) : substantialDamage true p v = true := by
  simp only [deemedSubstantiallyDamaged, substantialDamage, Bool.true_and, Bool.and_eq_true,
    decide_eq_true_eq] at h ⊢
  omega

/-- **§ 5.01 contradicts itself.** An insured single family house, floor at the
BFE and meeting the federal minimum, paid 96% of its value for flood damage:
¶2 says it "shall be deemed substantially damaged regardless of any other
data"; ¶3 says it "cannot be substantially damaged". The text does not say
which yields. -/
theorem sec501_conflict :
    ∃ (p v : Nat) (floor bfe : Nat),
      deemedSubstantiallyDamaged true p v false = true ∧
      cannotBeSubstantiallyDamaged true true floor bfe true = true :=
  ⟨96_000_00, 100_000_00, 50_00, 50_00, by decide⟩

/-- § 4.07(g)4 uses the same 50% line for park infrastructure as § 2.45 uses
for a structure. -/
theorem park_threshold_is_si (w v : Nat) :
    g4AnchoringApplies .existing w v = substantialImprovement w v := rfl

/-! ### Subdivisions and fees -/

/-- § 4.07(i)(4) counts lots inclusively and acres exclusively: 49 lots on
exactly five acres need no per-lot elevations; one more lot, or 0.01 acre more,
does. -/
theorem lot_elevation_edges :
    iLotElevationsRequired 49 5_00 = false ∧ iLotElevationsRequired 50 5_00 = true ∧
      iLotElevationsRequired 49 5_01 = true := by decide

/-- § 9.04: a permit fee is never refunded, and inspection fees grow by one
rate per visit. -/
theorem fees (paid visits rate : Nat) :
    permitFeeRefund paid = 0 ∧ inspectionFees (visits + 1) rate = inspectionFees visits rate + rate := by
  simp [permitFeeRefund, inspectionFees, Nat.succ_mul]

/-- **§ 4.04 points to the wrong section.** It requires "the information in
Section 2.43 and Section 5.01" to decide whether work is a Substantial
Improvement; § 2.43 is the definition of "Structure", and the Substantial
Improvement data requirements are in § 2.45. Both are cited above, so the
check below confirms they are distinct provisions in the code. -/
theorem si_cross_reference :
    (19, "Sec_2.43_Structure") ∈ countyCites ∧
      (19, "Sec_2.45_Substantial_Improvement") ∈ countyCites := by decide

/-! ### Worked cases -/

-- Unshaded X, no survey: Class I under § 4.06.
example : classI_406 { zone := .unshadedX, surveyed := false, ground := 0, bfe := 30_00, e500 := 31_00 } = true := by decide
-- AE zone, ground 1 ft below the BFE: Class II.
example : classII { zone := .AE, ground := 29_00, bfe := 30_00, e500 := 31_00 } = true := by decide
-- 500-year at 31.00 ft, street crown at 30.50 ft: a subfloor at 33.00 ft passes, 32.99 fails.
example : b1General 31_00 30_50 33_00 = true ∧ b1General 31_00 30_50 32_99 = false := by decide
-- Crown at 32.50 ft governs instead: the floor must reach 33.50 ft.
example : b1General 31_00 32_50 33_00 = false ∧ b1General 31_00 32_50 33_50 = true := by decide
-- AO zone, depth 2 ft, grade 20.00 ft: slab at 25.00 ft (2 ft + 36 in).
example : b1AO 20_00 2 25_00 = true ∧ b1AO 20_00 2 24_99 = false := by decide
-- A $100,000 house: $50,000 of work is a substantial improvement, $49,999.99 is not.
example : substantialImprovement 50_000_00 100_000_00 = true ∧
    substantialImprovement 49_999_99 100_000_00 = false := by decide
-- Exactly 95% paid is not "over 95 percent".
example : deemedSubstantiallyDamaged true 95_000_00 100_000_00 false = false := by decide
-- A 14 in steel pipe pile with a 3/8 in plate and 1/4 in wall; a 16 in drilled pier fails.
example : lFoundationSize (.steelPipe 112 3 2) = true ∧ lFoundationSize (.drilledPier 128) = false := by
  decide
-- Returned check: still live on day 90, void on day 91.
example : permitVoidForReturnedCheck true 90 = false ∧ permitVoidForReturnedCheck true 91 = true := by
  decide

end TxLaw.Harris.Rules.Floodplain
