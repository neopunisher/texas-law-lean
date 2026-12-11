import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Essential Workers Board (HCEWB)

The bylaws of the Harris County Essential Workers Board, established
"As of November 30, 2021" (Order of 11-30-2021). Written from the text in
`data/derived/harris/text.jsonl` (chapter 3, provisions 402–410), in three
passes as in `TxLaw.Rules.Theft`:

1. **Types** – a member, a meeting, a vote.
2. **The text, clause by clause** – establishment and name (preamble,
   Art. I), the definitions (Art. II), purpose and responsibilities (Art. III),
   membership: selection, composition, qualifications and staggered terms
   (Art. IV), meetings, notice, quorum, agendas and deliberation (Art. VII),
   officers (Art. VIII), counsel (Art. IX) and amendment (Art. X).
3. **Statements and proofs**.

Findings stated as theorems rather than settled silently:
* The articles run I, II, III, IV, VII, VIII, IX, X: there is no Article V or
  VI (`no_articles_v_vi`). The bylaws also cite numbered "Sections" (9, 10,
  15–22, 17, 18–22, 24, 25) that the printed text does not number; they are
  resolved here by position and the resolution is a choice.
* Art. VII defines quorum as "at least 50 percent plus one (seven (7)
  members)". Read literally, 50% of 13 plus one is 7.5, so seven members do
  not meet it; the parenthetical number and the formula disagree
  (`literal_quorum_is_eight`, `stated_quorum_is_majority`).
* Art. IV says the five members "appointed by Commissioners Court" form the
  Selection Committee, but the same article has them appointed one each by the
  County Judge and each Commissioner, not by the Court as a body
  (`selection_committee_individually_appointed`).
* Art. VII gives public-comment time "as determined by the Chair and
  Co-Chair"; Art. VIII creates no Co-Chair, only a Chair, Vice-Chair and
  Secretary (`no_co_chair`).
* Art. IV caps service at three terms with the initial one- and two-year terms
  "each ... considered a full term", so the longest possible service depends on
  the seat: 9 years (positions 1–5), 8 (6–9), 7 (10–13)
  (`max_service_by_position`). "consecutively or as life-terms" is not
  explained; it is read as "consecutive or not".
* Art. VIII lets the Secretary recommend removal only for missing "a majority"
  of meetings in the previous year; the county's Uniform Policy Sec 14.2 lets
  a member forfeit below 75% attendance. A member at 60% is exposed under the
  policy and not under the bylaws (`policy_stricter_than_bylaws`).
* The initial staggering (5 three-year, 4 two-year, 4 one-year first terms)
  ends 4, 4 and 5 terms in years one to three (`initial_expirations`).

Not modelled: the diversity and inclusiveness aims (no number), the content of
the CISA memorandum the definition of "Essential Industries" points to (made a
parameter), the advisory objectives as such. This is a reading aid, not legal
advice.
-/

namespace TxLaw.Harris.Rules.BoardsEssentialWorkers

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- The nine Essential Industries of which Art. IV requires "at least one
member from each". -/
inductive Industry where
  | airportTransportation | construction | domesticHomeCare | educationChildcare
  | groceryConvenienceDrug | healthcarePublicHealth | janitorial
  | foodHospitalityLeisure | retail
  deriving DecidableEq, Repr

/-- All nine listed industries. -/
def requiredIndustries : List Industry :=
  [.airportTransportation, .construction, .domesticHomeCare, .educationChildcare,
   .groceryConvenienceDrug, .healthcarePublicHealth, .janitorial,
   .foodHospitalityLeisure, .retail]

/-- What Art. IV asks about a candidate or member. -/
structure Member where
  harrisResident : Bool
  /-- Annual earnings, in cents. -/
  earnings : Nat
  /-- Currently an Essential Worker. -/
  essentialWorker : Bool
  /-- Months of past work as a low-income Essential Worker. -/
  pastLowIncomeMonths : Nat
  industry : Option Industry
  fullTimeCountyEmployee : Bool := false
  deriving DecidableEq, Repr

/-- Public-health-emergency triggers, Art. II. -/
inductive Declaration where
  | countyJudgeLocalDisaster
  | governorStateOfDisaster
  | hhsSecretaryPublicHealthEmergency
  | other
  deriving DecidableEq, Repr

/-- Officers, Art. VIII. -/
inductive Officer where
  | chair | viceChair | secretary
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Preamble and Art. I -/

/-- Preamble: the HCEWB is established "As of November 30, 2021"
(year, month, day). -/
def establishedOn : Nat × Nat × Nat := (2021, 11, 30)

/-- Art. I: the name. -/
def name : String := "Harris County Essential Workers Board"

/-- Art. I: the mailing address, in care of the Department of Economic Equity
and Opportunity (DEEO). -/
def mailingAddress : String :=
  "ATTN: Harris County Essential Workers Board, Harris County Department of Economic Equity and Opportunity, 1301 Franklin St., First Floor, Houston, Texas, 77002"

/-! ### Art. II: definitions -/

/-- Art. II, "Essential Industries": the industries listed in the CISA
Advisory Memorandum of August 10, 2021. That list is not in the data, so it is
a parameter. -/
abbrev CisaList := String → Bool

/-- Art. II, "Low-income Workers": earning "at or below 80% of the area median
income for Harris County, as set by" HUD. `ami` (cents per year) is HUD's
figure, a parameter. -/
def lowIncome (ami earnings : Nat) : Bool := 100 * earnings ≤ 80 * ami

/-- Art. II, "Public Health Emergencies": identified by a County Judge local
disaster, a Governor's state of disaster, or an HHS public health emergency.
(The term "includes, but is not limited to" extreme weather and the like; those
are covered when one of the three declarations is made.) -/
def isPublicHealthEmergency (d : Declaration) : Bool :=
  d != .other

/-! ### Art. III: purpose and responsibilities -/

/-- Art. III: whom the HCEWB advises — the DEEO and other relevant departments,
and "where appropriate" Commissioners Court. -/
def advises : List String := ["DEEO", "relevant Harris County Departments", "Commissioners Court (where appropriate)"]

/-- Art. III, responsibilities: an annual report to Commissioners Court, which
must summarize (i) goals, purpose and objectives and (ii) findings and
recommendations. -/
structure AnnualReport where
  year : Nat
  summarizesGoals : Bool
  summarizesFindings : Bool
  submittedToCourt : Bool
  deriving DecidableEq, Repr

def reportComplies (r : AnnualReport) : Bool :=
  r.summarizesGoals && r.summarizesFindings && r.submittedToCourt

/-- Art. III: the HCEWB "should not be used to promote industry or employer
interests that are inconsistent with the rights of Essential Workers". -/
def permittedUse (promotesInconsistentEmployerInterest : Bool) : Bool :=
  !promotesInconsistentEmployerInterest

/-! ### Art. IV: membership -/

/-- Art. IV: membership size. -/
def members : Nat := 13

/-- Art. IV: the County Judge and each Commissioner appoint one member each
(five); the remaining eight are recommended by the Selection Committee by
majority vote and appointed by the Court. Vacancies are filled through the
HCBCO under the Uniform Policy. -/
def body : Body :=
  { name := name
    seats := [ ⟨1, .countyJudge, true⟩, ⟨4, .commissioner, true⟩,
               ⟨8, .commissionersCourt, true⟩ ]
    termYears := some 3
    quorum := .fixed 7
    officers := ["Chair", "Vice-Chair", "Secretary"]
    compensated := false }

/-- Art. IV: the Selection Committee is the five directly appointed members. -/
def selectionCommitteeSize : Nat := 5

/-- Art. IV: a Selection Committee recommendation needs a majority of the
five. -/
def recommends (yes : Nat) : Bool := carries yes selectionCommitteeSize

/-- Art. IV, mandatory qualifications: Harris County residence and
being a low-income Essential Worker or having "at least 12-months of previous
experience as a low-income Essential Worker". `ami` as in `lowIncome`. -/
def eligible (ami : Nat) (m : Member) : Bool :=
  m.harrisResident &&
    ((m.essentialWorker && lowIncome ami m.earnings) || 12 ≤ m.pastLowIncomeMonths)

/-- Art. IV: members "should not be full time employees of Harris County"
(hortatory "should"). -/
def preferredNotCountyEmployee (m : Member) : Bool := !m.fullTimeCountyEmployee

/-- Art. IV: "at least one member from each" listed industry. -/
def industriesCovered (ms : List Member) : Bool :=
  requiredIndustries.all fun i => ms.any (·.industry == some i)

/-- Art. IV: first terms by position (1–13), in years: positions 1–5 three
years, 6–9 two years, 10–13 one year. -/
def firstTermYears (pos : Nat) : Nat :=
  if pos ≤ 5 then 3 else if pos ≤ 9 then 2 else 1

/-- Art. IV: later terms are three years. -/
def termYears : Nat := 3

/-- Art. IV: "a maximum of three (3) terms"; the short first terms count as
full terms. -/
def maxTerms : Nat := 3

/-- Longest possible service on position `pos`, in years. -/
def maxServiceYears (pos : Nat) : Nat := firstTermYears pos + (maxTerms - 1) * termYears

/-- Art. IV: holdover — on a delayed (re)appointment, the existing member
continues until a reappointment is made. -/
def servesAfterExpiry (successorAppointed : Bool) : Bool := !successorAppointed

/-- Art. IV: number of first terms ending in year `y` (1, 2 or 3). -/
def initialEndingIn (y : Nat) : Nat :=
  ((List.range 13).map (· + 1)).countP (fun p => firstTermYears p == y)

/-! ### Art. VII: meetings -/

/-- Art. VII: not subject to the Open Meetings Act (Op. Tex. Att'y Gen.
GA-0504 (2007)), but meetings, records and activities "shall be open and
accessible to the public". -/
def subjectToOpenMeetingsAct : Bool := false
def openToPublic : Bool := true

/-- Art. VII: at least six meetings a year, at least once every other month.
`gapsMonths` are the gaps between consecutive meetings (and from the start of
the year), in months. -/
def meetingScheduleOk (meetingsInYear : Nat) (gapsMonths : List Nat) : Bool :=
  6 ≤ meetingsInYear && gapsMonths.all (· ≤ 2)

/-- Art. VII: written notice of date, time, location and subject under
Gov't Code § 551.041 (although the Act otherwise does not apply). -/
structure Notice where
  date : Bool
  time : Bool
  location : Bool
  subject : Bool
  deriving DecidableEq, Repr

def noticeOk (n : Notice) : Bool := n.date && n.time && n.location && n.subject

/-- Art. VII: an absent member must notify the Secretary "at least two (2)
days prior". -/
def absenceNoticeDays : Nat := 2
def absenceNoticeOk (daysBefore : Nat) : Bool := absenceNoticeDays ≤ daysBefore

/-- Art. VII: quorum "is defined as representation from at least 50 percent
plus one (seven (7) members)". The stated number. -/
def quorum : Nat := 7

/-- The same clause read by its formula: 50% of the members plus one, as a
real number, met only by a whole count at or above it, i.e.
`2 * present ≥ members + 2`. -/
def literalQuorumMet (present : Nat) : Bool := 2 * present ≥ members + 2

/-- Art. VII: quorum is needed to conduct business and decide, but "not
necessary for collecting testimony or public input". -/
def mayAct (present : Nat) (testimonyOnly : Bool) : Bool :=
  testimonyOnly || quorum ≤ present

/-- Art. VII: agendas distributed by the DEEO, with a copy to the County
Attorney, "at least seven (7) days prior". -/
def agendaLeadDays : Nat := 7
def agendaTimely (daysBefore : Nat) (copyToCountyAttorney : Bool) : Bool :=
  agendaLeadDays ≤ daysBefore && copyToCountyAttorney

/-- Art. VII, footnote 6: departments need not furnish what the public could
not obtain; personal identifying information may be redacted. -/
def mustFurnish (publiclyDiscoverable : Bool) : Bool := publiclyDiscoverable

/-- Art. VII, deliberation: consensus first; if the Chair determines consensus
is not possible after reasonable discussion, a majority vote, with each vote
recorded in writing and minority reports allowed. -/
inductive Outcome where
  | consensus | adoptedByVote | rejected
  deriving DecidableEq, Repr

def decide (consensusReached chairFindsImpossible : Bool) (yes present : Nat) : Outcome :=
  if consensusReached then .consensus
  else if chairFindsImpossible && carries yes present then .adoptedByVote
  else .rejected

/-- Art. VII: committees and working groups follow the Board's procedures and
must bring final decisions with implications for County departments "to the
full HCEWB for approval". -/
def committeeDecisionFinal (affectsCountyDepartments approvedByFullBoard : Bool) : Bool :=
  !affectsCountyDepartments || approvedByFullBoard

/-! ### Art. VIII: officers -/

/-- Art. VIII: Chair, Vice-Chair and Secretary, elected from among the 13 at
the first meeting of each year for one-year terms; together the Executive
Committee. -/
def officers : List Officer := [.chair, .viceChair, .secretary]
def officerTermYears : Nat := 1
def executiveCommittee : List Officer := officers

/-- Art. VIII: who presides. Chair, else Vice-Chair, else a Chair pro tempore
chosen by consensus or majority vote. -/
def presiding (chairPresent vicePresent : Bool) : Option Officer :=
  if chairPresent then some .chair else if vicePresent then some .viceChair else none

/-- Art. VIII: the Secretary may recommend removal to the HCBCO if the member
missed "a majority of HCEWB meetings in the previous year for non-emergency
reasons". -/
def removalRecommendable (missedNonEmergency held : Nat) : Bool :=
  carries missedNonEmergency held

/-- Art. VIII: minutes of the previous meeting are approved by majority vote at
the beginning of each meeting. -/
def minutesApproved (yes present : Nat) : Bool := carries yes present

/-- Art. VIII: an officer vacancy is filled by election "at the first regular
meeting after the vacancy occurs", for the unexpired portion. -/
def vacancyElectionMeeting (regularMeetingDays : List Nat) (vacancyDay : Nat) : Option Nat :=
  regularMeetingDays.find? (· > vacancyDay)

/-! ### Art. IX, Art. X -/

/-- Art. IX: the County Attorney's Office is the HCEWB's attorney and attends
regularly scheduled meetings on request of the HCEWB or the DEEO. -/
def countyAttorneyAttends (requested : Bool) : Bool := requested

/-- Art. X: amendments are requested by a majority vote of the HCEWB members
(of all 13), ratified by a majority vote of Commissioners Court (of 5), and
reviewed by the County Attorney. -/
def amendmentAdopted (boardYes courtYes : Nat) (reviewedByCAO : Bool) : Bool :=
  carries boardYes members && carries courtYes 5 && reviewedByCAO

/-- Art. X: the DEEO reviews the bylaws every five years, with public comment. -/
def reviewIntervalYears : Nat := 5

/-- The articles as printed. -/
def articles : List Nat := [1, 2, 3, 4, 7, 8, 9, 10]

/-! ## 3. Statements and proofs -/

theorem no_articles_v_vi : 5 ∉ articles ∧ 6 ∉ articles := by decide

theorem seats_total : body.allSeats = members := rfl

theorem stated_quorum_is_majority : quorum = majorityOf members := rfl

/-- Seven members do not meet "50 percent plus one" read literally; eight do. -/
theorem literal_quorum_is_eight :
    literalQuorumMet 7 = false ∧ literalQuorumMet 8 = true := by decide

/-- The five Selection Committee members are appointed individually, not by
Commissioners Court as a body. -/
theorem selection_committee_individually_appointed :
    (body.seats.take 2).all (·.appointedBy != .commissionersCourt) = true := rfl

theorem no_co_chair : officers.length = 3 := rfl

/-- Nine required industries fit in thirteen seats. -/
theorem industries_fit : requiredIndustries.length ≤ members := by decide

theorem max_service_by_position :
    maxServiceYears 1 = 9 ∧ maxServiceYears 6 = 8 ∧ maxServiceYears 10 = 7 := by decide

theorem initial_expirations :
    initialEndingIn 1 = 4 ∧ initialEndingIn 2 = 4 ∧ initialEndingIn 3 = 5 := by decide

/-- After the initial cycle every term is three years and at most five end in
any one year, which is consistent with 13 seats. -/
theorem stagger_possible : canStagger members termYears 5 = true := rfl

/-- Uniform Policy Sec 14.2 (restated): attendance under 75% may forfeit. -/
def policyForfeitable (attended held : Nat) : Bool := 100 * attended < 75 * held

/-- A member who attended 6 of 10 meetings (missing 4) may forfeit under the
Uniform Policy but cannot be recommended for removal under Art. VIII. -/
theorem policy_stricter_than_bylaws :
    policyForfeitable 6 10 = true ∧ removalRecommendable 4 10 = false := by decide

/-- A Board amendment needs 7 of 13 Board votes and 3 of 5 Court votes. -/
theorem amendment_thresholds :
    amendmentAdopted 7 3 true = true ∧ amendmentAdopted 6 5 true = false ∧
      amendmentAdopted 13 2 true = false := by decide

/-- Without the Chair's finding, a non-consensus matter cannot be decided by
vote, however large the majority. -/
theorem vote_needs_chair_finding (yes present : Nat) :
    decide false false yes present = .rejected := by simp [decide]

theorem testimony_without_quorum : mayAct 0 true = true ∧ mayAct 6 false = false := by decide

theorem eligibility_by_experience (ami : Nat) :
    eligible ami ⟨true, 10_000_000_00, false, 12, none, false⟩ = true := by
  simp [eligible]

example : lowIncome 80_000_00 64_000_00 = true := by decide
example : lowIncome 80_000_00 64_000_01 = false := by decide
example : meetingScheduleOk 6 [2, 2, 2, 2, 2, 2] = true := by decide
example : meetingScheduleOk 6 [3, 1, 2, 2, 2, 2] = false := by decide
example : isPublicHealthEmergency .governorStateOfDisaster = true := rfl
example : vacancyElectionMeeting [10, 70, 130] 50 = some 70 := rfl
example : agendaTimely 6 true = false := rfl

/-- Provisions encoded here (chapter 3). -/
def countyCites : List (Nat × String) :=
  [(3, "HARRIS_COUNTY_ESSENTIAL_WORKERS_BOARD_BYLAWS"),
   (3, "ARTICLE_I_NAME_AND_MAILING_ADDRESS"),
   (3, "ARTICLE_II_DEFINITIONS"),
   (3, "ARTICLE_III_PURPOSE,_OBJECTIVES,_AND_RESPONSIBILITIES"),
   (3, "*ARTICLE_IV_MEMBERSHIP"),
   (3, "ARTICLE_VII_MEETINGS"),
   (3, "ARTICLE_VIII_OFFICERS"),
   (3, "ARTICLE_IX_COUNTY_ATTORNEY"),
   (3, "ARTICLE_X_AMENDMENTS_TO_BYLAWS")]

#guard countyCitesExist countyCites

/-- State law relied on: Open Meetings Act notice contents (Art. VII). -/
def cites : List (Code × String) := [(.GV, "551.041")]

#guard citesExist cites

end TxLaw.Harris.Rules.BoardsEssentialWorkers
