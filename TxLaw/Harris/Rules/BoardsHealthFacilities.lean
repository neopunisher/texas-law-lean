import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Health Facilities Development Corporation

The Articles of Incorporation (Order of 3-11-1982; Articles One–Twelve) and the
Bylaws (Sections 1.1–6.1) of the Harris County Health Facilities Development
Corporation, a health facilities development corporation under the Health
Facilities Development Act (now Health and Safety Code ch. 221) sponsored by
Commissioners Court (the "Governing Body"). Written from
`data/derived/harris/text.jsonl` in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – actors and officers.
2. **The text, clause by clause** – the Articles, then the Bylaws: purpose and
   limits, board composition and tenure, special meetings and notice, quorum,
   written consent, committees, compensation, records, officers, fiscal year,
   office, seal, financial report, amendment, dissolution.
3. **Statements and proofs**, including comparisons with H&S §§ 221.024,
   221.025 and 221.029.

Findings stated as theorems rather than settled silently:
* Articles Art Seven allows a board of "not less than three" fixed by bylaws;
  the Bylaws fix seven and the original board was seven
  (`bylaws_within_articles`).
* Articles Art Seven gives all seven initial directors the same expiry date
  (April 1, 1984): the initial board was not staggered
  (`initial_terms_not_staggered`).
* Bylaws § 2.2: the board "shall not meet regularly"; officer elections
  (§ 3.1) and the annual financial statement (§ 4.4) happen "at the first
  meeting following each anniversary" – if no special meeting is called, there
  is never such a meeting, so neither happens (`no_meeting_no_election`).
* Bylaws § 3.1: elections follow every anniversary but officers hold two-year
  terms (`yearly_elections_two_year_terms`); two years is within the three-year
  cap of H&S § 221.025(b) (`officer_term_within_statute`).
* Bylaws § 2.2: mailed notice counts as given at the earlier of delivery or
  four days after mailing, and must be given three days ahead; undelivered
  mail must therefore go out seven days ahead (`mail_needs_seven_days`).
* Bylaws § 2.3: four of seven is a quorum, the same as the lesser-of rule of
  H&S § 221.029(d) (`quorum_matches_statute`).
* Bylaws § 2.5: an authority-exercising committee is created by "a majority of
  the directors in office", other committees by a majority at a meeting with a
  quorum – which can be as few as three (`other_committees_three_votes`) – or
  by the president alone.

Not modelled: bond resolutions; the content of the seal. This is a reading
aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsHealthFacilities

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

inductive Actor where
  | governingBody | board | president | vicePresident | secretary | treasurer
  | assistantSecretary | director | countyRepresentative | other
  deriving DecidableEq, Repr

/-! ## 2a. The Articles of Incorporation -/

/-- Art One; Bylaws § 1.1. -/
def name : String := "Harris County Health Facilities Development Corporation"

/-- Art Two: a nonprofit public corporation and a health facilities development
corporation under the Act. Art Five: no members, nonstock. -/
structure Character where
  nonprofit : Bool := true
  members : Nat := 0
  stock : Bool := false
  deriving DecidableEq, Repr

def character : Character := {}

/-- Art Three: perpetual duration (`none` = no end date). -/
def duration : Option Nat := none

/-- Art Four; Bylaws § 1.2: a project is within the purpose if the board finds
it required, necessary or convenient for health care, research or education
within Texas. -/
def withinPurpose (boardFinding inTexas forHealthResearchOrEducation : Bool) : Bool :=
  boardFinding && inTexas && forHealthResearchOrEducation

/-- Art Four; Bylaws § 1.2: limits on the corporation's conduct. -/
structure Conduct where
  earningsToPrivatePerson : Bool := false
  substantialLobbying : Bool := false
  campaignActivity : Bool := false
  operatedForProfit : Bool := false
  deriving DecidableEq, Repr

def conductPermitted (c : Conduct) : Bool :=
  !c.earningsToPrivatePerson && !c.substantialLobbying && !c.campaignActivity && !c.operatedForProfit

/-- Art Four: bonds of the corporation are not obligations of the State, the
County or any political subdivision. -/
def bondsObligateCounty : Bool := false

/-- Art Six: the articles may be amended under the Act when the Governing Body
by resolution finds it advisable or directs it; the Governing Body may alter
the corporation's structure, programs or activities at any time, subject only
to the bar on impairing contracts. -/
def articlesAmendable (governingBodyResolution lawfulUnderAct : Bool) : Bool :=
  governingBodyResolution && lawfulUnderAct

def mayAlterCorporation (impairsContracts : Bool) : Bool := !impairsContracts

/-- Art Seven: the number of directors the bylaws may fix ("not less than
three"). -/
def articlesMinDirectors : Nat := 3

/-- Art Seven; Bylaws § 2.1: a director's term, years, is at most six. -/
def directorTermOk (years : Nat) : Bool := years ≤ 6

/-- Art Seven: the original board: seven, all with terms expiring April 1,
1984 (represented as the year). -/
def initialExpiries : List Nat := [1984, 1984, 1984, 1984, 1984, 1984, 1984]

/-- Art Seven; Bylaws § 2.1: removal by the Governing Body for cause or at will. -/
def mayRemoveDirector (a : Actor) : Bool := a == .governingBody

/-- Art Seven; Bylaws § 2.6: no compensation; reimbursement of actual expenses
(in cents). -/
def directorPay (actualExpenses : Nat) : Nat := actualExpenses

/-- Art Seven; Bylaws § 2.1: a vacancy is filled by the Governing Body for the
balance of the vacating director's term (in the same unit as the inputs). -/
def vacancyTerm (termLength elapsed : Nat) : Nat := termLength - elapsed

/-- Art Nine: bylaws are adopted and amended by the board, every adoption,
amendment, substitution or repeal being subject to Governing Body approval. -/
def bylawChangeEffective (boardAdopted governingBodyApproved : Bool) : Bool :=
  boardAdopted && governingBodyApproved

/-- Art Ten: dissolution requires that all bonds and obligations be paid or
provided for and a written Governing Body resolution. -/
def mayDissolve (obligationsDischarged writtenResolution : Bool) : Bool :=
  obligationsDischarged && writtenResolution

/-- Art Ten: on dissolution all funds and property vest in Harris County, never
in private ownership. -/
def assetsVestIn : String := "Harris County, Texas"

/-- Art Twelve: the sponsoring entity is Commissioners Court of Harris County,
which by resolution authorized the corporation to act on its behalf and
approved the articles. -/
def sponsor : Actor := .governingBody

/-! ## 2b. The Bylaws -/

/-- § 2.1: seven directors, appointed by Commissioners Court for terms it fixes
(≤ 6 years), holding over until a successor qualifies. -/
def directors : Nat := 7

/-- §§ 2.1, 2.3, 3.1: the board. -/
def body : Body where
  name := name
  seats := [⟨directors, .commissionersCourt, true⟩]
  termYears := none  -- fixed by Commissioners Court per appointment, at most 6
  quorum := .fixed 4
  officers := ["President", "Vice-President", "Secretary", "Treasurer", "Assistant Secretary"]
  reimbursed := true

/-- § 2.2: who may call a special meeting: the secretary, the president, or
written request of any two directors. -/
def specialMeetingCalled (by_ : Actor) (directorsRequestingInWriting : Nat) : Bool :=
  by_ == .secretary || by_ == .president || directorsRequestingInWriting ≥ 2

/-- § 2.2: the day mailed notice counts as given: the earlier of delivery or
four days after deposit (days counted from deposit; `none` = not delivered). -/
def mailedNoticeGiven (deliveredAfter : Option Nat) : Nat :=
  match deliveredAfter with
  | some d => min d 4
  | none => 4

/-- § 2.2: notice is adequate if given at least 3 days ahead, or, on an
emergency declared by the president or any two directors, personally at least
2 hours ahead. Times in hours. -/
def noticeOk (emergency personal : Bool) (hoursBefore : Nat) : Bool :=
  if emergency then personal && 2 ≤ hoursBefore else 72 ≤ hoursBefore

/-- § 2.2: who may declare an emergency. -/
def mayDeclareEmergency (by_ : Actor) (directorsDeclaring : Nat) : Bool :=
  by_ == .president || directorsDeclaring ≥ 2

/-- § 2.2: meetings are held in Harris County at the place in the notice. -/
def placeOk (inHarrisCounty : Bool) : Bool := inHarrisCounty

/-- § 2.2: attendance waives notice unless the director attends to object that
the meeting is not lawfully called; a written waiver, before or after, is
equivalent to notice. -/
def noticeWaived (attended objecting writtenWaiver : Bool) : Bool :=
  (attended && !objecting) || writtenWaiver

/-- § 2.2: the notice need not state the business, except an amendment
(§ 5.1). -/
def noticeMustStateBusiness (amendment : Bool) : Bool := amendment

/-- § 2.3: four directors are "necessary and sufficient"; the act of a majority
of those present at a meeting with a quorum is the board's act; without a
quorum the directors present may only recess. -/
def actOfBoard (present yes : Nat) : Bool := present ≥ 4 && carries yes present

/-- § 2.4: action without a meeting by written consent signed by all directors
(or all members of a committee); it equals a unanimous vote. -/
def writtenConsentValid (signed membersOfBody : Nat) : Bool := signed == membersOfBody && membersOfBody > 0

/-- § 2.5: a committee exercising board authority: created by a majority of the
directors in office; two or more persons, all directors. -/
def authorityCommitteeOk (inOffice yes size allDirectors : Nat) : Bool :=
  carries yes inOffice && size ≥ 2 && allDirectors == size

/-- § 2.5: other committees: by a majority at a meeting with a quorum, or by
the president; members need not be directors. -/
def otherCommitteeCreated (byPresident : Bool) (present yes : Nat) : Bool :=
  byPresident || actOfBoard present yes

/-- § 2.7: who may inspect books and records: any director (or agent or
attorney) for a proper purpose at a reasonable time; County representatives
at all times. -/
def mayInspect (a : Actor) (properPurposeReasonableTime : Bool) : Bool :=
  a == .countyRepresentative || (a == .director && properPurposeReasonableTime)

/-- § 2.7: Commissioners Court approves all programs and expenditures. -/
def expenditureApproved (commissionersCourtApproved : Bool) : Bool := commissionersCourtApproved

/-- § 3.1: officers are directors; one person may hold several offices except
president and secretary together. `offices` = offices held by one person. -/
def officeHoldingOk (offices : List Actor) : Bool :=
  !(offices.contains .president && offices.contains .secretary)

/-- § 3.1: officer term, years. -/
def officerTermYears : Nat := 2

/-- § 3.1: an officer is removable by whoever elects or appoints that officer,
when in their judgment the corporation's interests are served. -/
def mayRemoveOfficer (electorOrAppointer : Bool) : Bool := electorOrAppointer

/-- § 3.1: when officers are elected: at the first meeting, at the first
meeting after each anniversary of incorporation, and after a vacancy.
`meetingsAfterAnniversary` = meetings held in that interval. -/
def electionHeld (meetingsAfterAnniversary : Nat) : Bool := meetingsAfterAnniversary ≥ 1

/-- § 3.1: the board may require an officer to give a bond. -/
def mayRequireBond : Actor := .board

/-- §§ 3.2–3.6: who acts for an absent or disabled officer. -/
def substitute : Actor → Option Actor
  | .president => some .vicePresident
  | .secretary => some .assistantSecretary
  | _ => none

/-- § 3.2: the president signs legal instruments when the board authorizes,
unless the board delegates signing to another officer or agent. -/
def signs (boardAuthorized delegatedElsewhere : Bool) : Option Actor :=
  if boardAuthorized then (if delegatedElsewhere then some .other else some .president) else none

/-- §§ 3.4, 3.5: secretary's records and treasurer's books are open at all times
to any director and to any representative of Harris County. -/
def officerRecordsOpenTo (a : Actor) : Bool := a == .director || a == .countyRepresentative

/-- § 3.5: the treasurer's custody is subject to bond resolutions; funds are
deposited in depositories the board designates. -/
def depositOk (boardDesignated : Bool) : Bool := boardDesignated

/-- § 4.1: the fiscal year is set by board resolution (a parameter: its first
month). -/
def fiscalYearStart (boardResolution : Nat) : Nat := boardResolution

/-- § 4.2: books and records are kept at the principal office (1100 Esperson
Building, Houston). -/
def principalOffice : String := "1100 Esperson Building, Houston, Texas"

/-- § 4.3: the seal is not needed to execute an instrument unless the board
says so. -/
def sealRequired (boardSpecified : Bool) : Bool := boardSpecified

/-- § 4.4: a full statement of business and condition at the first meeting
after each anniversary of incorporation. -/
def financialStatementDue (meetingsAfterAnniversary : Nat) : Bool := meetingsAfterAnniversary ≥ 1

/-- § 5.1: amendment by a majority of directors present at a meeting with a
quorum, the amendment stated in the notice, and Commissioners Court approval. -/
def amendmentAdopted (present yes : Nat) (inNotice courtApproved : Bool) : Bool :=
  actOfBoard present yes && inNotice && courtApproved

/-! ## 3. Statements and proofs -/

theorem bylaws_within_articles : articlesMinDirectors ≤ directors ∧ initialExpiries.length = directors := by
  decide

theorem initial_terms_not_staggered : initialExpiries.all (· == 1984) = true := rfl

theorem no_meeting_no_election : electionHeld 0 = false ∧ financialStatementDue 0 = false := by decide

theorem yearly_elections_two_year_terms (y : Nat) : y + officerTermYears > y + 1 := by
  unfold officerTermYears; omega

/-- H&S § 221.025(b): an officer's term may not exceed three years. -/
theorem officer_term_within_statute : officerTermYears ≤ 3 := by decide

/-- Undelivered mail is "given" four days after deposit; it must be given three
days before the meeting, so it goes out at least seven days ahead. -/
theorem mail_needs_seven_days (depositDaysBefore : Nat)
    (h : depositDaysBefore - mailedNoticeGiven none ≥ 3) : depositDaysBefore ≥ 7 := by
  simp [mailedNoticeGiven] at h; omega

/-- H&S § 221.029(d): quorum is the lesser of a majority of the bylaw number
and a bylaw-fixed number of at least three. -/
def statuteQuorum (bylawNumber fixed : Nat) : Nat := min (majorityOf bylawNumber) fixed

theorem quorum_matches_statute : statuteQuorum directors 4 = 4 ∧ majorityOf directors = 4 := by decide

theorem other_committees_three_votes : otherCommitteeCreated false 4 3 = true := by decide

theorem authority_committee_needs_four : authorityCommitteeOk 7 3 2 2 = false ∧
    authorityCommitteeOk 7 4 2 2 = true := by decide

theorem president_secretary_incompatible :
    officeHoldingOk [.president, .secretary] = false ∧ officeHoldingOk [.president, .treasurer] = true := by
  decide

theorem consent_must_be_unanimous : writtenConsentValid 6 7 = false := by decide

example : noticeOk true true 2 = true := rfl
example : noticeOk false false 48 = false := rfl
example : mailedNoticeGiven (some 2) = 2 := rfl
example : mayDissolve true false = false := rfl
example : conductPermitted { campaignActivity := true } = false := rfl
example : amendmentAdopted 4 3 true false = false := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "ARTICLE_ONE"), (3, "ARTICLE_TWO"), (3, "ARTICLE_THREE"), (3, "ARTICLE_FOUR"),
   (3, "ARTICLE_FIVE"), (3, "ARTICLE_SIX"), (3, "ARTICLE_SEVEN"), (3, "ARTICLE_NINE"),
   (3, "ARTICLE_TEN"), (3, "ARTICLE_TWELVE"),
   (3, "SECTION_1.1_Name"), (3, "SECTION_1.2_Purpose"),
   (3, "SECTION_2.1_Number,_Appointment_And_Tenure"), (3, "SECTION_2.2_Meetings"),
   (3, "SECTION_2.3_Quorum"), (3, "SECTION_2.4_Unanimous_Consent_Of_Directors"),
   (3, "SECTION_2.5_Committees"), (3, "SECTION_2.6_Compensation_Of_Directors"),
   (3, "SECTION_2.7_Corporate_Records"), (3, "SECTION_3.1_Officers"),
   (3, "SECTION_3.2_President"), (3, "SECTION_3.3_Vice-President"),
   (3, "SECTION_3.4_Secretary"), (3, "SECTION_3.5_Treasurer"),
   (3, "SECTION_3.6_Assistant_Secretary"), (3, "SECTION_4.1_Fiscal_Year"),
   (3, "SECTION_4.2_Principal_Office"), (3, "SECTION_4.3_Seal"),
   (3, "SECTION_4.4_Financial_Report"), (3, "SECTION_5.1_Amendments")]

#guard countyCitesExist countyCites

def cites : List (Code × String) :=
  [(.HS, "221.024"), (.HS, "221.025"), (.HS, "221.029")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsHealthFacilities
