import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Harris County Community Land Trust Management Corporation

Two documents (Order of 3-9-2021): the corporation's **Certificate of
Formation** (Articles I–XV, XVII, XVIII) and its **Bylaws** (Articles I–XII).
The corporation is a Business Organizations Code ch. 22 nonprofit directed by
the Harris County Housing Finance Corporation (HCHFC) under Local Government
Code ch. 394, created to run the Community Land Trust of LG ch. 373B.
Written from `data/derived/harris/text.jsonl`, in three passes:

1. **Types** – a vote of a board, an expenditure, a property action.
2. **The text, clause by clause** – certificate first (`cert*`), then bylaws
   (`bylaws*`).
3. **Statements and proofs**.

Money is in cents.

Findings stated as theorems rather than settled silently:
* Dissolution: Certificate Art. XV gives HCHFC's board "irrevocable power ...
  by a majority vote ... to unilaterally direct the dissolution"; Bylaws Art. XI
  requires a unanimous vote of *both* boards "to discontinue operating"; Bylaws
  Art. XII repeats the HCHFC majority power. A 4–3 HCHFC vote dissolves under
  the certificate and fails under Art. XI (`dissolution_conflict`).
* Officers: Certificate Art. XI has HCHFC *approve nominations* and the
  corporation's board *elect* all officers; Bylaws Art. IV has HCHFC *select*
  the Chair outright (`chair_selection_conflict`).
* Budget: Bylaws Art. VII needs both boards for a "major change" (over $500),
  but only the corporation's board for a non-budgeted expenditure over $500.
  A $600 unbudgeted expense is both (`unbudgeted_600_readings`). Exactly $500
  is neither "major" nor over the Board threshold: the Chair alone
  (`exactly_500_chair_alone`).
* Certificate Art. IX: no action may be taken unless HCHFC "appointees or
  designees" are a majority of the board; Bylaws Art. IV lets the corporation's
  own board submit nominees for HCHFC approval. Whether such approved nominees
  are HCHFC "designees" is open (`hchfcDesigneeIncludesApproved`, a parameter,
  and `control_test_depends_on_reading`).
* Bylaws Art. IV makes the Secretary an ex officio *non-voting* member of the
  board, so a board of nine directors plus a non-director Secretary has ten
  members of whom nine vote (`secretary_seat`).
* Bylaws Art. IV: the board will grow from five to nine; quorum is a majority
  of filled seats, so the five-member initial board needs three
  (`initial_quorum`).
* Wrong cross-references: Bylaws Art. V cites "Section I(B)(1) above" (the
  bylaws have no sections; the borrowing power is in Art. I, "Powers") and
  "Section V(A)(3)" (read as Art. V's resident-placement paragraph). Bylaws
  Arts. IV, VI name the "Harris County Housing Finance Committee" and Art. IV
  "Harris County Finance Corporation" for HCHFC. Certificate numbering skips
  Art. XVI; its execution line is dated 2020, before the 2021 approval.
* Dissolution distributees: Certificate Art. XV allows HCHFC, the County or a
  501(c)(4) organization; Bylaws Art. XII allows HCHFC or "any organization
  qualifying ... by applicable state and federal law" (`distributees_differ`).

Not modelled: the tax-law tests of 501(c)(4) and 170(c)(2) themselves, which
are parameters (`TaxStatus`). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsLandTrust

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- A vote of one board: yes votes, members present, seats filled. -/
structure Vote where
  yes : Nat
  present : Nat
  filled : Nat
  deriving DecidableEq, Repr

/-- "a majority vote" of a board, read as a majority of those present at a
meeting with a quorum (Bylaws Art. IV, Voting). -/
def Vote.majority (v : Vote) : Bool :=
  2 * v.present > v.filled && carries v.yes v.present

/-- A majority of the whole board (seats filled). -/
def Vote.majorityOfBoard (v : Vote) : Bool := carries v.yes v.filled

/-- Unanimous: every filled seat votes yes. -/
def Vote.unanimous (v : Vote) : Bool := v.filled > 0 && v.yes == v.filled

/-- Two-thirds of the board (Bylaws Arts. IV, VIII). -/
def Vote.twoThirdsOfBoard (v : Vote) : Bool := twoThirds v.yes v.filled

/-- Whether an activity is permitted to a 501(c)(4) organization, or one to which
contributions are deductible under 170(c)(2). A parameter: the Internal
Revenue Code tests are outside the data. -/
structure TaxStatus where
  permittedTo501c4 : Bool
  permittedTo170c2 : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text: Certificate of Formation -/

/-- Cert. Art. I: the corporation's name. -/
def name : String := "HARRIS COUNTY COMMUNITY LAND TRUST MANAGEMENT CORPORATION"

/-- Cert. Art. III (and Bylaws Art. I, Mission): the purposes, as a checklist.
The corporation aids HCHFC with the Community Land Trust (LG ch. 373B), is
formed under BOC ch. 22, is directed by HCHFC under LG ch. 394, and operates
exclusively for 501(c)(4) purposes. -/
structure Purpose where
  aidsHchfcWithClt : Bool
  directedByHchfc : Bool
  exclusively501c4 : Bool
  deriving DecidableEq, Repr

/-- Cert. Art. III: an activity is within purpose only if all three hold. -/
def withinPurpose (p : Purpose) : Bool :=
  p.aidsHchfcWithClt && p.directedByHchfc && p.exclusively501c4

/-- Cert. Art. III: the CLT model — the trust (corporation, or under Bylaws
Art. I the "Trustee entity" HCHFC) owns the land; residents own or lease the
improvements; affordability is kept by a long-term ground lease. -/
structure CltHolding where
  trustOwnsLand : Bool
  residentOwnsOrLeasesImprovements : Bool
  groundLease : Bool
  deriving DecidableEq, Repr

/-- Cert. Art. III. -/
def cltConforms (h : CltHolding) : Bool :=
  h.trustOwnsLand && h.residentOwnsOrLeasesImprovements && h.groundLease

/-- Cert. Art. IV (and Bylaws Art. I, Powers): all nonprofit powers "including
the power to issue bonds, notes or other obligations", except activities not
permitted to a 501(c)(4) or 170(c)(2) organization. Reading: "or" — the
activity must be permitted to at least one. -/
def mayCarryOn (t : TaxStatus) : Bool := t.permittedTo501c4 || t.permittedTo170c2

/-- Cert. Art. IV: no inurement, except reasonable compensation to employees and
payments in furtherance of purposes. -/
def mayPay (toInsider reasonableCompForServices furtherance : Bool) : Bool :=
  !toInsider || reasonableCompForServices || furtherance

/-- Cert. Art. V: the narrower test — every activity must be permitted to an
organization exempt under 501(c)(4) (no 170(c)(2) alternative). -/
def mayCarryOnArtV (t : TaxStatus) : Bool := t.permittedTo501c4

/-- Cert. Art. V: no lobbying ("propaganda or otherwise attempting to influence
legislation") and no campaign intervention. -/
def politicalActivityAllowed (_lobbying _campaign : Bool) : Bool := !(_lobbying || _campaign)

/-- Cert. Art. V: distributions to directors, officers or individuals only as
reasonable compensation for services actually performed. -/
def mayDistribute (reasonableCompForServicesPerformed : Bool) : Bool :=
  reasonableCompForServicesPerformed

/-- Cert. Art. V: the corporation's obligations are not debt of the State,
Harris County, HCHFC or any political subdivision. Who is liable on a note? -/
def liableOnObligations (entity : String) : Bool := entity == "Corporation"

/-- Cert. Art. VI (and Bylaws Art. III): no members or capital stock (and no
shareholders). -/
def members : Nat := 0

/-- Cert. Art. VII: initial bylaws approved first by HCHFC's board (majority),
then by the initial board (majority). Order matters: `hchfcFirst`. -/
def initialBylawsAdopted (hchfc board : Vote) (hchfcFirst : Bool) : Bool :=
  hchfc.majority && board.majority && hchfcFirst

/-- Cert. Art. VIII: the certificate is amended "as provided in the By-Laws"
(Bylaws Art. VIII: two-thirds of the board and HCHFC approval). -/
def certAmendmentRoute : String := "Bylaws Art. VIII"

/-- Cert. Art. IX: the initial board has five directors. -/
def initialDirectors : Nat := 5

/-- Cert. Art. IX: whether a director nominated by the corporation's board and
approved by HCHFC counts among the "appointees or designees" of HCHFC. A
parameter: the text does not say. -/
abbrev hchfcDesigneeIncludesApproved := Bool

/-- Cert. Art. IX: "No action shall be taken ... when appointees or designees of
[HCHFC] do not constitute a majority of the Board". `direct` = directors HCHFC
nominated; `approved` = directors the board submitted and HCHFC approved. -/
def actionPermitted (reading : hchfcDesigneeIncludesApproved)
    (direct approved board : Nat) : Bool :=
  carries (direct + (if reading then approved else 0)) board

/-- Cert. Art. X (and Bylaws Art. IV): powers HCHFC reserves. -/
inductive Reserved where
  | controlResources | controlName | approveExpenditurePlans | receiveIncome
  deriving DecidableEq, Repr

/-- Cert. Art. X. -/
def reserved : List Reserved :=
  [.controlResources, .controlName, .approveExpenditurePlans, .receiveIncome]

/-- Cert. Art. X: HCHFC's right to income is net of "reasonable expenditures
and reasonable reserves". Cents. -/
def incomeToHchfc (income expenditures reserves : Nat) : Nat :=
  income - expenditures - reserves

/-- Cert. Art. XI: an officer takes office only after HCHFC approves the
nomination *and* the board elects (at the annual meeting; initial officers at
the first meeting; vacancies at any meeting, after HCHFC approval). -/
def officerSeatedCert (hchfcApproved boardElected : Bool) : Bool :=
  hchfcApproved && boardElected

/-- Cert. Art. XII: a public nonprofit corporation, an instrumentality of HCHFC. -/
def instrumentalityOf : String := "Harris County Housing Finance Corporation"

/-- Cert. Art. XIV (and Bylaws Art. IX): a director or officer sued as such is
indemnified for liability and reasonable expenses, except on matters adjudged
misconduct; the right is not exclusive. -/
def indemnified (suedAsDirectorOrOfficer adjudgedMisconduct : Bool) : Bool :=
  suedAsDirectorOrOfficer && !adjudgedMisconduct

/-- Cert. Art. XV: HCHFC's board dissolves by majority at a regular meeting. -/
def dissolvedCert (hchfc : Vote) (regularMeeting : Bool) : Bool :=
  hchfc.majority && regularMeeting

/-- Who may receive remaining assets on dissolution. -/
inductive Distributee where
  | hchfc | county | org501c4 | otherQualifiedOrg | director | officer | member
  deriving DecidableEq, Repr

/-- Cert. Art. XV: HCHFC, or at its board's discretion the County or a
501(c)(4) organization; never a director or officer. -/
def mayReceiveCert : Distributee → Bool
  | .hchfc | .county | .org501c4 => true
  | _ => false

/-- Cert. Art. XV: assets go out only after liabilities and dissolution costs.
Cents. -/
def distributable (assets liabilities costs : Nat) : Nat := assets - liabilities - costs

/-- Cert. Art. XVIII: effective on filing with the Secretary of State;
perpetual existence subject to Art. XV. -/
def inExistence (filed dissolved : Bool) : Bool := filed && !dissolved

/-! ## 2. The text: Bylaws -/

/-- Bylaws Art. IV (Directors): no compensation; expenses may be reimbursed. -/
def board : Body :=
  { name := "Board of Directors, Harris County Community Land Trust Management Corporation"
    seats := [⟨9, .body, true⟩, ⟨1, .exOfficio, false⟩]
    termYears := some 4
    quorum := .majorityOfFilled
    officers := ["Chair", "Vice-Chair", "Secretary", "Treasurer"]
    compensated := false
    reimbursed := true }

/-- Bylaws Art. IV: the target size. -/
def targetDirectors : Nat := 9

/-- Bylaws Art. IV: directors are nominated by HCHFC's board (majority) or
submitted to it by the corporation's board (majority) and approved, then
elected by a majority of the corporation's board. -/
def directorElected (nominatedOrApprovedByHchfc : Bool) (election : Vote) : Bool :=
  nominatedOrApprovedByHchfc && election.majority

/-- Bylaws Art. IV: a director filling a vacancy serves the remainder of the
four-year term. Years. -/
def vacancyTerm (yearsServedByPredecessor : Nat) : Nat := 4 - yearsServedByPredecessor

/-- Bylaws Art. IV: until nine are filled, no extra approval is needed to add
directors beyond nomination and election. -/
def extraApprovalNeeded (seated : Nat) : Bool := seated ≥ targetDirectors

/-- Bylaws Art. IV: removal at any time, with or without cause, by majority of
either board. -/
def removed (ownBoard hchfc : Vote) : Bool := ownBoard.majority || hchfc.majority

/-- Bylaws Art. IV: resignation in writing to the Chairman. -/
def resignationValid (written toChair : Bool) : Bool := written && toChair

/-- Bylaws Art. IV (Conflict of Interest): directors are fiduciaries and act in
good faith. -/
def fiduciaryOk (goodFaith dueRegard : Bool) : Bool := goodFaith && dueRegard

/-- Bylaws Art. IV (Meetings): who may call a special meeting. -/
inductive Caller where
  | chair | secretary | twoOfficers | twoHchfcDirectors | other
  deriving DecidableEq, Repr

/-- Bylaws Art. IV. -/
def mayCallSpecial : Caller → Bool
  | .other => false
  | _ => true

/-- Bylaws Art. IV (Meetings): the annual meeting is held within Texas;
meetings are subject to the Open Meetings Act. -/
def annualMeetingOk (inTexas omaNotice : Bool) : Bool := inTexas && omaNotice

/-- Bylaws Art. IV (Quorum): a majority of filled seats is "necessary and
sufficient". -/
def quorumPresent (filled present : Nat) : Bool := board.hasQuorum filled present

/-- Bylaws Art. IV (Voting): majority of directors present, one vote each;
authenticated proxies accepted. Proxies count as votes. -/
def passes (yesInPerson yesProxy present proxies : Nat) : Bool :=
  carries (yesInPerson + yesProxy) (present + proxies)

/-- Bylaws Art. IV (Officers): the Chair is selected by HCHFC; other officers by
majority of the board after HCHFC majority approval. -/
def chairSeatedBylaws (hchfcSelected : Bool) : Bool := hchfcSelected

/-- Bylaws Art. IV: other officers. -/
def otherOfficerSeated (hchfcApproved : Bool) (v : Vote) : Bool :=
  hchfcApproved && v.majority

/-- Bylaws Art. IV (Chair): the Chair calls special meetings "upon five days
notice". Days. -/
def chairSpecialNoticeDays : Nat := 5

/-- Bylaws Art. IV (Chair): each committee has at least two members and a
committee chair. -/
def committeeOk (size : Nat) (hasChair : Bool) : Bool := size ≥ 2 && hasChair

/-- Bylaws Art. IV (Chair): charges go to committees within 30 days of taking
office. Day numbers. -/
def chargesDue (tookOffice : Nat) : Nat := tookOffice + 30

/-- Bylaws Art. IV (Chair/Treasurer): who signs: the Chair, attested by the
Secretary; fiscal documents may be signed by the Treasurer. -/
def maySign (officer : String) (fiscal : Bool) : Bool :=
  officer == "Chair" || (fiscal && officer == "Treasurer")

/-- Bylaws Art. IV (Secretary): an ex officio member of the board with no vote. -/
def secretaryVotes : Bool := false

/-- Bylaws Art. IV (Other Positions): new officer positions by two-thirds. -/
def newOfficerPosition (v : Vote) : Bool := v.twoThirdsOfBoard

/-- Bylaws Art. IV (Board Reservations): the corporation's board keeps powers to
monitor resources and compliance, recommend a budget, identify properties,
review expenditure plans and coordinate with Community Services, so far as they
do not conflict with HCHFC's reserved powers. -/
def boardPowerEffective (conflictsWithHchfc : Bool) : Bool := !conflictsWithHchfc

/-- Bylaws Art. V (Attainment of Capital): applying for funds needs a majority
of both boards. -/
def mayApplyForFunds (hchfc own : Vote) (otherwiseProhibited : Bool) : Bool :=
  hchfc.majority && own.majority && !otherwiseProhibited

/-- Bylaws Art. V (Acquisition): within the fiscal year's approved budget, the
board's majority suffices; otherwise HCHFC must first approve a revised budget.
Cents. -/
def mayAcquire (cost budgetRemaining : Nat) (own : Vote) (revisedBudgetApproved : Bool) : Bool :=
  own.majority && (cost ≤ budgetRemaining || revisedBudgetApproved)

/-- Bylaws Art. V (Resident Placement): a ground lease is approved by majority,
if it meets corporate policy and Community Services approved the document; any
two directors may pull it. -/
def leaseApproved (v : Vote) (meetsPolicy csdApproved : Bool) (pullingDirectors : Nat) : Bool :=
  v.majority && meetsPolicy && csdApproved && pullingDirectors < 2

/-- Bylaws Art. V (Ground Lease Fees): fees need both the board and HCHFC and
must be uniform and non-discriminatory. -/
def feeApproved (board hchfc uniform : Bool) : Bool := board && hchfc && uniform

/-- Bylaws Art. V (Property Management): issues needing legal action or
third-party collection go to HCHFC's board. -/
def escalate (needsLegalOrCollection boardJudges : Bool) : Bool :=
  needsLegalOrCollection || boardJudges

/-- Bylaws Art. V (Property Dissolution): sale or transfer needs both boards'
majorities, and for occupied property the resident's written consent. -/
def maySell (own hchfc : Vote) (occupied writtenConsent : Bool) : Bool :=
  own.majority && hchfc.majority && (!occupied || writtenConsent)

/-- Bylaws Art. VI: the Finance and Audit Committee has three members; HCHFC
approves the budget before it is enacted. -/
def financeCommitteeSize : Nat := 3

/-- Bylaws Art. VI: the budget is enacted only with HCHFC approval, before the
fiscal year starts. -/
def budgetEnacted (hchfcApproved preparedBeforeFY : Bool) : Bool :=
  hchfcApproved && preparedBeforeFY

/-- Bylaws Art. VI: ad hoc committees last until their purpose is done. -/
def adHocActive (purposeAccomplished : Bool) : Bool := !purposeAccomplished

/-- Bylaws Art. VII: the $500.00 threshold. Cents. -/
def threshold : Nat := 500_00

/-- Bylaws Art. VII: who must approve a non-budgeted expenditure. -/
inductive Approver where
  | chair | board | boardAndHchfc
  deriving DecidableEq, Repr

/-- Bylaws Art. VII: non-budgeted expenditure rule ("$500.00 or less": the
Chair; "in excess of": the Board). -/
def approverExpenditure (amount : Nat) : Approver :=
  if amount ≤ threshold then .chair else .board

/-- Bylaws Art. VII: a "major change in the budget" (over $500, counting a series
of small changes cumulatively) needs the Board and a majority of HCHFC. -/
def approverBudgetChange (cumulative : Nat) : Approver :=
  if cumulative > threshold then .boardAndHchfc else .chair

/-- Bylaws Art. VII: fiscal year July 1–June 30. Month of the fiscal year's
start. -/
def fiscalYearStartMonth : Nat := 7

/-- Bylaws Art. VIII: amending the bylaws or articles: two-thirds of the board
and HCHFC approval; proposals go to the Secretary for circulation first. -/
def amended (v : Vote) (hchfcApproved circulated : Bool) : Bool :=
  v.twoThirdsOfBoard && hchfcApproved && circulated

/-- Bylaws Art. VIII: Robert's Rules govern unless the bylaws provide otherwise. -/
def rulesOfOrder : String := "Robert's Rules of Order"

/-- Bylaws Art. X: anyone with a conflict discloses it and takes no part.
Applies to directors, officers, committee members, agents and employees. -/
def mayTakePart (conflict : Bool) : Bool := !conflict

/-- Bylaws Art. X: "Community Services Department" means HCHFC's authorized
agent, or its replacement, without amendment. -/
def csdMeans (replacement : Option String) : String :=
  replacement.getD "Harris County Community Services Department"

/-- Bylaws Art. XI: discontinuing operations needs unanimous votes of both boards. -/
def discontinued (own hchfc : Vote) : Bool := own.unanimous && hchfc.unanimous

/-- Bylaws Art. XII: HCHFC dissolves by majority at a regular meeting (as
Cert. Art. XV). -/
def dissolvedBylaws (hchfc : Vote) (regularMeeting : Bool) : Bool :=
  hchfc.majority && regularMeeting

/-- Bylaws Art. XII: assets go to HCHFC or any organization qualifying under
law; never to a member, director or officer. -/
def mayReceiveBylaws : Distributee → Bool
  | .hchfc | .county | .org501c4 | .otherQualifiedOrg => true
  | _ => false

/-! ## 3. Statements and proofs -/

/-- A 4–3 HCHFC vote: dissolution under the certificate, but not the unanimity
that Bylaws Art. XI asks to discontinue operations. -/
theorem dissolution_conflict :
    dissolvedCert ⟨4, 7, 7⟩ true = true ∧ discontinued ⟨5, 5, 5⟩ ⟨4, 7, 7⟩ = false := by
  decide

/-- Certificate: HCHFC only approves the Chair's nomination and the board
elects; Bylaws: HCHFC selects. A Chair HCHFC selects whom the board voted down
is seated under the bylaws and not under the certificate. -/
theorem chair_selection_conflict :
    chairSeatedBylaws true = true ∧ officerSeatedCert true false = false := by decide

/-- Bylaws Art. VII: a $600 unbudgeted expense is a Board matter as an
expenditure but a two-board matter as a budget change. -/
theorem unbudgeted_600_readings :
    approverExpenditure 600_00 = .board ∧ approverBudgetChange 600_00 = .boardAndHchfc := by
  decide

/-- Bylaws Art. VII: exactly $500 is the Chair's alone under either rule. -/
theorem exactly_500_chair_alone :
    approverExpenditure 500_00 = .chair ∧ approverBudgetChange 500_00 = .chair := by decide

/-- Certificate Art. IX: five directors, two HCHFC-nominated and two
board-submitted-and-approved: action is allowed on one reading only. -/
theorem control_test_depends_on_reading :
    actionPermitted true 2 2 5 = true ∧ actionPermitted false 2 2 5 = false := by decide

/-- Bylaws Art. IV: ten seats, nine voting. -/
theorem secretary_seat : board.allSeats = 10 ∧ board.votingSeats = 9 := by decide

/-- Bylaws Art. IV: the initial five-member board needs three for a quorum. -/
theorem initial_quorum : quorumPresent 5 3 = true ∧ quorumPresent 5 2 = false := by decide

/-- Cert. Art. XV vs Bylaws Art. XII: "any organization qualifying for such
distribution by applicable state and federal law" may receive under the bylaws;
under the certificate only HCHFC, the County or a 501(c)(4) organization. -/
theorem distributees_differ :
    mayReceiveCert .otherQualifiedOrg = false ∧ mayReceiveBylaws .otherQualifiedOrg = true := by
  decide

/-- Neither document lets a director or officer receive assets. -/
theorem insiders_excluded (d : Distributee) (h : d = .director ∨ d = .officer) :
    mayReceiveCert d = false ∧ mayReceiveBylaws d = false := by
  rcases h with h | h <;> subst h <;> decide

/-- Cert. Art. V is narrower than Art. IV: an activity permitted only to
170(c)(2) organizations passes Art. IV's test and fails Art. V's. -/
theorem art_v_narrower : mayCarryOn ⟨false, true⟩ = true ∧ mayCarryOnArtV ⟨false, true⟩ = false := by
  decide

/-- Bylaws Art. V: an occupied property cannot be sold without written consent,
whatever the boards vote. -/
theorem occupied_needs_consent (a b : Vote) : maySell a b true false = false := by
  simp [maySell]

/-- Bylaws Art. V: two directors suffice to pull a lease the majority approved. -/
example : leaseApproved ⟨5, 9, 9⟩ true true 2 = false := by decide

/-- Bylaws Art. VIII: 6 of 9 is two-thirds; 5 of 9 is not. -/
example : amended ⟨6, 9, 9⟩ true true = true ∧ amended ⟨5, 9, 9⟩ true true = false := by decide

/-- Cert. Art. XIV: no indemnity for adjudged misconduct. -/
example : indemnified true true = false := rfl

/-- A director filling a vacancy after one year serves three. -/
example : vacancyTerm 1 = 3 := rfl

/-- Cert. Art. V: Harris County is not liable on the corporation's notes. -/
example : liableOnObligations "Harris County" = false := rfl

/-! ## Citations -/

/-- The provisions of chapter 3 this block encodes. -/
def countyCites : List (Nat × String) :=
  [(3, "ARTICLE_I_Name_Of_Corporation:"), (3, "ARTICLE_III_Purpose:"),
   (3, "ARTICLE_IV_Powers:"), (3, "ARTICLE_V_Prohibitions:"), (3, "ARTICLE_VI_Members:"),
   (3, "ARTICLE_VII_By-Laws:"), (3, "ARTICLE_VIII_Amendment:"),
   (3, "ARTICLE_IX_Director_Manner_Of_Election:"), (3, "ARTICLE_X_Directors:"),
   (3, "ARTICLE_XI_Officers:"), (3, "ARTICLE_XII_Corporation_Type:"),
   (3, "ARTICLE_XIV_INDEMNIFICATION:"), (3, "ARTICLE_XV_Dissolution:"),
   (3, "ARTICLE_XVIII_Terms_Of_Existence:"), (3, "ARTICLE_I"),
   (3, "ARTICLE_III_Shareholders:"), (3, "ARTICLE_IV"), (3, "ARTICLE_V"), (3, "ARTICLE_VI"),
   (3, "ARTICLE_VII"), (3, "ARTICLE_VIII"), (3, "ARTICLE_IX_INDEMNIFICATION:"),
   (3, "ARTICLE_X"), (3, "ARTICLE_XI"), (3, "ARTICLE_XII")]

#guard countyCitesExist countyCites

/-- State statutes the documents rest on: LG ch. 373B (community land trusts),
LG ch. 394 (housing finance corporations), BOC ch. 22 (nonprofits), Gov't Code
ch. 551 (open meetings). -/
def cites : List (Code × String) :=
  [(.LG, "373B.001"), (.LG, "394.001"), (.BO, "22.001"), (.GV, "551.002")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsLandTrust
