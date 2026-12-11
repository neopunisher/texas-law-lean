import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 19: floodplain management, procedure (part 3)

The procedural provisions of the *Regulations of Harris County, Texas for
Floodplain Management* that `TxLaw.Harris.Rules.Floodplain` leaves aside:
outstanding violations and drainage (§§ 4.02, 4.03), issuance (§ 4.08),
vested rights (§§ 4.09, 4.10), permittees' duties, inspections, suspension and
revocation (Part 6), appeals, hearings and variances (Part 7), enforcement and
contempt (Part 8), forms and records (§§ 9.01–9.03).

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs. Periods in days (working days where so named).

**Values pointed to but not stated**, kept as parameters: the § 9.04 fees for
extra inspections and certificate filing (amounts set by the Court; `Floodplain`
reads § 9.04); the contempt penalties of LGC § 81.023 (`contemptMaxFine`,
`contemptMaxJailDays`); the 44 CFR § 60.6 variance conditions beyond the four
printed (taken as the four).

Findings stated as theorems or comments:
* § 7.06 deems a permit approved (or an inspection waived) if Commissioners
  Court does not act within 60 days; § 7.04's review of a Hearing Examiner
  decision has no such clock (`deemed_approval_only_in_706`).
* § 6.05(a): revocation takes effect 30 days after **both** owner and permittee
  receive notice – so it is delayed until the later receipt
  (`revocation_waits_for_later_receipt`); yet posting the complaint under
  § 6.05(e) suspends the permit at once.
* § 6.04 item 3 and 4 speak of a "building permit suspension notice"; the
  permits under these Regulations are development permits (Class I and II).
* § 7.01 says "the permittee may appeal the denial or suspension" right after
  speaking only of a suspension; denials of a permit application are appealed
  to Commissioners Court under § 7.06.
* § 4.10's determination clock (30 days) runs from a *complete* petition,
  so an incomplete one can take 15 + 5 days before the deficiency notice
  (`vested_rights_clock`).
* § 9.03's last clause, "and, for a structure which has been flood-proofed.",
  stops without saying what is kept for it.
* § 7.05: "Economic hardship shall not constitute the sole basis" while an
  "exceptional hardship" is required (`economic_alone_insufficient`).
-/

namespace TxLaw.Harris.Rules.Floodplain3

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Permit classes (§ 2.38). -/
inductive PermitClass where
  | classI | classII
  deriving DecidableEq, Repr

/-- What a permittee holds, for Part 6. -/
structure Holding where
  cls : PermitClass
  /-- Class I issued under a conditional letter of map amendment or revision. -/
  underConditionalLetter : Bool := false
  /-- Class I issued for a detention or retention system. -/
  detentionSystem : Bool := false
  /-- In a non-conforming subdivision (§ 2.36). -/
  nonConformingSubdivision : Bool := false
  deriving DecidableEq, Repr

/-- Grounds for revocation (§ 6.04). -/
inductive RevocationGround where
  | materialDeviation | refusedToUncover | removedSuspensionNotice
  | workedWhileSuspended | violenceOrThreats | falsifiedApplication | missingCertifications
  deriving DecidableEq, Repr

/-- Grounds for suspension (§ 6.03). -/
inductive SuspensionGround where
  | sec602Noncompliance | deviationRefusingCorrection | revocationGround (g : RevocationGround)
  | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Part 4 -/

/-- § 4.02: no new permit while § 4.01 violations on the contiguous property
are unresolved; addressing them in the site plan resolves them, and an
application that does not is incomplete. -/
def sec402MayIssue (unresolvedViolations addressedInSitePlan : Bool) : Bool :=
  !unresolvedViolations || addressedInSitePlan

/-- § 4.03: the **current** owner maintains drainage per the approved Plans at
all times. -/
def drainageResponsible (isCurrentOwner : Bool) : Bool := isCurrentOwner

/-- § 4.08: issue only after a signed certification of compliance with all
local, state and federal laws, by the permittee, agent or attorney. -/
def sec408MayIssue (eligible signedCertification : Bool) : Bool := eligible && signedCertification

/-- § 4.09: the three filings that vest rights if made on or before midnight of
the effective date and the project is not substantially modified. -/
inductive Filing where
  | preliminaryPlat | developmentPermit | drainageReport | generalPlan
  deriving DecidableEq, Repr

def vestsUnder409 (f : Filing) (filedDay effectiveDay : Nat) (adminComplete substantiallyModified : Bool) :
    Bool :=
  f != .generalPlan && adminComplete && filedDay ≤ effectiveDay && !substantiallyModified

/-- § 4.09: progress towards completion – any one item. Costs count only at
5 % of the latest appraised value (exclusive of land acquisition), in cents. -/
structure Progress where
  finalPlatOrPlanFiled : Bool := false
  goodFaithPermitAttempt : Bool := false
  costsCents : Nat := 0
  appraisedValueCents : Nat := 0
  fiscalSecurityPosted : Bool := false
  feesPaid : Bool := false
  deriving DecidableEq, Repr

def madeProgress (p : Progress) : Bool :=
  p.finalPlatOrPlanFiled || p.goodFaithPermitAttempt || 20 * p.costsCents ≥ p.appraisedValueCents ||
    p.fiscalSecurityPosted || p.feesPaid

/-- § 4.09: a dormant project's permit expires two years out (days). -/
def dormantPermitDays (p : Progress) : Option Nat := if madeProgress p then none else some (2 * 365)

/-- § 4.10: deadlines on a vested rights petition, counted from receipt. -/
def completenessDays : Nat := 15
def deficiencyNoticeDays : Nat := 5
def determinationDays : Nat := 30
def vestedRightsAppealDays : Nat := 30

/-- § 4.10: the petition's seven required items. -/
def petitionItems : Nat := 7

def petitionComplete (itemsGiven : Nat) : Bool := petitionItems ≤ itemsGiven

/-- § 4.10: latest day for the deficiency notice on an incomplete petition. -/
def latestDeficiencyNotice (receivedDay : Nat) : Nat :=
  receivedDay + completenessDays + deficiencyNoticeDays

/-! ### Part 6 -/

/-- § 6.01: every permittee's duties – remove soil deposits daily or more often,
post the permit visibly from the road, allow inspections. -/
def sec601Complies (daysBetweenCleanups : Nat) (permitPostedVisible allowsInspection : Bool) : Bool :=
  daysBetweenCleanups ≤ 1 && permitPostedVisible && allowsInspection

/-- § 6.01: who must submit supplemental Plans before changing the development. -/
def mustSubmitChanges (h : Holding) : Bool := h.cls == .classII || h.underConditionalLetter

/-- § 6.01: a change is approved only if it complies; approval amends the permit. -/
def changeApproved (complies : Bool) : Bool := complies

/-- § 6.02: which inspection regime applies. -/
inductive Regime where
  | nonConformingClassI | classIIOrConditional | none
  deriving DecidableEq, Repr

def regime (h : Holding) : Regime :=
  if h.cls == .classII || h.underConditionalLetter || h.detentionSystem then .classIIOrConditional
  else if h.nonConformingSubdivision then .nonConformingClassI
  else .none

/-- § 6.02: a Class I holder in a non-conforming subdivision without the
elevation documents, or below the required height, must raise the structure
or record a certificate of non-compliance. -/
inductive Remedy where
  | raise | recordNonCompliance
  deriving DecidableEq, Repr

def remedyOk (documented meetsHeight : Bool) (r : Option Remedy) : Bool :=
  (documented && meetsHeight) || r.isSome

/-- § 6.02: Class II certifications – elevation certificate before framing,
final elevation certificate and as-built certification on completion (or an
as-built for non-structural work). -/
def classIICertsComplete (structural preFraming finalEC asBuilt : Bool) : Bool :=
  if structural then preFraming && finalEC && asBuilt else asBuilt

/-- § 6.02: no inspection unless the permit is posted; a certificate of
compliance follows a passed final inspection; missing certifications start
§ 8.01 enforcement. -/
def inspectionMade (permitPosted : Bool) : Bool := permitPosted

def certificateOfCompliance (certsSubmitted finalPassed : Bool) : Bool := certsSubmitted && finalPassed

/-- § 6.03: a ground for suspension. -/
def suspensionGround : SuspensionGround → Bool
  | .other => false
  | _ => true

/-- § 6.03: the permit is suspended once the permittee is advised **and** the
notice is posted over the permit. -/
def suspended (advised posted : Bool) : Bool := advised && posted

/-- § 6.03: while suspended only abating work may proceed; the notice comes off
only by the Engineer or inspector after a passed re-inspection; removal by
anyone else is ineffective. -/
inductive Remover where
  | engineerOrInspector | other
  deriving DecidableEq, Repr

def suspensionLifted (corrected passedReinspection : Bool) (r : Remover) : Bool :=
  corrected && passedReinspection && r == .engineerOrInspector

def mayWorkWhileSuspended (abatingWork : Bool) : Bool := abatingWork

/-- § 6.05(a): the revocation takes effect 30 days after both owner and
permittee receive notice, unless either contests. Day numbers. -/
def revocationEffective (ownerReceived permitteeReceived : Nat) (contested : Bool) : Option Nat :=
  if contested then none else some (max ownerReceived permitteeReceived + 30)

/-- § 6.05: after a contest, the Engineer files the complaint within 15 days;
the Examiner sets a hearing within 15 days of the complaint. -/
def complaintDays : Nat := 15
def revocationHearingDays : Nat := 15

/-- § 6.05(e): service – hand to the permittee; if not an individual or not on
site, to the person in charge; if no one is there, post it over the permit.
Posting suspends the permit. -/
inductive ServiceMode where
  | permittee | personInCharge | posted
  deriving DecidableEq, Repr

def serviceMode (permitteeIndividualOnSite someoneOnSite : Bool) : ServiceMode :=
  if permitteeIndividualOnSite then .permittee
  else if someoneOnSite then .personInCharge
  else .posted

/-- § 6.05: the hearing may proceed only on a returned, perfected service copy. -/
def hearingMayProceed (returnFiled perfected : Bool) : Bool := returnFiled && perfected

/-! ### Part 7 -/

/-- § 7.01: what is appealed to the Hearing Examiner. -/
inductive Appealable where
  | suspension | varianceDenial | vestedRightsDetermination
  deriving DecidableEq, Repr

/-- § 7.01: remedies must be exhausted before court; applying for a permit
waives challenge to the Regulations until then. -/
def mayGoToCourt (exhausted : Bool) : Bool := exhausted

/-- § 7.01: the hearing within 15 days of the written complaint. Four copies of
the notice: Clerk (with the certificate), hearing file, appellant, Engineer. -/
def appealHearingDays : Nat := 15
def noticeCopies : Nat := 4

/-- § 7.01, 7.04: an appeal does not abate a suspension, at either level. -/
def appealAbatesSuspension : Bool := false

/-- § 7.02: the Examiner is not bound by formal rules of evidence and may
exclude irrelevant material; keeps an accurate record. -/
def formalEvidenceRules : Bool := false

/-- § 7.03: written decision within three working days, copies to the Clerk,
the Court members, FEMA's Regional Director and the Engineer; original to the
appellant. -/
def decisionWorkingDays : Nat := 3

/-- § 7.04: objection to the Clerk within 10 days of filing; the Court affirms
or reverses. -/
def objectionDays : Nat := 10

def objectionTimely (filedDay objectionDay : Nat) : Bool := objectionDay ≤ filedDay + objectionDays

/-- § 7.05: the four printed 44 CFR § 60.6 conditions, plus "minimum
necessary". Economic hardship alone is never enough. -/
structure VarianceFacts where
  goodCause : Bool
  exceptionalHardship : Bool
  /-- The only hardship shown is economic. -/
  onlyEconomicHardship : Bool
  noFloodRiseOrHarm : Bool
  minimumNecessary : Bool
  deriving DecidableEq, Repr

def mayGrantVariance (v : VarianceFacts) : Bool :=
  v.goodCause && v.exceptionalHardship && !v.onlyEconomicHardship && v.noFloodRiseOrHarm &&
    v.minimumNecessary

/-- § 7.06: appeal of a permit disapproval, conditional approval or § 6.02
inspection decision to Commissioners Court, filed within 15 days; if the Court
does not act within 60 days, the permit is deemed approved (or the inspection
waived). -/
def sec706FilingDays : Nat := 15
def sec706DecisionDays : Nat := 60

inductive Outcome where
  | affirmed | reversed | deemedApproved | pending
  deriving DecidableEq, Repr

def sec706Outcome (courtActedDay : Option Nat) (affirm : Bool) (today filedDay : Nat) : Outcome :=
  match courtActedDay with
  | some d => if d ≤ filedDay + sec706DecisionDays then (if affirm then .affirmed else .reversed)
              else .deemedApproved
  | none => if filedDay + sec706DecisionDays < today then .deemedApproved else .pending

/-- § 7.06: required content of the appeal (permit disapprovals: 4 items;
inspection determinations: 3). -/
def sec706Items (inspection : Bool) : Nat := if inspection then 3 else 4

/-- § 7.04 has no clock: the Court reviews "at the next meeting" but no
deemed result follows inaction. -/
def sec704DeemedApproval : Bool := false

/-! ### Parts 8 and 9 -/

/-- § 8.01: remedies the County Engineer may direct – suit to enjoin, a request
to FEMA to deny insurance; a continuing violation may be recorded by a
Certificate of Non-Compliance; the violator bears the costs (fee under § 9.04,
a parameter `filingFee`). -/
inductive Remedy801 where
  | injunction | femaInsuranceDenial | nonComplianceCertificate | other
  deriving DecidableEq, Repr

def violatorCost (filingFee otherCosts : Nat) : Nat := filingFee + otherCosts

/-- § 8.02: securing a permit is a representation to the Court; breaking it is
contempt, punishable under LGC § 81.023 (`contemptMaxFine` cents and
`contemptMaxJailDays`, parameters here). -/
def contemptExposure (contemptMaxFine contemptMaxJailDays : Nat) (violatedPermit : Bool) : Nat × Nat :=
  if violatedPermit then (contemptMaxFine, contemptMaxJailDays) else (0, 0)

/-- § 9.01: forms are promulgated by the County Engineer. -/
def formsBy : String := "County Engineer"

/-- § 9.02: applications and permit copies kept six years; plans may be
destroyed after the structure is complete. § 9.03: elevation and floodproofing
records kept for public inspection for the same period. Years. -/
def retentionYears : Nat := 6

def mayDestroyPlans (structureComplete : Bool) : Bool := structureComplete

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(19, "Sec_4.02_Outstanding_Violations"), (19, "Sec_4.03_Duty_To_Maintain_Dra"),
   (19, "Sec_4.08_Issuance_Of_Permits"), (19, "Sec_4.09_Vested_Rights"),
   (19, "Sec_4.10_Vested_Rights_Determination"),
   (19, "Sec_6.01_-_Responsibilities_Of_All_Permittees"), (19, "Sec_6.02_-_Inspections"),
   (19, "Sec_6.03_Suspension_Of_Permits"), (19, "Sec_6.04_Permit_Revocation"),
   (19, "Sec_6.05_Permit_Revocation_Procedures"),
   (19, "Sec_7.01_Suspensions,_Variances,_And_Vested_Rights_Determination_Appeals"),
   (19, "Sec_7.02_Hearing_Before_The_Examiner"), (19, "Sec_7.03_Filing_Of_Examiner's_Decision"),
   (19, "Sec_7.04_Review_Of_Hearing_Examiner_Decision_By_Commissioners_Court"),
   (19, "Sec_7.05_Variances"),
   (19, "Sec_7.06_Appeals_For_Permit_Disapprovals_And_Conditional_Approvals_And_Inspections"),
   (19, "Sec_8.01_Enforcement"), (19, "Sec_8.02_Contempt_Of_Commissioners_Court"),
   (19, "Sec_9.01_Forms"), (19, "Sec_9.02_Maintenance_Of_Records"),
   (19, "Sec_9.03_Elevation_And_Flood_Proofing_Records")]

#guard countyCitesExist countyCites

/-- State sections relied on. -/
def cites : List (Code × String) := [(.LG, "81.023"), (.LG, "245.004"), (.LG, "245.005")]

#guard citesExist cites

/-- **Deemed approval exists only under § 7.06.** -/
theorem deemed_approval_only_in_706 :
    sec706Outcome none true 100 30 = .deemedApproved ∧ sec704DeemedApproval = false := by decide

/-- Action on day 60 still counts; nothing by day 61 deems approval. -/
theorem day_60 : sec706Outcome (some 60) true 60 0 = .affirmed ∧
    sec706Outcome none true 61 0 = .deemedApproved ∧ sec706Outcome none true 60 0 = .pending := by
  decide

/-- **Revocation waits for the later receipt.** -/
theorem revocation_waits_for_later_receipt (o p : Nat) :
    revocationEffective o p false = some (max o p + 30) ∧ revocationEffective o p true = none := by
  simp [revocationEffective]

/-- Every § 6.04 ground is also a § 6.03 suspension ground. -/
theorem revocation_grounds_suspend (g : RevocationGround) :
    suspensionGround (.revocationGround g) = true := rfl

/-- A suspension notice removed by anyone else does not lift the suspension. -/
theorem only_engineer_lifts (c p : Bool) : suspensionLifted c p .other = false := by
  cases c <;> cases p <;> rfl

/-- **Vested rights clock**: an incomplete petition gets its deficiency notice
by day 20; a complete one its determination by day 30. -/
theorem vested_rights_clock (r : Nat) :
    latestDeficiencyNotice r = r + 20 ∧ determinationDays = 30 := by
  simp [latestDeficiencyNotice, completenessDays, deficiencyNoticeDays, determinationDays]

/-- A general plan never vests under § 4.09. -/
theorem general_plan_never_vests (d e : Nat) (a m : Bool) :
    vestsUnder409 .generalPlan d e a m = false := by
  cases a <;> cases m <;> simp [vestsUnder409]

/-- A filing one day after the effective date does not vest. -/
theorem late_filing (e : Nat) : vestsUnder409 .developmentPermit (e + 1) e true false = false := by
  simp [vestsUnder409]

/-- Spending exactly 5 % of appraised value is progress; less is not. -/
theorem five_percent : madeProgress { costsCents := 5_00, appraisedValueCents := 100_00 } = true ∧
    madeProgress { costsCents := 4_99, appraisedValueCents := 100_00 } = false := by decide

/-- A dormant project's permit gets a two-year expiration. -/
theorem dormant_two_years : dormantPermitDays {appraisedValueCents := 1} = some 730 := by decide

/-- **Economic hardship alone never earns a variance.** -/
theorem economic_alone_insufficient (v : VarianceFacts) (h : v.onlyEconomicHardship = true) :
    mayGrantVariance v = false := by simp [mayGrantVariance, h]

/-- Service falls back to posting only when nobody is on site. -/
theorem posting_last_resort : serviceMode false false = .posted ∧ serviceMode false true = .personInCharge := by
  decide

/-- A Class I permit in a conforming subdivision has no § 6.02 regime. -/
theorem conforming_classI_no_regime : regime { cls := .classI } = .none := rfl

/-- Class II always follows the stricter regime. -/
theorem classII_regime (h : Holding) (hc : h.cls = .classII) : regime h = .classIIOrConditional := by
  simp [regime, hc]

/-- An objection on day 10 is timely; day 11 is not. -/
theorem objection_window : objectionTimely 0 10 = true ∧ objectionTimely 0 11 = false := by decide

/-- No court without exhausting remedies. -/
theorem exhaustion : mayGoToCourt false = false := rfl

/-- § 8.02: for every statutory contempt ceiling, a compliant permittee faces
none of it. -/
theorem compliant_no_contempt (f j : Nat) : contemptExposure f j false = (0, 0) := rfl

/-- Records last six years. -/
theorem six_years : retentionYears = 6 := rfl

/-- No permit while violations are unaddressed. -/
theorem violations_block : sec402MayIssue true false = false := rfl

end TxLaw.Harris.Rules.Floodplain3
