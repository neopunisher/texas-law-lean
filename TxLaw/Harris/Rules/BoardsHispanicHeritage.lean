import TxLaw.Harris.Rules.BoardsCommon

/-!
# Harris County Code ch. 3: Hispanic Cultural Heritage Commission

The bylaws of the Hispanic Cultural Heritage Commission, an advisory board to
Commissioners Court (Orders of 7-28-2020 and 6-29-2021; state law reference
Loc. Gov't Code chs. 301, 316, 318, 331, 337, 391). Written from the text in
`data/derived/harris/text.jsonl` (chapter 3, provisions 423–426), in three
passes as in `TxLaw.Rules.Theft`:

1. **Types** – a candidate's qualifications, a vote.
2. **The text, clause by clause** – purpose and powers (Art. I), composition,
   terms, removal, vacancies, officers, meetings, quorum and voting (Art. II),
   the specific duties (Art. III) and amendment (Art. IV).
3. **Statements and proofs**.

The provisions sit in the code right after the Flood Resilience Task Force
bylaws with no heading of their own; the body is identified by Art. I.

Findings stated as theorems rather than settled silently:
* Quorum is "a simple majority of the appointed membership" (3 of 5) but
  issues are decided by "a simple majority vote of the commission members
  present", so two members of five can decide an issue
  (`two_of_five_decide`).
* Art. III requires the Commission's rules to be "reviewed and approved by the
  county commission" — no such body is defined; Commissioners Court is the
  likely meaning (`rulesApprover` names the choice).
* Art. I says the Commission has the powers "set forth in the Order adopted by
  ... commissioners court on June 29, 2021"; that Order is not in the data.
* Residence in Harris County is only a "whenever possible" qualification here,
  unlike most county bodies (`nonresident_possible`).
* Art. IV lets the Commission amend its own bylaws "in writing, at any time"
  with no stated vote, which sits against the Uniform Policy Sec 18.1 rule
  that bylaw changes are subject to Court approval.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BoardsHispanicHeritage

open TxLaw TxLaw.Rules TxLaw.Harris.Rules TxLaw.Harris.Rules.BoardsCommon

/-! ## 1. Types -/

/-- Art. II: the six "whenever possible" qualifications. -/
structure Candidate where
  knowsHarrisHistory : Bool := false
  harrisResident : Bool := false
  relevantBackground : Bool := false
  preservationInterest : Bool := false
  servedOnPreservationCommission : Bool := false
  communityServiceInterest : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Art. I: purpose — an advisory board to Commissioners Court on Hispanic
cultural heritage resources in Harris County. Advisory only: it recommends,
the Court decides. -/
def advisoryOnly : Bool := true

/-- Art. I, Powers: the Commission's powers are those of the Order of
June 29, 2021 (not in the data); a parameter listing them. -/
abbrev PowersOrder := String → Bool

/-- Art. II: meets "one or more" qualifications "whenever possible". -/
def meetsAQualification (c : Candidate) : Bool :=
  c.knowsHarrisHistory || c.harrisResident || c.relevantBackground ||
    c.preservationInterest || c.servedOnPreservationCommission || c.communityServiceInterest

/-- Art. II: five members appointed by Commissioners Court, two-year terms,
no compensation, chairman and vice-chairman elected by and from the members,
quorum a simple majority of the appointed membership. -/
def body : Body :=
  { name := "Hispanic Cultural Heritage Commission"
    seats := [⟨5, .commissionersCourt, true⟩]
    termYears := some 2
    quorum := .majorityOfFilled
    officers := ["Chairman", "Vice-Chairman"]
    compensated := false }

/-- Art. II: initial terms by place: odd places two years, even places one. -/
def firstTermYears (place : Nat) : Nat := if place % 2 = 1 then 2 else 1

/-- Art. II: removal and vacancies "only" by Commissioners Court. -/
def removedBy : Appointer := .commissionersCourt
def vacancyFilledBy : Appointer := .commissionersCourt

/-- Art. II: meets "at least monthly". -/
def meetingsOk (meetingsInMonth : Nat) : Bool := 1 ≤ meetingsInMonth

/-- Art. II: quorum is a simple majority of the appointed membership. -/
def hasQuorum (appointed present : Nat) : Bool := carries present appointed

/-- Art. II: issues decided by a simple majority of members present (with a
quorum). -/
def decided (appointed present yes : Nat) : Bool :=
  hasQuorum appointed present && carries yes present

/-- Art. III: the twelve duties. -/
inductive Duty where
  | recommendPreservationPlan | annualEndangeredInventory | adviseOnLandmarks
  | grantRecommendations | prepareRules | createCommittees | keepMinutes
  | recommendRecognition | recommendAwareness | recommendEducation
  | surveyLandmarks | reportToCourt
  deriving DecidableEq, Repr

def duties : List Duty :=
  [.recommendPreservationPlan, .annualEndangeredInventory, .adviseOnLandmarks,
   .grantRecommendations, .prepareRules, .createCommittees, .keepMinutes,
   .recommendRecognition, .recommendAwareness, .recommendEducation,
   .surveyLandmarks, .reportToCourt]

/-- Art. III: the endangered-resources inventory is annual. -/
def inventoryDue (yearsSinceLast : Nat) : Bool := 1 ≤ yearsSinceLast

/-- Art. III: committees are created "from among its membership" only. -/
def committeeOk (allMembers : Bool) : Bool := allMembers

/-- Art. III: rules take effect once "reviewed and approved by the county
commission". Choice: read as Commissioners Court. -/
def rulesApprover : Appointer := .commissionersCourt
def rulesEffective (approvedByApprover : Bool) : Bool := approvedByApprover

/-- Art. III: minutes record all actions and the reasons for them. -/
def minutesOk (recordsActions recordsReasons : Bool) : Bool := recordsActions && recordsReasons

/-- Art. IV: the Commission may amend in writing at any time; the Court may at
any time amend by order "in its sole discretion". -/
def amendmentValid (byCommissionInWriting byCourtOrder : Bool) : Bool :=
  byCommissionInWriting || byCourtOrder

/-! ## 3. Statements and proofs -/

theorem quorum_is_three : body.quorum.needed 5 5 = 3 := rfl

/-- With a bare quorum of three, two votes decide an issue: 40% of the
Commission. -/
theorem two_of_five_decide : decided 5 3 2 = true ∧ decided 5 2 2 = false := by decide

theorem initial_stagger :
    ((List.range 5).map (· + 1)).countP (fun p => firstTermYears p == 2) = 3 ∧
    ((List.range 5).map (· + 1)).countP (fun p => firstTermYears p == 1) = 2 := by decide

/-- A nonresident with a history background meets the qualifications. -/
theorem nonresident_possible : meetsAQualification { relevantBackground := true } = true := rfl

theorem twelve_duties : duties.length = 12 := rfl

theorem uncompensated : body.compensated = false := rfl

example : meetingsOk 0 = false := rfl
example : amendmentValid false true = true := rfl

/-- Provisions encoded here (chapter 3). -/
def countyCites : List (Nat × String) :=
  [(3, "*ARTICLE_I_PURPOSE_AND_POWERS"),
   (3, "*ARTICLE_II_COMPOSITION_OF_BOARD"),
   (3, "*ARTICLE_III_SPECIFIC_DUTIES"),
   (3, "ARTICLE_IV_BYLAWS")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BoardsHispanicHeritage
