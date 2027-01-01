import TxLaw.Rules.Core
import TxLaw.Rules.FA.JuvenileProcedure
import TxLaw.Rules.FA.JuvenileTransfer

/-!
# Family Code §§ 51.01, 51.04, 53.04, 53.06: the juvenile court, the petition and the summons

The purposes of the Juvenile Justice Code (§ 51.01); which cases the title
covers and which court has them (§ 51.04, with § 51.0414); who may file a
petition and what it must state (§ 53.04); and who is summoned, what the
summons must hold and who may waive it (§ 53.06, with the summons statements
§ 54.02(b), (k) and (n) add for transfer hearings). Written from the official
text (current through the 89th Legislature, 2nd Called Session, 2025).

**Borrowed.** "Delinquent conduct" and "conduct indicating a need for
supervision" (§ 51.03) are `JuvenileProcedure`'s; "child" (§ 51.02(2)) is
`AL.MinorAlcoholOffenses.child`; § 51.0412's retention of an unfinished case is
`JuvenileTransfer.retained`.

**Versions.** Only the current text is modelled. § 51.01 and §§ 53.04 and 53.06
were last amended by Acts 1995, 74th Leg., ch. 262, effective 1 January 1996;
the purposes listed in the earlier § 51.01 were different and are not modelled.
§ 51.04 was last amended effective 1 September 2021; its earlier texts are not
modelled.

**Findings (not computed).** Reasonable particularity, knowledge of the facts
and information and belief, the determination that further proceedings are
"authorized and warranted", who "appears to the court to be a proper or
necessary party", the grounds for detention other than the firearm rule, that
"immediate detention" is warranted (§ 53.06(d)), and whether a referee has
complied with § 54.10.

**Not modelled.** The time for the hearing (§ 53.05) and the time and manner of
service (§ 53.07(a), (b), (d), (e)); the certification that follows a grand
jury's approval of a petition (§ 53.045), beyond its effect on a county court;
simultaneous jurisdiction and transfer for a child who may be a trafficking
victim (§ 51.0413); the clerks' steps after a § 51.0414 transfer; the
jurisdiction kept for a § 54.11 hearing (§ 51.0411); waiver and transfer
themselves (§ 54.02, and `JuvenileTransfer` for (j)); notice of a hearing to
modify disposition (§ 54.05(d)); the consequence of a defect in a petition,
which the sections read here do not state; and the legislative intent stated in
§ 51.04(e) about which judge to choose.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.JuvenileCourtPetitionsAndSummons

open TxLaw.Rules

/-! ## 1. § 51.01: purpose and interpretation -/

/-- "This title shall be construed to effectuate the following public
purposes": (1), (2)(A)-(C) and (3)-(6). -/
inductive Purpose where
  /-- (1): "to provide for the protection of the public and public safety". -/
  | protectPublic
  /-- (2)(A): "to promote the concept of punishment for criminal acts". -/
  | punishment
  /-- (2)(B): "to remove, where appropriate, the taint of criminality from
  children committing certain unlawful acts". -/
  | removeTaint
  /-- (2)(C): "to provide treatment, training, and rehabilitation that
  emphasizes the accountability and responsibility of both the parent and the
  child for the child's conduct". -/
  | treatmentAndAccountability
  /-- (3): "to provide for the care, the protection, and the wholesome moral,
  mental, and physical development of children coming within its provisions". -/
  | careAndDevelopment
  /-- (4): "to protect the welfare of the community and to control the
  commission of unlawful acts by children". -/
  | communityWelfare
  /-- (5): "to achieve the foregoing purposes in a family environment whenever
  possible". -/
  | familyEnvironment
  /-- (6): "to provide a simple judicial procedure ... in which the parties are
  assured a fair hearing and their constitutional and other legal rights
  recognized and enforced". -/
  | simpleFairProcedure
  deriving DecidableEq, Repr

def purposes : List Purpose :=
  [.protectPublic, .punishment, .removeTaint, .treatmentAndAccountability, .careAndDevelopment,
   .communityWelfare, .familyEnvironment, .simpleFairProcedure]

/-- (2): the purposes the text states "consistent with the protection of the
public and public safety": those of (2)(A)-(C) and no others. -/
def consistentWithPublicProtection : Purpose → Bool
  | .punishment | .removeTaint | .treatmentAndAccountability => true
  | _ => false

/-- (5): "separating the child from the child's parents only when necessary for
the child's welfare or in the interest of public safety". Either is enough. -/
def separationConsistent (necessaryForChildsWelfare inInterestOfPublicSafety : Bool) : Bool :=
  necessaryForChildsWelfare || inInterestOfPublicSafety

/-- (5): "when a child is removed from the child's family, to give the child the
care that should be provided by parents": whether that purpose is met. -/
def removalCareMet (removed givenParentalCare : Bool) : Bool := !removed || givenParentalCare

#guard purposes.length = 8
#guard (purposes.filter consistentWithPublicProtection).length = 3
#guard separationConsistent false true && separationConsistent true false &&
  !separationConsistent false false
#guard removalCareMet false false && !removalCareMet true false

/-! ## 2. § 51.04(a): what the title covers, and who has it -/

/-- (a): "This title covers the proceedings in all cases involving the
delinquent conduct or conduct indicating a need for supervision engaged in by a
person who was a child within the meaning of this title at the time the person
engaged in the conduct". `ageAtConduct` is in completed years, so a child then
is ten or older and under 17 (§ 51.02(2)(A)). The person's age now is not
asked. -/
def a_covers (c : JuvenileProcedure.Conduct) (ageAtConduct : Nat) : Bool :=
  (JuvenileProcedure.delinquent c || JuvenileProcedure.needsSupervision c) &&
    AL.MinorAlcoholOffenses.child ageAtConduct none

/-- The kinds of court (b) names: "district, criminal district, domestic
relations, juvenile, or county courts or county courts at law". -/
inductive CourtKind where
  | district | criminalDistrict | domesticRelations | juvenile
  /-- A "county court", which (c) treats apart from a county court at law. -/
  | county
  | countyAtLaw
  deriving DecidableEq, Repr

/-- A court asked to hear a proceeding under the title. -/
structure Forum where
  kind : CourtKind
  /-- Designated as a juvenile court (or alternate) under (b), (c), (d) or (i). -/
  designated : Bool := false
  /-- The case was transferred to it under § 51.0414. -/
  received51_0414 : Bool := false
  deriving DecidableEq, Repr

/-- The receiving court of § 51.0414: "a district or statutory county court". -/
inductive ReceivingKind where
  | district | statutoryCounty | otherCourt
  deriving DecidableEq, Repr

/-- Which of the courts § 51.04(b) names is "a district or statutory county
court". The constitutional county court is neither. **A choice:** a county court
at law is the statutory county court here, and the criminal district, domestic
relations and juvenile courts, which (b) lists apart from district courts, are
not counted (`CaseLaw.transfereeKinds`). -/
def receivingKind : CourtKind → ReceivingKind
  | .district => .district
  | .countyAtLaw => .statutoryCounty
  | .criminalDistrict | .domesticRelations | .juvenile | .county => .otherCourt

/-- (a), (c) and § 51.0414(b): "the juvenile court has exclusive original
jurisdiction over proceedings under this title", "except as provided by
Subsection (h) or Section 51.0414"; "A county court does not have jurisdiction
of a proceeding involving a petition approved by a grand jury under Section
53.045"; and "a district or statutory county court to which a case is
transferred under this section has jurisdiction over the transferred case
regardless of whether the court is a designated juvenile court". A court of any
other kind gets nothing from § 51.0414. (h), a referral to an associate judge, is
`h_mayRefer`. -/
def hasJurisdiction (f : Forum) (grandJuryApprovedPetition : Bool) : Bool :=
  (f.designated && !(f.kind == .county && grandJuryApprovedPetition)) ||
    (f.received51_0414 && receivingKind f.kind != .otherCourt)

/-- A Class B theft. -/
private def theft : JuvenileProcedure.Conduct := { violates := some ⟨.texas, .imprisonmentOrJail⟩ }

-- Ten and 16 at the conduct are covered; nine and 17 are not.
#guard a_covers theft 10 && a_covers theft 16 && !a_covers theft 9 && !a_covers theft 17
-- A traffic offense is neither kind of conduct.
#guard !a_covers { theft with trafficOffense := true } 15
-- A fine-only offense is covered only once referred under § 51.08(b).
#guard !a_covers { violates := some ⟨.texas, .fineOnly⟩ } 15 &&
  a_covers { violates := some ⟨.texas, .fineOnly⟩, referredUnder5108b := true } 15

#guard hasJurisdiction { kind := .county, designated := true } false
#guard !hasJurisdiction { kind := .county, designated := true } true
#guard hasJurisdiction { kind := .countyAtLaw, designated := true } true
#guard !hasJurisdiction { kind := .district } false
#guard hasJurisdiction { kind := .district, received51_0414 := true } false
#guard hasJurisdiction { kind := .countyAtLaw, received51_0414 := true } true
#guard !hasJurisdiction { kind := .county, received51_0414 := true } false
#guard !hasJurisdiction { kind := .county, received51_0414 := true } true
#guard !hasJurisdiction { kind := .juvenile, received51_0414 := true } false

/-! ### After the eighteenth birthday -/

/-- Whether the juvenile court may still adjudicate a covered case. § 51.04(a)
turns on age at the conduct, but the Supreme Court held that it does not by
itself let the court adjudicate a person who has turned 18
(`CaseLaw.adjudicateAfter18_ruling`). Two retentions elsewhere do, each
"without regard to the age of the person": § 51.0412 for an adjudication
proceeding filed in time and pursued with due diligence
(`JuvenileTransfer.retained`), and § 51.041(a) after a remand on an appeal under
Chapter 56. Transfer under § 54.02(j) and dismissal remain open to the court
and are not this question. -/
def mayAdjudicate (ageNow : Nat) (pending : Option JuvenileTransfer.Pending)
    (remandedOnAppeal : Bool) : Bool :=
  ageNow < 18 ||
    pending.any (fun x => x.proceeding == .adjudication && JuvenileTransfer.retained x) ||
    remandedOnAppeal

/-- A petition filed two days before the 18th birthday, not complete by it. -/
private def unfinished : JuvenileTransfer.Pending :=
  { proceeding := .adjudication, birthday := date 2025 6 15, filed := date 2025 6 13,
    diligenceFound := true }

#guard mayAdjudicate 17 none false
#guard !mayAdjudicate 18 none false
#guard mayAdjudicate 18 (some unfinished) false
#guard !mayAdjudicate 18 (some { unfinished with diligenceFound := false }) false
#guard !mayAdjudicate 18 (some { unfinished with filed := date 2025 6 15 }) false
#guard mayAdjudicate 20 none true

/-! ## 3. § 51.04(b)-(e), (i): designating the juvenile court -/

structure Designee where
  kind : CourtKind
  /-- (d): whether the judge is "an attorney licensed in this state". -/
  judgeLicensedInTexas : Bool := true
  /-- The court has "jurisdiction over proceedings under Subtitle E, Title 5". -/
  subtitleEJurisdiction : Bool := false
  deriving DecidableEq, Repr

/-- A county's designations. -/
structure Designation where
  /-- (b): the courts the juvenile board designates. -/
  primary : List Designee
  /-- (d): alternate courts. -/
  alternates : List Designee := []
  /-- (i): courts added because they have Subtitle E jurisdiction. -/
  subtitleECourts : List Designee := []
  deriving DecidableEq, Repr

/-- (b) and (e): "one or more" courts; "there must be at all times a juvenile
court designated for each county". -/
def b_someCourt (d : Designation) : Bool := !d.primary.isEmpty

/-- (c): "If the county court is designated as a juvenile court, at least one
other court shall be designated as the juvenile court." -/
def c_countyCourtNotAlone (d : Designation) : Bool :=
  !d.primary.any (·.kind == .county) || d.primary.any (·.kind != .county)

/-- (d): "If the judge of a court designated in Subsection (b) or (c) of this
section is not an attorney licensed in this state, there shall also be
designated an alternate court, the judge of which is an attorney licensed in
this state." -/
def d_licensedAlternate (d : Designation) : Bool :=
  !d.primary.any (!·.judgeLicensedInTexas) || d.alternates.any (·.judgeLicensedInTexas)

/-- (i): "If the court designated as the juvenile court under Subsection (b)
does not have jurisdiction over proceedings under Subtitle E, Title 5, the
county's juvenile board may designate at least one other court that does have
jurisdiction over proceedings under Subtitle E". The designation is permitted,
not required. **A choice:** where (b) names several courts, (i) opens only if
none of them has Subtitle E jurisdiction
(`CaseLaw.subtitleEAmongSeveralCourts`). -/
def i_allowed (d : Designation) : Bool :=
  d.subtitleECourts.isEmpty ||
    (d.primary.all (!·.subtitleEJurisdiction) && d.subtitleECourts.all (·.subtitleEJurisdiction))

/-- (b)-(e) and (i) together. -/
def validDesignation (d : Designation) : Bool :=
  b_someCourt d && c_countyCourtNotAlone d && d_licensedAlternate d && i_allowed d

#guard validDesignation { primary := [{ kind := .district }] }
#guard !validDesignation { primary := [] }
#guard !validDesignation { primary := [{ kind := .county }] }
#guard validDesignation { primary := [{ kind := .county }, { kind := .countyAtLaw }] }
#guard !validDesignation { primary := [{ kind := .county, judgeLicensedInTexas := false },
  { kind := .district }] }
#guard validDesignation { primary := [{ kind := .county, judgeLicensedInTexas := false },
  { kind := .district }], alternates := [{ kind := .district }] }
private def familyCourt : Designee := { kind := .countyAtLaw, subtitleEJurisdiction := true }

#guard validDesignation { primary := [{ kind := .district }], subtitleECourts := [familyCourt] }
#guard !validDesignation
  { primary := [{ kind := .district, subtitleEJurisdiction := true }],
    subtitleECourts := [familyCourt] }

/-! ## 4. § 51.04(f)-(h) and § 51.0414: who else may act -/

/-- What is to be done. -/
inductive Task where
  /-- A "determination under Section 53.02(f)": releasing a child held for an
  offense with a firearm. -/
  | release53_02f
  /-- "the detention hearing provided for in Section 54.01". -/
  | detentionHearing54_01
  /-- Any other hearing under the title. -/
  | otherHearing
  deriving DecidableEq, Repr

structure Availability where
  /-- "the judge of the juvenile court" is in the county and available. -/
  judgeAvailable : Bool
  /-- For each "alternate judge named under Subsection (b) or (c)", whether
  that judge is in the county and available. -/
  alternatesAvailable : List Bool := []
  deriving DecidableEq, Repr

/-- (f): "If the judge of the juvenile court or any alternate judge named under
Subsection (b) or (c) is not in the county or is otherwise unavailable".
**A choice:** read as written, one unavailable judge among them is enough
(`CaseLaw.oneUnavailableAlternate`). -/
def f_triggered (a : Availability) : Bool :=
  !a.judgeAvailable || a.alternatesAvailable.any (!·)

/-- (f): "any magistrate may make a determination under Section 53.02(f) or may
conduct the detention hearing provided for in Section 54.01." -/
def f_magistrateMay (a : Availability) : Task → Bool
  | .release53_02f | .detentionHearing54_01 => f_triggered a
  | .otherHearing => false

/-- (g): "The juvenile board may appoint a referee to make determinations under
Section 53.02(f) or to conduct hearings under this title. The referee shall be
an attorney licensed to practice law in this state and shall comply with
Section 54.10." Whether a referee may act for the court: every `Task` is then
open to him. § 54.10 itself limits which hearings, and when; compliance with it
is a finding. -/
def g_refereeMayAct (appointedByJuvenileBoard licensedTexasAttorney complies54_10 : Bool) : Bool :=
  appointedByJuvenileBoard && licensedTexasAttorney && complies54_10

/-- § 51.02(3-a): a "dual status child" is one "who has been referred to the
juvenile justice system and is" any of (A)-(D). (§ 51.11(a) has its own
definition, for that section only.) -/
structure DualStatus where
  referredToJuvenileSystem : Bool
  /-- (A): in the department's temporary or permanent managing conservatorship. -/
  departmentConservatorship : Bool := false
  /-- (B): family-based safety services "offered or provided". -/
  familyBasedSafetyServices : Bool := false
  /-- (C): "an alleged victim of abuse or neglect in an open child protective
  investigation". -/
  allegedVictimOpenInvestigation : Bool := false
  /-- (D): the department concluded there was "reason to believe the child was
  abused or neglected". -/
  reasonToBelieveVictim : Bool := false
  deriving DecidableEq, Repr

def dualStatus (x : DualStatus) : Bool :=
  x.referredToJuvenileSystem &&
    (x.departmentConservatorship || x.familyBasedSafetyServices ||
      x.allegedVictimOpenInvestigation || x.reasonToBelieveVictim)

structure Referral where
  /-- The referring judge is "exercising jurisdiction over a child in a suit
  instituted under Subtitle E, Title 5". -/
  judgeHasSubtitleESuit : Bool := true
  child : DualStatus
  /-- The aspect referred is of a suit "instituted under this title". -/
  suitUnderThisTitle : Bool := true
  /-- An associate judge "appointed under Subchapter C, Chapter 201". -/
  associateJudgeUnderCh201C : Bool := true
  servingInCounty : Bool := true
  exercisingSubtitleEOverChild : Bool := true
  consents : Bool
  deriving DecidableEq, Repr

/-- (h): the judge "may refer any aspect of a suit involving a dual status
child" to the associate judge "if the associate judge consents to the
referral". The order of referral may limit the associate judge's authority. -/
def h_mayRefer (r : Referral) : Bool :=
  r.judgeHasSubtitleESuit && dualStatus r.child && r.suitUnderThisTitle &&
    r.associateJudgeUnderCh201C && r.servingInCounty && r.exercisingSubtitleEOverChild && r.consents

structure Transfer51_0414 where
  child : DualStatus
  receiving : ReceivingKind
  locatedInAnotherCounty : Bool
  /-- It "is exercising jurisdiction over the child in a suit instituted under
  Subtitle E, Title 5". -/
  exercisingSubtitleEOverChild : Bool
  /-- "with the consent of the judge of the court to which the case is being
  transferred". -/
  receivingJudgeConsents : Bool
  deriving DecidableEq, Repr

/-- § 51.0414(a): the juvenile court "may transfer a dual status child's case". -/
def mayTransfer51_0414 (t : Transfer51_0414) : Bool :=
  dualStatus t.child && t.receiving != .otherCourt && t.locatedInAnotherCounty &&
    t.exercisingSubtitleEOverChild && t.receivingJudgeConsents

#guard f_magistrateMay { judgeAvailable := false } .detentionHearing54_01
#guard !f_magistrateMay { judgeAvailable := false } .otherHearing
#guard !f_magistrateMay { judgeAvailable := true, alternatesAvailable := [true] } .release53_02f
#guard f_magistrateMay { judgeAvailable := true, alternatesAvailable := [false] } .release53_02f
#guard g_refereeMayAct true true true && !g_refereeMayAct true false true &&
  !g_refereeMayAct false true true

private def dual : DualStatus := { referredToJuvenileSystem := true, familyBasedSafetyServices := true }

#guard dualStatus dual && !dualStatus { dual with referredToJuvenileSystem := false } &&
  !dualStatus { referredToJuvenileSystem := true }
#guard h_mayRefer { child := dual, consents := true } && !h_mayRefer { child := dual, consents := false }

private def move : Transfer51_0414 :=
  { child := dual, receiving := .statutoryCounty, locatedInAnotherCounty := true,
    exercisingSubtitleEOverChild := true, receivingJudgeConsents := true }

#guard mayTransfer51_0414 move
#guard !mayTransfer51_0414 { move with locatedInAnotherCounty := false }
#guard !mayTransfer51_0414 { move with receivingJudgeConsents := false }
#guard !mayTransfer51_0414 { move with receiving := .otherCourt }

/-! ## 5. § 53.04: the petition -/

/-- Where a person stands toward the child. -/
inductive Role where
  | child
  /-- § 51.02(9): "Parent" does not include "a parent whose parental rights
  have been terminated". -/
  | parent (rightsTerminated : Bool)
  /-- § 51.02(4). -/
  | guardian
  /-- § 51.02(3): "the adult with whom the child resides". -/
  | custodian
  | guardianAdLitem
  | spouse
  | other
  deriving DecidableEq, Repr

/-- "the child's parent, guardian, or custodian". -/
def isCaretaker : Role → Bool
  | .parent terminated => !terminated
  | .guardian | .custodian => true
  | _ => false

/-- One item the petition states "if known": whether it is known, and whether
the petition states it. -/
structure Entry where
  known : Bool := true
  stated : Bool := true
  deriving DecidableEq, Repr

/-- "if known": what is not known need not be stated. **A choice:** in (d)(2)
and (d)(3), "if known" reaches the names (and age) as well as the residence
addresses (`CaseLaw.ifKnownReach`). -/
def ifKnown (e : Entry) : Bool := !e.known || e.stated

/-- A person (d)(3) and (4) ask about. -/
structure Person where
  role : Role
  name : Entry := {}
  address : Entry := {}
  residesInState : Bool := true
  canBeFoundInState : Bool := true
  deriving DecidableEq, Repr

/-- A "known adult relative", for (d)(4). -/
structure Relative where
  residesInCounty : Bool
  /-- How far the relative resides from the location of the court, in any one
  unit. -/
  distanceToCourt : Nat
  nameAndAddressStated : Bool
  deriving DecidableEq, Repr

/-- A previous adjudication, for (d)(5). -/
structure Adjudication where
  /-- The child was found to have "engaged in conduct violating penal laws of
  the grade of felony". -/
  felonyGrade : Bool
  stated : Bool
  deriving DecidableEq, Repr

/-- § 53.035: what became of a referral of the offense to a grand jury. -/
inductive GrandJuryReferral where
  | notReferred
  /-- (d): the grand jury voted for approval of the prosecution. -/
  | approvedProsecution
  /-- (c): it voted to take no action; `filingLaterApproved` is approval of the
  filing by "the same or a successor grand jury". -/
  | noAction (filingLaterApproved : Bool)
  deriving DecidableEq, Repr

structure Petition where
  byProsecutingAttorney : Bool := true
  /-- The attorney "has knowledge of the facts alleged". -/
  hasKnowledge : Bool := true
  /-- The attorney "is informed and believes that they are true". -/
  informedAndBelieves : Bool := false
  /-- The preliminary investigation under § 53.01 "results in a determination
  that further proceedings are authorized and warranted". A finding of no
  probable cause under § 53.01 does not stop a prosecutor on review
  (§ 53.012(a)); that is not this determination. -/
  authorizedAndWarranted : Bool := true
  grandJury : GrandJuryReferral := .notReferred
  /-- (d)(1), each "with reasonable particularity". -/
  timeStated : Bool := true
  placeStated : Bool := true
  mannerStated : Bool := true
  /-- (d)(1): "the penal law or standard of conduct allegedly violated". -/
  lawOrStandardStated : Bool := true
  childName : Entry := {}
  childAge : Entry := {}
  childAddress : Entry := {}
  /-- The parents, guardian, custodian and spouse. -/
  people : List Person := []
  /-- Every known adult relative. -/
  relatives : List Relative := []
  allegesHabitualFelony : Bool := false
  priors : List Adjudication := []
  deriving DecidableEq, Repr

/-- (a), "a prosecuting attorney who has knowledge of the facts alleged or is
informed and believes that they are true", and (c): "The petition may be on
information and belief." Either basis will do. -/
def c_basisSufficient (hasKnowledge informedAndBelieves : Bool) : Bool :=
  hasKnowledge || informedAndBelieves

/-- (a) with § 53.035(c): a petition "may be made ... by a prosecuting attorney
who has knowledge of the facts alleged or is informed and believes that they are
true", after the determination; but after a grand jury "votes to take no action"
on the offense, not "unless the same or a successor grand jury approves the
filing". "as promptly as practicable" sets no day and is not computed
(`CaseLaw.promptness`). -/
def a_mayBeMade (p : Petition) : Bool :=
  p.byProsecutingAttorney && c_basisSufficient p.hasKnowledge p.informedAndBelieves &&
    p.authorizedAndWarranted && p.grandJury != .noAction false

/-- (b): "The proceedings shall be styled "In the matter of ______________."" -/
def b_style (child : String) : String := "In the matter of " ++ child

/-- (d)(1): "with reasonable particularity the time, place, and manner of the
acts alleged and the penal law or standard of conduct allegedly violated by the
acts". All four. -/
def d1 (p : Petition) : Bool :=
  p.timeStated && p.placeStated && p.mannerStated && p.lawOrStandardStated

/-- (d)(2): "the name, age, and residence address, if known, of the child who is
the subject of the petition". -/
def d2 (p : Petition) : Bool := ifKnown p.childName && ifKnown p.childAge && ifKnown p.childAddress

/-- (d)(3): "the names and residence addresses, if known, of the parent,
guardian, or custodian of the child and of the child's spouse, if any".
**A choice:** "parent, guardian, or custodian" is in the alternative, so stating
one of those about whom something is known is enough
(`CaseLaw.oneCaretakerSuffices`). That one is stated with whatever is known of
him; and if any of them has a known name, or a known residence address, the
petition states at least one such name, and one such address. Every spouse is
stated. -/
def d3 (p : Petition) : Bool :=
  let c := p.people.filter fun x => isCaretaker x.role && (x.name.known || x.address.known)
  (c.isEmpty || c.any fun x => ifKnown x.name && ifKnown x.address) &&
    (c.all (!·.name.known) || c.any fun x => x.name.known && x.name.stated) &&
    (c.all (!·.address.known) || c.any fun x => x.address.known && x.address.stated) &&
    (p.people.filter (·.role == .spouse)).all fun x => ifKnown x.name && ifKnown x.address

/-- (d)(4), the condition: "if the child's parent, guardian, or custodian does
not reside or cannot be found in the state, or if their places of residence are
unknown". **A choice:** it is met when no one of them resides in the state, can
be found there and has a known residence (`CaseLaw.relativeConditionWithSeveral`).
A child with none of them meets it. -/
def d4_required (p : Petition) : Bool :=
  !p.people.any fun x =>
    isCaretaker x.role && x.residesInState && x.canBeFoundInState && x.address.known

/-- (d)(4): then "the name and residence address of any known adult relative
residing in the county or, if there is none, the name and residence address of
the known adult relative residing nearest to the location of the court". With no
known adult relative there is nothing to state. -/
def d4 (p : Petition) : Bool :=
  !d4_required p ||
    if p.relatives.any (·.residesInCounty) then
      p.relatives.any fun r => r.residesInCounty && r.nameAndAddressStated
    else
      p.relatives.isEmpty ||
        p.relatives.any fun r =>
          r.nameAndAddressStated && p.relatives.all fun s => r.distanceToCourt ≤ s.distanceToCourt

/-- (d)(5): "if the child is alleged to have engaged in habitual felony conduct,
the previous adjudications in which the child was found to have engaged in
conduct violating penal laws of the grade of felony". All of them. -/
def d5 (p : Petition) : Bool :=
  !p.allegesHabitualFelony || p.priors.all fun a => !a.felonyGrade || a.stated

/-- (d): "The petition must state" (1) to (5). -/
def d_statesAll (p : Petition) : Bool := d1 p && d2 p && d3 p && d4 p && d5 p

/-- A petition that may be made and states what (d) requires. -/
def petitionComplies (p : Petition) : Bool := a_mayBeMade p && d_statesAll p

/-- When an answer is made, against "the commencement of the hearing". -/
inductive AnswerTime where
  | beforeCommencement | atCommencement | afterCommencement
  deriving DecidableEq, Repr

inductive Answer where
  | oral (t : AnswerTime)
  | written (t : AnswerTime)
  | none_
  deriving DecidableEq, Repr

/-- (e): "An oral or written answer to the petition may be made at or before the
commencement of the hearing. If there is no answer, a general denial of the
alleged conduct is assumed." Whether the general denial is assumed. **A
choice:** an answer offered after the hearing has commenced is not one made
under (e), so the denial is still assumed (`CaseLaw.lateAnswer`). -/
def e_generalDenialAssumed : Answer → Bool
  | .oral t | .written t => t == .afterCommencement
  | .none_ => true

/-! ### Examples for § 53.04 -/

private def mother : Person := { role := .parent false }

/-- A petition on a child living with the mother. -/
private def petition : Petition := { people := [mother] }

#guard petitionComplies petition
#guard !a_mayBeMade { petition with byProsecutingAttorney := false }
#guard !a_mayBeMade { petition with hasKnowledge := false }
#guard a_mayBeMade { petition with hasKnowledge := false, informedAndBelieves := true }
#guard !a_mayBeMade { petition with authorizedAndWarranted := false }
#guard !a_mayBeMade { petition with grandJury := .noAction false }
#guard a_mayBeMade { petition with grandJury := .noAction true }
#guard a_mayBeMade { petition with grandJury := .approvedProsecution }
#guard b_style "A.B." = "In the matter of A.B."
#guard !d1 { petition with mannerStated := false }
#guard !d2 { petition with childAge := { known := true, stated := false } }
#guard d2 { petition with childAddress := { known := false, stated := false } }

-- (d)(3): the mother's known address must be given; a spouse must be named too.
#guard !d3 { petition with people := [{ mother with address := { stated := false } }] }
#guard d3 { petition with people := [mother, { role := .custodian, name := { stated := false } }] }
#guard !d3 { petition with people := [mother, { role := .spouse, name := { stated := false } }] }
-- One caretaker with no known address does not excuse leaving out another's.
#guard !d3 { petition with people :=
  [{ mother with address := { known := false } },
   { role := .custodian, address := { stated := false } }] }
#guard d3 { petition with people :=
  [{ mother with address := { known := false } }, { role := .custodian }] }

-- (d)(4): a mother who lives out of state calls for a relative; one in the
-- county comes before a nearer one outside it.
private def away : Petition := { people := [{ mother with residesInState := false }] }

#guard !d4_required petition && d4_required away
#guard d4 away
#guard !d4 { away with relatives := [⟨false, 5, false⟩] }
#guard d4 { away with relatives := [⟨false, 50, false⟩, ⟨false, 5, true⟩] }
#guard !d4 { away with relatives := [⟨false, 50, true⟩, ⟨false, 5, false⟩] }
#guard d4 { away with relatives := [⟨true, 50, true⟩, ⟨false, 5, false⟩] }
#guard !d4 { away with relatives := [⟨true, 50, false⟩, ⟨false, 5, true⟩] }

-- (d)(5): only an allegation of habitual felony conduct calls for the priors.
#guard d5 { petition with priors := [⟨true, false⟩] }
#guard !d5 { petition with allegesHabitualFelony := true, priors := [⟨true, true⟩, ⟨true, false⟩] }
#guard d5 { petition with allegesHabitualFelony := true, priors := [⟨true, true⟩, ⟨false, false⟩] }

#guard !e_generalDenialAssumed (.written .beforeCommencement)
#guard !e_generalDenialAssumed (.oral .atCommencement)
#guard e_generalDenialAssumed (.oral .afterCommencement)
#guard e_generalDenialAssumed .none_

/-! ## 6. § 53.06: the summons -/

/-- What the hearing set on the petition is for. -/
inductive HearingPurpose where
  | adjudication
  /-- § 54.02(a). -/
  | discretionaryTransfer
  /-- § 54.02(j): the person is now 18 or older. -/
  | waiverAfter18
  /-- § 54.02(m). -/
  | mandatoryTransfer
  deriving DecidableEq, Repr

/-- § 54.02(k): in a § 54.02(j) proceeding the "parent, custodian, guardian, or
guardian ad litem is not considered a party" and "it is not necessary to
provide" them "with notice". -/
def excusedUnder54_02k (h : HearingPurpose) (r : Role) : Bool :=
  h == .waiverAfter18 &&
    match r with
    | .parent _ | .guardian | .custodian | .guardianAdLitem => true
    | _ => false

structure Addressee where
  role : Role
  /-- "appears to the court to be a proper or necessary party". -/
  appearsProperOrNecessary : Bool := false
  /-- The court directed a summons to this person. -/
  issued : Bool
  deriving DecidableEq, Repr

/-- (a)(1): "the child named in the petition". -/
def a1 (xs : List Addressee) : Bool := xs.any fun x => x.role == .child && x.issued

/-- (a)(2): "the child's parent, guardian, or custodian", if the child has one.
**A choice:** one of them is enough (`CaseLaw.oneCaretakerSuffices`). -/
def a2 (h : HearingPurpose) (xs : List Addressee) : Bool :=
  let c := xs.filter fun x => isCaretaker x.role
  h == .waiverAfter18 || c.isEmpty || c.any (·.issued)

/-- (a)(3): "the child's guardian ad litem", if there is one. -/
def a3 (h : HearingPurpose) (xs : List Addressee) : Bool :=
  xs.all fun x => x.role != .guardianAdLitem || excusedUnder54_02k h x.role || x.issued

/-- (a)(4): "any other person who appears to the court to be a proper or
necessary party to the proceeding". -/
def a4 (h : HearingPurpose) (xs : List Addressee) : Bool :=
  xs.all fun x => !x.appearsProperOrNecessary || excusedUnder54_02k h x.role || x.issued

/-- (a): "The juvenile court shall direct issuance of a summons to" each of
(1) to (4). -/
def a_directedAsRequired (h : HearingPurpose) (xs : List Addressee) : Bool :=
  a1 xs && a2 h xs && a3 h xs && a4 h xs

structure Summons where
  /-- It requires the persons served "to appear before the court at the time
  set". -/
  requiresAppearanceAtTimeSet : Bool := true
  /-- "to answer the allegations of the petition". -/
  toAnswerAllegations : Bool := true
  /-- "A copy of the petition must accompany the summons." -/
  copyOfPetition : Bool := true
  /-- § 54.02(b): it states "that the hearing is for the purpose of considering
  discretionary transfer to criminal court". -/
  statesDiscretionaryTransfer : Bool := false
  /-- § 54.02(k): it states that the hearing is to consider "waiver of
  jurisdiction under Subsection (j)". -/
  statesWaiverUnderJ : Bool := false
  /-- § 54.02(n): it gives "fair notice that the purpose of the hearing is to
  consider mandatory transfer". -/
  fairNoticeOfMandatoryTransfer : Bool := false
  deriving DecidableEq, Repr

/-- (b): what every summons must do and carry. -/
def b_contents (s : Summons) : Bool :=
  s.requiresAppearanceAtTimeSet && s.toAnswerAllegations && s.copyOfPetition

/-- The further statement § 54.02(b), (k) or (n) asks for. For a mandatory
transfer § 54.02(n) lifts the statement of (b): "fair notice" is sufficient. -/
def purposeStated (s : Summons) : HearingPurpose → Bool
  | .adjudication => true
  | .discretionaryTransfer => s.statesDiscretionaryTransfer
  | .waiverAfter18 => s.statesWaiverUnderJ
  | .mandatoryTransfer => s.fairNoticeOfMandatoryTransfer

def summonsSufficient (h : HearingPurpose) (s : Summons) : Bool := b_contents s && purposeStated s h

/-- How an order to bring the child is enforced. -/
inductive Remedy where
  /-- § 53.08: a writ of attachment. -/
  | writOfAttachment53_08
  /-- § 54.07. -/
  | enforcement54_07
  deriving DecidableEq, Repr

/-- (c): "The court may endorse on the summons an order directing the person
having the physical custody or control of the child to bring the child to the
hearing. A person who violates an order entered under this subsection may be
proceeded against under Section 53.08 or 54.07". The remedies open. -/
def c_remedies (orderEndorsed violated : Bool) : List Remedy :=
  if orderEndorsed && violated then [.writOfAttachment53_08, .enforcement54_07] else []

/-- The grounds of § 53.02(b), each as the affidavit or testimony shows it. -/
structure DetentionFacts where
  /-- (1). -/
  likelyToAbscondOrBeRemoved : Bool := false
  /-- (2). -/
  noSuitableSupervision : Bool := false
  /-- (3): no one "able to return the child to the court when required". -/
  noOneAbleToReturn : Bool := false
  /-- (4): "may be dangerous to himself or herself or the child may threaten
  the safety of the public". -/
  dangerousToSelfOrPublic : Bool := false
  /-- (5). -/
  previouslyFoundDelinquent : Bool := false
  /-- (5): "previously been convicted of a penal offense punishable by a term in
  jail or prison". -/
  previouslyConvictedJailOffense : Bool := false
  likelyToOffendIfReleased : Bool := false
  /-- (6), through § 53.02(f): alleged delinquent conduct in which the child
  "used, possessed, or exhibited a firearm". -/
  allegedFirearmDelinquency : Bool := false
  /-- § 53.02(f): a judge, substitute judge or referee has directed release. -/
  releaseDirected : Bool := false
  /-- § 53.02(f): "a detention hearing is held as required by Section 54.01". -/
  detentionHearingHeld : Bool := false
  deriving DecidableEq, Repr

/-- § 53.02(b)(1)-(6). The firearm ground of (6) lasts only "until the child is
released at the direction of" the judge or referee "or until a detention hearing
is held as required by Section 54.01"; after either, only (1)-(5) can carry the
detention. **A choice:** in (5), "is likely to commit an offense if
released" is needed with a previous delinquency finding as well as with a
previous conviction (`CaseLaw.likelyToOffendAfterDelinquency`). -/
def detentionWarranted (f : DetentionFacts) : Bool :=
  f.likelyToAbscondOrBeRemoved || f.noSuitableSupervision || f.noOneAbleToReturn ||
    f.dangerousToSelfOrPublic ||
    ((f.previouslyFoundDelinquent || f.previouslyConvictedJailOffense) &&
      f.likelyToOffendIfReleased) ||
    (f.allegedFirearmDelinquency && !f.releaseDirected && !f.detentionHearingHeld)

/-- (d): "If it appears from an affidavit filed or from sworn testimony before
the court that immediate detention of the child is warranted under Section
53.02(b)", the court "may endorse on the summons an order that a
law-enforcement officer shall serve the summons and shall immediately take the
child into custody and bring him before the court". `immediateNeed` is the
finding that the detention warranted is "immediate detention"; a ground of
§ 53.02(b) alone does not show that. -/
def d_mayEndorseCustody (affidavitFiled swornTestimony : Bool) (shows : DetentionFacts)
    (immediateNeed : Bool) : Bool :=
  (affidavitFiled || swornTestimony) && detentionWarranted shows && immediateNeed

/-- (d), with § 53.07(c) ("any suitable person under the direction of the
court") where there is no endorsement. -/
def d_mayServe (custodyEndorsed lawEnforcementOfficer suitablePerson : Bool) : Bool :=
  if custodyEndorsed then lawEnforcementOfficer else lawEnforcementOfficer || suitablePerson

/-- § 51.02(10): "Party" means "the state, a child who is the subject of
proceedings under this subtitle, or the child's parent, spouse, guardian, or
guardian ad litem". A custodian is not on the list. The state is not a person
summoned and has no `Role`. -/
def isParty : Role → Bool
  | .child | .guardian | .guardianAdLitem | .spouse => true
  | .parent terminated => !terminated
  | .custodian | .other => false

/-- (e): "A party, other than the child, may waive service of summons". **A
choice:** "party" is § 51.02(10)'s, so a custodian or another person summoned
under (a)(4) may not (`CaseLaw.whoElseMayWaive`). -/
def e_mayWaive (r : Role) : Bool := isParty r && r != .child

/-- (e): waiver is "by written stipulation or by voluntary appearance at the
hearing". -/
def e_waived (r : Role) (writtenStipulation voluntaryAppearance : Bool) : Bool :=
  e_mayWaive r && (writtenStipulation || voluntaryAppearance)

/-- Served, or service waived. -/
def serviceSatisfied (r : Role) (served writtenStipulation voluntaryAppearance : Bool) : Bool :=
  served || e_waived r writtenStipulation voluntaryAppearance

/-! ### Examples for § 53.06 -/

private def family : List Addressee :=
  [⟨.child, false, true⟩, ⟨.parent false, false, true⟩, ⟨.parent false, false, false⟩]

#guard a_directedAsRequired .adjudication family
#guard !a_directedAsRequired .adjudication [⟨.parent false, false, true⟩]
#guard !a_directedAsRequired .adjudication [⟨.child, false, true⟩, ⟨.custodian, false, false⟩]
-- A parent whose rights were terminated is not a "parent".
#guard a_directedAsRequired .adjudication [⟨.child, false, true⟩, ⟨.parent true, false, false⟩]
-- The second parent must be summoned once the court sees a necessary party.
#guard !a_directedAsRequired .adjudication
  [⟨.child, false, true⟩, ⟨.parent false, false, true⟩, ⟨.parent false, true, false⟩]
#guard !a_directedAsRequired .adjudication
  [⟨.child, false, true⟩, ⟨.guardianAdLitem, false, false⟩]
-- § 54.02(k): none of them in a proceeding under (j).
#guard a_directedAsRequired .waiverAfter18
  [⟨.child, false, true⟩, ⟨.parent false, true, false⟩, ⟨.guardianAdLitem, false, false⟩]
-- A spouse is reached only through (a)(4).
#guard a_directedAsRequired .adjudication [⟨.child, false, true⟩, ⟨.spouse, false, false⟩]
#guard !a_directedAsRequired .adjudication [⟨.child, false, true⟩, ⟨.spouse, true, false⟩]

#guard summonsSufficient .adjudication {}
#guard !summonsSufficient .adjudication { copyOfPetition := false }
#guard !summonsSufficient .discretionaryTransfer {}
#guard summonsSufficient .discretionaryTransfer { statesDiscretionaryTransfer := true }
#guard !summonsSufficient .waiverAfter18 { statesDiscretionaryTransfer := true }
#guard summonsSufficient .waiverAfter18 { statesWaiverUnderJ := true }
#guard summonsSufficient .mandatoryTransfer { fairNoticeOfMandatoryTransfer := true }

#guard c_remedies true true = [.writOfAttachment53_08, .enforcement54_07]
#guard c_remedies true false = [] && c_remedies false true = []

#guard detentionWarranted { noSuitableSupervision := true }
#guard !detentionWarranted { previouslyFoundDelinquent := true }
#guard detentionWarranted { previouslyFoundDelinquent := true, likelyToOffendIfReleased := true }
#guard !detentionWarranted { likelyToOffendIfReleased := true }
#guard detentionWarranted { allegedFirearmDelinquency := true }
#guard !detentionWarranted { allegedFirearmDelinquency := true, releaseDirected := true }
#guard !detentionWarranted { allegedFirearmDelinquency := true, detentionHearingHeld := true }
#guard detentionWarranted
  { allegedFirearmDelinquency := true, detentionHearingHeld := true, noSuitableSupervision := true }

#guard d_mayEndorseCustody true false { dangerousToSelfOrPublic := true } true
#guard d_mayEndorseCustody false true { dangerousToSelfOrPublic := true } true
#guard !d_mayEndorseCustody false false { dangerousToSelfOrPublic := true } true
#guard !d_mayEndorseCustody true false { dangerousToSelfOrPublic := true } false
#guard !d_mayEndorseCustody true true {} true
#guard !d_mayServe true false true && d_mayServe false false true

#guard e_waived (.parent false) true false && e_waived .guardian false true
#guard !e_waived .child true true && !e_waived .custodian true true
#guard !e_waived (.parent false) false false
#guard serviceSatisfied .child true false false && !serviceSatisfied .child false true true

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.FA, "51.01"), (.FA, "51.02"), (.FA, "51.03"), (.FA, "51.04"), (.FA, "51.041"),
   (.FA, "51.0412"), (.FA, "51.0414"), (.FA, "51.11"), (.FA, "53.01"), (.FA, "53.012"),
   (.FA, "53.02"), (.FA, "53.035"), (.FA, "53.04"), (.FA, "53.045"), (.FA, "53.06"),
   (.FA, "53.07"), (.FA, "53.08"), (.FA, "54.01"), (.FA, "54.02"), (.FA, "54.05"),
   (.FA, "54.07"), (.FA, "54.10"), (.GV, "21.009")]

#guard citesExist cites

/-! ## Statements -/

/-- **Every purpose is listed once**, and only (2)(A)-(C) are stated as subject
to public protection. -/
theorem purposes_complete (p : Purpose) : p ∈ purposes := by
  cases p <;> decide

/-- **The title covers nothing done before ten or from seventeen.** -/
theorem covers_ages (c : JuvenileProcedure.Conduct) (a : Nat) (h : a_covers c a = true) :
    10 ≤ a ∧ a < 17 := by
  simp [a_covers, AL.MinorAlcoholOffenses.child] at h
  omega

/-- **Jurisdiction is exclusive**: a court neither designated nor a § 51.0414
transferee has none. -/
theorem undesignated_has_none (k : CourtKind) (g : Bool) :
    hasJurisdiction { kind := k } g = false := by
  simp [hasJurisdiction]

/-- **Only the county court loses a grand-jury-approved petition**: a county
court at law and every other designated court keeps it. -/
theorem only_county_court_barred (f : Forum) (hd : f.designated = true) (hk : f.kind ≠ .county)
    (g : Bool) : hasJurisdiction f g = true := by
  simp [hasJurisdiction, hd, hk]

/-- **A county court never has a grand-jury-approved petition**, not even as a
§ 51.0414 transferee. -/
theorem county_court_never_grand_jury (f : Forum) (h : f.kind = .county) :
    hasJurisdiction f true = false := by
  simp [hasJurisdiction, receivingKind, h]

/-- A county court is never a valid designation by itself. -/
theorem lone_county_court_invalid (x : Designee) (h : x.kind = .county) :
    validDesignation { primary := [x] } = false := by
  simp [validDesignation, b_someCourt, c_countyCourtNotAlone, h]

/-- **A magistrate never gets more than the two things (f) names.** -/
theorem magistrate_only_detention (a : Availability) : f_magistrateMay a .otherHearing = false := rfl

/-- **A general denial does not depend on the form of the answer.** -/
theorem oral_and_written_alike (t : AnswerTime) :
    e_generalDenialAssumed (.oral t) = e_generalDenialAssumed (.written t) := rfl

/-- Without an allegation of habitual felony conduct (d)(5) asks nothing. -/
theorem d5_only_if_alleged (p : Petition) (h : p.allegesHabitualFelony = false) : d5 p = true := by
  simp [d5, h]

/-- **The child can never waive service**, by stipulation or by appearing. -/
theorem child_cannot_waive (w v : Bool) : e_waived .child w v = false := by
  simp [e_waived, e_mayWaive]

/-- So for the child only service will do. -/
theorem child_must_be_served (s w v : Bool) : serviceSatisfied .child s w v = s := by
  simp [serviceSatisfied, child_cannot_waive]

/-- **No summons issues correctly without one to the child**, whatever the
hearing is for. -/
theorem child_always_summoned (h : HearingPurpose) (xs : List Addressee)
    (hx : a_directedAsRequired h xs = true) : ∃ x ∈ xs, x.role = .child ∧ x.issued = true := by
  simp [a_directedAsRequired, a1] at hx
  exact hx.1.1.1

/-- **A custodian is summoned but is not a "party"** under § 51.02(10): (a)(2)
names a person to whom (e)'s words give no waiver. -/
theorem custodian_summoned_but_no_waiver :
    isCaretaker .custodian = true ∧ e_mayWaive .custodian = false := by decide

/-- Every remedy under (c) needs both an order and a violation. -/
theorem remedies_need_violation (e : Bool) : c_remedies e false = [] := by
  simp [c_remedies]

/-! ## Questions the text leaves open -/

namespace CaseLaw

def adjudicateAfter18 : OpenQuestion where
  sections := [(.FA, "51.04")]
  question := "§ 51.04(a) gives the juvenile court exclusive original jurisdiction by age at \
    the conduct. Does that alone let it adjudicate a person who has since turned 18?"
  assumed := "No (`mayAdjudicate`): the court keeps jurisdiction, but may adjudicate only \
    where another section retains that power (§§ 51.041, 51.0412)."

def oneCaretakerSuffices : OpenQuestion where
  sections := [(.FA, "53.06"), (.FA, "53.04")]
  question := "Is 'the child's parent, guardian, or custodian' in § 53.06(a)(2) and \
    § 53.04(d)(3) satisfied by one of them, or must each be summoned and named? (A court of \
    civil appeals, quoted in Ex parte Calvin, 689 S.W.2d 460, called (a)(2) 'clearly worded \
    in the alternative'; the Court of Criminal Appeals did not decide the point itself.)"
  assumed := "One is enough (`a2`, `d3`); another who appears to be a proper or necessary \
    party is reached by § 53.06(a)(4). In (d)(3) a known name or residence address may not be \
    left out for all of them."

def ifKnownReach : OpenQuestion where
  sections := [(.FA, "53.04")]
  question := "In § 53.04(d)(2) and (3), does 'if known' qualify only the residence address, \
    or also the name (and, in (2), the age)?"
  assumed := "It qualifies each item (`ifKnown`)."

def relativeConditionWithSeveral : OpenQuestion where
  sections := [(.FA, "53.04")]
  question := "In § 53.04(d)(4), when the child has more than one parent, guardian or \
    custodian, must all of them be out of the state, unfindable or of unknown residence \
    before a relative is named?"
  assumed := "Yes: one who resides in the state, can be found there and has a known \
    residence makes the relative unnecessary (`d4_required`)."

def lateAnswer : OpenQuestion where
  sections := [(.FA, "53.04")]
  question := "§ 53.04(e) lets an answer be made 'at or before the commencement of the \
    hearing' and assumes a general denial 'If there is no answer'. Does an answer offered \
    later displace the assumed denial?"
  assumed := "No (`e_generalDenialAssumed`)."

def promptness : OpenQuestion where
  sections := [(.FA, "53.04")]
  question := "§ 53.04(a) says a petition may be made 'as promptly as practicable'. Does a \
    delay beyond that bar the petition?"
  assumed := "No bar is computed: the words set no day and name no consequence \
    (`a_mayBeMade`)."

def oneUnavailableAlternate : OpenQuestion where
  sections := [(.FA, "51.04")]
  question := "Under § 51.04(f), may a magistrate act when the juvenile court judge is \
    available but an alternate judge is not, or only when none of them is available?"
  assumed := "One unavailable judge is enough, as the words 'the judge of the juvenile court \
    or any alternate judge' read (`f_triggered`)."

def subtitleEAmongSeveralCourts : OpenQuestion where
  sections := [(.FA, "51.04")]
  question := "§ 51.04(i) speaks of 'the court designated' under (b). Where several are \
    designated and only some have Subtitle E jurisdiction, may another court be added?"
  assumed := "No: only when none of them has it (`i_allowed`)."

def likelyToOffendAfterDelinquency : OpenQuestion where
  sections := [(.FA, "53.02"), (.FA, "53.06")]
  question := "In § 53.02(b)(5), does 'is likely to commit an offense if released' apply to a \
    child previously found delinquent, or only to one previously convicted?"
  assumed := "To both (`detentionWarranted`)."

def whoElseMayWaive : OpenQuestion where
  sections := [(.FA, "53.06"), (.FA, "51.02")]
  question := "§ 53.06(e) lets 'A party, other than the child' waive service. May a \
    custodian, or another person summoned as a proper or necessary party, who is not within \
    § 51.02(10)'s definition of 'Party'?"
  assumed := "No (`e_mayWaive`)."

def childNotServed : OpenQuestion where
  sections := [(.FA, "53.06")]
  question := "§ 53.06 does not say what follows if the child named in the petition is not \
    served with summons. Can the child's appearance make up for it? (A court of appeals \
    memorandum opinion, In re P.W., No. 02-25-00579-CV, reports In re W.L.C., 562 S.W.2d 454 \
    (Tex. 1978), as holding service mandatory and jurisdictional; W.L.C. itself was not \
    read.)"
  assumed := "No: for the child only service satisfies (`serviceSatisfied`, \
    `child_must_be_served`). The block states no further consequence."

def transfereeKinds : OpenQuestion where
  sections := [(.FA, "51.0414"), (.FA, "51.04"), (.GV, "21.009")]
  question := "§ 51.0414 sends a case only to 'a district or statutory county court'. Is a \
    criminal district, domestic relations or juvenile court, each listed apart in \
    § 51.04(b), one of these? (Gov't Code § 21.009(2) defines 'Statutory county court' for its \
    own title.)"
  assumed := "No: only a district court and a county court at law are counted \
    (`receivingKind`)."

def adjudicateAfter18_ruling : Ruling adjudicateAfter18 where
  citation := "In re N.J.A., 997 S.W.2d 554, 556 (Tex. 1999)"
  opinion := 5097155
  court := .highest
  words := "We believe and hold that the juvenile court maintains jurisdiction, but that such \
    jurisdiction is limited to transferring the case under section 54.02(j) if all criteria are \
    satisfied or to dismissing the case, and does not include the power to adjudicate a \
    juvenile who is eighteen years old or older."
  holding := "A juvenile court does not lose jurisdiction when the respondent turns 18, but \
    may then only transfer under § 54.02(j) or dismiss; it may not adjudicate."
  changed := false
  currency := "§ 51.04(a) still turns on age at the time of the conduct, and the exceptions \
    its current text names (Subsection (h), § 51.0414) do not concern age. § 54.05(b) still \
    ends most dispositions at 18, which the Court reasoned from. § 51.0412, enacted after the \
    decision, retains an unfinished proceeding filed in time where the prosecutor used due \
    diligence, and `mayAdjudicate` applies it."

theorem oneCaretakerSuffices_settled : Settled oneCaretakerSuffices := sorry

theorem transfereeKinds_settled : Settled transfereeKinds := sorry

theorem ifKnownReach_settled : Settled ifKnownReach := sorry

theorem relativeConditionWithSeveral_settled : Settled relativeConditionWithSeveral := sorry

theorem lateAnswer_settled : Settled lateAnswer := sorry

theorem promptness_settled : Settled promptness := sorry

theorem oneUnavailableAlternate_settled : Settled oneUnavailableAlternate := sorry

theorem subtitleEAmongSeveralCourts_settled : Settled subtitleEAmongSeveralCourts := sorry

theorem likelyToOffendAfterDelinquency_settled : Settled likelyToOffendAfterDelinquency := sorry

theorem whoElseMayWaive_settled : Settled whoElseMayWaive := sorry

def childNotServed_statute : StatuteAnswer childNotServed where
  citation := "Tex. Fam. Code § 53.06(e)"
  code := .FA
  sect := "53.06"
  words := "A party, other than the child, may waive service of summons by written stipulation or by \
    voluntary appearance at the hearing."
  holding := "No. § 53.06(e) lets a party 'other than the child' waive service of summons by written \
    stipulation or voluntary appearance, so the child's appearance does not take the place of \
    service. That express exclusion is a contrary intent under § 51.09, and appearance alone \
    would not meet § 51.09's requirements for a waiver in any event."
  changed := false

end CaseLaw

end TxLaw.Rules.FA.JuvenileCourtPetitionsAndSummons
