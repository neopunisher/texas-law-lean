import TxLaw.Rules.Core

/-!
# Family Code §§ 6.502, 102.005, 104.006, 154.001, 263.402

Temporary orders in a divorce, standing for an adoption suit, a child's hearsay
statement about abuse, ordering child support, and the bar on extending the
deadlines of a state termination suit. Written from the official text as
downloaded (current through the 89th Legislature, 2025).

**Modelled.**
* § 6.502(a), (a)(1)–(9), (a-1), (b), (c), with the (a)(4) text for suits filed
  before 1 September 2025 (H.B. 2524, §§ 1, 56). (a-1) is applied to
  postponements ordered from 1 September 2023 (H.B. 2671, §§ 3, 4).
* § 102.005(1)–(3) for suits filed on or after 1 September 2025 (H.B. 2350,
  §§ 5, 7), and the text with "two months" and "substantial past contact" for
  suits filed from 1 September 2007 to 31 August 2025 (S.B. 758, § 3). The bar
  of § 102.006(a)–(b), which reaches any original suit.
* § 104.006 and its two alternatives.
* § 154.001(a)(1)–(4), (a-1), (b), (b-1), (c), with the attendance condition of
  § 154.002(a) for support past 18, the end-of-month provision of § 154.002(c),
  and the disability findings of § 154.302(a). Each (a-1) category is gated by
  the transition clause of the act that added it (S.B. 6 of 2005, § 1.08(b);
  H.B. 1228 of 2013, § 5; S.B. 77 of 2017, § 3).
  H.B. 116 of 2025 only renumbered the § 161.001(b) grounds (a-1) points to.
* § 263.402, and the former waiver rule of § 263.402(b) for suits filed from
  15 June 2007 to 31 August 2017 (H.B. 1481, § 6; H.B. 7 of 2017, §§ 28, 73(c)).

**Not modelled.**
* What is "necessary and equitable", "reasonable and necessary", "actual
  possession and control", "placement for adoption", "stepparent", "sufficient
  indications of the statement's reliability", and "financially able": findings.
* The temporary restraining order of § 6.501 (its (b) limits restraining orders,
  not the orders of § 6.502), and receivership and bond beyond § 6.502(b)–(c).
* Other routes to standing (§§ 102.003, 102.004:
  `TxLaw.Rules.FA.ConservatorshipAndStanding`), the § 102.006(c) exception,
  which is for managing-conservatorship suits, and who may be adopted (§ 162.001).
* Other grounds on which a child's statement may come in, and the criminal
  outcry rule (Code Crim. Proc. art. 38.072: `TxLaw.Rules.CR.AbuseCaseEvidence`).
* When a support order ends on its own (§ 154.006), the guidelines and amounts,
  and the former wording of § 154.001 (a)–(c).
* A child who has graduated but who, at some time between 18 and graduation,
  did not meet § 154.002(a): `s154001_a1` assumes it was met throughout.
* The texts of § 102.005 for suits filed before 1 September 2007, of
  § 263.402(b) for suits filed before 15 June 2007, and any transition clause of
  the 1997 act that added § 104.006 (not read).

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.TemporaryOrdersStandingAndDismissalDeadlines

open TxLaw.Rules

/-- Effective date of S.B. 6 (2005): § 154.001(a-1) is added. -/
def sb6 : Day := date 2005 9 1
/-- Effective date of H.B. 1481 (2007), for § 263.402(b). -/
def hb1481 : Day := date 2007 6 15
/-- Effective date of S.B. 758 (2007), for § 102.005. -/
def sb758 : Day := date 2007 9 1
/-- Effective date of H.B. 1228 (2013), for § 154.001(a-1). -/
def hb1228 : Day := date 2013 9 1
/-- 1 September 2017: S.B. 77 (§ 154.001(a-1)), H.B. 2703 (§ 6.502(c)) and H.B.
7 and S.B. 11 (§ 263.402). -/
def sep2017 : Day := date 2017 9 1
/-- Effective date of H.B. 1227 (2021), for § 154.001(b-1). -/
def hb1227 : Day := date 2021 9 1
/-- Effective date of H.B. 2671 (2023), for § 6.502(a-1). -/
def hb2671 : Day := date 2023 9 1
/-- 1 September 2025: H.B. 2524 (§ 6.502(a)(4)) and H.B. 2350 (§ 102.005). -/
def sep2025 : Day := date 2025 9 1

/-- The day `k` days after `d`, moved past a Saturday, Sunday or legal holiday
(Gov't Code § 311.014(a)–(b)). -/
def lastDayAfter (holiday : Holidays) (d : Day) (k : Nat) : Day :=
  (d.plus k).rollPast (fun x => isWeekend x || holiday x)

/-! ## § 6.502: temporary injunction and other temporary orders -/

/-- "on the motion of a party or on the court's own motion". -/
inductive Movant where
  | party | courtsOwnMotion
  deriving DecidableEq, Repr

structure TemporaryRequest where
  /-- "While a suit for dissolution of a marriage is pending". -/
  suitPending : Bool
  movant : Movant
  noticeGiven : Bool
  hearingHeld : Bool
  /-- "an appropriate order ... for the preservation of the property and
  protection of the parties as deemed necessary and equitable". -/
  deemedAppropriate : Bool
  deriving DecidableEq, Repr

/-- § 6.502(a): may the court render the temporary order? The list (1)–(9) is
introduced by "including" and does not close it, so the answer does not ask
which of them the order is.

A choice: "after notice and hearing" governs a party's motion as well as the
court's own. See `CaseLaw.noticeAndHearingOnPartyMotion`. -/
def s6502_a (r : TemporaryRequest) : Bool :=
  r.suitPending && r.noticeGiven && r.hearingHeld && r.deemedAppropriate

/-- (a)(1): "requiring a sworn inventory and appraisement of the real and
personal property owned or claimed by the parties and specifying the form,
manner, and substance of the inventory and appraisal and list of debts and
liabilities". -/
def s6502_a1 (sworn ofRealAndPersonalProperty specifiesFormMannerSubstance : Bool) : Bool :=
  sworn && ofRealAndPersonalProperty && specifiesFormMannerSubstance

/-- Whom support is paid for. -/
inductive Payee where
  | spouse | child | other
  deriving DecidableEq, Repr

/-- (a)(2): "requiring payments to be made for the support of either spouse".
Support of a child is not within it. -/
def s6502_a2 (payee : Payee) : Bool := payee == .spouse

/-- (a)(3): "requiring the production of books, papers, documents, and tangible
things by a party". -/
def s6502_a3 (producedByParty : Bool) : Bool := producedByParty

/-- The things (a)(4) names. -/
inductive FeeItem where
  | attorneysFees | courtCosts | expenses
  deriving DecidableEq, Repr

structure Fee where
  item : FeeItem
  reasonable : Bool
  necessary : Bool
  deriving DecidableEq, Repr

/-- (a)(4): "ordering payment of reasonable and necessary attorney's fees, court
costs, and expenses". For a suit filed before 1 September 2025 it read "ordering
payment of reasonable attorney's fees and expenses": no "necessary", and court
costs not named (the list is still not closed).

A choice: "reasonable and necessary" (formerly "reasonable") governs every item
in the series. See `CaseLaw.reasonableGovernsSeries`. -/
def s6502_a4 (suitFiled : Day) (f : Fee) : Bool :=
  if sep2025 ≤ suitFiled then f.reasonable && f.necessary
  else f.item != .courtCosts && f.reasonable

/-- (a)(5): "appointing a receiver for the preservation and protection of the
property of the parties". -/
def s6502_a5 (forPreservationAndProtection : Bool) : Bool := forPreservationAndProtection

/-- (a)(6): "awarding one spouse exclusive occupancy of the residence during the
pendency of the case". -/
def s6502_a6 (spousesAwarded : Nat) (onlyDuringPendency : Bool) : Bool :=
  spousesAwarded == 1 && onlyDuringPendency

/-- (a)(7): may a party under the order spend this? The order prohibits
"spending funds beyond an amount the court determines to be for reasonable and
necessary living expenses". -/
def s6502_a7 (determined spent : Cents) : Bool := decide (spent ≤ determined)

/-- (a)(8): "awarding one spouse exclusive control of a party's usual business or
occupation". -/
def s6502_a8 (spousesAwarded : Nat) : Bool := spousesAwarded == 1

/-- (a)(9): "prohibiting an act described by Section 6.501(a)". -/
def s6502_a9 (describedBy6501a : Bool) : Bool := describedBy6501a

structure MediationReferral where
  /-- "the court on its own motion refers to mediation a suit". -/
  onCourtsOwnMotion : Bool
  /-- "in which a motion for a temporary order described by that subsection is
  pending". -/
  motionPending : Bool
  /-- "the date set for the hearing". -/
  hearingSetFor : Day
  /-- The day the court ordered the postponement. -/
  postponementOrdered : Day
  deriving DecidableEq, Repr

/-- "the 30th day after the date set for the hearing". -/
def s6502_aDash1_latest (holiday : Holidays) (set : Day) : Day := lastDayAfter holiday set 30

/-- § 6.502(a-1): may the initial hearing be postponed to `to_`? "the court may
not postpone the initial hearing on the pending motion to a date that is later
than the 30th day after the date set for the hearing". Added by H.B. 2671
(2023), effective 1 September 2023, for suits pending on or filed after that day:
a postponement ordered before then is not limited, whatever day it moved the
hearing to. -/
def s6502_aDash1 (holiday : Holidays) (m : MediationReferral) (to_ : Day) : Bool :=
  !(m.onCourtsOwnMotion && m.motionPending) || decide (m.postponementOrdered < hb2671) ||
    decide (to_ ≤ s6502_aDash1_latest holiday m.hearingSetFor)

/-- § 6.502(b): "Not later than the 30th day after the date a receiver is
appointed under Subsection (a)(5), the receiver shall give notice of the
appointment to each lienholder of any property under the receiver's control."
`notices` has one entry for each such lienholder: the day notice was given. -/
def s6502_b (holiday : Holidays) (appointed : Day) (notices : List (Option Day)) : Bool :=
  notices.all fun n => n.any fun d => decide (d ≤ lastDayAfter holiday appointed 30)

structure ReceiverFindings where
  /-- The day "written findings of fact and conclusions of law" issued, if any. -/
  issued : Option Day
  written : Bool
  findingsOfFact : Bool
  conclusionsOfLaw : Bool
  /-- "the court dispenses with the issuance of a bond between the spouses as
  provided by Section 6.503(b)". -/
  bondDispensed : Bool
  /-- "an explanation of the reasons the court dispensed with the issuance of a
  bond". -/
  bondExplained : Bool
  deriving DecidableEq, Repr

/-- § 6.502(c): "Not later than the seventh day after the date a receiver is
appointed under Subsection (a)(5), the court shall issue written findings of
fact and conclusions of law in support of the receiver's appointment", with the
bond explanation where a bond was dispensed with. Added by H.B. 2703, effective
1 September 2017: no duty is computed for an earlier appointment. -/
def s6502_c (holiday : Holidays) (appointed : Day) (f : ReceiverFindings) : Bool :=
  decide (appointed < sep2017) ||
    (f.issued.any (fun d => decide (d ≤ lastDayAfter holiday appointed 7)) && f.written &&
      f.findingsOfFact && f.conclusionsOfLaw && (!f.bondDispensed || f.bondExplained))

/-! ## § 102.005: standing to request termination and adoption -/

/-- What the original suit asks for. -/
inductive SuitSought where
  /-- "requesting only an adoption". -/
  | adoptionOnly
  /-- "or for termination of the parent-child relationship joined with a petition
  for adoption". -/
  | terminationJoinedWithAdoption
  | terminationWithoutAdoption
  | other
  deriving DecidableEq, Repr

/-- The suits § 102.005 opens to these petitioners. -/
def s102005_reaches : SuitSought → Bool
  | .adoptionOnly | .terminationJoinedWithAdoption => true
  | _ => false

/-- The petitioner's tie to a sibling of the child. -/
inductive SiblingTie where
  | none
  /-- "has adopted ... a sibling of the child". -/
  | adopted
  /-- "is the foster parent of and has petitioned to adopt, a sibling". -/
  | fosterParent (petitionedToAdopt : Bool)
  deriving DecidableEq, Repr

/-- A stretch of "actual possession and control of the child", first and last
day included. -/
structure Possession where
  first : Day
  last : Day
  /-- "as the result of a placement for adoption". -/
  byPlacementForAdoption : Bool
  deriving DecidableEq, Repr

structure Petitioner where
  stepparent : Bool := false
  /-- Age in completed years at filing. -/
  age : Nat
  /-- Married, or disabilities of minority removed (§ 101.003(a)). -/
  minorityRemoved : Bool := false
  possession : List Possession := []
  sibling : SiblingTie := .none
  /-- Former (5): "the court determines to have had substantial past contact with
  the child sufficient to warrant standing". -/
  substantialPastContact : Bool := false
  deriving DecidableEq, Repr

/-- "an adult": not a "child or minor" under § 101.003(a). -/
def isAdult (p : Petitioner) : Bool := 18 ≤ p.age || p.minorityRemoved

/-- § 102.005(1): "a stepparent of the child". No age is asked.

A choice: a present stepparent, not a former one. See
`CaseLaw.formerStepparent`. -/
def s102005_1 (p : Petitioner) : Bool := p.stepparent

/-- § 102.005(2): "an adult who, as the result of a placement for adoption, has
had actual possession and control of the child at any time during the 30-day
period preceding the filing of the petition". The period is the 30 days before
the filing day: possession beginning that day does not count, possession that
last existed on the 30th day before does. -/
def s102005_2 (filed : Day) (p : Petitioner) : Bool :=
  isAdult p && p.possession.any fun s =>
    s.byPlacementForAdoption && decide (s.first < filed) && decide (filed.minus 30 ≤ s.last)

/-- "has adopted, or is the foster parent of and has petitioned to adopt, a
sibling of the child". -/
def siblingQualifies : SiblingTie → Bool
  | .none => false
  | .adopted => true
  | .fosterParent petitioned => petitioned

/-- § 102.005(3): "an adult who" has that tie to a sibling. -/
def s102005_3 (p : Petitioner) : Bool := isAdult p && siblingQualifies p.sibling

/-- Former § 102.005(3): "an adult who has had actual possession and control of
the child for not less than two months during the three-month period preceding
the filing of the petition". No placement is asked.

A choice: one unbroken stretch of two calendar months inside the three months
before filing. See `CaseLaw.twoMonthsUnbroken`. -/
def s102005_former3 (filed : Day) (p : Petitioner) : Bool :=
  let opens := ((Date.ofDay filed).minusMonths 3).toDay
  isAdult p && p.possession.any fun s =>
    decide (plusMonths (s.first.later opens) 2 ≤ (s.last.plus 1).earlier filed)

/-- § 102.005 as in force for a suit filed on `filed`. `none`: filed before
1 September 2007, a text not modelled. Former (4) is today's (3); former (5)
reached "another adult" with substantial past contact. -/
def s102005 (filed : Day) (suit : SuitSought) (p : Petitioner) : Option Bool :=
  if filed < sb758 then Option.none
  else some (s102005_reaches suit &&
    (s102005_1 p || s102005_2 filed p || s102005_3 p ||
      (decide (filed < sep2025) &&
        (s102005_former3 filed p || (isAdult p && p.substantialPastContact)))))

/-- The facts § 102.006(a)–(b) asks about the person filing. -/
structure Filer where
  /-- (a)(1): "a former parent whose parent-child relationship with the child has
  been terminated by court order". -/
  formerParent : Bool := false
  /-- (a)(2): "the father of the child". -/
  father : Bool := false
  /-- (a)(3): "a family member or relative by blood, adoption, or marriage" of
  such a former parent or of the father. -/
  relativeOfFormerParentOrFather : Bool := false
  /-- (b)(1): "a continuing right to possession of or access to the child under
  an existing court order". -/
  continuingRightUnderOrder : Bool := false
  /-- (b)(2): "the consent of the child's managing conservator, guardian, or
  legal custodian to bring the suit". -/
  custodianConsents : Bool := false
  deriving DecidableEq, Repr

/-- § 102.006(a)–(b): is an original suit barred? -/
def s102006_bars (everyLivingParentTerminated : Bool) (f : Filer) : Bool :=
  everyLivingParentTerminated && !(f.continuingRightUnderOrder || f.custodianConsents) &&
    (f.formerParent || f.father || f.relativeOfFormerParentOrFather)

/-- Standing under § 102.005, subject to § 102.006.

A choice: the limitation prevails over the grant, for a stepparent related by
marriage to a former parent too. See `CaseLaw.limitationReachesStepparent`. -/
def mayFileUnder102005 (filed : Day) (suit : SuitSought) (p : Petitioner)
    (everyLivingParentTerminated : Bool) (f : Filer) : Option Bool :=
  (s102005 filed suit p).map fun grants => grants && !s102006_bars everyLivingParentTerminated f

/-! ## § 104.006: hearsay statement of a child abuse victim -/

/-- Whether the child can be heard at the proceeding. -/
inductive ChildAvailability where
  /-- "the child testifies". -/
  | testifies
  /-- "or is available to testify at the proceeding in court or in any other
  manner provided for by law". -/
  | availableToTestify
  | unavailable
  deriving DecidableEq, Repr

structure ChildStatement where
  /-- "In a suit affecting the parent-child relationship". -/
  inSapcr : Bool
  /-- The child's age in completed years when the statement was made. -/
  ageWhenMade : Nat
  /-- "describes alleged abuse against the child". -/
  describesAbuseOfThatChild : Bool
  /-- "a hearing conducted outside the presence of the jury". -/
  hearingOutsideJury : Bool
  /-- The court finds "the time, content, and circumstances of the statement
  provide sufficient indications of the statement's reliability". -/
  foundReliable : Bool
  availability : ChildAvailability
  /-- (2): "the use of the statement in lieu of the child's testimony is
  necessary to protect the welfare of the child". -/
  necessaryForWelfare : Bool
  deriving DecidableEq, Repr

/-- § 104.006(1). -/
def s104006_1 (s : ChildStatement) : Bool :=
  s.availability == .testifies || s.availability == .availableToTestify

/-- § 104.006(2). -/
def s104006_2 (s : ChildStatement) : Bool := s.necessaryForWelfare

/-- § 104.006: is the statement admissible under this section, "without regard to
whether the statement is otherwise inadmissible as hearsay"? `false` says only
that this section does not admit it.

Choices: "12 years of age or younger" is the age when the statement was made
(`CaseLaw.ageWhenStatementMade`), and the hearing and finding are needed in a
bench trial too (`CaseLaw.hearingInBenchTrial`). -/
def s104006 (s : ChildStatement) : Bool :=
  s.inSapcr && decide (s.ageWhenMade ≤ 12) && s.describesAbuseOfThatChild &&
    s.hearingOutsideJury && s.foundReliable && (s104006_1 s || s104006_2 s)

/-! ## § 154.001: support of child -/

/-- How a child is enrolled, § 154.002(a)(1). -/
inductive Enrolment where
  /-- (A): Education Code ch. 25, accredited secondary school, diploma program. -/
  | accreditedSecondary
  /-- (B): Education Code § 130.008, joint high school and junior college credit. -/
  | jointCredit
  /-- (C): "on a full-time basis in a private secondary school". -/
  | privateSecondaryFullTime
  | notSoEnrolled
  deriving DecidableEq, Repr

/-- § 154.002(a): enrolled and complying. (2)(B), the private school's own
attendance rules, serves only a child in a private secondary school. -/
def s154002_a (e : Enrolment) (meetsEducationCode meetsPrivateSchool : Bool) : Bool :=
  e != .notSoEnrolled &&
    (meetsEducationCode || (e == .privateSecondaryFullTime && meetsPrivateSchool))

structure Child where
  born : Day
  graduated : Option Day := none
  /-- § 154.002(a) is met now (`s154002_a`). Read only for a child who has not
  graduated. -/
  enrolledAndComplying : Bool := false
  married : Option Day := none
  disabilitiesRemovedByCourt : Option Day := none
  otherEmancipation : Option Day := none
  died : Option Day := none
  adopted : Option Day := none
  deriving DecidableEq, Repr

def eighteenth (c : Child) : Day := plusYears c.born 18

/-- The earliest of the days that have come about; `none` if none has. -/
def earliestOf (l : List (Option Day)) : Option Day :=
  l.foldl (init := none) fun acc x =>
    match acc, x with
    | some a, some b => some (a.earlier b)
    | none, b => b
    | a, none => a

/-- § 154.001(a)(1): "until the child is 18 years of age or until graduation from
high school, whichever occurs later". A child who has not graduated and meets
§ 154.002(a) has no end day yet (`none`); one who has not graduated and does not
meet it can be ordered supported only to 18. For a child who has graduated, the
day assumes that § 154.002(a) was met from the 18th birthday to graduation;
`enrolledAndComplying` is not read. The day is the one without the provision of
§ 154.002(c) (`s154002_c`). -/
def s154001_a1 (c : Child) : Option Day :=
  match c.graduated with
  | some g => some ((eighteenth c).later g)
  | none => if c.enrolledAndComplying then none else some (eighteenth c)

/-- The last day of the month `d` falls in. -/
def endOfMonth (d : Day) : Day :=
  let x := Date.ofDay d
  date x.year x.month (daysInMonth x.year x.month)

/-- § 154.002(c): "The order for periodic support may provide that payments
continue through the end of the month in which the child graduates." The last day
paid, under (a)(1), by an order that so provides; never earlier than the (a)(1)
day. With no graduation it is the (a)(1) answer.

A choice: it does not carry the payments of a child who graduates before 18 past
the 18th birthday, even when the two fall in one month, because § 154.002(a)
allows support past that birthday "only if" the child is enrolled and complying.
See `CaseLaw.monthEndBeforeEighteen`. -/
def s154002_c (c : Child) : Option Day :=
  (s154001_a1 c).map fun e => c.graduated.elim e fun g =>
    if eighteenth c ≤ g then e.later (endOfMonth g) else e

/-- § 154.001(a)(2): "until the child is emancipated through marriage, through
removal of the disabilities of minority by court order, or by other operation of
law". -/
def s154001_a2 (c : Child) : Option Day :=
  earliestOf [c.married, c.disabilitiesRemovedByCourt, c.otherEmancipation]

/-- § 154.001(a)(3): "until the death of the child". -/
def s154001_a3 (c : Child) : Option Day := c.died

/-- The findings of § 154.302(a). -/
structure Disability where
  /-- "requires substantial care and personal supervision". -/
  needsSubstantialCare : Bool
  /-- "because of a mental or physical disability". -/
  mentalOrPhysical : Bool
  /-- "will not be capable of self-support". -/
  notSelfSupporting : Bool
  /-- The day by which the disability existed, if shown. -/
  existedOn : Option Day := none
  /-- The day by which its cause was known to exist, if shown. -/
  causeKnownOn : Option Day := none
  deriving DecidableEq, Repr

/-- "disabled as defined in this chapter". Chapter 154 has no definition by that
name.

A choice: the findings of § 154.302(a), "on or before the 18th birthday of the
child". See `CaseLaw.disabledAsDefined`. -/
def isDisabled (c : Child) (d : Disability) : Bool :=
  d.needsSubstantialCare && d.mentalOrPhysical && d.notSelfSupporting &&
    [d.existedOn, d.causeKnownOn].any (·.any fun x => decide (x ≤ eighteenth c))

/-- § 154.001(a)(4): "if the child is disabled as defined in this chapter, for an
indefinite period". -/
def s154001_a4 (c : Child) (d : Disability) : Bool := isDisabled c d

/-- The Penal Code sections (a-1) names, and any other. -/
inductive PenalSection where
  | s21_02 | s22_011 | s22_021 | s25_02 | other
  deriving DecidableEq, Repr

def s154001_aDash1_listed : PenalSection → Bool
  | .other => false
  | _ => true

structure TerminatedParent where
  financiallyAble : Bool
  /-- The day parental rights were terminated; `none` if they were not. -/
  terminatedOn : Option Day
  /-- "a child in substitute care". -/
  childInSubstituteCare : Bool := false
  /-- "for whom the department has been appointed managing conservator". -/
  departmentIsManagingConservator : Bool := false
  /-- "a reason described by Section 161.001(b)(1)(S)(iv) or (b)(1)(T)". -/
  sexualAssaultOfOtherParentGround : Bool := false
  /-- "conceived as a direct result of conduct that constitutes an offense
  under" the section named. -/
  conceivedFrom : Option PenalSection := none
  suitFiled : Day
  /-- The day of the support order. -/
  orderDay : Day
  deriving DecidableEq, Repr

/-- § 154.001(a-1): may the court order this person, whose rights are terminated,
to support the child? Each of the three descriptions of the child suffices.

The dates, each description under the clause of the act that added it:
substitute care, a termination on or after 1 September 2005 (S.B. 6, § 1.08(b));
conception, a suit pending on or filed after 1 September 2013 (H.B. 1228, § 5;
here, an order on or after that day); the § 161.001 grounds, a suit filed on or
after 1 September 2017 (S.B. 77, § 3).

A choice: the termination-date limit of S.B. 6 stays with the substitute-care
description, the only one S.B. 6 added, so the other two reach a parent whose
rights were terminated before 1 September 2005. See
`CaseLaw.terminationBeforeSB6`. -/
def s154001_aDash1 (p : TerminatedParent) : Bool :=
  p.financiallyAble && p.terminatedOn.any fun t =>
    (p.childInSubstituteCare && p.departmentIsManagingConservator && decide (sb6 ≤ t)) ||
      (p.sexualAssaultOfOtherParentGround && decide (sep2017 ≤ p.suitFiled)) ||
      (p.conceivedFrom.any s154001_aDash1_listed && decide (hb1228 ≤ p.orderDay))

/-- § 154.001(a-1)(1)(A)–(D): "until the earliest of" adoption, 18 or graduation
(the later), removal of disabilities by court order, marriage or other operation
of law, and death. § 154.002(a), which limits any order past 18, is applied
through (B) as in (a)(1). -/
def s154001_aDash1_1 (c : Child) : Option Day :=
  earliestOf [c.adopted, s154001_a1 c, s154001_a2 c, s154001_a3 c]

/-- § 154.001(a-1)(2): "if the child is disabled as defined in this chapter, for
an indefinite period". -/
def s154001_aDash1_2 (c : Child) (d : Disability) : Bool := isDisabled c d

/-- Whom the department has been named. -/
inductive DepartmentRole where
  | temporaryManagingConservator | permanentManagingConservator | neither
  deriving DecidableEq, Repr

/-- What § 154.001(b) says about ordering a parent to pay. -/
inductive Power where
  | mayOrder | shallOrder | notUnderThisSubsection
  deriving DecidableEq, Repr

/-- § 154.001(b): temporary managing conservator, "the court may order either or
both parents to make periodic payments"; permanent managing conservator "of a
child whose parents' rights have not been terminated, the court shall order each
parent that is financially able". One whose rights are terminated is not a
"parent" here (§ 101.024(a)), and is (a-1)'s subject.

A choice: the mandatory sentence is read parent by parent, so one parent's
termination does not lift it from the other. See
`CaseLaw.oneParentTerminated`. -/
def s154001_b (role : DepartmentRole) (rightsTerminated financiallyAble : Bool) : Power :=
  if rightsTerminated then .notUnderThisSubsection
  else match role with
    | .temporaryManagingConservator => .mayOrder
    | .permanentManagingConservator =>
      if financiallyAble then .shallOrder else .notUnderThisSubsection
    | .neither => .notUnderThisSubsection

structure ModifiedSupportOrder where
  /-- "a proceeding described by Subsection (b)". -/
  inSubsectionBProceeding : Bool
  /-- "an order modifying an existing order for the support of the child". -/
  modifiesExistingOrder : Bool
  /-- "to require that the payments be made to" the department. -/
  paymentsToDepartment : Bool
  rendered : Day
  /-- The day the office of the attorney general was given notice. -/
  noticeGiven : Option Day
  deriving DecidableEq, Repr

/-- § 154.001(b-1): notice to the office of the attorney general "not later than
the 10th day after the date the order is rendered". Added by H.B. 1227 (2021):
no duty is computed for an order rendered before 1 September 2021. -/
def s154001_bDash1 (holiday : Holidays) (o : ModifiedSupportOrder) : Bool :=
  !(o.inSubsectionBProceeding && o.modifiesExistingOrder && o.paymentsToDepartment &&
      decide (hb1227 ≤ o.rendered)) ||
    o.noticeGiven.any fun d => decide (d ≤ lastDayAfter holiday o.rendered 10)

structure NonparentPayee where
  titleIVD : Bool
  aParentHasPhysicalPossession : Bool
  aParentHasConservatorship : Bool
  payeeIsNonparentOrAgency : Bool
  payeeHasPhysicalPossession : Bool
  deriving DecidableEq, Repr

/-- § 154.001(c): "In a Title IV-D case, if neither parent has physical
possession or conservatorship of the child", a nonparent or agency having
physical possession may be made to receive, hold or disburse support. -/
def s154001_c (n : NonparentPayee) : Bool :=
  n.titleIVD && !n.aParentHasPhysicalPossession && !n.aParentHasConservatorship &&
    n.payeeIsNonparentOrAgency && n.payeeHasPhysicalPossession

/-! ## § 263.402: limit on extension -/

/-- Dates that govern a suit under subchapter E. -/
inductive SubchapterDate where
  /-- § 263.401(a): the automatic dismissal date. -/
  | firstDismissal
  /-- § 263.401(b)(1): the new dismissal date. -/
  | extendedDismissal
  /-- § 263.401(b)(3): the trial setting. -/
  | trialSetting
  /-- § 263.401(b-1): the date after a new trial, mistrial or remand. -/
  | newTrialDismissal
  /-- § 263.403(b)(2), (c): the date under a monitored return. -/
  | monitoredReturnDismissal
  /-- § 263.4011(a): the 90th day for the final order. -/
  | finalOrderDay
  deriving DecidableEq, Repr

/-- "the deadlines set by the court under this subchapter".

A choice: the dates the court schedules, and the first dismissal date, which runs
from the court's temporary order and of which it must give notice; not the 90-day
period § 263.4011(a) fixes itself. See `CaseLaw.whichDeadlinesAreSetByTheCourt`. -/
def s263402_reaches : SubchapterDate → Bool
  | .finalOrderDay => false
  | _ => true

/-- § 263.402: "The parties to a suit under this chapter may not extend the
deadlines set by the court under this subchapter by agreement or otherwise." Is
the parties' move from `set` to `proposed` barred by this section? Only a later
date extends. The court's own extensions (§§ 263.401(b), (b-1), 263.403) are not
the parties'. -/
def s263402 (which : SubchapterDate) (set proposed : Day) : Bool :=
  s263402_reaches which && decide (set < proposed)

structure WaiverFacts where
  suitFiled : Day
  motionToDismiss : Option Day
  trialCommenced : Option Day
  /-- On the day trial began, the motion was made before it did. -/
  motionBeforeOpeningThatDay : Bool := false
  deriving DecidableEq, Repr

/-- Former § 263.402(b), second sentence: "A motion to dismiss under this
subsection is timely if the motion is made before the trial on the merits
commences." -/
def s263402_formerB_timely (w : WaiverFacts) : Bool :=
  w.motionToDismiss.any fun m =>
    w.trialCommenced.all fun t => decide (m < t) || (m == t && w.motionBeforeOpeningThatDay)

/-- Has a party waived "the right to object to the court's failure to dismiss the
suit" under § 263.402? For suits filed from 15 June 2007 to 31 August 2017, yes
once trial has commenced with no timely motion (former (b)). For suits filed
from 1 September 2017 the section has no waiver. `none`: filed before 15 June
2007, an earlier text not modelled.

A choice: the repeal reaches only suits filed from 1 September 2017, as H.B. 7
§ 73(c) says. See `CaseLaw.waiverRepealReach`. -/
def s263402_waived (w : WaiverFacts) : Option Bool :=
  if w.suitFiled < hb1481 then none
  else if w.suitFiled < sep2017 then
    some (w.trialCommenced.isSome && !s263402_formerB_timely w)
  else some false

/-! ## Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.FA, "6.501"), (.FA, "6.502"), (.FA, "6.503"), (.FA, "101.003"), (.FA, "101.024"),
   (.FA, "102.005"), (.FA, "102.006"), (.FA, "104.006"), (.FA, "154.001"), (.FA, "154.002"),
   (.FA, "154.006"), (.FA, "154.301"), (.FA, "154.302"), (.FA, "161.001"), (.FA, "162.001"),
   (.FA, "263.401"), (.FA, "263.4011"), (.FA, "263.402"), (.FA, "263.403"), (.GV, "311.014")]

#guard citesExist cites

/-! ## Worked examples -/

-- § 6.502(a)
#guard s6502_a ⟨true, .party, true, true, true⟩
#guard !s6502_a ⟨true, .party, false, false, true⟩
#guard !s6502_a ⟨false, .courtsOwnMotion, true, true, true⟩
#guard s6502_a1 true true true && !s6502_a1 false true true
#guard s6502_a2 .spouse && !s6502_a2 .child
#guard s6502_a3 true && !s6502_a3 false
-- (a)(4) on each side of 1 September 2025
#guard s6502_a4 (date 2025 9 1) ⟨.courtCosts, true, true⟩
#guard !s6502_a4 (date 2025 8 31) ⟨.courtCosts, true, true⟩
#guard s6502_a4 (date 2025 8 31) ⟨.attorneysFees, true, false⟩
#guard !s6502_a4 (date 2025 9 1) ⟨.attorneysFees, true, false⟩
#guard s6502_a5 true && !s6502_a5 false
#guard s6502_a6 1 true && !s6502_a6 2 true && !s6502_a6 1 false
#guard s6502_a7 3000_00 3000_00 && !s6502_a7 3000_00 3000_01
#guard s6502_a8 1 && !s6502_a8 0
#guard s6502_a9 true && !s6502_a9 false
-- (a-1): set for 2 March 2026; the 30th day, 1 April, is a Wednesday
#guard s6502_aDash1 noHolidays ⟨true, true, date 2026 3 2, date 2026 2 16⟩ (date 2026 4 1)
#guard !s6502_aDash1 noHolidays ⟨true, true, date 2026 3 2, date 2026 2 16⟩ (date 2026 4 2)
#guard s6502_aDash1 noHolidays ⟨false, true, date 2026 3 2, date 2026 2 16⟩ (date 2026 6 1)
-- set for 5 March 2026: the 30th day is Saturday 4 April, so Monday the 6th
#guard s6502_aDash1_latest noHolidays (date 2026 3 5) == date 2026 4 6
#guard s6502_aDash1 noHolidays ⟨true, true, date 2022 3 2, date 2022 2 16⟩ (date 2022 6 1)
-- ordered in July 2023 to a day in October: not limited; ordered 1 September, limited
#guard s6502_aDash1 noHolidays ⟨true, true, date 2023 6 1, date 2023 7 17⟩ (date 2023 10 2)
#guard !s6502_aDash1 noHolidays ⟨true, true, date 2023 6 1, date 2023 9 1⟩ (date 2023 10 2)
-- (b), (c): a receiver appointed 2 March 2026
#guard s6502_b noHolidays (date 2026 3 2) [some (date 2026 4 1)]
#guard !s6502_b noHolidays (date 2026 3 2) [some (date 2026 4 1), none]
#guard !s6502_b noHolidays (date 2026 3 2) [some (date 2026 4 2)]
#guard s6502_c noHolidays (date 2026 3 2) ⟨some (date 2026 3 9), true, true, true, false, false⟩
#guard !s6502_c noHolidays (date 2026 3 2) ⟨some (date 2026 3 10), true, true, true, false, false⟩
#guard !s6502_c noHolidays (date 2026 3 2) ⟨some (date 2026 3 9), true, true, true, true, false⟩
#guard s6502_c noHolidays (date 2017 8 31) ⟨none, false, false, false, false, false⟩

-- § 102.005: filed Monday 2 March 2026; the 30th day before is 31 January
#guard s102005 (date 2026 3 2) .adoptionOnly { stepparent := true, age := 17 } == some true
#guard s102005 (date 2026 3 2) .terminationWithoutAdoption { stepparent := true, age := 30 }
  == some false
#guard s102005_2 (date 2026 3 2)
  { age := 30, possession := [⟨date 2025 12 1, date 2026 1 31, true⟩] }
#guard !s102005_2 (date 2026 3 2)
  { age := 30, possession := [⟨date 2025 12 1, date 2026 1 30, true⟩] }
#guard !s102005_2 (date 2026 3 2)
  { age := 30, possession := [⟨date 2026 3 2, date 2026 3 2, true⟩] }
#guard !s102005_2 (date 2026 3 2)
  { age := 30, possession := [⟨date 2026 2 1, date 2026 3 1, false⟩] }
#guard s102005_3 { age := 30, sibling := .adopted }
#guard s102005_3 { age := 30, sibling := .fosterParent true }
#guard !s102005_3 { age := 30, sibling := .fosterParent false }
#guard !s102005_3 { age := 17, sibling := .adopted }
-- two months of care with no placement: standing before 1 September 2025 only
#guard s102005 (date 2025 8 29) .adoptionOnly
  { age := 30, possession := [⟨date 2025 6 1, date 2025 7 31, false⟩] } == some true
#guard s102005 (date 2025 9 2) .adoptionOnly
  { age := 30, possession := [⟨date 2025 6 2, date 2025 8 1, false⟩] } == some false
#guard !s102005_former3 (date 2025 8 29)
  { age := 30, possession := [⟨date 2025 6 1, date 2025 7 30, false⟩] }
#guard s102005 (date 2025 8 29) .adoptionOnly { age := 30, substantialPastContact := true }
  == some true
#guard s102005 (date 2025 9 1) .adoptionOnly { age := 30, substantialPastContact := true }
  == some false
#guard s102005 (date 2007 8 31) .adoptionOnly { stepparent := true, age := 30 } == none
-- § 102.006
#guard s102006_bars true { formerParent := true }
#guard !s102006_bars false { formerParent := true }
#guard !s102006_bars true { relativeOfFormerParentOrFather := true, custodianConsents := true }
#guard mayFileUnder102005 (date 2026 3 2) .adoptionOnly { age := 40, sibling := .adopted } true {}
  == some true

-- § 104.006
#guard s104006 ⟨true, 12, true, true, true, .testifies, false⟩
#guard !s104006 ⟨true, 13, true, true, true, .testifies, false⟩
#guard s104006 ⟨true, 5, true, true, true, .unavailable, true⟩
#guard !s104006 ⟨true, 5, true, true, true, .unavailable, false⟩
#guard s104006 ⟨true, 5, true, true, true, .availableToTestify, false⟩
#guard !s104006 ⟨true, 5, true, true, false, .testifies, true⟩
#guard !s104006 ⟨true, 5, true, false, true, .testifies, true⟩
#guard !s104006 ⟨true, 5, false, true, true, .testifies, true⟩

-- § 154.002(a)
#guard s154002_a .accreditedSecondary true false
#guard !s154002_a .accreditedSecondary false true
#guard s154002_a .privateSecondaryFullTime false true
#guard !s154002_a .notSoEnrolled true true
-- § 154.001(a): born 15 January 2009, 18 on 15 January 2027
#guard s154001_a1 { born := date 2009 1 15, graduated := some (date 2027 5 28) }
  == some (date 2027 5 28)
#guard s154001_a1 { born := date 2009 1 15, graduated := some (date 2026 5 29) }
  == some (date 2027 1 15)
#guard s154001_a1 { born := date 2009 1 15, enrolledAndComplying := true } == none
#guard s154001_a1 { born := date 2009 1 15 } == some (date 2027 1 15)
-- § 154.002(c)
#guard s154002_c { born := date 2009 1 15, graduated := some (date 2027 5 28) }
  == some (date 2027 5 31)
#guard s154002_c { born := date 2009 1 15, graduated := some (date 2026 5 29) }
  == some (date 2027 1 15)
-- graduated a week before 18: nothing past the birthday; on the birthday: month end
#guard s154002_c { born := date 2009 1 15, graduated := some (date 2027 1 8) }
  == some (date 2027 1 15)
#guard s154002_c { born := date 2009 1 15, graduated := some (date 2027 1 15) }
  == some (date 2027 1 31)
#guard s154002_c { born := date 2009 1 15, enrolledAndComplying := true } == none
#guard s154001_a2 { born := date 2009 1 15, married := some (date 2026 6 1) }
  == some (date 2026 6 1)
#guard s154001_a3 { born := date 2009 1 15 } == none
-- disability on the 18th birthday is in time, the day after is not
#guard s154001_a4 { born := date 2009 1 15 } ⟨true, true, true, some (date 2027 1 15), none⟩
#guard !s154001_a4 { born := date 2009 1 15 } ⟨true, true, true, some (date 2027 1 16), none⟩
#guard s154001_a4 { born := date 2009 1 15 }
  ⟨true, true, true, some (date 2028 1 1), some (date 2010 1 1)⟩
-- (a-1)
#guard s154001_aDash1
  { financiallyAble := true, terminatedOn := some (date 2026 1 5),
    childInSubstituteCare := true, departmentIsManagingConservator := true,
    suitFiled := date 2025 1 6, orderDay := date 2026 1 5 }
#guard !s154001_aDash1
  { financiallyAble := true, terminatedOn := some (date 2026 1 5),
    childInSubstituteCare := true, suitFiled := date 2025 1 6, orderDay := date 2026 1 5 }
#guard s154001_aDash1
  { financiallyAble := true, terminatedOn := some (date 2026 1 5), conceivedFrom := some .s22_011,
    suitFiled := date 2025 1 6, orderDay := date 2026 1 5 }
-- terminated before S.B. 6: the conception description reaches, substitute care does not
#guard s154001_aDash1
  { financiallyAble := true, terminatedOn := some (date 2004 1 5), conceivedFrom := some .s22_011,
    suitFiled := date 2025 1 6, orderDay := date 2026 1 5 }
#guard !s154001_aDash1
  { financiallyAble := true, terminatedOn := some (date 2004 1 5),
    childInSubstituteCare := true, departmentIsManagingConservator := true,
    suitFiled := date 2025 1 6, orderDay := date 2026 1 5 }
#guard !s154001_aDash1
  { financiallyAble := true, terminatedOn := some (date 2018 1 5),
    sexualAssaultOfOtherParentGround := true,
    suitFiled := date 2017 8 31, orderDay := date 2018 1 5 }
#guard s154001_aDash1_1
  { born := date 2009 1 15, adopted := some (date 2026 6 1), enrolledAndComplying := true }
  == some (date 2026 6 1)
#guard s154001_aDash1_1 { born := date 2009 1 15, enrolledAndComplying := true } == none
#guard s154001_aDash1_2 { born := date 2009 1 15 } ⟨true, true, true, some (date 2010 1 1), none⟩
-- (b), (b-1), (c)
#guard s154001_b .temporaryManagingConservator false true == .mayOrder
#guard s154001_b .permanentManagingConservator false true == .shallOrder
#guard s154001_b .permanentManagingConservator false false == .notUnderThisSubsection
#guard s154001_b .permanentManagingConservator true true == .notUnderThisSubsection
#guard s154001_bDash1 noHolidays ⟨true, true, true, date 2026 3 2, some (date 2026 3 12)⟩
#guard !s154001_bDash1 noHolidays ⟨true, true, true, date 2026 3 2, some (date 2026 3 13)⟩
#guard s154001_bDash1 noHolidays ⟨true, true, true, date 2021 8 31, none⟩
#guard s154001_c ⟨true, false, false, true, true⟩
#guard !s154001_c ⟨true, false, true, true, true⟩
#guard !s154001_c ⟨false, false, false, true, true⟩

-- § 263.402
#guard s263402 .extendedDismissal (date 2027 6 14) (date 2027 7 1)
#guard !s263402 .extendedDismissal (date 2027 6 14) (date 2027 6 1)
#guard !s263402 .finalOrderDay (date 2027 6 14) (date 2027 7 1)
#guard s263402_waived ⟨date 2016 1 4, none, some (date 2016 12 5), false⟩ == some true
#guard s263402_waived ⟨date 2016 1 4, some (date 2016 12 2), some (date 2016 12 5), false⟩
  == some false
#guard s263402_waived ⟨date 2016 1 4, some (date 2016 12 5), some (date 2016 12 5), false⟩
  == some true
#guard s263402_waived ⟨date 2016 1 4, none, none, false⟩ == some false
#guard s263402_waived ⟨date 2026 1 5, none, some (date 2026 12 7), false⟩ == some false
#guard s263402_waived ⟨date 2007 6 14, none, some (date 2008 1 7), false⟩ == none

/-! ## Statements and proofs -/

/-- **No temporary order under § 6.502 without notice and a hearing**, whoever
moves for it. -/
theorem s6502_needs_notice_and_hearing (r : TemporaryRequest)
    (h : r.noticeGiven = false ∨ r.hearingHeld = false) : s6502_a r = false := by
  rcases h with h | h <;> simp [s6502_a, h]

/-- **Only a suit for adoption, alone or with termination, is opened** by
§ 102.005, in either version. -/
theorem s102005_only_adoption (filed : Day) (suit : SuitSought) (p : Petitioner)
    (h : s102005_reaches suit = false) : s102005 filed suit p ≠ some true := by
  simp only [s102005, h, Bool.false_and]; split <;> simp

/-- **The 2025 amendment only took grounds away**: on the same facts, whoever has
standing now on a ground other than (2), whose window moves with the filing day,
had it under the former text. -/
theorem s102005_current_within_former (old new_ : Day) (suit : SuitSought) (p : Petitioner)
    (h1 : ¬ old < sb758) (h2 : old < sep2025) (h3 : ¬ new_ < sb758) (h4 : ¬ new_ < sep2025)
    (h2' : s102005_2 new_ p = false) (h : s102005 new_ suit p = some true) :
    s102005 old suit p = some true := by
  simp only [s102005, ite_eq_right h3, h2', h4, decide_false, Bool.false_and, Bool.or_false,
    Option.some.injEq, Bool.and_eq_true, Bool.or_eq_true] at h
  obtain ⟨hr, hc⟩ := h
  rcases hc with hc | hc <;> simp [s102005, ite_eq_right h1, h2, hr, hc]

/-- **§§ 102.005 and 102.006 can answer differently**: a stepparent married to a
parent whose rights were ended is named by § 102.005(1) and, as a relative by
marriage of that former parent, by § 102.006(a)(3). -/
theorem stepparent_granted_and_barred :
    s102005 (date 2026 3 2) .adoptionOnly { stepparent := true, age := 35 } = some true ∧
    s102006_bars true { relativeOfFormerParentOrFather := true } = true := by decide

/-- **Reliability is needed even when the child testifies.** -/
theorem s104006_needs_reliability (s : ChildStatement) (h : s.foundReliable = false) :
    s104006 s = false := by simp [s104006, h]

/-- **The statement of a child of 13 or more is not admitted** by this section. -/
theorem s104006_age_limit (s : ChildStatement) (h : 13 ≤ s.ageWhenMade) : s104006 s = false := by
  have : ¬ s.ageWhenMade ≤ 12 := by omega
  simp [s104006, this]

/-- **Support under (a)(1) never ends before 18.** -/
theorem s154001_a1_not_before_18 (c : Child) (d : Day) (h : s154001_a1 c = some d) :
    eighteenth c ≤ d := by
  simp only [s154001_a1] at h
  split at h
  · cases h; exact Day.le_later _ _
  · split at h
    · cases h
    · cases h; exact Nat.le_refl _

/-- **The manners (a) lists give different end days** for one child: married at
17, (a)(1) runs to graduation and (a)(2) stops at the marriage. The order says
which; § 154.006 says what ends it where the order is silent. -/
theorem s154001_a_limbs_differ :
    let c : Child :=
      { born := date 2009 1 15, graduated := some (date 2027 5 28), married := some (date 2026 6 1) }
    s154001_a1 c = some (date 2027 5 28) ∧ s154001_a2 c = some (date 2026 6 1) := by decide

/-- **The department as temporary conservator never makes an order mandatory.** -/
theorem s154001_b_temporary_not_mandatory (t a : Bool) :
    s154001_b .temporaryManagingConservator t a ≠ .shallOrder := by
  cases t <;> cases a <;> decide

/-- **Every date the court schedules is out of the parties' reach to extend.** -/
theorem s263402_parties_cannot_extend (w : SubchapterDate) (set proposed : Day)
    (hw : w ≠ .finalOrderDay) (h : set < proposed) : s263402 w set proposed = true := by
  cases w <;> simp_all [s263402, s263402_reaches]

/-- **No waiver under this section for a suit filed from 1 September 2017.** -/
theorem s263402_no_waiver_now (w : WaiverFacts) (h : sep2017 ≤ w.suitFiled) :
    s263402_waived w = some false := by
  have h1 : ¬ w.suitFiled < sep2017 := by
    simp only [Day.le_def, Day.lt_def] at *; omega
  have h2 : ¬ w.suitFiled < hb1481 := by
    have : hb1481.n ≤ sep2017.n := by decide
    simp only [Day.le_def, Day.lt_def] at *; omega
  simp [s263402_waived, h1, h2]

/-! ## What the text leaves open -/

namespace CaseLaw

/-- `s6502_a`. -/
def noticeAndHearingOnPartyMotion : OpenQuestion where
  sections := [(.FA, "6.502")]
  question := "§ 6.502(a) allows an order 'on the motion of a party or on the court's own motion \
    after notice and hearing'. Do notice and hearing govern a party's motion too?"
  assumed := "Yes: no order under § 6.502(a) issues without both; an order without notice is a \
    restraining order under § 6.501."

def noticeAndHearingOnPartyMotion_ruling : Ruling noticeAndHearingOnPartyMotion where
  citation := "In re Alsenz, 152 S.W.3d 617 (Tex. App.--Houston [1st Dist.] 2004, orig. proceeding)"
  opinion := 1504764
  court := .appeals
  words := "Section 6.502, however, specifically requires notice and a hearing ... Sue cannot convert \
    a turnover order into a temporary order without notice and a hearing under the Family Code"
  holding := "A party cannot obtain or sustain a temporary order under § 6.502 without notice and a \
    hearing. The court rejected the party's attempt to support the order under § 6.502 on that \
    ground and granted mandamus. It did not discuss the grammar of the lead-in sentence."
  changed := false
  currency := "§ 6.502 was amended in 2017, 2023 and 2025, but the lead-in 'on the motion of a party or \
    on the court's own motion after notice and hearing' that Alsenz quoted is unchanged."

/-- `s6502_a4`. -/
def reasonableGovernsSeries : OpenQuestion where
  sections := [(.FA, "6.502")]
  question := "§ 6.502(a)(4) names 'reasonable and necessary attorney's fees, court costs, and \
    expenses'. Must court costs and expenses also be shown reasonable and necessary?"
  assumed := "Yes: the two words govern the whole series."

theorem reasonableGovernsSeries_settled : Settled reasonableGovernsSeries := sorry

/-- `s102005_1`. -/
def formerStepparent : OpenQuestion where
  sections := [(.FA, "102.005")]
  question := "§ 102.005(1) names 'a stepparent of the child'. Is a former stepparent, whose \
    marriage to the child's parent has ended, still one?"
  assumed := "No: only a present stepparent; § 162.001(b) says 'former stepparent' where it \
    means one."

theorem formerStepparent_settled : Settled formerStepparent := sorry

/-- `s102005_former3`. -/
def twoMonthsUnbroken : OpenQuestion where
  sections := [(.FA, "102.005")]
  question := "Former § 102.005(3) asked for possession 'for not less than two months during the \
    three-month period'. May separate stretches be added together?"
  assumed := "No: one unbroken stretch of two calendar months inside the period."

theorem twoMonthsUnbroken_settled : Settled twoMonthsUnbroken := sorry

/-- `mayFileUnder102005`. -/
def limitationReachesStepparent : OpenQuestion where
  sections := [(.FA, "102.005"), (.FA, "102.006")]
  question := "When every living parent's rights are terminated, does § 102.006(a)(3) bar a \
    stepparent whom § 102.005(1) names, as a relative by marriage of a former parent?"
  assumed := "Yes, unless § 102.006(b) applies."

theorem limitationReachesStepparent_settled : Settled limitationReachesStepparent := sorry

/-- `s104006`: the age. -/
def ageWhenStatementMade : OpenQuestion where
  sections := [(.FA, "104.006")]
  question := "§ 104.006 admits 'a statement made by a child 12 years of age or younger'. Is the \
    age taken when the statement was made, or when it is offered?"
  assumed := "When it was made."

def ageWhenStatementMade_statute : StatuteAnswer ageWhenStatementMade where
  citation := "Tex. Fam. Code § 104.006"
  code := .FA
  sect := "104.006"
  words := "a statement made by a child 12 years of age or younger that describes alleged abuse \
    against the child"
  holding := "When it was made. The age phrase describes the child who made the statement; nothing ties \
    it to the date the statement is offered."
  changed := false

/-- `s104006`: the hearing. -/
def hearingInBenchTrial : OpenQuestion where
  sections := [(.FA, "104.006")]
  question := "The reliability finding is made 'in a hearing conducted outside the presence of \
    the jury'. Where there is no jury, must there still be a separate hearing?"
  assumed := "Yes: the hearing and the finding are conditions of admission in every suit."

theorem hearingInBenchTrial_settled : Settled hearingInBenchTrial := sorry

/-- `isDisabled`. -/
def disabledAsDefined : OpenQuestion where
  sections := [(.FA, "154.001"), (.FA, "154.302")]
  question := "§ 154.001(a)(4) and (a-1)(2) speak of a child 'disabled as defined in this \
    chapter', and chapter 154 defines no such word. What must be shown?"
  assumed := "The findings of § 154.302(a)."

theorem disabledAsDefined_settled : Settled disabledAsDefined := sorry

/-- `s154002_c`. -/
def monthEndBeforeEighteen : OpenQuestion where
  sections := [(.FA, "154.001"), (.FA, "154.002")]
  question := "An order may continue payments 'through the end of the month in which the child \
    graduates' (§ 154.002(c)), but support is paid past the 18th birthday 'only if' the child is \
    enrolled and complying (§ 154.002(a)). A child graduates before 18, in the month of the 18th \
    birthday. Do payments continue past the birthday to the end of that month?"
  assumed := "No: a child who has already graduated is not enrolled after the birthday, so (c) \
    extends only the payments of a child who graduates on or after it."

theorem monthEndBeforeEighteen_settled : Settled monthEndBeforeEighteen := sorry

/-- `s154001_aDash1`. -/
def terminationBeforeSB6 : OpenQuestion where
  sections := [(.FA, "154.001")]
  question := "S.B. 6 (2005) § 1.08(b) applies § 154.001, 'as amended by this section', only to a \
    person whose parental rights are terminated on or after 1 September 2005. Does that limit also \
    govern the descriptions of a child later added to (a-1), in 2013 and 2017, whose own \
    transition clauses go by the suit?"
  assumed := "No: it governs only the substitute-care description that S.B. 6 added."

theorem terminationBeforeSB6_settled : Settled terminationBeforeSB6 := sorry

/-- `s154001_b`. -/
def oneParentTerminated : OpenQuestion where
  sections := [(.FA, "154.001")]
  question := "§ 154.001(b) makes support mandatory for the department's permanent ward 'whose \
    parents' rights have not been terminated'. If one parent's rights are terminated, must the \
    court still order the other to pay?"
  assumed := "Yes: each financially able parent whose own rights remain."

theorem oneParentTerminated_settled : Settled oneParentTerminated := sorry

/-- `s263402_reaches`. -/
def whichDeadlinesAreSetByTheCourt : OpenQuestion where
  sections := [(.FA, "263.402"), (.FA, "263.401"), (.FA, "263.4011")]
  question := "§ 263.402 bars extending 'the deadlines set by the court under this subchapter'. \
    Does that include the dismissal date § 263.401(a) fixes, and the 90-day period of \
    § 263.4011(a)?"
  assumed := "The first yes, the second no: the statute itself sets the 90 days."

theorem whichDeadlinesAreSetByTheCourt_settled : Settled whichDeadlinesAreSetByTheCourt := sorry

/-- `s263402_waived`. -/
def waiverRepealReach : OpenQuestion where
  sections := [(.FA, "263.402")]
  question := "H.B. 7 (2017) struck the waiver rule of § 263.402(b) for suits filed on or after \
    1 September 2017; S.B. 11 struck it too, with no saving clause for this section. Does a suit \
    filed earlier keep the waiver rule?"
  assumed := "Yes: H.B. 7 § 73(c) keeps the former law for a suit filed before that day."

theorem waiverRepealReach_settled : Settled waiverRepealReach := sorry

end CaseLaw

end TxLaw.Rules.FA.TemporaryOrdersStandingAndDismissalDeadlines
