import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41, Subchapter 41A: the Harris County Road Law, §§ 28–33

The second half of the Harris County Road Law as compiled in the county code
(§§ 1–24 are in `TxLaw.Harris.Rules.RoadsCountyRoadLaw`): road bonds and the
Auditor's countersignature (§§ 28, 28-A), the definition of "Road" (§ 29),
sinking funds (§§ 30, 30-A), trains blocking crossings (§ 31), officers'
liability for unbid purchases (§ 31-A), tunnel agreements (§ 31-B), the Road
Log and plat signatures (§ 31-C), building lines and eminent domain (§ 31-D),
sale of road property (§ 31-E), conflicts of interest (§ 32) and the effect of
other laws (§ 33). Written from the text in `data/derived/harris/text.jsonl`,
in three passes as in `TxLaw.Rules.Theft`.

Money is in cents, widths in feet, periods in days, calendar dates as
`yyyymmdd` numbers, and rates in basis points (2 percent is `200`).

Findings stated as theorems rather than settled silently:
* § 31-C bars carrying a road on the Road Log on a right-of-way under 20 or
  over 600 feet "unless the right-of-way was laid out or established on or
  after January 1, 1963": read as written, every newer road is free of both
  limits, so a 10-foot right-of-way laid out in 1970 may be carried
  (`post_1963_any_width`), while a 1950 road may not.
* § 31-C allows a right-of-way of up to 600 feet; § 22 lets the Court lay out
  roads only up to 120 feet (`widths_disagree`, with § 22's cap restated
  here as a constant).
* § 30's first clause lets the Court invest idle sinking funds in county or
  district bonds with no word on maturity; its proviso then grants the same
  right "regardless of the maturities" only where the interest suffices to
  retire the bonds. On the literal reading the proviso adds nothing
  (`sec30_proviso_adds_nothing_literally`); `investmentAllowed` follows the
  narrower reading, and the two differ (`sec30_readings_differ`).
* § 31-E's auction notice must run "at least twenty (20) days before the day
  of sale" and "once a week for three consecutive weeks preceding such sale";
  three weekly notices can start as late as 15 days before the sale, so the
  20-day rule is the binding one (`three_weeks_alone_can_fall_short`).
* § 31-D fixes the address for notices as "1001 Preston, 9th Floor"; that is
  data, kept as a constant (`noticeAddress`).
* § 31's "county road" (public use, maintained at county expense in whole or
  part) is narrower than § 29's "Road", which takes in every road bed, ditch
  and bridge in the county inside or outside cities (`county_road_narrower`).

Not modelled: the general laws on bonds, budgets and eminent domain that
§§ 28, 31-D and 33 refer to; the content of the Court's base-and-surface
minima under § 31-C (a parameter); contempt and malfeasance procedure.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.RoadsCountyRoadLaw2

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- A proposed use of road bond proceeds, § 28. -/
structure BondFundUse where
  /-- The use is the specific purpose the bonds were voted for. -/
  votedPurpose : Bool
  /-- The improvements for which the bonds were voted are finally complete. -/
  improvementsComplete : Bool
  /-- Amount sought for another purpose, cents. -/
  amount : Nat
  /-- What remains in the fund after completion, cents. -/
  surplus : Nat
  deriving DecidableEq, Repr

/-- A county warrant, § 28-A. -/
structure Warrant where
  authorizedByCourt : Bool
  issuedByClerk : Bool
  countersignedByAuditor : Bool
  /-- The claim it pays was legally contracted. -/
  legallyContracted : Bool
  deriving DecidableEq, Repr

/-- What a sinking fund may be invested in, § 30. -/
inductive Investment where
  | countyBonds | districtBonds | other
  deriving DecidableEq, Repr

/-- A proposed § 30 investment. Dates are `yyyymmdd`. -/
structure SinkingInvestment where
  kind : Investment
  /-- The funds are "not otherwise required". -/
  notOtherwiseRequired : Bool
  /-- Maturity of the bonds bought. -/
  boughtMaturity : Nat
  /-- Maturity of the bonds the sinking fund serves. -/
  servedMaturity : Nat
  /-- The interest, deposited in the sinking fund, will retire the served bonds
  on or before maturity. -/
  interestSufficient : Bool
  deriving DecidableEq, Repr

/-- A § 30-A use of a sinking fund to take up anticipation warrants. -/
structure WarrantTakeUp where
  /-- Maturity of the bonds for which the sinking fund was created (`yyyymmdd`). -/
  bondMaturity : Nat
  /-- Maturity of the substitution warrants (`yyyymmdd`). -/
  substitutionMaturity : Nat
  /-- At the creation of the warrant debt, a tax was provided for the interest. -/
  interestTaxAtCreation : Bool
  /-- The sinking fund provided at creation, in basis points. -/
  sinkingFundRateAtCreation : Nat
  /-- At take-up, a tax sufficient to pay the warrants by maturity is provided. -/
  sufficientTaxAtTakeUp : Bool
  deriving DecidableEq, Repr

/-- A tunnel agreement, § 31-B. -/
structure TunnelAgreement where
  /-- With the United States, Texas, or an officer, board or agency of either. -/
  withFederalOrState : Bool
  approvedByAuditor : Bool
  /-- The Auditor certifies funds are or will be available. -/
  auditorCertifiesFunds : Bool
  inWriting : Bool
  /-- One executed copy filed with the Auditor as a public record. -/
  filedWithAuditor : Bool
  deriving DecidableEq, Repr

/-- A plat presented for filing, § 31-C. -/
structure Plat where
  /-- Lands outside incorporated cities. -/
  outsideCities : Bool
  /-- Signed by the County Engineer. -/
  engineerSigned : Bool
  /-- Right-of-way width meets the Court's Road Log system. -/
  rowMeetsSystem : Bool
  /-- Base and surface width, feet. -/
  baseSurfaceWidth : Nat
  /-- Base and surface meet the minimums the Court prescribed by order (a
  separate order; a flag here). -/
  meetsCourtMinimums : Bool
  /-- County and Flood Control District drainage requirements met. -/
  drainageMet : Bool
  deriving DecidableEq, Repr

/-- The § 31-E buyers, in order of priority. -/
inductive Buyer where
  | abutting | originalGrantor | publicAuction
  deriving DecidableEq, Repr

/-- Priority rank, lower first. -/
def Buyer.rank : Buyer → Nat
  | .abutting => 0 | .originalGrantor => 1 | .publicAuction => 2

/-! ## 2. The text, clause by clause -/

/-! ### §§ 28, 28-A: bonds, warrants, the Auditor -/

/-- § 28: bond money voted for a specific purpose may not be used for any other
"unless there shall remain a surplus after the final completion"; then only
the surplus. -/
def bondFundUseLawful (u : BondFundUse) : Bool :=
  u.votedPurpose || (u.improvementsComplete && u.amount ≤ u.surplus)

/-- § 28: the Auditor "shall not countersign warrants ... except in accordance
with this Section". -/
def auditorMayCountersignBondWarrant (u : BondFundUse) : Bool := bondFundUseLawful u

/-- § 28-A: "No funds of the County shall be expended except by warrant duly
authorized by the Commissioners Court, issued by the County Clerk, and
countersigned by the County Auditor." -/
def warrantValid (w : Warrant) : Bool :=
  w.authorizedByCourt && w.issuedByClerk && w.countersignedByAuditor

/-- § 28-A: "The County Auditor shall countersign no warrant for the payment of
any claim which has not been legally contracted." -/
def auditorMayCountersign (w : Warrant) : Bool := w.legallyContracted

/-- § 28-A: where the Auditor cannot get proper reports or an accounting, he
"shall have authority to enforce an accounting". -/
def auditorMayEnforceAccounting (properReportReceived : Bool) : Bool := !properReportReceived

/-- § 28-A: the Court may make allowance for special services only after due
hearing, where the services are not required by the General Laws and their
compensation is not prescribed. -/
def specialServicesAllowance (hearing requiredByGeneralLaws compensationPrescribed : Bool) : Bool :=
  hearing && !requiredByGeneralLaws && !compensationPrescribed

/-! ### § 29: "Road" -/

/-- What a thing is, for §§ 29 and 31. -/
structure RoadPart where
  /-- A road bed, ditch, drain, bridge, culvert or other part of a road. -/
  partOfRoad : Bool
  inHarrisCounty : Bool
  /-- Inside an incorporated city or town. -/
  insideCity : Bool
  usedByPublic : Bool
  /-- Maintained at the expense of Harris County, in whole or in part. -/
  countyMaintained : Bool
  deriving DecidableEq, Repr

/-- § 29: "Road" means, for Harris County, all road beds, ditches, drains,
bridges, culverts and every part of every road, "whether inside or outside of
any incorporated city or town". -/
def isRoad (r : RoadPart) : Bool := r.partOfRoad && r.inHarrisCounty

/-- § 31: "By county road is meant any road used by the public and maintained
at the expense of Harris County, in whole or in part." -/
def isCountyRoad (r : RoadPart) : Bool := isRoad r && r.usedByPublic && r.countyMaintained

/-! ### §§ 30, 30-A: sinking funds -/

/-- § 30, first clause read alone: idle sinking funds may go into county or
district bonds, with no word on maturity. -/
def investmentAllowedLiteral (i : SinkingInvestment) : Bool :=
  i.notOtherwiseRequired && i.kind != .other

/-- § 30, read with its proviso: bonds maturing after the served bonds may be
bought only where the interest will retire the served bonds on or before
maturity ("regardless of the maturities ... where the interest ... shall be
sufficient"). This is the reading this file uses. -/
def investmentAllowed (i : SinkingInvestment) : Bool :=
  investmentAllowedLiteral i &&
    (i.boughtMaturity ≤ i.servedMaturity || i.interestSufficient)

/-- § 30-A: "at least two percent, as a sinking fund", in basis points. -/
def minSinkingRate : Nat := 200

/-- § 30-A: a sinking fund may take up anticipation warrants only if the
substitution warrants mature no later than the bonds, the debt was created
with a tax for interest and a sinking fund of at least 2 percent (Tex. Const.
art. XI, § 7), and a sufficient tax is provided at take-up. -/
def takeUpAllowed (t : WarrantTakeUp) : Bool :=
  t.substitutionMaturity ≤ t.bondMaturity && t.interestTaxAtCreation &&
    minSinkingRate ≤ t.sinkingFundRateAtCreation && t.sufficientTaxAtTakeUp

/-! ### § 31: trains on crossings -/

/-- § 31: the longest a train may stand on a public crossing of a county road,
minutes. -/
def maxBlockMinutes : Nat := 10

/-- § 31: unlawful to let a train be or remain on the crossing "for a longer
period of time than ten minutes". -/
def blockingUnlawful (r : RoadPart) (minutes : Nat) : Bool :=
  isCountyRoad r && maxBlockMinutes < minutes

/-- § 31: fine "not less than five ($5.00) dollars, nor more than one hundred
dollars ($100.00)", cents. -/
def trainFineMin : Nat := 5_00
def trainFineMax : Nat := 100_00

/-- § 31: is the fine within the range? -/
def trainFineOK (f : Nat) : Bool := trainFineMin ≤ f && f ≤ trainFineMax

/-! ### § 31-A: unbid purchases -/

/-- A suit over a road purchase, § 31-A. Money in cents. -/
structure UnbidSuit where
  /-- The officer, deputy or employee failed to follow the bidding and
  contracting laws. -/
  noncompliant : Bool
  /-- Recovery against the County in quantum meruit or quantum valebat because
  the purchase was void for noncompliance. -/
  quantumRecovery : Bool
  countyFeesAndCosts : Nat
  claimantFees : Nat
  deriving DecidableEq, Repr

/-- § 31-A: the County may implead the noncompliant officer, deputy or employee. -/
def mayImplead (s : UnbidSuit) : Bool := s.noncompliant

/-- § 31-A: what the officer and the sureties on the official bond owe, jointly
and severally: the County's attorney's fees, costs and expenses, plus the
claimant's reasonable fees if pleaded and proved. Nothing if there was no
quantum recovery. -/
def officerLiability (s : UnbidSuit) (claimantPleadsFees : Bool) : Nat :=
  if s.noncompliant && s.quantumRecovery then
    s.countyFeesAndCosts + (if claimantPleadsFees then s.claimantFees else 0)
  else 0

/-- § 31-A: "nothing herein contained shall be construed as in anywise
enlarging the liability of the County": the County owes only the quantum
recovery. -/
def countyLiability (quantumAmount : Nat) : Nat := quantumAmount

/-! ### § 31-B: tunnels -/

/-- § 31-B: an agreement binds the County only if approved and certified by the
Auditor, in writing and filed with him; "No condition or requirement ... not so
reduced to writing and not so filed shall be binding upon the County". -/
def tunnelAgreementBinding (a : TunnelAgreement) : Bool :=
  a.withFederalOrState && a.approvedByAuditor && a.auditorCertifiesFunds &&
    a.inWriting && a.filedWithAuditor

/-- § 31-B: "Such agreement may be canceled only by mutual agreement of the
parties"; and pledged money is not diverted while it lasts. -/
def mayCancelTunnelAgreement (countyAgrees otherPartyAgrees : Bool) : Bool :=
  countyAgrees && otherPartyAgrees

/-- § 31-B: may pledged money go to another purpose? -/
def mayDivertPledged (agreementContinuing : Bool) : Bool := !agreementContinuing

/-! ### § 31-C: Road Log and plats -/

/-- § 31-C: the narrowest and widest right-of-way for the Road Log, feet. -/
def minLogRow : Nat := 20
def maxLogRow : Nat := 600

/-- § 31-C: the cut-off date, January 1, 1963. -/
def logCutoff : Nat := 19630101

/-- § 31-C: "no road shall be carried on the Road Log or maintained by the
County on a right-of-way less than twenty (20) feet nor more than 600 feet in
width unless the right-of-way was laid out or established on or after January
1, 1963". -/
def mayCarryOnLog (rowWidth established : Nat) : Bool :=
  logCutoff ≤ established || (minLogRow ≤ rowWidth && rowWidth ≤ maxLogRow)

/-- § 31-C: "no expenditures shall be made by the Commissioners Court upon any
road not carried on the Road Log". -/
def mayExpendOn (onRoadLog : Bool) : Bool := onRoadLog

/-- § 31-C: the base and surface must be at least 20 feet wide. -/
def minBaseSurface : Nat := 20

/-- § 31-C: the County Clerk may file a plat of land outside cities only when it
bears the County Engineer's signature that the roads meet the right-of-way
system, have a base and surface of at least 20 feet meeting the Court's
minimums, and that drainage requirements are met. -/
def clerkMayFilePlat (p : Plat) : Bool :=
  !p.outsideCities ||
    (p.engineerSigned && p.rowMeetsSystem && minBaseSurface ≤ p.baseSurfaceWidth &&
      p.meetsCourtMinimums && p.drainageMet)

/-- § 22's cap, restated for the comparison with § 31-C (feet). -/
def sec22MaxWidth : Nat := 120

/-! ### § 31-D: building lines -/

/-- § 31-D: published notice of the hearing at least 15 days before it. -/
def hearingNoticeDays : Nat := 15

/-- § 31-D: is the published notice early enough? `daysBefore` is the
publication's distance from the hearing. -/
def hearingNoticeOK (daysBefore : Nat) : Bool := hearingNoticeDays ≤ daysBefore

/-- § 31-D: the steps before building lines are adopted. -/
structure BuildingLineAdoption where
  noticePublishedDaysBefore : Nat
  /-- Newspaper of general circulation in Harris County. -/
  generalCirculation : Bool
  hearingHeld : Bool
  allHeard : Bool
  /-- The Court finds the lines are for the general welfare. -/
  generalWelfareFinding : Bool
  /-- The resolution describes the area by field notes, map, or both. -/
  exactDescription : Bool
  /-- A certified copy filed with the County Clerk. -/
  filedWithClerk : Bool
  deriving DecidableEq, Repr

/-- § 31-D, second and third paragraphs: lines take effect, and "all persons
shall be charged with notice", once all steps are done. Registered-mail notice
to owners is "solely at the discretion" of the Court and is not a condition. -/
def linesEffective (a : BuildingLineAdoption) : Bool :=
  hearingNoticeOK a.noticePublishedDaysBefore && a.generalCirculation && a.hearingHeld &&
    a.allHeard && a.generalWelfareFinding && a.exactDescription && a.filedWithClerk

/-- § 31-D: within effective lines outside cities, no building may be erected,
reconstructed or substantially repaired. -/
def buildingProhibited (linesInEffect outsideCities withinLines : Bool) : Bool :=
  linesInEffect && outsideCities && withinLines

/-- § 31-D: days after notice to the Court within which eminent domain must be
instituted. -/
def eminentDomainDays : Nat := 90

/-- § 31-D: the address notices go to. -/
def noticeAddress : String := "1001 Preston, 9th Floor, Houston, Texas, 77002"

/-- § 31-D: if eminent domain is not instituted within 90 days after the mailed
notice, the building lines "shall not affect damages" in later proceedings. -/
def linesAffectDamages (daysFromNoticeToSuit : Nat) : Bool :=
  daysFromNoticeToSuit ≤ eminentDomainDays

/-! ### § 31-E: sale of road property -/

/-- § 31-E: sale to `b` is in priority if no higher-priority buyer is willing.
"Shall be sold with the following priorities" is read as an order of offer. -/
def saleInPriority (b : Buyer) (willing : Buyer → Bool) : Bool :=
  [Buyer.abutting, .originalGrantor, .publicAuction].all fun c =>
    !(c.rank < b.rank && willing c)

/-- § 31-E: auction notice. -/
structure AuctionNotice where
  /-- Days before the sale of the first publication. -/
  firstDaysBefore : Nat
  /-- Weekly publications in consecutive weeks preceding the sale. -/
  weeklyPublications : Nat
  generalCirculation : Bool
  deriving DecidableEq, Repr

/-- § 31-E: "at least twenty (20) days before the day of sale", published "once
a week for three consecutive weeks preceding such sale". -/
def auctionNoticeOK (n : AuctionNotice) : Bool :=
  20 ≤ n.firstDaysBefore && n.weeklyPublications == 3 && n.generalCirculation

/-- § 31-E: three weekly notices, the last the day before the sale, start
`1 + 14` days out. -/
def threeWeeklyEarliestStart : Nat := 1 + 2 * 7

/-- § 31-E: the sale or exchange requires the Court's finding that the property
is no longer needed and its determination of market value (for an exchange,
of both properties). -/
def mayDispose (noLongerNeeded valueDetermined receivedValueDetermined isExchange : Bool) : Bool :=
  noLongerNeeded && valueDetermined && (!isExchange || receivedValueDetermined)

/-- Where sale money goes. -/
inductive Deposit where
  | roadAndBridgeFund | generalFund | other
  deriving DecidableEq, Repr

/-- § 31-E: "All monies derived from sales ... shall be deposited to the credit
of the Road and Bridge Fund". -/
def saleProceedsTo : Deposit := .roadAndBridgeFund

/-- § 31-E: where the County holds only an easement no longer needed, it may
quitclaim to the owner of the fee (and only to him). -/
def mayQuitclaim (onlyEasement noLongerNeeded toFeeOwner : Bool) : Bool :=
  onlyEasement && noLongerNeeded && toFeeOwner

/-- § 31-E: a sale stays subject to an existing utility or common carrier's use. -/
def utilityUseSurvives (usedByUtilityWithEminentDomain : Bool) : Bool := usedByUtilityWithEminentDomain

/-! ### § 32: conflicts of interest -/

/-- § 32: an interest a commissioner or county officer may have in county
business. -/
inductive Interest where
  | ownSalaryFeeOrPerDiem | roadContract | supplyPurchaseOrSale | otherCountyBusiness
  deriving DecidableEq, Repr

/-- § 32: unlawful to be financially interested, directly or indirectly, "excepting
only his own salary, fee, or per diem". -/
def interestUnlawful : Interest → Bool
  | .ownSalaryFeeOrPerDiem => false
  | _ => true

/-- § 32: fine $500 to $1,000 (cents), jail up to one year (days), or both. -/
def conflictFineMin : Nat := 500_00
def conflictFineMax : Nat := 1_000_00
def conflictJailMaxDays : Nat := 365

/-- § 32: a sentence for a willful violation. -/
structure ConflictSentence where
  fine : Option Nat
  jailDays : Option Nat
  removed : Bool
  deriving DecidableEq, Repr

/-- § 32: fine, jail or both, within limits; and "shall be forthwith removed
from office". -/
def conflictSentenceOK (s : ConflictSentence) : Bool :=
  (s.fine.isSome || s.jailDays.isSome) &&
    (match s.fine with | some f => conflictFineMin ≤ f && f ≤ conflictFineMax | none => true) &&
    (match s.jailDays with | some d => d ≤ conflictJailMaxDays | none => true) &&
    s.removed

/-! ### § 33: effect of other laws -/

/-- Which law governs. -/
inductive Governs where
  | both | roadLaw
  deriving DecidableEq, Repr

/-- § 33: the Act is cumulative of the general laws; in a conflict, the Act and
rules under it control as to Harris County. -/
def governs (conflict : Bool) : Governs := if conflict then .roadLaw else .both

/-! ## 3. Statements and proofs -/

/-- § 28: before completion, only the voted purpose may be paid. -/
theorem no_diversion_before_completion (u : BondFundUse) (h1 : u.votedPurpose = false)
    (h2 : u.improvementsComplete = false) : bondFundUseLawful u = false := by
  simp [bondFundUseLawful, h1, h2]

/-- § 28: diversion after completion is capped by the surplus. -/
theorem diversion_capped (u : BondFundUse) (h1 : u.votedPurpose = false)
    (h : bondFundUseLawful u = true) : u.amount ≤ u.surplus := by
  simp only [bondFundUseLawful, h1, Bool.false_or, Bool.and_eq_true] at h
  exact of_decide_eq_true h.2

/-- § 28-A: a warrant missing any of the three signatures/steps is invalid. -/
theorem warrant_needs_all_three (w : Warrant) (h : warrantValid w = true) :
    w.authorizedByCourt = true ∧ w.issuedByClerk = true ∧ w.countersignedByAuditor = true := by
  simp [warrantValid] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-- § 31's "county road" is always a § 29 "Road", but not the reverse: a city
street maintained by the city is a Road and not a county road. -/
theorem county_road_narrower :
    (∀ r, isCountyRoad r = true → isRoad r = true) ∧
    ∃ r, isRoad r = true ∧ isCountyRoad r = false := by
  refine ⟨fun r h => ?_, ⟨⟨true, true, true, true, false⟩, by decide, by decide⟩⟩
  simp only [isCountyRoad, Bool.and_eq_true] at h
  exact h.1.1

/-- § 30: whenever the narrow reading allows an investment, so does the literal one. -/
theorem narrow_implies_literal (i : SinkingInvestment) (h : investmentAllowed i = true) :
    investmentAllowedLiteral i = true := by
  simp only [investmentAllowed, Bool.and_eq_true] at h
  exact h.1

/-- § 30: on the literal reading, maturities and interest never matter, so the
proviso grants nothing the first clause did not. -/
theorem sec30_proviso_adds_nothing_literally (i : SinkingInvestment) (m s : Nat) (b : Bool) :
    investmentAllowedLiteral { i with boughtMaturity := m, servedMaturity := s, interestSufficient := b }
      = investmentAllowedLiteral i := rfl

/-- § 30: the readings differ on a long bond with insufficient interest. -/
theorem sec30_readings_differ :
    let i : SinkingInvestment := { kind := .countyBonds, notOtherwiseRequired := true
                                   boughtMaturity := 20400101, servedMaturity := 20300101
                                   interestSufficient := false }
    investmentAllowedLiteral i = true ∧ investmentAllowed i = false := by decide

/-- § 30: funds that are otherwise required are never invested. -/
theorem required_funds_not_invested (i : SinkingInvestment) (h : i.notOtherwiseRequired = false) :
    investmentAllowed i = false := by
  simp [investmentAllowed, investmentAllowedLiteral, h]

/-- § 30-A: substitution warrants never outlast the bonds. -/
theorem substitution_within_bond (t : WarrantTakeUp) (h : takeUpAllowed t = true) :
    t.substitutionMaturity ≤ t.bondMaturity := by
  simp only [takeUpAllowed, Bool.and_eq_true] at h
  exact of_decide_eq_true h.1.1.1

/-- § 30-A: a 1.5 percent sinking fund at creation disqualifies. -/
theorem low_rate_disqualifies (t : WarrantTakeUp) (h : t.sinkingFundRateAtCreation = 150) :
    takeUpAllowed t = false := by
  simp [takeUpAllowed, h, minSinkingRate]

/-- § 31: ten minutes is lawful, eleven is not, on a county road. -/
theorem ten_minutes_line (r : RoadPart) (h : isCountyRoad r = true) :
    blockingUnlawful r 10 = false ∧ blockingUnlawful r 11 = true := by
  simp [blockingUnlawful, h, maxBlockMinutes]

/-- § 31: no fine above $100. -/
theorem train_fine_cap (f : Nat) (h : trainFineOK f = true) : f ≤ 100_00 := by
  simp only [trainFineOK, Bool.and_eq_true] at h
  exact of_decide_eq_true h.2

/-- § 31-A: without a quantum recovery, the officer owes nothing under § 31-A. -/
theorem no_quantum_no_liability (s : UnbidSuit) (b : Bool) (h : s.quantumRecovery = false) :
    officerLiability s b = 0 := by
  simp [officerLiability, h]

/-- § 31-A: the officer's exposure is at least the County's fees and costs. -/
theorem officer_covers_county_costs (s : UnbidSuit) (b : Bool) (h1 : s.noncompliant = true)
    (h2 : s.quantumRecovery = true) : s.countyFeesAndCosts ≤ officerLiability s b := by
  simp only [officerLiability, h1, h2, Bool.and_self, ite_true]
  omega

/-- § 31-B: an unfiled agreement does not bind the County. -/
theorem unfiled_tunnel_agreement_not_binding (a : TunnelAgreement) (h : a.filedWithAuditor = false) :
    tunnelAgreementBinding a = false := by
  simp [tunnelAgreementBinding, h]

/-- § 31-B: the County alone cannot cancel. -/
theorem no_unilateral_cancel : mayCancelTunnelAgreement true false = false := rfl

/-- § 31-C: a right-of-way laid out on or after 1963-01-01 may be carried at any
width, even 10 feet. -/
theorem post_1963_any_width (w d : Nat) (h : 19630101 ≤ d) : mayCarryOnLog w d = true := by
  simp only [mayCarryOnLog, logCutoff, Bool.or_eq_true]
  exact Or.inl (decide_eq_true h)

/-- § 31-C: a 10-foot right-of-way from 1950 may not be carried; from 1970 it may. -/
theorem ten_foot_row : mayCarryOnLog 10 19500101 = false ∧ mayCarryOnLog 10 19700101 = true := by
  decide

/-- § 31-C against § 22: a 300-foot right-of-way can be carried on the Road Log
though § 22 would not let the Court lay out a road that wide. -/
theorem widths_disagree : mayCarryOnLog 300 19500101 = true ∧ sec22MaxWidth < 300 := by decide

/-- § 31-C: no plat outside cities is filed with a base and surface under 20 feet. -/
theorem narrow_base_no_plat (p : Plat) (h1 : p.outsideCities = true) (h2 : p.baseSurfaceWidth < 20) :
    clerkMayFilePlat p = false := by
  have : decide (minBaseSurface ≤ p.baseSurfaceWidth) = false :=
    decide_eq_false (by unfold minBaseSurface; omega)
  simp [clerkMayFilePlat, h1, this]

/-- § 31-D: 14 days' notice is too short; 15 is enough. -/
theorem notice_fifteen : hearingNoticeOK 14 = false ∧ hearingNoticeOK 15 = true := by decide

/-- § 31-D: suit on day 90 keeps the lines' effect on damages; day 91 loses it. -/
theorem ninety_day_line : linesAffectDamages 90 = true ∧ linesAffectDamages 91 = false := by
  decide

/-- § 31-D: unfiled lines are not effective. -/
theorem unfiled_lines_ineffective (a : BuildingLineAdoption) (h : a.filedWithClerk = false) :
    linesEffective a = false := by
  simp [linesEffective, h]

/-- § 31-E: an abutting owner who is willing is always in priority. -/
theorem abutting_first (w : Buyer → Bool) : saleInPriority .abutting w = true := by
  simp [saleInPriority, Buyer.rank]

/-- § 31-E: no auction while an abutting owner is willing. -/
theorem no_auction_over_abutter (w : Buyer → Bool) (h : w .abutting = true) :
    saleInPriority .publicAuction w = false := by
  simp [saleInPriority, Buyer.rank, h]

/-- § 31-E: three weekly notices may start only 15 days out, short of the 20-day rule. -/
theorem three_weeks_alone_can_fall_short :
    threeWeeklyEarliestStart = 15 ∧
    auctionNoticeOK { firstDaysBefore := threeWeeklyEarliestStart, weeklyPublications := 3
                      generalCirculation := true } = false := by decide

/-- § 31-E: proceeds never go to the general fund. -/
theorem proceeds_not_general : saleProceedsTo ≠ .generalFund := by decide

/-- § 32: only one's own salary, fee or per diem is a lawful interest. -/
theorem only_salary_lawful (i : Interest) (h : interestUnlawful i = false) :
    i = .ownSalaryFeeOrPerDiem := by
  cases i <;> simp_all [interestUnlawful]

/-- § 32: every lawful sentence removes the officer. -/
theorem removal_mandatory (s : ConflictSentence) (h : conflictSentenceOK s = true) :
    s.removed = true := by
  simp only [conflictSentenceOK, Bool.and_eq_true] at h
  exact h.2

/-- § 32: a fine alone of $400 is too low. -/
theorem fine_400_too_low :
    conflictSentenceOK { fine := some 400_00, jailDays := none, removed := true } = false := by decide

/-- § 33: in a conflict, the Road Law controls. -/
theorem road_law_controls : governs true = .roadLaw := rfl

/-! ### Worked cases -/

-- A $1,000 fine and six months in jail, with removal: lawful.
example : conflictSentenceOK { fine := some 1_000_00, jailDays := some 180, removed := true } = true := by
  decide
-- Auction notice first run 21 days out, three weekly runs: compliant.
example : auctionNoticeOK { firstDaysBefore := 21, weeklyPublications := 3
                            generalCirculation := true } = true := by decide
-- Abutting owner declines, original grantor's heir willing: sale to the heir is in priority,
-- an auction is not.
example : saleInPriority .originalGrantor (fun b => b == .originalGrantor) = true ∧
    saleInPriority .publicAuction (fun b => b == .originalGrantor || b == .publicAuction) = false := by
  decide
-- A train standing 15 minutes on a county-maintained public crossing.
example : blockingUnlawful ⟨true, true, false, true, true⟩ 15 = true := by decide

/-! ## Citations -/

/-- County provisions encoded here (chapter 41, Subchapter 41A). -/
def countyCites : List (Nat × String) :=
  [(41, "Sec_28_Road_Bonds;_Auditor's_Countersignature"),
   (41, "Sec_28-A_Duties_Of_County_Auditor"),
   (41, "Sec_29_Definition_Of_Road"),
   (41, "Sec_30_Investment_Of_Sinking_Funds"),
   (41, "Sec_30-A_Use_Of_Sinking_Funds"),
   (41, "Sec_31_Trains_On_Public_Crossings"),
   (41, "Sec_31-A_Competitive_Bidding"),
   (41, "Sec_31-B_Tunnels_Under_Bodies_Of_Water"),
   (41, "Sec_31-C_Road_Log,_Right_Of_Way,_Subdivision_Plats"),
   (41, "Sec_31-D_Building_Lines;_Eminent_Domain;_Encroachment"),
   (41, "Section_31-E_Sale_Of_Property_Acquired_For_Roads"),
   (41, "Sec_32_Conflicts_Of_Interest"),
   (41, "Sec_33_Effect_Of_Other_Laws")]

#guard countyCitesExist countyCites

/-- State law cited: Tex. Const. art. XI, § 7 (§ 30-A's two-percent sinking fund). -/
def cites : List (Code × String) := [(.CN, "11.7")]

#guard citesExist cites

end TxLaw.Harris.Rules.RoadsCountyRoadLaw2
