import TxLaw.Harris.Rules.Infrastructure

/-!
# Harris County Code ch. 42, Subchapter 42A, Appendices A–K

The appendices to the *Regulations of Harris County, Texas for the Approval
and Acceptance of Infrastructure*: required plat certificates (A), notary
acknowledgment formats (B), the graphic requirements for plans taken from the
City of Houston Design Manual, chapter 3 (C), the standard construction notes
(D–G), the Region 3 intensity–duration coefficients (H), benchmark standards
(J) and public street naming (K). Appendix I (a drawing) has no text in the
data and is not read here. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – certificates, signers, plan sheets, notes, suffixes.
2. **The text, clause by clause** – each appendix as predicates over what a
   plat, plan set or street name contains.
3. **Statements and proofs**.

This file imports `TxLaw.Harris.Rules.Infrastructure` to check the notes
against §§ 6.02, 7.02, 7.03 and 7.05.

**Units.** Lengths in whole feet or inches as each definition says; scales as
feet per inch (`20` is 1" = 20'); elevation differences in hundredths of a
foot; coefficients in Appendix H in ten-thousandths (`e`) and hundredths (`b`,
`d`); survey accuracy in millimetres; hours and days whole.

Findings stated as theorems:
* Appendix F note 3 laps new bars to old "with eighteen (18) inch laps";
  § 7.03 requires 22 in for #4 and 24 in for #5 bars (`turn_lane_laps_short`).
* Appendix F's median nose matches § 7.05 (`nose_matches_705`), and its 8 in,
  4500 psi turn lane concrete meets every Table 7-2 row's thickness and
  strength (`turn_lane_concrete_meets_table72`).
* Appendix D note 3's 20 ft side-lot easement equals § 6.02's minimum
  storm sewer easement (`side_lot_easement_matches_602`).
* Appendix C: the minor-street scale 1" = 40' adds nothing, because the scales
  are minimums and 1" = 50' is allowed (`forty_scale_redundant`).
* Appendix H: `e` and `d` fall steadily as the return period grows, but `b`
  for the 100-year storm (60.66) is below the 50-year value (61.00)
  (`b_not_monotone`); the appendix gives the coefficients but not the
  equation that uses them.
* Appendix K says "to meet the three principles outlined above" after six
  (`principles_count`); "Expressway" is in two suffix lists, each saying
  "only", so it needs both (`expressway_needs_both`); a new street extending an
  existing one must keep its name, but must change it at a 90-degree turn
  (`extension_turn_conflict`), and a non-public street extending a public one
  must not share its name (`private_extension_conflict`).
* Appendix B prints the "STATE OF TEXAS / COUNTY OF HARRIS" venue only on the
  first two forms (`venue_only_on_two_forms`).
* Appendix A is headed for property "Not Within A Municipality's ETJ" but its
  first dedication names "the City (name of city)" (`city_named_outside_etj`).

Other oddities, noted where they occur: Appendix A's surveyor is a "Registered
Professional Licensed Surveyor" and Appendix J's a "Texas State Registered
Professional Land Surveyor"; Appendix A cites a "Federal Insurance Rate Map";
Appendix J calls GEOID 99 an "ellipsoid model" and ties elevations to the FIRM
"effective June 18, 2007" while § 8 and Appendix A speak of the current or
effective map; Appendix C, adopted from the City of Houston, leaves approvals
with the "City Engineer" and "City project manager"; Appendix D note 8 says
"TMUCD"; Appendix F note 12 cites the "Manual on Uniform Traffic Control
Devices" without "Texas"; Appendices D and F end "PLEASE ADD ALL NOTES CIRCLED
IN RED" though D is titled notes "TO BE ON ALL PROJECTS".

Not modelled: the drawings and figures (Figures 3.1–3.3, Appendix I), and the
Houston Design Manual, specifications and standard drawings the notes adopt.
This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.RoadsAppendices

open TxLaw TxLaw.Rules TxLaw.Harris.Rules
open TxLaw.Harris.Rules.Infrastructure (StreetClass easementWidth medianNoseOk lapMin table72)

/-! ## Appendix A Required certificates -/

/-- Appendix A: the floodplain status certification on a plat. -/
inductive FloodplainStatus where
  /-- "the buildable areas for all residential lots are outside ... the 100-Year Floodplain". -/
  | outside
  /-- "... are proposed to be outside, based on engineering plans and specifications". -/
  | proposedOutside
  /-- "the buildable areas for all or some of the residential lots are located within the 100-year floodplain". -/
  | someOrAllWithin
  deriving DecidableEq, Repr

/-- The floodplain certificate on a plat, Appendix A. -/
structure FloodplainCertificate where
  status : FloodplainStatus
  bySurveyor : Bool
  firmPanelNumber : Bool
  firmEffectiveDate : Bool
  deriving Repr

/-- What a plat under Appendix A shows. -/
structure Plat where
  /-- Width of the public drainage easement each side of the centerline of
  natural drainage courses, feet. -/
  drainageEasementEachSideFt : Nat
  /-- Covenant keeping drainage ways clear of fences, buildings, planting and
  obstructions, with no direct drainage except by an approved structure. -/
  drainageWayCovenant : Bool
  /-- Certification of compliance with the Harris County Road Law § 31-C and
  Court-adopted regulations. -/
  roadLawCertification : Bool
  floodplainCertificate : Option FloodplainCertificate
  /-- The Floodplain Easement dedicatory language is shown. -/
  floodplainEasementLanguage : Bool
  countyEngineerCertificate : Bool
  clerkApprovalCertificate : Bool
  clerkFilingCertificate : Bool
  deriving Repr

/-- Appendix A: the drainage easement is "a strip of land fifteen (15) feet wide
on each side of the center line". -/
def drainageEasementOk (p : Plat) : Bool := p.drainageEasementEachSideFt ≥ 15

/-- Appendix A: the floodplain certificate must match the facts: within the
floodplain if any residential buildable area is within it; and refer to the
FIRM panel and effective date. -/
def floodplainCertificateOk (anyBuildableWithin : Bool) : Option FloodplainCertificate → Bool
  | none => false
  | some c =>
    c.bySurveyor && c.firmPanelNumber && c.firmEffectiveDate &&
      (if anyBuildableWithin then c.status == .someOrAllWithin else c.status != .someOrAllWithin)

/-- Appendix A: "Floodplain easement dedicatory language must be shown on the
plat if a Floodplain Easement is required in accordance with Section 4.07". -/
def floodplainEasementLanguageOk (easementRequired407 : Bool) (p : Plat) : Bool :=
  !easementRequired407 || p.floodplainEasementLanguage

/-- All of Appendix A. -/
def platCertificatesOk (anyBuildableWithin easementRequired407 : Bool) (p : Plat) : Bool :=
  drainageEasementOk p && p.drainageWayCovenant && p.roadLawCertification &&
    floodplainCertificateOk anyBuildableWithin p.floodplainCertificate &&
    floodplainEasementLanguageOk easementRequired407 p &&
    p.countyEngineerCertificate && p.clerkApprovalCertificate && p.clerkFilingCertificate

/-- Appendix A covenant: abutting property "shall not be permitted to drain
directly into this easement except by means of an approved drainage
structure". -/
def directDrainageOk (intoEasement viaApprovedStructure : Bool) : Bool :=
  !intoEasement || viaApprovedStructure

/-- Appendix A: a Floodplain Easement "may be abandoned by Harris County
Commissioners Court if the buildable area of a residential lot is determined to
be outside the 100-year floodplain by submitting County Engineer's Form 1226,
with the applicable documentation and fee". The fee amount is set elsewhere;
only payment matters here. -/
def easementMayBeAbandoned (determinedOutside form1226 documentation feePaid : Bool) : Bool :=
  determinedOutside && form1226 && documentation && feePaid

/-- Appendix A's heading: the certificates are for property "Not Within A
Municipality's ETJ". -/
def appendixAAppliesInEtj : Bool := false

/-- Appendix A's first dedication gives "the City (name of city), Harris County,
or any other governmental agency" the right to enter. -/
def dedicationNamesCity : Bool := true

/-! ## Appendix B Notary formats -/

/-- Kinds of signer Appendix B provides for. -/
inductive Signer where
  | naturalPerson | attorneyInFact | partnership | corporation | representative
  deriving DecidableEq, Repr

/-- Blanks a form must fill. -/
inductive Blank where
  | date | signerName | principalName | partnershipName | officerTitle | corporationName
  | incorporationState | representativeTitle | representedEntity
  deriving DecidableEq, Repr

/-- Appendix B: the blanks each form contains. -/
def requiredBlanks : Signer → List Blank
  | .naturalPerson => [.date, .signerName]
  | .attorneyInFact => [.date, .signerName, .principalName]
  | .partnership => [.date, .signerName, .partnershipName]
  | .corporation => [.date, .signerName, .officerTitle, .corporationName, .incorporationState]
  | .representative => [.date, .signerName, .representativeTitle, .representedEntity]

/-- Appendix B prints "STATE OF TEXAS / COUNTY OF HARRIS" on the first two
forms only. -/
def venuePrinted : Signer → Bool
  | .naturalPerson | .attorneyInFact => true
  | _ => false

/-- An acknowledgment as completed. -/
structure Acknowledgment where
  signer : Signer
  filled : List Blank
  venue : Bool
  notarySignature : Bool
  /-- "NOTARY PUBLIC in and for The State of Texas". -/
  notaryTitle : Bool
  deriving Repr

/-- Appendix B: the acknowledgment follows its form. -/
def Acknowledgment.ok (a : Acknowledgment) : Bool :=
  (requiredBlanks a.signer).all a.filled.contains && a.notarySignature && a.notaryTitle &&
    (!venuePrinted a.signer || a.venue)

/-! ## Appendix C Graphic requirements (Houston Design Manual ch. 3) -/

/-- Appendix C 3.04: "Provide a cover sheet for projects involving three or
more design plans (excluding standard City of Houston detail sheets)". -/
def coverSheetRequired (designPlansExcludingStandardDetails : Nat) : Bool :=
  designPlansExcludingStandardDetails ≥ 3

/-- A cover sheet lists sheet numbers and titles, an area key map and a
vicinity map, and shows the service area (here, or on an area map). -/
structure CoverSheet where
  sheetNumbersAndTitles : Bool
  areaKeyMap : Bool
  vicinityMap : Bool
  deriving Repr

def CoverSheet.ok (c : CoverSheet) : Bool := c.sheetNumbersAndTitles && c.areaKeyMap && c.vicinityMap

/-- Final plan media, 3.04. -/
inductive Medium where
  | indiaInkOnMylar | caddOnMylarNonWaterInk | other
  deriving DecidableEq, Repr

/-- 3.04: final plans on India ink/mylar or CADD/mylar with non-water based
ink; no adhesive-backed material, except stick-ons approved for a minor
correction during final review. -/
def finalMediaOk (m : Medium) (adhesive approvedMinorCorrection : Bool) : Bool :=
  m != .other && (!adhesive || approvedMinorCorrection)

/-- 3.04: "Draw key overall layouts to a minimum scale of 1" = 200'." -/
def keyLayoutScaleOk (feetPerInch : Nat) : Bool := feetPerInch ≤ 200

/-- 3.04: special structure details "drawn with vertical and horizontal scales
equal to each other". -/
def specialDetailScaleOk (h v : Nat) : Bool := h == v

/-- Flow direction of a sewer or primary outfall ditch on a sheet. -/
inductive Flow where
  | westToEast | southToNorth | eastToWest | northToSouth
  deriving DecidableEq, Repr

/-- 3.04: a north arrow on all sheets, oriented to the top or to the right,
waived for a storm or sanitary sewer or primary outfall ditch flowing west to
east or south to north. -/
def northArrowRequired (sewerOrOutfallFlow : Option Flow) : Bool :=
  match sewerOrOutfallFlow with
  | some .westToEast | some .southToNorth => false
  | _ => true

/-- Street kinds for 3.04's plan scales. -/
inductive ScaleClass where
  /-- Major thoroughfares, streets with esplanades over 400 ft long, special intersections. -/
  | majorOrSpecial
  | minorOrResidential
  deriving DecidableEq, Repr

/-- Does an esplanade street count as `majorOrSpecial`? "over 400 feet". -/
def esplanadeIsSpecial (lengthFt : Nat) : Bool := lengthFt > 400

/-- 3.04: plan/profile scales (horizontal, vertical feet per inch); "Scales ...
above are minimum; larger scales may be used", so fewer feet per inch is
always allowed. -/
def scaleOk : ScaleClass → Nat → Nat → Bool
  | .majorOrSpecial, h, v => h ≤ 20 && v ≤ 2
  | .minorOrResidential, h, v => (h ≤ 20 && v ≤ 2) || (h ≤ 50 && v ≤ 5) || (h ≤ 40 && v ≤ 4)

/-- What every plan and profile sheet carries, 3.04. -/
structure Sheet where
  standardTitleBlock : Bool
  benchmarkElevationAndDescription : Bool
  peSealDateSignature : Bool
  northArrowShown : Bool
  /-- Match lines kept out of cross street intersections and their right-of-way. -/
  matchLinesClear : Bool
  deriving Repr

def Sheet.ok (needsArrow : Bool) (s : Sheet) : Bool :=
  s.standardTitleBlock && s.benchmarkElevationAndDescription && s.peSealDateSignature &&
    (!needsArrow || s.northArrowShown) && s.matchLinesClear

/-- 3.04: cross street details shown "20-foot minimum distance outside the
primary roadway right-of-way". Feet. -/
def crossStreetDetailOk (ft : Nat) : Bool := ft ≥ 20

/-- 3.04: natural ground profiles. Private projects: centerline unless a
difference of 0.50 ft or more between the right-of-way or easement lines, then
dual; City projects: each right-of-way line. Hundredths of a foot. -/
def dualProfilesRequired (cityProject : Bool) (differenceHundredths : Nat) : Bool :=
  cityProject || differenceHundredths ≥ 50

/-- 3.04: utilities "four inches in diameter or larger" in profile view; all
utilities, any size, in plan view. Inches. -/
def showInProfile (diameterIn : Nat) : Bool := diameterIn ≥ 4
def showInPlan (_diameterIn : Nat) : Bool := true

/-- 3.04: "A copy of the final plat for new development shall be included with
the final design plans". -/
def finalSubmittalOk (newDevelopment finalPlatIncluded : Bool) : Bool :=
  !newDevelopment || finalPlatIncluded

/-- 3.05 graphic standards: existing improvements in lower case with a No. 0
pen, proposed in upper case with a No. 3 pen (at 1" = 20'). (upper case?, pen). -/
def lettering (proposed : Bool) : Bool × Nat := if proposed then (true, 3) else (false, 0)

/-! ## Appendix D Construction notes, all projects -/

/-- The ten notes "TO BE ON ALL PROJECTS". -/
inductive NoteD where
  | houstonDesignManual | rcpC76ClassIII | sideLotRcpEasement20 | altBackfill54
  | stubOutsBrick8 | notice24Phone48Written | pavingPerRegulations | tmutcd
  | floodplainPermits | rightOfWayNotifications
  deriving DecidableEq, Repr

def allNotesD : List NoteD :=
  [.houstonDesignManual, .rcpC76ClassIII, .sideLotRcpEasement20, .altBackfill54, .stubOutsBrick8,
   .notice24Phone48Written, .pavingPerRegulations, .tmutcd, .floodplainPermits, .rightOfWayNotifications]

def notesDOk (onPlans : List NoteD) : Bool := allNotesD.all onPlans.contains

/-- Note 3: side lot easements for storm sewers "minimum twenty (20) foot
wide". Feet. -/
def sideLotEasementOk (ft : Nat) (rcp : Bool) : Bool := rcp && ft ≥ 20

/-- Note 4: the alternative to cement stabilized sand is for "pipes fifty-four
(54) inch and larger". Inches. -/
def altBackfillAllowed (diameterIn : Nat) : Bool := diameterIn ≥ 54

/-- Note 4: lifts of eight inches, 95 % standard proctor, tests "at one hundred
(100) foot intervals on each lift", and cement-stabilized sand still to one
foot above the pipe. -/
def altBackfillOk (diameterIn liftIn proctorPct testIntervalFt : Nat) (cssToOneFootAbove : Bool) : Bool :=
  altBackfillAllowed diameterIn && liftIn ≤ 8 && proctorPct ≥ 95 && testIntervalFt ≤ 100 &&
    cssToOneFootAbove

/-- Note 5: stub-outs "plugged with eight (8) inch brick walls unless otherwise
noted". Inches. -/
def stubOutOk (brickIn : Nat) (otherwiseNoted : Bool) : Bool := otherwiseNoted || brickIn ≥ 8

/-- Notes D6 and F9: 24 hours by telephone and 48 hours in writing before
construction starts. Hours. -/
def startNoticeOk (phoneHoursAhead writtenHoursAhead : Nat) : Bool :=
  phoneHoursAhead ≥ 24 && writtenHoursAhead ≥ 48

/-- Note 9: floodplain permits "prior to starting construction". Days. -/
def floodplainPermitTimely (permitDay startDay : Nat) : Bool := permitDay ≤ startDay

/-! ## Appendix E Utilities and paving in public right-of-way -/

/-- Appendix E: a Notification from the Permits Office is required for work in
Harris County right-of-way; "The project must be approved prior to obtaining
the required Notification", and the Notification "must be obtained separately
from site development permit package". -/
def rowWorkMayStart (inCountyRow projectApproved notificationSeparate : Bool) : Bool :=
  !inCountyRow || (projectApproved && notificationSeparate)

/-! ## Appendix F Esplanade openings and turn lanes -/

/-- Note 1: noses "six inches (6") thick ... a minimum of six feet (6') deep
... curbs ... at least four feet (4') in width face to face". Inches. -/
def noseOkF (thickIn deepIn widthIn : Nat) : Bool := thickIn ≥ 6 && deepIn ≥ 72 && widthIn ≥ 48

/-- Note 3: saw-cut 1-1/2 in deep (or full depth), exposing at least 24 in of
bars, new bars tied "with eighteen (18) inch laps". Inches; sawcut in
hundredths of an inch. -/
def tieInOk (sawcutHundredths exposedIn lapIn : Nat) (fullDepth : Bool) : Bool :=
  (fullDepth || sawcutHundredths ≥ 1_50) && exposedIn ≥ 24 && lapIn ≥ 18

/-- Note 3's lap length. -/
def lapF : Nat := 18

/-- Note 4: concrete at least 8 in, 5.0 sacks per cubic yard, 4500 psi at 28
days, and never thinner than existing pavement. Inches; tenths of a sack. -/
def turnLaneConcreteOk (thickIn sacksTenths psi existingIn : Nat) : Bool :=
  thickIn ≥ max 8 existingIn && sacksTenths ≥ 50 && psi ≥ 4500

/-- Note 5: asphalt turn lanes "minimum two (2) inches H.M.A.C. with ten (10)
inch base", overlaid full width between transitions. Hundredths of an inch. -/
def turnLaneAsphaltOk (surface base : Nat) (fullWidthOverlay : Bool) : Bool :=
  surface ≥ 2_00 && base ≥ 10_00 && fullWidthOverlay

/-- Note 6: subgrade at least 6 in for asphalt, 8 in for concrete, compacted to
95 % standard proctor at ±2 % moisture (or cement stabilized sand). Moisture
offset in tenths of a percent from optimum, signed as (above?, amount). -/
def turnLaneSubgradeOk (concrete : Bool) (depthIn proctorPct moistureOffTenths : Nat) (css : Bool) : Bool :=
  css || (depthIn ≥ (if concrete then 8 else 6) && proctorPct ≥ 95 && moistureOffTenths ≤ 20)

/-- Note 7: concrete left turn slots slope "a minimum of 1/8 inch per foot".
Eighths of an inch per foot. -/
def slotSlopeOk (eighthsPerFt : Nat) : Bool := eighthsPerFt ≥ 1

/-- Note 8: sewers "under or within one (1) foot of proposed or future
pavement" are backfilled with 1-1/2 sack cement stabilized sand. Inches from
pavement (0 if under). -/
def cssBackfillRequired (inchesFromPavement : Nat) : Bool := inchesFromPavement ≤ 12

/-- Note 10: laboratory certifications. Concrete work: subgrade, compressive
strength, in-place core; asphalt work: sieve test, subgrade and base
compaction. -/
inductive LabCert where
  | subgrade | compressiveStrength | inPlaceCore | sieve | baseCompaction
  deriving DecidableEq, Repr

def labCertsRequired (asphalt : Bool) : List LabCert :=
  if asphalt then [.sieve, .subgrade, .baseCompaction] else [.subgrade, .compressiveStrength, .inPlaceCore]

/-- Note 2: in Precinct 3, contact Parks Administration "two (2) weeks prior to
construction" for tree and landscaping relocation. Days. -/
def precinct3ContactOk (inPrecinct3 : Bool) (daysBefore : Nat) : Bool := !inPrecinct3 || daysBefore ≥ 14

/-- Notes 13–14: SD-1 and the Pavement Marking Detail are part of the plans. -/
def standardDrawingsIncluded (sd1 pavementMarking : Bool) : Bool := sd1 && pavementMarking

/-! ## Appendix G Floodplain notes -/

/-- Appendix G's two notes go on "ALL PROJECTS LOCATED IN THE 1% (100-YEAR)
FLOODPLAIN AND .2% (500-YEAR) FLOODPLAIN". Read as either. -/
def notesGRequired (in100 in500 : Bool) : Bool := in100 || in500

/-! ## Appendix H Intensity–duration coefficients, Region 3 -/

/-- Annual exceedance probabilities in the table, by return period (years). -/
def returnPeriods : List Nat := [2, 5, 10, 25, 50, 100, 500]

/-- Region 3 coefficients (e in ten-thousandths, b in hundredths of an inch,
d in hundredths of a minute), Appendix H. The appendix does not print the
intensity equation they belong to. -/
def region3 : Nat → Option (Nat × Nat × Nat)
  | 2 => some (7244, 48_35, 9_07)
  | 5 => some (6900, 52_32, 7_88)
  | 10 => some (6623, 54_68, 6_96)
  | 25 => some (6294, 57_79, 5_89)
  | 50 => some (6096, 61_00, 5_46)
  | 100 => some (5797, 60_66, 4_44)
  | 500 => some (5196, 62_17, 2_95)
  | _ => none

/-- § 6.02 designs storm sewers for the 2-year storm; Appendix H supplies its
row (50 % AEP). -/
def stormSewerRow : Option (Nat × Nat × Nat) := region3 2

/-! ## Appendix J Benchmark requirements -/

/-- The CORS control stations Appendix J lists (PIDs). -/
def corsStations : List String := ["AJ6426", "AJ6430", "AF9521"]

/-- A new benchmark as set and submitted. -/
structure Benchmark where
  /-- NAVD 1988, 2001 Adjustment, with GEOID 99. -/
  navd88_2001_geoid99 : Bool
  /-- Control from the listed CORS stations. -/
  controlStations : List String
  /-- Epoch 1997.00. -/
  epoch1997 : Bool
  /-- GPS used, or, where obstructed, precise differential leveling. -/
  gpsOrLeveling : Bool
  /-- Accuracy at 95 % confidence, millimetres. -/
  accuracyMm : Nat
  /-- An HCFCD brass disk in a drilled hole set in epoxy on a permanent
  structure, or a permanent monument. -/
  hcfcdDiskOrMonument : Bool
  stampedWithReferenceMarkNumber : Bool
  setBySurveyor : Bool
  paperCopies : Nat
  digitalFile : Bool
  deriving Repr

/-- Appendix J: "Range VI ... 0.02 meter - 0.05 meter Accuracy Standard". -/
def rangeVIOk (mm : Nat) : Bool := mm ≤ 50

/-- Appendix J, all requirements. -/
def Benchmark.ok (b : Benchmark) : Bool :=
  b.navd88_2001_geoid99 && !b.controlStations.isEmpty && b.controlStations.all corsStations.contains &&
    b.epoch1997 && b.gpsOrLeveling && rangeVIOk b.accuracyMm && b.hcfcdDiskOrMonument &&
    b.stampedWithReferenceMarkNumber && b.setBySurveyor && b.paperCopies ≥ 2 && b.digitalFile

/-! ## Appendix K Public street naming -/

/-- Street name suffixes Appendix K names. -/
inductive Suffix where
  | circle | court | loop
  | boulevard | crossing | crossroad | expressway | motorway | parkway | speedway | throughway
  | bypass | freeway | highway
  | avenue | drive | road | street
  | bridge | fork | lane | oval | passage | path | place | trail | way
  | tunnel
  deriving DecidableEq, Repr

/-- What Appendix K asks about a street. -/
structure StreetFacts where
  /-- County class, if any (major thoroughfare, collector incl. major collector, local). -/
  cls : Option StreetClass := none
  culDeSacOrLooped : Bool := false
  /-- Designed for more than normal neighborhood traffic. -/
  aboveNeighborhoodVolume : Bool := false
  /-- A median-divided boulevard section, at least two lanes each way. -/
  boulevardTwoEachWay : Bool := false
  /-- A highway or freeway under state department of transportation jurisdiction. -/
  stateHighway : Bool := false
  underground : Bool := false
  deriving Repr

/-- The "Boulevard ... Throughway" list. -/
def boulevardListOk (s : StreetFacts) : Bool :=
  s.cls == some .major || s.cls == some .collector || s.aboveNeighborhoodVolume || s.boulevardTwoEachWay

/-- The "Bypass, Expressway, Freeway, Highway" list. -/
def highwayListOk (s : StreetFacts) : Bool := s.stateHighway

/-- Appendix K: suffix limited to designated uses. Each list says "shall be used
only to designate"; a suffix in two lists must satisfy both. -/
def suffixOk : Suffix → StreetFacts → Bool
  | .circle, s | .court, s | .loop, s => s.culDeSacOrLooped
  | .boulevard, s | .crossing, s | .crossroad, s | .motorway, s | .parkway, s
  | .speedway, s | .throughway, s => boulevardListOk s
  | .expressway, s => boulevardListOk s && highwayListOk s
  | .bypass, s | .freeway, s | .highway, s => highwayListOk s
  | .avenue, s | .drive, s | .road, s | .street, s => s.cls.isSome
  | .bridge, s | .fork, s | .lane, s | .oval, s | .passage, s | .path, s | .place, s
  | .trail, s | .way, s => s.cls == some .collector || s.cls == some .«local»
  | .tunnel, s => s.underground

/-- Naming facts for a new street, Appendix K guidelines. -/
structure NamingFacts where
  /-- Extends an existing or master planned street. -/
  extendsExisting : Bool := false
  /-- The new street is non-public and extends a public street or cul-de-sac. -/
  nonPublicExtendsPublic : Bool := false
  /-- The street turns about 90 degrees where it meets the street it continues. -/
  turns90AtJunction : Bool := false
  /-- The proposed name is the same as the street it continues. -/
  sameNameAsContinued : Bool := false
  containsSymbols : Bool := false
  /-- A suffix word is used as part of the name itself. -/
  suffixInName : Bool := false
  alphaNumericName : Bool := false
  /-- … a direct extension of an existing alphabetical or numerical street
  whose name is not duplicative. -/
  extendsNonDuplicativeAlphaNumeric : Bool := false
  /-- Directional prefix/suffix used inconsistently with the area's convention. -/
  inconsistentDirectional : Bool := false
  deriving Repr

/-- Appendix K, the guidelines (suffix rules separately). -/
def namingOk (n : NamingFacts) : Bool :=
  (!n.extendsExisting || n.sameNameAsContinued) &&
  (!n.nonPublicExtendsPublic || !n.sameNameAsContinued) &&
  (!n.turns90AtJunction || !n.sameNameAsContinued) &&
  !n.containsSymbols && !n.suffixInName && !n.inconsistentDirectional &&
  (!n.alphaNumericName || n.extendsNonDuplicativeAlphaNumeric)

/-- The principles Appendix K lists before saying "the three principles
outlined above". -/
def principles : List String :=
  ["reduce confusion", "follow municipal guidelines in a municipality or ETJ",
   "One Street - One Name", "require uniformity on extension or improvement",
   "may recommend renaming for safety", "applicant executes all steps of a change"]

/-- Appendix K exemptions: in a municipality's ETJ the County Engineer reviews
an exception "only after written approval for the exception from the
Municipality is obtained by the applicant"; elsewhere the Infrastructure
Regulations' procedures (§ 14) apply. -/
def exceptionMayBeReviewed (inEtj municipalWrittenApproval : Bool) : Bool :=
  !inEtj || municipalWrittenApproval

/-! ## Statements and proofs -/

/-- Appendix A: the drainage easement corridor is 30 ft wide in all. -/
theorem drainage_corridor_30 : 2 * 15 = 30 := rfl

/-- Appendix A: a plat with a buildable area in the floodplain cannot carry the
"outside" certificate. -/
theorem outside_cert_wrong_when_within (s v p d : Bool) :
    floodplainCertificateOk true (some ⟨.outside, s, v, p⟩) = false ∧
      floodplainCertificateOk true (some ⟨.proposedOutside, s, v, d⟩) = false := by
  cases s <;> cases v <;> cases p <;> cases d <;> decide

/-- Appendix A: no floodplain certificate, no plat. -/
theorem no_floodplain_cert_fails (w e : Bool) (p : Plat) (h : p.floodplainCertificate = none) :
    platCertificatesOk w e p = false := by
  simp [platCertificatesOk, floodplainCertificateOk, h]

/-- **Appendix A city named outside the ETJ.** -/
theorem city_named_outside_etj : appendixAAppliesInEtj = false ∧ dedicationNamesCity = true := ⟨rfl, rfl⟩

/-- **Appendix B venue only on two forms.** -/
theorem venue_only_on_two_forms :
    ([Signer.naturalPerson, .attorneyInFact, .partnership, .corporation, .representative].filter
      venuePrinted).length = 2 := by decide

/-- Appendix B: a corporate acknowledgment without the state of incorporation fails. -/
example : Acknowledgment.ok ⟨.corporation, [.date, .signerName, .officerTitle, .corporationName], false,
    true, true⟩ = false := by decide

/-- **Appendix C 1" = 40' redundant.** Anything that meets 1" = 40' / 1" = 4'
meets 1" = 50' / 1" = 5'. -/
theorem forty_scale_redundant (h v : Nat) (hh : h ≤ 40) (hv : v ≤ 4) :
    scaleOk .minorOrResidential h v = true := by
  simp [scaleOk]; omega

/-- Appendix C: 1" = 50' is fine for a residential street, not a major one. -/
example : scaleOk .minorOrResidential 50 5 = true ∧ scaleOk .majorOrSpecial 50 5 = false := by decide

/-- Appendix C: a sewer flowing east to west needs a north arrow; west to east
does not. -/
example : northArrowRequired (some .eastToWest) = true ∧ northArrowRequired (some .westToEast) = false := by
  decide

/-- Appendix C: a 0.49 ft difference keeps a private project on centerline profiles. -/
example : dualProfilesRequired false 49 = false ∧ dualProfilesRequired false 50 = true := by decide

/-- Appendix D: a 48 in pipe cannot use the alternative backfill. -/
example : altBackfillOk 48 8 95 100 true = false ∧ altBackfillOk 54 8 95 100 true = true := by decide

/-- **Appendix D note 3 matches § 6.02.** The 20 ft side-lot easement is
§ 6.02's floor on storm sewer easements (hundredths of a foot there). -/
theorem side_lot_easement_matches_602 :
    easementWidth 0 0 = 20 * 100 ∧ sideLotEasementOk 20 true = true := by decide

/-- **Appendix F note 1 matches § 7.05's median nose.** -/
theorem nose_matches_705 (t d w : Nat) : noseOkF t d w = medianNoseOk t d w := rfl

/-- **Appendix F laps are short of § 7.03.** 18 in is less than § 7.03's
minimum for both bar sizes it names. -/
theorem turn_lane_laps_short : lapMin 4 = some 22 ∧ lapMin 5 = some 24 ∧ lapF < 22 := by decide

/-- **Appendix F concrete meets Table 7-2** thickness and strength for every
class (stabilization is compared separately by note 6). -/
theorem turn_lane_concrete_meets_table72 :
    [StreetClass.«local», .collector, .major].all (fun c =>
      (table72 c).any fun (t, p, _) => 8 ≥ t && 4500 ≥ p) = true := by decide

/-- Appendix F: a 10 in existing pavement forces a 10 in turn lane. -/
example : turnLaneConcreteOk 8 50 4500 10 = false ∧ turnLaneConcreteOk 10 50 4500 10 = true := by decide

/-- Appendix F and § 12.02 agree that widened asphalt is overlaid full width. -/
example : turnLaneAsphaltOk 2_00 10_00 false = false := by decide

/-- Appendix F: subgrade under concrete needs 8 in, under asphalt 6 in. -/
example : turnLaneSubgradeOk true 6 95 0 false = false ∧ turnLaneSubgradeOk false 6 95 0 false = true := by
  decide

/-- Appendices D and F: 24 hours' written notice is not enough. -/
example : startNoticeOk 24 24 = false ∧ startNoticeOk 24 48 = true := by decide

/-- Appendix E: no approval, no work in county right-of-way. -/
example : rowWorkMayStart true false true = false := rfl

/-- **Appendix H b not monotone.** e and d fall at every step; b falls from the
50-year to the 100-year storm. -/
theorem b_not_monotone :
    region3 50 = some (6096, 61_00, 5_46) ∧ region3 100 = some (5797, 60_66, 4_44) ∧ 60_66 < 61_00 := by
  decide

theorem e_d_decrease :
    (returnPeriods.filterMap region3).map (fun (e, _, _) => e) = [7244, 6900, 6623, 6294, 6096, 5797, 5196] ∧
    (returnPeriods.filterMap region3).map (fun (_, _, d) => d) = [907, 788, 696, 589, 546, 444, 295] := by
  decide

/-- Appendix J: three CORS stations; 5 cm passes, 6 cm fails Range VI. -/
example : corsStations.length = 3 ∧ rangeVIOk 50 = true ∧ rangeVIOk 60 = false := by decide

/-- Appendix J: one paper copy is not enough. -/
example : Benchmark.ok ⟨true, ["AJ6426"], true, true, 20, true, true, true, 1, true⟩ = false ∧
    Benchmark.ok ⟨true, ["AJ6426"], true, true, 20, true, true, true, 2, true⟩ = true := by decide

/-- **Appendix K "three principles".** Six are listed. -/
theorem principles_count : principles.length = 6 := rfl

/-- **Appendix K Expressway needs both lists.** A state freeway that is not a
county class or high-volume street may be a "Freeway" but not an
"Expressway"; a county major thoroughfare may be a "Boulevard" but not an
"Expressway". -/
theorem expressway_needs_both :
    suffixOk .freeway { stateHighway := true } = true ∧ suffixOk .expressway { stateHighway := true } = false ∧
      suffixOk .boulevard { cls := some .major } = true ∧
      suffixOk .expressway { cls := some .major } = false := by decide

/-- **Appendix K extension vs 90-degree turn.** A new street that continues an
existing one around a 90-degree turn fails whatever it is named. -/
theorem extension_turn_conflict (same : Bool) :
    namingOk { extendsExisting := true, turns90AtJunction := true, sameNameAsContinued := same } = false := by
  cases same <;> decide

/-- **Appendix K non-public extension.** A new non-public street extending a
public one is an extension (same name required) and a non-public extension
(same name forbidden). -/
theorem private_extension_conflict (same : Bool) :
    namingOk { extendsExisting := true, nonPublicExtendsPublic := true, sameNameAsContinued := same } = false := by
  cases same <;> decide

/-- Appendix K: "Lane" cannot name a major thoroughfare; "Court" only a cul-de-sac
or looped street. -/
example : suffixOk .lane { cls := some .major } = false ∧ suffixOk .court { cls := some .«local» } = false ∧
    suffixOk .court { culDeSacOrLooped := true } = true := by decide

/-- Appendix K: in an ETJ the County will not review an exception before the
municipality approves it in writing. -/
example : exceptionMayBeReviewed true false = false ∧ exceptionMayBeReviewed false false = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(42, "Appendix_A_Required_Certificates"),
   (42, "Appendix_B_Notary_Formats"),
   (42, "Appendix_C_Graphic_Requirements"),
   (42, "Appendix_D_Construction_Notes,_All_Projects"),
   (42, "Appendix_E_Construction_Notes,_Utilities,_Paving_In_Public_Right_Of_Way"),
   (42, "Appendix_F_Construction_Notes,_Esplanade_Openings,_Turn_Lanes"),
   (42, "Appendix_G_Construction_Notes,_100-Year_And_500-Year_Floodplain"),
   (42, "Appendix_H_Intensity_Duration_Curves"),
   (42, "Appendix_J_Benchmark_Requirements"),
   (42, "Appendix_K_Public_Street_Naming")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.RoadsAppendices
