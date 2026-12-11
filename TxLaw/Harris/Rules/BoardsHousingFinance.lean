import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Housing Finance Corporation

The Articles of Incorporation (Order of 6-9-1980, amended 7-17-1980, 3-1-1988
and 9-18-2001; anchors `*ARTICLE_I` … `ARTICLE_XIII`) and the Bylaws
(Orders of 6-9-1980, 3-3-1983, 1-6-1988, 3-2-2005; Article I *Board of
Directors* … Article IV *General Provisions*) of the Harris County Housing
Finance Corporation, a corporation under the Texas Housing Finance
Corporations Act (now Local Government Code ch. 394). Written from
`data/derived/harris/text.jsonl` in the three passes of `TxLaw.Rules.Theft`:

1. **Types** – a meeting call, a notice, a resignation, an expense claim.
2. **The text, clause by clause** – the corporation's character (Arts. I–V),
   the board (Art. VI, Art. VIII, Bylaws I §§ 1–8), officers (Bylaws II),
   amendment (Art. XI, Bylaws III § 2), liability limits (Arts. XII, XIII),
   notice, resignation, written consent and records (Bylaws IV).
3. **Statements and proofs**.

Findings stated as theorems:
* Art. VI (as amended 7-17-1980) fixes the board at nine; Art. VIII still
  names an initial board of five. Bylaws I § 5 counts the quorum against
  "the directors fixed by the Articles" (nine), so the five initial directors
  could act only when every one of them was present
  (`initial_board_needs_everyone`), and with five seats vacant no quorum is
  possible at all (`five_vacancies_no_quorum`).
* Bylaws I § 8 caps a director's expense reimbursement at $150 per meeting
  attended; Bylaws II § 6 reimburses officers' "actual expenses" with no cap.
  Officers are not required to be directors, and nothing says which rule
  governs a director who is also an officer (`officer_reimbursement_uncapped`).
* Bylaws I § 4 requires two hours' notice of a special meeting; Bylaws IV § 4
  deems mailed notice given "on the day of such mailing". A notice posted two
  hours before the meeting is therefore sufficient though it cannot arrive
  in time (`mailed_notice_counts_on_mailing`).
* Bylaws II § 1 removes an officer by "a majority of the whole Board" but
  fills the vacancy by "a majority of the directors" – the second is read
  here as of directors in office; the other reading (of those present) is
  `vacancyFillReadingPresent` (`officer_fill_readings_differ`).
* Bylaws IV § 5 keeps a resigning director in office until a successor
  "has been elected or appointed and has qualified" – the same hold-over as
  Art. VI and LG § 394.021(c), so a resignation can never by itself open a
  vacancy (`director_resignation_never_opens_seat`).
* Art. IV cites "subsections (13) through (18) … of Section 13 of the Act",
  the numbering of the former Tex. Rev. Civ. Stat. art. 1528f; the powers now
  sit in LG ch. 394 (e.g. §§ 394.032, 394.039, 394.040) and the old section
  number has no counterpart in the corpus (comment at `homeMortgagePowers`).
* Bylaws III § 2 lets the Board amend the Bylaws by majority vote with no
  county approval; LG § 394.035 permits that. The Articles, by contrast, need
  the Commissioners Court (Art. XI, Bylaws III § 2, LG § 394.016).

Not modelled: the officers' duties beyond who signs, custody and minutes
(Bylaws II §§ 2–5 are encoded as lists of duties), the content of the
initial directors' and incorporators' addresses. Money in cents. This is a
reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsHousingFinance

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- Who may call a special meeting (Bylaws I § 4). -/
inductive Caller where
  | president
  | secretary
  /-- "a majority of the directors for the time being in office" -/
  | directors (count inOffice : Nat)
  /-- "upon advice or request by the Commissioners Court" -/
  | commissionersCourt
  | other
  deriving DecidableEq, Repr

/-- How a notice was given (Bylaws I § 4, IV § 4). -/
inductive NoticeMode where
  | inPerson | mail | telephone | telegraph | other
  deriving DecidableEq, Repr

/-- A director's or officer's resignation (Bylaws IV § 5). Days are day
numbers. -/
structure Resignation where
  written : Bool
  /-- Effective time stated in the resignation, if any. -/
  statedDay : Option Nat
  /-- Day the president or secretary received it. -/
  receivedDay : Nat
  /-- A director (rather than only an officer). -/
  director : Bool
  /-- Day a successor director was appointed and qualified, if any. -/
  successorQualifiedDay : Option Nat
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Articles of Incorporation -/

/-- Art. I: the corporate name. -/
def corporateName : String := "HARRIS COUNTY HOUSING FINANCE CORPORATION"

/-- Art. II: "a public non-profit corporation". -/
def isPublic : Bool := true
/-- Art. II. -/
def isNonProfit : Bool := true

/-- Art. III: duration is perpetual (`none` = no end date). -/
def durationYears : Option Nat := none

/-- Art. IV: organized "solely to carry out the purposes of the Texas Housing
Finance Corporations Act", with all its powers, expressly including the
home-mortgage powers of "subsections (13) through (18) … of Section 13 of the
Act". The section number is that of former art. 1528f; the codified powers
are in LG ch. 394 (see `cites`). Modelled as: an activity is within purpose
iff it is a purpose of the Act. -/
def withinPurpose (purposeOfAct : Bool) : Bool := purposeOfAct

/-- Art. IV: the listed home-mortgage powers, by the old subsection numbers. -/
def homeMortgagePowers : List Nat := [13, 14, 15, 16, 17, 18]

/-- Art. V: "The Corporation shall have no members." -/
def members : Nat := 0

/-- Art. VI (as amended 7-17-1980): nine directors, each appointed by written
resolution of the governing body of Harris County and a county resident;
two-year term "or until his or her successor is appointed"; removable at any
time, with or without cause, by written resolution of that body. -/
def board : Body :=
  { name := corporateName
    seats := [{ count := 9, appointedBy := .commissionersCourt }]
    termYears := some 2
    quorum := .majorityOfSeats
    officers := ["president", "vice president", "secretary", "treasurer"]
    compensated := false
    reimbursed := true }

/-- Art. VI: may this person be appointed director? -/
def eligibleDirector (countyResident byWrittenResolution : Bool) : Bool :=
  countyResident && byWrittenResolution

/-- Art. VI: a director remains in office until the term ends *and* a
successor is appointed (years since appointment). -/
def directorInOffice (yearsServed : Nat) (successorAppointed removed : Bool) : Bool :=
  !removed && (yearsServed < 2 || !successorAppointed)

/-- Art. VI: removal needs only a written resolution of the governing body;
cause is irrelevant. -/
def mayRemoveDirector (writtenCountyResolution _withCause : Bool) : Bool :=
  writtenCountyResolution

/-- Art. VI second paragraph: bylaws govern internal affairs only so far as
they are not inconsistent with the Articles, the Act, or other Texas law. -/
def bylawValid (consistentArticles consistentAct consistentLaw : Bool) : Bool :=
  consistentArticles && consistentAct && consistentLaw

/-- Art. VII: initial registered office and agent (data). -/
def initialRegisteredOffice : String × String :=
  ("Harris County Courthouse, 1001 Preston, Houston, Texas 77002", "JON LINDSAY")

/-- Art. VIII: "The number of directors constituting the initial Board of
Directors … is five (5)", each residing in Harris County. -/
def initialDirectors : Nat := 5

/-- Art. XI: the Articles may be amended (a) by the Board *with* county
approval, or (b) by written resolution of the governing body alone; either
way subject to the limits on impairing the corporation's contracts. -/
def articlesAmendmentValid (boardAdopted countyApproved countyResolution
    impairsContracts : Bool) : Bool :=
  !impairsContracts && ((boardAdopted && countyApproved) || countyResolution)

/-- Art. XII (added 3-1-1988): a director is not liable to the Corporation for
money damages for an act or omission as director, to the fullest extent the
statutes permit. `statutePermits` is that statutory limit, a parameter. -/
def directorLiableToCorp (statutePermits : Bool) : Bool := !statutePermits

/-- Art. XII/XIII: repeal or amendment is prospective only; a limit existing
when the act occurred survives. `actDay < amendDay` means the act predates
the change. -/
def limitSurvives (actDay amendDay : Nat) : Bool := actDay < amendDay

/-- Art. XIII (added 9-18-2001): an officer is not liable (to the Corporation
or any other person) for an act or omission as officer unless the conduct
was *not* exercised in good faith, with ordinary care, and in a manner
reasonably believed in the Corporation's best interest. -/
def officerLiable (goodFaith ordinaryCare bestInterest : Bool) : Bool :=
  !(goodFaith && ordinaryCare && bestInterest)

/-! ### Bylaws, Article I: Board of Directors -/

/-- Bylaws I § 1: nine directors, appointed and holding office under Art. VI. -/
def bylawSeats : Nat := 9

/-- Bylaws I § 2: meetings at a Texas place the Board sets, else at the
registered office. `none` = the Board made no determination. -/
def meetingPlace (boardChoice : Option String) (registeredOffice : String) : String :=
  boardChoice.getD registeredOffice

/-- Bylaws I § 2: the place must be in Texas. -/
def meetingPlaceOk (inTexas : Bool) : Bool := inTexas

/-- Bylaws I § 3: regular meetings need no advance notice when held at times
and places set by Board resolution. -/
def regularNeedsNotice (setByResolution : Bool) : Bool := !setByResolution

/-- Bylaws I § 4: who may call a special meeting. -/
def mayCallSpecial : Caller → Bool
  | .president => true
  | .secretary => true
  | .directors n inOffice => carries n inOffice
  | .commissionersCourt => true
  | .other => false

/-- Bylaws I § 4: the secretary gives notice "at least two (2) hours before
the meeting", in person or by mail, telephone or telegraph. Times in minutes. -/
def specialNoticeMinutes : Nat := 2 * 60

/-- Bylaws I § 4 with IV § 4: notice of a special meeting is good if given by
an allowed mode at least two hours ahead, *or* every director attends. For
mail, `givenAt` is the mailing time (IV § 4). -/
def specialNoticeOk (mode : NoticeMode) (givenAt meetingAt : Nat) (allPresent : Bool) : Bool :=
  allPresent ||
    ((mode == .inPerson || mode == .mail || mode == .telephone || mode == .telegraph) &&
      givenAt + specialNoticeMinutes ≤ meetingAt)

/-- Bylaws I § 4: any matter within the corporate purposes may be acted on
at a special meeting "unless otherwise indicated in the notice". -/
def specialMayAct (withinPurpose noticeRestricts : Bool) : Bool :=
  withinPurpose && !noticeRestricts

/-- Bylaws I § 5: quorum is a majority of the directors *fixed by the
Articles* (nine), regardless of vacancies. -/
def quorum : Nat := majorityOf bylawSeats

/-- Bylaws I § 5: an act of the Board – quorum present and a majority of
those present in favour (unless law requires more). -/
def boardActs (present yes : Nat) : Bool :=
  present ≥ quorum && carries yes present

/-- Bylaws I § 6: the president presides; in absence, the vice-president. -/
def presiding (presidentPresent vpPresent : Bool) : Option String :=
  if presidentPresent then some "president"
  else if vpPresent then some "vice-president" else none

/-- Bylaws I § 6: the secretary is meeting secretary; if absent, the presiding
officer may appoint "any person". -/
def meetingSecretary (secretaryPresent : Bool) (appointee : String) : String :=
  if secretaryPresent then "secretary" else appointee

/-- Bylaws I § 7: an executive committee is designated by resolution of "a
majority of the directors in office" and has at least two directors; it may
not act where law specifies action of the Board. -/
def execCommitteeValid (yes inOffice size : Nat) : Bool :=
  carries yes inOffice && size ≥ 2

/-- Bylaws I § 7: may the executive committee take this action? -/
def execMayAct (withinResolution lawRequiresBoard : Bool) : Bool :=
  withinResolution && !lawRequiresBoard

/-- Bylaws I § 7: the committee keeps minutes, records them, and reports. -/
def execDuties : List String := ["keep regular minutes", "record minutes in office books",
  "report to the Board from time to time"]

/-- Bylaws I § 8: directors receive no salary or compensation; actual
expenses are reimbursed "up to an amount of $150.00 per meeting attended".
Cents. -/
def directorCapPerMeeting : Nat := 150_00

/-- Bylaws I § 8: reimbursement for a director, given actual expenses and
meetings attended (cents). -/
def directorReimbursement (actual meetingsAttended : Nat) : Nat :=
  min actual (directorCapPerMeeting * meetingsAttended)

/-! ### Bylaws, Article II: Officers -/

/-- Bylaws II § 1: the required officers. -/
def requiredOffices : List String := ["president", "vice president", "secretary", "treasurer"]

/-- Bylaws II § 1: one person may hold several offices, but not president and
secretary together. -/
def officeComboOk (offices : List String) : Bool :=
  !(offices.contains "president" && offices.contains "secretary")

/-- Bylaws II § 1: "Terms of office shall not exceed two years." -/
def officerTermOk (years : Nat) : Bool := years ≤ 2

/-- Bylaws II § 1: removal of an officer, with or without cause, "by a vote of
a majority of the whole Board" (of the nine seats). -/
def mayRemoveOfficer (yes : Nat) : Bool := carries yes bylawSeats

/-- Bylaws II § 1: vacancy filled "by a vote of a majority of the directors".
Reading chosen: of the directors in office. -/
def fillsOfficerVacancy (yes inOffice : Nat) : Bool := carries yes inOffice

/-- The other reading of Bylaws II § 1: a majority of directors present. -/
def vacancyFillReadingPresent (yes present : Nat) : Bool := carries yes present

/-- Bylaws II § 2: the president is chief executive officer, in general
charge subject to the Board, presides, and may sign the listed instruments. -/
def presidentMaySign (instrument : String) : Bool :=
  ["bonds", "deeds", "conveyances", "franchises", "assignments", "mortgages", "notes",
   "contracts", "other obligations"].contains instrument

/-- Bylaws II § 3: the vice president acts for the president during absence
or inability; the VP's action is conclusive evidence of that absence. -/
def vpActionValid (vpActed : Bool) (presidentAbsent : Bool) : Bool :=
  -- Conclusive evidence: once the VP acted as president, absence is taken as
  -- established whatever the facts were.
  vpActed || presidentAbsent

/-- Bylaws II § 4: treasurer's duties. -/
def treasurerDuties : List String :=
  ["custody of funds and securities", "endorse for collection and deposit in designated banks",
   "sign receipts and vouchers", "receive statement of cash accounts when required",
   "keep full and accurate accounts", "give bond if Board requires"]

/-- Bylaws II § 4: the treasurer gives bond only if the Board requires it. -/
def treasurerBondRequired (boardRequires : Bool) : Bool := boardRequires

/-- Bylaws II § 5: secretary's duties. -/
def secretaryDuties : List String :=
  ["keep minutes", "give and serve notices", "sign with president or attest instruments",
   "charge of corporate books (not books of account)", "keep records open for inspection"]

/-- Bylaws II § 5: the records in the secretary's charge are open to inspection
"at all reasonable times … during normal business hours". -/
def recordsOpen (reasonableTime businessHours atOffice : Bool) : Bool :=
  reasonableTime && businessHours && atOffice

/-- Bylaws II § 6: officers receive no salary; actual expenses are reimbursed
(no cap is stated). Cents. -/
def officerReimbursement (actual : Nat) : Nat := actual

/-! ### Bylaws, Article III: Articles and Bylaws -/

/-- Bylaws III § 1: the Bylaws take effect on adoption by the Board. -/
def bylawsEffective (adoptedByBoard : Bool) : Bool := adoptedByBoard

/-- Bylaws III § 2, first route: Board files a written application naming the
amendment; the Commissioners Court by resolution finds it advisable,
authorizes it and approves its form; the Board then amends. -/
def boardRouteOk (writtenApplication specifiesAmendment courtFinds courtAuthorizes
    courtApprovesForm : Bool) : Bool :=
  writtenApplication && specifiesAmendment && courtFinds && courtAuthorizes && courtApprovesForm

/-- Bylaws III § 2, second route: the Commissioners Court alone, by
resolution, delivering articles of amendment to the Secretary of State. -/
def courtRouteOk (resolution deliveredToSOS : Bool) : Bool := resolution && deliveredToSOS

/-- Bylaws III § 2: "The Bylaws may be amended by majority vote of the Board".
Reading chosen: a Board act under I § 5 (quorum and majority of present). -/
def bylawAmendmentPasses (present yes : Nat) : Bool := boardActs present yes

/-- Bylaws III § 3: liberal construction and severability – an invalid part
leaves the rest standing. -/
def remainderStands (_partInvalid : Bool) : Bool := true

/-! ### Bylaws, Article IV: General provisions -/

/-- Bylaws IV § 1: principal office in Houston; a registered office and an
agent whose office is the registered office, continuously maintained in
Texas. -/
def officesOk (principalInHouston registeredInTexas agentAtRegistered : Bool) : Bool :=
  principalInHouston && registeredInTexas && agentAtRegistered

/-- Bylaws IV § 2: fiscal year "as determined by resolution of the Board" – a
parameter (start month). -/
structure Params where
  /-- Fiscal year start month, set by Board resolution (IV § 2). -/
  fiscalYearStartMonth : Nat
  /-- The seal, set by the Board (IV § 3). -/
  sealDesign : String

/-- Bylaws IV § 4: when is mailed notice given? On the day of mailing. -/
def noticeGivenDay (mailedDay : Nat) : Nat := mailedDay

/-- Bylaws IV § 4: attendance waives notice unless the director attends
"for the express purpose of objecting" to an unlawfully called meeting. -/
def attendanceWaives (attended objectingToCall : Bool) : Bool :=
  attended && !objectingToCall

/-- Bylaws IV § 4: a signed written waiver, before or after the time stated,
equals notice. -/
def writtenWaiverOk (written signed : Bool) : Bool := written && signed

/-- Bylaws IV § 4: notice need not state the business unless the Board
requires it. -/
def noticeMustStatePurpose (boardRequires : Bool) : Bool := boardRequires

/-- Bylaws IV § 5: the day a resignation takes effect, if it does: the stated
time or else receipt; acceptance is not needed; a director's resignation
waits for a qualified successor. -/
def resignationEffective (r : Resignation) : Option Nat :=
  if !r.written then none
  else
    let base := r.statedDay.getD r.receivedDay
    if r.director then r.successorQualifiedDay.map (max base) else some base

/-- Bylaws IV § 6: action without a meeting needs written consent signed by
all directors (or all committee members); it has the force of a unanimous
vote. -/
def consentAction (signers members : Nat) : Bool := members > 0 && signers == members

/-- Bylaws IV § 7: books and records of account and minutes of the Board. -/
def recordsKept : List String := ["books and records of account", "minutes of the Board"]

/-! ## 3. Statements -/

/-- The quorum is five of nine. -/
theorem quorum_is_five : quorum = 5 := rfl

/-- Art. VIII's initial board of five against the quorum of Bylaws I § 5:
the initial board could act only with every member present. -/
theorem initial_board_needs_everyone (present : Nat) (h : present ≤ initialDirectors) :
    present ≥ quorum ↔ present = initialDirectors := by
  simp [quorum, majorityOf, bylawSeats, initialDirectors] at *; omega

/-- With five of nine seats vacant, the four directors left can never make a
quorum. -/
theorem five_vacancies_no_quorum (present yes : Nat) (h : present ≤ 4) :
    boardActs present yes = false := by
  simp [boardActs, quorum, majorityOf, bylawSeats]; omega

/-- The Articles and Bylaws agree on nine seats. -/
theorem seats_agree : board.votingSeats = bylawSeats := rfl

/-- A director's reimbursement never exceeds $150 times meetings attended;
an officer's is uncapped: $1,000 of actual expenses for one meeting is
reimbursed in full to an officer but only $150 to a director. -/
theorem officer_reimbursement_uncapped :
    officerReimbursement 1_000_00 = 1_000_00 ∧ directorReimbursement 1_000_00 1 = 150_00 :=
  ⟨rfl, rfl⟩

theorem director_reimbursement_capped (a m : Nat) :
    directorReimbursement a m ≤ directorCapPerMeeting * m := Nat.min_le_right _ _

/-- Mailed notice two hours before the meeting satisfies Bylaws I § 4 because
IV § 4 deems it given on mailing. -/
theorem mailed_notice_counts_on_mailing (t : Nat) :
    specialNoticeOk .mail t (t + 120) false = true := by
  simp [specialNoticeOk, specialNoticeMinutes]

/-- Notice is not needed at all if every director is present. -/
theorem all_present_cures_notice (m : NoticeMode) (g t : Nat) :
    specialNoticeOk m g t true = true := by simp [specialNoticeOk]

/-- A minority of directors in office cannot call a special meeting. -/
theorem minority_cannot_call : mayCallSpecial (.directors 4 9) = false := rfl

/-- Removing an officer needs five votes of nine even at a meeting of five. -/
theorem officer_removal_needs_five (yes : Nat) : mayRemoveOfficer yes = true ↔ yes ≥ 5 := by
  simp [mayRemoveOfficer, carries, bylawSeats]; omega

/-- The two readings of "a majority of the directors" for filling an officer
vacancy differ: 3 votes at a meeting of 5 with 9 in office. -/
theorem officer_fill_readings_differ :
    fillsOfficerVacancy 3 9 = false ∧ vacancyFillReadingPresent 3 5 = true := ⟨rfl, rfl⟩

/-- A director's resignation, without a qualified successor, never takes
effect. -/
theorem director_resignation_never_opens_seat (r : Resignation)
    (hd : r.director = true) (hs : r.successorQualifiedDay = none) :
    resignationEffective r = none := by
  unfold resignationEffective; cases r.written <;> simp [hd, hs]

/-- An officer's written resignation with no stated time takes effect on
receipt. -/
theorem officer_resignation_on_receipt (d : Nat) :
    resignationEffective ⟨true, none, d, false, none⟩ = some d := rfl

/-- Officer terms of at most two years are within LG § 394.034's freedom
and the Bylaws' own cap. -/
theorem two_year_term_ok : officerTermOk 2 = true ∧ officerTermOk 3 = false := ⟨rfl, rfl⟩

/-- The county may amend the Articles alone, but never so as to impair
contracts. -/
theorem county_alone_may_amend :
    articlesAmendmentValid false false true false = true ∧
    articlesAmendmentValid false false true true = false := ⟨rfl, rfl⟩

/-- The Board cannot amend the Articles without county approval. -/
theorem board_alone_cannot_amend (i : Bool) : articlesAmendmentValid true false false i = false := by
  cases i <;> rfl

/-- An officer acting in good faith, with ordinary care, and in the reasonably
believed best interest is not liable; failing any one makes the officer
liable. -/
theorem officer_safe_harbor (g c b : Bool) :
    officerLiable g c b = false ↔ (g = true ∧ c = true ∧ b = true) := by
  cases g <;> cases c <;> cases b <;> simp [officerLiable]

/-- President and secretary cannot be combined; president and treasurer can. -/
example : officeComboOk ["president", "secretary"] = false := rfl
example : officeComboOk ["president", "treasurer"] = true := rfl

/-- Written consent must be unanimous. -/
example : consentAction 8 9 = false := rfl
example : consentAction 9 9 = true := rfl

/-- A meeting of five, three in favour, acts. -/
example : boardActs 5 3 = true := rfl

/-- The executive committee needs at least two members and a majority of
those in office. -/
example : execCommitteeValid 5 9 2 = true := rfl
example : execCommitteeValid 5 9 1 = false := rfl

/-- Provisions encoded here. -/
def countyCites : List (Nat × String) :=
  [(3, "*ARTICLE_I"), (3, "*ARTICLE_II"), (3, "ARTICLE_III"), (3, "*ARTICLE_IV"),
   (3, "*ARTICLE_V"), (3, "*ARTICLE_VI"), (3, "*ARTICLE_VIII"),
   (3, "*ARTICLE_XI"), (3, "*ARTICLE_XII"), (3, "ARTICLE_XIII"),
   (3, "Section_I_Powers,_Number_And_Term_Of_Office"), (3, "Section_2_Meetings_Of_Directors"),
   (3, "Section_3_Regular_Meetings"), (3, "Section_4_Special_Meeting"), (3, "Section_5_Quorum"),
   (3, "Section_6_Conduct_Of_Business"), (3, "Section_7_Executive_Committee"),
   (3, "Section_8_Compensation_Of_Directors"), (3, "Section_I_Titles_And_Terms_Of_Office"),
   (3, "Section_2_Powers_And_Duties_Of_The_President"), (3, "Section_3_Vice_President"),
   (3, "Section_4_Treasurer"), (3, "Section_5_Secretary"), (3, "Section_6_Compensation"),
   (3, "Section_1_Effective_Date"),
   (3, "Section_2_Amendments_To_Articles_Of_Incorporation_And_Bylaws"),
   (3, "Section_1_Principal_Office"), (3, "Section_2_Fiscal_Year"), (3, "Section_3_Seal"),
   (3, "Section_4_Notice_And_Waiver_Of_Notice"), (3, "Section_5_Resignations"),
   (3, "Section_6_Action_Without_A_Meeting_Of_Directors_Of_Committees"),
   (3, "Section_7_Books_And_Records")]

#guard countyCitesExist countyCites

/-- State law relied on: LG ch. 394 (Housing Finance Corporations). -/
def cites : List (Code × String) :=
  [(.LG, "394.016"), (.LG, "394.021"), (.LG, "394.025"), (.LG, "394.032"), (.LG, "394.033"),
   (.LG, "394.034"), (.LG, "394.035"), (.LG, "394.039"), (.LG, "394.040")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsHousingFinance
