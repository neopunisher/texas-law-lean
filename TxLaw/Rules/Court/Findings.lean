import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Civ. P. 296–299a, 306c: findings of fact and conclusions of law

The timetable after a bench trial: request within 20 days of the judgment, the
court's findings within 20 days of the request, a notice of past due findings
within 30 days of the request (which moves the court's time to 40 days from the
request), then 10 days to ask for more and 10 to answer. Written from
`data/derived/text/TRCP.jsonl`.

The day the periods run from is the day the judgment is signed, or the later day
Rule 306a(4) gives a party without notice; that is `Court.PostJudgment.periodStart`
and is an input here (`signed`).

**Not modelled.** What the findings must say, Rule 299's omitted and presumed
findings, the requirement that a request be titled and served, and the effect of
a failure to find (an appellate matter). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.Findings

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- Rule 306c: a request filed before the judgment is deemed filed on the day of
signing, after it. -/
def rule306c (signed filed : Day) : Day := signed.later filed

/-- Rule 296: the last day to request findings. -/
def rule296 (holiday : Holidays) (signed : Day) : Day := rule4 holiday signed 20

/-- Rule 296 with 306c: is the request timely? -/
def requestTimely (holiday : Holidays) (signed filed : Day) : Bool :=
  decide (rule306c signed filed ≤ rule296 holiday signed)

/-- Rule 297, first paragraph: the court's findings are due within 20 days after
a timely request. -/
def rule297 (holiday : Holidays) (requestFiled : Day) : Day := rule4 holiday requestFiled 20

/-- Rule 297, second paragraph: the last day for the notice of past due findings,
30 days after the original request. -/
def rule297PastDue (holiday : Holidays) (requestFiled : Day) : Day := rule4 holiday requestFiled 30

/-- Rule 297, last sentence: once that notice is filed, 40 days from the date the
original request was filed. -/
def rule297Extended (holiday : Holidays) (requestFiled : Day) : Day := rule4 holiday requestFiled 40

/-- The course of one request. -/
structure Request where
  /-- The day the judgment was signed (or the 306a(4) day). -/
  signed : Day
  filed : Day
  /-- The day the notice of past due findings was filed, if one was. -/
  pastDueNotice : Option Day := none
  deriving DecidableEq

/-- The notice counts only if filed within its 30 days. -/
def noticeTimely (holiday : Holidays) (r : Request) : Bool :=
  match r.pastDueNotice with
  | some n => decide (n ≤ rule297PastDue holiday (rule306c r.signed r.filed))
  | none => false

/-- The day the court's findings are due; `none` when the request was late, so
nothing is due. -/
def findingsDue (holiday : Holidays) (r : Request) : Option Day :=
  if requestTimely holiday r.signed r.filed then
    let f := rule306c r.signed r.filed
    some (if noticeTimely holiday r then rule297Extended holiday f else rule297 holiday f)
  else none

/-- Rule 298: a request for additional or amended findings, within ten days after
the original findings are sent. -/
def rule298Request (holiday : Holidays) (findingsSent : Day) : Day := rule4 holiday findingsSent 10

/-- Rule 298: the court sends them within ten days after that request. -/
def rule298Response (holiday : Holidays) (requestFiled : Day) : Day := rule4 holiday requestFiled 10

/-- Where a finding of fact appears. -/
inductive Source where
  | recitedInJudgment
  | separateDocument
  deriving DecidableEq, Repr

/-- Rule 299a: findings must not be recited in a judgment; in a conflict the
separate findings control for appeal. -/
def rule299a_controls (a b : Source) : Source :=
  match a, b with
  | .separateDocument, _ => .separateDocument
  | _, .separateDocument => .separateDocument
  | _, _ => .recitedInJudgment

def courtCites : List (RuleSet × String) :=
  [(.TRCP, "296"), (.TRCP, "297"), (.TRCP, "298"), (.TRCP, "299a"), (.TRCP, "306c"), (.TRCP, "4")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

private theorem long (h : Holidays) (d : Day) (n : Nat) (hn : 5 < n) :
    rule4 h d n = roll h (d.plus n) := by
  have : isShort n = false := by simp [isShort]; omega
  simp [rule4, this, rule4Long]

/-- **The notice is never due before the findings it complains of**, and the
extended day is later still. -/
theorem order_of_days (h : Holidays) (f : Day) :
    rule297 h f ≤ rule297PastDue h f ∧ rule297PastDue h f ≤ rule297Extended h f := by
  simp only [rule297, rule297PastDue, rule297Extended, long h f 20 (by omega),
    long h f 30 (by omega), long h f 40 (by omega)]
  exact ⟨roll_mono h (Nat.add_le_add_left (by omega : 20 ≤ 30) f.n),
    roll_mono h (Nat.add_le_add_left (by omega : 30 ≤ 40) f.n)⟩

/-- **A premature request is as good as one filed the day of the judgment.** -/
theorem premature_as_signed (h : Holidays) (signed filed : Day) (hf : filed ≤ signed) :
    requestTimely h signed filed = requestTimely h signed signed := by
  have e : ∀ x : Day, x ≤ signed → rule306c signed x = signed := by
    intro x hx
    unfold rule306c LawCore.Day.later
    split
    · rename_i h
      exact congrArg LawCore.Day.mk (Nat.le_antisymm hx h)
    · rfl
  simp only [requestTimely, e filed hf, e signed (Nat.le_refl _)]

/-- **A late request starts no clock.** -/
theorem late_nothing_due (h : Holidays) (r : Request)
    (hl : requestTimely h r.signed r.filed = false) : findingsDue h r = none := by
  simp [findingsDue, hl]

/-- Judgment on Friday 4 December 2026, request on the 14th: findings due
Monday 4 January 2027, the notice by Wednesday 13 January, and with a notice
filed the findings are due Monday 25 January, the
40th day being a Saturday. -/
example : findingsDue noHolidays ⟨date 2026 12 4, date 2026 12 14, none⟩
    = some (date 2027 1 4) := by decide
example : rule297PastDue noHolidays (date 2026 12 14) = date 2027 1 13 := by decide
example : findingsDue noHolidays ⟨date 2026 12 4, date 2026 12 14, some (date 2027 1 8)⟩
    = some (date 2027 1 25) := by decide

example : requestTimely noHolidays (date 2026 12 4) (date 2026 12 24) = true := by decide
example : requestTimely noHolidays (date 2026 12 4) (date 2026 12 25) = false := by decide

end TxLaw.Rules.Court.Findings
