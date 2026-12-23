import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 16: Investment Policy

The County's investment policy (Order of 3-30-2021, amended 11-30-2021 and
4-23-2024), written from the county code text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:
1. types, 2. the text clause by clause, 3. statements and proofs.

What is modelled: scope (§ 2.01); the definitions the rules use (§ 3.01); the
Investment Officer, the standard of care and certification (§ 4.01); training
(§ 4.02); disclosure and gifts (§ 4.03); the quarterly report's nine items
(§ 4.04); bank and dealer selection (§ 4.05); the broker/dealer certification
(§ 4.06); objectives and yield (§ 5.01); pricing sources (§ 5.02); authorized
instruments and their limits (§ 5.03); prohibited instruments and loss of
rating (§ 5.04); internal controls (§ 5.05); maximum maturities (§ 5.06);
diversification limits (§ 5.07); risk tolerance, competitive bidding and the
dealer list (§ 5.08); custody (§ 5.09); securing deposits (§ 5.10); annual
review (§ 5.11); the Finance Committee (§ 5.12); the per-fund strategies
(§§ 6.01–6.09); socially responsible investing (§ 7.01); the superseding
clause (§ 7.02); Exhibits A and B.

Units: money in cents; percentages in basis points (`10_000` = 100 %) or whole
percent where named; maturities in days or years as named.

Findings, each a theorem or named in a comment:

* **Weighted average maturity, two versions.** § 5.06 caps "the weighted
  average maturity of the overall portfolio" at three years with no
  exclusions; § 5.07 caps "the average maturity of the overall portfolio" at
  three years *excluding* eight kinds of fund. A portfolio can meet § 5.07 and
  break § 5.06 (`wam_rules_differ`).
* **Delivery vs. payment.** §§ 4.05 and 5.08 say "All transactions" settle DVP;
  § 5.09 exempts investment pool and money market fund transactions
  (`dvp_rules_differ`).
* **Wrong citation.** § 5.10 cites "Government Code, Section 2257.2"; the
  corpus has no such section (the collateral amount rule is § 2257.022),
  checked by `#guard` below.
* **Collateral safekeeping.** § 5.10(2) has Collateral "held in safekeeping at
  the Federal Home Loan Bank" but receipts obtained "from the Federal Reserve
  Bank". Noted; not modelled further.
* **Grant funds.** § 6.04 says State or Local grant funds "are not invested",
  then "All County grant funds are invested in the general concentration
  pool". Read here as two classes (grants received vs County grant funds),
  but the text does not define them (`grant_readings`).
* **Mobility & Infrastructure.** § 5.06 gives it a 5-year maximum, but Article
  VI has no strategy section for it (`mobility_has_no_strategy`).
* The § 5.07 15 % marketability floor and 25 % single-issuer cap are checked
  together: a portfolio entirely in one bank's CDs breaks both
  (`single_bank_cds_fail`).
* The Finance Committee has seven members (`finance_committee_size`); the
  text sets no quorum.
* Two § 5.03 limits sit inside the statute's: commercial paper at 270 days and
  pools/money market funds at 60 days WAM (the policy's "more restrictive"
  claim in § 5.04 is not checked against ch. 2256 further).

`narrative`: § 1.01 (purpose) and § 7.03 (findings of the open meeting). This
is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.InvestmentPolicy

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Fund groups named in §§ 5.06 and 6.01–6.09. -/
inductive Fund where
  | debtService | generalPool | mobilityInfrastructure | construction | specialRevenue
  | floodControl | proprietaryEnterprise | publicImprovementContingency
  | districtClerkRegistry | countyClerkRegistry | bondReserve
  deriving DecidableEq, Repr

/-- Investment strategies defined in § 3.01. -/
inductive Approach where
  | matching | laddered | barbell
  deriving DecidableEq, Repr

/-- Instruments of § 5.03, and the § 5.04 prohibited kinds. -/
inductive Kind where
  | usObligation | guaranteedObligation | texasObligation | municipal | certificateOfDeposit
  | repo | flexRepo | securitiesLending | commercialPaper | localPool | moneyMarketFund
  | bankDeposit
  -- § 5.04, prohibited
  | interestOnly | principalOnly | inverseFloater | cmo
  deriving DecidableEq, Repr

/-- One investment, with what §§ 5.03–5.04 ask about it. Unused fields default. -/
structure Investment where
  kind : Kind
  /-- Days to stated maturity (from issuance for commercial paper). -/
  maturityDays : Nat := 0
  /-- Rating meets the § 5.03 minimum for its kind *now* (§ 5.04: a rating lost
  after purchase disqualifies). -/
  ratedAsRequired : Bool := true
  /-- Number of nationally recognized agencies giving the required rating. -/
  ratingAgencies : Nat := 1
  /-- Commercial paper "under review for possible downgrade at time of purchase". -/
  underReview : Bool := false
  /-- Competitively bid (commercial paper; § 5.08 for all purchases). -/
  competitive : Bool := true
  /-- Municipal paper or bonds (the competitive-offer exception). -/
  municipalPurchase : Bool := false
  /-- Pools and money market funds: dollar-weighted average maturity, days. -/
  wamDays : Nat := 0
  /-- Pools and money market funds: County's holding and the fund's total
  assets, in cents. -/
  holding : Nat := 0
  fundAssets : Nat := 1
  /-- Pools: approved by Commissioners Court resolution and reviewed by the
  Finance Committee; MMFs: SEC registered, no-load, prospectus given, reviewed. -/
  approvedAndReviewed : Bool := true
  /-- Repos: Master Repurchase Agreement on file, securities assigned and held
  in the County's name, defined termination date, primary dealer or Texas
  institution. Flex repos: authorized in the bond ordinance and within the
  spending schedule. -/
  repoConditions : Bool := true
  /-- CDs and bank deposits: insured or collateralized as § 5.03 requires. -/
  insuredOrCollateralized : Bool := true
  /-- Securities lending: fully collateralized, terminable at any time. -/
  lendingConditions : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 2.01 Scope; § 3.01 Definitions -/

/-- § 2.01: the "County" funds the Policy governs. -/
inductive Entity where
  | harrisCounty | tollRoadAuthority | floodControlDistrict | clerkRegistries
  /-- Entities for which the County is Investment Agent only. -/
  | emergency911 | cscd | juvenileBoard | hospitalDistrict | redevelopmentTIRZ24
  | sportsAuthority | sportsConvention
  deriving DecidableEq, Repr

/-- § 2.01: the Policy applies to the County's own funds; the agency entities
are "solely responsible for preparing and approving" their own policies. -/
def governedByThisPolicy : Entity → Bool
  | .harrisCounty | .tollRoadAuthority | .floodControlDistrict | .clerkRegistries => true
  | _ => false

/-- § 3.01 "Commissioners Court": "the County Judge and four Precinct
Commissioners". -/
def courtMembers : Nat := 5

/-- § 3.01 "Employee" excludes "independent contractors or professionals hired
by the County as outside consultants". -/
def isEmployee (countyEmployed contractor : Bool) : Bool := countyEmployed && !contractor

/-! ### § 4.01 Investment Officer -/

/-- § 4.01: the Investment Officer is the Deputy Executive Director of OMB; if
unable to act, the Investment Director acts "until the Investment Officer is
able to perform them or another Investment Officer is appointed". -/
inductive Officer where
  | deputyExecDirectorOMB | investmentDirector | investmentManager | reserveOfficer
  | execDirectorOMB | other
  deriving DecidableEq, Repr

def actingInvestmentOfficer (officerAble newAppointee : Bool) : Officer :=
  if officerAble || newAppointee then .deputyExecDirectorOMB else .investmentDirector

/-- § 4.01: relieved of personal responsibility for an individual security's
credit risk or market price changes when (1) acting under the Policy and
approved procedures, (2) with due diligence, deviations reported timely and
appropriate action taken. -/
def relievedOfResponsibility (followsPolicy dueDiligence reportedTimely actionTaken : Bool) : Bool :=
  followsPolicy && dueDiligence && reportedTimely && actionTaken

/-- § 4.01 (last paragraph): County Designees "must be Certified Investment
Officers, or in the active process of attaining certification", and meet §§
4.02 and 4.03. -/
def designeeQualified (certifiedOrInProcess trained disclosed : Bool) : Bool :=
  certifiedOrInProcess && trained && disclosed

/-- Exhibit A: the Investment Officer and County Designees authorized to
purchase investments (§ 4.01 "Reference Exhibit A"). -/
def exhibitA : List Officer :=
  [.deputyExecDirectorOMB, .investmentDirector, .investmentManager, .reserveOfficer]

def mayPurchase (o : Officer) : Bool := exhibitA.contains o

/-! ### §§ 4.02–4.03 -/

/-- § 4.02: TAC Investment Academy membership (or in process), training "as
required by the Investment Act" (Gov't Code § 2256.008; hours are the
statute's, a parameter here), and written confirmation to the Investment
Officer. -/
def trainingMet (memberOrInProcess : Bool) (hoursRequired hoursDone : Nat) (confirmed : Bool) : Bool :=
  memberOrInProcess && hoursRequired ≤ hoursDone && confirmed

/-- § 4.03: a statement must be filed (with the Texas Ethics Commission and the
governing body) for a personal business relationship with an offering
organization, or for a relative "within the second degree by affinity or
consanguinity" seeking to sell. `degree` is `none` if unrelated. -/
def disclosureRequired (businessRelationship : Bool) (degree : Option Nat) : Bool :=
  businessRelationship || (match degree with | some d => d ≤ 2 | none => false)

/-- § 4.03: no gifts, "including meals, from a broker/dealer unless authorized
by the Executive Director of the Office of Management and Budget". -/
def mayAcceptGift (authorizedByExecDirector : Bool) : Bool := authorizedByExecDirector

/-! ### § 4.04 Reporting -/

/-- § 4.04: the report's nine required items. -/
structure Report where
  position : Bool
  preparedJointly : Bool
  signed : Bool
  poolSummaries : Bool
  bookAndMarketValues : Bool
  maturityDates : Bool
  fundForEach : Bool
  complianceStatement : Bool
  downgradeDisclosure : Bool
  /-- Days after the end of the quarter when submitted. -/
  daysAfterQuarter : Nat
  deriving DecidableEq, Repr

/-- § 4.04: "Not less than quarterly and within a reasonable time after the end
of the quarter". What is reasonable is a parameter. -/
def reportComplies (reasonableDays : Nat) (r : Report) : Bool :=
  r.position && r.preparedJointly && r.signed && r.poolSummaries && r.bookAndMarketValues
    && r.maturityDates && r.fundForEach && r.complianceStatement && r.downgradeDisclosure
    && r.daysAfterQuarter ≤ reasonableDays

/-- § 4.04 "Not less than quarterly": reports needed in a year. -/
def reportsPerYear : Nat := 4

/-! ### §§ 4.05–4.06 Banks and dealers -/

/-- § 4.05: the depository RFP every four years (unless "otherwise determined
by the County and allowed by law"). -/
def depositoryRfpYears : Nat := 4

/-- § 4.05: a dealer applicant supplies audited financial statements and
evidence of registration (FINRA, MSRB and/or SEC; bank dealers as government
or municipal securities dealers); the Financial Management Division selects and
Commissioners Court approves. -/
def dealerApproved (auditedStatements registered fmdSelected courtApproved : Bool) : Bool :=
  auditedStatements && registered && fmdSelected && courtApproved

/-- § 4.06: "The investment officer may not acquire or otherwise obtain any
authorized investment ... from a person who has not delivered the required
document" (received and reviewed the policy; controls implemented). -/
def mayBuyFrom (certificationDelivered : Bool) : Bool := certificationDelivered

/-! ### § 5.01 Objectives -/

/-- § 5.01: the objectives "in the order of importance". -/
inductive Objective where
  | safety | liquidity | marketability | diversification | yield
  deriving DecidableEq, Repr

def objectiveRank : Objective → Nat
  | .safety => 1 | .liquidity => 2 | .marketability => 3 | .diversification => 4 | .yield => 5

/-- § 5.01: "A fair market yield rate shall equal or exceed the available yield
at the time of purchase on a U.S. Treasury security having a comparable
maturity date." Yields in basis points. -/
def fairMarketYield (yieldBp treasuryBp : Nat) : Bool := treasuryBp ≤ yieldBp

/-- § 5.01: "No investments shall be made for the purpose of speculation"; and
an exchange before maturity is allowed only for "similar maturity and risk
characteristics ... provided that safety of principal is given first
consideration". -/
def mayInvest (speculative : Bool) : Bool := !speculative
def mayExchange (similarMaturityAndRisk safetyFirst : Bool) : Bool :=
  similarMaturityAndRisk && safetyFirst

/-- § 5.01: pooling "must be done in accordance with any applicable bond
indentures". -/
def mayPool (consistentWithIndentures : Bool) : Bool := consistentWithIndentures

/-! ### § 5.02 Monitoring -/

/-- § 5.02: sources used to monitor and value the portfolio. -/
inductive PricingSource where
  | bloomberg | federalReserve | dealerMatrices | thirdPartyPricing
  deriving DecidableEq, Repr

def pricingSources : List PricingSource :=
  [.bloomberg, .federalReserve, .dealerMatrices, .thirdPartyPricing]

/-! ### §§ 5.03–5.04 Authorized and prohibited instruments -/

/-- § 5.04: the four prohibited kinds (IO, PO, inverse floater, CMO). -/
def prohibited : Kind → Bool
  | .interestOnly | .principalOnly | .inverseFloater | .cmo => true
  | _ => false

/-- § 5.03: kind-specific conditions. Percentages of pool or fund assets are
compared without rounding: holding ≤ 10 % of total assets. -/
def meetsKindRules (i : Investment) : Bool :=
  match i.kind with
  | .usObligation | .guaranteedObligation => true
  -- Texas agency "has the same debt rating as the State of Texas".
  | .texasObligation => i.ratedAsRequired
  -- "rated not less than A".
  | .municipal => i.ratedAsRequired
  | .certificateOfDeposit | .bankDeposit => i.insuredOrCollateralized
  -- Repos: "Maturities shall be limited to 90 days."
  | .repo => i.repoConditions && i.maturityDays ≤ 90
  -- Flex repos may exceed 90 days when authorized in the bond ordinance and within the bond proceeds' spending schedule (`repoConditions`).
  | .flexRepo => i.repoConditions
  -- "a term of one year or less"; collateral rated not less than A.
  | .securitiesLending => i.lendingConditions && i.maturityDays ≤ 365 && i.ratedAsRequired
  -- "270 days or less", A-1/P-1 "by at least two", not under review, and bid competitively unless municipal paper.
  | .commercialPaper =>
      i.maturityDays ≤ 270 && i.ratedAsRequired && 2 ≤ i.ratingAgencies && !i.underReview
        && (i.competitive || i.municipalPurchase)
  -- WAM "60 days or less", AAA, Court resolution, Finance Committee review, and no amount "that exceeds 10 percent of the total assets" of the pool or fund.
  | .localPool | .moneyMarketFund =>
      i.wamDays ≤ 60 && i.ratedAsRequired && i.approvedAndReviewed
        && 10 * i.holding ≤ i.fundAssets
  | .interestOnly | .principalOnly | .inverseFloater | .cmo => false

/-- §§ 5.03–5.04: an investment is authorized now. -/
def authorized (i : Investment) : Bool := !prohibited i.kind && meetsKindRules i

/-- § 5.04: "The Investment Officer shall take all prudent measures ... to
liquidate an investment that does not have the minimum rating." -/
def mustLiquidate (i : Investment) : Bool := !i.ratedAsRequired

/-- § 5.03, repos: "marked-to-market no less than weekly" (days between marks). -/
def repoMarkedOften (daysBetweenMarks : Nat) : Bool := daysBetweenMarks ≤ 7

/-- § 5.03, pools: "On a monthly basis, the Investment Officer shall review a
list of securities held in the portfolio of any pool". -/
def poolReviewDays : Nat := 31

/-! ### § 5.05 Internal controls -/

/-- § 5.05: controls "documented in writing"; the County Auditor "may" review
"during quarterly report audits or at any time". The eleven controls "deemed
most important" are counted. -/
def internalControlsListed : Nat := 11

def controlsComply (documentedInWriting : Bool) (controlsInPlace : Nat) : Bool :=
  documentedInWriting && internalControlsListed ≤ controlsInPlace

/-! ### § 5.06 Maturity -/

/-- § 5.06: maximum maturity in years, `none` for Bond Reserve Funds ("Final
Maturity of bonds", a parameter of the bond issue), "or as restricted by
specific bond indentures". -/
def maxMaturityYears : Fund → Option Nat
  | .debtService | .generalPool | .mobilityInfrastructure | .construction
  | .specialRevenue | .floodControl => some 5
  | .proprietaryEnterprise | .publicImprovementContingency => some 6
  | .districtClerkRegistry | .countyClerkRegistry => some 7
  | .bondReserve => none

/-- § 5.06 with § 6.09: may an investment of `years` be made for a fund? For bond
reserves the cap is the bond's final maturity (`bondYears`). -/
def maturityOk (f : Fund) (years bondYears : Nat) : Bool :=
  match maxMaturityYears f with
  | some m => years ≤ m
  | none => years ≤ bondYears

/-! ### § 5.07 Diversification -/

/-- One holding in the portfolio, for §§ 5.06–5.07. -/
structure Holding where
  fund : Fund
  /-- Amount, in cents. -/
  amount : Nat
  /-- Days to maturity. -/
  days : Nat
  /-- A time deposit (including CDs), and its issuer. -/
  timeDepositIssuer : Option Nat := none
  /-- Overnight or sellable within one day's notice. -/
  liquid : Bool := false
  /-- Held for major capital expenditures, debt service payments, bond reserves
  or capitalized interest (excluded from the marketability floor). -/
  marketabilityExcluded : Bool := false
  deriving DecidableEq, Repr

/-- § 5.07 Maturity: funds excluded from the 50 %-beyond-three-years limit and
the § 5.07 average. -/
def maturityExcluded : Fund → Bool
  | .construction | .specialRevenue | .floodControl | .proprietaryEnterprise
  | .publicImprovementContingency | .districtClerkRegistry | .countyClerkRegistry
  | .bondReserve => true
  | _ => false

def total (hs : List Holding) : Nat := (hs.map (·.amount)).sum

/-- Dollar-weighted maturity sum, cent-days. -/
def weighted (hs : List Holding) : Nat := (hs.map fun h => h.amount * h.days).sum

/-- Three years, in days. Choice: 3 × 365. -/
def threeYears : Nat := 3 * 365

/-- § 5.06: "the weighted average maturity of the overall portfolio shall not
exceed three years" (no exclusions). Compared without division. -/
def s506_wamOk (hs : List Holding) : Bool := weighted hs ≤ threeYears * total hs

/-- § 5.07 Maturity: of the non-excluded part, "No more than 50% ... may be
invested beyond three years, and the average maturity ... shall not exceed
three years". -/
def s507_maturityOk (hs : List Holding) : Bool :=
  let core := hs.filter (fun h => !maturityExcluded h.fund)
  2 * total (core.filter (·.days > threeYears)) ≤ total core
    && weighted core ≤ threeYears * total core

/-- § 5.07 Default Risk: "no more than 25% of the overall portfolio may be
invested in time deposits, including certificates of deposit, of a single
issuer". -/
def s507_issuerOk (hs : List Holding) (issuer : Nat) : Bool :=
  4 * total (hs.filter (·.timeDepositIssuer == some issuer)) ≤ total hs

/-- § 5.07 Marketability: "At least 15% of the portfolio, excluding" the listed
holdings, is overnight or marketable within a day. -/
def s507_marketabilityOk (hs : List Holding) : Bool :=
  let base := hs.filter (!·.marketabilityExcluded)
  15 * total base ≤ 100 * total (base.filter (·.liquid))

/-! ### § 5.08 Risk tolerance -/

/-- Exhibit B (effective April 1, 2024), approved banks and broker/dealers,
with the ownership designation printed. -/
def exhibitBDealers : List (String × String) :=
  [("Academy Securities", "Disabled Veteran-Owned"), ("BNY Mellon Capital Markets, LLC", ""),
   ("Cabrera Capital Markets, Inc.", "Minority-Owned"), ("Cadence Bank", ""),
   ("Cantor Fitzgerald & Co.", ""), ("CastleOak Securities", "Minority-Owned"),
   ("Daiwa Capital Markets", ""), ("FHN Financial Capital Markets", ""),
   ("Great Pacific Securities", "Minority-Owned"), ("Hilltop Securities, Inc.", ""),
   ("JPMorgan Chase Bank, N.A.", ""), ("Jefferies, LLC", ""),
   ("Loop Capital Markets", "Minority-Owned"), ("Mischler Financial Group", "Disabled Veteran-Owned"),
   ("Multi Bank Securities", "Disabled Veteran-Owned"), ("Oppenheimer & Co., Inc.", ""),
   ("RBC Capital Markets", ""), ("Raymond James & Assoc.", ""),
   ("Robert W. Baird & Co., Inc. (BAIRD)", ""),
   ("Siebert Williams Shank & Co., LLC", "Minority & Women-Owned"),
   ("Stifel Nicolaus & Co., Inc.", ""), ("Unity National Bank", "Minority-Owned"),
   ("Wells Fargo Securities, LLC", "")]

/-- Exhibit B: money market mutual funds and investment pools. -/
def exhibitBFunds : List String :=
  ["Fidelity Investments", "Invesco Aim Funds", "Dreyfus", "J.P. Morgan Funds"]
def exhibitBPools : List String :=
  ["TexPool/TexPool Prime", "TexSTAR/LOGIC", "First Public/Lone Star", "Texas CLASS"]

/-- § 5.08: "All investment transactions will be conducted with approved banks,
broker/dealers, money market funds, and investment pools as listed in Exhibit B". -/
def counterpartyApproved (name : String) : Bool :=
  (exhibitBDealers.map (·.1)).contains name || exhibitBFunds.contains name
    || exhibitBPools.contains name

/-- § 5.08: a trade not competitively bid "must be explained in writing and
approved by" the OMB Executive Director, Deputy Executive Director or
Investment Director "before the trade is accepted"; municipal purchases are
excepted. -/
def tradeMayProceed (competitive municipal explainedAndApproved : Bool) : Bool :=
  competitive || municipal || explainedAndApproved

/-- § 5.08: the dealer list is approved "at least annually" and dealers
evaluated "at least biennially": maximum months between. -/
def dealerListMonths : Nat := 12
def dealerEvaluationMonths : Nat := 24

/-- § 5.08: the six evaluation criteria. -/
def evaluationCriteria : Nat := 6

/-- § 5.08 ("All transactions will be settled on Delivery vs. Payment basis")
and § 4.05: no exception. -/
def dvpRequired_508 (_k : Kind) : Bool := true

/-- § 5.09: "All security transactions, except investment pool and money
market fund transactions, shall be conducted on a Delivery vs. Payment basis." -/
def dvpRequired_509 : Kind → Bool
  | .localPool | .moneyMarketFund => false
  | _ => true

/-- § 5.09: a third-party custodian "shall be required to issue monthly
statements". -/
def custodianStatementsPerYear : Nat := 12

/-! ### § 5.10 Securing deposits -/

/-- § 5.10(1): FDIC insurance "up to a maximum of $250,000 (including accrued
interest) for each account" of each of three kinds. -/
def fdicLimit : Nat := 250_000_00

/-- § 5.10(1): the uninsured part of a deposit (principal plus accrued
interest), which must be covered by Collateral at fair market value. -/
def uninsured (deposit : Nat) : Nat := deposit - fdicLimit

def depositSecured (deposit collateralMarketValue : Nat) : Bool :=
  uninsured deposit ≤ collateralMarketValue

/-- § 5.10(1): a pledge agreement must be (1) in writing, (2) approved by the
depository's board or loan committee and minuted, (3) kept in its official
records, and the minutes given to the Investment Officer "prior to the deposit
of any County funds requiring the pledge". -/
def pledgeValid (writing boardApproved officialRecords minutesDeliveredBefore : Bool) : Bool :=
  writing && boardApproved && officialRecords && minutesDeliveredBefore

/-- § 5.10(2): Collateral "pledged only to the County". -/
def collateralExclusive (pledgedToOthers : Bool) : Bool := !pledgedToOthers

/-- § 5.10(3)–(4): what may secure the uninsured part: CDs by securities
allowed under the Investment Act and depository contract; demand and savings
deposits by securities allowed under the Collateral Act. -/
inductive DepositKind where
  | certificate | demandOrSavings
  deriving DecidableEq, Repr

def securityAllowed (d : DepositKind) (underInvestmentActAndContract underCollateralAct : Bool) : Bool :=
  match d with
  | .certificate => underInvestmentActAndContract
  | .demandOrSavings => underCollateralAct

/-! ### §§ 5.11–5.12 -/

/-- § 5.11: reviewed and approved "at least annually or when amended": months
since last approval allowed. -/
def reviewDue (monthsSinceApproval : Nat) (amended : Bool) : Bool :=
  amended || 12 ≤ monthsSinceApproval

/-- § 5.12: the Investment Officer (chair), "a representative of each member of
Commissioners Court", and a representative of the financial advisor. -/
def financeCommitteeSize : Nat := 1 + courtMembers + 1

/-- § 5.12: "will seek to meet at least once after the completion of each
fiscal quarter". -/
def financeCommitteeMeetingsPerYear : Nat := 4

/-! ### §§ 6.01–6.09 Strategies by fund -/

/-- Article VI: the approaches allowed for each fund. `[]` where Article VI is
silent (Mobility & Infrastructure). Special revenue: Matching for funds outside
the pool (§ 6.04); Flood Control's operating fund is a separate pool, also
Matching under § 6.04. Proprietary: Matching and Laddered for operations,
Barbell for claim reserves, all three for the Toll Road (§ 6.05). -/
def strategies : Fund → List Approach
  | .debtService => [.matching]
  | .generalPool => [.matching, .laddered]
  | .construction => [.matching, .barbell, .laddered]
  | .specialRevenue | .floodControl => [.matching]
  | .proprietaryEnterprise => [.matching, .laddered, .barbell]
  | .publicImprovementContingency => [.matching, .barbell, .laddered]
  | .districtClerkRegistry | .countyClerkRegistry => [.laddered]
  | .bondReserve => [.matching, .barbell, .laddered]
  | .mobilityInfrastructure => []

/-- § 6.02: "The amount set aside for contingency funds is not invested in the
County's pooled investments"; § 6.04: asset forfeiture funds are "invested
separately". -/
def pooled (contingency forfeiture : Bool) : Bool := !contingency && !forfeiture

/-- § 6.04 grant funds, two readings: State or Local grant funds "are not
invested"; "All County grant funds are invested in the general concentration
pool". If "County grant funds" includes State or Local grants received by the
County, the two sentences conflict. -/
def grantInvested_firstSentence (stateOrLocal : Bool) : Bool := !stateOrLocal
def grantInvested_secondSentence (_stateOrLocal : Bool) : Bool := true

/-! ### § 7.01 Socially responsible investing; § 7.02 -/

/-- § 7.01: the County "will seek to invest, to the extent that a reasonable
spread can be earned over comparable maturity Treasuries" (the reasonable
spread is a parameter, basis points) in Fannie Mae, Freddie Mac, FHLB and Farm
Credit obligations. -/
def sriPreferred (spreadBp reasonableBp : Nat) : Bool := reasonableBp ≤ spreadBp

/-- § 7.01: municipal bonds to consider: low-income or affordable housing, an
FFIEC underserved or distressed county, or a school district "with 50% or more
of students eligible for free or reduced lunch". Still subject to § 5.03's
rating floor ("at times such bonds may not meet credit ratings"). -/
def sriMunicipal (housing distressedCounty : Bool) (eligibleStudents students : Nat) : Bool :=
  housing || distressedCounty || (0 < students && students ≤ 2 * eligibleStudents)

def sriMayBuy (i : Investment) (sri : Bool) : Bool := sri && authorized i

/-- § 7.02: "This Policy supersedes any prior policies": of two policies, the
later governs. -/
def governing (priorAdopted thisAdopted : Nat) : Nat := max priorAdopted thisAdopted

/-! ## 3. Statements and proofs -/

def countyCites : List (Nat × String) :=
  [(16, "Section_2.01_Scope"), (16, "Section_3.01_Definitions"),
   (16, "Section_4.01_Investment_Officer"), (16, "Section_4.02_Training"),
   (16, "Section_4.03_Disclosure_Of_Relationships_With_Persons_Selling_Investments_To_The_County"),
   (16, "Section_4.04_Reporting_By_The_Investment_Officer"),
   (16, "Section_4.05_Selection_Of_Bank_And_Securities_Dealers"),
   (16, "Section_4.06_Certifications_From_Approved_Broker/Dealers"),
   (16, "Section_5.01_General_Objectives"), (16, "Section_5.02_Monitoring_And_Pricing_The_Portfolio"),
   (16, "Section_5.03_Authorized_Investment_Instruments"),
   (16, "Section_5.04_Unauthorized_Investment_Instruments"), (16, "Section_5.05_Internal_Controls"),
   (16, "Section_5.06_Maturity"), (16, "Section_5.07_Diversification"),
   (16, "Section_5.08_Risk_Tolerance"), (16, "Section_5.09_Safekeeping_And_Custody"),
   (16, "Section_5.10_Policy_Of_Securing_Deposits_Of_County_Funds_-_Applicable_To_All_Deposited_County_Funds"),
   (16, "Section_5.11_Investment_Policy_Review"), (16, "Section_5.12_Finance_Committee"),
   (16, "Section_6.01_Debt_Service_Funds"), (16, "Section_6.02_General_Concentration_Pool"),
   (16, "Section_6.03_Capital_Project_Funds/Construction_Funds"),
   (16, "Section_6.04_Special_Revenue_And_Flood_Control_Funds"),
   (16, "Section_6.05_Proprietary_And_Enterprise_Funds"),
   (16, "Section_6.06_Public_Improvement_Contingency_Funds"),
   (16, "Section_6.07_District_Clerk_Registry_Fund"), (16, "Section_6.08_County_Clerk_Registry_Fund"),
   (16, "Section_6.09_Bond_Reserve_Funds"), (16, "Section_7.01_Socially_Responsible_Investing"),
   (16, "Section_7.02_Superseding_Clause"),
   (16, "Exhibit_\"A\"_Authorized_Designees_Of_Harris_County_To_Purchase_Investments"),
   (16, "Exhibit_\"B\"_List_Of_Approved_Banks,_Broker/Dealers,_Money_Market_Funds,_And_Investment_Pools_For_Investment_Of_The_County_Funds")]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.LG, "116.112"), (.GV, "2256.005"), (.GV, "2256.008"), (.GV, "2256.009"), (.GV, "2256.010"),
   (.GV, "2256.016"), (.GV, "2256.021"), (.GV, "2256.025"), (.GV, "2257.022"), (.GV, "2257.041"),
   (.GV, "573.002")]

#guard citesExist cites

-- § 5.10 cites "Government Code, Section 2257.2", which is not in the corpus.
#guard !citesExist [(.GV, "2257.2")]

/-- No prohibited kind is ever authorized, whatever its other facts. -/
theorem prohibited_never_authorized (i : Investment) (h : prohibited i.kind = true) :
    authorized i = false := by simp [authorized, h]

/-- § 5.04: a rated kind that loses its rating stops being authorized and must
be liquidated. -/
theorem downgrade_disqualifies (i : Investment)
    (hk : i.kind = .municipal ∨ i.kind = .commercialPaper ∨ i.kind = .localPool
      ∨ i.kind = .moneyMarketFund ∨ i.kind = .texasObligation)
    (h : i.ratedAsRequired = false) : authorized i = false ∧ mustLiquidate i = true := by
  rcases hk with hk | hk | hk | hk | hk <;>
    simp [authorized, meetsKindRules, prohibited, mustLiquidate, hk, h]

/-- Commercial paper of 271 days is never authorized. -/
theorem cp_270 (i : Investment) (hk : i.kind = .commercialPaper) (h : 270 < i.maturityDays) :
    authorized i = false := by
  simp [authorized, meetsKindRules, prohibited, hk]; intro; omega

/-- A plain repo longer than 90 days is not authorized; a flex repo may be. -/
theorem repo_90 :
    authorized { kind := .repo, maturityDays := 91 } = false
    ∧ authorized { kind := .flexRepo, maturityDays := 400 } = true := by decide

/-- More than 10 % of a pool's assets is never authorized. -/
theorem pool_ten_percent (i : Investment) (hk : i.kind = .localPool) (h : i.fundAssets < 10 * i.holding) :
    authorized i = false := by
  simp [authorized, meetsKindRules, prohibited, hk]; intros; omega

/-- **WAM rules differ.** All in a 4-year construction fund: § 5.07 (which
excludes construction funds) is met, § 5.06 is broken. -/
theorem wam_rules_differ :
    let hs := [{ fund := .construction, amount := 100, days := 4 * 365 : Holding }]
    s507_maturityOk hs = true ∧ s506_wamOk hs = false := by decide

/-- **DVP rules differ** for pools and money market funds. -/
theorem dvp_rules_differ :
    dvpRequired_508 .localPool = true ∧ dvpRequired_509 .localPool = false
    ∧ dvpRequired_508 .moneyMarketFund = true ∧ dvpRequired_509 .moneyMarketFund = false := by
  decide

/-- The two DVP rules agree on every other kind. -/
theorem dvp_agree_elsewhere (k : Kind) (h1 : k ≠ .localPool) (h2 : k ≠ .moneyMarketFund) :
    dvpRequired_508 k = dvpRequired_509 k := by
  cases k <;> simp_all [dvpRequired_508, dvpRequired_509]

/-- A portfolio all in one bank's CDs breaks the 25 % issuer cap and, being
illiquid, the 15 % marketability floor. -/
theorem single_bank_cds_fail :
    let hs := [{ fund := .generalPool, amount := 1_000, days := 180, timeDepositIssuer := some 7 : Holding }]
    s507_issuerOk hs 7 = false ∧ s507_marketabilityOk hs = false := by decide

/-- Debt service, the general pool and mobility funds may go to five years, but
§ 5.07 keeps at most half of them beyond three. -/
theorem five_year_cap (y : Nat) (h : maturityOk .generalPool y 0 = true) : y ≤ 5 := by
  simpa [maturityOk, maxMaturityYears] using h

/-- Bond reserves may run to the bond's final maturity and no further. -/
theorem bond_reserve_to_bond (y b : Nat) : maturityOk .bondReserve y b = decide (y ≤ b) := rfl

/-- Registry funds have the longest fixed cap, seven years. -/
theorem registry_longest (f : Fund) (m : Nat) (h : maxMaturityYears f = some m) : m ≤ 7 := by
  cases f <;> simp [maxMaturityYears] at h <;> omega

/-- Mobility & Infrastructure has a § 5.06 cap but no Article VI strategy. -/
theorem mobility_has_no_strategy :
    maxMaturityYears .mobilityInfrastructure = some 5 ∧ strategies .mobilityInfrastructure = [] := by
  decide

/-- Every other fund has at least one strategy, and the registries only Laddered. -/
theorem strategies_named (f : Fund) (h : f ≠ .mobilityInfrastructure) : strategies f ≠ [] := by
  cases f <;> simp_all [strategies]

/-- § 6.04: the two grant sentences disagree on State or Local grants. -/
theorem grant_readings :
    grantInvested_firstSentence true ≠ grantInvested_secondSentence true := by decide

/-- Safety outranks every other objective; yield is last. -/
theorem safety_first (o : Objective) : objectiveRank .safety ≤ objectiveRank o ∧
    objectiveRank o ≤ objectiveRank .yield := by cases o <;> decide

/-- The Finance Committee has seven members. -/
theorem finance_committee_size : financeCommitteeSize = 7 := by decide

/-- Exhibit B lists 23 dealers, 9 with a minority, women, veteran or disabled
designation; 4 funds and 4 pools. -/
theorem exhibitB_counts :
    exhibitBDealers.length = 23 ∧ (exhibitBDealers.filter (·.2 != "")).length = 9
    ∧ exhibitBFunds.length = 4 ∧ exhibitBPools.length = 4 := by decide

/-- Only Exhibit A officers may purchase; the OMB Executive Director, though he
approves exceptions (§§ 4.03, 5.08), is not among them. -/
theorem exhibitA_purchasers : mayPurchase .investmentDirector = true
    ∧ mayPurchase .execDirectorOMB = false := by decide

/-- § 4.01: the Investment Director acts only while the Officer is unable and
no successor is appointed. -/
theorem fallback (able new : Bool) :
    actingInvestmentOfficer able new = .investmentDirector ↔ able = false ∧ new = false := by
  cases able <;> cases new <;> decide

/-- § 4.03: a first cousin (fourth degree) need not be disclosed; a sibling
(second degree) must. -/
theorem disclosure_degree : disclosureRequired false (some 4) = false
    ∧ disclosureRequired false (some 2) = true := by decide

/-- § 5.10: a $1 million deposit needs $750,000 of Collateral; $250,000 or less
needs none. -/
theorem collateral_needed : uninsured 1_000_000_00 = 750_000_00 ∧
    ∀ d, d ≤ fdicLimit → depositSecured d 0 = true := by
  refine ⟨by decide, fun d h => ?_⟩
  simp [depositSecured, uninsured]; omega

/-- § 5.01: a yield below the comparable Treasury is not a fair market yield. -/
theorem below_treasury (y t : Nat) (h : y < t) : fairMarketYield y t = false := by
  simp [fairMarketYield]; omega

/-- § 7.01 never widens § 5.03: an unauthorized bond stays unauthorized. -/
theorem sri_within_policy (i : Investment) (s : Bool) (h : authorized i = false) :
    sriMayBuy i s = false := by simp [sriMayBuy, h]

example : sriMunicipal false false 50 100 = true ∧ sriMunicipal false false 49 100 = false := by
  decide

example : governing 20210330 20240423 = 20240423 := by decide

example : reportComplies 45 ⟨true, true, true, true, true, true, true, true, true, 30⟩ = true := by
  decide

example : counterpartyApproved "Texas CLASS" = true ∧ counterpartyApproved "Acme" = false := by
  decide

end TxLaw.Harris.Rules.InvestmentPolicy
