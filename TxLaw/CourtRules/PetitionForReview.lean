import TxLaw.Authority
import TxLaw.Rules.Core

/-!
# When a petition for review is due: TRAP 4.1(a), 49.1, 49.5, 49.9, 53.7, 56.1(d)

The time to move for rehearing or en banc reconsideration in the court of
appeals, the time to petition the Supreme Court, the two extensions, and what
the Court may do with a grant it should not have made. Written from the text of
the rules in `data/derived/text/TRAP.jsonl`.

* A motion for rehearing is due 15 days after judgment (49.1); a motion for en
  banc reconsideration within the same time (49.5); a court of appeals may
  extend either on a motion filed no later than 15 days after that (49.9).
* The petition is due 45 days after the judgment if no such motion is timely,
  else 45 days after the last ruling on all timely ones (53.7(a)). A petition
  filed while a timely motion is pending is not late (53.7(b)).
* A period ending on a Saturday, Sunday or legal holiday runs to the next day
  that is none of these (4.1(a)). Legal holidays are an input.

**Not modelled.** 4.1(b) (clerk's office closed), 4.5 (no notice of the
judgment), 49.4 and 49.6 (further motions), 49.7 (accelerated appeals may
shorten or deny rehearing), 53.7(c) (other parties' petitions), an order of the
Supreme Court setting an earlier deadline, 10.5(b) (contents of the motion to
extend). A reading aid, not legal advice.
-/

namespace TxLaw.CourtRules.PetitionForReview

open TxLaw.Authority TxLaw.Rules

def rule4_1 : Node :=
  { key := "TRAP-4.1", kind := .courtRule
    cite := "Tex. R. App. P. 4.1(a)"
    supplies := "A period that would end on a Saturday, Sunday or legal holiday runs to the end of the next day that is none of these."
    source := "data/derived/text/TRAP.jsonl"
    words := "The last day of the period is included, but if that day is a Saturday, Sunday, or legal holiday, the period extends to the end of the next day that is not a Saturday, Sunday, or legal holiday." }

def rule49_1 : Node :=
  { key := "TRAP-49.1", kind := .courtRule
    cite := "Tex. R. App. P. 49.1"
    supplies := "A motion for rehearing may be filed within 15 days after the court of appeals' judgment."
    source := "data/derived/text/TRAP.jsonl"
    words := "A motion for rehearing may be filed within 15 days after the court of appeals’ judgment or order is rendered."
    restsOn := ["TRAP-4.1"] }

def rule49_5 : Node :=
  { key := "TRAP-49.5", kind := .courtRule
    cite := "Tex. R. App. P. 49.5"
    supplies := "A motion for en banc reconsideration must be filed within the time for a motion for rehearing."
    source := "data/derived/text/TRAP.jsonl"
    words := "The motion must be filed within the time prescribed by Rule 49.1 for filing a motion for rehearing."
    restsOn := ["TRAP-49.1"] }

def rule49_9 : Node :=
  { key := "TRAP-49.9", kind := .courtRule
    cite := "Tex. R. App. P. 49.9"
    supplies := "A court of appeals may extend the rehearing time on a motion filed no later than 15 days after its last day."
    source := "data/derived/text/TRAP.jsonl"
    words := "A court of appeals may extend the time for filing a motion for rehearing or en banc reconsideration if a party files a motion complying with Rule 10.5(b) no later than 15 days after the last date for filing the motion."
    restsOn := ["TRAP-49.1", "TRAP-49.5"] }

def rule53_7 : Node :=
  { key := "TRAP-53.7", kind := .courtRule
    cite := "Tex. R. App. P. 53.7(a), (b), (f)"
    supplies := "A petition for review is due 45 days after the judgment, or after the last ruling on all timely motions for rehearing or en banc reconsideration; an extension must be sought within 15 days after that day."
    source := "data/derived/text/TRAP.jsonl"
    words := "(1) the date the court of appeals rendered judgment, if no motion for rehearing or en banc reconsideration is timely filed; or (2) the date of the court of appeals’ last ruling on all timely filed motions for rehearing or en banc reconsideration."
    restsOn := ["TRAP-4.1", "TRAP-49.1", "TRAP-49.5"] }

def rule56_1d : Node :=
  { key := "TRAP-56.1", kind := .courtRule
    cite := "Tex. R. App. P. 56.1(d)"
    supplies := "The Court may set aside a grant of review it should not have made and dismiss the petition."
    source := "data/derived/text/TRAP.jsonl"
    words := "If the Court has granted review but later decides that review should not have been granted, the Court may, without opinion, set aside the order granting review and dismiss the petition" }

/-! ## Time -/

def addDays (d : Day) (n : Nat) : Day := ⟨d.n + n⟩

/-- Saturday or Sunday. -/
def isWeekend (d : Day) : Bool := d.weekday == 5 || d.weekday == 6

/-- 4.1(a): a day on which a period cannot end. `holidays` lists the legal
holidays. -/
def isClosed (holidays : List Day) (d : Day) : Bool := isWeekend d || holidays.contains d

/-- The first day from `d` that is not a Saturday, Sunday or legal holiday,
looking at most `fuel` days ahead. -/
def roll (holidays : List Day) : Nat → Day → Day
  | 0, d => d
  | fuel + 1, d => if isClosed holidays d then roll holidays fuel (addDays d 1) else d

/-- The last day of a period of `period` days after `event`, under 4.1(a). The
day of the event is not counted. -/
def lastDay (holidays : List Day) (event : Day) (period : Nat) : Day :=
  roll holidays 14 (addDays event period)

/-! ## The motions in the court of appeals -/

/-- A motion to extend the time for rehearing (49.9) that the court of appeals
granted. -/
structure Extension where
  /-- The day the motion to extend was filed. -/
  sought : Day
  /-- The new last day the court set. -/
  through : Day
  deriving DecidableEq, Repr

/-- A motion in the court of appeals that asks it to reconsider its judgment:
a motion for rehearing or for en banc reconsideration, or one the court may
treat as either by looking to its substance. -/
structure Motion where
  filed : Day
  /-- It is a motion for en banc reconsideration. -/
  enBanc : Bool := false
  /-- The day the court of appeals ruled on it; `none` while it is pending. -/
  ruled : Option Day := none
  /-- A granted extension under 49.9. -/
  extension : Option Extension := none
  deriving DecidableEq, Repr

/-- What has happened in the court of appeals. -/
structure Appeal where
  /-- The day the court of appeals rendered judgment. -/
  judgment : Day
  motions : List Motion := []
  /-- Legal holidays that matter to these periods. -/
  holidays : List Day := []
  deriving DecidableEq, Repr

/-- 49.1: the last day to file a motion for rehearing, and (49.5) a motion for
en banc reconsideration. -/
def rehearingDeadline (a : Appeal) : Day := lastDay a.holidays a.judgment 15

/-- 49.9: the last day to ask the court of appeals to extend that time. -/
def rehearingExtensionLastDay (a : Appeal) : Day :=
  lastDay a.holidays (rehearingDeadline a) 15

/-- Is the motion timely under 49.1, 49.5 and 49.9 as they stand? Whether the
court still has plenary power does not enter. -/
def motionTimely (a : Appeal) (m : Motion) : Bool :=
  decide (m.filed ≤ rehearingDeadline a) ||
  match m.extension with
  | some e => decide (e.sought ≤ rehearingExtensionLastDay a) && decide (m.filed ≤ e.through)
  | none => false

/-- Days by which a motion missed the 49.1 day (0 if it did not). -/
def daysLate (deadline filed : Day) : Nat := filed.n - deadline.n

/-! ## The petition -/

/-- The later of two days. -/
def later (a b : Day) : Day := if a ≤ b then b else a

/-- 53.7(a): the day the 45 days run from, with `timely` deciding which motions
count. `none` while a timely motion is still pending. -/
def startDayWith (timely : Motion → Bool) (a : Appeal) : Option Day :=
  let ms := a.motions.filter timely
  if ms.all (·.ruled.isSome) then
    some (ms.foldl (fun d m => later d (m.ruled.getD d)) a.judgment)
  else none

/-- 53.7(a): the last day to petition, with `timely` deciding which motions
count. -/
def petitionLastDayWith (timely : Motion → Bool) (a : Appeal) : Option Day :=
  (startDayWith timely a).map fun d => lastDay a.holidays d 45

/-- 53.7(a): the last day to petition under the rules as they stand. -/
def petitionLastDay (a : Appeal) : Option Day := petitionLastDayWith (motionTimely a) a

/-- Is a petition filed on `filed` on time? While a timely motion is pending it
is not late (53.7(b) treats it as filed after the ruling). -/
def petitionTimely (a : Appeal) (filed : Day) : Bool :=
  match petitionLastDay a with
  | some d => decide (filed ≤ d)
  | none => true

/-- 53.7(f): may the Supreme Court extend the time on a motion filed on
`sought`? Only if that is no later than 15 days after the petition's last day. -/
def petitionExtensionAvailable (a : Appeal) (sought : Day) : Bool :=
  match petitionLastDay a with
  | some d => decide (sought ≤ lastDay a.holidays d 15)
  | none => true

/-! ## A grant of review that should not have been made -/

/-- What the Court does with a granted petition. -/
inductive AfterGrant where
  /-- Timely, or extended: the petition may be decided. -/
  | mayReachMerits
  /-- 56.1(d): the Court may set aside the grant and dismiss the petition (or
  deny or refuse it). -/
  | maySetAsideGrant
  deriving DecidableEq, Repr

/-- A granted petition: late, with no extension sought in time, cannot be
decided. `extensionSought` is the day a 53.7(f) motion was filed, if one was
(and it is taken to have been granted if it was in time). -/
def afterGrant (a : Appeal) (filed : Day) (extensionSought : Option Day := none) : AfterGrant :=
  if petitionTimely a filed then .mayReachMerits
  else match extensionSought with
    | some s => if petitionExtensionAvailable a s then .mayReachMerits else .maySetAsideGrant
    | none => .maySetAsideGrant

/-! ## Statements -/

/-- Saturday rolls to Monday and Sunday rolls to Monday. -/
example : lastDay [] (date 2025 8 14) 45 = date 2025 9 29 := by decide
example : (date 2025 9 28).weekday = 6 := by decide
example : lastDay [] (date 2026 1 1) 2 = date 2026 1 5 := by decide

/-- **An untimely motion does not move the petition deadline**, whenever it is
filed and whether or not the court of appeals has ruled on it. -/
theorem untimely_motion_irrelevant (a : Appeal) (m : Motion) (h : motionTimely a m = false) :
    petitionLastDay { a with motions := a.motions ++ [m] } = petitionLastDay a := by
  have hsame : motionTimely { a with motions := a.motions ++ [m] } = motionTimely a := rfl
  simp [petitionLastDay, petitionLastDayWith, startDayWith, hsame, List.filter_append, h]

/-- With no motion at all, the petition is due 45 days after judgment. -/
theorem no_motion_from_judgment (a : Appeal) (h : a.motions = []) :
    petitionLastDay a = some (lastDay a.holidays a.judgment 45) := by
  simp [petitionLastDay, petitionLastDayWith, startDayWith, h]

/-- A timely motion that is still pending: no petition can yet be late. -/
theorem pending_timely_motion (a : Appeal) (m : Motion) (hm : motionTimely a m = true)
    (hmem : m ∈ a.motions) (hp : m.ruled = none) (filed : Day) :
    petitionTimely a filed = true := by
  have : (a.motions.filter (motionTimely a)).all (·.ruled.isSome) = false := by
    rw [List.all_eq_false]
    exact ⟨m, List.mem_filter.mpr ⟨hmem, hm⟩, by simp [hp]⟩
  simp [petitionTimely, petitionLastDay, petitionLastDayWith, startDayWith, this]

end TxLaw.CourtRules.PetitionForReview
