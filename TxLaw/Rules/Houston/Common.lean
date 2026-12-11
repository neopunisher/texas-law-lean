import TxLaw.Rules.Core
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances: shared vocabulary for the rules blocks

What many Houston sections rely on, defined once:

1. **Money**: amounts in cents (`Core`'s `Cents`); `dollars 500` is `500_00`.
2. **Clock time**: minutes or seconds after midnight, and windows that may wrap
   past midnight. § 1-2 "Official time standard": named hours are whatever time
   is in current use in the city, so a clock reading is local time.
3. **Days** (§ 1-2 "Computation of time"; "Year, month"): periods counted
   from an event, the Sunday-and-holiday extension, business days, calendar
   months and years.
4. **Penalties**: the § 1-6(a) general fine and its per-day count, the
   § 1-6(b) knowledge rule, § 1-7 aiding and abetting, and the ceilings Local
   Government Code § 54.001(b) puts on every city fine.
5. **Rules of construction** (§ 1-2): the stricter provision controls; "or"
   and "and"; "shall", "must", "may"; and the § 1-2 words "person", "owner",
   "street" and "county".
6. **Generic helpers** several files repeated: weekdays, anniversaries, fine
   ranges, counts in a rolling window, a descending sort, the acre, and
   `cents_omega` (`omega` does not see through `Cents`).
7. **The § 1-2 terms**, linked to their entries in `TxLaw.Houston.Defs`.

A Houston rules file imports this module and opens it, rather than restating
any of these. `tools/check_rules.py` rejects a Houston file that defines a
name declared here. `TxLaw.Houston.DefsCheck` checks that each term in
`section1_2Terms` has an entry of its own in § 1-2.

The readings that § 1-2 and § 1-6 leave open (whether the Sunday extension
applies to periods after an event; how the § 1-6(a) proviso compares a city
penalty with the state's) are argued and proved in
`Ch01GeneralProvisions.lean`. This file gives both readings where it matters
and does not choose.
-/

namespace TxLaw.Rules.Houston.Common

open TxLaw.Rules

def cites : List (Code × String) := [(.LG, "54.001")]

#guard citesExist cites

def houstonCites : List String := ["1-2", "1-6", "1-7"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Money -/

/-- `d` whole dollars, in cents. -/
def dollars (d : Nat) : Cents := d * 100

example : dollars 500 = 500_00 := rfl

/-! ## 2. Clock time -/

/-- `h:m`, as minutes after midnight. -/
def hm (h m : Nat) : Nat := h * 60 + m

/-- `h:m:s`, as seconds after midnight. -/
def hms (h m s : Nat) : Nat := h * 3600 + m * 60 + s

def minutesPerDay : Nat := 1440
def secondsPerDay : Nat := 86400

/-- `t` lies in the window from `start` to `stop`, both ends included. A window
whose stop is earlier than its start runs past midnight, as "10:00 p.m. to
7:00 a.m." does. Any unit, as long as all three agree. -/
def inWindow (start stop t : Nat) : Bool :=
  if start ≤ stop then start ≤ t && t ≤ stop else start ≤ t || t ≤ stop

example : inWindow (hm 22 0) (hm 7 0) (hm 3 0) = true := by decide
example : inWindow (hm 22 0) (hm 7 0) (hm 12 0) = false := by decide
example : inWindow (hm 8 0) (hm 22 0) (hm 22 0) = true := by decide

/-- Whole minutes cover a day with two windows that meet minute to minute
(10:00 p.m. ends one, 10:01 p.m. starts the next), but the seconds between are
in neither. This is the pattern behind the noise and taxi-fare gaps: stated in
seconds, 10:00:30 p.m. is in neither window. -/
theorem minute_windows_leave_seconds :
    inWindow (hms 8 0 0) (hms 22 0 0) (hms 22 0 30) = false ∧
    inWindow (hms 22 1 0) (hms 7 59 0) (hms 22 0 30) = false := by decide

/-! ## 3. Days -/

/-- The day `k` days after `d`. -/
def _root_.TxLaw.Rules.Day.plus (d : Day) (k : Nat) : Day := ⟨d.n + k⟩

/-- Days from `a` to `b`; `0` if `b` is not after `a`. -/
def daysBetween (a b : Day) : Nat := b.n - a.n

def isSunday (d : Day) : Bool := d.weekday == 6
def isWeekend (d : Day) : Bool := 5 ≤ d.weekday

/-- `holiday d`: a legal holiday on which city offices are closed. The Code
does not list them; a case supplies them. -/
abbrev Holidays := Day → Bool

def noHolidays : Holidays := fun _ => false

/-- A business day: Monday to Friday, and not a holiday. -/
def isBusinessDay (holiday : Holidays) (d : Day) : Bool := !isWeekend d && !holiday d

/-- Business days after `a`, up to and including `b`. -/
def businessDaysBetween (holiday : Holidays) (a b : Day) : Nat :=
  ((List.range (daysBetween a b)).filter fun i => isBusinessDay holiday (a.plus (i + 1))).length

/-- The day on which `k` business days after `a` have passed. -/
def plusBusinessDays (holiday : Holidays) (a : Day) (k : Nat) : Day :=
  go a k (7 * k + 31)
where
  go (d : Day) : Nat → Nat → Day
    | 0, _ => d
    | _, 0 => d
    | k + 1, fuel + 1 =>
      if isBusinessDay holiday (d.plus 1) then go (d.plus 1) k fuel else go (d.plus 1) (k + 1) fuel

/-- § 1-2 "Computation of time": if the last day is "a Sunday or a legal
holiday on which city offices are closed, ... the period runs until the end of
the next day which is neither a Sunday nor a legal holiday". Saturday is not
skipped. `fuel` bounds the search. -/
def rollPastSunday (holiday : Holidays) (d : Day) : Nat → Day
  | 0 => d
  | k + 1 => if isSunday d || holiday d then rollPastSunday holiday (d.plus 1) k else d

theorem rollPastSunday_ge (h : Holidays) (d : Day) (k : Nat) : d.n ≤ (rollPastSunday h d k).n := by
  induction k generalizing d with
  | zero => simp [rollPastSunday]
  | succ k ih =>
    simp only [rollPastSunday]
    split
    · exact Nat.le_trans (Nat.le_succ d.n) (ih (d.plus 1))
    · exact Nat.le_refl _

/-- § 1-2: "the day on which such notice is given or such act is done shall not
be counted ..., but the day on which such proceedings are to be had shall be
counted". The last day of an `n`-day period starting from `start`, with the
Sunday-and-holiday extension. -/
def periodEnd (holiday : Holidays) (start : Day) (n : Nat) : Day :=
  rollPastSunday holiday (start.plus n) 31

/-- The same last day without the extension. -/
def periodEndStrict (start : Day) (n : Nat) : Day := start.plus n

/-- An act on `act` is within `n` days of `start`, with the § 1-2 extension.
§ 1-2 speaks of time "before any proceedings"; whether it reaches "within `n`
days after" an event is the open question `computationAfterEvent` in
`Ch01GeneralProvisions`. Use `withinDaysStrict` for the other reading. -/
def withinDays (holiday : Holidays) (start act : Day) (n : Nat) : Bool :=
  act.n ≤ (periodEnd holiday start n).n

def withinDaysStrict (start act : Day) (n : Nat) : Bool := act.n ≤ start.n + n

/-- § 1-2 for periods before a proceeding: notice given on `notice` is `n` days
before a proceeding on `proceeding`. -/
def daysBefore (n : Nat) (notice proceeding : Day) : Bool := notice.n + n ≤ proceeding.n

/-- The extension can only help. -/
theorem strict_implies_extended (h : Holidays) (s a : Day) (n : Nat)
    (hs : withinDaysStrict s a n = true) : withinDays h s a n = true := by
  simp only [withinDaysStrict, withinDays, periodEnd, Day.plus] at *
  exact decide_eq_true (Nat.le_trans (of_decide_eq_true hs) (rollPastSunday_ge h _ 31))

/-- Thirty days from Friday 6 November 2026 is Sunday 6 December: strictly the
period ends then; with the extension, on Monday. -/
example : (date 2026 11 6).weekday = 4 ∧ periodEndStrict (date 2026 11 6) 30 = date 2026 12 6 ∧
    periodEnd noHolidays (date 2026 11 6) 30 = date 2026 12 7 := by decide

/-- A Monday holiday after the Sunday carries it to Tuesday. -/
example : periodEnd (fun d => d == date 2026 12 7) (date 2026 11 6) 30 = date 2026 12 8 := by decide

/-- Friday 11 December 2026 plus 3 business days is Wednesday the 16th. -/
example : plusBusinessDays noHolidays (date 2026 12 11) 3 = date 2026 12 16 := by decide
example : businessDaysBetween noHolidays (date 2026 12 11) (date 2026 12 16) = 3 := by decide

def isLeapYear (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if isLeapYear y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30 else 31

/-- § 1-2 "Year, month": "the word 'year' shall be construed to mean a calendar
year, and the word 'month' ... a calendar month". The same date `k` calendar
months later, or the month's last day when it is shorter. -/
def plusMonths (d : Day) (k : Nat) : Day :=
  let (y, m, dd) := d.ymd
  let t := y * 12 + (m - 1) + k
  let y' := t / 12
  let m' := t % 12 + 1
  date y' m' (min dd (daysInMonth y' m'))

def plusYears (d : Day) (k : Nat) : Day := plusMonths d (12 * k)

example : plusMonths (date 2026 1 31) 1 = date 2026 2 28 := by decide
example : plusYears (date 2024 2 29) 1 = date 2025 2 28 := by decide
example : plusMonths (date 2026 12 11) 1 = date 2027 1 11 := by decide

/-! ## 4. Penalties -/

/-- § 1-6(a): where no specific penalty is provided, "a fine of not exceeding
$500.00". -/
def generalFineCap : Cents := dollars 500

/-- § 1-6(a): "Each day any violation ... shall continue shall constitute a
separate offense." The most `cap` can reach over `days` days. -/
def perDay (cap : Cents) (days : Nat) : Cents := cap * days

/-- The § 1-6(a) general fine over `days` days of a continuing violation. -/
def generalMaxFine (days : Nat) : Cents := perDay generalFineCap days

example : generalMaxFine 10 = dollars 5_000 := rfl

theorem perDay_mono (c : Cents) {a b : Nat} (h : a ≤ b) : perDay c a ≤ perDay c b :=
  Nat.mul_le_mul_left c h

/-- What a rule governs, for Local Government Code § 54.001(b). -/
inductive PenaltySubject where
  | ordinary
  | fireSafety
  | zoning
  | publicHealthSanitation
  | dumpingRefuse
  deriving DecidableEq, Repr

/-- Local Government Code § 54.001(b): a city fine "may not exceed $500",
except $2,000 for "fire safety, zoning, or public health and sanitation, other
than the dumping of refuse", and $4,000 for "the dumping of refuse". § 54.001(c):
whatever a charter says. -/
def stateCap : PenaltySubject → Cents
  | .ordinary => dollars 500
  | .fireSafety | .zoning | .publicHealthSanitation => dollars 2_000
  | .dumpingRefuse => dollars 4_000

/-- A per-offense fine `f` is lawful for a rule governing `s`. -/
def withinStateCap (s : PenaltySubject) (f : Cents) : Bool := f ≤ stateCap s

/-- The general fine is within every ceiling. -/
theorem general_fine_within_state_cap (s : PenaltySubject) : withinStateCap s generalFineCap = true := by
  cases s <;> decide

/-- Above $500 a fine needs one of the three exceptions. -/
theorem over_500_needs_exception (s : PenaltySubject) (f : Cents) (h : dollars 500 < f)
    (hw : withinStateCap s f = true) : s ≠ .ordinary := by
  rintro rfl
  have h1 : 500 * 100 < (f : Nat) := h
  have h2 : (f : Nat) ≤ 500 * 100 := of_decide_eq_true hw
  exact absurd h2 (Nat.not_le.mpr h1)

/-- § 1-6(b): where "the offense is punishable by a fine exceeding $500.00, yet
no culpable mental state is prescribed", a person commits it only if "he acted
with knowledge". -/
def knowledgeRequired (maxFine : Cents) (statesMentalState : Bool) : Bool :=
  decide (dollars 500 < maxFine) && !statesMentalState

theorem knowledge_never_for_general_fine (f : Cents) (h : f ≤ generalFineCap) (m : Bool) :
    knowledgeRequired f m = false := by
  have h1 : (f : Nat) ≤ 500 * 100 := h
  have : ¬ (dollars 500 < f) := fun h2 => by
    have h3 : 500 * 100 < (f : Nat) := h2
    exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h3 h1)
  simp [knowledgeRequired, this]

example : knowledgeRequired (dollars 2_000) false = true := rfl

/-- § 1-7: "The prohibition of any act ... shall include the causing, securing,
aiding, or abetting of another person to do such act." -/
def violatesWithAiding (didAct causedSecuredAidedOrAbetted : Bool) : Bool := didAct || causedSecuredAidedOrAbetted

theorem aider_violates : violatesWithAiding false true = true := rfl

/-- § 1-6(c): suspending, revoking, cancelling or denying a license does not bar
a penalty, nor a penalty the license action. -/
def licenseActionAndPenaltyBothAvailable : Bool := true

/-! ## 5. Rules of construction (§ 1-2) -/

/-- § 1-2 "Generally": "the provision imposing the greater restriction or
regulation shall be deemed to be controlling". For two upper limits, the lower. -/
def controllingCeiling (a b : Nat) : Nat := min a b

/-- For two lower limits (a minimum distance, a minimum age), the higher. -/
def controllingFloor (a b : Nat) : Nat := max a b

theorem controlling_is_stricter (a b : Nat) :
    controllingCeiling a b ≤ a ∧ controllingCeiling a b ≤ b ∧
    a ≤ controllingFloor a b ∧ b ≤ controllingFloor a b := by
  simp only [controllingCeiling, controllingFloor]; omega

/-- § 1-2 "Or, and": "'Or' may be read 'and' and 'and' may be read 'or' if the
sense requires it." `swap`: the sense requires it. -/
def readOr (swap : Bool) (a b : Bool) : Bool := if swap then a && b else a || b
def readAnd (swap : Bool) (a b : Bool) : Bool := if swap then a || b else a && b

/-- § 1-2 "May", "Must", "Shall": "may" is permissive; "must" and "shall" are
mandatory. -/
inductive Modal where
  | may
  | must
  | shall
  deriving DecidableEq, Repr

def Modal.mandatory : Modal → Bool
  | .may => false
  | .must | .shall => true

/-- § 1-2 "Person": the word "shall extend and be applied to associations,
clubs, societies, firms, partnerships, and bodies politic and corporate as well
as to individuals or groups of individuals". -/
inductive PersonKind where
  | individual
  | groupOfIndividuals
  | association
  | club
  | society
  | firm
  | partnership
  | bodyPolitic
  | corporation
  deriving DecidableEq, Repr

/-- Every one of them is a "person"; a section that means only natural persons
says so ("natural person"). -/
def PersonKind.isPerson (_ : PersonKind) : Bool := true

def PersonKind.isNatural : PersonKind → Bool
  | .individual => true
  | _ => false

/-- § 1-2 "Owner": applied to a building or land, "any part owner, joint owner,
tenant in common, tenant in partnership, joint tenant, or tenant by the
entirety, of the whole or of a part". -/
inductive OwnerInterest where
  | sole
  | partOwner
  | jointOwner
  | tenantInCommon
  | tenantInPartnership
  | jointTenant
  | tenantByEntirety
  | lessee
  deriving DecidableEq, Repr

/-- A lessee holds no ownership interest the list names; every other interest
counts, of the whole or of a part. -/
def OwnerInterest.isOwner : OwnerInterest → Bool
  | .lessee => false
  | _ => true

/-- § 1-2 "Street": "streets, avenues, boulevards, drives, roads, alleys, lanes,
viaducts and all other public highways in the city". -/
inductive Way where
  | street
  | avenue
  | boulevard
  | drive
  | road
  | alley
  | lane
  | viaduct
  | otherPublicHighway
  | privateDrive
  deriving DecidableEq, Repr

def Way.isStreet : Way → Bool
  | .privateDrive => false
  | _ => true

/-- An alley is a street for the Code unless a section says otherwise. -/
theorem alley_is_street : Way.isStreet .alley = true := rfl

/-- § 1-2 "County": "Harris, Fort Bend, and Montgomery Counties, either
singularly or collectively, whichever is applicable". -/
inductive County where
  | harris
  | fortBend
  | montgomery
  deriving DecidableEq, Repr

/-! ## 6. Generic helpers

Shapes several files repeated word for word. -/

/-- `omega` does not see through `Cents`: unfold it first. -/
macro "cents_omega" : tactic => `(tactic| (simp only [Cents] at *; omega))

example (a b : Cents) (h : a ≤ b) : a ≤ b + 1 := by cents_omega

/-- A day of the week, for rules stated by weekday without a calendar date. -/
inductive Weekday where
  | sunday | monday | tuesday | wednesday | thursday | friday | saturday
  deriving DecidableEq, Repr

def Weekday.prev : Weekday → Weekday
  | .sunday => .saturday | .monday => .sunday | .tuesday => .monday
  | .wednesday => .tuesday | .thursday => .wednesday | .friday => .thursday
  | .saturday => .friday

def Weekday.next : Weekday → Weekday
  | .sunday => .monday | .monday => .tuesday | .tuesday => .wednesday
  | .wednesday => .thursday | .thursday => .friday | .friday => .saturday
  | .saturday => .sunday

theorem Weekday.prev_next (w : Weekday) : w.next.prev = w := by cases w <;> rfl

/-- The weekday of a calendar day (`Day.weekday`: Monday `0` to Sunday `6`). -/
def _root_.TxLaw.Rules.Day.toWeekday (d : Day) : Weekday :=
  match d.weekday with
  | 0 => .monday | 1 => .tuesday | 2 => .wednesday | 3 => .thursday
  | 4 => .friday | 5 => .saturday | _ => .sunday

example : (date 2026 12 11).toWeekday = .friday := by decide

/-- The same calendar date `k` years later: "one year from the date of issuance"
read as the anniversary. From 29 February this gives 1 March (`date` counts on
from the 28th), where `plusYears` gives 28 February. Which § 1-2 "calendar year"
means is not settled; the two differ only for a start on 29 February. -/
def anniversary (d : Day) (k : Nat) : Day :=
  let (y, m, dd) := d.ymd
  date (y + k) m dd

example : anniversary (date 2024 2 29) 1 = date 2025 3 1 ∧ plusYears (date 2024 2 29) 1 = date 2025 2 28 := by
  decide
example : anniversary (date 2026 12 11) 1 = plusYears (date 2026 12 11) 1 := by decide

/-- The first day of the month after `d`'s. -/
def firstOfNextMonth (d : Day) : Day :=
  let (y, m, _) := d.ymd
  if m = 12 then date (y + 1) 1 1 else date y (m + 1) 1

example : firstOfNextMonth (date 2026 12 11) = date 2027 1 1 := by decide

/-- `x` lies between `lo` and `hi`, both included. -/
def inRange (lo hi x : Nat) : Bool := lo ≤ x && x ≤ hi

/-- A fine "of not less than `lo` nor more than `hi`". -/
structure FineRange where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

def FineRange.contains (r : FineRange) (f : Cents) : Bool := inRange r.lo r.hi f

/-- `n` separate offenses (days, violations): each end multiplied. -/
def FineRange.times (r : FineRange) (n : Nat) : FineRange := ⟨perDay r.lo n, perDay r.hi n⟩

/-- Some window of `w` days, starting on one of the `days`, holds at least `k`
of them: "more than five times in any 365-day period" is `windowHas 6 365`.
Days are plain day numbers. -/
def windowHas (k w : Nat) (days : List Nat) : Bool :=
  days.any fun s => k ≤ (days.filter fun d => s ≤ d && d < s + w).length

example : windowHas 3 365 [1, 100, 364] = true ∧ windowHas 3 365 [1, 100, 366] = false := by decide

def insertDesc (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if y ≤ x then x :: y :: ys else y :: insertDesc x ys

/-- Sort from highest to lowest. -/
def sortDesc : List Nat → List Nat
  | [] => []
  | x :: xs => insertDesc x (sortDesc xs)

example : sortDesc [3, 9, 1, 9] = [9, 9, 3, 1] := by decide

/-- Square feet in an acre. -/
def squareFeetPerAcre : Nat := 43_560

/-! ## 7. The § 1-2 terms

The terms § 1-2 defines, spelled as in the section. "Abatement warrant" and
"Inspection warrant" ("is a warrant ...") are left out: the extractor does not
read that form. `TxLaw.Houston.DefsCheck`
checks that each one has its own entry in § 1-2 in `TxLaw.Houston.Defs`. -/

def section1_2Terms : List String :=
  ["Building Code", "Building official", "City", "City council",
   "City engineer", "City fee schedule", "City officers or departments", "Computation of time",
   "Construction Code", "County", "Director of public health", "Electrical Code", "Electronic",
   "Electronic signature", "Energy Conservation Code", "Existing Building Code", "Fire Code",
   "Gender", "Health officer", "Housing officer", "Judge or municipal judge",
   "Major collector street", "Major thoroughfare", "Major thoroughfare and freeway plan or MTFP", "May", "Mechanical Code", "Must",
   "Neighborhood protection official", "Nontechnical and technical words", "Notarization",
   "Number", "Oath", "Official time standard", "Or, and", "Owner", "Parking official", "Person",
   "Personal property", "Planning official", "Plumbing Code", "Residential Code", "Shall",
   "Signature", "State", "Street", "Swimming Pool and Spa Code", "Tense", "Traffic engineer",
   "Transit-oriented development plan or TODP", "Transit-oriented development street or TOD street",
   "Utility official", "Walkable places plan or WPP", "Walkable places street or WP street",
   "Writing", "Year, month"]

end TxLaw.Rules.Houston.Common
