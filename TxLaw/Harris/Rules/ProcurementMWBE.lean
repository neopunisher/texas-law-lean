import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Subchapter 15D: Minority- and Woman-Owned Business Enterprise Program Policy

A rules block for the county's M/WBE Program Policy (Order of 11-10-2020, as
amended by Order of 1-4-2022), written from the county code text as downloaded
(`data/derived/harris/text.jsonl`). Three passes, as in `TxLaw.Rules.Theft`:
1. types, 2. the text clause by clause, 3. statements and proofs, then worked
cases.

What is modelled:

* § I, the Office (OEEO) and the Program; § II, the definitions other rules
  use: MBE, WBE, Business, Contract (and its exclusions), Bid, "Days" and its
  computation rule, Joint Venture, Reconsideration Official.
* § III.A, the OEEO's duties (as an enumerated list) and the Director's
  reporting line; § III.B, the departments' duties with their 10- and 5-
  business-day lead times.
* § IV.A–B, the race- and gender-neutral measures; § V, the 30 % Annual
  Aspirational Goal.
* § VI.A eligibility; § VI.B Contract Goals; § VI.C counting participation,
  the Commercially Useful Function test and its 30 % presumption; the trucking
  factors; § VI.D Utilization Plans, Good Faith Efforts and reconsideration;
  § VI.E performance compliance, substitution for good cause, scope
  reductions; § 8 sanctions; § 9 federal law; § 10 effective date and sunset.

Units: money in cents; shares in basis points (`10_000` is 100 %); dates as
`yyyymmdd` numbers; periods in days (calendar or business, as named). Which
days are business days, and which days county offices are closed, are
parameters (`open`/`closed : Nat → Bool`), since the text names federal
holidays and closures but no calendar.

Findings, each stated as a theorem or named in a comment:

* § II defines "Minority", but the MBE definition never uses it: an MBE is a
  firm owned by "individuals who are socially disadvantaged", so a firm's
  minority ownership does not enter the test (`mbe_ignores_minority`). It also
  asks for ownership by the "socially disadvantaged" but control by the
  "socially and economically disadvantaged", two different groups.
* "Small business concern" is used in the MBE and WBE definitions but defined
  only for DBEs (by reference to 49 C.F.R. part 26); it is a parameter here.
* § III.B's list says "[There is no item 4 in adopted Policy.]": the
  department duties skip from 3 to 5.
* § VI.B bases a Contract Goal on "the percentage availability of at least
  three Certified MBEs and three Certified WBEs"; the § II definition of
  Contract Goal has no such minimum. Read as a precondition or not, the
  readings differ (`goal_readings_differ`).
* § VI.C's last paragraph cites "the section entitled \" in determining ...":
  the section title is missing from the text (it is the Trucking Company
  Factors, which follow). Read so here.
* Trucking: § 5's cap and its worked example agree (`trucking_example`).
* § VI.D: the reconsideration decision is due "with 15 business days" without
  saying from when; read here as from the request (`reconsideration_*`).
* § VI.E: when substitution fails, Good Faith Efforts are due "within 14
  calendar days of the approved substitution", a substitution which by
  hypothesis did not happen. Read as 14 days from OEEO's approval of the
  termination.
* Numbering: the sections run I–VI, then "Sec 8", "Sec 9", and two "Sec 10"
  (effective date, sunset); there is no Sec VII.
* § 10: the Policy applies to Bids "advertised after [date]": the date was
  never filled in. A parameter here (`appliesToBid`).
* § 10 Sunset: "five years from adoption of this Policy". Adopted 11-10-2020
  (sunset 11-10-2025) or re-adopted 1-4-2022 (sunset 1-4-2027); on either
  reading the sunset falls before or near the date the code was downloaded,
  and the code still prints the Policy (`sunset_readings`).

Not modelled: the content of the Disparity Study, the County's list of
recognized certifying agencies, the forms (Utilization Plan, Letter of
Intent, Supplemental Change Order Form). This is a reading aid, not legal
advice.
-/

namespace TxLaw.Harris.Rules.ProcurementMWBE

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- A business, as the § II definitions ask about it. Shares in basis points. -/
structure Firm where
  /-- "organized for-profit" (Business, Business Concern or Business Enterprise). -/
  forProfit : Bool := true
  /-- "with a place of business located in the United States". -/
  usPlaceOfBusiness : Bool := true
  /-- A "small business concern". The Policy defines this only for DBEs (by
  reference to 49 C.F.R. part 26); here it is a fact supplied from outside. -/
  smallBusiness : Bool := true
  /-- Share owned by individuals "who are socially disadvantaged" (MBE). -/
  sociallyDisadvantagedOwnedBp : Nat := 0
  /-- Management and daily operations controlled by "socially and economically
  disadvantaged individuals" (MBE). -/
  controlledBySED : Bool := false
  /-- Share owned by Minority individuals (Black, Hispanic, Native, Asian
  Americans, or other Minorities defined in the Disparity Study). -/
  minorityOwnedBp : Nat := 0
  /-- Share owned by women (WBE). -/
  womenOwnedBp : Nat := 0
  /-- Management and daily operations controlled by one or more of the women. -/
  controlledByWomen : Bool := false
  /-- "has a place of business located within the County's Marketplace". -/
  inMarketplace : Bool := true
  /-- Certified as an MBE by a government agency recognized by the County. -/
  certifiedMBE : Bool := false
  /-- Certified as a WBE. -/
  certifiedWBE : Bool := false
  deriving DecidableEq, Repr

/-- The kinds of arrangement the § II "Contract" definition excludes. -/
inductive Arrangement where
  | goodsOrServices
  | leaseOfRealProperty | paymentToGovernment | employeeReimbursement | utilities
  | collectiveBargaining | notForProfitContract
  deriving DecidableEq, Repr

/-- The OEEO's duties listed in § III.A, in the text's order. -/
inductive OEEODuty where
  | reviewMonitorEnsureCompliance | proceduresToCompete | reviewContractLanguage
  | verifyCertification | reviewBidsAndSolicitations | reviewRequestsAndCriteria
  | preSolicitationDiscussions | goalSettingMethodology | setContractGoals
  | attendConferences | evaluateGoalOrGFE | determineCUF | monitorAndReport
  | promptPaymentMonitoring | performanceAndCloseout | semiAnnualReviews
  | programElements | periodicReports | recommendChanges | assistDepartments
  | outreach | technicalAssistance | encourageJointVentures | promoteProgram
  | training | collectData | complaints | referFraud | administerDBE
  deriving DecidableEq, Repr

/-- The departments' duties listed in § III.B (items 1–3 and 5–17; there is no
item 4). -/
inductive DeptDuty where
  | designateOfficer | notifyOEEO | unbundle | forwardAdvertisement | includeProvisions
  | identifyFirms | assistGoals | manageContracts | compileData | provideContractInfo
  | notifyMeetings | requirePayRequestInfo | closeoutSupport | outreachEvents
  | advertiseOpportunities | forecasts
  deriving DecidableEq, Repr

/-- The race- and gender-neutral measures of § IV.A, and § IV.B's
"additional measures" the Director adopts with Purchasing and User
Departments. -/
inductive NeutralMeasure where
  | bidSchedules | solicitationTimes | segmenting | timelyInformation | trainingSeminars
  | bondingFinancingAssistance | advertisingPeriod | preBidConferences
  | reviewRetainageBondingInsurance | mobilizationPayments | promptPayment
  | enforcePromptPayment | goalFreeProcurement | collectSubcontractorBids
  | referDiscriminationComplaints
  | additional (description : String)
  deriving DecidableEq, Repr

/-- What an MBE or WBE does on a Contract, for § VI.C. Values in cents. -/
structure Participation where
  /-- Certified at the time of Bid submission (§ VI.A). -/
  certifiedAtBid : Bool := true
  /-- Performing a Commercially Useful Function, as finally determined. -/
  cuf : Bool := true
  /-- Work performed with its own forces, including supplies and equipment it
  obtains itself for the work. -/
  ownForces : Nat := 0
  /-- Supplies and equipment it buys or leases from the Prime Contractor or
  its affiliate (never counted). -/
  fromPrime : Nat := 0
  /-- Fees or commissions for a bona fide service, or for bonds or insurance
  the Contract requires. -/
  fees : Nat := 0
  /-- The County found the fee reasonable and not excessive. -/
  feesReasonable : Bool := true
  /-- Work it subcontracts to another MBE or WBE. -/
  subToCertified : Nat := 0
  /-- Work it subcontracts to a non-certified firm (never counted). -/
  subToNonCertified : Nat := 0
  /-- Expenditures for materials or supplies. -/
  materials : Nat := 0
  /-- It orders and pays for them in full on its own credit and bears the risk. -/
  materialsOwnCredit : Bool := true
  /-- Amount actually paid to it so far. -/
  paid : Nat := 0
  deriving DecidableEq, Repr

/-- A trucking firm's trucks on one contract, for the Trucking Company
Factors. Values are the value of transportation services, in cents. -/
structure Trucking where
  /-- Manages and supervises the entire trucking operation it is responsible
  for, with no contrived arrangement. -/
  managesOperation : Bool := true
  /-- Number of fully licensed, insured, operational trucks it owns and
  operates on the Contract (it needs at least one). -/
  ownTrucksCount : Nat
  /-- Services by trucks it owns, insures and operates, with drivers it employs. -/
  own : Nat := 0
  /-- Services by trucks leased from another MBE or WBE (including a certified
  owner-operator). -/
  leasedFromCertified : Nat := 0
  /-- Services by trucks leased without drivers from a non-certified truck
  leasing company, driven by its own employees. -/
  leasedNoDriverOwnEmployees : Nat := 0
  /-- Services by trucks leased with drivers from a non-certified firm. -/
  leasedWithDriverNonCertified : Nat := 0
  /-- Fees or commissions it receives from those non-certified leases, on the
  part above the cap. -/
  leaseFeesOnExcess : Nat := 0
  deriving DecidableEq, Repr

/-- A truck lease, for paragraph 6's lease requirements. -/
structure TruckLease where
  exclusiveUseAndControl : Bool
  absolutePriority : Bool
  displaysNameAndId : Bool
  deriving DecidableEq, Repr

/-- The factors OEEO "will consider" for Good Faith Efforts, § VI.D (1)–(7). -/
structure GoodFaithEfforts where
  attendedPreBid : Bool := false
  /-- Calendar days before the Bid due date that MBEs and WBEs were solicited;
  `none` if they were not. -/
  solicitedDaysBeforeDue : Option Nat := none
  providedInformationAndFollowedUp : Bool := false
  negotiatedInGoodFaith : Bool := false
  /-- Rejected an MBE or WBE as unqualified without sound reasons. -/
  rejectedWithoutSoundReasons : Bool := false
  /-- Gave as its reason only that MBEs and WBEs cost more (reasonably). -/
  reliedOnReasonableExtraCost : Bool := false
  brokeOutWork : Bool := false
  helpedWithBondingCreditInsurance : Bool := false
  usedAssistanceServices : Bool := false
  deriving DecidableEq, Repr

/-- The § VI.E good causes for terminating a listed MBE or WBE, (1)–(10). -/
inductive GoodCause where
  | failsToExecuteSubcontract
  /-- (2); `primeBadFaith`: the failure results from the Prime's bad faith or
  discriminatory action, which removes good cause. -/
  | failsToPerform (primeBadFaith : Bool)
  | failsBondRequirements | bankruptOrInsolvent | debarredOrIneligible
  | notResponsible | withdrewWithWrittenNotice | ineligibleForCredit | ownerDiedOrDisabled
  | otherDocumented
  /-- Not good cause: to self-perform the work. -/
  | toSelfPerform
  /-- Not good cause: to substitute another MBE, WBE or non-certified firm after
  Bid submission. -/
  | toSubstituteAfterBid
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § I and § II: the Program and its definitions -/

/-- § I: "A Harris County Office of Economic Equity and Opportunity (OEEO or
Office) and a Minority- and Woman-Owned Business Enterprise (M/WBE) Program
are established by adoption of this Policy." The note: the Office became the
Department of Economic Equity and Opportunity by order of August 10, 2021
(`20210810`). -/
def officeBecameDepartment : Nat := 20210810

/-- § II, "Business": "an entity organized for-profit with a place of business
located in the United States". -/
def isBusiness (f : Firm) : Bool := f.forProfit && f.usPlaceOfBusiness

/-- § II, "Minority Business Enterprise or MBE": a for-profit small business
concern, at least 51 % owned by socially disadvantaged individuals, controlled
by socially and economically disadvantaged individuals, with a place of
business in the County's Marketplace, and Certified. -/
def isMBE (f : Firm) : Bool :=
  f.forProfit && f.smallBusiness && 5100 ≤ f.sociallyDisadvantagedOwnedBp && f.controlledBySED
    && f.inMarketplace && f.certifiedMBE

/-- § II, "Woman-Owned Business Enterprise or WBE": the same with women, and
"Certified as a WBE". -/
def isWBE (f : Firm) : Bool :=
  f.forProfit && f.smallBusiness && 5100 ≤ f.womenOwnedBp && f.controlledByWomen
    && f.inMarketplace && f.certifiedWBE

/-- § II, "Contract": an obligation to furnish services and/or supplies,
"other than a lease of real property, payments to other government agencies,
payments or reimbursements to County employees, procurement of utilities,
collective bargaining agreement, or not-for-profit contract". -/
def isContract : Arrangement → Bool
  | .goodsOrServices => true
  | _ => false

/-- § II, "Bid": a response for a project "at least partially funded by the
County" but not "federally-funded projects which have requirements that
preempt the M/WBE Program". -/
def isBid (countyFunded federalPreempts : Bool) : Bool := countyFunded && !federalPreempts

/-- § II, "Joint Venture": the MBE or WBE's share in capital, control,
management, risks and profits is "commensurate with its ownership interest",
and it is responsible for a distinct, clearly defined portion of the work.
Choice: "commensurate" is read as equal shares (as § VI.C says "equal to its
share in the ownership"). -/
def isJointVenture (distinctPortion : Bool) (ownershipBp shareOfWorkBp : Nat) : Bool :=
  distinctPortion && ownershipBp == shareOfWorkBp

/-- § II, "Reconsideration Official": a County representative who did not
participate in the original Good Faith Efforts determination. -/
def mayReconsider (participatedInOriginal : Bool) : Bool := !participatedInOriginal

/-- § II, "Days": extend a period's last day while it is a Saturday, Sunday,
federal holiday, or a day county offices are closed (`closed`). `fuel` bounds
the search. -/
def extendPast (closed : Nat → Bool) : Nat → Nat → Nat
  | day, 0 => day
  | day, fuel + 1 => if closed day then extendPast closed (day + 1) fuel else day

/-- § II, "Days": calendar days; "the day from which the period begins to run
is not counted", so a period of `n` days from day `d` ends on `d + n`,
then extended past closed days. Choice: at most 30 closed days in a row. -/
def periodEnd (closed : Nat → Bool) (d n : Nat) : Nat := extendPast closed (d + n) 30

/-- Business days strictly after `a` up to and including `b`. -/
def businessDaysBetween (isOpen : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range (b - a)).filter fun i => isOpen (a + 1 + i)).length

/-! ### § III: administration -/

/-- § III.A: OEEO's listed duties ("shall include, but not be limited to"). -/
def oeeoDuties : List OEEODuty :=
  [.reviewMonitorEnsureCompliance, .proceduresToCompete, .reviewContractLanguage,
   .verifyCertification, .reviewBidsAndSolicitations, .reviewRequestsAndCriteria,
   .preSolicitationDiscussions, .goalSettingMethodology, .setContractGoals,
   .attendConferences, .evaluateGoalOrGFE, .determineCUF, .monitorAndReport,
   .promptPaymentMonitoring, .performanceAndCloseout, .semiAnnualReviews,
   .programElements, .periodicReports, .recommendChanges, .assistDepartments,
   .outreach, .technicalAssistance, .encourageJointVentures, .promoteProgram,
   .training, .collectData, .complaints, .referFraud, .administerDBE]

/-- To whom an officer reports. -/
inductive ReportsTo where
  | commissionersCourt | countyAdministrator | purchasingAgent
  deriving DecidableEq, Repr

/-- § III.A: "The Director of OEEO shall report directly to Commissioners
Court." -/
def directorReportsTo : ReportsTo := .commissionersCourt

/-- § III.A (last duty): "The Director of OEEO shall serve as the DBE Liaison
Officer pursuant to 49 C.F.R. Part 26". -/
def directorIsDBELiaison : Bool := true

/-- § III.B: the departments' listed duties. -/
def deptDuties : List DeptDuty :=
  [.designateOfficer, .notifyOEEO, .unbundle, .forwardAdvertisement, .includeProvisions,
   .identifyFirms, .assistGoals, .manageContracts, .compileData, .provideContractInfo,
   .notifyMeetings, .requirePayRequestInfo, .closeoutSupport, .outreachEvents,
   .advertiseOpportunities, .forecasts]

/-- § III.B(2): information to OEEO "no later than ten business days prior to
the procurement announcement". -/
def s3b_notifyTimely (isOpen : Nat → Bool) (sent announcement : Nat) : Bool :=
  sent < announcement && 10 ≤ businessDaysBetween isOpen sent announcement

/-- § III.B(5): the advertisement to OEEO "at least ten business days before a
solicitation will be advertised". -/
def s3b_advertisementTimely (isOpen : Nat → Bool) (sent advertised : Nat) : Bool :=
  sent < advertised && 10 ≤ businessDaysBetween isOpen sent advertised

/-- § III.B(11): notice "no later than five business days prior to any key
post-award Contract meetings". -/
def s3b_meetingNoticeTimely (isOpen : Nat → Bool) (sent meeting : Nat) : Bool :=
  sent < meeting && 5 ≤ businessDaysBetween isOpen sent meeting

/-! ### § IV and § V -/

/-- § IV.A: the listed measures ("may include, but are not limited to"); the
County "shall develop and use" race- and gender-neutral measures "to the
maximum feasible extent". -/
def neutralMeasures : List NeutralMeasure :=
  [.bidSchedules, .solicitationTimes, .segmenting, .timelyInformation, .trainingSeminars,
   .bondingFinancingAssistance, .advertisingPeriod, .preBidConferences,
   .reviewRetainageBondingInsurance, .mobilizationPayments, .promptPayment,
   .enforcePromptPayment, .goalFreeProcurement, .collectSubcontractorBids,
   .referDiscriminationComplaints]

/-- Who may start a measure. § IV.A(13): goal-free procurement is "at the
discretion of OEEO, in cooperation with Purchasing"; § IV.B: additional
measures by the Director with Purchasing and User Departments; the rest are
the County's. -/
inductive Actor where
  | county | oeeoWithPurchasing | directorWithPurchasingAndUsers
  deriving DecidableEq, Repr

def measureActor : NeutralMeasure → Actor
  | .goalFreeProcurement => .oeeoWithPurchasing
  | .additional _ => .directorWithPurchasingAndUsers
  | _ => .county

/-- § IV.A(14): subcontractor bid and expenditure data is collected "on County
construction contracts" only. -/
def s4a_collectFrom (construction : Bool) : Bool := construction

/-- § V: "Annual Aspirational Goals for MBE and WBE participation on County
contracts of thirty percent of total spending", in basis points. Read as one
combined MBE + WBE figure. -/
def annualAspirationalGoalBp : Nat := 3000

/-- § V: did a year's MBE and WBE spending reach the goal? (cents) -/
def meetsAnnualGoal (mwbeSpending totalSpending : Nat) : Bool :=
  annualAspirationalGoalBp * totalSpending ≤ 10_000 * mwbeSpending

/-! ### § VI.A–B: eligibility and Contract Goals -/

/-- § VI.A: counted only if "certified at the time of Bid submission by a
government agency recognized by the County". -/
def countsTowardGoal (certifiedAtBid agencyRecognized : Bool) : Bool :=
  certifiedAtBid && agencyRecognized

/-- § VI.B read as a precondition: a Contract Goal is set only where at least
three Certified MBEs and three Certified WBEs are available. -/
def goalAllowedStrict (mbesAvailable wbesAvailable : Nat) : Bool :=
  3 ≤ mbesAvailable && 3 ≤ wbesAvailable

/-- § II "Contract Goal" (no minimum count): a goal may be set on any
eligible Contract. -/
def goalAllowedLoose (_mbesAvailable _wbesAvailable : Nat) : Bool := true

/-- § VI.B and § II: the factors the Director weighs in setting a goal. -/
structure GoalFactors where
  availabilityBp : Nat
  utilizationToDateBp : Nat
  progressTowardAnnualGoal : Bool
  deriving DecidableEq, Repr

/-! ### § VI.C: counting participation -/

/-- § VI.C(10)–(11): the Commercially Useful Function presumption. The County
"will presume" no CUF if the firm performs less than 30 percent of the total
cost of its contract with its own work force, or subcontracts more than
normal industry practice. Costs in cents. -/
def presumedNoCUF (ownWorkforceCost totalCost : Nat) (subcontractsAboveNorm : Bool) : Bool :=
  100 * ownWorkforceCost < 30 * totalCost || subcontractsAboveNorm

/-- § VI.C(12): the presumption may be rebutted; OEEO's determination "is not
appealable and shall be final". -/
def cufFinal (presumed rebutted oeeoFindsCUF : Bool) : Bool :=
  if presumed then rebutted && oeeoFindsCUF else oeeoFindsCUF

/-- § VI.C(1)–(10): the credit an MBE or WBE's participation earns toward the
Contract Goal. Only certified, CUF-performing firms count (§ VI.A, § VI.C(10));
own forces count in full; supplies from the Prime do not; reasonable fees
count; sub-subcontracts count only to certified firms; materials count only
if bought on the firm's own credit. -/
def credit (p : Participation) : Nat :=
  if p.certifiedAtBid && p.cuf then
    p.ownForces + (if p.feesReasonable then p.fees else 0) + p.subToCertified
      + (if p.materialsOwnCredit then p.materials else 0)
  else 0

/-- § VI.C(9): "Subcontractor participation only counts toward a Prime
Contractor's compliance with its Utilization Plan when the amount being
counted has actually been paid". -/
def creditForCompliance (p : Participation) : Nat := min (credit p) p.paid

/-- § VI.C(6): a Joint Venture counts "only the portion of the total dollar
value of the Contract equal to the distinct, clearly defined portion of the
work" the MBE or WBE performs with its own forces, and only under an
agreement the Director approved. -/
def jointVentureCredit (directorApproved : Bool) (ownForcesPortion : Nat) : Nat :=
  if directorApproved then ownForcesPortion else 0

/-- § VI.C(8): work after decertification counts "if the Bidder's Contract
with the County was executed prior to removal of the firm's certification".
Dates `yyyymmdd`. -/
def countsAfterDecertification (executed removed : Nat) : Bool := executed < removed

/-- § VI.C(1): ways a Bidder may achieve the Goal. -/
inductive Route where
  | ownStatus | jointVenture | subcontractAnyTier | directPurchase
  deriving DecidableEq, Repr

/-! ### Trucking Company Factors -/

/-- Factors (1)–(2): it manages the whole operation and owns and operates at
least one truck used on the Contract. -/
def truckingCUF (t : Trucking) : Bool := t.managesOperation && 1 ≤ t.ownTrucksCount

/-- Factors (3)–(6): the credit. Full credit for own trucks, trucks leased from
MBEs and WBEs, and driverless leases driven by its own employees; trucks
leased with drivers from non-certified firms are credited up to the value
provided by the firm's own and certified-leased trucks ("MBE- or WBE-owned
trucks or leased trucks with MBE or WBE employee drivers"); above that, only
the fees or commissions. -/
def truckingCredit (t : Trucking) : Nat :=
  if truckingCUF t then
    let base := t.own + t.leasedFromCertified + t.leasedNoDriverOwnEmployees
    base + min t.leasedWithDriverNonCertified base
      + (if base < t.leasedWithDriverNonCertified then t.leaseFeesOnExcess else 0)
  else 0

/-- Paragraph 7: a lease for paragraph 6 "must indicate that the MBE or WBE
has exclusive use of and control over the truck", with "absolute priority",
and leased trucks "must display the name and identification number". -/
def leaseQualifies (l : TruckLease) : Bool :=
  l.exclusiveUseAndControl && l.absolutePriority && l.displaysNameAndId

/-! ### § VI.D: Utilization Plans and Good Faith Efforts -/

/-- § VI.D(2): Goal met: committed participation reaches the goal (basis
points of the bid value, both in cents). -/
def meetsGoal (goalBp committed bidValue : Nat) : Bool := goalBp * bidValue ≤ 10_000 * committed

/-- § VI.D(1)–(2): responsive only if the compliance documents are submitted
as the solicitation provides and the Bidder meets the goal or establishes Good
Faith Efforts; otherwise "non-responsive and it will be rejected". -/
def responsive (documentsSubmitted goalMet gfeEstablished : Bool) : Bool :=
  documentsSubmitted && (goalMet || gfeEstablished)

/-- § VI.D(4): in a negotiated (including design-build) procurement, a binding
commitment at Bid time suffices, with the plan details due "before the final
selection". -/
def planDetailsTimely (negotiated : Bool) (submittedDay bidDay finalSelectionDay : Nat) : Bool :=
  if negotiated then submittedDay < finalSelectionDay else submittedDay ≤ bidDay

/-- § VI.D(7)(b): MBEs and WBEs solicited "not less than 15 calendar days
before the Bid is due". -/
def solicitedInTime (g : GoodFaithEfforts) : Bool :=
  match g.solicitedDaysBeforeDue with
  | some d => 15 ≤ d
  | none => false

/-- § VI.D(7): how many of the seven listed factors are present. The text
lists factors OEEO "will consider", not a conjunctive test, so the
determination itself stays with OEEO. Rejecting firms without sound reasons,
or relying on reasonable extra cost alone, undoes the negotiation factor. -/
def gfeFactors (g : GoodFaithEfforts) : Nat :=
  [g.attendedPreBid, solicitedInTime g, g.providedInformationAndFollowedUp,
   g.negotiatedInGoodFaith && !g.rejectedWithoutSoundReasons && !g.reliedOnReasonableExtraCost,
   g.brokeOutWork, g.helpedWithBondingCreditInsurance, g.usedAssistanceServices].count true

/-- § VI.D(8): meeting or exceeding the other Bidders' average participation
"may be evidence" of Good Faith Efforts (basis points). -/
def aboveOthersAverage (ownBp : Nat) (othersBp : List Nat) : Bool :=
  !othersBp.isEmpty && othersBp.foldl (· + ·) 0 ≤ othersBp.length * ownBp

/-- § VI.D(9): a request for reconsideration "within ten business days of the
Bidder's receipt of the County's determination". -/
def reconsiderationRequestTimely (isOpen : Nat → Bool) (received requested : Nat) : Bool :=
  received ≤ requested && businessDaysBetween isOpen received requested ≤ 10

/-- § VI.D(9): the written decision "with[in] 15 business days". Choice: from
the request (the text does not say). -/
def reconsiderationDecisionTimely (isOpen : Nat → Bool) (requested decided : Nat) : Bool :=
  requested ≤ decided && businessDaysBetween isOpen requested decided ≤ 15

/-- § VI.D(9): a valid reconsideration: a different official, a chance to
submit documents and meet in person, a written decision; and "before awarding
the Contract". -/
def reconsiderationValid (officialParticipated documentsAllowed metInPerson writtenDecision
    beforeAward : Bool) : Bool :=
  mayReconsider officialParticipated && documentsAllowed && metInPerson && writtenDecision
    && beforeAward

/-- § VI.D(9): "The result of the reconsideration process is not
administratively appealable." -/
def reconsiderationAppealable : Bool := false

/-! ### § VI.E: performance compliance -/

/-- § VI.E(3): additional compliance documentation "within ten business days
of such request". -/
def documentationTimely (isOpen : Nat → Bool) (requested provided : Nat) : Bool :=
  requested ≤ provided && businessDaysBetween isOpen requested provided ≤ 10

/-- § VI.E(4): an unlisted firm doing listed firms' work: written notice;
progress payments "may be withheld"; a meeting with the Director "prior to a
finding of noncompliance". -/
def noncomplianceFindingAllowed (noticeGiven meetingOffered : Bool) : Bool :=
  noticeGiven && meetingOffered

/-- § VI.E(5): added work goes to the listed MBE or WBE that does the original
scope, if it can perform it; otherwise Good Faith Efforts to keep the Goal. -/
def addedWorkTo (originalScopeByListed listedCanPerform : Bool) : String :=
  if originalScopeByListed && listedCanPerform then "listed M/WBE"
  else "Good Faith Efforts to secure M/WBE"

/-- § VI.E(8)–(9): good cause for terminating a listed MBE or WBE. -/
def isGoodCause : GoodCause → Bool
  | .failsToPerform primeBadFaith => !primeBadFaith
  | .toSelfPerform => false
  | .toSubstituteAfterBid => false
  | _ => true

/-- § VI.E(8): OEEO may consent "only if the County agrees that the Prime
Contractor has good cause". -/
def mayConsentToTermination (c : GoodCause) (countyAgrees : Bool) : Bool :=
  isGoodCause c && countyAgrees

/-- § VI.E(10): the listed firm gets "five business days to respond", or a
shorter period OEEO requires "as a matter of public necessity (e.g., safety)". -/
def responsePeriodOk (publicNecessity : Bool) (periodBusinessDays : Nat) : Bool :=
  publicNecessity || 5 ≤ periodBusinessDays

/-- § VI.E(8): with no consent, the Prime "shall not be entitled to any
payment for work or material unless it is performed or supplied by the
approved MBE or WBE". -/
def entitledToPayment (performedByApproved : Bool) : Bool := performedByApproved

/-- § VI.E(11): failed substitution: documented Good Faith Efforts "within 14
calendar days". -/
def substitutionGFETimely (approved submitted : Nat) : Bool := approved ≤ submitted && submitted ≤ approved + 14

/-- § VI.E(12): request to reduce an MBE or WBE's scope "within 14 calendar
days of the determination". -/
def scopeReductionTimely (determined notified : Nat) : Bool :=
  determined ≤ notified && notified ≤ determined + 14

/-! ### § 8–§ 10 -/

/-- § 8: remedies the contract clause names for failure to carry out the
Program (a material breach). -/
inductive Remedy where
  | denyOrLimitCredit | withholdProgressPayments | terminate | liquidatedDamages | debar | other
  deriving DecidableEq, Repr

/-- § 8: an ineligibility period "not less than one year and not more than
three years" (years). -/
def ineligibilityPeriodOk (years : Nat) : Bool := 1 ≤ years && years ≤ 3

/-- § 8: sanctions on an entity reach its officers, directors, partners,
successors and assigns "with knowledge of the acts and omissions". -/
def sanctionReachesPerson (isOfficerDirectorPartnerOrSuccessor hadKnowledge : Bool) : Bool :=
  isOfficerDirectorPartnerOrSuccessor && hadKnowledge

/-- § 9: the Policy does not apply "to the extent that different procedures or
standards are required by any law or regulation of the United States"; and
§ II, "USDOT-Assisted Contract": those are under 49 C.F.R. Part 26. -/
def policyApplies (federalLawRequiresOtherwise : Bool) : Bool := !federalLawRequiresOtherwise

/-- § 10, Effective Date: applies "to all Bids for Contracts advertised after
[date]". The date is blank in the text, so it is a parameter (`yyyymmdd`). -/
def appliesToBid (effectiveDate advertised : Nat) : Bool := effectiveDate < advertised

/-- § 10, Sunset: "five years from adoption". `adoption` as `yyyymmdd`. -/
def sunsetDate (adoption : Nat) : Nat := adoption + 5_0000

/-- The Policy as first adopted (heading "10 November 2020") and as re-adopted
by the Order of 1-4-2022. -/
def adoptedFirst : Nat := 20201110
def readopted : Nat := 20220104

/-- § 10, Sunset: in force on `day` unless reenacted. -/
def inForce (adoption day : Nat) (reenacted : Bool) : Bool := reenacted || day < sunsetDate adoption

/-- § II "Contract Goal", § II "Annual Aspirational Goal", § VI.B: the Contract
Goal is per solicitation, the Aspirational Goal per year; nothing in the text
requires a Contract Goal to equal the 30 % figure. -/
def contractGoalIndependent : Bool := true

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(15, "Sec_I_Minority-_And_Woman-Owned_Business_Enterprise_Program_Established"),
   (15, "Sec_II_Definitions"),
   (15, "Sec_III_A_Office_Of_Economic_Equity_And_Opportunity"),
   (15, "Sec_III_B_Other_County_Departments_Roles_And_Responsibilities"),
   (15, "Sec_IV_A_Race-_And_Gender-Neutral_Measures"),
   (15, "Sec_IV_B_Additional_Measures"),
   (15, "Sec_V_Annual_Aspirational_Goal"),
   (15, "VI_A_Program_Eligibility"),
   (15, "VI_B_Contract_Goals"),
   (15, "VI_C_Counting_MBE_And_WBE_Participation_Towards_Contract_Goals"),
   (15, "Trucking_Company_Factors"),
   (15, "VI_D_Utilization_Plan_Submissions"),
   (15, "VI_E_Contract_Performance_Compliance"),
   (15, "Sec_8_Enforcement_And_Sanctions_For_Non-Compliance"),
   (15, "Sec_9_Other_Federal_Regulations"),
   (15, "Sec_10_Effective_Date_Of_MWBE_Policy"),
   (15, "Sec_10_Sunset_Provision")
  ]

#guard countyCitesExist countyCites

/-! ## 3. Statements and proofs -/

/-- Minority ownership does not enter the MBE test as written: two firms that
differ only in it are treated alike. -/
theorem mbe_ignores_minority (f : Firm) (b : Nat) :
    isMBE { f with minorityOwnedBp := b } = isMBE f := rfl

/-- A firm owned wholly by non-minority, socially disadvantaged individuals
is an MBE on the text's definition. -/
theorem nonminority_mbe :
    isMBE { sociallyDisadvantagedOwnedBp := 10_000, controlledBySED := true,
            minorityOwnedBp := 0, certifiedMBE := true } = true := rfl

/-- 51 % is the floor: 50.99 % never qualifies as a WBE. -/
theorem wbe_needs_51 (f : Firm) (h : f.womenOwnedBp < 5100) : isWBE f = false := by
  simp [isWBE]; intros; omega

/-- MBE and WBE status are independent; a firm can be both. -/
theorem both_mbe_and_wbe :
    let f : Firm := { sociallyDisadvantagedOwnedBp := 10_000, controlledBySED := true,
                      womenOwnedBp := 10_000, controlledByWomen := true,
                      certifiedMBE := true, certifiedWBE := true }
    isMBE f = true ∧ isWBE f = true := ⟨rfl, rfl⟩

/-- Only goods-or-services arrangements are Contracts; the six excluded kinds
never are. -/
theorem excluded_not_contract (a : Arrangement) (h : a ≠ .goodsOrServices) :
    isContract a = false := by cases a <;> simp_all [isContract]

/-- "Days": with no closures the period of `n` days from `d` ends on `d + n`. -/
theorem period_no_closures (d n : Nat) : periodEnd (fun _ => false) d n = d + n := by
  simp [periodEnd, extendPast]

/-- "Days": the last day is never earlier than `d + n`. -/
theorem extendPast_ge (closed : Nat → Bool) (day fuel : Nat) : day ≤ extendPast closed day fuel := by
  induction fuel generalizing day with
  | zero => simp [extendPast]
  | succ k ih =>
    simp only [extendPast]; split
    · exact Nat.le_trans (Nat.le_succ day) (ih (day + 1))
    · exact Nat.le_refl _

theorem period_not_shortened (closed : Nat → Bool) (d n : Nat) : d + n ≤ periodEnd closed d n :=
  extendPast_ge closed (d + n) 30

/-- A Friday-to-Monday example: a period ending on a closed Saturday and
Sunday (days 6, 7) runs to day 8. -/
example : periodEnd (fun x => x == 6 || x == 7) 1 5 = 8 := by decide

/-- OEEO has 29 listed duties; the departments 16 (items 1–3, 5–17). -/
theorem duty_counts : oeeoDuties.length = 29 ∧ deptDuties.length = 16 := ⟨rfl, rfl⟩

/-- Every OEEO duty appears once. -/
theorem oeeo_duties_nodup : oeeoDuties.Nodup := by decide

/-- On an all-open calendar, ten business days' notice is ten days. -/
example : s3b_notifyTimely (fun _ => true) 100 110 = true := by decide
example : s3b_notifyTimely (fun _ => true) 101 110 = false := by decide

/-- A five-day work week (days `≡ 5, 6 mod 7` closed): ten business days
before day 14 is day 0, two calendar weeks. -/
example : s3b_advertisementTimely (fun x => x % 7 < 5) 0 14 = true := by decide
example : s3b_advertisementTimely (fun x => x % 7 < 5) 1 14 = false := by decide

/-- § V: 30 % of $10 million is $3 million. -/
example : meetsAnnualGoal 3_000_000_00 10_000_000_00 = true := by decide
example : meetsAnnualGoal 2_999_999_99 10_000_000_00 = false := by decide

/-- § VI.B: the two readings differ where fewer than three of either are
available. -/
theorem goal_readings_differ : goalAllowedStrict 2 5 ≠ goalAllowedLoose 2 5 := by decide

/-- Credit never exceeds what is paid, for compliance purposes. -/
theorem compliance_le_paid (p : Participation) : creditForCompliance p ≤ p.paid :=
  Nat.min_le_right _ _

/-- No CUF, no credit. -/
theorem no_cuf_no_credit (p : Participation) (h : p.cuf = false) : credit p = 0 := by
  simp [credit, h]

/-- Supplies from the Prime and work subcontracted to non-certified firms never
add to credit. -/
theorem prime_supplies_dont_count (p : Participation) (x y : Nat) :
    credit { p with fromPrime := x, subToNonCertified := y } = credit p := rfl

/-- Not certified at bid submission: no credit. -/
theorem uncertified_no_credit (p : Participation) (h : p.certifiedAtBid = false) :
    credit p = 0 := by simp [credit, h]

/-- The 30 % presumption: 29 % own work force is presumed no CUF; 30 % is not
(absent excess subcontracting). -/
example : presumedNoCUF 29 100 false = true := by decide
example : presumedNoCUF 30 100 false = false := by decide

/-- A presumption that is not rebutted ends in no CUF, whatever OEEO's view. -/
theorem unrebutted_presumption (o : Bool) : cufFinal true false o = false := by
  cases o <;> rfl

/-- The trucking example to paragraph 5: X has two trucks, leases two from
certified Y and six with drivers from non-certified Z; with each truck worth
one unit, eight count in full and the other two only for fees (here 0). -/
theorem trucking_example :
    truckingCredit { ownTrucksCount := 2, own := 2, leasedFromCertified := 2,
                     leasedWithDriverNonCertified := 6 } = 8 := by decide

/-- The example to paragraph 6: two own trucks and two driverless leases with
own drivers count all four. -/
example : truckingCredit { ownTrucksCount := 2, own := 2, leasedNoDriverOwnEmployees := 2 } = 4 := by
  decide

/-- Non-certified driver leases can at most double the certified base. -/
theorem trucking_cap (t : Trucking) (h : t.leaseFeesOnExcess = 0) :
    truckingCredit t ≤ 2 * (t.own + t.leasedFromCertified + t.leasedNoDriverOwnEmployees) := by
  simp only [truckingCredit, h]
  split
  · split <;> omega
  · omega

/-- A firm with no truck of its own gets no trucking credit. -/
theorem trucking_needs_own_truck (t : Trucking) (h : t.ownTrucksCount = 0) :
    truckingCredit t = 0 := by simp [truckingCredit, truckingCUF, h]

/-- § VI.D: without the compliance documents, a bid is non-responsive even if
it meets the goal. -/
theorem no_documents_nonresponsive (g e : Bool) : responsive false g e = false := rfl

/-- Solicitation 14 days before the due date is late; 15 is enough. -/
example : solicitedInTime { solicitedDaysBeforeDue := some 14 } = false := by decide
example : solicitedInTime { solicitedDaysBeforeDue := some 15 } = true := by decide

/-- At most seven factors. -/
theorem gfe_factors_le_seven (g : GoodFaithEfforts) : gfeFactors g ≤ 7 := by
  unfold gfeFactors
  exact Nat.le_trans (List.count_le_length) (by simp)

/-- The reconsideration request and decision together take at most 25
business days from receipt (on the chosen reading). -/
theorem reconsideration_bound (isOpen : Nat → Bool) (r q d : Nat)
    (h1 : reconsiderationRequestTimely isOpen r q = true)
    (h2 : reconsiderationDecisionTimely isOpen q d = true) :
    businessDaysBetween isOpen r q + businessDaysBetween isOpen q d ≤ 25 := by
  simp [reconsiderationRequestTimely, reconsiderationDecisionTimely] at h1 h2; omega

/-- The official who made the original determination can never decide the
reconsideration. -/
theorem reconsideration_needs_new_official (a b c d : Bool) :
    reconsiderationValid true a b c d = false := rfl

/-- Self-performance and post-bid substitution are never good cause, so OEEO
can never consent on those grounds. -/
theorem no_consent_to_self_perform (a : Bool) :
    mayConsentToTermination .toSelfPerform a = false ∧
    mayConsentToTermination .toSubstituteAfterBid a = false := ⟨rfl, rfl⟩

/-- A performance failure caused by the Prime's bad faith is not good cause. -/
theorem bad_faith_failure (a : Bool) : mayConsentToTermination (.failsToPerform true) a = false := rfl

/-- Four business days' response time is too short unless public necessity. -/
example : responsePeriodOk false 4 = false := by decide
example : responsePeriodOk true 1 = true := by decide

/-- § 8: the period is one to three years. -/
theorem ineligibility_bounds (y : Nat) (h : ineligibilityPeriodOk y = true) : 1 ≤ y ∧ y ≤ 3 := by
  simp [ineligibilityPeriodOk] at h; omega

/-- § 10: the two adoption dates give sunsets of 10 November 2025 and
4 January 2027. On either reading the Policy has a sunset in the text that
the downloaded code does not mark (`yyyymmdd` arithmetic: adding 5_0000 adds
five to the year). -/
theorem sunset_readings :
    sunsetDate adoptedFirst = 20251110 ∧ sunsetDate readopted = 20270104 := ⟨rfl, rfl⟩

/-- On 10 December 2026, not reenacted, the Policy has sunset if counted from
2020 but not if counted from 2022: the readings differ. -/
theorem sunset_readings_differ :
    inForce adoptedFirst 20261210 false = false ∧ inForce readopted 20261210 false = true :=
  ⟨rfl, rfl⟩

end TxLaw.Harris.Rules.ProcurementMWBE
