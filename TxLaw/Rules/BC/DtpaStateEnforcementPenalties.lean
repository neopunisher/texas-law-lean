import TxLaw.Rules.Core

/-!
# Business & Commerce Code § 17.47: the State's DTPA action and its penalties

What the consumer protection division of the attorney general's office may do
when it sues under the Deceptive Trade Practices Act: the prior contact it owes
the defendant, the civil penalties it may ask for, the look-back on restitution,
when a receiver may be appointed, and the penalty for violating the injunction.
Written from the official text as downloaded (current through 2025), read with
§§ 17.45 (definitions), 17.43 (cumulative remedies), 17.44 (construction) and
17.48 (district and county attorneys). Three passes:

1. **Types** – calendar dates, the suit, the facts behind a (c) penalty.
2. **The text, clause by clause** – § 17.47(a), (c)(1)–(2), (d), (e), (f), and
   the earlier (c)(1) (`c1MaxOn`): $20,000 per violation for an action the
   division filed from September 1, 2003 through August 31, 2019.
3. **Statements and proofs** – the $50,000 cap binds at five violations and
   resets with each penalty order; the elderly add-on starts on the 65th
   birthday as of the act; the two-year look-back computed two ways agrees and
   never reaches further back for a later suit.

Money is in cents (`100_00` is $100). The seven-day prior contact is counted in
whole days from any fixed origin. Periods of months and years are counted on the
calendar.

Readings recorded rather than settled quietly (each also in `CaseLaw` below):

* (c)(2)'s "additional amount of not more than $250,000" has no "per violation",
  while (c)(1) and (e) do. **A choice:** once per proceeding
  (`elderly_addon_readings_differ`).
* (e)'s "not to exceed $50,000" with (f): **a choice** that the cap is per
  penalty order, renewed for violations after each order, rather than over the
  injunction's life (`injunction_cap_readings_differ`).
* (d)'s two-year limit speaks of "Damages"; it does not limit restoring money
  or property (`restoration_has_no_lookback`). **Settled** by *Thomas v. State*,
  226 S.W.3d 697, 710 (Tex. App.—Corpus Christi 2007, pet. dism'd)
  (`CaseLaw.restorationLookback_ruling`).
* (a)'s exceptions to prior contact turn on "the opinion of the consumer
  protection division", and § 17.48(b) makes district and county attorneys
  comply with (a). **A choice:** only the division's opinion excuses contact.
* Calendar periods: "two years", "three months" and "65 years of age" are
  counted by Gov't Code § 311.005(12) ("year" is 12 consecutive months) and
  § 311.014(c) (the same day of the month, or the month's last day). **A choice:**
  that the Code Construction Act governs here and that age is reckoned the same
  way; for a birthday on February 29 this differs from the conventional
  reckoning by birthdays, which no printed text states (`leap_day_age_choice_matters`).
* (a)'s "at least seven days prior": **a choice** to count by § 311.014(a), so
  contact on day `c` allows filing on day `c + 7`, rather than seven clear days
  (`seven_day_counting_matters`).

Not modelled: what is unlawful (§ 17.46); "reason to believe" and "public
interest" in (a); venue and the bond waiver in (b); the (g) factors, which guide
the amount of a (c) penalty without fixing it; "procedures reasonably adapted to
insure compliance" in (e); who may petition under (e); § 17.43's bar on double
recovery; (h); the § 311.014(b) weekend rule. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.BC.DtpaStateEnforcementPenalties

open TxLaw.Rules

/-! ## 1. Types -/

/-- A calendar date. Only `validMonth` is assumed where a proof needs it. -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- Strictly earlier on the calendar. -/
def Date.before (a b : Date) : Bool :=
  a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day < b.day)))

/-- `before` as a statement about numbers. -/
theorem Date.before_iff (a b : Date) : a.before b = true ↔
    a.year < b.year ∨ (a.year = b.year ∧ (a.month < b.month ∨ (a.month = b.month ∧ a.day < b.day))) := by
  simp [Date.before]

/-- Gregorian leap year. -/
def leapYear (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- Days in month `m` of year `y`. -/
def daysInMonth (y m : Nat) : Nat :=
  if m == 2 then (if leapYear y then 29 else 28)
  else if m == 4 || m == 6 || m == 9 || m == 11 then 30 else 31

/-- A real month (the day is not checked: the computations below clamp it). -/
def Date.validMonth (d : Date) : Prop := 1 ≤ d.month ∧ d.month ≤ 12

/-- Gov't Code § 311.014(c), counting forward: "the same numerical day in the
concluding month ... unless there are not that many days in the concluding
month, in which case the period ends on the last day of that month". -/
def Date.addMonths (d : Date) (k : Nat) : Date :=
  let t := d.year * 12 + (d.month - 1) + k
  { year := t / 12, month := t % 12 + 1, day := min d.day (daysInMonth (t / 12) (t % 12 + 1)) }

/-- § 311.014(c), counting backward by the same rule. -/
def Date.subMonths (d : Date) (k : Nat) : Date :=
  let t := d.year * 12 + (d.month - 1) - k
  { year := t / 12, month := t % 12 + 1, day := min d.day (daysInMonth (t / 12) (t % 12 + 1)) }

/-- Who brings the action under (a): the division, or a district or county
attorney under § 17.48(b). -/
inductive Plaintiff where
  | division | localProsecutor
  deriving DecidableEq, Repr

/-- The suit, as (a) asks about it. Days are counted from any fixed origin. -/
structure Suit where
  /-- (a); § 17.48(b) -/
  plaintiff : Plaintiff := .division
  /-- The day the defendant was contacted "to inform him in general of the
  alleged unlawful conduct", if ever. (a) -/
  contactDay : Option Nat := none
  /-- The day the court action is instituted. (a) -/
  filingDay : Nat := 0
  /-- The division's opinion: good cause to believe the person "would evade
  service of process if prior contact were made". (a) -/
  divisionFearsEvasion : Bool := false
  /-- The division's opinion: the person "would destroy relevant records". (a) -/
  divisionFearsDestruction : Bool := false
  /-- The division's opinion: "such an emergency exists that immediate and
  irreparable injury, loss, or damage would occur as a result of such delay in
  obtaining a temporary restraining order". (a) -/
  divisionSeesEmergency : Bool := false
  /-- The action seeks a temporary restraining order, the relief whose delay
  the emergency ground speaks of. (a) -/
  seeksTRO : Bool := false
  /-- The same three grounds, in the opinion of a district or county attorney
  who brings the suit. (a) does not mention this opinion. -/
  localProsecutorFearsHarm : Bool := false
  deriving DecidableEq, Repr

/-- What (c) asks about the act or practice that is the subject of the proceeding. -/
structure PenaltyFacts where
  /-- Violations proved. (c)(1) -/
  violations : Nat := 0
  /-- The act or practice "was calculated to acquire or deprive money or other
  property from a consumer" (§ 17.45(4)). (c)(2) -/
  calculatedAgainstConsumer : Bool := false
  /-- That consumer's date of birth. (c)(2) -/
  consumerBorn : Date := ⟨1900, 1, 1⟩
  /-- When the act or practice occurred. (c)(2) -/
  actDate : Date := ⟨1900, 1, 1⟩
  deriving DecidableEq, Repr

/-- What restitution under (d) is for. -/
inductive Relief where
  /-- "to compensate identifiable persons for actual damages" -/
  | damages
  /-- "to restore money or property, real or personal" -/
  | restoration
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a): the division "shall, at least seven days prior to instituting such
court action, contact such person". Counting by § 311.014(a) (first day
excluded, last included): contact on day `c` allows filing on day `c + 7`.
**A choice:** § 311.014(a) governs; a "seven clear days" reading would instead
first allow filing on day `c + 8` (`a_contactTimelyClearDays`). -/
def a_contactTimely (s : Suit) : Bool :=
  match s.contactDay with
  | some c => c + 7 ≤ s.filingDay
  | none => false

/-- The rejected reading of (a): seven whole days must pass between the day of
contact and the day of filing, neither counted. -/
def a_contactTimelyClearDays (s : Suit) : Bool :=
  match s.contactDay with
  | some c => c + 8 ≤ s.filingDay
  | none => false

/-- (a): "Such prior contact shall not be required if, in the opinion of the
consumer protection division, there is good cause to believe" evasion,
destruction of records, or "such an emergency ... as a result of such delay in
obtaining a temporary restraining order". The emergency ground is read, as its
words run, to need an action that seeks a temporary restraining order
(`seeksTRO`). **A choice:** only the division's opinion counts, also in a suit
by a district or county attorney under § 17.48(b); `localProsecutorFearsHarm` is
ignored, as (a) does not mention it. -/
def a_contactExcused (s : Suit) : Bool :=
  s.divisionFearsEvasion || s.divisionFearsDestruction ||
    (s.divisionSeesEmergency && s.seeksTRO)

/-- (a), as a whole: contact at least seven days before suit, or an exception. -/
def a_priorContactMet (s : Suit) : Bool := a_contactTimely s || a_contactExcused s

/-- (c)(1): "not more than $10,000 per violation". -/
def c1Max (p : PenaltyFacts) : Cents := 10_000_00 * p.violations

/-- Age `n` reached by date `on`: on or after the day that ends `12 * n`
months from birth (§§ 311.005(12), 311.014(c)). **A choice**, see `CaseLaw`. -/
def ageAtLeast (born on : Date) (n : Nat) : Bool :=
  !(on.before (born.addMonths (12 * n)))

/-- (c)(2): "calculated to acquire or deprive money or other property from a
consumer who was 65 years of age or older when the act or practice occurred". -/
def c2Applies (p : PenaltyFacts) : Bool :=
  p.calculatedAgainstConsumer && ageAtLeast p.consumerBorn p.actDate 65

/-- (c)(2): "an additional amount of not more than $250,000". **A choice:** once
per proceeding. (c)(2) is conditioned on "the act or practice that is the
subject of the proceeding", and unlike (c)(1) does not say "per violation". -/
def c2Max (p : PenaltyFacts) : Cents := if c2Applies p then 250_000_00 else 0

/-- (c): the largest civil penalty the trier of fact may award. -/
def cMax (p : PenaltyFacts) : Cents := c1Max p + c2Max p

/-- The rejected reading of (c)(2): $250,000 for each violation. -/
def cMaxPerViolation (p : PenaltyFacts) : Cents :=
  c1Max p + (if c2Applies p then 250_000_00 * p.violations else 0)

/-- (c)(1)'s limit per violation in the text governing an action the division
filed on `filed`. S.B. 2140 (86th Leg., R.S., ch. 237), § 1, struck "$20,000"
and put "$10,000"; its § 2 applies the change "only to an action filed by the
consumer protection division ... on or after the effective date" (September 1,
2019), and an earlier action "is governed by the law in effect on the date the
action is filed". So the key is the filing date, not the date of the violation.
The struck $20,000 is carried back to September 1, 2003, when the last earlier
amendment (Acts 2003, ch. 360) took effect. `none` before that day: the words of
the older text, and any saving clause of ch. 360, are not on hand. -/
def c1RateOn (filed : Day) : Option Cents :=
  if date 2019 9 1 ≤ filed then some 10_000_00
  else if date 2003 9 1 ≤ filed then some 20_000_00
  else none

/-- (c)(1) for an action filed on `filed`. -/
def c1MaxOn (filed : Day) (p : PenaltyFacts) : Option Cents :=
  (c1RateOn filed).map (· * p.violations)

/-- (c) for an action filed on `filed`. S.B. 2140 sets out (c)(2) unchanged. -/
def cMaxOn (filed : Day) (p : PenaltyFacts) : Option Cents :=
  (c1MaxOn filed p).map (· + c2Max p)

/-- The section the dated rules account for. Its 2019 amendment changed only (c). -/
def versioned : List (Code × String) := [(.BC, "17.47")]

/-- (d): "a point two years prior to the institution of the action", with
"year" as 12 consecutive months (§ 311.005(12)) counted back by § 311.014(c). -/
def d_lookbackPoint (filed : Date) : Date :=
  { year := filed.year - 2, month := filed.month,
    day := min filed.day (daysInMonth (filed.year - 2) filed.month) }

/-- (d): "Damages may not include any damages incurred beyond a point two years
prior to the institution of the action". Loss on the point itself is not
"beyond" it. The limit is on "Damages" only (as *Thomas v. State* held, see
`CaseLaw.restorationLookback_ruling`); restoring money or
property acquired earlier is not limited. -/
def d_recoverable (r : Relief) (incurred filed : Date) : Bool :=
  match r with
  | .damages => !(incurred.before (d_lookbackPoint filed))
  | .restoration => true

/-- (d): a receiver or sequestration is available if the person "has failed to
[make restitution] within three months after the order to make restitution has
become final and nonappealable". `paid` is the day restitution was made, if it
was; `today` is when relief is sought. The end of the three months is computed by
§ 311.014(c) only: the § 311.014(b) extension past a Saturday, Sunday or legal
holiday is not modelled, so this is right only when that day is a business day. -/
def d_receiverAvailable (final today : Date) (paid : Option Date) : Bool :=
  let deadline := final.addMonths 3
  deadline.before today &&
    match paid with
    | none => true
    | some p => deadline.before p

/-- (e): "a civil penalty of not more than $10,000 per violation, not to exceed
$50,000", for the violations one penalty order covers. -/
def eMax (violations : Nat) : Cents := min (10_000_00 * violations) 50_000_00

/-- (f): an order "applies only to violations of the injunction incurred prior
to the awarding of the penalty order", and later violations "are subject to the
same penalties set out in Subsection (e)". `periods` lists the violations
between successive penalty orders. **A choice:** the $50,000 cap is renewed with
each order. -/
def fMaxTotal (periods : List Nat) : Cents := (periods.map eMax).sum

/-- The rejected reading of (e): one $50,000 cap over the injunction's life. -/
def fMaxLifetime (periods : List Nat) : Cents := eMax periods.sum

/-! ## 3. Statements and proofs -/

def cites : List (Code × String) :=
  [(.BC, "17.47"), (.BC, "17.45"), (.BC, "17.43"), (.BC, "17.44"), (.BC, "17.48"),
   (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Prior contact, (a) -/

/-- Seven days is a floor: contact that was timely for one filing day is timely
for any later one. -/
theorem contact_timely_later (s : Suit) (d : Nat) (h : a_contactTimely s = true)
    (hd : s.filingDay ≤ d) : a_contactTimely { s with filingDay := d } = true := by
  unfold a_contactTimely at *
  cases hc : s.contactDay with
  | none => simp [hc] at h
  | some c => simp [hc] at h ⊢; omega

/-- Without contact, a suit meets (a) only through one of the three exceptions. -/
theorem no_contact_needs_exception (s : Suit) (h : s.contactDay = none)
    (hm : a_priorContactMet s = true) :
    s.divisionFearsEvasion ∨ s.divisionFearsDestruction ∨
      (s.divisionSeesEmergency ∧ s.seeksTRO) := by
  simpa [a_priorContactMet, a_contactTimely, a_contactExcused, h, Bool.or_eq_true, or_assoc] using hm

-- Contact on day 10: suit on day 16 is too early, on day 17 it is not.
example : a_priorContactMet { contactDay := some 10, filingDay := 16 } = false := by decide
example : a_priorContactMet { contactDay := some 10, filingDay := 17 } = true := by decide

/-- **The counting of "seven days" matters.** Contact on day 10, suit on day 17:
timely under § 311.014(a), too early if seven clear days must pass. -/
theorem seven_day_counting_matters :
    let s : Suit := { contactDay := some 10, filingDay := 17 }
    a_contactTimely s = true ∧ a_contactTimelyClearDays s = false := by decide

-- An emergency excuses contact for an action seeking a TRO, not for one seeking
-- only an injunction.
example : a_priorContactMet { divisionSeesEmergency := true, seeksTRO := true } = true := by decide
example : a_priorContactMet { divisionSeesEmergency := true } = false := by decide

-- Under the chosen reading, a district or county attorney's own fear of evasion
-- does not excuse contact.
example : a_priorContactMet { plaintiff := .localProsecutor, localProsecutorFearsHarm := true }
    = false := by decide

/-! ### Civil penalties, (c) -/

/-- More violations never lower the largest (c) penalty. -/
theorem cMax_monotone (p : PenaltyFacts) (n : Nat) (h : p.violations ≤ n) :
    cMax p ≤ cMax { p with violations := n } := by
  have e : c2Max { p with violations := n } = c2Max p := rfl
  simp only [cMax, c1Max, e, Cents]
  have := Nat.mul_le_mul_left 10_000_00 h
  omega

/-- The elderly add-on looks at the consumer's age when the act occurred: it
applies to an act on the 65th birthday and not to one the day before. -/
example : c2Applies
    { calculatedAgainstConsumer := true, consumerBorn := ⟨1960, 7, 15⟩, actDate := ⟨2025, 7, 15⟩ }
    = true := by decide
example : c2Applies
    { calculatedAgainstConsumer := true, consumerBorn := ⟨1960, 7, 15⟩, actDate := ⟨2025, 7, 14⟩ }
    = false := by decide

/-- Not before 65: when the act precedes the end of 780 months from birth, the
add-on is $0, whatever the number of violations. -/
theorem no_addon_before_65 (p : PenaltyFacts)
    (h : p.actDate.before (p.consumerBorn.addMonths (12 * 65)) = true) :
    cMax p = 10_000_00 * p.violations := by
  simp [cMax, c1Max, c2Max, c2Applies, ageAtLeast, h]

/-- **Two readings of (c)(2).** Three violations against a 70-year-old: up to
$280,000 if the $250,000 is once per proceeding, $780,000 if per violation. -/
theorem elderly_addon_readings_differ :
    let p : PenaltyFacts :=
      { violations := 3, calculatedAgainstConsumer := true, consumerBorn := ⟨1950, 1, 1⟩,
        actDate := ⟨2020, 1, 1⟩ }
    cMax p = 280_000_00 ∧ cMaxPerViolation p = 780_000_00 := by
  decide

/-- Age in whole years by the conventional reckoning by birthdays: the years
between, less one if this year's month and day have not been reached. No printed
text states it; it is here only to show what the choice in `ageAtLeast` decides. -/
def ageByBirthdays (born on : Date) : Nat :=
  on.year - born.year - (if Date.before ⟨0, on.month, on.day⟩ ⟨0, born.month, born.day⟩ then 1 else 0)

/-- **The choice of age reckoning matters**, but only for a February 29 birth.
A consumer born on 29 February 1960, on 28 February 2025: 780 months counted by
§ 311.014(c) end that day, so `ageAtLeast` makes her 65; reckoned by birthdays she
is 64 until 1 March. -/
theorem leap_day_age_choice_matters :
    let born : Date := ⟨1960, 2, 29⟩
    let on : Date := ⟨2025, 2, 28⟩
    ageAtLeast born on 65 = true ∧ ageByBirthdays born on = 64 := by
  decide

/-- For an action filed on or after September 1, 2019, the dated rule is today's. -/
theorem cMaxOn_current (filed : Day) (p : PenaltyFacts) (h : date 2019 9 1 ≤ filed) :
    cMaxOn filed p = some (cMax p) := by
  simp [cMaxOn, c1MaxOn, c1RateOn, cMax, c1Max, h]

-- One violation: the day before S.B. 2140 took effect, the day it did, and the
-- last day before the 2003 act, for which no words are on hand.
example : c1MaxOn (date 2019 8 31) { violations := 1 } = some 20_000_00 := by decide
example : c1MaxOn (date 2019 9 1) { violations := 1 } = some 10_000_00 := by decide
example : c1MaxOn (date 2003 8 31) { violations := 1 } = none := by decide

/-! ### Restitution, (d) -/

/-- The look-back point computed two ways agrees: the direct form (same month,
two years back, day clamped) is 24 months counted back by § 311.014(c). -/
theorem lookback_is_24_months (f : Date) (hm : f.validMonth) (hy : 2 ≤ f.year) :
    d_lookbackPoint f = f.subMonths 24 := by
  obtain ⟨y, m, d⟩ := f
  simp only [Date.validMonth] at hm hy
  have h1 : (y * 12 + (m - 1) - 24) / 12 = y - 2 := by omega
  have h2 : (y * 12 + (m - 1) - 24) % 12 + 1 = m := by omega
  simp only [d_lookbackPoint, Date.subMonths, h1, h2]

/-- The look-back never reaches further back for a later suit. -/
theorem lookback_monotone (f g : Date) (hy : 2 ≤ f.year) (h : f.before g = true) :
    (d_lookbackPoint g).before (d_lookbackPoint f) = false := by
  obtain ⟨fy, fm, fd⟩ := f
  obtain ⟨gy, gm, gd⟩ := g
  rw [Bool.eq_false_iff, ne_eq, Date.before_iff]
  rw [Date.before_iff] at h
  simp only [d_lookbackPoint] at h hy ⊢
  intro hc
  rcases h with h | ⟨rfl, h | ⟨rfl, h⟩⟩
  · omega
  · omega
  · generalize daysInMonth (fy - 2) fm = D at hc
    simp only [Nat.min_def] at hc
    split at hc <;> split at hc <;> omega

/-- Damages incurred later are never more barred than damages incurred earlier. -/
theorem damages_later_ok (a b filed : Date)
    (ha : d_recoverable .damages a filed = true) (hab : b.before a = false) :
    d_recoverable .damages b filed = true := by
  simp only [d_recoverable, Bool.not_eq_true'] at ha ⊢
  generalize d_lookbackPoint filed = L at ha ⊢
  rw [Bool.eq_false_iff, ne_eq, Date.before_iff] at ha hab ⊢
  omega

-- Suit filed 15 June 2025: loss on 15 June 2023 counts, on 14 June 2023 it does not.
example : d_recoverable .damages ⟨2023, 6, 15⟩ ⟨2025, 6, 15⟩ = true := by decide
example : d_recoverable .damages ⟨2023, 6, 14⟩ ⟨2025, 6, 15⟩ = false := by decide
-- Suit filed 29 February 2024: the point is 28 February 2022 (§ 311.014(c)).
example : d_lookbackPoint ⟨2024, 2, 29⟩ = ⟨2022, 2, 28⟩ := by decide
example : d_recoverable .damages ⟨2022, 2, 28⟩ ⟨2024, 2, 29⟩ = true := by decide

/-- Under the reading chosen, money taken three years before suit may still be
restored, though actual damages from the same day are out of reach. -/
theorem restoration_has_no_lookback :
    d_recoverable .restoration ⟨2022, 1, 1⟩ ⟨2025, 1, 1⟩ = true ∧
    d_recoverable .damages ⟨2022, 1, 1⟩ ⟨2025, 1, 1⟩ = false := by decide

-- Order final Thursday 30 November 2028: three months end Wednesday 28 February
-- 2029 (§ 311.014(c); a weekday, so (b) does not extend it). Unpaid, a receiver
-- is available on 1 March 2029 but not on 28 February.
example : d_receiverAvailable ⟨2028, 11, 30⟩ ⟨2029, 3, 1⟩ none = true := by decide
example : d_receiverAvailable ⟨2028, 11, 30⟩ ⟨2029, 2, 28⟩ none = false := by decide
-- Paid on the last day of the period: not a failure.
example : d_receiverAvailable ⟨2028, 11, 30⟩ ⟨2029, 6, 1⟩ (some ⟨2029, 2, 28⟩) = false := by decide

/-! ### Injunction violations, (e) and (f) -/

/-- One penalty order never exceeds $50,000. -/
theorem eMax_capped (n : Nat) : eMax n ≤ 50_000_00 := Nat.min_le_right _ _

/-- Unfolding helper: `eMax` as a case split, for `omega`. -/
private theorem eMax_eq (n : Nat) : eMax n = if 10_000_00 * n ≤ 50_000_00 then 10_000_00 * n else 50_000_00 :=
  Nat.min_def

/-- The cap binds at exactly five violations: below it each violation adds
$10,000; from five on, more violations add nothing. -/
theorem eMax_bands (n : Nat) :
    (n ≤ 5 → eMax n = 10_000_00 * n) ∧ (5 ≤ n → eMax n = 50_000_00) := by
  simp only [Cents]
  rw [eMax_eq]
  constructor <;> intro h <;> split <;> omega

/-- Splitting violations across penalty orders never lowers the largest total:
`eMax` is subadditive. -/
theorem eMax_split (a b : Nat) : eMax (a + b) ≤ eMax a + eMax b := by
  simp only [Cents]
  rw [eMax_eq, eMax_eq, eMax_eq]; repeat' split
  all_goals omega

/-- With `k` penalty orders the total is at most $50,000 each. -/
theorem fMaxTotal_le (ps : List Nat) : fMaxTotal ps ≤ 50_000_00 * ps.length := by
  induction ps with
  | nil => simp [fMaxTotal]
  | cons n ps ih =>
    have := eMax_capped n
    simp only [fMaxTotal, List.map_cons, List.sum_cons, List.length_cons, Cents] at *
    rw [Nat.mul_succ]
    omega

/-- The per-order reading is never below the lifetime reading. -/
theorem total_ge_lifetime (ps : List Nat) : fMaxLifetime ps ≤ fMaxTotal ps := by
  induction ps with
  | nil => simp [fMaxLifetime, fMaxTotal, eMax]
  | cons n ps ih =>
    have := eMax_split n ps.sum
    simp only [fMaxLifetime, fMaxTotal, List.map_cons, List.sum_cons, Cents] at *
    omega

/-- **Two readings of the $50,000 cap.** Three violations, a penalty order,
then three more: up to $60,000 if the cap renews with each order (as (f)'s
"same penalties" suggests), $50,000 if it covers the injunction's life. -/
theorem injunction_cap_readings_differ :
    fMaxTotal [3, 3] = 60_000_00 ∧ fMaxLifetime [3, 3] = 50_000_00 := by
  simp [fMaxTotal, fMaxLifetime, eMax]

-- Eight violations under one order: $50,000, not $80,000.
example : fMaxTotal [8] = 50_000_00 := by simp [fMaxTotal, eMax]

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `c2Max`, `cMax`; `elderly_addon_readings_differ`. -/
def elderlyAddOnPerProceeding : OpenQuestion where
  sections := [(.BC, "17.47")]
  question := "Is the additional amount of not more than $250,000 in § 17.47(c)(2) available \
    once per proceeding, or once for each violation as (c)(1)'s $10,000 is?"
  assumed := "Once per proceeding (`c2Max`), not per violation (`cMaxPerViolation`)."

/-- `fMaxTotal`; `injunction_cap_readings_differ`. -/
def injunctionCapPerOrder : OpenQuestion where
  sections := [(.BC, "17.47")]
  question := "Does the $50,000 limit in § 17.47(e) apply to each penalty order, renewed for \
    violations after an order under (f), or to all violations of one injunction?"
  assumed := "To each penalty order (`fMaxTotal`), not over the injunction's life (`fMaxLifetime`)."

/-- `d_recoverable`; `restoration_has_no_lookback`. -/
def restorationLookback : OpenQuestion where
  sections := [(.BC, "17.47")]
  question := "Does § 17.47(d)'s bar on damages incurred more than two years before suit also \
    limit orders to restore money or property acquired by the unlawful act?"
  assumed := "No: it limits actual damages only (`d_recoverable .restoration` is always true)."

/-- `a_contactExcused`. -/
def localProsecutorExceptions : OpenQuestion where
  sections := [(.BC, "17.47"), (.BC, "17.48")]
  question := "When a district or county attorney sues under § 17.48(b), may prior contact under \
    § 17.47(a) be skipped on that attorney's own opinion of evasion, destruction or emergency, \
    or only on the consumer protection division's?"
  assumed := "Only on the division's opinion (`a_contactExcused` ignores `localProsecutorFearsHarm`)."

/-- `d_lookbackPoint`, `d_receiverAvailable`, `ageAtLeast`; `leap_day_age_choice_matters`. -/
def calendarReckoning : OpenQuestion where
  sections := [(.BC, "17.47"), (.GV, "311.005"), (.GV, "311.014")]
  question := "Are the two years and three months of § 17.47(d), and the 65 years of age of \
    (c)(2), counted by Gov't Code §§ 311.005(12) and 311.014(c), so that a period ending in a \
    shorter month ends on its last day and a person born on 29 February is 65 on 28 February?"
  assumed := "Yes, for all three (`d_lookbackPoint`, `Date.addMonths`, `ageAtLeast`)."

/-- `a_contactTimely`; `seven_day_counting_matters`. -/
def sevenDayCounting : OpenQuestion where
  sections := [(.BC, "17.47"), (.GV, "311.014")]
  question := "Is § 17.47(a)'s contact 'at least seven days prior to instituting such court \
    action' counted by Gov't Code § 311.014(a), so that contact on one day allows suit seven \
    days later, or must seven clear days pass between contact and suit?"
  assumed := "Counted by § 311.014(a): contact on day c allows filing on day c + 7 \
    (`a_contactTimely`), not c + 8 (`a_contactTimelyClearDays`)."

theorem elderlyAddOnPerProceeding_settled : Settled elderlyAddOnPerProceeding := sorry
theorem injunctionCapPerOrder_settled : Settled injunctionCapPerOrder := sorry
theorem localProsecutorExceptions_settled : Settled localProsecutorExceptions := sorry
theorem calendarReckoning_settled : Settled calendarReckoning := sorry
theorem sevenDayCounting_settled : Settled sevenDayCounting := sorry

def restorationLookback_ruling : Ruling restorationLookback where
  citation := "Thomas v. State, 226 S.W.3d 697, 710 (Tex. App.—Corpus Christi 2007, pet. dism'd)"
  opinion := 2924061
  court := .appeals
  words := "Here, the first sentence of section 17.47(d) provides that a court may make orders \
    for actual damages or for restoration of money or property ... The second sentence of the \
    section establishes a two-year limitation applicable to \"damages,\" but is silent as to \
    restoration of money or property ... We conclude that the two-year limitation in section \
    17.47(d) applies only to damages, not restitution."
  holding := "No. § 17.47(d)'s two-year limit reaches only compensation for actual damages; an \
    order restoring money or property acquired by the unlawful act may include money taken more \
    than two years before the State sued. The Tyler court agreed in Avila v. State, 252 S.W.3d \
    632, 646 (Tex. App.—Tyler 2008, no pet.); no Texas court on file holds otherwise."
  changed := false
  currency := "The only amendment to § 17.47 since the 2007 opinion is S.B. 2140 (eff. Sept. 1, \
    2019), which did not touch (d): the (d) text quoted in Thomas is word for word the current \
    text, so the answer still applies."
end CaseLaw

end TxLaw.Rules.BC.DtpaStateEnforcementPenalties
