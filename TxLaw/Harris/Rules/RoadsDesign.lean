import TxLaw.Harris.Rules.Infrastructure

/-!
# Harris County Code ch. 42, Subchapter 42A: drainage policy, detention ownership, structures, testing, inspection, traffic, variances

The parts of the *Regulations of Harris County, Texas for the Approval and
Acceptance of Infrastructure* (Subchapter 42A) that `TxLaw.Harris.Rules.Infrastructure`
does not read: §§ 6.01, 6.04–6.06, 7.01, 8, 9.01–9.08, 10.01–10.02,
12.01–12.03, 13.03 and 14. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the facts each section asks about.
2. **The text, clause by clause** – drainage design events (§ 6.01); private and
   public detention facilities (§ 6.04); submerged storm sewers (§ 6.05); low
   impact development (§ 6.06); scope of the paving rules (§ 7.01); bridges and
   benchmarks (§ 8); materials testing (§§ 9.01–9.08); inspection and notice of
   start (§§ 10.01–10.02); street classes, left turn lanes and signs
   (§§ 12.01–12.03); entry for landscaping (§ 13.03); variances (§ 14).
3. **Statements and proofs**.

This file imports `TxLaw.Harris.Rules.Infrastructure` (a finished block for the
rest of Subchapter 42A) to reuse its street classes and to check the two blocks
against each other.

**Units.** Lengths in whole feet or inches as each definition says; areas in
square feet, square yards, or hundredths of an acre; volumes in cubic yards;
times in whole days or hours; strengths in psi.

Findings stated as theorems:
* § 8 puts the benchmark for a bridge "at the midway point on the downstream
  side of the bridge", then says "New benchmarks shall be located on top of the
  concrete over a BB inlet, or on the concrete at the nose of a median", then
  that a benchmark may be on any permanent structure or set as a monument
  (`bridge_benchmark_location_conflict`, `monument_location_conflict`).
* § 8 measures the bridge width without approach curbs as pavement plus 2 ft a
  side "plus the walk or walks", but with curbs only the curb-to-curb width; a
  curbed bridge gets wider walks (6 ft) than an uncurbed one (4 ft)
  (`sidewalk_wider_with_curbs`).
* § 6.05: to "reduce the possibility of mosquito breeding" each section must be
  "dry or hold a minimum of three inches of water"; read literally, 2 inches of
  standing water fails while 3 feet passes (`mosquito_minimum_reads_oddly`).
* § 6.05 starts the hydraulic gradient at the static lake level; § 6.02 starts
  it at the top of the outfall pipe (`starting_water_surface_differs`).
* § 9.06 two-by-two testing uses exactly the four cylinders it requires per
  125 cubic yards (`cylinders_match_tests`); § 9.06's last fallback asks for
  cores to be "re-taken" although no cores were taken under § 9.06.
* § 12.02 lists unsignalized intersections along "divided" and "undivided"
  thoroughfares and collectors as separate cases; together they cover every
  case, so the distinction never matters (`divided_distinction_idle`).
* § 12.02 asks that turn lanes be paved like the adjacent main lane, while
  Appendix F fixes 2 in HMAC on a 10 in base; § 7.02's standard flexible
  section has 1.5 in on 8 in (`turn_lane_asphalt_vs_standard`).
* § 14 grants variances to *any* provision only on the flood-insurance
  conditions of 44 C.F.R. § 60.6, including "minimum necessary considering the
  flood hazard"; a hardship that is only economic never suffices
  (`economic_hardship_alone_fails`); a left-turn-lane variance also needs a
  Traffic Impact Analysis under § 12.02 (`turn_lane_variance_needs_tia`).
* § 10.02 asks for written notice 24 hours ahead; Appendix D note 6 and
  Appendix F note 9 ask for 48 hours (`notice_24_vs_48`).

Wrong or doubtful cross-references, noted where they occur: § 9.07 sends the
reader to "Section 7.04(1)(K), above"; § 7.04 has no numbered (1) or lettered
(K) — its "Deficient Pavement Thickness" subsection is unnumbered. § 9.01
refers to "provisions referenced in Section 7.04" for testing; § 7.04 is about
Item 360 and coring only.

Not modelled: the engineering standards adopted by reference (HL-93/AASHTO LRFD,
Harris County Specification Items 400 and 420, ASTM methods, TMUTCD), whose
contents are not in the data; they appear as Boolean "conforms" facts. This
is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.RoadsDesign

open TxLaw TxLaw.Rules TxLaw.Harris.Rules
open TxLaw.Harris.Rules.Infrastructure (StreetClass ceilDiv flexibleStandard)

/-! ## 1. Types and § 6.01 -/

/-! ### § 6.01 Drainage policy -/

/-- § 6.01: "street drainage design at a 2-year event frequency". Years. -/
def streetDesignEventYears : Nat := 2

/-- § 6.01: structures are protected "at the 100-year design frequency", and
"in areas in or adjacent to mapped floodplains, structural protection is
provided for the 500-year design event, using those elevations derived from
the effective Flood Insurance Study". Years. -/
def structuralProtectionYears (inOrAdjacentToMappedFloodplain : Bool) : Nat :=
  if inOrAdjacentToMappedFloodplain then 500 else 100

/-- § 6.01: the criteria "specify minimum requirements"; they "may be modified
with prior consent of the Harris County Engineering Department provided that
the objective for the minimum drainage standards is maintained". -/
def minimumMayBeModified (priorConsent objectiveMaintained : Bool) : Bool :=
  priorConsent && objectiveMaintained

/-- § 6.01, "Relationship to the Platting Process": approval of storm drainage
systems, detention facilities and flood channel improvements "is a part of the
review process for planning and platting of new development". A plat review is
complete only with that drainage approval. -/
def platReviewComplete (otherReviewDone drainageApproved : Bool) : Bool :=
  otherReviewDone && drainageApproved

/-! ## 2. The text, clause by clause -/

/-! ### § 6.04 Ownership and easements -/

/-- Facts about a private detention facility, § 6.04 "Private Facilities". -/
structure PrivateDetention where
  /-- Pump discharge outfalls into a roadside ditch. -/
  pumpToRoadsideDitch : Bool := false
  /-- Pump specifications and a written operating plan are on the plan detail sheets. -/
  pumpPlanOnDetailSheets : Bool := false
  /-- Width of the maintenance work area around the detention area, feet,
  counting access easements, utility easements and parking lots only as the
  County Engineer determines. -/
  workAreaFt : Nat
  /-- A signed and notarized "Notice of Detention Requirements" is filed in the
  County Clerk's Real Property Records. -/
  noticeFiled : Bool
  /-- The notice names the party responsible for maintenance. -/
  noticeNamesMaintainer : Bool
  /-- Single-family residential lots served. -/
  singleFamilyLots : Nat := 0
  /-- The subdivision has private streets. -/
  privateStreets : Bool := false
  /-- The facility drains water from public streets. -/
  drainsPublicStreets : Bool := false
  /-- Maintained by a political subdivision of the state / governmental body
  (a MUD, HCFCD). -/
  publicMaintainer : Bool := false
  deriving Repr

/-- § 6.04: "Submission of pump system specifications and a written operating
plan ... is required when pump discharge outfalls into a roadside ditch." -/
def pumpPlanOk (d : PrivateDetention) : Bool := !d.pumpToRoadsideDitch || d.pumpPlanOnDetailSheets

/-- § 6.04: "A maintenance work area of 20 feet in width surrounding the extent
of the detention area shall be provided." -/
def privateWorkAreaOk (d : PrivateDetention) : Bool := d.workAreaFt ≥ 20

/-- § 6.04: "Any facility serving a single-family residential subdivision with
14 or more lots and private streets, shall have the detention facility
maintained by a political subdivision of the state." -/
def politicalSubdivisionRequired (d : PrivateDetention) : Bool :=
  d.singleFamilyLots ≥ 14 && d.privateStreets

/-- § 6.04: "Any detention facility draining water from public streets shall
be maintained by a governmental body such as a municipal utility district or
HCFCD." (Printed under "Public Facilities" but worded for "any" facility.) -/
def governmentalBodyRequired (d : PrivateDetention) : Bool := d.drainsPublicStreets

/-- All of § 6.04's requirements for a private facility. -/
def privateDetentionOk (d : PrivateDetention) : Bool :=
  pumpPlanOk d && privateWorkAreaOk d && d.noticeFiled && d.noticeNamesMaintainer &&
    (!(politicalSubdivisionRequired d || governmentalBodyRequired d) || d.publicMaintainer)

/-- § 6.04: once filed the notice "becomes a legal document attached to the
property in perpetuity"; only the Engineering Department's written notice to
the Clerk, when "the detention system is no longer required", unencumbers it. -/
def noticeEncumbers (filed releasedByCountyNotice : Bool) : Bool :=
  filed && !releasedByCountyNotice

/-- § 6.04 "Public Facilities": "A maintenance work area of 30 feet in width
surrounding the detention area must be provided. Up to 10 feet of public
right-of-way may be included." Feet. -/
def publicWorkAreaOk (ownLandFt rightOfWayFt : Nat) : Bool :=
  ownLandFt + min rightOfWayFt 10 ≥ 30

/-- § 6.04: "For wet bottom basins, the minimum wet surface area shall be one
acre unless it incorporates storm water quality features such as wetland
areas." Hundredths of an acre. -/
def wetSurfaceOk (hundredthsAcre : Nat) (waterQualityFeatures : Bool) : Bool :=
  waterQualityFeatures || hundredthsAcre ≥ 100

/-- § 6.04: HCFCD accepts public detention for maintenance "in cases where
public drainage is being provided and the facilities meet minimum requirements
for acceptance"; an easement is dedicated "by plat or by separate instrument". -/
def hcfcdAccepts (publicDrainage meetsMinimums easementDedicated : Bool) : Bool :=
  publicDrainage && meetsMinimums && easementDedicated

/-! ### § 6.05 Submerged storm sewers -/

/-- § 6.05: "storm sewer systems are not considered submerged where only the
outlet pipe from the last manhole entering a storm water quality/amenity lake
system is below static water surface". -/
def consideredSubmerged (pipesBelowStatic : Nat) (onlyLastOutlet : Bool) : Bool :=
  pipesBelowStatic > 0 && !(pipesBelowStatic == 1 && onlyLastOutlet)

/-- § 6.05: submerged storm sewers "should be avoided unless it is part of a
storm water quality feature/amenity lake system". -/
def submergedDiscouraged (partOfAmenityLake : Bool) : Bool := !partOfAmenityLake

/-- § 6.05: drain "any portion of the storm sewer within three days with the
longest allowable time being five days" (private), and "drain dry by gravity
within three days with the longest allowable time being five days" (public).
The hard limit is five days; three is the design target. -/
def drainTimeAllowed (days : Nat) : Bool := days ≤ 5
def drainTimeTarget (days : Nat) : Bool := days ≤ 3

/-- § 6.05: "sections of storm sewer are dry or hold a minimum of three inches
of water and are continuously connected to the lake feature". Inches. Read as
written. -/
def mosquitoSectionOk (waterIn : Nat) (connectedToLake : Bool) : Bool :=
  waterIn == 0 || (waterIn ≥ 3 && connectedToLake)

/-- Elements § 6.05 requires in the Interlocal Agreement (public streets). -/
structure Interlocal where
  formAcceptableToCountyAttorney : Bool
  wholeSystemInPublicDrainageEasement : Bool
  districtAcceptsSluiceGates : Bool
  districtSharesComplaintsAndRecords : Bool
  districtWillNotDamagePavementOrSewer : Bool
  deriving Repr

def Interlocal.ok (i : Interlocal) : Bool :=
  i.formAcceptableToCountyAttorney && i.wholeSystemInPublicDrainageEasement &&
    i.districtAcceptsSluiceGates && i.districtSharesComplaintsAndRecords &&
      i.districtWillNotDamagePavementOrSewer

/-- Rubber gasket class under ASTM C1619. -/
inductive GasketClass where
  | A | B | C | D | E
  deriving DecidableEq, Repr

/-- A submerged storm sewer system, § 6.05. -/
structure Submerged where
  publicStreets : Bool
  /-- Private: cofferdam locations, portable pumps, and a drain sequence. -/
  drainMethodsSpecified : Bool := false
  /-- Public: a sluice gate system draining the lake by gravity. -/
  sluiceGate : Bool := false
  /-- Public: an optional gate isolating the storm sewer from the lake. -/
  isolationGate : Bool := false
  /-- With an isolation gate: the upstream manhole has a sump deep enough to pump dry. -/
  upstreamSump : Bool := false
  interlocal : Option Interlocal := none
  drainDays : Nat
  /-- (inches of water held, connected to lake) for each section. -/
  sections : List (Nat × Bool)
  rcpC76ClassIII : Bool
  jointC443 : Bool
  gasket : GasketClass
  cementStabilizedSandEncasement : Bool
  inMajorThoroughfareRow : Bool
  deriving Repr

/-- § 6.05: everything the section requires of a submerged system. -/
def Submerged.ok (s : Submerged) : Bool :=
  (if s.publicStreets then
      s.sluiceGate && (!s.isolationGate || s.upstreamSump) &&
        (match s.interlocal with | some i => i.ok | none => false)
    else s.drainMethodsSpecified) &&
  drainTimeAllowed s.drainDays &&
  s.sections.all (fun (w, c) => mosquitoSectionOk w c) &&
  s.rcpC76ClassIII && s.jointC443 && (s.gasket == .A || s.gasket == .C) &&
  s.cementStabilizedSandEncasement &&
  -- "Submerged storm sewer systems are not allowed within the rights-of-way of major thoroughfares."
  !s.inMajorThoroughfareRow

/-- Starting water surface for the hydraulic gradient: § 6.02 G uses "the top
of the outfall pipe"; § 6.05 uses "the static lake level" for submerged
systems. Elevations in hundredths of a foot. -/
def startingWaterSurface (submerged : Bool) (topOfOutfall staticLake : Nat) : Nat :=
  if submerged then staticLake else topOfOutfall

/-! ### § 6.06 Low impact development -/

/-- § 6.06: an LID or GI technique "may be utilized" provided it conforms to
the Harris County LID & GI Design Criteria adopted by Commissioners' Court, and
"Prior to submitting plans for acceptance" it is reviewed in a pre-project
meeting. Days: meeting day and submittal day. -/
def lidMayBeUsed (conformsToDesignCriteria : Bool) (meetingDay : Option Nat) (submittalDay : Nat) : Bool :=
  conformsToDesignCriteria && (match meetingDay with | some m => m < submittalDay | none => false)

/-! ### § 7.01 Paving design requirements -/

/-- § 7.01: the paving requirements apply "to all pavement that is designed and
constructed under Harris County jurisdiction by the development community".
(§ 7.02 states its own scope as "pavement within the Harris County street
right-of-way".) -/
def pavingRulesApply (underCountyJurisdiction byDevelopmentCommunity : Bool) : Bool :=
  underCountyJurisdiction && byDevelopmentCommunity

/-! ### § 8 Structures and benchmarks -/

/-- § 8: "All bridges and box culverts to be designed to minimum HL-93 loading
or AASHTO "LRFD Bridge Design Specifications" as applicable". -/
def bridgeLoadingOk (hl93 lrfd : Bool) : Bool := hl93 || lrfd

/-- § 8 bridge width without curbs on the approach: "out to out distance of the
approach road pavement edges plus two feet each side, plus the walk or walks",
walks of "four-foot clear width". Feet. -/
def bridgeWidthUncurbed (approachFt walks : Nat) : Nat := approachFt + 2 * 2 + 4 * walks

/-- § 8 with curbs on the approach: face to face of curbs equals the curb-face
distance of the approach road; walks "six-foot clear-width". Feet. -/
def bridgeWidthCurbed (approachCurbToCurbFt : Nat) : Nat := approachCurbToCurbFt

/-- § 8: clear sidewalk width by approach type. Feet. -/
def sidewalkClearWidth (curbedApproach : Bool) : Nat := if curbedApproach then 6 else 4

/-- § 8: "Individual one way traffic bridges on median boulevards shall have
one walk on the outside ... and two way traffic bridges shall have a walk on
each side". -/
def walksRequired (oneWayOnMedianBoulevard : Bool) : Nat := if oneWayOnMedianBoulevard then 1 else 2

/-- § 8 materials: "reinforced concrete design unless specific application
require other materials and then only with prior approval"; railings
"galvanized or stainless steel on reinforced concrete parapet walls". -/
inductive Railing where
  | galvanized | stainless | other
  deriving DecidableEq, Repr

def bridgeMaterialsOk (reinforcedConcrete priorApprovalForOther : Bool) (r : Railing)
    (onConcreteParapet : Bool) : Bool :=
  (reinforcedConcrete || priorApprovalForOther) && r != .other && onConcreteParapet

/-- § 8: "Where culverts are used as a bridge, the headwall shall be of a
sufficient height to allow construction of the guardrail and sidewalk at the
elevation of the roadway." Elevations in hundredths of a foot. -/
def culvertHeadwallOk (headwallTop roadway : Nat) : Bool := headwallTop ≥ roadway

/-- One mile in feet. -/
def mileFt : Nat := 5280

/-- § 8: a new permanent benchmark is required for "All new or substantially
repaired bridges that are designed for public vehicular traffic". -/
def bridgeBenchmarkRequired (newOrSubstantiallyRepaired publicVehicular : Bool) : Bool :=
  newOrSubstantiallyRepaired && publicVehicular

/-- § 8: and for "New residential subdivisions" except (1) "Where the entire
subdivision is located further than one mile outside of the current Flood
Insurance Rate Map 1% (100-year) floodplain boundary", (2) "Where the
subdivision is located within one mile of an existing Harris County reference
mark and that mark has been recovered within the past 365 days". Distances in
feet (`nearestToFloodplainFt` is from the subdivision's closest point, 0 if
inside); `mark` is (distance ft, days since recovery). -/
def subdivisionBenchmarkRequired (nearestToFloodplainFt : Nat) (mark : Option (Nat × Nat)) : Bool :=
  let farFromFloodplain := nearestToFloodplainFt > mileFt
  let recentMark := match mark with
    | some (d, days) => d ≤ mileFt && days ≤ 365
    | none => false
  !farFromFloodplain && !recentMark

/-- Places § 8 names for a benchmark. -/
inductive BenchmarkSite where
  | bridgeMidDownstream | bbInletTop | medianNose | otherPermanentStructure | monument
  deriving DecidableEq, Repr

/-- § 8, bridges: "The benchmark shall be located at the midway point on the
downstream side of the bridge." -/
def bridgeSiteOk (s : BenchmarkSite) : Bool := s == .bridgeMidDownstream

/-- § 8: "New benchmarks shall be located on top of the concrete over a BB
inlet, or on the concrete at the nose of a median in the center of the road." -/
def newBenchmarkSiteOk (s : BenchmarkSite) : Bool := s == .bbInletTop || s == .medianNose

/-- § 8: "The benchmark shall be established upon a permanent structure, or may
be set as a monument". Every site named here is a permanent structure or a
monument. -/
def structureOrMonumentOk (_ : BenchmarkSite) : Bool := true

/-- § 8: lots with a Floodplain Easement need "Permanent physical markers ...
so each lot owner has access to, or visibility of" it. -/
def floodplainMarkersOk (lotHasFloodplainEasement markerVisibleOrAccessible : Bool) : Bool :=
  !lotHasFloodplainEasement || markerVisibleOrAccessible

/-- § 8: "All required monuments, markers and benchmarks shall be in place
prior to the County's acceptance of any street improvements." -/
def streetsMayBeAccepted (otherwiseAcceptable monumentsInPlace : Bool) : Bool :=
  otherwiseAcceptable && monumentsInPlace

/-! ### §§ 9.01–9.08 Testing -/

/-- Laboratory accreditation, § 9.01. -/
inductive Accreditor where
  | a2la | aashto | none
  deriving DecidableEq, Repr

/-- § 9.01: materials "tested and monitored by an A2LA or AASHTO accredited
laboratory". -/
def labOk (a : Accreditor) : Bool := a != .none

/-- § 9.01 statement of substantial compliance. -/
structure ComplianceStatement where
  sealedByTexasPE : Bool
  acknowledgesAllTestedByAccreditedLab : Bool
  acknowledgesComplianceWithSpecs : Bool
  deriving Repr

/-- § 9.01: "Upon completion but prior to the acceptance of the work", the
laboratory submits a sealed written statement of substantial compliance. -/
def testingAllowsAcceptance (a : Accreditor) (techniciansProficient : Bool)
    (s : Option ComplianceStatement) : Bool :=
  labOk a && techniciansProficient &&
    (match s with
     | some st => st.sealedByTexasPE && st.acknowledgesAllTestedByAccreditedLab &&
                    st.acknowledgesComplianceWithSpecs
     | none => false)

/-- § 9.02: testing of bedding and backfill to Item 400 for storm sewers and
for "other utility located underneath or within one-foot of subgrade". Inches
from the subgrade (0 if underneath). **A choice:** the location qualifier is
read as attaching to "other utility" only. -/
def beddingTestingApplies (stormSewer : Bool) (inchesFromSubgrade : Nat) : Bool :=
  stormSewer || inchesFromSubgrade ≤ 12

/-- § 9.02: where utilities run under pavement on knuckles or cul-de-sacs, "a
special geotechnical note shall be placed on the geotechnical certification
page". -/
def geotechNoteRequired (utilitiesUnderKnuckleOrCulDeSac : Bool) : Bool :=
  utilitiesUnderKnuckleOrCulDeSac

/-- § 9.03: density tests "every 300 linear feet of chemically treated
subgrade" and "A minimum of three in-place density tests per street". Feet of
treated subgrade on one street. -/
def subgradeDensityTests (treatedFt : Nat) : Nat := max 3 (ceilDiv treatedFt 300)

/-- What § 9.03 requires after rain or other conditions beyond the contractor's
control. -/
inductive RainRemedy where
  | nothing | proofRoll | inPlaceDensity
  deriving DecidableEq, Repr

/-- § 9.03: if the Design Engineer deems the subgrade adversely affected,
"proof rolling ... will be required if reinforcing steel has not been placed";
if steel is present "in-place densities will be performed" (the engineer may
also ask that the steel be removed and the subgrade proof-rolled). -/
def rainRemedy (adverselyAffected steelPlaced : Bool) : RainRemedy :=
  if !adverselyAffected then .nothing else if steelPlaced then .inPlaceDensity else .proofRoll

/-- § 9.03: the contractor must have treated-subgrade density reports, with the
test date clearly marked, at the site when base is placed. -/
def basePlacementOk (reportsOnSite testDateMarked : Bool) : Bool := reportsOnSite && testDateMarked

/-- Supplier approval, §§ 9.04–9.06: "an approved Texas Department of
Transportation (TxDOT) supplier or supplier approved by the Design Engineer". -/
def supplierOk (txdotApproved engineerApproved : Bool) : Bool := txdotApproved || engineerApproved

/-- § 9.04: "A minimum of three density tests per street" for flexible base. -/
def baseDensityTestsOk (tests : Nat) : Bool := tests ≥ 3

/-- § 9.05: surface course compaction verified "through asphalt cores". -/
def surfaceCourseOk (supplier coresShowCompaction : Bool) : Bool := supplier && coresShowCompaction

/-- § 9.06: "A minimum of four test cylinders shall be made for each 125 cubic
yard, or portion thereof, placed each day." Cubic yards placed per day. -/
def cylindersRequired (dailyCubicYards : List Nat) : Nat :=
  (dailyCubicYards.map fun cy => 4 * ceilDiv cy 125).foldl (· + ·) 0

/-- § 9.06: "Two specimens shall be tested at seven days and two specimens
shall be tested at 28 days." -/
def specimensPerAge : Nat := 2
def testAges : List Nat := [7, 28]

/-- § 9.06: the acceptance result for one age is the average of its two
specimens; a specimen showing improper sampling, handling, molding or testing
is discarded (`none`) and the other stands; if both are bad there is no result
and "Harris County may request that cores ... be re-taken". psi. -/
def ageResult : Option Nat → Option Nat → Option Nat
  | some a, some b => some ((a + b) / 2)
  | some a, none => some a
  | none, some b => some b
  | none, none => none

/-- § 9.07: cores only "Once the pavement has been in place for a minimum of 14
days". -/
def mayCore (daysInPlace : Nat) : Bool := daysInPlace ≥ 14

/-- § 9.07: "one core shall be taken for each 1,000 square yards of pavement or
portions thereof with a minimum of one core on each street". Square yards on
one street. -/
def coresRequired (squareYards : Nat) : Nat := max 1 (ceilDiv squareYards 1000)

/-- § 9.07: cores broken at 28 days; "Each core shall meet the minimum
compressive strength requirement outlined in the project specifications"
(`specPsi`, a parameter); a failure may require additional cores. -/
def coreStrengthOk (specPsi : Nat) (cores : List Nat) : Bool := cores.all (· ≥ specPsi)

/-- § 9.08: "Testing for bridges and structures shall be in accordance with the
project specifications." -/
def structureTestingOk (perProjectSpecifications : Bool) : Bool := perProjectSpecifications

/-! ### §§ 10.01–10.02 Inspection and notice of start -/

/-- § 10.01: construction under the supervision of a licensed engineer, and
monitoring by all three of a qualified onsite inspector provided by the Design
Engineer, a proficient materials technician, and a Harris County inspector. -/
structure Monitoring where
  licensedEngineerSupervises : Bool
  onsiteInspectorFromDesignEngineer : Bool
  materialsTechnician : Bool
  countyInspector : Bool
  deriving Repr

def Monitoring.ok (m : Monitoring) : Bool :=
  m.licensedEngineerSupervises && m.onsiteInspectorFromDesignEngineer &&
    m.materialsTechnician && m.countyInspector

/-- § 10.02: the contractor notifies the Engineering Department "in writing
(emails and facsimile acceptable) a minimum of 24 hours in advance", and the
notice "shall include the development permit number". Hours. -/
def noticeOfStartOk (written includesPermitNumber : Bool) (hoursAhead : Nat) : Bool :=
  written && includesPermitNumber && hoursAhead ≥ 24

/-- § 10.02: "Failure to follow these requirements may result in the County not
accepting the paving and drainage facilities". -/
def mayRefuseMaintenance (written includesPermitNumber : Bool) (hoursAhead : Nat) : Bool :=
  !noticeOfStartOk written includesPermitNumber hoursAhead

/-! ### §§ 12.01–12.03 Traffic -/

/-- § 12.01: "Collectors can be classified as major or minor". -/
inductive CollectorKind where
  | major | minor
  deriving DecidableEq, Repr

/-- § 12.01 "Local": roadways that are "typically very short (less than one
mile in length)". Feet. A description, not a test: it says what is typical. -/
def typicalLocalLength (ft : Nat) : Bool := ft < mileFt

/-- Facts § 12.02 asks about. -/
structure TurnLaneSite where
  /-- The access is along a Major Thoroughfare (planned or existing). -/
  alongMajor : Bool := false
  /-- … along a Collector. -/
  alongCollector : Bool := false
  /-- A signalized intersection approach. -/
  signalized : Bool := false
  /-- An unsignalized intersection or driveway. -/
  unsignalizedOrDriveway : Bool := false
  divided : Bool := false
  /-- Overall development footprint, hundredths of an acre. -/
  footprintHundredthsAcre : Nat := 0
  /-- Distance to an intersection of two or more thoroughfare facilities, feet. -/
  toThoroughfareIntersectionFt : Option Nat := none
  newSchool : Bool := false
  /-- Lease space of a shopping center or other traffic generator, sq ft. -/
  leaseSqft : Nat := 0
  placeOfWorship : Bool := false
  deriving Repr

/-- § 12.02 (1)–(3). -/
def leftTurn12_02_1 (s : TurnLaneSite) : Bool := (s.alongMajor || s.alongCollector) && s.signalized
def leftTurn12_02_2 (s : TurnLaneSite) : Bool :=
  (s.alongMajor || s.alongCollector) && s.unsignalizedOrDriveway && s.divided
/-- Item 3 reads "undivided Major Thoroughfares, and Collectors"; read as
undivided major thoroughfares and undivided collectors. -/
def leftTurn12_02_3 (s : TurnLaneSite) : Bool :=
  (s.alongMajor || s.alongCollector) && s.unsignalizedOrDriveway && !s.divided

/-- § 12.02 (4): "overall footprint in excess of five acres located within 500
feet of the intersection of two or more thoroughfare facilities". -/
def leftTurn12_02_4 (s : TurnLaneSite) : Bool :=
  s.footprintHundredthsAcre > 5_00 &&
    (match s.toThoroughfareIntersectionFt with | some d => d ≤ 500 | none => false)

/-- § 12.02 (5)–(7): new schools, "lease space in excess of 100,000 square
feet", places of worship. -/
def leftTurn12_02_567 (s : TurnLaneSite) : Bool :=
  s.newSchool || s.leaseSqft > 100_000 || s.placeOfWorship

/-- § 12.02: left turn lanes required. -/
def leftTurnRequired (s : TurnLaneSite) : Bool :=
  leftTurn12_02_1 s || leftTurn12_02_2 s || leftTurn12_02_3 s || leftTurn12_02_4 s ||
    leftTurn12_02_567 s

/-- § 12.02: a Traffic Impact Analysis "may be required" where the Department
determines a regional impact, and "is required for the evaluation of requests
for variances and/or deviations"; a request to vary a left turn lane must be
supported by one. -/
def tiaRequired (varianceOrDeviationRequested regionalImpactDetermined : Bool) : Bool :=
  varianceOrDeviationRequested || regionalImpactDetermined

/-- § 12.02: turn lanes are paved like the adjacent main lane ("The paving
design requirements shall be the same as the adjacent main traveled lane
requirements"). (subgrade, base, surface) in hundredths of an inch. -/
def turnLanePavingOk (mainLane turnLane : Nat × Nat × Nat) : Bool :=
  turnLane.1 ≥ mainLane.1 && turnLane.2.1 ≥ mainLane.2.1 && turnLane.2.2 ≥ mainLane.2.2

/-- § 12.02: "When asphalt roadways are widened to accommodate left and right
turn lane installations, the entire roadway shall be overlaid from beginning
to ending of the widening transitions." -/
def fullOverlayRequired (asphalt widenedForTurnLane : Bool) : Bool := asphalt && widenedForTurnLane

/-- § 12.03: roadside signs per the latest TMUTCD with Revisions *and* the
Harris County Standard Details and Design Specifications. -/
def roadsideSignOk (tmutcd countyStandards : Bool) : Bool := tmutcd && countyStandards

/-! ### § 13.03 Construction activity -/

/-- § 13.03: "No person shall enter upon land acquired, claimed or maintained
by Harris County for road and/or road drainage for the purpose of placement or
modifications of landscaping until the County Engineer certifies that all
requirements have been met." -/
def mayEnterForLandscaping (countyRoadLand forLandscaping certified : Bool) : Bool :=
  !(countyRoadLand && forLandscaping) || certified

/-! ### § 14 Variances -/

/-- The written request § 14 requires. -/
structure VarianceRequest where
  written : Bool
  namesProvisions : Bool
  statesWhyNeeded : Bool
  /-- Explains how equivalent measures will be provided, or why the requirement
  does not apply to the project. -/
  equivalentOrInapplicable : Bool
  deriving Repr

def VarianceRequest.complete (r : VarianceRequest) : Bool :=
  r.written && r.namesProvisions && r.statesWhyNeeded && r.equivalentOrInapplicable

/-- What the County Engineer must find, § 14 (44 C.F.R. § 60.6 as quoted). -/
structure VarianceFindings where
  hearingHeld : Bool
  soundEngineeringPractice : Bool
  goodAndSufficientCause : Bool
  exceptionalHardship : Bool
  /-- No increased flood height, no additional threat to public safety, no
  extraordinary public expense, no nuisance, fraud or victimization. -/
  noAdverseEffects : Bool
  minimumNecessary : Bool
  /-- The only hardship shown is economic. -/
  hardshipOnlyEconomic : Bool
  deriving Repr

/-- § 14: may the variance be granted? "Economic hardship shall not constitute
the sole basis for granting a variance." -/
def varianceMayBeGranted (r : VarianceRequest) (f : VarianceFindings) : Bool :=
  r.complete && f.hearingHeld && f.soundEngineeringPractice && f.goodAndSufficientCause &&
    f.exceptionalHardship && f.noAdverseEffects && f.minimumNecessary && !f.hardshipOnlyEconomic

/-- § 14: after a grant the person "shall conform to all applicable provisions
of these Regulations except the Sections for which a variance is granted". -/
def mustConform (section_ : String) (varied : List String) : Bool := !varied.contains section_

/-! ## 3. Statements and proofs -/

/-- § 6.01: structures are protected at fifty or two hundred fifty times the
street design return period. -/
theorem structural_vs_street (b : Bool) :
    structuralProtectionYears b ≥ 50 * streetDesignEventYears := by
  cases b <;> decide

/-- § 6.04: the public work area can never be met with right-of-way alone or
with less than 20 ft of the facility's own land. -/
theorem public_work_area_needs_20_own (own row : Nat) (h : publicWorkAreaOk own row = true) :
    own ≥ 20 := by
  simp [publicWorkAreaOk] at h; omega

/-- A private-street subdivision facility with `n` lots. -/
def lotsFacility (n : Nat) : PrivateDetention :=
  { workAreaFt := 20, noticeFiled := true, noticeNamesMaintainer := true, singleFamilyLots := n,
    privateStreets := true }

/-- § 6.04: 13 private-street lots need no public maintainer; 14 do. -/
theorem fourteen_lot_edge :
    politicalSubdivisionRequired (lotsFacility 13) = false ∧
      politicalSubdivisionRequired (lotsFacility 14) = true := by decide

/-- § 6.04: a filed notice binds until the County releases it. -/
theorem notice_perpetual (f : Bool) : noticeEncumbers f false = f := by cases f <;> rfl

/-- **§ 6.05 mosquito rule reads oddly.** As written, a section holding 2
inches of water fails and one holding 36 inches passes. -/
theorem mosquito_minimum_reads_oddly :
    mosquitoSectionOk 2 true = false ∧ mosquitoSectionOk 36 true = true := by decide

/-- § 6.05 and § 6.02 start the hydraulic gradient at different elevations. -/
theorem starting_water_surface_differs (top lake : Nat) (h : top ≠ lake) :
    startingWaterSurface true top lake ≠ startingWaterSurface false top lake := by
  simp [startingWaterSurface]; omega

/-- § 6.05: a system in a major thoroughfare right-of-way never passes. -/
theorem no_submerged_in_major_row (s : Submerged) (h : s.inMajorThoroughfareRow = true) :
    s.ok = false := by
  simp [Submerged.ok, h]

/-- § 6.05: a public-street system without an interlocal agreement never passes. -/
theorem public_needs_interlocal (s : Submerged) (hp : s.publicStreets = true)
    (hi : s.interlocal = none) : s.ok = false := by
  simp [Submerged.ok, hp, hi]

/-- § 6.05: only the last outlet below the static surface is not "submerged". -/
theorem last_outlet_only : consideredSubmerged 1 true = false ∧ consideredSubmerged 2 true = true := by
  decide

/-- **§ 8 bridge benchmark location conflict.** The bridge rule's location is
not one of the two places "New benchmarks shall be located". -/
theorem bridge_benchmark_location_conflict :
    bridgeSiteOk .bridgeMidDownstream = true ∧ newBenchmarkSiteOk .bridgeMidDownstream = false := by
  decide

/-- § 8 then allows any permanent structure or a monument, which the BB inlet /
median nose sentence excludes. -/
theorem monument_location_conflict :
    structureOrMonumentOk .monument = true ∧ newBenchmarkSiteOk .monument = false := by decide

/-- § 8: a curbed approach gets 6 ft walks, an uncurbed one 4 ft. -/
theorem sidewalk_wider_with_curbs : sidewalkClearWidth true > sidewalkClearWidth false := by decide

/-- § 8: an uncurbed two-way bridge on a 24 ft road is 36 ft wide; the face to
face measure includes the walks only in this case. -/
example : bridgeWidthUncurbed 24 (walksRequired false) = 36 := by decide

/-- § 8 exceptions: exactly one mile from the floodplain is not "further than
one mile"; a reference mark recovered 365 days ago still counts, 366 does not. -/
theorem benchmark_edges :
    subdivisionBenchmarkRequired 5280 none = true ∧ subdivisionBenchmarkRequired 5281 none = false ∧
      subdivisionBenchmarkRequired 0 (some (5280, 365)) = false ∧
      subdivisionBenchmarkRequired 0 (some (5280, 366)) = true := by decide

/-- § 8: streets are never accepted with a required benchmark missing. -/
theorem no_acceptance_without_monuments (b : Bool) : streetsMayBeAccepted b false = false := by
  cases b <;> rfl

/-- § 9.01: no statement, no acceptance. -/
theorem no_statement_no_acceptance (a : Accreditor) (p : Bool) :
    testingAllowsAcceptance a p none = false := by
  cases a <;> cases p <;> rfl

/-- § 9.03: a street always gets at least three density tests, and one more for
each further 300 ft. -/
theorem density_tests_floor (ft : Nat) : subgradeDensityTests ft ≥ 3 :=
  Nat.le_max_left _ _

example : subgradeDensityTests 600 = 3 ∧ subgradeDensityTests 901 = 4 ∧ subgradeDensityTests 1500 = 5 := by
  decide

/-- § 9.03: proof rolling is never required once steel is down. -/
theorem steel_means_no_proof_roll (a : Bool) : rainRemedy a true ≠ .proofRoll := by
  cases a <;> decide

/-- § 9.06: the four cylinders per 125 cubic yards are exactly the two-at-seven
and two-at-28 specimens. -/
theorem cylinders_match_tests :
    cylindersRequired [125] = specimensPerAge * testAges.length := by decide

/-- § 9.06: 126 cubic yards in a day needs eight cylinders; two days of 100 need
eight as well ("or portion thereof ... each day"). -/
example : cylindersRequired [126] = 8 ∧ cylindersRequired [100, 100] = 8 ∧ cylindersRequired [200] = 8 := by
  decide

/-- § 9.06: one discarded specimen leaves the other as the result. -/
example : ageResult (some 3200) none = some 3200 ∧ ageResult (some 3000) (some 3400) = some 3200 := by
  decide

/-- § 9.07: one core per street at least; 2,001 square yards need three. -/
example : coresRequired 0 = 1 ∧ coresRequired 1000 = 1 ∧ coresRequired 2001 = 3 := by decide

/-- § 9.07: day 13 is too early to core. -/
example : mayCore 13 = false ∧ mayCore 14 = true := by decide

/-- § 10.01: missing the county inspector fails monitoring. -/
example : (Monitoring.ok ⟨true, true, true, false⟩) = false := by decide

/-- **§ 10.02 vs Appendices D and F.** Written notice 30 hours ahead satisfies
§ 10.02 but is short of the 48 hours of written notice the standard notes
demand. -/
theorem notice_24_vs_48 : noticeOfStartOk true true 30 = true ∧ ¬ (30 ≥ 48) := by decide

/-- **§ 12.02 divided distinction idle.** Whether a thoroughfare or collector is
divided never changes whether a left turn lane is required. -/
theorem divided_distinction_idle (s : TurnLaneSite) :
    leftTurnRequired { s with divided := true } = leftTurnRequired { s with divided := false } := by
  cases s with
  | mk m c sg u d f t n l w =>
    cases m <;> cases c <;> cases u <;> simp [leftTurnRequired, leftTurn12_02_1, leftTurn12_02_2,
      leftTurn12_02_3, leftTurn12_02_4, leftTurn12_02_567]

/-- § 12.02: exactly five acres is not "in excess of five acres". -/
example : leftTurnRequired { footprintHundredthsAcre := 5_00, toThoroughfareIntersectionFt := some 100 } = false ∧
    leftTurnRequired { footprintHundredthsAcre := 5_01, toThoroughfareIntersectionFt := some 500 } = true := by
  decide

/-- § 12.02: 100,000 sq ft of lease space is not "in excess of"; places of
worship always need a lane. -/
example : leftTurnRequired { leaseSqft := 100_000 } = false ∧ leftTurnRequired { placeOfWorship := true } = true := by
  decide

/-- **Turn lane paving.** Appendix F's 2 in HMAC on a 10 in base meets the
§ 7.02 standard flexible section (1.5 in on 8 in) that § 12.02 would carry
over from an adjacent standard lane; the reverse fails, so Appendix F's note
fixes more than § 12.02 asks. -/
theorem turn_lane_asphalt_vs_standard :
    turnLanePavingOk flexibleStandard (6_00, 10_00, 2_00) = true ∧
      turnLanePavingOk (6_00, 10_00, 2_00) flexibleStandard = false := by decide

/-- § 13.03: no certification, no entry for landscaping on county road land. -/
theorem no_entry_without_certificate : mayEnterForLandscaping true true false = false := rfl

/-- **§ 14: economic hardship alone fails.** -/
theorem economic_hardship_alone_fails (r : VarianceRequest) (f : VarianceFindings)
    (h : f.hardshipOnlyEconomic = true) : varianceMayBeGranted r f = false := by
  simp [varianceMayBeGranted, h]

/-- § 14: an incomplete written request can never be granted. -/
theorem incomplete_request_fails (r : VarianceRequest) (f : VarianceFindings)
    (h : r.complete = false) : varianceMayBeGranted r f = false := by
  simp [varianceMayBeGranted, h]

/-- § 14 with § 12.02: a request to vary a left turn lane needs a TIA. -/
theorem turn_lane_variance_needs_tia (regional : Bool) : tiaRequired true regional = true := by
  cases regional <;> rfl

/-- § 14: a granted variance excuses only the varied sections. -/
example : mustConform "8" ["12.02"] = true ∧ mustConform "12.02" ["12.02"] = false := by decide

/-- § 6.06: the pre-project meeting must come before the submittal. -/
example : lidMayBeUsed true (some 3) 10 = true ∧ lidMayBeUsed true (some 10) 10 = false ∧
    lidMayBeUsed true none 10 = false := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(42, "Sec_6.01_Drainage_Policy"),
   (42, "Sec_6.04_Ownership_And_Easements"),
   (42, "Sec_6.05_Submerged_Storm_Sewers"),
   (42, "Sec_6.06_Low_Impact_Development_And_Green_Infrastructure"),
   (42, "Sec_7.01_Paving_Design_Requirements"),
   (42, "Sec_8_Structures_And_Benchmarks"),
   (42, "Sec_9.01_General"),
   (42, "Sec_9.02_Bedding_And_Backfill"),
   (42, "Sect_9.03_Subgrade_Testing"),
   (42, "Sec_9.04_Flexible_Base"),
   (42, "Sec_9.05_Surface_Course"),
   (42, "Sec_9.06_Concrete_Pavement"),
   (42, "Sec_9.07_Concrete_Cores"),
   (42, "Sec_9.08_Structures"),
   (42, "Sec_10.01_Construction_Inspection"),
   (42, "Sec_10.02_Notice_Of_Start"),
   (42, "Sec_12.01_-_Traffic_Definitions:"),
   (42, "Sec_12.02_Left_Turn_Lanes"),
   (42, "Sec_12.03_Roadside_Signs"),
   (42, "Sec_13.03_Construction_Activity"),
   (42, "Sec_14_Variances")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.RoadsDesign
