import TxLaw.Rules.Court.AppealTimes

/-!
# Tex. R. App. P. 4.5, 49.4, 49.6, 49.8, 53.7(c)–(e), 68.2, 68.9

The filings around `TxLaw.CourtRules.PetitionForReview`, which has Rules 49.1,
49.5, 49.9 and 53.7(a), (b), (f): further motions for rehearing, a second party's
petition for review, responses and replies, the petition for discretionary
review in criminal cases, and more time for a party who did not hear of the
appellate judgment. Written from `data/derived/text/TRAP.jsonl`.

**Not modelled.** Contents and form of any of these filings, where each is filed,
Rule 49.7 (accelerated appeals), 49.11 (relationship to a petition for review)
and 53.7(g). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.HigherCourtFiling

open TxLaw.Rules TxLaw.Rules.Court.AppealTimes

/-- What a court did in deciding a motion for rehearing or en banc
reconsideration. -/
structure Decision where
  day : Day
  modifiesJudgment : Bool := false
  newJudgment : Bool := false
  differentOpinion : Bool := false
  deriving DecidableEq

/-- 49.4, 49.6: a further motion lies only if the court modified its judgment,
vacated it and rendered a new one, or issued a different opinion. -/
def furtherMotionLies (d : Decision) : Bool :=
  d.modifiesJudgment || d.newJudgment || d.differentOpinion

/-- 49.4, 49.6: within 15 days of the court's action. -/
def furtherMotionDue (c : Calendar) (d : Decision) : Option Day :=
  if furtherMotionLies d then some (rule4_1 c d.day 15) else none

/-- 49.8: amendment as of right before the 15 days expire; later, with leave and
before the court decides. -/
def rule49_8 (c : Calendar) (judgment amended : Day) (leave decided : Bool) : Bool :=
  decide (amended ≤ rule4_1 c judgment 15) || (leave && !decided)

/-- 53.7(c): another party's petition, within 45 days after the last timely
motion is overruled, or 30 days after a preceding petition, whichever is
later. -/
def rule53_7c (c : Calendar) (lastOverruled precedingPetition : Day) : Day :=
  (rule4_1 c lastOverruled 45).later (rule4_1 c precedingPetition 30)

/-- 53.7(d): a response, within 30 days after it is ordered. -/
def rule53_7d (c : Calendar) (ordered : Day) : Day := rule4_1 c ordered 30

/-- 53.7(e): a reply, within 15 days after the response. -/
def rule53_7e (c : Calendar) (responseFiled : Day) : Day := rule4_1 c responseFiled 15

/-- 68.2(a): a petition for discretionary review, within 30 days after the
judgment or the day the last timely motion was overruled. -/
def rule68_2a (c : Calendar) (judgment : Day) (lastOverruled : Option Day) : Day :=
  rule4_1 c (lastOverruled.getD judgment) 30

/-- 68.2(b): after that, a party who otherwise may petition has 10 days after
another party's timely petition. -/
def rule68_2b (c : Calendar) (judgment : Day) (lastOverruled otherPetition : Option Day) : Day :=
  match otherPetition with
  | some p =>
    if decide (p ≤ rule68_2a c judgment lastOverruled) then
      (rule68_2a c judgment lastOverruled).later (rule4_1 c p 10)
    else rule68_2a c judgment lastOverruled
  | none => rule68_2a c judgment lastOverruled

/-- 68.2(c): an extension, on a motion no later than 15 days after the last day. -/
def rule68_2c (c : Calendar) (lastDay motionFiled : Day) : Bool :=
  decide (motionFiled ≤ rule4_1 c lastDay 15)

/-- 68.9: a reply to a petition for discretionary review, 15 days after its
filing. -/
def rule68_9 (c : Calendar) (petitionFiled : Day) : Day := rule4_1 c petitionFiled 15

/-- 4.5(b): a motion for more time for a party who did not hear of the appellate
judgment in time: within 15 days of hearing, never more than 90 days after the
judgment. -/
def rule4_5b (c : Calendar) (judgment learned filed : Day) : Bool :=
  decide (filed ≤ rule4_1 c learned 15) && decide (filed ≤ rule4_1 c judgment 90)

def courtCites : List (RuleSet × String) :=
  [(.TRAP, "4"), (.TRAP, "49"), (.TRAP, "53"), (.TRAP, "68")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **No second motion merely because the first was denied.** -/
theorem no_further_motion_on_bare_denial (c : Calendar) (d : Day) :
    furtherMotionDue c ⟨d, false, false, false⟩ = none := rfl

/-- **A second party never has less than the first party's 45 days.** -/
theorem second_petition_not_shorter (c : Calendar) (o p : Day) :
    rule4_1 c o 45 ≤ rule53_7c c o p := Day.le_later _ _

/-- Another's petition never shortens the time for discretionary review. -/
theorem other_petition_not_shorter (c : Calendar) (j : Day) (o p : Option Day) :
    rule68_2a c j o ≤ rule68_2b c j o p := by
  unfold rule68_2b
  split
  · split
    · exact Day.le_later _ _
    · exact Nat.le_refl _
  · exact Nat.le_refl _

/-- Judgment Friday 4 December 2026: discretionary review by Monday 4 January,
the 30th day being a Sunday; another party's petition filed that day gives until
Thursday the 14th. -/
example : rule68_2a {} (date 2026 12 4) none = date 2027 1 4 := by decide
example : rule68_2b {} (date 2026 12 4) none (some (date 2027 1 4)) = date 2027 1 14 := by decide

end TxLaw.Rules.Court.HigherCourtFiling
