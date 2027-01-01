import TxLaw.Rules.Court.CivilTime

/-!
# Parental Notification Rules 1.5, 1.6, 1.9, 2.5, 3.3 and Fam. Code §§ 33.003(h), 33.004(b)

The clock of a judicial bypass proceeding: the ruling by 5:00 p.m. on the fifth
business day, a postponement the minor asks for, what follows when a court does
not rule, the recusal motion, the court of appeals' opinion and the fee order.
Written from `data/derived/text/BYPASS.jsonl` and `FA.jsonl`.

Note: §§ 33.003 and 33.004 set the ruling times but, in the words read here, say
nothing of what follows when a court does not rule; the rules supply it (2.5(g),
3.2(c)).

**Not modelled.** The findings the court must make (§ 33.003(i), Rule 2.5(b)–(e),
a question of clear and convincing evidence), confidentiality (1.3, 1.4), where
and how to file (2.1, 3.1), and the Supreme Court, which "must rule as soon as
possible" (4.3). Business days exclude weekends and legal holidays, which are an
input. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.BypassTimes

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- A request for a ruling: an application, or an appeal. -/
structure Proceeding where
  /-- The day the application was filed, or the notice of appeal was filed with
  the court that denied the application. -/
  filed : Day
  /-- The minor asked for more time. -/
  postponed : Bool := false
  /-- The day the minor states she is ready, once she has said. -/
  ready : Option Day := none
  deriving DecidableEq

/-- § 33.003(h), § 33.004(b), Rules 2.5(f), 3.3(c): the day by 5:00 p.m. of
which the court must rule. `none` after a postponement until the minor gives her
date. -/
def rulingDue (holiday : Holidays) (p : Proceeding) : Option Day :=
  if p.postponed then p.ready.map (plusBusinessDays holiday · 5)
  else some (plusBusinessDays holiday p.filed 5)

/-- What stands when a court has not ruled in time. -/
inductive Default where
  /-- 2.5(g): the application "is deemed to be denied". -/
  | applicationDeniedByRule
  /-- 3.2(c): on the minor's request the clerk certifies that the trial court's
  order is affirmed. -/
  | affirmedOnCertificate
  /-- The court still has time, or nothing has followed yet. -/
  | none
  deriving DecidableEq, Repr

/-- 2.5(g): in the trial court, once the time has passed without a ruling. -/
def rule2_5g (holiday : Holidays) (p : Proceeding) (ruled : Bool) (today : Day) : Default :=
  match rulingDue holiday p with
  | some d => if !ruled && decide (d < today) then .applicationDeniedByRule else .none
  | Option.none => .none

/-- 3.2(c): in the court of appeals. -/
def rule3_2c (holiday : Holidays) (p : Proceeding) (ruled minorAsks : Bool) (today : Day) :
    Default :=
  match rulingDue holiday p with
  | some d => if !ruled && decide (d < today) && minorAsks then .affirmedOnCertificate else .none
  | Option.none => .none

/-- 1.6(a): a recusal motion or objection, before 10:00 a.m. of the first
business day after the filing, or promptly after the judge is made known,
whichever is later. This is the first of the two days. -/
def rule1_6a (holiday : Holidays) (filed : Day) : Day := plusBusinessDays holiday filed 1

/-- 3.3(e)(2): a court of appeals opinion, if one is written: ten business days
after a notice of appeal to the Supreme Court is filed, or, with none, sixty
days after the judgment. -/
def rule3_3e (holiday : Holidays) (judgment : Day) (supremeCourtNotice : Option Day) : Day :=
  match supremeCourtNotice with
  | some n => plusBusinessDays holiday n 10
  | Option.none => judgment.plus 60

/-- 1.9(b)(4): the fee order signed and sent by the ninetieth day after the final
ruling. -/
def rule1_9b4 (finalRuling : Day) : Day := finalRuling.plus 90

/-- 1.9(c): a motion to reconsider, within thirty days of actual receipt of the
order. -/
def rule1_9c (received : Day) : Day := received.plus 30

/-- 1.5(a): not through the statewide electronic filing manager; paper, fax or
email only (1.5(b)). -/
inductive Channel where
  | paper
  | fax
  | email
  | electronicFilingManager
  deriving DecidableEq, Repr

def rule1_5 (c : Channel) : Bool :=
  match c with
  | .electronicFilingManager => false
  | _ => true

def cites : List (Code × String) := [(.FA, "33.003"), (.FA, "33.004")]

#guard citesExist cites

def courtCites : List (RuleSet × String) :=
  [(.BYPASS, "1.5"), (.BYPASS, "1.6"), (.BYPASS, "1.9"), (.BYPASS, "2.5"), (.BYPASS, "3.2"),
   (.BYPASS, "3.3")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **A postponement with no ready date stops the clock**: nothing is deemed
denied. -/
theorem no_ready_no_denial (h : Holidays) (filed today : Day) (ruled : Bool) :
    rule2_5g h ⟨filed, true, Option.none⟩ ruled today = .none := rfl

/-- **A ruling made is never displaced by the default.** -/
theorem ruled_no_default (h : Holidays) (p : Proceeding) (today : Day) :
    rule2_5g h p true today = .none := by
  unfold rule2_5g
  split <;> simp

/-- Filed Friday 4 December 2026: ruling by Friday the 11th, and on the 12th an
unruled application is deemed denied. -/
example : rulingDue noHolidays ⟨date 2026 12 4, false, Option.none⟩ = some (date 2026 12 11) := by
  decide
example : rule2_5g noHolidays ⟨date 2026 12 4, false, Option.none⟩ false (date 2026 12 12)
    = .applicationDeniedByRule := by decide
example : rule2_5g noHolidays ⟨date 2026 12 4, false, Option.none⟩ false (date 2026 12 11)
    = .none := by decide

end TxLaw.Rules.Court.BypassTimes
