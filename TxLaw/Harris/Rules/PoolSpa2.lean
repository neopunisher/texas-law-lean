import TxLaw.Harris.Rules.Core

/-!
# Harris County Code, Chapter 43: Pool and Spa Safety (part 2)

The procedural half of the pool rules (Order of 11-15-2022) that
`TxLaw.Harris.Rules.PoolSpa` leaves aside: the Preface's grant of authority
and fund rule, the certified pool operator (3C), the application (4A), fees
before issuance (4B, 4F(5), 10A–10D), plans and the pre-opening inspection
(4D), the conditions for issuing a permit (4F), inspection before approval and
the right of entry (5A, 5B), denial, suspension and revocation with notice and
hearing (6A, 6B, 6D, 6E), reinstatement (6F), appeal to the Health Authority
(Sec 7) and the County Attorney's suit (Sec 9).

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs.

**Values the text points to but does not state**, kept as parameters:
* the fee owed at application (`Fees.outstanding`); the amounts are Exhibit A,
  which `PoolSpa` encodes, and "PHS policy", which is not in the data;
* the period of a closure order (6A, 6F: "a period of time specified in the
  order") — `closureDays`;
* the substantive standards of 25 TAC ch. 265 (`meetsStateStandards`), which
  the rules adopt by reference and which are not in this project.

**Not modelled:** the order of witnesses and the oath at the hearing (6D) beyond
who may attend; the wording of the Executive Director's letter (6E).

Findings stated below as theorems or comments:
* Sec 6F lets a former holder seek reinstatement "of a suspended or denied
  permit" but then speaks of the conditions "that led to the suspension or
  revocation": a revoked permit is named in one half and not the other
  (`reinstatement_kinds_disagree`).
* Sec 6A's closure order goes with a *suspension*; Sec 6F's second paragraph
  attaches a closure to a *revocation* (`closure_attaches_to_different_actions`).
* The fees are collected "at the time of application" (10B) but must be paid
  "prior to the issuance" (4B, 4F(5)); the second is implied by the first
  (`collected_at_application_implies_paid_before_issue`).
* Sec 4D(1) requires plans for "a pool or artificial swimming lagoon"; its lead
  sentence requires them for all new pools, spas and interactive water features
  too (`plan_scope_narrower_in_4D1`).
* Sec 3C says the operator enforces safety rules "in the absence of a lifeguard",
  but the note under it says 25 TAC § 265.202 (lifeguards) was repealed in 2023.
-/

namespace TxLaw.Harris.Rules.PoolSpa2

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Kinds of facility (Preface). -/
inductive Kind where
  | pool | spa | interactiveWaterFeature | lagoon
  deriving DecidableEq, Repr

/-- Kind of applicant (4A(ii)). -/
inductive Entity where
  | individual | firm | corporation | hoa | other
  deriving DecidableEq, Repr

/-- What an application holds (4A). -/
structure Application where
  entity : Entity
  /-- 4A(i): full name and post office address. -/
  nameAndAddress : Bool
  /-- 4A(ii): states the kind of entity. -/
  statesEntityType : Bool
  /-- 4A(iii): an individual's Texas or U.S. photo ID. -/
  photoId : Bool
  /-- 4A(iv)(a): registered agent and registered address. -/
  registeredAgent : Bool
  /-- 4A(iv)(b): a person in charge. -/
  personInCharge : Bool
  /-- 4A(iv)(c): a Harris County address for the person in charge. -/
  personInChargeAddress : Bool
  /-- "falsifying information required". -/
  falsified : Bool := false
  deriving DecidableEq, Repr

/-- The state of a proposed or existing facility for issuance (4D, 4F, 5A). -/
structure PermitFacts where
  kind : Kind
  /-- 4F(1): application received and approved. -/
  applicationApproved : Bool
  /-- 4F(2), 5A: inspected by PHS and in compliance. -/
  inspectedCompliant : Bool
  /-- 4F(3): written contract with a certified pool operator per 3C. -/
  operatorContract : Bool
  /-- 4B, 4F(5): all outstanding and applicable fees paid. -/
  feesPaid : Bool
  /-- New construction: 4D's plan approval and pre-opening inspection apply. -/
  newConstruction : Bool := false
  /-- 4D(1): written PHS plan approval before work began. -/
  plansApprovedBeforeWork : Bool := false
  /-- 4D(1): PHS found by inspection the work follows the approved plans. -/
  builtToPlans : Bool := false
  /-- 4D(2): at least one pre-opening inspection made. -/
  preOpeningInspections : Nat := 0
  deriving DecidableEq, Repr

/-- PHS's adverse actions (6A). -/
inductive Action where
  | deny | suspend | revoke
  deriving DecidableEq, Repr

/-- How a notice of the right to a hearing is delivered (6B). -/
inductive Delivery where
  | hand | electronic | registeredMail | certifiedMail | regularMail
  deriving DecidableEq, Repr

/-- To whom (6B). -/
inductive Recipient where
  | permitHolder | personInCharge | lastKnownAddressOfHolder | other
  deriving DecidableEq, Repr

/-- The pool operator's licence at reinstatement (6F). -/
inductive Licence where
  | current | expired
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Preface -/

/-- Preface: the county "by order may require owners or operators ... in
unincorporated areas of the county, including areas in the extraterritorial
jurisdiction of a municipality, to obtain a permit" (Health & Safety Code
§ 341.064(n)). Reach of the permit power. -/
def prefaceMayRequirePermit (unincorporatedOrETJ : Bool) : Bool := unincorporatedOrETJ

/-- Preface: county funds go to the treasurer and the depository; the treasurer
"may deposit the money into a special swimming pool permit fund account ... if
the Commissioners Court has so ordered". -/
def prefaceMaySpecialFund (courtOrdered : Bool) : Bool := courtOrdered

/-- Sec 10D: the fees "will be deposited by the county treasurer in a separate
'Swimming Pool Permit Fund'". -/
def sec10DSeparateFund : Bool := true

/-! ### Sec 3C: certified pool operator -/

/-- Sec 3C: every pool, spa and lagoon needs a certified operator "available at
all times ... when said pools are open"; being on call counts. Interactive water
features are not named. `onSite`/`onCall` describe the operator while open. -/
def sec3CSatisfied (k : Kind) (isOpen hasCertifiedOperator onSite onCall : Bool) : Bool :=
  match k with
  | .interactiveWaterFeature => true
  | _ => !isOpen || (hasCertifiedOperator && (onSite || onCall))

/-- Sec 3C: the operator answers to the owner and has authority to enforce the
safety rules "in the absence of a lifeguard". -/
def sec3COperatorEnforces (lifeguardPresent : Bool) : Bool := !lifeguardPresent

/-! ### Sec 4A: applications -/

/-- Sec 4A: is the application complete? Items (iii) are for individuals,
(iv)(a)–(c) for corporations and other entities. -/
def sec4AComplete (a : Application) : Bool :=
  a.nameAndAddress && a.statesEntityType &&
  match a.entity with
  | .individual => a.photoId
  | _ => a.registeredAgent && a.personInCharge && a.personInChargeAddress

/-- Sec 4A: "An incomplete application will not be processed, even if initially
accepted." -/
def sec4AProcessed (a : Application) : Bool := sec4AComplete a

/-- Sec 4A: failure to give the information or falsifying it "may result in
denial or revocation". A permission, not a duty. -/
def sec4AMayDenyOrRevoke (a : Application) : Bool := !sec4AComplete a || a.falsified

/-- Sec 4A: who accepts service of a citation. The president of an HOA, "not-
withstanding anything to the contrary"; otherwise the person in charge. -/
inductive ServiceAgent where
  | hoaPresident | personInCharge | applicant
  deriving DecidableEq, Repr

def sec4AServiceAgent (e : Entity) : ServiceAgent :=
  match e with
  | .hoa => .hoaPresident
  | .individual => .applicant
  | _ => .personInCharge

/-- Sec 4A: renewals "are required on an annual basis" (months). -/
def renewalMonths : Nat := 12

/-- Sec 4A: "the same information is required for a renewal permit as for an
initial permit": the completeness test does not depend on renewal. -/
def sec4ACompleteRenewal (a : Application) (_renewal : Bool) : Bool := sec4AComplete a

/-! ### Sec 4B, 10A–10C: fees -/

/-- The fee side. The amounts live in Exhibit A (encoded in `PoolSpa`) and in
"PHS policy" (not in the data); `outstanding` is what the applicant owes. -/
structure Fees where
  /-- All outstanding and applicable fees, in cents. -/
  outstanding : Nat
  /-- Paid so far, in cents. -/
  paid : Nat
  /-- When collected: day of application or later (days after application). -/
  collectedDay : Nat
  deriving DecidableEq, Repr

/-- Sec 4B, 4F(5): fees paid in full before issuance. -/
def sec4BPaid (f : Fees) : Bool := f.outstanding ≤ f.paid

/-- Sec 10B: "collected by PHS at the time of application". -/
def sec10BTimely (f : Fees) : Bool := f.collectedDay == 0

/-- Sec 10A: fees "may not exceed the reasonable cost of administering the
program". `cost` is that cost, in cents; the text gives no figure. -/
def sec10AWithinCost (totalFees cost : Nat) : Bool := totalFees ≤ cost

/-- Sec 10C: each entry PHS must keep. -/
structure LedgerEntry where
  payer : String
  day : Nat
  amountCents : Nat
  deriving DecidableEq, Repr

/-- Sec 10C: an entry is complete if it names the payer. -/
def sec10CEntryComplete (e : LedgerEntry) : Bool := e.payer != ""

/-- Sec 10C: "an accurate accounting of all permit fees": the ledger sums to
what was collected. -/
def sec10CAccurate (ledger : List LedgerEntry) (collected : Nat) : Bool :=
  ledger.all sec10CEntryComplete && (ledger.map (·.amountCents)).sum == collected

/-! ### Sec 4D, 4F, 5A: plans, inspection, issuance -/

/-- Sec 4D lead sentence: "All new pools, spa, interactive water features and
fountains and artificial swimming lagoon shall have approval of plans". -/
def sec4DLeadNeedsPlans (_k : Kind) : Bool := true

/-- Sec 4D(1): the plan-submission duty names only "a pool or artificial
swimming lagoon". -/
def sec4D1NeedsPlans : Kind → Bool
  | .pool | .lagoon => true
  | _ => false

/-- Sec 4D(1): one set of plans, to scale, showing layout, equipment,
mechanical plans and materials. -/
structure Plans where
  sets : Nat
  toScale : Bool
  layout : Bool
  equipment : Bool
  mechanical : Bool
  materials : Bool
  deriving DecidableEq, Repr

def sec4D1PlansProper (p : Plans) : Bool :=
  1 ≤ p.sets && p.toScale && p.layout && p.equipment && p.mechanical && p.materials

/-- Sec 4D(1): "PHS shall approve the plans only if" they meet state law and
county requirements (the standards are external: 25 TAC ch. 265). -/
def sec4D1MayApprove (p : Plans) (meetsStateStandards meetsCounty : Bool) : Bool :=
  sec4D1PlansProper p && meetsStateStandards && meetsCounty

/-- Sec 4D: construction conditions for a new facility. -/
def sec4DConstructionOk (f : PermitFacts) : Bool :=
  !f.newConstruction ||
    (f.plansApprovedBeforeWork && f.builtToPlans && 1 ≤ f.preOpeningInspections)

/-- Sec 4F (1)–(5) with 4D and 5A: "A permit shall be issued by PHS after the
following requirements have been successfully completed". -/
def sec4FIssue (f : PermitFacts) : Bool :=
  f.applicationApproved && f.inspectedCompliant && f.operatorContract && f.feesPaid &&
    sec4DConstructionOk f

/-- Sec 4F(6): the permit is posted in public view at the facility, or on file
in a secure area of the premises. -/
def sec4F6Posted (postedInView onFileSecurely : Bool) : Bool := postedInView || onFileSecurely

/-- Sec 4F(7): contact information (name, address, phone) of property or pool
management posted at the main entrance. -/
def sec4F7Contact (name address phone : Bool) : Bool := name && address && phone

/-- Sec 5A: PHS inspects before approving an initial permit **or** a renewal. -/
def sec5AInspectionRequired (_renewal : Bool) : Bool := true

/-- Sec 5B: an agent may enter "within reasonable hours ... after displaying
proper identification". -/
def sec5BMayEnter (reasonableHours showedId : Bool) : Bool := reasonableHours && showedId

/-! ### Sec 6: denial, suspension, revocation -/

/-- Sec 6A: grounds — non-compliance with state law, regulations and these
rules, or a substantial hazard to public health. -/
def sec6AGrounds (noncompliant substantialHazard : Bool) : Bool :=
  noncompliant || substantialHazard

/-- Sec 6A: "only after notice and an opportunity for a hearing". -/
def sec6AMayAct (grounds noticeServed hearingOffered : Bool) : Bool :=
  grounds && noticeServed && hearingOffered

/-- Sec 6A: a closure order may accompany a *suspension*, for a period stated
in the order (`closureDays`, not fixed by the text). -/
def sec6AClosureMayAccompany : Action → Bool
  | .suspend => true
  | _ => false

/-- Sec 6B: notice is properly served by hand or electronic delivery to the
holder or person in charge, or by registered or certified mail, return receipt
requested, to the holder's last known address. A copy goes in PHS records. -/
def sec6BProperlyServed (d : Delivery) (r : Recipient) (returnReceipt copyFiled : Bool) : Bool :=
  copyFiled &&
  match d, r with
  | .hand, .permitHolder | .hand, .personInCharge => true
  | .electronic, .permitHolder | .electronic, .personInCharge => true
  | .registeredMail, .lastKnownAddressOfHolder => returnReceipt
  | .certifiedMail, .lastKnownAddressOfHolder => returnReceipt
  | _, _ => false

/-- Sec 6D: who may be present at the hearing. -/
inductive Attendee where
  | hearingExaminer | phsRepresentative | permitHolder | holderRepresentative | other
  deriving DecidableEq, Repr

def sec6DMayAttend : Attendee → Bool
  | .other => false
  | _ => true

/-- Sec 6D: both parties may call and cross-examine witnesses; the hearing is
electronically recorded and the examiner administers the oath. -/
structure HearingRecord where
  recorded : Bool
  oathByExaminer : Bool
  deriving DecidableEq, Repr

def sec6DProper (h : HearingRecord) : Bool := h.recorded && h.oathByExaminer

/-- Sec 6E: the Executive Director's final finding. -/
inductive Finding where
  | sustain | modify | rescind
  deriving DecidableEq, Repr

/-- Sec 6E: after a final denial, suspension or revocation the establishment
"must cease all operations" needing the permit; operating anyway leads to
citations or referral for civil penalties or injunction. -/
def sec6EMustCease (finalAdverse : Bool) : Bool := finalAdverse

def sec6EEnforcementWarranted (finalAdverse stillOperating : Bool) : Bool :=
  finalAdverse && stillOperating

/-- Sec 6F: which permits may be reinstated, as the first sentence lists them. -/
def sec6FReinstatable : Action → Bool
  | .suspend | .deny => true
  | .revoke => false

/-- Sec 6F: the conditions it then speaks of, "the suspension or revocation". -/
def sec6FConditionsNamed : Action → Bool
  | .suspend | .revoke => true
  | .deny => false

/-- Sec 6F: the Executive Director *may* reinstate after the holder shows all
causes corrected with controls in place and PHS finds no remaining risk. -/
def sec6FMayReinstate (a : Action) (corrected controls noRisk : Bool) : Bool :=
  sec6FReinstatable a && corrected && controls && noRisk

/-- Sec 6F: what the operator must do. With a current licence the Director *may*
require a written exam (`examRequired`); a failed exam means a training course
and another exam. An expired licence always means course and exam. Result:
(training course required, exam required). -/
def sec6FOperatorDuties (l : Licence) (examRequired passedFirstExam : Bool) : Bool × Bool :=
  match l with
  | .expired => (true, true)
  | .current =>
    if !examRequired then (false, false)
    else if passedFirstExam then (false, true)
    else (true, true)

/-- Sec 6F second paragraph: after revocation for a permit or inspection
violation PHS may close the facility until the owner, after applying for a new
permit, shows compliance. -/
def sec6FClosureMayAttach : Action → Bool
  | .revoke => true
  | _ => false

/-- Sec 6F: a facility closed after revocation reopens only when all the listed
steps are done. -/
def sec6FMayReopen (newApplication examsAndTraining reinspected planReviewed : Bool) : Bool :=
  newApplication && examsAndTraining && reinspected && planReviewed

/-! ### Sec 7: appeals -/

/-- Sec 7: an aggrieved person may appeal to the Health Authority if (1) every
step these rules require of them is done and (2) they made a conscientious
effort to resolve the problem with PHS. -/
def sec7MayAppeal (stepsMet conscientiousEffort : Bool) : Bool := stepsMet && conscientiousEffort

/-- Sec 7: the Health Authority's decision is final; it sustains, modifies or
rescinds, with a written report to the party. -/
def sec7Final : Bool := true

/-! ### Sec 9: injunction -/

/-- What the County Attorney may sue over (Sec 9). -/
inductive Conduct where
  | violatesRules | threatensToViolate | violatesPermitOrInspectionRequirement
  | violatesClosureOrder | operatesWithoutRequiredPermit | lawful
  deriving DecidableEq, Repr

/-- Relief the County Attorney may seek (Sec 9). -/
inductive Relief where
  | injunction | civilPenalty | both
  deriving DecidableEq, Repr

def sec9MaySue : Conduct → Bool
  | .lawful => false
  | _ => true

/-- Sec 9: all three forms of relief are open whenever suit is. -/
def sec9MaySeek (c : Conduct) (_r : Relief) : Bool := sec9MaySue c

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(43, "Preface-Pool_And_Spa_Regulations"), (43, "Sec_3C_Certified_Pool_Operator"),
   (43, "Sec_4A_Applications"), (43, "Sec_4B_Fees"),
   (43, "Sec_4D_Plans_And_Specifications"), (43, "Sec_4F_Requirements_For_Permit"),
   (43, "Sec_5A_Prior_To_Approval"), (43, "Sec_5B_Right_To_Enter"),
   (43, "Sec_6A_Permit_Hearings"), (43, "Sec_6B_Service_Of_Notice"),
   (43, "Sec_6D_Hearing_Procedures"), (43, "Sec_6E_Findings_Of_The_Hearing"),
   (43, "Sec_6F_Reinstatement"), (43, "Sec_7_Appeals"), (43, "Sec_9_Injunction"),
   (43, "Sec_10A_Set_By_PHS"), (43, "Sec_10B_Collected_At_Application"),
   (43, "Sec_10C_Accounting"), (43, "Sec_10D_Fund")]

#guard countyCitesExist countyCites

/-- Nothing issues without every 4F condition. -/
theorem issue_needs_all (f : PermitFacts) (h : sec4FIssue f = true) :
    f.applicationApproved ∧ f.inspectedCompliant ∧ f.operatorContract ∧ f.feesPaid := by
  simp [sec4FIssue] at h
  exact ⟨h.1.1.1.1, h.1.1.1.2, h.1.1.2, h.1.2⟩

/-- New construction cannot be permitted without a pre-opening inspection (4D(2)). -/
theorem new_needs_preopening (f : PermitFacts) (hn : f.newConstruction = true)
    (h : sec4FIssue f = true) : 1 ≤ f.preOpeningInspections := by
  simp [sec4FIssue, sec4DConstructionOk, hn] at h
  omega

/-- **Scope of 4D.** The lead sentence demands plan approval for every new
facility; 4D(1)'s duty to submit names only pools and lagoons. -/
theorem plan_scope_narrower_in_4D1 :
    sec4DLeadNeedsPlans .spa = true ∧ sec4D1NeedsPlans .spa = false ∧
    sec4DLeadNeedsPlans .interactiveWaterFeature = true ∧
    sec4D1NeedsPlans .interactiveWaterFeature = false := by decide

/-- 10B implies 4B: fees collected at application are paid before issuance
(issuance can only follow application). -/
theorem collected_at_application_implies_paid_before_issue (f : Fees)
    (h : f.paid = f.outstanding) (_ : sec10BTimely f = true) : sec4BPaid f = true := by
  simp [sec4BPaid, h]

/-- An incomplete application is never processed, and always a ground to deny. -/
theorem incomplete_grounds (a : Application) (h : sec4AComplete a = false) :
    sec4AProcessed a = false ∧ sec4AMayDenyOrRevoke a = true := by
  simp [sec4AProcessed, sec4AMayDenyOrRevoke, h]

/-- An HOA's citations go to its president, whoever is named in charge. -/
theorem hoa_served_on_president : sec4AServiceAgent .hoa = .hoaPresident := rfl

/-- Renewal changes nothing about what must be supplied. -/
theorem renewal_same_information (a : Application) :
    sec4ACompleteRenewal a true = sec4ACompleteRenewal a false := rfl

/-- No adverse action without a hearing opportunity, whatever the grounds. -/
theorem no_action_without_hearing (g n : Bool) : sec6AMayAct g n false = false := by
  cases g <;> cases n <;> rfl

/-- 6B: ordinary mail never serves, and a copy must be filed. -/
theorem regular_mail_never_serves (r : Recipient) (rr c : Bool) :
    sec6BProperlyServed .regularMail r rr c = false := by
  cases r <;> cases c <;> rfl

theorem unfiled_never_served (d : Delivery) (r : Recipient) (rr : Bool) :
    sec6BProperlyServed d r rr false = false := rfl

/-- **Reinstatement lists disagree.** 6F's first sentence covers a suspended or
denied permit; its condition speaks of a suspension or revocation. -/
theorem reinstatement_kinds_disagree :
    sec6FReinstatable .revoke = false ∧ sec6FConditionsNamed .revoke = true ∧
    sec6FReinstatable .deny = true ∧ sec6FConditionsNamed .deny = false := by decide

/-- **Closure goes with different actions.** 6A attaches a closure order to a
suspension; 6F to a revocation. Read together, either may carry one. -/
theorem closure_attaches_to_different_actions :
    sec6AClosureMayAccompany .suspend = true ∧ sec6FClosureMayAttach .suspend = false ∧
    sec6AClosureMayAccompany .revoke = false ∧ sec6FClosureMayAttach .revoke = true := by
  decide

/-- An operator with an expired licence always trains and sits the exam. -/
theorem expired_always_trains (e p : Bool) : sec6FOperatorDuties .expired e p = (true, true) := rfl

/-- A current-licence operator who passes the first exam need not train. -/
theorem pass_no_training : sec6FOperatorDuties .current true true = (false, true) := rfl

/-- No reinstatement while risk remains. -/
theorem no_reinstate_with_risk (a : Action) (c k : Bool) : sec6FMayReinstate a c k false = false := by
  cases a <;> cases c <;> cases k <;> rfl

/-- Sec 7: no appeal without first trying to resolve it with PHS. -/
theorem appeal_needs_effort (s : Bool) : sec7MayAppeal s false = false := by cases s <;> rfl

/-- Sec 3C: an interactive water feature needs no certified operator under 3C;
a pool open with only an on-call operator complies. -/
theorem iwf_outside_3C_and_on_call_ok :
    sec3CSatisfied .interactiveWaterFeature true false false false = true ∧
    sec3CSatisfied .pool true true false true = true ∧
    sec3CSatisfied .pool true false false false = false := by decide

/-- Sec 5B: no entry without identification, even in reasonable hours. -/
theorem no_entry_without_id : sec5BMayEnter true false = false := rfl

/-- Sec 10A: for every program cost, fees at or under it are allowed and fees
over it are not. -/
theorem fees_capped_by_cost (fees cost : Nat) :
    sec10AWithinCost fees cost = true ↔ fees ≤ cost := by simp [sec10AWithinCost]

/-- Sec 10C: an empty ledger is accurate only if nothing was collected. -/
theorem empty_ledger (c : Nat) : sec10CAccurate [] c = true ↔ c = 0 := by
  simp [sec10CAccurate]; omega

/-- Sec 9: lawful conduct gives no suit; every listed violation does. -/
theorem sue_iff_violation (c : Conduct) : sec9MaySue c = true ↔ c ≠ .lawful := by
  cases c <;> decide

/-! ### Worked cases -/

/-- A corporation's complete application. -/
def corpApp : Application :=
  { entity := .corporation, nameAndAddress := true, statesEntityType := true,
    photoId := false, registeredAgent := true, personInCharge := true,
    personInChargeAddress := true }

example : sec4AComplete corpApp = true := by decide

/-- A new spa built to approved plans, inspected once before opening, all else done. -/
def newSpa : PermitFacts :=
  { kind := .spa, applicationApproved := true, inspectedCompliant := true,
    operatorContract := true, feesPaid := true, newConstruction := true,
    plansApprovedBeforeWork := true, builtToPlans := true, preOpeningInspections := 1 }

example : sec4FIssue newSpa = true := by decide
-- Certified mail with return receipt to the holder's last known address, copy filed.
example : sec6BProperlyServed .certifiedMail .lastKnownAddressOfHolder true true = true := by decide
-- A ledger of two payments totalling $250.
example : sec10CAccurate [⟨"A", 1, 125_00⟩, ⟨"B", 2, 125_00⟩] 250_00 = true := by decide

end TxLaw.Harris.Rules.PoolSpa2
