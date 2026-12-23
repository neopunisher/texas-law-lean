import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41, Subchapter 41B (part 2): backfill, paving, Monuments, borings, damage, vegetation, variances, inspections, enforcement

Secs 20–31 of the *Rules ... for the Construction of Facilities within
Harris County and the Harris County Flood Control District Rights-of-Way*
(Order of 7-28-2020). Part 1 (`TxLaw.Harris.Rules.RoadsRightOfWay`) has
Secs 1–19; part 3 (`RoadsRightOfWay3`) has suspension, revocation, appeals,
contempt and the bonds. Each file stands alone. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`.

**Units.** Small lengths in *inches* (3 feet = `36`); distances along the
road in *feet*; areas in square feet; tree sizes in inches of caliper; speeds
in mph; periods in days or hours as named; dates as `yyyymmdd`; money in cents.

Findings stated as theorems:
* Sec 22 authorizes one median Monument per location only "in subdivisions
  platted and recorded after January 1, 2005"; it says nothing about older
  subdivisions, or one recorded on that day (`median_monuments_pre2005_silent`).
* Sec 25's 200-foot rule for trees and shrubs over 3 feet near traffic control
  devices swallows its 24-foot rule for those plantings; the 24-foot rule only
  bites on low plantings (`two_hundred_foot_rule_subsumes`).
* Sec 25 defines specimen trees as "12 inch caliper and larger", then directs
  that "Specimen trees smaller than 12 inches will be transplanted" — a class
  the definition leaves empty (`small_specimen_class_empty`).
* Sec 23 sends spill data to "HC or HCTRA" even for spills in HCFCD ROW
  (`hcfcd_spill_data_goes_elsewhere`).
* Secs 21 and 24 both impose a one-year period, one from passing the HC
  inspection and one from completing a repair; they need not end together
  (`one_year_periods_differ`).
* Sec 31 empowers the County Engineer and HCTRA Executive Director, but not
  the District Engineer, to seek enforcement, though violations on HCFCD ROW
  are enforced "on behalf of ... HCFCD" (`district_engineer_cannot_enforce`).
* Secs 22 and 25 give the same sight-distance envelopes at an esplanade nose,
  one for Monuments and one for plantings (`nose_rules_agree`).

The three nose envelopes ("35 feet from nose ... and a 10 foot clearance on
each side; or 50 feet ... nine foot ...; or 100 feet ... seven foot") are read
as alternatives: an object over 3 feet tall must meet at least one of them.
Figure 4, which would settle this, is a PDF not in the data. The sight
distance "350 to 400 feet ... 35 to 40 M.P.H." is read as 10 feet per mph
within that range. Both are named choices.

Not modelled: the Applicable Criteria, AASHTO, ANSI A-300 and TCEQ rules (they
are parameters or Booleans). This is a reading aid, not legal or engineering
advice.
-/

namespace TxLaw.Harris.Rules.RoadsRightOfWay2

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The three ROW owners. -/
inductive Owner where
  | hc | hctra | hcfcd
  deriving DecidableEq, Repr

/-- The officials the Rules name (Sec 5). -/
inductive Official where
  | countyEngineer | districtEngineer | hctraExecutiveDirector
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 20: excavation and backfill -/

/-- How an excavation was backfilled (Sec 20, HC). -/
structure Backfill where
  /-- Backfilled the same day before sunset ... -/
  sameDay : Bool
  /-- ... "unless given prior written approval from HC, HCTRA or HCFCD". -/
  priorWrittenApproval : Bool := false
  /-- Contaminated excavated material removed and disposed of lawfully. -/
  contaminatedRemoved : Bool
  /-- New material equivalent to the surrounding soil. -/
  equivalentMaterial : Bool
  /-- Compacted density, in any unit, and that of the undisturbed soil. -/
  density : Nat
  surroundingDensity : Nat
  /-- Largest lump, inches. -/
  largestLumpIn : Nat
  /-- Wood or other extraneous material present. -/
  extraneous : Bool
  /-- Thickest uncompacted layer, inches. -/
  maxLayerIn : Nat
  /-- Each layer compacted; dry material wetted uniformly. -/
  layersCompacted : Bool
  deriving DecidableEq, Repr

/-- Sec 20 (HC): same day unless approved; "properly backfilled" means
compacted density at least that of the surrounding soil; lumps no larger than
3 inches; layers not over 10 inches uncompacted, each compacted. Alternative
materials and methods the County Engineer or HCTRA Executive Director
specifies are outside this check. -/
def sec20_ok (b : Backfill) : Bool :=
  (b.sameDay || b.priorWrittenApproval) && b.contaminatedRemoved && b.equivalentMaterial &&
    b.surroundingDensity ≤ b.density && b.largestLumpIn ≤ 3 && !b.extraneous &&
    b.maxLayerIn ≤ 10 && b.layersCompacted

/-- Sec 20: backfill of a Permanent Utility "shall be completed to Applicable
Criteria", and HCFCD ROW follows the HCFCD Applicable Criteria. Whether the
criteria are met is an input. -/
def sec20_criteriaOk (o : Owner) (permanentUtility meetsCriteria : Bool) (b : Backfill) : Bool :=
  if o == .hcfcd || permanentUtility then meetsCriteria else sec20_ok b

/-! ### Sec 21: paving -/

/-- Sec 21 ¶1: when HC has notified non-compliance it may require tests; the
ROW User hires, at its expense, a laboratory accredited by A2LA, AASHTO or
another national body verifying ASTM E 329 compliance, and submits the results
before the final inspection. -/
def sec21_testingOk (testsRequired labAccredited resultsBeforeFinal : Bool) : Bool :=
  !testsRequired || (labAccredited && resultsBeforeFinal)

/-- Sec 21 ¶1: may HC require testing? Only after it notifies non-compliance. -/
def sec21_mayRequireTests (notifiedNonCompliance : Bool) : Bool := notifiedNonCompliance

/-- Sec 21 ¶2: the Applicant guarantees and maintains the Work "for one year
after passing of the HC inspection". Day of passing → last day of guarantee. -/
def sec21_guaranteeEnds (inspectionPassedDay : Nat) : Nat := inspectionPassedDay + 365

/-! ### Sec 22: Monuments -/

/-- The three nose envelopes of Secs 22 and 25: (feet back from the nose,
feet clearance on each side). -/
def noseEnvelopes : List (Nat × Nat) := [(35, 10), (50, 9), (100, 7)]

/-- Secs 22 ¶8, 25(HC) ¶2: an object over 3 feet (36 in) above top of curb
must sit in one of the envelopes. Read as alternatives (see module doc). -/
def noseOk (heightIn fromNoseFt clearanceFt : Nat) : Bool :=
  heightIn ≤ 36 || noseEnvelopes.any fun (d, c) => d ≤ fromNoseFt && c ≤ clearanceFt

/-- Secs 22 ¶8, 25(HC) ¶2: required sight distance from the nose, feet, for a
posted or actual speed in mph: 350 to 400 feet for 35 to 40 mph, read as 10 ft
per mph and clamped to that range (the text gives no figure outside it). -/
def requiredSightFt (mph : Nat) : Nat := max 350 (min 400 (10 * mph))

/-- A proposed Monument. -/
structure Monument where
  atEntrance : Bool
  withinOwnSubdivision : Bool
  /-- Boxed area of the name lettering and symbols, square feet. -/
  messageAreaSqFt : Nat
  /-- Height above top of curb, inches. -/
  heightIn : Nat
  inCornerCutBack : Bool
  inVisibilityTriangle : Bool
  interferesWithVisibility : Bool
  /-- Distance from the edge of the Monument to the inside edge of curb, inches. -/
  fromCurbIn : Nat
  fromNoseFt : Nat
  clearanceFt : Nat
  sightDistanceFt : Nat
  speedMph : Nat
  /-- Unshielded lights causing glare or impairing drivers. -/
  glaringLights : Bool
  /-- Message board or electronic display (Sec 5 "Monument": prohibited). -/
  electronic : Bool
  ownsFeeOrPermission : Bool
  onHcfcdRow : Bool
  deriving DecidableEq, Repr

/-- Sec 22: the size and placement rules for a Monument in HC ROW. -/
def sec22_ok (m : Monument) : Bool :=
  m.atEntrance && m.withinOwnSubdivision && m.messageAreaSqFt ≤ 75 && m.heightIn ≤ 144 &&
    !m.inCornerCutBack && !m.inVisibilityTriangle && !m.interferesWithVisibility &&
    72 ≤ m.fromCurbIn && noseOk m.heightIn m.fromNoseFt m.clearanceFt &&
    requiredSightFt m.speedMph ≤ m.sightDistanceFt &&
    !m.glaringLights && !m.electronic && m.ownsFeeOrPermission && !m.onHcfcdRow

/-- Sec 22 ¶2: "One Monument per allowed location is authorized within the
median in subdivisions platted and recorded after January 1, 2005." `none`
where the text says nothing. Dates `yyyymmdd`. -/
def medianMonumentsAuthorized (recordedOn : Nat) : Option Nat :=
  if 20050101 < recordedOn then some 1 else none

/-- Sec 22 ¶2: at most two fence or wall signs per entrance, and wall signs or
median signs but not both. -/
def sec22_signsOk (wallSigns medianSigns : Nat) : Bool :=
  wallSigns ≤ 2 && (wallSigns == 0 || medianSigns == 0)

/-- Sec 22 ¶7: medians of major thoroughfares only if the requestor dedicated
the ROW and built the road (and the Monument otherwise complies). -/
def sec22_thoroughfareOk (m : Monument) (dedicatedRow builtRoad : Bool) : Bool :=
  dedicatedRow && builtRoad && sec22_ok m

/-- Sec 22 ¶6: in a Master-Planned Community (1,000 acres or more, Sec 5) the
County Engineer may approve a variation "provided they do not exceed the
equivalent amount of signage". Signage as total message area, square feet. -/
def sec22_masterPlannedOk (acres proposedSignage standardSignage : Nat) (approved : Bool) : Bool :=
  1000 ≤ acres && proposedSignage ≤ standardSignage && approved

/-- Sec 22 ¶1: the County may remove a Monument "whether or not constructed or
maintained in conformance with these Rules". -/
def sec22_countyMayRemove (_conforming : Bool) : Bool := true

/-! ### Sec 23: soil borings and monitoring wells -/

/-- The timetable of Sec 23, in hours and days. -/
structure Wells where
  drawingsHaveLatLongAndMap : Bool
  /-- Location altered underground; then an amended map approved before installation. -/
  relocated : Bool
  amendedMapApproved : Bool
  flushMountedCollaredLocked : Bool
  wastesRemovedDaily : Bool
  spill : Bool
  spillNoticeHours : Nat
  /-- Days after finalization of the clean-up that data were provided. -/
  spillDataDays : Nat
  /-- Days after HC's written request that the wells were plugged (`none`: no request). -/
  pluggedAfterRequestDays : Option Nat
  /-- Days after plugging that documentation reached HC or HCTRA. -/
  plugDocsDays : Nat
  deriving DecidableEq, Repr

/-- Sec 23: lat/long and a site map; amended map approved before an altered
location; flush mount, concrete collar, locked; wastes removed each Work day;
spill notice within 24 hours; spill data within 10 days of finalization;
plugging within 30 days of a written request; plugging documents within 14
days. -/
def sec23_ok (w : Wells) : Bool :=
  w.drawingsHaveLatLongAndMap && (!w.relocated || w.amendedMapApproved) &&
    w.flushMountedCollaredLocked && w.wastesRemovedDaily &&
    (!w.spill || (w.spillNoticeHours ≤ 24 && w.spillDataDays ≤ 10)) &&
    (match w.pluggedAfterRequestDays with | none => true | some d => d ≤ 30) &&
    w.plugDocsDays ≤ 14

/-- Sec 23 ¶4: spill data go to "HC or HCTRA, as applicable". -/
def spillDataRecipient : Owner → Owner
  | .hctra => .hctra
  | _ => .hc

/-- Sec 23 ¶5: a well no longer actively sampled must be plugged and abandoned
under the TCEQ rules, request or not. -/
def sec23_mustPlug (activelySampled requested : Bool) : Bool := !activelySampled || requested

/-! ### Sec 24: damage -/

/-- Sec 24: restoration "within 30 days" and the repair "shall endure without
failure for one year from the completion date". Days. -/
def sec24_ok (damageDay restoredDay failedDay : Nat) (failed : Bool) : Bool :=
  restoredDay ≤ damageDay + 30 && (!failed || restoredDay + 365 < failedDay)

/-- Sec 24 ¶2: Work and repairs within the Certificate dates; HC may extend on
a substantiated written request when circumstances are beyond the Applicant's
control or conditions are unseasonable or unreasonable. -/
def sec24_mayExtend (substantiatedWrittenRequest beyondControlOrWeather : Bool) : Bool :=
  substantiatedWrittenRequest && beyondControlOrWeather

/-- Sec 24 ¶2: failure to repair "will be cause to notify the surety". -/
def sec24_notifySurety (failedToRepair : Bool) : Bool := failedToRepair

/-- Sec 24 ¶6: an excavation not backfilled the same day must be covered and
barricaded, fenced or lit as required until complete. -/
def sec24_overnightOk (backfilledSameDay coveredAndProtected : Bool) : Bool :=
  backfilledSameDay || coveredAndProtected

/-- Sec 24 ¶1, ¶3: who pays for repair — the owner or operator of the Facility,
and for HCTRA disruptions the ROW User owes all damages (lost revenue, data,
mitigation). Cents. -/
def sec24_hctraDamages (lostRevenue lostData mitigation : Nat) : Nat := lostRevenue + lostData + mitigation

/-! ### Sec 25: vegetation management -/

/-- A planting in HC ROW (Sec 25(HC)). Heights in inches at maturity;
distances in feet unless marked. -/
structure Planting where
  isTree : Bool
  matureHeightIn : Nat
  fromTrafficDeviceFt : Nat
  fromSchoolCrossingFt : Nat
  fromHydrantFt : Nat
  inVisibilityTriangle : Bool
  /-- Centreline of trunk to inside edge of curb, inches (along the esplanade). -/
  trunkFromCurbIn : Nat
  fromNoseFt : Nat
  clearanceFt : Nat
  deriving DecidableEq, Repr

/-- Sec 25(HC) ¶1: no tree or shrub over 3 feet at maturity within 200 feet of
a traffic signal pole or controller, regulatory or warning sign or other
traffic control device. -/
def rule200 (p : Planting) : Bool := p.matureHeightIn ≤ 36 || 200 < p.fromTrafficDeviceFt

/-- Sec 25(HC) ¶3: trees or bushes "should not be located within 24 feet" of
the same devices. -/
def rule24 (p : Planting) : Bool := 24 < p.fromTrafficDeviceFt

/-- Sec 25(HC) ¶3: nothing over 1½ feet within 150 feet of a school crossing. -/
def ruleSchool (p : Planting) : Bool := p.matureHeightIn ≤ 18 || 150 < p.fromSchoolCrossingFt

/-- Sec 25(HC): the planting rules together — the device rules, school
crossing, visibility triangle, the nose envelopes, trunk 6 feet from curb,
nothing within 10 feet of a fire hydrant. -/
def sec25_plantingOk (p : Planting) : Bool :=
  rule200 p && rule24 p && ruleSchool p && !p.inVisibilityTriangle &&
    noseOk p.matureHeightIn p.fromNoseFt p.clearanceFt &&
    (!p.isTree || 72 ≤ p.trunkFromCurbIn) && 10 ≤ p.fromHydrantFt

/-- Sec 25(HC) ¶6: branches trimmed to clear 24 inches from inside of curb up
to 15 feet above the curb. `lowestOverhangIn` is the height of the lowest
branch within that 24 inches (`none`: no branch there). -/
def sec25_trimOk (lowestOverhangIn : Option Nat) : Bool :=
  match lowestOverhangIn with
  | none => true
  | some h => 15 * 12 ≤ h

/-- Sec 25(HC): a specimen tree is "12 inch caliper and larger". -/
def specimen (caliperIn : Nat) : Bool := 12 ≤ caliperIn

/-- Sec 25(HC) ¶9: replacements for a tree of 12 inches or more are at least
3 inches caliper each and total its caliper. -/
def sec25_replacementOk (removedCaliperIn : Nat) (replacements : List Nat) : Bool :=
  !specimen removedCaliperIn ||
    (replacements.all (3 ≤ ·) && removedCaliperIn ≤ replacements.foldl (· + ·) 0)

/-- Sec 25(HC) ¶10: "Specimen trees smaller than 12 inches will be
transplanted": a specimen tree under 12 inches caliper. -/
def smallSpecimen (caliperIn : Nat) : Bool := specimen caliperIn && caliperIn < 12

/-- Sec 25(HC) ¶10: protective fencing for specimen trees near the Work: four
feet high, orange. Inches. -/
def sec25_fenceOk (heightIn : Nat) (orange : Bool) : Bool := 48 ≤ heightIn && orange

/-- Sec 25(HCFCD): "inch for inch" replacement, same or similar species. -/
def sec25_hcfcdReplacementOk (removedIn : Nat) (replacements : List Nat) : Bool :=
  removedIn ≤ replacements.foldl (· + ·) 0

/-- Sec 25(HCFCD): in pruning, "do not remove more than 1/4 of the tree's
canopy". Canopy in any unit. -/
def sec25_pruneOk (canopy removed : Nat) : Bool := 4 * removed ≤ canopy

/-- Sec 25 ¶1: Landscaping may be disturbed only with prior approval shown on
the Sec 7 drawings; damaged Landscaping replaced in equal amount, size and
quality; turf replaced where significant areas are bared. -/
def sec25_generalOk (disturbs priorApproval replacedEquivalent turfReplaced : Bool) : Bool :=
  !disturbs || (priorApproval && replacedEquivalent && turfReplaced)

/-! ### Sec 26: liability -/

/-- Sec 26: the Facility owner indemnifies, defends and holds harmless HC and
HCFCD against claims arising from activities of the owner, its agents,
employees or contractors performed on HC or HCFCD ROW, and against expenses
including reasonable attorney's fees. -/
def sec26_indemnified (byOwnerOrItsAgents onRow : Bool) : Bool := byOwnerOrItsAgents && onRow

/-- Sec 26: the amount the owner bears for a covered claim: the liability plus
expenses and reasonable attorney's fees (cents). -/
def sec26_amount (covered : Bool) (liability expenses fees : Nat) : Nat :=
  if covered then liability + expenses + fees else 0

/-! ### Sec 27: variances -/

/-- A variance request (Sec 27 ¶1). -/
structure VarianceRequest where
  inWriting : Bool
  namesProvisions : Bool
  statesNeed : Bool
  equivalentMeasuresOrGoodCause : Bool
  soundEngineering : Bool
  supplementalInfoProvided : Bool
  deriving DecidableEq, Repr

/-- Sec 27 ¶1: a complete request. -/
def sec27_complete (r : VarianceRequest) : Bool :=
  r.inWriting && r.namesProvisions && r.statesNeed && r.equivalentMeasuresOrGoodCause &&
    r.soundEngineering && r.supplementalInfoProvided

/-- Sec 27 ¶2: granted "through the execution of a written agreement signed by
the requesting party and the County Engineer". -/
def sec27_granted (r : VarianceRequest) (signedByParty signedByCountyEngineer : Bool) : Bool :=
  sec27_complete r && signedByParty && signedByCountyEngineer

/-- Sec 27 ¶2: a variance covers one instance or, as a blanket variance, all
work of a type by the requesting party. -/
inductive VarianceScope where
  | specific | blanket
  deriving DecidableEq, Repr

/-- Sec 27 ¶3: an appeal of a denial "must be filed no later than 30 days
after receipt of the determination". -/
def sec27_appealTimely (daysAfterReceipt : Nat) : Bool := daysAfterReceipt ≤ 30

/-! ### Secs 28–30: drawings, inspections, as-builts -/

/-- Sec 28: a deviation from the approved drawings must be submitted and
approved before the Work. -/
def sec28_ok (deviates submittedAndApprovedFirst : Bool) : Bool := !deviates || submittedAndApprovedFirst

/-- Sec 29 ¶1: the stages at which an inspection is required at a minimum. -/
inductive Stage where
  | beforeBedding | beforeBackfill | beforePaving | beforeTunnelingOrBoring
  | beforeDrainageInfrastructure | completion
  deriving DecidableEq, Repr

/-- Sec 29 ¶1: the minimum inspections (more at the owner's sole discretion). -/
def minimumInspections : List Stage :=
  [.beforeBedding, .beforeBackfill, .beforePaving, .beforeTunnelingOrBoring,
   .beforeDrainageInfrastructure, .completion]

/-- Sec 29 ¶2: who may order immediate cessation, and on what ground. The
County Engineer for a threat to the public (by suspending under Sec 32); the
County Engineer or designee and the HCTRA Executive Director where there is no
Certificate. -/
def sec29_mayOrderCessation (who : Official) (threat noCertificate : Bool) : Bool :=
  match who with
  | .countyEngineer => threat || noCertificate
  | .hctraExecutiveDirector => noCertificate
  | .districtEngineer => false

/-- Sec 29 ¶3: not notifying under Sec 15 is non-compliance with the
Certificate and Rules. -/
def sec29_nonCompliant (notifiedPerSec15 : Bool) : Bool := !notifiedPerSec15

/-- Sec 30: As-Built Drawings on completion, signed and sealed by a Texas
Professional Engineer or Registered Landscape Architect. -/
def sec30_ok (submitted sealed : Bool) : Bool := submitted && sealed

/-! ### Sec 31: enforcement -/

/-- The parameters Sec 31 leaves to other law: the Class C fine ceiling is in
Penal Code § 12.23; the civil penalty is not set in this text. Cents. -/
structure Penalties where
  /-- Penal Code § 12.23 fine ceiling for a Class C misdemeanor. -/
  classCMax : Nat
  /-- Civil penalty the County Attorney may seek (not stated in the Rules). -/
  civilPenaltyMax : Nat

/-- Sec 31: failing any provision is a violation and a Class C misdemeanor. -/
def sec31_misdemeanor (violated : Bool) : Bool := violated

/-- Sec 31: a fine within the Class C ceiling. -/
def sec31_fineOk (p : Penalties) (fine : Nat) : Bool := fine ≤ p.classCMax

/-- Sec 31: who may seek enforcement in the Justice of the Peace Court. -/
def sec31_mayProsecuteInJP : Official → Bool
  | .countyEngineer | .hctraExecutiveDirector => true
  | .districtEngineer => false

/-- Sec 31: only the County Engineer may refer violations to the County
Attorney for injunctive relief or a civil penalty. -/
def sec31_mayRefer : Official → Bool
  | .countyEngineer => true
  | _ => false

/-- Sec 31: entry is conditioned on compliance and accurate representation. -/
def sec31_entryAuthorized (complies representedAccurately : Bool) : Bool :=
  complies && representedAccurately

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(41, "Sec_20_Excavation_And_Backfill"), (41, "Sec_21_Paving"), (41, "Sec_22_Monuments"),
   (41, "Sec_23_Soil_Boring_And_Monitoring_Well_Requirements"),
   (41, "Sec_24_Damage_To_Harris_County_Or_HCFCD_Row"), (41, "Sec_25_Vegetation_Management"),
   (41, "Sec_26_Liability"), (41, "Sec_27_Variances"), (41, "Sec_28_Construction_Per_Drawings"),
   (41, "Sec_29_Inspections"), (41, "Sec_30_As-Built_Drawings"), (41, "Sec_31_Enforcement")]

#guard countyCitesExist countyCites

/-- The state section relied on: the Class C ceiling (Sec 31). -/
def cites : List (Code × String) := [(.PE, "12.23")]

#guard citesExist cites

/-! ### Backfill -/

/-- A 4-inch lump or an 11-inch lift fails, whatever else is right (Sec 20). -/
theorem lump_and_layer_limits (b : Backfill) (h : 3 < b.largestLumpIn ∨ 10 < b.maxLayerIn) :
    sec20_ok b = false := by
  simp only [sec20_ok, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-! ### Monuments and the nose -/

/-- Secs 22 and 25 use one rule at the nose: a Monument and a planting of the
same height and place pass or fail together (`noseOk` is shared). -/
theorem nose_rules_agree (m : Monument) (p : Planting) (h₁ : m.heightIn = p.matureHeightIn)
    (h₂ : m.fromNoseFt = p.fromNoseFt) (h₃ : m.clearanceFt = p.clearanceFt) :
    noseOk m.heightIn m.fromNoseFt m.clearanceFt = noseOk p.matureHeightIn p.fromNoseFt p.clearanceFt := by
  rw [h₁, h₂, h₃]

/-- Any object 3 feet tall or less passes the nose rule anywhere. -/
theorem short_objects_pass (h d c : Nat) (hh : h ≤ 36) : noseOk h d c = true := by
  simp [noseOk, hh]

/-- The envelopes trade distance for clearance: 40 ft back with 9 ft clearance
fails, 50 ft back passes; 100 ft back needs only 7 ft. -/
theorem envelope_edges :
    noseOk 48 40 9 = false ∧ noseOk 48 50 9 = true ∧ noseOk 48 100 7 = true ∧ noseOk 48 99 8 = false := by
  decide

/-- The sight distance ranges from 350 to 400 feet. -/
theorem sight_range (mph : Nat) : 350 ≤ requiredSightFt mph ∧ requiredSightFt mph ≤ 400 := by
  simp only [requiredSightFt]
  omega

example : requiredSightFt 35 = 350 ∧ requiredSightFt 38 = 380 ∧ requiredSightFt 40 = 400 := by decide

/-- **Sec 22 is silent on median Monuments in older subdivisions.** For a
subdivision recorded on or before January 1, 2005 the Rules authorize no
number; one recorded on January 2, 2005 gets one per location. -/
theorem median_monuments_pre2005_silent :
    medianMonumentsAuthorized 20050101 = none ∧ medianMonumentsAuthorized 19990615 = none ∧
      medianMonumentsAuthorized 20050102 = some 1 := by decide

/-- Wall signs and median signs never both (Sec 22 ¶2). -/
theorem not_both (w m : Nat) (hw : 0 < w) (hm : 0 < m) : sec22_signsOk w m = false := by
  simp only [sec22_signsOk, Bool.and_eq_false_iff, Bool.or_eq_false_iff, beq_eq_false_iff_ne]
  omega

/-- A 76 sq ft message area fails; Monuments on HCFCD ROW always fail (Sec 22). -/
theorem monument_area_and_hcfcd (m : Monument) (h : 75 < m.messageAreaSqFt ∨ m.onHcfcdRow = true) :
    sec22_ok m = false := by
  rcases h with h | h
  · simp only [sec22_ok, Bool.and_eq_false_iff, decide_eq_false_iff_not]
    omega
  · simp [sec22_ok, h]

/-- A Master-Planned Community needs 1,000 acres: 999 acres never qualifies. -/
example : sec22_masterPlannedOk 999 10 20 true = false := by decide

/-! ### Borings -/

/-- **HCFCD never receives spill data under Sec 23.** A spill in HCFCD ROW is
reported to HC. -/
theorem hcfcd_spill_data_goes_elsewhere : spillDataRecipient .hcfcd = .hc := rfl

/-- The Sec 23 deadlines at the edges. -/
def wellsCase (notice data plug docs : Nat) : Wells :=
  { drawingsHaveLatLongAndMap := true, relocated := false, amendedMapApproved := false,
    flushMountedCollaredLocked := true, wastesRemovedDaily := true, spill := true,
    spillNoticeHours := notice, spillDataDays := data, pluggedAfterRequestDays := some plug,
    plugDocsDays := docs }

theorem wells_edges :
    sec23_ok (wellsCase 24 10 30 14) = true ∧ sec23_ok (wellsCase 25 10 30 14) = false ∧
      sec23_ok (wellsCase 24 11 30 14) = false ∧ sec23_ok (wellsCase 24 10 31 14) = false ∧
      sec23_ok (wellsCase 24 10 30 15) = false := by decide

/-! ### Damage and the one-year periods -/

/-- **The two one-year periods start at different events.** Work passing HC
inspection on day 100 is guaranteed to day 465 (Sec 21); a repair finished on
day 150 must endure to day 515 (Sec 24). -/
theorem one_year_periods_differ : sec21_guaranteeEnds 100 = 465 ∧ 150 + 365 = 515 := by decide

/-- A restoration on day 30 after damage is on time; day 31 is late (Sec 24). -/
example : sec24_ok 0 30 0 false = true ∧ sec24_ok 0 31 0 false = false := by decide

/-- A repair failing within its year violates Sec 24. -/
example : sec24_ok 0 10 300 true = false ∧ sec24_ok 0 10 376 true = true := by decide

/-! ### Vegetation -/

/-- **The 200-foot rule swallows the 24-foot rule for tall plantings.** A tree
or shrub over 3 feet that meets the 200-foot rule meets the 24-foot rule. -/
theorem two_hundred_foot_rule_subsumes (p : Planting) (h : 36 < p.matureHeightIn)
    (h200 : rule200 p = true) : rule24 p = true := by
  simp [rule200, rule24] at h200 ⊢
  omega

/-- The 24-foot rule still bites on low plantings: a 2-foot shrub 20 feet from
a stop sign passes the 200-foot rule and fails the 24-foot rule. -/
def lowShrub : Planting :=
  { isTree := false, matureHeightIn := 24, fromTrafficDeviceFt := 20, fromSchoolCrossingFt := 1000,
    fromHydrantFt := 50, inVisibilityTriangle := false, trunkFromCurbIn := 100, fromNoseFt := 200,
    clearanceFt := 10 }

example : rule200 lowShrub = true ∧ rule24 lowShrub = false := by decide

/-- **"Specimen trees smaller than 12 inches" is an empty class** under the
Sec 25 definition of a specimen tree. -/
theorem small_specimen_class_empty (c : Nat) : smallSpecimen c = false := by
  simp only [smallSpecimen, specimen, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  omega

/-- A 12-inch tree replaced by four 3-inch trees passes; by two 5-inch trees
fails (10 < 12); by six 2-inch trees fails (each under 3 inches). -/
example : sec25_replacementOk 12 [3, 3, 3, 3] = true ∧ sec25_replacementOk 12 [5, 5] = false ∧
    sec25_replacementOk 12 [2, 2, 2, 2, 2, 2] = false := by decide

/-- Where the HC rule passes, the HCFCD inch-for-inch rule passes too. -/
theorem hc_replacement_meets_hcfcd (r : Nat) (l : List Nat) (hs : specimen r = true)
    (h : sec25_replacementOk r l = true) : sec25_hcfcdReplacementOk r l = true := by
  simp [sec25_replacementOk, hs] at h
  simp [sec25_hcfcdReplacementOk]
  exact h.2

/-- Pruning a quarter of the canopy is allowed; a third is not. -/
example : sec25_pruneOk 12 3 = true ∧ sec25_pruneOk 12 4 = false := by decide

/-- A branch at 14 ft 11 in over the curb strip fails; 15 ft passes. -/
example : sec25_trimOk (some 179) = false ∧ sec25_trimOk (some 180) = true := by decide

/-! ### Variances and enforcement -/

/-- Day 30 after receipt is the last day to appeal a variance denial. -/
example : sec27_appealTimely 30 = true ∧ sec27_appealTimely 31 = false := by decide

/-- No variance without the County Engineer's signature (Sec 27). -/
theorem variance_needs_county_engineer (r : VarianceRequest) (p : Bool) :
    sec27_granted r p false = false := by
  simp [sec27_granted]

/-- **The District Engineer cannot enforce.** Sec 31 names only the County
Engineer and HCTRA Executive Director for the Justice Court and only the
County Engineer for referral, though the Rules protect HCFCD ROW. -/
theorem district_engineer_cannot_enforce :
    sec31_mayProsecuteInJP .districtEngineer = false ∧ sec31_mayRefer .districtEngineer = false ∧
      sec29_mayOrderCessation .districtEngineer true true = false := by decide

/-- The HCTRA Executive Director may stop uncertified Work but not, under Sec
29, Work that is a threat but certified. -/
example : sec29_mayOrderCessation .hctraExecutiveDirector true false = false ∧
    sec29_mayOrderCessation .hctraExecutiveDirector false true = true := by decide

/-- Six minimum inspection points, all distinct (Sec 29). -/
theorem six_minimum_inspections : minimumInspections.length = 6 ∧ minimumInspections.Nodup := by
  decide

/-- Indemnity covers liability, expenses and fees together (Sec 26). -/
example : sec26_amount true 1_000_00 200_00 300_00 = 1_500_00 ∧ sec26_amount false 1 1 1 = 0 := by
  decide

/-- With the Class C ceiling as a parameter: a fine at the ceiling is allowed,
one cent over is not. -/
theorem fine_ceiling (p : Penalties) : sec31_fineOk p p.classCMax = true ∧
    sec31_fineOk p (p.classCMax + 1) = false := by
  simp [sec31_fineOk]

end TxLaw.Harris.Rules.RoadsRightOfWay2
