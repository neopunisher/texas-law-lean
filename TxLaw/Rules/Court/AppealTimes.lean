import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. App. P. 4.1, 4.2, 4.6, 26, 28.1, 28.3: the time to appeal

Computing time on appeal, late notice of a judgment, the notice of appeal in
civil and criminal cases, accelerated and permissive appeals, and the
extensions. Written from `data/derived/text/TRAP.jsonl`.

Rule 4.1 has no rule for short periods: unlike Tex. R. Civ. P. 4, weekends are
counted in a period of five days or less.

**Not modelled.** Rules 4.3–4.4 (modified judgments, service by publication),
the contents of a notice of appeal (25), which appeals a statute makes
accelerated (28.1(a) is an input), Rule 28.4's record deadlines beyond the
accelerated time, and the length of a permissive appeal petition (see
`Court.Briefs`). Rehearing and petitions for review are in
`TxLaw.CourtRules.PetitionForReview` and `Court.HigherCourtFiling`. A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.Court.AppealTimes

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- Legal holidays, and days the clerk's office where a document is to be filed
is closed or inaccessible during regular hours. -/
structure Calendar where
  holiday : Holidays := noHolidays
  clerkClosed : Day → Bool := fun _ => false

def Calendar.shut (c : Calendar) (d : Day) : Bool := closed c.holiday d || c.clerkClosed d

/-- 4.1(a), (b): the day of the event is not counted, the last day is, and it is
carried past weekends, holidays and days the clerk's office is closed. -/
def rule4_1 (c : Calendar) (event : Day) (period : Nat) : Day :=
  (event.plus period).rollPast c.shut

/-- 4.2(a)(1): when a party had neither notice nor actual knowledge within 20
days, periods running from the signing begin on the earlier of the day of notice
or knowledge, and never later than 90 days after signing. -/
def rule4_2 (signed : Day) (learned : Option Day) : Day :=
  match learned with
  | some k => if decide (signed.plus 20 < k) then k.earlier (signed.plus 90) else signed
  | none => signed.plus 90

/-- 4.6(a): the same for an order under Code Crim. Proc. ch. 64 on forensic DNA
testing, with a cap of 120 days. -/
def rule4_6 (signed : Day) (learned : Option Day) : Day :=
  match learned with
  | some k => if decide (signed.plus 20 < k) then k.earlier (signed.plus 120) else signed
  | none => signed.plus 120

/-- The civil appeal. -/
structure Civil where
  signed : Day
  /-- The day the party learned of the judgment; the signing day when notice was
  timely. -/
  learned : Option Day
  accelerated : Bool := false
  restricted : Bool := false
  /-- A party timely filed a motion for new trial, to modify, or to reinstate
  (165a), or a request for findings that are required or could properly be
  considered (26.1(a)). -/
  extendingFiling : Bool := false
  deriving DecidableEq

/-- 26.1(a)–(c): the last day for the first notice of appeal. A restricted appeal
runs six months from signing, and 4.2 does not extend it (4.2(a)(2)). -/
def rule26_1 (c : Calendar) (a : Civil) : Day :=
  if a.restricted then (plusMonths a.signed 6).rollPast c.shut
  else
    let start := rule4_2 a.signed a.learned
    if a.accelerated then rule4_1 c start 20
    else if a.extendingFiling then rule4_1 c start 90
    else rule4_1 c start 30

/-- 26.1(d): another party has until the later of its period and 14 days after
the first notice. -/
def rule26_1d (c : Calendar) (a : Civil) (firstNotice : Day) : Day :=
  (rule26_1 c a).later (rule4_1 c firstNotice 14)

/-- A criminal appeal. -/
structure Criminal where
  /-- The day sentence was imposed or suspended in open court, or the appealable
  order entered. -/
  sentenceOrOrder : Day
  byState : Bool := false
  /-- The defendant timely filed a motion for new trial. -/
  motionForNewTrial : Bool := false
  deriving DecidableEq

/-- 26.2: the last day. -/
def rule26_2 (c : Calendar) (a : Criminal) : Day :=
  if a.byState then rule4_1 c a.sentenceOrOrder 20
  else if a.motionForNewTrial then rule4_1 c a.sentenceOrOrder 90
  else rule4_1 c a.sentenceOrOrder 30

/-- 26.3: the appellate court may extend the time if, within 15 days after the
deadline, the party files the notice in the trial court and a motion under
10.5(b) in the appellate court. -/
def rule26_3 (c : Calendar) (deadline : Day) (noticeFiled motionFiled : Day) : Bool :=
  decide (noticeFiled ≤ rule4_1 c deadline 15) && decide (motionFiled ≤ rule4_1 c deadline 15)

/-- 28.1(d): in a quo warranto appeal the trial court may grant a motion for new
trial until 50 days after the final judgment. -/
def rule28_1d (c : Calendar) (finalJudgment : Day) : Day := rule4_1 c finalJudgment 50

/-- 28.3(c): the petition for permission to appeal, 15 days after the order, or
after the order amended to add the permission. -/
def rule28_3c (c : Calendar) (order : Day) (amended : Option Day := none) : Day :=
  rule4_1 c (amended.getD order) 15

/-- 28.3(d): extension, if the petition and a motion are filed within 15 days
after the deadline. -/
def rule28_3d (c : Calendar) (deadline petitionFiled motionFiled : Day) : Bool :=
  decide (petitionFiled ≤ rule4_1 c deadline 15) && decide (motionFiled ≤ rule4_1 c deadline 15)

/-- 28.3(f): a response or cross-petition, within 10 days of the petition; a
response to a cross-petition, within 10 days of it. -/
def rule28_3fResponse (c : Calendar) (filed : Day) : Day := rule4_1 c filed 10

/-- 28.3(f): a reply, within 7 days of the response. -/
def rule28_3fReply (c : Calendar) (responseFiled : Day) : Day := rule4_1 c responseFiled 7

def courtCites : List (RuleSet × String) :=
  [(.TRAP, "4"), (.TRAP, "26"), (.TRAP, "28")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **In an accelerated appeal a motion for new trial or for findings buys no
time** (28.1(b)). -/
theorem accelerated_ignores_motions (c : Calendar) (a : Civil) (b : Bool)
    (ha : a.accelerated = true) :
    rule26_1 c { a with extendingFiling := b } = rule26_1 c a := by
  unfold rule26_1
  simp [ha]

/-- **Late notice does not move the restricted appeal.** -/
theorem restricted_ignores_notice (c : Calendar) (a : Civil) (l : Option Day)
    (ha : a.restricted = true) : rule26_1 c { a with learned := l } = rule26_1 c a := by
  simp [rule26_1, ha]

/-- Lack of notice never starts a civil period more than 90 days out. -/
theorem start_at_most_90 (signed : Day) (learned : Option Day) :
    rule4_2 signed learned ≤ signed.plus 90 := by
  unfold rule4_2
  split
  · split
    · show (LawCore.Day.earlier _ (signed.plus 90)).n ≤ (signed.plus 90).n
      rw [Day.earlier_n]; exact Nat.min_le_right _ _
    · exact Nat.le_add_right signed.n 90
  · exact Nat.le_refl _

/-- Another party never has less than its own period. -/
theorem cross_appeal_not_shorter (c : Calendar) (a : Civil) (first : Day) :
    rule26_1 c a ≤ rule26_1d c a first := Day.le_later _ _

/-- Judgment Friday 4 December 2026: 30 days is Monday 4 January, 90 days
Thursday 4 March, an accelerated appeal Thursday 24 December, a restricted one
Friday 4 June 2027. -/
example : rule26_1 {} ⟨date 2026 12 4, some (date 2026 12 4), false, false, false⟩
    = date 2027 1 4 := by decide
example : rule26_1 {} ⟨date 2026 12 4, some (date 2026 12 4), false, false, true⟩
    = date 2027 3 4 := by decide
example : rule26_1 {} ⟨date 2026 12 4, some (date 2026 12 4), true, false, true⟩
    = date 2026 12 24 := by decide
example : rule26_1 {} ⟨date 2026 12 4, none, false, true, false⟩ = date 2027 6 4 := by decide

end TxLaw.Rules.Court.AppealTimes
