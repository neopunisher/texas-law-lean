import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41, Subchapter 41B (part 1): Work in County, HCTRA and HCFCD rights-of-way

The *Rules of Harris County ... and the Harris County Flood Control District
for the Construction of Facilities within Harris County and the Harris County
Flood Control District Rights-of-Way* (Order of 7-28-2020, effective
10-1-2020, as amended 8-29-2023). This file covers Secs 1–19: authority and
construction (Secs 1, 2, 4), the definitions that later rules use (Sec 5),
entry and Certificates (Secs 6, 7, 9, 10), traffic control (Sec 8), emergency
repairs (Sec 11), interference (Sec 12), trenching (Sec 13), use of the
roadway (Sec 14), notification before Work (Sec 15), and the installation
rules for Utilities, Utility Poles, Permanent Utilities, Network Nodes and
High Pressure Pipelines (Secs 16–19). Secs 20–39 and the bond tables are in
`TxLaw.Harris.Rules.RoadsRightOfWay2`. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the facts the Rules ask about.
2. **The text, clause by clause** – each rule named after its section.
3. **Statements and proofs** – what follows, and where the text is open or
   disagrees with itself.

**Units.** Lengths and depths are `Nat` in *inches* (4 feet = `48`);
elevations are inches above a datum below every point considered; distances
along a road in feet where the text uses feet for long runs (weep holes,
soil tests, bore pits); pressures in psi; volumes in cubic feet; times in
hours or days as named; times of day in minutes after midnight. A day number
`d` is a weekday iff `d % 7 < 5` in the worked examples (day 0 a Monday).

Findings stated as theorems:
* Sec 19 measures a High Pressure Pipeline's depth "from the top or bottom of
  the pipe and/or casing, whichever results in a greater separation depth",
  i.e. from the bottom, so a 24-inch pipe can have its top only 4 feet below
  the crown and still "meet" the 6-foot rule; Sec 16 measures ordinary
  Utilities from the top (`hpp_measured_from_bottom`).
* A Permanent Utility that is also a High Pressure Pipeline, under Condition I
  or II of Sec 18, is sent by Sec 19 to the Permanent Utility rules and by
  Sec 18 to the Utility standards of Sec 16 — which exclude High Pressure
  Pipelines. Read literally it ends up with no depth rule at all
  (`permanent_hpp_under_condition_has_no_depth_rule`).
* Sec 11 lets a Person make "immediate" Emergency Repairs, but on HCTRA ROW
  it also requires a call 48 hours "prior to starting construction"
  (`hctra_emergency_waits_48_hours`).
* Sec 15 counts the HC ROW notice in hours "excluding weekends and holidays";
  the HCTRA and HCFCD 48-hour notices are not so qualified, so a Friday
  notice can be good for HCTRA and late for HC (`friday_notice_differs`).
* Sec 16(II), the HCTRA part, repeats the parallel-Utility rule of Sec 16(I)
  word for word, including "the ROW of any County road" and "the County
  road", so read literally it adds nothing for toll roads (comment at
  `parallelOffsetOk`).
* Sec 17's two numbers agree: a 1-foot offset plus an 18-inch pole is exactly
  the stated 2 ft 6 in (`pole_obstruction_consistent`).
* Every pole that is a Permanent Utility by its base diameter is barred from
  HC ROW by Sec 18 unless it is a signal or lighting structure, but a pole
  that is a Permanent Utility only by its height (over 50 feet) is not
  (`tall_thin_pole_allowed`).
* Sec 18's Network Node rules say a node may not reach more than 3 feet above
  its pole, yet treat a node that raises its pole by up to 10 feet as meeting
  the Utility standards (`node_height_rules_differ`).

Not modelled: the content of the Applicable Criteria, the National Electrical
Safety Code, TMUTCD and other documents the Rules adopt (they are parameters
or Booleans here), and the engineering judgment the County Engineer,
District Engineer and HCTRA Executive Director keep. Variances (Sec 27) can
displace any rule below; that is in part 2. This is a reading aid, not legal
or engineering advice.
-/

namespace TxLaw.Harris.Rules.RoadsRightOfWay

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The three owners of right-of-way the Rules cover (Sec 2). HCTRA is a
division of Harris County, and its toll road ROW is part of "HC ROW" by the
definition of "ROW" in Sec 5; the Rules still give it separate rules. -/
inductive Owner where
  | hc | hctra | hcfcd
  deriving DecidableEq, Repr

/-- The officials the Rules name (Sec 5). -/
inductive Official where
  | countyEngineer | districtEngineer | hctraExecutiveDirector
  deriving DecidableEq, Repr

/-- The official who speaks for each owner's ROW. -/
def Owner.official : Owner → Official
  | .hc => .countyEngineer
  | .hctra => .hctraExecutiveDirector
  | .hcfcd => .districtEngineer

/-! ## 2. The text, clause by clause -/

/-! ### Secs 1, 2, 4: authority, jurisdiction, construction -/

/-- Sec 1: the enabling acts the Rules name. The 1913 Harris County Road Law
and the 1937 Harris County Flood Control District Act are special laws not in
this corpus; Water Code § 49.211 and Transportation Code § 373.101 are (see
`cites`). Chapter 284 of the Transportation Code is named as a whole. -/
def sec1_authorities : List String :=
  ["Harris County Road Law, Acts 1913, 33rd Leg., ch. 17, § 2",
   "Harris County Flood Control District Act, Acts 1937, 45th Leg., ch. 360",
   "Water Code § 49.211", "Transportation Code ch. 284", "Transportation Code § 373.101"]

/-- Sec 2: "These Rules apply to all Work on Facilities within Harris County,
including the Harris County Toll Road Authority ..., or Harris County Flood
Control District rights-of-way." The Rules apply to Work on a Facility in any
of the three owners' ROW. -/
def sec2_applies (work isFacility inROW : Bool) : Bool := work && isFacility && inROW

/-- Sec 4: the Code Construction Act (Government Code ch. 311) construes the
Rules "unless an alternative instruction, definition, or application is
contained herein"; the Rules' own definition wins where there is one. -/
def sec4_meaning (own : Option String) (codeConstructionAct : String) : String :=
  own.getD codeConstructionAct

/-! ### Sec 5: definitions used by the rules -/

/-- Sec 5, "High Pressure Pipeline": designed to transport a liquid or gas at a
pressure "equal to or in excess of 60 pounds per square inch". -/
def highPressure (designPsi : Nat) : Bool := 60 ≤ designPsi

/-- Sec 5, "Master-Planned Community": a subdivision "equal to or greater than
1,000 acres". -/
def masterPlanned (acres : Nat) : Bool := 1000 ≤ acres

/-- The items the definition of "Facility, Utility, or Infrastructure" names
or excludes (Sec 5). -/
inductive Item where
  /-- Pipelines, mains, conduits, cables, poles, sewers, outfalls, monitoring
  wells, soil borings, drainage features, buildings, fencing, other structures. -/
  | structure
  /-- "A turn lane and median cut are included in this definition." -/
  | turnLane | medianCut
  /-- "other than a driveway/roadside culvert as outlined in the Applicable Criteria" -/
  | drivewayCulvert
  /-- "service taps from a mainline (water, sewer, gas or cable) serving a
  single-family residence" are not included. -/
  | singleFamilyServiceTap
  deriving DecidableEq, Repr

/-- Sec 5: is the item a "Facility" (= Utility = Infrastructure)? -/
def isFacility : Item → Bool
  | .structure | .turnLane | .medianCut => true
  | .drivewayCulvert | .singleFamilyServiceTap => false

/-- Sec 5, "Harris County Toll Road System": "about 127 miles" made up of these
roads (data). -/
def tollRoads : List String :=
  ["Westpark Tollway", "Sam Houston Tollway", "Hardy Toll Road (incl. Downtown Hardy Toll Road Extension)",
   "Tomball Tollway", "Katy Managed Lanes", "Fort Bend County Toll Road Extension"]

/-- Sec 5, "Harris County Toll Road System": its stated length in miles (approximate). -/
def tollRoadMiles : Nat := 127

/-- Sec 5, "ROW": land vested in HC or HCFCD, including all toll roads of the
system and the land between frontage roads where HC operates by agreement with
TxDOT, but not land where TxDOT operates the frontage roads. -/
def isROW (vestedInHCorHCFCD tollRoadLand txdotOperatedFrontage : Bool) : Bool :=
  (vestedInHCorHCFCD || tollRoadLand) && !txdotOperatedFrontage

/-- What a line is, for the Permanent Utility examples of Sec 5. Diameters
in whole inches; pole height in feet. -/
inductive Line where
  | gas (diameterIn : Nat)
  | sanitarySewer (diameterIn : Nat)
  | water (diameterIn : Nat)
  | ductBank
  /-- "electrical, audio or visual cable buried in conduit" -/
  | cableInConduit
  /-- "telephone/power/communications line poles or Utility Poles" -/
  | pole (baseDiameterIn heightFt : Nat)
  | other
  deriving DecidableEq, Repr

/-- Sec 5, the listed examples of Permanent Utilities: gas lines over 3 in,
any duct-bank, sanitary sewers over 12 in, water lines over 6 in, poles over
18 in at base or over 50 ft high, cable buried in conduit. -/
def listedPermanent : Line → Bool
  | .gas d => 3 < d
  | .sanitarySewer d => 12 < d
  | .water d => 6 < d
  | .ductBank => true
  | .cableInConduit => true
  | .pole d h => 18 < d || 50 < h
  | .other => false

/-- Sec 5, "Permanent Utility": "If the Utility cannot be relocated easily
within thirty days of notice it shall be considered a Permanent Utility", and
the examples "include, but are not limited to" the listed ones. Either test
suffices; the text gives no way for a listed example to escape. -/
def isPermanent (line : Line) (relocatableIn30Days : Bool) : Bool :=
  !relocatableIn30Days || listedPermanent line

/-! ### Sec 6: right of entry -/

/-- Sec 6 ¶1: no entry onto HC or HCFCD ROW for Work "involving the
disturbance of or placement on the soil" until the responsible official
certifies the requirements are met and the County Engineer issues a
Certificate. ¶3: HC and HCFCD employees, and their contractors working to
approved Construction Drawings, are exempt. -/
structure Entry where
  disturbsSoil : Bool
  certified : Bool
  certificateIssued : Bool
  hcOrHcfcdEmployee : Bool := false
  countyContractorPerApprovedDrawings : Bool := false
  deriving DecidableEq, Repr

/-- Sec 6 ¶1, ¶3: may the Person enter for the Work? -/
def sec6_mayEnter (e : Entry) : Bool :=
  e.hcOrHcfcdEmployee || e.countyContractorPerApprovedDrawings || !e.disturbsSoil ||
    (e.certified && e.certificateIssued)

/-- Sec 6 ¶2: using HCFCD ROW to reach other easements, or for surveying,
geotechnical investigation or lay-down areas, "requires a temporary
right-of-entry to be issued". -/
def sec6_temporaryEntryOk (accessOrOtherUseOfHcfcdRow temporaryRightOfEntry : Bool) : Bool :=
  !accessOrOtherUseOfHcfcdRow || temporaryRightOfEntry

/-! ### Secs 7, 9, 10: drawings, sealing, Certificate -/

/-- What Secs 7 and 10 require before HC issues a Certificate. -/
structure Application where
  /-- Sec 10 ¶1: the County Engineer's application form, completed. -/
  applied : Bool
  /-- Sec 7: drawings approved "by signature of appropriate agency(s)". -/
  drawingsApproved : Bool
  /-- Sec 10 ¶2: no new drawings if an approved set is on file electronically. -/
  approvedSetOnFile : Bool := false
  /-- Sec 9: sealed by a Texas professional engineer or registered landscape
  architect, as appropriate. -/
  drawingsSealed : Bool
  /-- Sec 10 ¶3: drawings "clearly show compliance" with the Rules and Applicable Criteria. -/
  showsCompliance : Bool
  /-- Sec 10 ¶4: a bond in the Table 1 amount ... -/
  bondFiled : Bool
  /-- ... "unless a perpetual bond is already on file with HC". -/
  perpetualBondOnFile : Bool := false
  /-- Sec 10 ¶5: the fee set by Commissioners Court on the HC Permit Fee Schedule. -/
  feePaid : Bool
  deriving DecidableEq, Repr

/-- Sec 10 ¶2: drawings are satisfied by a new approved set or one already on file. -/
def drawingsOk (a : Application) : Bool :=
  (a.drawingsApproved && a.drawingsSealed && a.showsCompliance) || a.approvedSetOnFile

/-- Sec 10 ¶4: bond requirement. -/
def bondOk (a : Application) : Bool := a.bondFiled || a.perpetualBondOnFile

/-- Secs 7 and 10: HC issues the Certificate once drawings are approved, the
applicant has applied, produced the bond and paid. -/
def sec7_mayIssue (a : Application) : Bool := a.applied && drawingsOk a && bondOk a && a.feePaid

/-- Sec 10 ¶5: the fee is "the amount set by Commissioners Court and listed on
the HC Permit Fee Schedule" (published online, not in this text). The
schedule is a parameter. -/
structure FeeSchedule where
  /-- Fee in cents for a Certificate of the given kind (kinds named by the schedule). -/
  fee : String → Nat

/-- Sec 7 ¶1: HC handles administration for HCFCD and HCTRA and "will issue
all Certificates": whatever the owner, the issuer is HC (the County Engineer, Sec 6). -/
def certificateIssuer (_ : Owner) : Official := .countyEngineer

/-- Sec 10 ¶3: a Certificate issued on drawings later found noncompliant is
"subject to the Certificate Suspension as provided in Section 32". -/
def sec10_suspendable (issued laterFoundNoncompliant : Bool) : Bool :=
  issued && laterFoundNoncompliant

/-! ### Sec 8: traffic control -/

/-- Sec 8: a traffic control plan is required "for any and all construction
activity requiring a lane closure". -/
def sec8_planRequired (laneClosure : Bool) : Bool := laneClosure

/-! ### Sec 11: emergency repairs -/

/-- An Emergency Repair (Sec 5: "the repair of a failure causing an imminent
threat to public safety"). Times: days are day numbers, `formDay`/`formMinute`
when the Emergency Work Form was submitted. -/
structure Emergency where
  owner : Owner
  startDay : Nat
  formSubmitted : Bool
  formDay : Nat
  formMinute : Nat
  /-- Hours between the HCTRA Maintenance call and the start of construction. -/
  hctraCallLeadHours : Nat
  warningDevicesInPlace : Bool
  drawingsDay : Nat
  deriving DecidableEq, Repr

/-- 4:00 pm in minutes after midnight. -/
def fourPm : Nat := 16 * 60

/-- Sec 11 ¶2: the Emergency Work Form must be in "prior to 4:00 pm the
following business day"; for construction in HCTRA ROW the form is not
needed. `nextBusinessDay` is a parameter (holidays are not in the text). -/
def sec11_formOk (nextBusinessDay : Nat → Nat) (e : Emergency) : Bool :=
  e.owner == .hctra ||
    (e.formSubmitted &&
      (e.formDay < nextBusinessDay e.startDay ||
        (e.formDay == nextBusinessDay e.startDay && e.formMinute < fourPm)))

/-- Sec 11 ¶2: "contact HCTRA Maintenance Department ... 48 hours prior to
starting construction on HCTRA ROW." -/
def sec11_hctraCallOk (e : Emergency) : Bool := e.owner != .hctra || 48 ≤ e.hctraCallLeadHours

/-- Sec 11 ¶2: no Work until warning signs, markers, cones and barricades are in place. -/
def sec11_mayStart (e : Emergency) : Bool := e.warningDevicesInPlace && sec11_hctraCallOk e

/-- Sec 11 ¶5: Construction Drawings within five calendar days from the start. -/
def sec11_drawingsOk (e : Emergency) : Bool := e.drawingsDay ≤ e.startDay + 5

/-- Sec 11 ¶2, last sentence: a Certificate before restoring the ROW. -/
def sec11_mayRestore (certificateObtained : Bool) : Bool := certificateObtained

/-! ### Sec 12: interference -/

/-- Sec 12 ¶2: a Facility interfering with the ROW must be altered within 30
days of notice from the County or District Engineer, or within 24 hours of
notice from the HCTRA Executive Director if it restricts toll collection.
Returns the deadline in hours after notice. -/
def sec12_alterDeadlineHours (restrictsTolls : Bool) : Nat :=
  if restrictsTolls then 24 else 30 * 24

/-- Sec 12 ¶2: was the alteration on time? -/
def sec12_timely (restrictsTolls : Bool) (hoursAfterNotice : Nat) : Bool :=
  hoursAfterNotice ≤ sec12_alterDeadlineHours restrictsTolls

/-- Sec 12 ¶3: with rain in the forecast, material and temporary structures
that would hinder stormwater must be removed before the rain. -/
def sec12_rainOk (rainForecast hinderingMaterialPresentAtRain : Bool) : Bool :=
  !(rainForecast && hinderingMaterialPresentAtRain)

/-- A planting or Monument proposed in the ROW (Sec 12 ¶5). Heights in inches
above top of curb at mature growth. -/
structure Placement where
  isMonument : Bool
  heightIn : Nat
  inCornerCutBack : Bool
  onHcfcdRow : Bool
  hcfcdApproval : Bool := false
  adjacentToTollingFacility : Bool := false
  hctraApproval : Bool := false
  deriving DecidableEq, Repr

/-- Sec 12 ¶5: no Landscaping over 30 inches at maturity and no Monument in the
ROW Corner Cut Back; nothing on HCFCD ROW without HCFCD approval; no
Landscaping next to a Tolling Facility without HCTRA approval. -/
def sec12_placementOk (p : Placement) : Bool :=
  (!p.inCornerCutBack || (!p.isMonument && p.heightIn ≤ 30)) &&
    (!p.onHcfcdRow || p.hcfcdApproval) &&
    (p.isMonument || !p.adjacentToTollingFacility || p.hctraApproval)

/-! ### Sec 13: trenching -/

/-- Sec 13 A: a trench may be open no longer than can be backfilled the same
day before sunset. Lengths in feet. -/
def sec13A_ok (openLengthFt backfillableBeforeSunsetFt : Nat) : Bool :=
  openLengthFt ≤ backfillableBeforeSunsetFt

/-- A weep hole (Sec 13 B). Spacing in feet; depth and width in inches. -/
structure WeepHoles where
  spacingFt : Nat
  atAllLowPlaces : Bool
  depthBelowShoulderIn : Nat
  widthIn : Nat
  drainsToDitch : Bool
  deriving DecidableEq, Repr

/-- Sec 13 B i–iii: intervals not over 200 feet and at all swags; 6 inches
below the shoulder; 12 inches wide; discharging to the road ditch. "To a
depth of six inches" and "a width of 12 inches" are read as minimums. -/
def sec13B_ok (w : WeepHoles) : Bool :=
  w.spacingFt ≤ 200 && w.atAllLowPlaces && 6 ≤ w.depthBelowShoulderIn && 12 ≤ w.widthIn &&
    w.drainsToDitch

/-- Sec 13 C: operations cease while weep holes are not properly built or kept clear. -/
def sec13C_mustCease (weepHolesNeeded weepHolesProper : Bool) : Bool :=
  weepHolesNeeded && !weepHolesProper

/-- Sec 13 D–E: never put spoil on the roadway surface or on an HCFCD channel bank. -/
def sec13DE_ok (spoilOnRoadway spoilOnChannelBank : Bool) : Bool :=
  !spoilOnRoadway && !spoilOnChannelBank

/-! ### Sec 14: use of the roadway -/

/-- Equipment on the traveled surface of an improved County road. -/
structure Equipment where
  onTraveledSurface : Bool
  noOtherMethod : Bool
  tracked : Bool
  rubberTired : Bool
  protectiveMeasures : Bool
  deriving DecidableEq, Repr

/-- Sec 14: prohibited "unless installation of utilities cannot be
accomplished by any other method"; then rubber tires; tracked equipment only
with protective measures. -/
def sec14_ok (e : Equipment) : Bool :=
  !e.onTraveledSurface ||
    (e.noOtherMethod && (e.rubberTired || (e.tracked && e.protectiveMeasures)))

/-- Sec 14: who pays when a toll road is halted for the ROW User's Work — the
ROW User pays HCTRA lost revenue, lost data and mitigation. Amounts in cents. -/
def sec14_owed (lostRevenue lostData mitigation : Nat) : Nat := lostRevenue + lostData + mitigation

/-! ### Sec 15: notification before Work -/

/-- Business hours between notice and start: hours `h` in `[notice, start)` that
fall on a business day (`isBusinessDay (h / 24)`). Sec 15 counts the HC ROW
notice "excluding weekends and holidays"; which days are holidays is a
parameter. -/
def businessHours (isBusinessDay : Nat → Bool) (noticeHour startHour : Nat) : Nat :=
  ((List.range (startHour - noticeHour)).filter fun i => isBusinessDay ((noticeHour + i) / 24)).length

/-- Sec 15, HC ROW: online Notification of Job Start and written notice to the
Precinct (or HCTRA) "at least 48 hours excluding weekends and holidays" before
Work that disturbs the soil. -/
def sec15_hcOk (isBusinessDay : Nat → Bool) (disturbsSoil : Bool) (noticeHour startHour : Nat) : Bool :=
  !disturbsSoil || 48 ≤ businessHours isBusinessDay noticeHour startHour

/-- Sec 15, HCTRA ROW: contact HCTRA Maintenance 48 hours before construction
(plain hours). Sec 15, HCFCD ROW: a "48 hour Pre-Construction Notice" — read
the same way. -/
def sec15_plain48Ok (noticeHour startHour : Nat) : Bool := noticeHour + 48 ≤ startHour

/-- Sec 15 as a whole, by owner. -/
def sec15_ok (isBusinessDay : Nat → Bool) (o : Owner) (disturbsSoil : Bool) (n s : Nat) : Bool :=
  match o with
  | .hc => sec15_hcOk isBusinessDay disturbsSoil n s
  | .hctra | .hcfcd => sec15_plain48Ok n s

/-! ### Sec 16: Utilities -/

/-- Where a Utility is and what the road there looks like. Elevations in
inches above datum. -/
structure Crossing where
  /-- Road crown elevation. -/
  crown : Nat
  /-- Elevation of the bottom of the ditches (the lower one governs, read as
  "the ditches on each side"). -/
  ditchBottom : Nat
  /-- Elevation of the top of the Utility. -/
  top : Nat
  /-- Pipe or casing outside diameter, inches. -/
  diameter : Nat := 0
  deriving DecidableEq, Repr

/-- Sec 16(I) ¶2, Sec 16(II) ¶2: "at the greater of the following depths: at
least four feet below the crown ... or two feet below the bottom of the
ditches", measured "from the top of such Utilities". Installing at the greater
depth means meeting both. `extra` is any greater depth the County Engineer
(or HCTRA Executive Director) requires for anticipated grade changes. -/
def sec16_crossingDepthOk (c : Crossing) (extra : Nat := 0) : Bool :=
  c.top + 48 + extra ≤ c.crown && c.top + 24 + extra ≤ c.ditchBottom

/-- Sec 16(I) ¶3: on curb and gutter sections, at least two feet below the
bottom of the slab at the gutter (top of the Utility), or deeper if the County
Engineer requires. -/
def sec16_curbCrossingOk (slabBottom top : Nat) (extra : Nat := 0) : Bool :=
  top + 24 + extra ≤ slabBottom

/-- Sec 16(I) ¶4 and (II) ¶4: a parallel Utility at least 4 feet from the edge
of the normal traveling surface with at least 2 feet of cover; Sec 16(I) ¶7: on
curb and gutter sections, "should be" at least 4 feet behind back of curb.
Sec 16(II) ¶4 repeats ¶4 of part I with "any County road", so for HCTRA
toll roads it is read the same way. -/
def parallelOffsetOk (offsetFromEdgeIn coverIn : Nat) : Bool := 48 ≤ offsetFromEdgeIn && 24 ≤ coverIn

/-- Sec 16(I) ¶1, (II) ¶1: underground crossings of an improved road are
jacked, tunneled, bored or driven under its full width (no open cut). An
"improved" road is one surfaced with anything other than soil. -/
def sec16_trenchlessRequired (crossesUnderground improvedSurface : Bool) : Bool :=
  crossesUnderground && improvedSurface

/-- How steep the side of a trench is: `rise` over `run` (any common unit).
Sec 16(I) ¶5: an angle exceeding 33°41′24″, i.e. a slope steeper than
1½ horizontal to 1 vertical, needs soil test reports showing whether shoring
is needed. 33°41′24″ is arctan(2/3), so the two numbers in the text agree. -/
def steeperThan1_5to1 (rise run : Nat) : Bool := 2 * run < 3 * rise

/-- Sec 16(I) ¶5–6: reports required for steep repose angles, tests at
1,000-foot intervals unless conditions or the official require closer. -/
def sec16_soilTestsOk (rise run : Nat) (reportsFurnished : Bool) (spacingFt maxSpacingFt : Nat) : Bool :=
  !steeperThan1_5to1 rise run || (reportsFurnished && spacingFt ≤ min 1000 maxSpacingFt)

/-- Sec 16(I) ¶9: underground road crossings marked on each side "where
practical", except water and domestic sewage lines. -/
def sec16_markersRequired (practical carriesWaterOrSewage : Bool) : Bool :=
  practical && !carriesWaterOrSewage

/-- Sec 16(II) ¶6–7, Sec 18 ¶3, Sec 19 (HCTRA): clearances near toll roads.
Distances in inches. -/
def tollClearancesOk (fromStructuralAppurtenanceIn fromTollingFacilityIn : Nat) : Bool :=
  60 ≤ fromStructuralAppurtenanceIn && 24 ≤ fromTollingFacilityIn

/-- Sec 16(II) ¶6: bores larger than 48 inches are placed at HCTRA's discretion. -/
def boreAtHctraDiscretion (boreDiameterIn : Nat) : Bool := 48 < boreDiameterIn

/-- Sec 16(III): underground crossings of HCFCD ROW at the minimum depth in the
Applicable Criteria, based on the ultimate depth HCFCD determines (a
parameter), and installed trenchless; parallel lines are not allowed; a ROW
User without Statutory Authority (or doing non-drainage Work) shows written
proof of an independent right. -/
def sec16_hcfcdOk (criteriaMinDepthIn depthIn : Nat) (trenchless parallel : Bool)
    (statutoryAuthority nonDrainage proofOfRight : Bool) : Bool :=
  criteriaMinDepthIn ≤ depthIn && trenchless && !parallel &&
    ((statutoryAuthority && !nonDrainage) || proofOfRight)

/-! ### Sec 17: Utility Poles -/

/-- Sec 17 ¶1: poles in a line parallel to a County road are set no further
than one foot from the ROW line and are at most 18 inches in diameter. Inches. -/
def sec17_poleOk (offsetFromRowLineIn diameterIn : Nat) : Bool :=
  offsetFromRowLineIn ≤ 12 && diameterIn ≤ 18

/-- Sec 17 ¶1: "no pole shall obstruct the ROW greater than two feet six
inches from the edge of ROW". -/
def sec17_obstructionOk (offsetFromRowLineIn diameterIn : Nat) : Bool :=
  offsetFromRowLineIn + diameterIn ≤ 30

/-- Sec 17 ¶3: "Utility Poles are prohibited from being placed within HCFCD ROW." -/
def sec17_hcfcdOk (o : Owner) : Bool := o != .hcfcd

/-! ### Sec 18: Permanent Utilities -/

/-- Sec 18, Condition I: the ultimate road section is built or designed and the
Permanent Utility will not interfere with operation, maintenance or repair.
Condition II: an agreement on relocation approved by Commissioners Court. -/
def sec18_condition (ultimateSection noInterference agreementApproved : Bool) : Bool :=
  (ultimateSection && noInterference) || agreementApproved

/-- Sec 18 ¶1–2: Permanent Utilities in HC ROW, crossing or parallel, at 25
feet or more below the crown unless Condition I or II is met (then the
Utility standards apply). The text does not say from what part of the
utility the 25 feet is measured; the top is used, as in Sec 16. -/
def sec18_depthOk (crown top : Nat) : Bool := top + 25 * 12 ≤ crown

/-- Sec 18 ¶4: poles over 18 inches at base or shaft are prohibited in HC ROW,
except traffic signal strain poles, high mast illumination structures and
overhead traffic signal supports. -/
def sec18_poleAllowed (baseDiameterIn : Nat) (signalOrLightingStructure : Bool) : Bool :=
  baseDiameterIn ≤ 18 || signalOrLightingStructure

/-- Sec 18 ¶6: new Permanent Utilities parallel to a channel or basin in HCFCD
ROW need a variance and an agreement with HCFCD, unless the agency has an
interlocal agreement adopted by Commissioners Court. -/
def sec18_hcfcdParallelOk (variance agreement interlocal : Bool) : Bool :=
  interlocal || (variance && agreement)

/-- A Network Node (Sec 5, Sec 18 ¶7). Volumes in cubic feet, lengths in inches. -/
structure Node where
  onExistingPole : Bool
  /-- How much the installation raises the pole, inches. -/
  poleHeightIncreaseIn : Nat
  /-- Enclosure (or space holding all exposed elements), cubic feet. -/
  enclosureCuFt : Nat
  /-- Height of the node above the structure or pole, inches. -/
  aboveStructureIn : Nat
  /-- How far the node or attached equipment protrudes from the pole's outer circumference. -/
  protrusionIn : Nat
  /-- Other associated wireless equipment, cubic feet. -/
  otherEquipmentCuFt : Nat
  otherEquipmentProtrusionIn : Nat
  /-- Ground enclosure separate from the pole: height, width, depth (inches);
  `none` if there is none. -/
  ground : Option (Nat × Nat × Nat) := none
  deriving DecidableEq, Repr

/-- Sec 18 ¶7, first sentence: a node "may meet the installation standards of
Utilities" if on an existing pole that it does not raise by more than 10 feet,
or on a new pole "constructed in accordance with the terms of this Section". -/
def nodeQualifies (n : Node) (newPoleConforms : Bool) : Bool :=
  (n.onExistingPole && n.poleHeightIncreaseIn ≤ 120) || (!n.onExistingPole && newPoleConforms)

/-- Sec 18 ¶7, the size limits: 6 cu ft enclosure; 3 ft above the pole; 2 ft
protrusion; other equipment 28 cu ft and 2 ft protrusion; ground enclosures
no higher, wider or deeper than 3 ft 6 in. -/
def nodeSizeOk (n : Node) : Bool :=
  n.enclosureCuFt ≤ 6 && n.aboveStructureIn ≤ 36 && n.protrusionIn ≤ 24 &&
    n.otherEquipmentCuFt ≤ 28 && n.otherEquipmentProtrusionIn ≤ 24 &&
    match n.ground with
    | none => true
    | some (h, w, d) => h ≤ 42 && w ≤ 42 && d ≤ 42

/-- Sec 18 ¶7: for qualifying nodes the Rules "supersede all of the
requirements of the Harris County Location of Communication Facility Structure
Regulations". -/
def nodeUnderTheseRulesOnly (n : Node) (newPoleConforms : Bool) : Bool :=
  nodeQualifies n newPoleConforms

/-! ### Sec 19: High Pressure Pipelines -/

/-- Sec 19: "All measurements are from the top or bottom of the pipe and/or
casing, whichever results in a greater separation depth." Below a surface,
the greater separation is to the bottom of the pipe, so the depth credited is
`surface - (top - diameter)`. Returns that elevation (the pipe bottom). -/
def hppMeasuredPoint (c : Crossing) : Nat := c.top - c.diameter

/-- Sec 19 (HC and HCTRA): at the greater of 6 feet below the crown and 3
feet below the bottom of the roadside ditch, measured per the rule above. -/
def sec19_crossingDepthOk (c : Crossing) : Bool :=
  hppMeasuredPoint c + 72 ≤ c.crown && hppMeasuredPoint c + 36 ≤ c.ditchBottom

/-- Sec 19 (HC): in curb and gutter streets, 5 feet under the bottom of the
storm sewer. -/
def sec19_curbOk (stormSewerBottom : Nat) (c : Crossing) : Bool :=
  hppMeasuredPoint c + 60 ≤ stormSewerBottom

/-- Sec 19 (HC and HCTRA): cased and vented or equivalent protection; bore
pits 30 feet from the nearest through lane and 20 feet from the pavement edge;
drawings sealed by a Texas professional engineer who certifies federal and
state compliance. Distances in feet. -/
def sec19_otherOk (casedAndVentedOrEquivalent : Bool) (pitFromLaneFt pitFromPavementFt : Nat)
    (peSealedAndCertified : Bool) : Bool :=
  casedAndVentedOrEquivalent && 30 ≤ pitFromLaneFt && 20 ≤ pitFromPavementFt && peSealedAndCertified

/-- Sec 19 (HCFCD): at least the Applicable Criteria depth, based on the
ultimate depth of the drainage facility HCFCD determines (parameter). -/
def sec19_hcfcdOk (criteriaMinDepthIn depthIn : Nat) : Bool := criteriaMinDepthIn ≤ depthIn

/-! ### Which depth rule governs a crossing of an HC road -/

/-- The depth rules the Rules have for crossing an HC road. -/
inductive DepthRule where
  /-- Sec 16(I) ¶2: 4 ft / 2 ft. -/
  | utility
  /-- Sec 19: 6 ft / 3 ft. -/
  | highPressure
  /-- Sec 18 ¶1: 25 ft. -/
  | permanent
  /-- No depth rule reaches the line. -/
  | none
  deriving DecidableEq, Repr

/-- Read literally: Sec 16 excludes High Pressure Pipelines and Permanent
Utilities; Sec 19 says "Should pipelines meet the definition of Permanent
Utilities those requirements shall govern"; Sec 18 lets a Permanent Utility
meeting Condition I or II "meet the installation standards of Utilities" —
the Sec 16 standards, which by their own terms do not reach a High Pressure
Pipeline. -/
def governingRule (hpp perm condition : Bool) : DepthRule :=
  if perm then
    if condition then (if hpp then .none else .utility) else .permanent
  else if hpp then .highPressure else .utility

/-- Check a crossing against a rule. -/
def DepthRule.ok (c : Crossing) : DepthRule → Bool
  | .utility => sec16_crossingDepthOk c
  | .highPressure => sec19_crossingDepthOk c
  | .permanent => sec18_depthOk c.crown c.top
  | .none => true

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(41, "Sec_1_Authority_To_Adopt_Rules_Under_This_Subchapter"), (41, "Sec_2_Jurisdiction"),
   (41, "Sec_4_Construction_Of_Rules"), (41, "Sec_5_Definitions"),
   (41, "Sec_6_Right-Of-Entry_To_County_Or_HCFCD_Row"),
   (41, "Sec_7_Construction_Drawing_Submittals"), (41, "Sec_8_Traffic_Control"),
   (41, "Sec_9_Sealing_Of_Construction_Drawings"), (41, "Sec_10_Certificates,_Fees_And_Bonds"),
   (41, "Sec_11_Emergency_Repairs"), (41, "Sec_12_Interference_With_Use_Of_The_Row"),
   (41, "Sec_13_Trenching"), (41, "Sec_14_Use_Of_The_Roadway"),
   (41, "Sec_15_Notification_Prior_To_Work"), (41, "Sec_16_Utilities"),
   (41, "Sec_17_Utility_Poles"), (41, "Sec_18_Permanent_Utilities"),
   (41, "Sec_19_High_Pressure_Pipelines")]

#guard countyCitesExist countyCites

/-- The state sections Sec 1 names that are in the corpus. -/
def cites : List (Code × String) := [(.WA, "49.211"), (.TN, "373.101")]

#guard citesExist cites

/-! ### Definitions -/

/-- 60 psi is high pressure; 59 is not. -/
theorem hpp_threshold : highPressure 60 = true ∧ highPressure 59 = false := by decide

/-- Turn lanes are Facilities; single-family service taps are not (Sec 5). -/
theorem facility_examples :
    isFacility .turnLane = true ∧ isFacility .singleFamilyServiceTap = false ∧
      isFacility .drivewayCulvert = false := by decide

/-- TxDOT-operated frontage roads are never ROW, whatever else is true (Sec 5). -/
theorem txdot_frontage_not_row (v t : Bool) : isROW v t true = false := by
  cases v <;> cases t <;> rfl

/-- A listed example is permanent even if it could be moved in a week: the
30-day test only adds to the list (Sec 5). -/
theorem listed_is_permanent (l : Line) (r : Bool) (h : listedPermanent l = true) :
    isPermanent l r = true := by
  simp [isPermanent, h]

/-- The diameter thresholds are strict: a 3-inch gas line, 6-inch water line,
12-inch sewer and 18-inch pole are not listed; one inch more is. -/
theorem permanent_edges :
    listedPermanent (.gas 3) = false ∧ listedPermanent (.gas 4) = true ∧
      listedPermanent (.water 6) = false ∧ listedPermanent (.water 7) = true ∧
      listedPermanent (.sanitarySewer 12) = false ∧ listedPermanent (.sanitarySewer 13) = true ∧
      listedPermanent (.pole 18 50) = false ∧ listedPermanent (.pole 19 40) = true := by decide

/-! ### Entry and Certificates -/

/-- Without a Certificate, only HC/HCFCD staff, their contractors working to
approved drawings, or Work that does not touch the soil may enter (Sec 6). -/
theorem no_certificate_no_soil_work (e : Entry) (h₁ : e.certificateIssued = false)
    (h₂ : e.disturbsSoil = true) (h₃ : e.hcOrHcfcdEmployee = false)
    (h₄ : e.countyContractorPerApprovedDrawings = false) : sec6_mayEnter e = false := by
  simp [sec6_mayEnter, h₁, h₂, h₃, h₄]

/-- No Certificate without the fee (Sec 7, Sec 10 ¶5), whatever else is in order. -/
theorem no_fee_no_certificate (a : Application) (h : a.feePaid = false) : sec7_mayIssue a = false := by
  simp [sec7_mayIssue, h]

/-- A perpetual bond on file stands in for the Table 1 bond (Sec 10 ¶4). -/
theorem perpetual_bond_suffices (a : Application) (h : a.perpetualBondOnFile = true) :
    bondOk a = true := by
  simp [bondOk, h]

/-- HC issues every Certificate, also for HCFCD and HCTRA ROW (Sec 7). -/
theorem hc_issues_all (o : Owner) : certificateIssuer o = .countyEngineer := rfl

/-! ### Emergencies -/

/-- **Sec 11 cannot be "immediate" on HCTRA ROW.** The 48-hour call to HCTRA
Maintenance must precede construction even for an Emergency Repair. -/
theorem hctra_emergency_waits_48_hours (e : Emergency) (h : e.owner = .hctra)
    (hs : sec11_mayStart e = true) : 48 ≤ e.hctraCallLeadHours := by
  simp [sec11_mayStart, sec11_hctraCallOk, h] at hs
  exact hs.2

/-- On HC ROW the form is not needed before starting; the call rule does not apply. -/
theorem hc_emergency_can_start_now (e : Emergency) (h : e.owner = .hc)
    (hw : e.warningDevicesInPlace = true) : sec11_mayStart e = true := by
  simp [sec11_mayStart, sec11_hctraCallOk, h, hw]

/-- HCTRA ROW needs no Emergency Work Form (Sec 11 ¶2). -/
theorem hctra_no_form (nb : Nat → Nat) (e : Emergency) (h : e.owner = .hctra) :
    sec11_formOk nb e = true := by
  simp [sec11_formOk, h]

/-! ### Interference and the roadway -/

/-- The toll deadline is 30 times shorter than the general one (Sec 12). -/
theorem toll_deadline_shorter : sec12_alterDeadlineHours false = 30 * sec12_alterDeadlineHours true := rfl

/-- No Monument may ever be placed in a corner cut-back (Sec 12 ¶5). -/
theorem no_monument_in_cutback (p : Placement) (h₁ : p.isMonument = true)
    (h₂ : p.inCornerCutBack = true) : sec12_placementOk p = false := by
  simp [sec12_placementOk, h₁, h₂]

/-- Rubber-tired equipment where there is another method is still barred from
the traveled surface (Sec 14). -/
theorem other_method_bars_equipment (e : Equipment) (h₁ : e.onTraveledSurface = true)
    (h₂ : e.noOtherMethod = false) : sec14_ok e = false := by
  simp [sec14_ok, h₁, h₂]

/-! ### Notification -/

/-- Monday–Friday business days, no holidays (day 0 is a Monday). -/
def weekdays (d : Nat) : Bool := d % 7 < 5

/-- **The HC and HCTRA 48-hour notices count differently (Sec 15).** Notice at
9 am Friday (day 4, hour 105) for a start at 9 am the next Monday (hour 177):
72 clock hours, enough for HCTRA and HCFCD, but only 24 business hours, short
for HC ROW. -/
theorem friday_notice_differs :
    sec15_ok weekdays .hctra true 105 177 = true ∧ sec15_ok weekdays .hc true 105 177 = false := by
  decide

/-- The same Friday notice is good for HC ROW from 9 am Tuesday (hour 201). -/
example : sec15_ok weekdays .hc true 105 201 = true := by decide

/-- Business hours never exceed clock hours, so the HC notice is always at
least as long as the HCTRA one. -/
theorem businessHours_le (b : Nat → Bool) (n s : Nat) : businessHours b n s ≤ s - n := by
  unfold businessHours
  exact Nat.le_trans (List.length_filter_le _ _) (by simp)

theorem hc_notice_implies_plain (b : Nat → Bool) (n s : Nat) (h : sec15_hcOk b true n s = true) :
    sec15_plain48Ok n s = true := by
  have := businessHours_le b n s
  simp [sec15_hcOk, sec15_plain48Ok] at h ⊢
  omega

/-! ### Utility depths -/

/-- When the ditch bottom is no more than 2 feet below the crown, the crown
rule is the binding one (Sec 16 ¶2: "the greater of"). -/
theorem crown_rule_governs (c : Crossing) (h : c.crown ≤ c.ditchBottom + 24) :
    sec16_crossingDepthOk c = (decide (c.top + 48 ≤ c.crown)) := by
  simp only [sec16_crossingDepthOk, Nat.add_zero]
  by_cases h' : c.top + 48 ≤ c.crown <;> simp [h'] <;> omega

/-- And when the ditch is deeper than that, the ditch rule binds. -/
theorem ditch_rule_governs (c : Crossing) (h : c.ditchBottom + 24 ≤ c.crown) :
    sec16_crossingDepthOk c = (decide (c.top + 24 ≤ c.ditchBottom)) := by
  simp only [sec16_crossingDepthOk, Nat.add_zero]
  by_cases h' : c.top + 24 ≤ c.ditchBottom <;> simp [h'] <;> omega

/-- The 1½:1 slope: 3 up over 4.5 across is the boundary — 2 up over 3 across
is not steeper, 2 up over 2 across is (Sec 16 ¶5). -/
theorem slope_edges : steeperThan1_5to1 2 3 = false ∧ steeperThan1_5to1 2 2 = true := by decide

/-- **Sec 19 measures from the bottom of the pipe.** A 24-inch High Pressure
Pipeline with its top 4 feet below the crown and 3 feet below the ditch
"meets" the 6-ft and 3-ft rules, while an ordinary 24-inch Utility would need
its top at 4 feet anyway: the High Pressure rule buys nothing here. -/
theorem hpp_measured_from_bottom :
    let c : Crossing := { crown := 200, ditchBottom := 188, top := 152, diameter := 24 }
    sec19_crossingDepthOk c = true ∧ c.crown - c.top = 48 := by decide

/-- Measured from the top, the same pipe would fail the 6-foot rule. -/
example : (152 + 72 ≤ 200) = False := by decide

/-- For a line with no diameter recorded, the High Pressure rule is stricter
than the Utility rule. -/
theorem hpp_stricter (c : Crossing) (h : c.diameter = 0) (hp : sec19_crossingDepthOk c = true) :
    sec16_crossingDepthOk c = true := by
  simp [sec19_crossingDepthOk, sec16_crossingDepthOk, hppMeasuredPoint, h] at hp ⊢
  omega

/-- Ordinary lines get Sec 16; High Pressure Pipelines Sec 19; Permanent
Utilities Sec 18 unless a Condition is met. -/
theorem governing_rules :
    governingRule false false false = .utility ∧ governingRule true false false = .highPressure ∧
      governingRule false true false = .permanent ∧ governingRule true true false = .permanent ∧
      governingRule false true true = .utility := by decide

/-- **A permanent High Pressure Pipeline under Condition I or II falls out of
every depth rule.** Sec 19 sends it to Sec 18, Sec 18 sends it to the Sec 16
Utility standards, and Sec 16 excludes High Pressure Pipelines. Even a pipe at
the crown passes. -/
theorem permanent_hpp_under_condition_has_no_depth_rule :
    governingRule true true true = .none ∧
      (governingRule true true true).ok { crown := 100, ditchBottom := 100, top := 100 } = true := by
  decide

/-- The 25-foot Permanent Utility rule implies the Utility crown rule. -/
theorem permanent_implies_crown (c : Crossing) (h : sec18_depthOk c.crown c.top = true) :
    c.top + 48 ≤ c.crown := by
  simp [sec18_depthOk] at h
  omega

/-! ### Poles -/

/-- **Sec 17's numbers agree.** One foot plus eighteen inches is the 2'6"
obstruction limit: every pole meeting the first sentence meets the second. -/
theorem pole_obstruction_consistent (o d : Nat) (h : sec17_poleOk o d = true) :
    sec17_obstructionOk o d = true := by
  simp [sec17_poleOk, sec17_obstructionOk] at h ⊢
  omega

/-- The obstruction limit is tight: a 1-foot offset with an 18-inch pole is
exactly 30 inches. -/
example : sec17_obstructionOk 12 18 = true ∧ sec17_obstructionOk 12 19 = false := by decide

/-- A pole that is a Permanent Utility by diameter (over 18 inches) is barred
from HC ROW unless a signal or lighting structure (Secs 5, 18). -/
theorem fat_pole_barred (d h : Nat) (hd : 18 < d) :
    listedPermanent (.pole d h) = true ∧ sec18_poleAllowed d false = false := by
  simp [listedPermanent, sec18_poleAllowed]
  omega

/-- **A tall thin pole is a Permanent Utility yet allowed.** A 60-foot pole 16
inches at the base is listed as permanent (over 50 feet) but Sec 18 ¶4 bars
only poles over 18 inches. -/
theorem tall_thin_pole_allowed :
    listedPermanent (.pole 16 60) = true ∧ sec18_poleAllowed 16 false = true := by decide

/-- Utility Poles are barred from HCFCD ROW (Sec 17). -/
theorem no_poles_hcfcd : sec17_hcfcdOk .hcfcd = false := rfl

/-! ### Network Nodes -/

/-- **The two Network Node height rules differ.** A node that raises an
existing pole by 5 feet qualifies for the Utility standards (raise ≤ 10 ft)
but sits 5 feet above the pole, over the 3-foot limit. -/
theorem node_height_rules_differ :
    let n : Node :=
      { onExistingPole := true, poleHeightIncreaseIn := 60, enclosureCuFt := 4,
        aboveStructureIn := 60, protrusionIn := 12, otherEquipmentCuFt := 10,
        otherEquipmentProtrusionIn := 12 }
    nodeQualifies n false = true ∧ nodeSizeOk n = false := by decide

/-- Ground enclosures are capped at 3'6" in every direction. -/
example : nodeSizeOk
    { onExistingPole := true, poleHeightIncreaseIn := 0, enclosureCuFt := 6, aboveStructureIn := 36,
      protrusionIn := 24, otherEquipmentCuFt := 28, otherEquipmentProtrusionIn := 24,
      ground := some (42, 42, 43) } = false := by decide

/-! ### Toll clearances -/

/-- Five feet from structures and two from Tolling Facilities: four feet and
two feet fails, five and two passes (Secs 16(II), 18, 19). -/
example : tollClearancesOk 48 24 = false ∧ tollClearancesOk 60 24 = true := by decide

/-! ### Worked cases -/

-- Crown at 100 in, ditch bottom at 60 in: the ditch rule needs the top at 36 in or lower.
example : sec16_crossingDepthOk { crown := 100, ditchBottom := 60, top := 36 } = true ∧
    sec16_crossingDepthOk { crown := 100, ditchBottom := 60, top := 37 } = false := by decide
-- A County Engineer requirement of one more foot moves the line.
example : sec16_crossingDepthOk { crown := 100, ditchBottom := 60, top := 36 } 12 = false := by decide
/-- An Emergency Repair on HC ROW starting Monday (day 0), form on Tuesday at `m`
minutes after midnight, drawings on day `dd`. -/
def mondayEmergency (m dd : Nat) : Emergency :=
  { owner := .hc, startDay := 0, formSubmitted := true, formDay := 1, formMinute := m,
    hctraCallLeadHours := 0, warningDevicesInPlace := true, drawingsDay := dd }

-- Form by 3:59 pm Tuesday is on time; 4:00 pm is late.
example : sec11_formOk (· + 1) (mondayEmergency 959 5) = true ∧
    sec11_formOk (· + 1) (mondayEmergency 960 5) = false := by decide
-- Drawings on day 5 after a day-0 start are on time; day 6 is late.
example : sec11_drawingsOk (mondayEmergency 0 5) = true ∧
    sec11_drawingsOk (mondayEmergency 0 6) = false := by decide

/-- Weep holes at the given spacing, 6 in deep and 12 in wide. -/
def weep (spacing : Nat) : WeepHoles :=
  { spacingFt := spacing, atAllLowPlaces := true, depthBelowShoulderIn := 6, widthIn := 12,
    drainsToDitch := true }

-- Every 200 ft passes; 201 ft fails.
example : sec13B_ok (weep 200) = true ∧ sec13B_ok (weep 201) = false := by decide
-- A 30-inch shrub in a corner cut-back passes; 31 inches fails.
example : sec12_placementOk { isMonument := false, heightIn := 30, inCornerCutBack := true, onHcfcdRow := false } = true ∧
    sec12_placementOk { isMonument := false, heightIn := 31, inCornerCutBack := true, onHcfcdRow := false } = false := by
  decide

end TxLaw.Harris.Rules.RoadsRightOfWay
