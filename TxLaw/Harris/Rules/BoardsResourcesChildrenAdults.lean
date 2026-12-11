import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Resources for Children and Adults Board

The *Amended and Restated Bylaws of Harris County Resources for Children and
Adults Board* (effective 22 January 2004, amended 27 May 2021), Articles 1–10.
State law reference given by the text: Family Code § 264.005 and Human
Resources Code § 152.1073. Written from `data/derived/harris/text.jsonl` in
three passes as in `TxLaw.Rules.Theft`:

1. **Types** – officers, actors who may call or cancel meetings.
2. **The text, clause by clause** – purpose (Art 2), meetings, notice, quorum,
   deemed resignation (Art 3), composition and terms (Art 4), officers
   (Art 5), committees (Art 6), staff (Art 7), fiscal year (Art 8), rules of
   order (Art 9) and amendment (Art 10).
3. **Statements and proofs.**

Findings stated as theorems rather than settled silently:
* Art 3 says regular meetings are on "the fourth Thursday of every other month,
  with the exception of July and November", but then lists January, March,
  May, **August**, **October** and December. Every other month from January
  is Jan/Mar/May/Jul/Sep/Nov; the list is not that pattern minus July and
  November (`meeting_list_not_every_other_month`), and the gap from May to
  August is three months (`may_to_august_gap`).
* Art 3: "the act of a majority of the members at any meeting" reads either as
  a majority of all 15 members or of those present; the readings differ on a
  bare quorum (`act_readings_differ`).
* Art 3: notice "posted for at least 72 hours" can fall short of Gov't Code
  § 551.043(a)'s "three business days" over a weekend
  (`seventy_two_hours_short_of_three_business_days`).
* Art 4: 15 members, 3-year terms, no more than 5 ending in any one year forces
  exactly 5 expirations every year (`stagger_forces_five_each_year`).
* Art 5: officers serve 2-year terms but are elected at every annual (October)
  meeting (`annual_election_two_year_term`); the President/Vice President
  test "served on the Board for at least one year" is implied by "served as an
  officer for at least one term" (`one_year_rule_redundant`); filling an
  officer vacancy needs 8 votes while a regular election can carry with 5
  (`vacancy_needs_more_votes_than_election`).
* Art 5's "Article 3, Part F" names a lettered part that Article 3 does not
  have; read as its sixth paragraph, it is the deemed-resignation rule
  (`part_F_is_absence_rule`), a choice.
* Art 6: the Executive Committee meets monthly "in advance of the full Board
  meeting", but the Board meets in only six months; six Executive Committee
  meetings precede no Board meeting (`ec_meetings_without_board_meeting`).
* Art 10: written notice of proposed changes "given within 30 days of such
  meeting" sets no minimum lead time; notice on the day of the meeting
  satisfies it (`amendment_notice_no_minimum`).
* Art 3 states "the election of officers shall take place at the October
  meeting" twice, the second time "Beginning FY2022"; the two agree.

Not modelled: the contents of the March 2002 Agreement (not in the data), the
contents of the conflict-of-interest statement. This is a reading aid, not
legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsResourcesChildrenAdults

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- Art 5: the officers. -/
inductive Office where
  | president | vicePresident | secretary | treasurer
  deriving DecidableEq, Repr

/-- Who acts under these bylaws. -/
inductive Actor where
  | executiveCommittee | president | vicePresident | presidentDesignee
  | board | member | commissionersCourt | executiveDirector
  deriving DecidableEq, Repr

/-- Art 2: what the Board is responsible for. -/
inductive Responsibility where
  /-- (a) the protective services program for children and adults, as set by
  the March 2002 Agreement with the Department of Human Services (now Family
  and Protective Services), succeeding agreements and statutes. -/
  | protectiveServices
  /-- (b) administrative responsibility for the Harris County Guardianship
  Program. -/
  | guardianshipProgram
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Arts 1, 2: name and purpose -/

/-- Art 1. -/
def name : String := "Harris County Resources for Children and Adults Board"

/-- Art 2: the Board's two responsibilities. -/
def responsibilities : List Responsibility := [.protectiveServices, .guardianshipProgram]

/-! ### Art 3: meetings -/

/-- Art 3 ¶1: the listed meeting months (January, March, May, August, October,
December). -/
def meetingMonths : List Nat := [1, 3, 5, 8, 10, 12]

/-- Art 3 ¶1: "every other month" counted from January. -/
def everyOtherMonth : List Nat := [1, 3, 5, 7, 9, 11]

/-- Art 3 ¶1: "with the exception of July and November, when no meetings are
scheduled". -/
def noMeetingMonths : List Nat := [7, 11]

/-- Art 3 ¶1: which Thursday of `month` the regular meeting falls on: the
first in December, otherwise the fourth. -/
def meetingThursday (month : Nat) : Nat := if month = 12 then 1 else 4

/-- Art 3 ¶1: the Executive Committee schedules Board meetings and "may, in its
sole discretion, cancel or re-schedule any meeting". -/
def mayScheduleOrCancel (a : Actor) : Bool := a == .executiveCommittee

/-- Art 3 ¶1: who may designate a meeting place other than headquarters: the
Executive Committee, the President, or the Vice President in the President's
absence. -/
def mayDesignatePlace (a : Actor) (presidentAbsent : Bool) : Bool :=
  a == .executiveCommittee || a == .president || (a == .vicePresident && presidentAbsent)

/-- Art 3 ¶2: a special meeting, at the request of any member, is called by the
Executive Committee *and* the President (or, if the President is absent or
disabled, the Vice President). -/
def specialMeetingCalled (memberRequested ecCalls presidentCalls vpCalls
    presidentUnavailable : Bool) : Bool :=
  memberRequested && ecCalls && (if presidentUnavailable then vpCalls else presidentCalls)

/-- Art 3 ¶3: the Annual Meeting (officer election) is the October meeting. -/
def annualMeetingMonth : Nat := 10

/-- Art 3 ¶3: if no election is held at the Annual Meeting it is held "at the next
regularly scheduled meeting"; officers hold over until then. Returns the month
of election. -/
def electionMonth (heldAtAnnual : Bool) : Nat :=
  if heldAtAnnual then annualMeetingMonth
  else (meetingMonths.filter (· > annualMeetingMonth)).headD annualMeetingMonth

/-- Art 3 ¶4: notice of Board meetings "posted for at least 72 hours preceding
the meeting". -/
def noticeOk (hoursPosted : Nat) : Bool := 72 ≤ hoursPosted

/-- Gov't Code § 551.043(a): notice posted "for at least three business days
before the scheduled date of the meeting". -/
def toma551043 (businessDaysPosted : Nat) : Bool := 3 ≤ businessDaysPosted

/-- Art 4 ¶2 with Art 3 ¶5: fifteen members, a majority constitutes a quorum. -/
def members : Nat := 15

/-- Art 3 ¶5: quorum. -/
def hasQuorum (present : Nat) : Bool := present ≥ majorityOf members

/-- Art 3 ¶5, reading (i): "the act of a majority of the members" = a majority of
all fifteen. -/
def actOfBoardAllMembers (present yes : Nat) : Bool :=
  hasQuorum present && carries yes members

/-- Art 3 ¶5, reading (ii): a majority of the members present. -/
def actOfBoardPresent (present yes : Nat) : Bool :=
  hasQuorum present && carries yes present

/-- Art 3 ¶6: a member with 50% or more absences from regular meetings in any
consecutive twelve months, or three consecutive absences, is deemed to have
resigned. -/
def deemedResigned (absentIn12 heldIn12 consecutiveAbsences : Nat) : Bool :=
  absentAtLeastPct absentIn12 heldIn12 50 || consecutiveAbsences ≥ 3

/-- Art 3 ¶6: the deemed resignation takes effect only on confirmation by the
Executive Committee, as of the date of confirmation (`some day`). -/
def resignationEffective (deemed : Bool) (confirmedOn : Option Nat) : Option Nat :=
  if deemed then confirmedOn else none

/-- Art 3, its paragraphs in order (for the "Part F" cross-reference in Art 5). -/
def art3Paragraphs : List String :=
  ["regular meetings", "special meetings", "election of officers", "notice",
   "quorum and act of the Board", "deemed resignation for absences"]

/-! ### Art 4: Board of Directors -/

/-- Art 4 ¶1: the source of the Board's powers: the March 2002 Agreement,
succeeding agreements, statutes, "and as directed by Harris County
Commissioners Court". -/
def powersDirectedBy (a : Actor) : Bool := a == .commissionersCourt

/-- Art 4: the Board as a `Body`. `youth` is the number of youth ex-officio
non-voting members the Board "may include" (Art 4 ¶6); the text fixes no
number and does not say who appoints them, only that they are "recommended
through the Youth Services Division". -/
def body (youth : Nat := 0) : Body where
  name := name
  seats := [⟨members, .commissionersCourt, true⟩,
            ⟨youth, .other "not stated; recommended through the Youth Services Division", false⟩]
  termYears := some 3
  quorum := .majorityOfSeats
  officers := ["President", "Vice President", "Secretary", "Treasurer"]

/-- Art 4 ¶3: "the term of no more than five (5) members of the Board shall end
in any one year". -/
def maxTermsEndingPerYear : Nat := 5

/-- Art 4 ¶4: on a vacancy (death, resignation, excessive absences or otherwise)
the Board asks Commissioners Court to appoint a successor for the unexpired
term; returns the successor's term length in the same unit as its inputs. -/
def successorTerm (termLength elapsed : Nat) : Nat := termLength - elapsed

/-- Art 4 ¶5: reappointment is at the discretion of Commissioners Court. -/
def mayReappoint (a : Actor) : Bool := a == .commissionersCourt

/-! ### Art 5: officers -/

/-- Art 5 ¶2: officers are elected by "a majority of the Board members present". -/
def electsOfficer (present yes : Nat) : Bool := hasQuorum present && carries yes present

/-- Art 5 ¶2: officer term, years. -/
def officerTermYears : Nat := 2

/-- Art 5 ¶2: eligibility for President or Vice President: at least one year on
the Board before the election and at least one term as an officer. -/
def eligibleForPresident (yearsOnBoard officerTermsServed : Nat) : Bool :=
  yearsOnBoard ≥ 1 && officerTermsServed ≥ 1

/-- Art 5 ¶3: removal of an officer by "the majority of the Board" (all 15). -/
def removesOfficer (yes : Nat) : Bool := carries yes members

/-- Art 5 ¶3: filling an office vacancy at the next Board meeting by "a majority
of the Board members". -/
def fillsOfficerVacancy (yes : Nat) : Bool := carries yes members

/-- Art 5 ¶4: only the President or the President's designee speaks publicly
for the Board. -/
def maySpeakForBoard (a : Actor) : Bool := a == .president || a == .presidentDesignee

/-- Art 5 ¶¶5–6: the presiding officer: the President, or the Vice President in
the President's absence or disability. -/
def presides (presidentAvailable : Bool) : Office :=
  if presidentAvailable then .president else .vicePresident

/-- Art 5 ¶¶7–8: the Secretary is responsible for the minutes; the Treasurer
has the duties the Board designates. -/
def keepsMinutes : Office := .secretary

/-- Art 5 ¶¶9–10: what each member must do at the Annual Meeting: a Fiscal and
Professional Conflict of Interest Statement, and a signed acknowledgment that
membership is subject to "Article 3, Part F". -/
structure AnnualFilings where
  conflictStatement : Bool
  partFAcknowledgment : Bool
  deriving DecidableEq, Repr

def annualFilingsComplete (f : AnnualFilings) : Bool :=
  f.conflictStatement && f.partFAcknowledgment

/-! ### Art 6: committees -/

/-- Art 6 ¶2: Executive Committee size: President, Vice President, Secretary,
Treasurer, Immediate Past President, and the chair of every standing
committee (`standing` of them; overlap of persons is not addressed). -/
def executiveCommitteeSeats (standing : Nat) : Nat := 5 + standing

/-- Art 6 ¶2: who chairs the Executive Committee. -/
def ecChair (presidentPresent vpPresent : Bool) : Actor :=
  if presidentPresent then .president else if vpPresent then .vicePresident else .presidentDesignee

/-- Art 6 ¶2: Executive Committee meetings per year ("shall meet monthly"). -/
def ecMeetingsPerYear : Nat := 12

/-- Art 6 ¶2: an Executive Committee action takes effect only on approval by
the full Board. -/
def ecActionEffective (boardApproved : Bool) : Bool := boardApproved

/-- Art 6 ¶3: standing committee members and chairs are appointed by the
President annually within 30 days after election. -/
def standingAppointmentsTimely (daysAfterElection : Nat) : Bool := daysAfterElection ≤ 30

/-- Art 6 ¶1, ¶4: standing committees are designated by the Executive
Committee; ad hoc committees may be appointed by the President. -/
def mayCreate (standing : Bool) (a : Actor) : Bool :=
  if standing then a == .executiveCommittee else a == .president

/-! ### Art 7: staff -/

/-- Art 7 ¶1: the Board selects the Executive Director. -/
def selectsExecutiveDirector : Actor := .board

/-- Art 7 ¶¶2–4: staff are Harris County employees, supervised by the Executive
Director (the highest administrative officer under Hum. Res. Code
§ 152.1073), and subject to county compensation and personnel policy. -/
structure Staffing where
  countyEmployees : Bool := true
  supervisor : Actor := .executiveDirector
  countyPersonnelPolicy : Bool := true
  deriving DecidableEq, Repr

def staffing : Staffing := {}

/-- Art 7 ¶5: reports the Executive Director owes: an annual budget and monthly
activity reports with monthly and year-to-date expenditures. -/
def edReportsPerYear : Nat := 1 + 12

/-- Art 7 ¶6: meetings the Executive Director attends in person: monthly
Executive Committee meetings and full Board meetings; committee meetings may be
attended by a representative. -/
def edMaySendRepresentative (committeeMeeting : Bool) : Bool := committeeMeeting

/-- Art 7 ¶7: the Board evaluates the Executive Director annually, including
success in meeting goals the Board set. -/
def evaluationsPerYear : Nat := 1

/-! ### Arts 8–10 -/

/-- Art 8: from 2022 the fiscal year runs October 1 – September 30; month the
fiscal year starts. -/
def fiscalYearStartMonth : Nat := 10

/-- Art 9: the parliamentary authority. -/
def rulesOfOrder : String := "Robert's Rules of Order, Revised"

/-- Art 10: an amendment needs a majority of the entire Board (all 15), at a
meeting called for the purpose, with written notice of the proposed changes
"given within 30 days of such meeting". `noticeDaysBefore` = days from the
notice to the meeting (0 = same day). Reading: "within" sets only an outer
limit. -/
def amendmentAdopted (yes : Nat) (calledForPurpose : Bool) (noticeDaysBefore : Nat) : Bool :=
  carries yes members && calledForPurpose && noticeDaysBefore ≤ 30

/-! ## 3. Statements and proofs -/

theorem meeting_list_not_every_other_month :
    everyOtherMonth.filter (· ∉ noMeetingMonths) ≠ meetingMonths := by decide

theorem may_to_august_gap : 8 - 5 = 3 ∧ 8 ∉ everyOtherMonth ∧ 10 ∉ everyOtherMonth := by decide

theorem six_regular_meetings : meetingMonths.length = 6 := rfl

theorem fallback_election_is_december : electionMonth false = 12 := rfl

theorem quorum_is_eight : majorityOf members = 8 := rfl

/-- With 8 present and 5 voting yes, reading (ii) carries and reading (i) does not. -/
theorem act_readings_differ :
    actOfBoardPresent 8 5 = true ∧ actOfBoardAllMembers 8 5 = false := by decide

/-- A notice posted Friday 9 a.m. for a Monday 9 a.m. meeting has 72 hours but
one business day (Friday). -/
theorem seventy_two_hours_short_of_three_business_days :
    noticeOk 72 = true ∧ toma551043 1 = false := by decide

/-- With six regular meetings in twelve months, three absences already meet the
50% test, consecutive or not. -/
theorem three_of_six_resigns : deemedResigned 3 6 0 = true := by decide

theorem no_effect_without_confirmation (d : Bool) : resignationEffective d none = none := by
  cases d <;> rfl

theorem stagger_feasible : canStagger members 3 maxTermsEndingPerYear = true := rfl

/-- 15 three-year terms with at most 5 ending in each year of the cycle: every
year has exactly 5. -/
theorem stagger_forces_five_each_year (a b c : Nat)
    (ha : a ≤ maxTermsEndingPerYear) (hb : b ≤ maxTermsEndingPerYear)
    (hc : c ≤ maxTermsEndingPerYear) (h : a + b + c = members) :
    a = 5 ∧ b = 5 ∧ c = 5 := by
  unfold maxTermsEndingPerYear at *; unfold members at h; omega

theorem youth_do_not_change_quorum (y : Nat) : (body y).votingSeats = 15 := by
  simp [body, Body.votingSeats, members]

/-- An officer elected at the October meeting of year `y` serves to `y + 2`,
past the next year's Annual Meeting, at which Art 3 ¶3 again calls for "the
election of officers". -/
theorem annual_election_two_year_term (y : Nat) : y + officerTermYears > y + 1 := by
  unfold officerTermYears; omega

/-- If every officer term served was on the Board (each term two years), the
one-year-on-the-Board test adds nothing. -/
theorem one_year_rule_redundant (years terms : Nat) (h : years ≥ officerTermYears * terms) :
    eligibleForPresident years terms = (terms ≥ 1 : Bool) := by
  unfold eligibleForPresident officerTermYears at *
  by_cases ht : terms ≥ 1
  · have : years ≥ 1 := by omega
    simp [ht, this]
  · simp [ht]

theorem vacancy_needs_more_votes_than_election :
    electsOfficer 8 5 = true ∧ fillsOfficerVacancy 5 = false ∧ fillsOfficerVacancy 8 = true := by
  decide

theorem part_F_is_absence_rule :
    art3Paragraphs[5]? = some "deemed resignation for absences" := rfl

theorem ec_meetings_without_board_meeting :
    ecMeetingsPerYear - meetingMonths.length = 6 := rfl

theorem amendment_notice_no_minimum : amendmentAdopted 8 true 0 = true := by decide

theorem amendment_needs_eight : amendmentAdopted 7 true 10 = false := by decide

example : specialMeetingCalled true true false true true = true := rfl
example : specialMeetingCalled true true false true false = false := rfl
example : mayScheduleOrCancel .president = false := rfl
example : executiveCommitteeSeats 3 = 8 := rfl
example : standingAppointmentsTimely 31 = false := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "ARTICLE_1_NAME"), (3, "ARTICLE_2_PURPOSE"), (3, "ARTICLE_3_MEETINGS"),
   (3, "ARTICLE_4_BOARD_OF_DIRECTORS"), (3, "ARTICLE_5_OFFICERS_OF_THE_BOARD"),
   (3, "ARTICLE_6_COMMITTEES"), (3, "ARTICLE_7_STAFF"),
   (3, "ARTICLE_8_FISCAL_YEAR_OF_AGENCY"), (3, "ARTICLE_9_RULES_OF_ORDER"),
   (3, "ARTICLE_10_AMENDMENTS_TO_BYLAWS")]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.FA, "264.005"), (.HR, "152.1073"), (.GV, "551.043")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsResourcesChildrenAdults
