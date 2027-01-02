import TxLaw.Rules.LA.WorkersCompIncomeBenefits

/-!
# Labor Code §§ 406.123, 408.161, 413.011, 413.031: a contractor's election to
# provide workers' compensation, lifetime income benefits, reimbursement
# policies and medical dispute resolution

Written from the official text as downloaded (current through 2025). Each
definition is named after its section (last three digits) and subdivision:
`s123b`, `s161c`, `s011d`, `s031k`. Money is in cents; the weekly maximum and
minimum are figured from the state average weekly wage (`saww`, § 408.047), with
the rounding of `LA.WorkersCompIncomeBenefits`. `saww` is the figure behind the
maximum and minimum in effect on the date of injury (§§ 408.061(g),
408.062(c)), not the one current when a week is paid.

**Modelled.**

* § 406.123(a)–(h): the written agreements of a general contractor with a
  subcontractor and of a motor carrier with an owner operator, the subcontractor
  with no employees, the oil or gas exception, the deduction of premiums, the
  limit of the employer status, the ten days to file and the administrative
  violation; with the definition of "general contractor" in § 406.121(1).
* § 408.161(a)–(d): the seven injuries in the text for injuries on or after
  September 1, 2023, and (a)(6) and (a)(7) as they read before (H.B. 2468,
  88th Leg., §§ 2, 4, 5); loss of use; the amount, maximum and yearly increase;
  annuities.
* § 413.011(a)–(h): what reimbursement policies, conversion factors, fee
  guidelines, treatment guidelines and disability management rules must and may
  not do; the commissioner's duties to provide evaluation-and-management fees
  (b), to develop expert-testimony fee guidelines (c) and to adopt treatment and
  return-to-work guidelines (e); and (d-4) (in force from January 1, 2011,
  H.B. 473, § 5(a)).
* § 413.031(a)–(k-2), (m), (n): who may have a review, who decides it, the
  defense, what the review organization must do, who pays for it, and the route
  to a hearing and to court, with §§ 413.0311(b), (d) and 413.0312(b)–(e) as far
  as (k) and (k-1) turn on them.

Courts have answered these questions the text leaves open (`CaseLaw`): a
premises owner can be a general contractor (*Entergy v. Summers*, Tex. 2009);
an eligibility determination for lifetime benefits cannot be reopened (*Liberty
Mutual v. Adcock*, Tex. 2013); the benefits run from the day the employee
first became eligible, not from the day disability began (*Mid-Century v.
Texas Workers' Compensation Commission*, Tex. App.—Austin 2006); and the use of
a hand or foot is not lost unless the injury is to that hand or foot, directly
or by extending to it (*Insurance Co. of the State of Pennsylvania v. Muro*,
Tex. 2011).

**Not modelled.** Who is an employee or an independent contractor (§§ 401.012,
406.121(2), 406.122) beyond what § 406.123 asks; what it takes to "provide" the
coverage; the separate election for residential and small commercial building
(§§ 406.141–.146); the chargeback action of § 415.006; the texts of § 406.123(f)–(g)
before September 1, 2005 (the violation was then a Class B one). For § 408.161:
lifetime benefits of first responders (§ 408.1615, from 2023) and the
examinations and suspensions of § 408.0041; the subsequent injury fund
(§ 408.162); the text for injuries before June 17, 2001, when a 2001 amendment
took effect (the 1997, 1999 and 2001 acts are not on disk, so that the current
(a)(1)–(5) and the former (a)(6)–(7) read this way from that day is not checked
against them). For
§ 413.011: (d-1)–(d-3) and (d-6), expired, and the fee contracts allowed before
2011; (d-5) (rulemaking); (i), the division's study of implanted devices and its
recommendations to the legislature, which states no rule for a party; the
permission of (a) to modify documentation requirements; the statement of (b)
that the section does not adopt the Medicare fee schedule, beyond the ban on
factors based solely on the federal ones; the purposes the disability management
rules of (g) are to be designed for, the point in a claim at which they may
require a treatment plan and the factors the commissioner may weigh. For
§ 413.031: repealed (l); the commissioner's rules under (b) notifying claimants
of their rights; in (c), the division's role in payment disputes and its duty to
publish its decisions (only the redaction limit is modelled); the route and the
suit deadline for a fee dispute reviewed before June 1, 2012 (H.B. 2605, 82nd
Leg., § 44); judicial review suits filed before September 1, 2011 (S.B. 809,
§ 6); judicial review of disputes other than fee and medical necessity disputes
(Gov't Code ch. 2001); costs of the State Office
of Administrative Hearings (§ 413.0312(g)–(k)); network disputes under Insurance
Code ch. 1305 and § 504.054. Agency rules and fee schedules are not modelled.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.MedicalDisputesAndLifetimeBenefits

open TxLaw.Rules
open TxLaw.Rules.LA.WorkersCompIncomeBenefits (nearestDollar s061a s062a subjectTo pctOf min_le_max)

/-! ## § 406.123: election to provide coverage -/

/-- § 406.121(1): "'General contractor' means a person who undertakes to procure
the performance of work or a service, either separately or through the use of
subcontractors." And: "The term does not include a motor carrier that provides a
transportation service through the use of an owner operator." Owning the
premises is an input only to show that it changes nothing (*Entergy*,
`CaseLaw.premisesOwner_ruling`). -/
def s121_1 (undertakesToProcure motorCarrierUsingOwnerOperator _ownsPremises : Bool) : Bool :=
  undertakesToProcure && !motorCarrierUsingOwnerOperator

/-- What § 406.123 asks about a general contractor and one subcontractor. -/
structure GcSub where
  /-- "a written agreement under which the general contractor provides workers'
  compensation insurance coverage to the subcontractor and the employees of the
  subcontractor". (a) -/
  coverageAgreement : Bool := false
  /-- "a general contractor has workers' compensation insurance to protect the
  general contractor's employees". (b) -/
  gcHasCoverage : Bool := false
  /-- "in the course and scope of the general contractor's business, the general
  contractor enters into a contract with a subcontractor". (b) -/
  inCourseOfGcBusiness : Bool := true
  /-- How many employees the subcontractor has. (b), (h) -/
  subEmployees : Nat := 0
  /-- The subcontractor "performs work or provides a service for an oil or gas
  well operator". (h) -/
  forOilOrGasWellOperator : Bool := false
  /-- The subcontractor "is an independent contractor" (§ 406.121(2)). (h) -/
  independentContractor : Bool := false
  /-- An agreement "for the deduction of premiums paid in accordance with
  Subsection (d)". (b) -/
  deductionAgreement : Bool := false
  deriving DecidableEq, Repr

/-- § 406.123(a): the parties "may enter into a written agreement" under which
the general contractor provides the coverage. -/
def s123a (c : GcSub) : Bool := c.coverageAgreement

/-- § 406.123(h): "a person who performs work or provides a service for an oil or
gas well operator and who is an independent contractor that has no employees
shall be treated in the same manner as an independent contractor with
employees". -/
def s123h (c : GcSub) : Bool :=
  c.forOilOrGasWellOperator && c.independentContractor && c.subEmployees == 0

/-- § 406.123(b), which (h) displaces ("Notwithstanding Subsection (b)"): the
general contractor "shall be treated as the employer of the subcontractor" when it has coverage for
its own employees, contracts in the course of its business, and the
subcontractor "does not have employees".
**A choice:** (b) states no exception for a subcontractor that has signed a
§ 406.122(b) agreement to assume an employer's responsibilities; none is read
in. See `CaseLaw.noEmployeesAnd122b`. -/
def s123b (c : GcSub) : Bool :=
  !s123h c && c.gcHasCoverage && c.inCourseOfGcBusiness && c.subEmployees == 0

/-- Does the general contractor's coverage reach the subcontractor? By agreement
under (a), or by force of (b). § 406.123(h): the excepted subcontractor "is not
entitled to coverage under the general contractor's workers' compensation
insurance policy unless" the two "enter into an agreement under this section". -/
def coveredByGc (c : GcSub) : Bool := s123a c || s123b c

/-- § 406.123(b): it "may enter into an agreement for the deduction of premiums
paid in accordance with Subsection (d)". -/
def s123bMayDeduct (c : GcSub) : Bool := s123b c && c.deductionAgreement

/-- § 406.123(c): a motor carrier and an owner operator "may enter into a written
agreement under which the motor carrier provides workers' compensation insurance
coverage to the owner operator and the employees of the owner operator". -/
def s123c (writtenAgreement : Bool) : Bool := writtenAgreement

/-- § 406.123(d): when the contractor or carrier elects coverage, "the actual
premiums, based on payroll, that are paid or incurred ... for the coverage may be
deducted from the contract price or other amount owed", "notwithstanding Section
415.006". The most that may be deducted: the premiums, and no more than is owed. -/
def s123d (elected : Bool) (actualPremiums amountOwed : Cents) : Cents :=
  if elected then min actualPremiums amountOwed else 0

/-- (d) for a general contractor: elected under (a), or agreed under (b). -/
def s123dGc (c : GcSub) (actualPremiums amountOwed : Cents) : Cents :=
  s123d (s123a c || s123bMayDeduct c) actualPremiums amountOwed

/-- The law a status is asked about. -/
inductive Purpose where
  | workersCompensation
  | otherLaw
  deriving DecidableEq, Repr

/-- § 406.123(e): "An agreement under this section makes the general contractor
the employer of the subcontractor and the subcontractor's employees only for
purposes of the workers' compensation laws of this state." -/
def s123e (c : GcSub) (p : Purpose) : Bool :=
  c.coverageAgreement && p == .workersCompensation

/-- Is the general contractor the subcontractor's employer for this purpose:
under an agreement (e), or "for the purposes of this subtitle" under (b)? -/
def gcEmploysSub (c : GcSub) (p : Purpose) : Bool :=
  s123e c p || (s123b c && p == .workersCompensation)

/-- Which relation an agreement under this section joins. -/
inductive AgreementKind where
  | generalContractorAndSubcontractor
  | motorCarrierAndOwnerOperator
  deriving DecidableEq, Repr

/-- Where a copy may be filed. -/
inductive Recipient where
  | insuranceCarrier
  | division
  | other
  deriving DecidableEq, Repr

/-- What § 406.123(f)–(g) asks about one agreement. -/
structure Filing where
  /-- "the date on which the contract is executed" -/
  executed : Day
  /-- "the general contractor is a certified self-insurer" -/
  certifiedSelfInsurer : Bool := false
  /-- The day a copy was filed and with whom; `none` if it never was. -/
  filed : Option (Day × Recipient) := none
  deriving DecidableEq, Repr

/-- § 406.123(f): the copy goes to "the general contractor's workers'
compensation insurance carrier", or "with the division" for a certified
self-insurer. -/
def s123fRecipient (certifiedSelfInsurer : Bool) : Recipient :=
  if certifiedSelfInsurer then .division else .insuranceCarrier

/-- § 406.123(f): "not later than the 10th day after the date on which the
contract is executed", carried past a weekend or holiday (Gov't Code
§ 311.014(b)).
**A choice:** "the contract" is the agreement the sentence is about, not some
other contract for the work. See `CaseLaw.whichContract`.
**A choice:** the ten days govern the certified self-insurer's filing with the
division too, though the second sentence states no time of its own. See
`CaseLaw.selfInsurerDeadline`. -/
def s123fDue (holiday : Holidays) (executed : Day) : Day :=
  (executed.plus 10).rollPast fun d => isWeekend d || holiday d

/-- § 406.123(f): was a copy filed with the right recipient in time? -/
def s123fComplied (holiday : Holidays) (f : Filing) : Bool :=
  match f.filed with
  | some (d, r) => r == s123fRecipient f.certifiedSelfInsurer && decide (d ≤ s123fDue holiday f.executed)
  | none => false

/-- § 406.123(g): "A general contractor who enters into an agreement with a
subcontractor under this section commits an administrative violation if the
contractor fails to file a copy of the agreement as required by Subsection (f)."
As of the day `asOf`. A motor carrier is not a general contractor (§ 406.121(1)),
so an agreement under (c) is not within (f) or (g). -/
def s123g (holiday : Holidays) (kind : AgreementKind) (f : Filing) (asOf : Day) : Bool :=
  kind == .generalContractorAndSubcontractor && decide (s123fDue holiday f.executed < asOf)
    && !s123fComplied holiday f

/-! ## § 408.161: lifetime income benefits -/

/-- Where a hand or foot was severed, against the wrist or ankle. -/
inductive Level where
  | notAmputated
  | belowJoint
  | atOrAboveJoint
  deriving DecidableEq, Repr

/-- One hand or foot. -/
structure Extremity where
  /-- Amputation, "at or above the ankle" or "at or above the wrist". -/
  amputation : Level := .notAmputated
  /-- "total and permanent loss of use". (b) -/
  totalPermanentLossOfUse : Bool := false
  /-- The injury is to this hand or foot: direct, or an injury elsewhere that
  does "extend to and impair" it (*Muro*). Injuries elsewhere that only limit its
  use are not enough. Asked only of loss of use; an amputation, at either level,
  is itself an injury to the part. -/
  injuryExtendsToPart : Bool := false
  deriving DecidableEq, Repr

/-- The findings about an injury to the brain, for (a)(6) in both texts. -/
structure Brain where
  /-- "a physically traumatic injury to the brain" -/
  physicallyTraumatic : Bool := false
  /-- "as determined using evidence-based medicine, results in a permanent major
  neurocognitive disorder" -/
  permanentMajorNeurocognitive : Bool := false
  /-- "(A) for which the employee requires occasional supervision in the
  performance of routine daily tasks of self-care" -/
  needsOccasionalSupervision : Bool := false
  /-- "(B) that renders the employee permanently unemployable" -/
  permanentlyUnemployable : Bool := false
  /-- The former text: "resulting in incurable insanity or imbecility". -/
  incurableInsanityOrImbecility : Bool := false
  deriving DecidableEq, Repr

/-- The third degree burns. -/
structure Burns where
  /-- Whole percent of the body covered. -/
  percentOfBody : Nat := 0
  /-- The burns "require grafting". -/
  requireGrafting : Bool := false
  /-- How many hands (0 to 2) have their majority covered.
  **A choice:** "the majority of ... both hands" is read hand by hand, not as the
  majority of the two hands' surface together. See `CaseLaw.majorityOfEach`. -/
  handsMajority : Nat := 0
  /-- How many feet have their majority covered. -/
  feetMajority : Nat := 0
  /-- The majority of the face is covered. -/
  faceMajority : Bool := false
  deriving DecidableEq, Repr

/-- What § 408.161(a) asks about an injured employee. -/
structure Injury where
  /-- The day of the compensable injury, which picks the text. -/
  injuredOn : Day
  /-- "total and permanent loss of sight in both eyes" -/
  sightBothEyes : Bool := false
  leftFoot : Extremity := {}
  rightFoot : Extremity := {}
  leftHand : Extremity := {}
  rightHand : Extremity := {}
  /-- The paralysis results from "an injury to the spine". (a)(5) -/
  spineInjury : Bool := false
  /-- Arms in "permanent and complete paralysis". (a)(5) -/
  armsParalyzed : Nat := 0
  /-- Legs in "permanent and complete paralysis". (a)(5) -/
  legsParalyzed : Nat := 0
  brain : Brain := {}
  burns : Burns := {}
  deriving DecidableEq, Repr

/-- § 408.161(b): "For purposes of Subsection (a), the total and permanent loss
of use of a body part is the loss of that body part." A hand or foot is lost if
severed at or above the joint, or if its use is totally and permanently lost
and the injury is to it: "an employee does not lose the use of a body part,
within the statute's meaning, without some evidence of an injury to that body
part" (*Muro*, `CaseLaw.injuryToEnumeratedPart`). What total loss of use takes,
and whether an injury elsewhere extends to the part, are findings. -/
def s161b (e : Extremity) : Bool :=
  e.amputation == .atOrAboveJoint
    || (e.totalPermanentLossOfUse && (e.injuryExtendsToPart || e.amputation == .belowJoint))

def feetLost (i : Injury) : Nat := (s161b i.leftFoot).toNat + (s161b i.rightFoot).toNat
def handsLost (i : Injury) : Nat := (s161b i.leftHand).toNat + (s161b i.rightHand).toNat

/-- § 408.161(a)(1): "total and permanent loss of sight in both eyes". -/
def s161a1 (i : Injury) : Bool := i.sightBothEyes
/-- (a)(2): "loss of both feet at or above the ankle". -/
def s161a2 (i : Injury) : Bool := feetLost i == 2
/-- (a)(3): "loss of both hands at or above the wrist". -/
def s161a3 (i : Injury) : Bool := handsLost i == 2
/-- (a)(4): "loss of one foot at or above the ankle and the loss of one hand at
or above the wrist". -/
def s161a4 (i : Injury) : Bool := decide (1 ≤ feetLost i) && decide (1 ≤ handsLost i)
/-- (a)(5): "an injury to the spine that results in permanent and complete
paralysis of both arms, both legs, or one arm and one leg". -/
def s161a5 (i : Injury) : Bool :=
  i.spineInjury && (decide (2 ≤ i.armsParalyzed) || decide (2 ≤ i.legsParalyzed)
    || (decide (1 ≤ i.armsParalyzed) && decide (1 ≤ i.legsParalyzed)))
/-- (a)(6), from September 1, 2023: a physically traumatic injury to the brain
that results in a permanent major neurocognitive disorder "(A) for which the
employee requires occasional supervision ...; and (B) that renders the employee
permanently unemployable". Both (A) and (B). -/
def s161a6 (i : Injury) : Bool :=
  i.brain.physicallyTraumatic && i.brain.permanentMajorNeurocognitive
    && i.brain.needsOccasionalSupervision && i.brain.permanentlyUnemployable
/-- (a)(6) before September 1, 2023: "a physically traumatic injury to the brain
resulting in incurable insanity or imbecility". -/
def s161a6Former (i : Injury) : Bool :=
  i.brain.physicallyTraumatic && i.brain.incurableInsanityOrImbecility

/-- (a)(7), first branch, both texts: "third degree burns that cover at least 40
percent of the body and require grafting". -/
def s161a7Body (b : Burns) : Bool := decide (40 ≤ b.percentOfBody) && b.requireGrafting

/-- (a)(7), from September 1, 2023: or third degree burns covering the majority
of "(A) both hands; (B) one hand and one foot; or (C) one hand or one foot and
the face". Grafting is asked only of the first branch.
**A choice:** (C) is (a hand or a foot) and the face. Read the other way, as one
hand, or else one foot with the face, one hand would be enough and (A) and (B)
would add nothing (`other_reading_of_7C`). -/
def s161a7 (i : Injury) : Bool :=
  let b := i.burns
  s161a7Body b
    || decide (2 ≤ b.handsMajority)
    || (decide (1 ≤ b.handsMajority) && decide (1 ≤ b.feetMajority))
    || ((decide (1 ≤ b.handsMajority) || decide (1 ≤ b.feetMajority)) && b.faceMajority)
/-- (a)(7) before September 1, 2023: or the majority of "either both hands or one
hand and the face". -/
def s161a7Former (i : Injury) : Bool :=
  let b := i.burns
  s161a7Body b || decide (2 ≤ b.handsMajority) || (decide (1 ≤ b.handsMajority) && b.faceMajority)

/-- The texts of § 408.161(a) modelled. -/
inductive Text161 where
  /-- Before H.B. 2468, taken to read this way from June 17, 2001. -/
  | before2023
  /-- H.B. 2468 (2023). § 4: it applies to a claim "based on a compensable
  injury that occurs on or after the effective date of this Act". -/
  | from2023
  deriving DecidableEq, Repr

def Text161.since : Text161 → Day
  | .before2023 => date 2001 6 17
  | .from2023 => date 2023 9 1

/-- The text that governs an injury, by the day it occurred; `none` before the
texts modelled. -/
def textFor (injuredOn : Day) : Option Text161 :=
  inForceOn Text161.since [.before2023, .from2023] injuredOn

/-- § 408.161(a)(1)–(7), joined by "or", under one text. -/
def s161aUnder (t : Text161) (i : Injury) : Bool :=
  s161a1 i || s161a2 i || s161a3 i || s161a4 i || s161a5 i ||
  match t with
  | .before2023 => s161a6Former i || s161a7Former i
  | .from2023 => s161a6 i || s161a7 i

/-- § 408.161(a): is the injury one "for" which lifetime income benefits are
paid, under the text in force when it occurred? -/
def s161a (i : Injury) : Option Bool := (textFor i.injuredOn).map (s161aUnder · i)

/-- § 408.161(a): benefits "are paid until the death of the employee". They begin
on the day the employee first had a qualifying condition (*Mid-Century*,
`CaseLaw.accrualDate_ruling`).
**A choice:** the day of death is still paid, as `LA.WorkersCompIncomeBenefits`
reads the like words of §§ 408.121(a)(2) and 408.081(d). See
`CaseLaw.dayOfDeathPaid`. -/
def s161aPaidOn (firstEligible : Day) (death : Option Day) (d : Day) : Bool :=
  decide (firstEligible ≤ d) && match death with
    | some x => decide (d ≤ x)
    | none => true

/-- Once the employee has been determined eligible, does a later recovery end
the benefits? No: there is no procedure to reopen the determination (*Adcock*,
`CaseLaw.eligibilityPermanent_ruling`). The second input is there to show that
it changes nothing. -/
def s161aStillOwed (determinedEligible _laterRegainedUse alive : Bool) : Bool :=
  determinedEligible && alive

/-- § 408.061(e): "A weekly lifetime income benefit may not exceed 100 percent
of the state average weekly wage rounded to the nearest whole dollar." The same
figure as (a)'s. `saww` is the one for the maximum "in effect on the date of
injury", which "is applicable for the entire time that the benefit is payable"
(§ 408.061(g)). -/
def s061e (saww : Cents) : Cents := s061a saww

/-- § 408.161(c): "Subject to Section 408.061, the amount of lifetime income
benefits is equal to 75 percent of the employee's average weekly wage."
**A choice:** the § 408.062 minimum, which is stated for "The minimum weekly
income benefit" at large, is applied too, though (c) names only § 408.061. See
`CaseLaw.minimumReaches`.
`saww` is the figure in effect on the date of injury for both bounds
(§§ 408.061(g), 408.062(c)), however long after the injury the benefit is paid;
`aww` is the employee's average weekly wage. -/
def s161c (saww aww : Cents) : Cents := subjectTo (s062a saww) (s061e saww) (pctOf 75 aww)

/-- § 408.161(c): "Benefits being paid shall be increased at a rate of three
percent a year notwithstanding Section 408.061." The amount after `n` yearly
increases; no maximum is applied to it.
**A choice:** each increase is three percent of the amount then being paid, so
they compound; a fraction of a cent is dropped. See `CaseLaw.increaseCompounds`. -/
def s161cIncreased (start : Cents) : Nat → Cents
  | 0 => start
  | n + 1 => s161cIncreased start n + pctOf 3 (s161cIncreased start n)

/-- The other reading: three percent of the starting amount each year. -/
def s161cSimple (start : Cents) (n : Nat) : Cents := start + n * pctOf 3 start

/-- How many increases have come by day `d`.
**A choice:** one on each anniversary of the day benefits began to accrue. The
text names no day. See `CaseLaw.increaseAnniversary`. -/
def s161cIncreases (accrued d : Day) : Nat :=
  let y := d.ymd.1 - accrued.ymd.1
  if y == 0 then 0 else if plusYears accrued y ≤ d then y else y - 1

/-- The weekly lifetime benefit on day `d`. `saww` stays the date-of-injury
figure (§§ 408.061(g), 408.062(c)): neither `accrued` nor `d` picks it. -/
def s161cOn (saww aww : Cents) (accrued d : Day) : Cents :=
  s161cIncreased (s161c saww aww) (s161cIncreases accrued d)

/-- § 408.161(d): the carrier "may pay lifetime income benefits through an
annuity if the annuity agreement meets the terms and conditions for annuity
agreements adopted by the commissioner by rule". -/
def s161dMayUseAnnuity (meetsAdoptedTerms : Bool) : Bool := meetsAdoptedTerms

/-- § 408.161(d): the annuity "does not relieve the insurance carrier of the
liability ... for ensuring that the lifetime income benefits are paid": what the
carrier still owes of the benefits due. -/
def s161dCarrierOwes (due paidByAnnuity : Cents) : Cents := due - paidByAnnuity

/-! ## § 413.011: reimbursement policies and treatment guidelines -/

/-- § 413.011(a): policies that "reflect the standardized reimbursement
structures found in other health care delivery systems with minimal
modifications ... as necessary to meet occupational injury requirements", and
that adopt the most current methodologies, models, and values or weights of the
Centers for Medicare and Medicaid Services, with their payment policies. -/
structure Policy where
  reflectsStandardizedStructures : Bool
  /-- Each modification of a methodology is minimal and necessary to meet
  occupational injury requirements. -/
  modificationsMinimalAndNecessary : Bool
  /-- "the most current reimbursement methodologies, models, and values or
  weights used by the federal Centers for Medicare and Medicaid Services" -/
  usesMostCurrentCms : Bool
  deriving DecidableEq, Repr

def s011a (p : Policy) : Bool :=
  p.reflectsStandardizedStructures && p.modificationsMinimalAndNecessary && p.usesMostCurrentCms

/-- What a conversion or payment adjustment factor rests on. -/
inductive FactorBasis where
  /-- "based solely on those factors as developed by" the federal Centers -/
  | solelyCmsFactors
  | cmsFactorsAndOthers
  | independentOfCmsFactors
  deriving DecidableEq, Repr

/-- § 413.011(b): factors developed "taking into account economic indicators in
health care and the requirements of Subsection (d)", and "the commissioner may
not adopt conversion factors or other payment adjustment factors based solely
on" the federal ones. -/
def s011b (basis : FactorBasis) (consideredEconomicIndicators consideredSubsectionD : Bool) : Bool :=
  basis != .solelyCmsFactors && consideredEconomicIndicators && consideredSubsectionD

/-- § 413.011(b), second sentence: "The commissioner shall also provide for
reasonable fees for the evaluation and management of care as required by Section
408.025(c) and commissioner rules." Whether that and the rules require a given
fee is part of the findings. -/
def s011bCare (providedFor reasonableAsRequired : Bool) : Bool :=
  providedFor && reasonableAsRequired

/-- § 413.011(c): the section "may not be interpreted in a manner that would
discriminate in the amount or method of payment ... in a manner prohibited by
Section 1451.104, Insurance Code, or as restricting the ability of chiropractors
to serve as treating doctors". May a proposed interpretation be adopted? -/
def s011c (discriminatesAsProhibited restrictsChiropractors : Bool) : Bool :=
  !discriminatesAsProhibited && !restrictsChiropractors

/-- § 413.011(c), second sentence: "The commissioner shall also develop
guidelines relating to fees charged or paid for providing expert testimony
relating to an issue arising under this subtitle." Has the duty been met? -/
def s011cExpert (guidelinesDeveloped : Bool) : Bool := guidelinesDeveloped

/-- What § 413.011(d) asks about a fee guideline. -/
structure FeeGuideline where
  fairAndReasonable : Bool := true
  /-- "designed to ensure the quality of medical care and to achieve effective
  medical cost control" -/
  qualityAndCostControl : Bool := true
  /-- The commissioner considered "the increased security of payment afforded by
  this subtitle". -/
  consideredSecurityOfPayment : Bool := true
  /-- The highest fee the guideline provides for. -/
  fee : Cents
  /-- "the fee charged for similar treatment of an injured individual of an
  equivalent standard of living and paid by that individual or by someone acting
  on that individual's behalf" -/
  comparableFee : Cents
  deriving DecidableEq, Repr

/-- § 413.011(d): fair and reasonable and so designed, and "may not provide for
payment of a fee in excess of" the comparable fee. A fee equal to it is not in
excess. -/
def s011d (g : FeeGuideline) : Bool :=
  g.fairAndReasonable && g.qualityAndCostControl && g.consideredSecurityOfPayment
    && decide (g.fee ≤ g.comparableFee)

/-- Who contracts with a health care provider. -/
inductive Contractor where
  | insuranceCarrier
  | carriersAgent
  | certifiedNetwork
  | other
  deriving DecidableEq, Repr

/-- § 413.011(d-4): "an insurance carrier, an insurance carrier's authorized
agent, or a network certified under Chapter 1305, Insurance Code, arranging for
non-network services or out-of-network services under Section 1305.006 ... may
continue to contract with a health care provider ... for fees that exceed the
fees adopted by the division". In force from January 1, 2011 (`none` before).
`arranging` says the contract arranges such services.
**A choice:** "arranging for ..." describes the network only, the last of the
three. See `CaseLaw.arrangingScope`. -/
def s011d4 (on : Day) (who : Contractor) (arranging : Bool) : Option Bool :=
  if on < date 2011 1 1 then none
  else some (match who with
    | .insuranceCarrier | .carriersAgent => true
    | .certifiedNetwork => arranging
    | .other => false)

/-- What § 413.011(e), first sentence, names. -/
inductive Instrument where
  | treatmentGuidelines
  | returnToWorkGuidelines
  | individualTreatmentProtocols
  deriving DecidableEq, Repr

/-- § 413.011(e), first sentence: "The commissioner by rule shall adopt treatment
guidelines and return-to-work guidelines and may adopt individual treatment
protocols." Both kinds of guideline are required; protocols are not. -/
def s011eAdopt (adoptedByRule : List Instrument) : Bool :=
  adoptedByRule.contains .treatmentGuidelines && adoptedByRule.contains .returnToWorkGuidelines

/-- § 413.011(e), second sentence: "Treatment guidelines and protocols must be
evidence-based, scientifically valid, and outcome-focused and designed to reduce
excessive or inappropriate medical care while safeguarding necessary medical
care." -/
structure TreatmentGuideline where
  evidenceBased : Bool
  scientificallyValid : Bool
  outcomeFocused : Bool
  reducesExcessiveSafeguardsNecessary : Bool
  deriving DecidableEq, Repr

def s011e (g : TreatmentGuideline) : Bool :=
  g.evidenceBased && g.scientificallyValid && g.outcomeFocused
    && g.reducesExcessiveSafeguardsNecessary

/-- § 413.011(e), last sentence: "Treatment may not be denied solely on the basis
that the treatment for the compensable injury in question is not specifically
addressed by the treatment guidelines." Is a denial barred? -/
def s011eDenialBarred (notSpecificallyAddressed anyOtherBasis : Bool) : Bool :=
  notSpecificallyAddressed && !anyOtherBasis

/-- § 413.011(f): "In addition to complying with the requirements of Subsection
(e)", medical policies or guidelines must be (1), (2) "and" (3). -/
structure MedicalPolicy where
  compliesWithE : Bool
  /-- (1) "designed to ensure the quality of medical care and to achieve
  effective medical cost control" -/
  qualityAndCostControl : Bool
  /-- (2) "designed to enhance a timely and appropriate return to work" -/
  returnToWork : Bool
  /-- (3) "consistent with Sections 413.013, 413.020, 413.052, and 413.053" -/
  consistentWithCitedSections : Bool
  deriving DecidableEq, Repr

def s011f (p : MedicalPolicy) : Bool :=
  p.compliesWithE && p.qualityAndCostControl && p.returnToWork && p.consistentWithCitedSections

/-- § 413.011(g): disability management applies to a claim the commissioner by
rule identifies; the rules "do not apply to claims subject to workers'
compensation health care networks under Chapter 1305, Insurance Code". -/
def s011g (identifiedByRule inNetwork : Bool) : Bool := identifiedByRule && !inNetwork

/-- § 413.011(h): "A dispute involving a treatment plan required under Subsection
(g) may be appealed to an independent review organization". -/
def s011h (planRequired disputeInvolvesPlan : Bool) : Bool := planRequired && disputeInvolvesPlan

/-! ## § 413.031: medical dispute resolution -/

/-- § 413.031(a)(1)–(4): what has happened to a health care provider. -/
inductive ProviderEvent where
  /-- (1) "denied payment or paid a reduced amount for the medical service
  rendered" -/
  | deniedOrReducedPayment
  /-- (2) "denied authorization for the payment for the service requested or
  performed if authorization is required or allowed by this subtitle or
  commissioner rules" -/
  | deniedAuthorization (requiredOrAllowed : Bool)
  /-- (3) "ordered by the commissioner to refund a payment received" -/
  | orderedToRefund
  /-- (4) "ordered to make a payment that was refused or reduced for a medical
  service rendered" -/
  | orderedToPay
  | none
  deriving DecidableEq, Repr

/-- § 413.031(a): "A party, including a health care provider, is entitled to a
review". -/
def s031a : ProviderEvent → Bool
  | .deniedOrReducedPayment | .orderedToRefund | .orderedToPay => true
  | .deniedAuthorization r => r
  | .none => false

/-- § 413.031(b), first sentence: "A health care provider who submits a charge in
excess of the fee guidelines or treatment policies is entitled to a review ... to
determine if reasonable medical justification exists for the deviation." -/
def s031bProvider (charge guidelineFee : Cents) (exceedsTreatmentPolicies : Bool) : Bool :=
  decide (guidelineFee < charge) || exceedsTreatmentPolicies

/-- § 413.031(b), second sentence: "A claimant is entitled to a review of a
medical service for which preauthorization is sought by the health care provider
and denied by the insurance carrier." -/
def s031bClaimant (preauthSoughtByProvider deniedByCarrier : Bool) : Bool :=
  preauthSoughtByProvider && deniedByCarrier

/-- § 413.031(c): the division publishes its medical dispute decisions, and
"shall redact only that information necessary to prevent identification of the
injured worker". May an item be redacted? -/
def s031cMayRedact (necessaryToPreventIdentification : Bool) : Bool :=
  necessaryToPreventIdentification

/-- What § 413.031(d)–(f) asks about a dispute over medical necessity. -/
structure Necessity where
  /-- "a health care service requiring preauthorization under Section 413.014 or
  commissioner rules under that section" -/
  requiresPreauthorization : Bool := false
  /-- The service is under "Section 413.011(g)". -/
  treatmentPlan : Bool := false
  /-- "a claimant has paid for medical services and seeks reimbursement" (f) -/
  claimantPaidSeeksReimbursement : Bool := false
  /-- "a health care service provided under this chapter or Chapter 408" (e) -/
  underChapter408or413 : Bool := true
  deriving DecidableEq, Repr

/-- (d) reaches the dispute. -/
def s031dApplies (n : Necessity) : Bool := n.requiresPreauthorization || n.treatmentPlan
/-- (e): "Except as provided by Subsections (d), (f), and (m)". -/
def s031eApplies (n : Necessity) : Bool :=
  n.underChapter408or413 && !s031dApplies n && !n.claimantPaidSeeksReimbursement
/-- (f): "The commissioner by rule shall specify the appropriate dispute
resolution process". -/
def s031fApplies (n : Necessity) : Bool := n.claimantPaidSeeksReimbursement

/-- Where the review goes. -/
inductive Route where
  /-- "an independent review organization under Chapter 4202, Insurance Code" -/
  | reviewOrganization
  /-- the process "the commissioner by rule" specifies -/
  | processByRule
  | notStated
  deriving DecidableEq, Repr

/-- § 413.031(d)–(f). The route where no alternate process under (n) applies:
this does not ask whether a rule has provided one for a service "costing less
than the cost of a review" (`s031nEligible`), and neither do `s031deDefense`,
`s031g` and `s031m`, which follow it.
**A choice:** when the claimant has paid for a service that needed
preauthorization, (d) and (f) both speak (`d_and_f_overlap`); the more specific
(f) is followed (Gov't Code § 311.026(b)). See `CaseLaw.claimantPaidRoute`. -/
def reviewRoute (n : Necessity) : Route :=
  if s031fApplies n then .processByRule
  else if s031dApplies n || s031eApplies n then .reviewOrganization
  else .notStated

/-- § 413.031(d) and (e), last sentences: "It is a defense for the insurance
carrier if the carrier timely complies with the decision of the independent
review organization." -/
def s031deDefense (n : Necessity) (carrierTimelyComplied : Bool) : Bool :=
  reviewRoute n == .reviewOrganization && carrierTimelyComplied

/-- § 413.031(e-1): the organization "shall consider" the division's policies and
guidelines under § 413.011, and if its decision is contrary to them "must
indicate in the decision the specific basis for its divergence". -/
def s031e1 (considered contrary basisIndicated : Bool) : Bool :=
  considered && (!contrary || basisIndicated)

/-- § 413.031(e-2): an organization that uses doctors "may only use doctors
licensed to practice in this state". -/
def s031e2 (licensedInTexas : Bool) : Bool := licensedInTexas

/-- The reviewing doctor. -/
inductive Reviewer where
  | dentist
  | chiropractor
  | otherDoctor
  deriving DecidableEq, Repr

/-- The service under review. -/
inductive ServiceKind where
  | dental
  | chiropractic
  | other
  deriving DecidableEq, Repr

/-- § 413.031(e-3): the section a reviewer "is subject to". A dentist or
chiropractor is named only for a service of the same kind. -/
def s031e3 : Reviewer → ServiceKind → Option (Code × String)
  | .otherDoctor, _ => some (.LA, "408.0043")
  | .dentist, .dental => some (.LA, "408.0044")
  | .chiropractor, .chiropractic => some (.LA, "408.0045")
  | _, _ => none

/-- § 413.031(g): in a review under (d) or (e), the organization "may request
that the commissioner order an examination by a designated doctor". -/
def s031g (n : Necessity) : Bool := reviewRoute n == .reviewOrganization

/-- Who might bear the cost of a review. -/
inductive Payer where
  | insuranceCarrier
  | healthCareProvider
  | employee
  deriving DecidableEq, Repr

/-- What § 413.031(h)–(j) and (n) ask about the cost of a review. -/
structure CostCase where
  /-- (h)(1): "a request for health care services that require preauthorization
  under Section 413.014 or commissioner rules under that section" -/
  preauthorizationRequest : Bool := false
  /-- (h)(2): "a treatment plan under Section 413.011(g) or commissioner rules
  under that section" -/
  treatmentPlan : Bool := false
  /-- The dispute is resolved by the alternate process of (n). -/
  alternateProcess : Bool := false
  nonprevailing : Payer
  deriving DecidableEq, Repr

/-- (h): the carrier pays, whoever prevails. -/
def s031h (c : CostCase) : Bool := c.preauthorizationRequest || c.treatmentPlan

/-- § 413.031(j): "Notwithstanding Subsections (h) and (i), an employee may not
be required to pay any portion of the cost of a review." -/
def s031j : Option Payer → Option Payer
  | some .employee => none
  | p => p

/-- Who must pay: under (n) "the nonprevailing party"; otherwise the carrier
under (h), and "Except as provided by Subsection (h)" the nonprevailing party
under (i). `none`: the text names no one.
**A choice:** when a dispute within (h) goes to the alternate process, (h) names
the carrier and (n) the nonprevailing party, and neither yields in words; (n),
stated for that process in particular, is followed (Gov't Code § 311.026(b)).
See `CaseLaw.costInAlternateProcess`.
**A choice:** (j) is applied to the (n) process too: its ban is unqualified,
though its "notwithstanding" lists only (h) and (i). See
`CaseLaw.employeeInAlternateProcess`. -/
def reviewCostPayer (c : CostCase) : Option Payer :=
  s031j (some (if !c.alternateProcess && s031h c then .insuranceCarrier else c.nonprevailing))

/-- The other reading: (h) governs whatever process resolves the dispute. -/
def reviewCostPayerHFirst (c : CostCase) : Option Payer :=
  s031j (some (if s031h c then .insuranceCarrier else c.nonprevailing))

/-- The two kinds of dispute (k) sends to a hearing. -/
inductive DisputeKind where
  /-- "an appeal of an independent review organization decision regarding
  determination of the medical necessity" (§ 413.0311(a)) -/
  | medicalNecessity
  /-- "a medical fee dispute" (§ 413.0312(a)) -/
  | medicalFee
  deriving DecidableEq, Repr

/-- What comes after the review. -/
inductive Hearing where
  /-- The dispute was resolved: no hearing. -/
  | notNeeded
  /-- A contested case hearing by an administrative law judge in the manner of
  ch. 410, subch. D, without a benefit review conference first (§ 413.0311(b)). -/
  | under4130311
  /-- A benefit review conference, then arbitration or a hearing at the State
  Office of Administrative Hearings (§ 413.0312). -/
  | under4130312
  /-- A fee dispute reviewed before June 1, 2012: former law, not modelled. -/
  | formerLaw
  deriving DecidableEq, Repr

/-- § 413.031(k): a party to a dispute "that remains unresolved after a review
... is entitled to a hearing under Section 413.0311 or 413.0312, as applicable".
`divisionReviewOn` is the day of the division's review of a fee dispute. -/
def s031k (kind : DisputeKind) (unresolved : Bool) (divisionReviewOn : Day) : Hearing :=
  if !unresolved then .notNeeded
  else match kind with
    | .medicalNecessity => .under4130311
    | .medicalFee => if divisionReviewOn < date 2012 6 1 then .formerLaw else .under4130312

/-- The steps of a fee dispute after the benefit review conference. -/
inductive FeeStep where
  | resolved
  | arbitration
  | soahHearing
  deriving DecidableEq, Repr

/-- § 413.0312(c)–(e): at the conference the parties may not settle on "fees that
are inconsistent with any applicable fee guidelines"; if issues remain they may
elect arbitration, and "If arbitration is not elected" a party is entitled to a
hearing at the State Office of Administrative Hearings. -/
def s0312 (agreedAtConference agreementFollowsGuidelines electArbitration : Bool) : FeeStep :=
  if agreedAtConference && agreementFollowsGuidelines then .resolved
  else if electArbitration then .arbitration
  else .soahHearing

/-- § 413.031(k-1): "A party who has exhausted all administrative remedies ...
and who is aggrieved by a final decision of the division or the State Office of
Administrative Hearings may seek judicial review". -/
def s031k1Available (exhaustedRemedies aggrievedByFinalDecision : Bool) : Bool :=
  exhaustedRemedies && aggrievedByFinalDecision

/-- The 45th day after the deemed mailing, which is "the fifth day after" the
decision; the last day is carried past a weekend or holiday (Gov't Code
§ 311.014(b)).
**A choice:** the deemed mailing day is not itself carried past a weekend or
holiday: it is read as a date the statute fixes, not as "the last day of any
period" under § 311.014(b). See `CaseLaw.mailingDayNotRolled`. -/
def fortyFifthAfterMailing (holiday : Holidays) (decision : Day) : Day :=
  ((decision.plus 5).plus 45).rollPast fun d => isWeekend d || holiday d

/-- The other reading: the mailing day rolls too, and the 45 days run from the
day it rolls to. -/
def fortyFifthAfterRolledMailing (holiday : Holidays) (decision : Day) : Day :=
  let closed := fun d => isWeekend d || holiday d
  (((decision.plus 5).rollPast closed).plus 45).rollPast closed

/-- § 413.031(k-1), medical fee dispute: suit "not later than the 45th day after
the date on which the State Office of Administrative Hearings mailed the party
the notification of the decision", the mailing date being the fifth day after the
decision was issued. Is a suit filed on `filed` in time? `divisionReviewOn` is
the day of the division's review, as in `s031k`. `none` for a suit filed before
September 1, 2011, which former law governs (S.B. 809, § 6), and for a dispute
reviewed before June 1, 2012.
**A choice:** H.B. 2605 § 44 leaves the appeal of a fee dispute reviewed before
June 1, 2012 under the law in effect before September 1, 2011, which stated no
45 days, while S.B. 809 § 6 applies its change, the 45 days, to every suit filed
from September 1, 2011. For a dispute reviewed early and sued on later, no
answer is given rather than the 45 days applied. See
`CaseLaw.deadlineForEarlyReview`. -/
def s031k1Fee (holiday : Holidays) (divisionReviewOn soahIssued filed : Day) : Option Bool :=
  if filed < date 2011 9 1 || divisionReviewOn < date 2012 6 1 then none
  else some (decide (filed ≤ fortyFifthAfterMailing holiday soahIssued))

/-- § 413.0311(d), medical necessity: suit "not later than the 45th day after the
date on which the division mailed the party the decision of the administrative
law judge", the mailing date being the fifth day after that decision "was filed
with the division". -/
def s0311d (holiday : Holidays) (filedWithDivision filed : Day) : Option Bool :=
  if filed < date 2011 9 1 then none
  else some (decide (filed ≤ fortyFifthAfterMailing holiday filedWithDivision))

/-- A participant. -/
inductive Actor where
  | claimant
  | healthCareProvider
  | insuranceCarrier
  | division
  | department
  deriving DecidableEq, Repr

/-- § 413.031(k-2): "The division and the department are not considered to be
parties to the medical dispute for purposes of Subsections (k) and (k-1)." -/
def s031k2Party : Actor → Bool
  | .division | .department => false
  | _ => true

/-- § 413.031(m): "The decision of an independent review organization under
Subsection (d) is binding during the pendency of a dispute." -/
def s031m (n : Necessity) (disputePending : Bool) : Bool :=
  s031dApplies n && reviewRoute n == .reviewOrganization && disputePending

/-- § 413.031(n): the commissioner may prescribe an alternate process for
disputes over services "costing less than the cost of a review" by an
independent review organization. -/
def s031nEligible (serviceCost reviewCost : Cents) : Bool := decide (serviceCost < reviewCost)

/-! ## Every section read -/

def cites : List (Code × String) :=
  [(.LA, "406.121"), (.LA, "406.122"), (.LA, "406.123"), (.LA, "406.144"), (.LA, "406.145"),
   (.LA, "415.006"), (.LA, "408.0041"), (.LA, "408.025"), (.LA, "408.0043"), (.LA, "408.0044"), (.LA, "408.0045"),
   (.LA, "408.047"), (.LA, "408.061"), (.LA, "408.062"), (.LA, "408.081"), (.LA, "408.082"), (.LA, "408.161"),
   (.LA, "408.1615"), (.LA, "408.162"), (.LA, "413.011"), (.LA, "413.012"), (.LA, "413.013"),
   (.LA, "413.014"), (.LA, "413.031"), (.LA, "413.0311"), (.LA, "413.0312"), (.LA, "413.032"),
   (.LA, "413.053"), (.GV, "311.014"), (.GV, "311.026")]

#guard citesExist cites

/-! ## Worked examples -/

#guard s121_1 true false true && !s121_1 true true false && !s121_1 false false true

/-- A subcontractor with no employees and no agreement. -/
def soloSub : GcSub := { gcHasCoverage := true }
/-- The same, working for a well operator as an independent contractor. -/
def oilfieldSub : GcSub := { soloSub with forOilOrGasWellOperator := true, independentContractor := true }

#guard coveredByGc soloSub && !coveredByGc oilfieldSub
#guard coveredByGc { oilfieldSub with coverageAgreement := true }
#guard !s123b { soloSub with subEmployees := 1 } && !s123b { soloSub with gcHasCoverage := false }
#guard s123a { coverageAgreement := true, subEmployees := 4 }
#guard s123dGc soloSub 900_00 5_000_00 = 0
#guard s123dGc { soloSub with deductionAgreement := true } 900_00 5_000_00 = 900_00
#guard s123d (s123c true) 900_00 500_00 = 500_00
#guard s123e { coverageAgreement := true } .workersCompensation && !s123e { coverageAgreement := true } .otherLaw
#guard gcEmploysSub soloSub .workersCompensation && !gcEmploysSub soloSub .otherLaw

-- Tuesday 2 March 2027 + 10 is Friday 12 March; Wednesday 3 March + 10 is a Saturday.
#guard s123fDue noHolidays (date 2027 3 2) = date 2027 3 12
#guard s123fDue noHolidays (date 2027 3 3) = date 2027 3 15
#guard s123fRecipient true = .division && s123fRecipient false = .insuranceCarrier
#guard s123fComplied noHolidays
  { executed := date 2027 3 2, filed := some (date 2027 3 12, .insuranceCarrier) }
#guard !s123fComplied noHolidays
  { executed := date 2027 3 2, certifiedSelfInsurer := true,
    filed := some (date 2027 3 12, .insuranceCarrier) }
#guard !s123g noHolidays .generalContractorAndSubcontractor { executed := date 2027 3 2 } (date 2027 3 12)
#guard s123g noHolidays .generalContractorAndSubcontractor { executed := date 2027 3 2 } (date 2027 3 13)
#guard !s123g noHolidays .motorCarrierAndOwnerOperator { executed := date 2027 3 2 } (date 2027 6 1)

def burnedHandAndFoot (d : Day) : Injury :=
  { injuredOn := d, burns := { handsMajority := 1, feetMajority := 1 } }

#guard s161a (burnedHandAndFoot (date 2023 9 1)) = some true
#guard s161a (burnedHandAndFoot (date 2023 8 31)) = some false
#guard s161a (burnedHandAndFoot (date 2001 6 16)) = none
#guard s161b { amputation := .atOrAboveJoint }
#guard s161b { totalPermanentLossOfUse := true, injuryExtendsToPart := true }
#guard !s161b { totalPermanentLossOfUse := true }
#guard !s161b { amputation := .belowJoint }
#guard s161b { amputation := .belowJoint, totalPermanentLossOfUse := true }

def noLoss : Injury := { injuredOn := date 2026 5 1 }
def usedUp : Extremity := { totalPermanentLossOfUse := true, injuryExtendsToPart := true }
/-- Use lost through injuries elsewhere that do not extend to the part. -/
def unreached : Extremity := { totalPermanentLossOfUse := true }

#guard s161a noLoss = some false
#guard s161a1 { noLoss with sightBothEyes := true }
#guard s161a2 { noLoss with leftFoot := usedUp, rightFoot := { amputation := .atOrAboveJoint } }
#guard !s161a2 { noLoss with leftFoot := usedUp }
#guard s161a3 { noLoss with leftHand := usedUp, rightHand := usedUp }
#guard s161a4 { noLoss with leftFoot := usedUp, leftHand := usedUp }
-- *Muro*: hip and shoulder injuries that end the use of both feet and the right
-- hand without extending to them do not qualify.
#guard s161a { noLoss with leftFoot := unreached, rightFoot := unreached, rightHand := unreached }
  = some false
#guard s161a { noLoss with leftFoot := usedUp, rightFoot := usedUp } = some true
#guard s161a5 { noLoss with spineInjury := true, armsParalyzed := 1, legsParalyzed := 1 }
#guard !s161a5 { noLoss with spineInjury := true, armsParalyzed := 1 }
#guard !s161a5 { noLoss with legsParalyzed := 2 }

def supervised : Brain :=
  { physicallyTraumatic := true, permanentMajorNeurocognitive := true,
    needsOccasionalSupervision := true, permanentlyUnemployable := true }

#guard s161a6 { noLoss with brain := supervised }
#guard !s161a6 { noLoss with brain := { supervised with permanentlyUnemployable := false } }
#guard !s161a6Former { noLoss with brain := supervised }
#guard s161a6Former { noLoss with brain := { physicallyTraumatic := true, incurableInsanityOrImbecility := true } }
#guard s161a7 { noLoss with burns := { percentOfBody := 40, requireGrafting := true } }
#guard !s161a7 { noLoss with burns := { percentOfBody := 39, requireGrafting := true } }
#guard !s161a7 { noLoss with burns := { percentOfBody := 80 } }
#guard s161a7 { noLoss with burns := { feetMajority := 1, faceMajority := true } }
#guard !s161a7Former { noLoss with burns := { feetMajority := 1, faceMajority := true } }

#guard s161aPaidOn (date 2026 5 1) none (date 2026 5 1)
#guard !s161aPaidOn (date 2026 5 1) none (date 2026 4 30)
#guard s161aPaidOn (date 2026 5 1) (some (date 2030 1 1)) (date 2030 1 1)
#guard !s161aPaidOn (date 2026 5 1) (some (date 2030 1 1)) (date 2030 1 2)
#guard s161aStillOwed true true true && !s161aStillOwed true false false

-- A made-up state average weekly wage of $1,000.
#guard s061e 1_000_00 = 1_000_00
#guard s161c 1_000_00 800_00 = 600_00
#guard s161c 1_000_00 2_000_00 = 1_000_00
#guard s161c 1_000_00 100_00 = 150_00
#guard s161cIncreased 1_000_00 2 = 1_060_90 && s161cSimple 1_000_00 2 = 1_060_00
#guard s161cIncreases (date 2020 3 15) (date 2023 3 14) = 2
#guard s161cIncreases (date 2020 3 15) (date 2023 3 15) = 3
#guard s161cOn 1_000_00 2_000_00 (date 2020 3 15) (date 2021 3 15) = 1_030_00
#guard s161dMayUseAnnuity true && s161dCarrierOwes 600_00 450_00 = 150_00

#guard s011a ⟨true, true, true⟩ && !s011a ⟨true, true, false⟩
#guard s011b .cmsFactorsAndOthers true true && !s011b .solelyCmsFactors true true
#guard s011c false false && !s011c false true
#guard s011bCare true true && !s011bCare false false && !s011bCare true false
#guard s011cExpert true && !s011cExpert false
#guard s011eAdopt [.treatmentGuidelines, .returnToWorkGuidelines]
#guard !s011eAdopt [.treatmentGuidelines, .individualTreatmentProtocols]
#guard !s011eAdopt [.returnToWorkGuidelines]
#guard s011d { fee := 100_00, comparableFee := 100_00 }
#guard !s011d { fee := 100_01, comparableFee := 100_00 }
#guard s011d4 (date 2010 12 31) .insuranceCarrier true = none
#guard s011d4 (date 2011 1 1) .insuranceCarrier false = some true
#guard s011d4 (date 2011 1 1) .certifiedNetwork false = some false
#guard s011e ⟨true, true, true, true⟩ && !s011e ⟨false, true, true, true⟩
#guard s011eDenialBarred true false && !s011eDenialBarred true true
#guard s011f ⟨true, true, true, true⟩ && !s011f ⟨true, true, false, true⟩
#guard s011g true false && !s011g true true
#guard s011h true true && !s011h false true

#guard s031a .deniedOrReducedPayment && !s031a (.deniedAuthorization false)
#guard s031bProvider 120_00 100_00 false && !s031bProvider 100_00 100_00 false
#guard s031bClaimant true true && !s031bClaimant false true
#guard s031cMayRedact true && !s031cMayRedact false
#guard reviewRoute { requiresPreauthorization := true } = .reviewOrganization
#guard reviewRoute {} = .reviewOrganization
#guard reviewRoute { claimantPaidSeeksReimbursement := true } = .processByRule
#guard reviewRoute { underChapter408or413 := false } = .notStated
#guard s031deDefense {} true && !s031deDefense {} false
#guard s031e1 true true true && !s031e1 true true false && s031e1 true false false
#guard s031e2 true && !s031e2 false
#guard s031e3 .dentist .dental = some (.LA, "408.0044") && s031e3 .dentist .other = none
#guard s031g {} && !s031g { claimantPaidSeeksReimbursement := true }
#guard reviewCostPayer { preauthorizationRequest := true, nonprevailing := .healthCareProvider }
  = some .insuranceCarrier
#guard reviewCostPayer { nonprevailing := .healthCareProvider } = some .healthCareProvider
#guard reviewCostPayer { nonprevailing := .employee } = none
#guard reviewCostPayer { alternateProcess := true, nonprevailing := .healthCareProvider }
  = some .healthCareProvider
-- An (h) dispute in the alternate process: the two readings part.
#guard reviewCostPayer
  { preauthorizationRequest := true, alternateProcess := true, nonprevailing := .healthCareProvider }
  = some .healthCareProvider
#guard reviewCostPayerHFirst
  { preauthorizationRequest := true, alternateProcess := true, nonprevailing := .healthCareProvider }
  = some .insuranceCarrier
#guard reviewCostPayer
  { treatmentPlan := true, alternateProcess := true, nonprevailing := .employee } = none
#guard s031k .medicalNecessity true (date 2010 1 1) = .under4130311
#guard s031k .medicalFee true (date 2012 5 31) = .formerLaw
#guard s031k .medicalFee true (date 2012 6 1) = .under4130312
#guard s031k .medicalFee false (date 2027 1 4) = .notNeeded
#guard s0312 true true false = .resolved && s0312 true false false = .soahHearing
#guard s0312 false false true = .arbitration
#guard s031k1Available true true && !s031k1Available false true
-- Issued Monday 1 March 2027: deemed mailed 6 March, and the 45th day after is 20 April.
#guard fortyFifthAfterMailing noHolidays (date 2027 3 1) = date 2027 4 20
#guard s031k1Fee noHolidays (date 2027 1 4) (date 2027 3 1) (date 2027 4 20) = some true
#guard s031k1Fee noHolidays (date 2027 1 4) (date 2027 3 1) (date 2027 4 21) = some false
-- The division's review on either side of June 1, 2012.
#guard s031k1Fee noHolidays (date 2012 5 31) (date 2013 3 1) (date 2013 6 3) = none
#guard s031k1Fee noHolidays (date 2012 6 1) (date 2013 3 1) (date 2013 6 3) = some false
-- Mailing rolled from Saturday 6 March to Monday 8 March would give 22 April.
#guard fortyFifthAfterRolledMailing noHolidays (date 2027 3 1) = date 2027 4 22
#guard s0311d noHolidays (date 2027 3 5) (date 2027 4 26) = some true -- the 45th day is a Saturday
#guard s0311d noHolidays (date 2011 5 2) (date 2011 6 1) = none
#guard s031k2Party .claimant && !s031k2Party .division
#guard s031m { requiresPreauthorization := true } true && !s031m {} true
#guard s031nEligible 300_00 650_00 && !s031nEligible 650_00 650_00

/-! ## Statements and proofs -/

/-- (b) never applies to the oil or gas subcontractor that (h) takes out: such a
subcontractor is covered only by agreement. -/
theorem oilfield_needs_agreement (c : GcSub) (h : s123h c = true) :
    coveredByGc c = c.coverageAgreement := by
  simp [coveredByGc, s123a, s123b, h]

/-- The employer status never reaches outside the workers' compensation laws. -/
theorem employer_only_for_compensation (c : GcSub) : gcEmploysSub c .otherLaw = false := by
  simp [gcEmploysSub, s123e]

/-- The deduction never exceeds the premiums or what is owed. -/
theorem deduction_bounded (e : Bool) (p owed : Cents) : s123d e p owed ≤ p ∧ s123d e p owed ≤ owed := by
  unfold s123d; split
  · exact ⟨Nat.min_le_left _ _, Nat.min_le_right _ _⟩
  · exact ⟨Nat.zero_le _, Nat.zero_le _⟩

/-- The filing day is never before the tenth day after execution. -/
theorem due_not_early (holiday : Holidays) (e : Day) : e.plus 10 ≤ s123fDue holiday e :=
  Day.le_rollPast _ _ _

/-- (b): loss of use of an injured part and amputation at the joint count alike. -/
theorem loss_of_use_is_loss :
    s161b { totalPermanentLossOfUse := true, injuryExtendsToPart := true }
      = s161b { amputation := .atOrAboveJoint } := by decide

/-- *Muro*: a part neither severed nor reached by the injury is not lost, whatever
has become of its use. -/
theorem unreached_part_not_lost (e : Extremity) (ha : e.amputation = .notAmputated)
    (h : e.injuryExtendsToPart = false) : s161b e = false := by
  simp [s161b, ha, h]

/-- The 2023 text of (a)(7) reaches every burn the former one did. -/
theorem burns_former_within_current (i : Injury) (h : s161a7Former i = true) : s161a7 i = true := by
  simp only [s161a7Former, s161a7, Bool.or_eq_true, Bool.and_eq_true] at *
  rcases h with (h | h) | h
  · exact .inl (.inl (.inl h))
  · exact .inl (.inl (.inr h))
  · exact .inr ⟨.inl h.1, h.2⟩

/-- Neither text of (a)(6) contains the other. -/
theorem brain_texts_differ :
    (∃ i, s161a6 i = true ∧ s161a6Former i = false) ∧
    (∃ i, s161a6Former i = true ∧ s161a6 i = false) :=
  ⟨⟨{ noLoss with brain := supervised }, by decide⟩,
   ⟨{ noLoss with brain := { physicallyTraumatic := true, incurableInsanityOrImbecility := true } },
    by decide⟩⟩

/-- Reading (C) as one hand, or else one foot with the face, would make (A) and
(B) surplus: either already has a hand. -/
theorem other_reading_of_7C (hands feet : Nat) (face : Bool)
    (h : 2 ≤ hands ∨ (1 ≤ hands ∧ 1 ≤ feet)) : 1 ≤ hands ∨ (1 ≤ feet ∧ face = true) := by
  left; omega

/-- Before any increase the benefit is within the maximum and minimum. -/
theorem start_within_bounds (saww aww : Cents) :
    s062a saww ≤ s161c saww aww ∧ s161c saww aww ≤ s061e saww := by
  have h := min_le_max saww
  have hlo : s062a saww ≤ s061a saww := Nat.le_trans h.1 h.2
  exact ⟨Nat.le_max_left _ _, Nat.max_le.mpr ⟨hlo, Nat.min_le_right _ _⟩⟩

/-- An increase never lowers the benefit. -/
theorem increase_monotone (start : Cents) (n : Nat) :
    s161cIncreased start n ≤ s161cIncreased start (n + 1) := Nat.le_add_right _ _

theorem increased_ge_start (start : Cents) (n : Nat) : start ≤ s161cIncreased start n := by
  induction n with
  | zero => exact Nat.le_refl _
  | succ n ih => exact Nat.le_trans ih (increase_monotone _ _)

/-- Compounding never pays less than the simple reading. -/
theorem compound_ge_simple (start : Cents) (n : Nat) : s161cSimple start n ≤ s161cIncreased start n := by
  induction n with
  | zero => simp [s161cSimple, s161cIncreased]
  | succ n ih =>
    have h : pctOf 3 start ≤ pctOf 3 (s161cIncreased start n) :=
      Nat.div_le_div_right (Nat.mul_le_mul_right 3 (increased_ge_start start n))
    have e : s161cSimple start (n + 1) = s161cSimple start n + pctOf 3 start := by
      simp only [s161cSimple, Nat.succ_mul]; exact (Nat.add_assoc _ _ _).symm
    rw [e]; exact Nat.add_le_add ih h

/-- "notwithstanding Section 408.061": the increased benefit passes the maximum. -/
theorem increase_passes_maximum :
    s061e 1_000_00 < s161cIncreased (s161c 1_000_00 2_000_00) 1 := by decide

/-- A later recovery changes nothing. -/
theorem recovery_does_not_end (d a : Bool) : s161aStillOwed d true a = s161aStillOwed d false a := rfl

/-- (d) and (f) can both reach one dispute. -/
theorem d_and_f_overlap : ∃ n, s031dApplies n = true ∧ s031fApplies n = true :=
  ⟨{ requiresPreauthorization := true, claimantPaidSeeksReimbursement := true }, by decide⟩

/-- (e) never overlaps (d) or (f). -/
theorem e_excepts_d_and_f (n : Necessity) (h : s031eApplies n = true) :
    s031dApplies n = false ∧ s031fApplies n = false := by
  simp only [s031eApplies, s031fApplies, Bool.and_eq_true, Bool.not_eq_true'] at *
  exact ⟨h.1.2, h.2⟩

/-- An employee is never made to pay for a review. -/
theorem employee_never_pays (c : CostCase) : reviewCostPayer c ≠ some .employee := by
  unfold reviewCostPayer
  generalize (if !c.alternateProcess && s031h c then Payer.insuranceCarrier else c.nonprevailing) = p
  cases p <;> simp [s031j]

/-- When the employee loses and (h) does not apply, the text names no payer. -/
theorem no_payer_when_employee_loses (c : CostCase) (h : s031h c = false)
    (he : c.nonprevailing = .employee) : reviewCostPayer c = none := by
  simp [reviewCostPayer, h, he, s031j]

/-- In the alternate process the nonprevailing party pays, subject to (j),
whatever the dispute is about. -/
theorem alternate_process_payer (c : CostCase) (h : c.alternateProcess = true) :
    reviewCostPayer c = s031j (some c.nonprevailing) := by
  simp [reviewCostPayer, h]

/-- (h) and (n) can both reach one dispute, and then the readings give two
answers. -/
theorem h_and_n_differ : ∃ c, s031h c = true ∧ c.alternateProcess = true ∧
    reviewCostPayer c ≠ reviewCostPayerHFirst c :=
  ⟨{ preauthorizationRequest := true, alternateProcess := true,
     nonprevailing := .healthCareProvider }, by decide⟩

/-- A fee dispute reviewed before June 1, 2012 gets no answer on the deadline,
whenever suit is filed. -/
theorem early_review_unanswered (holiday : Holidays) (review issued filed : Day)
    (h : review < date 2012 6 1) : s031k1Fee holiday review issued filed = none := by
  simp [s031k1Fee, h]

/-- Rolling the deemed mailing day or not changes the last day to file. -/
theorem mailing_day_matters : fortyFifthAfterMailing noHolidays (date 2027 3 1)
    ≠ fortyFifthAfterRolledMailing noHolidays (date 2027 3 1) := by decide

/-- The 45 days run at least 50 days from the decision itself. -/
theorem at_least_fifty_days (holiday : Holidays) (d : Day) :
    d.plus 50 ≤ fortyFifthAfterMailing holiday d := by
  have h := Day.le_rollPast (fun x => isWeekend x || holiday x) ((d.plus 5).plus 45) 31
  simpa [fortyFifthAfterMailing, Day.plus, Day.le_def, Nat.add_assoc] using h

/-! ## Questions the text leaves open -/

namespace CaseLaw

def premisesOwner : OpenQuestion where
  sections := [(.LA, "406.123"), (.LA, "406.121")]
  question := "Can a premises owner who contracts for work on its own premises be a 'general \
    contractor' that makes an agreement under § 406.123(a)?"
  assumed := "Yes: owning the premises does not take a person out of § 406.121(1) (`s121_1`)."

def premisesOwner_ruling : Ruling premisesOwner where
  citation := "Entergy Gulf States, Inc. v. Summers, 282 S.W.3d 433 (Tex. 2009)"
  opinion := 9513077
  court := .highest
  words := "Therefore, we conclude that a premises owner can be a general contractor under the \
    definition provided in the Act."
  holding := "A premises owner that meets the definition of general contractor and provides the \
    coverage is a statutory employer."
  changed := false
  currency := "§ 406.123 was last amended in 2005 and § 406.121 not since 1993."

def eligibilityPermanent : OpenQuestion where
  sections := [(.LA, "408.161")]
  question := "May a determination that an employee is eligible for lifetime income benefits be \
    reopened on a showing that the employee has since improved?"
  assumed := "No: 'paid until the death of the employee' (`s161aStillOwed`)."

def eligibilityPermanent_ruling : Ruling eligibilityPermanent where
  citation := "Liberty Mut. Ins. Co. v. Adcock, 412 S.W.3d 492 (Tex. 2013)"
  opinion := 9810953
  court := .highest
  words := "the Legislature has established LIBs as a permanent right to benefits with no \
    procedure to re-open that determination."
  holding := "The division has no jurisdiction to reopen an eligibility determination."
  changed := false
  currency := "H.B. 2468 (2023) changed § 408.161(a)(6)–(7) but not 'paid until the death'. Its \
    periodic review and suspension reach only first responders' benefits under § 408.1615."

def accrualDate : OpenQuestion where
  sections := [(.LA, "408.161"), (.LA, "408.082")]
  question := "From what day are lifetime income benefits payable to an employee whose condition \
    qualified only some time after disability began?"
  assumed := "From the day the employee first had a qualifying condition, not the day disability \
    began (`s161aPaidOn`)."

def accrualDate_ruling : Ruling accrualDate where
  citation := "Mid-Century Ins. Co. v. Tex. Workers' Comp. Comm'n, 187 S.W.3d 754, 759 \
    (Tex. App.—Austin 2006, no pet.)"
  opinion := 2872050
  court := .appeals
  words := "We conclude that the legislature intended for LIBs to become payable if and when an \
    employee becomes eligible to receive them--not before."
  holding := "The rule making benefits retroactive to the date of disability was invalid."
  changed := false
  currency := "The words of § 408.161 the court read ('paid until the death of the employee for') \
    are unchanged; the 2023 amendment rewrote only the list of brain and burn injuries. A \
    court of appeals decision; later opinions on disk cite it as 'no pet.'"

def motorCarrierEmployer : OpenQuestion where
  sections := [(.LA, "406.123")]
  question := "Does an agreement under § 406.123(c) make the motor carrier the employer of the \
    owner operator, although (e) names only a general contractor?"
  assumed := "(e) does not: `s123e` is stated for a general contractor and a subcontractor only."

def noEmployeesAnd122b : OpenQuestion where
  sections := [(.LA, "406.123"), (.LA, "406.122")]
  question := "Is a general contractor the employer under § 406.123(b) of a subcontractor with no \
    employees that has agreed in writing under § 406.122(b) to assume an employer's \
    responsibilities?"
  assumed := "Yes: (b) states no such exception (`s123b`)."

def whichContract : OpenQuestion where
  sections := [(.LA, "406.123")]
  question := "In § 406.123(f), does the ten days run from execution of the coverage agreement or \
    of another contract, such as the contract for the work?"
  assumed := "From execution of the agreement to be filed (`s123fDue`)."

def selfInsurerDeadline : OpenQuestion where
  sections := [(.LA, "406.123")]
  question := "Does the ten days of § 406.123(f) govern a certified self-insurer's filing with \
    the division?"
  assumed := "Yes (`s123fDue` for either recipient)."

def injuryToEnumeratedPart : OpenQuestion where
  sections := [(.LA, "408.161")]
  question := "Must the injury that totally and permanently ends the use of a hand or foot be an \
    injury to that hand or foot? (Insurance Co. of the State of Pa. v. Muro, 347 S.W.3d 268 \
    (Tex. 2011), addresses the point.)"
  assumed := "Yes: there must be an injury to the hand or foot, either direct or one that extends \
    to and impairs it (`s161b`); first written as asking only whether the use is lost."

def majorityOfEach : OpenQuestion where
  sections := [(.LA, "408.161")]
  question := "Do burns cover 'the majority of both hands' only if they cover the majority of each?"
  assumed := "Yes, hand by hand (`Burns.handsMajority`)."

def minimumReaches : OpenQuestion where
  sections := [(.LA, "408.161"), (.LA, "408.062")]
  question := "Does the minimum weekly income benefit of § 408.062 apply to lifetime income \
    benefits, when § 408.161(c) names only § 408.061?"
  assumed := "Yes (`s161c`)."

def increaseCompounds : OpenQuestion where
  sections := [(.LA, "408.161")]
  question := "Is the three percent yearly increase figured on the amount then paid or on the \
    original amount?"
  assumed := "On the amount then paid (`s161cIncreased`)."

def increaseAnniversary : OpenQuestion where
  sections := [(.LA, "408.161")]
  question := "On what day of each year does the three percent increase take effect?"
  assumed := "On the anniversary of the day benefits began to accrue (`s161cIncreases`)."

def dayOfDeathPaid : OpenQuestion where
  sections := [(.LA, "408.161"), (.LA, "408.081")]
  question := "Is the day of death a lifetime income benefit day?"
  assumed := "Yes (`s161aPaidOn`)."

def arrangingScope : OpenQuestion where
  sections := [(.LA, "413.011")]
  question := "In § 413.011(d-4), must a carrier or its agent also be arranging for non-network or \
    out-of-network services to contract above the division's fees, or only a certified network?"
  assumed := "Only the network (`s011d4`)."

def claimantPaidRoute : OpenQuestion where
  sections := [(.LA, "413.031"), (.GV, "311.026")]
  question := "When a claimant has paid for a service that required preauthorization, does the \
    dispute over its necessity go to a review organization under § 413.031(d) or to the process \
    rules specify under (f)?"
  assumed := "To the process under (f) (`reviewRoute`)."

def employeeInAlternateProcess : OpenQuestion where
  sections := [(.LA, "413.031")]
  question := "May a nonprevailing employee be made to pay for the alternate process of \
    § 413.031(n), which (j)'s 'notwithstanding' clause does not list?"
  assumed := "No (`reviewCostPayer`)."

def costInAlternateProcess : OpenQuestion where
  sections := [(.LA, "413.031"), (.GV, "311.026")]
  question := "When a dispute in connection with a preauthorization request or a treatment plan \
    is resolved by the alternate process of § 413.031(n), does the carrier pay under (h) or the \
    nonprevailing party under (n)?"
  assumed := "The nonprevailing party, under (n) (`reviewCostPayer`)."

def deadlineForEarlyReview : OpenQuestion where
  sections := [(.LA, "413.031")]
  question := "Does the 45-day deadline of § 413.031(k-1) govern a suit filed on or after \
    September 1, 2011 (S.B. 809, § 6) on a fee dispute the division reviewed before June 1, 2012, \
    which H.B. 2605, § 44 leaves to former law?"
  assumed := "No answer: § 44 takes the dispute out of what is modelled (`s031k1Fee` gives `none`)."

def mailingDayNotRolled : OpenQuestion where
  sections := [(.LA, "413.031"), (.LA, "413.0311"), (.GV, "311.014")]
  question := "When the fifth day after a decision, its deemed mailing date, is a Saturday, Sunday \
    or legal holiday, do the 45 days run from that day or from the next day that is not?"
  assumed := "From that day (`fortyFifthAfterMailing`)."

def costWhenEmployeeLoses : OpenQuestion where
  sections := [(.LA, "413.031")]
  question := "Who pays for a review when the employee does not prevail and § 413.031(h) does not \
    apply?"
  assumed := "The statute names no one (`reviewCostPayer` gives `none`)."

theorem motorCarrierEmployer_settled : Settled motorCarrierEmployer := sorry
theorem noEmployeesAnd122b_settled : Settled noEmployeesAnd122b := sorry
theorem whichContract_settled : Settled whichContract := sorry

def selfInsurerDeadline_statute : StatuteAnswer selfInsurerDeadline where
  citation := "Tex. Lab. Code § 406.123(f)"
  code := .LA
  sect := "406.123"
  words := "not later than the 10th day after the date on which the contract is executed. If the \
    general contractor is a certified self-insurer, the copy must be filed with the division."
  holding := "'The copy' is the copy the first sentence requires, with its ten-day time. The second \
    sentence changes only where a certified self-insurer files it."
  changed := false

def injuryToEnumeratedPart_ruling : Ruling injuryToEnumeratedPart where
  citation := "Insurance Co. of the State of Pa. v. Muro, 347 S.W.3d 268 (Tex. 2011)"
  opinion := 895357
  court := .highest
  words := "We conclude, however, that section 408.161 limits the award of lifetime benefits to the \
    injuries enumerated therein and that an employee does not lose the use of a body part, \
    within the statute’s meaning, without some evidence of an injury to that body part."
  holding := "Loss of use counts only with evidence of an injury to that hand or foot. The injury may be \
    direct, or an injury elsewhere that extends to and affects the part. Impaired use caused \
    by injuries elsewhere that do not extend to the part does not count."
  changed := true
  currency := "§ 408.161 was amended in 2023 (H.B. 2468), changing the brain-injury and burn items. The \
    foot and hand items and subsection (b) on loss of use are unchanged."

theorem majorityOfEach_settled : Settled majorityOfEach := sorry
theorem minimumReaches_settled : Settled minimumReaches := sorry
theorem increaseCompounds_settled : Settled increaseCompounds := sorry
theorem increaseAnniversary_settled : Settled increaseAnniversary := sorry
theorem dayOfDeathPaid_settled : Settled dayOfDeathPaid := sorry
theorem arrangingScope_settled : Settled arrangingScope := sorry
theorem claimantPaidRoute_settled : Settled claimantPaidRoute := sorry
theorem employeeInAlternateProcess_settled : Settled employeeInAlternateProcess := sorry
theorem costWhenEmployeeLoses_settled : Settled costWhenEmployeeLoses := sorry
theorem costInAlternateProcess_settled : Settled costInAlternateProcess := sorry
theorem deadlineForEarlyReview_settled : Settled deadlineForEarlyReview := sorry
theorem mailingDayNotRolled_settled : Settled mailingDayNotRolled := sorry

end CaseLaw

end TxLaw.Rules.LA.MedicalDisputesAndLifetimeBenefits
