import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Public Defender Board

The Board's *Procedural Guidelines* (adopted by the Board June 23, 2011; the
Board created by Order of Commissioners Court of September 14, 2010), under
Code of Criminal Procedure arts. 26.044 and 26.045. Written from the text in
`data/derived/harris/text.jsonl`:

1. **Types** – seat classes, a meeting, a committee.
2. **The text, clause by clause** – purpose, composition, duties, alternates,
   vacancies, officers, terms, meetings, agendas, quorum, decisions, committees,
   the Chief Public Defender and modification of the guidelines.
3. **Statements and proofs.**

Periods are in days (agenda deadlines) or years (terms).

Findings stated as theorems rather than settled silently:
* *Members* lists 15 seats; the quorum of eight is exactly a majority
  (`quorum_is_majority`).
* *Members* says the eight bar and community seats are "selected by the
  individual members of Commissioners Court"; the Court has five members, and
  eight seats cannot be split evenly among five (`eight_not_split_by_five`).
  The same clause opens "chosen by the Court", a second appointer.
* *Meeting Agendas* sets item deadlines "prior to Council Meetings" – the word
  "Council" is carried over from another body's text; read here as Board
  meetings.
* *Meeting Agendas*: items are due 14 days before a meeting and agendas go out
  7 days before it, but *Special Meetings* sets no notice at all, so a special
  meeting called on short notice cannot meet the agenda clock
  (`special_meeting_short_notice_breaks_agenda_clock`).
* *Modification*: "at least eight Board members" equals the quorum, so at a
  meeting with only a quorum a modification needs unanimity
  (`modification_at_bare_quorum_is_unanimous`), while ordinary decisions need
  only five of those eight (`ordinary_decision_at_bare_quorum`).
* *Alternates* have no vote; whether they count toward the quorum is not said
  (`alternatesCountForQuorum` is a named choice: they do not).
* Dates: the guidelines say "adopted ... June 23, 2011"; the closing line says
  "Adopted September 14, 2010 August 27, 2013" – three dates for one document.

Not modelled: the content of the Chief Public Defender's reports. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsPublicDefender

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- The seat classes of *Members*. -/
inductive Seat where
  | commissioner
  | adminJudgeCriminalTrialDivision
  | juvenileDistrictJudge
  | presidingJudgeCountyCriminalCourts
  | courtAdministratorCriminalTrialDivision
  | courtManagerCountyCriminalCourts
  /-- "persons selected by the individual members of Commissioners Court
  representing the bar and the community". -/
  | barOrCommunity
  deriving DecidableEq, Repr

/-- A meeting as far as the agenda clock is concerned. Days before the meeting. -/
structure Meeting where
  special : Bool
  /-- Days of notice given when the meeting was called or scheduled. -/
  noticeDays : Nat
  /-- Days before the meeting an agenda item reached the Chair. -/
  itemSubmittedDays : Nat
  /-- Days before the meeting the agenda reached the members. -/
  agendaDistributedDays : Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- *Name, Authority and Purpose*: the Board was created by Order of
September 14, 2010 "to recommend the selection of the Chief Defender ... and
thereafter monitor the office's progress". -/
inductive Purpose where
  | recommendChiefDefender
  | monitorOffice
  deriving DecidableEq, Repr

def purposes : List Purpose := [.recommendChiefDefender, .monitorOffice]

/-- *Members*: how many seats of each class. -/
def seatCount : Seat → Nat
  | .commissioner => 2
  | .barOrCommunity => 8
  | _ => 1

def allSeatKinds : List Seat :=
  [.commissioner, .adminJudgeCriminalTrialDivision, .juvenileDistrictJudge,
   .presidingJudgeCountyCriminalCourts, .courtAdministratorCriminalTrialDivision,
   .courtManagerCountyCriminalCourts, .barOrCommunity]

/-- *Members*: who appoints each class. Every seat is "chosen by the Court";
the bar and community seats are "selected by the individual members". -/
def appointer : Seat → Appointer
  | .barOrCommunity => .commissioner
  | _ => .commissionersCourt

/-- The Board as a `Body`. *Term of Office*: office holders sit while in
office; the bar and community members serve four-year terms. *Quorum*: eight. -/
def board : Body where
  name := "Harris County Public Defender Board"
  seats := allSeatKinds.map fun s => { count := seatCount s, appointedBy := appointer s }
  termYears := some 4
  quorum := .fixed 8
  officers := ["Chair", "Vice-Chair"]

/-- *Member Duties*: perform duties, including committee duties, "with care
and in good faith, supporting the Purpose of the Board". -/
def dutyMet (withCare goodFaith supportsPurpose : Bool) : Bool :=
  withCare && goodFaith && supportsPurpose

/-- *Alternates*: an absent member "may send a knowledgeable alternate"; the
alternate "will not have voting authority". -/
def alternateMayVote : Bool := false

/-- Choice the text leaves open: alternates are not counted toward the
quorum (they are not members). -/
def alternatesCountForQuorum : Bool := false

/-- *Vacancies*: filled by Commissioners Court, whatever the cause. -/
def vacancyFilledBy : Appointer := .commissionersCourt

/-- *Officers*: Chair and Vice-Chair. -/
def officers : List String := ["Chair", "Vice-Chair"]

/-- *Powers and Duties*: the Chair's responsibilities; the Vice-Chair acts in
the Chair's absence. -/
inductive ChairDuty where
  | preside | keepInformed | setAgenda | appointCommittees
  deriving DecidableEq, Repr

/-- Who presides: the Chair, or the Vice-Chair in the Chair's absence. -/
def presiding (chairPresent : Bool) : String :=
  if chairPresent then "Chair" else "Vice-Chair"

/-- *Term of Office*: office-holder members sit "while serving in their
respective offices"; members chosen by individual Commissioners serve
"staggered four-year terms", initial lengths "established by lottery".
`none` = tied to the office. -/
def termYears : Seat → Option Nat
  | .barOrCommunity => some 4
  | _ => none

/-- *Regular Meetings*: "at least quarterly", "scheduled at least one month in
advance". `gapMonths` is the longest gap between meetings in months. -/
def regularMeetingsOk (gapMonths scheduledMonthsAhead : Nat) : Bool :=
  gapMonths ≤ 3 && scheduledMonthsAhead ≥ 1

/-- *Special Meetings*: called by the Chair or by majority vote of the
members (15 seats). -/
def mayCallSpecial (byChair : Bool) (votesFor : Nat) : Bool :=
  byChair || carries votesFor board.votingSeats

/-- *Meeting Agendas*: items may be submitted by any Board member or the
Chief Defender. -/
def maySubmitItem (isMember isChiefDefender : Bool) : Bool := isMember || isChiefDefender

/-- *Meeting Agendas*: items reach the Chair "at least 14 days prior";
agendas reach members "at least seven days prior" to a regular or special
meeting. -/
def agendaClockOk (m : Meeting) : Bool :=
  m.itemSubmittedDays ≥ 14 && m.agendaDistributedDays ≥ 7

/-- *Quorum*: "Eight members of the Board constitute a quorum". -/
def quorum : Nat := 8

def hasQuorum (present : Nat) : Bool := present ≥ quorum

/-- *Council Decisions*: "majority vote of Board members present at a
scheduled Board Meeting" (with a quorum). -/
def decides (present yes : Nat) : Bool := hasQuorum present && carries yes present

/-- *Meeting Attendees*: meetings are subject to the Open Meetings Act;
members may invite staff or committee members; stakeholders may be invited by
agenda item. -/
def openMeetingsActApplies : Bool := true

/-- *Establishment*: committees are established by the Chair; anyone may
recommend one. -/
def committeeEstablishedBy : String := "Chair"

/-- *Members* (committees): a Committee Chair appointed by the Board Chair
and "at least two Board Members". Whether the Committee Chair must be a Board
member is not said; the count is of the other Board members. -/
structure Committee where
  chairAppointedByBoardChair : Bool
  boardMembers : Nat
  deriving DecidableEq, Repr

def committeeOk (c : Committee) : Bool := c.chairAppointedByBoardChair && c.boardMembers ≥ 2

/-- *Committee Chair's Powers and Duties*: hold meetings as needed; set the
agenda, preside, and see that minutes record actions, motions and votes;
develop action plans with assigned responsibility and target dates. -/
structure CommitteeMinutes where
  actions : Bool
  motions : Bool
  votes : Bool
  deriving DecidableEq, Repr

def minutesComplete (m : CommitteeMinutes) : Bool := m.actions && m.motions && m.votes

structure ActionPlan where
  assignsResponsibility : Bool
  targetDates : Bool
  deriving DecidableEq, Repr

def actionPlanOk (p : ActionPlan) : Bool := p.assignsResponsibility && p.targetDates

/-- *Chief Public Defender*: a county department head "selected by
Commissioner's Court upon recommendation of the Board". -/
def chiefSelected (boardRecommended courtSelected : Bool) : Bool :=
  boardRecommended && courtSelected

/-- *Chief Public Defender*: the listed duties. -/
inductive ChiefDuty where
  | setAgendasWithChair | attendAllMeetings | reportProgressAndBudget
  | coordinateReports | maintainFiles | research | developTraining
  deriving DecidableEq, Repr

def chiefDuties : List ChiefDuty :=
  [.setAgendasWithChair, .attendAllMeetings, .reportProgressAndBudget,
   .coordinateReports, .maintainFiles, .research, .developTraining]

/-- *Modification of Procedural Guidelines*: at a regular meeting, "agreement
of at least eight Board members", the modification "previously submitted in
writing to all Board members". -/
def mayModify (regularMeeting submittedInWriting : Bool) (agree : Nat) : Bool :=
  regularMeeting && submittedInWriting && agree ≥ 8

/-- *Modification*: the Chair reviews the guidelines "at least every two
years". `yearsSinceReview` in years. -/
def reviewCurrent (yearsSinceReview : Nat) : Bool := yearsSinceReview ≤ 2

/-! ## 3. Statements -/

theorem total_seats : board.votingSeats = 15 := by decide

theorem quorum_is_majority : quorum = majorityOf board.votingSeats := by decide

/-- Eight seats split among five individual Commissioners: not evenly. -/
theorem eight_not_split_by_five : seatCount .barOrCommunity % 5 ≠ 0 := by decide

theorem modification_at_bare_quorum_is_unanimous (agree : Nat)
    (h : mayModify true true agree = true) (hle : agree ≤ quorum) : agree = quorum := by
  simp [mayModify, quorum] at *; omega

theorem ordinary_decision_at_bare_quorum : decides 8 5 = true := by decide

/-- A special meeting called on less than 14 days' notice cannot have taken
items 14 days ahead (items cannot be due before the meeting exists). -/
theorem special_meeting_short_notice_breaks_agenda_clock (m : Meeting)
    (hn : m.noticeDays < 14) (hi : m.itemSubmittedDays ≤ m.noticeDays) :
    agendaClockOk m = false := by
  simp [agendaClockOk]; omega

theorem alternate_cannot_vote : alternateMayVote = false := rfl

example : regularMeetingsOk 3 1 = true := rfl
example : regularMeetingsOk 4 1 = false := rfl
example : committeeOk ⟨true, 2⟩ = true := rfl
example : presiding false = "Vice-Chair" := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "Name,_Authority_And_Purpose"), (3, "Members"), (3, "Member_Duties"),
   (3, "Alternates"), (3, "Vacancies"), (3, "Officers"), (3, "Powers_And_Duties"),
   (3, "Term_Of_Office"), (3, "Regular_Meetings"), (3, "Special_Meetings"),
   (3, "Meeting_Agendas"), (3, "Quorum"), (3, "Council_Decisions"),
   (3, "Meeting_Attendees"), (3, "Establishment"), (3, "*Members"),
   (3, "Committee_Chair's_Powers_And_Duties"), (3, "Chief_Public_Defender"),
   (3, "Modification_Of_Procedural_Guidelines")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.CR, "26.044"), (.CR, "26.045")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsPublicDefender
