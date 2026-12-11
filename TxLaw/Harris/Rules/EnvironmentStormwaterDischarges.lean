import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 36, Subchapter 36C, Parts C–E and Appendix B: discharges

* **Part C** – Stormwater Discharges Associated with Construction Activity:
  SWPPP and permit compliance, NOI and NOT copies, inspections, reinspection
  fees, removal of temporary erosion controls, enforcement.
* **Part D** – Stormwater Discharges Associated with Industrial Activity:
  unpermitted discharges, NOI/NOC/NOT copies to Pollution Control Services
  (PCS), Type 1 and Type 2 designation, monitoring, no-exposure certification,
  reporting of exceedances, intermittent discharges, enforcement.
* **Part E** – Non-stormwater discharges: the prohibition, the 25 affirmative
  defenses, spill reports, appeals, variances, compliance monitoring,
  enforcement.
* **Appendix B** – Facility monitoring thresholds (Type 1).

Written from the text in `data/derived/harris/text.jsonl`.

**Units.** Periods in days or hours as named; concentrations in *hundredths of
a mg/l* (`15_00` is 15 mg/l); pH in *tenths* of a standard unit; temperature in
whole degrees Fahrenheit; chlorine in hundredths of a mg/l; money in cents.

Findings stated as theorems or `#guard`s:
* Part C § 2.01 sends the civil penalty to "Part C, Section 3.01", which is the
  erosion-control removal rule; civil enforcement is § 4.01, whose own heading
  says "Part D" (`partC_cross_reference`).
* Part C § 3.01's deadline, "30 days after submittal of the NOT or after final
  stabilization", reads two ways that give different days (`removal_deadline_readings`).
* Part D § 1.04 sets no deadline for an NOC copy, while §§ 1.03 and 1.05 set 14
  and 10 days (`noc_has_no_deadline`); § 1.05 measures from the event, so the
  copy may fall due before the NOT itself is filed (`not_copy_may_precede_not`).
* Part D § 2.02 cites "TPDES Multi-Sector General Permit TXR05000", one digit
  short of the nine-character numbers such as TXR150000 in Part C § 3.01
  (`msgp_number_short`).
* Part D § 2.03(a) and (b) both require a 30-day report of the same
  exceedance from a § 2.01(b) sample, from different subjects ("owner and
  operator" / "owner or operator") (`double_report`).
* Part E § 2.01 cites "Part E, Section 1.02" for the substantial-loading
  determination, which is made under § 1.03 (`partE_cross_reference`); it
  allows 45 days to a hearing where Part B allows 30 (`hearing_windows_differ`).
* Appendix B is "Required of Type 1 Facilities", but Part D § 2.03 applies its
  thresholds to any facility monitored (`appendixB_reaches_type2`).

This is a reading aid, not legal or engineering advice.
-/

namespace TxLaw.Harris.Rules.EnvironmentStormwaterDischarges

open TxLaw.Rules

/-! ## 1. Types -/

/-- Who receives copies and administers each Part. -/
inductive Office where
  | countyEngineer | stormwaterQualityEngineer | PCS | hearingExaminer | commissionersCourt
  | countyAttorney
  deriving DecidableEq, Repr

/-- Part C § 1.01 / Part D § 1.01 / Part E § 1.01: who administers. -/
inductive Part where
  | C | D | E
  deriving DecidableEq, Repr

def Part.administrator : Part → Office
  | .C => .countyEngineer
  | .D | .E => .PCS

/-! ## 2. The text, clause by clause -/

/-! ### Part C: construction activity -/

/-- Part C § 1.02: the owner and operator must prepare the SWPPP under the
county's Stormwater Management Handbook for Construction Activities and comply
strictly with the NPDES/TPDES permit, the SWQ Permit and the SWPPP; operating
without the federal or state permit, or in violation of any of the three, is a
violation. -/
structure ConstructionSite where
  hasDischarges : Bool
  hasStatePermit : Bool
  swpppPerHandbook : Bool
  compliesWithStatePermit : Bool
  compliesWithSWQPermit : Bool
  compliesWithSWPPP : Bool
  deriving DecidableEq, Repr

def partC_102_violation (s : ConstructionSite) : Bool :=
  s.hasDischarges &&
    (!s.hasStatePermit || !s.swpppPerHandbook || !s.compliesWithStatePermit ||
      !s.compliesWithSWQPermit || !s.compliesWithSWPPP)

/-- Part C § 1.03: before construction, an NOI to EPA or TCEQ; and *at the
same time*, to the Stormwater Quality Engineer, a copy of the NOI, a
certification of submission, and a site plan of erosion controls. Days are
counted from the NOI to the agency. -/
def partC_103_ok (constructionStarted noiFiled : Bool) (copyDay : Option Nat) (certification sitePlan : Bool) :
    Bool :=
  (!constructionStarted || noiFiled) && (!noiFiled || (copyDay == some 0 && certification && sitePlan))

/-- Part C § 1.04: an operator who filed an NOI with the county submits a
certification and a copy of the NOT at the same time as the NOT itself. -/
def partC_104_ok (filedNOIWithCounty notFiled : Bool) (copyDay : Option Nat) : Bool :=
  !(filedNOIWithCounty && notFiled) || copyDay == some 0

/-- Part C § 2.01: what each inspection checks. -/
inductive InspectionItem where
  | publicNotice | documentsOnsite | erosionControls | entranceTracking | records
  | fuelingWashout | sanitaryFacilities | trashAndMaterials
  deriving DecidableEq, Repr

def inspectionItems : List InspectionItem :=
  [.publicNotice, .documentsOnsite, .erosionControls, .entranceTracking, .records,
   .fuelingWashout, .sanitaryFacilities, .trashAndMaterials]

/-- Part C § 2.01: deficiencies must be corrected within 72 hours of receiving
the Notice of Inspection. -/
def correctedInTime (hoursAfterNotice : Nat) : Bool := decide (hoursAfterNotice ≤ 72)

/-- Part C § 2.01: a reinspection fee (amount in the Part B § 8 schedule) is
charged on *every* reinspection where previous deficiencies were not addressed
or new ones are found. Each entry of `reinspections` says whether that visit
found either. -/
def reinspectionFees (reinspections : List Bool) (fee : Cents) : Cents :=
  (reinspections.filter id).length * fee

/-- Part C § 2.01 says the fee is "in addition to any civil penalty that may be
imposed under Part C, Section 3.01". -/
def penaltySection_named_in_201 : String := "Part C, Section 3.01"

/-- The section of Part C that actually provides civil penalties. -/
def penaltySection_actual : String := "Part C, Section 4.01"

/-- Part C § 3.01: the site types of the Texas Construction General Permit
(TXR150000). -/
inductive SiteSize where
  | large | small
  deriving DecidableEq, Repr

/-- Part C § 3.01: who is jointly and severally liable for removal. -/
inductive Liable where
  | primaryOperator | secondaryOperator | operator | propertyOwner
  deriving DecidableEq, Repr

def jointlyLiable : SiteSize → List Liable
  | .large => [.primaryOperator, .secondaryOperator]
  | .small => [.operator, .propertyOwner]

/-- Part C § 3.01, reading 1: 30 days after whichever comes first, the NOT or
final stabilization of all the permittee's portions. Days from a common origin. -/
def removalDeadlineFirst (notDay stabilizedDay : Nat) : Nat := min notDay stabilizedDay + 30

/-- Part C § 3.01, reading 2: 30 days after whichever comes last. -/
def removalDeadlineLast (notDay stabilizedDay : Nat) : Nat := max notDay stabilizedDay + 30

/-- Part C § 4.01 (and Part D § 3.01, Part E § 4.01, Part B § 9.01): civil
penalties up to $1,000 a day per violation, each day a separate violation;
injunction; state enforcement under the Water Code is not precluded. Cents. -/
def maxCivilPenalty (violations days : Nat) : Cents := violations * days * 1_000_00

/-- Part C § 4.02: a Certificate of Non-Compliance may be issued and filed
when the site does not comply. -/
def mayFileNonCompliance (complies : Bool) : Bool := !complies

/-! ### Part D: industrial activity -/

/-- Part D § 1.02: causing, suffering, allowing or permitting an industrial
stormwater discharge into the MS4 without NPDES, TPDES or other TCEQ
authorization is a violation; so is any violation of such a permit. -/
def partD_102_violation (discharges authorized permitViolated : Bool) : Bool :=
  (discharges && !authorized) || permitViolated

/-- Part D § 1.03: a copy of the general-permit NOI goes to PCS no later than
14 calendar days after it is filed with EPA or TCEQ. -/
def noiCopyTimely (daysAfterFiling : Nat) : Bool := decide (daysAfterFiling ≤ 14)

/-- Part D § 1.04: a facility required to file an NOC sends PCS a copy. No time
is given: `none` is the deadline. -/
def nocCopyDeadline : Option Nat := none

/-- Part D § 1.05: the NOT copy (and, on a change of operator, the new
operator's NOI) is due no later than 10 calendar days after all industrial
discharges end or the operator changes. Days from that event. -/
def notCopyTimely (daysAfterEvent : Nat) (operatorChanged newNOIIncluded : Bool) : Bool :=
  decide (daysAfterEvent ≤ 10) && (!operatorChanged || newNOIIncluded)

/-- Part D § 1.03's deadline. -/
def noiCopyDeadline : Option Nat := some 14

/-- Part D § 1.05's deadline. -/
def notCopyDeadline : Option Nat := some 10

/-- The facts Part D § 1.06 asks about a facility. -/
structure Facility where
  municipalLandfill : Bool := false
  hazardousWasteTDR : Bool := false
  /-- Subject to 42 U.S.C. § 11023 (TRI). -/
  toxicReleaseInventory : Bool := false
  industrial : Bool := true
  /-- The county has designated it for a substantial pollutant loading, based
  on the nature of activities and drainage patterns. -/
  designated : Bool := false
  deriving DecidableEq, Repr

/-- Part D § 1.06 ¶3: automatic Type 1 facilities need no notice. -/
def automaticType1 (f : Facility) : Bool :=
  f.municipalLandfill || f.hazardousWasteTDR || f.toxicReleaseInventory

/-- Part D § 1.06 ¶2: a designated facility gets written notice by certified
mail, return receipt requested, and may appeal under Part E § 2.01. -/
def noticeRequired (f : Facility) : Bool := f.designated && !automaticType1 f

/-- Part D § 2.01(b): when a grab sample must be finished, in minutes after the
discharge begins: 30, or 60 if 30 is not practicable. -/
def sampleWindow (within30Practicable : Bool) : Nat := if within30Practicable then 30 else 60

/-- Part D § 2.01(b): a § 2.01(b) sample is valid if taken during a
representative storm event (Part A § 2.37), by grab sample, within the window,
by 40 CFR Part 136 and 30 TAC 319 methods. -/
def sampleValid (representative grab epaMethods : Bool) (minutesAfterStart : Nat)
    (within30Practicable : Bool) : Bool :=
  representative && grab && epaMethods && decide (minutesAfterStart ≤ sampleWindow within30Practicable)

/-- Part D § 2.01(a): Type 1 and 2 facilities with permits do all permit
monitoring and submit results to PCS on request. (b): on written request,
outfall-by-outfall analytical monitoring for pollutants PCS names. -/
def mustMonitor (type1or2 permitted pcsWrittenRequest : Bool) : Bool :=
  (type1or2 && permitted) || (type1or2 && pcsWrittenRequest)

/-- Part D § 2.02: a facility may claim no-exposure exclusion if it meets the
criteria of the TPDES Multi-Sector General Permit and sends PCS a copy of the
certification; failing the no-exposure standards after certifying is a
violation. -/
def noExposureExcluded (meetsMSGPCriteria copyToPCS : Bool) : Bool := meetsMSGPCriteria && copyToPCS

def noExposureViolation (certified meetsStandards : Bool) : Bool := certified && !meetsStandards

/-- The permit number as printed in Part D § 2.02. -/
def msgpAsPrinted : String := "TXR05000"

/-- The construction general permit number as printed in Part C § 3.01. -/
def cgpAsPrinted : String := "TXR150000"

/-- Part D § 2.03: what triggers reporting. -/
structure Result where
  exceedsBenchmark : Bool := false
  violatesEffluentLimit : Bool := false
  exceedsAppendixB : Bool := false
  exceedsPCSParameter : Bool := false
  deriving DecidableEq, Repr

def exceedance (r : Result) : Bool :=
  r.exceedsBenchmark || r.violatesEffluentLimit || r.exceedsAppendixB || r.exceedsPCSParameter

/-- Part D § 2.03(a)–(b): the reports owed for one exceedance. (a) reaches any
§ 2.01 monitoring, (b) the § 2.01(b) monitoring; each wants a written report
within 30 days after the monitoring. -/
def reportsOwed (r : Result) (under201b : Bool) : Nat :=
  if exceedance r then 1 + (if under201b then 1 else 0) else 0

/-- Part D § 2.03(b): corrective action no later than 30 days after detection. -/
def correctiveActionTimely (daysAfterDetection : Nat) : Bool := decide (daysAfterDetection ≤ 30)

/-- Part D § 2.03(a)/(b): written report within 30 days after monitoring. -/
def reportTimely (daysAfterMonitoring : Nat) : Bool := decide (daysAfterMonitoring ≤ 30)

/-- Part D § 2.03: refusing to monitor or submit data PCS requires is a violation. -/
def refusalViolation (refused : Bool) : Bool := refused

/-- Part D § 2.04: on request, 24 hours' notice before an intermittent discharge
"or as soon as is practicable" (by phone 713-920-2831 or fax 713-274-6475). -/
def intermittentNoticeOk (requested : Bool) (hoursNotice : Nat) (practicableEarlier : Bool) : Bool :=
  !requested || decide (hoursNotice ≥ 24) || !practicableEarlier

/-! ### Part E: non-stormwater discharges -/

/-- Part E § 1.02: no discharge into the MS4 of anything not entirely
stormwater; and no stormwater containing a pollutant or a substance that
causes, continues to cause or will cause pollution. -/
def partE_102_violation (entirelyStormwater containsPollutant : Bool) : Bool :=
  !entirelyStormwater || containsPollutant

/-- Part E § 1.03: the categories of an allowable non-stormwater discharge,
each with its own condition as a field. -/
inductive Category where
  | permitted (fullCompliance : Bool)
  | fireFighting (hyperchlorinated significantSource : Bool)
  | fireProtection (significantSource : Bool)
  | waterLineFlushing | landscapeIrrigation | divertedStream | risingGroundWater
  | uncontaminatedInfiltration | infiltration40CFR | uncontaminatedPumpedGroundWater
  | foundationDrains | potableSources | irrigation | acCondensate | crawlSpacePumps | springs
  | lawnWatering (significantChemicals : Bool)
  | footingDrains | riparianFlows
  | carWashing (commercial tceqGeneralPermitIssued : Bool)
  | pavementWashing (detergentsChemicalsOrHeat sheen toxic : Bool)
  | structureWashing (detergentsChemicalsOrHeat significantContaminants : Bool)
  /-- Chlorine in hundredths of a mg/l on entering the MS4. -/
  | dechlorinatedPool (chlorine : Nat)
  | emergencySpill (necessaryToSaveLifeOrProperty reasonableSteps : Bool)
  | compressorCondensate
  | trafficDeviceWash (chemicalsOrDetergents : Bool)
  | sprayPark (recirculated hyperchlorinated : Bool)
  deriving DecidableEq, Repr

/-- Part E § 1.03: does this component meet its category's condition? -/
def Category.allowed : Category → Bool
  | .permitted c => c
  | .fireFighting h s => !h && !s
  | .fireProtection s => !s
  | .lawnWatering c => !c
  | .carWashing c g => !c && !g
  | .pavementWashing d s t => !d && !s && !t
  | .structureWashing d c => !d && !c
  | .dechlorinatedPool cl => decide (cl ≤ 10)
  | .emergencySpill n r => n && r
  | .trafficDeviceWash c => !c
  | .sprayPark r h => !r && !h
  | _ => true

/-- A tag for each category, to match county prohibitions. -/
def Category.tag : Category → Nat
  | .permitted _ => 0 | .fireFighting .. => 1 | .fireProtection _ => 2 | .waterLineFlushing => 3
  | .landscapeIrrigation => 4 | .divertedStream => 5 | .risingGroundWater => 6
  | .uncontaminatedInfiltration => 7 | .infiltration40CFR => 8
  | .uncontaminatedPumpedGroundWater => 9 | .foundationDrains => 10 | .potableSources => 11
  | .irrigation => 12 | .acCondensate => 13 | .crawlSpacePumps => 14 | .springs => 15
  | .lawnWatering _ => 16 | .footingDrains => 17 | .riparianFlows => 18 | .carWashing .. => 19
  | .pavementWashing .. => 20 | .structureWashing .. => 21 | .dechlorinatedPool _ => 22
  | .emergencySpill .. => 23 | .compressorCondensate => 24 | .trafficDeviceWash _ => 25
  | .sprayPark .. => 26

/-- Part E § 1.03: the defense holds if the discharge was composed *entirely*
of allowed categories, none of which the county has prohibited for this
discharger by written notice (the case-by-case determination). -/
def affirmativeDefense (components : List Category) (prohibitedTags : List Nat) : Bool :=
  !components.isEmpty && components.all fun c => c.allowed && !prohibitedTags.contains c.tag

/-- Part E § 1.03: notice of an appeal of a prohibition is due within 30 days
after receipt of the county's notice. -/
def prohibitionAppealTimely (daysAfterNotice : Nat) : Bool := decide (daysAfterNotice ≤ 30)

/-- Part E § 1.04: a discharge reportable under 30 TAC § 319.302 or § 327.3 is
reported to PCS as soon as possible and not later than 24 hours after it occurs. -/
def spillReportTimely (reportable : Bool) (hoursAfter : Nat) : Bool :=
  !reportable || decide (hoursAfter ≤ 24)

/-- Part E § 2.01: the hearing is set "as soon as practicable but within 45
days" of the written challenge. -/
def partE_hearingTimely (days : Nat) : Bool := decide (days ≤ 45)

/-- Part B § 6.01, for comparison: 30 days. -/
def partB_hearingTimely (days : Nat) : Bool := decide (days ≤ 30)

/-- Part E § 2.01 cites this for the substantial-loading determination. -/
def determinationSection_named : String := "Part E, Section 1.02"

/-- Where the case-by-case substantial-loading determination is actually made. -/
def determinationSection_actual : String := "Part E, Section 1.03"

/-- Part E § 2.01 (last ¶) and § 2.04: an appeal does not abate a
substantial-loading determination, before the Examiner or before the court. -/
def determinationInForce (determined _appealPending : Bool) : Bool := determined

/-- Part E § 2.01(b): four copies of the Notice of Public Hearing (Clerk,
Examiner's file, appellant, PCS). -/
def partE_noticeCopies : Nat := 4

/-- Part E § 2.02: the Examiner hears PCS and the appellant, reviews exhibits,
is not bound by formal rules of evidence and keeps an accurate record. -/
def partE_hearingProper (heardPCS heardAppellant exhibits record : Bool) : Bool :=
  heardPCS && heardAppellant && exhibits && record

/-- Part E § 2.03: written decision within three working days. -/
def partE_decisionTimely (workingDays : Nat) : Bool := decide (workingDays ≤ 3)

/-- Part E § 2.04: objection to Commissioners Court within 10 days after the
decision is filed; the court may affirm or reverse. -/
def partE_objectionTimely (days : Nat) : Bool := decide (days ≤ 10)

/-- Part E § 2.05: variance — good cause, exceptional hardship, not only
economic, and no substantial pollutant loading, safety threat, extraordinary
expense, nuisance, fraud or victimization. -/
def partE_varianceGrantable (goodCause hardship onlyEconomic noHarm : Bool) : Bool :=
  goodCause && hardship && !onlyEconomic && noHarm

/-- Part E § 3.01: what the county may require of a facility that discharges
stormwater to the MS4, and what it may require only of a facility it finds is
discharging a pollutant or a substance that causes pollution. -/
inductive Requirement where
  /-- (a): install, or require installation of, sampling or metering devices. -/
  | devices
  /-- (b): specified sampling, testing and analysis, frequency and parameters set by the county. -/
  | sampling
  /-- (c): monitoring equipment at the facility's expense. -/
  | equipmentAtOwnCost
  /-- (d): remove obstructions to access, at the facility's cost, not to be replaced. -/
  | clearAccess
  deriving DecidableEq, Repr

def mayRequire (r : Requirement) (dischargesToMS4 foundPolluting : Bool) : Bool :=
  match r with
  | .devices | .clearAccess => dischargesToMS4
  | .sampling | .equipmentAtOwnCost => foundPolluting

/-- Part E § 3.01(c): the facility keeps equipment safe, operating and calibrated
"at all times". -/
def equipmentCompliant (safeAndOperating calibrated : Bool) : Bool := safeAndOperating && calibrated

/-! ### Appendix B: facility monitoring thresholds -/

/-- Appendix B parameters. -/
inductive Parameter where
  | oilAndGrease | COD | pH | BOD | TSS | totalPhosphorus | nitrateNitrite | TKN | TOC | NH3 | temp
  deriving DecidableEq, Repr

/-- Appendix B, "Required of Type 1 Facilities": the upper limit of each
concentration, hundredths of a mg/l (pH and temperature handled apart). -/
def maxConc : Parameter → Option Nat
  | .oilAndGrease => some 15_00
  | .COD => some 60_00
  | .BOD => some 30_00
  | .TSS => some 50_00
  | .totalPhosphorus => some 2_00
  | .nitrateNitrite => some 68
  | .TKN => some 15_00
  | .TOC => some 75_00
  | .NH3 => some 15_00
  | .pH | .temp => none

/-- Appendix B: pH 6–9 standard units, in tenths. -/
def pHOk (pHTenths : Nat) : Bool := decide (60 ≤ pHTenths) && decide (pHTenths ≤ 90)

/-- Appendix B: temperature 100 °F. -/
def tempOk (degreesF : Nat) : Bool := decide (degreesF ≤ 100)

/-- A sample: a concentration for each listed parameter, pH and temperature. -/
structure Sample where
  conc : Parameter → Nat
  pHTenths : Nat
  degreesF : Nat

/-- Appendix B: does the sample exceed any threshold? A value *at* the listed
number is read as within it. -/
def exceedsAppendixB (s : Sample) : Bool :=
  !pHOk s.pHTenths || !tempOk s.degreesF ||
    [Parameter.oilAndGrease, .COD, .BOD, .TSS, .totalPhosphorus, .nitrateNitrite, .TKN, .TOC, .NH3].any
      fun p => match maxConc p with
        | some m => decide (s.conc p > m)
        | none => false

/-- Appendix B's caption limits the table to Type 1 facilities. -/
def appendixB_captionReaches (type1 : Bool) : Bool := type1

/-- Part D § 2.03(a): the thresholds trigger reporting for "any monitoring
required under Part D, Section 2.01", which reaches Type 1 *and* Type 2. -/
def sec203_reaches (type1or2 : Bool) : Bool := type1or2

/-! ## 3. Statements and proofs -/

/-- Parts D and E are run by PCS, Part C by the County Engineer. -/
theorem administrators :
    Part.C.administrator = .countyEngineer ∧ Part.D.administrator = .PCS ∧
      Part.E.administrator = .PCS := ⟨rfl, rfl, rfl⟩

/-- **Wrong cross-reference in Part C.** § 2.01 sends the civil penalty to
§ 3.01, which is the erosion-control removal rule; the penalty is in § 4.01. -/
theorem partC_cross_reference : penaltySection_named_in_201 ≠ penaltySection_actual := by decide

/-- Part C § 1.02: an active site without a state permit violates the rules
even if it follows its SWPPP. -/
example : partC_102_violation { hasDischarges := true, hasStatePermit := false, swpppPerHandbook := true, compliesWithStatePermit := true, compliesWithSWQPermit := true, compliesWithSWPPP := true } = true := by
  decide

/-- Part C § 1.03: copies sent a day after the NOI are late; same day, on time. -/
example : partC_103_ok true true (some 1) true true = false ∧ partC_103_ok true true (some 0) true true = true := by
  decide

/-- Part C § 1.03: construction may not start without an NOI. -/
theorem no_start_without_noi (c : Option Nat) (a b : Bool) : partC_103_ok true false c a b = false := by
  simp [partC_103_ok]

/-- Part C § 2.01: eight items are checked on every visit. -/
theorem eight_items : inspectionItems.length = 8 := rfl

/-- Part C § 2.01: three reinspections, two of them finding problems, cost two fees. -/
example : reinspectionFees [true, false, true] 150_00 = 300_00 := by decide

/-- 72 hours is in time, 73 is not (Part C § 2.01). -/
example : correctedInTime 72 = true ∧ correctedInTime 73 = false := by decide

/-- **Two readings of the removal deadline.** NOT on day 10, stabilization on
day 50: reading "the first" gives day 40, "the last" day 80. They agree only
when the two events coincide. -/
theorem removal_deadline_readings :
    removalDeadlineFirst 10 50 = 40 ∧ removalDeadlineLast 10 50 = 80 ∧
      ∀ d, removalDeadlineFirst d d = removalDeadlineLast d d := by
  refine ⟨rfl, rfl, ?_⟩
  intro d; simp [removalDeadlineFirst, removalDeadlineLast]

/-- Part C § 3.01: property owners share liability only on small sites. -/
theorem owner_liable_only_small :
    Liable.propertyOwner ∈ jointlyLiable .small ∧ Liable.propertyOwner ∉ jointlyLiable .large := by
  decide

/-- **The NOC copy has no deadline** (Part D § 1.04), unlike the NOI (14 days)
and NOT (10 days) copies. -/
theorem noc_has_no_deadline :
    nocCopyDeadline = none ∧ noiCopyDeadline = some 14 ∧ notCopyDeadline = some 10 := ⟨rfl, rfl, rfl⟩

/-- **The NOT copy may be due before the NOT.** Part D § 1.05 counts 10 days
from the end of discharges or the change of operator; if the NOT is filed with
TCEQ on day 15 after the event, a copy "of their NOT" was due on day 10. -/
theorem not_copy_may_precede_not : notCopyTimely 15 false false = false ∧ notCopyTimely 10 false false = true := by
  decide

/-- A change of operator needs the new operator's NOI with the NOT copy. -/
example : notCopyTimely 5 true false = false := by decide

/-- **A short permit number.** "TXR05000" in Part D § 2.02 has eight
characters; the TPDES general permit numbers have nine, like "TXR150000" in
Part C § 3.01. -/
theorem msgp_number_short : msgpAsPrinted.length + 1 = cgpAsPrinted.length := by decide

/-- Automatic Type 1 facilities never get a designation notice (Part D § 1.06). -/
theorem automatic_no_notice (f : Facility) (h : automaticType1 f = true) : noticeRequired f = false := by
  simp [noticeRequired, h]

/-- Part D § 2.01(b): at minute 45 a sample is valid only if 30 minutes was impracticable. -/
example : sampleValid true true true 45 true = false ∧ sampleValid true true true 45 false = true := by
  decide

/-- The window is never more than an hour. -/
theorem window_at_most_hour (b : Bool) : sampleWindow b ≤ 60 := by cases b <;> decide

/-- **One exceedance, two reports.** A § 2.01(b) exceedance triggers both
§ 2.03(a) and § 2.03(b), each wanting a written report within 30 days. -/
theorem double_report : reportsOwed { exceedsAppendixB := true } true = 2 := rfl

/-- No exceedance, no report. -/
theorem no_exceedance_no_report (b : Bool) : reportsOwed {} b = 0 := rfl

/-- Part D § 2.04: without a county request, no notice is needed; with one,
24 hours is enough. -/
example : intermittentNoticeOk false 0 true = true ∧ intermittentNoticeOk true 24 true = true ∧
    intermittentNoticeOk true 12 true = false := by decide

/-- Part E § 1.02: clean water that is not stormwater still violates the
prohibition unless a defense applies. -/
example : partE_102_violation false false = true := rfl

/-- Part E § 1.03: pool water at 0.10 mg/l chlorine is allowed, at 0.11 it is not. -/
example : affirmativeDefense [.dechlorinatedPool 10] [] = true ∧
    affirmativeDefense [.dechlorinatedPool 11] [] = false := by decide

/-- Part E § 1.03: "composed entirely" — one bad component sinks the defense. -/
theorem one_bad_component :
    affirmativeDefense [.landscapeIrrigation, .carWashing true false] [] = false ∧
      affirmativeDefense [.landscapeIrrigation, .springs] [] = true := by decide

/-- Part E § 1.03: once the county prohibits a category for a discharger, the
defense is gone for it. -/
theorem prohibition_removes_defense :
    affirmativeDefense [.landscapeIrrigation] [Category.landscapeIrrigation.tag] = false := by decide

/-- Part E § 1.03: non-commercial car washing stops being a defense once TCEQ
issues a general permit. -/
example : affirmativeDefense [.carWashing false true] [] = false := by decide

/-- Part E § 1.04: a reportable spill reported after 25 hours is late. -/
example : spillReportTimely true 25 = false ∧ spillReportTimely true 24 = true := by decide

/-- **Wrong cross-reference in Part E.** § 2.01 places the substantial-loading
determination in § 1.02, but it is § 1.03 that lets the county find a listed
discharge contributes a substantial loading. -/
theorem partE_cross_reference : determinationSection_named ≠ determinationSection_actual := by decide

/-- **Different hearing windows.** Day 40 is in time for a Part E hearing and
late for a Part B suspension hearing. -/
theorem hearing_windows_differ : partE_hearingTimely 40 = true ∧ partB_hearingTimely 40 = false := by
  decide

/-- Part E: the determination stays in force during any appeal. -/
theorem determination_not_abated (b : Bool) : determinationInForce true b = true := rfl

/-- Part E § 2.05: economic hardship alone never earns a variance. -/
theorem partE_economic_not_enough (g h n : Bool) : partE_varianceGrantable g h true n = false := by
  simp [partE_varianceGrantable]

/-- Part E § 3.01: equipment at the facility's expense needs a pollution
finding; access clearing needs only a discharge to the MS4. -/
example : mayRequire .equipmentAtOwnCost true false = false ∧ mayRequire .clearAccess true false = true := by
  decide

/-- **Appendix B reaches Type 2 through § 2.03.** The caption names Type 1
only; § 2.03 applies the thresholds to Type 2 results too. -/
theorem appendixB_reaches_type2 : appendixB_captionReaches false = false ∧ sec203_reaches true = true :=
  ⟨rfl, rfl⟩

/-- A clean sample (all at the limit, pH 7, 80 °F) does not exceed; TSS of
50.01 mg/l does. -/
example :
    exceedsAppendixB { conc := fun p => (maxConc p).getD 0, pHTenths := 70, degreesF := 80 } = false ∧
    exceedsAppendixB { conc := fun p => if p = .TSS then 50_01 else 0, pHTenths := 70, degreesF := 80 } = true := by
  decide

/-- pH 5.9 and 9.1 fail; 6.0 and 9.0 pass. -/
example : pHOk 59 = false ∧ pHOk 60 = true ∧ pHOk 90 = true ∧ pHOk 91 = false := by decide

/-- Nitrate plus nitrite (0.68 mg/l) is the tightest concentration limit. -/
theorem nitrate_tightest (p : Parameter) (m : Nat) (h : maxConc p = some m) : 68 ≤ m := by
  cases p <;> simp [maxConc] at h <;> omega

/-- The civil penalty formula is the same in every Part. -/
example : maxCivilPenalty 1 30 = 30_000_00 := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(36, "Sec_1.01_-_Administration_By_County_Engineer_(Stormwater_Discharges_Associated_With_Construction_Activity)"),
   (36, "Sec_1.02_-_Compliance_With_Permit_And_SWPPP"), (36, "Sec_1.03_-_Submission_Of_NOI"),
   (36, "Sec_1.04_-_Submission_Of_NOT"), (36, "Sec_2.01_Inspection_Procedures"),
   (36, "Sec_3.01_Removal_Of_Temporary_Erosion_Controls"),
   (36, "Sec_4.01_Civil_Enforcement_Of_Part_D"), (36, "Sec_4.02_Certificate_Of_Non-Compliance"),
   (36, "Sec_1.01_Administration"), (36, "Sec_1.02_Unpermitted_Discharges_Prohibited"),
   (36, "Sec_1.03_Submission_Of_NOI"), (36, "Sec_1.04_Submission_Of_NOC"),
   (36, "Sec_1.05_Submission_Of_NOT"), (36, "Sec_1.06_Designation_As_A_Type_1_Or_Type_2_Facility"),
   (36, "Sec_2.01_Monitoring_Required"), (36, "Sec_2.02_No_Exposure_Certification"),
   (36, "Sec_2.03_Reporting_Of_Monitoring_Results"), (36, "Sec_2.04_Intermittent_Discharges"),
   (36, "Sec_3.01_Civil_Enforcement,_Discharges_Associated_With_Industrial_Activity"),
   (36, "Sec_1.01_Administration,_Non-Storm_Water_Discharges"),
   (36, "Sec_1.02_Non-Stormwater_Discharges_Prohibited"),
   (36, "Sec_1.03_Allowable_Non-Stormwater_Discharges"), (36, "Sec_1.04_Spills_Into_The_MS4"),
   (36, "Sec_2.01_Appeals"), (36, "Sec_2.02_Hearing_Before_The_Examiner"),
   (36, "Sec_2.03_Filing_Of_Examiner's_Decision"), (36, "Sec_2.04_Review_By_Commissioners_Court"),
   (36, "Sec_2.05_Variances"), (36, "Sec_3.01_Compliance_Monitoring"),
   (36, "Sec_4.01_Civil_Enforcement"), (36, "Appendix_B_Facility_Monitoring_Thresholds")]

#guard countyCitesExist countyCites

/-- State sections relied on: Local Government Code § 573.003 (civil penalty). -/
def cites : List (Code × String) := [(.LG, "573.003")]

#guard citesExist cites

end TxLaw.Harris.Rules.EnvironmentStormwaterDischarges
