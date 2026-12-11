import TxLaw.Harris.Rules.Core

/-!
# Harris County Code, Chapter 20: Food Establishments (part 2)

The provisions `TxLaw.Harris.Rules.FoodEstablishments` leaves aside: the
Preface's permit requirement and the county's powers to add, prohibit, waive
and modify; the definitions (Sec 2); the application (4A); inspection and
conditions (4B); false statements (4E); fees before issuance (4F); posting
(4G); reporting food handler certificates (4J); operating to 25 TAC chs. 228
and 229 (4L, 10A); denial, suspension, revocation and their hearing (5A, 5B,
5D, 5E); reinstatement (5F, 5G); the hearing on permit conditions (6B, 6C);
the injunction (Sec 8); mobile-unit live animals, restrooms, mobility and
fire-marshal inspection (9F, 9G, 9I, 9K); and enforcement and citations
(Sec 12).

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs.

**Values the text points to but does not state**, kept as parameters:
* the outstanding fees (4F; Sec 11 amounts are in `FoodEstablishments`, "PHS
  policy" is not in the data);
* the risk assessment that sets permit conditions (4B) – `riskWarrants`;
* the period during which a revoked holder may not reapply (5G) –
  `reapplyBarDays`, which no provision of the chapter fixes;
* "PHS policy" on reporting handler certificates (4J) – `policyMet`.

Findings stated below as theorems or comments:
* 5F covers a "suspended or denied" permit; 5G a "revoked" one, yet 5G then
  speaks of the "permit denial or suspension" remaining in effect
  (`reinstatement_5G_mentions_other_actions`).
* 5F's last sentence keeps only a *suspension* in effect until re-inspection,
  though 5F also covers denials (`fivef_denial_not_kept`).
* 5A, like ch. 43 Sec 6A, allows action only after notice and a hearing
  opportunity (`no_action_without_hearing`).
* Sec 8 lets the County Attorney enjoin only operating without a permit; unlike
  ch. 43 Sec 9 it gives no civil penalty and reaches no other violation
  (`injunction_only_for_no_permit`).
* 9G refuses a permit if the toilets are portable, and requires them inside a
  business establishment – the two tests overlap (`portable_never_ok`).
* Sec 12's citation must name the person, charge and court date/place
  (`citation_complete`).
-/

namespace TxLaw.Harris.Rules.FoodEstablishments2

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Kinds of operation the chapter and its Preface name. -/
inductive Kind where
  | fixed | retailStore | temporary | farmersMarket | mobileUnit | roadsideVendor
  deriving DecidableEq, Repr

/-- Adverse actions on a permit (5A). -/
inductive Action where
  | deny | suspend | revoke
  deriving DecidableEq, Repr

/-- The written application (4A). -/
structure Application where
  nameAndAddress : Bool
  locationAndType : Bool
  feeIncluded : Bool
  signed : Bool
  /-- Texas or U.S. photo ID for the person responsible for business operations. -/
  photoId : Bool
  falseStatement : Bool := false
  /-- Paid by a check returned for insufficient funds. -/
  nsfCheck : Bool := false
  deriving DecidableEq, Repr

/-- How a hearing notice is delivered (5B). -/
inductive Delivery where
  | hand | electronic | registeredMail | certifiedMail | regularMail
  deriving DecidableEq, Repr

inductive Recipient where
  | permitHolder | personInCharge | lastKnownAddressOfHolder | other
  deriving DecidableEq, Repr

/-- A mobile unit's toilet arrangement (9G). -/
structure Restroom where
  writtenPermission : Bool
  permissionKeptOnUnit : Bool
  insideBusiness : Bool
  flushToilet : Bool
  handLavatoryHotColdPressure : Bool
  portable : Bool
  /-- Meets 25 TAC ch. 228 (external standard). -/
  meetsTAC228 : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Preface and definitions -/

/-- Preface: "Harris County by order requires food service establishments in
unincorporated areas ..., including areas in the extraterritorial
jurisdiction of a municipality, to obtain a permit". -/
def prefacePermitRequired (unincorporatedOrETJ : Bool) : Bool := unincorporatedOrETJ

/-- Preface (25 TAC 228.221, 228.222, LGC 352.016, Transp. Code ch. 285): what
the county may do, by kind of operation. -/
inductive Power where
  | addRequirements | prohibitTCS | waiveOrModify
  deriving DecidableEq, Repr

/-- The powers the Preface grants for each kind. Waiver or modification is
granted for mobile and temporary operations only, and only "when no health
hazard will result"; for mobile units it is limited to "physical facilities".
Roadside vendors and mobile-unit proximity get additional requirements only. -/
def prefacePower (k : Kind) (p : Power) (hazardWouldResult : Bool) : Bool :=
  match k, p with
  | .mobileUnit, .addRequirements | .temporary, .addRequirements
  | .roadsideVendor, .addRequirements => true
  | .mobileUnit, .prohibitTCS | .temporary, .prohibitTCS => true
  | .mobileUnit, .waiveOrModify | .temporary, .waiveOrModify => !hazardWouldResult
  | _, _ => false

/-- Sec 2: terms mean what Health & Safety Code ch. 437 and 25 TAC ch. 228 say;
"Public Health Services" (PHS) is Harris County Public Health. -/
def sec2PHS : String := "Harris County Public Health"

/-! ### Sec 4: issuance -/

/-- Sec 4A: complete application. -/
def sec4AComplete (a : Application) : Bool :=
  a.nameAndAddress && a.locationAndType && a.feeIncluded && a.signed && a.photoId

/-- Sec 4A: "An incomplete application will not be processed, even if initially
accepted." -/
def sec4AProcessed (a : Application) : Bool := sec4AComplete a

/-- Sec 4A, 4E: grounds to deny or revoke – incomplete, false, or an NSF check
(4A: "may result in revocation"). -/
def sec4MayDenyOrRevoke (a : Application) : Bool :=
  !sec4AComplete a || a.falseStatement || a.nsfCheck

/-- Sec 4A: renewals are annual (months). -/
def renewalMonths : Nat := 12

/-- Sec 4B: inspection before an initial permit **and** a renewal. -/
def sec4BInspectionRequired (_renewal : Bool) : Bool := true

/-- Sec 4B: food is prepared and stored only in the areas PHS approved. -/
def sec4BAreaOk (usedAreas approved : List String) : Bool :=
  usedAreas.all (approved.contains ·)

/-- Sec 4B: conditions may be placed or removed, determined by the risk
assessment and/or a Fire Marshal Conditional Certificate of Compliance. The
assessment itself is not in the text: `riskWarrants`. -/
def sec4BMayCondition (riskWarrants conditionalFireCertificate : Bool) : Bool :=
  riskWarrants || conditionalFireCertificate

/-- Sec 4F: all outstanding and applicable fees (cents) paid before issuance. -/
def sec4FPaid (outstanding paid : Nat) : Bool := outstanding ≤ paid

/-- Sec 4G: the original permit posted at each location; a photocopy is "not
valid as proof of permit". -/
def sec4GPosted (originalPosted : Bool) (_photocopyPosted : Bool) : Bool := originalPosted

/-- Sec 4J: report handler certificates per PHS policy (`policyMet`, not in the
data) and keep a current employee list on site during all hours of operation. -/
def sec4JComplies (policyMet employeeListOnsite : Bool) : Bool := policyMet && employeeListOnsite

/-- Sec 4L, 10A: operated per 25 TAC chs. 228 and 229 (external standard). -/
def sec4LComplies (meetsTAC228 meetsTAC229 : Bool) : Bool := meetsTAC228 && meetsTAC229

/-! ### Sec 5: denial, suspension, revocation -/

/-- Sec 5A: grounds. -/
def sec5AGrounds (noncompliant substantialHazard : Bool) : Bool :=
  noncompliant || substantialHazard

/-- Sec 5A: only after notice and an opportunity for a hearing. -/
def sec5AMayAct (grounds noticeServed hearingOffered : Bool) : Bool :=
  grounds && noticeServed && hearingOffered

/-- Sec 5B: proper service, as in ch. 43 Sec 6B. -/
def sec5BProperlyServed (d : Delivery) (r : Recipient) (returnReceipt copyFiled : Bool) : Bool :=
  copyFiled &&
  match d, r with
  | .hand, .permitHolder | .hand, .personInCharge => true
  | .electronic, .permitHolder | .electronic, .personInCharge => true
  | .registeredMail, .lastKnownAddressOfHolder => returnReceipt
  | .certifiedMail, .lastKnownAddressOfHolder => returnReceipt
  | _, _ => false

/-- Sec 5D, 6B: who may attend a hearing. -/
inductive Attendee where
  | hearingExaminer | phsRepresentative | permitHolder | holderRepresentative | other
  deriving DecidableEq, Repr

def mayAttend : Attendee → Bool
  | .other => false
  | _ => true

/-- Sec 5D, 6B: the examiner presides and gives the oath; the hearing is
electronically recorded; both sides may call and cross-examine witnesses. -/
structure Hearing where
  examinerPresides : Bool
  recorded : Bool
  deriving DecidableEq, Repr

def hearingProper (h : Hearing) : Bool := h.examinerPresides && h.recorded

/-- Sec 5E, 6C: the Executive Director's final finding. -/
inductive Finding where
  | sustain | modify | rescind
  deriving DecidableEq, Repr

/-- Sec 5E: after a final adverse order the establishment must cease operations
needing a permit; operating anyway draws citations or referral. -/
def sec5EMustCease (finalAdverse : Bool) : Bool := finalAdverse

def sec5EEnforcementWarranted (finalAdverse stillOperating : Bool) : Bool :=
  finalAdverse && stillOperating

/-- Sec 5F covers suspended or denied permits; 5G revoked ones. -/
def coveredBy5F : Action → Bool
  | .suspend | .deny => true
  | .revoke => false

def coveredBy5G : Action → Bool
  | .revoke => true
  | _ => false

/-- Sec 5G: the actions 5G's own text says "will remain in effect". -/
def namedRemaining5G : Action → Bool
  | .deny | .suspend => true
  | .revoke => false

/-- Sec 5F: the action that "will remain in effect until a re-inspection". -/
def namedRemaining5F : Action → Bool
  | .suspend => true
  | _ => false

/-- Sec 5F, 5G: the Director *may* reinstate once corrections and controls are
shown, PHS finds no remaining risk, any training ordered is done, and every
condition of the Director's orders is met. -/
def mayReinstate (corrected noRisk trainingDone ordersMet : Bool) : Bool :=
  corrected && noRisk && trainingDone && ordersMet

/-- Sec 5G: after a final revocation the holder may apply for a new permit once
any bar on reapplying (`reapplyBarDays`, not fixed in the chapter) has run. -/
def sec5GMayReapply (daysSinceFinal reapplyBarDays : Nat) : Bool :=
  reapplyBarDays ≤ daysSinceFinal

/-! ### Sec 6: hearing on conditions -/

/-- Sec 6B: at a conditions hearing PHS may review "each inspection report and
risk assessment"; Sec 6C: the Director sustains, modifies or rescinds; one copy
to the holder, one on file. -/
def sec6CCopies : Nat := 2

/-! ### Sec 8: injunction -/

/-- Sec 8: the County Attorney may sue to enjoin any of the listed kinds "from
operating without a permit, if one is required". -/
def sec8MaySue (_k : Kind) (operatingWithoutRequiredPermit : Bool) : Bool :=
  operatingWithoutRequiredPermit

/-! ### Sec 9: mobile units -/

/-- Sec 9F: live animals excluded from the immediately adjacent area. -/
def sec9FComplies (liveAnimalAdjacent : Bool) : Bool := !liveAnimalAdjacent

/-- Sec 9G: the permit is approved only for an acceptable restroom. -/
def sec9GApprovable (r : Restroom) : Bool :=
  r.writtenPermission && r.insideBusiness && r.flushToilet &&
    r.handLavatoryHotColdPressure && r.meetsTAC228 && !r.portable

/-- Sec 9G: the unit may operate only while the toilet facility is open, with
the permission kept on board. -/
def sec9GMayOperate (r : Restroom) (facilityOpen : Bool) : Bool :=
  sec9GApprovable r && r.permissionKeptOnUnit && facilityOpen

/-- Sec 9G: after a relocation, new written permission must be acquired and
presented. -/
def sec9GRelocationOk (relocated newPermissionPresented : Bool) : Bool :=
  !relocated || newPermissionPresented

/-- Sec 9I: demonstrate mobility at any reasonable time on request of PHS or a
peace officer. -/
def sec9IComplies (requested reasonableTime demonstrated : Bool) : Bool :=
  !(requested && reasonableTime) || demonstrated

/-- Sec 9K: where the Fire Marshal may inspect a mobile unit. -/
inductive Place where
  | rightOfWay | parkingLot | privateLot
  deriving DecidableEq, Repr

def sec9KFireMarshalMayInspect : Place → Bool
  | .rightOfWay | .parkingLot => true
  | .privateLot => false

/-! ### Sec 12: enforcement -/

/-- Sec 12: denying access to the Executive Director or a representative in
performing duties is a violation. -/
def sec12Violation (deniedAccess : Bool) : Bool := deniedAccess

/-- Sec 12: who may issue a citation – trained PHS employees (H&S Code
§§ 121.031–.032, order of Feb 24, 1998) for violations in the unincorporated
county or ETJ. -/
def sec12MayCite (trainedPHSEmployee inUnincorporatedOrETJ : Bool) : Bool :=
  trainedPHSEmployee && inUnincorporatedOrETJ

/-- Sec 12: a citation states name, violation, and time and place to appear. -/
structure Citation where
  name : Bool
  violation : Bool
  timeAndPlace : Bool
  deriving DecidableEq, Repr

def sec12CitationValid (c : Citation) : Bool := c.name && c.violation && c.timeAndPlace

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. Secs 1 and 13 (purpose,
severability) and Secs 9 and 10 (bare pointers to 25 TAC ch. 228) are in the
chapter's coverage CSV. -/
def countyCites : List (Nat × String) :=
  [(20, "Food_Establishment_Regulations_Preface"),
   (20, "Sec_2_Definitions_For_Food_Establishment_Regulations"),
   (20, "Sec_4A_Application"), (20, "Sec_4B_Inspection"), (20, "Sec_4E_False_Statement"),
   (20, "Sec_4F_Outstanding_Fees"), (20, "Sec_4G_Posting_Permits"),
   (20, "Sec_4J_Report_Of_Certificates"), (20, "Sec_4L_TAC_Requirements"),
   (20, "Sec_5A_Permit_Hearings"), (20, "Sec_5B_Service_Of_Notice"),
   (20, "Sec_5D_Hearing_Procedures"), (20, "Sec_5E_Findings_Of_The_Hearing"),
   (20, "Sec_5F_Inspection_For_Reinstatement"), (20, "Sec_5G_Application_For_Reinstatement"),
   (20, "Sec_6B_Hearing_Procedures"), (20, "Sec_6C_Findings_Of_The_Hearing"),
   (20, "Sec_8_Injunction"), (20, "Sec_9F_Live_Animals"), (20, "Sec_9G_Restrooms"),
   (20, "Sec_9I_Mobility"), (20, "Sec_9K_Inspection_By_Fire_Marshal"),
   (20, "Sec_10A_TAC_Requirements"),
   (20, "Sec_12_Enforcement_Of_Food_Establishment_Regulations")]

#guard countyCitesExist countyCites

/-- No denial, suspension or revocation without a hearing opportunity. -/
theorem no_action_without_hearing (g n : Bool) : sec5AMayAct g n false = false := by
  cases g <;> cases n <;> rfl

/-- Every action is covered by exactly one of 5F and 5G. -/
theorem reinstatement_partition (a : Action) : coveredBy5F a = !coveredBy5G a := by
  cases a <;> rfl

/-- **5G's tail speaks of other actions.** 5G is for revoked permits, but it says
"the permit denial or suspension will remain in effect". -/
theorem reinstatement_5G_mentions_other_actions :
    coveredBy5G .revoke = true ∧ namedRemaining5G .revoke = false ∧
    namedRemaining5G .deny = true ∧ coveredBy5G .deny = false := by decide

/-- **5F keeps only a suspension in effect**, though it covers denials too. -/
theorem fivef_denial_not_kept : coveredBy5F .deny = true ∧ namedRemaining5F .deny = false := by
  decide

/-- **Sec 8 is narrow:** a permitted establishment violating other rules cannot be
enjoined under it. -/
theorem injunction_only_for_no_permit (k : Kind) : sec8MaySue k false = false := rfl

/-- A portable toilet never satisfies 9G. -/
theorem portable_never_ok (r : Restroom) (h : r.portable = true) : sec9GApprovable r = false := by
  simp [sec9GApprovable, h]

/-- A unit cannot operate when the host business is closed. -/
theorem closed_host_no_operation (r : Restroom) : sec9GMayOperate r false = false := by
  simp [sec9GMayOperate]

/-- Any false statement or NSF check is a ground to deny or revoke, however
complete the application. -/
theorem false_or_nsf_grounds (a : Application) (h : a.falseStatement = true ∨ a.nsfCheck = true) :
    sec4MayDenyOrRevoke a = true := by
  rcases h with h | h <;> simp [sec4MayDenyOrRevoke, h]

/-- A photocopy alone is never a posted permit. -/
theorem photocopy_not_posting : sec4GPosted false true = false := rfl

/-- The Preface gives no waiver power for fixed establishments, and none for
mobile or temporary ones where a hazard would result. -/
theorem waiver_limits (k : Kind) : prefacePower k .waiveOrModify true = false := by
  cases k <;> rfl

/-- A reapplication bar of any length is honoured: one day short is too early. -/
theorem reapply_bar (b : Nat) : sec5GMayReapply b b = true ∧ (0 < b → sec5GMayReapply (b - 1) b = false) := by
  constructor
  · simp [sec5GMayReapply]
  · intro h; simp [sec5GMayReapply]; omega

/-- **A citation needs all three items.** -/
theorem citation_complete (c : Citation) :
    sec12CitationValid c = true ↔ c.name = true ∧ c.violation = true ∧ c.timeAndPlace = true := by
  cases c with
  | mk a b d => cases a <;> cases b <;> cases d <;> decide

/-- Reinstatement is discretionary and needs every condition. -/
theorem reinstate_needs_orders (c n t : Bool) : mayReinstate c n t false = false := by
  cases c <;> cases n <;> cases t <;> rfl

/-- 9K: the Fire Marshal's power stops at rights-of-way and parking lots. -/
theorem fire_marshal_places : sec9KFireMarshalMayInspect .privateLot = false := rfl

/-! ### Worked cases -/

/-- A food truck using the restroom of the store it parks at. -/
def storeRestroom : Restroom :=
  { writtenPermission := true, permissionKeptOnUnit := true, insideBusiness := true,
    flushToilet := true, handLavatoryHotColdPressure := true, portable := false,
    meetsTAC228 := true }

example : sec9GMayOperate storeRestroom true = true := by decide
example : sec9GMayOperate storeRestroom false = false := by decide
-- An application paid by a bounced check.
example : sec4MayDenyOrRevoke ⟨true, true, true, true, true, false, true⟩ = true := by decide
-- Asked by a deputy at noon and the truck cannot move: violation.
example : sec9IComplies true true false = false := by decide

end TxLaw.Harris.Rules.FoodEstablishments2
