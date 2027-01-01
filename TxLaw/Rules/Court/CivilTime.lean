import TxLaw.Rules.Core
import TxLaw.CourtRulesData.Cites

/-!
# Tex. R. Civ. P. 4, 5, 6, 21 and 21a: time, service and filing in civil cases

The counting every other civil deadline rests on: how a period is computed, what
mail adds, when an electronic filing is filed, when the mailbox saves a paper
filed by post, and when a court may enlarge a period. Written from the text in
`data/derived/text/TRCP.jsonl`.

* Rule 4: the day of the event is not counted; a last day that is a Saturday,
  Sunday or legal holiday runs to the next day that is none of these; a period of
  five days or less does not count those days, except the three-day periods of
  Rules 21 and 21a.
* Rule 21a(c): three days are added when the paper is served by mail.

Legal holidays are an input. Days are whole days: the 5:00 p.m. and midnight
points are Boolean facts.

**Not modelled.** Rule 21(f)(6) (technical failure), 21(f)(12)'s original wills
beyond the day count, the certificates of service (21(d), 21a(e)), and Rule 21d.
Justice court counts differently (`Court.JusticeCourt`), and so does the
appellate rule (`Court.AppealTimes`). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.CivilTime

open TxLaw.Rules

/-! ## Types -/

/-- How a paper other than the first citation reached the party (21a(a), (b)). -/
inductive Method where
  | inPerson
  | mail
  | commercialDelivery
  | fax
  | email
  /-- Through the electronic filing manager. -/
  | electronic
  | courtDirected
  deriving DecidableEq, Repr

/-- One service of a paper. -/
structure Service where
  method : Method
  /-- The day of delivery, of deposit in the mail or with the delivery service,
  of receipt of the fax, or of transmission to the filing service provider. -/
  day : Day
  /-- Completed after 5:00 p.m. local time of the recipient. -/
  after5pm : Bool := false
  deriving DecidableEq

/-! ## The text, clause by clause -/

/-- A day on which a period cannot end (Rule 4). -/
def closed (holiday : Holidays) (d : Day) : Bool := isWeekend d || holiday d

/-- Roll a last day forward past Saturdays, Sundays and legal holidays. -/
def roll (holiday : Holidays) (d : Day) : Day := d.rollPast (closed holiday)

/-- Rule 4, first and second sentences, without the short-period rule: the day of
the event is excluded and the last day included, then rolled. -/
def rule4Long (holiday : Holidays) (event : Day) (period : Nat) : Day :=
  roll holiday (event.plus period)

/-- Rule 4, third sentence: for a period "of five days or less" Saturdays,
Sundays and legal holidays are not counted. -/
def isShort (period : Nat) : Bool := period ≤ 5

/-- Rule 4: the last day of a period of `period` days after `event`. -/
def rule4 (holiday : Holidays) (event : Day) (period : Nat) : Day :=
  if isShort period then plusBusinessDays holiday event period
  else rule4Long holiday event period

/-- The last day of a period counted forward in years or months from an event:
the calendar date, then Rule 4's roll. -/
def rule4Months (holiday : Holidays) (event : Day) (months : Nat) : Day :=
  roll holiday (plusMonths event months)

/-- Rule 21a(b)(1)–(3): the day service is complete, or "deemed served". -/
def rule21a_b (s : Service) : Day :=
  match s.method with
  | .fax => if s.after5pm then s.day.plus 1 else s.day
  | _ => s.day

/-- Rule 21a(c): only service "by mail" adds three days. -/
def mailDays (m : Method) : Nat := if m = .mail then 3 else 0

/-- Rule 4 with Rule 21a(c): the last day to act within `period` days after
service. The three mail days are counted even when the period is short. -/
def dueAfterService (holiday : Holidays) (s : Service) (period : Nat) : Day :=
  let served := rule21a_b s
  let base := if isShort period then plusBusinessDays holiday served period else served.plus period
  roll holiday (base.plus (mailDays s.method))

/-- Rule 21(b): notice of a court proceeding is served "not less than three days
before" it, unless the rules or the court say otherwise. The three days count
weekends (Rule 4). -/
def noticeDays (m : Method) : Nat := 3 + mailDays m

/-- Was the notice of a proceeding on `hearing` served in time? `shortened` is a
shorter period the court set. -/
def noticeTimely (s : Service) (hearing : Day) (shortened : Option Nat := none) : Bool :=
  decide ((rule21a_b s).plus (shortened.getD (noticeDays s.method)) ≤ hearing)

/-- One electronic filing (21(f)(5)). -/
structure Transmission where
  /-- The day it reached the filing party's electronic filing service provider. -/
  day : Day
  /-- It needs a motion and an order allowing its filing. -/
  needsLeave : Bool := false
  /-- The day that motion was granted. -/
  leaveGranted : Option Day := none
  deriving DecidableEq

/-- Rule 21(f)(5): the day an electronically filed document is deemed filed;
`none` while leave it needs has not been granted. -/
def rule21f5 (holiday : Holidays) (t : Transmission) : Option Day :=
  if t.needsLeave then t.leaveGranted else some (roll holiday t.day)

/-- Rule 21(f)(5): timely if deemed filed on or before the deadline (before
midnight in the court's time zone, unless a time of day is set). -/
def timelyElectronic (holiday : Holidays) (deadline : Day) (t : Transmission) : Bool :=
  match rule21f5 holiday t with
  | some d => decide (d ≤ deadline)
  | none => false

/-- Rule 21(f)(12): an original will filed for probate electronically must reach
the clerk "within three business days after the application is filed". -/
def originalWillDue (holiday : Holidays) (applicationFiled : Day) : Day :=
  plusBusinessDays holiday applicationFiled 3

/-- A paper sent to the clerk by post (Rule 5). -/
structure Posted where
  /-- Sent by first-class United States mail, properly addressed and stamped. -/
  firstClassProper : Bool
  /-- The day deposited in the mail. -/
  deposited : Day
  /-- The day the clerk received it, if it has arrived. -/
  received : Option Day
  deriving DecidableEq

/-- Rule 5, the mailbox sentence: deemed filed in time if mailed on or before
the last day and received "not more than ten days tardily". The ten days are a
period under these rules, so Rule 4 rolls their end. -/
def rule5Mailbox (holiday : Holidays) (lastDay : Day) (p : Posted) : Bool :=
  p.firstClassProper && decide (p.deposited ≤ lastDay) &&
    match p.received with
    | some r => decide (r ≤ rule4 holiday lastDay 10)
    | none => false

/-- A request to enlarge a period (Rule 5). -/
structure Enlargement where
  /-- The period is one for action under the rules relating to new trials. -/
  newTrialPeriod : Bool
  /-- Applied for before the period, or its earlier extension, expired. -/
  beforeExpiry : Bool
  /-- A motion was made. -/
  onMotion : Bool
  /-- The court finds (good) cause shown. -/
  causeShown : Bool
  deriving DecidableEq, Repr

/-- Rule 5: may the court enlarge the period? Never for new trials, except as the
rules state; before expiry with or without motion for cause; after expiry only
on motion with good cause. -/
def rule5Enlarge (e : Enlargement) : Bool :=
  if e.newTrialPeriod then false
  else if e.beforeExpiry then e.causeShown
  else e.onMotion && e.causeShown

/-- What is being done on a Sunday (Rule 6). -/
inductive SundayAct where
  | commenceSuit
  | issueOrServeProcess
  | citationByPublication
  deriving DecidableEq, Repr

/-- Rule 6: may it be done on a Sunday? `ancillary`: the case is one of
injunction, attachment, garnishment, sequestration or distress. -/
def rule6 (act : SundayAct) (ancillary : Bool) : Bool :=
  match act with
  | .citationByPublication => true
  | _ => ancillary

def courtCites : List (RuleSet × String) :=
  [(.TRCP, "4"), (.TRCP, "5"), (.TRCP, "6"), (.TRCP, "21"), (.TRCP, "21a")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- Rolling never moves a day back. -/
theorem le_roll (h : Holidays) (d : Day) : d ≤ roll h d := Day.le_rollPast _ d 31

private theorem rollPast_fuel_mono (c : Day → Bool) (k : Nat) (e : Day) :
    e.rollPast c k ≤ e.rollPast c (k + 1) := by
  induction k generalizing e with
  | zero => exact Day.le_rollPast c e 1
  | succ n ih =>
    simp only [LawCore.Day.rollPast]
    split
    · exact ih (e.plus 1)
    · exact Nat.le_refl _

private theorem rollPast_mono (c : Day → Bool) (k : Nat) (d e : Day) (h : d ≤ e) :
    d.rollPast c k ≤ e.rollPast c k := by
  induction k generalizing d e with
  | zero => exact h
  | succ n ih =>
    rcases Nat.eq_or_lt_of_le h with hx | hx
    · rw [show d = e from congrArg LawCore.Day.mk hx]; exact Nat.le_refl _
    · have h1 : d.plus 1 ≤ e := hx
      simp only [LawCore.Day.rollPast]
      split
      · rename_i hd
        split
        · exact ih (d.plus 1) (e.plus 1) (Nat.le_succ_of_le h1)
        · rename_i he
          have := ih (d.plus 1) e h1
          have hfix : e.rollPast c n = e := by
            cases n with
            | zero => rfl
            | succ m => simp [LawCore.Day.rollPast, he]
          rwa [hfix] at this
      · split
        · exact Nat.le_trans h (Nat.le_trans (Nat.le_succ e.n) (Day.le_rollPast c (e.plus 1) n))
        · exact h

/-- A later last day never rolls to an earlier one. -/
theorem roll_mono (h : Holidays) {d e : Day} (hde : d ≤ e) : roll h d ≤ roll h e :=
  rollPast_mono _ 31 d e hde

theorem closed_noHolidays : closed noHolidays = isWeekend := by
  funext d; simp [closed, noHolidays]

/-- With no holidays, rolling moves a day at most two days. -/
theorem roll_noHolidays_le (d : Day) : roll noHolidays d ≤ d.plus 2 := by
  unfold roll
  rw [closed_noHolidays, rollPast_isWeekend d 28]
  split
  · exact Nat.le_refl _
  · split
    · exact Nat.le_succ (d.n + 1)
    · exact Nat.le_add_right d.n 2

/-- **A period of more than five days never ends before its last calendar day.** -/
theorem long_not_early (h : Holidays) (event : Day) (period : Nat) (hp : 5 < period) :
    event.plus period ≤ rule4 h event period := by
  have : isShort period = false := by simp [isShort]; omega
  simp only [rule4, this, Bool.false_eq_true, ↓reduceIte, rule4Long]
  exact le_roll h _

/-- **Mail never shortens the time**: for the same day of service, serving by
mail gives a last day no earlier than delivering in person. -/
theorem mail_not_earlier (h : Holidays) (d : Day) (period : Nat) :
    dueAfterService h ⟨.inPerson, d, false⟩ period ≤ dueAfterService h ⟨.mail, d, false⟩ period := by
  apply roll_mono
  simp [rule21a_b, mailDays, Day.le_def, Day.plus]

/-- **Only mail adds the three days**: a commercial delivery service does not,
though service by it is complete on deposit just as service by mail is. -/
theorem courier_adds_nothing (h : Holidays) (d : Day) (period : Nat) :
    dueAfterService h ⟨.commercialDelivery, d, false⟩ period
      = dueAfterService h ⟨.inPerson, d, false⟩ period := rfl

/-- A document needing leave is not filed until leave is granted, however early
it was sent. -/
theorem leave_pending_not_timely (h : Holidays) (deadline day : Day) :
    timelyElectronic h deadline ⟨day, true, none⟩ = false := rfl

/-- **Sent on a Saturday, filed on Monday** (21(f)(5)(A)). -/
example : rule21f5 noHolidays ⟨date 2026 12 12, false, none⟩ = some (date 2026 12 14) := by decide

/-- Twenty days from Friday 4 December 2026 is Thursday the 24th; with the 24th
and 25th holidays the period runs to Monday the 28th. -/
example : rule4 noHolidays (date 2026 12 4) 20 = date 2026 12 24 := by decide
example : rule4 (fun d => d == date 2026 12 24 || d == date 2026 12 25) (date 2026 12 4) 20
    = date 2026 12 28 := by decide

/-- A three-day period from Friday 11 December 2026 skips the weekend and ends
Wednesday the 16th; a six-day period counts it and ends Thursday the 17th. -/
example : rule4 noHolidays (date 2026 12 11) 3 = date 2026 12 16 := by decide
example : rule4 noHolidays (date 2026 12 11) 6 = date 2026 12 17 := by decide

/-- Notice of a hearing mailed on Friday the 11th is not good for Monday the
14th; handed over that day it is. -/
example : noticeTimely ⟨.mail, date 2026 12 11, false⟩ (date 2026 12 14) = false := by decide
example : noticeTimely ⟨.inPerson, date 2026 12 11, false⟩ (date 2026 12 14) = true := by decide

/-- Mailed on the last day and received nine days later: timely. -/
example : rule5Mailbox noHolidays (date 2026 12 11)
    ⟨true, date 2026 12 11, some (date 2026 12 20)⟩ = true := by decide
example : rule5Mailbox noHolidays (date 2026 12 11)
    ⟨true, date 2026 12 12, some (date 2026 12 14)⟩ = false := by decide

example : rule5Enlarge ⟨true, true, true, true⟩ = false := by decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def shortPeriodPlusMail : OpenQuestion where
  sections := []
  question := "Tex. R. Civ. P. 4 and 21a(c): when a period of five days or less is extended by three days because of mail, are Saturdays, Sundays and holidays still left out of the original period, although the period as extended is longer than five days?"
  assumed := "Yes: the original period is still short (`dueAfterService`), and the three added days are counted on the calendar."

theorem shortPeriodPlusMail_settled : Settled shortPeriodPlusMail := sorry

def noticeByMail : OpenQuestion where
  sections := []
  question := "Tex. R. Civ. P. 21(b) and 21a(c): is mailed notice of a court proceeding due three days earlier? Rule 21a(c) speaks of acting within a period after service, and Rule 21(b) of notice before a proceeding."
  assumed := "Yes (`noticeDays`): the stricter of the two readings, so that a notice this file accepts is good under both."

theorem noticeByMail_settled : Settled noticeByMail := sorry

end CaseLaw

end TxLaw.Rules.Court.CivilTime
