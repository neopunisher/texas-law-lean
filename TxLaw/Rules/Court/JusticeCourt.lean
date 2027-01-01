import TxLaw.Rules.Court.CivilTime

/-!
# Tex. R. Civ. P. 500.4, 501.4, 502.5, 505.3, 506.1: justice court

Justice court counts every day, has its own mailbox rule, its own answer date,
and short periods after judgment. Written from `data/derived/text/TRCP.jsonl`.
These are Part V's rules for cases other than eviction (see `Court.Eviction`).

**Not modelled.** Which cases Part V governs (500.3, 500.2), service of citation
(501.1–501.3), pretrial and trial, and the contents of a bond. Which days the
court is closed before 5:00 p.m. is an input.

A defect of the text: Rule 501.4 letters two subdivisions "(d)", "Certificate
of Service" and "Failure to Serve". A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Court.JusticeCourt

open TxLaw.Rules TxLaw.Rules.Court.CivilTime

/-- The days that matter: legal holidays, and days the court is closed before
5:00 p.m. -/
structure Calendar where
  holiday : Holidays := noHolidays
  closesEarly : Day → Bool := fun _ => false

/-- A day on which a justice court period cannot end. -/
def Calendar.shut (c : Calendar) (d : Day) : Bool := closed c.holiday d || c.closesEarly d

/-- 500.4(a): exclude the day of the event, count every day, include the last,
and carry it past weekends, holidays and early closings. There is no rule for
short periods. -/
def rule500_4a (c : Calendar) (event : Day) (period : Nat) : Day :=
  (event.plus period).rollPast c.shut

/-- 500.4(b): deposited in the mail on or before the due date and received within
10 days of it. -/
def rule500_4b (c : Calendar) (due deposited : Day) (received : Option Day) : Bool :=
  decide (deposited ≤ due) &&
    match received with
    | some r => decide (r ≤ rule500_4a c due 10)
    | none => false

/-- 501.4(a): how a paper was served. -/
inductive Method where
  | inPerson
  /-- Courier-receipted delivery, certified or registered mail. -/
  | mailOrCourier (mailed : Bool)
  | fax
  | email (consented : Bool)
  | courtDirected
  deriving DecidableEq, Repr

/-- 501.4(a)(4): email only with written consent. -/
def methodAllowed : Method → Bool
  | .email consented => consented
  | _ => true

/-- 501.4(a)(3), (4): fax or email after 5:00 p.m. is served the next day. -/
def servedOn (m : Method) (sent : Day) (after5pm : Bool) : Day :=
  match m with
  | .fax | .email _ => if after5pm then sent.plus 1 else sent
  | _ => sent

/-- 501.4(b): mail adds 3 days to the time to respond. -/
def respondBy (c : Calendar) (m : Method) (sent : Day) (after5pm : Bool) (period : Nat) : Day :=
  let extra := if m = .mailOrCourier true then 3 else 0
  rule500_4a c (servedOn m sent after5pm) (period + extra)

/-- 502.5(d), (e): the answer date: 14 days after service, or, when served by
publication, 42 days after the citation issued. -/
inductive Served where
  | citation (day : Day)
  | publication (issued : Day)
  deriving DecidableEq

def rule502_5 (c : Calendar) : Served → Day
  | .citation d => rule500_4a c d 14
  | .publication issued => rule500_4a c issued 42

/-- The three motions of Rule 505.3(a)–(c). -/
inductive After where
  /-- A dismissed plaintiff's motion to reinstate. -/
  | reinstate
  /-- A defaulted defendant's motion to set aside. -/
  | setAside
  | newTrial
  deriving DecidableEq, Repr

/-- 505.3(a)–(c): each is due no later than 14 days after the order or judgment
is signed. -/
def rule505_3 (c : Calendar) (signed : Day) : Day := rule500_4a c signed 14

/-- 505.3(a)–(c): a copy is served no later than the next business day. -/
def copyDue (c : Calendar) (filed : Day) : Day := plusBusinessDays c.holiday filed 1

/-- 505.3(c): "Only one new trial may be granted to either party." -/
def newTrialAvailable (alreadyGranted : Nat) : Bool := alreadyGranted == 0

/-- 505.3(e): a motion not ruled on is denied at 5:00 p.m. on the 21st day after
the judgment was signed. -/
def rule505_3e (c : Calendar) (signed : Day) : Day := rule500_4a c signed 21

/-- The day the motion stands denied. -/
def deniedOn (c : Calendar) (signed : Day) (ruled : Option Day) : Day :=
  match ruled with
  | some r => r.earlier (rule505_3e c signed)
  | none => rule505_3e c signed

/-- A judgment and the motion under Rule 505.3, if one was filed. -/
structure Judgment where
  signed : Day
  /-- A motion to reinstate, set aside or for new trial was filed. -/
  motion : Bool := false
  /-- The day it was denied by a ruling, if it was. -/
  ruled : Option Day := none
  deriving DecidableEq

/-- 506.1(a): appeal within 21 days after the judgment is signed or the motion,
if any, is denied. -/
def rule506_1a (c : Calendar) (j : Judgment) : Day :=
  rule500_4a c (if j.motion then deniedOn c j.signed j.ruled else j.signed) 21

inductive Party where
  | plaintiff
  | defendant
  deriving DecidableEq, Repr

/-- 506.1(b), (c): the bond or cash deposit, in cents: $500 from a plaintiff,
twice the judgment from a defendant. -/
def rule506_1b (p : Party) (judgment : Cents) : Cents :=
  match p with
  | .plaintiff => 500_00
  | .defendant => 2 * judgment

/-- 506.1(d)(2): a contest of a statement of inability, within 7 days after the
opposing party receives notice of it. -/
def rule506_1d2 (c : Calendar) (noticeReceived : Day) : Day := rule500_4a c noticeReceived 7

/-- 506.1(e): notice of the appeal served within 7 days of filing a bond or
deposit. -/
def rule506_1e (c : Calendar) (bondFiled : Day) : Day := rule500_4a c bondFiled 7

def courtCites : List (RuleSet × String) :=
  [(.TRCP, "500.4"), (.TRCP, "501.4"), (.TRCP, "502.5"), (.TRCP, "505.3"), (.TRCP, "506.1")]

#guard courtCitesExist courtCites

/-! ## Statements and proofs -/

/-- A period never ends before its last calendar day. -/
theorem not_early (c : Calendar) (event : Day) (n : Nat) : event.plus n ≤ rule500_4a c event n :=
  Day.le_rollPast _ _ 31

/-- **An undecided motion moves the appeal date**: it runs from the 21st day, not
from the judgment. -/
theorem pending_motion_runs_from_denial (c : Calendar) (signed : Day) :
    rule506_1a c ⟨signed, true, none⟩ = rule500_4a c (rule505_3e c signed) 21 := rfl

/-- A defendant who appeals a judgment of more than $250 posts more than a
plaintiff does. -/
theorem defendant_posts_more (j : Cents) (h : 250_00 < j) :
    rule506_1b .plaintiff j < rule506_1b .defendant j := by
  have h' : (25000 : Nat) < j := h
  show (50000 : Nat) < 2 * (j : Nat)
  omega

/-- **Three days counted from Friday end Monday**, where Rule 4 would end them on
Wednesday: justice court counts the weekend. -/
example : rule500_4a {} (date 2026 12 11) 3 = date 2026 12 14 := by decide
example : CivilTime.rule4 noHolidays (date 2026 12 11) 3 = date 2026 12 16 := by decide

/-- Served Friday 4 December 2026, the answer is due Friday the 18th. -/
example : rule502_5 {} (.citation (date 2026 12 4)) = date 2026 12 18 := by decide

/-- Judgment 4 December: a motion by the 18th, denied by law on Monday the 28th
(the 21st day is Christmas, taken as a holiday), appeal by Monday 18 January. -/
example : rule505_3 {} (date 2026 12 4) = date 2026 12 18 := by decide
example : rule505_3e { holiday := fun d => d == date 2026 12 25 } (date 2026 12 4)
    = date 2026 12 28 := by decide
example : rule506_1a { holiday := fun d => d == date 2026 12 25 }
    ⟨date 2026 12 4, true, none⟩ = date 2027 1 18 := by decide

/-! ## Questions the text leaves open -/

namespace CaseLaw

def denialOnAWeekend : OpenQuestion where
  sections := []
  question := "Tex. R. Civ. P. 505.3(e) and 500.4(a): when the 21st day after judgment is a Saturday, Sunday or holiday, is the motion denied at 5:00 p.m. that day or on the next business day?"
  assumed := "The next business day (`rule505_3e`), 500.4(a) applying to every period in these rules."

theorem denialOnAWeekend_settled : Settled denialOnAWeekend := sorry

end CaseLaw

end TxLaw.Rules.Court.JusticeCourt
