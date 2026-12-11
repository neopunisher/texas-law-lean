import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Board of Trustees of The Harris Center for Mental Health and IDD

The bylaws of the Board of Trustees for The Harris Center for Mental Health
and Intellectual Developmental Disabilities (the "Agency"), §§ 1.00–13.02, a
community center under Health and Safety Code ch. 534. Written from
`data/derived/harris/text.jsonl` in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – actors, committees, the order of business.
2. **The text, clause by clause** – composition and terms (§ 4.00), meetings,
   quorum and notice (§§ 5.01–5.09), committees (§ 5.10), attendance (§§ 6.01,
   6.02), officers (§§ 7.00–7.03), communication with the Board (§§ 8.01–8.04),
   training (§§ 9.01–9.03), amendment (§ 10.00), statutory supremacy
   (§ 11.00), administration (§§ 12.01, 12.02), censure and removal (§ 13).
3. **Statements and proofs.**

Findings stated as theorems rather than settled silently:
* Numbering: § 5.03 appears twice ("Election Of Officers" and "Regular
  Meetings") and there is no § 5.04 (`section_5_03_twice`).
* § 5.07 requires notice "no later than seventy-two (72) hours before" the
  meeting "as required under" Gov't Code ch. 551, subch. C; § 551.043(a) now
  requires three business days, which 72 hours over a weekend does not give
  (`seventy_two_hours_short_of_three_business_days`).
* § 9.01 lists the subjects of pre-service training "as required by Ch. 534";
  H&S § 534.006(b) has seven subjects and the bylaws omit (3), "the community
  center's budget for that program year" (`training_omits_budget`).
* § 9.03 has the Board establish the training advisory committee; § 534.006(a)
  gives that to the executive commissioner by rule, with "representatives of
  boards of trustees" rather than of this Board's Governance Committee (noted
  in `trainingAdvisoryCommittee`).
* § 4.00: nine trustees on two-year terms with "at least three vacancies"
  each year is feasible, and one of the two years of the cycle must hold at least 5
  (`at_least_three_each_year_feasible`, `two_year_cycle_sum`).
* § 5.10: the four committees of § 5.10(b) need at least 12 trustee seats and
  the Audit Committee at least 4 more, from 9 trustees, so some trustee sits
  on two or more committees (`committee_seats_exceed_trustees`). Whether the
  ex-officio Board Chair counts toward the "no more than five (5)" is not said
  (`chair_may_make_six`).
* § 5.10 says Audit Committee members serve "only in accordance with
  subsection (c)"; the section has no lettered subsections (recorded in
  `auditSubsectionC`).
* § 10.00 asks that amendment notice be in the meeting notice (posted 72 hours
  ahead under § 5.07) and that trustees get it 7 days ahead; the meeting
  notice alone is not enough (`meeting_notice_not_enough_for_amendment`).

Not modelled: the contents of Board policies and the Agency's investment
policy; the enumerated order of business (§ 5.08) is kept as a list only.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsHarrisCenter

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

inductive Actor where
  | board | chair | viceChair | secretary | ceo | commissionersCourt
  | trustee | staff | internalAuditor | cfo | chiefComplianceOfficer | committee
  deriving DecidableEq, Repr

/-- § 5.10: the standing committees. -/
inductive Committee where
  | program | resource | quality | governance | audit
  deriving DecidableEq, Repr

/-- § 5.08: the general order of business. -/
inductive Item where
  | declareQuorum | publicComments | approveMinutes | ceoReport | consentAgenda
  | separateItems | reviewAndComment | chairReport | executiveSession | reconvene
  | actOnExecutiveSessionItems | information | adjournment
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### §§ 1.00–3.00 -/

/-- § 1.00. -/
def name : String :=
  "Board of Trustees for The Harris Center for Mental Health and Intellectual Developmental Disabilities"

/-- § 2.00: the principal office (9401 Southwest Freeway, Houston) may be moved
by the Board. -/
def mayMoveOffice (a : Actor) : Bool := a == .board

/-- § 3.00: the Board governs the Agency as a community mental health and
intellectual disability center under H&S ch. 534, department rules and federal
law, and must ensure it acts in partnership with Commissioners Court, Harris
Health and other local agencies. -/
structure Mission where
  governsUnderCh534 : Bool := true
  partners : List String := ["Harris County Commissioners Court", "Harris Health", "other local agencies"]
  deriving DecidableEq, Repr

def mission : Mission := {}

/-! ### § 4.00: trustees -/

/-- § 4.00 ¶1: nine trustees. -/
def trustees : Nat := 9

/-- § 4.00 ¶1: qualifications: resident of and qualified voter in Harris County. -/
def qualified (resident voter : Bool) : Bool := resident && voter

/-- § 4.00: the Board. The sheriff (¶2) is an ex-officio nonvoting member for
the sheriff's term, appointed by Commissioners Court. -/
def body : Body where
  name := name
  seats := [⟨trustees, .commissionersCourt, true⟩, ⟨1, .commissionersCourt, false⟩]
  termYears := some 2
  quorum := .majorityOfFilled
  officers := ["Chair", "Vice Chair(s)", "Secretary"]

/-- § 4.00 ¶1: Commissioners Court appoints "so that at least three vacancies on
the Board should occur each year". -/
def vacanciesPerYearMin : Nat := 3

/-- § 4.00 ¶2: the ex-officio member has every right of membership except the
vote. -/
def exOfficioMayVote : Bool := false

/-- § 4.00 ¶3: a resignation is in writing to Commissioners Court, with
notification to the Chair or Secretary. -/
def resignationValid (writtenToCourt notifiedChairOrSecretary : Bool) : Bool :=
  writtenToCourt && notifiedChairOrSecretary

/-- § 4.00 ¶3: on a vacancy the Board asks Commissioners Court to appoint a
successor for the unexpired term; reappointment is by Commissioners Court. -/
def appointsSuccessor : Actor := .commissionersCourt

/-! ### §§ 5.01–5.09: meetings -/

/-- § 5.01: Robert's Rules govern unless modified by standing or special rules
or by a majority vote of a quorum present. -/
def robertsRulesApply (standingOrSpecialRule : Bool) (present yesToModify : Nat) : Bool :=
  !standingOrSpecialRule && !carries yesToModify present

/-- § 5.02: quorum is a majority of the existing membership; the ex-officio
member is not counted. `filled` = trustees in office. -/
def hasQuorum (filled presentVoting : Nat) : Bool :=
  body.hasQuorum filled presentVoting

/-- § 5.02: one vote per member present; no absentee voting; video-conference
participation and voting allowed if done under Gov't Code § 551.127. -/
def voteCounts (present absentee videoUnder551127 : Bool) : Bool :=
  !absentee && (present || videoUnder551127)

/-- § 5.03 (first): officers elected each January (and to fill vacancies). -/
def electionMonth : Nat := 1

/-- § 5.03 (second): regular meetings monthly, in Harris County. -/
def regularMeetingsPerYear : Nat := 12

/-- § 5.05: who may call a special meeting. -/
def mayCallSpecial (a : Actor) (viceChairActingAsChair boardVoted : Bool) : Bool :=
  a == .chair || (a == .viceChair && viceChairActingAsChair) || (a == .board && boardVoted)

/-- § 5.06: emergency meetings and emergency agenda items are allowed only if
done under Gov't Code § 551.045. -/
def emergencyAllowed (compliesWith551045 : Bool) : Bool := compliesWith551045

/-- § 5.07 ¶1: posted written notice of time, place and agenda at least 72
hours before a regular or special meeting. -/
def noticeOk (hoursPosted : Nat) : Bool := 72 ≤ hoursPosted

/-- § 5.07 ¶3: emergency notice posted at least 2 hours before, and it must
identify the emergency or urgent public necessity. -/
def emergencyNoticeOk (hoursPosted : Nat) (identifiesEmergency : Bool) : Bool :=
  2 ≤ hoursPosted && identifiesEmergency

/-- § 5.07 ¶2: who notifies members of meetings and supplemental items. -/
def notifiesMembers (a : Actor) (approvedDesignee : Bool) : Bool :=
  a == .chair || a == .secretary || approvedDesignee

/-- Gov't Code § 551.043(a): three business days. -/
def toma551043 (businessDaysPosted : Nat) : Bool := 3 ≤ businessDaysPosted

/-- § 5.08: the general order of business. -/
def orderOfBusiness : List Item :=
  [.declareQuorum, .publicComments, .approveMinutes, .ceoReport, .consentAgenda,
   .separateItems, .reviewAndComment, .chairReport, .executiveSession, .reconvene,
   .actOnExecutiveSessionItems, .information, .adjournment]

/-- § 5.09: each citizen has two minutes of public comment, extendable by
motion; a speaker must complete the Agency's form. Minutes allowed. -/
def publicCommentMinutes (extendedBy : Nat) : Nat := 2 + extendedBy

def mayComment (formCompleted : Bool) : Bool := formCompleted

/-! ### § 5.10: committees -/

/-- § 5.10(a): the five standing committees. -/
def standingCommittees : List Committee := [.program, .resource, .quality, .governance, .audit]

/-- § 5.10(b): Program, Resource, Quality and Governance committees have 3 to 5
Board members, appointed (with chairs) by the Board Chair. -/
def generalCommitteeSizeOk (boardMembers : Nat) : Bool := 3 ≤ boardMembers && boardMembers ≤ 5

/-- § 5.10(b): each trustee is assigned to at least one committee. -/
def everyTrusteeAssigned (assignments : List Nat) : Bool := assignments.all (· ≥ 1)

/-- § 5.10(b): a member unable to attend notifies the committee chair at least
24 hours ahead. -/
def absenceNoticeOk (hoursAhead : Nat) : Bool := 24 ≤ hoursAhead

/-- § 5.10(b): committee quorum counts standing members, the ex-officio Board
Chair, and (only when the standing members lack a quorum) the standing
alternate and any ad hoc alternates the Board Chair appoints. -/
def committeeQuorum (size standingPresent chairPresent alternatesPresent : Nat) : Bool :=
  let base := standingPresent + chairPresent
  base ≥ majorityOf size || base + alternatesPresent ≥ majorityOf size

/-- § 5.10(b): alternates vote only when "a quorum of the standing members is
not available". -/
def alternateVotes (standingQuorumAvailable : Bool) : Bool := !standingQuorumAvailable

/-- § 5.10(b): the chair of a Program, Resource, Quality or Governance
committee may seat Board members present as voting members; the Audit
Committee chair may not. -/
def chairMaySeatPresentMembers (c : Committee) : Bool := c != .audit

/-- § 5.10(c): Audit Committee: up to 7 members, at least 4 Board members,
outside members allowed, at least two financially literate, approved by the
Board at the next regular meeting after officer elections. -/
def auditCommitteeOk (boardMembers outsideMembers financiallyLiterate : Nat) : Bool :=
  boardMembers + outsideMembers ≤ 7 && 4 ≤ boardMembers && 2 ≤ financiallyLiterate &&
  financiallyLiterate ≤ boardMembers + outsideMembers

/-- § 5.10(c): the Audit Committee chair is chosen by the Board Chair from the
Board members on it. -/
def auditChairOk (isBoardMemberOnCommittee : Bool) : Bool := isBoardMemberOnCommittee

/-- § 5.10(c): Audit Committee terms, years (staggered; renewable). -/
def auditTermYears : Nat := 2

/-- § 5.10(c) refers to "subsection (c)"; the text letters no subsections. -/
def auditSubsectionC : Option String := none

/-! ### §§ 6.00–6.02 -/

/-- § 6.00: powers conferred by state law including H&S ch. 534. § 11.00: no
Board or committee act contrary to ch. 534 or other state law. -/
def actPermitted (contraryToStateLaw : Bool) : Bool := !contraryToStateLaw

/-- § 6.01: a trustee who will be absent gives written notice to the
Secretary, the Chair or the CEO before the meeting convenes. -/
def absenceNoticeGiven (written beforeConvened : Bool) (to : Actor) : Bool :=
  written && beforeConvened && (to == .secretary || to == .chair || to == .ceo)

/-- § 6.02: attendance periods (January–June, July–December); cumulative
records go to Commissioners Court within 15 days of the end of each period.
`daysAfterPeriodEnd` of the forwarding. -/
def attendanceReportTimely (daysAfterPeriodEnd : Nat) : Bool := daysAfterPeriodEnd ≤ 15

def attendanceReportsPerYear : Nat := 2

/-! ### §§ 7.00–7.03: officers -/

/-- § 7.00: officers elected annually, holding over until successors are
elected and qualified; the Board may delegate an absent officer's powers. -/
def officerTermYears : Nat := 1

/-- § 7.01, § 7.02: the Chair presides; the Vice Chair acts in the Chair's
absence or disability. -/
def presides (chairAvailable : Bool) : Actor := if chairAvailable then .chair else .viceChair

/-- § 7.03: the Secretary ensures accurate minutes. -/
def keepsMinutes : Actor := .secretary

/-! ### §§ 8.01–8.04: communicating with the Board -/

/-- § 8.01: an individual trustee may get information from the CEO, and from
specified staff only with the CEO's express prior consent; no trustee may
direct staff. -/
def trusteeMayAsk (source : Actor) (ceoConsented : Bool) : Bool :=
  source == .ceo || (source == .staff && ceoConsented)

def trusteeMayDirectStaff : Bool := false

/-- § 8.02: staff communicate with the Board through the CEO, except the
Internal Auditor, CFO and Chief Compliance Officer as fiduciary duty requires,
and the Board or committees at called meetings. -/
def mayCommunicateDirectly (a : Actor) (fiduciaryNeed atCalledMeeting : Bool) : Bool :=
  a == .ceo || atCalledMeeting ||
  ((a == .internalAuditor || a == .cfo || a == .chiefComplianceOfficer) && fiduciaryNeed)

/-- § 8.03: a staff proposal not received by the CEO in time is deferred to the
next meeting unless there is an emergency; the final agenda needs the CEO
and the Chair. -/
def proposalOnAgenda (receivedInTime emergency : Bool) : Bool := receivedInTime || emergency

def agendaFinal (ceoApproved chairApproved : Bool) : Bool := ceoApproved && chairApproved

/-- § 8.04: Board electronic communications on public business are by Harris
Center e-mail only. -/
def electronicCommunicationOk (harrisCenterEmail : Bool) : Bool := harrisCenterEmail

/-! ### §§ 9.01–9.03: training -/

/-- Training subjects (§ 9.01 and H&S § 534.006(b)). -/
inductive Subject where
  | enablingLegislation | programs | budget | latestAudit | openMeetingsAndPIA
  | conflictOfInterest | ethicsPolicies
  deriving DecidableEq, Repr

/-- § 9.01: the subjects of the pre-service training session. -/
def bylawSubjects : List Subject :=
  [.enablingLegislation, .programs, .latestAudit, .openMeetingsAndPIA, .conflictOfInterest,
   .ethicsPolicies]

/-- H&S § 534.006(b)(1)–(7). -/
def statuteSubjects : List Subject :=
  [.enablingLegislation, .programs, .budget, .latestAudit, .openMeetingsAndPIA,
   .conflictOfInterest, .ethicsPolicies]

/-- § 9.01: a trustee may commence service only after at least one session. -/
def mayCommenceService (sessionsAttended : Nat) : Bool := sessionsAttended ≥ 1

/-- § 9.02: one annual training program per year, given by Agency staff
including legal counsel. -/
def annualTrainingsRequired : Nat := 1

/-- § 9.03: the Board's training advisory committee must include advocates for
persons with mental illness or an intellectual disability and Governance
Committee representatives. -/
def trainingAdvisoryCommittee (advocates governanceReps : Nat) : Bool :=
  advocates ≥ 1 && governanceReps ≥ 1

/-! ### § 10.00: amendments -/

/-- § 10.00: two-thirds of trustees present, notice in the meeting notice, and
notice to trustees at least 7 days before. -/
def amendmentAdopted (present yes : Nat) (inMeetingNotice : Bool) (daysNoticeToTrustees : Nat) : Bool :=
  twoThirds yes present && inMeetingNotice && 7 ≤ daysNoticeToTrustees

/-! ### §§ 12.01–13.02 -/

/-- § 12.01: an individual trustee acts only as part of the Board in a duly
called meeting or as an officer performing that office's duties. -/
def trusteeHasAuthority (inDulyCalledMeeting actingAsOfficer : Bool) : Bool :=
  inDulyCalledMeeting || actingAsOfficer

/-- § 12.02: the CEO runs day-to-day operations, including personnel. -/
def runsOperations : Actor := .ceo

/-- § 13.00–13.02: grounds for censure or a recommendation of removal to
Commissioners Court: conduct contrary to Agency policy or its best interests,
including (13.01) failure to obey federal, state, county or municipal law and
(13.02) serious violation of bylaws, policies or employee guidelines. -/
structure Conduct where
  contraryToPolicy : Bool := false
  againstBestInterests : Bool := false
  brokeLaw : Bool := false
  seriousBylawViolation : Bool := false
  deriving DecidableEq, Repr

def censurable (c : Conduct) : Bool :=
  c.contraryToPolicy || c.againstBestInterests || c.brokeLaw || c.seriousBylawViolation

/-- § 13.00: the Board may censure and recommend removal; removal itself is for
Commissioners Court. -/
def removes : Actor := .commissionersCourt

/-! ## 3. Statements and proofs -/

/-- The bylaws' section numbers under § 5.00, in order. -/
def section5Numbers : List String := ["5.01", "5.02", "5.03", "5.03", "5.05", "5.06", "5.07", "5.08", "5.09", "5.10"]

theorem section_5_03_twice :
    section5Numbers.count "5.03" = 2 ∧ "5.04" ∉ section5Numbers := by decide

theorem seventy_two_hours_short_of_three_business_days :
    noticeOk 72 = true ∧ toma551043 1 = false := by decide

theorem training_omits_budget :
    Subject.budget ∈ statuteSubjects ∧ Subject.budget ∉ bylawSubjects := by decide

theorem bylaw_subjects_within_statute : bylawSubjects.all (· ∈ statuteSubjects) = true := by decide

theorem quorum_of_full_board : majorityOf trustees = 5 := rfl

/-- The sheriff's seat does not count toward quorum. -/
theorem sheriff_not_counted : body.votingSeats = 9 := rfl

/-- With two vacancies, four trustees make a quorum. -/
theorem quorum_with_vacancies : hasQuorum 7 4 = true ∧ hasQuorum 9 4 = false := by decide

/-- Nine two-year terms: the two years of the cycle hold all nine expirations. -/
theorem two_year_cycle_sum (a b : Nat) (h : a + b = trustees) : a ≥ 5 ∨ b ≥ 5 := by
  unfold trustees at h; omega

theorem at_least_three_each_year_feasible :
    vacanciesPerYearMin ≤ 4 ∧ 4 + 5 = trustees := by decide

/-- Minimum trustee committee seats: four committees of three and an Audit
Committee with four Board members. -/
theorem committee_seats_exceed_trustees : 4 * 3 + 4 > trustees := by decide

/-- Five appointed members plus the ex-officio Chair makes six. -/
theorem chair_may_make_six : generalCommitteeSizeOk 5 = true ∧ generalCommitteeSizeOk 6 = false := by
  decide

theorem audit_committee_example : auditCommitteeOk 4 3 2 = true ∧ auditCommitteeOk 3 4 2 = false := by
  decide

/-- A 72-hour meeting notice gives 3 days, short of the 7 days § 10.00 asks. -/
theorem meeting_notice_not_enough_for_amendment :
    amendmentAdopted 9 6 true 3 = false ∧ amendmentAdopted 9 6 true 7 = true := by decide

theorem audit_cannot_seat_present_members : chairMaySeatPresentMembers .audit = false := rfl

theorem no_absentee_vote : voteCounts false true true = false := rfl

example : emergencyNoticeOk 2 true = true := rfl
example : attendanceReportTimely 16 = false := rfl
example : trusteeMayAsk .staff false = false := rfl
example : proposalOnAgenda false true = true := rfl
example : censurable { brokeLaw := true } = true := rfl
example : publicCommentMinutes 0 = 2 := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "1.00_Name"), (3, "2.00_Office"), (3, "3.00_Activities"), (3, "4.00_Trustees"),
   (3, "5.01_Procedure"), (3, "5.02_Quorum"), (3, "5.03_Election_Of_Officers"),
   (3, "5.03_Regular_Meetings"), (3, "5.05_Special_Meetings"),
   (3, "5.06_Emergency_Meetings_And_Subject_Added_To_Agenda"), (3, "5.07_Notice_Of_Meetings"),
   (3, "5.08_Order_Of_Business"), (3, "5.09_Public_Comments"), (3, "5.10_Board_Committees"),
   (3, "6.00_Powers_And_Duties_Of_The_Board"), (3, "6.01_Attendance"),
   (3, "6.02_Attendance_Records"), (3, "7.00_Officers_Of_The_Board"),
   (3, "7.01_Duties_Of_The_Chair"), (3, "7.02_Duties_Of_The_Vice_Chair"),
   (3, "7.03_Duties_Of_The_Secretary"), (3, "8.01"), (3, "8.02"), (3, "8.03"), (3, "8.04"),
   (3, "9.01_New_Board_Member_Training"), (3, "9.02_Annual_Board_Training"),
   (3, "9.03_Training_Development"), (3, "10.00_Amendments"), (3, "11.00_Statutory_Requirements"),
   (3, "12.01"), (3, "12.02"), (3, "13.00_Trustee"), (3, "13.01"), (3, "13.02")]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.HS, "534.002"), (.HS, "534.005"), (.HS, "534.006"), (.GV, "551.043"), (.GV, "551.045"),
   (.GV, "551.127")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsHarrisCenter
