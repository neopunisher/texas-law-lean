import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 38: Fire Code, FC Chapter 1 administration (part 2)

The administrative sections of FC Chapter 1 that `TxLaw.Harris.Rules.FireCode`
leaves aside – §§ 101–104, 106, 108, 109, 111, 113 and 114 – plus the values
the county text **points to but does not state**, made explicit parameters:

* `FeeSchedule` – the permit fees of § 107.2, the work-before-permit fee of
  § 107.4 and § 112.1, and the refund policy of § 107.5, all "as established by
  Harris County Commissioners Court" in a schedule that is not in the data;
* `WaterSupply` – hydrant spacing and fire flow from IFC Appendices B and C,
  adopted by § 101.2.1 and the Introduction but not printed, and the
  "standards as established by Harris County" for areas without water systems
  (B103.3);
* `BoardOfAppeals` – § 111 creates the board but gives no member count, term or
  quorum.

Every theorem about these holds for every value of the parameter.

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs. Days are whole days; money in cents.

Findings stated as theorems or comments:
* § 101.1: the 2004 code governs construction begun *before* the new code's
  effective date and the new code construction begun *after* it; construction
  begun *on* that date falls under neither (`effective_day_gap`).
* § 102.1 item 5 reclassifies a structure closed "31 days or more" as a "U"
  occupancy; § 1101.2.1 item 1 uses "more than 30 days". On whole days these
  agree (`vacancy_thresholds_agree`). "U" is the IBC's utility and
  miscellaneous group, an odd class for, say, a vacated restaurant; the text
  says so plainly and this file does not second-guess it.
* § 114 numbers two subsections "114.4" (Notice; Restoration or abatement),
  then 114.5 and 114.7, with no 114.6.
* § 114.4 (Restoration) requires repairs during restoration to "comply with
  the requirements of Section 105.1.5"; § 105.1.5 only says ordinary repairs
  need no application – it states no requirement to comply with
  (`restoration_cross_reference_empty`).
* Record retention differs by kind: 5 years (§ 104.6), 180 days for
  construction documents (§ 106.4), 3 years for maintenance records (§ 109.3)
  (`retention_periods`).
* § 111.2 forbids the board to "waive requirements of this code"; § 104.9 lets
  the fire code official grant modifications. So relief from the letter of the
  code comes only from the official, never on appeal (`board_cannot_waive`).
* § 113.4's stop-work fine ($200–$500) has a floor; the § 112.4 fine
  (in `FireCode`) has only a ceiling.
* § 106.2 says "The fire code official designates The County Engineer" to
  examine documents, while § 104.2 already authorizes the County Engineer
  directly.
-/

namespace TxLaw.Harris.Rules.FireCode2

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Which edition of the county fire code governs a building (§ 101.1). -/
inductive Edition where
  | code2004 | current | neither
  deriving DecidableEq, Repr

/-- Kinds of building for the scope exceptions (§ 101.2). -/
structure Building where
  /-- One- or two-family dwelling or townhouse with separate egress. -/
  oneTwoFamilyOrTownhouse : Bool := false
  storiesAboveGrade : Nat := 1
  /-- Industrial facility with an OSHA-conforming fire brigade. -/
  industrialWithBrigade : Bool := false
  /-- Holds a Certificate of Exemption from the fire code official. -/
  certificateOfExemption : Bool := false
  historic : Bool := false
  distinctHazard : Bool := false
  deriving DecidableEq, Repr

/-- The values the county text names but does not state (§§ 107, 112.1). -/
structure FeeSchedule where
  /-- § 107.2: fee for a permit of a given kind and valuation (cents), "in
  accordance with the schedule as established by Harris County Commissioners
  Court" (not in the data). -/
  permitFee : String → Nat → Nat
  /-- § 107.4, § 112.1: the added fee for work begun before a permit (cents). -/
  earlyStartFee : String → Nat → Nat
  /-- § 107.5: refund (cents) of a fee paid, under the Court's refund policy. -/
  refund : Nat → Nat
  /-- A refund policy never returns more than was paid. This is an assumption
  on the policy, which the text leaves to the Court. -/
  refund_le : ∀ p, refund p ≤ p

/-- Water supply values the county adopts by reference but does not print:
IFC Appendix B (fire flow, amended only at B103.3), Appendix C (hydrant
locations and distribution) and the county's own rural water standards
(B103.3). -/
structure WaterSupply where
  /-- Appendix C: largest average hydrant spacing for a required fire flow (feet). -/
  maxHydrantSpacingFt : Nat → Nat
  /-- Appendix B: required fire flow (gpm) for a fire-flow area (sq ft). -/
  requiredFireFlowGpm : Nat → Nat
  /-- B103.3: does a rural/suburban site meet "standards as established by
  Harris County"? -/
  meetsCountyRuralStandard : Bool

/-- § 111: the board of appeals. Size, term and quorum are not in the text. -/
structure BoardOfAppeals where
  members : Nat
  /-- Members who are Harris County employees (§ 111.3 requires none). -/
  countyEmployees : Nat
  /-- Members qualified by experience and training (§ 111.3). -/
  qualified : Nat
  quorum : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 101: scope -/

/-- § 101.1: "This Code may be amended at any time by a majority of
Commissioners Court" (five members: Local Government Code § 81.001). -/
def mayAmend (votesFor courtSize : Nat) : Bool := courtSize < 2 * votesFor

/-- § 101.1: which code governs, by the day construction or substantial
improvement begins, relative to the new code's effective day. -/
def governingEdition (startDay effectiveDay : Nat) : Edition :=
  if startDay < effectiveDay then .code2004
  else if effectiveDay < startDay then .current
  else .neither

/-- § 101.2 Exceptions 1 and 2: outside this code. Exception 1 sends
one- and two-family dwellings and townhouses of not more than three stories to
the state Residential Building Code; Exception 2 is an industrial facility
with an OSHA fire brigade **and** a Certificate of Exemption. -/
def excludedFromScope (b : Building) : Bool :=
  (b.oneTwoFamilyOrTownhouse && b.storiesAboveGrade ≤ 3) ||
  (b.industrialWithBrigade && b.certificateOfExemption)

/-- § 101.2.1: appendices apply only if adopted; B, C, D, H and I are. -/
def appendixAdopted (c : Char) : Bool := c ∈ ['B', 'C', 'D', 'H', 'I']

/-! ### § 102: applicability -/

/-- § 102.1: the construction and design provisions reach a structure if it
is new, existing but not legal at adoption, reached by Chapter 11, a distinct
hazard in the official's opinion, or closed/vacated/abandoned 31 days or more
(item 5, which also makes it a "U" occupancy treated as new). -/
def constructionProvisionsApply (newAfterAdoption illegalAtAdoption chapter11
    distinctHazard : Bool) (daysClosed : Nat) : Bool :=
  newAfterAdoption || illegalAtAdoption || chapter11 || distinctHazard || 31 ≤ daysClosed

/-- § 102.1 item 5: reclassified as a "U" occupancy. -/
def reclassifiedU (daysClosed : Nat) : Bool := 31 ≤ daysClosed

/-- § 102.2: administrative, operational and maintenance provisions apply to
new **and** existing conditions – always. -/
def adminProvisionsApply (_existing : Bool) : Bool := true

/-- § 102.3: a substantial improvement only if the building is brought up to
new construction requirements. -/
def substantialImprovementOk (meetsNewConstruction : Bool) : Bool := meetsNewConstruction

/-- § 102.3.1: use, occupancy or a change of occupancy only after a completed
fire code inspection **and** a County Engineer certificate of compliance. -/
def mayOccupy (inspectionApproved certificateOfCompliance : Bool) : Bool :=
  inspectionApproved && certificateOfCompliance

/-- § 102.6: construction provisions are not mandatory for a historic building
that is not a distinct hazard (it still needs an approved fire protection plan). -/
def constructionMandatory (b : Building) : Bool := !b.historic || b.distinctHazard

/-- § 102.7.1, 102.7.2, 102.10: which provision governs. This code beats a
referenced standard; a specific provision beats a general; among sections of
this code that differ, "the most restrictive shall govern". Requirements are
compared by a number where larger is more restrictive. -/
inductive Source where
  | thisCode | referencedStandard
  deriving DecidableEq, Repr

def governs (a b : Source × Nat) : Nat :=
  match a.1, b.1 with
  | .thisCode, .referencedStandard => a.2
  | .referencedStandard, .thisCode => b.2
  | _, _ => max a.2 b.2

/-- § 102.8: compliance with NFPA or other recognized standards, as approved,
is prima facie evidence of compliance where this code is silent. -/
def primaFacie (codeSilent nfpaCompliant approved : Bool) : Bool :=
  codeSilent && nfpaCompliant && approved

/-! ### § 103–104: officers and authority -/

/-- § 103: who appoints whom. -/
inductive Officer where
  | countyEngineer | fireCodeOfficial | boardOfAppeals
  deriving DecidableEq, Repr

/-- § 103.1, 103.2, 111.1: each is appointed by Commissioners Court. -/
def appointedByCommissionersCourt : Officer → Bool
  | _ => true

/-- § 104.2: the County Engineer receives applications, reviews documents and
issues construction permits; the fire code official inspects, enforces and
issues operational permits. -/
inductive PermitKind where
  | construction | operational
  deriving DecidableEq, Repr

def issuer : PermitKind → Officer
  | .construction => .countyEngineer
  | .operational => .fireCodeOfficial

/-- § 104.3: may the official enter? If occupied, after presenting credentials
and requesting entry; if unoccupied, after a reasonable effort to locate the
person in charge and requesting entry. Always "at all reasonable times", and
only for an inspection or on reasonable cause. -/
def mayEnter (needOrCause reasonableTime occupied credentialsShown requested
    effortToLocate : Bool) : Bool :=
  needOrCause && reasonableTime && requested &&
    (if occupied then credentialsShown else effortToLocate)

/-- § 104.3.1: with a warrant, the person in charge must not refuse entry. -/
def mustAdmit (warrant properRequest : Bool) : Bool := warrant && properRequest

/-- § 104.6: years records are kept (at least, or while the structure stands). -/
def officialRecordYears : Nat := 5

/-- § 104.6: retained until the later of five years and the life of the
structure or activity. Days. -/
def retainUntil (createdDay structureEndDay : Nat) : Nat :=
  max (createdDay + officialRecordYears * 365) structureEndDay

/-- § 104.7: no personal liability for an officer acting in good faith,
without malice, in the discharge of duties. -/
def personallyLiable (goodFaith noMalice inDuty : Bool) : Bool :=
  !(goodFaith && noMalice && inDuty)

/-- § 104.8.1: reused equipment must be reconditioned, tested, in good working
order and approved. -/
def mayReuse (reconditioned tested working approved : Bool) : Bool :=
  reconditioned && tested && working && approved

/-- § 104.9: a modification only on a finding of practical difficulty, a
special individual reason, conformity with intent, and no lessening of safety;
recorded in the files. -/
def mayModify (practicalDifficulty specialReason intent noLessening recorded : Bool) : Bool :=
  practicalDifficulty && specialReason && intent && noLessening && recorded

/-- § 104.10: an alternative is approved when it complies with intent and is
at least equivalent; otherwise the official must answer in writing with reasons. -/
def alternativeApproved (intent equivalent : Bool) : Bool := intent && equivalent

def writtenReasonsRequired (intent equivalent : Bool) : Bool := !alternativeApproved intent equivalent

/-- § 104.12.2–104.12.3: offences at an emergency. -/
def emergencyViolation (obstructed disobeyedLawfulCommand disabledSystemWithoutDirection : Bool) :
    Bool :=
  obstructed || disobeyedLawfulCommand || disabledSystemWithoutDirection

/-- § 104.12.4: days after the Fire Marshal's notice to remove debris (partly
burned) or the remaining structure (unrepairable). -/
def debrisDeadlineDays (unrepairable : Bool) : Nat := if unrepairable then 30 else 10

/-! ### § 106: construction documents -/

/-- § 106.1 Exception: the County Engineer may waive documents only where they
need not be prepared by a registered design professional **and** review is not
necessary for compliance. -/
def mayWaiveDocuments (rdpRequired reviewNecessary : Bool) : Bool :=
  !rdpRequired && !reviewNecessary

/-- § 106.2.2: installation may start only after shop drawings are approved. -/
def mayStartInstallation (shopDrawingsApproved : Bool) : Bool := shopDrawingsApproved

/-- § 106.2.4: approval does not relieve the applicant of compliance. -/
def applicantStillResponsible (_approved : Bool) : Bool := true

/-- § 106.3: changes must be approved before any inspection request. -/
def mayRequestInspection (unapprovedChanges : Bool) : Bool := !unapprovedChanges

/-- § 106.4: days construction documents are retained after completion. -/
def documentRetentionDays : Nat := 180

/-- § 106.5: the Engineer's office must invite the fire code official to any
predevelopment meeting on planning or site development under the Fire Code. -/
def mustInviteFireOfficial (meetingCoversFireCodeSite : Bool) : Bool := meetingCoversFireCodeSite

/-! ### § 107: fees, as parameters -/

/-- § 107.1: no permit (or amendment) is released until the fee is paid. -/
def mayIssue (s : FeeSchedule) (kind : String) (valuation paid : Nat) : Bool :=
  s.permitFee kind valuation ≤ paid

/-- § 107.4: total owed when work began before the permit – the permit fee
plus the Court's added fee, "in addition to the required permit fees". -/
def totalOwed (s : FeeSchedule) (kind : String) (valuation : Nat) (earlyStart : Bool) : Nat :=
  s.permitFee kind valuation + if earlyStart then s.earlyStartFee kind valuation else 0

/-- § 107.3: the official may deny for an underestimated valuation unless
detailed estimates are approved; the official sets the final valuation. -/
def valuationOk (underestimated detailedEstimatesApproved : Bool) : Bool :=
  !underestimated || detailedEstimatesApproved

/-! ### § 108: inspections -/

/-- § 108.2.2: work may proceed past an inspection point only with approval. -/
def mayProceed (approvedAtPoint : Bool) : Bool := approvedAtPoint

/-- § 108.3: concealed work must be exposed on demand, at no cost to the county. -/
def countyPaysForExposure : Bool := false

/-- § 108.4: an inspection approval never authorizes a violation. -/
def approvalLegalizesViolation : Bool := false

/-! ### § 109: maintenance -/

/-- § 109.3: years maintenance records are kept, unless a different period is
specified elsewhere (`override`). -/
def maintenanceRecordYears (override : Option Nat) : Nat := override.getD 3

/-- § 109.5: protection systems may be out of service only for an emergency,
maintenance, repairs, alterations, drills or prescribed testing. -/
inductive Reason where
  | emergency | maintenance | repair | alteration | drill | testing | convenience
  deriving DecidableEq, Repr

def mayDisable : Reason → Bool
  | .convenience => false
  | _ => true

/-- § 109.6: the official may stop an event or remove occupants when occupancy
exceeds the approved load, egress is obstructed or a life safety hazard exists;
refusing an order to vacate is an offence. -/
def mayStopEvent (occupants approvedLoad : Nat) (egressObstructed hazard : Bool) : Bool :=
  approvedLoad < occupants || egressObstructed || hazard

def overcrowdingOffence (orderedToVacate refused : Bool) : Bool := orderedToVacate && refused

/-! ### § 111: board of appeals -/

/-- § 111.2: grounds for an appeal. -/
inductive Ground where
  | intentMisread | provisionsDoNotApply | equivalentOrBetter | waiverSought
  deriving DecidableEq, Repr

def appealGround : Ground → Bool
  | .waiverSought => false
  | _ => true

/-- § 111.2: the board may not waive requirements. -/
def boardMayWaive : Bool := false

/-- § 111.3: properly constituted – every member qualified, none a county employee. -/
def boardValid (b : BoardOfAppeals) : Bool :=
  b.countyEmployees == 0 && b.qualified == b.members

/-! ### § 113: stop work -/

/-- § 113.2–113.3: a stop work order is written, unless an emergency exists. -/
def writtenOrderRequired (emergency : Bool) : Bool := !emergency

/-- § 113.4: fine range for continuing work after a stop work order, in cents.
Work directed to remove a violation is excepted. -/
def stopWorkFine (directedRemedialWork : Bool) : Option (Nat × Nat) :=
  if directedRemedialWork then none else some (200_00, 500_00)

/-! ### § 114: unsafe structures -/

/-- § 114.1.1: what makes a structure unsafe. -/
structure Condition where
  inadequateEgress : Bool := false
  inadequateLightVentilation : Bool := false
  fireHazard : Bool := false
  otherwiseDangerous : Bool := false
  illegalOccupancy : Bool := false
  inadequateMaintenance : Bool := false
  vacantUnsecured : Bool := false
  deriving DecidableEq, Repr

def isUnsafe (c : Condition) : Bool :=
  c.inadequateEgress || c.inadequateLightVentilation || c.fireHazard ||
    c.otherwiseDangerous || c.illegalOccupancy || c.inadequateMaintenance || c.vacantUnsecured

/-- § 114.5: proper service – personal delivery, or certified/registered mail
with return receipt to the last known address – **and** in both cases a copy
affixed to the structure. -/
inductive Service where
  | personal | certifiedOrRegisteredMail | other
  deriving DecidableEq, Repr

def properlyServed (s : Service) (returnReceipt affixed : Bool) : Bool :=
  affixed && match s with
    | .personal => true
    | .certifiedOrRegisteredMail => returnReceipt
    | .other => false

/-- § 114.2: after an evacuation order no one may re-enter until authorized. -/
def mayReenter (authorized : Bool) : Bool := authorized

/-- § 114.4 (Restoration): repairs during restoration must comply with
§ 105.1.5. § 105.1.5 imposes no requirement on repairs – it says ordinary
repairs need no application – so the cross-reference adds nothing. -/
def section105_1_5Requirement (_ordinaryRepair : Bool) : Bool := true

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(38, "Section_101_Scope_And_General_Requirements"), (38, "Section_102_Applicability"),
   (38, "Section_103_Compliance_Agency"),
   (38, "Section_104_General_Authority_And_Responsibilities"),
   (38, "Section_106_Construction_Documents"), (38, "Section_108_Inspections"),
   (38, "Section_109_Maintenance"), (38, "Section_111_Means_Of_Appeals"),
   (38, "Section_113_Stop_Work_Order"), (38, "Section_114_Unsafe_Structures_Or_Equipment"),
   (38, "Section_107_Fees"),
   (38, "FC_Amendment_To_IFC_Appendix_B:_Fire-Flow_Requirements_For_Buildings")]

#guard countyCitesExist countyCites

/-- State sections the chapter rests on. -/
def cites : List (Code × String) := [(.LG, "233.061"), (.LG, "352.016")]

#guard citesExist cites

/-- **The effective day itself.** § 101.1 assigns construction begun before the
new code's effective day to the 2004 code and construction begun after it to
the new code; a start on the day itself is assigned to neither. -/
theorem effective_day_gap (d : Nat) : governingEdition d d = .neither := by
  simp [governingEdition]

theorem before_and_after (s e : Nat) (h : s ≠ e) : governingEdition s e ≠ .neither := by
  unfold governingEdition
  split
  · simp
  · split
    · simp
    · omega

/-- § 102.1 item 5 ("31 days or more") and § 1101.2.1 item 1 ("more than 30
days") agree on whole days. -/
theorem vacancy_thresholds_agree (d : Nat) : reclassifiedU d = decide (30 < d) := by
  simp [reclassifiedU]; omega

/-- A three-story duplex is outside the code; a four-story one is not. -/
theorem residential_exception_three_stories :
    excludedFromScope { oneTwoFamilyOrTownhouse := true, storiesAboveGrade := 3 } = true ∧
    excludedFromScope { oneTwoFamilyOrTownhouse := true, storiesAboveGrade := 4 } = false := by
  decide

/-- A fire brigade alone is not enough for Exception 2. -/
theorem brigade_needs_certificate :
    excludedFromScope { industrialWithBrigade := true } = false := by decide

/-- No occupancy without both an inspection and a certificate. -/
theorem occupy_needs_both (i : Bool) : mayOccupy i false = false ∧ mayOccupy false i = false := by
  cases i <;> decide

/-- A historic building that is a distinct hazard gets no relief. -/
theorem historic_hazard_mandatory (b : Building) (h : b.distinctHazard = true) :
    constructionMandatory b = true := by simp [constructionMandatory, h]

/-- This code governs a referenced standard even when the standard is stricter. -/
theorem code_beats_standard (a b : Nat) :
    governs (.thisCode, a) (.referencedStandard, b) = a := rfl

/-- Between two provisions of this code, the stricter governs. -/
theorem most_restrictive (a b : Nat) :
    governs (.thisCode, a) (.thisCode, b) = max a b := rfl

/-- A majority of a five-member Court is three. -/
theorem amend_three_of_five : mayAmend 3 5 = true ∧ mayAmend 2 5 = false := by decide

/-- No entry to an occupied building without showing credentials. -/
theorem entry_needs_credentials (n r q e : Bool) : mayEnter n r true false q e = false := by
  cases n <;> cases r <;> cases q <;> rfl

/-- Records last at least five years, and at least as long as the structure. -/
theorem retention_lower_bounds (c e : Nat) :
    c + 5 * 365 ≤ retainUntil c e ∧ e ≤ retainUntil c e := by
  simp [retainUntil, officialRecordYears]; omega

/-- **Three retention periods.** -/
theorem retention_periods :
    officialRecordYears = 5 ∧ documentRetentionDays = 180 ∧ maintenanceRecordYears none = 3 := by
  decide

/-- Bad faith or malice removes the § 104.7 shield. -/
theorem bad_faith_liable (m d : Bool) : personallyLiable false m d = true := by
  cases m <;> cases d <;> rfl

/-- An unrepairable structure gets three times as long as debris. -/
theorem debris_deadlines : debrisDeadlineDays true = 3 * debrisDeadlineDays false := rfl

/-- A rejected alternative always gets written reasons. -/
theorem rejected_gets_reasons (i e : Bool) (h : alternativeApproved i e = false) :
    writtenReasonsRequired i e = true := by simp [writtenReasonsRequired, h]

/-- A modification can never lessen safety. -/
theorem modification_never_lessens (p s i r : Bool) : mayModify p s i false r = false := by
  cases p <;> cases s <;> cases i <;> rfl

/-- Documents needing a design professional can never be waived. -/
theorem rdp_documents_never_waived (r : Bool) : mayWaiveDocuments true r = false := by
  cases r <;> rfl

/-- § 107: for **every** Commissioners Court schedule, a permit issues once its
fee is paid, and early starters always owe at least the plain permit fee. -/
theorem fee_paid_issues (s : FeeSchedule) (k : String) (v : Nat) :
    mayIssue s k v (s.permitFee k v) = true := by simp [mayIssue]

theorem early_start_never_cheaper (s : FeeSchedule) (k : String) (v : Nat) (e : Bool) :
    totalOwed s k v false ≤ totalOwed s k v e := by
  cases e <;> simp [totalOwed]

/-- For every refund policy satisfying its assumption, nobody nets money. -/
theorem refund_bounded (s : FeeSchedule) (p : Nat) : s.refund p ≤ p := s.refund_le p

/-- **Water supply.** Whatever spacing Appendix C sets, a hydrant layout within
it is compliant; the county text adds no number of its own, so compliance is
exactly the parameter's test. -/
def hydrantsOk (w : WaterSupply) (flowGpm spacingFt : Nat) : Bool :=
  spacingFt ≤ w.maxHydrantSpacingFt flowGpm

theorem hydrants_monotone (w : WaterSupply) (f a b : Nat) (h : a ≤ b)
    (hb : hydrantsOk w f b = true) : hydrantsOk w f a = true := by
  simp [hydrantsOk] at *; omega

/-- **The board cannot waive.** The only route to relief from the code's letter
is a § 104.9 modification by the official. -/
theorem board_cannot_waive : boardMayWaive = false ∧ appealGround .waiverSought = false := by
  decide

/-- A board with a county employee is improperly constituted, whatever its size. -/
theorem employee_invalidates (b : BoardOfAppeals) (h : 0 < b.countyEmployees) :
    boardValid b = false := by
  simp [boardValid]; omega

/-- § 113.4's range. -/
theorem stop_work_range : stopWorkFine false = some (200_00, 500_00) ∧ stopWorkFine true = none := by
  decide

/-- An emergency excuses the written stop-work order. -/
theorem emergency_no_writing : writtenOrderRequired true = false := rfl

/-- An unsecured vacant structure is unsafe without more. -/
theorem vacant_unsecured_unsafe : isUnsafe { vacantUnsecured := true } = true := by decide

/-- § 114.5: no service without a copy affixed to the structure. -/
theorem service_needs_affixing (s : Service) (r : Bool) : properlyServed s r false = false := by
  cases s <;> rfl

/-- **The § 114.4 cross-reference is empty**: § 105.1.5 is satisfied by any repair. -/
theorem restoration_cross_reference_empty (o : Bool) : section105_1_5Requirement o = true := rfl

/-- Convenience never justifies disabling a protection system. -/
theorem no_convenience_disable : mayDisable .convenience = false := rfl

/-- Overcrowding by even one person lets the official stop an event. -/
theorem one_over_stops (n : Nat) : mayStopEvent (n + 1) n false false = true := by
  simp [mayStopEvent]

/-! ### Worked cases -/

-- Appendix C adopted; Appendix E not.
example : appendixAdopted 'C' = true ∧ appendixAdopted 'E' = false := by decide
-- A shop closed 45 days is reclassified "U" and treated as new.
example : constructionProvisionsApply false false false false 45 = true := by decide
-- Personal delivery with a copy posted on the door.
example : properlyServed .personal false true = true := by decide
-- A flat $100 schedule: a $100 permit plus $100 for starting early is $200.
def flatSchedule : FeeSchedule :=
  { permitFee := fun _ _ => 100_00, earlyStartFee := fun _ _ => 100_00,
    refund := fun _ => 0, refund_le := fun _ => Nat.zero_le _ }
example : totalOwed flatSchedule "sprinkler" 0 true = 200_00 := by decide

end TxLaw.Harris.Rules.FireCode2
