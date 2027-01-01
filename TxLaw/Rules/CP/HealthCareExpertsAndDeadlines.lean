import TxLaw.Rules.Core
import TxLaw.Rules.CP.CivilLimitations

/-!
# Civil Practice and Remedies Code §§ 74.051, 74.251, 74.401, 74.402, 16.064, 16.068: health care liability notice, limitations and experts; refiling and amended pleadings

Written from the official text as downloaded (current through the 89th
Legislature, 2025): the facts asked about, the text subsection by subsection,
what follows.

**Modelled.**
* § 74.051 (§ 1): the pre-suit notice and the 60 days before suit; the pleading
  statement of (b); the records request of (d) and (e); with the abatement of
  § 74.052(a)–(b) for a missing, modified or revoked authorization.
* §§ 74.251 and 74.051(c) (§ 2): the last day to file a health care liability
  claim: the two years, the proviso for a child under 12, the 75 days of notice
  tolling and the ten-year repose.
* §§ 74.401, 74.402 (§ 3): who may testify that a physician or health care
  provider departed from accepted standards, the court's departure from the
  criteria, and the deadline and hearing for an objection.
* § 16.064 (§ 4): refiling after dismissal for lack of jurisdiction.
* § 16.068 (§ 5): amended and supplemental pleadings and limitations.

§ 16.072 moves a last day of limitations off a Saturday, Sunday or holiday
(`CivilLimitations.s072`, used here). Periods of days are rolled under Gov't Code
§ 311.014(b).

**Dates.** §§ 74.051, 74.251, 74.401 and 74.402 were added by Acts 2003, ch. 204,
effective September 1, 2003; `timely` gives no answer for a suit filed before that
day. The act itself is not on disk; § 23.02(d) is quoted in footnote 4 of Gonzalez
v. Reliant Energy, Inc. (Tex. 2005), CourtListener opinion 894647: except as the
section or an article provides otherwise, the act "applies only to an action filed
on or after the effective date of this Act", and an earlier action stays under the
former law even for a party joined or designated afterwards. `filed` in `timely`
does not tell such a joinder from a new action. §§ 16.064 and 16.068 are the 1985
codification, not amended since.

**Not modelled.** Former art. 4590i; whether a claim is a health care liability
claim (`CommonClaims`, § 74.001(a)(13)) and who is a physician or provider as a
defendant (§ 74.001(a)); what follows from giving no notice at all (§ 74.051
states no consequence); whether an authorization is in the form of § 74.052(c);
the expert on causation (§ 74.403) and the expert report (§ 74.351); challenges
under the open courts guarantee (Tex. Const. art. I, § 13), which courts have
allowed to override the two-year period as applied; fraudulent concealment;
continuing treatment beyond the choice of start date; the other suspensions of
Chapter 16 (death, absence) for health care claims (see
`CaseLaw.otherSuspensions`); which day a notice is "given" (mailing or receipt:
it is an input); which days are holidays and when county offices are closed
(inputs). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.HealthCareExpertsAndDeadlines

open TxLaw.Rules
open TxLaw.Rules.CP.CivilLimitations (s072)

/-! ## 0. Counting and scope -/

/-- A period of days whose last day is a Saturday, Sunday or legal holiday runs to
the next day that is not one. Gov't Code § 311.014(b) -/
def rolled (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-- Chapter 74's §§ 74.051–74.402 took effect on September 1, 2003. -/
def chapter74Applies (filed : Day) : Bool := date 2003 9 1 ≤ filed

/-! ## 1. § 74.051: notice, pleadings and records -/

/-- How the notice was sent. -/
inductive Delivery where
  /-- "by certified mail, return receipt requested" -/
  | certifiedMailReturnReceipt
  | otherMeans
  deriving DecidableEq, Repr

/-- One notice of a health care liability claim. -/
structure Notice where
  /-- The physician or health care provider it was sent to. -/
  recipient : Nat := 0
  /-- The day the notice is given. -/
  givenOn : Day
  /-- "written notice" -/
  written : Bool := true
  delivery : Delivery := .certifiedMailReturnReceipt
  /-- "accompanied by the authorization form for release of protected health
  information as required under Section 74.052" -/
  withAuthorization : Bool := true
  deriving DecidableEq, Repr

/-- § 74.051(a): "written notice of such claim by certified mail, return receipt
requested", which "must be accompanied by the authorization form". **A choice:**
no other way of sending it counts, even if it arrives (`CaseLaw.otherDelivery`). -/
def s051a_asProvided (n : Notice) : Bool :=
  n.written && n.delivery == .certifiedMailReturnReceipt && n.withAuthorization

/-- § 74.051(a): the notice is given "at least 60 days before the filing of a suit".
The sixtieth day after the notice is soon enough. -/
def s051a_sixtyDays (n : Notice) (suitFiled : Day) : Bool :=
  decide (n.givenOn.plus 60 ≤ suitFiled)

/-- § 74.051(a) as a whole: "to each physician or health care provider against whom
such claim is being made". Each defendant has its own notice, as provided and at
least 60 days before suit. -/
def s051a_complied (defendants : List Nat) (notices : List Notice) (suitFiled : Day) : Bool :=
  defendants.all fun d => notices.any fun n =>
    n.recipient == d && s051a_asProvided n && s051a_sixtyDays n suitFiled

/-- § 74.051(b): "each party shall state that it has fully complied with the
provisions of this section and Section 74.052 and shall provide such evidence
thereof as the judge of the court may require". -/
def s051b (statesCompliance judgeRequiresEvidence providesIt : Bool) : Bool :=
  statesCompliance && (!judgeRequiresEvidence || providesIt)

/-- How far proceedings against one recipient are abated. -/
inductive Abatement where
  | notAbated
  /-- Abated until the day named, 60 days after receipt. -/
  | until (day : Day)
  /-- The authorization has not arrived, so no end is yet fixed. -/
  | noEndYet
  deriving DecidableEq, Repr

/-- "until 60 days following receipt" -/
def until60 (holiday : Holidays) : Option Day → Abatement
  | none => .noEndYet
  | some r => .until (rolled holiday (r.plus 60))

/-- § 74.052(a): "Failure to provide this authorization along with the notice of
health care claim shall abate all further proceedings against the physician or
health care provider receiving the notice until 60 days following receipt ... of
the required authorization." -/
def s052a (holiday : Holidays) (n : Notice) (received : Option Day) : Abatement :=
  if n.withAuthorization then .notAbated else until60 holiday received

/-- § 74.052(b): "If the authorization ... is modified or revoked", the recipient
"shall have the option to abate" until 60 days after a replacement arrives. -/
def s052b (holiday : Holidays) (modifiedOrRevoked electsToAbate : Bool)
    (replacementReceived : Option Day) : Abatement :=
  if modifiedOrRevoked && electsToAbate then until60 holiday replacementReceived else .notAbated

/-- § 74.051(d): the records are due "within 45 days from the date of receipt of a
written request". -/
def s051d_due (holiday : Holidays) (requestReceived : Day) : Day :=
  rolled holiday (requestReceived.plus 45)

/-- A party's answer to a request for the patient's records. -/
structure RecordsAnswer where
  /-- The day "complete and unaltered copies" were provided, if they were. -/
  completeCopiesProvided : Option Day := none
  /-- The party is the claimant. -/
  isClaimant : Bool := false
  /-- The other side received "a medical authorization in the form required by
  Section 74.052 executed by the claimant". -/
  authorizationReceived : Bool := false
  deriving DecidableEq, Repr

/-- § 74.051(d): copies within 45 days; "provided, however, that the receipt of a
medical authorization ... executed by the claimant herein shall be considered
compliance by the claimant". The proviso helps the claimant only. -/
def s051d_complied (holiday : Holidays) (requestReceived : Day) (a : RecordsAnswer) : Bool :=
  (a.isClaimant && a.authorizationReceived) ||
    a.completeCopiesProvided.any (· ≤ s051d_due holiday requestReceived)

/-- Who signed the authorization that accompanies a records request. -/
inductive Signer where
  | parent | spouse
  /-- A child of the patient, by age in completed years. -/
  | child (age : Nat)
  | other
  deriving DecidableEq, Repr

/-- The request § 74.051(e) speaks of. -/
structure RecordsRequest where
  patientDeceased : Bool := false
  patientIncompetent : Bool := false
  /-- Accompanied by "an authorization in the form required by Section 74.052". -/
  authorizationInForm : Bool := true
  signer : Signer
  deriving DecidableEq, Repr

/-- § 74.051(e): for "a deceased person or a person who is incompetent", a records
request "shall be deemed to be valid if accompanied by an authorization ... signed
by a parent, spouse, or adult child". An adult is 18 or older (§ 129.001). `false`
means only that the request is not deemed valid by this subsection. -/
def s051e_deemedValid (r : RecordsRequest) : Bool :=
  (r.patientDeceased || r.patientIncompetent) && r.authorizationInForm &&
    match r.signer with
    | .parent | .spouse => true
    | .child age => decide (18 ≤ age)
    | .other => false

/-! ## 2. §§ 74.251 and 74.051(c): the last day to file -/

/-- The dates and facts § 74.251 asks about. -/
structure Claim251 where
  /-- The day of "the breach or tort", if it can be ascertained. -/
  breach : Option Day
  /-- The day "the medical or health care treatment that is the subject of the
  claim ... is completed". -/
  treatmentCompleted : Option Day := none
  /-- The day "the hospitalization for which the claim is made is completed". -/
  hospitalizationCompleted : Option Day := none
  /-- "the date of the act or omission that gives rise to the claim". (b) -/
  actOrOmission : Day
  /-- The patient's day of birth. -/
  born : Day
  /-- A legal disability other than minority, which (a) disregards. -/
  unsoundMind : Bool := false
  /-- The day the injured person died, for a death claim. -/
  died : Option Day := none
  deriving DecidableEq, Repr

/-- Every day § 74.251(a) offers to count from: "two years from the occurrence of
the breach or tort or from the date the medical or health care treatment ... or the
hospitalization ... is completed". -/
def s251a_offered (c : Claim251) : List Day :=
  c.breach.toList ++ c.treatmentCompleted.toList ++ c.hospitalizationCompleted.toList

/-- § 74.251(a), the day the two years run from. **A choice:** the text joins three
days with "or" and does not rank them. The breach or tort governs when its date can
be ascertained; otherwise the day the treatment is completed; otherwise the day the
hospitalization is completed. The claimant does not pick the latest. See
`CaseLaw.startDate`. -/
def s251a_start (c : Claim251) : Option Day :=
  c.breach.or (c.treatmentCompleted.or c.hospitalizationCompleted)

/-- § 74.251(a): "minors under the age of 12 years". **A choice:** the age is taken
on the day the two years would start (`CaseLaw.minorProviso`). -/
def s251a_under12 (born start : Day) : Bool := decide (start < plusYears born 12)

/-- § 74.251(a), the day the period of (a) ends, before § 16.072: two years from the
start, but a child under 12 has "until their 14th birthday in which to file". **A
choice:** the birthday itself is in time (`CaseLaw.minorProviso`). -/
def s251a_periodEnd (born start : Day) : Day :=
  if s251a_under12 born start then plusYears born 14 else plusYears start 2

/-- § 74.251(b): "not later than 10 years after the date of the act or omission". -/
def s251b_periodEnd (c : Claim251) : Day := plusYears c.actOrOmission 10

/-- § 74.251(b) as a last day to file. **A choice:** the repose period, like any
period, runs past a weekend or holiday (`CaseLaw.weekendRepose`). -/
def s251b_lastDay (holiday closed : Holidays) (c : Claim251) : Day :=
  s072 holiday closed (s251b_periodEnd c)

/-- § 74.051(c): "Notice given as provided in this chapter shall toll the applicable
statute of limitations". It must be given while the period still runs, by its last
day `periodLast`. A notice given without the authorization form is not "as
provided" (`CaseLaw.noticeWithoutAuthorization_ruling`). -/
def s051c_tolls (periodLast : Day) (n : Notice) : Bool :=
  s051a_asProvided n && decide (n.givenOn ≤ periodLast)

/-- § 74.051(c): "to and including a period of 75 days following the giving of the
notice, and this tolling shall apply to all parties and potential parties". So a
notice to any one recipient counts for every party. **A choice:** the 75 days are
added to the period, once, however many notices are given
(`CaseLaw.seventyFiveDaysAdded`, `CaseLaw.secondNotice`). -/
def s051c_days (periodLast : Day) (notices : List Notice) : Nat :=
  if notices.any (s051c_tolls periodLast) then 75 else 0

/-- The last day of § 74.251(a), with notice tolling and then § 16.072. -/
def s251a_lastDay (holiday closed : Holidays) (c : Claim251) (notices : List Notice) :
    Option Day :=
  (s251a_start c).map fun s =>
    let e := s251a_periodEnd c.born s
    s072 holiday closed (e.plus (s051c_days (s072 holiday closed e) notices))

/-- § 74.251(a), "subject to Subsection (b)": the earlier of the two. **A choice:**
notice does not toll the repose of (b) (`CaseLaw.reposeTolled`). -/
def lastDay (holiday closed : Holidays) (c : Claim251) (notices : List Notice) : Option Day :=
  (s251a_lastDay holiday closed c notices).map (·.earlier (s251b_lastDay holiday closed c))

/-- Is a health care liability claim filed on `filed` in time? With no day for the
two years of (a) to start from, (b) still bars a filing after its ten years: "all
claims must be brought within 10 years or they are time barred". `none`: before
September 1, 2003, or no such day is given and the ten years have not run. -/
def timely (holiday closed : Holidays) (c : Claim251) (notices : List Notice) (filed : Day) :
    Option Bool :=
  if chapter74Applies filed then
    match lastDay holiday closed c notices with
    | some d => some (decide (filed ≤ d))
    | none => if s251b_lastDay holiday closed c < filed then some false else none
  else none

/-! ## 3. §§ 74.401 and 74.402: who may testify to the standard of care -/

/-! ### § 74.401: against a physician -/

/-- What a physician was doing at one of the two times. -/
structure MedicalPractice where
  /-- Practicing medicine in the ordinary sense, or in another way the open list
  of (b) does not name. -/
  practices : Bool := false
  /-- "training residents or students at an accredited school of medicine or
  osteopathy" -/
  trainsAtAccreditedSchool : Bool := false
  /-- "serving as a consulting physician to other physicians who provide direct
  patient care, upon the request of such other physicians" -/
  consultsOnRequest : Bool := false
  deriving DecidableEq, Repr

/-- § 74.401(b): "practicing medicine" includes, but is not limited to, the two
activities named. -/
def s401b (p : MedicalPractice) : Bool :=
  p.practices || p.trainsAtAccreditedSchool || p.consultsOnRequest

/-- What a defendant's testimony is about, as (g)(2) sorts it. -/
inductive Subject where
  | ownStandardOfCare | ownDeparture | causationFromOwnDeparture | somethingElse
  deriving DecidableEq, Repr

/-- The facts §§ 74.401(a)–(b), (g) ask about a witness against a physician. -/
structure PhysicianWitness where
  /-- "licensed to practice medicine in one or more states in the United States" -/
  licensedInSomeState : Bool := true
  /-- "a graduate of a medical school accredited by the Liaison Committee on
  Medical Education or the American Osteopathic Association" -/
  accreditedSchoolGraduate : Bool := false
  testifiesAsDefendant : Bool := false
  subject : Subject := .somethingElse
  /-- "at the time such testimony is given" -/
  atTestimony : MedicalPractice := {}
  /-- "at the time the claim arose" -/
  atClaim : MedicalPractice := {}
  /-- (a)(2): "has knowledge of accepted standards of medical care for the ...
  illness, injury, or condition involved in the claim" -/
  knowsStandard : Bool := true
  /-- (a)(3): "is qualified on the basis of training or experience", as the court
  finds after considering (c). -/
  qualifiedByTraining : Bool := true
  deriving DecidableEq, Repr

/-- § 74.401(g): "physician" means a person licensed in some state, or a graduate
of an accredited school "only if testifying as a defendant" about that defendant's
standard of care, departure or causation. This is not § 74.001(a)(23), which says
who is a physician as a defendant. -/
def s401g (w : PhysicianWitness) : Bool :=
  w.licensedInSomeState ||
    (w.accreditedSchoolGraduate && w.testifiesAsDefendant && w.subject != .somethingElse)

/-- § 74.401(a)(1): "is practicing medicine at the time such testimony is given or
was practicing medicine at the time the claim arose". -/
def s401a1 (w : PhysicianWitness) : Bool := s401b w.atTestimony || s401b w.atClaim

/-- § 74.401(a): "only if the person is a physician who" meets (1), (2) and (3). -/
def s401a (w : PhysicianWitness) : Bool :=
  s401g w && s401a1 w && w.knowsStandard && w.qualifiedByTraining

/-- What § 74.401(c) has the court consider, each "at the time the claim arose or
at the time the testimony is given". -/
structure Considerations where
  /-- (c)(1): "is board certified or has other substantial training or experience
  in an area of medical practice relevant to the claim" (in § 74.402(c)(1),
  certified by a licensing or professional certifying agency, or the like). -/
  certifiedOrExperienced : Bool
  /-- (c)(2): "is actively practicing" in rendering services "relevant to the
  claim". -/
  activelyPracticing : Bool
  deriving DecidableEq, Repr

/-- § 74.401(c), (c)(1)–(2): the court "shall consider whether, at the time the claim
arose or at the time the testimony is given, the witness" has (1) the certification
or experience "and" (2) is actively practicing. It is a matter weighed in finding
(a)(3), not a condition of its own: `s401a` does not use it. **A choice:** this says
whether both are found at the same one of the two times; the words can also be read
to let (1) be found at one time and (2) at the other
(`CaseLaw.considerationsTiming`). -/
def s401c (atClaim atTestimony : Considerations) : Bool :=
  (atClaim.certifiedOrExperienced && atClaim.activelyPracticing) ||
    (atTestimony.certifiedOrExperienced && atTestimony.activelyPracticing)

/-- §§ 74.401(d), 74.402(d): the court may admit a witness who meets the criteria,
or may "depart from those criteria if ... there is a good reason". **A choice:**
the criteria departed from include all of (a), even that the witness be a
physician (`CaseLaw.departureFromPhysician`). -/
def s401d_mayAdmit (meetsCriteria goodReason : Bool) : Bool := meetsCriteria || goodReason

/-- The admission is as (d) requires: a departure needs the good reason and the
court "shall state on the record the reason". -/
def s401d_proper (meetsCriteria goodReason reasonStated : Bool) : Bool :=
  meetsCriteria || (goodReason && reasonStated)

/-- The two events § 74.401(e) counts from. -/
structure WitnessDates where
  /-- "the date the objecting party receives a copy of the witness's curriculum
  vitae" -/
  cvReceived : Option Day
  /-- "the date of the witness's deposition" -/
  deposition : Option Day := none
  deriving DecidableEq, Repr

/-- § 74.401(e): "not later than the later of the 21st day after" the CV is received
"or the 21st day after the date of the witness's deposition". **A choice:** when
only one of the two has happened, its 21st day is the deadline; with neither there
is none (`CaseLaw.objectionWithoutDeposition`). -/
def s401e_deadline (holiday : Holidays) (d : WitnessDates) : Option Day :=
  match d.cvReceived, d.deposition with
  | some cv, some dep => some (rolled holiday ((cv.plus 21).later (dep.plus 21)))
  | some cv, none => some (rolled holiday (cv.plus 21))
  | none, some dep => some (rolled holiday (dep.plus 21))
  | none, none => none

/-- A ground of objection that turned up late. -/
structure LateGround where
  /-- The day the circumstances arose. -/
  arose : Day
  /-- They "could not have been reasonably anticipated by a party before that
  date" is false. -/
  couldHaveBeenAnticipated : Bool := false
  /-- "the party believes in good faith" that they provide a basis. -/
  goodFaith : Bool := true
  /-- An objection to this witness's qualifications was made previously. -/
  objectedBefore : Bool := false
  /-- This one is made "as soon as practicable under the circumstances". -/
  asSoonAsPracticable : Bool := true
  deriving DecidableEq, Repr

/-- § 74.401(e), second sentence: circumstances "arise after the date on which the
objection must be made", unforeseeable, believed in good faith, no earlier
objection, and the objection made on `filed`, once they have arisen, "as soon as
practicable". -/
def s401e_late (deadline filed : Day) (g : LateGround) : Bool :=
  decide (deadline < g.arose) && decide (g.arose ≤ filed) && !g.couldHaveBeenAnticipated &&
    g.goodFaith && !g.objectedBefore && g.asSoonAsPracticable

/-- A pretrial objection filed on `filed` is not barred by § 74.401(e). -/
def s401e_timely (holiday : Holidays) (d : WitnessDates) (filed : Day)
    (late : Option LateGround := none) : Bool :=
  match s401e_deadline holiday d with
  | some due => decide (filed ≤ due) || late.any (s401e_late due filed)
  | none => true

/-- Where the hearing on an objection is held. -/
inductive Hearing where
  | beforeTrial
  | outsidePresenceOfJury
  /-- The party objected in time for a pretrial hearing, which was not possible:
  the text says "if possible, before trial" and no more. -/
  | textSilent
  deriving DecidableEq, Repr

/-- § 74.401(e): the hearing is held "as soon as practicable" and "if possible,
before trial"; if the party "is unable to object in time for the hearing to be
conducted before the trial", outside the presence of the jury. -/
def s401e_hearing (ableToObjectInTime hearingPossibleBeforeTrial : Bool) : Hearing :=
  if !ableToObjectInTime then .outsidePresenceOfJury
  else if hearingPossibleBeforeTrial then .beforeTrial else .textSilent

/-- § 74.401(f): "This section does not prevent a physician who is a defendant from
qualifying as an expert." Being the defendant takes nothing away; it does not by
itself qualify him either. -/
def s401f (w : PhysicianWitness) : Bool := s401a { w with testifiesAsDefendant := true }

/-! ### § 74.402: against a health care provider -/

/-- What a witness was doing at one of the two times. -/
structure CarePractice where
  /-- Practicing health care in the ordinary sense, or another way (a)'s open
  list does not name. -/
  practices : Bool := false
  /-- (a)(1): "training health care providers in the same field as the defendant
  health care provider at an accredited educational institution" -/
  trainsInSameField : Bool := false
  /-- (a)(2): "serving as a consulting health care provider" -/
  consults : Bool := false
  /-- (a)(2): "and being licensed, certified, or registered in the same field as
  the defendant health care provider" -/
  credentialedInSameField : Bool := false
  /-- (b)(1): the field of practice "involves the same type of care or treatment
  as that delivered by the defendant". -/
  sameTypeOfCare : Bool := true
  deriving DecidableEq, Repr

/-- § 74.402(a): "practicing health care" includes (1), or (2) serving as a
consultant "and being licensed, certified, or registered in the same field". -/
def s402a (p : CarePractice) : Bool :=
  p.practices || p.trainsInSameField || (p.consults && p.credentialedInSameField)

/-- The facts § 74.402(b) asks about a witness against a health care provider. -/
structure ProviderWitness where
  atTestimony : CarePractice := {}
  atClaim : CarePractice := {}
  /-- (b)(2) -/
  knowsStandard : Bool := true
  /-- (b)(3), as the court finds after considering (c). -/
  qualifiedByTraining : Bool := true
  /-- The witness is the defendant or the defendant's employee. (e) -/
  defendantOrItsEmployee : Bool := false
  deriving DecidableEq, Repr

/-- § 74.402(b)(1): "is practicing health care in a field of practice that involves
the same type of care ..., if the defendant health care provider is an individual,
at the time the testimony is given or was practicing that type of health care at
the time the claim arose". **A choice:** "if the defendant health care provider is
an individual" conditions all of (1), so (1) asks nothing when the defendant is not
an individual (`CaseLaw.entityDefendant`). -/
def s402b1 (defendantIsIndividual : Bool) (w : ProviderWitness) : Bool :=
  !defendantIsIndividual ||
    (s402a w.atTestimony && w.atTestimony.sameTypeOfCare) ||
    (s402a w.atClaim && w.atClaim.sameTypeOfCare)

/-- § 74.402(b): (1), (2) and (3). -/
def s402b (defendantIsIndividual : Bool) (w : ProviderWitness) : Bool :=
  s402b1 defendantIsIndividual w && w.knowsStandard && w.qualifiedByTraining

/-- § 74.402(c): the same two considerations, for health care, at either time. -/
def s402c (atClaim atTestimony : Considerations) : Bool := s401c atClaim atTestimony

/-- § 74.402(d): "may depart from those criteria if ... there is good reason". -/
def s402d_mayAdmit (defendantIsIndividual goodReason : Bool) (w : ProviderWitness) : Bool :=
  s401d_mayAdmit (s402b defendantIsIndividual w) goodReason

/-- § 74.402(e): "This section does not prevent a health care provider who is a
defendant, or an employee of the defendant health care provider, from qualifying as
an expert." -/
def s402e (defendantIsIndividual : Bool) (w : ProviderWitness) : Bool :=
  s402b defendantIsIndividual { w with defendantOrItsEmployee := true }

/-- § 74.402(f): the same words as § 74.401(e). -/
def s402f (holiday : Holidays) (d : WitnessDates) (filed : Day)
    (late : Option LateGround := none) : Bool :=
  s401e_timely holiday d filed late

/-! ## 4. § 16.064: effect of lack of jurisdiction -/

/-- How the first action ended. -/
inductive Disposition where
  | dismissed
  | setAsideInDirectProceeding
  | annulledInDirectProceeding
  | otherwise
  deriving DecidableEq, Repr

/-- The two filings and what happened between them. -/
structure Refiling where
  /-- "the date of filing an action in a trial court" -/
  firstFiled : Day
  /-- "the date of a second filing of the same action in a different court" -/
  secondFiled : Day
  firstInTrialCourt : Bool := true
  sameAction : Bool := true
  differentCourt : Bool := true
  disposition : Disposition := .dismissed
  /-- "because of lack of jurisdiction in the trial court where the action was
  first filed" -/
  forLackOfJurisdiction : Bool := true
  /-- The day the dismissal disposed of all issues and parties. -/
  disposedOfAll : Day
  /-- The day the court's power to alter it ended. -/
  powerToAlterEnded : Day
  /-- The second court is "a court of proper jurisdiction". -/
  secondCourtProper : Bool := true
  /-- The adverse party has moved in abatement under (b). -/
  adversePartyMoved : Bool := false
  /-- The claimant then shows the first filing was not "made with intentional
  disregard of proper jurisdiction". -/
  showsNoIntentionalDisregard : Bool := false
  deriving DecidableEq, Repr

/-- The day "the dismissal or other disposition becomes final": when it disposes of
all issues and parties and the court's power to alter it has ended
(`CaseLaw.whenDismissalFinal_ruling`). The effect of an appeal was not decided
there: `powerToAlterEnded` is then the fact to be found. -/
def s064_final (r : Refiling) : Day := r.disposedOfAll.later r.powerToAlterEnded

/-- § 16.064(a)(1): lack of jurisdiction, and the action "is dismissed or the
judgment is set aside or annulled in a direct proceeding". -/
def s064a1 (r : Refiling) : Bool := r.forLackOfJurisdiction && r.disposition != .otherwise

/-- § 16.064(a)(2): "not later than the 60th day after the date the dismissal or
other disposition becomes final, the action is commenced in a court of proper
jurisdiction". -/
def s064a2 (holiday : Holidays) (r : Refiling) : Bool :=
  r.secondCourtProper && decide (r.secondFiled ≤ rolled holiday ((s064_final r).plus 60))

/-- § 16.064(b): "the adverse party has shown in abatement that the first filing was
made with intentional disregard of proper jurisdiction". Once the adverse party
moves, the claimant must show that it was not
(`CaseLaw.intentionalDisregardBurden_ruling`). -/
def s064b (r : Refiling) : Bool := r.adversePartyMoved && !r.showsNoIntentionalDisregard

/-- § 16.064 suspends limitations: (a) with both conditions, and (b) not shown. -/
def s064_applies (holiday : Holidays) (r : Refiling) : Bool :=
  r.firstInTrialCourt && r.sameAction && r.differentCourt && s064a1 r && s064a2 holiday r &&
    !s064b r

/-- § 16.064(a): where it applies, "the period between" the two filings "suspends the
running of the applicable statute of limitations", so the last day of limitations,
`limit`, moves out by that many days. The result is limitations as extended for this
second filing, and changes with its date. It is not a day by which to file: that
is the 60th day of (a)(2) (`s064a2`). -/
def s064_lastDay (holiday : Holidays) (r : Refiling) (limit : Day) : Day :=
  if s064_applies holiday r then limit.plus (daysBetween r.firstFiled r.secondFiled) else limit

/-- The second filing is within limitations. -/
def s064_timely (holiday : Holidays) (r : Refiling) (limit : Day) : Bool :=
  decide (r.secondFiled ≤ s064_lastDay holiday r limit)

/-! ## 5. § 16.068: amended and supplemental pleadings -/

/-- A pleading and a later amendment or supplement to it. The pleading may relate
to "a cause of action, cross action, counterclaim, or defense". -/
structure Amendment where
  /-- The day the earlier pleading was filed. -/
  originalFiled : Day
  /-- The last day limitations allowed for what that pleading relates to; `none`
  if limitations does not reach it. -/
  originalLastDay : Option Day
  amendmentFiled : Day
  /-- The last day for what the amendment asserts, judged as if newly filed. -/
  amendmentLastDay : Option Day
  /-- It "changes the facts or grounds of liability or defense". -/
  changesFactsOrGrounds : Bool := true
  /-- It "is wholly based on a new, distinct, or different transaction or
  occurrence". -/
  whollyNewTransaction : Bool := false
  /-- It brings in a party the earlier pleading did not. -/
  addsParty : Bool := false
  deriving DecidableEq, Repr

/-- "not subject to a plea of limitation when the pleading is filed" -/
def s068_originalTimely (a : Amendment) : Bool :=
  a.originalLastDay.all fun d => decide (a.originalFiled ≤ d)

/-- § 16.068 makes the amendment "not subject to a plea of limitation". `false` means
only that this section gives it no shelter. **A choice:** it gives none to an
amendment that adds a party; its words reach changes of "facts or grounds"
(`CaseLaw.addedParty`). -/
def s068 (a : Amendment) : Bool :=
  s068_originalTimely a && a.changesFactsOrGrounds && !a.whollyNewTransaction && !a.addsParty

/-- An amendment to a timely pleading that changes neither the facts nor the grounds
(say, only a larger damages figure) and adds no party. § 16.068 speaks only of one
that "changes the facts or grounds of liability or defense". **A choice:** such an
amendment stands with the pleading it amends (`CaseLaw.unchangedGrounds`). -/
def unchangedAmendment (a : Amendment) : Bool :=
  s068_originalTimely a && !a.changesFactsOrGrounds && !a.whollyNewTransaction && !a.addsParty

/-- The amendment meets no good plea of limitation: by § 16.068, as one that changes
nothing the section asks about, or on its own date. -/
def amendmentNotBarred (a : Amendment) : Bool :=
  s068 a || unchangedAmendment a ||
    a.amendmentLastDay.all fun d => decide (a.amendmentFiled ≤ d)

/-! ## 6. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CP, "74.001"), (.CP, "74.002"), (.CP, "74.051"), (.CP, "74.052"), (.CP, "74.251"),
   (.CP, "74.351"), (.CP, "74.401"), (.CP, "74.402"), (.CP, "74.403"), (.CP, "16.001"),
   (.CP, "16.003"), (.CP, "16.064"), (.CP, "16.068"), (.CP, "16.072"), (.CP, "129.001"),
   (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 7. Worked examples -/

section Examples

/-- Notice given 2 March 2026. -/
def notice : Notice := { givenOn := date 2026 3 2 }

example : s051a_asProvided notice = true ∧
    s051a_asProvided { notice with delivery := .otherMeans } = false ∧
    s051a_asProvided { notice with written := false } = false ∧
    s051a_asProvided { notice with withAuthorization := false } = false := by decide

/-- The 60th day after 2 March 2026 is 1 May. -/
example : s051a_sixtyDays notice (date 2026 5 1) = true ∧
    s051a_sixtyDays notice (date 2026 4 30) = false := by decide

/-- Two defendants, one notified: (a) is not met. -/
example : s051a_complied [0, 1] [notice] (date 2026 6 1) = false ∧
    s051a_complied [0, 1] [notice, { notice with recipient := 1 }] (date 2026 6 1) = true := by
  decide

example : s051b true false false = true ∧ s051b true true false = false ∧
    s051b false false true = false := by decide

/-- No authorization with the notice: abated until 60 days after it arrives. -/
example :
    s052a noHolidays notice none = .notAbated ∧
    s052a noHolidays { notice with withAuthorization := false } none = .noEndYet ∧
    s052a noHolidays { notice with withAuthorization := false } (some (date 2026 3 2))
      = .until (date 2026 5 1) := by decide

example : s052b noHolidays true false none = .notAbated ∧
    s052b noHolidays true true (some (date 2026 3 2)) = .until (date 2026 5 1) := by decide

/-- A request received 2 March 2026 is due 16 April. -/
example : s051d_due noHolidays (date 2026 3 2) = date 2026 4 16 := by decide

example :
    s051d_complied noHolidays (date 2026 3 2)
      { completeCopiesProvided := some (date 2026 4 16) } = true ∧
    s051d_complied noHolidays (date 2026 3 2)
      { completeCopiesProvided := some (date 2026 4 17) } = false ∧
    s051d_complied noHolidays (date 2026 3 2)
      { isClaimant := true, authorizationReceived := true } = true ∧
    s051d_complied noHolidays (date 2026 3 2) { authorizationReceived := true } = false := by
  decide

example : s051e_deemedValid { patientDeceased := true, signer := .child 18 } = true ∧
    s051e_deemedValid { patientDeceased := true, signer := .child 17 } = false ∧
    s051e_deemedValid { patientIncompetent := true, signer := .spouse } = true ∧
    s051e_deemedValid { signer := .spouse } = false := by decide

/-- An adult; surgery on 15 March 2024. -/
def adult : Claim251 :=
  { breach := some (date 2024 3 15), actOrOmission := date 2024 3 15, born := date 1980 1 1 }

/-- Two years end on Sunday 15 March 2026, so Monday the 16th. -/
example : lastDay noHolidays noHolidays adult [] = some (date 2026 3 16) := by decide

/-- With notice on 2 March 2026: 75 days more, to 29 May. -/
example : lastDay noHolidays noHolidays adult [notice] = some (date 2026 5 29) := by decide

/-- Notice after the period has run revives nothing. -/
example : lastDay noHolidays noHolidays adult [{ givenOn := date 2026 3 17 }]
    = some (date 2026 3 16) := by decide

/-- Notice without the authorization form does not toll. -/
example : timely noHolidays noHolidays adult [{ notice with withAuthorization := false }]
    (date 2026 5 1) = some false := by decide

example : timely noHolidays noHolidays adult [notice] (date 2026 5 29) = some true ∧
    timely noHolidays noHolidays adult [notice] (date 2026 5 30) = some false := by decide

/-- A child of 11 on the day of the breach has until the 14th birthday. -/
example : lastDay noHolidays noHolidays
    { breach := some (date 2025 4 1), actOrOmission := date 2025 4 1, born := date 2013 5 10 } []
    = some (date 2027 5 10) := by decide

/-- A child of 13 has the two years, minor or not. -/
example : lastDay noHolidays noHolidays
    { breach := some (date 2025 4 1), actOrOmission := date 2025 4 1, born := date 2012 1 10 } []
    = some (date 2027 4 1) := by decide

/-- A birth injury: the 14th birthday is in 2029, but the ten years of (b) end in
2025 (1 June is a Sunday). -/
def newborn : Claim251 :=
  { breach := some (date 2015 6 1), actOrOmission := date 2015 6 1, born := date 2015 6 1 }

example : s251a_lastDay noHolidays noHolidays newborn [] = some (date 2029 6 1) ∧
    lastDay noHolidays noHolidays newborn [] = some (date 2025 6 2) := by decide

/-- No breach date can be ascertained: treatment's last day starts the two years. -/
example : s251a_start
    { breach := none, treatmentCompleted := some (date 2024 5 1),
      actOrOmission := date 2024 1 1, born := date 1980 1 1 } = some (date 2024 5 1) := by decide

/-- No day to start the two years: the repose alone still bars a late filing. -/
def undated : Claim251 :=
  { breach := none, actOrOmission := date 2010 1 1, born := date 1980 1 1 }

example : timely noHolidays noHolidays undated [] (date 2026 1 1) = some false ∧
    timely noHolidays noHolidays undated [] (date 2011 1 3) = none := by decide

/-- A suit filed before Chapter 74 took effect gets no answer. -/
example : timely noHolidays noHolidays adult [] (date 2003 8 31) = none := by decide

def licensed : PhysicianWitness := { atClaim := { practices := true } }

/-- Retired since, but practicing when the claim arose. -/
example : s401a licensed = true ∧
    s401a { licensed with atClaim := {} } = false ∧
    s401a { licensed with atClaim := {}, atTestimony := { consultsOnRequest := true } } = true ∧
    s401a { licensed with knowsStandard := false } = false := by decide

/-- An unlicensed graduate counts only as a defendant speaking of his own care. -/
def graduate : PhysicianWitness :=
  { licensedInSomeState := false, accreditedSchoolGraduate := true,
    atClaim := { practices := true } }

example : s401a graduate = false ∧
    s401a { graduate with testifiesAsDefendant := true } = false ∧
    s401a { graduate with testifiesAsDefendant := true, subject := .ownDeparture } = true := by
  decide

example : s401d_mayAdmit false true = true ∧ s401d_proper false true false = false ∧
    s401d_proper false true true = true ∧ s401d_proper true false false = true := by decide

/-- CV on 2 March, deposition on 10 April: the later 21st day is 1 May. -/
def deposed : WitnessDates :=
  { cvReceived := some (date 2026 3 2), deposition := some (date 2026 4 10) }

example : s401e_deadline noHolidays deposed = some (date 2026 5 1) ∧
    s401e_deadline noHolidays { deposed with deposition := none } = some (date 2026 3 23) ∧
    s401e_deadline noHolidays { cvReceived := none } = none := by decide

example : s401e_timely noHolidays deposed (date 2026 5 1) = true ∧
    s401e_timely noHolidays deposed (date 2026 5 2) = false ∧
    s401e_timely noHolidays deposed (date 2026 6 2) (some { arose := date 2026 6 1 }) = true ∧
    s401e_timely noHolidays deposed (date 2026 5 2) (some { arose := date 2026 6 1 }) = false ∧
    s401e_timely noHolidays deposed (date 2026 6 2) (some { arose := date 2026 5 1 }) = false := by
  decide

example : s401e_hearing false true = .outsidePresenceOfJury ∧
    s401e_hearing true true = .beforeTrial ∧ s401e_hearing true false = .textSilent := by decide

/-- (c), as chosen: both considerations at the same one of the two times. -/
example : s401c ⟨true, true⟩ ⟨false, false⟩ = true ∧
    s401c ⟨true, false⟩ ⟨false, true⟩ = false ∧ s402c ⟨false, false⟩ ⟨true, true⟩ = true := by
  decide

/-- A consultant must also hold the license, certificate or registration. -/
example : s402a { consults := true } = false ∧
    s402a { consults := true, credentialedInSameField := true } = true ∧
    s402a { trainsInSameField := true } = true := by decide

/-- (b)(1) bites for an individual defendant only. -/
example : s402b true {} = false ∧ s402b false {} = true ∧
    s402b true { atClaim := { practices := true } } = true ∧
    s402b true { atClaim := { practices := true, sameTypeOfCare := false } } = false := by decide

example : s402d_mayAdmit true true {} = true ∧ s402d_mayAdmit true false {} = false := by decide

/-- Filed 1 March 2024 in the wrong court; dismissed, final 9 January 2025; the
60th day after is 10 March 2025. -/
def refiled : Refiling :=
  { firstFiled := date 2024 3 1, secondFiled := date 2025 3 10,
    disposedOfAll := date 2024 12 10, powerToAlterEnded := date 2025 1 9 }

example : s064_timely noHolidays refiled (date 2024 6 3) = true ∧
    s064_timely noHolidays { refiled with secondFiled := date 2025 3 11 } (date 2024 6 3)
      = false := by decide

/-- A first filing that was itself late is not saved. -/
example : s064_timely noHolidays refiled (date 2024 2 28) = false := by decide

/-- A dismissal on another ground, or intentional disregard not disproved, gets nothing. -/
example :
    s064_timely noHolidays { refiled with forLackOfJurisdiction := false } (date 2024 6 3)
      = false ∧
    s064_timely noHolidays { refiled with adversePartyMoved := true } (date 2024 6 3) = false ∧
    s064_timely noHolidays
      { refiled with adversePartyMoved := true, showsNoIntentionalDisregard := true }
      (date 2024 6 3) = true := by decide

/-- A timely petition, amended two years after the period ran. -/
def amended : Amendment :=
  { originalFiled := date 2024 1 10, originalLastDay := some (date 2024 2 1),
    amendmentFiled := date 2026 5 1, amendmentLastDay := some (date 2024 2 1) }

example : amendmentNotBarred amended = true ∧
    amendmentNotBarred { amended with whollyNewTransaction := true } = false ∧
    amendmentNotBarred { amended with originalFiled := date 2024 2 2 } = false ∧
    amendmentNotBarred { amended with addsParty := true } = false := by decide

/-- An amendment that changes no facts or grounds: § 16.068 does not reach it, and it
stands with a timely pleading but not with a late one. -/
example : s068 { amended with changesFactsOrGrounds := false } = false ∧
    amendmentNotBarred { amended with changesFactsOrGrounds := false } = true ∧
    amendmentNotBarred
      { amended with changesFactsOrGrounds := false, originalFiled := date 2024 2 2 } = false := by
  decide

/-- A wholly new transaction still stands if filed within its own period. -/
example : amendmentNotBarred
    { amended with whollyNewTransaction := true, amendmentLastDay := some (date 2027 1 4) }
    = true := by decide

end Examples

/-! ## 8. Statements and proofs -/

/-- § 74.251(a): "regardless of ... other legal disability", and notwithstanding any
other law: neither unsound mind nor the day of death moves the last day. (Compare
§§ 16.001(b) and 16.003(b).) -/
theorem disability_and_death_add_nothing (holiday closed : Holidays) (c : Claim251)
    (ns : List Notice) (u : Bool) (d : Option Day) :
    lastDay holiday closed { c with unsoundMind := u, died := d } ns =
      lastDay holiday closed c ns := rfl

/-- § 74.251(b): whatever (a), the proviso and notice give, nothing runs past the
repose. -/
theorem never_past_repose (holiday closed : Holidays) (c : Claim251) (ns : List Notice)
    (d : Day) (h : lastDay holiday closed c ns = some d) :
    d ≤ s251b_lastDay holiday closed c := by
  simp only [lastDay, Option.map_eq_some_iff] at h
  obtain ⟨a, -, rfl⟩ := h
  exact Day.earlier_le _ _

/-- § 74.251(b): "all claims must be brought within 10 years or they are time
barred", whether or not (a) can be counted. -/
theorem late_past_repose (holiday closed : Holidays) (c : Claim251) (ns : List Notice)
    (filed : Day) (ha : chapter74Applies filed = true)
    (h : s251b_lastDay holiday closed c < filed) :
    timely holiday closed c ns filed = some false := by
  unfold timely
  rw [ite_eq_left ha]
  split
  · next d hd =>
    have := never_past_repose holiday closed c ns d hd
    simp only [Option.some.injEq, decide_eq_false_iff_not, Day.le_def, Day.lt_def] at *
    omega
  · rw [ite_eq_left h]

/-- § 16.072 only ever adds time. -/
theorem le_s072 (holiday closed : Holidays) (d : Day) : d ≤ s072 holiday closed d := by
  unfold TxLaw.Rules.CP.CivilLimitations.s072
  split
  · exact Nat.le_trans (Nat.le_succ d.n) (Day.le_rollPast _ (d.plus 1) _)
  · exact Nat.le_refl d.n

/-- The 60 days of (a) always fit inside the 75 of (c): after a notice given before
the period of (a) ends, suit can wait the 60 days and still be within (a). (The
repose of (b) gives no such room.) -/
theorem sixty_days_fit (holiday closed : Holidays) (c : Claim251) (n : Notice) (s : Day)
    (hs : s251a_start c = some s) (hn : s051a_asProvided n = true)
    (hg : n.givenOn ≤ s251a_periodEnd c.born s) :
    ∃ d, s251a_lastDay holiday closed c [n] = some d ∧ s051a_sixtyDays n d = true := by
  have h1 : n.givenOn ≤ s072 holiday closed (s251a_periodEnd c.born s) :=
    Nat.le_trans hg (le_s072 _ _ _)
  have h2 : s051c_days (s072 holiday closed (s251a_periodEnd c.born s)) [n] = 75 := by
    simp [s051c_days, s051c_tolls, hn, h1]
  refine ⟨s072 holiday closed ((s251a_periodEnd c.born s).plus 75), ?_, ?_⟩
  · simp [s251a_lastDay, hs, h2]
  · have h3 := le_s072 holiday closed ((s251a_periodEnd c.born s).plus 75)
    simp only [s051a_sixtyDays, decide_eq_true_eq, Day.le_def, Day.plus] at *
    omega

/-- A second notice adds no days. -/
theorem notices_do_not_stack (last : Day) (n m : Notice) :
    s051c_days last [n, m] ≤ 75 ∧ s051c_days last [n] ≤ s051c_days last [n, m] := by
  simp only [s051c_days, List.any_cons, List.any_nil, Bool.or_false]
  cases s051c_tolls last n <;> cases s051c_tolls last m <;> simp

/-- **The text offers more than one start.** A breach on a known day, followed by
months more treatment, gives two days to count from; the choice in `s251a_start`
takes the earlier. -/
theorem s251a_two_starts : ∃ c : Claim251,
    s251a_offered c = [date 2024 3 15, date 2024 9 1] ∧ s251a_start c = some (date 2024 3 15) ∧
    plusYears (date 2024 3 15) 2 ≠ plusYears (date 2024 9 1) 2 :=
  ⟨{ adult with treatmentCompleted := some (date 2024 9 1) }, by decide, by decide, by decide⟩

/-- A defendant loses no route to qualifying by being the defendant. § 74.401(f) -/
theorem defendant_not_disqualified (w : PhysicianWitness) (h : s401a w = true) :
    s401f w = true := by
  have hg : s401g w = true → s401g { w with testifiesAsDefendant := true } = true := by
    unfold s401g
    cases w.licensedInSomeState <;> cases w.accreditedSchoolGraduate <;>
      cases w.testifiesAsDefendant <;> simp
  simp only [s401f, s401a, Bool.and_eq_true] at *
  exact ⟨⟨⟨hg h.1.1.1, h.1.1.2⟩, h.1.2⟩, h.2⟩

/-- § 74.402(e): being the defendant or its employee changes nothing. -/
theorem employment_is_immaterial (i e : Bool) (w : ProviderWitness) :
    s402b i { w with defendantOrItsEmployee := e } = s402b i w := rfl

/-- § 74.401(d): a witness who meets the criteria may always be admitted, and with
no departure there is no reason to state. -/
theorem meeting_the_criteria_suffices (g s : Bool) :
    s401d_mayAdmit true g = true ∧ s401d_proper true g s = true := ⟨rfl, rfl⟩

/-- § 16.064 where it applies: the second filing is in time exactly when the first
one was. The section saves a timely action and no other. -/
theorem refiling_saves_exactly_the_timely (holiday : Holidays) (r : Refiling) (limit : Day)
    (h : s064_applies holiday r = true) (ho : r.firstFiled ≤ r.secondFiled) :
    s064_timely holiday r limit = true ↔ r.firstFiled ≤ limit := by
  simp only [s064_timely, s064_lastDay, h, ite_true, daysBetween, decide_eq_true_eq,
    Day.le_def, Day.plus] at *
  omega

/-- § 16.064 never shortens the time. -/
theorem s064_never_shortens (holiday : Holidays) (r : Refiling) (limit : Day) :
    limit ≤ s064_lastDay holiday r limit := by
  unfold s064_lastDay
  split
  · simp only [Day.le_def, Day.plus]; omega
  · exact Nat.le_refl limit.n

/-- § 16.068 has no outer date: how late the amendment comes does not matter. -/
theorem relation_back_has_no_time_limit (a : Amendment) (d : Day) :
    s068 { a with amendmentFiled := d } = s068 a := rfl

/-- A pleading that was barred when filed shelters nothing. -/
theorem barred_original_shelters_nothing (a : Amendment) (d : Day)
    (hd : a.originalLastDay = some d) (h : d < a.originalFiled) : s068 a = false := by
  have : ¬ a.originalFiled ≤ d := Nat.not_le.mpr h
  simp [s068, s068_originalTimely, hd, this]

/-! ## 9. Questions for case law -/

namespace CaseLaw

/- The stubs' own warnings are dropped one by one, so the file compiles silently. -/

/-- `s051c_tolls`: notice sent without the authorization form. -/
def noticeWithoutAuthorization : OpenQuestion where
  sections := [(.CP, "74.051"), (.CP, "74.052")]
  question := "Does notice that is not accompanied by the authorization form toll limitations \
    under § 74.051(c), given that § 74.052(a) provides abatement as a remedy for the omission?"
  assumed := "No: notice is given 'as provided in this chapter' only with the authorization."

def noticeWithoutAuthorization_ruling : Ruling noticeWithoutAuthorization where
  citation := "Carreras v. Marroquin, 339 S.W.3d 68, 73 (Tex. 2011)"
  opinion := 895306
  court := .highest
  words := "The statute of limitations is tolled only if both notice and an authorization form \
    are provided."
  holding := "Notice without the medical authorization form does not toll limitations; the \
    abatement of § 74.052(a) does not replace the condition."
  changed := false
  currency := "§ 74.051 has not been amended since 2003. § 74.052 was amended in 2017 and 2019; \
    the current § 74.052(a) still says the notice 'must be accompanied by' an authorization."

/-- `s051c_tolls`: an authorization that follows the notice while the period still runs. -/
def lateAuthorization : OpenQuestion where
  sections := [(.CP, "74.051"), (.CP, "74.052")]
  question := "If the authorization form arrives after the notice but before limitations has \
    run, does the earlier notice, or the completed one, toll the statute?"
  assumed := "No: only a notice that the form accompanies tolls. Carreras v. Marroquin decided \
    a case where the form came after the period had run."

#guard_msgs (drop warning) in
theorem lateAuthorization_settled : Settled lateAuthorization := sorry

/-- `s051a_asProvided`. -/
def otherDelivery : OpenQuestion where
  sections := [(.CP, "74.051")]
  question := "Does a written notice with its authorization, received but not sent by certified \
    mail, return receipt requested, satisfy § 74.051(a) and toll limitations?"
  assumed := "No: the text names one means."

#guard_msgs (drop warning) in
theorem otherDelivery_settled : Settled otherDelivery := sorry

/-- `s051c_days`. -/
def seventyFiveDaysAdded : OpenQuestion where
  sections := [(.CP, "74.051"), (.CP, "74.251")]
  question := "Does tolling 'to and including a period of 75 days following the giving of the \
    notice' add 75 days to the limitations period, or only keep the period open until the 75th \
    day after the notice?"
  assumed := "It adds 75 days to the period."

#guard_msgs (drop warning) in
theorem seventyFiveDaysAdded_settled : Settled seventyFiveDaysAdded := sorry

/-- `s051c_days`. -/
def secondNotice : OpenQuestion where
  sections := [(.CP, "74.051")]
  question := "Does a second notice, to the same or another provider, toll for 75 days more?"
  assumed := "No: one period of 75 days, for all parties and potential parties."

#guard_msgs (drop warning) in
theorem secondNotice_settled : Settled secondNotice := sorry

/-- `s251a_start`. Shah v. Moss, 67 S.W.3d 836 (Tex. 2001), on the same words in former art.
4590i § 10.01, appears to answer this as assumed. -/
def startDate : OpenQuestion where
  sections := [(.CP, "74.251")]
  question := "When the date of the breach or tort, the end of treatment and the end of the \
    hospitalization differ, from which do the two years of § 74.251(a) run?"
  assumed := "From the breach or tort if its date can be ascertained; otherwise from the end \
    of the treatment, otherwise from the end of the hospitalization."

#guard_msgs (drop warning) in
theorem startDate_settled : Settled startDate := sorry

/-- `s251a_under12`, `s251a_periodEnd`. -/
def minorProviso : OpenQuestion where
  sections := [(.CP, "74.251")]
  question := "On what day must a child be under 12 for the proviso of § 74.251(a), and is a \
    suit filed on the 14th birthday in time?"
  assumed := "On the day the two years would start; the birthday itself is in time."

#guard_msgs (drop warning) in
theorem minorProviso_settled : Settled minorProviso := sorry

/-- `lastDay`. -/
def reposeTolled : OpenQuestion where
  sections := [(.CP, "74.251"), (.CP, "74.051")]
  question := "Does the 75-day tolling of § 74.051(c), which speaks of 'the applicable statute \
    of limitations', extend the 10-year statute of repose of § 74.251(b)?"
  assumed := "No: (b) is a statute of repose, and 'all claims must be brought within 10 years'."

#guard_msgs (drop warning) in
theorem reposeTolled_settled : Settled reposeTolled := sorry

/-- `s251b_lastDay`. -/
def weekendRepose : OpenQuestion where
  sections := [(.CP, "74.251"), (.CP, "16.072"), (.GV, "311.014")]
  question := "If the 10th anniversary of the act or omission is a Saturday, Sunday or holiday, \
    may the claim be filed on the next business day?"
  assumed := "Yes."

#guard_msgs (drop warning) in
theorem weekendRepose_settled : Settled weekendRepose := sorry

/-- `lastDay` applies no suspension of Chapter 16. -/
def otherSuspensions : OpenQuestion where
  sections := [(.CP, "74.251"), (.CP, "74.002"), (.CP, "16.064")]
  question := "Do the suspensions of Chapter 16, such as § 16.064 for a suit refiled after \
    dismissal for lack of jurisdiction, apply to a health care liability claim, given the \
    words 'Notwithstanding any other law' in § 74.251(a)?"
  assumed := "No: `lastDay` gives a health care claim none of them."

#guard_msgs (drop warning) in
theorem otherSuspensions_settled : Settled otherSuspensions := sorry

/-- `s401c`, `s402c`. -/
def considerationsTiming : OpenQuestion where
  sections := [(.CP, "74.401"), (.CP, "74.402")]
  question := "Under §§ 74.401(c) and 74.402(c), must the witness's training or certification \
    and active practice both be found at the same time, when the claim arose or when the \
    testimony is given, or may one be found at each?"
  assumed := "Both at the same one of the two times."

#guard_msgs (drop warning) in
theorem considerationsTiming_settled : Settled considerationsTiming := sorry

/-- `s401d_mayAdmit`. -/
def departureFromPhysician : OpenQuestion where
  sections := [(.CP, "74.401")]
  question := "May a court, for good reason under § 74.401(d), admit on a physician's standard \
    of care a witness who is not a physician?"
  assumed := "Yes: the requirement is one of the criteria 'specified in Subsections (a), (b), \
    and (c)'."

#guard_msgs (drop warning) in
theorem departureFromPhysician_settled : Settled departureFromPhysician := sorry

/-- `s402b1`. -/
def entityDefendant : OpenQuestion where
  sections := [(.CP, "74.402")]
  question := "When the defendant health care provider is not an individual, does § 74.402(b)(1) \
    require anything of the witness?"
  assumed := "No: 'if the defendant health care provider is an individual' conditions all of (1)."

#guard_msgs (drop warning) in
theorem entityDefendant_settled : Settled entityDefendant := sorry

/-- `s401e_deadline`. -/
def objectionWithoutDeposition : OpenQuestion where
  sections := [(.CP, "74.401"), (.CP, "74.402")]
  question := "If the witness has not been deposed, is the objection due on the 21st day after \
    the curriculum vitae is received?"
  assumed := "Yes; and with neither event, no deadline has been set."

#guard_msgs (drop warning) in
theorem objectionWithoutDeposition_settled : Settled objectionWithoutDeposition := sorry

/-- `s064_final`. -/
def whenDismissalFinal : OpenQuestion where
  sections := [(.CP, "16.064")]
  question := "When does a dismissal 'become final' so that the 60 days of § 16.064(a)(2) begin: \
    when signed, or later?"
  assumed := "When it disposes of all issues and parties and the court's power to alter it has \
    ended."

def whenDismissalFinal_ruling : Ruling whenDismissalFinal where
  citation := "Oscar Renda Contracting, Inc. v. H & S Supply Co., 195 S.W.3d 772, 776 (Tex. \
    App.—Waco 2006, pet. denied)"
  opinion := 1507491
  court := .appeals
  words := "A judgment of dismissal becomes final for purposes of section 16.064 when it \
    disposes of all issues and parties in the case and the court’s power to alter the judgment \
    has ended."
  holding := "The 60 days run from the end of the court's power to alter a dismissal that \
    disposes of everything, not from the day it was issued. The effect of an appeal to a higher \
    court was expressly not decided."
  changed := false
  currency := "None: § 16.064 has not been amended since its 1985 codification."

/-- `s064b`. -/
def intentionalDisregardBurden : OpenQuestion where
  sections := [(.CP, "16.064")]
  question := "§ 16.064(b) says 'the adverse party has shown' intentional disregard. Who must \
    produce the proof of intent?"
  assumed := "Once the adverse party moves under (b), the claimant must show that it did not \
    intentionally disregard proper jurisdiction."

def intentionalDisregardBurden_ruling : Ruling intentionalDisregardBurden where
  citation := "In re United Services Automobile Ass'n, 307 S.W.3d 299, 312-13 (Tex. 2010)"
  opinion := 895210
  court := .highest
  words := "Once an adverse party has moved for relief under the “intentional disregard” \
    provision, the nonmovant must show that he did not intentionally disregard proper \
    jurisdiction when filing the case."
  holding := "After a motion under (b) the claimant carries the burden. A good-faith mistake \
    about jurisdiction can meet it; a strategic choice of the wrong court cannot."
  changed := false
  currency := "None: § 16.064 has not been amended since its 1985 codification."

/-- `s068`. The Supreme Court of Texas has said that ordinarily an amended pleading adding a
new party does not relate back (Univ. of Tex. Health Sci. Ctr. at S.A. v. Bailey, 332 S.W.3d
395, 400 (Tex. 2011), as quoted in Studio E. Architecture & Interiors, Inc. v. Lehmberg
(Tex. 2026)); "ordinarily" leaves exceptions this file does not model. -/
def addedParty : OpenQuestion where
  sections := [(.CP, "16.068")]
  question := "Does § 16.068 shelter an amendment that brings in a new party?"
  assumed := "No."

#guard_msgs (drop warning) in

def addedParty_ruling : Ruling addedParty where
  citation := "Gutierrez v. Lorenz, No. 14-18-00608-CV (Tex. App.—Houston [14th Dist.] Apr. 23, 2020, \
    mem. op.)"
  opinion := 4528385
  court := .appeals
  words := "With limited exceptions inapplicable here, section 16.068 does not apply under \
    circumstances when a new party is added."
  holding := "Generally no. Sec. 16.068 addresses added claims, not added parties, and an amendment \
    naming a new defendant for the first time does not relate back unless an exception applies \
    (Bailey names misnomer and misidentification). Gutierrez so held as an alternative ground, \
    in a memorandum opinion."
  changed := false
  currency := "Sec. 16.068 is unamended since 1985."

/-- `unchangedAmendment`. -/
def unchangedGrounds : OpenQuestion where
  sections := [(.CP, "16.068")]
  question := "§ 16.068 speaks of an amendment that 'changes the facts or grounds of liability or \
    defense'. Is an amendment to a timely pleading that changes neither, such as one that only \
    raises the damages sought, free of a plea of limitation?"
  assumed := "Yes: it stands with the pleading it amends."

#guard_msgs (drop warning) in
theorem unchangedGrounds_settled : Settled unchangedGrounds := sorry

end CaseLaw

end TxLaw.Rules.CP.HealthCareExpertsAndDeadlines
