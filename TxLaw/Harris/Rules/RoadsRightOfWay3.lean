import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41, Subchapter 41B (part 3): suspension, revocation, appeals, contempt, bonds

Secs 32–38, Table 1 (Bonds), Type of Bonds and Bond Forms of the *Rules ...
for the Construction of Facilities within Harris County and the Harris County
Flood Control District Rights-of-Way* (Order of 7-28-2020; Secs 35–36 as
amended or added by Order of 8-29-2023). Parts 1 and 2 are
`TxLaw.Harris.Rules.RoadsRightOfWay` and `RoadsRightOfWay2`; each file stands
alone. Written from the text in `data/derived/harris/text.jsonl`, in three
passes as in `TxLaw.Rules.Theft`.

**Units.** Money in cents; periods in days (calendar days unless "working
days"); pipeline runs in feet.

Findings stated as theorems:
* **Table 1 has a hole for toll roads.** For Work under, across or over a toll
  road the minimum bond is $50,000 when the cost is "$50,000.00 or Less" and
  100% of cost when "More than $55,000.00"; a cost between $50,000.01 and
  $55,000.00 has no bond amount (`hctra_bond_gap`). The HCFCD rows, by
  contrast, meet at $25,000 (`hcfcd_bond_total`).
* Every ground for revocation is a ground for suspension (Sec 32 lists "Any
  grounds for revocation ... in Section 33"), so a revocable Certificate is
  always suspendable (`revocation_implies_suspension`).
* Sec 27 gives 30 days to appeal a variance denial, but Sec 35 sets no time to
  appeal a suspension (`suspension_appeal_has_no_deadline`).
* Sec 36 deems a Certificate approved (or an inspection decision waived) if
  Commissioners Court does not act within 60 days; Sec 35(E) review of the
  Hearing Examiner has no such clock (`sec36_deemed_approval`,
  `sec35_review_has_no_clock`).
* Sec 35 lets "an Applicant" appeal a suspension; a ROW User who is not the
  Applicant has no appeal route in the text, though Sec 32 lets the County
  Engineer suspend by advising either (`row_user_cannot_appeal`).
* Sec 34 suspends a Certificate when the revocation complaint is *posted*, with
  no Sec 32 ground required (`posting_suspends`).
* Sec 35 is lettered B–E with no A; Secs 37–39 carry the Order's §§ 36–38
  because Sec 36 was inserted in 2023 (`order_section_offset`).

Not modelled: the conduct of hearings beyond their time limits, the content
of contempt orders, and Local Government Code § 81.023 itself (its fine and
jail limits are parameters). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.RoadsRightOfWay3

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Sec 32: the grounds for suspension. -/
inductive SuspensionGround where
  | nonComplianceWithRules
  | nonComplianceWithCertificate
  | deviationAndRefusalToCorrect
  | trafficControlNotTMUTCD
  | hazard
  | revocationGround
  deriving DecidableEq, Repr

/-- Sec 33: the grounds for revocation. -/
inductive RevocationGround where
  /-- Material deviation from the drawings, or a pattern showing intent to avoid conformity. -/
  | materialDeviation
  /-- Proceeding while suspended, other than abatement Work. -/
  | workWhileSuspended
  /-- Violence or threats to keep officials or inspectors from inspecting. -/
  | violenceOrThreats
  /-- Falsified or misleading information in the application. -/
  | falsifiedApplication
  deriving DecidableEq, Repr

/-- Who holds or works under a Certificate. -/
inductive Party where
  | applicant | rowUser
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Sec 32: suspension -/

/-- Sec 32: the listed grounds; "Any grounds for revocation ... in Section 33"
is one of them. -/
def isSuspensionGround (_ : SuspensionGround) : Bool := true

/-- Sec 32 ¶6 last item: a revocation ground as a suspension ground. -/
def RevocationGround.asSuspension (_ : RevocationGround) : SuspensionGround := .revocationGround

/-- Sec 32 ¶2: a Certificate is suspended when the County Engineer or inspector
advises the Applicant or ROW User, and/or posts a written notice at the site. -/
def sec32_suspended (advised posted : Bool) : Bool := advised || posted

/-- Sec 32 ¶3: once the notice is posted, all Work stops except Work needed to
abate the suspension. -/
def sec32_workAllowed (suspended abatementWork : Bool) : Bool := !suspended || abatementWork

/-- Who removes the suspension notice. -/
inductive Remover where
  | countyEngineerOrInspector | other
  deriving DecidableEq, Repr

/-- Sec 32 ¶3: abated when corrective Work is done and passes inspection,
evidenced by removal of the notice by the County Engineer or inspector;
removal by anyone else "will be ineffective". -/
def sec32_abated (correctiveDone passedInspection : Bool) (removedBy : Option Remover) : Bool :=
  correctiveDone && passedInspection && removedBy == some .countyEngineerOrInspector

/-! ### Sec 33: revocation grounds -/

/-- Sec 33: whether the facts make out a revocation ground. -/
def sec33_revocable (grounds : List RevocationGround) : Bool := !grounds.isEmpty

/-! ### Sec 34: revocation procedure -/

/-- Sec 34 ¶1: the Hearing Examiner (appointed by Commissioners Court) sets a
hearing "as soon as practicable, but not more than 30 days after receiving the
complaint". -/
def sec34_hearingTimely (daysAfterComplaint : Nat) : Bool := daysAfterComplaint ≤ 30

/-- Sec 34 ¶2: of the Complaint and Hearing Notice, the original goes to the
Clerk, one copy to the County Engineer, two copies to the Serving Agent. -/
def sec34_copies : List (String × Nat) :=
  [("Clerk of Commissioners Court (original)", 1), ("County Engineer", 1), ("Serving Agent", 2)]

/-- How service was made (Sec 34 ¶3). -/
inductive Service where
  | handedToApplicant | handedToPersonInCharge | posted
  deriving DecidableEq, Repr

/-- Sec 34 ¶3: hand to the Applicant; if the Applicant is not an individual or
cannot be found on site, to the person who appears to be in charge; if no one
can be found, post over the Certificate and/or Notice of Suspension. -/
def sec34_service (applicantIndividualOnSite anyoneOnSite : Bool) : Service :=
  if applicantIndividualOnSite then .handedToApplicant
  else if anyoneOnSite then .handedToPersonInCharge
  else .posted

/-- Sec 34 ¶3: "Upon posting of the Complaint and Hearing Notice, the
Certificate shall be suspended." -/
def sec34_suspendsCertificate (s : Service) : Bool := s == .posted

/-- Sec 34 ¶5: the Examiner may proceed only if the return has come back and
shows service perfected. -/
def sec34_mayProceed (returnReturned servicePerfected : Bool) : Bool :=
  returnReturned && servicePerfected

/-! ### Sec 35: appeals of suspensions and variance denials -/

/-- What can be appealed under Sec 35. -/
inductive Sec35Matter where
  | suspension | varianceDenial
  deriving DecidableEq, Repr

/-- Sec 35 ¶1: "If an Applicant has his or her Certificate suspended, or is
denied a variance request, he may appeal". -/
def sec35_mayAppeal (p : Party) : Bool := p == .applicant

/-- Filing deadlines: Sec 27 ¶3 gives 30 days after receipt for a variance
denial; neither Sec 32 nor Sec 35 gives one for a suspension (`none`). -/
def appealDeadlineDays : Sec35Matter → Option Nat
  | .varianceDenial => some 30
  | .suspension => none

/-- Is an appeal filed `d` days after receipt timely? -/
def appealTimely (m : Sec35Matter) (d : Nat) : Bool :=
  match appealDeadlineDays m with
  | none => true
  | some n => d ≤ n

/-- The Sec 35 timetable for one appeal. Days. -/
structure Sec35Case where
  /-- Days from receipt of the written complaint to the hearing. -/
  hearingDays : Nat
  /-- Working days from the hearing to the written decision. -/
  decisionWorkingDays : Nat
  /-- Days from filing of the decision to a written objection (`none`: no objection). -/
  objectionDays : Option Nat
  deriving DecidableEq, Repr

/-- Sec 35 ¶2: hearing "within 30 days of the receipt"; ¶C: decision "within
three working days of the Hearing". -/
def sec35_examinerTimely (c : Sec35Case) : Bool := c.hearingDays ≤ 30 && c.decisionWorkingDays ≤ 3

/-- Sec 35(E): an objection to the Examiner's decision is filed with the Clerk
"within 10 days from the date the Examiner's decision is filed". -/
def sec35_objectionTimely (days : Nat) : Bool := days ≤ 10

/-- Sec 35 ¶6, (E): the suspension stays in force pending the Examiner's
decision and pending Commissioners Court review. -/
def sec35_suspensionAbatedByAppeal (_appealPending : Bool) : Bool := false

/-- Sec 35(E): Commissioners Court "may either affirm or reverse"; the text
gives no time for it to act. Outcome after `days` with no action: still pending. -/
inductive Review where
  | affirmed | reversed | pending
  deriving DecidableEq, Repr

/-- Sec 35(E): what happens when Commissioners Court has not acted. -/
def sec35_noAction (_days : Nat) : Review := .pending

/-- Sec 35 ¶1: an appellant must use this procedure before going to court;
applying for a Certificate waives challenging the Rules before exhausting it. -/
def sec35_mayGoToCourt (exhausted : Bool) : Bool := exhausted

/-! ### Sec 36: appeals of Certificate and inspection decisions -/

/-- What can be appealed under Sec 36. -/
inductive Sec36Matter where
  | certificateDenial | conditionalApproval | inspectionDetermination
  deriving DecidableEq, Repr

/-- Sec 36 ¶2: filed through E-Permits "no later than 15 days after the date
the decision being appealed is made". -/
def sec36_timely (daysAfterDecision : Nat) : Bool := daysAfterDecision ≤ 15

/-- Sec 36 ¶2: the contents an appeal must specify. Certificate appeals: (a)
Applicant, address and project number; (b) the plan comments appealed; (c)
the disputed issues; (d) contact for notices. Inspection appeals: (a) project
number; (b) disputed issues; (c) contact. -/
def sec36_itemsRequired : Sec36Matter → Nat
  | .certificateDenial | .conditionalApproval => 4
  | .inspectionDetermination => 3

/-- Outcome of a Sec 36 appeal. -/
inductive Sec36Outcome where
  | affirmed | reversed | deemedApproved | waived | pending
  deriving DecidableEq, Repr

/-- Sec 36 ¶3: if Commissioners Court does not affirm or reverse "within 60
days after the appeal is filed", the application is "considered approved",
or the inspection determination "is waived". `acted` is the Court's decision,
if any, and the day it came. -/
def sec36_outcome (m : Sec36Matter) (acted : Option (Bool × Nat)) (today : Nat) : Sec36Outcome :=
  match acted with
  | some (affirm, d) =>
      if d ≤ 60 then (if affirm then .affirmed else .reversed)
      else match m with
        | .inspectionDetermination => .waived
        | _ => .deemedApproved
  | none =>
      if today ≤ 60 then .pending
      else match m with
        | .inspectionDetermination => .waived
        | _ => .deemedApproved

/-! ### Secs 37–38: complaints and contempt -/

/-- Sec 37: any Person with knowledge of a violation may complain to
Commissioners Court; if the County Engineer files, the County Attorney
prosecutes. Returns whether the County Attorney prosecutes. -/
def sec37_countyAttorneyProsecutes (filedByCountyEngineer : Bool) : Bool := filedByCountyEngineer

/-- Sec 38: the punishment limits come from Local Government Code § 81.023,
which the Rules invoke but do not restate; they are parameters. -/
structure ContemptLimits where
  /-- Maximum fine, cents. -/
  maxFine : Nat
  /-- Maximum imprisonment, hours. -/
  maxJailHours : Nat

/-- Sec 38: a violation of the Rules, or of the representation made by anyone
the County Engineer authorizes to Work, is contempt of Commissioners Court. -/
def sec38_contempt (violatesRules violatesRepresentation : Bool) : Bool :=
  violatesRules || violatesRepresentation

/-- Sec 38: a punishment within the § 81.023 limits. -/
def sec38_punishmentOk (l : ContemptLimits) (fine jailHours : Nat) : Bool :=
  fine ≤ l.maxFine && jailHours ≤ l.maxJailHours

/-- Source notes: the section of the Order each section of this Subchapter
carries. Secs 1–35 carry the same number; Sec 36 was added by the Order of
8-29-2023 and carries none; Secs 37–39 carry §§ 36–38. -/
def orderSection (sec : Nat) : Option Nat :=
  if sec ≤ 35 then some sec else if sec == 36 then none else some (sec - 1)

/-! ### Table 1: bonds -/

/-- Work in HC ROW, by the Table 1 line it falls under. -/
inductive HcWork where
  /-- "Road Crossing other than storm sewer bores, tunnels, median
  modifications, turn lanes, roadway open cuts or widenings." -/
  | roadCrossing
  /-- "Per Linear Foot, other than irrigation", feet. -/
  | linear (feet : Nat)
  /-- "per foot for irrigation line installation in ROW", feet. -/
  | irrigation (feet : Nat)
  /-- "Per Traffic Signal", construction cost in cents. -/
  | trafficSignal (cost : Nat)
  /-- "Per median modification, turn lane, road widening, storm sewer bore,
  and tunnel or roadway open cut", construction cost in cents. -/
  | majorItem (cost : Nat)
  deriving DecidableEq, Repr

/-- Table 1, HC ROW: $5,000 per road crossing; $8.00 per linear foot;
$2.00 per foot of irrigation line; the greater of $80,000 and 100% of cost
per traffic signal; the greater of $40,000 and 100% of cost per median
modification, turn lane, widening, storm sewer bore, tunnel or open cut. -/
def hcBond : HcWork → Nat
  | .roadCrossing => 5_000_00
  | .linear ft => 8_00 * ft
  | .irrigation ft => 2_00 * ft
  | .trafficSignal c => max 80_000_00 c
  | .majorItem c => max 40_000_00 c

/-- Table 1, HCFCD ROW: $25,000 for Work costing $25,000 or less; 100% of the
construction cost above that. -/
def hcfcdBond (cost : Nat) : Nat :=
  if cost ≤ 25_000_00 then 25_000_00 else cost

/-- Table 1, toll roads: $50,000 for Work costing "$50,000.00 or Less"; 100% of
cost when "More than $55,000.00". `none` where the table has no row. -/
def hctraBond (cost : Nat) : Option Nat :=
  if cost ≤ 50_000_00 then some 50_000_00
  else if 55_000_00 < cost then some cost
  else none

/-- "Type of Bonds" ¶4: the amount and terms are "determined by the schedule
above or by the County Engineer". An amount the County Engineer sets
(`override`) replaces the table figure. -/
def bondAmount (table : Option Nat) (override : Option Nat) : Option Nat :=
  match override with
  | some a => some a
  | none => table

/-! ### Type of Bonds -/

/-- "Type of Bonds" ¶1: the forms a bond payable to HC may take. -/
inductive BondType where
  | twoPersonalSureties | corporateSurety | personal
  /-- ¶3: one perpetual bond, executed solely by the entity, covering all its
  later Facilities in HC road or HCFCD ROW. -/
  | perpetual
  deriving DecidableEq, Repr

/-- "Type of Bonds" ¶1, ¶3: a personal or perpetual bond needs Commissioners
Court's acceptance, in its sole discretion, on proof of financial
responsibility. The text places "if acceptable to the Commissioners Court"
after "a personal bond"; it is read as qualifying that bond only. -/
def bondAcceptable (t : BondType) (courtAccepts : Bool) : Bool :=
  match t with
  | .twoPersonalSureties | .corporateSurety => true
  | .personal | .perpetual => courtAccepts

/-- Miles or part of a mile, from feet (5,280 ft to the mile). -/
def milesOrPart (feet : Nat) : Nat := (feet + 5279) / 5280

/-- "Type of Bonds" ¶1–3: how many bonds a Facility needs — one per crossing
plus one per mile or part of a mile run parallel within the ROW; one bond in
all for one continuous Facility; none new if a perpetual bond is on file (Sec
10 ¶4). -/
def bondsNeeded (crossings parallelFeet : Nat) (continuous perpetualOnFile : Bool) : Nat :=
  if perpetualOnFile then 0
  else if continuous then 1
  else crossings + milesOrPart parallelFeet

/-- "Bond Forms": "All bond forms are to be promulgated by the County Engineer." -/
def bondFormsBy : String := "County Engineer of Harris County"

/-- "Type of Bonds" ¶4: each bond is conditioned on the Utility being
constructed, maintained and repaired to the Rules' minimum requirements. The
bond can be called when that condition fails. -/
def bondCallable (compliesWithRules : Bool) : Bool := !compliesWithRules

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(41, "Sec_32_Certificate_Suspension_Procedures"), (41, "Sec_33_Certificate_Revocation"),
   (41, "Sec_34_Certification_Revocation_Procedures"),
   (41, "Sec_35_Appeals_For_Suspensions_And_Variance_Requests"),
   (41, "Sec_36_Appeals_For_Certificate_And_Inspection_Decisions"),
   (41, "Sec_37_Violation_Of_Conditions_Of_Rules"), (41, "Sec_38_Contempt_Of_Commissioners_Court"),
   (41, "Table_1_Bonds"), (41, "Type_Of_Bonds"), (41, "Bond_Forms")]

#guard countyCitesExist countyCites

/-- The state section Sec 38 invokes. -/
def cites : List (Code × String) := [(.LG, "81.023")]

#guard citesExist cites

/-! ### Suspension and revocation -/

/-- Every revocation ground is a suspension ground (Sec 32, last item). -/
theorem revocation_implies_suspension (g : RevocationGround) :
    isSuspensionGround g.asSuspension = true := rfl

/-- Work while suspended is itself a revocation ground (Sec 33), so breaking
the Sec 32 stop order exposes the Certificate to revocation. -/
theorem stop_order_backed_by_revocation (abatement : Bool) (h : abatement = false) :
    sec32_workAllowed true abatement = false ∧ sec33_revocable [.workWhileSuspended] = true := by
  subst h; decide

/-- Only the County Engineer or inspector can lift a suspension (Sec 32 ¶3). -/
theorem only_engineer_lifts (c p : Bool) : sec32_abated c p (some .other) = false := by
  simp [sec32_abated]

/-- **Posting the revocation complaint suspends the Certificate (Sec 34),**
whether or not a Sec 32 ground has been found; handing it to someone does not. -/
theorem posting_suspends :
    sec34_suspendsCertificate (sec34_service false false) = true ∧
      sec34_suspendsCertificate (sec34_service true true) = false ∧
      sec34_suspendsCertificate (sec34_service false true) = false := by decide

/-- A corporate Applicant is never served by hand: the person in charge or the
post (Sec 34 ¶3: "If the Applicant is not an individual"). -/
example : sec34_service false true = .handedToPersonInCharge := rfl

/-- Four copies of the Complaint and Hearing Notice in all (Sec 34 ¶2). -/
theorem four_copies : (sec34_copies.map (·.2)).foldl (· + ·) 0 = 4 := by decide

/-- No hearing without a returned, perfected service (Sec 34 ¶5). -/
example : sec34_mayProceed false true = false ∧ sec34_mayProceed true false = false := by decide

/-! ### Appeals -/

/-- **No deadline to appeal a suspension.** Any delay is timely under the text;
a variance denial must be appealed by day 30 (Secs 27, 35). -/
theorem suspension_appeal_has_no_deadline (d : Nat) :
    appealTimely .suspension d = true ∧ (appealTimely .varianceDenial d = true ↔ d ≤ 30) := by
  simp [appealTimely, appealDeadlineDays]

/-- **Only the Applicant may appeal under Sec 35**, though Sec 32 suspends by
advising "the Applicant or ROW User". -/
theorem row_user_cannot_appeal : sec35_mayAppeal .rowUser = false := rfl

/-- An appeal never lifts the suspension (Sec 35 ¶6, (E)). -/
theorem appeal_does_not_abate (b : Bool) : sec35_suspensionAbatedByAppeal b = false := rfl

/-- The longest Sec 35 timetable through the Examiner: 30 days to the hearing,
3 working days to the decision, 10 days to object. -/
example : sec35_examinerTimely ⟨30, 3, some 10⟩ = true ∧ sec35_examinerTimely ⟨31, 3, none⟩ = false ∧
    sec35_objectionTimely 10 = true ∧ sec35_objectionTimely 11 = false := by decide

/-- **Sec 35 review has no clock.** However long Commissioners Court waits,
the matter is still pending. -/
theorem sec35_review_has_no_clock (d : Nat) : sec35_noAction d = .pending := rfl

/-- **Sec 36 deems approval after 60 days.** Silence for 61 days approves a
denied Certificate application and waives an inspection determination. -/
theorem sec36_deemed_approval :
    sec36_outcome .certificateDenial none 61 = .deemedApproved ∧
      sec36_outcome .inspectionDetermination none 61 = .waived ∧
      sec36_outcome .certificateDenial none 60 = .pending ∧
      sec36_outcome .conditionalApproval (some (true, 60)) 60 = .affirmed := by decide

/-- A decision on day 61 comes too late: the application is already approved. -/
example : sec36_outcome .certificateDenial (some (true, 61)) 61 = .deemedApproved := by decide

/-- Sec 36 filing: day 15 is timely, day 16 is not. -/
example : sec36_timely 15 = true ∧ sec36_timely 16 = false := by decide

/-- The three appeal clocks side by side: 30 days (variance denial, Sec 27),
15 days (Certificate and inspection decisions, Sec 36), 10 days (objection to
the Examiner, Sec 35(E)). -/
theorem appeal_clocks :
    appealDeadlineDays .varianceDenial = some 30 ∧ sec36_timely 15 = true ∧
      sec35_objectionTimely 10 = true ∧ sec36_timely 16 = false ∧ sec35_objectionTimely 11 = false := by
  decide

/-- **Order numbering is off by one after Sec 36** (source notes). -/
theorem order_section_offset :
    orderSection 35 = some 35 ∧ orderSection 36 = none ∧ orderSection 37 = some 36 ∧
      orderSection 39 = some 38 := by decide

/-! ### Bonds -/

/-- **The toll road bond table has a gap.** Work costing $52,000 has no
minimum bond in Table 1; at $50,000 and at $55,000.01 the table answers. -/
theorem hctra_bond_gap :
    hctraBond 52_000_00 = none ∧ hctraBond 50_000_00 = some 50_000_00 ∧
      hctraBond 55_000_01 = some 55_000_01 := by decide

/-- The gap is exactly the costs above $50,000 and up to $55,000. -/
theorem hctra_gap_exact (c : Nat) : hctraBond c = none ↔ 50_000_00 < c ∧ c ≤ 55_000_00 := by
  unfold hctraBond
  by_cases h₁ : c ≤ 50_000_00
  · simp only [h₁, ite_true]
    constructor
    · intro h; cases h
    · intro h; omega
  · by_cases h₂ : 55_000_00 < c
    · simp only [h₁, h₂, ite_true, ite_false]
      constructor
      · intro h; cases h
      · intro h; omega
    · simp only [h₁, h₂, ite_false]
      constructor
      · intro _; omega
      · intro _; trivial

/-- The HCFCD rows leave no gap: the bond is always the greater of $25,000 and
the cost. -/
theorem hcfcd_bond_total (c : Nat) : hcfcdBond c = max 25_000_00 c := by
  unfold hcfcdBond
  split <;> omega

/-- Traffic signals and major items never bond below their floor, and never
below cost. -/
theorem hc_bond_floors (c : Nat) :
    80_000_00 ≤ hcBond (.trafficSignal c) ∧ c ≤ hcBond (.trafficSignal c) ∧
      40_000_00 ≤ hcBond (.majorItem c) ∧ c ≤ hcBond (.majorItem c) := by
  simp only [hcBond]
  omega

/-- A County Engineer figure fills the toll road gap (Type of Bonds ¶4). -/
example : bondAmount (hctraBond 52_000_00) (some 52_000_00) = some 52_000_00 := rfl

/-- 1,000 feet of non-irrigation line bonds at $8,000; of irrigation line, $2,000. -/
example : hcBond (.linear 1000) = 8_000_00 ∧ hcBond (.irrigation 1000) = 2_000_00 := by decide

/-- A traffic signal costing $100,000 bonds at $100,000; one costing $60,000 at $80,000. -/
example : hcBond (.trafficSignal 100_000_00) = 100_000_00 ∧
    hcBond (.trafficSignal 60_000_00) = 80_000_00 := by decide

/-- Bonds by count: two crossings and 1.2 miles parallel need four bonds; a
continuous Facility one; a perpetual bond on file none. -/
example : bondsNeeded 2 6336 false false = 4 ∧ bondsNeeded 2 6336 true false = 1 ∧
    bondsNeeded 2 6336 true true = 0 := by decide

/-- "Part of one mile" counts: one foot of parallel run needs a bond, exactly
one mile needs one, one mile and a foot needs two. -/
theorem part_mile_counts : milesOrPart 1 = 1 ∧ milesOrPart 5280 = 1 ∧ milesOrPart 5281 = 2 ∧
    milesOrPart 0 = 0 := by decide

/-- Corporate surety bonds need no Court finding; personal bonds do. -/
example : bondAcceptable .corporateSurety false = true ∧ bondAcceptable .personal false = false := by
  decide

end TxLaw.Harris.Rules.RoadsRightOfWay3
