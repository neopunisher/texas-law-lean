import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Civ. P. 99, 107(h), 114, 122, 237a, 239: answering, and default

When a defendant in district or county court must answer, and the earliest a
default judgment may be taken. Written from `data/derived/text/TRCP.jsonl`.

* Rule 99(b): "on or before 10:00 a.m. on the Monday next after the expiration of
  twenty days after the date of service". Rule 4 moves a legal holiday on.
* Rule 114: after citation by publication, 42 days from issuance.
* Rule 122: after a quashed citation, the Monday next after twenty days from the
  quashing.
* Rule 237a: after remand from federal court, fifteen days from notice.
* Rules 107(h), 239: no default until proof of service has been on file ten days,
  not counting the day of filing or of judgment.

**Not modelled.** How service is made (Rules 103, 106, 108, 108a), the contents
of the return (107(b)–(g)), Rule 124's claims against a party who has appeared,
and statutes that excuse the ten days (the 2021 comment names Family Code
§ 85.006 for protective orders). Justice court and eviction answers are in
`Court.JusticeCourt` and `Court.Eviction`. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.CivilAnswer

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- How the defendant was brought in. -/
inductive Notice where
  /-- Served with citation on this day. -/
  | served (day : Day)
  /-- Citation by publication issued on this day. -/
  | published (issued : Day)
  /-- Citation or its service quashed on the defendant's motion on this day. -/
  | quashed (day : Day)
  /-- Remanded from federal court; notice of the filed remand order received. -/
  | remanded (noticeReceived : Day)
  deriving DecidableEq

/-- "The Monday next after" a day: the first Monday strictly later. -/
def mondayNextAfter (d : Day) : Day := d.plus (7 - d.weekday)

/-- Rules 99(b), 114, 122, 237a: the last day to answer. On a Monday answer day
the hour is 10:00 a.m.; after a remand the fifteen days are whole. -/
def answerDue (holiday : Holidays) : Notice → Day
  | .served d => roll holiday (mondayNextAfter (d.plus 20))
  | .published issued => roll holiday (mondayNextAfter (issued.plus 42))
  | .quashed d => roll holiday (mondayNextAfter (d.plus 20))
  | .remanded received => rule4 holiday received 15

/-- What a plaintiff asking for a default has to show. -/
structure DefaultFacts where
  notice : Notice
  /-- The day the return or other proof of service was filed with the clerk. -/
  proofFiled : Option Day
  /-- An answer is on file (in federal court during removal counts, 237a). -/
  answered : Bool
  /-- The day the judgment would be signed. -/
  judgmentDay : Day
  /-- On the answer day itself, the hour to answer has passed. -/
  afterTheHour : Bool := false
  deriving DecidableEq

/-- Rule 107(h): on file ten days "exclusive of the day of filing and the day of
judgment", so the eleventh day after filing is the first that will do. -/
def proofOnFileLongEnough (filed judgment : Day) : Bool := decide (filed.plus 11 ≤ judgment)

/-- Rules 107(h) and 239: may judgment by default be taken? -/
def defaultAvailable (holiday : Holidays) (f : DefaultFacts) : Bool :=
  let due := answerDue holiday f.notice
  !f.answered &&
  (decide (due < f.judgmentDay) || (decide (due = f.judgmentDay) && f.afterTheHour)) &&
  match f.proofFiled with
  | some p => proofOnFileLongEnough p f.judgmentDay
  | none => false

def courtCites : List (RuleSet × String) :=
  [(.TRCP, "99"), (.TRCP, "107"), (.TRCP, "114"), (.TRCP, "122"), (.TRCP, "237a"), (.TRCP, "239"),
   (.TRCP, "4")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- The day found is a Monday. -/
theorem mondayNextAfter_is_monday (d : Day) : (mondayNextAfter d).weekday = 0 := by
  unfold mondayNextAfter
  rw [weekday_plus]
  have : d.weekday < 7 := by simp only [Day.weekday]; exact Nat.mod_lt _ (by omega)
  omega

/-- It is strictly after, by at most a week: from a Monday it is the next one. -/
theorem mondayNextAfter_bounds (d : Day) :
    d < mondayNextAfter d ∧ mondayNextAfter d ≤ d.plus 7 := by
  have : d.weekday < 7 := by simp only [Day.weekday]; exact Nat.mod_lt _ (by omega)
  unfold mondayNextAfter
  refine ⟨?_, ?_⟩
  · show d.n < d.n + (7 - d.weekday)
    omega
  · show d.n + (7 - d.weekday) ≤ d.n + 7
    omega

/-- **A served defendant always has more than twenty days.** -/
theorem more_than_twenty_days (h : Holidays) (served : Day) :
    served.plus 20 < answerDue h (.served served) :=
  Nat.lt_of_lt_of_le (mondayNextAfter_bounds _).1 (le_roll h _)

/-- **No default once an answer is on file**, however late it came. -/
theorem answered_no_default (h : Holidays) (f : DefaultFacts) (ha : f.answered = true) :
    defaultAvailable h f = false := by
  simp [defaultAvailable, ha]

/-- **No default without proof of service on file.** -/
theorem no_proof_no_default (h : Holidays) (f : DefaultFacts) (hp : f.proofFiled = none) :
    defaultAvailable h f = false := by
  simp [defaultAvailable, hp]

/-- Served on Tuesday 1 December 2026: twenty days end Monday the 21st, so the
answer is due the following Monday, the 28th. -/
example : answerDue noHolidays (.served (date 2026 12 1)) = date 2026 12 28 := by decide

/-- With that Monday a holiday it is due Tuesday the 29th. -/
example : answerDue (fun d => d == date 2026 12 28) (.served (date 2026 12 1))
    = date 2026 12 29 := by decide

/-- Proof filed on the 18th: judgment on the 28th after ten o'clock is a day
early, on the 29th it is not. -/
example : defaultAvailable noHolidays
    ⟨.served (date 2026 12 1), some (date 2026 12 18), false, date 2026 12 28, true⟩ = false := by
  decide
example : defaultAvailable noHolidays
    ⟨.served (date 2026 12 1), some (date 2026 12 18), false, date 2026 12 29, false⟩ = true := by
  decide

end TxLaw.Rules.Court.CivilAnswer
