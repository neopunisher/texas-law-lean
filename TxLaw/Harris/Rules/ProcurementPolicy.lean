import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Subchapter 15C, Sections I–II: the Local Procurement Policy's definitions, authority and principles

A rules block for the Local Procurement Policy approved January 4, 2022: the
Foreword, the Glossary, Section I (principles, applicability, authority, the
Purchasing Agent's office and duties) and Section II (procurement principles
and requirements: reporting, conduct and conflicts, public information, the
Manual, duplicative purchases, interlocal agreements, value engineering,
competition, bonds, prevailing wages, responsibility, records, debarment,
outreach, HUBs). Section III (methods) is `ProcurementMethods`. Written from
`data/derived/harris/text.jsonl` in three passes as in `TxLaw.Rules.Theft`.

Money in cents; percentages in tenths of a percent (`369` is 36.9 %) where a
fraction appears, otherwise whole percent; periods in days or years as named.

Findings, stated as theorems or named in comments:

* The County's "competitive bid limit" is "currently $50,000" in the Glossary
  and throughout, citing Local Government Code § 262.023; the corpus's
  § 262.023(a) sets $100,000. Purchases over $50,000 and up to $100,000 are
  formal under the policy though the statute would not require it
  (`county_limit_below_statute`). Being stricter is allowed; the citation is
  stale.
* Bid bonds: the policy says the County "shall require" a 5 % bid bond above
  $100,000; the cited § 262.032(a) only says the specifications "may require"
  it. And the policy computes 5 % of "the bid price", the statute of "the total
  contract price" (`bid_bond_amount`).
* Footnote 37 cites "Texas Government Code Section 262.032(c)"; § 262.032 is
  in the Local Government Code (checked by `#guard` at the end).
* § I.D, "Election of Law for Construction Projects by Other Entities",
  prints word for word the text of § I.C; the election-of-law rule its heading
  promises is missing (`sectionID_is_sectionIC`). It is encoded with § I.C.
* The Purchasing Agent board: three district judges and two Commissioners
  Court members, so the judges are a majority (`judges_majority`).
* Value engineering: the 50 %/36.9 % price weight in § II.H is stated for
  civil works projects under Government Code ch. 2269 (as § 2269.153(c)
  limits it); `ProcurementMethods` shows the CSP section applies it to every
  CSP.
* § II.J.3 allows payment to be withheld until completion for contracts of
  "$50,000 or less", while a payment bond is required above $25,000; both apply
  between $25,000.01 and $50,000 (`withhold_and_payment_bond_overlap`).
* § II.C's one-year bar outlasts tenure; § II.C's "Potential Conflicts" only
  asks for disclosure where the general rule forbids participation.

Not modelled: the Code of Conduct document itself (linked, not in the data),
the Procurement Manual's contents (not in the data), Executive Orders 13224
and 12549 lists (treated as inputs). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ProcurementPolicy

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The entities the Purchasing Office serves (§ I.C, numbered 1–9). -/
inductive Entity where
  | countyDepartments | floodControlDistrict | tollRoadAuthority | cscd
  | resourcesForChildrenAndAdults | hospitalDistrict | emergencyNetwork911
  | juvenileProbation | harrisCenter
  deriving DecidableEq, Repr

/-- The applicable law named in § I (Principles and Regulations). -/
inductive ApplicableLaw where
  | lgc262 | lgc263 | lgc271 | transp284 | gov2251 | gov2252 | gov2253 | gov2254
  | gov2269 | ethicsStatement2009 | hsc361_426 | gov140_003 | gov791
  deriving DecidableEq, Repr

/-- An employee or official and a contract, for § II.C. -/
structure Interest where
  /-- The person, immediate family, partner, or an organization employing or
  about to employ any of them has a financial or other interest in, or a
  tangible personal benefit from, the firm. -/
  financialInterest : Bool := false
  /-- Solicits or accepts money, gifts, excessive entertainment, gratuities or
  favors from a contractor. -/
  acceptsGift : Bool := false
  /-- The gift is an unsolicited item of nominal value under a County standard. -/
  giftNominalUnsolicited : Bool := false
  /-- Accepts employment from a vendor or potential vendor while employed. -/
  vendorEmployment : Bool := false
  /-- Knowingly discloses confidential information for personal gain. -/
  disclosesConfidential : Bool := false
  /-- Acts as surety for a business with County work, or on an officer's bond. -/
  actsAsSurety : Bool := false
  deriving DecidableEq, Repr

/-- What § II.L asks about a prospective contractor. -/
structure Bidder where
  financialResources : Bool := true
  organizationExperienceSkills : Bool := true
  equipmentAndFacilities : Bool := true
  canMeetSchedule : Bool := true
  satisfactoryPerformance : Bool := true
  integrityAndEthics : Bool := true
  /-- Otherwise qualified and eligible, "including not be suspended or debarred". -/
  eligible : Bool := true
  deriving DecidableEq, Repr

/-- What § II.G asks about an interlocal or intergovernmental agreement. -/
structure Interlocal where
  /-- (i) compared with the open market and shown to save money. -/
  costSavingsShown : Bool
  /-- (ii) for common supplies and services of a routine nature. -/
  routineCommonItems : Bool
  /-- (iii) the file holds the agreement and the cost/availability comparison. -/
  fileDocumented : Bool
  /-- Days since the comparison was last reviewed. -/
  daysSinceReview : Nat
  /-- (iv) the other party is a state or local governmental agency. -/
  withGovernment : Bool
  /-- Adds goods or services not in the original contract. -/
  addsUnrelatedItems : Bool := false
  deriving DecidableEq, Repr

/-- A worker on a public work, for § II.K; rates in cents per day. -/
structure Wage where
  paid : Nat
  prevailing : Nat
  paidHolidayOvertime : Nat
  prevailingHolidayOvertime : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Foreword and Glossary -/

/-- Foreword: the policy "dated January 4, 2022 supersedes all previous County
procurement policies", except federally funded purchases and policies it
expressly references. -/
def supersedes (priorPolicyFederal expresslyReferenced : Bool) : Bool :=
  !priorPolicyFederal && !expresslyReferenced

/-- Glossary, "Competitive Procurement Procedure (Advertised)": "currently
$50,000 for Harris County and County departments". -/
def competitiveBidLimit : Nat := 50_000_00

/-- The limit for Other Entities is "as required by law"; a parameter. -/
def advertisedRequired (limit anticipated : Nat) : Bool := limit < anticipated

/-- Glossary: advertised procedure "when the anticipated expenditure exceeds the
competitive bid limit"; unadvertised otherwise (or for state contracts and
cooperatives). -/
def countyAdvertised (anticipated : Nat) : Bool := advertisedRequired competitiveBidLimit anticipated

/-- Glossary, "Capital Assets": "a unit value of $5,000 or more", tagged and
recorded on the inventory listing. -/
def isCapitalAsset (unitValue : Nat) : Bool := 5_000_00 ≤ unitValue

/-- Glossary, "Bidder (Texas resident)": principal place of business in Texas,
"including a contractor whose ultimate parent company or majority owner has its
principal place of business in the State of Texas". -/
def texasResident (principalInTexas parentInTexas : Bool) : Bool := principalInTexas || parentInTexas

/-- Glossary, "Calamity": "Commissioners Court must approve the calamity as an
exemption to waive the competitive bid requirements." -/
def calamityExempt (courtApproved : Bool) : Bool := courtApproved

/-- Glossary, "Professional Services": above the bid limit, "Commissioners Court
must exempt the purchase from the competitive bid process". -/
def professionalServiceMayProceed (cost : Nat) (courtExempted : Bool) : Bool :=
  !countyAdvertised cost || courtExempted

/-- Glossary, "Sole Source Item": above the limit, needs "a written statement
from the Purchasing Agent declaring an exemption" and Court approval. -/
def soleSourceMayProceed (cost : Nat) (agentStatement courtApproved : Bool) : Bool :=
  !countyAdvertised cost || (agentStatement && courtApproved)

/-- Glossary, "Project": purchases by the same officer, department or entity,
generally at the same location within a time frame, from the same category of
vendors, are added up; "Expenditures may not be broken down into components, or
differing timeframes, to avoid the competitive bid". -/
def projectTotal (parts : List Nat) : Nat := parts.foldr (· + ·) 0

def projectNeedsCompetition (parts : List Nat) : Bool := countyAdvertised (projectTotal parts)

/-- Glossary, "Purchase", quoting § 262.011(f): the Auditor may not draw and
the Treasurer may not honor payment "unless the purchase is made by the
Purchasing Agent or on a competitive bid". -/
def mayBePaid (byPurchasingAgent onCompetitiveBid : Bool) : Bool :=
  byPurchasingAgent || onCompetitiveBid

/-- Glossary, "Surplus Property": "may be transferred to other departments by
the Purchasing Agent". -/
def surplusTransferBy : String := "Purchasing Agent"

/-! ### § I: principles, applicability, authority -/

/-- § I: the laws "which shall be followed under this Policy include, but are
not limited to". The 2009 Statement of Ethics on the list was repealed on
December 17, 2019 (editor's note), so it is listed but no longer in force. -/
def applicableLaws : List ApplicableLaw :=
  [.lgc262, .lgc263, .lgc271, .transp284, .gov2251, .gov2252, .gov2253, .gov2254,
   .gov2269, .ethicsStatement2009, .hsc361_426, .gov140_003, .gov791]

def inForce : ApplicableLaw → Bool
  | .ethicsStatement2009 => false
  | _ => true

/-- § I.A: this policy covers non-federal funding; federally funded purchases
and Other Entities' purchases may carry "additional and/or distinct
requirements". -/
def policyCovers (federallyFunded : Bool) : Bool := !federallyFunded

/-- § I.B: "Only the Purchasing Agent may make the purchase of supplies,
materials, or equipment or make a contract for repairs." The Contracting
Officer is the Purchasing Agent or another person the Court authorizes in
writing. -/
def mayPurchase (isPurchasingAgent : Bool) : Bool := isPurchasingAgent

def isContractingOfficer (isPurchasingAgent authorizedInWritingByCourt : Bool) : Bool :=
  isPurchasingAgent || authorizedInWritingByCourt

/-- § I.B: violations "carry criminal penalties and removal from public office,
in addition to potential employment impacts up to and including termination". -/
structure Consequences where
  criminal : Bool := true
  removal : Bool := true
  termination : Bool := true

def violationConsequences : Consequences := {}

/-- § I.C (and § I.D, which repeats it): "appointed by a Board comprised of
three judges of the district courts in the county and two members of
Commissioners Court". -/
structure AppointingBoard where
  districtJudges : Nat
  commissioners : Nat

def board : AppointingBoard := { districtJudges := 3, commissioners := 2 }

def AppointingBoard.size (b : AppointingBoard) : Nat := b.districtJudges + b.commissioners

/-- § I.C: entities 2 through 9 are "Other Entities". -/
def isOtherEntity : Entity → Bool
  | .countyDepartments => false
  | _ => true

/-- § I.C: the policy applies to an Other Entity "to the extent" it is (i)
subject to or may use the listed laws and (ii) has no separate policy
referenced here. Footnote 8: not to purchases "within the exclusive authority
of an official other than the county Commissioners Court". -/
def appliesTo (e : Entity) (subjectToLaws separatePolicy exclusiveOtherOfficial : Bool) : Bool :=
  !exclusiveOtherOfficial && (!isOtherEntity e || (subjectToLaws && !separatePolicy))

/-- § I.C: "The Purchasing Agent shall obtain a legal opinion" when there is
reason to believe an Other Entity is not authorized to make the purchase under
this policy and it has no separate policy. -/
def legalOpinionRequired (e : Entity) (reasonToDoubt separatePolicy : Bool) : Bool :=
  isOtherEntity e && reasonToDoubt && !separatePolicy

/-- § I.C footnote 10: not to the toll road authority "to the extent the
authority is a toll road corporation" under Transportation Code ch. 431 and the
activity is exempt under § 431.110. -/
def tollRoadCorporationExcluded (isCorporation activityExempt : Bool) : Bool :=
  isCorporation && activityExempt

/-- § I.C footnote 11, quoting § 262.011(h): the purchasing agent "is not
required to make purchases for a municipal-county hospital". -/
def agentMustBuyForHospital : Bool := false

/-- § I.C: "Purchases made for Harris County use are generally exempt from the
Texas sales tax." -/
def salesTaxExempt : Bool := true

/-! ### § I.E: responsibilities -/

/-- § I.E: the six duty areas. -/
inductive DutyArea where
  | principlesAndRequirements | methods | contractAdministration | inventory
  | hubCompliance | localPreference
  deriving DecidableEq, Repr

def dutyAreas : List DutyArea :=
  [.principlesAndRequirements, .methods, .contractAdministration, .inventory,
   .hubCompliance, .localPreference]

/-- § I.E(2): every purchase is either informal "unadvertised" or formal
"advertised". -/
inductive Formality where
  | informal | formal
  deriving DecidableEq, Repr

def formality (anticipated : Nat) : Formality :=
  if countyAdvertised anticipated then .formal else .informal

/-- § I.E(6): local preference under LGC § 271.905, "for the purchase of goods
or real property", "on a case-by-case basis", weighing (a) resident employment
and (b) tax revenue. The text sets no weights; the Purchasing Office's
judgment is the parameter `judge`. -/
def mayRecommendLocal (judge : Nat → Nat → Bool) (goodsOrRealProperty : Bool)
    (residentJobs taxRevenueIncrease : Nat) : Bool :=
  goodsOrRealProperty && judge residentJobs taxRevenueIncrease

/-! ### § II: principles and requirements -/

/-- § II (Intro) and § I.E(1): the Purchasing Office's standing obligations. -/
inductive Obligation where
  | fulfilMission | upholdCodeOfConduct | noConflicts | complyNonFederalFunding
  | identifyAndEnforceRequirements
  deriving DecidableEq, Repr

def obligations : List Obligation :=
  [.fulfilMission, .upholdCodeOfConduct, .noConflicts, .complyNonFederalFunding,
   .identifyAndEnforceRequirements]

/-- § II.B: where reports go. -/
inductive ReportTo where
  | auditDivision | districtAttorneyOrLawEnforcement
  deriving DecidableEq, Repr

/-- § II.B: suspected ethical violations or fraud go "immediately" to the Chief
Assistant County Auditor – Audit Division; suspected criminal conduct is
investigated and reported to the District Attorney or law enforcement. -/
def reportRoute (criminal : Bool) : List ReportTo :=
  if criminal then [.auditDivision, .districtAttorneyOrLawEnforcement] else [.auditDivision]

/-- § II.B: "Retaliating ... is strictly prohibited." -/
def retaliationPermitted : Bool := false

/-- § II.C: the employee prohibitions and the conflict rule (items 1(a)–(c)).
A gift counts unless it is an unsolicited item of nominal value under a
County standard. -/
def mayParticipate (i : Interest) : Bool :=
  !i.financialInterest && !(i.acceptsGift && !i.giftNominalUnsolicited) &&
    !i.vendorEmployment && !i.disclosesConfidential && !i.actsAsSurety

/-- § II.C: no one with a decision-making role "may obtain a financial interest
or benefit ... during their tenure or for one year thereafter". Days since the
end of tenure; `none` while still serving. Choice: a year is 365 days. -/
def benefitBarred (daysSinceTenureEnded : Option Nat) : Bool :=
  match daysSinceTenureEnded with
  | none => true
  | some d => d ≤ 365

/-- § II.C(1) "Potential Conflicts of Interest": an ownership interest in, or
income or benefit from, the recommended vendor "should" be disclosed;
reciprocity counts as a conflict. -/
def shouldDisclose (ownershipOrIncome reciprocity : Bool) : Bool := ownershipOrIncome || reciprocity

/-- § II.C: a consultant or contractor that previously contributed to the
project "other than an open forum" is disqualified. -/
def consultantDisqualified (previousContributor openForumOnly : Bool) : Bool :=
  previousContributor && !openForumOnly

/-- § II.C: parent, affiliate or subsidiary organizations that are not a state,
local government or tribe "must also maintain written standards of conduct
covering organizational conflicts of interest". -/
def needsOrgConflictStandards (isGovernmentOrTribe : Bool) : Bool := !isGovernmentOrTribe

/-- § II.C(1)(d): "Harris County may impose penalties, sanctions or other
disciplinary actions" (a permission). -/
def maySanction (violated : Bool) : Bool := violated

/-- § II.D: a request "must be in writing, directed to the Purchasing Agent, and
be specific enough that information requested is easily identifiable". -/
def validInfoRequest (inWriting toPurchasingAgent specific : Bool) : Bool :=
  inWriting && toPurchasingAgent && specific

/-- § II.D: for vendor-marked confidential portions the County "must rely on"
the Attorney General's decisions. -/
def confidentialityDecidedBy : String := "Attorney General of Texas"

/-- § II.E: the Manual is established by the Purchasing Agent "subject to
approval of the Commissioners Court". -/
def manualInEffect (adoptedByAgent approvedByCourt : Bool) : Bool := adoptedByAgent && approvedByCourt

/-- § II.F: excess and surplus property is used "in lieu of purchasing new
equipment and property whenever such use is feasible and reduces project
costs". -/
def mustUseSurplus (feasible : Bool) (surplusCost newCost : Nat) : Bool :=
  feasible && surplusCost < newCost

/-- § II.F, quoting § 262.011(g): the Purchasing Agent "may cooperate" with a
municipality's purchasing agent to buy in volume, and the treasurer "shall
honor" the auditor's reimbursement. -/
def treasurerMustHonorReimbursement (cooperativePurchase : Bool) : Bool := cooperativePurchase

/-- § II.G: an interlocal agreement for procurement meets conditions (i)–(iv),
is reviewed "at least annually" (365 days here), and adds nothing unrelated. -/
def interlocalOk (a : Interlocal) : Bool :=
  a.costSavingsShown && a.routineCommonItems && a.fileDocumented && a.daysSinceReview ≤ 365 &&
    a.withGovernment && !a.addsUnrelatedItems

/-- § II.G: interlocal agreements need Court approval "if required by law";
the requirement is a parameter. -/
def interlocalApproved (courtApprovalRequiredByLaw courtApproved : Bool) : Bool :=
  !courtApprovalRequiredByLaw || courtApproved

/-- § II.H: value engineering only where "there is a distinct opportunity for
financial benefit to warrant the added cost". -/
def valueEngineeringJustified (expectedSavings cost : Nat) : Bool := cost < expectedSavings

/-- § II.H, civil works under Government Code ch. 2269: price weight at least
50 %, or as low as 36.9 % if the Court finds a lower weight in the public
interest. Weights in tenths of a percent of the total. -/
def priceWeightOk (priceTenths : Nat) (courtFindsPublicInterest : Bool) : Bool :=
  500 ≤ priceTenths || (courtFindsPublicInterest && 369 ≤ priceTenths)

/-- § II.H: evaluations and scores public "Not later than the seventh business
day after the date" of award. -/
def evaluationsTimely (businessDaysAfterAward : Nat) : Bool := businessDaysAfterAward ≤ 7

/-- § II.I: no bid splitting "merely to permit use of the small purchase
procedures"; larger requirements may be broken up to give small, woman and
minority businesses (including HUBs) a chance. -/
def splitPermitted (toAvoidCompetition forSmallMinorityWomanBusiness : Bool) : Bool :=
  !toAvoidCompetition || forSmallMinorityWomanBusiness

/-- § II.I: contractors that draft specifications, statements of work,
invitations or requests "shall be excluded from competing". -/
def mayCompete (draftedSolicitation : Bool) : Bool := !draftedSolicitation

/-- § II.I: specifications may not include unrelated, non-functional
requirements or restrict competition; a brand name only "to indicate a level of
quality", with an "or equivalent" description and its salient features stated. -/
structure Spec where
  unrelatedRequirements : Bool := false
  restrictsToOneVendor : Bool := false
  brandName : Bool := false
  orEquivalent : Bool := true
  salientFeaturesStated : Bool := true
  deriving DecidableEq, Repr

def specOk (s : Spec) : Bool :=
  !s.unrelatedRequirements && !s.restrictsToOneVendor &&
    (!s.brandName || (s.orEquivalent && s.salientFeaturesStated))

/-! ### § II.J: bonds (money in cents) -/

/-- § II.J overview: sureties "must be listed with the Department of the
Treasury's Listing of Approved Sureties"; performance and payment bonds by a
corporate surety. -/
def suretyOk (onTreasuryList corporate : Bool) : Bool := onTreasuryList && corporate

/-- § II.J.1: construction, public works or facility improvement contracts
"expected to exceed $100,000": a bid bond of five percent of the bid price,
from a surety authorized in Texas. -/
def bidBondRequired (construction : Bool) (expected : Nat) : Bool :=
  construction && 100_000_00 < expected

/-- Five percent of the bid price, rounded down to the cent. -/
def bidBondAmount (bidPrice : Nat) : Nat := bidPrice * 5 / 100

/-- § II.J.2: a public works contract "in excess of $100,000": a performance
bond for 100 percent of the contract price. -/
def performanceBondRequired (publicWorks : Bool) (price : Nat) : Bool :=
  publicWorks && 100_000_00 < price

/-- § II.J.3: a public works contract "in excess of $25,000": a payment bond for
100 percent of the contract price. -/
def paymentBondRequired (publicWorks : Bool) (price : Nat) : Bool :=
  publicWorks && 25_000_00 < price

/-- Both bonds are "in the entire amount of the contract". -/
def bondAmount (price : Nat) : Nat := price

/-- § II.J.3: for "$50,000 or less" the County may provide that nothing is paid
until completion and acceptance. -/
def mayWithholdUntilCompletion (price : Nat) : Bool := price ≤ 50_000_00

/-- § II.J.3: a bond "must be payable to and its form must be approved by the
awarding governmental entity". -/
def bondFormOk (payableToCounty formApprovedByCounty : Bool) : Bool :=
  payableToCounty && formApprovedByCounty

/-! ### §§ II.K–II.P -/

/-- § II.K: a worker on a public work is paid not less than the prevailing per
diem rate, and not less than the prevailing rate for holiday and overtime work
(item 3, Davis-Bacon rates, is the source of `prevailing`). -/
def wageOk (w : Wage) : Bool :=
  w.prevailing ≤ w.paid && w.prevailingHolidayOvertime ≤ w.paidHolidayOvertime

/-- § II.K: the wage determination goes in each solicitation and "The decision
to award ... must be conditioned upon the acceptance of the wage determination". -/
def mayAwardPrevailing (applies determinationInSolicitation accepted : Bool) : Bool :=
  !applies || (determinationInSolicitation && accepted)

/-- § II.L: the seven marks of a responsible bidder. -/
def responsible (b : Bidder) : Bool :=
  b.financialResources && b.organizationExperienceSkills && b.equipmentAndFacilities &&
    b.canMeetSchedule && b.satisfactoryPerformance && b.integrityAndEthics && b.eligible

/-- § II.L: no award "until the prospective contractor ... has been determined
to be responsible". -/
def mayAwardTo (b : Bidder) (determined : Bool) : Bool := determined && responsible b

/-- § II.M: the four records each procurement file must hold. -/
structure ProcurementRecord where
  methodRationale : Bool
  contractType : Bool
  selectionOrRejection : Bool
  priceBasis : Bool
  deriving DecidableEq, Repr

def recordComplete (r : ProcurementRecord) : Bool :=
  r.methodRationale && r.contractType && r.selectionOrRejection && r.priceBasis

/-- § II.N: before award, eligibility and debarment verified; no contract with
anyone on the EO 13224 terrorism list or debarred, suspended or excluded under
EO 12549. -/
def mayContractWith (verified onTerrorList debarredOrSuspended : Bool) : Bool :=
  verified && !onTerrorList && !debarredOrSuspended

/-- § II.O: prequalified lists must be "current and include enough qualified
sources to ensure maximum open and free competition"; the text gives no number,
so the minimum is a parameter. -/
def prequalifiedListOk (minSources : Nat) (current : Bool) (sources : Nat) : Bool :=
  current && minSources ≤ sources

/-- § II.O: "The Purchasing Office may maintain a list of vendors and shall
distribute notice of contract opportunities to the list." -/
def mustDistributeNotice (maintainsList : Bool) : Bool := maintainsList

/-- § II.P and § I.E(5): the Purchasing Office coordinates with the Department
(formerly Office) of Economic Equity and Opportunity on the MWBE Program
(Attachment A, encoded elsewhere). Procurement under Transportation Code
ch. 284 "may be subject to additional HUB goals". -/
def hubCoordinatesWith : String := "Department of Economic Equity and Opportunity"

def additionalHubGoalsPossible (underTransp284 : Bool) : Bool := underTransp284

/-! ## 3. Statements and proofs -/

/-- Exactly $50,000 is still informal; one cent more is formal. -/
theorem limit_boundary : countyAdvertised 50_000_00 = false ∧ countyAdvertised 50_000_01 = true := by
  decide

/-- The County's limit sits below the $100,000 of the corpus's § 262.023(a):
a $75,000 purchase must be advertised under the policy, though the statute
alone would not require competition. -/
theorem county_limit_below_statute :
    countyAdvertised 75_000_00 = true ∧ advertisedRequired 100_000_00 75_000_00 = false := by
  decide

/-- Splitting does not help: the parts are added up. -/
theorem splitting_counted (a b : Nat) (h : competitiveBidLimit < a + b) :
    projectNeedsCompetition [a, b] = true := by
  unfold competitiveBidLimit at h
  simp [projectNeedsCompetition, countyAdvertised, advertisedRequired, projectTotal, competitiveBidLimit]
  exact decide_eq_true h

/-- The judges hold three of five seats on the appointing board. -/
theorem judges_majority : 2 * board.districtJudges > board.size := by decide

/-- § I.D's text is § I.C's; one definition serves both. -/
theorem sectionID_is_sectionIC : isOtherEntity .countyDepartments = false ∧
    (∀ e, e ≠ .countyDepartments → isOtherEntity e = true) := by
  refine ⟨rfl, ?_⟩; intro e h; cases e <;> simp_all [isOtherEntity]

/-- County departments are always covered (unless the purchase lies in another
official's exclusive authority), whatever separate policies exist. -/
theorem departments_always_covered (s p : Bool) :
    appliesTo .countyDepartments s p false = true := by simp [appliesTo, isOtherEntity]

/-- The 2009 Statement of Ethics is listed but repealed. -/
theorem ethics_listed_but_repealed :
    ApplicableLaw.ethicsStatement2009 ∈ applicableLaws ∧ inForce .ethicsStatement2009 = false := by
  decide

/-- Bond amounts: 5 % of a $200,000 bid is $10,000. -/
theorem bid_bond_amount : bidBondAmount 200_000_00 = 10_000_00 := by decide

/-- A bid bond is required only above $100,000. -/
theorem bid_bond_threshold : bidBondRequired true 100_000_00 = false ∧
    bidBondRequired true 100_000_01 = true := by decide

/-- Between $25,000 and $50,000 a payment bond is required and the County may
also withhold payment until completion. -/
theorem withhold_and_payment_bond_overlap :
    paymentBondRequired true 40_000_00 = true ∧ mayWithholdUntilCompletion 40_000_00 = true := by
  decide

/-- Every public works contract needing a performance bond also needs a payment
bond. -/
theorem performance_implies_payment (pw : Bool) (p : Nat) (h : performanceBondRequired pw p = true) :
    paymentBondRequired pw p = true := by
  cases pw <;> simp_all [performanceBondRequired, paymentBondRequired] <;> omega

/-- The price weight may never go below 36.9 %. -/
theorem price_floor (w : Nat) (c : Bool) (h : priceWeightOk w c = true) : 369 ≤ w := by
  cases c <;> simp [priceWeightOk] at h <;> omega

/-- Without a Court finding, 50 % is the floor. -/
theorem price_floor_no_finding (w : Nat) (h : priceWeightOk w false = true) : 500 ≤ w := by
  simpa [priceWeightOk] using h

/-- Any one financial interest forbids participation. -/
theorem interest_forbids (i : Interest) (h : i.financialInterest = true) : mayParticipate i = false := by
  simp [mayParticipate, h]

/-- The benefit bar runs a year past tenure and then lapses. -/
theorem one_year_bar : benefitBarred (some 365) = true ∧ benefitBarred (some 366) = false := by
  decide

/-- One failed mark makes a bidder non-responsible. -/
theorem debarred_not_responsible (b : Bidder) (h : b.eligible = false) : mayAwardTo b true = false := by
  simp [mayAwardTo, responsible, h]

/-- Splitting to avoid competition is barred unless it serves small, woman or
minority businesses. -/
theorem split_rule : splitPermitted true false = false ∧ splitPermitted true true = true := by decide

/-- An interlocal agreement not reviewed for more than a year fails § II.G. -/
theorem interlocal_stale (a : Interlocal) (h : 365 < a.daysSinceReview) : interlocalOk a = false := by
  have : ¬ a.daysSinceReview ≤ 365 := by omega
  simp [interlocalOk, this]

/-- A brand-name spec without "or equivalent" fails. -/
example : specOk { brandName := true, orEquivalent := false } = false := by decide
example : isCapitalAsset 5_000_00 = true := by decide
example : texasResident false true = true := by decide
/-- Paid below the prevailing rate fails § II.K. -/
def lowWage : Wage :=
  { paid := 200_00, prevailing := 210_00, paidHolidayOvertime := 300_00,
    prevailingHolidayOvertime := 300_00 }
example : wageOk lowWage = false := by decide
example : formality 5_000_00 = .informal := by decide

/-- Provisions this block encodes. § I.D is cited with § I.C because its text
is a copy of § I.C (see `sectionID_is_sectionIC`). -/
def countyCites : List (Nat × String) :=
  [(15, "Foreword"),
   (15, "Definitions,_Glossary_Of_Terms"),
   (15, "I_Principles_And_Regulations"),
   (15, "I_A_Applicability"),
   (15, "I_B_Authority"),
   (15, "I_C_Office_Of_The_Purchasing_Agent"),
   (15, "I_D_Election_Of_Law_For_Construction_Projects_By_Other_Entities"),
   (15, "I_E_Responsibilities_Of_The_Office_Of_The_Purchasing_Agent"),
   (15, "II_Intro"),
   (15, "II_B_Reporting_Of_Violations"),
   (15, "II_C_Code_Of_Conduct_And_Conflict_Of_Interests"),
   (15, "II_D_Public_Information_Requests"),
   (15, "II_E_Harris_County_Procurement_Manual"),
   (15, "II_F_Avoiding_Duplicative_Or_Unnecessary_Purchases"),
   (15, "II_G_Interlocal_Agreements_And_Cooperative_Purchasing"),
   (15, "II_H_Value_Engineering"),
   (15, "II_I_Competition"),
   (15, "Bonds_/_Guarantees_Overview"),
   (15, "1_Bid_Bonds"),
   (15, "2_Performance_Bonds"),
   (15, "3_Payment_Bonds"),
   (15, "II_K_Prevailing_Wages"),
   (15, "II_L_Responsibility_Of_Bidders"),
   (15, "II_M_Recordkeeping"),
   (15, "II_N_Eligibility_And_Debarment_Status"),
   (15, "II_O_Vendor_Outreach"),
   (15, "II_P_Contracting_With_Historically_Underutilized_Businesses")]

#guard countyCitesExist countyCites

/-- State sections the policy rests on. -/
def cites : List (Code × String) :=
  [(.LG, "262.011"), (.LG, "262.023"), (.LG, "262.032"), (.LG, "271.905"), (.LG, "262.022"),
   (.GV, "2253.021"), (.GV, "2258.021"), (.GV, "2269.153"), (.GV, "2269.155"),
   (.GV, "2269.056"), (.GV, "791.011"), (.GV, "2161.001"), (.TX, "151.309")]

#guard citesExist cites

-- Footnote 37 cites "Texas Government Code Section 262.032(c)"; § 262.032 is in
-- the Local Government Code, not the Government Code.
#guard !citesExist [(.GV, "262.032")]

end TxLaw.Harris.Rules.ProcurementPolicy
