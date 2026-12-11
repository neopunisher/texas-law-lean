import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Community Flood Resilience Task Force (CFRTF)

The bylaws of the Harris County Community Flood Resilience Task Force, which
on August 11, 2020 reconstituted the Harris County Flood Control District Task
Force and replaced its bylaws of December 2, 2007 (Orders of 8-11-2020 and
3-9-2021). Written from the text in `data/derived/harris/text.jsonl`
(chapter 3, provisions 411–422), in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – departments of the infrastructure resilience team (IRT),
   competency areas, a member, a project.
2. **The text, clause by clause** – reconstitution (preamble), name (Art. I),
   definitions (Art. II), purpose and scope limit (Art. III), membership:
   composition, quotas, selection, terms, deliberation, duties,
   subcommittees (Art. IV), IRT coordination and inventories (Art. V),
   staffing (Art. VI), meetings (Art. VII), officers (Art. VIII), counsel
   (Art. IX), amendment (Art. X) and the competency areas (Appendix A).
3. **Statements and proofs**.

Findings stated as theorems rather than settled silently:
* Art. IV says that of the twelve Selection-Committee seats "initially six (6)
  shall be appointed for a one-year term and six (6) ... for a two-year term",
  but then lists positions 6–12 (seven seats) for two years and 13–17 (five
  seats) for one year (`six_six_contradicts_positions`).
* Art. VII defines quorum as "50% of appointed membership, plus one (e.g., the
  quorum would be nine (9) if there are seventeen (17) appointed members)".
  50% of 17 plus one is 9.5; the example's 9 is the majority, the literal
  formula needs 10 (`example_quorum_vs_formula`).
* Art. IX requires the County Attorney at "all six (6) regularly scheduled"
  meetings, but Art. VII sets "at least six" meetings a year; meetings beyond
  six are not covered (`attorney_attendance_gap`).
* Art. VII gives public comment time "as determined by the Chair and
  Co-Chair"; Art. VIII has no Co-Chair (`no_co_chair`).
* Art. V cites "Footnote 4" for withheld materials; the footnotes in the text
  run 5–8 and the one on point is footnote 5. The bylaws also cite numbered
  "Sections" (5, 11–14, 17, 18) that the printed text does not number.
* Art. X lets "a majority vote of Commissioners Court" amend the bylaws, yet
  also says amendments are transmitted to the Court "prior to being ratified by
  the CFRTF": whether a Court amendment needs CFRTF ratification is left open
  (`courtAmendmentNeedsRatification` is a named parameter).
* Initial staggering as listed ends 7 first terms in one year and 10 in the
  other (`initial_expirations`); with the stated "six and six" it would be 8
  and 9.

Not modelled: the diversity aims and "where possible" qualifications (no
number), the definition of equitable resilience (a quotation). This is a
reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsFloodTaskForce

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- Art. II, "Infrastructure resilience team" (IRT): five departments. -/
inductive IrtDept where
  | engineering | floodControlDistrict | communityServices | tollRoadAuthority
  | emergencyManagement
  deriving DecidableEq, Repr

def irt : List IrtDept :=
  [.engineering, .floodControlDistrict, .communityServices, .tollRoadAuthority,
   .emergencyManagement]

/-- Appendix A: the eight competency areas. -/
inductive Competency where
  | housing | publicHealth | engineeringConstruction | urbanDesignPlanning
  | floodRiskMitigation | environmentalSustainability | communityLeadership
  | equitySocialJustice
  deriving DecidableEq, Repr

def competencies : List Competency :=
  [.housing, .publicHealth, .engineeringConstruction, .urbanDesignPlanning,
   .floodRiskMitigation, .environmentalSustainability, .communityLeadership,
   .equitySocialJustice]

/-- What Art. IV asks about a member. -/
structure Member where
  harrisResident : Bool
  representsLowIncomeFloodCommunity : Bool := false
  representsCommunityOfColorFloodImpacted : Bool := false
  technicalExpert : Bool := false
  cityOfHoustonFloodEmployee : Bool := false
  competencies : List Competency := []
  fullTimeCountyEmployee : Bool := false
  employeeOfCourtMember : Bool := false
  deriving DecidableEq, Repr

/-- Who carries out or funds a project (Art. II, "Flood resilience projects"). -/
structure Project where
  byIrtDept : Bool
  fundedByPrecinctCommissioner : Bool
  reviewRequestedByFundingCommissioner : Bool := false
  approvedByCourt : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Preamble and Art. I -/

/-- Preamble: reconstituted "As of August 11, 2020" (year, month, day). -/
def reconstitutedOn : Nat × Nat × Nat := (2020, 8, 11)

/-- Preamble: the 2007 Flood Control District Task Force bylaws "are therefore
no longer in effect". -/
def oldBylawsInEffect : Bool := false

/-- Art. I: name and mailing address (in care of the Flood Control District). -/
def name : String := "Harris County Community Flood Resilience Task Force"
def mailingAddress : String :=
  "ATTN: Harris County Community Flood Resilience Task Force, Harris County Flood Control District, 9900 Northwest Fwy, Houston, TX 77092"

/-! ### Art. II: definitions -/

/-- Art. II, "Flood resilience projects", last sentence: projects "undertaken
and funded by the individual Precinct Commissioners are not subject to review
by the CFRTF unless specifically requested by the Precinct Commissioner that is
funding the project". Otherwise a project of the IRT or a member department is
in scope. -/
def reviewable (p : Project) : Bool :=
  if p.fundedByPrecinctCommissioner then p.reviewRequestedByFundingCommissioner
  else p.byIrtDept

/-! ### Art. III: purpose and scope -/

/-- Art. III: it is "not within the typical scope" to reevaluate, reprioritize
or alter Court-approved projects; for 2018 flood bond projects the CFRTF may
only evaluate whether they follow the approved framework and schedule. -/
def mayReprioritize (p : Project) : Bool := !p.approvedByCourt

def mayEvaluateSchedule (_ : Project) : Bool := true

/-! ### Art. IV: membership -/

/-- Art. IV(A): seventeen members. -/
def members : Nat := 17

/-- Art. IV(B): the five members of Commissioners Court each appoint one; the
five so appointed are the Selection Committee and appoint the other twelve,
and fill interim vacancies. -/
def body : Body :=
  { name := name
    seats := [ ⟨1, .countyJudge, true⟩, ⟨4, .commissioner, true⟩,
               ⟨12, .other "Selection Committee", true⟩ ]
    termYears := some 2
    quorum := .fixed 9
    officers := ["Chair", "Vice-Chair", "Secretary"] }

/-- Art. IV(A): the quotas — at least 2 representing low-income flood-prone
communities, 2 representing communities of color, 3 technical experts,
1 City of Houston flood employee, and one per Appendix A competency (members
may count toward several). -/
def quotasMet (ms : List Member) : Bool :=
  2 ≤ ms.countP (·.representsLowIncomeFloodCommunity) &&
  2 ≤ ms.countP (·.representsCommunityOfColorFloodImpacted) &&
  3 ≤ ms.countP (·.technicalExpert) &&
  1 ≤ ms.countP (·.cityOfHoustonFloodEmployee) &&
  competencies.all fun c => ms.any (·.competencies.contains c)

/-- Art. IV(A): every member must be a Harris County resident. -/
def eligible (m : Member) : Bool := m.harrisResident

/-- Art. IV(A),(B) (bracketed): members "should not be" employees of Court
members or full-time County employees. Note the City of Houston seat is a
government employee, which is allowed. -/
def preferredIndependent (m : Member) : Bool :=
  !m.fullTimeCountyEmployee && !m.employeeOfCourtMember

/-- Art. IV(B): deadlines — initial Court appointments at the second Court
meeting of September 2020; all twelve Selection Committee appointments "by no
later than December 31, 2020". Dates as (year, month, day). -/
def selectionDeadline : Nat × Nat × Nat := (2020, 12, 31)

/-- Art. IV(C): first terms by position, in years: odd positions 1–5 two
years, even positions 2 and 4 one year; positions 6–12 two years, 13–17 one
year. -/
def firstTermYears (pos : Nat) : Nat :=
  if pos ≤ 5 then (if pos % 2 = 1 then 2 else 1)
  else if pos ≤ 12 then 2 else 1

/-- Art. IV(C): normal terms are two years. -/
def termYears : Nat := 2

/-- Art. IV(C): the Court-member positions: 1 County Judge, 2–5 Commissioners
of Precincts 1–4. -/
def positionAppointer (pos : Nat) : Appointer :=
  if pos = 1 then .countyJudge else if pos ≤ 5 then .commissioner
  else .other "Selection Committee"

/-- Art. IV(C): "a maximum of three (3) terms consecutively", including the
one-year terms. -/
def maxConsecutiveTerms : Nat := 3

def maxConsecutiveServiceYears (pos : Nat) : Nat :=
  firstTermYears pos + (maxConsecutiveTerms - 1) * termYears

/-- Art. IV(C): holdover on a delayed reappointment. -/
def servesAfterExpiry (reappointmentMade : Bool) : Bool := !reappointmentMade

/-- Art. IV(C): who fills interim vacancies — the Selection Committee, for
the balance of the unexpired term (for every seat, including the five Court
seats, as written). -/
def vacancyFiller (_pos : Nat) : Appointer := .other "Selection Committee"

/-- The stated split "six (6) ... one-year ... and six (6) ... two-year". -/
def statedOneYear : Nat := 6
def statedTwoYear : Nat := 6

/-- Count of positions among 6–17 with a given first term. -/
def selectionSeatsWithFirstTerm (y : Nat) : Nat :=
  ((List.range 12).map (· + 6)).countP (fun p => firstTermYears p == y)

def initialEndingIn (y : Nat) : Nat :=
  ((List.range 17).map (· + 1)).countP (fun p => firstTermYears p == y)

/-- Art. IV(D): deliberation — consensus; if "deemed not possible", majority
vote with each vote recorded and minority reports allowed. -/
inductive Outcome where
  | consensus | adoptedByVote | rejected
  deriving DecidableEq, Repr

def decide (consensusReached deemedImpossible : Bool) (yes present : Nat) : Outcome :=
  if consensusReached then .consensus
  else if deemedImpossible && carries yes present then .adoptedByVote
  else .rejected

/-- Art. IV(E): "one or more reports annually" to the IRT and to Commissioners
Court. -/
def reportingOk (reportsThisYear : Nat) (toIrt toCourt : Bool) : Bool :=
  1 ≤ reportsThisYear && toIrt && toCourt

/-- Art. IV(F): ad hoc subcommittees follow the CFRTF's own procedures and may
include nonmembers. -/
def subcommitteeMayIncludeNonmembers : Bool := true

/-! ### Art. V: coordination with the IRT -/

/-- Art. V: IRT members coordinate "in a non-voting capacity". -/
def irtVotes : Bool := false

/-- Art. V: inventories are annual and quarterly. -/
def inventoriesPerYear : Nat := 1 + 4

/-- Art. V: inventories and materials distributed "at least thirty (30) days in
advance" of the meeting, "to the extent practicable without causing material
delays". -/
def inventoryLeadDays : Nat := 30
def inventoryTimely (daysBefore : Nat) (practicable : Bool) : Bool :=
  !practicable || inventoryLeadDays ≤ daysBefore

/-- Art. V, footnote 5: the IRT need not furnish what is not publicly
discoverable. -/
def mustFurnish (publiclyDiscoverable : Bool) : Bool := publiclyDiscoverable

/-! ### Art. VI: staffing -/

/-- Art. VI: staffed by the Community Flood Resilience Facilitator, housed in
the Flood Control District; until hired, an existing Engineering Department
employee designated by that Department (footnote 6). -/
inductive Staff where
  | facilitator
  | engineeringDesignee
  deriving DecidableEq, Repr

def staffedBy (facilitatorHired : Bool) : Staff :=
  if facilitatorHired then .facilitator else .engineeringDesignee

/-! ### Art. VII: meetings -/

/-- Art. VII: not subject to the Open Meetings Act, but open "to the fullest
extent allowable under law". -/
def subjectToOpenMeetingsAct : Bool := false

/-- Art. VII: at least six meetings a year, at least once every other month
(gaps in months). -/
def meetingScheduleOk (meetingsInYear : Nat) (gapsMonths : List Nat) : Bool :=
  6 ≤ meetingsInYear && gapsMonths.all (· ≤ 2)

/-- Art. VII: written notice of date, hour, place and subject under Gov't Code
§ 551.041. -/
def noticeOk (date hour place subject : Bool) : Bool := date && hour && place && subject

/-- Art. VII: absence notice to the Chair and the Secretary at least two days
prior. -/
def absenceNoticeOk (daysBefore : Nat) (toChair toSecretary : Bool) : Bool :=
  2 ≤ daysBefore && toChair && toSecretary

/-- Art. VII: "Any member of the CFRTF may be removed by Commissioners Court
with or without cause." -/
def removableBy : Appointer := .commissionersCourt

/-- Art. VII: quorum, by the example: nine of seventeen. -/
def quorum : Nat := 9

/-- Art. VII: quorum, by the formula "50% of appointed membership, plus one",
read as a real-number threshold: `2 * present ≥ appointed + 2`. -/
def formulaQuorumMet (appointed present : Nat) : Bool := 2 * present ≥ appointed + 2

/-- Art. VII: agenda items go to the Chair and Secretary, copied to the County
Attorney and each IRT department director, "at least seven (7) days prior". -/
def agendaItemTimely (daysBefore : Nat) (copies : Bool) : Bool := 7 ≤ daysBefore && copies

/-- Art. VII: projects going to Commissioners Court go on the CFRTF agenda
before funding is considered, to the extent practicable. -/
def onAgendaBeforeFunding (practicable listedBeforeFunding : Bool) : Bool :=
  !practicable || listedBeforeFunding

/-- Art. VII: department heads involved in an agenda item "will attend", or an
appropriate proxy if unavailable. -/
def attendanceOk (headAttends headAvailable proxyAttends : Bool) : Bool :=
  headAttends || (!headAvailable && proxyAttends)

/-! ### Art. VIII: officers -/

/-- Art. VIII: Chair, Vice-Chair and Secretary elected from the 17 at the first
meeting of each year, for one-year terms. -/
inductive Officer where
  | chair | viceChair | secretary
  deriving DecidableEq, Repr

def officers : List Officer := [.chair, .viceChair, .secretary]
def officerTermYears : Nat := 1

def presiding (chairPresent vicePresent : Bool) : Option Officer :=
  if chairPresent then some .chair else if vicePresent then some .viceChair else none

/-- Art. VIII: officer vacancy filled at the first regular meeting after it
occurs (meeting days as day numbers). -/
def vacancyMeeting (regularMeetingDays : List Nat) (vacancyDay : Nat) : Option Nat :=
  regularMeetingDays.find? (· > vacancyDay)

/-! ### Art. IX, Art. X -/

/-- Art. IX: the County Attorney is notified at least seven days ahead of all
meetings and attends "all six (6) regularly scheduled" meetings. `n` is the
1-based ordinal of a regular meeting in the year. -/
def attorneyNoticeOk (daysBefore : Nat) : Bool := 7 ≤ daysBefore
def attorneyMustAttend (n : Nat) : Bool := n ≤ 6

/-- Art. X: amended "by a majority vote of the CFRTF or by a majority vote of
Commissioners Court"; reviewed by the County Attorney and sent to the Court for
input before CFRTF ratification. Whether a Court-made amendment also needs
CFRTF ratification is the parameter `courtAmendmentNeedsRatification`. -/
def amended (courtAmendmentNeedsRatification : Bool)
    (taskForceYes courtYes : Nat) (sentToCourt : Bool) : Bool :=
  (carries taskForceYes members && sentToCourt) ||
    (carries courtYes 5 && (!courtAmendmentNeedsRatification || carries taskForceYes members))

/-! ## 3. Statements and proofs -/

theorem seats_total : body.allSeats = members := rfl

/-- The position list gives 7 two-year and 5 one-year first terms among the
twelve, not the stated six and six. -/
theorem six_six_contradicts_positions :
    selectionSeatsWithFirstTerm 2 = 7 ∧ selectionSeatsWithFirstTerm 1 = 5 ∧
      statedTwoYear = 6 := by decide

theorem initial_expirations : initialEndingIn 1 = 7 ∧ initialEndingIn 2 = 10 := by decide

theorem court_positions :
    positionAppointer 1 = .countyJudge ∧ positionAppointer 3 = .commissioner ∧
      firstTermYears 2 = 1 ∧ firstTermYears 5 = 2 := by decide

theorem example_quorum_vs_formula :
    quorum = majorityOf members ∧ formulaQuorumMet 17 9 = false ∧
      formulaQuorumMet 17 10 = true := by decide

/-- A seventh or later regular meeting is not covered by the County Attorney's
attendance duty, though Art. VII allows (and may require) more than six. -/
theorem attorney_attendance_gap :
    meetingScheduleOk 7 [1, 2, 2, 2, 2, 2, 1] = true ∧ attorneyMustAttend 7 = false := by
  decide

theorem no_co_chair : officers.length = 3 := rfl

/-- The quotas need at most 2 + 2 + 3 + 1 + 8 = 16 distinct members, so 17
seats can always meet them. -/
theorem quotas_fit : 2 + 2 + 3 + 1 + competencies.length ≤ members := by decide

/-- Precinct-funded projects are out of review unless the funder asks. -/
theorem precinct_project_exempt (p : Project) (h : p.fundedByPrecinctCommissioner = true)
    (hr : p.reviewRequestedByFundingCommissioner = false) : reviewable p = false := by
  simp [reviewable, h, hr]

/-- Under the reading that the Court acts alone, 3 Court votes amend the bylaws
with no Task Force vote; under the other they do not. -/
theorem court_amendment_readings :
    amended false 0 3 false = true ∧ amended true 0 3 false = false := by decide

theorem max_service :
    maxConsecutiveServiceYears 1 = 6 ∧ maxConsecutiveServiceYears 2 = 5 := by decide

theorem irt_has_five : irt.length = 5 := rfl

example : staffedBy false = .engineeringDesignee := rfl
example : inventoryTimely 20 true = false := rfl
example : attendanceOk false false true = true := rfl
example : decide false true 9 17 = .adoptedByVote := rfl

/-- Provisions encoded here (chapter 3). -/
def countyCites : List (Nat × String) :=
  [(3, "HARRIS_COUNTY_COMMUNITY_FLOOD_RESILIENCE_TASK_FORCE_BYLAWS_AS_AMENDED_ON_MARCH_09,_2021"),
   (3, "*ARTICLE_I_NAME_AND_MAILING_ADDRESS"),
   (3, "*ARTICLE_II_DEFINITIONS"),
   (3, "ARTICLE_III_PURPOSE_AND_OBJECTIVES"),
   (3, "**ARTICLE_IV_MEMBERSHIP"),
   (3, "ARTICLE_V_COORDINATION_WITH_THE_IRT"),
   (3, "ARTICLE_VI_STAFFING_AND_RESOURCES"),
   (3, "*ARTICLE_VII_MEETINGS"),
   (3, "*ARTICLE_VIII_OFFICERS"),
   (3, "*ARTICLE_IX_COUNTY_ATTORNEY"),
   (3, "*ARTICLE_X_AMENDMENTS_TO_BYLAWS"),
   (3, "****APPENDIX_A")]

#guard countyCitesExist countyCites

/-- State law relied on: Open Meetings Act notice contents (Art. VII). -/
def cites : List (Code × String) := [(.GV, "551.041")]

#guard citesExist cites

end TxLaw.Harris.Rules.BoardsFloodTaskForce
