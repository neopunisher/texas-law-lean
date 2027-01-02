import TxLaw.Rules.Core
import TxLaw.Rules.FA.ConservatorshipAndStanding

/-!
# Family Code §§ 6.001, 153.371, 154.123, 154.131, 156.002, 157.163, 261.106, 262.104

Divorce for insupportability, the rights of a nonparent managing conservator,
the factors for varying from the child support guidelines, retroactive child
support, who may file to modify, an attorney for the respondent in an
enforcement proceeding, immunity for reporting abuse, and taking a child
without a court order. From the official text as downloaded (current through
2025). §§ 102.003 (through `FA.ConservatorshipAndStanding.generalStanding`),
6.008, 153.376, 154.009, 154.122, 154.130, 156.003, 262.102, 262.116,
GV 311.014 and GV 311.024 are read where these turn on them.

**Modelled.**

* § 6.001, with the condonation defense of § 6.008(b).
* § 153.371(1)–(13), with its opening limit, and the transition clauses that
  added (11) (Acts 2025, ch. 591, § 6) and the passport right now in (13)
  (H.B. 555, 2019, § 3).
* § 154.123(a)–(b).
* § 154.131(a)–(f), with the transition clause for (f) (S.B. 228, 2007,
  § 11(b)).
* § 156.002(a)–(c), with the transition clause for (c) (H.B. 1012, 2009,
  § 33(a)).
* § 157.163(a)–(i), with the effective date of (d-1) (September 1, 2017) and
  the preparation periods of (f) and (g) carried past weekends and holidays
  (GV 311.014(b), a choice).
* § 261.106(a)–(c).
* § 262.104(a)–(c), with the transition clause for (c) (S.B. 1578, 2021, § 8).

**Not modelled.**

* Whether discord, indigency, good faith, bad faith, malice, what a person of
  ordinary prudence would believe, or a hardship exists: each is a finding.
* The other grounds for divorce, residency (§ 6.301) and the waiting period
  (§ 6.702).
* The rights of a nonparent possessory conservator (§§ 153.376–153.377), of a
  parent (§§ 153.073–153.074, 153.132), and what an order limits.
* The amount of support under the guidelines, who may be ordered to pay
  retroactive support (§ 154.009), and how § 154.131(b)'s matters are weighed.
* Standing under Chapter 102 other than § 102.003 (a finding), transfer of
  continuing jurisdiction, and the grounds to modify (§ 156.101 and following).
* Waiver of counsel (the text does not mention it), the appointed attorney's
  fee (§ 157.164), and the notice and record rules of chapter 157.
* The penalties for false reports and the fee award for a frivolous claim
  against a reporter (§§ 261.107–261.108).
* **§ 262.116**, which separately forbids the department to take possession on
  evidence of certain things (homeschooling, poverty, some marihuana use and
  others). `mayTake` does not apply it.
* The suit, hearing and notice that must follow a removal (§§ 262.105–262.109).
* Earlier versions of these sections other than the changes listed above.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.FA.ReportImmunityModification

/-! ## Transition clauses -/

/-- When a suit affecting the parent-child relationship was in the trial court. -/
structure SuitDates where
  filed : Day
  /-- The day it stopped being pending in the trial court, if it has. -/
  leftTrialCourt : Option Day := none
  deriving Repr

/-- The clause several of these amending acts use: the change applies only to a
suit "pending in a trial court on or filed on or after the effective date". -/
def pendingOrFiledOnOrAfter (effective : Day) (s : SuitDates) : Bool :=
  decide (effective ≤ s.filed) || s.leftTrialCourt.all fun d => decide (effective ≤ d)

example : pendingOrFiledOnOrAfter (date 2025 9 1) { filed := date 2025 9 1 } = true := by decide
/-- Filed earlier but still pending: reached. -/
example : pendingOrFiledOnOrAfter (date 2025 9 1) { filed := date 2024 1 5 } = true := by decide
example : pendingOrFiledOnOrAfter (date 2025 9 1)
    { filed := date 2024 1 5, leftTrialCourt := some (date 2025 8 31) } = false := by decide

/-! ## § 6.001: insupportability -/

structure Marriage where
  /-- "On the petition of either party to a marriage". -/
  petitionByParty : Bool
  /-- "because of discord or conflict of personalities": discord. -/
  discord : Bool := false
  /-- The other alternative: conflict of personalities. -/
  conflictOfPersonalities : Bool := false
  /-- "that destroys the legitimate ends of the marital relationship" -/
  destroysLegitimateEnds : Bool := false
  /-- The text asks that the discord or conflict prevent "any reasonable
  expectation of reconciliation". -/
  reasonableExpectationOfReconciliation : Bool := false
  /-- Whether one spouse is at fault. § 6.001 grants "without regard to fault",
  so nothing below reads this. -/
  faultOfPetitioner : Bool := false
  deriving Repr

/-- "the marriage has become insupportable because of discord or conflict of
personalities that destroys the legitimate ends of the marital relationship and
prevents any reasonable expectation of reconciliation". One of the two causes,
and both effects. -/
def insupportable (m : Marriage) : Bool :=
  (m.discord || m.conflictOfPersonalities) && m.destroysLegitimateEnds &&
    !m.reasonableExpectationOfReconciliation

/-- § 6.001: "the court may grant a divorce without regard to fault". -/
def mayGrantInsupportability (m : Marriage) : Bool := m.petitionByParty && insupportable m

/-- § 6.008(b): "Condonation is a defense to a suit for divorce only if the
court finds that there is a reasonable expectation of reconciliation." -/
def condonationDefense (condoned : Bool) (m : Marriage) : Bool :=
  condoned && m.reasonableExpectationOfReconciliation

example : mayGrantInsupportability
    { petitionByParty := true, discord := true, destroysLegitimateEnds := true } = true := by decide
/-- Discord that leaves a reasonable hope of reconciliation is not enough. -/
example : mayGrantInsupportability
    { petitionByParty := true, discord := true, destroysLegitimateEnds := true,
      reasonableExpectationOfReconciliation := true } = false := by decide
/-- Conflict of personalities alone, without the destroyed ends, is not enough. -/
example : mayGrantInsupportability
    { petitionByParty := true, conflictOfPersonalities := true } = false := by decide

/-! ## § 153.371: a nonparent appointed managing conservator -/

inductive Appointee where
  | nonparent | childPlacingAgency | dfps | parent
  deriving DecidableEq, Repr

inductive ConservatorKind where
  | soleManaging | jointManaging | possessory
  deriving DecidableEq, Repr

/-- The subdivisions of § 153.371. -/
inductive Right where
  /-- (1) "physical possession and to direct the moral and religious training" -/
  | possessionAndMoralTraining
  /-- (2) "care, control, protection, and reasonable discipline" -/
  | careAndDiscipline
  /-- (3) "clothing, food, shelter, education, and medical, psychological, and
  dental care" -/
  | provideNecessities
  /-- (4) consent to treatment and access to medical records -/
  | consentToTreatment
  /-- (5) receive, hold and disburse support payments -/
  | receiveSupport
  /-- (6) "the services and earnings of the child" -/
  | servicesAndEarnings
  /-- (7) "consent to marriage and to enlistment in the armed forces" -/
  | consentToMarriageAndEnlistment
  /-- (8) represent the child in legal action; decisions of substantial legal
  significance -/
  | legalRepresentation
  /-- (9) act as the child's agent in relation to the child's estate -/
  | agentForEstate
  /-- (10) primary residence and decisions regarding education -/
  | residenceAndEducation
  /-- (11) designate the school and enroll the child -/
  | school
  /-- (12) consent to adoption and any other decision a parent could make -/
  | adoptionAndParentalDecisions
  /-- (13)(A)–(C) apply for, renew and keep the child's passport -/
  | passport
  deriving DecidableEq, Repr

def rights : List Right :=
  [.possessionAndMoralTraining, .careAndDiscipline, .provideNecessities, .consentToTreatment,
   .receiveSupport, .servicesAndEarnings, .consentToMarriageAndEnlistment, .legalRepresentation,
   .agentForEstate, .residenceAndEducation, .school, .adoptionAndParentalDecisions, .passport]

example : rights.length = 13 := by decide

/-- Where the parents' rights stand, as (12) asks. -/
inductive ParentsStatus where
  /-- "terminated with respect to the parents" -/
  | terminatedAsToBoth
  /-- "or only living parent" -/
  | onlyLivingParentTerminated
  /-- "or if there is no living parent" -/
  | noLivingParent
  | aParentKeepsRights
  deriving DecidableEq, Repr

/-- (9): who requires the child's action, "a state, the United States, or a
foreign government". -/
inductive Requirer where
  | state | unitedStates | foreignGovernment
  deriving DecidableEq, Repr

structure Conservator where
  appointee : Appointee
  kind : ConservatorKind := .soleManaging
  suit : SuitDates
  parents : ParentsStatus := .aParentKeepsRights
  /-- (9): "a guardian of the child's estate ... has been appointed". -/
  guardianOfEstate : Bool := false
  /-- (9): "a guardian or attorney ad litem has been appointed". -/
  guardianAdLitem : Bool := false
  attorneyAdLitem : Bool := false
  /-- (9): "if the child's action is required by" one of these; `none` if no
  government requires the action in question. -/
  childActionRequiredBy : Option Requirer := none
  /-- "Unless limited by court order or other provisions of this chapter": the
  rights so limited. -/
  limited : List Right := []

/-- "a nonparent, a licensed child-placing agency, or the Department of Family
and Protective Services appointed as a managing conservator". The heading says
"SOLE MANAGING CONSERVATOR" but the text says "a managing conservator", and "The
heading of a ... section does not limit or expand the meaning of a statute"
(GV 311.024).
**A choice:** a joint managing conservator is within it, though § 153.372(b)
applies Subchapter C's standards for joint conservatorship to a nonparent joint
managing conservator. What a joint conservator may do alone is set by the order,
which `limited` carries (`CaseLaw.jointNonparentRights`). -/
def reachedBy153371 (c : Conservator) : Bool :=
  c.appointee != .parent && c.kind != .possessory

/-- The condition a subdivision states for itself. -/
def conditionMet (c : Conservator) : Right → Bool
  /- (9): "except when a guardian of the child's estate or a guardian or
  attorney ad litem has been appointed for the child" and only "if the child's
  action is required by a state, the United States, or a foreign government". -/
  | .agentForEstate =>
    !(c.guardianOfEstate || c.guardianAdLitem || c.attorneyAdLitem) &&
      c.childActionRequiredBy.isSome
  /- (12): "if the parent-child relationship has been terminated with respect to
  the parents, or only living parent, or if there is no living parent". -/
  | .adoptionAndParentalDecisions => c.parents != .aParentKeepsRights
  | _ => true

/-- Is the subdivision in the text that governs this suit? (11) came in with
Acts 2025 and the passport right (now (13)) with H.B. 555 (2019), each for suits
"pending in a trial court on or filed on or after" its September 1 date. (10)
already gave "the right ... to make decisions regarding the child's education". -/
def inText (s : SuitDates) : Right → Bool
  | .school => pendingOrFiledOnOrAfter (date 2025 9 1) s
  | .passport => pendingOrFiledOnOrAfter (date 2019 9 1) s
  | _ => true

/-- § 153.371: does this conservator have the right or duty by force of the
section? -/
def hasRight (c : Conservator) (r : Right) : Bool :=
  reachedBy153371 c && !c.limited.contains r && conditionMet c r && inText c.suit r

def dfpsNow : Conservator := { appointee := .dfps, suit := { filed := date 2026 1 5 } }

example : hasRight dfpsNow .school = true := by decide
example : hasRight dfpsNow .adoptionAndParentalDecisions = false := by decide
example : hasRight { dfpsNow with parents := .noLivingParent }
    .adoptionAndParentalDecisions = true := by decide
/-- No government requires the child to act: no agency under (9). -/
example : hasRight dfpsNow .agentForEstate = false := by decide
example : hasRight { dfpsNow with childActionRequiredBy := some .unitedStates }
    .agentForEstate = true := by decide
example : hasRight
    { dfpsNow with childActionRequiredBy := some .state, attorneyAdLitem := true }
    .agentForEstate = false := by decide
example : hasRight { dfpsNow with limited := [.passport] } .passport = false := by decide
/-- A suit decided before September 2025 did not have (11). -/
example : hasRight { dfpsNow with suit :=
    { filed := date 2023 1 5, leftTrialCourt := some (date 2024 1 5) } } .school = false := by
  decide
example : hasRight { dfpsNow with appointee := .parent } .school = false := by decide
example : hasRight { dfpsNow with kind := .jointManaging } .legalRepresentation = true := by decide

/-! ## § 154.123: varying from the guidelines -/

/-- § 154.123(a): an amount other than the guidelines' may be ordered "if the
evidence rebuts the presumption that application of the guidelines is in the
best interest of the child and justifies a variance from the guidelines". -/
def mayVary (rebutsPresumption justifiesVariance : Bool) : Bool :=
  rebutsPresumption && justifiesVariance

/-- The matters § 154.123(b) names, (1)–(17). "including" does not limit the
list (GV 311.005(13)), and (17) takes in "any other reason consistent with the
best interest of the child". -/
inductive Factor where
  /-- (1): "the age and needs of the child" -/
  | ageAndNeeds
  /-- (2): "the ability of the parents to contribute to the support of the
  child" -/
  | abilityToContribute
  /-- (3): "any financial resources available for the support of the child" -/
  | financialResources
  /-- (4): "the amount of time of possession of and access to a child" -/
  | possessionTime
  /-- (5): "the amount of the obligee's net resources, including the earning
  potential of the obligee" (see `obligeeEarningPotentialCounts`) "and including
  an increase or decrease in the income of the obligee or income that may be
  attributed to the property and assets of the obligee" -/
  | obligeeResources
  /-- (6): "child care expenses incurred by either party in order to maintain
  gainful employment" -/
  | childCare
  /-- (7): "whether either party has the managing conservatorship or actual
  physical custody of another child" -/
  | otherChildInCustody
  /-- (8): "the amount of alimony or spousal maintenance actually and currently
  being paid or received by a party" -/
  | maintenancePaidOrReceived
  /-- (9): "the expenses for a son or daughter for education beyond secondary
  school" -/
  | postSecondaryEducation
  /-- (10): "whether the obligor or obligee has an automobile, housing, or other
  benefits furnished by his or her employer, another person, or a business
  entity" -/
  | employerBenefits
  /-- (11): "the amount of other deductions from the wage or salary income and
  from other compensation for personal services of the parties" -/
  | otherWageDeductions
  /-- (12): "provision for health care insurance and payment of uninsured
  medical expenses" -/
  | healthCare
  /-- (13): "special or extraordinary educational, health care, or other
  expenses of the parties or of the child" -/
  | extraordinaryExpenses
  /-- (14): "the cost of travel in order to exercise possession of and access to
  a child" -/
  | travelForPossession
  /-- (15): "positive or negative cash flow from any real and personal property
  and assets, including a business and investments" -/
  | assetCashFlow
  /-- (16): "debts or debt service assumed by either party" -/
  | debts
  /-- (17): "any other reason consistent with the best interest of the child,
  taking into consideration the circumstances of the parents" -/
  | otherReason
  deriving DecidableEq, Repr

def factors : List Factor :=
  [.ageAndNeeds, .abilityToContribute, .financialResources, .possessionTime, .obligeeResources,
   .childCare, .otherChildInCustody, .maintenancePaidOrReceived, .postSecondaryEducation,
   .employerBenefits, .otherWageDeductions, .healthCare, .extraordinaryExpenses,
   .travelForPossession, .assetCashFlow, .debts, .otherReason]

example : factors.length = 17 := by decide

/-- § 154.123(b): "the court shall consider evidence of all relevant factors".
Which factors are `relevant` is a finding; each of those must be among the
`considered`. None is given a weight. -/
def s154_123b (relevant considered : List Factor) : Bool :=
  relevant.all considered.contains

example : s154_123b [.ageAndNeeds, .assetCashFlow] [.ageAndNeeds] = false := by decide
example : s154_123b [.ageAndNeeds] [.ageAndNeeds, .debts] = true := by decide

/-- (b)(5): the obligee's earning potential counts "if the actual income of the
obligee is significantly less than what the obligee could earn because the
obligee is intentionally unemployed or underemployed". -/
def obligeeEarningPotentialCounts (significantlyLess becauseIntentionally : Bool) : Bool :=
  significantlyLess && becauseIntentionally

example : mayVary true false = false := by decide
example : obligeeEarningPotentialCounts true false = false := by decide

/-! ## § 154.131: retroactive child support -/

inductive GuidelineForce where
  | guide | bind
  deriving DecidableEq, Repr

/-- § 154.131(a): "The child support guidelines are intended to guide the court
in determining the amount of retroactive child support, if any". A choice: they
guide and do not bind, though § 154.009(b) says the court "shall apply" them
(`CaseLaw.guideOrBind`). -/
def s154_131a : GuidelineForce := .guide

/-- What § 154.131(b) says the court "shall consider". -/
inductive RetroMatter where
  /-- "the net resources of the obligor during the relevant time period" -/
  | netResources
  /-- (1) the mother's attempts to notify the obligor of paternity -/
  | motherTriedToNotify
  /-- (2) the obligor's knowledge of paternity or probable paternity -/
  | obligorKnew
  /-- (3) "undue financial hardship on the obligor or the obligor's family" -/
  | undueHardship
  /-- (4) actual support or necessaries provided before filing -/
  | priorSupport
  deriving DecidableEq, Repr

def retroMatters : List RetroMatter :=
  [.netResources, .motherTriedToNotify, .obligorKnew, .undueHardship, .priorSupport]

/-- § 154.131(b): every matter was considered. None is given a weight. -/
def s154_131b (considered : List RetroMatter) : Bool :=
  retroMatters.all considered.contains

/-- Does support the obligor already gave compel a credit against the award?
(b)(4) only makes it a matter to consider (*In re A.B.*,
`CaseLaw.mustCreditActualSupport_ruling`). -/
def creditCompelled (_actualSupport : Cents) : Bool := false

/-- § 154.131(c): "the total amount of support that would have been due for the
four years preceding the date the petition seeking support was filed", summed
from the payments that would have fallen due. A choice: the four years run from
the fourth anniversary before filing, included, to the filing date, excluded
(`CaseLaw.fourYearWindow`). -/
def fourYearTotal (petitionFiled : Day) (wouldHaveBeenDue : List (Day × Cents)) : Cents :=
  wouldHaveBeenDue.foldl (fun t p =>
    if decide (minusYears petitionFiled 4 ≤ p.1) && decide (p.1 < petitionFiled)
    then t + p.2 else t) 0

example : fourYearTotal (date 2026 3 1)
    [(date 2022 2 1, 100), (date 2022 3 1, 200), (date 2026 2 1, 300), (date 2026 3 1, 400)]
    = 500 := by decide

structure Evasion where
  /-- (d)(1): the obligor "knew" that he was the father. -/
  knew : Bool := false
  /-- (d)(1): or "should have known". -/
  shouldHaveKnown : Bool := false
  /-- (d)(2): "sought to avoid the establishment of a support obligation". -/
  soughtToAvoid : Bool := false
  deriving DecidableEq, Repr

/-- § 154.131(d): both (1) "and" (2). -/
def rebutted (e : Evasion) : Bool := (e.knew || e.shouldHaveKnown) && e.soughtToAvoid

inductive Presumption where
  /-- (c): presumed "reasonable and in the best interest of the child". -/
  | presumedReasonable
  /-- (d): evidence rebuts the presumption. -/
  | rebutted
  /-- The order is for more than the four years' total: (c) presumes nothing,
  and does not forbid it (*In re A.B.*, `CaseLaw.fourYearsNotACap_ruling`). -/
  | notPresumed
  deriving DecidableEq, Repr

/-- § 154.131(c)–(d): an order limiting retroactive support to `ordered`, which
"does not exceed" the four-year total. An order of nothing is within the words
(`CaseLaw.nothingIsWithinTheLimit`). -/
def presumption (ordered fourYears : Cents) (e : Evasion) : Presumption :=
  if ordered ≤ fourYears then
    if rebutted e then .rebutted else .presumedReasonable
  else .notPresumed

example : presumption 500 500 {} = .presumedReasonable := by decide
example : presumption 501 500 {} = .notPresumed := by decide
/-- Knowing is not enough without avoiding. -/
example : presumption 500 500 { knew := true } = .presumedReasonable := by decide
example : presumption 500 500 { shouldHaveKnown := true, soughtToAvoid := true } = .rebutted := by
  decide

/-- § 154.131(e), with § 154.130(a): findings are required on a timely written
request, on an oral request in open court, or when the amount varies from the
percentage guidelines; an order limiting retroactive support "does not
constitute a variance from the guidelines requiring the court to make specific
findings". A choice: (e) removes only the variance trigger, not a party's
request (`CaseLaw.requestStillGetsFindings`). -/
def s154_131e (timelyWrittenRequest oralRequest amountVaries limitsRetroactive : Bool) : Bool :=
  timelyWrittenRequest || oralRequest || (amountVaries && !limitsRetroactive)

example : s154_131e false false true true = false := by decide
example : s154_131e false true true true = true := by decide

/-- (f): "the fourth anniversary of the date of the child's 18th birthday",
moved past weekends and legal holidays under GV 311.014(b), a choice
(`CaseLaw.anniversaryRollsOver`). -/
def retroDeadline (holiday : Holidays) (eighteenthBirthday : Day) : Day :=
  (plusYears eighteenthBirthday 4).rollPast fun d => isWeekend d || holiday d

/-- The petition (f) speaks of: "a petition requesting retroactive child
support". It need not be the petition that began the suit. -/
structure RetroPetition where
  /-- The day a petition that requests retroactive child support was filed: an
  amended petition's day, if the request first appears there. -/
  filed : Day
  /-- The day the suit stopped being pending in the trial court, if it has. -/
  leftTrialCourt : Option Day := none
  deriving Repr

/-- § 154.131(f): does (f) keep the court's jurisdiction "Notwithstanding any
other provision of this subtitle"? "filed not later than" includes the last day.
S.B. 228, § 11(b): (f) "applies only to a petition in a suit affecting the
parent-child relationship pending in a trial court on or filed on or after"
September 1, 2007. -/
def s154_131f (holiday : Holidays) (p : RetroPetition) (eighteenthBirthday : Day) : Bool :=
  pendingOrFiledOnOrAfter (date 2007 9 1)
      { filed := p.filed, leftTrialCourt := p.leftTrialCourt } &&
    decide (p.filed ≤ retroDeadline holiday eighteenthBirthday)

/-- An 18th birthday of 2 March 2022 gives 2 March 2026, a Monday. -/
example : s154_131f noHolidays { filed := date 2026 3 2 } (date 2022 3 2) = true := by decide
example : s154_131f noHolidays { filed := date 2026 3 3 } (date 2022 3 2) = false := by decide
/-- The request first made in a petition of 1 May 2027 is late, whenever the suit
began. -/
example : s154_131f noHolidays { filed := date 2027 5 1 } (date 2022 3 2) = false := by decide

/-! ## § 156.002: who may file a suit for modification -/

/-- What the suit asks for, as (c) sorts it. -/
inductive ModificationRelief where
  | accessToChild | somethingElse
  deriving DecidableEq, Repr

structure Filer where
  /-- (a): a party to the order's suit (see `CaseLaw.affectedMustBeAParty`). -/
  partyToOrder : Bool := false
  /-- (a): "affected by an order". -/
  affectedByOrder : Bool := false
  /-- (b): the facts § 102.003 asks about, tested "at the time of filing". -/
  standing : ConservatorshipAndStanding.Standing := {}
  /-- (b): standing under another section of Chapter 102. -/
  otherChapter102Standing : Bool := false
  /-- (c): a sibling "separated from the child because of the actions of the
  Department of Family and Protective Services". -/
  siblingSeparatedByDfps : Bool := false

/-- § 156.002(a): "A party affected by an order". A choice: a "party" is one
who was a party; others come in through (b). -/
def s156_002a (f : Filer) : Bool := f.partyToOrder && f.affectedByOrder

/-- § 156.002(b). -/
def s156_002b (f : Filer) (filed : Day) : Bool :=
  ConservatorshipAndStanding.generalStanding f.standing filed || f.otherChapter102Standing

/-- § 156.002(c): only a suit "requesting access to the child"; added for suits
"pending in a trial court on or filed on or after" September 1, 2009. -/
def s156_002c (f : Filer) (relief : ModificationRelief) (suit : SuitDates) : Bool :=
  f.siblingSeparatedByDfps && relief == .accessToChild &&
    pendingOrFiledOnOrAfter (date 2009 9 1) suit

/-- § 156.002: may this person file this suit, "in the court with continuing,
exclusive jurisdiction"? -/
def mayFileModification (f : Filer) (relief : ModificationRelief) (suit : SuitDates)
    (inCourtOfContinuingExclusiveJurisdiction : Bool) : Bool :=
  inCourtOfContinuingExclusiveJurisdiction &&
    (s156_002a f || s156_002b f suit.filed || s156_002c f relief suit)

def sibling : Filer := { siblingSeparatedByDfps := true }

example : mayFileModification sibling .accessToChild { filed := date 2026 1 5 } true = true := by
  decide
example : mayFileModification sibling .somethingElse { filed := date 2026 1 5 } true = false := by
  decide
example : mayFileModification { standing := { status := [.parent] } } .somethingElse
    { filed := date 2026 1 5 } true = true := by decide
example : mayFileModification { partyToOrder := true, affectedByOrder := true } .somethingElse
    { filed := date 2026 1 5 } false = false := by decide

/-! ## § 157.163: an attorney for the respondent -/

/-- (a): the motions the section covers.
**A choice:** (a) says "motion to revoke community service" and (i) says "motion
to revoke community supervision"; both are read as one motion, `revocation`
(`CaseLaw.communityServiceOrSupervision`). -/
inductive Motion where
  | enforcement | revocation | other
  deriving DecidableEq, Repr

def Motion.covered : Motion → Bool
  | .enforcement | .revocation => true
  | .other => false

/-- (a)–(c): the court's determination about incarceration. -/
inductive Incarceration where
  /-- "a possible result of the proceedings" -/
  | possible
  /-- "the respondent will not be incarcerated" -/
  | willNot
  deriving DecidableEq, Repr

structure Respondent where
  motion : Motion := .enforcement
  /-- (a): `none` while the court has not determined it. -/
  determination : Option Incarceration := none
  represented : Bool := false
  /-- The court "determines that the respondent is indigent". -/
  indigent : Bool := false
  /-- (c): the court requires an indigent respondent to go on without one. -/
  requiredToProceedWithout : Bool := false
  /-- (d): claims indigency and requests appointment. -/
  claimsIndigency : Bool := false
  requestsAppointment : Bool := false
  deriving Repr

/-- § 157.163(a): the court "must first determine" whether incarceration is a
possible result. -/
def s157_163a (r : Respondent) : Bool := !r.motion.covered || r.determination.isSome

/-- (b): must the court tell the respondent of the right to an attorney? -/
def mustInformOfCounsel (r : Respondent) : Bool :=
  r.motion.covered && r.determination == some .possible && !r.represented

/-- (b): "and, if the respondent is indigent, of the right to the appointment of
an attorney". -/
def mustInformOfAppointment (r : Respondent) : Bool := mustInformOfCounsel r && r.indigent

/-- (c): "may require a respondent who is indigent to proceed without an
attorney", if incarceration will not result. -/
def mayRequireWithout (r : Respondent) : Bool :=
  r.motion.covered && r.determination == some .willNot && r.indigent

/-- (d): "the court shall require the respondent to file an affidavit of
indigency". -/
def mustRequireAffidavit (r : Respondent) : Bool :=
  r.motion.covered && r.claimsIndigency && r.requestsAppointment

/-- (d-1), in force from September 1, 2017: a remote hearing on indigency "if
the court determines that conducting the hearing in that manner will facilitate
the hearing". -/
def mayHearRemotely (hearing : Day) (willFacilitate : Bool) : Bool :=
  decide (date 2017 9 1 ≤ hearing) && willFacilitate

/-- (e): "Except as provided by Subsection (c), the court shall appoint an
attorney" for an indigent respondent. (c) is a permission: unless the court uses
it, (e) applies (`CaseLaw.unusedPermission`). A choice: (e), like (b), is about a
respondent without an attorney (`CaseLaw.representedIndigent`). -/
def mustAppoint (r : Respondent) : Bool :=
  r.motion.covered && r.indigent && !r.represented &&
    !(mayRequireWithout r && r.requiredToProceedWithout)

example : mustAppoint { determination := some .possible, indigent := true } = true := by decide
example : mustAppoint
    { determination := some .willNot, indigent := true, requiredToProceedWithout := true }
    = false := by decide
example : mustAppoint { determination := some .willNot, indigent := true } = true := by decide
/-- The (c) permission does not exist while incarceration is possible. -/
example : mustAppoint
    { determination := some .possible, indigent := true, requiredToProceedWithout := true }
    = true := by decide
example : mustInformOfCounsel { determination := some .possible } = true := by decide
example : mustInformOfAppointment { determination := some .possible } = false := by decide

structure Preparation where
  inCustody : Bool
  /-- "the date of the attorney's appointment" -/
  appointed : Day
  /-- "the date the respondent was taken into custody"; read only if in custody. -/
  takenIntoCustody : Day := date 2000 1 1
  /-- (h): both must "sign a waiver of the time limit". -/
  respondentSigned : Bool := false
  attorneySigned : Bool := false
  /-- (h): the day the court sets instead, if it shortens or extends. -/
  courtSet : Option Day := none

/-- (f): "not less than 10 days from the date of the attorney's appointment" if
not in custody. (g): "not less than five days from the date the respondent was
taken into custody" if in custody, counted from the custody and not from the
appointment.
**A choice:** the hearing may be on the tenth or fifth day itself
(GV 311.014(a); `CaseLaw.hearingOnTheLastDay`).
**A choice:** if that day is a Saturday, Sunday or legal holiday, the period
runs to the next day that is not one (GV 311.014(b);
`CaseLaw.preparationRollsOver`). -/
def statutoryEarliest (p : Preparation) (holiday : Holidays := noHolidays) : Day :=
  (if p.inCustody then p.takenIntoCustody.plus 5 else p.appointed.plus 10).rollPast
    fun d => isWeekend d || holiday d

/-- (h): "The court may shorten or extend the time for preparation if the
respondent and the respondent's attorney sign a waiver of the time limit." A day
the court sets is taken as it is. -/
def earliestHearing (p : Preparation) (holiday : Holidays := noHolidays) : Day :=
  if p.respondentSigned && p.attorneySigned then
    p.courtSet.getD (statutoryEarliest p holiday)
  else statutoryEarliest p holiday

/-- Did the appointed attorney have the time (f)–(h) give? The entitlement is
"an appointed attorney's", so a hearing before the appointment gives none,
though (g) counts the five days from the custody. -/
def enoughTime (p : Preparation) (hearing : Day) (holiday : Holidays := noHolidays) : Bool :=
  decide (p.appointed ≤ hearing) && decide (earliestHearing p holiday ≤ hearing)

def atLiberty : Preparation := { inCustody := false, appointed := date 2026 3 2 }

def arrested : Preparation :=
  { inCustody := true, appointed := date 2026 3 3, takenIntoCustody := date 2026 3 2 }

example : enoughTime atLiberty (date 2026 3 12) = true := by decide
example : enoughTime atLiberty (date 2026 3 11) = false := by decide
/-- The tenth day after 4 March 2026 is Saturday the 14th: Monday the 16th, or
Tuesday if the 16th is a holiday. -/
example : statutoryEarliest { atLiberty with appointed := date 2026 3 4 } = date 2026 3 16 := by
  decide
example : statutoryEarliest { atLiberty with appointed := date 2026 3 4 }
    (fun d => d.n == (date 2026 3 16).n) = date 2026 3 17 := by decide
/-- The fifth day after an arrest on 2 March 2026 is a Saturday. -/
example : enoughTime arrested (date 2026 3 7) = false := by decide
example : enoughTime arrested (date 2026 3 9) = true := by decide
/-- Five days have passed, but no attorney has yet been appointed. -/
example : enoughTime { arrested with appointed := date 2026 3 20 } (date 2026 3 10) = false := by
  decide
/-- One signature does not let the court shorten the time. -/
example : enoughTime { atLiberty with respondentSigned := true, courtSet := some (date 2026 3 4) }
    (date 2026 3 4) = false := by decide
example : enoughTime
    { atLiberty with
      respondentSigned := true, attorneySigned := true, courtSet := some (date 2026 3 4) }
    (date 2026 3 4) = true := by decide

/-- What a pleading in the proceeding alleges or asks for. -/
inductive Allegation where
  | contempt | violationOfCommunitySupervision | otherRemedy
  deriving DecidableEq, Repr

/-- (i): the appointment "is limited to the allegation of contempt or of
violation of community supervision contained in the motion for enforcement or
motion to revoke community supervision". `containedIn` is the paper of the
proceeding the allegation is in; `other` is any other pleading. -/
def withinAppointment (a : Allegation) (containedIn : Motion) : Bool :=
  (match a with
   | .contempt | .violationOfCommunitySupervision => true
   | .otherRemedy => false) && containedIn.covered

example : withinAppointment .contempt .enforcement = true := by decide
example : withinAppointment .violationOfCommunitySupervision .revocation = true := by decide
example : withinAppointment .otherRemedy .enforcement = false := by decide
/-- Contempt alleged in some other pleading is outside the appointment. -/
example : withinAppointment .contempt .other = false := by decide

/-! ## § 261.106: immunity -/

/-- (a): what the person did. -/
inductive Participation where
  /-- one "who reports or assists in the investigation of a report of alleged
  child abuse or neglect": reporting -/
  | reports
  /-- the same words: "or assists in the investigation of a report" -/
  | assistsInvestigation
  /-- "or who testifies" in a proceeding arising from it -/
  | testifies
  /-- "or otherwise participates in a judicial proceeding arising from a report,
  petition, or investigation" -/
  | otherwiseParticipates
  | none
  deriving DecidableEq, Repr

/-- (b): who (b) names. -/
inductive Helper where
  | authorizedVolunteer | lawEnforcementOfficer | anyoneElse
  deriving DecidableEq, Repr

structure Actor where
  did : Participation := .none
  goodFaith : Bool := false
  helper : Helper := .anyoneElse
  /-- (b): "participates at the request of the department in an investigation
  ... or in an action arising from an investigation". -/
  participatedAtDfpsRequest : Bool := false
  /-- (b): "in the scope of the person's responsibilities". -/
  inScope : Bool := false
  /-- (c): "reports the person's own abuse or neglect of a child". -/
  reportsOwnAbuse : Bool := false
  /-- (c): "acts in bad faith or with malicious purpose in reporting". -/
  badFaithOrMaliceInReporting : Bool := false
  deriving Repr

/-- § 261.106(a). -/
def s261_106a (a : Actor) : Bool := a.goodFaith && a.did != .none

/-- § 261.106(b). -/
def s261_106b (a : Actor) : Bool :=
  a.helper != .anyoneElse && a.participatedAtDfpsRequest && a.goodFaith && a.inScope

/-- § 261.106(c): "is not immune from civil or criminal liability". -/
def s261_106c (a : Actor) : Bool := a.reportsOwnAbuse || a.badFaithOrMaliceInReporting

/-- Immune "from civil or criminal liability that might otherwise be incurred or
imposed": under (a) or (b), unless (c). Two choices: (b) extends immunity and
does not narrow (a) (`CaseLaw.officerOutsideScope`), and (c) takes it away for
everything the person did in the matter, not only the report
(`CaseLaw.ownAbuseAllConduct`). -/
def immune (a : Actor) : Bool := (s261_106a a || s261_106b a) && !s261_106c a

example : immune { did := .reports, goodFaith := true } = true := by decide
example : immune { did := .reports } = false := by decide
example : immune { did := .reports, goodFaith := true, reportsOwnAbuse := true } = false := by
  decide
example : immune { did := .testifies, goodFaith := true } = true := by decide
example : immune
    { helper := .authorizedVolunteer, participatedAtDfpsRequest := true, goodFaith := true,
      inScope := true } = true := by decide

/-! ## § 262.104: taking a child without a court order -/

inductive Officer where
  | dfpsRepresentative | lawEnforcement | juvenileProbation | other
  deriving DecidableEq, Repr

/-- How the officer knows the facts. -/
inductive Source where
  /-- "on personal knowledge of facts" -/
  | personalKnowledge
  /-- "on information furnished by another that has been corroborated by
  personal knowledge" -/
  | corroborated
  | uncorroborated
  deriving DecidableEq, Repr

/-- What the facts "would lead a person of ordinary prudence and caution to
believe". -/
structure Belief where
  /-- "an immediate danger to the physical health or safety of the child" -/
  immediateDanger : Bool := false
  /-- "the victim of sexual abuse" -/
  sexualAbuse : Bool := false
  /-- "or of trafficking under Section 20A.02 or 20A.03, Penal Code" -/
  trafficking : Bool := false
  /-- (a)(5): the person with possession "is currently using a controlled
  substance ... and the use constitutes an immediate danger". -/
  drugUseDanger : Bool := false
  /-- (b): the person with possession "has permitted the child to remain on
  premises used for the manufacture of methamphetamine". -/
  methPremises : Bool := false
  deriving DecidableEq, Repr

structure Removal where
  officer : Officer
  /-- "there is no time to obtain a temporary order, temporary restraining
  order, or attachment under Section 262.102(a) before taking possession of a
  child consistent with the health and safety of that child" -/
  noTimeForOrder : Bool
  source : Source
  belief : Belief
  /-- The filing date of the suit affecting the child, for (c)'s transition. -/
  suitFiled : Day
  /-- (c): "based solely on the opinion of a medical professional". -/
  solelyOnMedicalOpinion : Bool := false
  /-- (c): who is "under contract with the Department of Family and Protective
  Services". -/
  professionalUnderDfpsContract : Bool := false
  professionalExaminedChild : Bool := false

/-- A danger finding: drug use that "constitutes an immediate danger to the
physical health or safety of the child" is such a danger. -/
def Belief.danger (b : Belief) : Bool := b.immediateDanger || b.drugUseDanger

/-- (a)(1). -/
def a1 (r : Removal) : Bool := r.source == .personalKnowledge && r.belief.danger
/-- (a)(2). -/
def a2 (r : Removal) : Bool := r.source == .corroborated && r.belief.danger
/-- (a)(3). -/
def a3 (r : Removal) : Bool :=
  r.source == .personalKnowledge && (r.belief.sexualAbuse || r.belief.trafficking)
/-- (a)(4). -/
def a4 (r : Removal) : Bool :=
  r.source == .corroborated && (r.belief.sexualAbuse || r.belief.trafficking)
/-- (a)(5): on corroborated information only. -/
def a5 (r : Removal) : Bool := r.source == .corroborated && r.belief.drugUseDanger

/-- (b): "on personal knowledge or information furnished by another, that has
been corroborated by personal knowledge". No finding of immediate danger is
asked. -/
def s262_104b (r : Removal) : Bool := r.source != .uncorroborated && r.belief.methPremises

/-- (c): the bar, which came in for suits "filed on or after" September 1,
2021. -/
def s262_104c (r : Removal) : Bool :=
  decide (date 2021 9 1 ≤ r.suitFiled) && r.solelyOnMedicalOpinion &&
    r.professionalUnderDfpsContract && !r.professionalExaminedChild

/-- § 262.104: may this officer take possession without a court order "under
the following conditions, only"? A choice: (b), a taking "under Subsection (a)",
also needs there to be no time for an order (`CaseLaw.methNeedsNoTime`). -/
def mayTake (r : Removal) : Bool :=
  r.officer != .other && r.noTimeForOrder &&
    (a1 r || a2 r || a3 r || a4 r || a5 r || s262_104b r) && !s262_104c r

def corroboratedDrugUse : Removal :=
  { officer := .dfpsRepresentative, noTimeForOrder := true, source := .corroborated,
    belief := { drugUseDanger := true }, suitFiled := date 2026 1 5 }

example : mayTake corroboratedDrugUse = true := by decide
example : mayTake { corroboratedDrugUse with source := .uncorroborated } = false := by decide
example : mayTake { corroboratedDrugUse with noTimeForOrder := false } = false := by decide
example : mayTake { corroboratedDrugUse with belief := { methPremises := true } } = true := by
  decide
def examinedNobody : Removal :=
  { corroboratedDrugUse with
    solelyOnMedicalOpinion := true, professionalUnderDfpsContract := true }

example : mayTake examinedNobody = false := by decide
example : mayTake { examinedNobody with professionalExaminedChild := true } = true := by decide
/-- A suit filed on August 31, 2021 is under the law without (c). -/
example : mayTake { examinedNobody with suitFiled := date 2021 8 31 } = true := by decide

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.FA, "6.001"), (.FA, "6.008"), (.FA, "102.003"), (.FA, "102.0045"), (.FA, "153.371"), (.FA, "153.372"),
   (.FA, "153.376"), (.FA, "154.009"), (.FA, "154.122"), (.FA, "154.123"), (.FA, "154.130"),
   (.FA, "154.131"), (.FA, "156.002"), (.FA, "156.003"), (.FA, "157.163"), (.FA, "261.106"),
   (.FA, "262.102"), (.FA, "262.104"), (.FA, "262.105"), (.FA, "262.116"), (.GV, "311.005"), (.GV, "311.014"),
   (.GV, "311.024")]

#guard citesExist cites

/-- **Fault makes no difference** to a divorce for insupportability. -/
theorem fault_irrelevant (m : Marriage) (f : Bool) :
    mayGrantInsupportability { m with faultOfPetitioner := f } = mayGrantInsupportability m := rfl

/-- **Condonation never defeats proved insupportability**: the defense needs the
very expectation of reconciliation that insupportability excludes. -/
theorem no_condonation_when_insupportable (c : Bool) (m : Marriage)
    (h : insupportable m = true) : condonationDefense c m = false := by
  simp only [insupportable, Bool.and_eq_true, Bool.not_eq_true'] at h
  simp [condonationDefense, h.2]

/-- **A parent or a possessory conservator gets nothing from § 153.371.** -/
theorem parent_outside_153371 (c : Conservator) (r : Right) (h : c.appointee = .parent) :
    hasRight c r = false := by simp [hasRight, reachedBy153371, h]

/-- **With no government requiring the child's action there is no agency** under
(9). -/
theorem agency_needs_requirement (c : Conservator) (h : c.childActionRequiredBy = none) :
    hasRight c .agentForEstate = false := by simp [hasRight, conditionMet, h]

/-- **Considering all seventeen factors meets (b)**, whichever are relevant. -/
theorem all_factors_suffice (relevant : List Factor) : s154_123b relevant factors = true := by
  have h : ∀ f : Factor, factors.contains f = true := fun f => by cases f <;> decide
  exact List.all_eq_true.mpr fun f _ => h f

/-- **A court order can take away any of them.** -/
theorem order_can_limit (c : Conservator) (r : Right) (h : c.limited.contains r = true) :
    hasRight c r = false := by
  simp only [hasRight, h, Bool.not_true, Bool.and_false, Bool.false_and]

/-- **(c)'s presumption never covers more than the four years' total**, and
says nothing against a larger order. -/
theorem above_four_years (o t : Cents) (e : Evasion) (h : t < o) :
    presumption o t e = .notPresumed := by
  simp [presumption, Nat.not_le.mpr h]

/-- **A sibling under (c) alone can seek only access.** -/
theorem sibling_only_access (f : Filer) (s : SuitDates) :
    s156_002c f .somethingElse s = false := by
  have h : (ModificationRelief.somethingElse == .accessToChild) = false := by decide
  simp [s156_002c, h]

/-- **No one is sent on without counsel while jail is possible.** -/
theorem jail_possible_indigent_gets_counsel (r : Respondent) (hm : r.motion = .enforcement)
    (hd : r.determination = some .possible) (hi : r.indigent = true) (hr : r.represented = false) :
    mustAppoint r = true := by
  have h : (some Incarceration.possible == some Incarceration.willNot) = false := by decide
  simp [mustAppoint, mayRequireWithout, Motion.covered, hm, hd, hi, hr, h]

/-- **A respondent in custody may face the hearing the day counsel is named**,
if the five days from the arrest have run. -/
theorem custody_counts_from_arrest :
    enoughTime
      { inCustody := true, appointed := date 2026 3 20, takenIntoCustody := date 2026 3 2 }
      (date 2026 3 20) = true := by decide

/-- **A reporter of his own abuse is never immune**, however good his faith. -/
theorem own_abuse_never_immune (a : Actor) (h : a.reportsOwnAbuse = true) : immune a = false := by
  simp [immune, s261_106c, h]

def officerOutOfScope : Actor :=
  { did := .assistsInvestigation, goodFaith := true, helper := .lawEnforcementOfficer,
    participatedAtDfpsRequest := true }

/-- **(a) and (b) give two answers** for an officer who acts in good faith
outside the scope of his responsibilities. -/
theorem officer_two_answers :
    s261_106a officerOutOfScope = true ∧ s261_106b officerOutOfScope = false := by decide

/-- **(a)(5) adds nothing to (a)(2)**: corroborated information of drug use that
is an immediate danger is corroborated information of an immediate danger. -/
theorem a5_within_a2 (r : Removal) (h : a5 r = true) : a2 r = true := by
  simp only [a5, Bool.and_eq_true] at h
  simp [a2, Belief.danger, h.1, h.2]

/-- **Uncorroborated information never justifies a taking.** -/
theorem uncorroborated_never (r : Removal) (h : r.source = .uncorroborated) :
    mayTake r = false := by
  have h1 : (Source.uncorroborated == .personalKnowledge) = false := by decide
  have h2 : (Source.uncorroborated == .corroborated) = false := by decide
  simp [mayTake, a1, a2, a3, a4, a5, s262_104b, h, h1, h2]

namespace CaseLaw

/-- `mayGrantInsupportability`. -/
def insupportabilityDiscretion : OpenQuestion where
  sections := [(.FA, "6.001")]
  question := "§ 6.001 says the court 'may grant a divorce' if the marriage has become \
    insupportable. May a court that finds every element still refuse the divorce?"
  assumed := "The block states only when a divorce may be granted; it does not require one."

theorem insupportabilityDiscretion_settled : Settled insupportabilityDiscretion := sorry

/-- `reachedBy153371`. -/
def jointNonparentRights : OpenQuestion where
  sections := [(.FA, "153.371"), (.FA, "153.372"), (.GV, "311.024")]
  question := "§ 153.371 is headed for a nonparent appointed 'SOLE MANAGING CONSERVATOR', its \
    text speaks of 'a managing conservator', and § 153.372(b) applies Subchapter C's standards \
    to a nonparent joint managing conservator. Does a nonparent joint managing conservator have \
    the rights and duties § 153.371 lists?"
  assumed := "Yes, unless the order limits them."

theorem jointNonparentRights_settled : Settled jointNonparentRights := sorry

/-- `s154_131a`. -/
def guideOrBind : OpenQuestion where
  sections := [(.FA, "154.131"), (.FA, "154.009")]
  question := "§ 154.009(b) says a court ordering retroactive support 'shall apply the child \
    support guidelines', and § 154.131(a) says the guidelines 'are intended to guide the court'. \
    Do they bind?"
  assumed := "No: they guide."

theorem guideOrBind_settled : Settled guideOrBind := sorry

/-- `creditCompelled`. -/
def mustCreditActualSupport : OpenQuestion where
  sections := [(.FA, "154.131")]
  question := "§ 154.131(b)(4) has the court consider whether the obligor 'has provided actual \
    support or other necessaries before the filing of the action'. Must the court credit that \
    support against a retroactive award?"
  assumed := "No: it is a matter to consider."

def mustCreditActualSupport_ruling : Ruling mustCreditActualSupport where
  citation := "In re A.B., 368 S.W.3d 850 (Tex. App.—Houston [14th Dist.] 2012)"
  opinion := 2989702
  court := .appeals
  words := "this provision includes no requirement that the trial court must credit a \
    retroactive award if the obligor has provided any actual support."
  holding := "§ 154.131(b)(4) does not require a credit; refusing one for payments into a \
    college fund was within the court's discretion."
  changed := false
  currency := "§ 154.131 was last amended in 2007, before the opinion."

/-- `presumption`. -/
def fourYearsNotACap : OpenQuestion where
  sections := [(.FA, "154.131")]
  question := "§ 154.131(c) presumes reasonable an order limiting retroactive support to four \
    years' worth. Unless (d) is shown, may the court order no more than that?"
  assumed := "No limit: a larger order is not forbidden; it only lacks the presumption."

def fourYearsNotACap_ruling : Ruling fourYearsNotACap where
  citation := "In re A.B., 368 S.W.3d 850 (Tex. App.—Houston [14th Dist.] 2012)"
  opinion := 2989702
  court := .appeals
  words := "under its plain language, section 154.131(c) does not prohibit a trial court from \
    ordering retroactive support for a period greater than the referenced four years"
  holding := "§ 154.131(c) neither bars a longer award nor makes only a four-year award \
    reasonable; the presumption operates when the court limits support to four years."
  changed := false
  currency := "§ 154.131 was last amended in 2007, before the opinion."

/-- `fourYearTotal`. -/
def fourYearWindow : OpenQuestion where
  sections := [(.FA, "154.131")]
  question := "Which days are in 'the four years preceding the date the petition seeking support \
    was filed'? Is a payment due exactly four years before filing counted, and one due that day?"
  assumed := "The first is counted and the second is not."

theorem fourYearWindow_settled : Settled fourYearWindow := sorry

/-- `presumption`. -/
def nothingIsWithinTheLimit : OpenQuestion where
  sections := [(.FA, "154.131")]
  question := "Is an order of no retroactive support at all an order 'limiting the amount' to one \
    that 'does not exceed' the four-year total, and so presumed reasonable?"
  assumed := "Yes: zero does not exceed the total."

theorem nothingIsWithinTheLimit_settled : Settled nothingIsWithinTheLimit := sorry

/-- `s154_131e`. -/
def requestStillGetsFindings : OpenQuestion where
  sections := [(.FA, "154.131"), (.FA, "154.130")]
  question := "§ 154.131(e) says an order limiting retroactive support is not a variance \
    'requiring the court to make specific findings'. Must the court still make findings when a \
    party properly requests them?"
  assumed := "Yes: (e) removes only the variance trigger of § 154.130(a)(3)."

theorem requestStillGetsFindings_settled : Settled requestStillGetsFindings := sorry

/-- `retroDeadline`. -/
def anniversaryRollsOver : OpenQuestion where
  sections := [(.FA, "154.131"), (.GV, "311.014")]
  question := "If the fourth anniversary of the child's 18th birthday is a Saturday, Sunday or \
    legal holiday, is a petition filed on the next business day 'not later than' it?"
  assumed := "Yes: § 311.014(b) extends the period."

def anniversaryRollsOver_statute : StatuteAnswer anniversaryRollsOver where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. A petition must be filed not later than the fourth anniversary of the child's 18th \
    birthday, so the time allowed is a period ending on that day. Gov't Code § 311.014(b) \
    extends any period whose last day is a Saturday, Sunday or legal holiday to the next day \
    that is not one, and it applies to the Family Code (§ 311.002)."
  changed := false

/-- `s156_002a`. -/
def affectedMustBeAParty : OpenQuestion where
  sections := [(.FA, "156.002")]
  question := "§ 156.002(a) lets 'A party affected by an order' file. May a person who was not a \
    party to the earlier suit file under (a) because the order affects him?"
  assumed := "No: (a) is for parties; others need standing under Chapter 102."

theorem affectedMustBeAParty_settled : Settled affectedMustBeAParty := sorry

/-- `Motion.covered`. -/
def communityServiceOrSupervision : OpenQuestion where
  sections := [(.FA, "157.163")]
  question := "§ 157.163(a) names a 'motion to revoke community service' and (i) a 'motion to \
    revoke community supervision'. Does (a), with the duties that follow it, reach a motion to \
    revoke community supervision?"
  assumed := "Yes: they are one motion."

theorem communityServiceOrSupervision_settled : Settled communityServiceOrSupervision := sorry

/-- `mustAppoint`. -/
def unusedPermission : OpenQuestion where
  sections := [(.FA, "157.163")]
  question := "If incarceration will not result and the court does not require the indigent \
    respondent to proceed without an attorney, must it appoint one under § 157.163(e)?"
  assumed := "Yes: only a requirement made under (c) is excepted."

theorem unusedPermission_settled : Settled unusedPermission := sorry

/-- `mustAppoint`. -/
def representedIndigent : OpenQuestion where
  sections := [(.FA, "157.163")]
  question := "§ 157.163(e) says the court shall appoint an attorney for an indigent respondent. \
    Does it reach one who already has an attorney?"
  assumed := "No."

theorem representedIndigent_settled : Settled representedIndigent := sorry

/-- `statutoryEarliest`. -/
def hearingOnTheLastDay : OpenQuestion where
  sections := [(.FA, "157.163"), (.GV, "311.014")]
  question := "Under 'not less than 10 days from the date of the attorney's appointment' (and \
    five days from custody), may the hearing be held on the tenth (fifth) day, or only after it?"
  assumed := "On that day or later."

theorem hearingOnTheLastDay_settled : Settled hearingOnTheLastDay := sorry

/-- `statutoryEarliest`. -/
def preparationRollsOver : OpenQuestion where
  sections := [(.FA, "157.163"), (.GV, "311.014")]
  question := "If the tenth day after the appointment (or the fifth after the respondent was \
    taken into custody) is a Saturday, Sunday or legal holiday, does § 311.014(b) extend the \
    time for preparation to the next day that is not one?"
  assumed := "Yes: § 311.014(b) speaks of 'any period'."

theorem preparationRollsOver_settled : Settled preparationRollsOver := sorry

/-- `immune`. -/
def officerOutsideScope : OpenQuestion where
  sections := [(.FA, "261.106")]
  question := "An officer or volunteer who in good faith assists an investigation at the \
    department's request but outside the scope of his responsibilities fails § 261.106(b). Is \
    he still immune under (a) as 'A person ... who ... assists'?"
  assumed := "Yes: (b) extends immunity and does not narrow (a)."

theorem officerOutsideScope_settled : Settled officerOutsideScope := sorry

/-- `immune`. -/
def ownAbuseAllConduct : OpenQuestion where
  sections := [(.FA, "261.106")]
  question := "§ 261.106(c) says a person who reports his own abuse of a child 'is not immune'. \
    Is he also without immunity for later testifying or assisting the investigation?"
  assumed := "Yes."

theorem ownAbuseAllConduct_settled : Settled ownAbuseAllConduct := sorry

/-- `mayTake`. -/
def methNeedsNoTime : OpenQuestion where
  sections := [(.FA, "262.104")]
  question := "§ 262.104(b) allows taking possession 'under Subsection (a)' for methamphetamine \
    premises. Must there also be no time to obtain a court order?"
  assumed := "Yes."

def methNeedsNoTime_statute : StatuteAnswer methNeedsNoTime where
  citation := "Tex. Fam. Code § 262.104(a)-(b)"
  code := .FA
  sect := "262.104"
  words := "may take possession of a child under Subsection (a) on personal knowledge or information \
    furnished by another"
  holding := "Yes. (b) authorizes a taking only 'under Subsection (a)', and (a) permits a taking without \
    a court order only 'If there is no time to obtain' an order. (b) supplies another ground, \
    not an exemption from that condition."
  changed := false

end CaseLaw

end TxLaw.Rules.FA.ReportImmunityModification
