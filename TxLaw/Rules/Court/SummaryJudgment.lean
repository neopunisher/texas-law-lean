import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Civ. P. 166a and Gov't Code § 23.303: summary judgment

The rule as rewritten in 2026 to carry out § 23.303: the response 21 days after
the motion is filed, the reply 7 days after the response, no hearing within 35
days of filing, a setting within 60 days (90 for docket, good cause or the
movant's agreement), and a written ruling within 90 days after the hearing or
submission. Written from `data/derived/text/TRCP.jsonl` and `GV.jsonl`.

**Not modelled.** What a motion, response or affidavit must contain (166a(b),
(d)(2), (j)), the standards for granting (166a(h), a judgment about the
evidence), late evidence, and the clerk's quarterly report under
§ 23.303(c)–(d). Gov't Code § 23.303 reaches the business court, district courts
and statutory county courts; the rule's timetable is not limited to them. A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.SummaryJudgment

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- The two motions of 166a(a). A combined motion is both. -/
inductive Kind where
  | traditional
  | noEvidence
  deriving DecidableEq, Repr

/-- What is true when the motion is filed. -/
structure Stage where
  /-- The nonmovant has appeared or answered. -/
  appeared : Bool
  /-- A court order sets a deadline for filing, and it has been met. -/
  withinOrderedDeadline : Option Bool := none
  /-- There has been adequate time for discovery. -/
  adequateTimeForDiscovery : Bool
  deriving DecidableEq, Repr

/-- 166a(b)(3): may the motion be filed now? -/
def rule166a_b3 (k : Kind) (s : Stage) : Bool :=
  match k with
  | .traditional => s.withinOrderedDeadline.getD s.appeared
  | .noEvidence => s.adequateTimeForDiscovery

/-- 166a(d)(1): the response, "within 21 days after the motion is filed", unless
leave or an agreement set another day. -/
def rule166a_d1 (holiday : Holidays) (motionFiled : Day) (ordered : Option Day := none) : Day :=
  ordered.getD (rule4 holiday motionFiled 21)

/-- 166a(e)(1): the reply, "within 7 days after the response is filed". -/
def rule166a_e1 (holiday : Holidays) (responseFiled : Day) (ordered : Option Day := none) : Day :=
  ordered.getD (rule4 holiday responseFiled 7)

/-- Why a setting may go to the 90th day (166a(g)(1)(B)). -/
structure Later where
  docketRequires : Bool := false
  goodCause : Bool := false
  movantAgrees : Bool := false
  deriving DecidableEq, Repr

def Later.any (l : Later) : Bool := l.docketRequires || l.goodCause || l.movantAgrees

/-- 166a(g)(1), § 23.303(a)(1): the last day on which the hearing or submission
may be set. -/
def latestSetting (holiday : Holidays) (motionFiled : Day) (l : Later) : Day :=
  rule4 holiday motionFiled (if l.any then 90 else 60)

/-- 166a(g)(1): a date "must not be set within 35 days after the motion's
filing", and must be within the 60 or 90. -/
def settingAllowed (holiday : Holidays) (motionFiled hearing : Day) (l : Later := {}) : Bool :=
  decide (motionFiled.plus 35 < hearing) && decide (hearing ≤ latestSetting holiday motionFiled l)

/-- 166a(i), § 23.303(a)(2): the written ruling, "within 90 days after the
hearing or submission date". -/
def rule166a_i (holiday : Holidays) (hearing : Day) : Day := rule4 holiday hearing 90

def cites : List (Code × String) := [(.GV, "23.303")]

#guard citesExist cites

def courtCites : List (RuleSet × String) := [(.TRCP, "166a"), (.TRCP, "4")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

private theorem long (h : Holidays) (d : Day) (n : Nat) (hn : 5 < n) :
    rule4 h d n = roll h (d.plus n) := by
  have : isShort n = false := by simp [isShort]; omega
  simp [rule4, this, rule4Long]

/-- **A timely response is always replied to before the earliest day a hearing
can be**: with no holidays and no order changing the times, the reply is due
before the 36th day. -/
theorem reply_due_before_any_hearing (filed response : Day)
    (hr : response ≤ rule166a_d1 noHolidays filed) :
    rule166a_e1 noHolidays response < filed.plus 36 := by
  have h1 : rule166a_d1 noHolidays filed ≤ (filed.plus 21).plus 2 := by
    simp only [rule166a_d1, Option.getD_none, long noHolidays filed 21 (by omega)]
    exact roll_noHolidays_le _
  have h2 : rule166a_e1 noHolidays response ≤ (response.plus 7).plus 2 := by
    simp only [rule166a_e1, Option.getD_none, long noHolidays response 7 (by omega)]
    exact roll_noHolidays_le _
  have h3 := Nat.le_trans hr h1
  simp only [Day.le_def, Day.lt_def, Day.plus] at *
  omega

/-- A setting on or before the 35th day is never allowed, whatever the reason. -/
theorem not_within_35 (h : Holidays) (filed hearing : Day) (l : Later)
    (hh : hearing ≤ filed.plus 35) : settingAllowed h filed hearing l = false := by
  have : decide (filed.plus 35 < hearing) = false := decide_eq_false (Nat.not_lt.mpr hh)
  simp [settingAllowed, this]

/-- **An exception only lengthens the window.** -/
theorem exception_only_extends (h : Holidays) (filed hearing : Day) (l : Later)
    (ha : settingAllowed h filed hearing {} = true) : settingAllowed h filed hearing l = true := by
  simp only [settingAllowed, Bool.and_eq_true, decide_eq_true_eq] at ha ⊢
  refine ⟨ha.1, Nat.le_trans ha.2 ?_⟩
  unfold latestSetting
  cases hl : l.any
  · exact Nat.le_refl _
  · simp only [Later.any, Bool.or_self, Bool.false_eq_true, ↓reduceIte,
      long h filed 60 (by omega), long h filed 90 (by omega)]
    exact roll_mono h (Nat.add_le_add_left (by omega : 60 ≤ 90) filed.n)

/-- A motion filed Friday 4 December 2026: the response is due on the 25th, or
on Monday the 28th with the 25th a holiday; no hearing on or before 8 January;
the last day for one is Tuesday 2 February. -/
example : rule166a_d1 noHolidays (date 2026 12 4) = date 2026 12 25 := by decide
example : rule166a_d1 (fun d => d == date 2026 12 25) (date 2026 12 4) = date 2026 12 28 := by
  decide
example : settingAllowed noHolidays (date 2026 12 4) (date 2027 1 8) = false := by decide
example : settingAllowed noHolidays (date 2026 12 4) (date 2027 1 11) = true := by decide
example : settingAllowed noHolidays (date 2026 12 4) (date 2027 2 3) = false := by decide
example : settingAllowed noHolidays (date 2026 12 4) (date 2027 2 3) { goodCause := true }
    = true := by decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def thirtyFifthDay : OpenQuestion where
  sections := []
  question := "Tex. R. Civ. P. 166a(g)(1): a hearing or submission 'must not be set within 35 days after the motion's filing' — may it be set on the 35th day itself?"
  assumed := "No (`settingAllowed`): the 35th day is within 35 days, so the first day is the 36th."

theorem thirtyFifthDay_settled : Settled thirtyFifthDay := sorry

end CaseLaw

end TxLaw.Rules.Court.SummaryJudgment
