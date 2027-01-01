import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Civ. P. 165a(3), 306a, 329, 329b: after judgment in the trial court

When the periods after a judgment start to run, the time to move for a new trial
or to modify, when such a motion is overruled by operation of law, how long the
court keeps plenary power, and reinstatement after dismissal for want of
prosecution. Written from `data/derived/text/TRCP.jsonl`.

* 306a(1), (4): the periods run from the signing, or, for an adversely affected
  party with neither notice nor knowledge within 20 days, from the day of notice
  or knowledge, but never later than 90 days after signing.
* 329b(a), (c): a motion is due within 30 days and, undetermined, is overruled on
  expiry of 75 days.
* 329b(d), (e): plenary power lasts 30 days, or until 30 days after all timely
  motions are overruled.

**Not modelled.** Rule 316 corrections and judgments nunc pro tunc (306a(6),
329b(f), (h)), bills of review, the sworn motion and hearing of 306a(5), and the
grounds for a new trial (Rules 320, 322, 324). Whether a motion must be verified
is an input. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.PostJudgment

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- The judgment as it reached one party. -/
structure Judgment where
  signed : Day
  /-- The day the party or its attorney first received notice or acquired actual
  knowledge of the signing; `none` if never. -/
  learned : Option Day
  /-- The party is adversely affected by it (306a(4)). -/
  adverselyAffected : Bool := true
  deriving DecidableEq

/-- Rule 306a(1), (4): the day the party's periods begin. -/
def periodStart (j : Judgment) : Day :=
  let cap := j.signed.plus 90
  if !j.adverselyAffected then j.signed
  else match j.learned with
    | some k => if decide (j.signed.plus 20 < k) then k.earlier cap else j.signed
    | none => cap

/-- A motion for new trial, or to modify, correct or reform the judgment
(329b(g) treats them alike). -/
structure Motion where
  filed : Day
  /-- The day a signed written order overruled it, if one did. -/
  overruledByOrder : Option Day := none
  deriving DecidableEq

/-- Rule 329b(a): the last day to file. -/
def motionDue (holiday : Holidays) (start : Day) : Day := rule4 holiday start 30

/-- Rule 329b(a) with 306c: a premature motion counts. -/
def motionTimely (holiday : Holidays) (start : Day) (m : Motion) : Bool :=
  decide (m.filed ≤ motionDue holiday start)

/-- Rule 329b(c): the day on whose expiry an undetermined motion is overruled. -/
def byOperationOfLaw (holiday : Holidays) (start : Day) : Day := rule4 holiday start 75

/-- The day the motion was overruled, "either by a written and signed order or by
operation of law, whichever occurs first". -/
def overruledOn (holiday : Holidays) (start : Day) (m : Motion) : Day :=
  match m.overruledByOrder with
  | some o => o.earlier (byOperationOfLaw holiday start)
  | none => byOperationOfLaw holiday start

/-- Rule 329b(b): may an amended motion be filed without leave? Before any
preceding motion of the movant is overruled, and within the 30 days. -/
def amendedAllowed (holiday : Holidays) (start : Day) (preceding : List Motion) (filed : Day) :
    Bool :=
  decide (filed ≤ motionDue holiday start) &&
  preceding.all (fun m => decide (filed < overruledOn holiday start m))

/-- The latest of a list of days, at least `base`. -/
def latest (base : Day) (ds : List Day) : Day := ds.foldl Day.later base

/-- Rule 329b(d), (e): the last day of the court's plenary power. -/
def plenaryEnds (holiday : Holidays) (start : Day) (motions : List Motion) : Day :=
  let timely := motions.filter (motionTimely holiday start)
  let thirty := rule4 holiday start 30
  match timely with
  | [] => thirty
  | m :: ms =>
    thirty.later (rule4 holiday
      (latest (overruledOn holiday start m) (ms.map (overruledOn holiday start))) 30)

/-- Rule 329(a): after service by publication and no appearance, a petition for
new trial within two years of signing. -/
def rule329a (holiday : Holidays) (signed filed : Day) : Bool :=
  decide (filed ≤ rule4Months holiday signed 24)

/-- Rules 329(d) and 306a(7): for such a motion filed more than thirty days after
signing, the periods are computed as if the judgment were signed that day. -/
def rule306a7 (signed filed : Day) : Day := if signed.plus 30 < filed then filed else signed

/-- A motion to reinstate after dismissal for want of prosecution (165a(3)). -/
structure Reinstatement where
  filed : Day
  verified : Bool
  /-- The day a signed written order decided it, if one did. -/
  decided : Option Day := none
  deriving DecidableEq

/-- 165a(3): filed, verified, within 30 days of the dismissal order (or the 306a
day). -/
def reinstatementTimely (holiday : Holidays) (start : Day) (r : Reinstatement) : Bool :=
  r.verified && decide (r.filed ≤ rule4 holiday start 30)

/-- 165a(3): undecided by a signed written order within 75 days, deemed
overruled. -/
def reinstatementOverruledOn (holiday : Holidays) (start : Day) (r : Reinstatement) : Day :=
  overruledOn holiday start ⟨r.filed, r.decided⟩

def courtCites : List (RuleSet × String) :=
  [(.TRCP, "165a"), (.TRCP, "306a"), (.TRCP, "306c"), (.TRCP, "329"), (.TRCP, "329b"),
   (.TRCP, "4")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

private theorem long (h : Holidays) (d : Day) (n : Nat) (hn : 5 < n) :
    rule4 h d n = roll h (d.plus n) := by
  have : isShort n = false := by simp [isShort]; omega
  simp [rule4, this, rule4Long]

/-- **Lack of notice never starts the periods more than 90 days after the
judgment.** -/
theorem start_at_most_90 (j : Judgment) : periodStart j ≤ j.signed.plus 90 := by
  have h90 : j.signed ≤ j.signed.plus 90 := Nat.le_add_right _ _
  unfold periodStart
  simp only []
  split
  · exact h90
  · split
    · split
      · rename_i k _ _
        show (k.earlier (j.signed.plus 90)).n ≤ (j.signed.plus 90).n
        rw [Day.earlier_n]; exact Nat.min_le_right _ _
      · exact h90
    · exact Nat.le_refl _

/-- **Notice within 20 days changes nothing.** -/
theorem prompt_notice (signed k : Day) (hk : k ≤ signed.plus 20) (adv : Bool) :
    periodStart ⟨signed, some k, adv⟩ = signed := by
  have : decide (signed.plus 20 < k) = false := decide_eq_false (Nat.not_lt.mpr hk)
  cases adv <;> simp [periodStart, this]

/-- **A motion filed late does not extend plenary power.** -/
theorem late_motion_irrelevant (h : Holidays) (start : Day) (ms : List Motion) (m : Motion)
    (hm : motionTimely h start m = false) :
    plenaryEnds h start (ms ++ [m]) = plenaryEnds h start ms := by
  simp [plenaryEnds, List.filter_append, hm]

/-- No motion is ever pending past the 75th day. -/
theorem overruled_by_75 (h : Holidays) (start : Day) (m : Motion) :
    overruledOn h start m ≤ byOperationOfLaw h start := by
  unfold overruledOn
  split
  · rename_i o _
    show (o.earlier (byOperationOfLaw h start)).n ≤ (byOperationOfLaw h start).n
    rw [Day.earlier_n]; exact Nat.min_le_right _ _
  · exact Nat.le_refl _

private theorem latest_le (ds : List Day) (base top : Day) (hb : base ≤ top)
    (hs : ∀ d ∈ ds, d ≤ top) : latest base ds ≤ top := by
  induction ds generalizing base with
  | nil => exact hb
  | cons d ds ih =>
    refine ih (base.later d) ?_ (fun x hx => hs x (List.mem_cons_of_mem _ hx))
    have hd := hs d List.mem_cons_self
    unfold LawCore.Day.later
    split
    · exact hd
    · exact hb

/-- **Plenary power has an outside limit** whatever is filed and whenever it is
decided: 30 days after the day an undetermined motion is overruled by law. -/
theorem plenary_outside_limit (h : Holidays) (start : Day) (ms : List Motion) :
    plenaryEnds h start ms ≤ rule4 h (byOperationOfLaw h start) 30 := by
  have hstart : start ≤ byOperationOfLaw h start := by
    rw [byOperationOfLaw, long h start 75 (by omega)]
    exact Nat.le_trans (Nat.le_add_right start.n 75) (le_roll h _)
  have h30 : rule4 h start 30 ≤ rule4 h (byOperationOfLaw h start) 30 := by
    rw [long h start 30 (by omega), long h _ 30 (by omega)]
    exact roll_mono h (Nat.add_le_add_right hstart 30)
  unfold plenaryEnds
  simp only []
  split
  · exact h30
  · rename_i m rest _
    have hl : latest (overruledOn h start m) (rest.map (overruledOn h start))
        ≤ byOperationOfLaw h start := by
      refine latest_le _ _ _ (overruled_by_75 h start m) (fun d hd => ?_)
      obtain ⟨x, _, rfl⟩ := List.mem_map.mp hd
      exact overruled_by_75 h start x
    have hr : rule4 h (latest (overruledOn h start m) (rest.map (overruledOn h start))) 30
        ≤ rule4 h (byOperationOfLaw h start) 30 := by
      rw [long h _ 30 (by omega), long h _ 30 (by omega)]
      exact roll_mono h (Nat.add_le_add_right hl 30)
    unfold LawCore.Day.later
    split
    · exact hr
    · exact h30

/-! ### Worked example

Judgment signed Friday 4 December 2026. A motion for new trial is due Monday 4
January 2027 (the 30th day is a Sunday); undetermined, it is overruled by law
on Wednesday 17 February, and plenary power runs through Friday 19 March. -/

example : motionDue noHolidays (date 2026 12 4) = date 2027 1 4 := by decide
example : byOperationOfLaw noHolidays (date 2026 12 4) = date 2027 2 17 := by decide
example : plenaryEnds noHolidays (date 2026 12 4) [⟨date 2026 12 30, none⟩]
    = date 2027 3 19 := by decide
example : plenaryEnds noHolidays (date 2026 12 4) [] = date 2027 1 4 := by decide
example : plenaryEnds noHolidays (date 2026 12 4) [⟨date 2027 1 5, none⟩]
    = date 2027 1 4 := by decide
/-- Overruled by order on 8 January: power ends Monday 8 February. -/
example : plenaryEnds noHolidays (date 2026 12 4) [⟨date 2026 12 30, some (date 2027 1 8)⟩]
    = date 2027 2 8 := by decide

/-- Notice 40 days late starts the periods that day; no notice at all, on day
90. -/
example : periodStart ⟨date 2026 12 4, some (date 2027 1 13), true⟩ = date 2027 1 13 := by decide
example : periodStart ⟨date 2026 12 4, none, true⟩ = date 2027 3 4 := by decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def seventyFiveDaysRoll : OpenQuestion where
  sections := []
  question := "Tex. R. Civ. P. 329b(c): when the 75th day after judgment is a Saturday, Sunday or legal holiday, does Rule 4 carry the time for a written order to the next business day, or is the motion already overruled?"
  assumed := "Rule 4 carries it forward (`byOperationOfLaw`), Rule 4 speaking of any period allowed by the rules."

theorem seventyFiveDaysRoll_settled : Settled seventyFiveDaysRoll := sorry

end CaseLaw

end TxLaw.Rules.Court.PostJudgment
