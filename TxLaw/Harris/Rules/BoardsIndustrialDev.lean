import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Industrial Development Corporation

The Articles of Incorporation (Order of 7-23-1981; anchors `*ARTICLE_ONE` …
`ARTICLE_THIRTEEN`) and Bylaws (Sections 1.01–9.01, adopted July 23, 1981) of
the Harris County Industrial Development Corporation, an industrial
development corporation under the Development Corporation Act of 1979 (former
Tex. Rev. Civ. Stat. art. 5190.6, now Local Government Code ch. 501). Written
from `data/derived/harris/text.jsonl` in the three passes of
`TxLaw.Rules.Theft`: 1. types; 2. the text clause by clause; 3. statements.

Findings stated as theorems:
* Bylaws 9.01 (and Art. Twelve) let the Board amend the Bylaws by a majority
  of directors present at a quorum meeting with notice; LG § 501.064(c)(2)
  requires every bylaw amendment to "be approved by resolution of the
  governing body" of the county. The Bylaws' own test passes amendments the
  statute does not (`bylaw_amendment_omits_county_approval`).
* Bylaws 2.07 counts the quorum as "a majority of the directors" but no
  provision fixes the number of directors: Art. Eight names five initial
  directors and Bylaws 2.01 leaves terms (and 2.02 contemplates "an increase in
  the number of directors") to the county. The quorum is a function of a
  number the text never sets, kept here as a parameter (`quorumOf`).
* Bylaws 4.02/4.03: officers chosen at each odd-year annual meeting serve
  "until the second annual meeting … thereafter", i.e. two years, which meets
  LG § 501.065(b)'s three-year cap (`officer_term_two_years`,
  `officer_term_within_statute`).
* Art. Eight: no director term over six years (LG § 501.062(b)); the initial
  terms, from August 1981 to August 1, 1987, are within six years
  (`initial_terms_within_six_years`).
* Art. Eight reimburses "actual expenses"; Bylaws 2.14 "all reasonable
  expenses". An actual expense that is unreasonable is reimbursable under
  the Articles and not under the Bylaws (`expense_standards_differ`).
* Bylaws 2.06: special meetings need three days' notice, emergency meetings
  two hours' personal notice; but 3.01 deems mailed notice given when mailed,
  so three days' notice by mail may arrive after the meeting
  (`mailed_notice_counts_on_mailing`).
* Bylaws 1.01 and Art. VII leave the principal office blank
  ("_________________________"), yet 2.04 holds the annual meeting "at the
  principal office" (`annual_meeting_place_unset`).
* Bylaws 2.09 cites "Development Corporation Act of 1979 Art. 5190.6, Tex. Rev.
  Civ. Stat. Ann.", repealed and codified as LG ch. 501 (checked by `#guard`
  on `cites`); 2.09 also mentions filing with "the Texas Industrial
  Commission", an agency since abolished. 4.07's "Texas Uniform Facsimile
  Signature of Public Official's Act" is Gov't Code ch. 618.
* Art. Six(ii) contains a garbled phrase ("any limitation provided by the
  initial registered agent street address of the initial registered agent
  constitution and laws …"), read as "any limitation provided by the
  constitution and laws".

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsIndustrialDev

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- A proposed bylaw amendment (Bylaws 9.01; LG § 501.064(c)). -/
structure BylawAmendment where
  present : Nat
  yes : Nat
  /-- Directors in office, for the quorum. -/
  inOffice : Nat
  /-- The proposal was in the meeting notice. -/
  inNotice : Bool
  /-- Approved by resolution of Commissioners Court (statute only). -/
  countyApproved : Bool
  /-- Consistent with state law and the certificate of formation. -/
  consistent : Bool
  deriving DecidableEq, Repr

/-- Kinds of Board meeting (Bylaws 2.04–2.06). -/
inductive MeetingKind where
  | annual | regular | special | emergency
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Articles of Incorporation -/

/-- Art. One: name. -/
def corporateName : String := "Harris County Industrial Development Corporation"

/-- Art. Two: a nonprofit industrial development corporation under the Act. -/
def isNonProfit : Bool := true

/-- Art. Three: perpetual duration (`none` = no end). -/
def durationYears : Option Nat := none

/-- Art. Four: the corporation acts for public purposes of the County; it may
issue bonds on the County's behalf for promoting industrial and manufacturing
enterprises to encourage employment and the public welfare and to finance
"projects" as the Act defines. -/
def bondPurposeOk (industrialOrManufacturing projectUnderAct : Bool) : Bool :=
  industrialOrManufacturing && projectUnderAct

/-- Art. Four: it is not a political subdivision (incl. Tex. Const. art. III,
§ 52), and none of its bonds or obligations are obligations, credit, or
grants of the County or any other political subdivision. -/
def countyLiableForCorpDebt : Bool := false

/-- Art. Five: no members; nonstock. -/
def members : Nat := 0

/-- Art. Six(i): amendment on Board application – the Board files a written
application naming the amendment; the governing body finds it advisable and
approves its form by resolution; the Board then adopts it at a meeting and
delivers articles of amendment to the Secretary of State. -/
def boardRouteOk (application courtFindsAdvisable courtApprovesForm adoptedAtMeeting
    delivered : Bool) : Bool :=
  application && courtFindsAdvisable && courtApprovesForm && adoptedAtMeeting && delivered

/-- Art. Six(ii): the governing body may, in its sole discretion and at any
time, amend the Articles, change the structure, programs or activities, or
dissolve the Corporation by written resolution at a meeting, delivered to the
Secretary of State – subject to the Act and the bar on impairing contracts. -/
def countyRouteOk (writtenResolution atMeeting delivered impairsContracts : Bool) : Bool :=
  writtenResolution && atMeeting && delivered && !impairsContracts

/-- Art. Seven: initial registered agent and street address (data). -/
def initialRegisteredAgent : String × String := ("Mr. Jack Hillman", "1441 Seamist, Houston, Texas 77008")

/-- Art. Eight: the board, wholly appointed by the governing body of the
County; five initial directors; reappointment allowed; removable for cause
or at will; no compensation, actual expenses reimbursed. -/
def initialBoard : Body :=
  { name := corporateName
    seats := [{ count := 5, appointedBy := .commissionersCourt }]
    termYears := none   -- "must not be appointed for a term in excess of six years"
    quorum := .majorityOfFilled
    officers := ["President", "Vice President", "Secretary", "Treasurer"]
    compensated := false
    reimbursed := true }

/-- Art. Eight: maximum director term, years. -/
def maxDirectorTermYears : Nat := 6

/-- Art. Eight: initial directors' terms end August 1, 1987; the Articles were
signed August 13, 1981. Months from August 1981 to August 1987. -/
def initialTermMonths : Nat := (1987 - 1981) * 12

/-- Art. Eight: is an appointment's term lawful (years)? -/
def termOk (years : Nat) : Bool := years ≤ maxDirectorTermYears

/-- Art. Eight: removal by the governing body for cause or at will. -/
def mayRemoveDirector (byCounty : Bool) (_cause : Bool) : Bool := byCounty

/-- Art. Eight: a vacancy is filled by county appointment "until the
expiration of the term for which the vacating director had been appointed".
Years remaining. -/
def vacancyTermYears (originalTermYears yearsServed : Nat) : Nat :=
  originalTermYears - yearsServed

/-- Art. Eight: actual expenses are reimbursed (cents). -/
def reimbursedUnderArticles (actual : Nat) (_reasonable : Bool) : Nat := actual

/-- Art. Ten: the County authorized the Corporation by Resolution to act on its
behalf and approved the Articles; the Resolution is attached and made part
of the Articles. Modelled: the Corporation's acts on the County's behalf
must further the Resolution's public purposes. -/
def actOnCountyBehalfOk (furthersResolutionPurpose : Bool) : Bool := furthersResolutionPurpose

/-- Art. Eleven / Bylaws 5.01: no dividends; no net earnings to directors,
officers or any person; after the Board determines all expenses, bonds and
obligations are provided for, later net earnings go to the County.
Returns the share (cents) paid to the County. -/
def earningsToCounty (netEarnings : Nat) (obligationsProvidedFor : Bool) : Nat :=
  if obligationsProvidedFor then netEarnings else 0

/-- Art. Eleven / Bylaws 5.01: forbidden activities – propaganda, attempting to
influence legislation, or campaigning for or against a candidate. -/
def activityAllowed (propaganda lobbying campaign : Bool) : Bool :=
  !(propaganda || lobbying || campaign)

/-- Art. Eleven: dividends are never paid. -/
def dividend (_ : Nat) : Nat := 0

/-- Art. Twelve: the Board may adopt, amend or modify the Bylaws "as permitted
by the Act". -/
def boardAdoptsBylaws : Bool := true

/-- Art. Thirteen: on dissolution, funds and property go to the County after
debts and claims, never to private ownership. Returns what the County gets
(cents). -/
def dissolutionToCounty (assets debts : Nat) : Nat := assets - debts

/-! ### Bylaws -/

/-- Bylaws 1.01 and Art. VII: principal office – left blank in the text;
Art. VII allows another place "designated by written resolution". -/
structure Params where
  /-- Principal office address; blank ("_____") in both 1.01 and Art. VII. -/
  principalOffice : Option String := none
  /-- Number of directors in office, fixed by the County (2.01, 2.02). -/
  directors : Nat
  /-- Fiscal year start month, by Board resolution (5.04). -/
  fiscalYearStartMonth : Nat

/-- Bylaws 2.01: directors appointed by, and terms fixed by, the County. -/
def directorAppointer : Appointer := .commissionersCourt

/-- Bylaws 2.02: vacancies, including those from an increase in the number of
directors, filled for the unexpired term by the County. -/
def fillsVacancy : Appointer := .commissionersCourt

/-- Bylaws 2.03: the Board manages property and business and exercises all
corporate powers. -/
def boardExercisesAllPowers : Bool := true

/-- Bylaws 2.04: the annual meeting – first Monday of December at 1:30 p.m.
(minute 810 of the day), or the next secular day if that Monday is a legal
holiday; or another time and place fixed by written consent of all
directors. `firstMonday` is a day number; `holiday` and `secular` are
calendar facts (parameters). -/
def annualMeetingDay (firstMonday : Nat) (holiday : Nat → Bool) (secular : Nat → Bool) : Nat :=
  if !holiday firstMonday then firstMonday
  else if secular (firstMonday + 1) then firstMonday + 1
  else firstMonday + 2

/-- Bylaws 2.04: 1:30 p.m., in minutes after midnight. -/
def annualMeetingMinute : Nat := 13 * 60 + 30

/-- Bylaws 2.04: the annual meeting is at the principal office, unless all
directors consent in writing to another place. -/
def annualMeetingPlace (p : Params) (unanimousConsentPlace : Option String) : Option String :=
  unanimousConsentPlace.orElse fun _ => p.principalOffice

/-- Bylaws 2.05: regular meetings, other than the annual meeting, need no
notice. -/
def regularNeedsNotice : Bool := false

/-- Bylaws 2.06 and 2.05: notice required before each kind of meeting, in
minutes. -/
def noticeMinutes : MeetingKind → Nat
  | .annual => 0      -- fixed by the bylaws themselves
  | .regular => 0
  | .special => 3 * 24 * 60
  | .emergency => 2 * 60

/-- Bylaws 2.06: who may call. Special: the President; on written request of
two directors the President or Secretary *shall* call. Emergency: the
President, or at the request of two directors. -/
def mayCall (k : MeetingKind) (president secretary : Bool) (requestingDirectors : Nat) : Bool :=
  match k with
  | .special => president || (secretary && requestingDirectors ≥ 2)
  | .emergency => president || requestingDirectors ≥ 2
  | _ => true

/-- Bylaws 2.06: emergency notice must be personal. -/
def emergencyNoticeOk (personal : Bool) (givenAt meetingAt : Nat) : Bool :=
  personal && givenAt + noticeMinutes .emergency ≤ meetingAt

/-- Bylaws 2.06 with 3.01: special-meeting notice by mail counts from mailing. -/
def specialNoticeOk (mailedAt meetingAt : Nat) : Bool :=
  mailedAt + noticeMinutes .special ≤ meetingAt

/-- Bylaws 2.07: quorum, "a majority of the directors". The number of
directors is a parameter (see module doc). -/
def quorumOf (p : Params) : Nat := majorityOf p.directors

/-- Bylaws 2.07: an act of the Board. -/
def boardActs (p : Params) (present yes : Nat) : Bool :=
  present ≥ quorumOf p && carries yes present

/-- Bylaws 2.07: without a quorum, those present may only recess the meeting
by announcement until a quorum is present. -/
def mayOnlyRecess (p : Params) (present : Nat) : Bool := present < quorumOf p

/-- Bylaws 2.08: a meeting may be held without notice if all directors sign a
written waiver or all are present. -/
def noNoticeMeetingOk (p : Params) (waiverSigners present : Nat) : Bool :=
  waiverSigners == p.directors || present == p.directors

/-- Bylaws 2.09: action without a meeting by written consent signed by all
directors; effect of a unanimous vote. -/
def consentAction (p : Params) (signers : Nat) : Bool :=
  p.directors > 0 && signers == p.directors

/-- Bylaws 2.10: all Board meetings within Texas. -/
def meetingPlaceOk (inTexas : Bool) : Bool := inTexas

/-- Bylaws 2.11: books, records and minutes; inspection by any director (or
agent or attorney) for a proper purpose at a reasonable time; County access
at all times; County approves all programs and expenditures and annually
reviews financial statements. -/
def mayInspect (director properPurpose reasonableTime county : Bool) : Bool :=
  county || (director && properPurpose && reasonableTime)

/-- Bylaws 2.11: an expenditure is authorized only with County approval. -/
def expenditureOk (countyApproved : Bool) : Bool := countyApproved

/-- Bylaws 2.12: a committee is established by a majority of the *whole*
Board and has two or more directors. -/
def committeeOk (p : Params) (yes size : Nat) : Bool :=
  carries yes p.directors && size ≥ 2

/-- Bylaws 2.13: committees keep regular minutes and report when required. -/
def committeeDuties : List String := ["keep regular minutes", "report to the Board when required"]

/-- Bylaws 2.14: no compensation; "all reasonable expenses" reimbursed. -/
def reimbursedUnderBylaws (actual : Nat) (reasonable : Bool) : Nat :=
  if reasonable then actual else 0

/-- Bylaws 3.01: written notice by mail is given when mailed. -/
def noticeGivenAt (mailedAt : Nat) : Nat := mailedAt

/-- Bylaws 3.02: a signed written waiver, before or after, equals notice. -/
def waiverOk (written signed : Bool) : Bool := written && signed

/-- Bylaws 4.01: officers are chosen by the Board; President and Vice
President from among the directors; Secretary and Treasurer may be
outsiders; any offices may be combined except President with Secretary. -/
def officerEligible (office : String) (isDirector : Bool) : Bool :=
  if office == "President" || office == "Vice President" then isDirector else true

/-- Bylaws 4.01: combination rule. -/
def officeComboOk (offices : List String) : Bool :=
  !(offices.contains "President" && offices.contains "Secretary")

/-- Bylaws 4.02: officers are chosen at the first meeting and at each annual
meeting in odd-numbered years. -/
def electionYear (year : Nat) : Bool := year % 2 == 1

/-- Bylaws 4.03: officers serve until the second annual meeting thereafter
(or until successors qualify). Years served from election. -/
def officerTermYears : Nat := 2

/-- Bylaws 4.04: other officers and agents with terms and powers the Board
sets. -/
def otherOfficersBy : Appointer := .body

/-- Bylaws 4.05: removal by a majority of the whole Board; vacancy filled by
the Board. -/
def mayRemoveOfficer (p : Params) (yes : Nat) : Bool := carries yes p.directors

/-- Bylaws 4.06: the Board may require an officer's bond, in a sum and with
sureties it accepts, for faithful performance and return of property. -/
def bondRequired (boardRequires : Bool) : Bool := boardRequires

/-- Bylaws 4.07: the Texas Uniform Facsimile Signature of Public Officials
Act (Gov't Code ch. 618) applies to the Corporation. -/
def facsimileActApplies : Bool := true

/-- Bylaws 4.08: the President presides at all Board meetings. -/
def presides : String := "President"

/-- Bylaws 4.09: the President is ex officio a member of every standing
committee, supervises management, and sees orders carried out. -/
def presidentOnStandingCommittee (_committee : String) : Bool := true

/-- Bylaws 4.10: the President executes sealed instruments unless law
requires otherwise or the Board delegates signing to another. -/
def presidentExecutes (lawOtherwise delegated : Bool) : Bool := !(lawOtherwise || delegated)

/-- Bylaws 4.11: the Vice President acts for the President in absence or
disability. -/
def actingPresident (presidentAvailable : Bool) : String :=
  if presidentAvailable then "President" else "Vice President"

/-- Bylaws 4.12: Secretary's duties. -/
def secretaryDuties : List String :=
  ["attend all Board sessions", "record votes and minutes", "like duties for standing committees",
   "give notice of special meetings", "keep the seal and affix and attest it when authorized"]

/-- Bylaws 4.13: Treasurer's duties, unless bond resolutions or financing
documents provide otherwise. -/
def treasurerDuties (financingDocsProvideOtherwise : Bool) : List String :=
  if financingDocsProvideOtherwise then []
  else ["custody of funds and securities", "keep accounts", "deposit in designated depository",
        "disburse as Board orders with vouchers", "account at regular meetings or on request"]

/-- Bylaws 5.02: a full statement of business and condition prepared for each
annual meeting. -/
def annualStatementRequired : Bool := true

/-- Bylaws 5.03: a check is negotiable only when signed by at least one
officer (plus whoever the Board designates). -/
def checkNegotiable (officerSigners : Nat) (designatedSigned : Bool) : Bool :=
  officerSigners ≥ 1 && designatedSigned

/-- Bylaws 6.01: the seal – circular; outer circle "Harris County Industrial
Development Corporation"; inner circle "TEXAS" and a five-pointed star;
facsimiles may be used. -/
def sealText : String × String := ("Harris County Industrial Development Corporation", "TEXAS")
/-- Bylaws 6.01: points of the star. -/
def sealStarPoints : Nat := 5

/-- Bylaws 9.01: the Bylaws' own amendment test – quorum present, proposal in
the notice, majority of directors present. -/
def bylawAmendmentOk (a : BylawAmendment) : Bool :=
  a.present ≥ majorityOf a.inOffice && a.inNotice && carries a.yes a.present

/-- LG § 501.064(c): every bylaw amendment must also be consistent with state
law and the certificate of formation and approved by county resolution. -/
def bylawAmendmentOkStatute (a : BylawAmendment) : Bool :=
  bylawAmendmentOk a && a.consistent && a.countyApproved

/-! ## 3. Statements -/

/-- The Bylaws' test passes an amendment the statute rejects for want of
county approval. -/
theorem bylaw_amendment_omits_county_approval :
    bylawAmendmentOk ⟨5, 3, 5, true, false, true⟩ = true ∧
    bylawAmendmentOkStatute ⟨5, 3, 5, true, false, true⟩ = false := ⟨rfl, rfl⟩

/-- Statute-compliant implies Bylaw-compliant. -/
theorem statute_stricter (a : BylawAmendment) :
    bylawAmendmentOkStatute a = true → bylawAmendmentOk a = true := by
  simp [bylawAmendmentOkStatute]; intro h _ _; exact h

/-- Officers serve two years, elected only in odd years: consecutive election
years are two apart. -/
theorem officer_term_two_years (y : Nat) (h : electionYear y = true) :
    electionYear (y + 1) = false ∧ electionYear (y + officerTermYears) = true := by
  simp [electionYear, officerTermYears] at *; omega

/-- LG § 501.065(b): officer terms may not exceed three years. -/
theorem officer_term_within_statute : officerTermYears ≤ 3 := by decide

/-- The initial terms run no more than six years (72 months). -/
theorem initial_terms_within_six_years : initialTermMonths ≤ maxDirectorTermYears * 12 := by decide

theorem seven_year_term_unlawful : termOk 7 = false := rfl

/-- The reimbursement standards differ on an unreasonable actual expense. -/
theorem expense_standards_differ :
    reimbursedUnderArticles 500_00 false = 500_00 ∧ reimbursedUnderBylaws 500_00 false = 0 :=
  ⟨rfl, rfl⟩

/-- Three days' notice by mail counts from mailing (3.01), whatever the
delivery time. -/
theorem mailed_notice_counts_on_mailing (t : Nat) : specialNoticeOk t (t + 3 * 24 * 60) = true := by
  simp [specialNoticeOk, noticeMinutes]

/-- With the principal office blank and no unanimous consent, the annual
meeting has no place. -/
theorem annual_meeting_place_unset (d m : Nat) :
    annualMeetingPlace { directors := d, fiscalYearStartMonth := m } none = none := rfl

/-- Two directors can force a special meeting through the Secretary even if
the President refuses. -/
example : mayCall .special false true 2 = true := rfl
/-- One director alone cannot. -/
example : mayCall .special false true 1 = false := rfl

/-- Emergency meetings need personal notice. -/
theorem emergency_needs_personal (g t : Nat) : emergencyNoticeOk false g t = false := rfl

/-- With five directors, the quorum is three; a committee needs three votes
of the whole board even if only three attend. -/
example : quorumOf { directors := 5, fiscalYearStartMonth := 1 } = 3 := rfl
example : committeeOk { directors := 5, fiscalYearStartMonth := 1 } 3 2 = true := rfl
example : committeeOk { directors := 5, fiscalYearStartMonth := 1 } 2 2 = false := rfl

/-- Net earnings go to the County only once obligations are provided for. -/
theorem earnings_wait_for_obligations (n : Nat) : earningsToCounty n false = 0 := rfl

/-- Nothing goes to a private person on dissolution: whatever is not used for
debts goes to the County. -/
theorem dissolution_all_to_county (a d : Nat) (h : d ≤ a) :
    dissolutionToCounty a d + d = a := by simp [dissolutionToCounty]; omega

/-- A check signed by no officer is never negotiable. -/
theorem check_needs_officer (b : Bool) : checkNegotiable 0 b = false := rfl

/-- The Vice President may not be an outsider; the Treasurer may. -/
example : officerEligible "Vice President" false = false := rfl
example : officerEligible "Treasurer" false = true := rfl
example : officeComboOk ["President", "Secretary"] = false := rfl

/-- The County may dissolve or amend at any time unless contracts would be
impaired. -/
theorem county_route_respects_contracts (a b c : Bool) : countyRouteOk a b c true = false := by
  cases a <;> cases b <;> cases c <;> rfl

/-- Provisions encoded here. -/
def countyCites : List (Nat × String) :=
  [(3, "*ARTICLE_ONE"), (3, "*ARTICLE_TWO"), (3, "*ARTICLE_THREE"), (3, "*ARTICLE_FOUR"),
   (3, "*ARTICLE_FIVE"), (3, "*ARTICLE_SIX"), (3, "*ARTICLE_EIGHT"), (3, "*ARTICLE_TEN"),
   (3, "*ARTICLE_ELEVEN"), (3, "*ARTICLE_TWELVE"), (3, "ARTICLE_THIRTEEN"),
   (3, "SECTION_1.01"), (3, "SECTION_2.01"), (3, "SECTION_2.02"), (3, "SECTION_2.03"),
   (3, "SECTION_2.04"), (3, "SECTION_2.05"), (3, "SECTION_2.06"), (3, "SECTION_2.07"),
   (3, "SECTION_2.08"), (3, "SECTION_2.09"), (3, "SECTION_2.10"), (3, "SECTION_2.11"),
   (3, "SECTION_2.12"), (3, "SECTION_2.13"), (3, "SECTION_2.14"), (3, "SECTION_3.01"),
   (3, "SECTION_3.02"), (3, "SECTION_4.01"), (3, "SECTION_4.02"), (3, "SECTION_4.03"),
   (3, "SECTION_4.04"), (3, "SECTION_4.05"), (3, "SECTION_4.06"), (3, "SECTION_4.07"),
   (3, "SECTION_4.08"), (3, "SECTION_4.09"), (3, "SECTION_4.10"), (3, "SECTION_4.11"),
   (3, "SECTION_4.12"), (3, "SECTION_4.13"), (3, "SECTION_5.01"), (3, "SECTION_5.02"),
   (3, "SECTION_5.03"), (3, "SECTION_5.04"), (3, "SECTION_6.01"),
   (3, "ARTICLE_VII_PRINCIPAL_OFFICE"), (3, "SECTION_9.01")]

#guard countyCitesExist countyCites

/-- State law relied on: LG ch. 501 (Development Corporation Act) and Gov't
Code ch. 618 (facsimile signatures). -/
def cites : List (Code × String) :=
  [(.LG, "501.062"), (.LG, "501.064"), (.LG, "501.065"), (.LG, "501.073"), (.LG, "501.301"),
   (.LG, "501.302"), (.LG, "501.401"), (.GV, "618.001")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsIndustrialDev
