import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 26.04 and 26.05: appointed counsel

How counsel is appointed for a criminal defendant, what the appointed attorney
owes, how the attorney is replaced or removed, how the attorney is paid and what
the defendant may be ordered to repay. From the official text, current through
2025.

**Modelled.** Art. 26.04(a)–(r): the countywide procedures, the rotation list,
the public defender's priority, the alternative program, the attorney's duties,
replacement and removal, and the indigency determination. Art. 26.05(a)–(h):
fees, the fee schedule, approval and appeal of a payment request, expenses,
removal for a false claim, the county that pays, and repayment by the defendant.
Read with them: art. 1.051(b) ("indigent"), art. 1.051(c) and (d) (the services
art. 26.05(g) reaches), art. 26.044(j) (when a public
defender's office may not accept, which art. 26.04(f)(3) turns on), art.
26.052(f)–(h) (the expense procedure art. 26.05(d) borrows), art. 27.02(5)
(nolo contendere) and Gov't Code § 311.014(b).

**Not modelled.** Art. 26.05(i) is repealed. Art. 26.05(f)'s last words, that
the payments "may be included as reimbursement fees": when and how they are
assessed, and how that stands with the ability-to-pay finding of (g). Who is
entitled to counsel under art. 1.051, the time to appoint counsel and the waiver
of counsel (art. 1.051(c)–(k), including new counsel for a new charge, (k));
capital appointments (art. 26.052 apart from (f)–(h), and art. 11.071); how a
public defender's office or managed assigned counsel program is set up (arts.
26.044, 26.045, 26.047); art. 26.06 (elected officials); arts. 15.17 and 15.18,
with which the procedures must be consistent; what a local rule, fee schedule or
Indigent Defense Commission qualification says; a defendant represented in one
case both by a public defender and by another appointed attorney; collection of
reimbursement fees.

**Words left as findings.** "Good cause", "every reasonable effort", "as soon as
practicable", "promptly", "timely", "repeatedly", "reasonable" fee, rate or
expense, "fair, neutral, and nondiscriminatory", and whether appeals are
"exhausted".

**Effective dates.** Art. 26.05(c) was amended to add "or the director's
designee" (Acts 2025, ch. 515, H.B. 1445), which "applies only to expenses
incurred by an attorney on or after" September 1, 2025 (`mayApprove`). Art.
26.05(g-1) dates from September 1, 2017. "Reimbursement fee" in art.
26.05(f)–(g) replaced "costs of court" for offenses committed on or after January
1, 2020 (Acts 2019, ch. 1352); the change of name is not modelled.

**Weekends and holidays.** The days art. 26.05(c) counts are carried past a
weekend or holiday by Gov't Code § 311.014(b), in the definitions ending `On`.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.AppointedCounsel

/-! ## Art. 1.051(b): who is indigent -/

/-- Art. 1.051(b): for arts. 26.04 and 26.05, "indigent" means "a person who is
not financially able to employ counsel". -/
def indigent (financiallyAbleToEmployCounsel : Bool) : Bool := !financiallyAbleToEmployCounsel

#guard indigent false && !indigent true

/-- Day `d`, carried past a weekend or legal holiday: Gov't Code § 311.014(b),
"the period is extended to include the next day that is not a Saturday, Sunday,
or legal holiday". -/
def extended (holiday : Holidays) (d : Day) : Day :=
  d.rollPast fun x => isWeekend x || holiday x

#guard extended noHolidays (date 2026 12 12) == date 2026 12 14

/-- More than half. -/
def isMajority (votes judges : Nat) : Bool := judges < 2 * votes

#guard isMajority 3 5 && !isMajority 2 4 && !isMajority 0 0

/-! ## Art. 26.04(a): the countywide procedures and the rotation -/

inductive Offense where
  | felony
  | misdemeanorPunishableByConfinement
  | misdemeanorFineOnly
  deriving DecidableEq, Repr

/-- "a misdemeanor punishable by confinement or a felony" -/
def coveredOffense : Offense → Bool
  | .felony | .misdemeanorPunishableByConfinement => true
  | .misdemeanorFineOnly => false

/-- "arrested for, charged with, or taking an appeal from a conviction of" -/
inductive Stage where
  | arrested | charged | appealingConviction
  deriving DecidableEq, Repr

/-- (a): the judges, "by local rule, shall adopt and publish written countywide
procedures", which "must be consistent with" this article and arts. 1.051, 15.17,
15.18, 26.05 and 26.052 "and must provide for the priority appointment of a public
defender's office". -/
def aProceduresProper (byLocalRule written countywide published consistent
    providesOfficePriority : Bool) : Bool :=
  byLocalRule && written && countywide && published && consistent && providesOfficePriority

#guard aProceduresProper true true true true true true
#guard !aProceduresProper true true true false true true

/-- (a): the procedures must provide for "timely and fairly appointing counsel
for an indigent defendant in the county arrested for, charged with, or taking an
appeal from a conviction of" a covered offense. Each stage is covered. -/
def proceduresCover (_stage : Stage) (offense : Offense) (isIndigent : Bool) : Bool :=
  isIndigent && coveredOffense offense

#guard proceduresCover .arrested .felony true && !proceduresCover .charged .misdemeanorFineOnly true

/-- The ways art. 26.04 lets counsel be appointed. -/
inductive Method where
  /-- (a): "from a public appointment list using a system of rotation". -/
  | rotationList
  /-- (f). -/
  | publicDefender
  /-- (f-1). -/
  | managedAssignedCounsel
  /-- (h). -/
  | alternativeProgram
  /-- (i): an attorney from another county of the administrative judicial region. -/
  | regionAttorney
  deriving DecidableEq, Repr

/-- (a): "A court shall appoint an attorney from a public appointment list using
a system of rotation, unless the court appoints an attorney under Subsection
(f), (f-1), (h), or (i)." -/
def rotationGoverns : Method → Bool
  | .rotationList => true
  | _ => false

#guard rotationGoverns .rotationList && !rotationGoverns .publicDefender

/-- A public appointment list: names in the order they stand, next in turn first. -/
abbrev AppointmentList := List String

/-- "from among the next five names on the appointment list". **A choice:** any
of the first five is in order, not only the first (`CaseLaw.anyOfNextFive`). -/
def inOrder (list : AppointmentList) (name : String) : Bool := (list.take 5).contains name

/-- (a): an attorney on the list may be appointed if among the next five,
or "the court makes a finding of good cause on the record for appointing an
attorney out of order". -/
def mayAppointFromList (list : AppointmentList) (name : String) (goodCauseOnRecord : Bool) : Bool :=
  list.contains name && (inOrder list name || goodCauseOnRecord)

/-- (a): "An attorney who is not appointed in the order in which the attorney's
name appears on the list shall remain next in order on the list." Those passed
over keep their places. **A choice:** the one appointed goes to the end, as a
"system of rotation" implies, also one appointed out of order on good cause
(`CaseLaw.turnAfterOutOfOrder`). -/
def afterAppointment (list : AppointmentList) (name : String) : AppointmentList :=
  list.erase name ++ [name]

def sampleList : AppointmentList := ["a", "b", "c", "d", "e", "f", "g"]

#guard mayAppointFromList sampleList "e" false && !mayAppointFromList sampleList "f" false
#guard mayAppointFromList sampleList "f" true && !mayAppointFromList sampleList "z" true
#guard afterAppointment sampleList "c" == ["a", "b", "d", "e", "f", "g", "c"]
#guard afterAppointment sampleList "f" == ["a", "b", "c", "d", "e", "g", "f"]

/-! ## Art. 26.04(b): what the procedures shall do -/

inductive Appointer where
  /-- A judge of a county, statutory county or district court trying criminal
  cases in the county. -/
  | criminalTrialCourtJudge
  | judgesDesignee
  | otherPerson
  deriving DecidableEq, Repr

/-- (b)(1): "authorize only the judges ... or the judges' designee, to appoint
counsel". -/
def b1MayAuthorize : Appointer → Bool
  | .criminalTrialCourtJudge | .judgesDesignee => true
  | .otherPerson => false

#guard b1MayAuthorize .judgesDesignee && !b1MayAuthorize .otherPerson

/-- (b)(2): "apply to each appointment of counsel made by a judge or the judges'
designee in the county". -/
def b2Applies (by_ : Appointer) : Bool := b1MayAuthorize by_

#guard b2Applies .criminalTrialCourtJudge

/-- (b)(3): who must have "an opportunity to confer with appointed counsel
before the commencement of judicial proceedings": an indigent defendant charged
with a covered offense "and who appears in court without counsel". -/
def b3OpportunityRequired (isIndigent charged appearsWithoutCounsel : Bool) (offense : Offense) :
    Bool :=
  isIndigent && charged && coveredOffense offense && appearsWithoutCounsel

#guard b3OpportunityRequired true true true .felony && !b3OpportunityRequired true true false .felony

/-- (b)(4): capital cases "in which the death penalty is sought" must "comply
with any applicable requirements under Articles 11.071 and 26.052". -/
def b4Met (deathSought compliesWith11071And26052 : Bool) : Bool :=
  !deathSought || compliesWith11071And26052

#guard b4Met false false && !b4Met true false

/-- (b)(5): a list attorney performs the duty owed "in accordance with the
adopted procedures, the requirements of this code, and applicable rules of
ethics". -/
def b5Met (followsProcedures followsCode followsEthics : Bool) : Bool :=
  followsProcedures && followsCode && followsEthics

#guard b5Met true true true && !b5Met true true false

/-- (b)(6): appointments are allocated "in a manner that is fair, neutral, and
nondiscriminatory". -/
def b6Met (fair neutral nondiscriminatory : Bool) : Bool := fair && neutral && nondiscriminatory

#guard b6Met true true true && !b6Met true false true

/-! ## Art. 26.04(c): when an attorney must be appointed -/

/-- (c): on a determination "that a defendant charged with or appealing a
conviction of a felony or a misdemeanor punishable by confinement is indigent or
that the interests of justice require representation of a defendant in the
proceeding", the court "shall appoint one or more practicing attorneys". The
offense and the stage are words of the first "that" clause. **A choice:** they
do not limit the second, which speaks of "a defendant in the proceeding"; art.
1.051(c) likewise reaches "any other criminal proceeding if the court concludes
that the interests of justice require representation"
(`CaseLaw.interestsOfJusticeReach`). -/
def mustAppoint (stage : Stage) (offense : Offense) (isIndigent interestsOfJustice : Bool) : Bool :=
  interestsOfJustice ||
    (isIndigent && (stage == .charged || stage == .appealingConviction) && coveredOffense offense)

#guard mustAppoint .charged .felony true false && mustAppoint .appealingConviction .felony false true
#guard !mustAppoint .arrested .felony true false && !mustAppoint .charged .misdemeanorFineOnly true false
#guard mustAppoint .charged .misdemeanorFineOnly false true && mustAppoint .arrested .felony false true

/-- (c): "shall make an effort to appoint an attorney who is capable of
communicating in a language understood by the defendant", if the defendant "does
not speak and understand the English language or ... is deaf". **A choice:**
lacking either speech or understanding is enough
(`CaseLaw.speakAndUnderstand`). -/
def cLanguageEffortRequired (speaksEnglish understandsEnglish deaf : Bool) : Bool :=
  !(speaksEnglish && understandsEnglish) || deaf

#guard !cLanguageEffortRequired true true false && cLanguageEffortRequired false true false
#guard cLanguageEffortRequired true true true

/-! ## Art. 26.04(d)–(e): the public appointment list -/

structure Applicant where
  /-- (d)(1). -/
  applied : Bool
  /-- (d)(2): the judges' objective qualifications under (e). -/
  meetsJudgesQualifications : Bool
  /-- (d)(3): `none` if the Indigent Defense Commission specifies none that apply. -/
  meetsCommissionQualifications : Option Bool := none
  /-- (d)(4): approving judges, of those who established the list. -/
  approvals : Nat
  establishingJudges : Nat
  deriving DecidableEq, Repr

/-- (d)(1)–(4): may the name be on the list? -/
def dQualified (a : Applicant) : Bool :=
  a.applied && a.meetsJudgesQualifications && a.meetsCommissionQualifications.getD true &&
    isMajority a.approvals a.establishingJudges

#guard dQualified ⟨true, true, none, 3, 5⟩ && !dQualified ⟨true, true, none, 2, 4⟩
#guard !dQualified ⟨true, true, some false, 5, 5⟩ && !dQualified ⟨false, true, none, 5, 5⟩

inductive ListKind where
  | misdemeanor | felony
  deriving DecidableEq, Repr

inductive Bench where
  /-- "the county courts and statutory county courts trying misdemeanor cases" -/
  | countyAndStatutoryCountyJudges
  /-- "the district courts trying felony cases" -/
  | districtJudges
  deriving DecidableEq, Repr

/-- (e)(1)–(2): whose list it is. -/
def eEstablishedBy : ListKind → Bench
  | .misdemeanor => .countyAndStatutoryCountyJudges
  | .felony => .districtJudges

#guard eEstablishedBy .felony == .districtJudges

/-- (e)(1)(A) and (2)(A): "by formal action", the judges "shall" establish the
list and "specify the objective qualifications". -/
def eShallMet (byFormalAction listEstablished qualificationsSpecified : Bool) : Bool :=
  byFormalAction && listEstablished && qualificationsSpecified

#guard eShallMet true true true && !eShallMet true true false

/-- (e)(1)(B) and (2)(B): what more than one list may be "graduated according
to". -/
inductive Graduation where
  | seriousnessOfOffense
  | attorneysQualifications
  | trialAppellateOrBoth
  | otherGround
  deriving DecidableEq, Repr

/-- The judges "may establish, if determined by the judges to be appropriate,
more than one appointment list" so graduated. -/
def eMayHaveSeveralLists (judgesFindAppropriate : Bool) (g : Graduation) : Bool :=
  judgesFindAppropriate && g != .otherGround

#guard eMayHaveSeveralLists true .trialAppellateOrBoth && !eMayHaveSeveralLists false .seriousnessOfOffense

/-! ## Art. 26.04(f) and (f-1): the public defender and managed assigned counsel -/

inductive GoodCause where
  | noFinding
  | foundOffRecord
  | foundOnRecord
  deriving DecidableEq, Repr

/-- Art. 26.044(j): the office "may not accept an appointment under Article
26.04(f)" if any of these holds. -/
structure OfficeBars where
  unwaivedConflict : Bool := false
  insufficientResources : Bool := false
  cannotFollowProfessionalRules : Bool := false
  wouldExceedCaseload : Bool := false
  otherGoodCauseShown : Bool := false
  deriving DecidableEq, Repr

def officeProhibited (b : OfficeBars) : Bool :=
  b.unwaivedConflict || b.insufficientResources || b.cannotFollowProfessionalRules ||
    b.wouldExceedCaseload || b.otherGoodCauseShown

#guard !officeProhibited {} && officeProhibited { wouldExceedCaseload := true }

structure Proceeding where
  offense : Offense
  capitalMurder : Bool := false
  hasPublicDefender : Bool := false
  /-- (f)(1): a finding of good cause for appointing other counsel. -/
  goodCauseForOther : GoodCause := .noFinding
  /-- (f)(2): "contrary to the office's written plan under Article 26.044". -/
  contraryToOfficePlan : Bool := false
  officeBars : OfficeBars := {}
  /-- A managed assigned counsel program under art. 26.047 operates. -/
  hasManagedProgram : Bool := false
  /-- (h): an alternative program established under (g) and approved by the
  presiding judge of the administrative judicial region. -/
  approvedAlternativeProgram : Bool := false
  deriving DecidableEq, Repr

/-- (f)(1): the finding that excuses the appointment; "in a capital murder
case" it must be "on the record". -/
def f1Excuses (capitalMurder : Bool) : GoodCause → Bool
  | .noFinding => false
  | .foundOffRecord => !capitalMurder
  | .foundOnRecord => true

#guard f1Excuses false .foundOffRecord && !f1Excuses true .foundOffRecord && f1Excuses true .foundOnRecord

/-- (f)(1)–(3): the court "is not required to appoint the public defender's
office", whoever else it appoints. -/
def f1To3Excused (p : Proceeding) : Bool :=
  f1Excuses p.capitalMurder p.goodCauseForOther || p.contraryToOfficePlan ||
    officeProhibited p.officeBars

#guard f1To3Excused { offense := .felony, contraryToOfficePlan := true }

/-- (f)(4): "a managed assigned counsel program also exists in the county and an
attorney will be appointed under that program". -/
def f4Excused (p : Proceeding) (m : Method) : Bool :=
  p.hasManagedProgram && m == .managedAssignedCounsel

#guard f4Excused { offense := .felony, hasManagedProgram := true } .managedAssignedCounsel

/-- (f): the office has "priority", "including a proceeding in a capital murder
case": the court must appoint it unless (1)–(4) apply to the appointment made. -/
def officeRequiredInstead (p : Proceeding) (m : Method) : Bool :=
  p.hasPublicDefender && !f1To3Excused p && !f4Excused p m

#guard officeRequiredInstead { offense := .felony, hasPublicDefender := true } .rotationList

/-- (f-1): a program "operated in accordance with Article 26.047" may appoint. -/
def f1ProgramMayAppoint (p : Proceeding) : Bool := p.hasManagedProgram

#guard f1ProgramMayAppoint { offense := .felony, hasManagedProgram := true }

/-- (i): "Subject to Subsection (f)", for a defendant "accused or convicted of a
felony" the court "may appoint an attorney from any county located in the
court's administrative judicial region". This is the condition apart from (f). -/
def iMayAppointFromRegion (offense : Offense) (attorneyCountyInRegion : Bool) : Bool :=
  offense == .felony && attorneyCountyInRegion

#guard iMayAppointFromRegion .felony true && !iMayAppointFromRegion .misdemeanorPunishableByConfinement true

/-- May the court appoint by this method? The public defender may not be
appointed when art. 26.044(j) bars it; the alternative program ((h)) and an
attorney of another county ((i)) are "Subject to Subsection (f)", and so is the
rotation list, through the office's priority. -/
def mayUse (p : Proceeding) (m : Method) : Bool :=
  match m with
  | .publicDefender => p.hasPublicDefender && !officeProhibited p.officeBars
  | .managedAssignedCounsel => f1ProgramMayAppoint p
  | .rotationList => !officeRequiredInstead p m
  | .alternativeProgram => p.approvedAlternativeProgram && !officeRequiredInstead p m
  | .regionAttorney => p.offense == .felony && !officeRequiredInstead p m

#guard mayUse { offense := .felony } .rotationList && !mayUse { offense := .felony } .publicDefender
#guard !mayUse { offense := .felony, hasPublicDefender := true } .rotationList
#guard mayUse { offense := .felony, hasPublicDefender := true,
                officeBars := { unwaivedConflict := true } } .rotationList
#guard !mayUse { offense := .misdemeanorPunishableByConfinement } .regionAttorney

/-! ## Art. 26.04(g)–(h): the alternative program -/

inductive ProgramScope where
  | misdemeanorAndFelony | misdemeanorOnly | felonyOnly
  deriving DecidableEq, Repr

structure Vote where
  /-- County and statutory county court judges trying criminal cases. -/
  countyJudges : Nat
  countyInFavor : Nat
  /-- District judges trying criminal cases. -/
  districtJudges : Nat
  districtInFavor : Nat
  deriving DecidableEq, Repr

/-- "the judges of the courts designated under this subsection" for each kind of
program. -/
def gDesignated (s : ProgramScope) (v : Vote) : Nat × Nat :=
  match s with
  | .misdemeanorAndFelony => (v.countyInFavor + v.districtInFavor, v.countyJudges + v.districtJudges)
  | .misdemeanorOnly => (v.countyInFavor, v.countyJudges)
  | .felonyOnly => (v.districtInFavor, v.districtJudges)

#guard gDesignated .misdemeanorAndFelony ⟨6, 4, 3, 2⟩ == (6, 9)

/-- (g): "established by a formal action in which two-thirds of the judges of
the courts designated under this subsection vote to establish" it. **A choice:**
two-thirds of all designated judges together, not of each bench
(`CaseLaw.twoThirdsOfWhom`). -/
def gEstablished (s : ProgramScope) (formalAction : Bool) (v : Vote) : Bool :=
  let (yes, all) := gDesignated s v
  formalAction && 0 < all && 2 * all ≤ 3 * yes

#guard gEstablished .felonyOnly true ⟨0, 0, 3, 2⟩ && !gEstablished .felonyOnly true ⟨0, 0, 4, 2⟩
#guard gEstablished .misdemeanorAndFelony true ⟨6, 6, 3, 0⟩

/-- (g)(1): the program may use "a single method ... or a combination of
methods", and "a multicounty appointment list using a system of rotation". -/
def g1Permits (methods : Nat) (multicountyList rotation : Bool) : Bool :=
  1 ≤ methods && (!multicountyList || rotation)

#guard g1Permits 2 true true && !g1Permits 1 true false

structure AlternativeAttorney where
  meetsObjectiveQualifications : Bool
  /-- Approvals among the judges of the bench for the kind of case. -/
  approvals : Nat
  judges : Nat
  deriving DecidableEq, Repr

/-- (g)(2)(A)–(B): for misdemeanor cases and for felony cases, the attorneys
"meet specified objective qualifications" and "are approved by a majority of the
judges" of that bench. -/
def g2ABQualified (a : AlternativeAttorney) : Bool :=
  a.meetsObjectiveQualifications && isMajority a.approvals a.judges

#guard g2ABQualified ⟨true, 2, 3⟩ && !g2ABQualified ⟨true, 2, 4⟩

/-- (g)(2)(C): capital cases in which death is sought "comply with the
requirements of Article 26.052". -/
def g2CMet (deathSought compliesWith26052 : Bool) : Bool := !deathSought || compliesWith26052

#guard !g2CMet true false

/-- (g)(2)(D): "reasonably and impartially allocated". -/
def g2DMet (reasonably impartially : Bool) : Bool := reasonably && impartially

#guard !g2DMet true false

/-- (h): the judges may not, without the commissioners court's approval,
"obligate the county by contract or by the creation of new positions that cause
an increase in expenditure of county funds". **A choice:** "that cause an
increase" qualifies the new positions only (`CaseLaw.whatCausesIncrease`). -/
def hNeedsCommissionersApproval (byContract createsPositions positionsRaiseSpending : Bool) : Bool :=
  byContract || (createsPositions && positionsRaiseSpending)

#guard hNeedsCommissionersApproval true false false && !hNeedsCommissionersApproval false true false

/-! ## Art. 26.04(j)–(k): the appointed attorney's duties -/

/-- (j)(1): "not later than the end of the first working day after the date on
which the attorney is appointed". A working day is Monday to Friday, not a
holiday. -/
def j1ContactDeadline (holiday : Holidays) (appointed : Day) : Day :=
  plusBusinessDays holiday appointed 1

/-- Friday 11 December 2026: by the end of Monday the 14th. -/
example : j1ContactDeadline noHolidays (date 2026 12 11) = date 2026 12 14 := by decide

/-- (j)(1): "make every reasonable effort to contact the defendant not later
than" that day "and to interview the defendant as soon as practicable".
"Every reasonable effort" governs both "to contact" and "to interview": each is
met by doing it in time, or else by the effort to do it. -/
def j1Met (holiday : Holidays) (appointed : Day) (contacted : Option Day)
    (effortToContact interviewedAsSoonAsPracticable effortToInterview : Bool) : Bool :=
  (contacted.any (· ≤ j1ContactDeadline holiday appointed) || effortToContact) &&
    (interviewedAsSoonAsPracticable || effortToInterview)

#guard j1Met noHolidays (date 2026 12 11) (some (date 2026 12 14)) false true false
#guard !j1Met noHolidays (date 2026 12 11) (some (date 2026 12 15)) false true false
#guard j1Met noHolidays (date 2026 12 11) none true true false
#guard j1Met noHolidays (date 2026 12 11) (some (date 2026 12 14)) false false true
#guard !j1Met noHolidays (date 2026 12 11) (some (date 2026 12 14)) false false false

/-- What has happened to the representation. -/
structure CaseStatus where
  chargesDismissed : Bool := false
  acquitted : Bool := false
  appealsExhausted : Bool := false
  /-- "permitted or ordered by the court to withdraw" -/
  withdrawalPermittedOrOrdered : Bool := false
  /-- "a finding of good cause is entered on the record" -/
  goodCauseOnRecord : Bool := false
  deriving DecidableEq, Repr

/-- (j)(2): "represent the defendant until charges are dismissed, the defendant
is acquitted, appeals are exhausted, or the attorney is permitted or ordered by
the court to withdraw ... after a finding of good cause is entered on the
record". -/
def j2DutyContinues (s : CaseStatus) : Bool :=
  !(s.chargesDismissed || s.acquitted || s.appealsExhausted ||
    (s.withdrawalPermittedOrOrdered && s.goodCauseOnRecord))

#guard j2DutyContinues {} && !j2DutyContinues { acquitted := true }
#guard j2DutyContinues { withdrawalPermittedOrOrdered := true }

inductive Outcome where
  | trial
  | pleaOfGuilty
  | pleaOfNoloContendere
  | neither
  deriving DecidableEq, Repr

/-- "after a trial or the entry of a plea of guilty". **A choice:** a plea of
nolo contendere counts, art. 27.02(5) giving it the legal effect of a plea of
guilty (`CaseLaw.noloAsGuilty`). -/
def afterTrialOrPlea : Outcome → Bool
  | .trial | .pleaOfGuilty | .pleaOfNoloContendere => true
  | .neither => false

#guard afterTrialOrPlea .pleaOfNoloContendere && !afterTrialOrPlea .neither

structure Withdrawal where
  representedByOtherCounsel : Bool := false
  outcome : Outcome
  wishesNewTrial : Bool := false
  wishesAppeal : Bool := false
  replacementAppointedPromptly : Bool := false
  deriving DecidableEq, Repr

inductive WithdrawalDuty where
  /-- (A): advise of the right to a motion for new trial and a notice of appeal. -/
  | advise
  /-- (B): assist in requesting the prompt appointment of replacement counsel. -/
  | assistReplacementRequest
  /-- (C): file a timely notice of appeal. -/
  | fileNoticeOfAppeal
  deriving DecidableEq, Repr

/-- (j)(3)(A)–(C): owed "with respect to a defendant not represented by other
counsel, before withdrawing". -/
def j3Duties (w : Withdrawal) : List WithdrawalDuty :=
  if w.representedByOtherCounsel || !afterTrialOrPlea w.outcome then []
  else
    [.advise] ++
    (if w.wishesNewTrial || w.wishesAppeal then [.assistReplacementRequest] else []) ++
    (if !w.replacementAppointedPromptly && w.wishesAppeal then [.fileNoticeOfAppeal] else [])

#guard j3Duties { outcome := .trial } == [.advise]
#guard j3Duties { outcome := .pleaOfGuilty, wishesNewTrial := true } == [.advise, .assistReplacementRequest]
#guard j3Duties { outcome := .trial, wishesAppeal := true } ==
  [.advise, .assistReplacementRequest, .fileNoticeOfAppeal]
#guard j3Duties { outcome := .trial, representedByOtherCounsel := true, wishesAppeal := true } == []

/-- (j)(4): "not later than October 15 of each year", the day named. -/
def j4Deadline (year : Nat) : Day := date year 10 15

/-- The day named, carried past a weekend or holiday. **A choice:** § 311.014(b)
reaches a fixed date as it does a period (`CaseLaw.octoberFifteenth`). -/
def j4DeadlineOn (holiday : Holidays) (year : Nat) : Day := extended holiday (j4Deadline year)

/-- 15 October 2023 was a Sunday. -/
example : j4DeadlineOn noHolidays 2023 = date 2023 10 16 := by decide

/-- (j)(4): the information, on the Commission's form, about the share of
practice time spent on appointments "in the county under this article and Title
3, Family Code" in the preceding fiscal year. -/
def j4Met (holiday : Holidays) (year : Nat) (submitted : Option Day)
    (commissionForm describesPercentageForPrecedingFiscalYear : Bool) : Bool :=
  submitted.any (· ≤ j4DeadlineOn holiday year) && commissionForm &&
    describesPercentageForPrecedingFiscalYear

#guard j4Met noHolidays 2026 (some (date 2026 10 15)) true true
#guard !j4Met noHolidays 2026 (some (date 2026 10 16)) true true

/-- (k): "A court may replace an attorney who violates Subsection (j)(1)". -/
def kMayReplace (violatesJ1 : Bool) : Bool := violatesJ1

#guard kMayReplace true && !kMayReplace false

/-- (k): a majority of the judges of the appropriate bench "may remove from
consideration for appointment an attorney who intentionally or repeatedly
violates Subsection (j)(1)". -/
def kMayRemove (violatesJ1 intentionally repeatedly : Bool) (votes judges : Nat) : Bool :=
  violatesJ1 && (intentionally || repeatedly) && isMajority votes judges

#guard kMayRemove true true false 3 5 && kMayRemove true false true 3 5
#guard !kMayRemove true false false 5 5 && !kMayRemove true true true 2 4

/-! ## Art. 26.04(l)–(r): the determination of indigency -/

/-- (l): the procedures "must include procedures and financial standards". -/
def lIncludes (procedures financialStandards : Bool) : Bool := procedures && financialStandards

#guard !lIncludes true false

/-- (l): they apply "to each defendant in the county equally, regardless of
whether the defendant is in custody or has been released on bail". Does a
standard, which might ask, give one answer either way? -/
def lEqualForCustody {α : Type} (standard : Bool → α → Bool) (facts : α) : Bool :=
  standard true facts == standard false facts

#guard lEqualForCustody (fun _ (income : Nat) => income < 100) 50
#guard !lEqualForCustody (fun inCustody (income : Nat) => inCustody && income < 100) 50

/-- What a court might weigh, as (m) sorts it. -/
inductive Consideration where
  | income
  | sourceOfIncome
  | assets
  | propertyOwned
  | outstandingObligations
  | necessaryExpenses
  | numberAndAgesOfDependents
  /-- "spousal income that is available to the defendant" -/
  | spousalIncome (availableToDefendant : Bool)
  /-- Whether the defendant "has posted or is capable of posting bail". -/
  | bail (reflectsListedCircumstances : Bool)
  | otherMatter
  deriving DecidableEq, Repr

/-- (m): what the court "may consider"; bail not "except to the extent that it
reflects the defendant's financial circumstances as measured by the
considerations listed". **A choice:** only the matters listed are authorized
(`CaseLaw.listOfConsiderations`). -/
def mMayConsider : Consideration → Bool
  | .income | .sourceOfIncome | .assets | .propertyOwned | .outstandingObligations
  | .necessaryExpenses | .numberAndAgesOfDependents => true
  | .spousalIncome available => available
  | .bail reflects => reflects
  | .otherMatter => false

#guard mMayConsider (.spousalIncome true) && !mMayConsider (.spousalIncome false)
#guard mMayConsider (.bail true) && !mMayConsider (.bail false) && !mMayConsider .otherMatter

/-- (n)(1)–(3): the defendant "shall" complete the questionnaire under oath,
respond under oath to examination, or both. -/
def nComplied (questionnaireUnderOath examinedUnderOath : Bool) : Bool :=
  questionnaireUnderOath || examinedUnderOath

#guard nComplied true false && nComplied false true && nComplied true true && !nComplied false false

/-- (o): "Before making a determination ..., the court shall request the
defendant to sign under oath a statement". **A choice:** the text asks for the
request, not the signature (`CaseLaw.unsignedStatement`). -/
def oDeterminationInOrder (signatureRequestedFirst _signed : Bool) : Bool := signatureRequestedFirst

#guard oDeterminationInOrder true false && !oDeterminationInOrder false true

/-- (p): a defendant determined indigent "is presumed to remain indigent for the
remainder of the proceedings in the case unless a material change in the
defendant's financial circumstances occurs". -/
def pPresumedIndigent (determinedIndigent materialChange : Bool) : Bool :=
  determinedIndigent && !materialChange

#guard pPresumedIndigent true false && !pPresumedIndigent true true && !pPresumedIndigent false false

inductive Movant where
  | defendant | defendantsCounsel | stateAttorney | otherPerson
  deriving DecidableEq, Repr

/-- (p): after "a determination of indigency or nonindigency", on a material
change, "the defendant, the defendant's counsel, or the attorney representing
the state may move for reconsideration". -/
def pMayMove (determinationMade materialChange : Bool) (who : Movant) : Bool :=
  determinationMade && materialChange && who != .otherPerson

#guard pMayMove true true .stateAttorney && !pMayMove true false .defendant

inductive StatementUse where
  | determineIndigency
  | impeachDirectTestimony
  /-- A prosecution under Penal Code chapter 37 (perjury and other falsification). -/
  | chapter37Prosecution
  | impeachOtherTestimony
  | otherUse
  deriving DecidableEq, Repr

/-- (q): a statement elicited under this article, or evidence derived from it,
"may not be used for any purpose, except to determine the defendant's indigency
or to impeach the direct testimony of the defendant. This subsection does not
prohibit prosecution of the defendant under Chapter 37, Penal Code." **A
choice:** the statement may be evidence in such a prosecution
(`CaseLaw.chapter37Use`). -/
def qMayUse : StatementUse → Bool
  | .determineIndigency | .impeachDirectTestimony | .chapter37Prosecution => true
  | .impeachOtherTestimony | .otherUse => false

#guard qMayUse .impeachDirectTestimony && !qMayUse .impeachOtherTestimony && !qMayUse .otherUse

/-- (r): "A court may not threaten to arrest or incarcerate a person solely
because the person requests the assistance of counsel." -/
def rForbidden (threatensArrestOrIncarceration solelyForRequestingCounsel : Bool) : Bool :=
  threatensArrestOrIncarceration && solelyForRequestingCounsel

#guard rForbidden true true && !rForbidden true false

/-! ## Art. 26.05(a): the fee -/

inductive CounselKind where
  /-- Appointed, and neither of the next two. -/
  | appointed
  | publicDefenderAttorney
  | capitalForensicWritsAttorney
  | retained
  deriving DecidableEq, Repr

/-- (a): who "shall be paid a reasonable attorney's fee": appointed counsel
"other than an attorney with a public defender's office or an attorney employed
by the office of capital and forensic writs", in a criminal proceeding,
"including a habeas corpus hearing". -/
def aFeeEligible : CounselKind → Bool
  | .appointed => true
  | _ => false

#guard aFeeEligible .appointed && !aFeeEligible .publicDefenderAttorney && !aFeeEligible .retained

inductive Service where
  /-- (1): "an appearance on behalf of the defendant as evidenced by a docket entry". -/
  | courtAppearance (docketEntry : Bool)
  /-- (1): "time spent in trial". -/
  | trialTime
  /-- (1): "a proceeding in which sworn oral testimony is elicited". -/
  | swornTestimonyProceeding
  /-- (2): "reasonable and necessary time spent out of court on the case,
  supported by any documentation that the court requires". -/
  | outOfCourt (reasonableAndNecessary requiredDocumentationGiven : Bool)
  /-- (3): an appellate brief. -/
  | appellateBrief
  /-- (3): oral argument; `toTexasAppellateCourt` is "to a court of appeals or
  the Court of Criminal Appeals". -/
  | oralArgument (toTexasAppellateCourt : Bool)
  /-- (4): "preparation of a motion for rehearing". -/
  | motionForRehearing
  | otherService
  deriving DecidableEq, Repr

/-- (a)(1)–(4): the services the fee is for. -/
def aCompensable : Service → Bool
  | .courtAppearance docket => docket
  | .trialTime | .swornTestimonyProceeding => true
  | .outOfCourt reasonable documented => reasonable && documented
  | .appellateBrief => true
  | .oralArgument texas => texas
  | .motionForRehearing => true
  | .otherService => false

#guard aCompensable (.courtAppearance true) && !aCompensable (.courtAppearance false)
#guard aCompensable (.outOfCourt true true) && !aCompensable (.outOfCourt true false)

/-- (a): the fee is "based on" these. -/
inductive FeeFactor where
  | timeAndLabor | complexity | experienceAndAbility
  deriving DecidableEq, Repr

def aFeeFactors : List FeeFactor := [.timeAndLabor, .complexity, .experienceAndAbility]

example : aFeeFactors.length = 3 := by decide

/-! ## Art. 26.05(b)–(c): the schedule, approval, appeal and payment -/

/-- (b): payments follow a schedule "adopted by formal action of the judges of the
county courts, statutory county courts, and district courts trying criminal
cases". -/
def bScheduleAdopted (byFormalAction byThoseJudges : Bool) : Bool := byFormalAction && byThoseJudges

#guard bScheduleAdopted true true && !bScheduleAdopted false true

/-- (b): "On adoption of a schedule ... a copy of the schedule shall be sent to the
commissioners court of the county." Is a copy still owed? -/
def bCopyOwed (adopted sentToCommissioners : Bool) : Bool := adopted && !sentToCommissioners

#guard bCopyOwed true false && !bCopyOwed true true && !bCopyOwed false false

/-- (c): "reasonable fixed rates or minimum and maximum hourly rates". -/
inductive Rate where
  | fixed (amount : Cents)
  | hourly (minimum maximum : Cents)
  deriving DecidableEq, Repr

/-- (c): the schedule states reasonable rates, takes "into consideration"
overhead costs and the availability of qualified attorneys, and provides an
itemization form. -/
def cScheduleConforms (statesReasonableRates consideredOverhead consideredAvailability
    providesItemizationForm : Bool) : Bool :=
  statesReasonableRates && consideredOverhead && consideredAvailability && providesItemizationForm

#guard !cScheduleConforms true true false true

/-- (b): payments are "in accordance with" the schedule. Is an amount within the
rate for this many minutes of work? -/
def withinSchedule (rate : Rate) (minutes : Nat) (amount : Cents) : Bool :=
  match rate with
  | .fixed a => amount == a
  | .hourly lo hi => lo * minutes ≤ amount * 60 && amount * 60 ≤ hi * minutes

#guard withinSchedule (.hourly 100_00 150_00) 90 150_00 && withinSchedule (.hourly 100_00 150_00) 90 225_00
#guard !withinSchedule (.hourly 100_00 150_00) 90 225_01

inductive Approver where
  | presidingJudgeOfProceedings
  | programDirector
  | directorsDesignee
  deriving DecidableEq, Repr

/-- (c): the itemization goes to, and payment is approved by, "the judge
presiding over the proceedings or, if the county operates a managed assigned
counsel program ..., the director of the program or the director's designee".
The designee is for "expenses incurred" on or after September 1, 2025. **A
choice:** where there is a program, its route replaces the judge's
(`CaseLaw.programRouteExclusive`). -/
def mayApprove (countyHasProgram : Bool) (incurred : Day) : Approver → Bool
  | .presidingJudgeOfProceedings => !countyHasProgram
  | .programDirector => countyHasProgram
  | .directorsDesignee => countyHasProgram && date 2025 9 1 ≤ incurred

#guard mayApprove true (date 2025 9 1) .directorsDesignee && !mayApprove true (date 2025 8 31) .directorsDesignee
#guard !mayApprove true (date 2026 1 1) .presidingJudgeOfProceedings

/-- (c): "No payment shall be made" until the form "is submitted" to the proper
person "and until" that person "approves the payment". -/
def cMayPay (countyHasProgram : Bool) (incurred : Day) (formSubmittedTo approvedBy : Option Approver) :
    Bool :=
  formSubmittedTo.any (mayApprove countyHasProgram incurred) &&
    approvedBy.any (mayApprove countyHasProgram incurred)

#guard cMayPay false (date 2026 1 5) (some .presidingJudgeOfProceedings) (some .presidingJudgeOfProceedings)
#guard !cMayPay false (date 2026 1 5) none (some .presidingJudgeOfProceedings)

/-- (c): one who "disapproves the requested amount" makes "written findings
stating the amount" approved "and each reason for approving an amount different
from the requested amount". -/
def cFindingsSufficient (requested approved : Cents)
    (written statesApprovedAmount statesEachReason : Bool) : Bool :=
  requested == approved || (written && statesApprovedAmount && statesEachReason)

#guard cFindingsSufficient 500_00 500_00 false false false
#guard !cFindingsSufficient 500_00 400_00 true true false

/-- What was done with a request for payment. -/
inductive Action where
  | nothing
  | approvedInFull (on_ : Day)
  /-- Disapproved, or approved in another amount. -/
  | disapproved (on_ : Day)
  deriving DecidableEq, Repr

/-- The 60th day "after the date the request for payment is submitted". -/
def sixtiethDay (submitted : Day) : Day := submitted.plus 60

/-- With § 311.014(b). -/
def sixtiethDayOn (holiday : Holidays) (submitted : Day) : Day :=
  extended holiday (sixtiethDay submitted)

/-- The request was "not otherwise acted on by the 60th day", and that day has
passed. -/
def failedToAct (holiday : Holidays) (submitted today : Day) (a : Action) : Bool :=
  decide (sixtiethDayOn holiday submitted < today) &&
    match a with
    | .nothing => true
    | .approvedInFull d | .disapproved d => decide (sixtiethDayOn holiday submitted < d)

#guard !failedToAct noHolidays (date 2026 3 2) (date 2026 6 1) (.approvedInFull (date 2026 5 1))
#guard failedToAct noHolidays (date 2026 3 2) (date 2026 6 1) (.approvedInFull (date 2026 5 4))

/-- (c): "An attorney whose request for payment is disapproved or is not
otherwise acted on by the 60th day ... may appeal the disapproval or failure to
act by filing a motion with the presiding judge of the administrative judicial
region." -/
def cMayAppeal (holiday : Holidays) (submitted today : Day) (a : Action) : Bool :=
  (match a with
    | .disapproved d => decide (d ≤ today)
    | _ => false) || failedToAct holiday submitted today a

/-- Submitted Monday 2 March 2026: the 60th day is Friday 1 May. -/
example : sixtiethDay (date 2026 3 2) = date 2026 5 1 := by decide
example : cMayAppeal noHolidays (date 2026 3 2) (date 2026 5 1) .nothing = false := by decide
example : cMayAppeal noHolidays (date 2026 3 2) (date 2026 5 2) .nothing = true := by decide
example : cMayAppeal noHolidays (date 2026 3 2) (date 2026 3 3) (.disapproved (date 2026 3 3)) = true := by
  decide

/-- (c): on the motion the regional presiding judge "shall review" and
"determine the appropriate amount of payment", and "may conduct a hearing".
`none` while no motion is filed; the hearing is not a condition. -/
def cRegionalAmount (motionFiled : Bool) (determined : Cents) (_hearingHeld : Bool) : Option Cents :=
  if motionFiled then some determined else none

#guard cRegionalAmount true 300_00 false == some 300_00

/-- The 45th day "after the date an application for payment of a fee is
submitted". -/
def fortyFifthDay (submitted : Day) : Day := submitted.plus 45

/-- (c), last sentence: "the commissioners court shall pay ... the amount that
is approved by the presiding judge of the administrative judicial region" not
later than that day. **A choice:** the sentence reaches only an amount that
judge approved; for one approved below without an appeal it names no day
(`CaseLaw.paymentDeadlineReach`). -/
def cPaymentDeadline (holiday : Holidays) (approvedByRegionalJudge : Bool) (submitted : Day) :
    Option Day :=
  if approvedByRegionalJudge then some (extended holiday (fortyFifthDay submitted)) else none

#guard cPaymentDeadline noHolidays true (date 2026 3 2) == some (date 2026 4 16)
#guard cPaymentDeadline noHolidays false (date 2026 3 2) == none

/-- The amount paid must also be "in accordance with the fee schedule for that
county". -/
def cAmountPayable (regional : Option Cents) (accordsWithSchedule : Bool) : Option Cents :=
  if accordsWithSchedule then regional else none

#guard cAmountPayable (some 300_00) true == some 300_00 && cAmountPayable (some 300_00) false == none

/-! ## Art. 26.05(d) and (h), with art. 26.052(f)–(h): expenses -/

/-- (d): reimbursement of "a counsel in a noncapital case, other than an
attorney with a public defender's office, appointed to represent a defendant". -/
def dApplies (k : CounselKind) (capitalCase : Bool) : Bool :=
  !capitalCase && (k == .appointed || k == .capitalForensicWritsAttorney)

#guard dApplies .appointed false && !dApplies .appointed true && !dApplies .publicDefenderAttorney false

/-- Art. 26.052(f)(1)–(3): what the "pretrial ex parte confidential request for
advance payment" must state. -/
def f052RequestSufficient (typeOfInvestigation factsSuggestingAdmissibleEvidence
    itemizedExpenses : Bool) : Bool :=
  typeOfInvestigation && factsSuggestingAdmissibleEvidence && itemizedExpenses

#guard !f052RequestSufficient true false true

/-- Art. 26.052(g): "The court shall grant the request ... in whole or in part
if the request is reasonable." `reasonablePart` is how much of it is. -/
def g052Grant (requested reasonablePart : Cents) : Cents := min requested reasonablePart

#guard g052Grant 900_00 400_00 == 400_00 && g052Grant 900_00 900_00 == 900_00

/-- Art. 26.052(g)(1)–(3): on a denial in whole or part, written reasons,
attached to the request, both submitted "as a sealed exhibit to the record". -/
def g052DenialProper (requested granted : Cents) (reasonsInWriting attached sealedExhibit : Bool) :
    Bool :=
  requested ≤ granted || (reasonsInWriting && attached && sealedExhibit)

#guard g052DenialProper 900_00 900_00 false false false && !g052DenialProper 900_00 400_00 true true false

/-- Art. 26.052(h): expenses incurred without prior approval are reimbursed "if
the expenses are reasonably necessary and reasonably incurred". **A choice:**
this test, not (d)'s "reasonable and necessary", governs them
(`CaseLaw.expenseStandard`). -/
def h052Reimbursable (reasonablyNecessary reasonablyIncurred : Bool) : Bool :=
  reasonablyNecessary && reasonablyIncurred

#guard h052Reimbursable true true && !h052Reimbursable true false

inductive Payee where
  /-- "a private investigator licensed under Chapter 1702, Occupations Code" -/
  | privateInvestigator (licensed : Bool)
  | expertWitness
  | otherPayee
  deriving DecidableEq, Repr

/-- (h): reimbursement for investigation or expert testimony "may be paid
directly" to such a person "in the manner designated by appointed counsel and
approved by the court". -/
def hMayPayDirectly (p : Payee) (designatedByCounsel approvedByCourt : Bool) : Bool :=
  (match p with
    | .privateInvestigator licensed => licensed
    | .expertWitness => true
    | .otherPayee => false) && designatedByCounsel && approvedByCourt

#guard hMayPayDirectly .expertWitness true true && !hMayPayDirectly (.privateInvestigator false) true true

/-! ## Art. 26.05(e)–(f): removal, and who pays -/

/-- (e): a majority "may remove an attorney from consideration for appointment
if, after a hearing, it is shown that the attorney submitted a claim for legal
services not performed by the attorney". -/
def eMayRemove (hearingHeld claimedUnperformedServices : Bool) (votes judges : Nat) : Bool :=
  hearingHeld && claimedUnperformedServices && isMajority votes judges

#guard eMayRemove true true 3 5 && !eMayRemove false true 5 5

/-- (f): paid from the general fund of "the county in which the prosecution was
instituted or habeas corpus hearing held". **A choice:** for habeas work the
county of the hearing (`CaseLaw.payingCounty`). -/
def fPayingCounty (prosecutionCounty : String) (habeasHearingCounty : Option String) : String :=
  habeasHearingCounty.getD prosecutionCounty

#guard fPayingCounty "Travis" none == "Travis" && fPayingCounty "Travis" (some "Bell") == "Bell"

/-! ## Art. 26.05(g) and (g-1): repayment by the defendant -/

inductive Representation where
  /-- (g)(1): "the actual costs, including any expenses and costs, paid by the
  county" for an appointed attorney. -/
  | appointedAttorney (countyPaid : Cents)
  /-- (g)(2): what "would have otherwise been paid to an appointed attorney had
  the county not had a public defender's office". -/
  | publicDefender (wouldHavePaid : Cents)
  deriving DecidableEq, Repr

/-- (g)(1)–(2): the most that may be ordered. -/
def gCap : Representation → Cents
  | .appointedAttorney paid => paid
  | .publicDefender would => would

#guard gCap (.publicDefender 800_00) == 800_00

inductive CaseStage where
  | chargesPending
  | convicted
  | endedWithoutConviction
  deriving DecidableEq, Repr

/-- The provision under which the legal services were provided. -/
inductive ServicesUnder where
  /-- Art. 1.051(c): an adversary proceeding that may bring confinement, or
  another criminal proceeding in the interests of justice. -/
  | art1051c
  /-- Art. 1.051(d): appellate and postconviction habeas corpus matters. -/
  | art1051d
  /-- Art. 1.051(c-1): arrest on another county's warrant. -/
  | art1051c1
  /-- Art. 1.051(i): before adversarial judicial proceedings are initiated. -/
  | art1051i
  | otherProvision
  deriving DecidableEq, Repr

/-- (g): "the legal services provided to the defendant in accordance with Article
1.051(c) or (d)". **A choice:** only the two subsections named, so not services
under (c-1) or (i) (`CaseLaw.servicesReached`). -/
def gReaches : ServicesUnder → Bool
  | .art1051c | .art1051d => true
  | .art1051c1 | .art1051i | .otherProvision => false

#guard gReaches .art1051c && gReaches .art1051d && !gReaches .art1051i

structure Repayment where
  stage : CaseStage
  representation : Representation
  servicesUnder : ServicesUnder
  /-- What "the judge finds the defendant is able to pay"; `none` if the judge
  has made no determination. -/
  foundAbleToPay : Option Cents
  determinedIndigent : Bool := false
  materialChange : Bool := false
  deriving DecidableEq, Repr

/-- (g): the judge "shall order the defendant to pay during the pendency of the
charges or, if convicted, as a reimbursement fee the amount that the judge finds
the defendant is able to pay", never more than (1) or (2), and only for services
(g) reaches (`gReaches`). **A choice:** for a defendant determined indigent,
(p)'s presumption bars the order until a material change
(`CaseLaw.repaymentByIndigent`). -/
def gOrder (r : Repayment) : Cents :=
  if !gReaches r.servicesUnder || r.stage == .endedWithoutConviction ||
      pPresumedIndigent r.determinedIndigent r.materialChange then 0
  else min (r.foundAbleToPay.getD 0) (gCap r.representation)

#guard gOrder ⟨.convicted, .appointedAttorney 1200_00, .art1051c, some 500_00, false, false⟩ == 500_00
#guard gOrder ⟨.convicted, .appointedAttorney 1200_00, .art1051d, some 5000_00, false, false⟩ == 1200_00
#guard gOrder ⟨.convicted, .appointedAttorney 1200_00, .art1051c, some 500_00, true, false⟩ == 0
#guard gOrder ⟨.chargesPending, .publicDefender 900_00, .art1051c, some 500_00, true, true⟩ == 500_00
#guard gOrder ⟨.endedWithoutConviction, .appointedAttorney 1200_00, .art1051c, some 500_00, false,
  false⟩ == 0
#guard gOrder ⟨.convicted, .appointedAttorney 1200_00, .art1051c, none, false, false⟩ == 0
#guard gOrder ⟨.chargesPending, .appointedAttorney 1200_00, .art1051i, some 500_00, false, false⟩ == 0

inductive Sentence where
  | confinement
  /-- "including deferred adjudication community supervision" -/
  | communitySupervision
  | otherSentence
  deriving DecidableEq, Repr

/-- (g-1)(1): only a defendant sentenced to confinement or placed on community
supervision who at that time "did not have the financial resources to pay the
maximum amount". -/
def g1Applies (s : Sentence) (ableAtSentencing maximum : Cents) : Bool :=
  s != .otherSentence && ableAtSentencing < maximum

#guard g1Applies .communitySupervision 0 900_00 && !g1Applies .confinement 900_00 900_00

structure LaterOrder where
  duringSentenceOrSupervision : Bool
  writtenNotice : Bool
  opportunityToPresent : Bool
  /-- (g)(1) or (2). -/
  maximum : Cents
  alreadyPaidOrOrdered : Cents
  /-- The additional amount the judge determines the defendant can pay. -/
  ableToPayNow : Cents
  deriving DecidableEq, Repr

/-- (g-1)(2): may the judge order this much more? "any unpaid portion", if the
defendant "has the financial resources to pay the additional portion". -/
def g1MayOrder (s : Sentence) (ableAtSentencing : Cents) (o : LaterOrder) (amount : Cents) : Bool :=
  g1Applies s ableAtSentencing o.maximum && o.duringSentenceOrSupervision && o.writtenNotice &&
    o.opportunityToPresent && amount ≤ o.maximum - o.alreadyPaidOrOrdered && amount ≤ o.ableToPayNow

#guard g1MayOrder .communitySupervision 0 ⟨true, true, true, 900_00, 100_00, 800_00⟩ 800_00
#guard !g1MayOrder .communitySupervision 0 ⟨true, true, true, 900_00, 100_00, 900_00⟩ 800_01
#guard !g1MayOrder .confinement 0 ⟨false, true, true, 900_00, 0, 900_00⟩ 100_00

/-- (g-1)(3): the judge "may amend" the order on determining later that "the
defendant is indigent or demonstrates an inability to pay the amount ordered". -/
def g1MayAmend (laterIndigent demonstratesInability : Bool) : Bool :=
  laterIndigent || demonstratesInability

#guard g1MayAmend false true && !g1MayAmend false false

/-- (g-1)(4): "the judge may only consider the information" art. 26.04(m)
authorizes. -/
def g1MayConsider (c : Consideration) : Bool := mMayConsider c

#guard !g1MayConsider (.bail false)

/-- (g-1)(5): "the judge may not revoke or extend the defendant's period of
community supervision solely to collect the amount". -/
def g1MayRevokeOrExtend (solelyToCollect : Bool) : Bool := !solelyToCollect

#guard !g1MayRevokeOrExtend true

/-! ## Statements and proofs -/

def cites : List (Code × String) :=
  [(.CR, "26.04"), (.CR, "26.05"), (.CR, "1.051"), (.CR, "26.044"), (.CR, "26.047"),
   (.CR, "26.052"), (.CR, "26.06"), (.CR, "27.02"), (.GV, "311.002"), (.GV, "311.014")]

#guard citesExist cites

/-- **Passed-over attorneys keep their order**: after any appointment the others
stand as they did, and the one appointed is behind them. -/
theorem others_keep_order (l : AppointmentList) (name : String) :
    (afterAppointment l name).dropLast = l.erase name ∧
      (afterAppointment l name).getLast? = some name := by
  simp [afterAppointment]

/-- **The head of the list stays at the head until appointed**, however often
others are taken out of turn. -/
theorem head_remains_next (a name : String) (t : AppointmentList) (h : a ≠ name) :
    (afterAppointment (a :: t) name).head? = some a := by
  simp [afterAppointment, h]

/-- **Good cause on the record reaches every name on the list**, and no one off it. -/
theorem good_cause_reaches_list (l : AppointmentList) (name : String) :
    mayAppointFromList l name true = l.contains name := by
  simp [mayAppointFromList]

/-- **(c) does not itself order an appointment on indigency for one only
arrested**, though (a)'s procedures cover him; the time to appoint him is art.
1.051's. -/
theorem arrested_covered_but_not_in_c (o : Offense) (h : coveredOffense o = true) :
    proceduresCover .arrested o true = true ∧ mustAppoint .arrested o true false = false := by
  simp [proceduresCover, mustAppoint, h]

/-- **Indigency alone brings no appointment for a fine-only misdemeanor** under
(c). -/
theorem fine_only_none_for_indigency (s : Stage) (i : Bool) :
    mustAppoint s .misdemeanorFineOnly i false = false := by simp [mustAppoint, coveredOffense]

/-- **When the interests of justice require representation, counsel must be
appointed**, whatever the offense, stage or means, on the reading chosen. -/
theorem interests_of_justice_suffice (s : Stage) (o : Offense) (i : Bool) :
    mustAppoint s o i true = true := by simp [mustAppoint]

/-- **With a public defender and no exception, only the office or a managed
assigned counsel program may be used.** -/
theorem office_priority (p : Proceeding) (m : Method) (hp : p.hasPublicDefender = true)
    (hx : f1To3Excused p = false) (h : mayUse p m = true) :
    m = .publicDefender ∨ m = .managedAssignedCounsel := by
  cases m <;> simp [mayUse, officeRequiredInstead, f4Excused, hp, hx] at h ⊢

/-- **There is always some way to appoint**: the rotation list or the office. -/
theorem some_method_open (p : Proceeding) :
    mayUse p .rotationList = true ∨ mayUse p .publicDefender = true := by
  simp only [mayUse, officeRequiredInstead, f4Excused, f1To3Excused]
  cases p.hasPublicDefender <;> cases h : officeProhibited p.officeBars <;> simp

/-- **A bar on the office opens the rotation list.** -/
theorem office_barred (p : Proceeding) (h : officeProhibited p.officeBars = true) :
    mayUse p .publicDefender = false ∧ mayUse p .rotationList = true := by
  simp [mayUse, officeRequiredInstead, f1To3Excused, h]

/-- **A joint alternative program can be set up though no district judge votes
for it**, on the reading that counts the benches together. -/
theorem joint_program_over_a_bench :
    gEstablished .misdemeanorAndFelony true ⟨6, 6, 3, 0⟩ = true ∧
      gEstablished .felonyOnly true ⟨6, 6, 3, 0⟩ = false := by decide

/-- **A single careless violation of (j)(1) lets the court replace but no vote
remove; a single deliberate one lets a majority of the judges remove.** -/
theorem careless_once_replace_only (v j : Nat) :
    kMayReplace true = true ∧ kMayRemove true false false v j = false ∧
      kMayRemove true true false v j = isMajority v j := by
  simp [kMayReplace, kMayRemove]

/-- **Contact in time, and a prompt interview, always satisfy (j)(1).** -/
theorem timely_contact_suffices (holiday : Holidays) (a c : Day) (e f : Bool)
    (h : c ≤ j1ContactDeadline holiday a) : j1Met holiday a (some c) e true f = true := by
  simp [j1Met, h]

/-- **Every reasonable effort at both satisfies (j)(1)**, whether or not the
defendant was reached or interviewed. -/
theorem efforts_suffice (holiday : Holidays) (a : Day) (c : Option Day) (i : Bool) :
    j1Met holiday a c true i true = true := by
  simp [j1Met]

/-- **A notice of appeal is filed only after the other two duties arise.** -/
theorem filing_presupposes_help (w : Withdrawal)
    (h : WithdrawalDuty.fileNoticeOfAppeal ∈ j3Duties w) :
    .advise ∈ j3Duties w ∧ .assistReplacementRequest ∈ j3Duties w ∧ w.wishesAppeal = true := by
  obtain ⟨o, out, nt, ap, rep⟩ := w
  cases o <;> cases out <;> cases nt <;> cases ap <;> cases rep <;>
    simp [j3Duties, afterTrialOrPlea] at h ⊢

/-- **A wish for a new trial alone never obliges counsel to file anything.** -/
theorem new_trial_wish_no_filing (w : Withdrawal) (h : w.wishesAppeal = false) :
    WithdrawalDuty.fileNoticeOfAppeal ∉ j3Duties w := fun m => by
  rw [(filing_presupposes_help w m).2.2] at h
  exact Bool.noConfusion h

/-- **Bail by itself never counts**, in the first determination or a later one. -/
theorem bail_alone_never : mMayConsider (.bail false) = false ∧ g1MayConsider (.bail false) = false := by
  decide

/-- **The appeal of a payment request has no closing day in this article.** -/
theorem appeal_never_closes (holiday : Holidays) (s t u : Day) (a : Action) (htu : t ≤ u)
    (h : cMayAppeal holiday s t a = true) : cMayAppeal holiday s u a = true := by
  simp only [cMayAppeal, failedToAct, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  rcases h with h | ⟨h₁, h₂⟩
  · refine Or.inl ?_
    cases a <;> simp only [decide_eq_true_eq] at h ⊢ <;> first
      | exact h
      | exact Nat.le_trans h htu
  · exact Or.inr ⟨Nat.lt_of_lt_of_le h₁ htu, h₂⟩

/-- **An appeal for inaction opens only after the 45th day has gone by**: the
amount set on it does not exist until after the day the same paragraph counts for
paying it. -/
theorem inaction_appeal_after_45th_day (holiday : Holidays) (s t : Day)
    (h : cMayAppeal holiday s t .nothing = true) : fortyFifthDay s < t := by
  simp only [cMayAppeal, failedToAct, Bool.false_or, Bool.and_true, decide_eq_true_eq] at h
  have h60 : sixtiethDay s ≤ sixtiethDayOn holiday s := Day.le_rollPast _ _ _
  simp only [sixtiethDay, fortyFifthDay, Day.plus, Day.lt_def, Day.le_def] at *
  omega

/-- **Nothing is ordered above what the county paid or would have paid**, nor
above what the judge finds the defendant able to pay. -/
theorem order_within_cap (r : Repayment) :
    gOrder r ≤ gCap r.representation ∧ gOrder r ≤ r.foundAbleToPay.getD 0 := by
  unfold gOrder
  split
  · exact ⟨Nat.zero_le _, Nat.zero_le _⟩
  · exact ⟨Nat.min_le_right _ _, Nat.min_le_left _ _⟩

/-- **Nothing is ordered for services (g) does not name.** -/
theorem order_only_for_named_services (r : Repayment) (h : gReaches r.servicesUnder = false) :
    gOrder r = 0 := by
  simp [gOrder, h]

/-- **A later order never takes the total past the maximum.** -/
theorem later_order_within_cap (s : Sentence) (b : Cents) (o : LaterOrder) (amount : Cents)
    (hp : o.alreadyPaidOrOrdered ≤ o.maximum) (h : g1MayOrder s b o amount = true) :
    o.alreadyPaidOrOrdered + amount ≤ o.maximum := by
  simp only [g1MayOrder, Bool.and_eq_true, decide_eq_true_eq] at h
  have h' : amount ≤ o.maximum - o.alreadyPaidOrOrdered := h.1.2
  exact Nat.add_comm _ _ ▸ Nat.add_le_of_le_sub hp h'

/-! ## Questions the text leaves to case law

No opinion among those on disk decides any of these for the current text. -/

namespace CaseLaw

/-- `inOrder`. -/
def anyOfNextFive : OpenQuestion where
  sections := [(.CR, "26.04")]
  question := "Art. 26.04(a) has the court appoint 'from among the next five names on the \
    appointment list in the order in which the attorneys' names appear'. May it take any of the \
    five without a good cause finding, or must it take them first to fifth?"
  assumed := "Any of the five."

theorem anyOfNextFive_settled : Settled anyOfNextFive := sorry

/-- `afterAppointment`. -/
def turnAfterOutOfOrder : OpenQuestion where
  sections := [(.CR, "26.04")]
  question := "Art. 26.04(a): does an attorney appointed out of order on a finding of good cause \
    go to the end of the list, or, as one 'not appointed in the order' of the list, keep the place \
    and the turn not yet reached?"
  assumed := "Goes to the end, like any attorney appointed (`afterAppointment`)."

theorem turnAfterOutOfOrder_settled : Settled turnAfterOutOfOrder := sorry

/-- `mustAppoint`. -/
def interestsOfJusticeReach : OpenQuestion where
  sections := [(.CR, "26.04"), (.CR, "1.051")]
  question := "Art. 26.04(c): is the duty to appoint because 'the interests of justice require \
    representation of a defendant in the proceeding' confined to a defendant charged with or \
    appealing a conviction of a felony or a misdemeanor punishable by confinement?"
  assumed := "No: the offense and stage belong to the indigency clause only (`mustAppoint`)."

theorem interestsOfJusticeReach_settled : Settled interestsOfJusticeReach := sorry

/-- `cLanguageEffortRequired`. -/
def speakAndUnderstand : OpenQuestion where
  sections := [(.CR, "26.04")]
  question := "Art. 26.04(c): is the language effort owed to a defendant who understands English \
    but does not speak it, or speaks some but does not understand it?"
  assumed := "Yes: 'does not speak and understand' is met by lacking either."

def speakAndUnderstand_statute : StatuteAnswer speakAndUnderstand where
  citation := "Tex. Code Crim. Proc. art. 26.04(c)"
  code := .CR
  sect := "26.04"
  words := "If the court or the courts' designee determines that the defendant does not speak and \
    understand the English language"
  holding := "A defendant who lacks either ability does not \"speak and understand\" English, so the \
    effort to appoint a lawyer who can communicate with him is owed."
  changed := false

/-- `gEstablished`. -/
def twoThirdsOfWhom : OpenQuestion where
  sections := [(.CR, "26.04")]
  question := "Art. 26.04(g): for a program in misdemeanor and felony cases, must two-thirds of \
    all the designated judges vote for it, or two-thirds of each bench?"
  assumed := "Two-thirds of all of them together."

theorem twoThirdsOfWhom_settled : Settled twoThirdsOfWhom := sorry

/-- `hNeedsCommissionersApproval`. -/
def whatCausesIncrease : OpenQuestion where
  sections := [(.CR, "26.04")]
  question := "Art. 26.04(h): does 'that cause an increase in expenditure of county funds' \
    qualify a contract as well as new positions?"
  assumed := "Only the new positions; any contract needs the commissioners court's approval."

theorem whatCausesIncrease_settled : Settled whatCausesIncrease := sorry

/-- `afterTrialOrPlea`. -/
def noloAsGuilty : OpenQuestion where
  sections := [(.CR, "26.04"), (.CR, "27.02")]
  question := "Do art. 26.04(j)(3)'s withdrawal duties follow a plea of nolo contendere as they \
    do a 'plea of guilty'?"
  assumed := "Yes, by art. 27.02(5)."

def noloAsGuilty_statute : StatuteAnswer noloAsGuilty where
  citation := "Tex. Code Crim. Proc. art. 27.02(5)"
  code := .CR
  sect := "27.02"
  words := "A plea of nolo contendere, the legal effect of which shall be the same as that of a plea \
    of guilty"
  holding := "The withdrawal duties of art. 26.04(j)(3) follow a nolo contendere plea. Art. 27.02(5) \
    gives it the same legal effect as a guilty plea in the same code, and the only exception \
    concerns use as an admission in a civil suit."
  changed := false

/-- `j4DeadlineOn`. -/
def octoberFifteenth : OpenQuestion where
  sections := [(.CR, "26.04"), (.GV, "311.014")]
  question := "When October 15 is a Saturday, Sunday or legal holiday, may the art. 26.04(j)(4) \
    information be submitted on the next business day?"
  assumed := "Yes, by Gov't Code § 311.014(b)."

theorem octoberFifteenth_settled : Settled octoberFifteenth := sorry

/-- `mMayConsider`, `g1MayConsider`. -/
def listOfConsiderations : OpenQuestion where
  sections := [(.CR, "26.04"), (.CR, "26.05")]
  question := "Art. 26.04(m) says what the court 'may consider' and art. 26.05(g-1)(4) limits a \
    later determination to what it 'is authorized to consider'. May either weigh a matter not \
    listed, such as help from relatives?"
  assumed := "No: only the listed matters are authorized."

theorem listOfConsiderations_settled : Settled listOfConsiderations := sorry

/-- `oDeterminationInOrder`. -/
def unsignedStatement : OpenQuestion where
  sections := [(.CR, "26.04")]
  question := "May a court determine indigency and appoint counsel when the defendant, asked, \
    does not sign the art. 26.04(o) statement?"
  assumed := "Yes: the court must request the signature; nothing is conditioned on it."

theorem unsignedStatement_settled : Settled unsignedStatement := sorry

/-- `qMayUse`. -/
def chapter37Use : OpenQuestion where
  sections := [(.CR, "26.04")]
  question := "Art. 26.04(q) does not prohibit prosecution under Penal Code chapter 37. May the \
    indigency statement itself be evidence in that prosecution?"
  assumed := "Yes."

theorem chapter37Use_settled : Settled chapter37Use := sorry

/-- `mayApprove`. -/
def programRouteExclusive : OpenQuestion where
  sections := [(.CR, "26.05"), (.CR, "26.047")]
  question := "In a county with a managed assigned counsel program, does a fee request of an \
    attorney not appointed through the program still go to the director rather than the judge \
    (art. 26.05(c))?"
  assumed := "Yes: where the county operates a program, the director's route replaces the judge's."

theorem programRouteExclusive_settled : Settled programRouteExclusive := sorry

/-- `cPaymentDeadline`. -/
def paymentDeadlineReach : OpenQuestion where
  sections := [(.CR, "26.05")]
  question := "Art. 26.05(c)'s last sentence has the commissioners court pay, by the 45th day \
    after the application, the amount approved by the presiding judge of the administrative \
    judicial region. Does that day bind payment of a fee the trial judge approved without an \
    appeal? (On an appeal for inaction the day has passed before the appeal can be filed: \
    `inaction_appeal_after_45th_day`.)"
  assumed := "No: by its words it reaches only an amount the regional presiding judge approved."

theorem paymentDeadlineReach_settled : Settled paymentDeadlineReach := sorry

/-- `h052Reimbursable`. -/
def expenseStandard : OpenQuestion where
  sections := [(.CR, "26.05"), (.CR, "26.052")]
  question := "Art. 26.05(d) speaks of 'reasonable and necessary expenses' and reimburses those \
    incurred without approval as art. 26.052(h) does, for expenses 'reasonably necessary and \
    reasonably incurred'. Which test governs them, and is the court's order then mandatory in a \
    noncapital case?"
  assumed := "Art. 26.052(h)'s test, with its 'shall order reimbursement'."

theorem expenseStandard_settled : Settled expenseStandard := sorry

/-- `fPayingCounty`. -/
def payingCounty : OpenQuestion where
  sections := [(.CR, "26.05")]
  question := "Art. 26.05(f): when a habeas corpus hearing is held outside the county where the \
    prosecution was instituted, which county pays?"
  assumed := "The county where the hearing was held."

theorem payingCounty_settled : Settled payingCounty := sorry

/-- `gReaches`. -/
def servicesReached : OpenQuestion where
  sections := [(.CR, "26.05"), (.CR, "1.051")]
  question := "Art. 26.05(g) speaks of legal services provided 'in accordance with Article \
    1.051(c) or (d)'. May repayment be ordered for services of counsel appointed under art. \
    1.051(c-1), whose periods are those of (c), or under (i), before adversarial proceedings?"
  assumed := "No: only services under (c) or (d) (`gReaches`)."

theorem servicesReached_settled : Settled servicesReached := sorry

/-- `gOrder`. A court of appeals (opinion 9939660) says *Mayer v. State*, 309
S.W.3d 552, addresses "requiring an indigent defendant to pay court-appointed
attorney's fees"; *Mayer* itself is not on disk. -/
def repaymentByIndigent : OpenQuestion where
  sections := [(.CR, "26.05"), (.CR, "26.04")]
  question := "Art. 26.05(g) orders payment of what the defendant can pay 'in part or in whole'. \
    May a defendant determined indigent be ordered to pay without a material change in \
    circumstances under art. 26.04(p)? And does a later order under (g-1)(2) need one?"
  assumed := "(g): no order without a material change. (g-1)(2): it states its own test and needs \
    none."

theorem repaymentByIndigent_settled : Settled repaymentByIndigent := sorry

end CaseLaw

end TxLaw.Rules.CR.AppointedCounsel
