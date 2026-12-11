import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42: OSSF planning, agents' programs, site evaluation

The parts of the county's OSSF order (Order of 5-5-2009, adopting 30 TAC
ch. 285 with Harris County insertions marked "Adopted May 5, 2009 - Effective
July 1, 2009") that `OnSiteSewage.lean` leaves out: §§ 285.1 (applicability),
285.4 (facility planning), 285.5 (planning materials), 285.6 (cluster
systems), 285.8 (multiple systems on one large tract), 285.11–285.14
(authorized agents: fees, complaints, program review, revocation, charge-back
fee), 285.20 (executive director's program) and 285.30–285.31 (site
evaluation and selection criteria). Written only from the text in
`data/derived/harris/text.jsonl` (chapter 42), in three passes:

1. **Types** – lots, proposals and preparers, a large tract, deficiencies,
   soil textures.
2. **The text, clause by clause**, section by section.
3. **Statements and proofs**.

**Units.** Areas in square feet (an acre is 43,560 sq ft); tract sizes in
whole acres; flows in gallons per day; distances in feet; boring depths in
inches; slopes in tenths of a percent (`2%` is `20`); effluent quality in
mg/L; money in cents; deadlines in the day kind the text uses (calendar days,
working days or months, named on each definition); calendar dates as
`yyyymmdd` numbers.

**Not modelled:** the tables of § 285.91 the sections point to (Tables V,
VI, IX, X, XIII are modelled in `OnSiteSewage.lean`; here a site's
suitability under them is an input); the contents of "Amendment M(4)"; the
agent's own fee amounts (a parameter); SOAH and commission procedure
(30 TAC chs. 70, 80). This is a reading aid, not legal or engineering advice.

Findings stated as theorems or comments:
* **Who may prepare planning materials.** § 285.5(a)(1) lets the owner or
  installer prepare materials for a standard system; the Harris insertion
  right after it requires a professional engineer or sanitarian for "All
  planning material" (`owner_preparation_conflict`).
* § 285.5(a)(3)'s list of proposals needing a professional engineer ends
  in "or" and is cut off by the Harris block; its last item reappears after
  the impaired-watershed block as "designs demonstrating that the
  requirements of § 285.31(c)(2) ... have been met". It is read here as the
  third PE-only item (`floodway_design_needs_pe`).
* § 285.4(a)(2) caps a manufactured housing community's flow at "not
  exceed 5,000" gallons a day; § 285.8 requires "less than 5,000". Exactly
  5,000 passes one and fails the other (`flow_5000_split`).
* § 285.4 leaves a gap: a lot created between January 1, 1988 and the
  section's effective date, without a site-specific plan and below the
  minimum size, is neither under the lot-size rule (which reaches lots
  created after the effective date) nor within the small-lot permission
  (`lot_1988_gap`).
* § 285.5's Harris insertion sizes NSF Standard 40 aerobic plants "based on
  an assumed organic load of 150 GPD per bedroom": gallons per day is a
  flow, not an organic load. Modelled as a design flow.
* § 285.5 requires electronic monitoring "as outlined in Amendment M(4)",
  which is not in the text.
* § 285.12 sends an agent whose "next annual review" shows the same
  enforcement deficiencies into revocation under § 285.13; if the agent then
  answers sufficiently, § 285.13(d)(2) schedules a review "one year after the
  first review" — a date already passed (`rescheduled_review_in_past`).
* Documentation deficiencies alone never lead to revocation under § 285.12,
  even if the agent never responds (`documentation_never_revokes`).
* § 285.11 sends an agent's complaint follow-up to § 285.71 (agent
  enforcement); § 285.20 sends the executive director's to § 285.70 (owners'
  duties). Kept as written.
* § 285.30(b)(1)(A)'s Class Ia ("sandy textured soils that contain more than
  30% gravel") reads two ways for sandy loam, sandy clay loam and sandy clay
  (`sandy_textured_readings_differ`).
* § 285.30's boring depth is "two feet below the adopted excavation ... or
  to a restrictive horizon, whichever is less" (`boring_depth_min`).
-/

namespace TxLaw.Harris.Rules.BuildingOSSFPlanning

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Who prepares planning materials (§ 285.5(a)). -/
inductive Preparer where
  | owner | installer | sanitarian | engineer
  deriving DecidableEq, Repr

/-- What a proposal is, for § 285.5(a)(2)–(3). -/
structure Proposal where
  /-- Treatment or disposal "not standard as described in Subchapter D". -/
  nonStandard : Bool := false
  /-- Serves manufactured housing communities, RV parks or multi-unit
  developments "where spaces are rented or leased". -/
  rentedSpaces : Bool := false
  /-- A subdivision or development plan under § 285.4(c). -/
  subdivisionPlan : Bool := false
  /-- Multiple treatment and disposal systems on a large tract (§ 285.8). -/
  multipleOnLargeTract : Bool := false
  /-- For a structure not exempted by Occ. Code ch. 1001, subch. B. -/
  structureNotExempt1001 : Bool := false
  /-- A non-standard treatment system requiring secondary treatment. -/
  nonStandardSecondary : Bool := false
  /-- A site in the regulated floodway (§ 285.31(c)(2)). -/
  inFloodway : Bool := false
  deriving DecidableEq, Repr

/-- A lot that would use an OSSF (§ 285.4(a)). -/
structure Lot where
  areaSqFt : Nat
  /-- Served by a public water supply. -/
  publicWater : Bool
  /-- Date the subdivision was platted or created, `yyyymmdd`. -/
  createdOn : Nat
  /-- Had a site-specific sewage disposal plan approved on this date, if any. -/
  sitePlanApprovedOn : Option Nat := none
  deriving DecidableEq, Repr

/-- A request to carry wastewater to another lot (§ 285.4(b)(2)). -/
structure Transport where
  sameOwner : Bool
  /-- "no OSSF authorized under these rules can be installed" on property 1. -/
  noOnsiteOSSFPossible : Bool
  /-- Another owner's land must be crossed. -/
  crossesOthersLand : Bool
  /-- All rights-of-way and permanent easements included. -/
  easementsIncluded : Bool
  /-- Harris insertion: easements filed in the Harris County Real Property Records. -/
  easementsRecorded : Bool
  /-- Affidavit that the § 285.3(b)(3) information is recorded on both deeds,
  stating the properties cannot be sold separately. -/
  deedAffidavit : Bool
  deriving DecidableEq, Repr

/-- A tract with several systems (§ 285.8(a)). -/
structure LargeTract where
  acres : Nat
  /-- Weekdays (Monday–Thursday) used in a calendar year; weekends (Friday–
  Sunday) are unlimited. -/
  weekdaysUsed : Nat
  /-- Used the rest of the year only by employees, volunteers or contractors
  doing work on the tract. -/
  remainderByStaff : Bool
  /-- Combined annual average flow, gallons/day. -/
  combinedAnnualAvg : Nat
  /-- Peak flow of each system, gallons/day. -/
  peaks : List Nat
  /-- Only sewage produced on the tract. -/
  onTractOnly : Bool
  deriving DecidableEq, Repr

/-- Kinds of deficiency in an agent's program (§ 285.12(d)). -/
inductive Deficiency where
  /-- does not consistently provide required documentation -/
  | documentation
  /-- does not consistently enforce -/
  | enforcement
  /-- endangering human health or safety -/
  | endangering
  deriving DecidableEq, Repr

/-- The agent's response to a deficiency report. -/
inductive Response where
  | adequate | inadequate | none
  deriving DecidableEq, Repr

/-- What the executive director does next (§ 285.12(d)). -/
inductive NextStep where
  | noFurtherAction
  | keepWorking
  | reviewInOneYear
  | beginRevocation
  deriving DecidableEq, Repr

/-- Soil textures named in § 285.30(b)(1)(A). -/
inductive Texture where
  | sand | loamySand | sandyLoam | loam | silt | siltLoam | siltyClayLoam | clayLoam
  | sandyClayLoam | sandyClay | siltyClay | clay
  deriving DecidableEq, Repr

inductive SoilClass where
  | Ia | Ib | II | III | IV
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 285.1: purpose and applicability -/

/-- § 285.1(b): the chapter applies to (1) anyone with an ownership interest
in an OSSF, (2) anyone participating in the listed activities, (3) a
governmental entity that is, desires to be, or was an authorized agent. -/
def chapterApplies (ownsInterest participates agentIsWasOrWants : Bool) : Bool :=
  ownsInterest || participates || agentIsWasOrWants

/-- § 285.1(a): "Unauthorized discharge of effluent into or adjacent to the
waters in the state is prohibited." -/
def dischargeLawful (intoOrAdjacentToStateWaters authorized : Bool) : Bool :=
  !intoOrAdjacentToStateWaters || authorized

/-! ### § 285.4: facility planning -/

def acreSqFt : Nat := 43_560

/-- The "effective date of this section" (§ 285.4 is shown "Adopted August
20, 2008, Effective September 11, 2008"). A parameter for the theorems; this
is the default. -/
def s285_4Effective : Nat := 20080911

/-- § 285.4(a)(1)(A)–(B): at least 1/2 acre with public water, one acre
without. -/
def minLotSqFt (publicWater : Bool) : Nat := if publicWater then acreSqFt / 2 else acreSqFt

/-- § 285.4(a)(1): applies to subdivisions "platted or created after the
effective date of this section". -/
def lotSizeRuleApplies (eff : Nat) (l : Lot) : Bool := eff < l.createdOn

/-- § 285.4(a)(2) first sentence: an existing small lot that does not meet
the minimum may use an OSSF if subdivided before January 1, 1988, or if it had
a site-specific plan approved between January 1, 1988 and the effective
date. -/
def smallLotAllowed (eff : Nat) (l : Lot) : Bool :=
  l.createdOn < 19880101 ||
  l.sitePlanApprovedOn.any fun d => 19880101 ≤ d && d ≤ eff

/-- How § 285.4 treats a lot. -/
inductive LotStatus where
  | ok | tooSmall | unaddressed
  deriving DecidableEq, Repr

def lotStatus (eff : Nat) (l : Lot) : LotStatus :=
  if minLotSqFt l.publicWater ≤ l.areaSqFt then .ok
  else if lotSizeRuleApplies eff l then .tooSmall
  else if smallLotAllowed eff l then .ok
  else .unaddressed

/-- § 285.4(a)(1)(C): a manufactured housing community's or rented
multi-unit development's flow "shall not exceed 5,000 gallons per day". -/
def mhcFlowOk (gpd : Nat) : Bool := gpd ≤ 5000

/-- § 285.4(a)(1)(C): the sewage disposal plan is prepared by a professional
engineer or sanitarian. -/
def professional : Preparer → Bool
  | .engineer | .sanitarian => true
  | _ => false

/-- § 285.4(b)(2): carrying wastewater to an OSSF on the owner's other
property. Easements are needed only if another owner's land is crossed. -/
def transportOk (t : Transport) : Bool :=
  t.sameOwner && t.noOnsiteOSSFPossible &&
  (!t.crossesOthersLand || (t.easementsIncluded && t.easementsRecorded)) &&
  t.deedAffidavit

/-- § 285.4(c): subdivision or development planning materials are approved
"prior to submitting an OSSF application" (strictly earlier day). -/
def planApprovedFirst (approvedDay applicationDay : Nat) : Bool := approvedDay < applicationDay

/-- § 285.4(c) Harris insertion: well easements on the plat of a residential
subdivision of two or more lots, unless the feasibility study develops an
alternative strategy. -/
def wellEasementsRequired (lots : Nat) (alternativeStrategy : Bool) : Bool :=
  2 ≤ lots && !alternativeStrategy

/-- § 285.4(c) Harris insertion: the additional submittals for plat review. -/
inductive PlatSubmittal where
  | sealedSurvey | topoOneFoot | femaMap | nrcsSoilMap | boreHolesOnPlat | drainagePlan
  /-- Only if subsurface disposal is proposed: replacement areas outside the
  primary disposal area. -/
  | replacementAreas
  deriving DecidableEq, Repr

def platSubmittals (subsurface : Bool) : List PlatSubmittal :=
  [.sealedSurvey, .topoOneFoot, .femaMap, .nrcsSoilMap, .boreHolesOnPlat, .drainagePlan] ++
  (if subsurface then [.replacementAreas] else [])

/-- § 285.4(c)(1)–(9): what subdivision planning materials include. -/
inductive PlanItem where
  | sitePlan | topoMap | floodplain100 | soilSurvey | waterWells | easements | drainagePlan
  | ossfReport | otherIncludingEdwards
  deriving DecidableEq, Repr

def planItems : List PlanItem :=
  [.sitePlan, .topoMap, .floodplain100, .soilSurvey, .waterWells, .easements, .drainagePlan,
   .ossfReport, .otherIncludingEdwards]

def planComplete (submitted : List PlanItem) (by_ : Preparer) : Bool :=
  professional by_ && planItems.all (submitted.contains ·)

/-! ### § 285.5: planning materials -/

/-- § 285.5(a)(2): proposals needing a professional engineer *or*
sanitarian. -/
def needsPEorPS (p : Proposal) : Bool :=
  p.nonStandard || p.rentedSpaces || p.subdivisionPlan || p.multipleOnLargeTract

/-- § 285.5(a)(3): proposals needing a professional engineer. The third item
is read as the floodway design (see the module note). -/
def needsPE (p : Proposal) : Bool :=
  p.structureNotExempt1001 || p.nonStandardSecondary || p.inFloodway

/-- § 285.5(a)(1)–(3) as the state wrote them. -/
def stateMayPrepare (p : Proposal) : Preparer → Bool
  | .engineer => true
  | .sanitarian => !needsPE p
  | _ => !needsPE p && !needsPEorPS p

/-- § 285.5(a) with the Harris insertion: "All planning material is required
to be prepared by a Professional Engineer or Professional Sanitarian" — and
the PE-only cases still need an engineer. -/
def harrisMayPrepare (p : Proposal) (r : Preparer) : Bool :=
  professional r && stateMayPrepare p r

/-- § 285.5 Harris: grease trap sized by the EPA and UPC methods, "the larger
of the two" (gallons). -/
def greaseTrap (epa upc : Nat) : Nat := max epa upc

/-- § 285.5 Harris: NSF Standard 40 aerobic plants sized at 150 GPD per
bedroom. -/
def aerobicDesignFlow (bedrooms : Nat) : Nat := 150 * bedrooms

/-- § 285.5 Harris: Lake Houston. The main body is where 100 feet or more lie
between parallel banks at normal pool; the rule reaches systems "along the
main body of Lake Houston east of I-45" and "within one thousand feet". -/
def lakeHoustonApplies (eastOfI45 : Bool) (bankSpanFt distanceFt : Nat) : Bool :=
  eastOfI45 && 100 ≤ bankSpanFt && distanceFt ≤ 1000

/-- § 285.5 Harris: within reach of Lake Houston, secondary treatment *and*
nutrient-reduction BMPs. -/
def lakeHoustonOk (secondary nutrientBMP : Bool) : Bool := secondary && nutrientBMP

/-- § 285.5 Harris: in a watershed with a stream segment on the EPA 303(d)
list for bacteria, secondary treatment with 30-day average CBOD and TSS of at
most 10 mg/L. -/
def impairedEffluentOk (cbod tss : Nat) : Bool := cbod ≤ 10 && tss ≤ 10

/-- § 285.5 Harris: the design parameter for engineered one-of-a-kind
systems in such watersheds (mg/L CBOD, TSS). -/
def engineeredDesign : Nat × Nat := (5, 5)

/-- § 285.5 Harris: all the impaired-watershed requirements for a new or
replacement OSSF. -/
def impairedOk (electronicMonitoring : Bool) (cbod tss : Nat) (pumpReturnsBelowStatic : Bool) : Bool :=
  electronicMonitoring && impairedEffluentOk cbod tss && pumpReturnsBelowStatic

/-- § 285.5(b)(2): the executive director answers initial non-standard plans
"within ten calendar days of receipt". -/
def nonStandardReviewDays : Nat := 10

/-- § 285.5 Harris and (b)(3): a proprietary system may be used in Harris
County only if the TCEQ approved it first and the County Engineer approves
it ("Harris County will only review proprietary products previously
approved by the TCEQ"). -/
def proprietaryAllowed (tceqApproved countyEngineerApproved : Bool) : Bool :=
  tceqApproved && countyEngineerApproved

/-- § 285.5 Harris: the County Engineer's answer to a proprietary product. -/
inductive CEAnswer where
  | approve | moreData | deny (reason : String)
  deriving DecidableEq, Repr

/-! ### § 285.6: cluster systems -/

/-- § 285.6(a): cluster systems "are not authorized under this chapter". -/
def clusterAuthorized : Bool := false

/-- § 285.6(b): an existing cluster system may not be repaired, altered or
extended under this chapter. -/
def clusterWorkAllowedUnder285 (_repair _alter _extend : Bool) : Bool := false

/-! ### § 285.8: multiple systems on one large tract -/

/-- § 285.8(a)(2)(A): weekdays "60 ... or less" in a calendar year. -/
def maxWeekdays : Nat := 60

/-- § 285.8(a)(1)–(5). Flows are "less than 5,000" gpd. -/
def largeTractQualifies (t : LargeTract) : Bool :=
  100 ≤ t.acres && t.weekdaysUsed ≤ maxWeekdays && t.remainderByStaff &&
  t.combinedAnnualAvg < 5000 && t.peaks.all (· < 5000) && t.onTractOnly

/-- § 285.8(b): what the owner submits. -/
inductive TractSubmittal where
  | application | planningMaterials | siteEvaluation | existingSystemsInfo | fee
  deriving DecidableEq, Repr

def tractSubmittals : List TractSubmittal :=
  [.application, .planningMaterials, .siteEvaluation, .existingSystemsInfo, .fee]

/-- § 285.8(c): the permitting authority forwards "within five working days
after receipt". -/
def forwardWorkingDays : Nat := 5

/-- § 285.8(c): the executive director decides "within 30 working days after
receipt ... from the permitting authority". -/
def determinationWorkingDays : Nat := 30

/-- § 285.8(c): the three determinations. -/
inductive Determination where
  | permittable | doesNotMeet | incomplete
  deriving DecidableEq, Repr

/-- § 285.8(d): what follows a determination. -/
def afterDetermination : Determination → String
  | .permittable => "authorization to construct for new systems, permit for existing (§ 285.8(d)(1))"
  | .doesNotMeet => "owner may be required to apply under 30 TAC ch. 205 or 305 (§ 285.8(d)(2))"
  | .incomplete => "no consequence stated"

/-- § 285.8(e): a notice of approval needs every system, existing ones
included, to meet the chapter. -/
def noticeOfApproval (systemsComply : List Bool) : Bool := systemsComply.all id

/-- § 285.8(f): the yearly flow report is due "in the month following the
anniversary month" of the notice of approval (months 1–12). -/
def reportMonth (noaMonth : Nat) : Nat := noaMonth % 12 + 1

/-! ### § 285.11: authorized agents -/

/-- § 285.11(b): $10 per permit for the On-Site Wastewater Treatment Research
Council, on top of the agent's own fee (a parameter, "set by the authorized
agent"). -/
def researchCouncilFee : Nat := 10_00

def permitCharge (agentFee : Nat) : Nat := agentFee + researchCouncilFee

/-- § 285.11(c): complaints investigated "within 30 days after receipt". -/
def agentComplaintDays : Nat := 30

/-- § 285.11(e)(1): change of designated representative reported within
30 days. -/
def drChangeNoticeDays : Nat := 30

/-- § 285.11(e)(2): monthly activity report "within ten days after the end of
the month". -/
def monthlyReportDays : Nat := 10

/-- § 285.11(d): where an appeal goes. The Harris insertion sends appeals
from the designated representative to Commissioners Court; other appeals of
the agent follow its own order. -/
def appealForum (fromDesignatedRepresentative : Bool) : String :=
  if fromDesignatedRepresentative then "Commissioners Court of Harris County"
  else "procedure in the authorized agent's order, ordinance, or resolution"

/-! ### § 285.12: review of locally administered programs -/

/-- § 285.12(a): "Not more than once a year": reviews in distinct years. -/
def reviewsOk (years : List Nat) : Bool := years.Nodup

/-- § 285.12(b)(1): the five processes evaluated. -/
def processesEvaluated : List String :=
  ["administrative", "planning material review", "permitting", "inspection", "complaint resolution"]

/-- § 285.12(c)(2): report by certified mail "within 60 days after completing
the review". -/
def reportDays : Nat := 60

/-- § 285.12(d): agent's written plan "within 45 days after the date of the
executive director's report". -/
def agentResponseDays : Nat := 45

/-- § 285.12(d)(1)–(3): the executive director's next step. `repeatAtNextReview`:
the next annual review found the same deficiencies. -/
def nextStep (d : Deficiency) (r : Response) (repeatAtNextReview : Bool) : NextStep :=
  match d with
  | .documentation => if r == .adequate then .noFurtherAction else .keepWorking
  | .enforcement =>
    if r == .adequate && !repeatAtNextReview then .reviewInOneYear else .beginRevocation
  | .endangering => .beginRevocation

/-! ### § 285.13: revocation of delegation -/

/-- § 285.13(b)(2): letter documenting the meeting "within ten days after the
meeting". -/
def meetingLetterDays : Nat := 10

/-- § 285.13(c): written response "within 90 days after the date of the
executive director's letter". -/
def revocationResponseDays : Nat := 90

/-- § 285.13(e)(3)(B): hearing notice "at least 20 days before the public
hearing". -/
def hearingNoticeDays : Nat := 20

def hearingNoticeOk (publishedDay hearingDay : Nat) (hasTimeDateLocation newspaper : Bool) : Bool :=
  hasTimeDateLocation && newspaper && publishedDay + hearingNoticeDays ≤ hearingDay

/-- § 285.13(d)(2) and § 285.12(d)(2): another review "one year after the
first review" (a year as 365 days). -/
def rescheduledReview (firstReviewDay : Nat) : Nat := firstReviewDay + 365

/-- § 285.13(f)–(g): the commission's choices after an opportunity for
hearing; or revocation by consent without a hearing. -/
inductive CommissionAction where
  | revoke (withChargeBack : Bool) | requireAction | noAction
  deriving DecidableEq, Repr

def hearingNeeded (consentedInWriting : Bool) : Bool := !consentedInWriting

/-- § 285.13(h): on revocation the executive director runs the program from
the date of revocation. -/
def edTakesOverOn (revocationDay : Nat) : Nat := revocationDay

/-! ### § 285.14: charge-back fee -/

/-- § 285.14(a): "not to exceed $500 per permit". -/
def chargeBackCap : Nat := 500_00

def chargeBackOk (perPermit : Nat) : Bool := perPermit ≤ chargeBackCap

/-- § 285.14(a): assessed for each OSSF permit issued in the jurisdiction. -/
def chargeBackTotal (perPermit permits : Nat) : Nat := perPermit * permits

/-- § 285.14(a): who may be charged: entities that repealed their order or
had their delegation revoked. -/
def chargeable (repealed revoked : Bool) : Bool := repealed || revoked

/-- § 285.14(b): what the commission order includes. -/
def orderContents : List String :=
  ["types of OSSFs typically installed and inspected", "number installed over the preceding five years",
   "distance of courthouse or city hall from nearest regional office",
   "Comptroller's current mileage rate", "amount of the charge-back fee"]

/-- § 285.14(b)–(c): agreement leads to a recommendation for commission
approval; disagreement to a SOAH contested case. -/
def chargeBackRoute (entityAgrees : Bool) : String :=
  if entityAgrees then "ED recommends; commission approves and orders" else "SOAH contested case"

/-- § 285.14(d): billed "no more frequently than quarterly and no less than
annually" (interval in months). -/
def billingIntervalOk (months : Nat) : Bool := 3 ≤ months && months ≤ 12

/-- § 285.14(d): payment due "within 30 days from the invoice date". -/
def paymentDueDays : Nat := 30

/-! ### § 285.20: executive director's program -/

/-- § 285.20(b): complaints investigated "within 30 days after receipt". -/
def edComplaintDays : Nat := 30

/-- § 285.20(c): appeals in writing to the director of the regional office. -/
def edAppealOk (inWriting toRegionalDirector : Bool) : Bool := inWriting && toRegionalDirector

/-! ### § 285.30: site evaluation -/

/-- § 285.30(a): performed by a site evaluator or professional engineer. -/
inductive Evaluator where
  | siteEvaluator | engineer | other
  deriving DecidableEq, Repr

def evaluatorOk : Evaluator → Bool
  | .other => false
  | _ => true

/-- § 285.30(b)(1): two borings or pits, at opposite ends of the disposal
area; more may be required where soil varies. -/
def boringsOk (count required : Nat) (oppositeEnds : Bool) : Bool :=
  max 2 required ≤ count && oppositeEnds

/-- § 285.30(b)(1): borings go "two feet below the adopted excavation of the
disposal area, or to a restrictive horizon, whichever is less" (inches). -/
def boringDepth (excavationIn : Nat) (restrictiveIn : Option Nat) : Nat :=
  match restrictiveIn with
  | some r => min (excavationIn + 24) r
  | none => excavationIn + 24

/-- Sandy textures in the narrow sense (sand, loamy sand). -/
def narrowSandy : Texture → Bool
  | .sand | .loamySand => true
  | _ => false

/-- Sandy textures in the broad sense: any texture named "sandy" or sand. -/
def broadSandy : Texture → Bool
  | .sand | .loamySand | .sandyLoam | .sandyClayLoam | .sandyClay => true
  | _ => false

/-- § 285.30(b)(1)(A) classes from texture alone (Ib, II, III, IV). -/
def baseClass : Texture → SoilClass
  | .sand | .loamySand => .Ib
  | .sandyLoam | .loam => .II
  | .silt | .siltLoam | .siltyClayLoam | .clayLoam | .sandyClayLoam | .sandyClay => .III
  | .siltyClay | .clay => .IV

/-- § 285.30(b)(1)(A): Class Ia is "sandy textured soils that contain more
than 30% gravel"; `broad` picks the reading of "sandy textured". -/
def soilClass (broad : Bool) (t : Texture) (gravelPct : Nat) : SoilClass :=
  if (if broad then broadSandy t else narrowSandy t) && 30 < gravelPct then .Ia else baseClass t

/-- § 285.30(b)(1)(B): Class II and III soils with gravel need a sieve
analysis. -/
def sieveRequired (c : SoilClass) (hasGravel : Bool) : Bool :=
  hasGravel && (c == .II || c == .III)

/-- § 285.30(b)(1)(C): a restrictive horizon — an abrupt change from a sandy
or loamy surface to a clayey subsoil or rock-like material an auger will not
penetrate; or (Harris) a subsoil with more clay than the layer above that
impedes water. -/
def restrictive (abruptChange augerRefuses higherClayImpeding : Bool) : Bool :=
  (abruptChange && augerRefuses) || higherClayImpeding

/-- § 285.30(b)(1)(D): look for groundwater "within 24 inches of the bottom of
the excavation". -/
def groundwaterZoneIn : Nat := 24

/-- § 285.30(b)(1)(D)(i)–(ii): who settles a groundwater disagreement. -/
def groundwaterDecider (disagree nrcsExists disagreeWithNrcs : Bool) : String :=
  if !disagree then "site evaluator or engineer"
  else if nrcsExists && !disagreeWithNrcs then "NRCS soil survey, verified by the designated representative"
  else "designated representative, after the owner's optional certified soil scientist"

/-- § 285.30(b)(2)(B): the 100-year floodplain from FEMA maps, or from a
professional engineer's flood study when FEMA maps are not available. -/
def floodSourceOk (femaAvailable usedFema usedPEStudy : Bool) : Bool :=
  if femaAvailable then usedFema else usedPEStudy

/-! ### § 285.31: selection criteria -/

/-- § 285.31(b): a standard subsurface absorption system if every criterion
is suitable, or under a § 285.91(5) exception (an input). -/
def standardAllowed (criteria : List Bool) (tableVException : Bool) : Bool :=
  criteria.all id || tableVException

/-- § 285.31(b): otherwise a proprietary or non-standard system whose own
criteria are met. -/
def systemAllowed (criteria : List Bool) (tableVException altCriteriaMet : Bool) : Bool :=
  standardAllowed criteria tableVException || altCriteriaMet

/-- § 285.31(c)(1): "Uniform slopes under 30% are suitable" (tenths of a
percent). -/
def slopeSuitable (slope10 : Nat) (uniform : Bool) : Bool := uniform && slope10 < 300

/-- § 285.31(c)(1): below 2%, steps for surface drainage. -/
def drainageStepsNeeded (slope10 : Nat) : Bool := slope10 < 20

/-- § 285.31(c)(2): in the regulated floodway a professional engineer shows
no flood rise, buried components (bar risers etc.) without fill, and
non-buried components above the 100-year flood. -/
def floodwayOk (noRise buriedWithoutFill elevatedAbove100yr : Bool) : Bool :=
  noRise && buriedWithoutFill && elevatedAbove100yr

/-- § 285.31(c)(2): in the 100-year floodplain, planning materials show how
tank flotation is eliminated. -/
def floodplainOk (inFloodplain flotationAddressed : Bool) : Bool := !inFloodplain || flotationAddressed

/-! ## 3. Statements and proofs -/

def countyCites : List (Nat × String) :=
  [(42, "Section_285.1_Purpose_And_Applicability"), (42, "Section_285.4_Facility_Planning"),
   (42, "Section_285.5_Submittal_Requirements_For_Planning_Materials"),
   (42, "Section_285.6_Cluster_Systems"),
   (42, "Section_285.8_Multiple_On-Site_Sewage_Facility_(OSSF)_Systems_On_One_Large_Tract_Of_Land"),
   (42, "Section_285.11_General_Requirements"),
   (42, "Section_285.12_Review_Of_Locally_Administered_Programs"),
   (42, "Section_285.13_Revocation_Of_Authorized_Agent_Delegation"),
   (42, "Section_285.14_Charge-Back_Fee"), (42, "Section_285.20_General_Requirements"),
   (42, "Section_285.30_Site_Evaluation"),
   (42, "Section_285.31_Selection_Criteria_For_Treatment_And_Disposal_Systems")]

#guard countyCitesExist countyCites

/-- The state sections relied on: the charge-back fee (§ 285.14) and the
research council fee (§ 285.11). -/
def cites : List (Code × String) := [(.HS, "366.059"), (.HS, "367.010")]

#guard citesExist cites

/-! ### § 285.1 -/

theorem owner_covered (p g : Bool) : chapterApplies true p g = true := by simp [chapterApplies]

theorem unauthorized_discharge_unlawful : dischargeLawful true false = false := rfl

/-! ### § 285.4 -/

/-- Half an acre is 21,780 sq ft. -/
theorem half_acre : minLotSqFt true = 21_780 ∧ minLotSqFt false = 43_560 := by decide

/-- Without public water the minimum lot is twice as large. -/
theorem no_public_water_doubles : minLotSqFt false = 2 * minLotSqFt true := by decide

/-- A new 0.4-acre lot is too small; a 1987 lot of the same size is fine. -/
theorem new_vs_old_small_lot :
    lotStatus s285_4Effective { areaSqFt := 17_424, publicWater := true, createdOn := 20100101 } = .tooSmall ∧
    lotStatus s285_4Effective { areaSqFt := 17_424, publicWater := true, createdOn := 19870601 } = .ok := by
  decide

/-- **The 1988 gap.** A 1995 lot below the minimum, without a site-specific
plan, is under neither rule; with a plan approved in 1995 it is allowed. -/
theorem lot_1988_gap :
    lotStatus s285_4Effective { areaSqFt := 17_424, publicWater := true, createdOn := 19950101 } =
      .unaddressed ∧
    lotStatus s285_4Effective { areaSqFt := 17_424, publicWater := true, createdOn := 19950101,
                                sitePlanApprovedOn := some 19950301 } = .ok := by decide

/-- A lot meeting the minimum is fine whenever it was created. -/
theorem big_lot_ok (eff : Nat) (l : Lot) (h : minLotSqFt l.publicWater ≤ l.areaSqFt) :
    lotStatus eff l = .ok := by simp [lotStatus, h]

/-- **5,000 gallons a day.** Allowed for a manufactured housing community
under § 285.4, not for a large tract under § 285.8. -/
theorem flow_5000_split (t : LargeTract) (h : t.combinedAnnualAvg = 5000) :
    mhcFlowOk 5000 = true ∧ largeTractQualifies t = false := by
  simp [mhcFlowOk, largeTractQualifies, h]

/-- Transport without recorded easements fails when another's land is
crossed, but easements do not matter when it is not. -/
theorem transport_easements :
    transportOk ⟨true, true, true, true, false, true⟩ = false ∧
    transportOk ⟨true, true, false, false, false, true⟩ = true := by decide

/-- No transport between different owners. -/
theorem transport_same_owner (t : Transport) (h : t.sameOwner = false) : transportOk t = false := by
  simp [transportOk, h]

/-- Subsurface disposal adds the replacement-area submittal. -/
theorem subsurface_adds_one :
    (platSubmittals true).length = 7 ∧ (platSubmittals false).length = 6 := by decide

/-- A one-lot plat needs no well easements; a two-lot plat does unless the
feasibility study offers another strategy. -/
theorem well_easements : wellEasementsRequired 1 false = false ∧ wellEasementsRequired 2 false = true ∧
    wellEasementsRequired 2 true = false := by decide

/-- Subdivision materials prepared by an owner are incomplete. -/
theorem owner_plan_incomplete (s : List PlanItem) : planComplete s .owner = false := rfl

/-! ### § 285.5 -/

/-- **Owner preparation: state text and Harris insertion conflict.** For an
ordinary standard system the state text lets the owner prepare the planning
materials; the Harris insertion does not. -/
theorem owner_preparation_conflict :
    stateMayPrepare {} .owner = true ∧ harrisMayPrepare {} .owner = false := by decide

/-- Under the Harris reading only professionals ever prepare. -/
theorem harris_only_professionals (p : Proposal) (r : Preparer) (h : harrisMayPrepare p r = true) :
    professional r = true := by
  simp [harrisMayPrepare] at h; exact h.1

/-- An engineer may always prepare, under either reading. -/
theorem engineer_always (p : Proposal) : harrisMayPrepare p .engineer = true := rfl

/-- A floodway design needs an engineer; a sanitarian will not do. -/
theorem floodway_design_needs_pe :
    harrisMayPrepare { inFloodway := true } .sanitarian = false := by decide

/-- A rented-space proposal may be prepared by a sanitarian but not an
installer. -/
theorem rented_spaces :
    harrisMayPrepare { rentedSpaces := true } .sanitarian = true ∧
    stateMayPrepare { rentedSpaces := true } .installer = false := by decide

/-- The grease trap is never smaller than either method's size. -/
theorem grease_trap_covers (a b : Nat) : a ≤ greaseTrap a b ∧ b ≤ greaseTrap a b := by
  simp [greaseTrap]; omega

/-- A 3-bedroom NSF 40 aerobic plant is sized at 450 gallons a day. -/
theorem aerobic_three_bedrooms : aerobicDesignFlow 3 = 450 := rfl

/-- The engineered design parameter meets the impaired-watershed limit with
room to spare. -/
theorem engineered_design_meets : impairedEffluentOk engineeredDesign.1 engineeredDesign.2 = true := rfl

/-- 11 mg/L CBOD fails in an impaired watershed. -/
theorem cbod_11_fails (tss : Nat) : impairedEffluentOk 11 tss = false := rfl

/-- Lake Houston: 1,000 feet is within; 1,001 feet is not; a narrow arm
(under 100 feet between banks) is not the main body; west of I-45 the rule
does not reach. -/
theorem lake_houston_reach :
    lakeHoustonApplies true 100 1000 = true ∧ lakeHoustonApplies true 100 1001 = false ∧
    lakeHoustonApplies true 99 10 = false ∧ lakeHoustonApplies false 500 10 = false := by decide

/-- A proprietary product the TCEQ has not approved is never allowed, whatever
the County Engineer says. -/
theorem proprietary_needs_tceq (ce : Bool) : proprietaryAllowed false ce = false := rfl

/-! ### § 285.6 -/

theorem no_cluster_work (a b c : Bool) : clusterAuthorized = false ∧ clusterWorkAllowedUnder285 a b c = false :=
  ⟨rfl, rfl⟩

/-! ### § 285.8 -/

/-- A 120-acre camp used weekends and 60 weekdays, flows under 5,000,
qualifies; 61 weekdays does not. -/
theorem camp_qualifies :
    largeTractQualifies ⟨120, 60, true, 3000, [1500, 2000], true⟩ = true ∧
    largeTractQualifies ⟨120, 61, true, 3000, [1500, 2000], true⟩ = false := by decide

/-- 99 acres never qualifies. -/
theorem under_100_acres (t : LargeTract) (h : t.acres < 100) : largeTractQualifies t = false := by
  simp [largeTractQualifies]; omega

/-- From the owner's submission to the executive director's answer: at most
5 + 30 = 35 working days. -/
theorem tract_answer_bound : forwardWorkingDays + determinationWorkingDays = 35 := rfl

/-- An `incomplete` determination has no stated consequence. -/
theorem incomplete_no_consequence : afterDetermination .incomplete = "no consequence stated" := rfl

/-- One noncompliant existing system blocks the notice of approval. -/
theorem existing_blocks : noticeOfApproval [true, true, false] = false := rfl

/-- A notice of approval in December: report due in January; in March, April. -/
theorem report_month : reportMonth 12 = 1 ∧ reportMonth 3 = 4 := by decide

/-! ### §§ 285.11–285.14 -/

/-- Whatever the agent's fee, a permit costs exactly $10 more. -/
theorem research_fee_added (f : Nat) : permitCharge f - f = 10_00 := by simp [permitCharge, researchCouncilFee]

/-- Agents and the executive director share the 30-day complaint window. -/
theorem same_complaint_window : agentComplaintDays = edComplaintDays := rfl

/-- Harris County routes designated-representative appeals to Commissioners
Court. -/
theorem dr_appeal_forum : appealForum true = "Commissioners Court of Harris County" := rfl

/-- Two reviews in one year break § 285.12(a). -/
theorem two_reviews_one_year : reviewsOk [2020, 2020] = false ∧ reviewsOk [2020, 2021] = true := by decide

/-- **Documentation deficiencies never lead to revocation** under
§ 285.12, however the agent responds. -/
theorem documentation_never_revokes (r : Response) (b : Bool) :
    nextStep .documentation r b ≠ .beginRevocation := by
  cases r <;> simp [nextStep]

/-- Endangering health always leads to revocation proceedings. -/
theorem endangering_always_revokes (r : Response) (b : Bool) : nextStep .endangering r b = .beginRevocation :=
  rfl

/-- Silence on an enforcement deficiency starts revocation. -/
theorem silence_on_enforcement : nextStep .enforcement .none false = .beginRevocation := rfl

/-- **The rescheduled review is already past.** When revocation begins
because the next annual review (a year after the first) found the same
deficiencies, a review "one year after the first review" falls before the
date § 285.13's process even starts. -/
theorem rescheduled_review_in_past (first processStart : Nat) (h : first + 365 < processStart) :
    rescheduledReview first < processStart := by
  simp [rescheduledReview]; omega

/-- The agent gets twice as long to answer a revocation letter (90 days) as
a deficiency report (45 days). -/
theorem response_windows : revocationResponseDays = 2 * agentResponseDays := rfl

/-- Notice published 20 days before the hearing is enough; 19 is not. -/
theorem notice_20 : hearingNoticeOk 0 20 true true = true ∧ hearingNoticeOk 1 20 true true = false := by
  decide

/-- Consent removes the hearing. -/
theorem consent_no_hearing : hearingNeeded true = false := rfl

/-- The charge-back fee for any number of permits is at most $500 each. -/
theorem chargeBack_bound (fee n : Nat) (h : chargeBackOk fee = true) :
    chargeBackTotal fee n ≤ 500_00 * n := by
  have h' : fee ≤ 500_00 := of_decide_eq_true h
  simp only [chargeBackTotal]; exact Nat.mul_le_mul_right n h'

/-- Monthly billing is too frequent; billing every two years too rare. -/
theorem billing_bounds : billingIntervalOk 1 = false ∧ billingIntervalOk 3 = true ∧
    billingIntervalOk 12 = true ∧ billingIntervalOk 24 = false := by decide

/-- An entity that kept its order and its delegation owes no charge-back. -/
theorem no_chargeBack_for_active : chargeable false false = false := rfl

/-! ### §§ 285.30–285.31 -/

/-- Boring depth is never more than two feet below the excavation, and never
past a restrictive horizon. -/
theorem boring_depth_min (e r : Nat) :
    boringDepth e (some r) ≤ e + 24 ∧ boringDepth e (some r) ≤ r := by
  simp [boringDepth]; omega

/-- One boring is never enough; additional borings the authority requires
count. -/
theorem borings : boringsOk 1 0 true = false ∧ boringsOk 2 0 true = true ∧ boringsOk 2 3 true = false := by
  decide

/-- Sand and loamy sand split at 30% gravel: 30% is Ib, 31% is Ia. -/
theorem gravel_split (b : Bool) : soilClass b .sand 30 = .Ib ∧ soilClass b .sand 31 = .Ia := by
  cases b <;> decide

/-- **"Sandy textured" reads two ways.** Sandy clay with 40% gravel is
Class III in the narrow reading and Ia in the broad one. -/
theorem sandy_textured_readings_differ :
    soilClass false .sandyClay 40 = .III ∧ soilClass true .sandyClay 40 = .Ia := by decide

/-- Without heavy gravel the two readings agree. -/
theorem readings_agree_low_gravel (b : Bool) (t : Texture) (g : Nat) (h : g ≤ 30) :
    soilClass b t g = baseClass t := by
  simp [soilClass]; intro _; omega

/-- Sieve analysis is never required for Class IV soil. -/
theorem no_sieve_IV (g : Bool) : sieveRequired .IV g = false := by cases g <;> rfl

/-- FEMA maps, when they exist, must be used. -/
theorem fema_first : floodSourceOk true false true = false := rfl

/-- A 30% slope is not "under 30%"; 1.9% needs drainage steps, 2% does not. -/
theorem slopes : slopeSuitable 300 true = false ∧ slopeSuitable 299 true = true ∧
    drainageStepsNeeded 19 = true ∧ drainageStepsNeeded 20 = false := by decide

/-- If every criterion is suitable, a standard system may be used. -/
theorem all_suitable_standard (x : Bool) : standardAllowed [true, true, true] x = true := by
  cases x <;> rfl

/-- One unsuitable criterion, no exception, no alternative: nothing may be
used. -/
theorem nothing_allowed : systemAllowed [true, false] false false = false := rfl

/-- A floodway design fails if any one demonstration is missing. -/
theorem floodway_all_three (a b : Bool) : floodwayOk a b false = false := by cases a <;> cases b <;> rfl

/-! ### Worked cases -/

-- A half-acre lot with public water created in 2012: fine; without public water: too small.
example : lotStatus s285_4Effective { areaSqFt := 21_780, publicWater := true, createdOn := 20120101 } = .ok ∧
    lotStatus s285_4Effective { areaSqFt := 21_780, publicWater := false, createdOn := 20120101 } = .tooSmall := by
  decide
-- A grease trap: EPA method 750 gal, UPC 1,000 gal: 1,000 gal.
example : greaseTrap 750 1000 = 1000 := rfl
-- In an impaired watershed: monitoring, 8/9 mg/L effluent and pump return: compliant.
example : impairedOk true 8 9 true = true := rfl
-- Charge-back of $350 on 40 permits: $14,000.
example : chargeBackOk 350_00 = true ∧ chargeBackTotal 350_00 40 = 14_000_00 := by decide
-- Borings for a 24-inch excavation with clay at 36 inches stop at 36; without one, 48.
example : boringDepth 24 (some 36) = 36 ∧ boringDepth 24 none = 48 := by decide
-- Loam with gravel: Class II, needs a sieve analysis.
example : soilClass false .loam 20 = .II ∧ sieveRequired .II true = true := by decide

end TxLaw.Harris.Rules.BuildingOSSFPlanning
