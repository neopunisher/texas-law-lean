import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 30: noise and sound levels

Written from the printed code (Supplement No. 92; Chapter 30 as amended by
Ord. No. 2022-399 and Ord. No. 2025-742), in three passes:

1. **Types** – a moment (weekday and second of the day), the receiving
   property, a sound level, the source.
2. **The text, clause by clause** – the § 30-1 definitions of daytime and
   nighttime, the § 30-5 limits, the § 30-8(a) permit requirement, the
   § 30-8(b) commercial-establishment rule, the § 30-9(a)(4) commercial permit
   windows and its 2 a.m. to 8 a.m. ban, the § 30-16 defenses that turn
   on time and level, and the § 30-17 count of offenses.
3. **Statements and proofs.**

Time is counted in seconds, because the definitions are written to the minute
and what they leave out is smaller than a minute.

What the text leaves open, each stated as a theorem:

* **Day and night do not meet.** "Daytime hours" end at 10 p.m. and
  "nighttime hours" begin at 10:01 p.m.; nighttime ends at 7:59 a.m. and
  daytime begins at 8 a.m. On whole minutes this covers the clock
  (`whole_minutes_are_day_or_night`), but 118 seconds a day are neither
  (`neither_day_nor_night`), and in them § 30-5 sets no limit for residential
  property (`residential_limit_lapses`). § 30-2's general prohibition of "loud,
  unnecessary, or unusual" sound still applies then; only the decibel limit lapses.
* **The commercial permit's late window borrows that gap.** § 30-9(a)(4)b.
  allows sound "not to exceed the permissible decibel levels stated in section
  30-5" from 10 p.m.; for a residential receiver there is no such level from
  10:00:01 to 10:00:59 p.m. (`late_window_has_no_limit_at_first`).
* **At 10 p.m. a permit gives two limits.** §§ 30-9(a)(4)a. and b. both reach
  10 p.m., at 75 dB(A) and at the § 30-5 level, 65 (`ten_pm_two_limits`).
* **"After 10 p.m." has no end.** § 30-8(b) requires a commercial
  establishment near homes to hold a permit "after 10 p.m. Sunday through
  Thursday, and after 11 p.m. Friday and Saturday", and does not say until
  when. The ban from 2 a.m. to 8 a.m. in § 30-9(a)(4)b. binds every
  "commercial establishment required to obtain a commercial establishment
  permit", with or without one (`ban_binds_without_a_permit`), so for one that
  has to hold the permit for its evenings the end does not matter then; whether
  one that plays only in the small hours is "required to obtain" it still does.
  Between midnight and 2 a.m. it matters too: read as the rest of the calendar day,
  § 30-8(b) asks for no permit then; read as running to the next morning, it
  does (`overnight_reading_closes_it`).
* **"Each hour or portion thereof"** in § 30-17 can count clock hours or
  elapsed hours; twenty minutes across the hour is one offense or two
  (`hour_or_portion_can_differ`), at up to $2,000 each.

Choices, each marked "**A choice:**" where made: "between A and B" includes
both ends; "after" excludes its own instant.

Not modelled: whether a sound is "loud, unnecessary, or unusual" (§ 30-2(a)) or
"plainly audible" (§ 30-7); vibration as prima facie evidence (§ 30-5(b));
measurement (§ 30-6); permit applications, denial, suspension and revocation
(§§ 30-8(c)–(e), 30-10 to 30-15); the defenses that turn on what the sound is
rather than when and how loud (§ 30-16(1)–(4), (6), (8)); § 30-2(c) and
Health and Safety Code § 437.029. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Noise

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state section § 30-2(c) defers to. -/
def cites : List (Code × String) := [(.HS, "437.029")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String := ["30-1", "30-2", "30-5", "30-8", "30-9", "30-16", "30-17"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-! Seconds since midnight are Common's `hms` (`hms 22 0 30` is 10:00:30
p.m.); seconds in a day, Common's `secondsPerDay`. -/

/-- Friday and Saturday, the two later nights of §§ 30-8(b) and 30-9(a)(3)–(4). -/
def Weekday.late : Weekday → Bool
  | .friday | .saturday => true
  | _ => false

/-- A moment: a weekday and a second of that day (below `secondsPerDay`). -/
structure Moment where
  day : Weekday
  sec : Nat
  deriving DecidableEq, Repr

/-- § 30-5(a): the limit depends on the property *receiving* the sound. -/
inductive Receiver where
  | residential | nonresidential
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-- § 30-1 "Daytime hours means the hours between 8 a.m. on one day and
10 p.m. the same day." **A choice:** "between" includes both ends. -/
def Daytime (s : Nat) : Prop := inWindow (hms 8 0 0) (hms 22 0 0) s = true

/-- § 30-1 "Nighttime hours means the hours between 10:01 p.m. on one day and
7:59 a.m. the following day." Same choice. -/
def Nighttime (s : Nat) : Prop := inWindow (hms 22 1 0) (hms 7 59 0) s = true

instance (s : Nat) : Decidable (Daytime s) := inferInstanceAs (Decidable (_ = true))
instance (s : Nat) : Decidable (Nighttime s) := inferInstanceAs (Decidable (_ = true))

theorem daytime_iff (s : Nat) : Daytime s ↔ hms 8 0 0 ≤ s ∧ s ≤ hms 22 0 0 := by
  simp [Daytime, inWindow, hms]

/-- Nighttime wraps midnight. -/
theorem nighttime_iff (s : Nat) : Nighttime s ↔ hms 22 1 0 ≤ s ∨ s ≤ hms 7 59 0 := by
  simp only [Nighttime, inWindow, hms]
  simp only [Bool.or_eq_true, Nat.reduceMul, Nat.reduceAdd, Nat.reduceLeDiff, ite_false]
  exact ⟨fun h => h.imp of_decide_eq_true of_decide_eq_true, fun h => h.imp decide_eq_true decide_eq_true⟩

/-- § 30-5(a): the most dB(A) a sound may reach at the receiving property line.
`none`: the section states no level. -/
def limit (r : Receiver) (s : Nat) : Option Nat :=
  match r with
  | .nonresidential => some 68                -- (a)(2) "68 dB(A) at all times"
  | .residential =>
    if Daytime s then some 65                  -- (a)(1)a.
    else if Nighttime s then some 58           -- (a)(1)b.
    else none

/-- § 30-5(a) is broken when a stated limit is exceeded. -/
def exceeds (r : Receiver) (s level : Nat) : Bool :=
  match limit r s with
  | some l => l < level
  | none => false

/-- Where a sound comes from, for the § 30-16 defenses that turn on time and
level. (5) and (7) read their 85 dB(A) at a home, not at a shop or other
property that received the charged sound: `dbAtHome` is that reading. -/
inductive Source where
  /-- (5) erection, excavation, construction or demolition; "measured from the
  property line of the residential property where the sound is being received" -/
  | construction (dbAtHome : Nat)
  /-- (7) a saw, drill, lawnmower or the like, used to keep up the property it
  is on; measured at "the nearest residential property" -/
  | yardTool (dbAtHome : Nat)
  /-- (9) an air conditioning unit -/
  | airConditioner
  /-- (10) a religious observance or service; minutes of sound in the hour -/
  | religious (minutesThisHour : Nat)
  /-- (11) activities on public parks, playgrounds, or school grounds -/
  | parkOrSchool
  | other
  deriving DecidableEq, Repr

/-- § 30-16(5), (7), (9)–(11): the defense applies at this second and level. -/
def defense (src : Source) (r : Receiver) (s level : Nat) : Bool :=
  match src with
  | .construction h =>                                   -- (5)
    -- "the residential property where the sound is being received": a home
    -- that receives the charged sound is such a property, so its level counts
    inWindow (hms 7 0 0) (hms 20 0 0) s && h ≤ 85 &&
      (match r with | .residential => level ≤ 85 | .nonresidential => true)
  | .yardTool h =>                                       -- (7) "the nearest" home
    inWindow (hms 7 0 0) (hms 20 0 0) s && h ≤ 85
  | .airConditioner =>                                   -- (9)
    match r with
    | .residential => level ≤ 65
    | .nonresidential => level ≤ 75
  | .religious m => decide (Daytime s) && m ≤ 5          -- (10)
  | .parkOrSchool => decide (Daytime s)                  -- (11)
  | .other => false

/-- An offense under § 30-5(a), with the § 30-16 defenses above. -/
def offense (src : Source) (r : Receiver) (s level : Nat) : Bool :=
  exceeds r s level && !defense src r s level

/-! ### Using amplification equipment without a permit: § 30-8(a) -/

/-- § 30-8(a): a permit must come first to use sound amplification equipment
"outside of a building or enclosed structure", or so that sound produced inside
one exceeds "the levels specified in section 30-5". `outside`: the equipment is
used outdoors; `level` is what reaches the receiving property line. -/
def permitRequired (outside : Bool) (r : Receiver) (s level : Nat) : Bool :=
  outside || exceeds r s level

/-! ### Commercial establishments within 300 feet of a residence: §§ 30-8(b), 30-9(a)(4) -/

/-- § 30-8(b): the hour after which a permit is needed. -/
def lateStart (d : Weekday) : Nat := if Weekday.late d then hms 23 0 0 else hms 22 0 0

/-- § 30-8(b), read as the rest of the same calendar day: a permit is needed
"after 10 p.m." (11 p.m.) until midnight. **A choice:** "after" excludes 10 p.m. itself. -/
def needsPermitCalendar (t : Moment) : Bool := lateStart t.day < t.sec

/-- § 30-8(b), read as running into the next morning, to 8 a.m., when the
permit's daytime window opens again. -/
def needsPermitOvernight (t : Moment) : Bool :=
  lateStart t.day < t.sec || t.sec < hms 8 0 0

/-- What a commercial establishment permit allows at a moment. -/
inductive Allowed where
  /-- up to this many dB(A) -/
  | upTo (db : Nat)
  /-- up to the § 30-5 level, which may be none -/
  | section30_5 (db : Option Nat)
  /-- "shall not ... be heard or appreciated beyond the property lines" -/
  | notBeyondProperty
  deriving DecidableEq, Repr

/-- § 30-9(a)(4): every window that contains the moment, with what it allows.
a. 8 a.m. to 10 p.m. (11 p.m. Friday and Saturday) at 75 dB(A);
b. 10 p.m. (11 p.m.) to 2 a.m. "the following calendar day" at the § 30-5
   level, so the early hours belong to the evening before;
the 2 a.m. to 8 a.m. ban. -/
def permitWindows (r : Receiver) (t : Moment) : List Allowed :=
  let s := t.sec
  (if inWindow (hms 8 0 0) (lateStart t.day) s then [.upTo 75] else []) ++
  (if lateStart t.day ≤ s then [.section30_5 (limit r s)] else []) ++
  (if s ≤ hms 2 0 0 then [.section30_5 (limit r s)] else []) ++
  (if inWindow (hms 2 0 0) (hms 8 0 0) s then [.notBeyondProperty] else [])

/-- § 30-9(a)(4)b., second sentence: "A commercial establishment required to
obtain a commercial establishment permit shall not use, cause to be used, or
permit the use of any sound amplification equipment at any outdoor area or use
or cause sound ... to be heard or appreciated beyond the property lines ...
between the hours of 2 a.m. and 8 a.m. on any day." It binds the establishment
that has to have the permit (§ 30-8(b)), whether or not it got one. -/
def lateBan (requiredToObtain : Bool) (s : Nat) : Bool :=
  requiredToObtain && inWindow (hms 2 0 0) (hms 8 0 0) s

/-- § 30-9(a)(4): the stated length of each window, in hours. -/
def statedHours (d : Weekday) : Nat × Nat :=
  if Weekday.late d then (15, 3) else (14, 4)

/-! ### § 30-17: each hour or portion thereof -/

/-- Offenses in a violation from second `a` to second `b` (`a < b`), counting
the clock hours it touches. -/
def offensesClock (a b : Nat) : Nat := (b - 1) / 3600 - a / 3600 + 1

/-- The same, counting elapsed hours from its start. -/
def offensesElapsed (a b : Nat) : Nat := (b - a + 3599) / 3600

/-- § 30-17(a): "a fine not to exceed $2,000.00", for each offense. -/
def maxFine (offenses : Nat) : Cents := dollars 2_000 * offenses

/-! ## 3. Statements and proofs -/

/-- Day and night never overlap. -/
theorem day_night_disjoint (s : Nat) : ¬ (Daytime s ∧ Nighttime s) := by
  simp only [daytime_iff, nighttime_iff, hms]; omega

/-- On whole minutes, every minute of the day is day or night. -/
theorem whole_minutes_are_day_or_night (m : Nat) (h : m < minutesPerDay) :
    Daytime (60 * m) ∨ Nighttime (60 * m) := by
  simp only [daytime_iff, nighttime_iff, hms, minutesPerDay] at *; omega

/-- Exactly these seconds are neither: 10:00:01–10:00:59 p.m. and
7:59:01–7:59:59 a.m., 118 seconds a day. -/
theorem neither_day_nor_night (s : Nat) (h : s < secondsPerDay) :
    (¬ Daytime s ∧ ¬ Nighttime s) ↔
      (hms 22 0 1 ≤ s ∧ s ≤ hms 22 0 59) ∨ (hms 7 59 1 ≤ s ∧ s ≤ hms 7 59 59) := by
  simp only [daytime_iff, nighttime_iff, hms, secondsPerDay] at *; omega

/-- In those seconds § 30-5 states no limit for a residential receiver, so no
level, however high, exceeds it. -/
theorem residential_limit_lapses (s : Nat)
    (h : (hms 22 0 1 ≤ s ∧ s ≤ hms 22 0 59) ∨ (hms 7 59 1 ≤ s ∧ s ≤ hms 7 59 59)) :
    limit .residential s = none ∧ ∀ level, exceeds .residential s level = false := by
  have hd : ¬ Daytime s := by simp only [daytime_iff, hms] at *; omega
  have hn : ¬ Nighttime s := by simp only [nighttime_iff, hms] at *; omega
  have hl : limit .residential s = none := by simp [limit, hd, hn]
  exact ⟨hl, fun level => by simp [exceeds, hl]⟩

/-- Outside those seconds a residential receiver always has a limit, and a
nonresidential one always does. -/
theorem limit_exists_elsewhere (r : Receiver) (s : Nat) (h : Daytime s ∨ Nighttime s) :
    (limit r s).isSome := by
  cases r <;> by_cases hd : Daytime s <;> simp_all [limit]

/-- 120 dB(A) received at a home at 10:00:30 p.m. breaks no § 30-5 limit;
at 10:01 p.m. it does. -/
example : exceeds .residential (hms 22 0 30) 120 = false := by decide
example : exceeds .residential (hms 22 1 0) 120 = true := by decide

/-- The commercial permit's late window opens at 10 p.m. Sunday to Thursday;
for its first minute after 10 p.m. the § 30-5 level it points to is none. -/
theorem late_window_has_no_limit_at_first :
    permitWindows .residential ⟨.monday, hms 22 0 30⟩ = [.section30_5 none] := by decide

/-- At 10 p.m. exactly, Sunday to Thursday, a commercial permit gives two
limits for a residential receiver: 75 dB(A) and the § 30-5 daytime 65. -/
theorem ten_pm_two_limits :
    permitWindows .residential ⟨.monday, hms 22 0 0⟩ = [.upTo 75, .section30_5 (some 65)] := by
  decide

/-- The windows' stated lengths match their hours: 8 a.m. to 10 p.m. is 14
hours, 10 p.m. to 2 a.m. is 4; on Friday and Saturday, 15 and 3. -/
theorem stated_hours_match (d : Weekday) :
    (statedHours d).1 * 3600 = lateStart d - hms 8 0 0 ∧
    (statedHours d).2 * 3600 = secondsPerDay - lateStart d + hms 2 0 0 := by
  cases d <;> decide

/-- At 3 a.m. Saturday § 30-8(b), read as the calendar day, asks for no permit,
and § 30-5 alone would let 58 dB(A) reach a home. An establishment required to
hold the permit still may not use outdoor equipment or be heard beyond its
property line, with the permit or without it. -/
theorem ban_binds_without_a_permit :
    needsPermitCalendar ⟨.saturday, hms 3 0 0⟩ = false ∧
    limit .residential (hms 3 0 0) = some 58 ∧
    lateBan true (hms 3 0 0) = true ∧
    permitWindows .residential ⟨.saturday, hms 3 0 0⟩ = [.notBeyondProperty] := by
  decide

/-- At 1 a.m. Saturday only the overnight reading of § 30-8(b) asks for the
commercial establishment permit. -/
theorem overnight_reading_closes_it :
    needsPermitCalendar ⟨.saturday, hms 1 0 0⟩ = false ∧
    needsPermitOvernight ⟨.saturday, hms 1 0 0⟩ = true ∧
    lateBan true (hms 1 0 0) = false := by decide

/-- The two readings of § 30-8(b) differ at every moment from midnight to 8 a.m. -/
theorem readings_differ_before_eight (d : Weekday) (s : Nat) (h : s < hms 8 0 0) :
    needsPermitCalendar ⟨d, s⟩ = false ∧ needsPermitOvernight ⟨d, s⟩ = true := by
  have hl : hms 22 0 0 ≤ lateStart d := by cases d <;> decide
  have h8 : hms 8 0 0 < hms 22 0 0 := by decide
  constructor
  · show decide (lateStart d < s) = false
    exact decide_eq_false (by omega)
  · show (decide (lateStart d < s) || decide (s < hms 8 0 0)) = true
    simp [h]

/-- Counting clock hours never gives fewer offenses than counting elapsed
hours, and at most one more. -/
theorem clock_vs_elapsed (a b : Nat) (h : a < b) :
    offensesElapsed a b ≤ offensesClock a b ∧ offensesClock a b ≤ offensesElapsed a b + 1 := by
  simp only [offensesClock, offensesElapsed]; omega

/-- Loud music from 9:50 to 10:10 p.m.: two offenses by the clock, one by
elapsed time; a highest fine of $4,000 or $2,000. -/
theorem hour_or_portion_can_differ :
    offensesClock (hms 21 50 0) (hms 22 10 0) = 2 ∧
    offensesElapsed (hms 21 50 0) (hms 22 10 0) = 1 ∧
    maxFine 2 = dollars 4_000 ∧ maxFine 1 = dollars 2_000 := by decide

/-- Construction at 7:30 a.m. is nighttime, where a home's limit is 58 dB(A),
yet § 30-16(5) is a defense up to 85. -/
theorem construction_defense_reaches_into_night :
    Nighttime (hms 7 30 0) ∧ offense (.construction 85) .residential (hms 7 30 0) 85 = false ∧
    offense .other .residential (hms 7 30 0) 85 = true := by decide

/-- An air conditioner at a home may reach 65 dB(A) at night, 7 above the
night limit, by § 30-16(9). -/
example : offense .airConditioner .residential (hms 23 0 0) 65 = false := by decide
example : offense .other .residential (hms 23 0 0) 65 = true := by decide
/-- Construction heard at 90 dB(A) at a shop, 70 at the nearest home, at noon:
defense (5) applies; at 86 at a home it does not. -/
example : offense (.construction 70) .nonresidential (hms 12 0 0) 90 = false := by decide
example : offense (.construction 86) .nonresidential (hms 12 0 0) 90 = true := by decide
/-- A home that receives 90 dB(A) from construction is where (5) measures. -/
example : offense (.construction 70) .residential (hms 12 0 0) 90 = true := by decide
/-- An outdoor speaker needs a permit however quiet; an indoor one only past
the § 30-5 level. -/
example : permitRequired true .residential (hms 12 0 0) 40 = true ∧
    permitRequired false .residential (hms 12 0 0) 65 = false ∧
    permitRequired false .residential (hms 12 0 0) 66 = true := by decide
/-- A nonresidential receiver: 68 dB(A) at all times. -/
example : offense .other .nonresidential (hms 3 0 0) 68 = false := by decide
example : offense .other .nonresidential (hms 3 0 0) 69 = true := by decide
/-- Six minutes of a religious observance in one hour is past the § 30-16(10) defense. -/
example : offense (.religious 6) .residential (hms 10 0 0) 70 = true := by decide
example : offense (.religious 5) .residential (hms 10 0 0) 70 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def betweenIncludesEnds : OpenQuestion where
  sections := [(.HS, "437.029")]
  question := "Houston Code § 30-1: do 'daytime hours' (8 a.m. to 10 p.m.) and 'nighttime \
    hours' (10:01 p.m. to 7:59 a.m.) include their end minutes, and is the minute after \
    10 p.m. and before 8 a.m. under any § 30-5 limit?"
  assumed := "Both ends included, to the second; the remaining seconds have no § 30-5 \
    residential limit (`neither_day_nor_night`)."

def afterTenHasNoEnd : OpenQuestion where
  sections := [(.HS, "437.029")]
  question := "Houston Code § 30-8(b): does 'after 10 p.m.' ('after 11 p.m.') run to \
    midnight or into the next morning?"
  assumed := "Both readings are modelled (`needsPermitCalendar`, `needsPermitOvernight`); \
    neither is taken as the law."

def hourOrPortion : OpenQuestion where
  sections := [(.HS, "437.029")]
  question := "Houston Code § 30-17(a): is 'each hour or portion thereof' a clock hour \
    or an hour of elapsed time from the violation's start?"
  assumed := "Both readings are modelled (`offensesClock`, `offensesElapsed`)."

theorem betweenIncludesEnds_settled : Settled betweenIncludesEnds := sorry
theorem afterTenHasNoEnd_settled : Settled afterTenHasNoEnd := sorry
theorem hourOrPortion_settled : Settled hourOrPortion := sorry

end CaseLaw

end TxLaw.Rules.Houston.Noise
