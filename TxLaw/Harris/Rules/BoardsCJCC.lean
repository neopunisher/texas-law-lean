import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Criminal Justice Coordinating Council

The Bylaws of the Harris County Criminal Justice Coordinating Council (created
by Order of July 14, 2009; bylaws adopted March 26, 2019, amended April 9,
2019), with the Appendix on data for regular reporting. Written from the text
in `data/derived/harris/text.jsonl`:

1. **Types** – seats, meetings, years, decision points.
2. **The text, clause by clause** – purpose, membership and appointment,
   duties, alternates, officers and their election and vacancies, meetings,
   notice and agendas, quorum, decisions, reporting (annual report,
   evaluations, regular data), committees, staff, modification, appendix.
3. **Statements and proofs.**

Periods in days, hours, business days or months as each clause states them.

Findings stated as theorems rather than settled silently:
* *Voting Members* lists 30 entries and 34 seats (five Commissioners Court
  seats) (`voting_seats`).
* *Quorum*: "Fifty percent plus one" equals a majority for an even count (34)
  but asks for more than a majority for an odd count, e.g. 33 after a seat is
  dropped (`fifty_plus_one_vs_majority`).
* *Member Nomination Procedures*: only asterisked seats are "appointed by the
  majority of Commissioners Court"; the defense bar, Mayors' and Councils'
  Association, professor, two non-profit and constable seats carry no asterisk
  and no named appointer (`unappointed_seats`).
* *Voting Members* note: a member with a possible financial interest "must
  resign effective immediately" – ex officio office holders (DA, Sheriff...)
  hold their seat by office, so resignation is not theirs to give in the same
  sense; recorded, not proved.
* *Officers Election*: nominations at the first January meeting, election at
  the *following* meeting, yet terms "begin in January" – unless January has
  two meetings the term begins before the election (`term_starts_before_election`).
* *Special Meetings* may be called on 72 hours' notice, but agenda items are
  due 7 days ahead and materials 3 business days ahead: a 72-hour special
  meeting cannot meet the item clock (`special_meeting_breaks_item_clock`).
* *Procedure* says Robert's Rules "shall govern the Committee" – the Council
  is meant (wrong body name, copied text).
* *Committee Officers Nomination*: a chair by "majority vote of the Council as
  a whole" – read as a majority of all 34 voting seats, stricter than the
  majority-of-present rule for other decisions (`committee_chair_stricter`).
* *Modification*: "at least 60 percent of the Council's voting members" is 21
  of 34 (`modification_threshold`), and needs Commissioners Court approval at
  its next convening.
* *Regular Reporting*: monthly website posting satisfies the every-other-month
  report rule (`monthly_satisfies_bimonthly`).
* *Service Evaluation*: "Every other year starting in 2020" – 2020, 2022, ...
  (`service_eval_years`).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsCJCC

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- The voting seats of *Voting Members*, in the order listed. -/
inductive Seat where
  | districtAttorney | countyAttorney | sheriff | districtClerk
  | adminJudgeDistrictCourts | adminJudgeCriminalTrialDivision | juvenileDivisionJudge
  | presidingJudgeCountyCriminalCourts | adminJudgeStatutoryCountyCourts
  | presidingJudgeJusticeCourts
  | commissionersCourtMember
  | mayorOfHouston | mayorsCouncilsAssociationRep | hpdChief | chiefPublicDefender
  | cscdDirector | juvenileProbationDirector | pretrialServicesDirector
  | defenseBarRep | harrisCenterDirector | publicHealthDirector
  | communityServicesDirectorOrAppointee
  | victimRightsExpert | immigrationExpert | professor | sobrietyTreatmentExpert
  | nonprofitResearchMember | nonprofitCommunityMember | impactedCommunityRep
  | constableRep
  deriving DecidableEq, Repr

def allSeats : List Seat :=
  [.districtAttorney, .countyAttorney, .sheriff, .districtClerk,
   .adminJudgeDistrictCourts, .adminJudgeCriminalTrialDivision, .juvenileDivisionJudge,
   .presidingJudgeCountyCriminalCourts, .adminJudgeStatutoryCountyCourts,
   .presidingJudgeJusticeCourts, .commissionersCourtMember,
   .mayorOfHouston, .mayorsCouncilsAssociationRep, .hpdChief, .chiefPublicDefender,
   .cscdDirector, .juvenileProbationDirector, .pretrialServicesDirector,
   .defenseBarRep, .harrisCenterDirector, .publicHealthDirector,
   .communityServicesDirectorOrAppointee,
   .victimRightsExpert, .immigrationExpert, .professor, .sobrietyTreatmentExpert,
   .nonprofitResearchMember, .nonprofitCommunityMember, .impactedCommunityRep,
   .constableRep]

/-- The eight decision points of the Appendix. -/
inductive DecisionPoint where
  | preArrest | arrest | charge | assignmentOfCounsel | pretrialRelease
  | caseProcessing | dispositionSentencing | postConviction
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- *Name, Authority, and Purpose*: created by Order of July 14, 2009; the
Council develops and recommends policies and practices, collects and evaluates
local criminal justice data, and facilitates collaboration. -/
inductive Function where
  | recommendPolicies | collectAndEvaluateData | facilitateCollaboration
  deriving DecidableEq, Repr

def functions : List Function := [.recommendPolicies, .collectAndEvaluateData, .facilitateCollaboration]

/-- *Membership*: all members approach the Council with "a commitment to best
practices in criminal justice, and a commitment to racial and gender equity". -/
def memberCommitmentMet (bestPractices equity : Bool) : Bool := bestPractices && equity

/-- *Voting Members*: seats per entry (five Commissioners Court members). -/
def seatCount : Seat → Nat
  | .commissionersCourtMember => 5
  | _ => 1

/-- *Voting Members* note: a member "with a possible personal financial
interest over which the Council may have oversight must resign effective
immediately". -/
def mustResign (possibleFinancialInterestUnderOversight : Bool) : Bool :=
  possibleFinancialInterestUnderOversight

/-- *Non-Voting Members*: the Houston Health Department Director. -/
def nonVotingCount : Nat := 1

/-- The asterisked seats. -/
def asterisked : Seat → Bool
  | .victimRightsExpert | .immigrationExpert | .sobrietyTreatmentExpert
  | .impactedCommunityRep => true
  | _ => false

/-- Seats whose holder is fixed by office (no appointment needed). -/
def byOffice : Seat → Bool
  | .defenseBarRep | .mayorsCouncilsAssociationRep | .professor
  | .nonprofitResearchMember | .nonprofitCommunityMember | .constableRep
  | .victimRightsExpert | .immigrationExpert | .sobrietyTreatmentExpert
  | .impactedCommunityRep => false
  | _ => true

/-- *Member Nomination Procedures*: asterisked seats are "appointed by the
majority of Commissioners Court". The Community Services seat names its own
appointer (the Director). `none` = the text names no appointer. -/
def appointer : Seat → Option Appointer
  | .communityServicesDirectorOrAppointee => some (.other "Director of Community Services")
  | s => if asterisked s then some .commissionersCourt
         else if byOffice s then some .exOfficio else none

/-- The seat class for a listed seat (`other "unstated"` where no appointer
is named). -/
def seatsOf (s : Seat) : Seats :=
  { count := seatCount s, appointedBy := (appointer s).getD (.other "unstated") }

/-- The Council as a `Body`. -/
def council : Body where
  name := "Harris County Criminal Justice Coordinating Council"
  seats := allSeats.map seatsOf ++
    [{ count := nonVotingCount, appointedBy := .exOfficio, voting := false }]
  termYears := none
  quorum := .majorityOfSeats
  officers := ["Chair", "Vice-Chair"]

/-- *Member Duties*: with care and in good faith, supporting the purpose. -/
def dutyMet (withCare goodFaith supportsPurpose : Bool) : Bool :=
  withCare && goodFaith && supportsPurpose

/-- *Alternates*: may attend for an absent member; no vote. -/
def alternateMayVote : Bool := false

/-- *Officers*: a Chair and Vice-Chair. *Officers Powers and Duties*: the
Chair presides, informs, sets agendas; the Vice-Chair acts in the Chair's
absence and presides during a Chair vacancy until an election. -/
def presiding (chairPresent chairVacant : Bool) : String :=
  if chairPresent && !chairVacant then "Chair" else "Vice-Chair"

/-- *Officers Nomination Procedures*: any member may nominate any member;
nominations at the first full January meeting, or whenever a majority of the
whole calls for them. -/
def nominationsOpen (firstJanuaryMeeting : Bool) (votesToCall : Nat) : Bool :=
  firstJanuaryMeeting || carries votesToCall council.votingSeats

/-- *Officers Election, Term of Office*: elected "by majority vote of the
Council members present at the meeting following the meeting at which
nominations are made"; one-year terms beginning in January; unlimited
re-election. Meetings numbered in order. -/
def electionValid (nominationMeeting electionMeeting present yes : Nat) : Bool :=
  electionMeeting == nominationMeeting + 1 && carries yes present

def termMonths : Nat := 12
def termLimit : Option Nat := none

/-- *Officers Vacancies*: filled by the same procedure, nominations at the
next meeting; the new officer serves the rest of the term. Months. -/
def successorTermMonths (monthsServedByPredecessor : Nat) : Nat :=
  termMonths - monthsServedByPredecessor

/-- *Procedure*: Robert's Rules govern where applicable and consistent with
the bylaws and special rules. -/
def robertsRulesGovern (applicable consistent : Bool) : Bool := applicable && consistent

/-- *Regular Meetings*: scheduled "at least 10 days in advance". Days. -/
def regularScheduledOk (daysAhead : Nat) : Bool := daysAhead ≥ 10

/-- *Special Meetings*: called by the Chair or majority vote of members,
"with at least 72 hours advance notice". Hours. -/
def specialCallOk (byChair : Bool) (votes noticeHours : Nat) : Bool :=
  (byChair || carries votes council.votingSeats) && noticeHours ≥ 72

/-- *Meeting Agendas*: the Chair sets the agenda; any member may submit
items, to the Chair with a copy to the Office of Criminal Justice
Coordination, "at least seven days prior"; agendas and materials to members
"at least three business days prior". -/
def itemTimely (daysBefore : Nat) (copiedToOffice : Bool) : Bool :=
  daysBefore ≥ 7 && copiedToOffice

def materialsTimely (businessDaysBefore : Nat) : Bool := businessDaysBefore ≥ 3

/-- *Quorum*: "Fifty percent plus one of the Council's voting members": read
literally, `2q ≥ n + 2`. -/
def quorumLiteral (voting present : Nat) : Bool := 2 * present ≥ voting + 2

/-- *Council Decisions*: majority of members present at a publicly noticed
scheduled meeting (with a quorum), unless otherwise stipulated. -/
def decides (present yes : Nat) (noticed : Bool) : Bool :=
  noticed && quorumLiteral council.votingSeats present && carries yes present

/-- *Open Meetings*: meetings of the full Council are open and subject to the
Open Meetings Act. -/
def openMeetingsActApplies : Bool := true

/-- *Annual Report and Evaluation*: the annual report's required contents. -/
structure AnnualReport where
  accomplishments : Bool
  ongoingEfforts : Bool
  councilAndServiceEvaluations : Bool
  goalData : Bool
  priorityIssues : Bool
  strategicPlan : Bool
  deriving DecidableEq, Repr

def annualReportComplete (r : AnnualReport) : Bool :=
  r.accomplishments && r.ongoingEfforts && r.councilAndServiceEvaluations &&
    r.goalData && r.priorityIssues && r.strategicPlan

/-- *Annual Evaluation*: conducted in September (month 9); results presented
to the Council in October (month 10), added to the annual report, and
presented at the Court's mid-year budget hearings. An independent contractor
needs Court funding approval. -/
def evaluationMonth : Nat := 9
def evaluationPresentedMonth : Nat := 10

def evaluatorOk (byStaff byContractor contractorFunded : Bool) : Bool :=
  byStaff || (byContractor && contractorFunded)

/-- *Service Evaluation*: "Every other year starting in 2020". -/
def serviceEvalYear (y : Nat) : Bool := y ≥ 2020 && (y - 2020) % 2 == 0

/-- *Regular Reporting*: public reports on key data "every other month, if
not more often" (gap ≤ 2 months); website posting monthly (gap ≤ 1). -/
def publicReportsOk (gapMonths : Nat) : Bool := gapMonths ≤ 2
def websiteOk (gapMonths : Nat) : Bool := gapMonths ≤ 1

/-- *Member Agency Participation*: member offices provide access to data
"when practicable". -/
def mustProvideData (practicable : Bool) : Bool := practicable

/-- *Establishment*: committees established by the Council; standing
committees include the grant-mandated committees as of January 2019. -/
def committeeEstablishedBy : Appointer := .body

/-- *Committee Membership*: each Council member nominates "a maximum of two
members to each committee". -/
def nominationsOk (perMember : Nat) : Bool := perMember ≤ 2

/-- *Committee Officers Nomination*: a committee chair "by a majority vote of
the Council as a whole" – read as a majority of all voting seats. -/
def committeeChairElected (yes : Nat) : Bool := carries yes council.votingSeats

/-- *Committee Officers Powers and Duties*: the committee chair's duties;
the Budget Management Department's Criminal Justice Group is notified in
advance of workgroup meetings; every proposal states budget impact,
facilities and grants. -/
structure Proposal where
  budgetImpact : Bool
  facilities : Bool
  grants : Bool
  deriving DecidableEq, Repr

def proposalOk (p : Proposal) : Bool := p.budgetImpact && p.facilities && p.grants

def workgroupMeetingOk (bmdNotifiedInAdvance : Bool) : Bool := bmdNotifiedInAdvance

/-- *Council Staff*: the listed staff duties. -/
inductive StaffDuty where
  | setAgendas | serveNotice | attendMeetings | takeMinutes | maintainGoals
  | maintainRosters | coordinateReports | maintainFiles | prepareCourtItems
  | research | developTraining
  deriving DecidableEq, Repr

def staffDuties : List StaffDuty :=
  [.setAgendas, .serveNotice, .attendMeetings, .takeMinutes, .maintainGoals,
   .maintainRosters, .coordinateReports, .maintainFiles, .prepareCourtItems,
   .research, .developTraining]

/-- *Modification of Bylaws*: at a regular meeting, at least 60 percent of
voting members, previously submitted in writing to all members; effective
only after Commissioners Court approval at its next convening. -/
def modificationAdopted (regular submittedInWriting : Bool) (agree : Nat) : Bool :=
  regular && submittedInWriting && 100 * agree ≥ 60 * council.votingSeats

def modificationEffective (adopted courtApproved : Bool) : Bool := adopted && courtApproved

/-- Appendix: data is collected and analysed at each of eight decision
points; every point collects demographic data (race, ethnicity, gender, age
and identifiers; pre-arrest: patrol data with community demographics). -/
def decisionPoints : List DecisionPoint :=
  [.preArrest, .arrest, .charge, .assignmentOfCounsel, .pretrialRelease,
   .caseProcessing, .dispositionSentencing, .postConviction]

/-- Appendix: the analysis dimensions requested at each point. -/
def analysisDimensions : DecisionPoint → List String
  | .preArrest => ["stops and results", "race", "ethnicity", "age", "population density",
                   "diversion referrals"]
  | .arrest => ["offense level", "defendant zip code", "arresting agency"]
  | .charge => ["offense", "offense level", "arresting agency", "initial bond amount"]
  | .assignmentOfCounsel => ["type of counsel", "term of appointment"]
  | .pretrialRelease => ["risk assessment recommendation", "risk factors", "case status",
                         "judicial officer", "DA high bond request", "early presentment flag",
                         "release date"]
  | .caseProcessing => ["case timeline", "judicial officer", "release or detention decision",
                        "form of bond payment", "number of settings"]
  | .dispositionSentencing => ["judicial officer", "pretrial risk indicators", "final charge",
                               "disposition outcome", "sentence length", "probation requirements"]
  | .postConviction => ["release date", "post-conviction violation indicator"]

/-! ## 3. Statements -/

theorem voting_seats : council.votingSeats = 34 ∧ allSeats.length = 30 := by decide

theorem fifty_plus_one_vs_majority :
    (quorumLiteral 34 18 = true ∧ majorityOf 34 = 18) ∧
    (quorumLiteral 33 17 = false ∧ majorityOf 33 = 17) := by decide

theorem unappointed_seats :
    (allSeats.filter fun s => (appointer s).isNone) =
      [.mayorsCouncilsAssociationRep, .defenseBarRep, .professor,
       .nonprofitResearchMember, .nonprofitCommunityMember, .constableRep] := by decide

/-- Nominated at January meeting `n`, elected at meeting `n+1`: if that is
the only January meeting, the election falls after January, when the term has
already begun. -/
theorem term_starts_before_election (nomMeeting : Nat) :
    ¬ electionValid nomMeeting nomMeeting 10 10 = true := by
  simp [electionValid]

theorem special_meeting_breaks_item_clock (noticeHours itemDays : Nat)
    (h : noticeHours < 7 * 24) (hi : itemDays * 24 ≤ noticeHours) :
    itemTimely itemDays true = false := by
  simp [itemTimely]; omega

theorem committee_chair_stricter : decides 18 10 true = true ∧ committeeChairElected 10 = false := by
  decide

theorem modification_threshold :
    modificationAdopted true true 21 = true ∧ modificationAdopted true true 20 = false := by decide

theorem monthly_satisfies_bimonthly (g : Nat) (h : websiteOk g = true) : publicReportsOk g = true := by
  simp [websiteOk, publicReportsOk] at *; omega

theorem service_eval_years :
    serviceEvalYear 2020 ∧ serviceEvalYear 2022 ∧ !serviceEvalYear 2021 ∧ !serviceEvalYear 2019 := by
  decide

theorem eight_points : decisionPoints.length = 8 := rfl

theorem evaluation_before_presentation : evaluationMonth < evaluationPresentedMonth := by decide

example : specialCallOk true 0 48 = false := rfl
example : successorTermMonths 5 = 7 := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "Name,_Authority,_And_Purpose"), (3, "*Membership"), (3, "Voting_Members"),
   (3, "Non-Voting_Members"), (3, "Member_Nomination_Procedures"), (3, "*Member_Duties"),
   (3, "*Alternates"), (3, "*Officers"), (3, "Officers_Powers_And_Duties"),
   (3, "Officers_Nomination_Procedures"), (3, "Officers_Election,_Term_Of_Office"),
   (3, "Officers_Vacancies"), (3, "Procedure"), (3, "*Regular_Meetings"),
   (3, "*Special_Meetings"), (3, "*Meeting_Agendas"), (3, "*Quorum"),
   (3, "*Council_Decisions"), (3, "Open_Meetings"), (3, "Annual_Report_And_Evaluation"),
   (3, "Regular_Reporting"), (3, "Member_Agency_Participation"), (3, "*Establishment"),
   (3, "Committee_Membership"), (3, "Committee_Officers_Nomination"),
   (3, "Committee_Officers_Powers_And_Duties"), (3, "Council_Staff"),
   (3, "Modification_Of_Bylaws"), (3, "Appendix:_Data_For_Regular_Reporting")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.GV, "551.002")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsCJCC
