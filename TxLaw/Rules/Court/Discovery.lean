import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Civ. P. 190, 194.2(a), 194.4(b), 196.2, 197.2, 198.2: discovery

Which discovery level governs, its limits, when the discovery period runs, and
when disclosures and responses are due. Written from
`data/derived/text/TRCP.jsonl`.

**Not modelled.** What must be disclosed (194.2(b), 194.3), objections and
privilege (193), depositions (199–203) beyond the hour limits, the grounds for
reopening or modifying a plan (190.2(c), 190.5), withdrawal of admissions
(198.3), and discovery the rule excepts (190.6: Rules 202 and 621a). Rule
194.2(c)'s exempt proceedings are an input. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.Discovery

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- What decides the level. -/
structure Suit where
  /-- Governed by the expedited actions process of Rule 169. -/
  expedited : Bool := false
  divorce : Bool := false
  children : Bool := false
  /-- The value of the marital estate a party pleads, in dollars. -/
  pleadedEstate : Nat := 0
  familyCode : Bool := false
  /-- The parties agree Rule 190.3 should apply. -/
  agreedLevel2 : Bool := false
  /-- The court has ordered a plan under Rule 190.4. -/
  orderedPlan : Bool := false
  deriving DecidableEq, Repr

inductive Level where
  | one
  | two
  | three
  deriving DecidableEq, Repr

/-- 190.2(a): does Level 1 apply? -/
def rule190_2a (s : Suit) : Bool :=
  s.expedited ||
  (s.divorce && !s.children && decide (0 < s.pleadedEstate) && decide (s.pleadedEstate ≤ 250000)
    && !s.agreedLevel2)

/-- 190.2–190.4: the level. A court's plan (Level 3) displaces the others. -/
def level (s : Suit) : Level :=
  if s.orderedPlan then .three else if rule190_2a s then .one else .two

/-- The limits on one party or side; `none` where the rule sets no number. -/
structure Limits where
  depositionHours : Nat
  interrogatories : Nat
  requestsForProduction : Option Nat
  requestsForAdmission : Option Nat
  deriving DecidableEq, Repr

/-- 190.2(b)(2)–(5): each party. -/
def rule190_2b : Limits := ⟨20, 15, some 15, some 15⟩

/-- 190.3(b)(2)–(3): each side. `opposingExperts` counts the experts the other
side designates: each over two adds six hours. -/
def rule190_3b (opposingExperts : Nat) : Limits :=
  ⟨50 + 6 * (opposingExperts - 2), 25, none, none⟩

/-- The default limits of the suit's level; under Level 3 the order may change
them, and 190.4(b) keeps those of 190.2 or 190.3 otherwise. -/
def limits (s : Suit) (opposingExperts : Nat) : Limits :=
  if rule190_2a s then rule190_2b else rule190_3b opposingExperts

/-- 194.2(a): initial disclosures, 30 days after the first answer or general
appearance; a party served or joined later, 30 days after that. -/
def rule194_2a (holiday : Holidays) (firstAnswer : Day) (servedOrJoined : Option Day := none) :
    Day :=
  match servedOrJoined with
  | some j => rule4 holiday (firstAnswer.later j) 30
  | none => rule4 holiday firstAnswer 30

/-- 194.4(b): pretrial disclosures, at least 30 days before trial: the latest
day. -/
def rule194_4b (trial : Day) : Day := trial.minus 30

/-- The days the discovery period turns on. -/
structure Dates where
  /-- When the first initial disclosures are due (suits not under the Family
  Code). -/
  firstDisclosuresDue : Day
  suitFiled : Day
  /-- The day the first request for discovery was served (Family Code suits). -/
  firstRequestServed : Option Day := none
  trial : Option Day := none
  deriving DecidableEq

/-- 190.2(b)(1), 190.3(b)(1): the day the discovery period opens. -/
def periodOpens (s : Suit) (d : Dates) : Day :=
  if s.familyCode then d.suitFiled else d.firstDisclosuresDue

/-- 190.2(b)(1): Level 1 closes 180 days after disclosures are due, or, in a
Family Code suit, after the first request is served. `none`: not yet known. -/
def level1Closes (s : Suit) (d : Dates) : Option Day :=
  if s.familyCode then d.firstRequestServed.map (·.plus 180)
  else some (d.firstDisclosuresDue.plus 180)

/-- 190.3(b)(1): Level 2 closes 30 days before trial, or, outside the Family
Code, nine months after disclosures are due, if earlier. -/
def level2Closes (s : Suit) (d : Dates) : Option Day :=
  if s.familyCode then d.trial.map (·.minus 30)
  else
    let nine := plusMonths d.firstDisclosuresDue 9
    some (match d.trial with
      | some t => (t.minus 30).earlier nine
      | none => nine)

/-- 196.2(a), 197.2(a), 198.2(a): the response, 30 days after service; a
defendant in a Family Code suit served before the answer is due has 50. -/
def responseDue (holiday : Holidays) (s : Suit) (served : Day)
    (defendantServedBeforeAnswerDue : Bool) : Day :=
  rule4 holiday served (if s.familyCode && defendantServedBeforeAnswerDue then 50 else 30)

/-- 196.1(a), 197.1, 198.1: a request is served no later than 30 days before the
discovery period ends. -/
def requestInTime (served periodEnds : Day) : Bool := decide (served.plus 30 ≤ periodEnds)

/-- 198.2(c): an admission not answered in time is admitted, with no order. -/
def rule198_2c (holiday : Holidays) (s : Suit) (served : Day) (before : Bool)
    (responseServed : Option Day) (today : Day) : Bool :=
  let due := responseDue holiday s served before
  match responseServed with
  | some r => decide (due < r)
  | none => decide (due < today)

def courtCites : List (RuleSet × String) :=
  [(.TRCP, "190"), (.TRCP, "194"), (.TRCP, "196"), (.TRCP, "197"), (.TRCP, "198"),
   (.TRCP, "4")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **A divorce with children is never Level 1 on the size of the estate.** -/
theorem divorce_with_children (s : Suit) (hc : s.children = true) (he : s.expedited = false) :
    rule190_2a s = false := by
  simp [rule190_2a, hc, he]

/-- **The parties' agreement takes a divorce out of Level 1 but not an expedited
action.** -/
theorem agreement_not_for_expedited (s : Suit) (he : s.expedited = true) :
    rule190_2a s = true := by
  simp [rule190_2a, he]

/-- Level 1 is never looser than Level 2 on anything Level 2 limits. -/
theorem level1_tighter (n : Nat) :
    rule190_2b.depositionHours < (rule190_3b n).depositionHours ∧
    rule190_2b.interrogatories < (rule190_3b n).interrogatories := by
  show 20 < 50 + 6 * (n - 2) ∧ 15 < 25
  omega

/-- Outside the Family Code, Level 2 never lasts past nine months. -/
theorem level2_at_most_nine_months (s : Suit) (d : Dates) (hf : s.familyCode = false) :
    ∃ e, level2Closes s d = some e ∧ e ≤ plusMonths d.firstDisclosuresDue 9 := by
  unfold level2Closes
  simp only [hf, Bool.false_eq_true, ↓reduceIte]
  refine ⟨_, rfl, ?_⟩
  split
  · rename_i t _
    show ((t.minus 30).earlier (plusMonths d.firstDisclosuresDue 9)).n ≤ _
    rw [Day.earlier_n]; exact Nat.min_le_right _ _
  · exact Nat.le_refl _

example : level { divorce := true, pleadedEstate := 250000, familyCode := true } = .one := by decide
example : level { divorce := true, pleadedEstate := 250001, familyCode := true } = .two := by decide
/-- A divorce that pleads no estate is not in Level 1: the value must be "more
than zero". -/
example : level { divorce := true, familyCode := true } = .two := by decide
example : (limits {} 4).depositionHours = 62 := by decide
/-- Served 4 December 2026: due Monday 4 January, the 30th day being a Sunday. -/
example : responseDue noHolidays {} (date 2026 12 4) false = date 2027 1 4 := by decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def expertsHoursCounted : OpenQuestion where
  sections := []
  question := "Tex. R. Civ. P. 190.3(b)(2): 'If one side designates more than two experts, the opposing side may have an additional six hours' — are the six hours a right that arises on designation, or an allowance the court gives?"
  assumed := "A right on designation (`rule190_3b` adds them), the last sentence of the paragraph separately letting the court modify the hours."

theorem expertsHoursCounted_settled : Settled expertsHoursCounted := sorry

end CaseLaw

end TxLaw.Rules.Court.Discovery
