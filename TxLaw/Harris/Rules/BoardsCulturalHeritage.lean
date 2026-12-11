import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: African American Cultural Heritage Commission

The Commission's bylaws (Commission established January 28, 2020; bylaws
adopted September 28, 2021), Arts. I–V. Written from the text in
`data/derived/harris/text.jsonl`:

1. **Types** – places, qualifications, duties.
2. **The text, clause by clause** – purpose and powers, composition, terms and
   places, removal, vacancies and holdover, officers, meetings, quorum,
   voting, duties, open meetings and notice, amendment.
3. **Statements and proofs.**

Terms in years; meeting frequency in months.

Findings stated as theorems rather than settled silently:
* Art. II: initial places – odd places two years, even places one year – make
  expirations alternate three seats and two seats each year
  (`expirations_alternate`).
* Art. II fixes the quorum "at the time the chair ... calls the meeting to
  order", and issues are decided by a majority of members *present*; so once a
  meeting has started with three members, a single member left in the room
  decides (`lone_member_can_decide`).
* Art. II's qualifications apply only "whenever possible" – none is a bar
  (`unqualified_member_allowed`).
* Art. V lets the Commission amend its bylaws "at any time" with no Court
  approval; the county's Uniform Policies (ch. 3, Sec 18.1) make bylaw changes
  "subject to approval by Commissioners Court". Read together, a Commission
  amendment is effective under one and not the other
  (`amendment_readings_differ`).
* Art. III(5): rules "reviewed and approved by the county commission" – no
  body by that name exists; read as Commissioners Court (a choice).
* The text sets no officer term and no officer election date.

Indices 423–426 of the chapter repeat these bylaws for a second commission
(another file); not compared here. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsCulturalHeritage

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- Art. II's qualifications, met "whenever possible". -/
structure Qualifications where
  knowsCountyHistory : Bool := false
  resident : Bool := false
  relevantBackground : Bool := false
  preservationInterest : Bool := false
  preservationCommissionExperience : Bool := false
  communityServiceInterest : Bool := false
  deriving DecidableEq, Repr

/-- Art. III: the Commission's duties. -/
inductive Duty where
  | recommendPreservationPlan
  | annualEndangeredInventory
  | adviseOnLandmarksAndDistricts
  | assistGrants
  | prepareRules
  | createCommittees
  | keepMinutes
  | recommendRecognition
  | recommendPublicAwareness
  | recommendEducationPrograms
  | surveyAndInventoryLandmarks
  | reportToCourt
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Art. I: an advisory board to Commissioners Court on identification,
recognition, preservation, education, designation, rehabilitation, outreach
and funding for culturally and historically significant landmarks and
structures; its powers are those "set forth in the Order adopted by Harris
County commissioners court on January 28, 2020" – a document not in the data,
hence a parameter. -/
structure Powers where
  /-- The powers the January 28, 2020 Order grants (not in the data). -/
  fromOrder : List String
  deriving Repr

def advisoryOnly : Bool := true

/-- Art. II: five members appointed by Commissioners Court. -/
def memberCount : Nat := 5

/-- Art. II: the qualifications are preferences ("whenever possible"), not
eligibility tests: anyone appointed by the Court is eligible. -/
def eligible (_q : Qualifications) (appointedByCourt : Bool) : Bool := appointedByCourt

/-- Art. II: "shall serve without compensation". -/
def compensated : Bool := false

/-- Art. II: two-year terms. -/
def termYears : Nat := 2

/-- Art. II: Place `p` (1–5) first serves two years if odd, one year if even. -/
def initialTerm (p : Nat) : Nat := if p % 2 = 1 then 2 else 1

def places : List Nat := [1, 2, 3, 4, 5]

/-- Does Place `p` expire at the end of year `t` (`t ≥ 1`)? -/
def expiresIn (p t : Nat) : Bool :=
  t ≥ initialTerm p && (t - initialTerm p) % termYears == 0

def expiringIn (t : Nat) : Nat := (places.filter fun p => expiresIn p t).length

/-- The Commission as a `Body`: quorum a majority of the *appointed*
membership (so vacancies reduce it). -/
def commission : Body where
  name := "African American Cultural Heritage Commission"
  seats := [{ count := memberCount, appointedBy := .commissionersCourt }]
  termYears := some termYears
  quorum := .majorityOfFilled
  officers := ["Chair", "Vice-Chair"]

/-- Art. II: removal "only by commissioners court"; vacancies "only" filled
by it. -/
def mayRemove (by_ : Appointer) : Bool := by_ == .commissionersCourt
def mayFillVacancy (by_ : Appointer) : Bool := by_ == .commissionersCourt

/-- Art. II: holdover – a member whose term has expired remains "until a
successor is appointed". -/
def stillServing (termExpired successorAppointed : Bool) : Bool :=
  !termExpired || !successorAppointed

/-- Art. II: chair and vice-chair "elected by and from the members". -/
def officerEligible (isMember : Bool) : Bool := isMember

/-- Art. II: "shall meet at least monthly". `gapMonths` between meetings. -/
def meetingFrequencyOk (gapMonths : Nat) : Bool := gapMonths ≤ 1

/-- Art. II: quorum is a simple majority of the appointed membership,
"determined at the time the chair ... calls the meeting to order". -/
def quorumAtCall (appointed presentAtCall : Nat) : Bool :=
  commission.hasQuorum appointed presentAtCall

/-- Art. II: "All issues shall be decided by a simple majority vote of the
commission members present" – present when the vote is taken; the quorum was
fixed at the call to order. -/
def decides (appointed presentAtCall presentAtVote yes : Nat) : Bool :=
  quorumAtCall appointed presentAtCall && carries yes presentAtVote

/-- Art. III: the duties, all mandatory ("shall"). -/
def duties : List Duty :=
  [.recommendPreservationPlan, .annualEndangeredInventory, .adviseOnLandmarksAndDistricts,
   .assistGrants, .prepareRules, .createCommittees, .keepMinutes, .recommendRecognition,
   .recommendPublicAwareness, .recommendEducationPrograms, .surveyAndInventoryLandmarks,
   .reportToCourt]

/-- Art. III(2): the endangered-resources inventory is annual. `monthsSince`
the last one, in months. -/
def inventoryCurrent (monthsSince : Nat) : Bool := monthsSince ≤ 12

/-- Art. III(5): rules and procedures take effect once reviewed and approved
("by the county commission", read as Commissioners Court). -/
def rulesEffective (courtApproved : Bool) : Bool := courtApproved

/-- Art. III(7): minutes record all actions "and the reasons for taking such
actions". -/
def minutesOk (recordsActions recordsReasons : Bool) : Bool := recordsActions && recordsReasons

/-- Art. IV: meetings, records and activities open to the public (Gov't Code
Title 5, Subtitle A); written notice of date, hour, place and subject under
§ 551.041; notice of all meetings to the County Attorney, who advises the
Commission. -/
structure Notice where
  date : Bool
  hour : Bool
  place : Bool
  subject : Bool
  toCountyAttorney : Bool
  deriving DecidableEq, Repr

def noticeOk (n : Notice) : Bool := n.date && n.hour && n.place && n.subject && n.toCountyAttorney

/-- Art. V: the Commission may amend in writing at any time; Commissioners
Court may amend by order at any time. -/
def amendmentEffectiveBylaws (inWriting byCommission byCourtOrder : Bool) : Bool :=
  (byCommission && inWriting) || byCourtOrder

/-- Ch. 3 Sec 18.1 (Uniform Policies): bylaw changes "subject to approval by
Commissioners Court". -/
def amendmentEffectiveUniformPolicy (courtApproved : Bool) : Bool := courtApproved

/-! ## 3. Statements -/

/-- Expirations: three seats (1, 3, 5) in even years, two (2, 4) in odd
years. -/
theorem expirations_alternate :
    (List.range 6).map (fun t => expiringIn (t + 1)) = [2, 3, 2, 3, 2, 3] := by decide

theorem quorum_of_full_commission : commission.hasQuorum 5 3 = true ∧
    commission.hasQuorum 5 2 = false := by decide

/-- With two vacancies, two members make a quorum. -/
theorem quorum_with_vacancies : commission.hasQuorum 3 2 = true := by decide

theorem lone_member_can_decide : decides 5 3 1 1 = true := by decide

theorem unqualified_member_allowed : eligible {} true = true := rfl

theorem amendment_readings_differ :
    amendmentEffectiveBylaws true true false = true ∧
      amendmentEffectiveUniformPolicy false = false := by decide

theorem holdover_serves : stillServing true false = true := rfl

example : meetingFrequencyOk 2 = false := rfl

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(3, "ARTICLE_I_PURPOSE_AND_POWERS"), (3, "ARTICLE_II_COMPOSITION_OF_BOARD"),
   (3, "ARTICLE_III_SPECIFIC_DUTIES"), (3, "ARTICLE_IV_MEETINGS_AND_RECORDS"),
   (3, "ARTICLE_V_BYLAWS")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.GV, "551.041"), (.LG, "318.001"), (.LG, "201.002")]

#guard TxLaw.Rules.citesExist cites

end TxLaw.Harris.Rules.BoardsCulturalHeritage
