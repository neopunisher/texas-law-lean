import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure arts. 62.051 and 62.055: sex offender registration

Registration and change of address, from the official text as downloaded.
Art. 62.051 was last amended effective September 1, 2023 (S.B. 1179, which
added (e-1) and the civil-commitment words of (f)); art. 62.055 effective
September 1, 2021 (S.B. 906, which added (j) and the words "other than a person
described by Subsection (j)" in (a)). Earlier texts are not modelled, so an
offense before those dates needs the older words.

**Modelled.** Every subsection of arts. 62.051 and 62.055, and what they turn
on: who is required (art. 62.002), the centralized registration authority
(art. 62.0045(b)), nonresident workers and students (art. 62.152),
when schools get notice (art. 62.054), and the elements of the failure to
comply (art. 62.102(a)).

**Computation of time.** Days are counted with the first excluded (Gov't Code
§ 311.014(a)), and **a choice:** a last day on a Saturday, Sunday or legal
holiday runs to the next day that is none of those (§ 311.014(b), which reaches
amendments of a code, § 311.002(2)). The day "before" an intended move is not
rolled (`CaseLaw.periodEndsOnWeekend`).

**Not modelled.** Which convictions are reportable (art. 62.001(5)) or
substantially similar (art. 62.003); when the duty expires (art. 62.101), a
finding (`Registrant.dutyExpired`); whether an exemption or early termination
applies (arts. 62.301, 62.404–62.405), a finding (`Registrant.exempted`);
verification after registration (arts. 62.058,
62.202); prerelease notice (art. 62.053); online identifiers, status changes
and visits (arts. 62.0551, 62.057, 62.059); institutions of higher education
(art. 62.153); the centralized authority's notice to a city (art. 62.0045(b));
the grade of the offense (art. 62.102(b)–(d), art. 62.203). "Resides", "intends
to reside", "change address" and "immediately" are not defined and are given as
findings.

A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.SexOffenderRegistration

/-! ## Who is required to register (arts. 62.002, 62.051(a)) -/

inductive Pardon where
  | other
  /-- "a pardon on the basis of subsequent proof of innocence" (art. 62.002(c)). -/
  | proofOfInnocence
  deriving DecidableEq, Repr

/-- Art. 62.152: a person who "resides in another state" and is, or has been,
"employed, carries on a vocation, or is a student in this state". -/
structure NonresidentTie where
  /-- (a)(3): still does. -/
  worksOrStudiesHere : Bool := true
  /-- (e): "establishes another residence in this state to work or attend
  school". -/
  hasTexasResidenceForIt : Bool := false
  /-- (d): "provides notice of that fact to the local law enforcement
  authority". -/
  gaveNotice : Bool := false
  /-- (d): "and receives notice of verification of that fact from the
  authority". -/
  receivedVerification : Bool := false
  deriving DecidableEq, Repr

structure Registrant where
  /-- The day of a "reportable conviction or adjudication" (art. 62.001(5)), if any. -/
  reportableConvictionDay : Option Day := none
  /-- Art. 62.002(c): "set aside on appeal by a court". -/
  setAsideOnAppeal : Bool := false
  pardon : Option Pardon := none
  /-- "required to register as a condition of parole, release to mandatory
  supervision, or community supervision". -/
  conditionOfSupervision : Bool := false
  /-- The period of art. 62.101 has run. How is not modelled. -/
  dutyExpired : Bool := false
  /-- The person is exempted or the duty was ended early. Not modelled. -/
  exempted : Bool := false
  /-- `some`: a nonresident worker or student (art. 62.152). -/
  nonresident : Option NonresidentTie := none
  deriving DecidableEq, Repr

/-- Art. 62.152(d): the duty "ends when the person no longer works or studies in
this state, provides notice of that fact ..., and receives notice of
verification of that fact from the authority". -/
def nonresidentDutyEnded (n : NonresidentTie) : Bool :=
  !n.worksOrStudiesHere && n.gaveNotice && n.receivedVerification

/-- When the duty of a person with a reportable conviction is over. Art.
62.152(c): a person described by (a) "is not subject to Article 62.101"; (d)
says when that person's duty ends. Under (e), one with a Texas residence for the
work or study is outside art. 62.152 and is treated like any other. -/
def dutyOver (r : Registrant) : Bool :=
  r.exempted || match r.nonresident with
    | some n => if n.hasTexasResidenceForIt then r.dutyExpired else nonresidentDutyEnded n
    | none => r.dutyExpired

/-- "A person who has a reportable conviction or adjudication". Art. 62.002(a):
only one "occurring on or after September 1, 1970"; (b)–(c): an appeal or a
pardon does not affect the duty, but a set-aside on appeal or a pardon for proof
of innocence ends it. -/
def hasReportable (r : Registrant) : Bool :=
  r.reportableConvictionDay.any (fun d => decide (date 1970 9 1 ≤ d))
    && !r.setAsideOnAppeal && r.pardon != some .proofOfInnocence && !dutyOver r

/-- Art. 62.051(a): a reportable conviction "or who is required to register as a
condition of parole, release to mandatory supervision, or community
supervision". -/
def required (r : Registrant) : Bool :=
  hasReportable r || (r.conditionOfSupervision && !r.dutyExpired && !r.exempted)

def convicted : Registrant := { reportableConvictionDay := some (date 2019 5 6) }

#guard required convicted && required { conditionOfSupervision := true }
#guard !required {} && !required { reportableConvictionDay := some (date 1970 8 31) }
#guard required { reportableConvictionDay := some (date 1970 9 1) }
#guard required { convicted with pardon := some .other }
#guard !required { convicted with pardon := some .proofOfInnocence }
#guard !required { convicted with setAsideOnAppeal := true }
#guard !required { convicted with dutyExpired := true } && !required { convicted with exempted := true }
#guard required { convicted with dutyExpired := true, nonresident := some {} }
#guard !required
  { convicted with dutyExpired := true, nonresident := some { hasTexasResidenceForIt := true } }
#guard required
  { convicted with nonresident := some { worksOrStudiesHere := false, gaveNotice := true } }
#guard nonresidentDutyEnded
  { worksOrStudiesHere := false, gaveNotice := true, receivedVerification := true }
#guard dutyOver { convicted with exempted := true, nonresident := some {} }

/-! ## Where (arts. 62.051(a), 62.0045(b), 62.152) -/

structure Place where
  county : String
  /-- The municipality, if the place is in one. -/
  municipality : Option String := none
  /-- The county has a centralized registration authority (art. 62.0045). -/
  centralized : Bool := false
  deriving DecidableEq, Repr

inductive Authority where
  | centralized (county : String)
  | police (municipality : String)
  | sheriff (county : String)
  deriving DecidableEq, Repr

/-- "the local law enforcement authority in any municipality where the person
resides or intends to reside ... If the person does not reside or intend to
reside in a municipality, ... in any county". Art. 62.0045(b), "Notwithstanding
any other provision": "only with respect to the centralized registration
authority for the county". -/
def authorityFor (p : Place) : Authority :=
  if p.centralized then .centralized p.county
  else match p.municipality with
    | some m => .police m
    | none => .sheriff p.county

/-- "for more than seven days": eight or more. -/
def moreThanSevenDays (days : Nat) : Bool := 7 < days

/-- Art. 62.051(a): with whom a person who resides or intends to reside at `p`
for `days` days must register or verify. -/
def mustRegisterWith (r : Registrant) (p : Place) (days : Nat) : Option Authority :=
  if required r && moreThanSevenDays days then some (authorityFor p) else none

inductive Step where
  | register
  | verify
  deriving DecidableEq, Repr

/-- "shall register or, if the person is a person for whom registration is
completed under this chapter, verify registration as provided by Subsection (f)". -/
def stepOwed (registrationCompletedForPerson : Bool) : Step :=
  if registrationCompletedForPerson then .verify else .register

/-- Art. 62.152(a), (e): a person with a reportable conviction who "resides in
another state" and "is employed, carries on a vocation, or is a student in this
state", unless the person "establishes another residence in this state to work
or attend school". One who has stopped stays subject until the duty ends under
(d). -/
def under62152 (r : Registrant) : Bool :=
  hasReportable r && r.nonresident.any (fun n => !n.hasTexasResidenceForIt)

/-- Art. 62.152(b): for such a person arts. 62.051 and 62.055 are "based on the
municipality or county in which the person works or attends school". -/
def placeUsed (nonresident : Bool) (residence workOrSchool : Place) : Place :=
  if nonresident then workOrSchool else residence

def austin : Place := { county := "Travis", municipality := some "Austin" }
def ruralTravis : Place := { county := "Travis" }

#guard authorityFor austin == .police "Austin" && authorityFor ruralTravis == .sheriff "Travis"
#guard authorityFor { austin with centralized := true } == .centralized "Travis"
#guard mustRegisterWith convicted austin 7 == none
#guard mustRegisterWith convicted austin 8 == some (.police "Austin")
#guard stepOwed true == .verify && stepOwed false == .register
#guard under62152 { convicted with nonresident := some {} } && !under62152 convicted
#guard !under62152 { convicted with nonresident := some { hasTexasResidenceForIt := true } }
#guard placeUsed true ruralTravis austin == austin && placeUsed false ruralTravis austin == ruralTravis

/-! ## Time -/

/-- A day a period may not end on (Gov't Code § 311.014(b)). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- The last day of a period of `n` days after `start`, carried past a weekend or
holiday. -/
def dueAfter (holiday : Holidays) (start : Day) (n : Nat) : Day :=
  (start.plus n).rollPast (closed holiday)

/-- "not later than the later of" `d` and "the first date the ... authority ...
by policy allows the person" to act, where there is a policy. -/
def orPolicy (d : Day) (policy : Option Day) : Day :=
  match policy with
  | none => d
  | some p => d.later p

-- Monday 1 June 2026 plus 5 days is a Saturday, so the period runs to Monday the 8th.
#guard dueAfter noHolidays (date 2026 6 1) 5 == date 2026 6 8
#guard orPolicy (date 2026 6 8) (some (date 2026 6 3)) == date 2026 6 8
#guard orPolicy (date 2026 6 8) (some (date 2026 6 10)) == date 2026 6 10

/-- The earliest of `days` that `ok` admits. -/
def earliestIn (days : List Day) (ok : Day → Bool) : Option Day :=
  (days.filter ok).foldl (fun best d => some (best.elim d d.earlier)) none

/-- One report for each of the first `periods` successive periods of `len` days
counted from `start`. A period's last day may be carried past a weekend into the
next period, but one report counts for one period only. **A choice:** this is how
"not less than once in each 30-day period" and "not less than weekly" are read,
not as a limit on the gap between reports (`CaseLaw.successivePeriods`). -/
def onePerPeriod (holiday : Holidays) (start : Day) (len periods : Nat)
    (reports : List Day) : Bool :=
  ((List.range periods).foldl (fun (unused : Option (List Day)) k => unused.bind fun rs =>
    (earliestIn rs fun d => decide (start.plus (k * len) < d)
      && decide (d ≤ dueAfter holiday start ((k + 1) * len))).map rs.erase)
    (some reports)).isSome

/-- How many periods of `len` days from `start` have run out before `stop`: the
last day, carried past a weekend or holiday, is before it. On the last day itself
there is still time. **A choice:** the same when `stop` is the day of a move
(`CaseLaw.periodEndingOnMoveDay`). -/
def fullPeriods (holiday : Holidays) (start stop : Day) (len : Nat) : Nat :=
  ((List.range (daysBetween start stop / len)).filter fun k =>
    decide (dueAfter holiday start ((k + 1) * len) < stop)).length

#guard earliestIn [date 2026 6 9, date 2026 6 5] (fun _ => true) == some (date 2026 6 5)
#guard onePerPeriod noHolidays (date 2026 6 1) 7 2 [date 2026 6 5, date 2026 6 12]
#guard !onePerPeriod noHolidays (date 2026 6 1) 7 2 [date 2026 6 5]
-- Saturday 6 June: the first week runs to Monday the 15th, inside the second.
#guard !onePerPeriod noHolidays (date 2026 6 6) 7 2 [date 2026 6 15]
#guard onePerPeriod noHolidays (date 2026 6 6) 7 2 [date 2026 6 16, date 2026 6 15]
#guard fullPeriods noHolidays (date 2026 6 1) (date 2026 6 15) 7 == 1
#guard fullPeriods noHolidays (date 2026 6 1) (date 2026 6 16) 7 == 2
#guard fullPeriods noHolidays (date 2026 6 6) (date 2026 6 15) 7 == 0
#guard fullPeriods noHolidays (date 2026 6 6) (date 2026 6 16) 7 == 1

/-! ## Art. 62.051(a): the deadline -/

/-- "not later than the later of: (1) the seventh day after the person's arrival
in the municipality or county; or (2) the first date the local law enforcement
authority ... by policy allows the person to register or verify registration". -/
def registerBy (holiday : Holidays) (arrival : Day) (policy : Option Day) : Day :=
  orPolicy (dueAfter holiday arrival 7) policy

def registeredInTime (holiday : Holidays) (arrival : Day) (policy : Option Day)
    (done : Day) : Bool :=
  decide (done ≤ registerBy holiday arrival policy)

#guard registerBy noHolidays (date 2026 6 1) none == date 2026 6 8
#guard registeredInTime noHolidays (date 2026 6 1) none (date 2026 6 8)
#guard !registeredInTime noHolidays (date 2026 6 1) none (date 2026 6 9)
#guard registeredInTime noHolidays (date 2026 6 1) (some (date 2026 6 11)) (date 2026 6 11)

/-! ## Art. 62.051(b)–(e-1): the form -/

inductive Recipient where
  | criminalJustice
  | juvenileJustice
  | civilCommitmentOffice
  | localAuthority
  | campusSecurity
  | countyJail
  | court
  | anyoneElse
  deriving DecidableEq, Repr

/-- (b): "The department shall provide ... with a form for registering persons". -/
def departmentProvidesFormTo : Recipient → Bool
  | .anyoneElse => false
  | _ => true

/-- The items of (c), one for each subdivision. -/
inductive FormItem where
  /-- (1): full name, date of birth, sex, race, height, weight, eye and hair
  color, social security and driver's license numbers, shoe size. -/
  | identity
  /-- (1-a) -/
  | address
  /-- (1-b): aliases and home, work and cellular telephone numbers. -/
  | aliasesAndPhones
  /-- (2) -/
  | photoAndFingerprints
  /-- (3): type of offense, age of victim, date of conviction, punishment. -/
  | offenseDetails
  /-- (4) -/
  | releaseStatus
  /-- (5): each license, art. 62.005(g), held or sought. -/
  | licenses
  /-- (6): employment, vocation or study at an institution of higher education. -/
  | higherEducation
  /-- (7) -/
  | onlineIdentifiers
  /-- (8): "the vehicle registration information ... of any vehicle owned by the
  person". -/
  | vehicles
  /-- (9): "any other information required by the department". -/
  | departmentOther
  deriving DecidableEq, Repr

inductive AddressEntry where
  | address
  | descriptionsOfLocations
  deriving DecidableEq, Repr

/-- (1-a): the address, "or, if the person does not reside or intend to reside
at a physical address, a detailed description of each geographical location". -/
def addressEntry (atPhysicalAddress : Bool) : AddressEntry :=
  if atPhysicalAddress then .address else .descriptionsOfLocations

/-- (2): "a recent color photograph or, if possible, an electronic digital image
of the person and a complete set of the person's fingerprints". -/
def photoAndFingerprintsSupplied (colorPhoto digitalImage fingerprints : Bool) : Bool :=
  (colorPhoto || digitalImage) && fingerprints

/-- The offenses (c)(8) tells apart. -/
inductive Offense where
  /-- Penal Code § 20A.02(a), by subdivision. -/
  | trafficking (subdivision : Nat)
  /-- § 20A.03, with the § 20A.02(a) subdivisions of the conduct it rests on. -/
  | continuousTrafficking (conduct : List Nat)
  | other
  deriving DecidableEq, Repr

/-- "Section 20A.02(a)(3), (4), (7), or (8)". -/
def listedTrafficking (n : Nat) : Bool := n == 3 || n == 4 || n == 7 || n == 8

/-- (8)(A)–(B): § 20A.02(a)(3), (4), (7) or (8), or § 20A.03 "if based partly or
wholly on conduct that constitutes an offense under" one of those. -/
def vehicleOffense : Offense → Bool
  | .trafficking n => listedTrafficking n
  | .continuousTrafficking c => c.any listedTrafficking
  | .other => false

def allItems : List FormItem :=
  [.identity, .address, .aliasesAndPhones, .photoAndFingerprints, .offenseDetails,
   .releaseStatus, .licenses, .higherEducation, .onlineIdentifiers, .vehicles, .departmentOther]

/-- (c): what "The registration form shall require" of a person with these
reportable convictions. -/
def requiredItems (offenses : List Offense) : List FormItem :=
  allItems.filter fun i => i != .vehicles || offenses.any vehicleOffense

/-- (c)–(d): the form asks for every item and "must contain a statement and
description of any registration duties the person has or may have". -/
def formAdequate (offenses : List Offense) (asks : FormItem → Bool)
    (statesDuties : Bool) : Bool :=
  (requiredItems offenses).all asks && statesDuties

/-- (g): "shall ensure that the person's registration form is complete and
accurate with respect to each item of information required". -/
def formCompleteAndAccurate (offenses : List Offense) (accurate : FormItem → Bool) : Bool :=
  (requiredItems offenses).all accurate

/-- (k): "may not refuse or otherwise fail to provide any information required
for the accurate completion of the registration form". -/
def failsToProvide (offenses : List Offense) (provided : FormItem → Bool) : Bool :=
  (requiredItems offenses).any fun i => !provided i

inductive CopyTo where
  | department
  | campusSecurity
  deriving DecidableEq, Repr

/-- (e): a copy goes "to the department and, if the person resides on the campus
of a public or private institution of higher education, to any authority for
campus security for that institution". -/
def copyRecipients (residesOnCampus : Bool) : List CopyTo :=
  .department :: (if residesOnCampus then [.campusSecurity] else [])

/-- (e): "Not later than the third day after the registration". -/
def copyDue (holiday : Holidays) (registered : Day) : Day := dueAfter holiday registered 3

/-- (e-1): the Texas Civil Commitment Office registers "on behalf of a person who
is civilly committed as a sexually violent predator ... and required to reside
in a civil commitment center". -/
def officeRegistersFor (civillyCommitted requiredToResideInCenter : Bool) : Bool :=
  civillyCommitted && requiredToResideInCenter

/-- (e-1): such a person "is not required to verify the registration until the
person is authorized to reside outside of the civil commitment center". -/
def verificationOwed (registeredByOffice authorizedOutside : Bool) : Bool :=
  !registeredByOffice || authorizedOutside

#guard departmentProvidesFormTo .countyJail && !departmentProvidesFormTo .anyoneElse
#guard addressEntry false == .descriptionsOfLocations
#guard photoAndFingerprintsSupplied false true true && !photoAndFingerprintsSupplied true true false
#guard vehicleOffense (.trafficking 7) && !vehicleOffense (.trafficking 1)
#guard vehicleOffense (.continuousTrafficking [1, 4]) && !vehicleOffense (.continuousTrafficking [2])
#guard (requiredItems [.other]).length == 10 && (requiredItems [.other, .trafficking 3]).length == 11
#guard formAdequate [.other] (· != .vehicles) true && !formAdequate [.other] (fun _ => true) false
#guard formCompleteAndAccurate [.other] (· != .vehicles)
#guard !formCompleteAndAccurate [.trafficking 4] (· != .vehicles)
#guard failsToProvide [.other] (· != .onlineIdentifiers) && !failsToProvide [.other] (fun _ => true)
#guard copyRecipients true == [.department, .campusSecurity] && copyRecipients false == [.department]
#guard copyDue noHolidays (date 2026 6 1) == date 2026 6 4
#guard officeRegistersFor true true && !officeRegistersFor true false
#guard !verificationOwed true false && verificationOwed true true && verificationOwed false false

/-! ## Art. 62.051(f): verifying after release -/

/-- The day (f) counts from: release, or, for a civilly committed predator,
authorization to reside outside the center. -/
inductive ReleaseEvent where
  | released (day : Day)
  | authorizedOutsideCenter (day : Day)
  deriving DecidableEq, Repr

def ReleaseEvent.day : ReleaseEvent → Day
  | .released d => d
  | .authorizedOutsideCenter d => d

/-- (f): "Not later than the seventh day after the date on which the person is
released or ... authorized to reside outside of the civil commitment center". -/
def verifyByF (holiday : Holidays) (e : ReleaseEvent) : Day := dueAfter holiday e.day 7

/-- (a) and (f) each set a date for verifying. **A choice:** both are binding,
so the report must meet both; (a)'s policy date does not excuse missing (f)'s
seventh day (`CaseLaw.verificationDeadline`). Art. 62.053(a)(1)(A), the notice
given on release, points toward the later date (`verifiedByRegisterDate`). -/
def verifiedInTime (holiday : Holidays) (e : ReleaseEvent) (arrival : Day)
    (policy : Option Day) (done : Day) : Bool :=
  registeredInTime holiday arrival policy done && decide (done ≤ verifyByF holiday e)

/-- The other reading: (a)'s "later of" date alone. -/
def verifiedByRegisterDate (holiday : Holidays) (arrival : Day) (policy : Option Day)
    (done : Day) : Bool :=
  registeredInTime holiday arrival policy done

structure Verification where
  proofOfIdentity : Bool
  proofOfResidence : Bool
  /-- Complete and accurate, after "any necessary additions or corrections". -/
  completeAndAccurate : Bool
  signed : Bool
  deriving DecidableEq, Repr

/-- (f): the authority "shall require the person to produce proof of the person's
identity and residence before the authority gives the registration form". -/
def mayHandOverForm (v : Verification) : Bool := v.proofOfIdentity && v.proofOfResidence

/-- (f): "the person shall verify registration by signing the form", with any
additions or corrections made "before signing". -/
def properlyVerified (v : Verification) : Bool :=
  mayHandOverForm v && v.completeAndAccurate && v.signed

#guard verifyByF noHolidays (.released (date 2026 6 1)) == date 2026 6 8
#guard verifiedInTime noHolidays (.released (date 2026 6 1)) (date 2026 6 1) none (date 2026 6 8)
#guard !verifiedInTime noHolidays (.authorizedOutsideCenter (date 2026 6 1)) (date 2026 6 1) none (date 2026 6 9)
#guard properlyVerified ⟨true, true, true, true⟩ && !properlyVerified ⟨true, false, true, true⟩

/-! ## Art. 62.051(h): not at the intended residence -/

structure Departure where
  /-- "the date on which the person is released or the date on which the person
  leaves a previous residence". -/
  left : Day
  movedToIntended : Option Day := none
  /-- A juvenile probation, community supervision or parole officer supervises. -/
  supervised : Bool := true
  deriving DecidableEq, Repr

/-- (h): "does not move to an intended residence by the end of the seventh day
after" leaving: a move on the seventh day is in time. Like the other periods
counted forward, it runs past a weekend or holiday
(`CaseLaw.periodEndsOnWeekend`). -/
def notMovedBySeventhDay (holiday : Holidays) (d : Departure) : Bool :=
  !(d.movedToIntended.any fun m => decide (m ≤ dueAfter holiday d.left 7))

/-- (h)(1): report to the supervising officer "by not later than the seventh day
after". `none`: (h) asks for no report. -/
def officerReportBy (holiday : Holidays) (r : Registrant) (d : Departure) : Option Day :=
  if required r && d.supervised && notMovedBySeventhDay holiday d then
    some (dueAfter holiday d.left 7)
  else none

/-- A report to the supervising officer under (h). -/
structure OfficerReport where
  day : Day
  /-- "and provide the officer with the address of the person's temporary
  residence". -/
  gaveTemporaryAddress : Bool := true
  deriving DecidableEq, Repr

/-- (h)(1): does `x` meet the report `officerReportBy` asks for, if it asks for
one? -/
def officerReportComplies (holiday : Holidays) (r : Registrant) (d : Departure)
    (x : OfficerReport) : Bool :=
  (officerReportBy holiday r d).all fun last =>
    decide (d.left ≤ x.day) && decide (x.day ≤ last) && x.gaveTemporaryAddress

/-- (h)(2): "not less than weekly during any period of time in which the person
has not moved", each time with the temporary address. `first` is the day of the
(h)(1) report and `stop` the day of the move, or the day asked about. **A
choice:** the weeks are counted from `first`
(`CaseLaw.confirmationPeriodAnchor`). -/
def officerWeekly (holiday : Holidays) (first stop : Day) (reports : List OfficerReport) : Bool :=
  onePerPeriod holiday first 7 (fullPeriods holiday first stop 7)
    ((reports.filter (·.gaveTemporaryAddress)).map (·.day))

def leftJune1 : Departure := { left := date 2026 6 1 }

#guard officerReportBy noHolidays convicted leftJune1 == some (date 2026 6 8)
#guard officerReportBy noHolidays convicted { leftJune1 with movedToIntended := some (date 2026 6 8) } == none
#guard officerReportBy noHolidays convicted { leftJune1 with movedToIntended := some (date 2026 6 9) }
  == some (date 2026 6 8)
-- Left Saturday 6 June: the seventh day runs to Monday the 15th.
#guard !notMovedBySeventhDay noHolidays { left := date 2026 6 6, movedToIntended := some (date 2026 6 15) }
#guard notMovedBySeventhDay noHolidays { left := date 2026 6 6, movedToIntended := some (date 2026 6 16) }
#guard officerReportComplies noHolidays convicted leftJune1 { day := date 2026 6 8 }
#guard !officerReportComplies noHolidays convicted leftJune1
  { day := date 2026 6 8, gaveTemporaryAddress := false }
#guard officerWeekly noHolidays (date 2026 6 8) (date 2026 6 23)
  [{ day := date 2026 6 15 }, { day := date 2026 6 22 }]
#guard !officerWeekly noHolidays (date 2026 6 8) (date 2026 6 23) [{ day := date 2026 6 15 }]
#guard !officerWeekly noHolidays (date 2026 6 8) (date 2026 6 23)
  [{ day := date 2026 6 15 }, { day := date 2026 6 22, gaveTemporaryAddress := false }]

/-! ## Art. 62.051(i): work or school in another state -/

structure OtherStateWork where
  residesInTexas : Bool := true
  /-- "employed, carries on a vocation, or is a student in another state". -/
  worksOrStudiesThere : Bool := true
  /-- "the other state has a registration requirement for sex offenders". -/
  thatStateRequiresRegistration : Bool := true
  atInstitutionOfHigherEducation : Bool := false
  campusSecurityExists : Bool := false
  deriving DecidableEq, Repr

/-- (i), first sentence: register with the other state's designated authority.
It speaks only of "a person who has a reportable conviction or adjudication". -/
def registerWithOtherState (r : Registrant) (w : OtherStateWork) : Bool :=
  hasReportable r && w.residesInTexas && w.worksOrStudiesThere && w.thatStateRequiresRegistration

/-- (i), second sentence: "the person shall also register with" campus security.
**A choice:** "also" carries the first sentence's conditions, the other state's
registration requirement among them, as art. 62.053(g)(2) words it
(`CaseLaw.campusNeedsStateRequirement`). -/
def registerWithOtherCampus (r : Registrant) (w : OtherStateWork) : Bool :=
  registerWithOtherState r w && w.atInstitutionOfHigherEducation && w.campusSecurityExists

/-- (i): "not later than the 10th day after the date on which the person begins
to work or attend school". No policy date. -/
def otherStateBy (holiday : Holidays) (began : Day) : Day := dueAfter holiday began 10

#guard registerWithOtherState convicted {} && !registerWithOtherState { conditionOfSupervision := true } {}
#guard !registerWithOtherState convicted { thatStateRequiresRegistration := false }
#guard registerWithOtherCampus convicted { atInstitutionOfHigherEducation := true, campusSecurityExists := true }
#guard !registerWithOtherCampus convicted { atInstitutionOfHigherEducation := true }
#guard otherStateBy noHolidays (date 2026 6 1) == date 2026 6 11

/-! ## Art. 62.051(j): released with no supervision -/

structure PrisonRelease where
  released : Day
  onParole : Bool := false
  otherSupervision : Bool := false
  /-- The registration form indicates an intended residence. -/
  formShowsAddress : Bool := true
  movedThere : Bool := true
  deriving DecidableEq, Repr

/-- (j): released "without being released to parole or placed on any other form
of supervision", and either did not move to the indicated address or indicated
none. -/
def jApplies (r : Registrant) (p : PrisonRelease) : Bool :=
  required r && !p.onParole && !p.otherSupervision && (!p.formShowsAddress || !p.movedThere)

/-- (j): "not later than the seventh day after the date on which the person is
released". -/
def jReportBy (holiday : Holidays) (r : Registrant) (p : PrisonRelease) : Option Day :=
  if jApplies r p then some (dueAfter holiday p.released 7) else none

structure ResidenceReport where
  day : Day
  inPerson : Bool := true
  /-- To the authority of the municipality or county where the person is residing. -/
  toAuthorityWhereResiding : Bool := true
  /-- The address, or "a detailed description of the geographical location". -/
  gaveAddressOrDescription : Bool := true
  deriving DecidableEq, Repr

/-- (j)(1): the manner of the report; `jReportBy` gives its date. -/
def jReportComplies (x : ResidenceReport) : Bool :=
  x.inPerson && x.toAuthorityWhereResiding && x.gaveAddressOrDescription

/-- (j)(2): the reports go on "until the person indicates the person's current
address as the person's intended residence on the registration form or otherwise
complies with the requirements of Article 62.055". -/
def jContinues (indicatedCurrentAddressOnForm compliedWith62055 : Bool) : Bool :=
  !indicatedCurrentAddressOnForm && !compliedWith62055

/-- (j)(2): "continue to report, in the manner required by Subdivision (1), to
that authority not less than once in each succeeding 30-day period and provide
that authority with the address". **A choice:** the periods are counted from
`first`, the day of the (j)(1) report (`CaseLaw.confirmationPeriodAnchor`). -/
def jPeriodicReports (holiday : Holidays) (first stop : Day) (reports : List ResidenceReport) :
    Bool :=
  onePerPeriod holiday first 30 (fullPeriods holiday first stop 30)
    ((reports.filter jReportComplies).map (·.day))

def releasedNoHome : PrisonRelease := { released := date 2026 6 1, formShowsAddress := false }

#guard jReportBy noHolidays convicted releasedNoHome == some (date 2026 6 8)
#guard jReportBy noHolidays convicted { releasedNoHome with onParole := true } == none
#guard jReportBy noHolidays convicted { released := date 2026 6 1 } == none
#guard jApplies convicted { released := date 2026 6 1, movedThere := false }
#guard jReportComplies { day := date 2026 6 8 }
#guard !jReportComplies { day := date 2026 6 8, inPerson := false }
#guard jContinues false false && !jContinues true false && !jContinues false true
#guard jPeriodicReports noHolidays (date 2026 6 8) (date 2026 8 8)
  [{ day := date 2026 7 1 }, { day := date 2026 8 3 }]
#guard !jPeriodicReports noHolidays (date 2026 6 8) (date 2026 8 8) [{ day := date 2026 7 1 }]
#guard !jPeriodicReports noHolidays (date 2026 6 8) (date 2026 8 8)
  [{ day := date 2026 7 1 }, { day := date 2026 8 3, inPerson := false }]

/-! ## Art. 62.055(a): before and after a move -/

/-- Art. 62.055(j)(2): who requires the committed person to live outside a civil
commitment center. -/
inductive OutsideOrder where
  /-- (j)(2)(A): "a court under Chapter 574, Health and Safety Code". -/
  | court574
  /-- (j)(2)(B): the Texas Civil Commitment Office. -/
  | commitmentOffice
  deriving DecidableEq, Repr

structure Commitment where
  /-- "civilly committed as a sexually violent predator under Chapter 841". -/
  committed : Bool := false
  requiredOutsideCenterBy : Option OutsideOrder := none
  deriving DecidableEq, Repr

/-- (j)(1)–(2): "a person described by Subsection (j)". -/
def describedByJ (c : Commitment) : Bool := c.committed && c.requiredOutsideCenterBy.isSome

/-- (a): both sentences reach "a person, other than a person described by
Subsection (j), required to register". -/
def aApplies (r : Registrant) (c : Commitment) : Bool := required r && !describedByJ c

structure IntentReport where
  day : Day
  inPerson : Bool := true
  /-- To "the local law enforcement authority designated as the person's primary
  registration authority". -/
  toPrimaryAuthority : Bool := true
  toSupervisingOfficer : Bool := true
  gaveMoveDate : Bool := true
  gaveNewAddress : Bool := true
  deriving DecidableEq, Repr

/-- (a): "not later than the seventh day before the intended change". -/
def noticeBy (anticipated : Day) : Day := anticipated.minus 7

/-- (a), first sentence. The officer is reported to where one supervises the
person. The duty runs "regardless of whether the person intends to move to
another state", and has no date set by an authority's policy. -/
def intentReportComplies (supervised : Bool) (anticipated : Day) (x : IntentReport) : Bool :=
  decide (x.day ≤ noticeBy anticipated) && x.inPerson && x.toPrimaryAuthority
    && (!supervised || x.toSupervisingOfficer) && x.gaveMoveDate && x.gaveNewAddress

/-- Where the person moves. -/
inductive Destination where
  | texas (place : Place)
  | otherState (requiresRegistration : Bool)
  deriving DecidableEq, Repr

/-- (a), second sentence: the report after a move goes to the authority "in the
municipality or county in which the person's new residence is located" (the
county's centralized authority where there is one). A move out of the state has
no such authority; (c) governs it. -/
def arrivalAuthority : Destination → Option Authority
  | .texas p => some (authorityFor p)
  | .otherState _ => none

/-- (a): "not later than the later of the seventh day after changing the address
or the first date the applicable local law enforcement authority by policy
allows the person to report". -/
def arrivalBy (holiday : Holidays) (changed : Day) (policy : Option Day) : Day :=
  orPolicy (dueAfter holiday changed 7) policy

structure ArrivalReport where
  day : Day
  inPerson : Bool := true
  toAuthorityOfNewResidence : Bool := true
  proofOfIdentity : Bool := true
  proofOfResidence : Bool := true
  deriving DecidableEq, Repr

def arrivalReportComplies (holiday : Holidays) (changed : Day) (policy : Option Day)
    (x : ArrivalReport) : Bool :=
  decide (x.day ≤ arrivalBy holiday changed policy) && x.inPerson && x.toAuthorityOfNewResidence
    && x.proofOfIdentity && x.proofOfResidence

#guard describedByJ { committed := true, requiredOutsideCenterBy := some .court574 }
#guard !describedByJ { committed := true }
#guard aApplies convicted {}
#guard !aApplies convicted { committed := true, requiredOutsideCenterBy := some .commitmentOffice }
#guard noticeBy (date 2026 6 15) == date 2026 6 8
#guard intentReportComplies true (date 2026 6 15) { day := date 2026 6 8 }
#guard !intentReportComplies true (date 2026 6 15) { day := date 2026 6 9 }
#guard !intentReportComplies true (date 2026 6 15) { day := date 2026 6 8, toSupervisingOfficer := false }
#guard intentReportComplies false (date 2026 6 15) { day := date 2026 6 8, toSupervisingOfficer := false }
#guard arrivalAuthority (.texas ruralTravis) == some (.sheriff "Travis")
#guard arrivalAuthority (.otherState true) == none
#guard arrivalReportComplies noHolidays (date 2026 6 15) none { day := date 2026 6 22 }
#guard !arrivalReportComplies noHolidays (date 2026 6 15) none { day := date 2026 6 23 }
#guard arrivalReportComplies noHolidays (date 2026 6 15) (some (date 2026 6 25)) { day := date 2026 6 25 }
#guard !arrivalReportComplies noHolidays (date 2026 6 15) none { day := date 2026 6 22, proofOfResidence := false }

/-- The two reports are two ways of committing one offense for each move.
**A choice** (`CaseLaw.oneOffensePerMove`). -/
def offensesForMove (missedBefore missedAfter : Bool) : Nat :=
  if missedBefore || missedAfter then 1 else 0

#guard offensesForMove true true == 1 && offensesForMove false true == 1 && offensesForMove false false == 0

/-! ## Art. 62.055(b)–(d): forwarding, and moving to another state -/

inductive Office where
  | primaryAuthority
  | newAreaAuthority
  | department
  deriving DecidableEq, Repr

/-- (b): the supervising officer forwards "to the local law enforcement authority
designated as the person's primary registration authority ... and, if the person
intends to move to another municipality or county in this state, to the
applicable local law enforcement authority" there. -/
def officerForwardsTo (toAnotherTexasArea : Bool) : List Office :=
  .primaryAuthority :: (if toAnotherTexasArea then [.newAreaAuthority] else [])

/-- (b): "Not later than the third day after receipt of notice". -/
def officerForwardBy (holiday : Holidays) (received : Day) : Day := dueAfter holiday received 3

/-- (c): "not later than the 10th day after the date on which the person arrives
in the other state", if that state has a registration requirement. -/
def registerInNewStateBy (holiday : Holidays) (arrived : Day) (requiresRegistration : Bool) :
    Option Day :=
  if requiresRegistration then some (dueAfter holiday arrived 10) else none

/-- (d): the authority counts from receipt "under Subsection (a) or (b),
whichever is earlier". -/
def authorityForwardBy (holiday : Holidays) (fromPerson fromOfficer : Option Day) : Option Day :=
  let first := match fromPerson, fromOfficer with
    | some a, some b => some (a.earlier b)
    | some a, none => some a
    | none, some b => some b
    | none, none => none
  first.map fun d => dueAfter holiday d 3

/-- (d): "to the department and, if the person intends to move to another
municipality or county in this state, to the applicable local law enforcement
authority" there. -/
def authorityForwardsTo (toAnotherTexasArea : Bool) : List Office :=
  .department :: (if toAnotherTexasArea then [.newAreaAuthority] else [])

#guard officerForwardsTo true == [.primaryAuthority, .newAreaAuthority]
#guard officerForwardsTo false == [.primaryAuthority]
#guard officerForwardBy noHolidays (date 2026 6 1) == date 2026 6 4
#guard registerInNewStateBy noHolidays (date 2026 6 1) true == some (date 2026 6 11)
#guard registerInNewStateBy noHolidays (date 2026 6 1) false == none
#guard authorityForwardBy noHolidays (some (date 2026 6 2)) (some (date 2026 6 1)) == some (date 2026 6 4)
#guard authorityForwardBy noHolidays none none == none
#guard authorityForwardsTo false == [.department]

/-! ## Art. 62.055(e): the move does not happen as reported -/

/-- (e): "If a person who reports to a local law enforcement authority under
Subsection (a) does not move on or before the anticipated move date or does not
move to the new address provided". `moved := none` is no move by the day asked
about, which is after the anticipated date. -/
def planFailed (reportedUnderA : Bool) (anticipated : Day) (moved : Option Day)
    (toReportedAddress : Bool) : Bool :=
  reportedUnderA && match moved with
    | none => true
    | some m => !decide (m ≤ anticipated) || !toReportedAddress

/-- (e)(1): "not later than the seventh day after the anticipated move date". -/
def firstExplanationBy (holiday : Holidays) (anticipated : Day) : Day :=
  dueAfter holiday anticipated 7

/-- The first day on which the plan reported under (a) has failed: the day of a
move to some other address (`movedElsewhere`), or else the day after the
anticipated move date, which is the last day for moving on time. -/
def planFailedOn (anticipated : Day) (movedElsewhere : Option Day) : Day :=
  movedElsewhere.elim (anticipated.plus 1) (·.earlier (anticipated.plus 1))

/-- A report to the primary authority under (e)(1). -/
structure ExplanationReport where
  day : Day
  toPrimaryAuthority : Bool := true
  /-- "provide an explanation to the authority regarding any changes in the
  anticipated move date and intended residence". -/
  gaveExplanation : Bool := true
  deriving DecidableEq, Repr

/-- (e)(1): "not later than the seventh day after the anticipated move date, and
not less than weekly after that seventh day, report to" the primary authority
with an explanation. The first report is none of the weekly ones. `failed` is
`planFailedOn`; `stop` is the day of the move to an intended residence, or the
day asked about, and the first report is taken to have fallen due by then.
**A choice:** a report made before the plan failed, such as the one before the
move, is not the first explanation (`CaseLaw.explanationBeforeFailure`).
**A choice:** (e)(1) names no end; like (e)(2), it is read to stop once the
person has moved to an intended residence
(`CaseLaw.explanationReportsEnd`). -/
def explanationReportsComply (holiday : Holidays) (anticipated failed stop : Day)
    (reports : List ExplanationReport) : Bool :=
  let days := (reports.filter fun x => x.toPrimaryAuthority && x.gaveExplanation).map (·.day)
  match earliestIn days fun d =>
      decide (failed ≤ d) && decide (d ≤ firstExplanationBy holiday anticipated) with
  | none => false
  | some first =>
    onePerPeriod holiday (anticipated.plus 7) 7
      (fullPeriods holiday (anticipated.plus 7) stop 7) (days.erase first)

/-- (e)(2): report to the supervising officer "not less than weekly during any
period in which the person has not moved to an intended residence". `start` is
when that period began. Nobody is named for a person under no supervision. -/
def officerWeeklyAfterPlanFailed (holiday : Holidays) (supervised : Bool) (start stop : Day)
    (reports : List Day) : Bool :=
  !supervised || onePerPeriod holiday start 7 (fullPeriods holiday start stop 7) reports

#guard !planFailed true (date 2026 6 15) (some (date 2026 6 15)) true
#guard !planFailed true (date 2026 6 15) (some (date 2026 6 10)) true
#guard planFailed true (date 2026 6 15) (some (date 2026 6 16)) true
#guard planFailed true (date 2026 6 15) (some (date 2026 6 15)) false
#guard planFailed true (date 2026 6 15) none true && !planFailed false (date 2026 6 15) none true
#guard planFailedOn (date 2026 6 15) none == date 2026 6 16
#guard planFailedOn (date 2026 6 15) (some (date 2026 6 10)) == date 2026 6 10
#guard planFailedOn (date 2026 6 15) (some (date 2026 6 20)) == date 2026 6 16
#guard firstExplanationBy noHolidays (date 2026 6 15) == date 2026 6 22
#guard explanationReportsComply noHolidays (date 2026 6 15) (date 2026 6 16) (date 2026 7 7)
  [{ day := date 2026 6 22 }, { day := date 2026 6 29 }, { day := date 2026 7 6 }]
#guard !explanationReportsComply noHolidays (date 2026 6 15) (date 2026 6 16) (date 2026 7 7)
  [{ day := date 2026 6 22 }, { day := date 2026 7 6 }]
#guard !explanationReportsComply noHolidays (date 2026 6 15) (date 2026 6 16) (date 2026 6 22)
  [{ day := date 2026 6 8 }]
#guard !explanationReportsComply noHolidays (date 2026 6 15) (date 2026 6 16) (date 2026 6 22)
  [{ day := date 2026 6 22, gaveExplanation := false }]
#guard officerWeeklyAfterPlanFailed noHolidays false (date 2026 6 15) (date 2026 7 6) []
#guard !officerWeeklyAfterPlanFailed noHolidays true (date 2026 6 15) (date 2026 7 6) []

/-! ## Art. 62.055(f)–(h): notice to schools and other states -/

/-- (f): the department informs the new area's authority "not later than the
third day after the date on which the department receives information". -/
def departmentInformsBy (holiday : Holidays) (received : Day) : Day := dueAfter holiday received 3

/-- (f): "Not later than the eighth day after the date on which the local law
enforcement authority is informed" it verifies the victim's age, the basis for
registration and the risk level. -/
def authorityVerifiesBy (holiday : Holidays) (informed : Day) : Day := dueAfter holiday informed 8

/-- The basis on which the person is subject to registration, as art. 62.054
sorts it (each with its substantially similar offenses elsewhere). -/
inductive NoticeBasis where
  /-- Penal Code § 43.25 or § 43.26. -/
  | childPerformanceOrPornography
  /-- § 25.02. -/
  | prohibitedSexualConduct
  | otherOffense
  deriving DecidableEq, Repr

structure NoticeFacts where
  /-- The victim's age in completed years "at the time of the offense". -/
  victimAge : Nat
  victimSecondaryStudent : Bool := false
  registrantSecondaryStudent : Bool := false
  basis : NoticeBasis := .otherOffense
  deriving DecidableEq, Repr

/-- (f) sends notice to the superintendent and private school administrators "in
accordance with Article 62.054": only if (a)(1)–(3) is met, and never where (b)
names § 25.02. -/
def schoolsNotified (x : NoticeFacts) : Bool :=
  x.basis != .prohibitedSexualConduct &&
    (decide (x.victimAge < 17) || x.victimSecondaryStudent || x.registrantSecondaryStudent
      || x.basis == .childPerformanceOrPornography)

inductive Staff where
  | peaceOfficer
  | securityPersonnel
  | principal
  | nurse
  | counselor
  | other (appropriate : Bool)
  deriving DecidableEq, Repr

/-- (f): the superintendent releases the information to "appropriate school
district personnel, including peace officers and security personnel, principals,
nurses, and counselors". -/
def superintendentReleasesTo : Staff → Bool
  | .other appropriate => appropriate
  | _ => true

inductive NoticeInfo where
  | socialSecurityNumber
  | driversLicenseNumber
  | telephoneNumber
  | identifiesVictim
  | other
  deriving DecidableEq, Repr

/-- (g): the notice includes what "the authority determines is necessary to
protect the public, except" the items of (g)(1)–(2). -/
def includedInSchoolNotice (determinedNecessary : Bool) (i : NoticeInfo) : Bool :=
  determinedNecessary && i == .other

inductive DepartmentAct where
  | informOtherStateAgency
  | sendFormToFBI
  deriving DecidableEq, Repr

/-- (h): on a move to another state the department "shall, immediately" inform
that state's agency, "if that state has a registration requirement", and send
the FBI the form, record of conviction and fingerprints. -/
def departmentOnMoveOut (requiresRegistration : Bool) : List DepartmentAct :=
  (if requiresRegistration then [.informOtherStateAgency] else []) ++ [.sendFormToFBI]

#guard departmentInformsBy noHolidays (date 2026 6 1) == date 2026 6 4
#guard authorityVerifiesBy noHolidays (date 2026 6 1) == date 2026 6 9
#guard schoolsNotified { victimAge := 16 } && !schoolsNotified { victimAge := 17 }
#guard schoolsNotified { victimAge := 30, registrantSecondaryStudent := true }
#guard schoolsNotified { victimAge := 30, basis := .childPerformanceOrPornography }
#guard !schoolsNotified { victimAge := 10, basis := .prohibitedSexualConduct }
#guard superintendentReleasesTo .nurse && !superintendentReleasesTo (.other false)
#guard includedInSchoolNotice true .other && !includedInSchoolNotice true .telephoneNumber
#guard departmentOnMoveOut false == [.sendFormToFBI]

/-! ## Art. 62.055(i): no physical address -/

/-- (i): "resides for more than seven days at a location or locations to which a
physical address has not been assigned by a governmental entity". -/
def confirmationOwed (r : Registrant) (addressAssigned : Bool) (days : Nat) : Bool :=
  required r && !addressAssigned && moreThanSevenDays days

/-- (i)(1): report to the municipality's authority, "or, if the person does not
reside in a municipality", the county's. **A choice:** art. 62.0045(b)'s
"change of address requirements of Article 62.055" include this one, so a
centralized authority takes the report
(`CaseLaw.centralizedReachesLackOfAddress`). -/
def confirmationAuthority (p : Place) : Authority := authorityFor p

/-- (i): "not less than once in each 30-day period", with (2) "a detailed
description of the applicable location or locations". **A choice:** the periods
are counted from `since`, the day the person began to reside there
(`CaseLaw.confirmationPeriodAnchor`). -/
def confirmationsComply (holiday : Holidays) (since stop : Day)
    (reportsWithDescription : List Day) : Bool :=
  onePerPeriod holiday since 30 (fullPeriods holiday since stop 30) reportsWithDescription

#guard confirmationOwed convicted false 8 && !confirmationOwed convicted false 7
#guard !confirmationOwed convicted true 100
#guard confirmationAuthority ruralTravis == .sheriff "Travis"
#guard confirmationsComply noHolidays (date 2026 6 1) (date 2026 8 1) [date 2026 6 20, date 2026 7 30]
#guard !confirmationsComply noHolidays (date 2026 6 1) (date 2026 8 1) [date 2026 6 20]
#guard !confirmationsComply noHolidays (date 2026 6 4) (date 2026 8 4) [date 2026 7 6]

/-! ## Art. 62.055(j): the office reports for some committed persons -/

inductive PrimaryStanding where
  | current
  | proposed
  | neither
  deriving DecidableEq, Repr

/-- (j): the Texas Civil Commitment Office reports the change "to each local law
enforcement authority serving as the current or proposed primary registration
authority". -/
def officeReportsTo (r : Registrant) (c : Commitment) (s : PrimaryStanding) : Bool :=
  required r && describedByJ c && s != .neither

def committedOutside : Commitment :=
  { committed := true, requiredOutsideCenterBy := some .commitmentOffice }

#guard officeReportsTo convicted committedOutside .proposed
#guard !officeReportsTo convicted committedOutside .neither
#guard !officeReportsTo convicted {} .current

/-! ## Art. 62.102(a): failure to comply

"A person commits an offense if the person is required to register and fails to
comply with any requirement of this chapter." -/

/-- The mental state goes to the duty to register, not to the failure
(`CaseLaw.culpableMentalState_ruling`); a rebuff by the authorities can make the
failure involuntary (`CaseLaw.rebuffedAttempt_ruling`).
`madeInvoluntaryByRebuff` is the finding that it did. -/
def offense (r : Registrant) (dutyAwareness : Option Culpability) (failedRequirement
    madeInvoluntaryByRebuff : Bool) : Bool :=
  required r && dutyAwareness.any (·.proves .reckless) && failedRequirement
    && !madeInvoluntaryByRebuff

#guard offense convicted (some .knowing) true false && offense convicted (some .reckless) true false
#guard !offense convicted (some .criminalNegligence) true false
#guard !offense convicted (some .knowing) true true && !offense {} (some .knowing) true false

/-! ## Citations -/

def cites : List (Code × String) :=
  [(.CR, "62.001"), (.CR, "62.002"), (.CR, "62.0045"), (.CR, "62.051"), (.CR, "62.053"),
   (.CR, "62.054"), (.CR, "62.055"), (.CR, "62.101"), (.CR, "62.102"), (.CR, "62.152"),
   (.GV, "311.002"),
   (.GV, "311.014"), (.PE, "6.01"), (.PE, "6.02")]

#guard citesExist cites

/-! ## What the text guarantees -/

/-- A policy date can only lengthen the time: the person always has at least
seven days from arrival. -/
theorem seven_days_at_least (holiday : Holidays) (arrival : Day) (policy : Option Day) :
    arrival.plus 7 ≤ registerBy holiday arrival policy := by
  have h : arrival.plus 7 ≤ dueAfter holiday arrival 7 := Day.le_rollPast _ _ _
  unfold registerBy orPolicy
  cases policy with
  | none => exact h
  | some p => exact Nat.le_trans h (Day.le_later _ _)

/-- **(a) and (f) give two answers.** Released Monday 1 June, arriving where the
person will live on Thursday 4 June, verifying Wednesday 10 June: within (a)'s
seven days from arrival, outside (f)'s seven days from release. -/
theorem verification_two_answers :
    verifiedByRegisterDate noHolidays (date 2026 6 4) none (date 2026 6 10) = true ∧
    verifiedInTime noHolidays (.released (date 2026 6 1)) (date 2026 6 4) none
      (date 2026 6 10) = false := by
  decide

/-- A centralized authority takes the report whether or not the place is in a
municipality. -/
theorem centralized_regardless (county : String) (m : Option String) :
    authorityFor { county := county, municipality := m, centralized := true }
      = .centralized county := by
  rfl

/-- **A report made after the seventh day before the move never complies**, even
if the person did not know of the move until then: the text gives no other date
(`CaseLaw.intentFormedLate`). -/
theorem late_intent_cannot_comply (supervised : Bool) (anticipated : Day) (x : IntentReport)
    (h : noticeBy anticipated < x.day) : intentReportComplies supervised anticipated x = false := by
  have h' : ¬ x.day ≤ noticeBy anticipated := Nat.not_le.mpr h
  simp [intentReportComplies, h']

/-- A person described by (j) owes neither report under (a). -/
theorem j_excluded_from_a (r : Registrant) (c : Commitment) (h : describedByJ c = true) :
    aApplies r c = false := by
  simp [aApplies, h]

/-- **(h) and (j) never both apply to one release**: (h) names a supervising
officer, (j) needs there to be no supervision. -/
theorem h_and_j_disjoint (holiday : Holidays) (r : Registrant) (d : Departure) (p : PrisonRelease)
    (same : d.supervised = (p.onParole || p.otherSupervision)) (hj : jApplies r p = true) :
    officerReportBy holiday r d = none := by
  have : d.supervised = false := by
    simp only [jApplies, Bool.and_eq_true, Bool.not_eq_true'] at hj
    rw [same, hj.1.1.2, hj.1.2]; rfl
  simp [officerReportBy, this]

/-- **(h) has no one for an unsupervised person to report to**, including one who
merely leaves a previous residence, which (j) does not reach. -/
theorem unsupervised_no_h_report (holiday : Holidays) (r : Registrant) (d : Departure)
    (h : d.supervised = false) : officerReportBy holiday r d = none := by
  simp [officerReportBy, h]

/-- (e): moving early or on the day to the address given triggers nothing. -/
theorem plan_kept (reported : Bool) (anticipated m : Day) (h : m ≤ anticipated) :
    planFailed reported anticipated (some m) true = false := by
  simp [planFailed, h]

/-- § 25.02 bars school notice whatever the victim's age (art. 62.054(b)). -/
theorem no_notice_for_2502 (x : NoticeFacts) (h : x.basis = .prohibitedSexualConduct) :
    schoolsNotified x = false := by
  simp [schoolsNotified, h]

/-- The social security, license and telephone numbers and anything identifying
the victim stay out, whatever the authority determines. -/
theorem excepted_never_included (b : Bool) (i : NoticeInfo) (h : i ≠ .other) :
    includedInSchoolNotice b i = false := by
  cases i <;> simp_all [includedInSchoolNotice]

/-- **Art. 62.101 expiry does not reach a nonresident worker or student**
(art. 62.152(c)). -/
theorem nonresident_not_expired (r : Registrant) (n : NonresidentTie) (b : Bool)
    (h : r.nonresident = some n) (hn : n.hasTexasResidenceForIt = false) :
    hasReportable { r with dutyExpired := b } = hasReportable r := by
  simp [hasReportable, dutyOver, h, hn]

/-- **Once in each period is not once every 30 days**: reports on 2 June and
30 July meet two successive periods, 58 days apart. -/
theorem periods_allow_a_long_gap :
    confirmationsComply noHolidays (date 2026 6 1) (date 2026 8 1)
        [date 2026 6 2, date 2026 7 30] = true ∧
      daysBetween (date 2026 6 2) (date 2026 7 30) = 58 := by
  decide

/-! ## Questions the text leaves to courts -/

namespace CaseLaw

/-- `verification_two_answers`. -/
def verificationDeadline : OpenQuestion where
  sections := [(.CR, "62.051"), (.CR, "62.053")]
  question := "Art. 62.051(a) gives until the later of seven days after arrival or the first \
    day policy allows to verify; (f) says not later than the seventh day after release. Must a \
    person verifying after release meet (f) even where (a)'s date is later?"
  assumed := "Yes: both bind (`verifiedInTime`)."

theorem verificationDeadline_settled : Settled verificationDeadline := sorry

def periodEndsOnWeekend : OpenQuestion where
  sections := [(.CR, "62.051"), (.CR, "62.055"), (.GV, "311.014")]
  question := "Does Gov't Code § 311.014(b) carry a registration or change-of-address deadline, \
    or art. 62.051(h)'s seven days to move, that ends on a weekend or holiday to the next \
    business day, and does it move the seventh day before an intended move?"
  assumed := "Periods counted forward are carried (`dueAfter`); the day before a move is not \
    moved (`noticeBy`)."

theorem periodEndsOnWeekend_settled : Settled periodEndsOnWeekend := sorry

/-- `periods_allow_a_long_gap`. -/
def successivePeriods : OpenQuestion where
  sections := [(.CR, "62.051"), (.CR, "62.055")]
  question := "Do 'not less than once in each 30-day period' and 'not less than weekly' ask for \
    one report in each successive period, or that no more than 30 (or 7) days pass between \
    reports?"
  assumed := "One report in each successive period, none counting for two (`onePerPeriod`)."

theorem successivePeriods_settled : Settled successivePeriods := sorry

def periodEndingOnMoveDay : OpenQuestion where
  sections := [(.CR, "62.051"), (.CR, "62.055")]
  question := "A person moves to an intended residence on the last day of a week or 30-day period \
    in which no report was made. Was a report owed for that period?"
  assumed := "No: a period is asked about only once its last day has passed (`fullPeriods`)."

theorem periodEndingOnMoveDay_settled : Settled periodEndingOnMoveDay := sorry

/-- `confirmationsComply`, `officerWeekly`, `jPeriodicReports`. -/
def confirmationPeriodAnchor : OpenQuestion where
  sections := [(.CR, "62.051"), (.CR, "62.055")]
  question := "From what day do the 30-day periods of arts. 62.055(i) and 62.051(j)(2), and the \
    weeks of art. 62.051(h)(2), run?"
  assumed := "Under 62.055(i) from the day the person began to reside at the location; under \
    (j)(2) from the day of the (j)(1) report; the weeks from the day of the (h)(1) report."

theorem confirmationPeriodAnchor_settled : Settled confirmationPeriodAnchor := sorry

/-- `explanationReportsComply`. -/
def explanationBeforeFailure : OpenQuestion where
  sections := [(.CR, "62.055")]
  question := "Art. 62.055(e)(1) sets a last day for the first explanation and no first day. Can a \
    report made before the person failed to move as reported serve as it?"
  assumed := "No: it must be made on or after the day the plan failed (`planFailedOn`)."

theorem explanationBeforeFailure_settled : Settled explanationBeforeFailure := sorry

def explanationReportsEnd : OpenQuestion where
  sections := [(.CR, "62.055")]
  question := "Art. 62.055(e)(1) asks for weekly reports after the anticipated move date and \
    names no end. Do they stop once the person has moved to an intended residence?"
  assumed := "Yes, as (e)(2) does (`explanationReportsComply`)."

theorem explanationReportsEnd_settled : Settled explanationReportsEnd := sorry

/-- `late_intent_cannot_comply`. -/
def intentFormedLate : OpenQuestion where
  sections := [(.CR, "62.055")]
  question := "A person who comes to intend a move fewer than seven days before it cannot \
    report by the seventh day before. Does art. 62.055(a) still require that date?"
  assumed := "The text gives no other date: a report after it does not comply \
    (`intentReportComplies`)."

theorem intentFormedLate_settled : Settled intentFormedLate := sorry

def campusNeedsStateRequirement : OpenQuestion where
  sections := [(.CR, "62.051"), (.CR, "62.053")]
  question := "Does the duty to register with another state's campus security authority \
    (art. 62.051(i), second sentence) apply only where that state has a registration \
    requirement for sex offenders?"
  assumed := "Yes (`registerWithOtherCampus`)."

theorem campusNeedsStateRequirement_settled : Settled campusNeedsStateRequirement := sorry

def centralizedReachesLackOfAddress : OpenQuestion where
  sections := [(.CR, "62.0045"), (.CR, "62.055")]
  question := "Does a county's centralized registration authority take the 30-day confirmation \
    of art. 62.055(i), which names the municipality's or county's authority?"
  assumed := "Yes (`confirmationAuthority`)."

theorem centralizedReachesLackOfAddress_settled : Settled centralizedReachesLackOfAddress := sorry

/-- `offensesForMove`. Young v. State, 341 S.W.3d 417, 426–27 (Tex. Crim. App.
2011) (opinion 2545997, on disk only under `packets-wide`) so holds; it is not
recorded as a `Ruling` until that opinion is among the candidates. -/
def oneOffensePerMove : OpenQuestion where
  sections := [(.CR, "62.055"), (.CR, "62.102")]
  question := "Is failing to report before a move and failing to report after it one offense \
    or two?"
  assumed := "One offense for each change of address (`offensesForMove`)."

def oneOffensePerMove_ruling : Ruling oneOffensePerMove where
  citation := "Young v. State, 341 S.W.3d 417, 427-28 (Tex. Crim. App. 2011)"
  opinion := 2545997
  court := .highest
  words := "Reporting a change of address \"not later than the seventh day before the intended \
    change\" and \"not later than the ... seventh day after changing the address\" are \
    therefore alternative manners and means of committing a single offense."
  holding := "Failing to report before a move and failing to report after it are two ways of committing \
    one offense for each change of address (Young, 341 S.W.3d at 426-28)."
  changed := false
  currency := "Art. 62.055 was amended in 2009 and 2021, and art. 62.102 in 2013 and 2025. The duty to \
    report both before and after a move remains."

def culpableMentalState : OpenQuestion where
  sections := [(.CR, "62.102"), (.PE, "6.02")]
  question := "Art. 62.102(a) names no culpable mental state. Which applies, and to the duty to \
    register or to the failure to comply?"
  assumed := "Knowledge or recklessness, as to the duty to register only (`offense`)."

def culpableMentalState_ruling : Ruling culpableMentalState where
  citation := "Robinson v. State, 466 S.W.3d 166, 172 (Tex. Crim. App. 2015)"
  opinion := 9812472
  court := .highest
  words := "culpable mental states of knowledge and recklessness apply only to the \
    duty-to-register element"
  holding := "Knowledge or recklessness as to the duty to register; no separate mental state \
    for the failure to comply, and intent does not apply."
  changed := false
  currency := "Art. 62.102(a) and Penal Code § 6.02(c) read as they did; the 2025 amendment \
    of art. 62.102 (H.B. 2407) reached only (c) and (d). The opinion calls the article 62.012 \
    in places. Febus \
    v. State, 542 S.W.3d 568 (Tex. Crim. App. 2018), declined to overrule it."

def rebuffedAttempt : OpenQuestion where
  sections := [(.CR, "62.055"), (.CR, "62.102"), (.PE, "6.01")]
  question := "The report before a move has no date set by the authority's policy. Is a person \
    whose attempts to report are rebuffed by the authorities still guilty of failing to comply?"
  assumed := "Not where the rebuff makes the failure involuntary (`offense`)."

def rebuffedAttempt_ruling : Ruling rebuffedAttempt where
  citation := "Febus v. State, 542 S.W.3d 568, 573 (Tex. Crim. App. 2018)"
  opinion := 6108209
  court := .highest
  words := "when authorities rebuff attempts to register, the sex offender may not be \
    criminally liable on the basis that his failure to register was involuntary"
  holding := "A rebuffed offender may not be criminally liable, the failure being \
    involuntary under Penal Code § 6.01(a). The court adopted this from Presiding Judge \
    Keller's concurrence in Robinson as part of its own holding; the facts in Febus \
    were about a wrong address, not a rebuff."
  changed := false
  currency := "Art. 62.055(a) was amended effective September 1, 2021 (S.B. 906) to except \
    persons described by new Subsection (j); the words on the report before a move are \
    otherwise the same."

end CaseLaw

end TxLaw.Rules.CR.SexOffenderRegistration
