import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Uniform Policies and Procedures for boards and commissions

The *Uniform Policies and Procedures for Associated Appointment Processes and
Oversight of County Boards and Commissions* (Order of 4-27-2021, Secs 1–25),
which govern every county board or commission whose members Commissioners
Court or one of its members appoints. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – a body for the policy's scope test, an appointee, an
   application, a board's appointment slate.
2. **The text, clause by clause** – scope and precedence (Sec 1), the Boards
   and Commissions Office (HCBCO, Sec 2), what a county body is and its scope
   (Secs 3–4), eligibility (Sec 5), the recruitment and application clocks
   (Secs 6–7), selection and who appoints (Sec 8), terms, holdover,
   reappointment and mid-term vacancies (Secs 9–11), new-member forms and
   training (Sec 12), recognition (Sec 13), attendance (Sec 14), liaisons
   (Sec 15), rules of order, ethics, open government (Secs 16–17), bylaws
   approval (Sec 18), candidacy (Sec 19), conflicts (Sec 20), removal (Sec 21),
   reports and communications (Secs 22–23), dissolution and sunset (Sec 24),
   amendment (Sec 25).
3. **Statements and proofs**.

Periods are in days (Secs 6, 8.7, 12.6, 24.3), hours (Sec 14.1) or months
(Secs 7.2, 14.2) as each clause states them; dates are day numbers.

Findings stated as theorems rather than settled silently:
* Sec 8.5 splits appointments between "each member of the Court" (five: the
  County Judge and four Commissioners) and majority vote. A board with exactly
  five Court positions has none filled by majority vote, and a board with four
  has none filled individually (`five_positions_all_individual`,
  `four_positions_all_by_vote`).
* Sec 6.1 opens applications 30 days before a term expires and closes them at
  most 30 days later — that is, on the expiration day itself — while Sec 6.3
  notifies the incumbent 60 days before, 30 days before the window opens
  (`window_closes_at_expiration`, `notice_precedes_window`).
* Sec 7.2 keeps an application current for twelve months; Sec 11.1 lets the
  Office use "the pool of applicants, for the current year". A ten-month-old
  application filed in the previous calendar year is current under one and
  outside the other (`current_vs_calendar_year`).
* Sec 14.2's 75% attendance test counts "within a 12-month period, beginning
  with the date of the most current active appointment"; read literally only
  the first twelve months of an appointment count (`late_absences_not_counted`).
  A member at exactly 75% does not forfeit (`exactly_75_ok`).
* Sec 24.3 requires the HCBCO to warn 60 days before a sunset; a body created
  with a sunset date fewer than 60 days away cannot get that warning
  (`short_sunset_no_warning`).
* Sec 2.1 places the HCBCO in the Budget Management Office; the note to Sec 2
  says it was moved to the Office of County Administration by order of
  8-10-2021. The text was not amended (`office_location_readings`).
* Sec 9.3 lets a member serve past an expired term until replaced; Sec 10.1's
  eight-consecutive-year guide does not say whether holdover time counts
  (`holdover_counts` is a named choice; `holdover_may_cross_eight_years`).
* Sec 9.2 says members serve at the pleasure of the Court "for most boards";
  Sec 21.1 says all Court-appointed members do, unless removal is statutorily
  prescribed. The policy's own precedence clause (Sec 1.4) yields to state
  law in either case (`pleasure_scope`).
* Sec 12.6 requires Open Meetings and Public Information Act training within
  90 days, matching Gov't Code §§ 551.005 and 552.012 (`training_matches_statute`).

Not modelled: the content of recruitment media (Sec 6.2), the application form
contents beyond a checklist (Sec 7.1), the interview logistics (Sec 8.3) beyond
the forfeiture permission, and the content of the code of ethics (Sec 16.2),
which the text adopts from "applicable law and the Court". This is a reading
aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsUniformPolicy

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- How a body or committee came to be and who appoints to it, for the Sec 1.3
scope test. -/
structure BodyFacts where
  /-- A county board or commission (Sec 1.3). -/
  countyBody : Bool
  /-- Members appointed by Commissioners Court or an individual member of the Court. -/
  courtAppointed : Bool
  /-- An internal committee (excluded by Sec 1.3). -/
  internalCommittee : Bool := false
  /-- A body within a County department (excluded by Sec 1.3). -/
  withinDepartment : Bool := false
  deriving DecidableEq, Repr

/-- Where a requirement on a body comes from, for the Sec 1.4 precedence rule. -/
inductive Source where
  | thisPolicy
  | federalLaw
  | stateLaw
  | courtOrder
  | houstonOrdinance
  /-- The body's own bylaws (not listed in Sec 1.4). -/
  | bylaws
  deriving DecidableEq, Repr

/-- An applicant or appointee, for Sec 5.1. -/
structure Applicant where
  /-- In arrearage in County taxes. -/
  taxArrears : Bool
  /-- "a credible record of attendance and performance with respect to any
  previous board experience" (vacuously true with no experience). -/
  credibleRecord : Bool
  /-- Meets any special qualifications of the creating authority. -/
  specialQuals : Bool
  deriving DecidableEq, Repr

/-- An application, with day numbers. -/
structure Application where
  receivedDay : Nat
  /-- The advertised deadline (Sec 5.2, Sec 6.1). -/
  deadlineDay : Nat
  deriving DecidableEq, Repr

/-- The five members of Commissioners Court (County Judge, Commissioners of
Precincts 1–4), the "each member of the Court" of Sec 8.5. -/
def courtMembers : Nat := 5

/-! ## 2. The text, clause by clause -/

/-! ### Sec 1: purpose and scope -/

/-- Sec 1.3: the policy applies to county boards and commissions and their
Court-appointed members, but "does not apply to internal committees or to
appointments made by Commissioners Court to bodies within County departments".
(Sec 1.1 and 1.2 are its statement of purpose.) -/
def policyApplies (b : BodyFacts) : Bool :=
  b.countyBody && b.courtAppointed && !b.internalCommittee && !b.withinDepartment

/-- Sec 1.4: a provision of the policy does not apply where federal or state
law, an Order of the Court, or a City of Houston ordinance sets a conflicting
requirement. Bylaws are not in the list. -/
def overridesPolicy : Source → Bool
  | .federalLaw | .stateLaw | .courtOrder | .houstonOrdinance => true
  | .thisPolicy | .bylaws => false

/-- Sec 1.4: which requirement governs a conflict between the policy and
`other`. -/
def governs (other : Source) : Source :=
  if overridesPolicy other then other else .thisPolicy

/-- Sec 1.5: all appointments are administered through the HCBCO "upon the
Office becoming fully operational". -/
def administeredByHCBCO (officeOperational : Bool) : Bool := officeOperational

/-- Sec 1 footnote: "board" and "commission" are interchangeable. -/
def boardMeansCommission : Bool := true

/-! ### Sec 2: the Boards and Commissions Office -/

/-- Where the HCBCO resides. -/
inductive OfficeHome where
  /-- Sec 2.1: "within the Harris County Budget Management Office". -/
  | budgetManagement
  /-- Note to Sec 2: moved by order of 8-10-2021. -/
  | countyAdministration
  deriving DecidableEq, Repr

/-- Sec 2.1 as printed. -/
def homeSec21 : OfficeHome := .budgetManagement

/-- The note to Sec 2. -/
def homeNote : OfficeHome := .countyAdministration

/-- Sec 2.1: the HCBCO "answer[s] directly to Commissioners Court". -/
def hcbcoAnswersToCourt : Bool := true

/-- The HCBCO's duties named in Secs 2.1–2.3 (the list is "not limited to"). -/
inductive HcbcoDuty where
  | manageAppointments | subjectMatterExpert | promoteVolunteering
  /-- Sec 2.2: a recorded training module for new members. -/
  | newMemberTraining
  /-- Sec 2.2: an annual continuing-education module for all members. -/
  | annualTraining
  /-- Sec 2.3: a public website, also used to recruit applicants. -/
  | website
  deriving DecidableEq, Repr

/-- Sec 2: the duties the text names. -/
def hcbcoDuties : List HcbcoDuty :=
  [.manageAppointments, .subjectMatterExpert, .promoteVolunteering,
   .newMemberTraining, .annualTraining, .website]

/-- Sec 2.2: training modules are owed per member: one on joining, then one a
year. Modules owed to a member after `years` full years of service. -/
def modulesOwed (years : Nat) : Nat := 1 + years

/-! ### Secs 3–4: what county bodies are, and their scope -/

/-- Sec 3.1: county bodies are "made up of residents appointed by elected
officials of the county, city, and state". -/
def isCountyBodyMember (resident appointedByElected : Bool) : Bool :=
  resident && appointedByElected

/-- Sec 3.1: bodies "may advise" Commissioners Court: a permission. -/
def mayAdviseCourt : Bool := true

/-- Sec 4.1: a body's scope is that of the law, resolution or order creating
it; failing that, its title and the Court's directive. -/
def scopeOf (fromCreatingInstrument : Option String) (fromTitleAndDirective : String) : String :=
  fromCreatingInstrument.getD fromTitleAndDirective

/-! ### Sec 5: eligibility and deadlines -/

/-- Sec 5.1: "Unless statutory authority provides otherwise", an appointee must
not be in tax arrears, must have a credible record, and must meet the special
qualifications of the creating authority. -/
def eligible (a : Applicant) (statuteOverrides : Bool := false) : Bool :=
  statuteOverrides || (!a.taxArrears && a.credibleRecord && a.specialQuals)

/-- Sec 5.2: an application counts for the current appointment period only if
received "on or before any advertised deadline". -/
def timely (a : Application) : Bool := a.receivedDay ≤ a.deadlineDay

/-- Sec 5.2: a late application is kept on file and may be considered for
future vacancies. -/
def keptOnFile (_a : Application) : Bool := true

/-! ### Sec 6: recruitment -/

/-- Sec 6.1: the application period opens thirty days before the term expires.
Day numbers. -/
def windowOpens (expirationDay : Nat) : Nat := expirationDay - 30

/-- Sec 6.1: applications are "accepted for no more than thirty (30) days
thereafter", i.e. at most 30 days after the window opens. -/
def windowCloses (expirationDay : Nat) : Nat := windowOpens expirationDay + 30

/-- Sec 6.1: is an application on `day` within the period? -/
def inWindow (expirationDay day : Nat) : Bool :=
  windowOpens expirationDay ≤ day && day ≤ windowCloses expirationDay

/-- Sec 6.3: the Director notifies the Court and the incumbent sixty days
before the term expires. -/
def incumbentNoticeDay (expirationDay : Nat) : Nat := expirationDay - 60

/-- Sec 6.3: an incumbent seeking another term "must re-apply in the same manner
as all other applicants": no automatic renewal. -/
def incumbentMustReapply : Bool := true

/-! ### Sec 7: applications -/

/-- Sec 7.1: what the application form must at least ask. -/
structure FormContents where
  background : Bool
  occupations : Bool
  subjectKnowledge : Bool
  deriving DecidableEq, Repr

/-- Sec 7.1: the form's minimum content. -/
def formAdequate (f : FormContents) : Bool :=
  f.background && f.occupations && f.subjectKnowledge

/-- Sec 7.2: an application is current for twelve months from submission.
Months counted as whole months elapsed. -/
def currentApplication (monthsSinceSubmission : Nat) : Bool :=
  monthsSinceSubmission < 12

/-- Sec 7.2: an applicant names one preferred board and at most one second
choice. -/
def choicesOk (choices : Nat) : Bool := 1 ≤ choices && choices ≤ 2

/-! ### Sec 8: selection and appointment -/

/-- Sec 8.2: the Director gives Court members an attendance report for "the
previous twelve (12) month period". -/
def attendanceReportMonths : Nat := 12

/-- Sec 8.3: a new applicant who misses a scheduled interview "may forfeit" the
current selection period: a permission, not an automatic bar. -/
def mayForfeitForMissedInterview (newApplicant missed : Bool) : Bool :=
  newApplicant && missed

/-- Sec 8.3: consideration for an alternate board needs the applicant's consent. -/
def mayConsiderAlternate (consent : Bool) : Bool := consent

/-- How the Court's positions on a board are filled (Sec 8.5). -/
structure Split where
  /-- Positions each filled by one member of the Court. -/
  individual : Nat
  /-- Positions filled by majority vote of the Court. -/
  byVote : Nat
  deriving DecidableEq, Repr

/-- Sec 8.5: fewer than five Court positions are filled by majority vote; with
five or more, each member of the Court appoints one and the rest ("above 5")
are filled by majority vote. Sec 8.6 and 8.7 except statutory
commissioner-designated seats and local boards. -/
def split (positions : Nat) : Split :=
  if positions < 5 then ⟨0, positions⟩ else ⟨courtMembers, positions - courtMembers⟩

/-- Sec 8.6–8.7: does the Sec 8.5 split apply? Not where statute designates a
particular Commissioner, and not where the Court excepts a board for its
geographic location or limited scope. -/
def splitApplies (statuteDesignates localException : Bool) : Bool :=
  !statuteDesignates && !localException

/-- Sec 8.7: the examples the text gives. A board "primarily located in a given
precinct" whose business "significantly impacts the County as a whole" is not
an exception. -/
def localExceptionAllowed (localOrLimited countywideImpact : Bool) : Bool :=
  localOrLimited && !countywideImpact

/-- Sec 8.7 (closing paragraphs): applicants are told of the decision within
seven days after the appointment. Day numbers. -/
def notifyByDay (appointmentDay : Nat) : Nat := appointmentDay + 7

/-- Sec 8.7: what the appointment letter or order must state. -/
structure AppointmentLetter where
  boardName : Bool
  term : Bool
  liaisonContact : Bool
  deriving DecidableEq, Repr

/-- Sec 8.7: the letter's required content (orientation material is optional). -/
def letterComplete (l : AppointmentLetter) : Bool :=
  l.boardName && l.term && l.liaisonContact

/-- Sec 8.7: unsuccessful applicants are also notified. -/
def notifyUnselected : Bool := true

/-! ### Secs 9–11: terms, reappointment, mid-term vacancies -/

/-- Sec 9.1: a term is set by law, ordinance, adopted bylaws or Court order; the
policy itself sets none. -/
def termFromPolicy : Option Nat := none

/-- Sec 9.2: staggering so that "approximately one-half of the membership has
previous experience at any given time". With `n` members and two-year staggered
terms, at most `n - n/2` seats turn over at once. -/
def experiencedAfterTurnover (members : Nat) : Nat := members / 2

/-- Sec 9.3: after the term ends the appointee either leaves or holds over
until reappointed or replaced. Is the appointee still serving on `day`? -/
def serving (termEnd day : Nat) (replacedOrReappointed : Bool) (holdsOver : Bool) : Bool :=
  day ≤ termEnd || (holdsOver && !replacedOrReappointed)

/-- Sec 10.1: the Court "shall generally seek new appointees" after eight
consecutive years; Sec 10.2 keeps its discretion. The guide, in years. -/
def seekReplacementAfterYears : Nat := 8

/-- Sec 10.1: does the guide point to replacement? -/
def guideSaysReplace (consecutiveYears : Nat) : Bool :=
  consecutiveYears ≥ seekReplacementAfterYears

/-- Sec 10.2: the Court may reappoint regardless of time served. -/
def mayReappoint (_consecutiveYears : Nat) : Bool := true

/-- Sec 11.1: a mid-term appointee serves only the remainder of the unexpired
term. Years left for a mid-term appointee joining `served` years into a term
of `term` years. -/
def midTermRemainder (term served : Nat) : Nat := term - served

/-- Sec 11.1: the Office may draw on "the pool of applicants, for the current
year". Read as the calendar year of the application. -/
def inCurrentYearPool (applicationYear thisYear : Nat) : Bool :=
  applicationYear == thisYear

/-! ### Sec 12: new members -/

/-- Sec 12.5: the forms every appointee completes "immediately upon being
appointed". -/
inductive Form where
  /-- "if required by board". -/
  | oath
  | ethicsAcknowledgement
  | publicAccessOption
  | conflictsDisclosure
  deriving DecidableEq, Repr

/-- Sec 12.5: forms required for a board, given whether it requires an oath. -/
def requiredForms (oathRequired : Bool) : List Form :=
  (if oathRequired then [.oath] else []) ++
    [.ethicsAcknowledgement, .publicAccessOption, .conflictsDisclosure]

/-- Sec 12.3: new and reappointed members take the oath (when required) and
complete the forms "prior to attending the first meeting". -/
def mayAttendFirstMeeting (oathRequired : Bool) (done : List Form) : Bool :=
  (requiredForms oathRequired).all (done.contains ·)

/-- Sec 12.4: the record is kept with the board and open to the Court's
inspection through the HCBCO "at any given time". -/
def recordsOpenToCourt : Bool := true

/-- Sec 12.6: appointees to bodies subject to the Open Meetings Act complete
OMA and PIA training within 90 days of assuming office. Day numbers. -/
def trainingDeadline (assumedDay : Nat) : Nat := assumedDay + 90

/-- Sec 12.6: is the training requirement met? -/
def trainingOk (subjectToOMA : Bool) (assumedDay : Option Nat → Nat := fun _ => 0)
    (start : Nat) (completedDay : Option Nat) : Bool :=
  let _ := assumedDay
  !subjectToOMA || match completedDay with
    | some d => d ≤ trainingDeadline start
    | none => false

/-- Sec 12.2: members "respect and uphold County policies" and conduct
themselves with "civility, respect, and decorum". A conduct predicate. -/
def conductOk (upholdsPolicy civil : Bool) : Bool := upholdsPolicy && civil

/-! ### Sec 13: recognition -/

/-- Sec 13.1: an appointee who served honorably "may be recognized" at a
designated Court meeting (a permission). -/
def mayRecognize (servedHonorably completed : Bool) : Bool := servedHonorably && completed

/-! ### Sec 14: attendance -/

/-- Sec 14.1: a member unable to attend notifies the chair or liaison at least
48 hours before the meeting. Hours. -/
def absenceNoticeOk (hoursBefore : Nat) : Bool := hoursBefore ≥ 48

/-- Sec 14.2: attendance "of less than 75% of regularly scheduled meetings"
within the counting period. -/
def belowThreshold (attended scheduled : Nat) : Bool :=
  100 * attended < 75 * scheduled

/-- Sec 14.2: the counting period is "a 12-month period, beginning with the date
of the most current active appointment". Read literally: months 0–11 after the
appointment. A meeting `m` months after appointment counts if `m < 12`. -/
def counted (monthsAfterAppointment : Nat) : Bool := monthsAfterAppointment < 12

/-- Sec 14.2: a member below the threshold "may forfeit" the appointment; the
Director notifies the Court, and the Court decides whether to fill the seat. -/
def mayForfeit (attended scheduled : Nat) : Bool := belowThreshold attended scheduled

/-- Sec 14.3: every body keeps current attendance records for all regularly
scheduled meetings, open on request to any Court member or the HCBCO. -/
def attendanceRecordsRequired : Bool := true

/-! ### Secs 15–18: liaison, rules of order, ethics, open government, bylaws -/

/-- Sec 15.1: a staff liaison "will not be allowed to vote or preside". -/
def liaisonMay (act : String) : Bool :=
  act != "vote" && act != "preside"

/-- Sec 16.1: the body's parliamentary rules: its own if formally adopted,
otherwise the current edition of Robert's Rules of Order. -/
def rulesOfOrder (adopted : Option String) : String :=
  adopted.getD "Robert's Rules of Order (current edition)"

/-- Sec 16.2: appointees agree to abide by the applicable code of ethics. The
code itself is "as required by applicable law and the Court" (a parameter). -/
def ethicsAgreed (agreed : Bool) : Bool := agreed

/-- Sec 17.1: meetings comply with the Open Meetings Act "as the Act applies".
Sec 17.2: members agree on appointment to comply with the Public Information
Act. Sec 17.3: bodies update the Court and answer its requests. -/
structure OpenGov where
  omaCompliant : Bool
  piaAgreed : Bool
  answersCourtRequests : Bool
  deriving DecidableEq, Repr

/-- Secs 17.1–17.3 together. -/
def openGovOk (o : OpenGov) : Bool :=
  o.omaCompliant && o.piaAgreed && o.answersCourtRequests

/-- Sec 18.1: bylaws and changes to them need Commissioners Court approval. -/
def bylawsEffective (courtApproved : Bool) : Bool := courtApproved

/-! ### Secs 19–21: candidacy, conflicts, removal -/

/-- Sec 19.1: a member who becomes a candidate for public office notifies the
Court "immediately" through the HCBCO; if holding both offices would be dual
office holding (as the County Attorney determines), the member is "deemed to
have resigned". -/
def deemedResigned (candidate dualOfficeHolding : Bool) : Bool :=
  candidate && dualOfficeHolding

/-- Sec 19.1: notification is owed on candidacy whatever the dual-office answer. -/
def mustNotify (candidate : Bool) : Bool := candidate

/-- Sec 20.1: a member with a possible conflict discloses it and refrains from
discussion and voting. May the member vote? -/
def mayVote (possibleConflict : Bool) : Bool := !possibleConflict

/-- Sec 20.1: must the member disclose? -/
def mustDisclose (possibleConflict : Bool) : Bool := possibleConflict

/-- Sec 21.1: Court-appointed members serve at the Court's pleasure and "may be
removed at any time, unless removal procedures are otherwise statutorily
prescribed". -/
def removableAtWill (statutoryProcedure : Bool) : Bool := !statutoryProcedure

/-! ### Secs 22–23: reports and communications -/

/-- Sec 22.1: the annual report is due "no later than October 1 of each year".
Day of year (1 January = 1; October 1 = 274 in a common year). -/
def annualReportDueDayOfYear : Nat := 274

/-- Sec 22.1: is a report filed on day-of-year `d` timely? -/
def annualReportTimely (d : Nat) : Bool := d ≤ annualReportDueDayOfYear

/-- Sec 22.1: a special report "may" be filed at will and "shall" be filed when
the Court requests one. -/
def specialReportOwed (courtRequested : Bool) : Bool := courtRequested

/-- Sec 22.2: recommendations for Court action go through the HCBCO onto the
Court agenda. -/
def recommendationRoute : String := "HCBCO, for placement on the Commissioners Court agenda"

/-- Sec 22.3: departments may attach an alternate recommendation. -/
def departmentMayAddAlternate : Bool := true

/-- Sec 23.1: a formal communication to the Court is dated, signed by an
officer, and fairly reflects the position recorded in the minutes. -/
structure Communication where
  dated : Bool
  signedByOfficer : Bool
  matchesMinutes : Bool
  deriving DecidableEq, Repr

/-- Sec 23.1. -/
def communicationOk (c : Communication) : Bool :=
  c.dated && c.signedByOfficer && c.matchesMinutes

/-! ### Secs 24–25: dissolution, sunset, amendment -/

/-- Sec 24.1: the Court may dissolve a body "at any time" if it does not
function consistently with the policy or later rules. -/
def mayDissolve (nonconforming : Bool) : Bool := nonconforming

/-- Sec 24.2: a body with a sunset date dissolves on it unless the Court extends
it before expiration. Is the body alive on `day`? -/
def alive (sunset : Option Nat) (extendedTo : Option Nat) (day : Nat) : Bool :=
  match sunset with
  | none => true
  | some s => day < (extendedTo.getD s)

/-- Sec 24.3: the HCBCO advises the Court sixty days before an automatic
dissolution. -/
def sunsetWarningDay (sunset : Nat) : Nat := sunset - 60

/-- Sec 24.3: can the warning be given, for a body created on `created`? -/
def warningPossible (created sunset : Nat) : Bool := created + 60 ≤ sunset

/-- Sec 25.1: the Court may review and amend the policy "as required". -/
def amendableByCourt : Bool := true

/-! ## 3. Statements and proofs -/

/-- Sec 8.5 with exactly five positions: all five are individual appointments. -/
theorem five_positions_all_individual : split 5 = ⟨5, 0⟩ := rfl

/-- Sec 8.5 with four positions: all by majority vote, none individual. -/
theorem four_positions_all_by_vote : split 4 = ⟨0, 4⟩ := rfl

/-- Sec 8.5 always accounts for every position. -/
theorem split_total (n : Nat) : (split n).individual + (split n).byVote = n := by
  unfold split courtMembers; split <;> simp <;> omega

/-- Sec 6.1: the application window closes on the expiration day itself
(for an expiration at least 30 days out). -/
theorem window_closes_at_expiration (e : Nat) (h : e ≥ 30) : windowCloses e = e := by
  unfold windowCloses windowOpens; omega

/-- Sec 6.3's notice comes 30 days before the Sec 6.1 window opens. -/
theorem notice_precedes_window (e : Nat) (h : e ≥ 60) :
    incumbentNoticeDay e + 30 = windowOpens e := by
  unfold incumbentNoticeDay windowOpens; omega

/-- Sec 7.2 vs Sec 11.1: an application ten months old, filed last calendar
year, is current under Sec 7.2 but outside "the current year" pool. -/
theorem current_vs_calendar_year :
    currentApplication 10 = true ∧ inCurrentYearPool 2025 2026 = false := by decide

/-- Sec 14.2: three of four meetings (75%) is not "less than 75%". -/
theorem exactly_75_ok : mayForfeit 3 4 = false := rfl

/-- Sec 14.2: two of four is. -/
example : mayForfeit 2 4 = true := rfl

/-- Sec 14.2 read literally: an absence 13 months into the appointment is
outside the only counting period. -/
theorem late_absences_not_counted : counted 13 = false := rfl

/-- Sec 24.3: a body created 30 days before its sunset cannot receive the
60-day warning. -/
theorem short_sunset_no_warning : warningPossible 100 130 = false := rfl

/-- Sec 24.2: without extension a sunset body is gone on its sunset day; an
extension keeps it alive. -/
example : alive (some 100) none 100 = false ∧ alive (some 100) (some 200) 150 = true := by
  decide

/-- Sec 2.1 and its note name different homes for the HCBCO. -/
theorem office_location_readings : homeSec21 ≠ homeNote := by decide

/-- Sec 9.3/10.1: whether holdover service counts toward the eight years is not
said. Named choice: it counts (service is service). -/
def holdoverCounts : Bool := true

/-- With holdover, a member on two four-year terms can pass eight years without
any reappointment decision: Sec 9.3 keeps them serving, Sec 10.1 only guides. -/
theorem holdover_may_cross_eight_years :
    serving 2920 3000 false true = true ∧ guideSaysReplace 8 = true := by decide

/-- Sec 1.4: state law beats the policy (so statutory removal procedures win
over Sec 21.1); a body's bylaws do not. -/
theorem pleasure_scope :
    governs .stateLaw = .stateLaw ∧ governs .bylaws = .thisPolicy ∧
    removableAtWill true = false := by decide

/-- Sec 1.3: an internal committee is outside the policy even if the Court
appoints it. -/
example : policyApplies ⟨true, true, true, false⟩ = false := rfl

/-- Sec 5.1: tax arrears bar appointment unless statute says otherwise. -/
example : eligible ⟨true, true, true⟩ = false ∧ eligible ⟨true, true, true⟩ true = true := by
  decide

/-- Sec 12.6: the 90-day training clock is the statutory one (Gov't Code
§ 551.005(b), § 552.012(c): "not later than the 90th day"). -/
theorem training_matches_statute (d : Nat) : trainingDeadline d = d + 90 := rfl

/-- Sec 12.3: a board without an oath does not need one before the first meeting. -/
example : mayAttendFirstMeeting false [.ethicsAcknowledgement, .publicAccessOption,
    .conflictsDisclosure] = true := rfl

/-- Sec 12.3: with an oath required, the same forms are not enough. -/
example : mayAttendFirstMeeting true [.ethicsAcknowledgement, .publicAccessOption,
    .conflictsDisclosure] = false := rfl

/-- Sec 19.1: candidacy alone does not end membership; it must also be dual
office holding. -/
example : deemedResigned true false = false ∧ mustNotify true = true := by decide

/-- Sec 15.1: a liaison may prepare minutes but may not vote. -/
example : liaisonMay "minutes" = true ∧ liaisonMay "vote" = false := by decide

/-- Sec 22.1: October 1 is on time; October 2 is late. -/
example : annualReportTimely 274 = true ∧ annualReportTimely 275 = false := by decide

/-- Sec 14.1: one day's notice of absence is too little. -/
example : absenceNoticeOk 24 = false := rfl

/-! ## Citations -/

/-- The provisions of chapter 3 this block encodes. -/
def countyCites : List (Nat × String) :=
  [(3, "Sec_1_Purpose_And_Scope"), (3, "Sec_2_Boards_And_Commissions_Office"),
   (3, "Sec_3_Board_And_Commission_Duties"), (3, "Sec_4_Scope_Of_Interest"),
   (3, "Sec_5_Appointee_Eligibility"), (3, "Sec_6_Recruitment"),
   (3, "Sec_7_Application_Process"), (3, "Sec_8_Applicant_Selection_Process"),
   (3, "Sec_9_Term_Of_Office"), (3, "Sec_10_Reappointment"),
   (3, "Sec_11_Mid-Term_Appointments"), (3, "Sec_12_New_Members"),
   (3, "Sec_13_Recognition_Of_Former_Members"), (3, "Sec_14_Meeting_Attendance"),
   (3, "Sec_15_Role_Of_Staff_Liaison"), (3, "Sec_16_Rules_Of_Order_And_Code_Of_Ethics"),
   (3, "Sec_17_Open_Meetings_And_Public_Information"), (3, "Sec_18_Establishment_Of_Bylaws"),
   (3, "Sec_19_Public_Office"), (3, "Sec_20_Conflict_Of_Interest"), (3, "Sec_21_Removal"),
   (3, "Sec_22_Reports_And_Recommendations"), (3, "Sec_23_Formal_Communications"),
   (3, "Sec_24_Dissolutioon"), (3, "Sec_25_Review_Of_Policies_And_Procedures")]

#guard countyCitesExist countyCites

/-- State statutes relied on: Open Meetings Act training (§ 551.005), Public
Information Act training (§ 552.012). -/
def cites : List (Code × String) := [(.GV, "551.005"), (.GV, "552.012")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsUniformPolicy
