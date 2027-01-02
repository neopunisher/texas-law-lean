import TxLaw.Rules.Core

/-!
# Labor Code §§ 408.221, 409.021, 410.251, 410.258, 417.001: workers' compensation disputes

Claimant's attorney's fees, the carrier's time to pay or contest, judicial
review of an appeals panel decision, notice to the division of a proposed
judgment or settlement, and the carrier's subrogation against a third party.
Written from the official text as downloaded, with the 2017 amending act
(H.B. 2061) for the earlier text of § 410.258 and § 410.253, each provision as
a test named after it.

**Modelled.**

* § 408.221(a)–(e), (g)–(i): approval, the basis of a fee and who pays it, the
  carrier's liability when it loses on judicial review and the apportionment
  among issues, the factors, commutation, the fatal-injury and lifetime-benefit
  bar, the separate draft and the 25 percent cap; (f) only as to which fees the
  commissioner's guidelines reach. From § 408.147(c), only the carrier's fee
  liability and what it is exempt from, because § 408.221 turns on it.
* § 409.021(a)–(f) and (j): the 15 days to pay or refuse, the two excuses,
  notice of initiation, the 60 days to contest, reopening, the administrative
  violation with the excuse of § 409.022(d-1), both subsections (f) enacted in
  2003, and the single point of contact.
* § 410.251, with the condition of § 410.253(b) in both its texts and the route
  of §§ 410.255 and 410.301(a).
* § 410.258, in its text before and from September 1, 2017 (H.B. 2061, § 4:
  the amended section applies to a proceeding "initiated on or after the
  effective date").
* § 417.001(a)–(d): both remedies, subrogation, the limit of the carrier's
  interest, the distribution of a larger recovery, and the subsequent injury
  fund.

**Not modelled.** Who finds the amount of a fee, and the amounts of the
commissioner's fee guidelines; § 408.222 (defense counsel); §§ 409.022(a)–(c)
(grounds of a refusal bind the carrier) and 409.023–.024; § 409.021(a)'s
"promptly"; the time and county for filing suit (§ 410.252, in
`TxLaw.Rules.LA.DiscriminationAndExclusiveRemedy`); service and intervention
under §§ 410.253(a) and 410.254; settlements and judgments under §§ 410.256 and
410.257, which add their own grounds of voidness; a nonsuit as a proposed
judgment under § 410.258; the percentages of responsibility themselves
(CPRC ch. 33); reimbursement and credit under § 417.002, fees under § 417.003
and the employer's liability under § 417.004; collective treatment of several
beneficiaries' recoveries. Older texts of §§ 408.221 (before September 1,
2005), 409.021 (before the 2003 amendments, when the time to pay or refuse was
seven days) and 417.001 (before the 2003 amendment) are not given, and the
transition clauses of the 2001 and 2003 acts that changed these sections are not
read. Subsections 409.021(a-3) and 409.022(d-1), both added effective June 10,
2019 (S.B. 2551), are applied whatever the day. What is "reasonable", "exhausted",
"aggrieved", "compensable" or "evidence that could not reasonably have been
discovered earlier" is a finding.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.CompensationDisputesAndSubrogation

/-- A Saturday, Sunday or legal holiday (Gov't Code § 311.014(b)). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- The last day of an `n`-day period after `d`: the first day is excluded, the
last included, and a last day that is closed is extended (Gov't Code
§ 311.014(a)–(b)). -/
def periodEnd (holiday : Holidays) (d : Day) (n : Nat) : Day :=
  (d.plus n).rollPast (closed holiday)

/-! ## 1. § 408.221: attorney's fees paid to claimant's counsel -/

/-- (a): "must be approved by the commissioner or court". -/
inductive Approver where
  | commissioner | court
  deriving DecidableEq, Repr

/-- (a): "An attorney's fee, including a contingency fee, for representing a
claimant before the division or court under this subtitle must be approved by
the commissioner or court." -/
def s221a (approval : Option Approver) : Bool := approval.isSome

/-- What a claimant's attorney's fee is owed under. -/
inductive FeeRoute where
  /-- Neither of the two exceptions. -/
  | ordinary
  /-- § 408.221(c): the carrier sought judicial review and lost. -/
  | carrierJudicialReview
  /-- § 408.147(c): the carrier disputed supplemental income benefits and lost. -/
  | sibDispute
  deriving DecidableEq, Repr

/-- Whose money pays. -/
inductive Payer where
  | claimantRecovery | insuranceCarrier
  deriving DecidableEq, Repr

/-- (b), second sentence: "Except as provided by Subsection (c) or Section
408.147(c), the attorney's fee shall be paid from the claimant's recovery." -/
def s221bPaidFrom : FeeRoute → Payer
  | .ordinary => .claimantRecovery
  | .carrierJudicialReview | .sibDispute => .insuranceCarrier

/-- (b), first sentence: "Except as otherwise provided, an attorney's fee under
this section is based on the attorney's time and expenses according to written
evidence presented to the division or court." § 408.147(c) provides otherwise:
its fees "are not subject to Sections 408.221(b), (f), and (i)". **A choice:**
(c) provides no other basis, so an award under it rests on written evidence too
(`CaseLaw.writtenEvidenceForCarrierPaidFee`). -/
def s221bBasis (route : FeeRoute) (writtenEvidence : Bool) : Bool :=
  route == .sibDispute || writtenEvidence

/-- (c): what an issue is about: "compensability or eligibility for, or the
amount of, income or death benefits", or anything else, such as medical
benefits. -/
inductive Subject where
  | compensability | incomeEligibility | incomeAmount | deathEligibility | deathAmount | other
  deriving DecidableEq, Repr

/-- The subjects (c) names, which are also those of § 410.301(a). -/
def Subject.named (s : Subject) : Bool := s != .other

/-- How an issue the carrier took to court ended for the claimant. -/
inductive Outcome where
  /-- Judgment for the claimant on the issue. -/
  | judgmentForClaimant
  /-- The carrier's claim was dismissed on the claimant's own plea, without a
  trial of the issue, and the dismissal stands. A dismissal reversed on appeal
  is not this outcome (*Am. Zurich Ins. Co. v. Samudio*, 370 S.W.3d 363, 369
  (Tex. 2012): "it is no longer true that Samudio prevailed"). -/
  | dismissedOnClaimantsPlea
  /-- The carrier dropped the issue (a nonsuit): it alone sought review of a
  decision in the claimant's favor, and nonsuited while the claimant's fee claim
  was pending, so that the decision stands for the claimant (*Twin City Fire
  Ins. Co. v. Vega-Garcia*, 223 S.W.3d 762, 767–769 (Tex. App.—Dallas 2007,
  pet. denied)). A mutual nonsuit, where both sides appealed and each dropped
  its own appeal, is not this outcome (*Cigna Ins. Co. of Tex. v. Middleton*,
  63 S.W.3d 901, as *Twin City* distinguishes it). -/
  | carrierNonsuit
  | judgmentForCarrier
  deriving DecidableEq, Repr

/-- (c): "the claimant prevails". The text does not define it. **A choice:** a
dismissal on the claimant's plea counts (`CaseLaw.dismissalIsPrevailing`), and
so does the carrier's nonsuit, which leaves the claimant where a win would
(`CaseLaw.nonsuitIsPrevailing`). -/
def Outcome.prevailed : Outcome → Bool
  | .judgmentForClaimant | .dismissedOnClaimantsPlea | .carrierNonsuit => true
  | .judgmentForCarrier => false

/-- One issue in a suit for judicial review. -/
structure Issue where
  subject : Subject
  /-- It is a dispute of supplemental income benefits, which § 408.147 governs. -/
  supplemental : Bool := false
  /-- "an issue on which judicial review is sought by the insurance carrier". -/
  carrierSought : Bool := true
  /-- § 410.302(b): "decided by the appeals panel". -/
  decidedByPanel : Bool := true
  /-- § 410.302(b): "The pleadings must specifically set forth the
  determinations of the appeals panel by which the party is aggrieved." -/
  pleaded : Bool := true
  outcome : Outcome
  /-- The reasonable and necessary fee the court finds for this issue. -/
  fee : Cents := 0
  deriving DecidableEq, Repr

/-- (c): "in accordance with the limitation of issues contained in Section
410.302". -/
def Issue.within302 (i : Issue) : Bool := i.decidedByPanel && i.pleaded

/-- (c): does this issue carry a fee? The carrier sought review of it, it is one
of the named subjects, within § 410.302, and the claimant prevailed on it; and
"This subsection does not apply to attorney's fees for which an insurance
carrier may be liable under Section 408.147." -/
def s221cCounts (i : Issue) : Bool :=
  !i.supplemental && i.subject.named && i.carrierSought && i.within302 && i.outcome.prevailed

/-- (c), first sentence: the carrier "is liable for reasonable and necessary
attorney's fees ... if the claimant prevails on an issue". -/
def s221cLiable (issues : List Issue) : Bool := issues.any s221cCounts

/-- (c), second sentence: "the court shall apportion and award fees to the
claimant's attorney only for the issues on which the claimant prevails." -/
def s221cAward (issues : List Issue) : Cents := ((issues.filter s221cCounts).map (·.fee)).sum

/-- § 408.147(c): the carrier "disputes the commissioner's determination" on
supplemental income benefits "and the employee prevails on any disputed issue".
No apportionment is asked: the fees are those "incurred by the employee as a
result of the insurance carrier's dispute". -/
def s147c (issues : List Issue) (incurred : Cents) : Cents :=
  if issues.any (fun i => i.supplemental && i.carrierSought && i.outcome.prevailed)
  then incurred else 0

/-- (d)(1)–(7). -/
inductive Factor where
  | timeAndLabor | noveltyAndDifficulty | skill | customaryFee | amountInvolved
  | benefitsSecured | experienceAndAbility
  deriving DecidableEq, Repr

def factors : List Factor :=
  [.timeAndLabor, .noveltyAndDifficulty, .skill, .customaryFee, .amountInvolved,
   .benefitsSecured, .experienceAndAbility]

/-- (d): "the commissioner or court shall consider" all seven. The text gives no
weights. (c)'s apportionment considers the same. -/
def s221d (considered : List Factor) : Bool := factors.all considered.contains

/-- (e): "The commissioner by rule or the court may provide for the commutation
of an attorney's fee, except that the attorney's fee shall be paid in periodic
payments in a claim involving death benefits if the only dispute is as to the
proper beneficiary or beneficiaries." `true`: the fee must be periodic. -/
def s221ePeriodic (deathBenefits onlyDisputeIsBeneficiary : Bool) : Bool :=
  deathBenefits && onlyDisputeIsBeneficiary

/-- (e): may the fee be commuted (paid in a lump sum, § 401.011(9))? -/
def s221eMayCommute (deathBenefits onlyDisputeIsBeneficiary : Bool) : Bool :=
  !s221ePeriodic deathBenefits onlyDisputeIsBeneficiary

/-- (f): "The commissioner by rule shall provide guidelines for maximum
attorney's fees for specific services in accordance with this section." They do
not reach an award under (c) ("not subject to commissioner rules adopted under
Subsection (f)") or under § 408.147(c). -/
def s221fReaches (route : FeeRoute) : Bool := route == .ordinary

/-- What (g) asks. -/
structure Tender where
  /-- "a case involving a fatal injury or lifetime income benefit" -/
  fatalInjury : Bool := false
  lifetimeIncomeBenefit : Bool := false
  /-- "the insurance carrier admits liability on all issues" -/
  admitsAllIssues : Bool := false
  /-- The admission is written. Not consulted; see (g)'s choice. -/
  admissionInWriting : Bool := false
  /-- "tenders payment of maximum benefits" -/
  tendersMaximum : Bool := false
  /-- "in writing" -/
  tenderInWriting : Bool := false
  /-- "while the claim is pending before the division" -/
  whilePendingBeforeDivision : Bool := false
  deriving DecidableEq, Repr

/-- (g): "An attorney's fee may not be allowed in a case involving a fatal
injury or lifetime income benefit if the insurance carrier admits liability on
all issues and tenders payment of maximum benefits in writing under this
subtitle while the claim is pending before the division." `true`: no fee. **A
choice:** "in writing" goes with the tender, not the admission
(`CaseLaw.admissionInWriting`). -/
def s221g (t : Tender) : Bool :=
  (t.fatalInjury || t.lifetimeIncomeBenefit) && t.admitsAllIssues && t.tendersMaximum &&
  t.tenderInWriting && t.whilePendingBeforeDivision

/-- (h): "An attorney's fee shall be paid to the attorney by separate draft." -/
def s221h (separateDraft : Bool) : Bool := separateDraft

/-- (i): "Except as provided by Subsection (c) or Section 408. 147(c), an
attorney's fee may not exceed 25 percent of the claimant's recovery." (The
space in "408. 147(c)" is in the official text.) -/
def s221i (route : FeeRoute) (fee recovery : Cents) : Bool :=
  route != .ordinary || 4 * fee ≤ recovery

/-- A fee asked for representing a claimant. -/
structure Fee where
  route : FeeRoute := .ordinary
  amount : Cents
  /-- "the claimant's recovery" -/
  recovery : Cents := 0
  approval : Option Approver := none
  writtenEvidence : Bool := false
  tender : Tender := {}
  deriving DecidableEq, Repr

/-- May the fee be allowed: approved (a), not barred (g), on written evidence (b)
and within the cap (i)? The factors (d) and the guidelines (f) bear on the
amount and are not tested here. -/
def allowable (f : Fee) : Bool :=
  s221a f.approval && !s221g f.tender && s221bBasis f.route f.writtenEvidence &&
  s221i f.route f.amount f.recovery

/-- $2,500 out of a $10,000 recovery, approved, on written evidence. -/
def quarter : Fee :=
  { amount := 2_500_00, recovery := 10_000_00, approval := some .commissioner,
    writtenEvidence := true }

#guard s221a (some .court) && !s221a none
#guard s221bPaidFrom .ordinary == .claimantRecovery
#guard s221bPaidFrom .carrierJudicialReview == .insuranceCarrier
#guard s221bBasis .sibDispute false && !s221bBasis .carrierJudicialReview false
#guard allowable quarter
#guard !allowable { quarter with amount := 2_500_01 }
#guard allowable { quarter with amount := 9_000_00, route := .carrierJudicialReview }
#guard !allowable { quarter with approval := none }
#guard !allowable { quarter with writtenEvidence := false }

/-- Compensability won, income amount lost, and a medical issue won. -/
def mixed : List Issue :=
  [{ subject := .compensability, outcome := .judgmentForClaimant, fee := 6_000_00 },
   { subject := .incomeAmount, outcome := .judgmentForCarrier, fee := 4_000_00 },
   { subject := .other, outcome := .judgmentForClaimant, fee := 1_000_00 }]

#guard s221cLiable mixed && s221cAward mixed == 6_000_00
-- The claimant's own appeal, and an issue the appeals panel never decided.
#guard !s221cLiable
  [{ subject := .incomeAmount, carrierSought := false, outcome := .judgmentForClaimant }]
#guard !s221cLiable
  [{ subject := .incomeAmount, decidedByPanel := false, outcome := .judgmentForClaimant }]
#guard s221cLiable [{ subject := .deathAmount, outcome := .dismissedOnClaimantsPlea }]
-- A supplemental income benefits issue goes under § 408.147(c), not (c).
/-- A supplemental income benefits issue the claimant wins. -/
def sibWon : Issue :=
  { subject := .incomeEligibility, supplemental := true, outcome := .judgmentForClaimant }

#guard !s221cLiable [sibWon] && s147c [sibWon] 5_000_00 == 5_000_00
#guard s221d factors && !s221d [.timeAndLabor, .skill]
#guard s221ePeriodic true true && s221eMayCommute true false && s221eMayCommute false true
#guard s221fReaches .ordinary && !s221fReaches .carrierJudicialReview
#guard s221h true && !s221h false

/-- A death claim the carrier has admitted and tendered in writing. -/
def admitted : Tender :=
  { fatalInjury := true, admitsAllIssues := true, tendersMaximum := true,
    tenderInWriting := true, whilePendingBeforeDivision := true }

#guard s221g admitted && !allowable { quarter with tender := admitted }
#guard !s221g { admitted with whilePendingBeforeDivision := false }
#guard !s221g { admitted with tenderInWriting := false }
#guard !s221g { admitted with fatalInjury := false }
#guard s221g { admitted with fatalInjury := false, lifetimeIncomeBenefit := true }

/-- **An ordinary fee that may be allowed is at most a quarter of the
recovery.** (i). -/
theorem ordinary_capped (f : Fee) (h : allowable f = true) (hr : f.route = .ordinary) :
    4 * f.amount ≤ f.recovery := by
  simp [allowable, s221i, hr] at h
  exact h.2

/-- **A carrier's appeal that the claimant loses on every issue costs it no fee
under (c).** -/
theorem lost_issues_no_award (issues : List Issue)
    (h : ∀ i ∈ issues, i.outcome = .judgmentForCarrier) :
    s221cLiable issues = false ∧ s221cAward issues = 0 := by
  have hc : ∀ i ∈ issues, s221cCounts i = false := by
    intro i hi; simp [s221cCounts, h i hi, Outcome.prevailed]
  have hf : issues.filter s221cCounts = [] := by
    rw [List.filter_eq_nil_iff]; intro i hi; simp [hc i hi]
  refine ⟨?_, ?_⟩
  · unfold s221cLiable; rw [List.any_eq_false]; intro i hi; simp [hc i hi]
  · simp [s221cAward, hf]

/-- **(c) and § 408.147(c) apportion differently.** On the same two issues, one
won and one lost, (c) awards the won issue's fee only, and § 408.147(c), had
they concerned supplemental income benefits, all that was incurred. -/
theorem apportionment_differs :
    s221cAward [{ subject := .incomeAmount, outcome := .judgmentForClaimant, fee := 3_000_00 },
        { subject := .incomeEligibility, outcome := .judgmentForCarrier, fee := 2_000_00 }]
      = 3_000_00 ∧
    s147c [{ subject := .incomeAmount, supplemental := true, outcome := .judgmentForClaimant },
        { subject := .incomeEligibility, supplemental := true, outcome := .judgmentForCarrier }]
        5_000_00
      = 5_000_00 := by decide

/-! ## 2. § 409.021: initiation of benefits and contest of compensability -/

/-- (f): who the carrier is, for when it receives notice. -/
inductive CarrierKind where
  /-- An insurance company. -/
  | insurer
  | certifiedSelfInsurer
  /-- "a political subdivision that self-insures under Section 504.011, either
  individually or through an interlocal agreement". -/
  | selfInsuredSubdivision
  deriving DecidableEq, Repr

/-- The days on which notice reached each. -/
structure Receipt where
  /-- The carrier, self-insurer or subdivision itself. -/
  carrier : Option Day := none
  /-- The self-insurer's "qualified claims servicing contractor", or the
  subdivision's "intergovernmental risk pool or other entity responsible for
  administering the claim". -/
  administrator : Option Day := none
  deriving DecidableEq, Repr

/-- (f), in both the subsections of that letter added in 2003. Chapter 939:
"'written notice' to a certified self-insurer occurs only on written notice to
the qualified claims servicing contractor". Chapter 1100: "(1) a certified
self-insurer receives notice on the date the qualified claims servicing
contractor ... receives notice; and (2) a political subdivision that
self-insures ... receives notice on the date the intergovernmental risk pool or
other entity responsible for administering the claim ... receives notice."
The two agree on self-insurers and only one speaks of subdivisions, so both are
applied (Gov't Code § 311.025(b)). The day the carrier receives notice. -/
def s021f (kind : CarrierKind) (r : Receipt) : Option Day :=
  match kind with
  | .insurer => r.carrier
  | .certifiedSelfInsurer | .selfInsuredSubdivision => r.administrator

/-- (a)(2): the notice of refusal. -/
structure Refusal where
  sent : Day
  inWriting : Bool := true
  toDivision : Bool := true
  toEmployee : Bool := true
  /-- (A): "the right to request a benefit review conference". -/
  advisesConference : Bool := true
  /-- (B): "the means to obtain additional information from the division". -/
  advisesInformation : Bool := true
  deriving DecidableEq, Repr

def Refusal.complete (n : Refusal) : Bool :=
  n.inWriting && n.toDivision && n.toEmployee && n.advisesConference && n.advisesInformation

/-- (a-3)'s notice of investigation. -/
structure InvestigationNotice where
  sent : Day
  toEmployee : Bool := true
  toDivision : Bool := true
  /-- "describes all steps taken by the insurance carrier to investigate the
  injury before the notice was given". -/
  describesSteps : Bool := true
  /-- "and the evidence the carrier reasonably believes is necessary to complete
  its investigation". -/
  describesEvidenceNeeded : Bool := true
  deriving DecidableEq, Repr

/-- What the carrier knew and did about one injury. -/
structure Handling where
  /-- The day it received written notice of the injury (`s021f`). -/
  received : Day
  /-- (a)(1): the day it began "the payment of benefits as required". -/
  paymentBegun : Option Day := none
  refusal : Option Refusal := none
  /-- (a-2): "has accepted the claim as a compensable injury". -/
  accepted : Bool := false
  /-- (a-2): income or death benefits have accrued. -/
  benefitsAccrued : Bool := true
  /-- (a-2): they "will be paid by the insurance carrier when the benefits
  accrue and are due". -/
  willPayWhenDue : Bool := false
  /-- (a-3): a disability or death "for which a presumption is claimed to be
  applicable under Subchapter B, Chapter 607, Government Code". -/
  presumptionClaimed : Bool := false
  investigation : Option InvestigationNotice := none
  /-- § 409.022(d-1): the day it sent the employee the refusal notice with the
  statements § 409.022(d) requires, for an officer's, technician's or
  firefighter's presumption claim. -/
  presumptionRefusalSent : Option Day := none
  deriving DecidableEq, Repr

/-- (a): "Not later than the 15th day after the date on which an insurance
carrier receives written notice of an injury". -/
def day15 (holiday : Holidays) (received : Day) : Day := periodEnd holiday received 15

/-- (a)(1)–(2): payment begun, or a complete refusal notice, by that day. -/
def s021aDone (holiday : Holidays) (h : Handling) : Bool :=
  h.paymentBegun.any (· ≤ day15 holiday h.received) ||
  h.refusal.any (fun n => n.complete && n.sent ≤ day15 holiday h.received)

/-- (a-2): "An insurance carrier is not required to comply with Subsection (a)
if the insurance carrier has accepted the claim as a compensable injury and
income or death benefits have not yet accrued but will be paid ... when the
benefits accrue and are due." -/
def s021a2 (h : Handling) : Bool := h.accepted && !h.benefitsAccrued && h.willPayWhenDue

/-- (a-3)'s notice as far as the employee goes: provided to the employee, with
both descriptions, "not later than the 15th day after the date on which the
insurance carrier received written notice". -/
def InvestigationNotice.toEmployeeAsRequired (holiday : Holidays) (received : Day)
    (n : InvestigationNotice) : Bool :=
  n.toEmployee && n.describesSteps && n.describesEvidenceNeeded &&
  n.sent ≤ day15 holiday received

/-- (a-3): a presumption is claimed, and by the 15th day "the employee and the
division" have the investigation notice. -/
def s021a3 (holiday : Holidays) (h : Handling) : Bool :=
  h.presumptionClaimed && h.investigation.any (fun n =>
    n.toDivision && n.toEmployeeAsRequired holiday h.received)

/-- Is (a) complied with, or does it not apply? -/
def s021aMet (holiday : Holidays) (h : Handling) : Bool :=
  s021a2 h || s021a3 holiday h || s021aDone holiday h

/-- § 409.022(d-1): "An insurance carrier has not committed an administrative
violation under Section 409.021 if the carrier has sent notice to the employee
as required by Subsection (d) of this section or Section 409.021(a-3)." **A
choice:** (d) asks for content, not a time, so a late (d) notice still excuses
(`CaseLaw.latePresumptionRefusal`). **A choice:** (d-1) speaks of notice "to the
employee", so an (a-3) notice the employee got in time and in full excuses even
if the division did not get its copy (`CaseLaw.excuseWithoutDivisionCopy`). -/
def s022d1 (holiday : Holidays) (h : Handling) : Bool :=
  h.presumptionClaimed && (h.presumptionRefusalSent.isSome ||
    h.investigation.any (·.toEmployeeAsRequired holiday h.received))

/-- (e): "An insurance carrier commits an administrative violation if the
insurance carrier does not initiate payments or file a notice of refusal as
required by this section." (a-1) sends a failure under (a) here. -/
def s021e (holiday : Holidays) (h : Handling) : Bool :=
  !s021aMet holiday h && !s022d1 holiday h

/-- (b): "An insurance carrier shall notify the division in writing of the
initiation of income or death benefit payments in the manner prescribed by
commissioner rules." -/
def s021b (initiated notifiedInWriting asPrescribed : Bool) : Bool :=
  !initiated || (notifiedInWriting && asPrescribed)

/-- (c): the last day to contest, "on or before the 60th day after the date on
which the insurance carrier is notified of the injury". **A choice:** (c) says
"notified", not "written notice", so the day is that of notice in any form
(`CaseLaw.notifiedMustBeWritten`). -/
def day60 (holiday : Holidays) (notified : Day) : Day := periodEnd holiday notified 60

/-- (c): "If an insurance carrier does not contest the compensability of an
injury on or before the 60th day ... the insurance carrier waives its right to
contest compensability." Whether by day `asOf` the right is waived. Payment is
no argument: "The initiation of payments by an insurance carrier does not
affect the right of the insurance carrier to continue to investigate or deny the
compensability of an injury during the 60-day period." -/
def s021c (holiday : Holidays) (notified asOf : Day) (contested : Option Day) : Bool :=
  day60 holiday notified < asOf && !contested.any (· ≤ day60 holiday notified)

/-- What a later dispute is about. -/
inductive Dispute where
  | compensability | extentOfInjury
  deriving DecidableEq, Repr

/-- (c) waives the "right to contest compensability". It does not reach a
dispute over the extent of the injury (`CaseLaw.waiverReachesExtent_ruling`). -/
def waiverBars : Dispute → Bool
  | .compensability => true
  | .extentOfInjury => false

/-- (d): "An insurance carrier may reopen the issue of the compensability of an
injury if there is a finding of evidence that could not reasonably have been
discovered earlier." -/
def s021d (newEvidenceFound : Bool) : Bool := newEvidenceFound

/-- (c) and (d) together: may the carrier raise this dispute on day `asOf`,
having not contested before? **A choice:** (d) reaches a right waived under (c)
(`CaseLaw.reopenAfterWaiver`). -/
def mayRaise (holiday : Holidays) (d : Dispute) (notified asOf : Day) (newEvidence : Bool) :
    Bool :=
  !waiverBars d || asOf ≤ day60 holiday notified || s021d newEvidence

/-- (j): "Each insurance carrier shall establish a single point of contact in
the carrier's office for an injured employee for whom the carrier receives a
notice of injury." -/
def s021j (receivedNotice hasSingleContact : Bool) : Bool := !receivedNotice || hasSingleContact

/-- Written notice on Monday 3 March 2025. -/
def monday : Handling := { received := date 2025 3 3 }

#guard s021f .insurer { carrier := some (date 2025 3 3) } == some (date 2025 3 3)
#guard s021f .certifiedSelfInsurer { carrier := some (date 2025 3 3) } == none
#guard s021f .selfInsuredSubdivision
  { carrier := some (date 2025 3 3), administrator := some (date 2025 3 10) }
    == some (date 2025 3 10)
#guard day15 noHolidays (date 2025 3 3) == date 2025 3 18
-- Friday 7 March plus 15 is Saturday the 22nd, so Monday the 24th.
#guard day15 noHolidays (date 2025 3 7) == date 2025 3 24
#guard !s021e noHolidays { monday with paymentBegun := some (date 2025 3 18) }
#guard s021e noHolidays { monday with paymentBegun := some (date 2025 3 19) }
#guard !s021e noHolidays { monday with refusal := some { sent := date 2025 3 18 } }
#guard s021e noHolidays { monday with
  refusal := some { sent := date 2025 3 18, advisesConference := false } }
#guard !s021e noHolidays { monday with
  accepted := true, benefitsAccrued := false, willPayWhenDue := true }
#guard s021e noHolidays { monday with accepted := true, willPayWhenDue := true }
#guard !s021e noHolidays { monday with
  presumptionClaimed := true, investigation := some { sent := date 2025 3 18 } }
#guard s021e noHolidays { monday with
  presumptionClaimed := true, investigation := some { sent := date 2025 3 19 } }
#guard s021e noHolidays { monday with investigation := some { sent := date 2025 3 18 } }
#guard !s021e noHolidays { monday with
  presumptionClaimed := true, presumptionRefusalSent := some (date 2025 4 30) }
-- The employee had the (a-3) notice, the division did not: (a) is not met, but
-- (d-1) excuses the violation.
#guard !s021aMet noHolidays { monday with
  presumptionClaimed := true, investigation := some { sent := date 2025 3 18, toDivision := false } }
#guard !s021e noHolidays { monday with
  presumptionClaimed := true, investigation := some { sent := date 2025 3 18, toDivision := false } }
#guard s021e noHolidays { monday with
  presumptionClaimed := true, investigation := some { sent := date 2025 3 18, toEmployee := false } }
#guard s021b false false false && !s021b true false true && s021b true true true
-- Notified 3 March 2025: the 60th day is Friday 2 May.
#guard day60 noHolidays (date 2025 3 3) == date 2025 5 2
#guard !s021c noHolidays (date 2025 3 3) (date 2025 6 1) (some (date 2025 5 2))
#guard s021c noHolidays (date 2025 3 3) (date 2025 6 1) (some (date 2025 5 3))
#guard s021c noHolidays (date 2025 3 3) (date 2025 5 3) none
#guard !s021c noHolidays (date 2025 3 3) (date 2025 5 2) none
-- Notified Wednesday 5 March: the 60th day is Sunday 4 May, so Monday the 5th.
#guard day60 noHolidays (date 2025 3 5) == date 2025 5 5
#guard mayRaise noHolidays .compensability (date 2025 3 3) (date 2025 5 2) false
#guard !mayRaise noHolidays .compensability (date 2025 3 3) (date 2025 5 5) false
#guard mayRaise noHolidays .compensability (date 2025 3 3) (date 2025 5 5) true
#guard mayRaise noHolidays .extentOfInjury (date 2025 3 3) (date 2025 5 5) false
#guard s021j false false && !s021j true false

/-- **A late payment is a violation but waives nothing** (a-1): paid on the 16th
day, the carrier has violated § 409.021 and may still contest on the 60th. -/
theorem late_payment_violates_but_does_not_waive :
    s021e noHolidays { monday with paymentBegun := some (date 2025 3 19) } = true ∧
    mayRaise noHolidays .compensability (date 2025 3 3) (date 2025 5 2) false = true := by decide

/-- **A contest on or before the 60th day is never waived**, whenever asked. -/
theorem timely_contest_not_waived (holiday : Holidays) (notified asOf c : Day)
    (h : c ≤ day60 holiday notified) : s021c holiday notified asOf (some c) = false := by
  simp [s021c, h]

/-- **The carrier has at least the full 60 days.** -/
theorem day60_not_before_60th (holiday : Holidays) (d : Day) : d.plus 60 ≤ day60 holiday d :=
  Day.le_rollPast _ _ _

/-! ## 3. § 410.251: who may seek judicial review -/

/-- The appeals panel's decision. -/
inductive PanelDecision where
  | notYet
  | issued
  /-- § 410.204(c): the panel issued none in time, so "the decision of the
  administrative law judge becomes final and is the final decision of the
  appeals panel". -/
  | deemed
  deriving DecidableEq, Repr

structure Party where
  /-- "has exhausted its administrative remedies under this subtitle": undefined
  here, a finding. -/
  exhausted : Bool
  /-- "is aggrieved by a final decision" -/
  aggrieved : Bool
  decision : PanelDecision
  deriving DecidableEq, Repr

/-- § 410.251: "A party that has exhausted its administrative remedies under
this subtitle and that is aggrieved by a final decision of the appeals panel may
seek judicial review under this subchapter and Subchapter G, if applicable." -/
def s251 (p : Party) : Bool := p.exhausted && p.aggrieved && p.decision != .notYet

/-- The day H.B. 2061 (2017) took effect. -/
def hb2061 : Day := date 2017 9 1

/-- § 410.253(b): "A party may not seek judicial review under Section 410.251
unless the party has provided the copy of the petition to the division under
Subsection (a)(3)." For a petition filed before September 1, 2017 the words
were "written notice of the suit". -/
def s253b (petitionFiled : Day) (copyOfPetition writtenNotice : Bool) : Bool :=
  if hb2061 ≤ petitionFiled then copyOfPetition else writtenNotice || copyOfPetition

/-- How review is conducted. -/
inductive Manner where
  /-- Subchapter G: a trial, the appealing party bearing the burden. -/
  | subchapterG
  /-- § 410.255: as under the Administrative Procedure Act, "governed by the
  substantial evidence rule". -/
  | substantialEvidence
  deriving DecidableEq, Repr

/-- "and Subchapter G, if applicable": § 410.301(a) gives G the issues of
"compensability or eligibility for or the amount of income or death benefits",
and § 410.255(a) sends "all issues other than those" elsewhere. -/
def manner (s : Subject) : Manner := if s.named then .subchapterG else .substantialEvidence

#guard s251 { exhausted := true, aggrieved := true, decision := .issued }
#guard s251 { exhausted := true, aggrieved := true, decision := .deemed }
#guard !s251 { exhausted := true, aggrieved := true, decision := .notYet }
#guard !s251 { exhausted := false, aggrieved := true, decision := .issued }
#guard !s251 { exhausted := true, aggrieved := false, decision := .issued }
#guard s253b (date 2017 8 31) false true && !s253b (date 2017 9 1) false true
#guard manner .deathAmount == .subchapterG && manner .other == .substantialEvidence

/-- **Every issue has exactly one manner of review**, G for the named subjects. -/
theorem manner_subchapterG_iff (s : Subject) : manner s = .subchapterG ↔ s.named = true := by
  cases s <;> decide

/-! ## 4. § 410.258: notice to the division of a proposed judgment or settlement -/

/-- The two texts. -/
inductive Version where
  /-- "any proposed judgment or settlement made by the parties to the
  proceeding, including a proposed default judgment". -/
  | former
  /-- As amended by H.B. 2061. -/
  | v2017
  deriving DecidableEq, Repr

/-- By the day the proceeding was initiated (H.B. 2061, § 4). -/
def versionOf (initiated : Day) : Version := if hb2061 ≤ initiated then .v2017 else .former

/-- What is proposed. -/
inductive Proposal where
  | settlement | agreedJudgment | defaultJudgment
  /-- A judgment neither agreed nor by default: on a verdict, say. -/
  | otherJudgment
  deriving DecidableEq, Repr

/-- The proposals (a-1) and (a-2) name: "the proposed settlement or proposed
agreed judgment". -/
def Proposal.agreed (k : Proposal) : Bool := k == .settlement || k == .agreedJudgment

structure Filing where
  /-- The day the proceeding was initiated. -/
  initiated : Day
  kind : Proposal
  /-- The day "the court is scheduled to enter the judgment or approve the
  settlement". -/
  scheduled : Day
  /-- The day "the party who initiated" the proceeding filed the proposal with
  the division. -/
  filed : Option Day := none
  /-- (a-1): the terms, "including all payments to be made", are described in
  the proposal itself. -/
  termsDescribed : Bool := true
  /-- (a-1): the day the separate document was filed. -/
  documentFiled : Option Day := none
  /-- The proposal went "by certified mail, return receipt requested". -/
  certifiedMail : Bool := false
  /-- So did the separate document. -/
  documentCertifiedMail : Bool := false
  /-- (b): the "date of receipt of the proposed judgment or settlement". -/
  received : Option Day := none
  deriving DecidableEq, Repr

/-- (a): which proposals must be filed. Now "any proposed judgment or
settlement, including a proposed default judgment or proposed agreed judgment".
**A choice:** in the former text "made by the parties to the proceeding" reaches
judgments too, so not a contested one (`CaseLaw.formerContestedJudgment`). -/
def filingRequired (v : Version) (k : Proposal) : Bool :=
  match v with
  | .v2017 => true
  | .former => k != .otherJudgment

/-- (a): "not later than the 30th day before the date on which the court is
scheduled to enter the judgment or approve the settlement". **A choice:** when
that day is closed the last day is the open day before, so the division never
has less than 30 days (`CaseLaw.countedBackWeekend`). -/
def lastFiling (holiday : Holidays) (scheduled : Day) : Day :=
  (scheduled.minus 30).rollBack (closed holiday)

def s258a (holiday : Holidays) (f : Filing) : Bool :=
  f.filed.any (· ≤ lastFiling holiday f.scheduled)

/-- (a-1): is the separate document owed? -/
def documentNeeded (f : Filing) : Bool :=
  versionOf f.initiated == .v2017 && f.kind.agreed && !f.termsDescribed

/-- (a-1): "the party must also file with the division at the time of filing the
proposed settlement or proposed agreed judgment a separate document that fully
describes the terms". -/
def s258a1 (f : Filing) : Bool :=
  !documentNeeded f || (f.documentFiled.isSome && f.documentFiled == f.filed)

/-- (a-2): "The proposed settlement or proposed agreed judgment and any separate
document described by Subsection (a-1) must be mailed to the division by
certified mail, return receipt requested." Before September 1, 2017: "The
proposed judgment or settlement must be mailed ...". -/
def s258a2 (f : Filing) : Bool :=
  match versionOf f.initiated with
  | .former => f.certifiedMail
  | .v2017 =>
    !f.kind.agreed || (f.certifiedMail && (!documentNeeded f || f.documentCertifiedMail))

/-- (a-3): "The separate document filed with the division under Subsection (a-1)
is not subject to disclosure under Chapter 552, Government Code." `true`: this
subsection leaves the paper open to a Chapter 552 request. -/
def s258a3 (isSeparateDocument : Bool) : Bool := !isSeparateDocument

/-- (b): "The division may intervene ... not later than the 30th day after the
date of receipt". The last day. -/
def lastIntervention (holiday : Holidays) (received : Day) : Day := periodEnd holiday received 30

def s258b (holiday : Holidays) (received intervened : Day) : Bool :=
  intervened ≤ lastIntervention holiday received

/-- (c), second sentence: "If the commissioner determines that the proposal is
not in compliance with the law, the division may intervene as a matter of right
... not later than the 30th day after the date of receipt". -/
def s258cAsOfRight (holiday : Holidays) (notInCompliance : Bool) (received intervened : Day) :
    Bool :=
  notInCompliance && s258b holiday received intervened

/-- (c), last sentence: "The court may limit the extent of the division's
intervention to providing the information described by Subsection (e)." Whether
the division may do more than inform the court. -/
def s258cMayDoMore (courtLimitsIt : Bool) : Bool := !courtLimitsIt

/-- (d), first clause, word for word: "If the division does not intervene before
the 31st day after the date of receipt". -/
def noInterventionBefore31st (received : Day) (intervened : Option Day) : Bool :=
  !intervened.any (· < received.plus 31)

/-- What the court did. -/
structure Action where
  /-- The day it entered the judgment or approved the settlement. -/
  entered : Day
  /-- The day the division intervened, if it did. -/
  intervened : Option Day := none
  /-- (d): "the court determines that the proposed judgment or settlement is in
  compliance with all appropriate provisions of the law". -/
  foundCompliant : Bool := true
  /-- (e): "The court shall give full consideration to the information provided
  by the commissioner". -/
  fullConsideration : Bool := false
  deriving DecidableEq, Repr

/-- Did the division intervene in time? **A choice:** (d)'s "before the 31st
day" follows (b)'s period, extended when its 30th day is closed
(`CaseLaw.interventionWeekend`). -/
def intervenedInTime (holiday : Holidays) (f : Filing) (a : Action) : Bool :=
  match f.received, a.intervened with
  | some r, some i => s258b holiday r i
  | _, _ => false

/-- (d): "If the division does not intervene before the 31st day after the date
of receipt ..., the court shall enter the judgment or approve the settlement if
the court determines that the proposed judgment or settlement is in
compliance". `true`: on the day of the action the division's time has run
without it and the court must act. -/
def s258dShallEnter (holiday : Holidays) (f : Filing) (a : Action) : Bool :=
  f.received.any (fun r => lastIntervention holiday r < a.entered) &&
  !intervenedInTime holiday f a && a.foundCompliant

/-- (e): "If the division intervenes in the proceeding, the commissioner shall
inform the court of each reason the commissioner believes the proposed judgment
or settlement is not in compliance with the law. The court shall give full
consideration to the information provided by the commissioner before entering a
judgment or approving a settlement." `true`: (e) was not breached. **A choice:**
(e) sets no time for the intervention, so it also reaches one made after (b)'s
30 days (on motion under § 410.254, say) and by the day the court acts
(`CaseLaw.lateInterventionConsidered`). -/
def s258e (a : Action) : Bool :=
  !a.intervened.any (· ≤ a.entered) || a.fullConsideration

/-- The requirements (f) looks to. Where (a) asks no filing there are none.
**A choice:** without a timely intervention by the day of entry, entry before
the division's time has run does not comply
(`CaseLaw.entryBeforeWindowCloses`). -/
def complied (holiday : Holidays) (f : Filing) (a : Action) : Bool :=
  !filingRequired (versionOf f.initiated) f.kind ||
  (s258a holiday f && s258a1 f && s258a2 f && s258e a &&
    match f.received with
    | none => false
    | some r =>
      (intervenedInTime holiday f a && a.intervened.any (· ≤ a.entered)) ||
      (lastIntervention holiday r < a.entered && a.foundCompliant))

/-- (f): "A judgment entered or settlement approved without complying with the
requirements of this section is void." -/
def s258f (holiday : Holidays) (f : Filing) (a : Action) : Bool := !complied holiday f a

/-- An agreed judgment in a suit filed in 2025, to be entered 2 July. -/
def agreedFiling : Filing :=
  { initiated := date 2025 1 6, kind := .agreedJudgment, scheduled := date 2025 7 2,
    filed := some (date 2025 6 2), certifiedMail := true, received := some (date 2025 6 5) }

#guard versionOf (date 2017 8 31) == .former && versionOf (date 2017 9 1) == .v2017
#guard filingRequired .v2017 .otherJudgment && !filingRequired .former .otherJudgment
#guard lastFiling noHolidays (date 2025 7 2) == date 2025 6 2
-- 30 days before Monday 2 June 2025 is Saturday 3 May: Friday the 2nd.
#guard lastFiling noHolidays (date 2025 6 2) == date 2025 5 2
#guard s258a noHolidays agreedFiling
#guard !s258a noHolidays { agreedFiling with filed := some (date 2025 6 3) }
#guard s258a1 agreedFiling
#guard !s258a1 { agreedFiling with termsDescribed := false }
#guard s258a1 { agreedFiling with termsDescribed := false, documentFiled := some (date 2025 6 2) }
#guard !s258a1 { agreedFiling with termsDescribed := false, documentFiled := some (date 2025 6 3) }
#guard s258a2 agreedFiling && !s258a2 { agreedFiling with certifiedMail := false }
#guard !s258a2 { agreedFiling with termsDescribed := false }
#guard s258a2 { agreedFiling with kind := .defaultJudgment, certifiedMail := false }
#guard !s258a2 { agreedFiling with
  initiated := date 2016 1 4, kind := .defaultJudgment, certifiedMail := false }
#guard !s258a3 true && s258a3 false
-- Received Thursday 5 June: the 30th day is Saturday 5 July, so Monday the 7th.
#guard lastIntervention noHolidays (date 2025 6 5) == date 2025 7 7
#guard s258b noHolidays (date 2025 6 5) (date 2025 7 7)
#guard !s258b noHolidays (date 2025 6 5) (date 2025 7 8)
#guard s258cAsOfRight noHolidays true (date 2025 6 5) (date 2025 6 20)
#guard !s258cAsOfRight noHolidays false (date 2025 6 5) (date 2025 6 20)
#guard !s258cMayDoMore true && s258cMayDoMore false
#guard noInterventionBefore31st (date 2025 6 5) (some (date 2025 7 6))
#guard !noInterventionBefore31st (date 2025 6 5) (some (date 2025 7 5))
#guard s258dShallEnter noHolidays agreedFiling { entered := date 2025 7 8 }
#guard !s258dShallEnter noHolidays agreedFiling { entered := date 2025 7 8, foundCompliant := false }
#guard !s258dShallEnter noHolidays agreedFiling { entered := date 2025 7 7 }
#guard !s258f noHolidays agreedFiling { entered := date 2025 7 8 }
#guard s258f noHolidays agreedFiling { entered := date 2025 7 2 }
#guard s258f noHolidays { agreedFiling with filed := none } { entered := date 2025 7 8 }
#guard s258e { entered := date 2025 6 30 }
-- An intervention after the 30 days, before entry: (e) still applies.
#guard !s258e { entered := date 2025 7 20, intervened := some (date 2025 7 10) }
#guard s258f noHolidays agreedFiling
  { entered := date 2025 7 20, intervened := some (date 2025 7 10) }
#guard !s258f noHolidays agreedFiling
  { entered := date 2025 7 20, intervened := some (date 2025 7 10), fullConsideration := true }
#guard s258f noHolidays agreedFiling
  { entered := date 2025 6 30, intervened := some (date 2025 6 20) }
#guard !s258f noHolidays agreedFiling
  { entered := date 2025 6 30, intervened := some (date 2025 6 20), fullConsideration := true }
-- A contested judgment in an old suit was outside (a), so (f) does not reach it.
#guard !s258f noHolidays
  { initiated := date 2016 1 4, kind := .otherJudgment, scheduled := date 2017 10 2 }
  { entered := date 2017 10 2 }

/-- **Filed late, the judgment is void** wherever (a) asked for the filing,
whatever the court did. (a), (f). -/
theorem late_filing_void (holiday : Holidays) (f : Filing) (a : Action)
    (h : filingRequired (versionOf f.initiated) f.kind = true) (hl : s258a holiday f = false) :
    s258f holiday f a = true := by
  simp [s258f, complied, h, hl]

/-- **A judgment entered after an intervention the court did not fully consider
is void** wherever (a) asked for the filing, however late the intervention (on
the reading of (e) here). -/
theorem unconsidered_intervention_void (holiday : Holidays) (f : Filing) (a : Action)
    (h : filingRequired (versionOf f.initiated) f.kind = true)
    (hi : a.intervened.any (· ≤ a.entered) = true) (hc : a.fullConsideration = false) :
    s258f holiday f a = true := by
  have he : s258e a = false := by
    unfold s258e; rw [hi, hc]; rfl
  simp [s258f, complied, h, he]

/-- **The division may always intervene through the 30th day.** -/
theorem intervention_by_30th (holiday : Holidays) (r i : Day) (h : i ≤ r.plus 30) :
    s258b holiday r i = true := by
  have key : i ≤ lastIntervention holiday r := Nat.le_trans h (Day.le_rollPast _ _ _)
  simp [s258b, key]

/-- **When the 30th day is a Saturday, (b) as extended and (d)'s words part**:
an intervention the following Monday is in time under (b) with Gov't Code
§ 311.014(b), yet the division "does not intervene before the 31st day". -/
theorem extended_intervention_against_31st :
    s258b noHolidays (date 2025 6 5) (date 2025 7 7) = true ∧
    noInterventionBefore31st (date 2025 6 5) (some (date 2025 7 7)) = true := by decide

/-! ## 5. § 417.001: third-party liability and subrogation -/

/-- (a): who sues. -/
inductive Claimant where
  | employee | legalBeneficiary | other
  deriving DecidableEq, Repr

/-- (a): "An employee or legal beneficiary may seek damages from a third party
who is or becomes liable to pay damages for an injury or death that is
compensable under this subtitle and may also pursue a claim for workers'
compensation benefits". Neither remedy is an election against the other. -/
def s001a (who : Claimant) (compensable thirdPartyLiable : Bool) : Bool :=
  who != .other && compensable && thirdPartyLiable

structure Subrogation where
  /-- (b): "If a benefit is claimed by an injured employee or a legal
  beneficiary". -/
  benefitClaimed : Bool := true
  /-- "total benefits paid ... by the carrier", medical benefits included
  (§ 401.011(5)). -/
  paid : Cents
  /-- "or assumed": benefits owed and not yet paid. -/
  assumed : Cents := 0
  /-- "the amount by which the court reduces the judgment based on the
  percentage of responsibility determined by the trier of fact under Section
  33.003, Civil Practice and Remedies Code, attributable to the employer".
  Zero where no judgment was so reduced. -/
  employerReduction : Cents := 0
  deriving DecidableEq, Repr

/-- (b), first sentence: "the insurance carrier is subrogated to the rights of
the injured employee and may enforce the liability of the third party in the
name of the injured employee or the legal beneficiary." -/
def s001bSubrogated (s : Subrogation) : Bool := s.benefitClaimed

/-- (b), second sentence: the interest "is limited to the amount of the total
benefits paid or assumed by the carrier ..., less the amount by which the court
reduces the judgment" for the employer's share; never below zero. "Assumed"
reaches future benefits (`CaseLaw.assumedReachesFuture_ruling`). -/
def s001bInterest (s : Subrogation) : Cents :=
  if s001bSubrogated s then s.paid + s.assumed - s.employerReduction else 0

/-- How a third-party recovery the carrier makes is divided. -/
structure Split where
  toCarrier : Cents
  toCosts : Cents
  toClaimant : Cents
  deriving DecidableEq, Repr

/-- (b): "If the recovery is for an amount greater than the amount of the
insurance carrier's subrogation interest, the insurance carrier shall: (1)
reimburse itself and pay the costs from the amount recovered; and (2) pay the
remainder of the amount recovered to the injured employee or the legal
beneficiary." A recovery no greater goes to the carrier first
(`CaseLaw.carrierTakesFirstMoney_ruling`). **A choice:** the carrier is
reimbursed before the costs; the claimant's share is the same either way.
`recovery` is the part belonging to the employee or beneficiary. `toCarrier` is
the carrier's whole benefit from the recovery. The part set against benefits not
yet paid is not cash to the carrier: under § 417.002(b) it is advanced to the
claimant and credited against future benefits (not modelled). -/
def s001bSplit (s : Subrogation) (recovery costs : Cents) : Split :=
  let back := min recovery (s001bInterest s)
  let spent := min costs (recovery - back)
  ⟨back, spent, recovery - back - spent⟩

/-- Who holds the rights for a benefit. -/
inductive Holder where
  | insuranceCarrier | division
  deriving DecidableEq, Repr

/-- (c): "If a claimant receives benefits from the subsequent injury fund, the
division is: (1) considered to be the insurance carrier under this section for
purposes of those benefits; (2) subrogated to the rights of the claimant; and
(3) entitled to reimbursement in the same manner as the insurance carrier." -/
def s001c (fromSubsequentInjuryFund : Bool) : Holder :=
  if fromSubsequentInjuryFund then .division else .insuranceCarrier

/-- Where money recovered goes. -/
inductive Destination where
  /-- "to the comptroller for deposit to the credit of the subsequent injury
  fund". -/
  | subsequentInjuryFund
  | keptByCarrier
  deriving DecidableEq, Repr

/-- (d): "The division shall remit money recovered under this section to the
comptroller for deposit to the credit of the subsequent injury fund." -/
def s001d : Holder → Destination
  | .division => .subsequentInjuryFund
  | .insuranceCarrier => .keptByCarrier

/-- $40,000 paid and $10,000 more owed, with $5,000 taken off the judgment for
the employer's share. -/
def carrier45 : Subrogation :=
  { paid := 40_000_00, assumed := 10_000_00, employerReduction := 5_000_00 }

#guard s001a .legalBeneficiary true true && !s001a .other true true
#guard !s001a .employee false true && !s001a .employee true false
#guard s001bSubrogated carrier45 && !s001bSubrogated { carrier45 with benefitClaimed := false }
#guard s001bInterest carrier45 == 45_000_00
#guard s001bInterest { carrier45 with employerReduction := 60_000_00 } == 0
#guard s001bSplit carrier45 100_000_00 3_000_00 == ⟨45_000_00, 3_000_00, 52_000_00⟩
#guard s001bSplit carrier45 30_000_00 3_000_00 == ⟨30_000_00, 0, 0⟩
#guard s001bSplit carrier45 46_000_00 3_000_00 == ⟨45_000_00, 1_000_00, 0⟩
#guard s001d (s001c true) == .subsequentInjuryFund && s001d (s001c false) == .keptByCarrier

/-- **Every cent recovered goes somewhere, once.** -/
theorem split_accounts_for_all (s : Subrogation) (recovery costs : Cents) :
    (s001bSplit s recovery costs).toCarrier + (s001bSplit s recovery costs).toCosts
      + (s001bSplit s recovery costs).toClaimant = recovery := by
  have key : ∀ a b c : Nat,
      min a b + min c (a - min a b) + (a - min a b - min c (a - min a b)) = a := by omega
  exact key _ _ _

/-- **The carrier never takes more than its interest**, and never more than was
paid or assumed. -/
theorem carrier_limited (s : Subrogation) (recovery costs : Cents) :
    (s001bSplit s recovery costs).toCarrier ≤ s001bInterest s ∧
    s001bInterest s ≤ s.paid + s.assumed := by
  refine ⟨Nat.min_le_right _ _, ?_⟩
  unfold s001bInterest; split
  · exact Nat.sub_le _ _
  · exact Nat.zero_le _

/-- **The claimant takes nothing free of the carrier's claim until the carrier is
whole** (`toCarrier` includes any credit against future benefits). -/
theorem claimant_after_carrier (s : Subrogation) (recovery costs : Cents)
    (h : recovery ≤ s001bInterest s) : (s001bSplit s recovery costs).toClaimant = 0 := by
  have key : ∀ a b c : Nat, a ≤ b → a - min a b - min c (a - min a b) = 0 := by omega
  exact key _ _ _ h

/-! ## 6. Citations -/

def cites : List (Code × String) :=
  [(.LA, "401.011"), (.LA, "407.061"), (.LA, "408.147"), (.LA, "408.221"), (.LA, "408.222"),
   (.LA, "409.021"), (.LA, "409.022"), (.LA, "409.023"), (.LA, "409.024"), (.LA, "410.204"), (.LA, "410.251"), (.LA, "410.252"), (.LA, "410.253"),
   (.LA, "410.254"), (.LA, "410.255"), (.LA, "410.256"), (.LA, "410.257"), (.LA, "410.258"),
   (.LA, "410.301"), (.LA, "410.302"), (.LA, "410.303"), (.LA, "417.001"), (.LA, "417.002"), (.LA, "417.003"),
   (.LA, "417.004"), (.CP, "33.003"), (.GV, "311.014"), (.GV, "311.025")]

#guard citesExist cites

/-! ## 7. Open questions -/

namespace CaseLaw

/-- `Outcome.prevailed`, on a dismissal. *Ins. Co. of State of Pa. v. Orosco*,
170 S.W.3d 129, 134 (Tex. App.—San Antonio 2005, no pet.), holds that a claimant
who sought and obtained dismissal of the carrier's claim "prevailed"
(`dismissalIsPrevailing_ruling`). *Am. Zurich Ins. Co. v. Samudio*, 317 S.W.3d
336 (Tex. App.—Houston [1st Dist.] 2010), held the same but was reversed, 370
S.W.3d 363 (Tex. 2012): the dismissal itself was wrong, so the claimant had not
prevailed. The Supreme Court did not decide what a correct dismissal gives. -/
def dismissalIsPrevailing : OpenQuestion where
  sections := [(.LA, "408.221")]
  question := "§ 408.221(c) makes the carrier liable if the claimant 'prevails' on an issue. \
    Does a claimant prevail when the carrier's suit is dismissed on the claimant's own plea, \
    with no trial of the issue, and the dismissal stands?"
  assumed := "Yes (`Outcome.prevailed`), as a court of appeals held in Orosco (2005)."

def dismissalIsPrevailing_ruling : Ruling dismissalIsPrevailing where
  citation := "Insurance Co. of the State of Pa. v. Orosco, 170 S.W.3d 129, 134 (Tex. App.—San Antonio \
    2005, no pet.)"
  opinion := 2352363
  court := .appeals
  words := "we affirm the trial court’s order granting Orosco’s motion to dismiss appellant’s claim. \
    Because Orosco prevailed on his defense against appellant’s claim, we affirm the trial \
    court’s order awarding Orosco his attorney’s fees."
  holding := "A claimant who, on his own plea to the jurisdiction, obtained dismissal of the carrier's \
    suit for want of standing, with no trial of the issue, 'prevailed' under § 408.221(c), and \
    the fee award was affirmed."
  changed := false
  currency := "The 'prevails' condition of § 408.221(c) reads as it did (H.B. 7 of 2005 amended the \
    section). Am. Zurich Ins. Co. v. Samudio, 370 S.W.3d 363 (Tex. 2012), held that a claimant \
    had not prevailed where the dismissal itself was reversed; it did not decide what a \
    correct dismissal gives."

/-- `Outcome.prevailed`, on a nonsuit. *Dean Foods Co. v. Anderson*, 178 S.W.3d
449, 454 (Tex. App.—Amarillo 2005, pet. denied), holds that a claimant whose fee
request was pending prevailed under § 408.221(c) when the employer nonsuited,
and distinguishes *Cigna Ins. Co. of Tex. v. Middleton*, 63 S.W.3d 901 (Tex.
App.—Eastland 2001, pet. denied), where both sides had settled and nonsuited.
*Twin City Fire Ins. Co. v. Vega-Garcia*, 223 S.W.3d 762, 768 (Tex. App.—Dallas
2007, pet. denied), follows *Torres*, 174 S.W.3d 344, and also distinguishes
*Middleton* (`nonsuitIsPrevailing_ruling`). -/
def nonsuitIsPrevailing : OpenQuestion where
  sections := [(.LA, "408.221")]
  question := "Does a claimant 'prevail' under § 408.221(c) on an issue the carrier nonsuits?"
  assumed := "Yes: the claimant is left where a win would leave him (`Outcome.prevailed`), as \
    a court of appeals held in Dean Foods (2005)."

def nonsuitIsPrevailing_ruling : Ruling nonsuitIsPrevailing where
  citation := "Twin City Fire Insurance Co. v. Vega-Garcia, 223 S.W.3d 762, 768 (Tex. App.—Dallas 2007, \
    pet. denied)"
  opinion := 2270572
  court := .appeals
  words := "We conclude Twin City’s choice to nonsuit its challenge to the commission’s award in this \
    case made Vega-Garcia a prevailing party for the purposes of §§ 408.147 and 408.221."
  holding := "Where the carrier alone sought judicial review of a commission decision in the claimant's \
    favor and nonsuited while the claimant's fee claim was pending, the claimant prevailed for \
    purposes of §§ 408.147 and 408.221. Cigna v. Middleton, where both sides appealed and \
    nonsuited, was distinguished."
  changed := false
  currency := "§ 408.221 was last amended in 2005 (H.B. 7), and the operative word 'prevails' is \
    unchanged. Courts of appeals deciding the point directly under § 408.221(c) agree, \
    including Dean Foods v. Anderson, 178 S.W.3d 449 (Tex. App.—Amarillo 2005, pet. denied), \
    and Hagberg v. City of Pasadena (Houston [1st Dist.], opinion 1573599)."

/-- `s221bBasis`. -/
def writtenEvidenceForCarrierPaidFee : OpenQuestion where
  sections := [(.LA, "408.221")]
  question := "§ 408.221(b) bases a fee on time and expenses according to written evidence \
    'Except as otherwise provided', and (c) speaks of reasonable and necessary fees 'as provided \
    by Subsection (d)'. Does an award under (c) also need the written evidence of (b)?"
  assumed := "Yes (`s221bBasis`); only a § 408.147(c) fee is exempt."

theorem writtenEvidenceForCarrierPaidFee_settled : Settled writtenEvidenceForCarrierPaidFee := sorry

/-- `s221g`. -/
def admissionInWriting : OpenQuestion where
  sections := [(.LA, "408.221")]
  question := "In § 408.221(g), 'admits liability on all issues and tenders payment of maximum \
    benefits in writing': must the admission be written too, or only the tender?"
  assumed := "Only the tender (`s221g`)."

theorem admissionInWriting_settled : Settled admissionInWriting := sorry

/-- `day60`. -/
def notifiedMustBeWritten : OpenQuestion where
  sections := [(.LA, "409.021")]
  question := "§ 409.021(a) runs from receipt of 'written notice of an injury', (c) from the \
    date the carrier 'is notified of the injury'. Does notice not in writing start the 60 days?"
  assumed := "Yes: (c) does not ask for writing (`day60`)."

theorem notifiedMustBeWritten_settled : Settled notifiedMustBeWritten := sorry

/-- `waiverBars`. -/
def waiverReachesExtent : OpenQuestion where
  sections := [(.LA, "409.021")]
  question := "Does the waiver of the 'right to contest compensability' under § 409.021(c) also \
    bar a carrier from disputing the extent of the injury?"
  assumed := "No (`waiverBars`)."

def waiverReachesExtent_ruling : Ruling waiverReachesExtent where
  citation := "Tex. Mut. Ins. Co. v. Ochoa, No. 04-09-00401-CV (Tex. App.—San Antonio July 21, \
    2010) (mem. op.), following State Office of Risk Management v. Lawton, 295 S.W.3d 646, \
    649–50 (Tex. 2009)"
  opinion := 3130190
  court := .appeals
  words := "render judgment that Texas Mutual did not waive the right to contest the extent of \
    Ochoa's injury by not disputing the extent of that injury within the initial sixty-day period"
  holding := "No. The 60-day waiver of § 409.021 does not apply to extent-of-injury disputes, as \
    the Supreme Court held in Lawton and this opinion applies it."
  changed := false
  currency := "Since Lawton, § 409.021 was amended in 2011 (H.B. 2605, § 13, subsection (e)) and \
    2019 (S.B. 2551, § 3, adding (a-3)). Neither changed (c)."

/-- `mayRaise`. -/
def reopenAfterWaiver : OpenQuestion where
  sections := [(.LA, "409.021")]
  question := "May a carrier that waived compensability under § 409.021(c) reopen it under (d) \
    on a finding of evidence that could not reasonably have been discovered earlier?"
  assumed := "Yes: (d) states no limit (`mayRaise`)."

theorem reopenAfterWaiver_settled : Settled reopenAfterWaiver := sorry

/-- `s022d1`. -/
def latePresumptionRefusal : OpenQuestion where
  sections := [(.LA, "409.022"), (.LA, "409.021")]
  question := "§ 409.022(d-1) excuses a violation of § 409.021 if the carrier 'has sent notice \
    to the employee as required by Subsection (d)'. Does a notice with the required statements \
    sent after the 15th day excuse it?"
  assumed := "Yes: (d) asks for content and names no time (`s022d1`)."

theorem latePresumptionRefusal_settled : Settled latePresumptionRefusal := sorry

/-- `s022d1`, on the (a-3) notice. -/
def excuseWithoutDivisionCopy : OpenQuestion where
  sections := [(.LA, "409.022"), (.LA, "409.021")]
  question := "§ 409.022(d-1) excuses a violation if the carrier 'has sent notice to the employee \
    as required by' § 409.021(a-3), which asks for a notice to the employee and the division \
    within 15 days. Does a timely, complete notice sent to the employee but not to the division \
    excuse it?"
  assumed := "Yes: (d-1) asks about the notice to the employee, with (a-3)'s content and 15 days \
    (`s022d1`)."

theorem excuseWithoutDivisionCopy_settled : Settled excuseWithoutDivisionCopy := sorry

/-- `lastFiling`. -/
def countedBackWeekend : OpenQuestion where
  sections := [(.LA, "410.258"), (.GV, "311.014")]
  question := "When the 30th day before the scheduled entry under § 410.258(a) is a Saturday, \
    Sunday or legal holiday, is the last day to file the open day before, the open day after, or \
    that day?"
  assumed := "The open day before (`lastFiling`)."

theorem countedBackWeekend_settled : Settled countedBackWeekend := sorry

/-- `intervenedInTime`. -/
def interventionWeekend : OpenQuestion where
  sections := [(.LA, "410.258"), (.GV, "311.014")]
  question := "§ 410.258(b) gives the division until the 30th day after receipt, and (d) turns \
    on intervention 'before the 31st day'. If the 30th day is closed, is an intervention on the \
    next open day in time?"
  assumed := "Yes (`intervenedInTime`)."

theorem interventionWeekend_settled : Settled interventionWeekend := sorry

/-- `complied`, on an early entry. -/
def entryBeforeWindowCloses : OpenQuestion where
  sections := [(.LA, "410.258")]
  question := "Is a judgment entered after a timely filing, but before the division's 30 days \
    from receipt have run and without its intervention, void under § 410.258(f)?"
  assumed := "Yes (`complied`)."

theorem entryBeforeWindowCloses_settled : Settled entryBeforeWindowCloses := sorry

/-- `s258e`, on a late intervention. -/
def lateInterventionConsidered : OpenQuestion where
  sections := [(.LA, "410.258"), (.LA, "410.254")]
  question := "Must the court give full consideration under § 410.258(e) to the commissioner's \
    information when the division intervened after the 30 days of (b), as on motion under \
    § 410.254, but before the court acted?"
  assumed := "Yes: (e) says 'If the division intervenes in the proceeding', with no time limit \
    (`s258e`)."

theorem lateInterventionConsidered_settled : Settled lateInterventionConsidered := sorry

/-- `filingRequired`, former text. -/
def formerContestedJudgment : OpenQuestion where
  sections := [(.LA, "410.258")]
  question := "Before September 1, 2017, § 410.258(a) named 'any proposed judgment or \
    settlement made by the parties to the proceeding, including a proposed default judgment'. \
    Did it reach a proposed judgment that was neither agreed nor by default?"
  assumed := "No (`filingRequired`)."

theorem formerContestedJudgment_settled : Settled formerContestedJudgment := sorry

/-- `s001bInterest`. -/
def assumedReachesFuture : OpenQuestion where
  sections := [(.LA, "417.001")]
  question := "Does the subrogation interest in 'benefits paid or assumed' under § 417.001(b) \
    include benefits owed but not yet paid?"
  assumed := "Yes (`s001bInterest`)."

def assumedReachesFuture_ruling : Ruling assumedReachesFuture where
  citation := "State Office of Risk Management v. Carty, 436 S.W.3d 298 (Tex. 2014)"
  opinion := 2831387
  court := .highest
  words := "The Legislature made no distinction between past and future benefits in defining \
    the carrier's subrogation interest, which instead is determined in relation to the amount of \
    the total benefits owed with respect to a particular employee."
  holding := "Yes. The interest is measured by all benefits owed on account of the employee, \
    past and future."
  changed := false
  currency := "§ 417.001 was last amended in 2005 (Acts 2005, 79th Leg., ch. 265), before the \
    opinion, which quotes (b) in its current words."

/-- `s001bSplit`, on a recovery no greater than the interest. -/
def carrierTakesFirstMoney : OpenQuestion where
  sections := [(.LA, "417.001")]
  question := "§ 417.001(b) says how to divide a recovery 'greater than' the carrier's \
    subrogation interest. Of a smaller one, is the carrier paid first, or does the employee \
    share in it?"
  assumed := "The carrier is paid first (`s001bSplit`)."

def carrierTakesFirstMoney_ruling : Ruling carrierTakesFirstMoney where
  citation := "State Office of Risk Management v. Carty, 436 S.W.3d 298 (Tex. 2014)"
  opinion := 2831387
  court := .highest
  words := "In sum, chapter 417 of the Act entitles the compensation carrier to \"the first \
    money a worker receives from a tortfeasor.\""
  holding := "The carrier takes the first money, up to the benefits paid or assumed: cash for \
    benefits already paid, and, for benefits not yet paid, a credit, the money going to the \
    claimant as an advance that releases the carrier from paying to that extent \
    (§ 417.002(a)-(b); Texas Mutual Ins. Co. v. Ledbetter, 251 S.W.3d 31, 35-36 (Tex. 2008), as \
    the opinion restates it)."
  changed := false
  currency := "§§ 417.001 and 417.002 were not amended after 2005; the opinion read the current \
    text."

end CaseLaw

end TxLaw.Rules.LA.CompensationDisputesAndSubrogation
