import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 15, Procurement Manual Section IV: contract administration

What Section IV of the Harris County Procurement Manual (Subchapter 15C,
Order of 1-4-2022) says about administering a contract once it is procured:
the Purchasing Office's oversight duty and the invoice-dispute notice (IV
Overview), disputes (IV A), signature authority and the three contract types
(IV B, B 1–3), change orders and modifications (IV B 4), cost and price (IV C,
C 1–2), payment (IV D), record retention (IV E), contractor oversight (IV F),
contractor requirements (IV G, G 1–4). Protests (IV H) are in
`TxLaw.Harris.Rules.ProcurementProtests`. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the facts the clauses ask about.
2. **The text, clause by clause** – each clause its own definition.
3. **Statements and proofs** – what follows, gaps and conflicts.

Money is in cents; periods in days or years as said; calendar dates as
`yyyymmdd` numbers.

Findings stated as theorems rather than settled silently:
* IV B Overview: "only the Harris County Judge will have signature authority"
  and "Only individuals with signature authority may approve ... change
  orders"; IV B 4: "The Purchasing Agent is authorized to approve change orders
  in an amount not to exceed $50,000". The two cannot both hold
  (`agent_approval_conflicts_with_signature_rule`).
* IV B 4: the $50,000 authority and the 25 % cap are separate tests; on a
  contract under $200,000 a change the Purchasing Agent may approve can still
  break the cap (`agent_limit_does_not_imply_cap`).
* IV B 4: increases are capped at 25 % (with a change-of-law exception) while
  decreases need consent from 18 %; a 20 % cut needs the contractor's consent
  but a 20 % rise does not (`increase_decrease_asymmetry`). The figures match
  Local Gov't Code § 262.031(b) in the corpus.
* IV D lists two triggers for Texas Form 1295 (Court approval, lobbyist
  services); Gov't Code § 2252.908(b)(2), which the footnote cites, also covers
  any contract worth at least $1 million (`form1295_gap`).
* IV B 2 says the cost-reimbursement ceiling may be passed "at its own risk"
  or with Court approval; IV B 3 for time and materials gives only "at its own
  risk" (`tm_ceiling_has_no_approval_route`).

Not modelled: the narrative about which fixed-price variant (lump sum, unit
price) is used, the contents of an ICE, and the Records Control Schedule
itself (only its five-year minimum). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ProcurementContracts

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Who may act for the County on a contract. -/
inductive Official where
  | countyJudge | purchasingAgent | commissionersCourt | otherEmployee
  deriving DecidableEq, Repr

/-- What IV B 1–3 ask before choosing a contract type. -/
structure Circumstances where
  /-- Harris County can define its requirements sufficiently for a fixed price
  (IV B 2, first bullet, negated). -/
  requirementsDefinable : Bool
  /-- Costs can be estimated "with sufficient accuracy" (IV B 2, second bullet). -/
  costsEstimable : Bool
  /-- No "significant technical or engineering unknowns" (IV B 1). -/
  noSignificantUnknowns : Bool := true
  /-- The four IV B 1 bullets. -/
  adequatePriceCompetition : Bool := false
  priorPriceComparisons : Bool := false
  costInfoPermitsEstimates : Bool := false
  risksEstimableAndAccepted : Bool := false
  /-- IV B 3: "a determination that no other contract is suitable". -/
  noOtherSuitableDetermined : Bool := false
  deriving DecidableEq, Repr

/-- A change to a contract already made (IV B 4, second paragraph). Prices in cents. -/
structure ChangeOrder where
  originalPrice : Nat
  /-- The contract price after this and all earlier changes. -/
  newPrice : Nat
  /-- The size of this change order alone (increase or decrease), in cents. -/
  thisChange : Nat
  /-- "the cost of the change can be paid from available funds" -/
  fundsAvailable : Bool := true
  /-- Necessary to comply with a federal or state statute, rule, regulation or
  judicial decision enacted, adopted or rendered after the contract was made. -/
  compelledByLaterLaw : Bool := false
  contractorConsents : Bool := false
  deriving DecidableEq, Repr

/-- A modification negotiated after award but before the contract is made (IV B 4,
first paragraph; Local Gov't Code § 262.0305). -/
structure PreContractModification where
  inBestInterests : Bool
  substantiallyChangesScope : Bool
  /-- Contract amount after the modification, in cents. -/
  modifiedAmount : Nat
  /-- The next lowest bid, in cents. -/
  nextLowestBid : Nat
  courtApproved : Bool
  deriving DecidableEq, Repr

/-- A purchase to be paid (IV D). -/
structure Payment where
  madeByPurchasingAgent : Bool
  onCompetitiveBid : Bool
  approvedByCourt : Bool
  /-- For services that would require registration as a lobbyist under Gov't
  Code ch. 305. -/
  lobbyistServices : Bool := false
  form1295Filed : Bool := false
  deriving DecidableEq, Repr

/-- A.M. Best financial strength ratings, best first. -/
inductive BestLetter where
  | aPlusPlus | aPlus | a | aMinus | bPlusPlus | bPlus | b | bMinus
  | cPlusPlus | cPlus | c | cMinus | d | e | f
  deriving DecidableEq, Repr

/-- Position in Best's scale, higher is stronger. -/
def BestLetter.rank : BestLetter → Nat
  | .aPlusPlus => 14 | .aPlus => 13 | .a => 12 | .aMinus => 11 | .bPlusPlus => 10
  | .bPlus => 9 | .b => 8 | .bMinus => 7 | .cPlusPlus => 6 | .cPlus => 5 | .c => 4
  | .cMinus => 3 | .d => 2 | .e => 1 | .f => 0

/-- An insurer offered by a contractor (IV G 1). -/
structure Insurer where
  letter : BestLetter
  /-- Best's financial size category, I–XV as 1–15. -/
  sizeClass : Nat
  tdiLicensed : Bool
  /-- Coverage is "not available or economically feasible" except through an
  excess or surplus lines company. -/
  onlySurplusLinesAvailable : Bool := false
  surplusLines : Bool := false
  registeredInTexas : Bool := false
  deriving DecidableEq, Repr

/-- The lines of insurance listed in IV G 1. -/
inductive Line where
  | workersComp | generalLiability | auto | umbrella | professional
  deriving DecidableEq, Repr

/-- A vendor's standing for IV G 3–4. -/
structure Vendor where
  registeredWithSOS : Bool
  franchiseInGoodStanding : Bool
  /-- Delinquent county taxes on the date bids or proposals are due, per Tax
  Office records. -/
  delinquentTaxesOnDueDate : Bool
  /-- Other unpaid state or local fees, judgments, tickets, tolls or fines (IV G 3). -/
  otherDebts : Bool := false
  /-- Commissioners Court granted "a waiver of technicality" (IV G 4). -/
  courtWaiver : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### IV Overview, IV A, IV F -/

/-- IV Overview: what "oversight and management of a purchase commitment" covers. -/
inductive OversightTask where
  | initialProcurement | renewal | termination | changes | contractorOversight | disputes
  deriving DecidableEq, Repr

/-- IV Overview: the Purchasing Office is responsible for every listed task. -/
def oversightBy (_ : OversightTask) : String := "Purchasing Office"

/-- IV Overview, footnote 146 (Gov't Code § 2251.042(a)): notice of an error or
disputed amount on an invoice "not later than the 21st day after the date
Harris County receives the invoice", with a detailed statement of the
disputed amount. Days counted from receipt. -/
def invoiceDisputeNoticeTimely (receivedDay noticeDay : Nat) (detailedStatement : Bool) : Bool :=
  noticeDay ≤ receivedDay + 21 && detailedStatement

/-- IV A: "Harris County alone shall be responsible ... for the settlement of
all contractual and administrative issues arising out of procurements", which
"include ... source evaluation, protests, disputes, and claims". -/
inductive ProcurementIssue where
  | sourceEvaluation | protest | dispute | claim | other
  deriving DecidableEq, Repr

def settledBy (_ : ProcurementIssue) : String := "Harris County"

/-- IV A: "Violations of law will be referred to the local, state, or Federal
authority having proper jurisdiction." -/
def referViolationOfLaw (isViolationOfLaw : Bool) : Bool := isViolationOfLaw

/-- IV F (and IV Overview): the County "shall maintain oversight to ensure that
contractors perform in accordance with the terms, conditions, and
specifications"; the Purchasing Office documents "whether contractors have met"
them. A contractor conforms when it meets all three. -/
def contractorConforms (terms conditions specifications : Bool) : Bool :=
  terms && conditions && specifications

/-! ### IV B: signature authority and contract types -/

/-- IV B Overview: "only the Harris County Judge will have signature authority". -/
def hasSignatureAuthority (o : Official) : Bool := o == .countyJudge

/-- IV B Overview: "Only individuals with signature authority may approve
contracts or change orders, or sign contracts, addenda, change orders, and
amendments." -/
def mayApproveOrSignPerOverview (o : Official) : Bool := hasSignatureAuthority o

/-- IV B 1: a firm-fixed price is appropriate where there are no significant
unknowns, requirements are definite, and fair prices can be established at
the outset, "such as when" one of the four bullets holds. Reading: the
bullets are the ways of establishing a fair price, so at least one is needed. -/
def fixedPriceAppropriate (c : Circumstances) : Bool :=
  c.noSignificantUnknowns && c.requirementsDefinable &&
    (c.adequatePriceCompetition || c.priorPriceComparisons || c.costInfoPermitsEstimates ||
      c.risksEstimableAndAccepted)

/-- IV B 1: "a price that is not subject to any adjustment on the basis of the
contractor's cost experience". What the County pays under a fixed price. -/
def fixedPricePaid (price _actualCost : Nat) : Nat := price

/-- IV B 2: "Harris County shall use cost-reimbursement contracts only when"
requirements cannot be defined sufficiently, or costs cannot be estimated
with sufficient accuracy. -/
def costReimbursementAllowed (c : Circumstances) : Bool :=
  !c.requirementsDefinable || !c.costsEstimable

/-- IV B 2: the ceiling "the contractor may not exceed (except at its own risk)
without the approval of Commissioners Court": what the County pays on
`incurred` allowable costs, in cents. -/
def costReimbursementPaid (incurred ceiling : Nat) (courtApprovedExcess : Bool) : Nat :=
  if courtApprovedExcess then incurred else min incurred ceiling

/-- IV B 3: time and materials "only after a determination that no other
contract is suitable", with a ceiling price set. -/
def timeAndMaterialsAllowed (c : Circumstances) (ceilingSet : Bool) : Bool :=
  c.noOtherSuitableDetermined && ceilingSet

/-- IV B 3: "a ceiling price ... that the contractor exceeds at its own risk".
No Court-approval route is given. -/
def timeAndMaterialsPaid (incurred ceiling : Nat) : Nat := min incurred ceiling

/-! ### IV B 4: modifications and change orders -/

/-- IV B 4: a formal amendment "must be in writing, signed, and attested by
both Harris County and the contracting entity and attached to all original
contract documents", after review by the County's attorney. -/
def amendmentValid (writing signedBoth attestedBoth attached attorneyReviewed : Bool) : Bool :=
  writing && signedBoth && attestedBoth && attached && attorneyReviewed

/-- IV B 4 (§ 262.0305(a)): the purchasing official may negotiate a
modification after award, before the contract is made, if it is in the
County's best interests, does not substantially change the scope, and does
not make the contract amount exceed the next lowest bid. -/
def mayNegotiatePreContract (m : PreContractModification) : Bool :=
  m.inBestInterests && !m.substantiallyChangesScope && m.modifiedAmount ≤ m.nextLowestBid

/-- IV B 4 (§ 262.0305(b)): effective only if Commissioners Court approves. -/
def preContractEffective (m : PreContractModification) : Bool :=
  mayNegotiatePreContract m && m.courtApproved

/-- IV B 4: the general-authority limit, $50,000, in cents. -/
def changeOrderDelegationLimit : Nat := 50_000_00

/-- IV B 4: "The Purchasing Agent is authorized to approve change orders in an
amount not to exceed $50,000"; Commissioners Court "may make the changes"
whatever the amount. -/
def mayApproveChangePerIVB4 (o : Official) (co : ChangeOrder) : Bool :=
  match o with
  | .commissionersCourt => true
  | .purchasingAgent => co.thisChange ≤ changeOrderDelegationLimit
  | _ => false

/-- IV B 4: "the total contract price may not be increased unless the cost of
the change can be paid from available funds", and not by "more than 25
percent" over the original unless compelled by a later statute, rule,
regulation or decision. Reading: the 25 % is cumulative, measured against the
original price. -/
def increaseAllowed (co : ChangeOrder) : Bool :=
  co.fundsAvailable && (co.newPrice * 100 ≤ co.originalPrice * 125 || co.compelledByLaterLaw)

/-- IV B 4: "the original contract price may not be decreased by 18 percent or
more without the consent of the contractor". -/
def decreaseAllowed (co : ChangeOrder) : Bool :=
  (co.originalPrice - co.newPrice) * 100 < co.originalPrice * 18 || co.contractorConsents

/-- IV B 4: the price tests for a change order. -/
def changePriceAllowed (co : ChangeOrder) : Bool :=
  if co.originalPrice < co.newPrice then increaseAllowed co
  else if co.newPrice < co.originalPrice then decreaseAllowed co
  else true

/-! ### IV C: cost and price -/

/-- IV C Overview: "A cost is reasonable if, in its nature and amount, it does
not exceed that which would be incurred by a prudent person". `prudentCost`
is that benchmark, a fact for each purchase. -/
def costReasonable (cost prudentCost : Nat) : Bool := cost ≤ prudentCost

/-- IV C 1: "If the solicitation will require a breakdown of estimated costs,
the in-house ICE should be broken down into the various cost elements." An
ICE is only recommended ("may recommend"); this is the condition on its form
when one is made. -/
def iceShouldBeBrokenDown (solicitationRequiresBreakdown : Bool) : Bool :=
  solicitationRequiresBreakdown

/-- IV C 2: "Price analysis shall be used to verify that the overall price
offered is fair and reasonable." A cost analysis examines separate cost
elements and profit; this records which analysis examines elements. -/
inductive Analysis where
  | price | cost
  deriving DecidableEq, Repr

def examinesCostElements : Analysis → Bool
  | .price => false
  | .cost => true

/-! ### IV D: payment -/

/-- IV D (§ 262.011(f)): the Auditor may not draw, and the Treasurer may not
honor, a transfer, check or warrant "unless the purchase is made by the
Purchasing Agent or on competitive bid". -/
def auditorMayDraw (p : Payment) : Bool := p.madeByPurchasingAgent || p.onCompetitiveBid

/-- IV D: "If a contract is approved by Commissioners Court or is for services
that would require a person to register as a lobbyist ... then prior to any
payments under the contract, the vendor must file a Texas Form 1295." -/
def form1295RequiredPerManual (p : Payment) : Bool := p.approvedByCourt || p.lobbyistServices

/-- Gov't Code § 2252.908(b), cited by IV D: also any contract that "has a
value of at least $1 million". `value` in cents. -/
def form1295RequiredPerStatute (p : Payment) (value : Nat) : Bool :=
  p.approvedByCourt || 1_000_000_00 ≤ value || p.lobbyistServices

/-- IV D: may a payment be made? -/
def mayPay (p : Payment) : Bool :=
  auditorMayDraw p && (!form1295RequiredPerManual p || p.form1295Filed)

/-- IV D (§ 2251.042(d)): "withhold from payments up to 110 percent of the
disputed amount", in cents, rounded down. -/
def maxWithholding (disputed : Nat) : Nat := disputed * 110 / 100

/-! ### IV E: record retention -/

/-- IV E: the Records Control Schedule "requires the retention of records for a
minimum of five years"; a statute or regulation with a longer period
"overrides this schedule". Years. -/
def retentionYears (statutePeriod : Option Nat) : Nat :=
  match statutePeriod with
  | some y => max 5 y
  | none => 5

/-- IV E: records an audit trail must include, among others, "evaluation and
ranking documents and justifications for a construction contract procured
under Texas Government Code Chapter 2269". -/
def auditTrailComplete (documented : Bool) (ch2269 : Bool) (rankingAndJustification : Bool) : Bool :=
  documented && (!ch2269 || rankingAndJustification)

/-! ### IV G: contractor requirements -/

/-- IV G Overview (Local Gov't Code § 271.025(e)): in a county of 3.3 million or
more the Court may require "a minimum of 25 percent of the work be performed
by the prime contractor". `percentSelfPerformed` is a whole percent. -/
def primeShareMeets (requirementImposed : Bool) (percentSelfPerformed : Nat) : Bool :=
  !requirementImposed || 25 ≤ percentSelfPerformed

/-- IV G Overview: the authority exists only "As a County with a population of
3.3 million or more". -/
def primeShareAuthority (population : Nat) : Bool := 3_300_000 ≤ population

/-- IV G 1: Harris County "shall be named Additional Insured on
primary/non-contributory basis" on general liability, auto and umbrella. -/
def additionalInsuredRequired : Line → Bool
  | .generalLiability | .auto | .umbrella => true
  | .workersComp | .professional => false

/-- IV G 1: "Professional/Errors & Omissions Liability (if applicable)"; the other
four listed lines are required. -/
def lineRequired (l : Line) (professionalApplicable : Bool) : Bool :=
  match l with
  | .professional => professionalApplicable
  | _ => true

/-- IV G 1: "Companies shall have an A.M. Best rating of at least A-VII."
Reading: at least A- and at least size class VII. -/
def bestRatingOk (i : Insurer) : Bool := 11 ≤ i.letter.rank && 7 ≤ i.sizeClass

/-- IV G 1: licensed by TDI, unless coverage is available only through an
excess or surplus lines company, "in which case the company should be
registered to do business in Texas". -/
def insurerLicensingOk (i : Insurer) : Bool :=
  i.tdiLicensed || (i.onlySurplusLinesAvailable && i.surplusLines && i.registeredInTexas)

def insurerAcceptable (i : Insurer) : Bool := bestRatingOk i && insurerLicensingOk i

/-- IV G 1: "If any part of the contract is sublet, insurance shall be provided
by or on behalf of any subcontractor". -/
def subcontractorInsuranceRequired (sublet : Bool) : Bool := sublet

/-- IV G 1: evidence "in the form of unaltered insurance certificates". -/
def evidenceOk (certificateUnaltered : Bool) : Bool := certificateUnaltered

/-- IV G 2: the solicitation and contract must require a written certification
that the contractor covers "each employee of the contractor employed on the
public project", for the duration, based on proper classification codes and
payroll, with coverage agreements filed. -/
def workersCompCompliant (writtenCertification allEmployeesCovered forDuration
    properCodesAndPayroll agreementsFiled : Bool) : Bool :=
  writtenCertification && allEmployeesCovered && forDuration && properCodesAndPayroll &&
    agreementsFiled

/-- IV G 4: "This policy is effective for all bids due on or after November 1,
2009." Dates as `yyyymmdd`. -/
def debtPolicyApplies (dueDate : Nat) : Bool := 20091101 ≤ dueDate

/-- IV G 3: registered with the Secretary of State and "current on all state and
local fees and taxes". -/
def vendorRegistrationOk (v : Vendor) : Bool :=
  v.registeredWithSOS && v.franchiseInGoodStanding && !v.delinquentTaxesOnDueDate && !v.otherDebts

/-- IV G 4: "Vendors with delinquent taxes on the due date will not be eligible
for award", unless the Court grants a waiver of technicality. -/
def eligibleForAward (v : Vendor) (dueDate : Nat) : Bool :=
  vendorRegistrationOk v && (!debtPolicyApplies dueDate || !v.delinquentTaxesOnDueDate)
    || v.courtWaiver

/-- IV G 4: if, during performance, a contractor becomes delinquent or otherwise
indebted, the County "reserves the right to provide notice to the Auditor or
Treasurer" under § 154.045 (which then stops warrants until paid). -/
def mayNotifyAuditor (indebtedDuringPerformance : Bool) : Bool := indebtedDuringPerformance

/-! ## 3. Statements and proofs -/

/-- IV B Overview and IV B 4 conflict: the Purchasing Agent lacks signature
authority, so may not approve any change order under the Overview, but IV B 4
authorizes it to approve one up to $50,000. -/
theorem agent_approval_conflicts_with_signature_rule (co : ChangeOrder)
    (h : co.thisChange ≤ 50_000_00) :
    mayApproveOrSignPerOverview .purchasingAgent = false ∧
      mayApproveChangePerIVB4 .purchasingAgent co = true := by
  simp [mayApproveOrSignPerOverview, hasSignatureAuthority, mayApproveChangePerIVB4,
    changeOrderDelegationLimit, h]

/-- The $50,000 authority does not keep a change within the 25 % cap. -/
theorem agent_limit_does_not_imply_cap :
    let co : ChangeOrder := { originalPrice := 100_000_00, newPrice := 150_000_00,
                              thisChange := 50_000_00 }
    mayApproveChangePerIVB4 .purchasingAgent co = true ∧ changePriceAllowed co = false := by
  decide

/-- From $200,000 up, any change the Agent may approve alone stays within 25 %
of the original, if it is the first change. -/
theorem agent_limit_within_cap (co : ChangeOrder) (h1 : 200_000_00 ≤ co.originalPrice)
    (h2 : co.newPrice = co.originalPrice + co.thisChange)
    (h3 : mayApproveChangePerIVB4 .purchasingAgent co = true) :
    co.newPrice * 100 ≤ co.originalPrice * 125 := by
  have h4 : co.thisChange ≤ 50_000_00 := by
    simp only [mayApproveChangePerIVB4, changeOrderDelegationLimit] at h3
    exact of_decide_eq_true h3
  omega

/-- A 20 % rise needs no one's consent; a 20 % cut needs the contractor's. -/
theorem increase_decrease_asymmetry :
    changePriceAllowed { originalPrice := 100_00, newPrice := 120_00, thisChange := 20_00 } = true ∧
    changePriceAllowed { originalPrice := 100_00, newPrice := 80_00, thisChange := 20_00 } = false := by
  decide

/-- A change compelled by later law escapes the 25 % cap, but never the
available-funds condition. -/
theorem funds_always_needed (co : ChangeOrder) (h : co.originalPrice < co.newPrice)
    (hf : co.fundsAvailable = false) : changePriceAllowed co = false := by
  simp [changePriceAllowed, h, increaseAllowed, hf]

/-- An increase of exactly 25 % is allowed; one cent more is not. -/
theorem twenty_five_percent_boundary :
    changePriceAllowed { originalPrice := 100_00, newPrice := 125_00, thisChange := 25_00 } = true ∧
    changePriceAllowed { originalPrice := 100_00, newPrice := 125_01, thisChange := 25_01 } = false := by
  decide

/-- A decrease just under 18 % needs no consent. -/
theorem eighteen_percent_boundary :
    changePriceAllowed { originalPrice := 100_00, newPrice := 82_01, thisChange := 17_99 } = true ∧
    changePriceAllowed { originalPrice := 100_00, newPrice := 82_00, thisChange := 18_00 } = false := by
  decide

/-- A pre-contract modification can never push the price above the next lowest bid. -/
theorem preContract_le_next_bid (m : PreContractModification) (h : preContractEffective m = true) :
    m.modifiedAmount ≤ m.nextLowestBid := by
  simp [preContractEffective, mayNegotiatePreContract] at h; exact h.1.2

/-- The definitions let both contract types fit one set of findings: requirements
definable, costs found not estimable (IV B 2), and the IV B 1 bullet found too
("reasonable estimates of their cost impact can be made, and the contractor is
willing to accept a firm fixed price"). The two findings are separate fields
here. The text's own words leave little room for both at once: IV B 2 speaks of
costs that cannot "be estimated with sufficient accuracy to use any type of
fixed-price contract". So this is an overlap of the model, which does not tie
the two findings together, more than of the text. -/
theorem contract_type_overlap :
    let c : Circumstances := { requirementsDefinable := true, costsEstimable := false,
                               risksEstimableAndAccepted := true }
    fixedPriceAppropriate c = true ∧ costReimbursementAllowed c = true := by
  decide

theorem undefinable_rules_out_fixed (c : Circumstances) (h : c.requirementsDefinable = false) :
    fixedPriceAppropriate c = false ∧ costReimbursementAllowed c = true := by
  simp [fixedPriceAppropriate, costReimbursementAllowed, h]

/-- A fixed price is paid whatever the contractor's costs. -/
theorem fixed_price_ignores_cost (p c₁ c₂ : Nat) : fixedPricePaid p c₁ = fixedPricePaid p c₂ := rfl

/-- Without Court approval the County never pays above the cost-reimbursement ceiling. -/
theorem cost_ceiling_holds (i c : Nat) : costReimbursementPaid i c false ≤ c := by
  simp [costReimbursementPaid]; omega

/-- Time and materials has no approval route past the ceiling. -/
theorem tm_ceiling_has_no_approval_route (i c : Nat) (h : c < i) :
    timeAndMaterialsPaid i c = c ∧ costReimbursementPaid i c true = i := by
  simp [timeAndMaterialsPaid, costReimbursementPaid]; omega

/-- The Form 1295 gap: a $1 million contract not approved by the Court and not
for lobbying needs the form by statute but not under the manual's wording. -/
theorem form1295_gap :
    let p : Payment := { madeByPurchasingAgent := true, onCompetitiveBid := true,
                         approvedByCourt := false }
    form1295RequiredPerManual p = false ∧ form1295RequiredPerStatute p 1_000_000_00 = true := by
  decide

/-- Whatever the manual requires, the statute requires too. -/
theorem manual_1295_within_statute (p : Payment) (v : Nat) (h : form1295RequiredPerManual p = true) :
    form1295RequiredPerStatute p v = true := by
  simp [form1295RequiredPerManual, form1295RequiredPerStatute] at *
  rcases h with h | h <;> simp [h]

/-- Withholding never exceeds 110 % of the disputed amount and is at least the amount itself. -/
theorem withholding_bounds (d : Nat) : d ≤ maxWithholding d ∧ maxWithholding d * 100 ≤ d * 110 := by
  simp [maxWithholding]; omega

/-- Retention is never less than five years, and never less than a statute's period. -/
theorem retention_floor (s : Option Nat) : 5 ≤ retentionYears s ∧ ∀ y, s = some y → y ≤ retentionYears s := by
  cases s <;> simp [retentionYears] <;> omega

/-- A purchase neither made by the Purchasing Agent nor on competitive bid can never be paid. -/
theorem unauthorized_purchase_unpaid (p : Payment) (h1 : p.madeByPurchasingAgent = false)
    (h2 : p.onCompetitiveBid = false) : mayPay p = false := by
  simp [mayPay, auditorMayDraw, h1, h2]

/-- A vendor delinquent on the due date of a post-2009 bid is ineligible unless waived. -/
theorem delinquent_ineligible (v : Vendor) (d : Nat) (h : v.delinquentTaxesOnDueDate = true)
    (hw : v.courtWaiver = false) : eligibleForAward v d = false := by
  simp [eligibleForAward, vendorRegistrationOk, h, hw]

/-- A-VII passes; B++ XV and A+ VI do not. -/
example : bestRatingOk { letter := .aMinus, sizeClass := 7, tdiLicensed := true } = true := by decide
example : bestRatingOk { letter := .bPlusPlus, sizeClass := 15, tdiLicensed := true } = false := by decide
example : bestRatingOk { letter := .aPlus, sizeClass := 6, tdiLicensed := true } = false := by decide

/-- A surplus lines insurer is acceptable only when nothing licensed was available. -/
example : insurerAcceptable
    { letter := BestLetter.a, sizeClass := 10, tdiLicensed := false, surplusLines := true,
      registeredInTexas := true } = false := by decide

/-- Invoice dispute on day 21 is on time, day 22 is late. -/
example : invoiceDisputeNoticeTimely 0 21 true = true ∧ invoiceDisputeNoticeTimely 0 22 true = false := by
  decide

/-- Harris County qualifies for the 25 % prime-contractor rule. -/
example : primeShareAuthority 4_700_000 = true ∧ primeShareMeets true 24 = false := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [ (15, "IV_Overview"), (15, "IV_A_Disputes"), (15, "IV_B_Overview"),
    (15, "IV_B_1_Firm-Fixed_Price"), (15, "IV_B_2_Cost_Reimbursement"),
    (15, "IV_B_3_Time_And_Materials"), (15, "IV_B_4_Change_Orders_/_Contract_Modifications"),
    (15, "IV_C_Overview"), (15, "IV_C_1_Independent_Cost_Estimate"),
    (15, "IV_C_2_Price_And_Cost_Analysis"), (15, "IV_D_Payment"), (15, "IV_E_Record_Retention"),
    (15, "IV_F_Contractor_Oversight"), (15, "IV_G_Overview"),
    (15, "IV_G_1_Minimum_Insurance_Requirements"), (15, "IV_G_2_Workers_Compensation"),
    (15, "IV_G_3_Vendor_Registration"), (15, "IV_G_4_Vendors_Owing_Taxes_Or_Other_Debts") ]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.LG, "262.031"), (.LG, "262.0305"), (.LG, "262.011"), (.LG, "271.025"), (.LG, "262.0276"),
   (.LG, "154.045"), (.GV, "2251.042"), (.GV, "2252.908")]

#guard citesExist cites

end TxLaw.Harris.Rules.ProcurementContracts
