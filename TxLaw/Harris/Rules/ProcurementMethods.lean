import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Subchapter 15C, Section III: procurement methods

A rules block for Section III of the Local Procurement Policy (January 4,
2022): informal purchases (micro and small), formal methods (sealed bids;
competitive proposals: CSP, RFP, RFQ), noncompetitive procurements, purchase
orders, and the alternative methods (job order contracting, alternates,
design-build, construction manager-agent, construction manager-at-risk).
Sections I–II are `ProcurementPolicy`. Written from
`data/derived/harris/text.jsonl` in three passes as in `TxLaw.Rules.Theft`.

Money in cents; price weights in tenths of a percent (`369` is 36.9 %);
periods in days (calendar or business, as named) or years.

Findings, stated as theorems or named in comments:

* The three dollar bands partition every amount: micro (≤ $5,000), small
  (> $5,000, ≤ $50,000), formal (> $50,000) (`bands_partition`).
* The Juvenile Probation executive director may execute contracts "up to
  $100,000" though "Only the Purchasing Agent may commit Harris County for a
  purchase of an item that has not been formally competitively bid" and
  anything over $50,000 must be formal: the delegation reaches $50,000 of
  formal territory (`juvenile_delegation_reaches_formal_range`).
* Sealed bid notice: the policy's "first publication occurring before the 14th
  day before the date of bid opening" asks for at least 15 days, while Local
  Government Code § 262.025(a) asks for "at least 14 days"; a 14-day notice
  meets the statute but not the policy's words (`fourteen_day_readings_differ`).
  The policy also drops the statute's "two consecutive weeks". Footnote 58 cites
  § 262.021, which is the Act's short title; the notice rule is § 262.025.
* CSP price weight: the policy applies the 50 % / 36.9 % floor to every CSP,
  where Government Code § 2269.153(c) limits it to civil works projects
  (`csp_floor_everywhere`).
* Design-build: no more than six projects a fiscal year, and only a single
  integrated project per contract (`seventh_project_barred`).
* Job order contracts: two-year base plus three annual renewals is at most five
  years (`joc_max_five_years`).
* Deductive alternates are taken "in numerical order" until the bid fits the
  funds; `deductUntil` computes it and never returns a price over the funds
  (`deductUntil_fits`).
* The CMA section carries footnotes 129 and 130 (Gov't Code § 2269.251), which
  belong to the CMAR section and are repeated there.
* "Each competitive proposals procurement method is described in further detail
  below in Section , Section and ." The section numbers are missing from the
  text.

Not modelled: the Procurement Manual's discussion procedures, the design
criteria package's contents beyond the RFP list, the 2269.358 options. This is
a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ProcurementMethods

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The dollar bands of §§ III.A–III.B. -/
inductive Band where
  | micro | small | formal
  deriving DecidableEq, Repr

/-- The formal methods § III.B allows above $50,000. -/
inductive FormalMethod where
  | sealedBid | competitiveProposal | reverseAuction | chapter2269
  deriving DecidableEq, Repr

/-- The three competitive proposal methods (CSP Overview). -/
inductive ProposalMethod where
  | rfp | csp | rfq
  deriving DecidableEq, Repr

/-- § III.C: the grounds for a noncompetitive procurement. -/
inductive NoncompetitiveGround where
  | inadequateCompetition | soleSource | calamity | healthSafety | food | discretionaryExemption
  deriving DecidableEq, Repr

/-- Facts about a sealed bid solicitation. -/
structure SealedBid where
  /-- Days between first newspaper publication and bid opening. -/
  firstNoticeDaysBefore : Nat
  /-- Weeks in which the notice ran. -/
  weeksPublished : Nat
  /-- All bids, including those received before an extension, opened together. -/
  openedTogether : Bool := true
  deriving DecidableEq, Repr

/-- A bid, for the low-bid award. Price in cents. -/
structure Bid where
  price : Nat
  responsive : Bool := true
  responsible : Bool := true
  deriving DecidableEq, Repr

/-- The CSP evaluation committee (CSP Overview). -/
structure Committee where
  purchasing : Nat
  usingDepartment : Nat
  technical : Nat
  others : Nat := 0
  deriving DecidableEq, Repr

/-- § III.E.1: a job order contract. -/
structure JobOrder where
  baseYears : Nat
  renewals : Nat
  /-- Maximum aggregate contract price was set when advertised. -/
  maxAggregateSet : Bool := true
  deriving DecidableEq, Repr

/-- § III.E.3: design-build project kinds named in the text. -/
inductive DBKind where
  | roads | streets | bridges | utilities | waterSupply | waterPlant | wastewaterPlant
  | waterDistributionOrWastewaterConveyance | desalination | wharves | docks
  | airportRunwaysTaxiways | stormDrainageFloodControl | transit | relatedOrIncidental
  | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### §§ III, III.A: method selection and informal procurements -/

/-- § III.A.1: "the micro purchase threshold, which Harris County has set at
$5,000". -/
def microThreshold : Nat := 5_000_00

/-- § III.A.2 and § III.B: "the competitive bid limit of $50,000". -/
def bidLimit : Nat := 50_000_00

/-- § III (Overview): the method depends on "the anticipated expenditure
amounts"; the bands as defined in §§ III.A.1, III.A.2 and III.B. -/
def band (aggregate : Nat) : Band :=
  if aggregate ≤ microThreshold then .micro
  else if aggregate ≤ bidLimit then .small
  else .formal

/-- § III.A.1: micro purchases may be awarded without quotations "if Harris
County considers the price to be reasonable ... and documents its files". -/
def microWithoutQuotes (priceReasonable documented : Bool) : Bool := priceReasonable && documented

/-- § III.A.2: small purchases need "price or rate quotations ... from an
adequate number of qualified sources", unless the purchasing agent, in its
discretion, finds the price reasonable and documents it. The "adequate number"
is a parameter. -/
def smallPurchaseOk (adequate : Nat) (quotes : Nat) (agentWaives priceReasonable documented : Bool) : Bool :=
  adequate ≤ quotes || (agentWaives && priceReasonable && documented)

/-- § III.A (Overview): "Only the Purchasing Agent may commit Harris County for
a purchase of an item that has not been formally competitively bid", except the
Juvenile Probation executive director "up to $100,000, subject to the approval
of the purchasing agent". -/
def juvenileDirectorLimit : Nat := 100_000_00

def mayCommitUnbid (isPurchasingAgent isJuvenileDirector agentApproves : Bool) (amount : Nat) : Bool :=
  isPurchasingAgent || (isJuvenileDirector && agentApproves && amount ≤ juvenileDirectorLimit)

/-- § III.A (Overview): "The Purchasing Agent will not issue purchase orders,
and the Auditor will not pay, for purchases made outside the directives of this
policy." -/
def mayIssueAndPay (withinPolicy : Bool) : Bool := withinPolicy

/-- § III.A (Overview): purchases at or below the limit need no newspaper
advertisement, but "the purchasing agent reserves the right to advertise for
bids or proposals for purchases of any amount". -/
def advertisementRequired (amount : Nat) : Bool := bidLimit < amount

def mayAdvertise (_amount : Nat) : Bool := true

/-! ### § III.B: formal procurement -/

/-- § III.B Overview: for purchases over $50,000, the methods allowed. -/
def formalMethods : List FormalMethod := [.sealedBid, .competitiveProposal, .reverseAuction, .chapter2269]

/-- § III.B Overview, nonresident bidders (Gov't Code § 2252.002): except with
federal funds, no award to a nonresident unless its bid is lower than the
lowest responsible Texas bid by at least the margin a Texas bidder would need in
the nonresident's home state (or a state where it is a resident manufacturer).
`margin` is that other state's requirement, in cents. -/
def nonresidentMayWin (federalFunds : Bool) (nonresidentBid lowestTexasBid margin : Nat) : Bool :=
  federalFunds || nonresidentBid + margin ≤ lowestTexasBid

/-- § III.B Overview: actions the Purchasing Agent may take without prior Court
approval (publish notice, extend a due date, receive responses by automatic
referral) "should be transmitted to the Commissioners Court at its next regular
meeting". -/
def transmitAtNextMeeting (agentActed : Bool) : Bool := agentActed

/-- § III.B Overview: responses go to the Court as a summary and a formal
award recommendation letter, except when received the same day as a regular
meeting and the documents require same-day award. -/
def needsRecommendationLetter (receivedOnMeetingDay sameDayAwardRequired : Bool) : Bool :=
  !(receivedOnMeetingDay && sameDayAwardRequired)

/-- § III.B Overview: responses received on a day with no regular Court meeting
are "automatically referred to the Purchasing Office". -/
def autoReferred (courtMeetsThatDay : Bool) : Bool := !courtMeetsThatDay

/-! ### § III.B.1: sealed bids -/

/-- § III.B.1: sealed bidding is the preferred method for construction when the
three conditions hold. -/
def sealedBidPreferred (adequateSpec : Bool) (willingBidders : Nat) (fixedPriceByPrice : Bool) : Bool :=
  adequateSpec && 2 ≤ willingBidders && fixedPriceByPrice

/-- § III.B.1 as written: "first publication occurring before the 14th day
before the date of bid opening", i.e. strictly more than 14 days before. -/
def noticeOkPolicy (s : SealedBid) : Bool := 1 ≤ s.weeksPublished && 14 < s.firstNoticeDaysBefore

/-- Local Government Code § 262.025(a): "at least once a week for two
consecutive weeks", the first "at least 14 days before the date of the bid
opening". -/
def noticeOkStatute (s : SealedBid) : Bool := 2 ≤ s.weeksPublished && 14 ≤ s.firstNoticeDaysBefore

/-- § III.B.1: "All bids, including those received before an extension is made,
must be opened at the same time." -/
def openingOk (s : SealedBid) : Bool := s.openedTogether

/-- § III.B.1: opened bids are "available for inspection ... until the first
anniversary of the date of opening". Days since opening; a year is 365 days. -/
def bidsOnFile (daysSinceOpening : Nat) : Bool := daysSinceOpening ≤ 365

/-- § III.B.1: award "to the lowest responsive and responsible bidder". The
evaluated price may add transportation and life-cycle costs and subtract
discounts, where the bidding documents say so; payment discounts count only
when "prior experience indicates that such discounts are usually taken". -/
def evaluatedPrice (price extraCosts discount : Nat) (discountUsuallyTaken : Bool) : Nat :=
  price + extraCosts - (if discountUsuallyTaken then discount else 0)

def eligibleBid (b : Bid) : Bool := b.responsive && b.responsible

/-- The winning bid: the lowest price among eligible bids (first on ties). -/
def lowBid : List Bid → Option Bid
  | [] => none
  | b :: bs =>
    match lowBid bs with
    | none => if eligibleBid b then some b else none
    | some w => if eligibleBid b && b.price ≤ w.price then some b else some w

/-- § III.B.1: "Any or all bids may be rejected if there is a sound documented
reason." -/
def mayRejectAll (soundDocumentedReason : Bool) : Bool := soundDocumentedReason

/-- § III.B.1: "Competitive bidding requires approval of the contract by the
Commissioners Court before final execution." -/
def mayExecute (courtApproved : Bool) : Bool := courtApproved

/-- § III.B.1: if a bid must be sealed, the Court may by order require all
responses in hard copy or all electronically. -/
inductive SubmitFormat where
  | hardCopy | electronic | either
  deriving DecidableEq, Repr

def formatAccepted (required got : SubmitFormat) : Bool :=
  match required with
  | .either => true
  | r => r == got

/-! ### § III.B.2: competitive proposals -/

/-- CSP Overview: whether price is requested and evaluated. RFP: both;
CSP: "may be"; RFQ: "price is not requested nor used". -/
def priceEvaluated : ProposalMethod → Bool
  | .rfp => true
  | .csp => true
  | .rfq => false

/-- CSP Overview: "at least one person from the Purchasing Office, one person
from the using department(s), and one or more persons from a technical
committee, if applicable". -/
def committeeOk (technicalApplicable : Bool) (c : Committee) : Bool :=
  1 ≤ c.purchasing && 1 ≤ c.usingDepartment && (!technicalApplicable || 1 ≤ c.technical)

/-- § III.B.2.i (CSP): the price weight floor, as for § II.H: at least 50 %, or
not less than 36.9 % if the Purchasing Agent asks and the Court approves. -/
def cspPriceWeightOk (priceTenths : Nat) (courtApproved : Bool) : Bool :=
  500 ≤ priceTenths || (courtApproved && 369 ≤ priceTenths)

/-- § III.B.2.i: the eight criteria the CSP may use (the last is "any other
relevant factor specifically listed"). -/
def cspCriteriaCount : Nat := 8

/-- § III.B.2.i: notice "once each week for at least two weeks before the
deadline". -/
def cspNoticeOk (weeksBeforeDeadline : Nat) : Bool := 2 ≤ weeksBeforeDeadline

/-- § III.B.2.i (and CMAR): evaluate and rank "not later than the 45th day
after the date on which the proposals are opened". -/
def rankingTimely (daysAfterOpening : Nat) : Bool := daysAfterOpening ≤ 45

/-- § III.B.2.i: evaluations public "Not later than the seventh business day
after the date the contract is awarded". -/
def scoresPublicTimely (businessDays : Nat) : Bool := businessDays ≤ 7

/-- § III.B.2.i: after award, negotiate with the selected proposer; failing
that, with Court approval end negotiations in writing and move to the next in
ranking order "until a contract is reached or all proposals are rejected".
`agrees i` says whether negotiations with the `i`-th ranked proposer succeed.
Returns the rank of the proposer contracted with. -/
def negotiate (agrees : Nat → Bool) : Nat → Nat → Option Nat
  | 0, _ => none
  | n + 1, i => if agrees i then some i else negotiate agrees n (i + 1)

/-- The best-value CSP pick: highest weighted score. Scores are computed from
the published weights; `score` is the parameter. -/
def bestValue (score : Nat → Nat) : List Nat → Option Nat
  | [] => none
  | p :: ps =>
    match bestValue score ps with
    | none => some p
    | some q => if score q ≤ score p then some p else some q

/-! RFP (§ III.B.2.ii) -/

/-- § III.B.2.ii: the two RFP routes. -/
inductive RfpRoute where
  /-- LGC § 262.0295, alternative multistep. -/
  | multistep
  /-- LGC § 262.030, for "insurance, high technology items, landscape
  maintenance, travel management, recycling, or other items" with the Court's
  consent. -/
  | alternative
  deriving DecidableEq, Repr

/-- § III.B.2.ii: an RFP needs the purchasing agent to determine detailed
specifications are impractical; route (ii) also needs the Court's consent. -/
def rfpAvailable (r : RfpRoute) (specsImpractical courtConsent : Bool) : Bool :=
  specsImpractical && (r == .multistep || courtConsent)

/-- § III.B.2.ii (multistep): priced proposals solicited "within seven days"
after opening; presented to the Court "within 30 days after the date the
unpriced proposals are opened". -/
def multistepTimely (daysToSolicitPriced daysToPresent : Nat) : Bool :=
  daysToSolicitPriced ≤ 7 && daysToPresent ≤ 30

/-- § III.B.2.ii: "All proposals that have been submitted shall be available
and open for public inspection after the contract is awarded." -/
def proposalsPublic (awarded : Bool) : Bool := awarded

/-! RFQ (§ III.B.2.iii) -/

/-- § III.B.2.iii (Professional Services Procurement Act): selection "may not"
be on the basis of competitive bids; it is on demonstrated competence and
qualifications and for a fair and reasonable price; fees not over any legal
maximum (a parameter). -/
def rfqSelectionOk (onBids competenceBased fairPrice : Bool) (fee maxFee : Nat) : Bool :=
  !onBids && competenceBased && fairPrice && fee ≤ maxFee

/-! ### §§ III.C–III.D -/

/-- § III.C: a ground is available on these conditions. Sole source and food
need a Court grant; calamity needs that delay be impossible; inadequate
competition needs no responsive bids. -/
def groundAvailable : NoncompetitiveGround → (noResponsiveBids courtGranted delayImpossible : Bool) → Bool
  | .inadequateCompetition, n, _, _ => n
  | .soleSource, _, c, _ => c
  | .calamity, _, _, d => d
  | .healthSafety, _, _, _ => true
  | .food, _, c, _ => c
  | .discretionaryExemption, _, c, _ => c

/-- § III.C: a sole source designation is "usually valid for one year or for
the term of the contract". Choice: valid while within either. -/
def soleSourceValid (daysSinceGrant contractTermDays : Nat) : Bool :=
  daysSinceGrant ≤ 365 || daysSinceGrant ≤ contractTermDays

/-- § III.C, food: the Purchasing Agent "will attempt to solicit at least three
informal bids" and keeps the record "for at least one year". -/
def foodBidsOk (bids : Nat) (recordKeptDays : Nat) : Bool := 3 ≤ bids && 365 ≤ recordKeptDays

/-- § III.D: purchase orders for professional and personal services follow the
Court's exemption from competitive bidding. -/
def poForServices (courtExempted : Bool) : Bool := courtExempted

/-! ### § III.E: alternative methods -/

/-- § III.E.1: "Commissioners Court shall approve each job, task, or purchase
order that exceeds $500,000." -/
def jobOrderNeedsCourt (amount : Nat) : Bool := 500_000_00 < amount

/-- § III.E.1: base term "may not exceed two years"; renewals annual, "not
more than three additional years"; maximum aggregate price set when advertised. -/
def jobOrderOk (j : JobOrder) : Bool := j.baseYears ≤ 2 && j.renewals ≤ 3 && j.maxAggregateSet

def JobOrder.totalYears (j : JobOrder) : Nat := j.baseYears + j.renewals

/-- § III.E.1: a JOC is used "only when a recurring need is anticipated" and the
work is maintenance, repair, alteration, renovation, remediation or minor
construction. -/
def jocAvailable (recurring rightKindOfWork : Bool) : Bool := recurring && rightKindOfWork

/-- § III.E.2: deductive alternates, in the listed (numbered) order, are taken
"until the award can be made with available funds". Returns the price after
deductions, or `none` if all deductions still leave it over the funds. Only
listed alternates can be deducted. -/
def deductUntil (funds : Nat) : Nat → List Nat → Option Nat
  | price, [] => if price ≤ funds then some price else none
  | price, d :: ds => if price ≤ funds then some price else deductUntil funds (price - d) ds

/-- § III.E.2: add-on items in order of preference while funds allow. -/
def addWhileFunds (funds : Nat) : Nat → List Nat → Nat
  | price, [] => price
  | price, a :: as => if price + a ≤ funds then addWhileFunds funds (price + a) as else price

/-- § III.E.2: "No items may be eliminated or added from a bid process if they
were not initially indicated as an alternative". -/
def changeAllowed (listedAsAlternate : Bool) : Bool := listedAsAlternate

/-- § III.E.3 Overview: the alternatives replace a CSP only "subject to
recommendation by the architect or engineer on the project". -/
def alternativeAvailable (aeRecommends : Bool) : Bool := aeRecommends

/-- § III.E.3.I: the project kinds design-build may be used for. -/
def dbKindOk : DBKind → Bool
  | .other => false
  | _ => true

/-- § III.E.3.I: "Neither Harris County nor other Entities may enter into
contracts for more than six projects in any fiscal year"; a single integrated
project, no aggregation at multiple locations. -/
def designBuildOk (k : DBKind) (projectsThisFiscalYear : Nat) (singleIntegrated : Bool)
    (independentEngineer : Bool) : Bool :=
  dbKindOk k && projectsThisFiscalYear ≤ 6 && singleIntegrated && independentEngineer

/-- § III.E.3.I: no cost-related or price-related factors at the
qualifications stage. -/
def dbQualificationOk (usesCostFactors : Bool) : Bool := !usesCostFactors

/-- § III.E.3.I: the RFP must include (i) the design criteria package, (ii) a
geotechnical baseline report if the site is identified, (iii) instructions for
the technical proposal, (iv) weighting and formula. -/
def dbRfpComplete (criteriaPackage siteIdentified geotech instructions weighting : Bool) : Bool :=
  criteriaPackage && (!siteIdentified || geotech) && instructions && weighting

/-- § III.E.3.I: a response is due "on or before the earlier of the time for
submission requested ... or the 180th day after the date" of the public RFP. -/
def dbResponseDue (requestedDay : Nat) : Nat := min requestedDay 180

def dbResponseTimely (requestedDay submittedDay : Nat) : Bool := submittedDay ≤ dbResponseDue requestedDay

/-- § III.E.3.I: proposals are ranked on the technical proposal first, then on
cost, with the final ranking on a combined score "according to the formula
provided in the RFP". The formula is a parameter. -/
def dbCombined (formula : Nat → Nat → Nat) (technical cost : Nat) : Nat := formula technical cost

/-- § III.E.3.I, footnote 115 (Gov't Code § 2269.364(c)): the stipend "must be
one-half of one percent of the contract amount". Rounded down to the cent. -/
def stipend (contractAmount : Nat) : Nat := contractAmount / 200

/-- § III.E.3.I: the County may use a unique element of an unsuccessful
proposal (not also in the winner) only with a license, or after paying the
stipend (footnote 115). -/
def mayUseUnsuccessfulElement (inWinningProposal licensed stipendPaid : Bool) : Bool :=
  inWinningProposal || licensed || stipendPaid

/-- § III.E.3.I: "no performance or payment bond is required for the portion
of a design-build contract that includes design services only". -/
def dbBondRequired (designOnly : Bool) : Bool := !designOnly

/-- § III.E.3.I: the risks the contracting entity "may be required by law to
assume": scope changes it requests; unknown site conditions, permitting and
force majeure unless the RFP and contract say otherwise; property acquisition
except temporary easements or work areas. -/
inductive DBRisk where
  | scopeChange | siteConditions | permitting | forceMajeure | propertyAcquisition | temporaryEasement
  deriving DecidableEq, Repr

def entityBears (contractShiftsIt permittingByLaw : Bool) : DBRisk → Bool
  | .scopeChange => true
  | .siteConditions => !contractShiftsIt
  | .permitting => permittingByLaw
  | .forceMajeure => !contractShiftsIt
  | .propertyAcquisition => true
  | .temporaryEasement => false

/-- § III.E.3.II (CMA): the three things a CMA may not do. -/
structure CMA where
  selfPerforms : Bool := false
  partyToSubcontract : Bool := false
  providesBonds : Bool := false
  /-- The project's architect or engineer. -/
  isProjectAE : Bool := false
  /-- Hired as CMA under a separate or concurrent Subchapter E selection. -/
  separateSelection : Bool := false
  /-- Professional liability or E&O insurance per occurrence, in cents. -/
  insurancePerOccurrence : Nat
  deriving DecidableEq, Repr

def cmaOk (c : CMA) : Bool :=
  !c.selfPerforms && !c.partyToSubcontract && !c.providesBonds &&
    (!c.isProjectAE || c.separateSelection) && 1_000_000_00 ≤ c.insurancePerOccurrence

/-- § III.E.3.III (CMAR): the project's architect or engineer, or a related
entity, "may not serve ... as the construction manager-at-risk". -/
def cmarEligible (isProjectAEOrRelated : Bool) : Bool := !isProjectAEOrRelated

/-- § III.E.3.III: one-step (single RFP) or two-step (RFQ then up to five
respondents). In the two-step process, the RFQ may not request price or fees,
and "five or fewer selected respondents" may be asked for more. -/
inductive CmarProcess where
  | oneStep | twoStep
  deriving DecidableEq, Repr

def cmarStepOk (p : CmarProcess) (rfqAsksPrice : Bool) (shortlisted : Nat) : Bool :=
  match p with
  | .oneStep => true
  | .twoStep => !rfqAsksPrice && shortlisted ≤ 5

/-- § III.E.3.III: the CMAR advertises for trade bids for "all major elements
of the work" other than minor general-conditions work, and may self-perform a
portion only by winning that competition. -/
def cmarMaySelfPerform (bidAsTradeContractor chosenBestValue : Bool) : Bool :=
  bidAsTradeContractor && chosenBestValue

/-- § III.E.3.III: if the Court requires a different trade bid than the CMAR
recommended, the County "shall compensate the CMAR" for the added cost and
risk. -/
def cmarCompensation (courtOverrode : Bool) (addedCost : Nat) : Nat :=
  if courtOverrode then addedCost else 0

/-- § III.E.3.III: on a trade contractor's default or failure to sign, the
CMAR may perform itself or pick a replacement "without advertising". -/
def mayReplaceWithoutAdvertising (defaultedOrFailedToSign : Bool) : Bool := defaultedOrFailedToSign

/-! ## 3. Statements and proofs -/

/-- Every amount falls in exactly the band its bounds say. -/
theorem bands_partition (a : Nat) :
    (band a = .micro ↔ a ≤ 5_000_00) ∧
    (band a = .small ↔ 5_000_00 < a ∧ a ≤ 50_000_00) ∧
    (band a = .formal ↔ 50_000_00 < a) := by
  unfold band microThreshold bidLimit
  by_cases h1 : a ≤ 5_000_00 <;> by_cases h2 : a ≤ 50_000_00 <;> simp [h1, h2] <;> omega

/-- The juvenile director may commit $75,000 without formal bidding, an amount
that § III.B says must be formally procured. -/
theorem juvenile_delegation_reaches_formal_range :
    mayCommitUnbid false true true 75_000_00 = true ∧ band 75_000_00 = .formal := by decide

/-- Above $100,000 even the juvenile director cannot. -/
theorem juvenile_cap (a : Nat) (h : 100_000_00 < a) : mayCommitUnbid false true true a = false := by
  have : ¬ a ≤ 100_000_00 := by omega
  simp [mayCommitUnbid, juvenileDirectorLimit, this]

/-- A notice first run exactly 14 days before opening, two weeks running, meets
the statute but not the policy's "before the 14th day before". -/
theorem fourteen_day_readings_differ :
    noticeOkStatute ⟨14, 2, true⟩ = true ∧ noticeOkPolicy ⟨14, 2, true⟩ = false := by decide

/-- A one-week notice 20 days out meets the policy's words but not the
statute's two consecutive weeks. -/
theorem one_week_notice_gap :
    noticeOkPolicy ⟨20, 1, true⟩ = true ∧ noticeOkStatute ⟨20, 1, true⟩ = false := by decide

/-- The low bid, if any, is eligible. -/
theorem lowBid_eligible (bs : List Bid) (w : Bid) (h : lowBid bs = some w) : eligibleBid w = true := by
  induction bs generalizing w with
  | nil => simp [lowBid] at h
  | cons b bs ih =>
    simp only [lowBid] at h
    cases hr : lowBid bs with
    | none =>
      rw [hr] at h; simp only at h
      split at h
      · cases h; assumption
      · cases h
    | some v =>
      rw [hr] at h; simp only at h
      split at h
      · cases h; rename_i hc; simp [Bool.and_eq_true] at hc; exact hc.1
      · cases h; exact ih _ hr

/-- No low bid means no eligible bid. -/
theorem lowBid_none (l : List Bid) (h : lowBid l = none) (x : Bid) (hx : x ∈ l) :
    eligibleBid x = false := by
  induction l with
  | nil => simp at hx
  | cons y ys ih =>
    simp only [lowBid] at h
    cases hy : lowBid ys with
    | none =>
      rw [hy] at h; simp only at h
      rcases List.mem_cons.mp hx with rfl | hm
      · cases he : eligibleBid x <;> simp_all
      · exact ih hy hm
    | some _ => rw [hy] at h; simp only at h; split at h <;> cases h

/-- The low bid is no dearer than any other eligible bid. -/
theorem lowBid_lowest (bs : List Bid) (w : Bid) (h : lowBid bs = some w) (b : Bid) (hb : b ∈ bs)
    (he : eligibleBid b = true) : w.price ≤ b.price := by
  induction bs generalizing w with
  | nil => simp at hb
  | cons c cs ih =>
    simp only [lowBid] at h
    cases hr : lowBid cs with
    | none =>
      rw [hr] at h; simp only at h
      split at h
      · cases h
        rcases List.mem_cons.mp hb with rfl | hm
        · exact Nat.le_refl _
        · have := lowBid_none cs hr b hm; simp_all
      · cases h
    | some v =>
      rw [hr] at h; simp only at h
      have hv := ih v hr
      split at h
      · cases h; rename_i hc; simp [Bool.and_eq_true] at hc
        rcases List.mem_cons.mp hb with rfl | hm
        · exact Nat.le_refl _
        · exact Nat.le_trans hc.2 (hv hm)
      · cases h; rename_i hc
        rcases List.mem_cons.mp hb with rfl | hm
        · simp [he] at hc; omega
        · exact hv hm

/-- The CSP price floor holds for every CSP, civil works or not; the statute's
floor is for civil works only. -/
theorem csp_floor_everywhere (w : Nat) (h : cspPriceWeightOk w false = true) : 500 ≤ w := by
  simpa [cspPriceWeightOk] using h

/-- Even with Court approval, price may not drop under 36.9 %. -/
theorem csp_absolute_floor (w : Nat) (c : Bool) (h : cspPriceWeightOk w c = true) : 369 ≤ w := by
  cases c <;> simp [cspPriceWeightOk] at h <;> omega

/-- An RFQ never evaluates price. -/
theorem rfq_no_price : priceEvaluated .rfq = false := rfl

/-- Negotiation ends with a proposer who agrees, or with none. -/
theorem negotiate_agrees (agrees : Nat → Bool) (n i r : Nat) (h : negotiate agrees n i = some r) :
    agrees r = true ∧ i ≤ r := by
  induction n generalizing i with
  | zero => simp [negotiate] at h
  | succ n ih =>
    simp only [negotiate] at h
    split at h
    · cases h; rename_i ha; exact ⟨ha, Nat.le_refl _⟩
    · have := ih (i + 1) h; exact ⟨this.1, by omega⟩

/-- A seventh design-build project in a fiscal year is barred. -/
theorem seventh_project_barred (k : DBKind) (s e : Bool) : designBuildOk k 7 s e = false := by
  simp [designBuildOk]

/-- A design-build response is never due after day 180. -/
theorem db_due_by_180 (r : Nat) : dbResponseDue r ≤ 180 := Nat.min_le_right _ _

/-- A job order contract lasts at most five years. -/
theorem joc_max_five_years (j : JobOrder) (h : jobOrderOk j = true) : j.totalYears ≤ 5 := by
  simp [jobOrderOk, JobOrder.totalYears] at *; omega

/-- A $500,000 order needs no Court approval; a cent more does. -/
theorem joc_boundary : jobOrderNeedsCourt 500_000_00 = false ∧ jobOrderNeedsCourt 500_000_01 = true := by
  decide

/-- Whatever deductive alternates produce fits the funds. -/
theorem deductUntil_fits (funds price : Nat) (ds : List Nat) (r : Nat)
    (h : deductUntil funds price ds = some r) : r ≤ funds := by
  induction ds generalizing price with
  | nil => simp [deductUntil] at h; omega
  | cons d ds ih =>
    simp only [deductUntil] at h
    split at h
    · cases h; assumption
    · exact ih _ h

/-- Add-ons never take the price over the funds (if the base was within them). -/
theorem addWhileFunds_fits (funds price : Nat) (as : List Nat) (h : price ≤ funds) :
    addWhileFunds funds price as ≤ funds := by
  induction as generalizing price with
  | nil => simpa [addWhileFunds]
  | cons a as ih =>
    simp only [addWhileFunds]
    split
    · rename_i h'; exact ih _ h'
    · exact h

/-- A CMA carrying $999,999.99 of insurance fails. -/
theorem cma_insurance_floor : cmaOk { insurancePerOccurrence := 999_999_99 } = false := by decide

/-- In a two-step CMAR selection, a sixth shortlisted respondent is too many. -/
theorem cmar_shortlist : cmarStepOk .twoStep false 6 = false := by decide

/-- The stipend on a $10 million design-build contract is $50,000. -/
theorem stipend_example : stipend 10_000_000_00 = 50_000_00 := by decide

example : band 5_000_00 = .micro := by decide
example : band 5_000_01 = .small := by decide
example : deductUntil 100 130 [20, 15, 10] = some 95 := by decide
example : deductUntil 100 130 [10] = none := by decide
example : dbRfpComplete true true false true true = false := by decide
example : nonresidentMayWin false 90_000_00 100_000_00 5_000_00 = true := by decide
example : formatAccepted .electronic .hardCopy = false := by decide

/-- Provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(15, "III_Procurement_Methods_Overview"),
   (15, "Informal_Procurements_Overview"),
   (15, "1_Micro_Purchases"),
   (15, "2_Small_Purchases"),
   (15, "Formal_Procurement_Methods_Overview"),
   (15, "1_Sealed_Bids"),
   (15, "CSP_Overview"),
   (15, "2i_Competitive_Sealed_Proposals_(CSP)"),
   (15, "2ii_Request_For_Proposal_(RFP)"),
   (15, "2iii_Request_For_Qualifications_(RFQ)_/_Qualifications-Based_Procurement"),
   (15, "III_C_Noncompetitive_Procurements"),
   (15, "III_D_Purchase_Orders"),
   (15, "III_E_1_Job_Order_Contracting"),
   (15, "III_E_2_Alternates"),
   (15, "III_E_3_I_Overview"),
   (15, "III_E_3_I_Design-Build_Method"),
   (15, "III_E_II_Construction_Manager-Agent_Method_(CMA)"),
   (15, "III_E_III_Construction_Manager-At-Risk_Method_(CMAR)")]

#guard countyCitesExist countyCites

/-- State sections the methods rest on. -/
def cites : List (Code × String) :=
  [(.LG, "262.023"), (.LG, "262.024"), (.LG, "262.0245"), (.LG, "262.025"), (.LG, "262.026"),
   (.LG, "262.027"), (.LG, "262.0225"), (.LG, "262.0295"), (.LG, "262.030"),
   (.GV, "2252.002"), (.GV, "2155.062"), (.GV, "2254.002"), (.GV, "2254.003"), (.GV, "2254.004"),
   (.GV, "2269.052"), (.GV, "2269.153"), (.GV, "2269.154"), (.GV, "2269.155"),
   (.GV, "2269.351"), (.GV, "2269.354"), (.GV, "2269.361"), (.GV, "2269.364"), (.GV, "2269.367"),
   (.GV, "2269.401"), (.GV, "2269.403"), (.GV, "2269.409"), (.GV, "2269.208"), (.GV, "2269.253")]

#guard citesExist cites

end TxLaw.Harris.Rules.ProcurementMethods
