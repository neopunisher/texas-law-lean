import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Historical Commission bylaws (the commission)

The bylaws of the Harris County Historical Commission (HCHC), Order of
7-29-2021, adopted August 24, 2021, under Local Government Code ch. 318. This
file covers the commission itself: Articles I–IX (general, purpose, funding,
membership, quorum and voting, meetings, officers, Executive Committee,
committee appointment), XII (parliamentary authority and motions), XIII
(amendments), XIV (conflicts of interest) and XV (adoption). The standing
committees of Article X and the marker provisions of Article XI are in
`TxLaw.Harris.Rules.BoardsHistoricalCommittees`.

Written from `data/derived/harris/text.jsonl` in three passes as in
`TxLaw.Rules.Theft`: 1. types; 2. the text clause by clause; 3. statements and
proofs. Periods are in days unless a doc comment says otherwise; speaking
time in minutes.

Findings stated as theorems rather than settled silently:
* Art V § 1 fixes the quorum at 18 "in accordance with" Gov't Code § 551.001
  ("a majority of a governmental body"). 18 is the majority of the 35 seats
  (`quorum_is_majority_of_seats`), but with three or more vacancies it is more
  than a majority of the members in office (`quorum_exceeds_majority_of_filled`).
* Art VII § 3 elects officers "by a majority of the voting members present"
  but runs a run-off when no one has "a majority of the votes cast"; with
  abstentions a candidate can have the second and not the first
  (`present_vs_cast_majority_differ`).
* Art VII § 2 needs the slate 30 days before the vote; Art VII § 5 fills an
  officer vacancy with "one meeting to elect the nominating committee and
  another to elect the officer", so the two meetings must be at least 30 days
  apart (`vacancy_needs_30_days`), though Art VI § 1 lets the Chair call a
  special meeting on any "reasonable" notice.
* Art V § 2 lists the Articles under which the Chair or Executive Committee
  "act independently" as III, IV, VI, VII, VIII, X and XII; it omits Art IX,
  under which the Chair alone appoints, reassigns and removes every committee
  (`independent_list_omits_art_IX`).
* Art IV § 7 refers to "Section 7(b) below"; § 7 has no lettered subsections
  (the excuse paragraph is its third). It also gives the power to excuse to
  two bodies: the Executive Committee defines excusable circumstances, "the
  members" excuse at the start of the meeting (`excuse_needs_both`, a choice).
* Art VII § 4 defines "cause" for removing an officer as "bribery, treason,
  or conviction for high crimes and misdemeanors" — the impeachment formula;
  nothing short of that (e.g. chronic absence) removes an officer, although
  the same absence makes a member inactive (`absent_officer_not_removable`).
* The Executive Committee (Art VIII) has four members, so it can tie
  (`exec_committee_can_tie`).
* Art XV: the citation "(Order of 7-29-2021)" is the date of the HCHC vote;
  the Commissioners Court certificate is left blank and the text says
  "Adopted August 24, 2021" (`order_date_is_hchc_vote`).
* Art VII § 8 posts the agenda "at least 72 hours before the meeting" citing
  Gov't Code § 551.043, which in the corpus now requires three *business*
  days; before a Monday meeting 72 hours is one business day
  (`hours72_short_of_three_business_days`).

Not modelled: the content of THC guidelines and the Procedures Guide, which
the bylaws leave to those documents, and Robert's Rules beyond the points the
bylaws vary. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsHistoricalCommission

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- The kinds of HCHC membership (Art IV §§ 3–5). -/
inductive MemberKind where
  | voting
  | emeritus
  | advisory
  deriving DecidableEq, Repr

/-- A member's standing for the attendance and training rules. -/
structure Member where
  kind : MemberKind
  /-- On the inactive member list (Art IV §§ 7, 10). -/
  inactive : Bool := false
  /-- Holds an office (Art VII). -/
  officer : Bool := false
  /-- Is the HCHC Chair. -/
  chair : Bool := false
  deriving DecidableEq, Repr

/-- The four officers (Art VII §§ 6–9). Art VII § 10 allows more only by
amendment. -/
inductive Office where
  | chair | viceChair | recordingSecretary | correspondingSecretary
  deriving DecidableEq, Repr

/-- The Articles of the bylaws, for cross-references. -/
inductive Article where
  | I | II | III | IV | V | VI | VII | VIII | IX | X | XI | XII | XIII | XIV | XV
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Art I: general -/

/-- Art I: these bylaws are the code of rules for HCHC and supersede "all
previously approved HCHC bylaws and amendments". Which set governs, given the
adoption order of two sets (later adopted wins). -/
def governs (thisAdoptedDay otherAdoptedDay : Nat) : Bool :=
  thisAdoptedDay ≥ otherAdoptedDay

/-! ### Art II: purpose and duties -/

/-- Art II: the things HCHC "shall" do. -/
inductive Duty where
  /-- Review and process THC subject marker, RTHL and HTC applications. -/
  | processThcApplications
  /-- Create and maintain a county marker program (Art X § 6). -/
  | countyMarkerProgram
  /-- Maintain a publicly accessible inventory of markers and monuments. -/
  | markerInventory
  /-- Identify markers needing repair and effect repairs. -/
  | repairMarkers
  /-- Identify underrepresented marker subjects. -/
  | underrepresentedSubjects
  /-- Countywide awareness of historic preservation. -/
  | awareness
  /-- Support Harris County and Texas history and THC programs. -/
  | supportHistory
  /-- Comment on National Historic Preservation Act § 106 inquiries. -/
  | section106
  /-- Findings and advisory opinions on rehabilitation projects. -/
  | advisoryOpinions
  /-- Recommend acquisition or improvement of historic property to HCCC. -/
  | recommendAcquisitions
  /-- Accept documents and artifacts as custodian, on HCCC approval. -/
  | custodian
  /-- Other functions authorized by LGC ch. 318 and 13 TAC Part 2. -/
  | otherCh318
  deriving DecidableEq, Repr

/-- Art II: the full list of duties. -/
def duties : List Duty :=
  [.processThcApplications, .countyMarkerProgram, .markerInventory, .repairMarkers,
   .underrepresentedSubjects, .awareness, .supportHistory, .section106,
   .advisoryOpinions, .recommendAcquisitions, .custodian, .otherCh318]

/-- Art II: HCHC may accept documents, artifacts and museum objects as
custodian only "upon approval of HCCC and when feasible". -/
def mayAcceptCustody (hccApproved feasible : Bool) : Bool := hccApproved && feasible

/-- Art II: acquisitions and improvements are only *recommended* to HCCC;
HCHC does not itself acquire. -/
def hchcMayAcquire : Bool := false

/-! ### Art III: financial administration -/

/-- Art III: the purposes for which HCHC may ask HCCC for payment. -/
inductive Purpose where
  /-- "Erect, maintain, restore, and/or replace historical markers and monuments." -/
  | erectMarkers
  | maintainRestoreReplaceMarkers
  | purchaseObjects
  | publishHistory
  | hireStaff
  | matchingFunds
  | otherSuggested
  /-- Reimburse approved expenses of officers or members. -/
  | reimburseExpenses
  deriving DecidableEq, Repr

/-- LGC § 318.009(b) lists (1) erecting markers, (2) purchasing objects,
(3) publishing a history, (4) staff, (5) matching funds, (6) other programs;
§ 318.009(a) lets HCCC pay "the necessary expenses of the commission". Which
of the bylaws' purposes are in that list. -/
def inStatute : Purpose → Bool
  | .maintainRestoreReplaceMarkers => false
  | _ => true

/-- Art III: an invoice for an HCHC project must "first be approved by the
HCHC Chair or Acting Chair before being presented" for payment. -/
def invoicePayable (chairApproved : Bool) : Bool := chairApproved

/-- Art III: funds stay in the county treasury, disbursed as HCCC or its
Precincts authorize, unless HCCC chooses to give HCHC an annual budget. -/
def hchcHoldsFunds (hccGrantsAnnualBudget : Bool) : Bool := hccGrantsAnnualBudget

/-- Art III: an MOU with an affiliated nonprofit support group must be
reviewed by the County Judge's and County Attorney's offices and approved by
both HCCC and HCHC. -/
structure Mou where
  reviewedByJudge : Bool
  reviewedByCountyAttorney : Bool
  approvedByHccc : Bool
  approvedByHchc : Bool
  deriving DecidableEq, Repr

def Mou.valid (m : Mou) : Bool :=
  m.reviewedByJudge && m.reviewedByCountyAttorney && m.approvedByHccc && m.approvedByHchc

/-- Art III: an affiliation with a nonprofit requires an MOU; the support
group "shall be a separate entity". -/
def affiliationOk (separateEntity : Bool) (mou : Option Mou) : Bool :=
  separateEntity && match mou with | some m => m.valid | none => false

/-! ### Art IV: membership -/

/-- Art IV § 3: thirty-five voting members. -/
def votingSeats : Nat := 35

/-- Art IV § 3 and LGC § 318.003(a): at least seven residents of the county. -/
def minResidents : Nat := 7

/-- Art IV § 1: members "shall serve without remuneration". -/
def remunerated : Bool := false

/-- Art IV § 2: two-year terms. -/
def termYears : Nat := 2

/-- Art IV § 2 (and LGC § 318.003(b)): appointed in January of odd-numbered
years. `month` is 1–12. -/
def isAppointmentMonth (year month : Nat) : Bool := year % 2 == 1 && month == 1

/-- Art IV § 2: a member serves "until their successors take office"
(holdover); an interim appointee serves the remainder of the unexpired term.
End year of an interim appointment made in `year` to a term that began in
`termStart`. -/
def interimTermEnds (termStart _year : Nat) : Nat := termStart + termYears

/-- Art IV § 1: who appoints, and on whose recommendation. HCCC appoints;
the Executive Committee recommends. -/
def appointer : Appointer := .commissionersCourt

/-- Art IV § 1: the eligibility tests, as data. Diversity is a property of
the whole membership, the others of each member. -/
structure Candidate where
  interestInPreservation : Bool
  understandsLocalHistory : Bool
  deriving DecidableEq, Repr

def Candidate.eligible (c : Candidate) : Bool :=
  c.interestInPreservation && c.understandsLocalHistory

/-- Art IV §§ 4–5: emeritus and advisory members are "not subject to
attendance rules, are not counted toward the membership total, and have no
voting status". -/
def countsTowardTotal : MemberKind → Bool
  | .voting => true
  | _ => false

def votes : MemberKind → Bool
  | .voting => true
  | _ => false

def subjectToAttendance : MemberKind → Bool
  | .voting => true
  | _ => false

/-- Art IV § 4: only a voting member "unable, for any reason, to continue as
an active member" who made significant contributions may become emeritus;
recommended by the Executive Committee, appointed by HCCC. -/
def mayBecomeEmeritus (wasVoting significant unable execRecommends hcccAppoints : Bool) : Bool :=
  wasVoting && significant && unable && execRecommends && hcccAppoints

/-- Art IV § 5: advisory members serve two-year terms; recommended by the
Executive Committee, appointed by HCCC. -/
def advisoryTermYears : Nat := 2

/-- Art IV § 6: each member "is expected to commit at least one hundred (100)
volunteer hours each year". -/
def expectedHoursPerYear : Nat := 100

/-- Art IV § 6: one marker subject per two-year term is "strongly
encouraged" (not required). -/
def encouragedMarkerSubjectsPerTerm : Nat := 1

/-- Art IV § 6 as a test: meets the hours expectation. -/
def meetsHoursExpectation (hours : Nat) : Bool := hours ≥ expectedHoursPerYear

/-- Art IV § 7: "Proxy or other representatives will not be accepted in lieu
of actual meeting attendance." -/
def proxyCountsAsAttendance : Bool := false

/-- Art IV § 7: a voting member absent (unexcused) at three of any four
consecutive quarterly meetings in a term is placed on the inactive list.
`absences` lists, meeting by meeting, whether the member had an unexcused
absence. -/
def threeOfFour : List Bool → Bool
  | a :: b :: c :: d :: rest =>
      ([a, b, c, d].filter id).length ≥ 3 || threeOfFour (b :: c :: d :: rest)
  | _ => false

/-- Art IV § 7: whether a member goes on the inactive list for attendance. -/
def inactiveForAttendance (k : MemberKind) (unexcused : List Bool) : Bool :=
  subjectToAttendance k && threeOfFour unexcused

/-- Art IV § 7: "At the end of a term inactive members will not be
recommended for reappointment". Art IV § 10: neither will one who has not
finished training by the end of the term. -/
def recommendForReappointment (inactive trainedByTermEnd : Bool) : Bool :=
  !inactive && trainedByTermEnd

/-- Art IV § 7, third paragraph: an absence is excused when the Executive
Committee's definition covers it and the members excuse it at the start of
the meeting. Reading chosen: both are needed (the text gives the definition
to one body and the act of excusing to another). -/
def excused (withinExecDefinition membersExcuse : Bool) : Bool :=
  withinExecDefinition && membersExcuse

/-- Art IV § 8: a resignation is effective on receipt by the County Judge's
office, or at a later date the letter specifies. Days. -/
def resignationEffective (receivedDay : Nat) (specified : Option Nat) : Nat :=
  match specified with
  | some d => d
  | none => receivedDay

/-- Art IV § 9: members serve at the pleasure of HCCC, removable without
cause at any time. -/
def hcccMayRemove (_cause : Bool) : Bool := true

/-- Art IV § 10: open meetings and open records training within 90 days of
appointment or reappointment, or the member goes on the inactive list. -/
def trainingDays : Nat := 90

def inactiveForTraining (daysSinceAppointment : Nat) (trained : Bool) : Bool :=
  !trained && daysSinceAppointment > trainingDays

/-- Art IV § 10: certificates go to the Recording Secretary. Art IV § 11:
voting members are "expected" to review THC training material early in each
term (no deadline or consequence is stated). -/
def orientationHasDeadline : Bool := false

/-! ### Art V: quorum and voting -/

/-- Art V § 1: eighteen voting members (excluding emeritus and advisory)
constitute a quorum. -/
def quorum : Nat := 18

/-- HCHC as a `Body`. -/
def hchc : Body where
  name := "Harris County Historical Commission"
  seats := [{ count := votingSeats, appointedBy := .commissionersCourt }]
  termYears := some termYears
  quorum := .fixed quorum
  officers := ["Chair", "Vice Chair", "Recording Secretary", "Corresponding Secretary"]
  compensated := remunerated
  reimbursed := true

/-- Art V § 1: count of members toward quorum: only voting members. -/
def quorumCount (present : List Member) : Nat :=
  (present.filter (fun m => votes m.kind)).length

def hasQuorum (present : List Member) : Bool := quorumCount present ≥ quorum

/-- Art V § 2: one vote per voting member present; "Proxy and absentee
voting are not permitted". -/
def mayVote (m : Member) (present : Bool) : Bool := votes m.kind && present

/-- Art V § 2: the Articles under which the Chair and/or Executive Committee
"have the authority to act independently". -/
def independentArticles : List Article := [.III, .IV, .VI, .VII, .VIII, .X, .XII]

/-! ### Art VI: meetings -/

/-- Art VI § 1: at least four quarterly business meetings a year. -/
def minMeetingsPerYear : Nat := 4

/-- Art VI § 1: at least three weeks' notice to the membership, in days. -/
def memberNoticeDays : Nat := 21

/-- Art VII § 8 (Recording Secretary) and Gov't Code § 551.043: the agenda
must be posted at least 72 hours before the meeting. -/
def postingHours : Nat := 72

/-- Business days (Mon–Fri) among the `days` calendar days before a meeting on
weekday `dow` (0 = Monday … 6 = Sunday). -/
def businessDaysBefore (dow days : Nat) : Nat :=
  ((List.range days).filter (fun i => (dow + 7 * (days + 1) - (i + 1)) % 7 < 5)).length

/-- Gov't Code § 551.043(a) as it stands in the corpus: notice posted "for at
least three business days before the scheduled date of the meeting". -/
def statuteNoticeOk (dow calendarDaysPosted : Nat) : Bool :=
  businessDaysBefore dow calendarDaysPosted ≥ 3

/-- Art VI § 1: a quarterly meeting is properly noticed to members. -/
def quarterlyNoticeOk (noticeDaysBefore : Nat) : Bool := noticeDaysBefore ≥ memberNoticeDays

/-- Art VI § 1: special meetings are called by the Chair or at HCCC's
direction, with notice "reasonable under the circumstances" (a fact
question, taken as a Boolean). -/
def specialMeetingOk (byChair byHccc reasonableNotice : Bool) : Bool :=
  (byChair || byHccc) && reasonableNotice

/-- Art VI § 1: the first meeting of the year is the Annual Meeting. -/
def isAnnualMeeting (meetingOfYear : Nat) : Bool := meetingOfYear == 1

/-- Art VI § 2: notice with "a detailed agenda" under Gov't Code ch. 551;
minutes and recordings are public records (ch. 552). -/
def minutesPublic : Bool := true

/-- Art VI § 3: the standard order of business, which the Chair "may adjust
... whenever circumstances dictate". -/
inductive Item where
  | callToOrder | countyJudge | presentations | publicComments | secretariesReports
  | committeeReports | oldBusiness | newBusiness | announcements | adjournment
  deriving DecidableEq, Repr

def standardOrder : List Item :=
  [.callToOrder, .countyJudge, .presentations, .publicComments, .secretariesReports,
   .committeeReports, .oldBusiness, .newBusiness, .announcements, .adjournment]

/-- Art VI § 3: any order is allowed if the Chair adjusts; otherwise only the
standard one. -/
def orderOk (chairAdjusted : Bool) (o : List Item) : Bool :=
  chairAdjusted || o == standardOrder

/-! ### Art VII: officers -/

/-- Art VII § 1: officers are elected from and by the voting members at the
first meeting of the term after the biennial appointment, and hold over until
successors take office. -/
def mayHoldOffice (m : Member) : Bool := votes m.kind

/-- Art VII § 2: the nominating committee has 3–5 active voting members, and
neither the Chair nor an inactive member may serve. -/
def nominatingCommitteeOk (ms : List Member) : Bool :=
  3 ≤ ms.length && ms.length ≤ 5 &&
    ms.all (fun m => m.kind == .voting && !m.inactive && !m.chair)

/-- Art VII § 2: deadlines before the vote, in days: slate to the membership
at least 30 days before; added names to the committee by e-mail at least 20
days before; the expanded list to the membership at least 15 days before. -/
def slateDays : Nat := 30
def addNameDays : Nat := 20
def expandedListDays : Nat := 15

/-- Art VII § 2: a name a member submits `daysBefore` days before the vote is
added only if received by the 20-day cutoff. -/
def nameAdded (daysBefore : Nat) : Bool := daysBefore ≥ addNameDays

/-- The nominating timetable, as days before the vote. -/
structure Timetable where
  slateSent : Nat
  expandedSent : Nat
  deriving DecidableEq, Repr

def Timetable.ok (t : Timetable) : Bool :=
  t.slateSent ≥ slateDays && t.expandedSent ≥ expandedListDays

/-- Art VII § 3: no nominations from the floor at the first meeting of the
new term. -/
def floorNominationsAllowed : Bool := false

/-- Art VII § 3: elected "by a majority of the voting members present". -/
def electedByPresent (votesFor present : Nat) : Bool := carries votesFor present

/-- Art VII § 3: a run-off is held "if no candidate receives a majority of the
votes cast". -/
def wonByCast (votesFor cast : Nat) : Bool := carries votesFor cast

/-- Art VII § 3: one candidate per office ⇒ the slate may be accepted by voice
vote; otherwise written ballots bearing the voter's name, counted by three
tellers chosen by the Executive Committee. -/
def tellers : Nat := 3

def needsWrittenBallot (candidatesForSomeOffice : Nat) : Bool := candidatesForSomeOffice > 1

/-- Art VII § 4: "Cause" for removing an officer. -/
inductive Cause where
  | bribery | treason | highCrimeConviction
  deriving DecidableEq, Repr

/-- Ground alleged for removing an officer. -/
inductive Ground where
  | cause (c : Cause)
  | absence
  | other
  deriving DecidableEq, Repr

def isCause : Ground → Bool
  | .cause _ => true
  | _ => false

/-- Art VII § 4: removal needs cause, a motion duly filed, and a majority of
the voting members present at the next legally convened meeting (where it is
taken up first). -/
def officerRemoved (g : Ground) (motionFiled : Bool) (yes present : Nat) : Bool :=
  isCause g && motionFiled && carries yes present

/-- Art VII § 5: a vacancy is filled as at the original election: one meeting
elects the nominating committee, a later one elects the officer. With Art
VII § 2's 30-day slate rule the meetings must be `slateDays` apart. -/
def vacancyFillable (daysBetweenMeetings : Nat) : Bool := daysBetweenMeetings ≥ slateDays

/-- Art VII § 6: the Chair's duties. -/
inductive ChairDuty where
  | callAndPreside | appointCommittees | represent | supervise | singleContact
  | serveOnBodies | reportToHcccAnnually | annualReportToThc | writeAgenda
  deriving DecidableEq, Repr

def chairDuties : List ChairDuty :=
  [.callAndPreside, .appointCommittees, .represent, .supervise, .singleContact,
   .serveOnBodies, .reportToHcccAnnually, .annualReportToThc, .writeAgenda]

/-- Art VII § 6: only the Chair contacts county officials on official HCHC
business unless the Chair authorizes another member. -/
def mayContactCounty (isChair authorizedByChair : Bool) : Bool := isChair || authorizedByChair

/-- Art VII § 6: in exigent circumstances the Chair may suspend procedure and
act as a committee-of-the-whole; the action stands only if ratified at the
next quarterly or special meeting. -/
def emergencyActionStands (exigent ratifiedNextMeeting : Bool) : Bool :=
  exigent && ratifiedNextMeeting

/-- Art VII § 7: the Vice Chair presides in the Chair's absence, has all the
Chair's duties on vacancy or incapacity, may create ad hoc committees,
presents a financial report at each quarterly meeting and an annual report at
the first quarterly meeting after the fiscal year, co-signs contracts with the
Chair, keeps and sends the member, emeritus and advisory lists, sends the
roster to THC at the start of each term, and chairs the Advisory Committee
(meeting at least once a year). -/
def presiding (chairPresent viceChairPresent : Bool) : Option Office :=
  if chairPresent then some .chair else if viceChairPresent then some .viceChair else none

/-- Art VII § 7: contracts need both the Chair's and the Vice Chair's
signatures. -/
def contractSigned (chairSigned viceSigned : Bool) : Bool := chairSigned && viceSigned

/-- Art VII §§ 6–7: who may create ad hoc committees: the Chair (§ 6, Art IX
§ 4) and the Vice Chair (§ 7). -/
def mayCreateAdHoc : Office → Bool
  | .chair | .viceChair => true
  | _ => false

/-- Art VII § 8: the Recording Secretary's reports (attendance, inactive
changes, training certificates) and the draft minutes are due at least two
weeks (14 days) before each quarterly meeting. -/
def secretaryLeadDays : Nat := 14

def recordingSecretaryOnTime (daysBefore : Nat) : Bool := daysBefore ≥ secretaryLeadDays

/-- Art VII § 8: the agenda goes by e-mail to all members, including advisory
and emeritus. -/
def receivesAgenda (_k : MemberKind) : Bool := true

/-- Art VII § 9: the Corresponding Secretary's distributions (primarily by
e-mail). -/
inductive Distribution where
  | markerAbstracts | dedicationAnnouncements | membershipAnnouncements
  | generalInterest | countywideInvitations | saveTheDate | orgDocuments | reports
  deriving DecidableEq, Repr

def correspondingDistributions : List Distribution :=
  [.markerAbstracts, .dedicationAnnouncements, .membershipAnnouncements, .generalInterest,
   .countywideInvitations, .saveTheDate, .orgDocuments, .reports]

/-- Art VII § 10: other officers only by bylaws amendment. -/
def mayAddOffice (byAmendment : Bool) : Bool := byAmendment

/-- Art VII § 11: an officer resigns by writing to the Executive Committee;
resigning an office does not resign membership. -/
def resigningOfficeEndsMembership : Bool := false

/-! ### Art VIII: Executive Committee -/

/-- Art VIII: the Executive Committee is the four officers. -/
def executiveCommittee : List Office :=
  [.chair, .viceChair, .recordingSecretary, .correspondingSecretary]

/-- Art VIII: the Executive Committee's duties. -/
inductive ExecDuty where
  | proceduresGuide | recommendMembers | defineExcused | resolveMarkerDisputes
  | directWebsite | records | socialGathering
  deriving DecidableEq, Repr

def execDuties : List ExecDuty :=
  [.proceduresGuide, .recommendMembers, .defineExcused, .resolveMarkerDisputes,
   .directWebsite, .records, .socialGathering]

/-- Art VIII: records "should be deposited with the Harris County Archives at
the end of each term". -/
def recordsDepositedAtTermEnd : Bool := true

/-! ### Art IX: committee appointment -/

/-- Art IX § 1: the Chair appoints all committee chairs and members, for the
biennium. Advisory and emeritus members may serve as non-voting consultants. -/
def committeeVotes (k : MemberKind) : Bool := votes k

/-- Art IX § 1: committee appointments last the biennium (years). -/
def committeeTermYears : Nat := 2

/-- Art IX § 3: standing committees are created or eliminated only by
amendment. Art IX § 2: the Chair may move a function between committees. -/
def mayCreateStanding (byAmendment : Bool) : Bool := byAmendment
def chairMayReassignFunction : Bool := true

/-- Art IX § 4: an ad hoc committee is dissolved on completing its task. -/
def adHocExists (taskComplete : Bool) : Bool := !taskComplete

/-- Art IX § 5: committee chairs and members serve at the Chair's pleasure,
removable without cause. -/
def chairMayRemoveCommitteeMember (_cause : Bool) : Bool := true

/-- Art IX § 2: each Committee Chair writes the committee's section of the
Procedures Guide; website contributors work with the Website Committee and the
county IT Center. -/
def committeeWritesGuideSection : Bool := true

/-! ### Art XII: parliamentary authority and motions -/

/-- Art XII § 1: the Chair appoints a Parliamentarian; RONR governs where
"not inconsistent with current THC guidance, these bylaws, or applicable state
or federal law". The sources, highest first. -/
inductive Source where
  | law | bylaws | thcGuidance | ronr
  deriving DecidableEq, Repr

def rank : Source → Nat
  | .law => 0 | .bylaws => 1 | .thcGuidance => 1 | .ronr => 2

/-- RONR applies only if nothing higher speaks to the point. -/
def ronrApplies (higherSpeaks : Bool) : Bool := !higherSpeaks

/-- Art XII § 2: a debate on one motion. Each comment: speaker, side, minutes. -/
structure Comment where
  speaker : Nat
  inFavor : Bool
  minutes : Nat
  deriving DecidableEq, Repr

/-- Distinct speakers on one side. -/
def speakersOn (side : Bool) (cs : List Comment) : List Nat :=
  ((cs.filter (·.inFavor == side)).map (·.speaker)).eraseDups

/-- Art XII § 2 items 1, 2, 4: at most three speakers per side; each member at
most twice and two minutes per motion; comments alternate; with only one side
represented at most two speakers. Reading chosen: "no longer than two minutes
per motion" caps each *comment* at two minutes. -/
def alternates : List Comment → Bool
  | a :: b :: rest => a.inFavor != b.inFavor && alternates (b :: rest)
  | _ => true

def debateOk (cs : List Comment) : Bool :=
  let pro := speakersOn true cs
  let con := speakersOn false cs
  let oneSided := pro.isEmpty || con.isEmpty
  pro.length ≤ 3 && con.length ≤ 3 &&
  cs.all (fun c => c.minutes ≤ 2 && (cs.filter (·.speaker == c.speaker)).length ≤ 2) &&
  (if oneSided then (pro.length + con.length ≤ 2) else alternates cs)

/-- Art XII § 2: a verbal motion must be clearly stated and seconded before
discussion or vote. -/
def mayDiscuss (clearlyStated seconded : Bool) : Bool := clearlyStated && seconded

/-- Art XII § 2 item 6: only the mover may amend or withdraw. -/
def mayAmendOrWithdraw (isMover : Bool) : Bool := isMover

/-- Art XII § 2 item 7: no other motion until the pending one is referred,
withdrawn or voted on, except an amendment of it. -/
def mayMakeMotion (pending isAmendmentOfPending : Bool) : Bool :=
  !pending || isAmendmentOfPending

/-- Art XII § 2 item 8: a referred motion must be reported on at each
quarterly meeting until resolved. -/
def mustReport (referred resolved : Bool) : Bool := referred && !resolved

/-! ### Art XIII: amendments -/

/-- Art XIII § 1: a majority vote at a lawfully convened meeting with a
quorum, then HCCC approval, after written distribution to the County Judge
and all members (active, inactive, advisory, emeritus) at least 30 days
before; the postmark or e-mail sent-date counts, and delivery delays do not
postpone the vote. -/
def amendmentNoticeDays : Nat := 30

structure Amendment where
  /-- Days from the postmark/sent date to the meeting. -/
  distributedDaysBefore : Nat
  present : List Member
  yes : Nat
  hcccApproved : Bool
  /-- Art XIII § 2: the amendment does not violate Texas or federal law. -/
  lawful : Bool := true
  deriving Repr

/-- Art XIII § 1, reading chosen: "a majority vote" is a majority of the
voting members present. -/
def Amendment.adopted (a : Amendment) : Bool :=
  a.distributedDaysBefore ≥ amendmentNoticeDays && hasQuorum a.present &&
    carries a.yes (quorumCount a.present) && a.hcccApproved && a.lawful

/-- Art XIII § 2: changes to a pending amendment may be taken up at the
discretion of the Chair and of the submitter if present. -/
def mayModifyAmendment (chairAgrees submitterPresent submitterAgrees : Bool) : Bool :=
  chairAgrees && (!submitterPresent || submitterAgrees)

/-- Art XIII § 2: a provision that violates law is void; the rest stand
(severability). Which of a list of provisions survive. -/
def surviving (lawful : List Bool) : Nat := (lawful.filter id).length

/-- Art XIII § 3: references to laws and agencies follow amendments,
recodifications and successor agencies. A reference resolves to the latest
version in a chain of successors. -/
def resolveRef (chain : List String) (orig : String) : String := chain.getLastD orig

/-! ### Art XIV: conflicts of interest -/

/-- Art XIV: a member, agent or employee with a conflict in the selection,
award or administration of preservation funds or grants may not take part;
one who suspects a conflict must tell the Chair (who asks HCCC) before the
vote, discussion or decision. -/
def mayParticipate (conflict : Bool) : Bool := !conflict

/-- Art XIV: a late disclosure "may require a re-vote at the direction of
HCCC". -/
def reVoteMayBeRequired (disclosedAfterVote : Bool) : Bool := disclosedAfterVote

/-- Art XIV: gifts are received by HCHC "as a whole ... through HCCC". -/
def giftAcceptable (throughHccc toHchcAsWhole : Bool) : Bool := throughHccc && toHchcAsWhole

/-! ### Art XV: adoption -/

/-- Art XV: the adoption record. Dates as (year, month, day). -/
structure Adoption where
  hchcVote : Nat × Nat × Nat
  hcccCertificate : Option (Nat × Nat × Nat)
  adopted : Nat × Nat × Nat
  orderCited : Nat × Nat × Nat
  deriving DecidableEq, Repr

def adoption : Adoption where
  hchcVote := (2021, 7, 29)
  hcccCertificate := none
  adopted := (2021, 8, 24)
  orderCited := (2021, 7, 29)

/-! ## 3. Statements -/

theorem quorum_is_majority_of_seats : quorum = majorityOf votingSeats := rfl

theorem seats_meet_statute_minimum : minResidents ≤ votingSeats := by decide

/-- With three or more vacancies, 18 is more than a majority of the members
in office. -/
theorem quorum_exceeds_majority_of_filled (filled : Nat) (h : filled ≤ 32) :
    majorityOf filled < quorum := by
  unfold majorityOf quorum; omega

/-- With fewer than 18 voting members appointed no meeting can be held. -/
theorem no_quorum_below_18 (present : List Member) (h : present.length < 18) :
    hasQuorum present = false := by
  unfold hasQuorum quorumCount
  have := List.length_filter_le (fun m : Member => votes m.kind) present
  simp; unfold quorum; omega

/-- Emeritus and advisory members never count toward quorum. -/
theorem emeritus_not_counted (ms : List Member) (m : Member) (h : m.kind ≠ .voting) :
    quorumCount (m :: ms) = quorumCount ms := by
  unfold quorumCount
  cases hk : m.kind <;> simp_all [votes]

theorem hchc_quorum : hchc.hasQuorum 35 18 = true ∧ hchc.hasQuorum 35 17 = false := by decide

theorem unpaid : hchc.compensated = false := rfl

/-- Elected by a majority of those present, but the run-off test uses votes
cast; with abstentions they differ. -/
theorem present_vs_cast_majority_differ :
    wonByCast 10 18 = true ∧ electedByPresent 10 22 = false := by decide

/-- The nominating timetable is consistent: the 20-day cutoff for names falls
between the 30-day slate and the 15-day expanded list. -/
theorem timetable_ordered : expandedListDays < addNameDays ∧ addNameDays < slateDays := by decide

/-- Filling an officer vacancy needs two meetings at least 30 days apart. -/
theorem vacancy_needs_30_days (d : Nat) (h : d < 30) : vacancyFillable d = false := by
  unfold vacancyFillable slateDays; simp; omega

/-- A Chair is never on the nominating committee. -/
theorem chair_not_nominator (ms : List Member) (m : Member) (hm : m ∈ ms) (hc : m.chair = true)
    (h : nominatingCommitteeOk ms = true) : False := by
  unfold nominatingCommitteeOk at h
  simp at h
  have := h.2 m hm
  simp_all

/-- Art V § 2's list of independent-authority Articles omits Art IX, under
which the Chair alone appoints, reassigns and removes committees. -/
theorem independent_list_omits_art_IX :
    Article.IX ∉ independentArticles ∧ chairMayReassignFunction = true ∧
      chairMayRemoveCommitteeMember false = true := by decide

/-- Absence alone never removes an officer, though three of four absences
make a voting member inactive. -/
theorem absent_officer_not_removable (yes present : Nat) :
    officerRemoved .absence true yes present = false ∧
      inactiveForAttendance .voting [true, true, false, true] = true := by
  simp [officerRemoved, isCause]; decide

/-- Three unexcused absences straddling two windows still count. -/
example : threeOfFour [false, true, true, false, true] = true := by decide
example : threeOfFour [true, false, false, true, true, false] = false := by decide

/-- Emeritus members are never made inactive for attendance. -/
theorem emeritus_exempt (l : List Bool) : inactiveForAttendance .emeritus l = false := rfl

/-- Excusing needs both the Executive Committee's definition and the members'
act (reading chosen). -/
theorem excuse_needs_both : excused true false = false ∧ excused false true = false := by decide

theorem exec_committee_can_tie : executiveCommittee.length % 2 = 0 := rfl

/-- Training not done by day 91 makes a member inactive. -/
example : inactiveForTraining 91 false = true := rfl
example : inactiveForTraining 90 false = false := rfl

/-- An inactive member is not recommended for reappointment. -/
theorem inactive_not_recommended (t : Bool) : recommendForReappointment true t = false := rfl

/-- The bylaws ask HCCC to pay to maintain, restore and replace markers, a
purpose outside LGC § 318.009(b)'s list (which says "erecting"); it can rest
only on § 318.009(a)'s "necessary expenses". -/
theorem maintenance_outside_318_009b : inStatute .maintainRestoreReplaceMarkers = false := rfl

theorem appointed_in_odd_january : isAppointmentMonth 2023 1 = true ∧
    isAppointmentMonth 2022 1 = false := by decide

theorem duties_count : duties.length = 12 := rfl

/-- A one-sided debate allows two speakers, a two-sided one up to six. -/
example : debateOk [⟨1, true, 2⟩, ⟨2, true, 2⟩] = true := by decide
example : debateOk [⟨1, true, 2⟩, ⟨2, true, 2⟩, ⟨3, true, 1⟩] = false := by decide
example : debateOk [⟨1, true, 2⟩, ⟨2, false, 2⟩, ⟨1, true, 2⟩, ⟨3, false, 2⟩] = true := by decide
example : debateOk [⟨1, true, 3⟩, ⟨2, false, 2⟩] = false := by decide

/-- An amendment distributed 29 days ahead fails however many vote for it. -/
theorem amendment_late (a : Amendment) (h : a.distributedDaysBefore = 29) :
    a.adopted = false := by
  simp [Amendment.adopted, h, amendmentNoticeDays]

/-- Without HCCC approval no amendment takes effect. -/
theorem amendment_needs_hccc (a : Amendment) (h : a.hcccApproved = false) :
    a.adopted = false := by
  simp [Amendment.adopted, h]

/-- Art VII § 8's "at least 72 hours" can fall short of § 551.043(a)'s three
business days: 72 hours (3 calendar days) before a Monday meeting holds one
business day. -/
theorem hours72_short_of_three_business_days :
    postingHours = 3 * 24 ∧ statuteNoticeOk 0 3 = false ∧ statuteNoticeOk 3 3 = true := by decide

theorem conflicted_member_excluded : mayParticipate true = false := rfl

theorem emergency_needs_ratification : emergencyActionStands true false = false := rfl

/-- The order cited "(Order of 7-29-2021)" is the date of HCHC's own vote, not
of Commissioners Court's adoption, whose certificate date is blank. -/
theorem order_date_is_hchc_vote :
    adoption.orderCited = adoption.hchcVote ∧ adoption.hcccCertificate = none ∧
      adoption.adopted ≠ adoption.orderCited := by decide

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "ARTICLE_I_GENERAL"),
   (3, "ARTICLE_II_PURPOSE_AND_POLICY"),
   (3, "ARTICLE_III_FINANCIAL_ADMINISTRATION_AND_COUNTY_INVOLVEMENT"),
   (3, "Section_1_Eligibility"),
   (3, "Section_2_Term_Of_Office"),
   (3, "Section_3_Number_Of_Members"),
   (3, "Section_4_Emeritus_Members"),
   (3, "Section_5_Advisory_Members"),
   (3, "Section_6_Active_Participation"),
   (3, "Section_7_Attendance"),
   (3, "Section_8_Resignation"),
   (3, "Section_9_Removal"),
   (3, "Section_10_Open_Meetings_And_Open_Records_Training"),
   (3, "Section_11_HCHC_Appointee_Orientation"),
   (3, "Section_1_Definition"),
   (3, "Section_2_Voting"),
   (3, "Section_1_Meetings_Defined"),
   (3, "Section_2_Open_Meeting_Requirements"),
   (3, "Section_3_Order_Of_Business"),
   (3, "Section_1_Election_And_Term"),
   (3, "Section_2_Nominating_Committee"),
   (3, "Section_3_Election_Procedure"),
   (3, "Section_4_Removal"),
   (3, "Section_5_Vacancies"),
   (3, "Section_6_HCHC_Chair"),
   (3, "Section_7_Vice_Chair"),
   (3, "Section_8_Recording_Secretary"),
   (3, "Section_9_Corresponding_Secretary"),
   (3, "Section_10_Other_Officers"),
   (3, "Section_11_Resignation_Of_Officers"),
   (3, "ARTICLE_VIII_EXECUTIVE_COMMITTEE"),
   (3, "Section_1_Appointment"),
   (3, "Section_2_Committees,_General"),
   (3, "Section_3_Standing_Committees"),
   (3, "Section_4_Ad_Hoc_Committees"),
   (3, "Section_5_Removal"),
   (3, "Section_1_Parliamentarian"),
   (3, "Section_2_Motions"),
   (3, "Section_1_Amendments"),
   (3, "Section_2_Approval"),
   (3, "Section_3_Successor_Statutes_And_Agencies"),
   (3, "ARTICLE_XIV_CONFLICTS_OF_INTEREST_AND_CODE_OF_ETHICS"),
   (3, "ARTICLE_XV_ADOPTION")]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.LG, "318.003"), (.LG, "318.009"), (.GV, "551.001"), (.GV, "551.043")]

#guard citesExist cites

end TxLaw.Harris.Rules.BoardsHistoricalCommission
