import TxLaw.Rules.Core
import TxLaw.Rules.FA.MaritalPropertyCharacter

/-!
# Family Code §§ 7.001, 56.01, 101.007, 109.002, 153.0071: dividing the estate,
appeals, clear and convincing evidence, arbitration and mediation

From the official text, current through 2025.

**§ 1, § 101.007.** What "clear and convincing evidence" means, and the titles
whose sections carry the Chapter 101 definitions (§§ 101.001, 1.001, 47.001,
71.001).

**§ 2, § 7.001.** When a division is ordered, what it is a division of, and the
findings the standard asks of the court.

**§ 3, § 56.01.** Juvenile appeals: the route, what the appeal takes in, the
motion for new trial, which orders may be appealed and by whom, the bar after
an agreed plea, rights and counsel, the effect of an appeal, precedence, what
the appellate court may do, naming the child, and escape.

**§ 4, § 109.002.** Appeals of final orders in Title 5 suits: procedure,
precedence, who may appeal, suspension and the names in the opinion. With it,
the bar of § 152.314, which § 109.002(a) brings in, on a stay by the court
enforcing a child custody determination.

**§ 5, § 153.0071.** Arbitration, referral to mediation and the family-violence
objection, the binding mediated settlement agreement, when a court may decline
it, and parenting coordination.

**Not modelled.**
- § 7.001: what a "just and right" division is (the court's judgment; no shares
  or factors are fixed); out-of-state property (§ 7.002), fraud on the community
  (§ 7.009), debts, retirement benefits and the rest of Chapter 7; which property
  is community (see `MaritalPropertyCharacter`).
- § 56.01: the civil rules that make a notice of appeal timely (a finding); the
  State's appeal (§ 56.03); how the Supreme Court's accelerating rules under
  (h-1) run; habeas corpus itself ((o) only says it is not limited); (l), which
  is repealed. Earlier texts are not modelled: S.B. 888 (2015) gave the direct
  appeal of a transfer order in (c)(1)(A), with (g-1) and (h-1), only for orders
  issued on or after 1 September 2015.
- § 109.002: the appellate rules themselves; temporary orders pending appeal
  (§ 109.001) beyond the bar in its subsection (d); when a court has temporary
  emergency jurisdiction (§ 152.204; the emergency order is a finding).
- § 153.0071: arbitration and mediation in a suit for dissolution of a marriage
  (§§ 6.601, 6.602); whether an agreement that fails (d) binds as a contract or
  under Tex. R. Civ. P. 11; Chapter 154 of the Civil Practice and Remedies Code;
  whether a court may refuse an agreement that would endanger a child on some
  ground outside (e-1) and (e). Subsection (e-1)(1)(B) was added for suits
  pending on or filed after 1 September 2017 (S.B. 495, §§ 2-4); the earlier
  text, with the family violence ground only, is not modelled.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.AppealsAgreementsAndDivision

open TxLaw.Rules

/-! ## 1. § 101.007: clear and convincing evidence -/

/-- What the proof produced "in the mind of the trier of fact" about the truth
of one allegation. -/
structure Persuasion where
  /-- "a firm belief or conviction as to the truth of the allegations" -/
  firmBeliefOrConviction : Bool
  deriving DecidableEq, Repr

/-- § 101.007: the proof is clear and convincing when it produces a firm belief
or conviction in the truth of "the allegations sought to be established": of
each of them. With no allegation sought to be established there is none to be
convinced of, and the answer is no. -/
def clearAndConvincing (allegations : List Persuasion) : Bool :=
  !allegations.isEmpty && allegations.all (·.firmBeliefOrConviction)

#guard clearAndConvincing [⟨true⟩, ⟨true⟩]
#guard !clearAndConvincing [⟨true⟩, ⟨false⟩]
#guard !clearAndConvincing []

/-- The titles of the Family Code. -/
inductive Title where
  | marriage          -- Title 1
  | collaborativeLaw  -- Title 1-A, "Collaborative Family Law" (chapter 15)
  | childInRelation   -- Title 2, "The Child in Relation to the Family"
  | juvenileJustice   -- Title 3
  | protectiveOrders  -- Title 4
  | parentChildSuits  -- Title 5
  deriving DecidableEq, Repr

/-- Where in a title a term is given a meaning other than Chapter 101's. -/
inductive DifferentMeaningIn where
  /-- The part that carries the Chapter 101 definitions into the title and holds
  the title's own: Subchapter A of Chapter 1 (Title 1) or Chapter 71 (Title 4). -/
  | titleDefinitions
  /-- Any other provision of the title. -/
  | otherProvision
  deriving DecidableEq, Repr

/-- Does § 101.007's definition reach a use of the term in this title?
`differs`: where the title gives the term a different meaning, if it does.

- Title 5: "Definitions in this chapter apply to this title" (§ 101.001(a)), but
  a different meaning "in another part of this title" prevails (§ 101.001(b)).
- Title 2: Chapter 101 applies, and a different meaning of "a term defined in
  this title" prevails (§ 47.001).
- Titles 1 and 4: Chapter 101 applies "Except as provided by this subchapter"
  (§ 1.001(b)) or "by this chapter" (§ 71.001(c)). The override in §§ 1.001(c)
  and 71.001(b) is for terms those parts themselves define, not for Chapter 101
  terms. **A choice:** a different meaning in some other provision of the title
  therefore leaves the definition in place
  (`CaseLaw.differentMeaningElsewhere`).
- Titles 1-A and 3: no section read here carries the definitions to them. -/
def definitionReaches (t : Title) (differs : Option DifferentMeaningIn := none) : Bool :=
  match t with
  | .parentChildSuits | .childInRelation => differs.isNone
  | .marriage | .protectiveOrders => differs != some .titleDefinitions
  | .collaborativeLaw | .juvenileJustice => false

#guard definitionReaches .marriage && definitionReaches .protectiveOrders
#guard definitionReaches .parentChildSuits && definitionReaches .childInRelation
#guard !definitionReaches .juvenileJustice && !definitionReaches .collaborativeLaw
#guard !definitionReaches .parentChildSuits (some .otherProvision)
#guard !definitionReaches .childInRelation (some .otherProvision)
#guard !definitionReaches .marriage (some .titleDefinitions) &&
  !definitionReaches .protectiveOrders (some .titleDefinitions)
#guard definitionReaches .marriage (some .otherProvision) &&
  definitionReaches .protectiveOrders (some .otherProvision)

/-! ## 2. § 7.001: the general rule of property division -/

inductive Decree where
  | divorce
  | annulment
  /-- A decree declaring a marriage void, or any other decree. -/
  | other
  deriving DecidableEq, Repr

/-- "In a decree of divorce or annulment, the court shall order a division". -/
def divisionRequired : Decree → Bool
  | .divorce | .annulment => true
  | .other => false

#guard divisionRequired .annulment && !divisionRequired .other

/-- "the estate of the parties", out of property split into its separate and
community parts. A choice: the community part only; a spouse's separate property
is not divided (`CaseLaw.separatePropertyInEstate`). -/
def estateOfTheParties (c : MaritalPropertyCharacter.Character) : Cents := c.community

#guard estateOfTheParties ⟨500_00, 700_00⟩ = 700_00

/-- A decree's division of the estate. -/
structure Division where
  toFirst : Cents
  toSecond : Cents
  /-- The court deems this "just and right". -/
  deemedJustAndRight : Bool
  /-- "having due regard for the rights of each party" -/
  regardForRightsOfEachParty : Bool
  /-- "and any children of the marriage" -/
  childrenOfMarriage : Nat := 0
  regardForChildren : Bool := false
  deriving DecidableEq, Repr

/-- § 7.001, for a decree and the estate it must divide: "the court shall order
a division of the estate of the parties in a manner that the court deems just and
right, having due regard for the rights of each party and any children of the
marriage." The text fixes no shares. -/
def meetsGeneralRule (d : Decree) (estate : Cents) (x : Division) : Bool :=
  !divisionRequired d ||
    (x.toFirst + x.toSecond == estate && x.deemedJustAndRight && x.regardForRightsOfEachParty &&
      (x.childrenOfMarriage == 0 || x.regardForChildren))

/-- A 70/30 division the court deems just and right meets the rule; the same one
made without regard to the marriage's child does not. -/
example :
    let x : Division := { toFirst := 70_00, toSecond := 30_00, deemedJustAndRight := true,
                          regardForRightsOfEachParty := true }
    meetsGeneralRule .divorce 100_00 x = true ∧
    meetsGeneralRule .divorce 100_00 { x with childrenOfMarriage := 1 } = false ∧
    meetsGeneralRule .divorce 120_00 x = false := by decide

/-! ## 3. § 56.01: appeal from a juvenile court -/

/-! ### (a), (b): the route and what the appeal takes in -/

inductive AppellateCourt where
  | courtOfAppeals | supremeCourt
  deriving DecidableEq, Repr

/-- (a): "to a court of appeals and the case may be carried to the Texas Supreme
Court by writ of error or upon certificate, as in civil cases generally." -/
def appealRoute : List AppellateCourt := [.courtOfAppeals, .supremeCourt]

#guard appealRoute.head? = some .courtOfAppeals

/-- The three filings (b) names. -/
inductive AppealInstrument where
  | noticeOfAppeal | securityForCosts | affidavitOfInability
  deriving DecidableEq, Repr

structure AppealFiling where
  instrument : AppealInstrument
  /-- "made in a timely fashion after the date the disposition order is signed",
  as the civil rules time it (b). -/
  timelyAfterDisposition : Bool
  adjudicationSigned : Day
  filed : Day
  deriving Repr

/-- (b): such an appeal "must include the juvenile court adjudication and all
rulings contributing to that adjudication", and may be sought "notwithstanding
that the adjudication order was signed more than 30 days before" the filing. -/
def appealIncludesAdjudication (f : AppealFiling) : Bool := f.timelyAfterDisposition

/-- A notice filed 45 days after the adjudication, timely after the disposition,
brings the adjudication with it. -/
example :
    let f : AppealFiling := { instrument := .noticeOfAppeal, timelyAfterDisposition := true,
                              adjudicationSigned := date 2026 1 5, filed := date 2026 2 19 }
    daysBetween f.adjudicationSigned f.filed = 45 ∧ appealIncludesAdjudication f = true := by
  decide

/-! ### (b-1): the motion for new trial

§ 51.17(a) makes this the exception to the rule that the Texas Rules of Civil
Procedure govern proceedings under Title 3. -/

inductive ProceduralRules where
  /-- Rules of Civil Procedure (§ 51.17(a)). -/
  | civilProcedure
  /-- Rule 21, Rules of Appellate Procedure (§ 56.01(b-1)(2)). -/
  | appellateRule21
  deriving DecidableEq, Repr

/-- (b-1)(2): a motion for new trial "seeking to vacate an adjudication" is
governed by Rule 21. -/
def newTrialGovernedBy (seeksToVacateAdjudication : Bool) : ProceduralRules :=
  if seeksToVacateAdjudication then .appellateRule21 else .civilProcedure

#guard newTrialGovernedBy true = .appellateRule21 && newTrialGovernedBy false = .civilProcedure

/-- A Saturday, Sunday or legal holiday (Gov't Code § 311.014(b)). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- (b-1)(1): "not later than the 30th day after the date on which the
disposition order is signed", extended past a weekend or holiday
(§ 311.014(b)). -/
def motionDeadline (holiday : Holidays) (dispositionSigned : Day) : Day :=
  (dispositionSigned.plus 30).rollPast (closed holiday)

/-- (b-1)(1): the motion is timely. -/
def motionTimely (holiday : Holidays) (dispositionSigned filed : Day) : Bool :=
  decide (filed ≤ motionDeadline holiday dispositionSigned)

/-- Signed 1 June 2026: the 30th day is Wednesday 1 July. Signed 4 June, the
30th day is Saturday 4 July, and Monday the 6th is in time. -/
example :
    motionTimely noHolidays (date 2026 6 1) (date 2026 7 1) = true ∧
    motionTimely noHolidays (date 2026 6 1) (date 2026 7 2) = false ∧
    motionTimely noHolidays (date 2026 6 4) (date 2026 7 6) = true ∧
    motionTimely noHolidays (date 2026 6 4) (date 2026 7 7) = false := by decide

/-! ### (c), (n): which orders, and by whom -/

inductive JuvenileOrder where
  /-- (c)(1)(A): under § 54.02, "respecting transfer of the child for
  prosecution as an adult". -/
  | transfer54_02
  /-- (B): § 54.03, delinquent conduct or conduct indicating a need for supervision. -/
  | adjudication54_03
  /-- (C): § 54.04, "disposing of the case". -/
  | disposition54_04
  /-- (D): § 54.05, modifying a previous disposition. -/
  | modification54_05
  /-- (E): Chapter 55, committing a child to a facility for persons with mental
  illness or intellectual disabilities. -/
  | commitmentChapter55
  /-- (c)(2): § 54.11(i)(2), transferring the person to the Texas Department of
  Criminal Justice. -/
  | transferToTdcj
  /-- Any other order. -/
  | other
  deriving DecidableEq, Repr

inductive Appellant where
  /-- The child (in (c)(2), "a person"), or someone "on behalf of" the child. -/
  | childSide
  | state
  deriving DecidableEq, Repr

/-- (n): the disposition, set against what the State and the child agreed. -/
inductive Agreement where
  /-- No agreement "regarding the disposition of the case". -/
  | none
  /-- The court made "a disposition in accordance with the agreement". -/
  | followed
  | notFollowed
  deriving DecidableEq, Repr

/-- (n)(2): how the matter the appeal is based on was raised. -/
inductive MatterRaised where
  /-- By "written motion filed before the proceeding" of the plea or stipulation. -/
  | writtenMotionBeforeProceeding
  /-- By a written motion filed once that proceeding had begun. -/
  | writtenMotionLater
  | noWrittenMotion
  deriving DecidableEq, Repr

structure Plea where
  /-- "enters a plea or agrees to a stipulation of evidence" -/
  enteredPleaOrStipulation : Bool := false
  agreement : Agreement := .none
  /-- (n)(1): "the court gives the child permission to appeal". -/
  courtPermits : Bool := false
  matter : MatterRaised := .noWrittenMotion
  deriving DecidableEq, Repr

/-- The orders (n) names: §§ 54.03, 54.04 and 54.05. -/
def reachedByPleaBar : JuvenileOrder → Bool
  | .adjudication54_03 | .disposition54_04 | .modification54_05 => true
  | _ => false

/-- (n): the plea bars the appeal. Asked matter by matter, since (n)(2) lifts
the bar for an appeal "based on a matter raised by written motion". -/
def barredByPlea (o : JuvenileOrder) (p : Plea) : Bool :=
  reachedByPleaBar o && p.enteredPleaOrStipulation && p.agreement == .followed &&
    !(p.courtPermits || p.matter == .writtenMotionBeforeProceeding)

/-- (c): "An appeal may be taken". A choice: by the orders listed and no others
(`CaseLaw.listedOrdersOnly`). The State takes nothing under this section. -/
def mayAppeal (by_ : Appellant) (o : JuvenileOrder) (p : Plea := {}) : Bool :=
  by_ == .childSide && o != .other && !barredByPlea o p

/-- An agreed plea the court followed bars an appeal of the disposition, unless
permitted or on a matter raised by earlier written motion; it does not bar an
appeal of a transfer order. -/
example :
    let p : Plea := { enteredPleaOrStipulation := true, agreement := .followed }
    mayAppeal .childSide .disposition54_04 p = false ∧
    mayAppeal .childSide .disposition54_04 { p with courtPermits := true } = true ∧
    mayAppeal .childSide .disposition54_04
      { p with matter := .writtenMotionBeforeProceeding } = true ∧
    mayAppeal .childSide .disposition54_04 { p with matter := .writtenMotionLater } = false ∧
    mayAppeal .childSide .disposition54_04 { p with agreement := .notFollowed } = true ∧
    mayAppeal .childSide .transfer54_02 p = true ∧
    mayAppeal .childSide .other = false ∧
    mayAppeal .state .disposition54_04 = false := by decide

/-! ### (d)–(f): rights, advice and counsel -/

inductive ChildRight where
  | appeal | counselOnAppeal | appointedCounsel
  deriving DecidableEq, Repr

/-- (d)(1)–(3). The third holds "if an attorney cannot be obtained because of
indigency". -/
def childRights (cannotObtainBecauseIndigent : Bool) : List ChildRight :=
  [.appeal, .counselOnAppeal] ++ (if cannotObtainBecauseIndigent then [.appointedCounsel] else [])

#guard childRights false = [.appeal, .counselOnAppeal]
#guard (childRights true).contains .appointedCounsel

inductive Adult where
  | parent | guardian | guardianAdLitem
  deriving DecidableEq, Repr

/-- (e): on entering an appealable order the court "shall advise the child and
the child's parent, guardian, or guardian ad litem" of the (d) rights. -/
def adviceGiven (appealable childAdvised : Bool) (advised : List Adult) : Bool :=
  !appealable || (childAdvised && !advised.isEmpty)

#guard adviceGiven true true [.guardianAdLitem]
#guard !adviceGiven true true [] && !adviceGiven true false [.parent]

/-- (f): "If the child and his parent, guardian, or guardian ad litem express a
desire to appeal", the trial attorney "shall file a notice of appeal". A choice:
the child and one of those adults must both express it
(`CaseLaw.childAloneWantsAppeal`). -/
def attorneyMustFileNotice (childWantsAppeal adultWantsAppeal : Bool) : Bool :=
  childWantsAppeal && adultWantsAppeal

#guard attorneyMustFileNotice true true && !attorneyMustFileNotice true false

/-- The two things (f) has the trial attorney do. -/
inductive AttorneyDuty where
  /-- "file a notice of appeal with the juvenile court" -/
  | fileNoticeOfAppeal
  /-- "and inform the court whether that attorney will handle the appeal" -/
  | informWhetherHandlingAppeal
  deriving DecidableEq, Repr

/-- (f), first sentence: both duties arise on the same condition. -/
def attorneyDuties (childWantsAppeal adultWantsAppeal : Bool) : List AttorneyDuty :=
  if attorneyMustFileNotice childWantsAppeal adultWantsAppeal then
    [.fileNoticeOfAppeal, .informWhetherHandlingAppeal]
  else []

#guard attorneyDuties true true = [.fileNoticeOfAppeal, .informWhetherHandlingAppeal]
#guard attorneyDuties false true = []

/-- A waiver as § 51.09 requires it. -/
structure Waiver where
  /-- (1): "made by the child and the attorney for the child". -/
  byChildAndAttorney : Bool
  /-- (2): both are informed of and understand the right and the consequences. -/
  informedAndUnderstand : Bool
  /-- (3). -/
  voluntary : Bool
  /-- (4): "in writing or in court proceedings that are recorded". -/
  writtenOrRecorded : Bool
  deriving DecidableEq, Repr

def Waiver.valid (w : Waiver) : Bool :=
  w.byChildAndAttorney && w.informedAndUnderstand && w.voluntary && w.writtenOrRecorded

/-- (f): "Counsel shall be appointed under the standards provided in Section
51.10 of this code unless the right to appeal is waived in accordance with
Section 51.09". -/
def counselAppointedUnder51_10 (waiver : Option Waiver) : Bool := !waiver.any (·.valid)

#guard counselAppointedUnder51_10 none
#guard !counselAppointedUnder51_10 (some ⟨true, true, true, true⟩)
#guard counselAppointedUnder51_10 (some ⟨false, true, true, true⟩)

/-! ### (g), (g-1): what an appeal does not do -/

/-- (g): "An appeal does not suspend the order of the juvenile court ... unless
the juvenile court so orders." The appeal itself contributes nothing. -/
def orderSuspended (juvenileCourtSoOrders : Bool) : Bool := juvenileCourtSoOrders

/-- (g): nor does it release the child from custody unless the juvenile court so
orders; "However, the appellate court may provide for a personal bond." -/
def childReleased (juvenileCourtSoOrders appellatePersonalBond : Bool) : Bool :=
  juvenileCourtSoOrders || appellatePersonalBond

/-- (g-1): an appeal from a § 54.02 transfer order "does not stay the criminal
proceedings pending the disposition of that appeal." -/
def transferAppealStaysCriminalCase : Bool := false

#guard !orderSuspended false && orderSuspended true
#guard childReleased false true && !childReleased false false
#guard !transferAppealStaysCriminalCase

/-! ### (h), (h-1): precedence and acceleration -/

structure AppealedOrder where
  /-- "takes custody of the child from the child's parent, guardian, or custodian" -/
  takesCustody : Bool := false
  /-- "waives jurisdiction under Section 54.02 and transfers the child to
  criminal court for prosecution" -/
  waivesAndTransfers : Bool := false
  deriving DecidableEq, Repr

/-- (h): "the appeal has precedence over all other cases." -/
def juvenilePrecedence (o : AppealedOrder) : Bool := o.takesCustody || o.waivesAndTransfers

/-- (h-1): the orders whose appeals the supreme court's accelerating rules reach. -/
def transferAccelerated (o : AppealedOrder) : Bool := o.waivesAndTransfers

#guard juvenilePrecedence { takesCustody := true } && !transferAccelerated { takesCustody := true }

/-! ### (i): what the appellate court may do -/

inductive AppellateAction where
  | affirm | reverse | modify
  deriving DecidableEq, Repr

/-- (i): "It may remand an order that it reverses or modifies". -/
def mayRemand : AppellateAction → Bool
  | .reverse | .modify => true
  | .affirm => false

/-- (i): it "may reverse or modify an order of disposition ... while affirming
the juvenile court adjudication". -/
def splitJudgmentStated (adjudication disposition : AppellateAction) : Bool :=
  adjudication == .affirm && mayRemand disposition

#guard mayRemand .modify && !mayRemand .affirm
#guard splitJudgmentStated .affirm .reverse && !splitJudgmentStated .reverse .affirm

/-! ### (j): naming the child -/

/-- How an opinion may name someone. -/
inductive NameStyle where
  | realName | fictitious | initials
  deriving DecidableEq, Repr

/-- (j): in an appeal or habeas corpus opinion, neither child nor family is
identified, and the style is "In the matter of ..........," with "his initials
only". -/
def juvenileCaptionComplies (child : NameStyle) (familyIdentified styledInTheMatterOf : Bool) :
    Bool :=
  child == .initials && !familyIdentified && styledInTheMatterOf

#guard juvenileCaptionComplies .initials false true
#guard !juvenileCaptionComplies .fictitious false true && !juvenileCaptionComplies .initials true true

/-! ### (k): escape pending appeal -/

structure Escape where
  /-- "the date of the escape" -/
  escaped : Day
  /-- The State moved to dismiss. -/
  stateMotion : Bool
  /-- The supporting affidavit shows escape and that, to the affiant's
  knowledge, the appellant has not voluntarily returned in time. -/
  stateAffidavit : Bool
  /-- The day of voluntary return shown by "an affidavit of an officer or other
  credible person"; `none` if no such affidavit is filed. -/
  voluntaryReturnShown : Option Day := none
  deriving Repr

/-- "on or before the 10th day after the date of the escape". A choice: a tenth
day that is a weekend or holiday is carried to the next day that is not
(§ 311.014(b); `CaseLaw.tenthDayRollsOver`). -/
def returnDeadline (holiday : Holidays) (escaped : Day) : Day :=
  (escaped.plus 10).rollPast (closed holiday)

/-- The second affidavit shows a return in time. -/
def returnedInTime (holiday : Holidays) (e : Escape) : Bool :=
  e.voluntaryReturnShown.any (· ≤ returnDeadline holiday e.escaped)

/-- (k), first sentence: "The appellate court shall dismiss an appeal on the
state's motion". The second forbids it when a return in time is shown. A choice:
not before the last day for returning has passed, since until then the affidavit
cannot say there was no return "on or before" it
(`CaseLaw.dismissalWhileReturnStillOpen`). -/
def mustDismiss (holiday : Holidays) (e : Escape) (today : Day) : Bool :=
  e.stateMotion && e.stateAffidavit && decide (returnDeadline holiday e.escaped < today) &&
    !returnedInTime holiday e

/-- (k), second sentence: "if the appeal has been dismissed, shall reinstate the
appeal". -/
def mustReinstate (holiday : Holidays) (e : Escape) (dismissed : Bool) : Bool :=
  dismissed && returnedInTime holiday e

/-- Escape on Monday 1 June 2026: the tenth day is Thursday the 11th. A return
that day keeps the appeal; one on the 12th does not. -/
example :
    let e : Escape := { escaped := date 2026 6 1, stateMotion := true, stateAffidavit := true }
    mustDismiss noHolidays e (date 2026 6 11) = false ∧
    mustDismiss noHolidays e (date 2026 6 12) = true ∧
    mustDismiss noHolidays { e with voluntaryReturnShown := some (date 2026 6 11) }
      (date 2026 6 12) = false ∧
    mustReinstate noHolidays { e with voluntaryReturnShown := some (date 2026 6 11) } true = true ∧
    mustReinstate noHolidays { e with voluntaryReturnShown := some (date 2026 6 12) } true = false := by
  decide

/-! ### (m), (o): indigency and habeas corpus -/

inductive ResourceHolder where
  | child | childsParent | otherSupporter | unrelated
  deriving DecidableEq, Repr

/-- (m): the court shall consider the assets and income of "the child, the
child's parent, and any other person responsible for the support of the child." -/
def consideredForIndigency : ResourceHolder → Bool
  | .child | .childsParent | .otherSupporter => true
  | .unrelated => false

#guard consideredForIndigency .otherSupporter && !consideredForIndigency .unrelated

/-- (o): "This section does not limit a child's right to obtain a writ of habeas
corpus." So a plea that bars the appeal leaves habeas where it was. -/
def habeasAvailable (otherwiseAvailable : Bool) (_p : Plea) : Bool := otherwiseAvailable

#guard habeasAvailable true { enteredPleaOrStipulation := true, agreement := .followed }

/-! ## 4. § 109.002: appellate review in suits under Title 5 -/

/-- The order appealed from. -/
structure SuitOrder where
  /-- A "final order rendered under this title". -/
  final : Bool := true
  /-- "a suit in which termination of the parent-child relationship is ordered" -/
  terminationOrdered : Bool := false
  /-- Rendered under Subchapter D, Chapter 152 (the enforcement subchapter of
  the Uniform Child Custody Jurisdiction and Enforcement Act). -/
  underChapter152D : Bool := false
  /-- For such an order: it is "an order enforcing a child custody
  determination" (§ 152.314), not, say, one refusing to. -/
  enforcesCustodyDetermination : Bool := true
  /-- Rendered under Subchapter E, Chapter 263 (a department suit's final order). -/
  underChapter263E : Bool := false
  deriving DecidableEq, Repr

inductive AppealProcedure where
  /-- "as in civil cases generally under the Texas Rules of Appellate Procedure" -/
  | ordinaryCivil
  | accelerated
  deriving DecidableEq, Repr

/-- (a): civil procedure, except that a Chapter 152 Subchapter D order "must
comply with Section 152.314" (accelerated). (a-1): a termination appeal "shall be
accelerated". § 263.405(a) accelerates a final order under Chapter 263,
Subchapter E, whatever it orders. -/
def procedure (o : SuitOrder) : AppealProcedure :=
  if o.terminationOrdered || o.underChapter152D || o.underChapter263E then .accelerated
  else .ordinaryCivil

#guard procedure {} = .ordinaryCivil
#guard procedure { terminationOrdered := true } = .accelerated
#guard procedure { underChapter152D := true } = .accelerated

/-- (a-1): the appeal "shall be given precedence over other civil cases". -/
def terminationPrecedence (o : SuitOrder) : Bool := o.terminationOrdered

#guard terminationPrecedence { terminationOrdered := true } &&
  !terminationPrecedence { underChapter263E := true }

/-- (b): "An appeal may be taken by any party to a suit from a final order". An
order that is not final gets nothing from this subsection. -/
def mayAppealFinalOrder (isParty : Bool) (o : SuitOrder) : Bool := isParty && o.final

#guard mayAppealFinalOrder true {} && !mayAppealFinalOrder false {} &&
  !mayAppealFinalOrder true { final := false }

/-! ### (c): suspension -/

/-- Who brought the suit. -/
inductive Bringer where
  | state
  /-- "a political subdivision of the state permitted by law to bring the suit" -/
  | politicalSubdivision
  | anyoneElse
  deriving DecidableEq, Repr

structure Suspension where
  /-- The order appealed from. `terminationOrdered` is that it "provides for the
  termination of the parent-child relationship". -/
  order : SuitOrder := {}
  bringer : Bringer := .anyoneElse
  /-- "the court enters a temporary emergency order under Section 152.204" -/
  temporaryEmergencyOrder : Bool := false
  /-- A supersedeas bond is filed. -/
  bond : Bool := false
  /-- "suspension is ordered by the court rendering the order" -/
  renderingCourtOrders : Bool := false
  /-- The appellate court has "a proper showing". -/
  properShowing : Bool := false
  appellatePermits : Bool := false
  deriving DecidableEq, Repr

/-- The order "provides for the termination of the parent-child relationship in a
suit brought by the state or a political subdivision". -/
def governmentTermination (s : Suspension) : Bool :=
  s.order.terminationOrdered && s.bringer != .anyoneElse

/-- § 152.314, second sentence, which § 109.002(a) makes a Chapter 152
Subchapter D appeal comply with: "Unless the court enters a temporary emergency
order under Section 152.204, the enforcing court may not stay an order enforcing
a child custody determination pending appeal." -/
def s152_314 (s : Suspension) : Bool :=
  s.order.underChapter152D && s.order.enforcesCustodyDetermination && !s.temporaryEmergencyOrder

/-- (c), first sentence, with (a). The court that rendered a Chapter 152
Subchapter D order is the enforcing court, so it may not stay an enforcement
order that `s152_314` reaches. A choice: the rendering court may not suspend a
government termination either; the exception in (c) is written on the appellate
court's sentence, but § 109.001(d) forbids a temporary order to suspend such a
judgment (`CaseLaw.renderingCourtSuspendsTermination`). -/
def suspendedByRenderingCourt (s : Suspension) : Bool :=
  s.renderingCourtOrders && !governmentTermination s && !s152_314 s

/-- (c), second sentence: "The appellate court, on a proper showing, may permit
the order to be suspended, unless the order provides for the termination".
§ 152.314 limits only "the enforcing court", so it does not touch this. -/
def suspendedOnAppeal (s : Suspension) : Bool :=
  s.properShowing && s.appellatePermits && !governmentTermination s

/-- (c): "An appeal from a final order, with or without a supersedeas bond, does
not suspend the order" by itself. -/
def finalOrderSuspended (s : Suspension) : Bool :=
  suspendedByRenderingCourt s || suspendedOnAppeal s

#guard !finalOrderSuspended { bond := true }
#guard finalOrderSuspended { renderingCourtOrders := true }
#guard finalOrderSuspended
  { order := { terminationOrdered := true }, properShowing := true, appellatePermits := true }
#guard !finalOrderSuspended
  { order := { terminationOrdered := true }, bringer := .state, properShowing := true,
    appellatePermits := true }
#guard !finalOrderSuspended { order := { underChapter152D := true }, renderingCourtOrders := true }
#guard finalOrderSuspended { order := { underChapter152D := true }, renderingCourtOrders := true,
                             temporaryEmergencyOrder := true }
#guard finalOrderSuspended
  { order := { underChapter152D := true, enforcesCustodyDetermination := false },
    renderingCourtOrders := true }
#guard finalOrderSuspended
  { order := { underChapter152D := true }, properShowing := true, appellatePermits := true }

/-- (d): "On the motion of the parties or on the court's own motion, the
appellate court in its opinion may identify the parties by fictitious names or by
their initials only." -/
def mayIdentifyPartiesBy (n : NameStyle) (motionOfParties ownMotion : Bool) : Bool :=
  n == .realName || motionOfParties || ownMotion

#guard mayIdentifyPartiesBy .fictitious false true && mayIdentifyPartiesBy .initials true false
#guard !mayIdentifyPartiesBy .initials false false

/-! ## 5. § 153.0071: alternate dispute resolution

Every subsection speaks of "a suit affecting the parent-child relationship"
(§ 101.032) or of agreements in one. -/

/-! ### (a), (b): arbitration -/

inductive ArbitrationKind where
  | binding | nonBinding
  deriving DecidableEq, Repr

/-- (a): "On written agreement of the parties, the court may refer a suit ... to
arbitration. The agreement must state whether the arbitration is binding or
non-binding." A choice: an agreement that states neither supports no referral
(`CaseLaw.agreementSilentOnBinding`). -/
def mayReferToArbitration (writtenAgreement : Bool) (stated : Option ArbitrationKind) : Bool :=
  writtenAgreement && stated.isSome

#guard mayReferToArbitration true (some .nonBinding)
#guard !mayReferToArbitration true none && !mayReferToArbitration false (some .binding)

/-- Where the evidence on the child's best interest ends up. -/
inductive Weight where
  /-- For the party seeking to avoid the award. -/
  | forAvoidingParty
  | evenlyBalanced
  | forOtherParty
  deriving DecidableEq, Repr

structure AwardHearing where
  jury : Bool := false
  bestInterestEvidence : Weight
  deriving DecidableEq, Repr

/-- (b): the court "determines at a non-jury hearing that the award is not in the
best interest of the child". "The burden of proof ... is on the party seeking to
avoid" the order, so an even balance determines nothing. -/
def awardFoundNotBestInterest (h : AwardHearing) : Bool :=
  !h.jury && h.bestInterestEvidence == .forAvoidingParty

/-- (b): "If the parties agree to binding arbitration, the court shall render an
order reflecting the arbitrator's award unless" that determination is made.
`none`: the subsection says nothing of a non-binding award. -/
def mustRenderOnAward (kind : ArbitrationKind) (hearing : Option AwardHearing) : Option Bool :=
  match kind with
  | .binding => some (!hearing.any awardFoundNotBestInterest)
  | .nonBinding => none

#guard mustRenderOnAward .binding none = some true
#guard mustRenderOnAward .binding (some { bestInterestEvidence := .forAvoidingParty }) = some false
#guard mustRenderOnAward .binding (some { bestInterestEvidence := .evenlyBalanced }) = some true
#guard mustRenderOnAward .binding
  (some { jury := true, bestInterestEvidence := .forAvoidingParty }) = some true
#guard mustRenderOnAward .nonBinding none = none

/-! ### (c), (f): referral to mediation and the family violence objection -/

/-- Who is alleged to have committed the family violence. -/
inductive ViolenceBy where
  /-- "another party": a party to the suit other than the one objecting. -/
  | anotherParty
  | objectingParty
  | nonParty
  deriving DecidableEq, Repr

/-- Against whom the alleged family violence was committed. -/
inductive ViolenceAgainst where
  | objectingParty | childSubjectOfSuit | someoneElse
  deriving DecidableEq, Repr

inductive ObjectionTiming where
  /-- "at any time prior to the final mediation order" -/
  | beforeFinalMediationOrder
  | atOrAfterIt
  deriving DecidableEq, Repr

structure Objection where
  written : Bool := true
  timing : ObjectionTiming := .beforeFinalMediationOrder
  /-- The basis stated: violence "having been committed by another party" -/
  committedBy : ViolenceBy
  /-- "against the objecting party or a child who is the subject of the suit" -/
  allegedAgainst : ViolenceAgainst
  deriving DecidableEq, Repr

/-- Where the evidence on the objection ends up. -/
inductive ObjectionEvidence where
  | supportsByPreponderance | evenlyBalanced | againstByPreponderance
  deriving DecidableEq, Repr

structure Referral where
  /-- (c): "the written agreement of the parties" -/
  writtenAgreement : Bool := false
  /-- (c): "on the court's own motion" -/
  courtsOwnMotion : Bool := false
  /-- A suit "filed under Chapter 262". -/
  chapter262 : Bool := false
  objection : Option Objection := none
  /-- The suit had already been referred to mediation when the objection was
  filed. -/
  referredBeforeObjection : Bool := false
  /-- "on the request of a party, a hearing is held" -/
  hearingRequestedByParty : Bool := false
  hearingHeld : Bool := false
  evidence : ObjectionEvidence := .supportsByPreponderance
  deriving DecidableEq, Repr

/-- (f): an objection that has the subsection's effect: written, before the final
mediation order, on the stated basis, in a suit (f) applies to. -/
def objectionEffective (r : Referral) : Bool :=
  !r.chapter262 && r.objection.any fun o =>
    o.written && o.timing == .beforeFinalMediationOrder && o.committedBy == .anotherParty &&
      o.allegedAgainst != .someoneElse

/-- (f): "a hearing is held and the court finds that a preponderance of the
evidence does not support the objection." A choice: an even balance is such a
finding, since no preponderance then supports the objection
(`CaseLaw.evenBalanceOnObjection`). -/
def objectionOvercome (r : Referral) : Bool :=
  r.hearingRequestedByParty && r.hearingHeld && r.evidence != .supportsByPreponderance

/-- (c), subject to (f): the court may refer a suit, not yet referred, to
mediation. -/
def mayReferToMediation (r : Referral) : Bool :=
  (r.writtenAgreement || r.courtsOwnMotion) && (!objectionEffective r || objectionOvercome r)

inductive Measure where
  /-- "appropriate measures ... to ensure the physical and emotional safety of
  the party who filed the objection" -/
  | safetyMeasures
  | noFaceToFaceRequired
  | separateRooms
  deriving DecidableEq, Repr

/-- (f): what the court shall order "If the suit is referred to mediation" and a
party has filed an objection. A choice: this includes a suit referred before the
objection was filed, since an objection may be filed "at any time prior to the
final mediation order" (`CaseLaw.objectionAfterReferral`). -/
def measuresRequired (r : Referral) : List Measure :=
  if objectionEffective r && (r.referredBeforeObjection || mayReferToMediation r) then
    [.safetyMeasures, .noFaceToFaceRequired, .separateRooms]
  else []

/-- An objection stops the referral until a hearing overcomes it, and the
measures are owed even then. -/
example :
    let r : Referral :=
      { courtsOwnMotion := true,
        objection := some { committedBy := .anotherParty, allegedAgainst := .childSubjectOfSuit } }
    let h := { r with hearingRequestedByParty := true, hearingHeld := true,
                      evidence := .againstByPreponderance }
    mayReferToMediation r = false ∧
    mayReferToMediation h = true ∧
    measuresRequired h = [.safetyMeasures, .noFaceToFaceRequired, .separateRooms] ∧
    mayReferToMediation { r with chapter262 := true } = true ∧
    measuresRequired { r with chapter262 := true } = [] ∧
    measuresRequired { r with referredBeforeObjection := true } =
      [.safetyMeasures, .noFaceToFaceRequired, .separateRooms] ∧
    mayReferToMediation
      { r with objection := some { committedBy := .anotherParty, allegedAgainst := .someoneElse } }
      = true ∧
    mayReferToMediation
      { r with objection := some { committedBy := .nonParty, allegedAgainst := .childSubjectOfSuit } }
      = true ∧
    mayReferToMediation
      { r with objection := some { timing := .atOrAfterIt, committedBy := .anotherParty,
                                   allegedAgainst := .objectingParty } }
      = true ∧
    mayReferToMediation { r with courtsOwnMotion := false, objection := none } = false := by decide

/-! ### (d): when a mediated settlement agreement binds -/

/-- "boldfaced type or capital letters or underlined" -/
inductive Emphasis where
  | boldface | capitals | underlined
  deriving DecidableEq, Repr

structure RevocationStatement where
  /-- It provides "that the agreement is not subject to revocation". -/
  saysNotRevocable : Bool
  prominentlyDisplayed : Bool
  emphasis : List Emphasis
  deriving DecidableEq, Repr

/-- A party's attorney, if any. -/
structure Attorney where
  presentWhenSigned : Bool
  signed : Bool
  deriving DecidableEq, Repr

/-- A party to the agreement. -/
structure Signatory where
  signed : Bool
  attorney : Option Attorney := none
  deriving DecidableEq, Repr

structure MediatedAgreement where
  statement : RevocationStatement
  parties : List Signatory
  deriving DecidableEq, Repr

/-- (d)(1). -/
def statementSufficient (s : RevocationStatement) : Bool :=
  s.saysNotRevocable && s.prominentlyDisplayed && !s.emphasis.isEmpty

/-- (d)(2): "signed by each party to the agreement". A record with no party
has no signature and does not qualify. -/
def signedByParties (a : MediatedAgreement) : Bool :=
  !a.parties.isEmpty && a.parties.all (·.signed)

/-- (d)(3): "signed by the party's attorney, if any, who is present at the time
the agreement is signed." -/
def signedByPresentAttorneys (a : MediatedAgreement) : Bool :=
  a.parties.all fun p => p.attorney.all fun l => !l.presentWhenSigned || l.signed

/-- (d): the agreement "is binding on the parties if" all three hold. -/
def bindingUnderD (a : MediatedAgreement) : Bool :=
  statementSufficient a.statement && signedByParties a && signedByPresentAttorneys a

/-- An agreement that meets (d): one party unrepresented, the other's attorney
present and signing. -/
def goodAgreement : MediatedAgreement :=
  { statement := ⟨true, true, [.capitals]⟩
    parties := [⟨true, none⟩, ⟨true, some ⟨true, true⟩⟩] }

#guard bindingUnderD goodAgreement
#guard !bindingUnderD { goodAgreement with statement := ⟨true, true, []⟩ }
#guard !bindingUnderD { goodAgreement with statement := ⟨true, false, [.boldface]⟩ }
#guard !bindingUnderD { goodAgreement with parties := [⟨true, none⟩, ⟨false, none⟩] }
#guard !bindingUnderD { goodAgreement with parties := [] }
#guard !bindingUnderD { goodAgreement with parties := [⟨true, some ⟨true, false⟩⟩, ⟨true, none⟩] }
#guard bindingUnderD { goodAgreement with parties := [⟨true, some ⟨false, false⟩⟩, ⟨true, none⟩] }

/-! ### (e), (e-1): judgment on the agreement -/

/-- A person the agreement bears on, as (e-1)(1)(B) asks. -/
structure Person where
  /-- Subject to registration under Chapter 62, Code of Criminal Procedure: the
  person's age at the offense registration rests on, "committed by the person
  when the person was" that old. `none` if not subject. -/
  registrationOffenseAge : Option Nat := none
  /-- "a history or pattern of past or present physical or sexual abuse directed
  against any person" -/
  historyOfAbuse : Bool := false
  /-- (i): the agreement would permit the person to "reside in the same household
  as the child". -/
  mayShareHousehold : Bool := false
  /-- (ii): "otherwise have unsupervised access to the child". -/
  mayHaveUnsupervisedAccess : Bool := false
  deriving DecidableEq, Repr

/-- (e-1)(1)(B): the offense "committed by the person when the person was 17
years of age or older or who otherwise has a history or pattern". -/
def coveredPerson (p : Person) : Bool :=
  p.registrationOffenseAge.any (17 ≤ ·) || p.historyOfAbuse

/-- (e-1)(1)(B)(i)–(ii). -/
def agreementExposesChildTo (p : Person) : Bool :=
  coveredPerson p && (p.mayShareHousehold || p.mayHaveUnsupervisedAccess)

#guard agreementExposesChildTo { registrationOffenseAge := some 17, mayShareHousehold := true }
#guard !agreementExposesChildTo { registrationOffenseAge := some 16, mayShareHousehold := true }
#guard agreementExposesChildTo
  { registrationOffenseAge := some 16, historyOfAbuse := true, mayHaveUnsupervisedAccess := true }
#guard !agreementExposesChildTo { historyOfAbuse := true }

structure Findings where
  /-- (1)(A): "a party to the agreement was a victim of family violence". -/
  partyVictimOfFamilyViolence : Bool := false
  /-- (1)(A): "and that circumstance impaired the party's ability to make
  decisions". -/
  impairedDecisions : Bool := false
  /-- (1)(B). -/
  persons : List Person := []
  /-- (2): "the agreement is not in the child's best interest". -/
  notInBestInterest : Bool := false
  deriving DecidableEq, Repr

/-- (e-1)(1)(A). -/
def familyViolenceGround (f : Findings) : Bool :=
  f.partyVictimOfFamilyViolence && f.impairedDecisions

/-- (e-1)(1)(B). -/
def accessGround (f : Findings) : Bool := f.persons.any agreementExposesChildTo

/-- (e-1): the court "may decline" if it finds (1)(A) or (B), "and" (2). Best
interest alone is not enough (`CaseLaw.bestInterestAlone_ruling`). -/
def mayDecline (f : Findings) : Bool :=
  (familyViolenceGround f || accessGround f) && f.notInBestInterest

#guard mayDecline { partyVictimOfFamilyViolence := true, impairedDecisions := true,
                    notInBestInterest := true }
#guard !mayDecline { partyVictimOfFamilyViolence := true, notInBestInterest := true }
#guard !mayDecline { notInBestInterest := true }
#guard !mayDecline { persons := [{ historyOfAbuse := true, mayShareHousehold := true }] }

inductive JudgmentDuty where
  /-- (e): "a party is entitled to judgment on the mediated settlement agreement". -/
  | mustEnter
  /-- (e-1): the court may enter or decline. -/
  | mayDeclineToEnter
  /-- (d) is not met; this section gives no entitlement. -/
  | noEntitlementHere
  deriving DecidableEq, Repr

structure JudgmentRequest where
  agreement : MediatedAgreement
  /-- A party has since tried to revoke or withdraw consent. -/
  consentWithdrawn : Bool := false
  findings : Findings := {}
  deriving DecidableEq, Repr

/-- (e) with (e-1): "a party is entitled to judgment ... notwithstanding Rule 11
... or another rule of law", subject to "Notwithstanding Subsections (d) and
(e), a court may decline". -/
def judgmentDuty (q : JudgmentRequest) : JudgmentDuty :=
  if !bindingUnderD q.agreement then .noEntitlementHere
  else if mayDecline q.findings then .mayDeclineToEnter
  else .mustEnter

#guard judgmentDuty { agreement := goodAgreement, consentWithdrawn := true } = .mustEnter
#guard judgmentDuty { agreement := goodAgreement, findings := { notInBestInterest := true } }
  = .mustEnter
#guard judgmentDuty
  { agreement := goodAgreement,
    findings := { persons := [{ registrationOffenseAge := some 30,
                                mayHaveUnsupervisedAccess := true }],
                  notInBestInterest := true } } = .mayDeclineToEnter
#guard judgmentDuty { agreement := { goodAgreement with parties := [⟨false, none⟩] } }
  = .noEntitlementHere

/-! ### (g): parenting coordination -/

inductive ParentingAppointee where
  /-- § 153.601(3): works through "confidential procedures". -/
  | coordinator
  /-- § 153.601(3-a): works through "procedures that are not confidential". -/
  | facilitator
  deriving DecidableEq, Repr

/-- (g): the confidentiality provisions of Chapter 154, Civil Practice and
Remedies Code, "apply equally to the work of a parenting coordinator ... and to
the parties and any other person who participates in the parenting
coordination." It says nothing of a facilitator. -/
def coordinationConfidentiality (a : ParentingAppointee) : Bool := a == .coordinator

/-- (g): "This subsection does not affect the duty of a person to report abuse or
neglect under Section 261.101", which binds "A person having reasonable cause to
believe". -/
def mustReportAbuse (reasonableCause : Bool) (_a : ParentingAppointee) : Bool := reasonableCause

#guard coordinationConfidentiality .coordinator && !coordinationConfidentiality .facilitator
#guard mustReportAbuse true .coordinator && !mustReportAbuse false .coordinator

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.FA, "7.001"), (.FA, "7.002"), (.FA, "7.009"), (.FA, "3.002"), (.FA, "3.003"),
   (.FA, "56.01"), (.FA, "56.03"), (.FA, "51.09"), (.FA, "51.10"), (.FA, "51.17"),
   (.FA, "101.007"), (.FA, "101.001"), (.FA, "1.001"), (.FA, "47.001"), (.FA, "71.001"),
   (.FA, "109.002"), (.FA, "109.001"), (.FA, "152.314"), (.FA, "152.204"), (.FA, "263.405"),
   (.FA, "15.052"), (.GV, "311.026"),
   (.FA, "153.0071"), (.FA, "153.002"), (.FA, "153.601"), (.FA, "6.601"), (.FA, "6.602"),
   (.FA, "101.032"), (.FA, "261.101"), (.CP, "154.073"), (.GV, "311.014")]

#guard citesExist cites

/-- **No separate property is in the estate**, however clearly it is proved
separate (on the assumed reading). -/
theorem separate_property_left_out (v : Cents) :
    estateOfTheParties
      (MaritalPropertyCharacter.found v .gift .clearAndConvincing) = 0 := rfl

/-- **Unproved separate property is divided**: without clear and convincing
evidence § 3.003 leaves all of it in the estate. -/
theorem unproved_separate_property_divided (v : Cents) :
    estateOfTheParties (MaritalPropertyCharacter.found v .gift .preponderance) = v := rfl

/-- **The adjudication's age never matters** to what a timely appeal takes in. -/
theorem adjudication_age_irrelevant (f : AppealFiling) (d : Day) :
    appealIncludesAdjudication { f with adjudicationSigned := d } =
      appealIncludesAdjudication f := rfl

/-- **The motion for new trial always has at least the 30 days.** -/
theorem motion_has_thirty_days (holiday : Holidays) (signed filed : Day)
    (h : filed ≤ signed.plus 30) : motionTimely holiday signed filed = true := by
  exact decide_eq_true (Nat.le_trans h (LawCore.Day.le_rollPast _ _ _))

/-- **A plea never bars an appeal of a transfer, a Chapter 55 commitment or a
transfer to the Department of Criminal Justice.** -/
theorem plea_bar_reaches_three_sections (p : Plea) :
    mayAppeal .childSide .transfer54_02 p = true ∧
    mayAppeal .childSide .commitmentChapter55 p = true ∧
    mayAppeal .childSide .transferToTdcj p = true :=
  ⟨rfl, rfl, rfl⟩

/-- **The court's permission always lifts the plea bar.** -/
theorem permission_lifts_bar (o : JuvenileOrder) (p : Plea) (h : p.courtPermits = true) :
    barredByPlea o p = false := by
  simp [barredByPlea, h]

/-- **Every transfer appeal that is accelerated also has precedence**, but a
custody order has precedence without being one. -/
theorem acceleration_within_precedence (o : AppealedOrder) (h : transferAccelerated o = true) :
    juvenilePrecedence o = true := by
  simp only [transferAccelerated] at h
  simp [juvenilePrecedence, h]

/-- **(k) never requires both dismissal and reinstatement.** -/
theorem dismiss_and_reinstate_exclusive (holiday : Holidays) (e : Escape) (today : Day)
    (d : Bool) (h : mustDismiss holiday e today = true) : mustReinstate holiday e d = false := by
  simp only [mustDismiss, Bool.and_eq_true, Bool.not_eq_true'] at h
  simp [mustReinstate, h.2]

/-- **A bond never changes whether a final order is suspended.** -/
theorem bond_irrelevant (s : Suspension) (b : Bool) :
    finalOrderSuspended { s with bond := b } = finalOrderSuspended s := rfl

/-- **The enforcing court cannot stay an enforcement order pending appeal**
without a § 152.204 emergency order, whatever it purports to order. -/
theorem enforcing_court_may_not_stay (s : Suspension) (hd : s.order.underChapter152D = true)
    (he : s.order.enforcesCustodyDetermination = true) (hn : s.temporaryEmergencyOrder = false) :
    suspendedByRenderingCourt s = false := by
  simp [suspendedByRenderingCourt, s152_314, hd, he, hn]

/-- **A government termination stays in force through the appeal** (on the
assumed reading of the first sentence). -/
theorem government_termination_not_suspended (s : Suspension)
    (h : governmentTermination s = true) : finalOrderSuspended s = false := by
  simp [finalOrderSuspended, suspendedByRenderingCourt, suspendedOnAppeal, h]

/-- **A department suit's order that does not terminate is accelerated
(§ 263.405(a)) but has no precedence (§ 109.002(a-1))**, which asks that
termination be "ordered". -/
theorem accelerated_without_precedence :
    procedure { underChapter263E := true } = .accelerated ∧
      terminationPrecedence { underChapter263E := true } = false := by decide

/-- **Withdrawing consent changes nothing.** -/
theorem withdrawal_irrelevant (q : JudgmentRequest) (b : Bool) :
    judgmentDuty { q with consentWithdrawn := b } = judgmentDuty q := rfl

/-- **Without one of the two (e-1)(1) grounds, a qualifying agreement must be
entered**, whatever the court thinks of the child's best interest. -/
theorem best_interest_alone_never_enough (q : JudgmentRequest)
    (hd : bindingUnderD q.agreement = true)
    (ha : familyViolenceGround q.findings = false) (hb : accessGround q.findings = false) :
    judgmentDuty q = .mustEnter := by
  simp [judgmentDuty, mayDecline, hd, ha, hb]

/-- **The same best-interest finding ends differently in arbitration and in
mediation**: a binding award need not be followed, a qualifying agreement must. -/
theorem arbitration_and_mediation_differ :
    mustRenderOnAward .binding (some { bestInterestEvidence := .forAvoidingParty }) = some false ∧
      judgmentDuty { agreement := goodAgreement, findings := { notInBestInterest := true } }
        = .mustEnter := by decide

/-- **In a Chapter 262 suit an objection has no effect.** -/
theorem chapter262_objection_no_effect (r : Referral) (h : r.chapter262 = true) :
    mayReferToMediation r = (r.writtenAgreement || r.courtsOwnMotion) ∧
      measuresRequired r = [] := by
  have he : objectionEffective r = false := by simp [objectionEffective, h]
  simp [mayReferToMediation, measuresRequired, he]

/-- **Violence by someone who is not another party never triggers (f)**. -/
theorem non_party_violence_no_effect (r : Referral) (o : Objection) (ho : r.objection = some o)
    (h : o.committedBy ≠ .anotherParty) : objectionEffective r = false := by
  simp [objectionEffective, ho, h]

/-- **An effective objection with no hearing always stops the referral.** -/
theorem objection_stops_referral (r : Referral) (ho : objectionEffective r = true)
    (hh : r.hearingHeld = false) : mayReferToMediation r = false := by
  simp [mayReferToMediation, objectionOvercome, ho, hh]

/-! ## Questions the text leaves open -/

namespace CaseLaw

def separatePropertyInEstate : OpenQuestion where
  sections := [(.FA, "7.001")]
  question := "Does 'the estate of the parties' that § 7.001 divides include a spouse's separate \
    property? The Supreme Court of Texas is cited as holding that it does not (Eggemeyer v. \
    Eggemeyer (1977), Cameron v. Cameron (1982), Pearson v. Fillingim (2011))."
  assumed := "No: the community estate only (`estateOfTheParties`)."

def separatePropertyInEstate_ruling : Ruling separatePropertyInEstate where
  citation := "Eggemeyer v. Eggemeyer, 554 S.W.2d 137 (Tex. 1977)"
  opinion := 1484883
  court := .highest
  words := "Other evidence of legislative intent is derived from that part of section 3.63 which \
    declares a divorce decree shall order \"a division of the estate of the parties in a \
    manner that the court deems just and right.\" The only \"estate of the parties\" is \
    community property"
  holding := "The 'estate of the parties' divided on divorce is the community property only, so a court \
    may not divest a spouse of separate realty (Eggemeyer). Cameron v. Cameron (1982) holds \
    that separate property, personalty included, may not be divested either, and Pearson v. \
    Fillingim, 332 S.W.3d 361, 363 (Tex. 2011) (per curiam), says the phrase does not reach \
    separate property."
  changed := false
  currency := "Former § 3.63 used the same 'estate of the parties' and 'just and right' words that § \
    7.001 has carried since 1997 without amendment. Property acquired while domiciled \
    elsewhere that would have been community had it been acquired here is divided under § \
    7.002."

def differentMeaningElsewhere : OpenQuestion where
  sections := [(.FA, "101.007"), (.FA, "1.001"), (.FA, "71.001"), (.GV, "311.026")]
  question := "In Title 1 or Title 4, a provision outside Subchapter A of Chapter 1 or Chapter 71 \
    gives a Chapter 101 term a different meaning. §§ 1.001(b) and 71.001(c) except only what that \
    subchapter or chapter provides. Does the Chapter 101 definition still apply there?"
  assumed := "Yes, by the words of the two sections (`definitionReaches`)."

theorem differentMeaningElsewhere_settled : Settled differentMeaningElsewhere := sorry

def childAloneWantsAppeal : OpenQuestion where
  sections := [(.FA, "56.01")]
  question := "§ 56.01(f) acts 'If the child and his parent, guardian, or guardian ad litem \
    express a desire to appeal'. Must the attorney file a notice when only the child wants to?"
  assumed := "No: (f) asks for both (`attorneyMustFileNotice`)."

theorem childAloneWantsAppeal_settled : Settled childAloneWantsAppeal := sorry

def listedOrdersOnly : OpenQuestion where
  sections := [(.FA, "56.01")]
  question := "Is the list in § 56.01(c) of orders from which 'An appeal may be taken' exclusive, \
    although (a) speaks of 'an appeal from an order of a juvenile court'?"
  assumed := "Yes: no appeal under this section from an order (c) does not list (`mayAppeal`)."

theorem listedOrdersOnly_settled : Settled listedOrdersOnly := sorry

def tenthDayRollsOver : OpenQuestion where
  sections := [(.FA, "56.01"), (.GV, "311.014")]
  question := "When the 10th day after an escape (§ 56.01(k)) is a Saturday, Sunday or legal \
    holiday, does a return on the next other day count?"
  assumed := "Yes: § 311.014(b) extends 'any period' ending on such a day (`returnDeadline`)."

def tenthDayRollsOver_statute : StatuteAnswer tenthDayRollsOver where
  citation := "Tex. Gov't Code § 311.014(b); Tex. Fam. Code §§ 51.17(a), 56.01(k)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. The time to return is a period whose last day is the 10th, and Gov't Code § \
    311.014(b) extends 'any period' ending on a Saturday, Sunday or legal holiday to the next \
    day that is none of those. Tex. R. Civ. P. 4, which applies to Title 3 through Fam. Code § \
    51.17(a) and covers periods set by statute, is to the same effect."
  changed := false

def dismissalWhileReturnStillOpen : OpenQuestion where
  sections := [(.FA, "56.01")]
  question := "May the appellate court dismiss under § 56.01(k) before the 10th day after the \
    escape has passed, on an affidavit that the appellant has not yet returned?"
  assumed := "No: not until the last day for returning has passed (`mustDismiss`)."

def dismissalWhileReturnStillOpen_statute : StatuteAnswer dismissalWhileReturnStillOpen where
  citation := "Tex. Fam. Code § 56.01(k)"
  code := .FA
  sect := "56.01"
  words := "supported by affidavit showing that the appellant has escaped from custody pending the \
    appeal and, to the affiant's knowledge, has not voluntarily returned to the state's \
    custody on or before the 10th day after the date of the escape."
  holding := "No. Dismissal requires an affidavit showing no voluntary return on or before the 10th day, \
    which cannot be shown while the time to return is still running. The sentence on \
    reinstatement still has work to do: the first affidavit speaks only to the affiant's \
    knowledge, and a timely return it did not know of may be shown later."
  changed := false

def renderingCourtSuspendsTermination : OpenQuestion where
  sections := [(.FA, "109.002"), (.FA, "109.001")]
  question := "§ 109.002(c) bars the appellate court from suspending a termination order in a \
    government suit; may the court that rendered it order the suspension?"
  assumed := "No: § 109.001(d) forbids a temporary order to suspend it \
    (`suspendedByRenderingCourt`)."

theorem renderingCourtSuspendsTermination_settled :
    Settled renderingCourtSuspendsTermination := sorry

def agreementSilentOnBinding : OpenQuestion where
  sections := [(.FA, "153.0071")]
  question := "§ 153.0071(a) says the arbitration agreement 'must state whether the arbitration \
    is binding or non-binding'. May the court refer on a written agreement that states neither?"
  assumed := "No (`mayReferToArbitration`)."

theorem agreementSilentOnBinding_settled : Settled agreementSilentOnBinding := sorry

def evenBalanceOnObjection : OpenQuestion where
  sections := [(.FA, "153.0071")]
  question := "On an objection to mediation, is evidence in even balance a finding that 'a \
    preponderance of the evidence does not support the objection' (§ 153.0071(f)), or must the \
    preponderance be against it?"
  assumed := "An even balance permits referral (`objectionOvercome`)."

theorem evenBalanceOnObjection_settled : Settled evenBalanceOnObjection := sorry

def objectionAfterReferral : OpenQuestion where
  sections := [(.FA, "153.0071")]
  question := "A suit has been referred to mediation and a party then files an objection before \
    the final mediation order. § 153.0071(f) says the suit 'may not be referred' after an \
    objection and that measures are ordered 'If the suit is referred'. Are the measures owed, \
    and does the earlier referral stand?"
  assumed := "The measures are owed (`measuresRequired`); whether the referral stands is not \
    computed."

theorem objectionAfterReferral_settled : Settled objectionAfterReferral := sorry

def bestInterestAlone : OpenQuestion where
  sections := [(.FA, "153.0071"), (.FA, "153.002")]
  question := "§ 153.0071(e) entitles a party to judgment on a qualifying mediated settlement \
    agreement and (e-1) says when a court 'may decline'. May it decline on a finding that the \
    agreement is not in the child's best interest, without either ground in (e-1)(1)?"
  assumed := "No: (e-1) asks for a ground in (1) and the finding in (2) (`mayDecline`)."

def bestInterestAlone_ruling : Ruling bestInterestAlone where
  citation := "In re Lee, 411 S.W.3d 445, 453 (Tex. 2013) (orig. proceeding)"
  opinion := 5114155
  court := .highest
  words := "By its plain language, section 153.0071 authorizes a court to refuse to enter \
    judgment on a statutorily compliant MSA on best interest grounds only when the court also \
    finds the family violence elements are met."
  holding := "A court may not refuse judgment on a mediated settlement agreement that meets (d) \
    on a best-interest inquiry alone. This is Part III, the opinion of the Court; the plurality \
    parts on a court's other protective powers are not relied on."
  changed := false
  currency := "Lee read (e-1) when family violence was its only ground. S.B. 495 (Acts 2017, \
    85th Leg.), § 2, added the ground in (e-1)(1)(B); both grounds still require the finding in \
    (e-1)(2), and (b), (d) and (e) read as Lee quoted them."

end CaseLaw

end TxLaw.Rules.FA.AppealsAgreementsAndDivision
