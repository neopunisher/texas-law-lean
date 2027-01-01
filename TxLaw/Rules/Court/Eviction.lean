import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Civ. P. 510: eviction cases

The timetable of an eviction in justice court: computing time, the appearance
date and service, summary disposition, the jury demand, judgment and the writ of
possession, and the five-day appeal. Written from
`data/derived/text/TRCP.jsonl`.

**Not modelled.** Who may appear (510.3), the petition's contents beyond the
rent claim's limit (510.6(a)), service details (510.5, 510.8(e)–(f)), discovery
and pretrial (510.13–510.14), jury selection, the contest of a statement of
inability to pay, and the county court trial (510.20–510.23). Property Code
ch. 24, which gives the notice to vacate, is a statute and is not read here.

A defect of the text: Rule 510.19(e) requires notice of an appeal to be served
"using a method approved under Rule 501.5", and there is no Rule 501.5; 501.4 is
the rule on serving papers. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.Eviction

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- Legal holidays (state or federal), and days the court is closed for all or
part of the day. -/
structure Calendar where
  holiday : Holidays := noHolidays
  closedPartOfDay : Day → Bool := fun _ => false

def Calendar.shut (c : Calendar) (d : Day) : Bool := closed c.holiday d || c.closedPartOfDay d

/-- 510.4(a): exclude the day of the event, count every day, include the last,
and carry it to the next business day. -/
def rule510_4 (c : Calendar) (event : Day) (period : Nat) : Day :=
  (event.plus period).rollPast c.shut

/-- 510.6(e): a claim for rent may be joined if not more than $20,000, excluding
statutory interest and court costs but including attorney fees. -/
def rule510_6e (rentAndFees : Cents) : Bool := decide (rentAndFees ≤ 20_000_00)

/-- 510.8(b)(10): the trial day on the citation is not less than 10 nor more than
21 days after the petition is filed. -/
def appearanceDayAllowed (filed trial : Day) : Bool :=
  decide (filed.plus 10 ≤ trial) && decide (trial ≤ filed.plus 21)

/-- 510.8(d)(4): served at least 4 days before the day set for trial, and never
on a Sunday. -/
def serviceAllowed (served trial : Day) : Bool :=
  decide (served.plus 4 ≤ trial) && !isSunday served

/-- 510.8(d)(2): after 5 business days without service, the plaintiff may ask for
an alias citation to another officer. -/
def aliasAvailable (c : Calendar) (petitionFiled today : Day) (served : Bool) : Bool :=
  !served && decide (plusBusinessDays c.holiday petitionFiled 5 < today)

/-- 510.15(b): "No eviction trial may be held until 4 days has passed after
service". -/
def trialMayBeHeld (served trial : Day) : Bool := decide (served.plus 4 < trial)

/-- 510.10(a)(2): the response to a motion for summary disposition, within 4
days after service of the petition. A court may still consider a late one if
there are disputed facts and no judgment. -/
def rule510_10a2 (c : Calendar) (served : Day) : Day := rule510_4 c served 4

/-- 510.15(c)(1): a jury is demanded at least 3 days before trial or 3 days after
service, whichever is later. -/
def juryDemandDue (served trial : Day) : Day := (trial.minus 3).later (served.plus 3)

/-- 510.19(a): appeal within 5 days after the judgment is signed. -/
def rule510_19a (c : Calendar) (signed : Day) : Day := rule510_4 c signed 5

/-- 510.19(d)(2)(A): the initial rent goes into the registry within 5 days of the
date the defendant files the appeal. -/
def initialRentDue (c : Calendar) (appealFiled : Day) : Day := rule510_4 c appealFiled 5

/-- 510.18(f): with no rental agreement, the rent for each period during appeal
is the greater of $250 and the fair market rent the court determines, in cents. -/
def rule510_18f (fairMarket : Option Cents) : Cents := max 250_00 (fairMarket.getD 0)

/-- 510.18(g)(1): the first day a writ may issue: not before the 6th day after
judgment, or the day after the appeal deadline, whichever is later. -/
def writEarliest (c : Calendar) (signed : Day) : Day :=
  (signed.plus 6).later ((rule510_19a c signed).plus 1)

/-- 510.18(g)(1): the last day: 60 days after judgment, or 90 for good cause. -/
def writLatestIssue (signed : Day) (goodCause : Bool) : Day :=
  signed.plus (if goodCause then 90 else 60)

/-- 510.18(g)(1), (3): may the writ issue today? -/
def writMayIssue (c : Calendar) (signed today : Day) (goodCause : Bool)
    (appealPerfected rentPaidWhereDue : Bool) : Bool :=
  !(appealPerfected && rentPaidWhereDue) &&
  decide (writEarliest c signed ≤ today) && decide (today ≤ writLatestIssue signed goodCause)

/-- 510.18(g)(2): never executed after the 90th day after judgment. -/
def writMayBeExecuted (signed today : Day) : Bool := decide (today ≤ signed.plus 90)

/-- 510.9(c): with a possession bond, a writ issues immediately on demand only if
the bond is approved, notice of it was served at least 7 days before, judgment
was rendered, and after a default the judgment was served (510.16(b)). -/
structure Bond where
  approved : Bool
  noticeServed : Day
  judgment : Option Day
  defaulted : Bool
  judgmentServed : Bool
  deriving DecidableEq

def immediateWrit (b : Bond) (today : Day) : Bool :=
  b.approved && decide (b.noticeServed.plus 7 ≤ today) && b.judgment.isSome &&
  (!b.defaulted || b.judgmentServed)

/-- 510.18(i): no motion for new trial. -/
def motionForNewTrialAllowed : Bool := false

def courtCites : List (RuleSet × String) :=
  [(.TRCP, "510.4"), (.TRCP, "510.6"), (.TRCP, "510.8"), (.TRCP, "510.9"), (.TRCP, "510.10"),
   (.TRCP, "510.15"), (.TRCP, "510.18"), (.TRCP, "510.19")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- **No writ before the time to appeal has run**, whatever the calendar. -/
theorem writ_after_appeal_time (c : Calendar) (signed : Day) :
    rule510_19a c signed < writEarliest c signed := by
  show (rule510_19a c signed).n < (writEarliest c signed).n
  unfold writEarliest
  rw [Day.later_n]
  refine Nat.lt_of_lt_of_le (Nat.lt_succ_self _) (Nat.le_max_right _ _)

/-- **A defendant who has perfected an appeal and paid what is due cannot be put
out on this judgment.** -/
theorem appeal_stops_writ (c : Calendar) (signed today : Day) (g : Bool) :
    writMayIssue c signed today g true true = false := rfl

/-- Judgment Friday 4 December 2026: appeal by Wednesday the 9th, writ no earlier
than Thursday the 10th. Signed Monday the 7th: appeal by Monday the 14th. -/
example : rule510_19a {} (date 2026 12 4) = date 2026 12 9 := by decide
example : writEarliest {} (date 2026 12 4) = date 2026 12 10 := by decide
example : rule510_19a {} (date 2026 12 7) = date 2026 12 14 := by decide
example : writEarliest {} (date 2026 12 7) = date 2026 12 15 := by decide
example : rule510_6e 20_000_01 = false := by decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def fourthDayTrial : OpenQuestion where
  sections := []
  question := "Tex. R. Civ. P. 510.15(b) and 510.8(d)(4): service must be at least 4 days before the trial day, and no trial may be held until 4 days has passed after service. May a defendant served four days before be tried that day?"
  assumed := "No (`trialMayBeHeld`): on the fourth day after service four days have not yet passed, so the first trial day is the fifth, though such service is in time under 510.8(d)(4)."

theorem fourthDayTrial_settled : Settled fourthDayTrial := sorry

end CaseLaw

end TxLaw.Rules.Court.Eviction
