import TxLaw.Rules.Core

/-!
# Election Code §§ 82.001–82.004, 84.007: who may vote by mail, and by when to apply

Written from the official text as downloaded (current through 2025). §§ 5–6
add the text of § 82.002 before H.B. 3920 (2021), the meaning of "physical
condition" that *In re State*, 602 S.W.3d 549 (Tex. 2020), gave it, and who may
send an application form (§§ 84.012, 84.0111, 276.016; *State v. Hollins*, 620
S.W.3d 400 (Tex. 2020)).

* § 82.001 – absence from the county of residence, stricter once early voting by
  personal appearance has begun ((b)).
* § 82.002 – disability ((a)(1), with the (c) statement) and expected childbirth
  within three weeks before or after election day ((a)(2), counted in days under
  EL § 1.003(a) and GV §§ 311.005(10), 311.014(a)); (b) lists causes that are not
  sufficient.
* § 82.003 – 65 years of age or older on election day, with the year counted as
  12 months under the Code Construction Act (EL § 1.003(a); GV §§ 311.005(12),
  311.014(c)).
* § 82.004 – confinement in jail in four listed situations; (b) personal appearance.
* § 84.007 – how the application is sent ((b)), the extra mailed copy for a fax or
  e-mail ((b-1)), the 11th-day deadline rolled back to the preceding business day
  ((c)), and when an application counts as submitted ((d)).

Days are whole numbers on one running count; a calendar says which days are a
Saturday, Sunday or legal holiday. Times of day are minutes after midnight.
Calendar dates (`Date`) are not validated.

Not modelled: what makes a "qualified voter" (§ 11.002, taken as a fact); the
other mail grounds (§ 82.007 address confidentiality, § 82.008 civil commitment);
the contents of the application (§ 84.002) beyond the (c) statement; personal
delivery (§ 84.008) and jail delivery (§ 84.009), except that § 84.008 uses the same
deadline; annual applications under § 86.0015; the e-mail address of § 84.007(e);
how § 85.001 fixes the first and last days of early voting (taken as facts; the
corpus prints two versions of § 85.001(a), 17th and 12th day before election day);
which days of that period have regular early voting hours (every day of it is
treated as having some), the hours left on the day an application is received, and
an expected absence in more than one stretch (one stretch `awayFrom`–`awayUntil`).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.MailBallotEligibility

/-! ## 1. Types -/

/-- A calendar date, used only for age under § 82.003. Months 1–12, days 1–31
(not checked). -/
structure Date where
  year : Nat
  month : Nat
  day : Nat
  deriving DecidableEq, Repr

/-- The election. `day` and `date` name the same day on two scales; nothing ties
them together, and no theorem relies on their agreeing. -/
structure Election where
  /-- Election day on the running day count (§§ 82.002(a)(2), 82.004(a), 84.007(c)). -/
  day : Nat
  /-- Election day as a calendar date (§ 82.003). -/
  date : Date
  /-- "The first day of the period for early voting by personal appearance"
  (§ 82.001(b)), as fixed by § 85.001. -/
  evStart : Nat
  /-- The last day of that period (§ 82.001(a), "remaining after"), as fixed by § 85.001. -/
  evEnd : Nat := 0
  deriving DecidableEq, Repr

/-- Why a jailed voter is confined, for § 82.004(a). -/
inductive JailBasis where
  /-- (a)(1): serving a misdemeanor sentence for a term that ends on this day. -/
  | misdemeanorSentence (endsOn : Nat)
  /-- (a)(2): pending trial after denial of bail. -/
  | pendingTrialBailDenied
  /-- (a)(3): without bail pending an appeal of a felony conviction. -/
  | felonyAppealWithoutBail
  /-- (a)(4): pending trial or appeal on a bailable offense; the flag says whether
  release on bail before election day is unlikely. -/
  | bailableOffense (releaseBeforeElectionUnlikely : Bool)
  /-- Anything else. -/
  | other
  deriving DecidableEq, Repr

/-- What chapter 82 asks about the voter. -/
structure Voter where
  /-- "A qualified voter" (every section of ch. 82; § 11.002, not modelled). -/
  qualified : Bool := true
  /-- Day the application is received by the clerk, which is when it is
  "submitted" (§ 84.007(d)); used by §§ 82.001 and 82.004. -/
  submittedOn : Nat := 0
  /-- § 82.001(a): expects to be absent from the county of residence on election day. -/
  expectsAbsentElectionDay : Bool := false
  /-- § 82.001(a): first day of an expected absence from the county (absent during
  the regular early voting hours of every day from this day ...). -/
  awayFrom : Nat := 0
  /-- § 82.001(a): ... through this day). -/
  awayUntil : Nat := 0
  /-- § 82.001(b): "is absent from the county when the application is submitted". -/
  absentWhenSubmitted : Bool := false
  /-- § 82.002(a)(1): a sickness or physical condition that prevents appearing at the
  polling place on election day without a likelihood of needing personal assistance
  or of injuring health. A sickness that does not so prevent ((b)(2)) is `false`;
  see `s82_002a1` for how (b)(1) and (b)(3) bear on this field. -/
  preventingCondition : Bool := false
  /-- § 82.002(b)(1): lack of transportation (never sufficient cause). -/
  lackOfTransportation : Bool := false
  /-- § 82.002(b)(3): required to appear at work on election day (never sufficient cause). -/
  mustAppearAtWork : Bool := false
  /-- § 82.002(c): the applicant affirmatively indicated agreement with the § 84.002(c) statement. -/
  agreedToStatement : Bool := false
  /-- § 82.002(a)(2): the day the voter expects to give birth, if expecting. -/
  expectedBirth : Option Nat := none
  /-- § 82.003: date of birth. -/
  birthDate : Date := ⟨2000, 1, 1⟩
  /-- § 82.004(a): confined in jail at the time the application is submitted. -/
  confinedInJail : Bool := false
  /-- § 82.004(a)(1)–(4). -/
  jailBasis : JailBasis := .other
  /-- Former § 82.002(b) (until 1 September 2021): "Expected or likely
  confinement for childbirth on election day". Read only by the dated rules of § 5. -/
  likelyConfinedElectionDay : Bool := false
  deriving DecidableEq, Repr

/-- § 84.007(b): how the application reaches the early voting clerk. -/
inductive Method where
  /-- (b)(1) -/
  | mail
  /-- (b)(2) -/
  | carrier
  /-- (b)(3): fax; the flag says whether "a machine is available in the clerk's office". -/
  | fax (machineAvailable : Bool)
  /-- (b)(4): e-mail; the flag says whether it is "a scanned application containing
  an original signature". -/
  | email (scannedWithOriginalSignature : Bool)
  deriving DecidableEq, Repr

/-- When something reaches the clerk: a day and a minute of that day. -/
structure Receipt where
  day : Nat
  minute : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 82.001: absence from the county -/

/-- The first day of early voting "remaining after" an application received on
`v.submittedOn`. **Simplification:** whole days after the day of receipt; any regular
hours left on the day of receipt itself are not tested. -/
def remainingFrom (e : Election) (v : Voter) : Nat := max (v.submittedOn + 1) e.evStart

/-- § 82.001(a), early voting part: absent "during the regular hours for conducting early
voting at the main early voting polling place for that part of the period for early
voting by personal appearance remaining after the voter's early voting ballot application
is submitted". Vacuous when no part remains. -/
def s82_001a_rest (e : Election) (v : Voter) : Bool :=
  e.evEnd < remainingFrom e v || (v.awayFrom ≤ remainingFrom e v && e.evEnd ≤ v.awayUntil)

/-- § 82.001(a): "expects to be absent from the county ... on election day and during
the regular hours for conducting early voting ... for that part of the period ...
remaining after the ... application is submitted". -/
def s82_001a (e : Election) (v : Voter) : Bool := v.expectsAbsentElectionDay && s82_001a_rest e v

/-- § 82.001(b): an application "submitted on or after the first day of the period for
early voting by personal appearance" is ineligible "unless the voter is absent from the
county when the application is submitted". `true` when (b) does not bar the voter. -/
def s82_001b (e : Election) (v : Voter) : Bool := v.submittedOn < e.evStart || v.absentWhenSubmitted

/-- § 82.001 as a whole: (a), "subject to Subsection (b)". -/
def s82_001 (e : Election) (v : Voter) : Bool := s82_001a e v && s82_001b e v

/-! ### § 82.002: disability and childbirth -/

/-- § 82.002(a)(1): a condition that "prevents the voter from appearing at the polling
place on election day without a likelihood of needing personal assistance or of injuring
the voter's health". (b)(1)–(3) say lack of transportation, a sickness that does not so
prevent, and a requirement to be at work "do not constitute sufficient cause".

**A choice:** `preventingCondition` is the (a)(1) fact as found without counting a lack
of transportation ((b)(1)) or a work requirement ((b)(3)) as the reason the voter cannot
appear unassisted; given that, (b)(1) and (b)(3) never defeat a voter who has such a
condition, and this test does not read them. The text does not say whether a need for
"personal assistance" that comes only from lacking a ride is an (a)(1) condition or a
(b)(1) "lack of transportation" (`CaseLaw.transportationAssistance`). -/
def s82_002a1 (v : Voter) : Bool := v.preventingCondition

/-- § 82.002(c): to be eligible "under Subsection (a)(1), an applicant must affirmatively
indicate that he or she agrees with the statement prescribed by Section 84.002(c)". -/
def s82_002c (v : Voter) : Bool := v.agreedToStatement

/-- "Within three weeks before or after election day", in days. EL § 1.003(a) applies
the Code Construction Act: a "week" is "seven consecutive days" (GV § 311.005(10)), and
in computing a period of days "the first day is excluded and the last day is included"
(GV § 311.014(a)). Counting from election day, the 21st day before or after is the last
day of the period and is within it. -/
def threeWeeks : Nat := 21

/-- § 82.002(a)(2): "is expecting to give birth within three weeks before or after
election day". -/
def s82_002a2 (e : Election) (v : Voter) : Bool :=
  match v.expectedBirth with
  | some b => e.day ≤ b + threeWeeks && b ≤ e.day + threeWeeks
  | none => false

/-! ### § 82.003: age -/

/-- `a` is on or before `b`. -/
def Date.onOrBefore (a b : Date) : Bool :=
  a.year < b.year || (a.year == b.year && (a.month < b.month || (a.month == b.month && a.day ≤ b.day)))

/-- A Gregorian leap year. -/
def isLeap (y : Nat) : Bool := y % 4 == 0 && (y % 100 != 0 || y % 400 == 0)

/-- The date the voter turns 65. EL § 1.003(a) applies the Code Construction Act: a
"year" is "12 consecutive months" (GV § 311.005(12)), and a period of months counted from
a day "ends on the same numerical day in the concluding month ..., unless there are not
that many days in the concluding month, in which case the period ends on the last day of
that month" (GV § 311.014(c)). So 780 months from a birth date ends on the same month and
day, except that February 29 becomes February 28 in a common year. (GV § 311.005 yields
where "the statute or context ... requires a different definition"; nothing in § 82.003
does.) -/
def turns65 (b : Date) : Date :=
  if b.month == 2 && b.day == 29 && !isLeap (b.year + 65) then ⟨b.year + 65, 2, 28⟩
  else ⟨b.year + 65, b.month, b.day⟩

/-- § 82.003: "65 years of age or older on election day". -/
def s82_003 (e : Election) (v : Voter) : Bool := (turns65 v.birthDate).onOrBefore e.date

/-- The reading GV § 311.014(c) rejects, for contrast only: the same month and day 65
years on, so that a February 29 birthday, having no date in a common year, reaches 65 only
after February 28 (in effect March 1). See `leap_day_construction_matters`. -/
def s82_003_sameDay (e : Election) (v : Voter) : Bool :=
  (⟨v.birthDate.year + 65, v.birthDate.month, v.birthDate.day⟩ : Date).onOrBefore e.date

/-! ### § 82.004: jail -/

/-- § 82.004(a)(1)–(4), the four situations. -/
def s82_004basis (e : Election) : JailBasis → Bool
  /- (a)(1): "serving a misdemeanor sentence for a term that ends on or after election day" -/
  | .misdemeanorSentence endsOn => e.day ≤ endsOn
  /- (a)(2): "pending trial after denial of bail" -/
  | .pendingTrialBailDenied => true
  /- (a)(3): "without bail pending an appeal of a felony conviction" -/
  | .felonyAppealWithoutBail => true
  /- (a)(4): "a bailable offense for which release on bail before election day is unlikely" -/
  | .bailableOffense unlikely => unlikely
  | .other => false

/-- § 82.004(a): "at the time the voter's early voting ballot application is submitted,
the voter is confined in jail" in one of (a)(1)–(4). -/
def s82_004a (e : Election) (v : Voter) : Bool := v.confinedInJail && s82_004basis e v.jailBasis

/-- § 82.004(b): a jailed voter eligible for early voting "is not entitled to vote by
personal appearance unless the authority in charge of the jail ... permits". `jailEligible`
is the voter's eligibility under § 82.004(a) (`s82_004a`); `true` means (b) does not bar
voting by personal appearance. -/
def s82_004b (jailEligible jailPermits : Bool) : Bool := !jailEligible || jailPermits

/-! ### Chapter 82 together -/

/-- Eligible for early voting by mail on one of the grounds of §§ 82.001–82.004. -/
def eligible (e : Election) (v : Voter) : Bool :=
  v.qualified &&
    (s82_001 e v || (s82_002a1 v && s82_002c v) || s82_002a2 e v || s82_003 e v || s82_004a e v)

/-! ### § 84.007: submitting the application -/

/-- § 84.007(b)(1)–(4): the methods, with the conditions (b)(3) and (b)(4) attach. -/
def s84_007b : Method → Bool
  | .mail | .carrier => true
  | .fax available => available
  | .email signed => signed

/-- Does `m` need the mailed copy of (b-1)? -/
def needsMailedCopy : Method → Bool
  | .fax _ | .email _ => true
  | _ => false

/-- Business days strictly after day `a` and strictly before day `b`. `closed d` means
day `d` is a Saturday, Sunday or legal state or national holiday, the last two as
defined for this code by EL § 1.006(f). **A choice:** a "business day" (b-1) and a
"regular business day" (c) are taken to be any day that is not `closed`; neither phrase is
defined for § 84.007 (EL § 31.122(b) defines "regular business day" only "in this
section", as a day the main business office is regularly open). -/
def businessDaysBetween (closed : Nat → Bool) (a b : Nat) : Nat :=
  ((List.range' (a + 1) (b - a - 1)).filter (fun d => !closed d)).length

/-- § 84.007(b-1): the mailed copy must be "received ... not later than the fourth
business day after the transmission ... is received". Received on day `m` after a fax
or e-mail received on day `t`: in time exactly when fewer than four business days lie
strictly between them. -/
def s84_007b1 (closed : Nat → Bool) (t m : Nat) : Bool := businessDaysBetween closed t m < 4

/-- The latest day on or before `n` that is not `closed`, if any. -/
def backTo (closed : Nat → Bool) : Nat → Option Nat
  | 0 => if closed 0 then none else some 0
  | n + 1 => if closed (n + 1) then backTo closed n else some (n + 1)

/-- § 84.007(c): the last day is "the 11th day before election day unless that day is a
Saturday, Sunday, or legal state or national holiday, in which case the last day is the
first preceding regular business day". -/
def s84_007c_lastDay (closed : Nat → Bool) (e : Election) : Option Nat := backTo closed (e.day - 11)

/-- 12 noon, in minutes after midnight. -/
def noon : Nat := 12 * 60

/-- § 84.007(c): "not later than the close of regular business in the early voting
clerk's office or 12 noon, whichever is later", on the last day. `yearStart` is the
first day of "the year of the election". -/
def s84_007c (closed : Nat → Bool) (e : Election) (yearStart closeOfBusiness : Nat)
    (r : Receipt) : Bool :=
  match s84_007c_lastDay closed e with
  | some k => yearStart ≤ r.day && (r.day < k || (r.day == k && r.minute ≤ max closeOfBusiness noon))
  | none => false

/-- §§ 84.007(b)–(d), reading (c) against the first receipt only: the application is
"submitted" when the clerk receives it ((d)), so the deadline of (c) is tested against
that receipt, and a fax or e-mail is then made effective by a mailed copy received within
(b-1)'s four business days, even after the last day. **A choice**; see
`mailed_copy_readings_differ` and `timelyBothCopies`. -/
def timely (closed : Nat → Bool) (e : Election) (yearStart closeOfBusiness : Nat)
    (m : Method) (first : Receipt) (mailedCopy : Option Receipt) : Bool :=
  s84_007b m && s84_007c closed e yearStart closeOfBusiness first &&
    (!needsMailedCopy m ||
      match mailedCopy with
      | some c => s84_007b1 closed first.day c.day
      | none => false)

/-- The other reading: the mailed copy is itself "an application" that "must be
submitted" by the deadline of (c). -/
def timelyBothCopies (closed : Nat → Bool) (e : Election) (yearStart closeOfBusiness : Nat)
    (m : Method) (first : Receipt) (mailedCopy : Option Receipt) : Bool :=
  timely closed e yearStart closeOfBusiness m first mailedCopy &&
    (!needsMailedCopy m ||
      match mailedCopy with
      | some c => s84_007c closed e yearStart closeOfBusiness c
      | none => false)

/-- § 1.006(a), for contrast: a last day that is a weekend or holiday moves to "the next
regular business day, except as otherwise provided by this code". Searches up to `fuel`
days ahead. -/
def forwardTo (closed : Nat → Bool) (d : Nat) : (fuel : Nat) → Option Nat
  | 0 => none
  | fuel + 1 => if closed d then forwardTo closed (d + 1) fuel else some d

/-- A sample calendar: day 0 is a Monday; days 5 and 6 of each week are Saturday and
Sunday; `holidays` lists legal holidays. -/
def weekCalendar (holidays : List Nat) (d : Nat) : Bool :=
  d % 7 == 5 || d % 7 == 6 || holidays.contains d

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.EL, "82.001"), (.EL, "82.002"), (.EL, "82.003"), (.EL, "82.004"), (.EL, "84.007"),
   (.EL, "84.002"), (.EL, "84.008"), (.EL, "84.009"), (.EL, "86.0015"), (.EL, "85.001"),
   (.EL, "1.006"), (.EL, "11.002"), (.EL, "82.005"), (.EL, "82.007"), (.EL, "82.008"),
   (.EL, "1.003"), (.EL, "31.122"), (.GV, "311.005"), (.GV, "311.014"),
   (.EL, "84.012"), (.EL, "84.0111"), (.EL, "84.0121"), (.EL, "84.013"), (.EL, "276.016"), (.EL, "1.010"),
   (.EL, "83.001")]

#guard citesExist cites

/-! ### Age -/

/-- A voter who turns 65 on election day qualifies under § 82.003. (`Date` is not
validated; for a February 29 birthday in a common year the hypothesis names a date that
does not exist, and the theorem still holds because February 28 comes first.) -/
theorem turns_65_on_election_day (e : Election) (v : Voter)
    (h : e.date = ⟨v.birthDate.year + 65, v.birthDate.month, v.birthDate.day⟩) :
    s82_003 e v = true := by
  simp only [s82_003, turns65, h]
  split <;> simp_all [Date.onOrBefore]

/-- One day short is not enough: on the day before the 65th birthday the voter is not yet
65. February 29 birthdays are excluded (they are handled by `turns65`'s roll-back and by
`leap_day_construction_matters`), and the birthday must be on day 2 or later of its month
so that the day before is a date in the same month. -/
theorem one_day_short (e : Election) (v : Voter)
    (h : e.date = ⟨v.birthDate.year + 65, v.birthDate.month, v.birthDate.day - 1⟩)
    (hd : 2 ≤ v.birthDate.day) (hl : ¬ (v.birthDate.month = 2 ∧ v.birthDate.day = 29)) :
    s82_003 e v = false := by
  simp only [s82_003, turns65, h]
  split
  · simp_all
  · simp [Date.onOrBefore]
    omega

/-- An older voter (born on or before a qualifying voter) also qualifies. -/
theorem age_monotone (e : Election) (v w : Voter)
    (hold : w.birthDate.onOrBefore v.birthDate = true) (hv : s82_003 e v = true) :
    s82_003 e w = true := by
  simp only [s82_003, turns65] at *
  split at hv <;> split <;>
    simp only [Date.onOrBefore, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq,
      beq_iff_eq, Bool.not_eq_true', isLeap, Bool.and_eq_false_iff, Bool.or_eq_false_iff,
      ne_eq, beq_eq_false_iff_ne, bne_eq_false_iff_eq] at * <;> omega

/-- A real February 29 birthday falls in a leap year, and 65 years later is never a leap
year (65 is odd), so `turns65` always rolls such a birthday back to February 28. -/
theorem leap_birth_never_leap_at_65 (y : Nat) (h : isLeap y = true) :
    isLeap (y + 65) = false := by
  simp only [isLeap, Bool.and_eq_true, beq_iff_eq] at *
  have : (y + 65) % 4 ≠ 0 := by omega
  simp [this]

/-- **GV § 311.014(c) decides the leap-day birthday.** Born February 29, 1960, the voter
is 65 on February 28, 2025 under § 82.003 as construed (`s82_003`); under the rejected
same-day reading (`s82_003_sameDay`) the voter would not be. -/
theorem leap_day_construction_matters :
    let e : Election := { day := 0, date := ⟨2025, 2, 28⟩, evStart := 0 }
    let v : Voter := { birthDate := ⟨1960, 2, 29⟩ }
    s82_003 e v = true ∧ s82_003_sameDay e v = false := by decide

/-! ### Childbirth -/

/-- A sanity check on the encoding of § 82.002(a)(2): expecting to give birth `k` days
before election day qualifies exactly when `k` days after does. (This follows from the
encoding, not from how the 21st day is counted.) -/
theorem birth_window_symmetric (e : Election) (v : Voter) (k : Nat) (hk : k ≤ e.day) :
    s82_002a2 e { v with expectedBirth := some (e.day - k) } =
      s82_002a2 e { v with expectedBirth := some (e.day + k) } := by
  simp only [s82_002a2, threeWeeks]
  by_cases h : k ≤ 21
  · have h1 : e.day ≤ e.day - k + 21 := by omega
    have h2 : e.day - k ≤ e.day + 21 := by omega
    have h3 : e.day ≤ e.day + k + 21 := by omega
    have h4 : e.day + k ≤ e.day + 21 := by omega
    simp [h1, h2, h3, h4]
  · have h1 : ¬ e.day ≤ e.day - k + 21 := by omega
    have h4 : ¬ e.day + k ≤ e.day + 21 := by omega
    simp [h1, h4]

-- Under GV § 311.014(a) the 21st day after election day is inside the window; the 22nd
-- is not. Likewise before.
example : s82_002a2 { day := 100, date := ⟨2026, 11, 3⟩, evStart := 88 }
    { expectedBirth := some 121 } = true := by decide
example : s82_002a2 { day := 100, date := ⟨2026, 11, 3⟩, evStart := 88 }
    { expectedBirth := some 122 } = false := by decide
example : s82_002a2 { day := 100, date := ⟨2026, 11, 3⟩, evStart := 88 }
    { expectedBirth := some 79 } = true := by decide

/-! ### Absence -/

/-- Under (a) alone, a later application asks about a shorter part of early voting, so
an absent voter who qualifies under (a) still does if the application arrives later. -/
theorem absence_a_later_no_harder (e : Election) (v : Voter) (d : Nat) (hd : v.submittedOn ≤ d)
    (h : s82_001a e v = true) : s82_001a e { v with submittedOn := d } = true := by
  have hm : remainingFrom e v ≤ remainingFrom e { v with submittedOn := d } := by
    simp only [remainingFrom]
    omega
  simp only [s82_001a, s82_001a_rest, Bool.and_eq_true, Bool.or_eq_true,
    decide_eq_true_eq] at *
  obtain ⟨he, hr | ⟨hf, hu⟩⟩ := h
  · exact ⟨he, Or.inl (by omega)⟩
  · exact ⟨he, Or.inr ⟨by omega, hu⟩⟩

/-- **Applying earlier can hurt under (a).** Early voting runs from day 83 to day 96,
election day is day 100. The voter is home on days 83–88 and away from day 89 through
election day. Received on day 89 while the voter is away, the application satisfies (a)
and (b); received on day 82, before early voting, it fails (a), because the voter does not
expect to be away on days 83–88. -/
theorem absence_earlier_can_hurt :
    let e : Election := { day := 100, date := ⟨2026, 11, 3⟩, evStart := 83, evEnd := 96 }
    let v : Voter := { submittedOn := 89, absentWhenSubmitted := true,
                       expectsAbsentElectionDay := true, awayFrom := 89, awayUntil := 100 }
    s82_001 e v = true ∧ s82_001 e { v with submittedOn := 82, absentWhenSubmitted := false } = false := by
  decide

/-- **(b) is stricter than (a).** A voter who expects to be away from day 90 through
election day satisfies (a) with an application received on day 89, but is home that day,
so (b) bars it; the same expected absence from day 83 qualifies with an application
received on day 82, before early voting starts. -/
theorem absence_b_bites :
    let e : Election := { day := 100, date := ⟨2026, 11, 3⟩, evStart := 83, evEnd := 96 }
    let v : Voter := { submittedOn := 89, expectsAbsentElectionDay := true,
                       awayFrom := 90, awayUntil := 100 }
    s82_001a e v = true ∧ eligible e v = false ∧
      eligible e { v with submittedOn := 82, awayFrom := 83 } = true := by decide

/-- § 82.001(b) restricts only the absence ground: the same voter, at home after early
voting starts, still qualifies if 65 on election day. -/
theorem b_restricts_only_absence :
    let e : Election := { day := 100, date := ⟨2026, 11, 3⟩, evStart := 83, evEnd := 96 }
    let v : Voter := { submittedOn := 89, expectsAbsentElectionDay := true,
                       awayFrom := 90, awayUntil := 100, birthDate := ⟨1961, 11, 3⟩ }
    s82_001 e v = false ∧ eligible e v = true := by decide

/-! ### Disability -/

-- A preventing condition qualifies under (a)(1) only with the (c) statement.
example : eligible { day := 100, date := ⟨2026, 11, 3⟩, evStart := 88 }
    { preventingCondition := true } = false := by decide
example : eligible { day := 100, date := ⟨2026, 11, 3⟩, evStart := 88 }
    { preventingCondition := true, agreedToStatement := true } = true := by decide

/-! ### Jail -/

/-- § 82.004(a)(1): a misdemeanor term ending on election day qualifies; one ending the
day before does not. -/
theorem misdemeanor_term_edge (e : Election) (v : Voter) (h : v.confinedInJail = true)
    (hd : 1 ≤ e.day) :
    s82_004a e { v with jailBasis := .misdemeanorSentence e.day } = true ∧
    s82_004a e { v with jailBasis := .misdemeanorSentence (e.day - 1) } = false := by
  simp [s82_004a, s82_004basis, h]
  omega

-- § 82.004(b): a jailed voter eligible under (a)(2) may vote in person only if the jail
-- authority permits.
example :
    let e : Election := { day := 100, date := ⟨2026, 11, 3⟩, evStart := 88 }
    let v : Voter := { confinedInJail := true, jailBasis := .pendingTrialBailDenied }
    s82_004b (s82_004a e v) false = false ∧ s82_004b (s82_004a e v) true = true := by decide

/-! ### The deadline -/

theorem backTo_le (c : Nat → Bool) : ∀ n k, backTo c n = some k → k ≤ n
  | 0, k, h => by
    simp only [backTo] at h
    split at h <;> simp_all
  | n + 1, k, h => by
    simp only [backTo] at h
    split at h
    · have := backTo_le c n k h
      omega
    · simp_all

theorem backTo_open (c : Nat → Bool) : ∀ n k, backTo c n = some k → c k = false
  | 0, k, h => by
    simp only [backTo] at h
    split at h <;> simp_all
  | n + 1, k, h => by
    simp only [backTo] at h
    split at h
    · exact backTo_open c n k h
    · simp_all

theorem backTo_latest (c : Nat → Bool) :
    ∀ n k, backTo c n = some k → ∀ j, k < j → j ≤ n → c j = true
  | 0, k, h, j, hkj, hjn => by omega
  | n + 1, k, h, j, hkj, hjn => by
    simp only [backTo] at h
    split at h
    · rename_i hc
      by_cases hj : j = n + 1
      · subst hj; exact hc
      · exact backTo_latest c n k h j hkj (by omega)
    · simp at h
      omega

theorem backTo_self (c : Nat → Bool) (n : Nat) (h : c n = false) : backTo c n = some n := by
  cases n <;> simp [backTo, h]

/-- After the roll-back of § 84.007(c), the last day is never later than the 11th day
before election day, is itself a business day, and is the latest business day on or
before the 11th day. -/
theorem lastDay_characterized (c : Nat → Bool) (e : Election) (k : Nat) (h11 : 11 ≤ e.day)
    (h : s84_007c_lastDay c e = some k) :
    k + 11 ≤ e.day ∧ c k = false ∧ ∀ j, k < j → j + 11 ≤ e.day → c j = true := by
  simp only [s84_007c_lastDay] at h
  refine ⟨?_, backTo_open c _ k h, fun j hkj hj => backTo_latest c _ k h j hkj (by omega)⟩
  have := backTo_le c _ k h
  omega

/-- No roll-back when the 11th day is open for business. -/
theorem no_rollback_on_business_day (c : Nat → Bool) (e : Election)
    (h : c (e.day - 11) = false) : s84_007c_lastDay c e = some (e.day - 11) :=
  backTo_self c _ h

/-- 12 noon on the last day is always in time, whenever the clerk's office closes. -/
theorem noon_always_in_time (c : Nat → Bool) (e : Election) (ys cob k : Nat)
    (h : s84_007c_lastDay c e = some k) (hy : ys ≤ k) :
    s84_007c c e ys cob { day := k, minute := noon } = true := by
  simp [s84_007c, h, hy]
  omega

/-- **§ 84.007(c) rolls back where § 1.006(a) would roll forward.** With election day on
a Tuesday (day 22) and the 11th day before it (Friday, day 11) a holiday, the last day
under (c) is Thursday, day 10; § 1.006(a) would give Monday, day 14. Not a conflict:
§ 1.006(a) yields "except as otherwise provided by this code", and (c) so provides. -/
theorem rollback_not_forward :
    let cal := weekCalendar [11]
    s84_007c_lastDay cal { day := 22, date := ⟨2026, 11, 3⟩, evStart := 10 } = some 10 ∧
    forwardTo cal 11 7 = some 14 := by decide

/-! ### The mailed copy of a fax or e-mail -/

theorem businessDaysBetween_mono (c : Nat → Bool) (a m m' : Nat) (h : m ≤ m') :
    businessDaysBetween c a m ≤ businessDaysBetween c a m' := by
  unfold businessDaysBetween
  obtain ⟨n, hn⟩ : ∃ n, m' - a - 1 = (m - a - 1) + n := ⟨(m' - a - 1) - (m - a - 1), by omega⟩
  rw [hn, ← List.range'_append_1, List.filter_append, List.length_append]
  omega

/-- A mailed copy that arrives earlier is never worse under (b-1). -/
theorem mailed_copy_earlier_never_worse (c : Nat → Bool) (t m m' : Nat) (h : m ≤ m')
    (h' : s84_007b1 c t m' = true) : s84_007b1 c t m = true := by
  simp only [s84_007b1, decide_eq_true_eq] at *
  have := businessDaysBetween_mono c t m m' h
  omega

-- A fax received on Thursday (day 3): business days after are Friday 4, Monday 7,
-- Tuesday 8, Wednesday 9. A mailed copy is in time on Wednesday, not on Thursday.
example : s84_007b1 (weekCalendar []) 3 9 = true := by decide
example : s84_007b1 (weekCalendar []) 3 10 = false := by decide

/-- **(b-1) and (c) do not say whether the mailed copy must also beat the deadline.** A
fax received at 9:00 on the last day (day 11, before a Tuesday election on day 22),
with the mailed copy received the next Monday (day 14, the first business day after):
timely if (c) is tested on the fax alone, untimely if the mailed copy must also arrive
by the last day. -/
theorem mailed_copy_readings_differ :
    let cal := weekCalendar []
    let e : Election := { day := 22, date := ⟨2026, 11, 3⟩, evStart := 10 }
    timely cal e 0 (17 * 60) (.fax true) { day := 11, minute := 9 * 60 } (some { day := 14 }) = true ∧
    timelyBothCopies cal e 0 (17 * 60) (.fax true) { day := 11, minute := 9 * 60 }
      (some { day := 14 }) = false := by decide

-- A fax with no mailed copy is never effective.
example : timely (weekCalendar []) { day := 22, date := ⟨2026, 11, 3⟩, evStart := 10 } 0 (17 * 60)
    (.fax true) { day := 5 } none = false := by decide
-- A mailed application received at 4:30 p.m. on the last day, office closing at 5:00, is in time;
-- at 5:01 it is late.
example : timely (weekCalendar []) { day := 22, date := ⟨2026, 11, 3⟩, evStart := 10 } 0 (17 * 60)
    .mail { day := 11, minute := 16 * 60 + 30 } none = true := by decide
example : timely (weekCalendar []) { day := 22, date := ⟨2026, 11, 3⟩, evStart := 10 } 0 (17 * 60)
    .mail { day := 11, minute := 17 * 60 + 1 } none = false := by decide

/-! ## 5. § 82.002 as of the day, and what a "physical condition" is

**The text before 1 September 2021** (in force from 1 September 1997; the words
H.B. 3920 struck): "(a) A qualified voter is eligible for early voting by mail
if the voter has a sickness or physical condition that prevents the voter from
appearing at the polling place on election day without a likelihood of needing
personal assistance or of injuring the voter's health. (b) Expected or likely
confinement for childbirth on election day is sufficient cause to entitle a
voter to vote under Subsection (a)." There was no statement to agree to.

**"Physical condition"** is not defined. *In re State* held that "a lack of
immunity to COVID-19 is not itself a 'physical condition'", reading "condition"
as "an abnormal or at least distinguishing state of being"; fear of a disease was
agreed not to be physical; "likelihood" means a probability. Two Justices,
concurring in the judgment, would have held that lack of immunity can be (Boyd)
or is (Bland) a physical condition, while still requiring a probable injury.
The fields below are facts about a voter, so that the reading is applied here
and not by whoever fills them in. -/

/-- A voter's state, as facts. -/
structure Health where
  /-- The voter has an illness. -/
  sickness : Bool := false
  /-- An ailment, injury, disorder or limitation of the voter's body that sets
  them apart from people generally (heart disease, a broken leg). -/
  bodilyAilment : Bool := false
  /-- No immunity to a contagious disease in general circulation. -/
  lacksImmunity : Bool := false
  /-- Fears catching a disease at the polling place. -/
  fearsInfection : Bool := false
  /-- **A finding of fact** (the voter decides it in the first place): appearing
  at the polling place on election day would probably injure the voter's health. -/
  probablyInjured : Bool := false
  /-- **A finding of fact:** the voter would probably need personal assistance
  to appear. -/
  probablyNeedsAssistance : Bool := false
  deriving DecidableEq, Repr

/-- "physical condition" as *In re State* read it: a distinguishing state of the
body. Lack of immunity alone is not one, and fear is not physical. -/
def physicalCondition (h : Health) : Bool := h.bodilyAilment

/-- The concurring reading (Boyd and Bland): lack of immunity can be one. -/
def physicalConditionBroad (h : Health) : Bool := h.bodilyAilment || h.lacksImmunity

/-- The (a)(1) fact, "a sickness or physical condition that prevents the voter
from appearing ... without a likelihood of needing personal assistance or of
injuring the voter's health", from the facts. -/
def preventingConditionOf (h : Health) : Bool :=
  (h.sickness || physicalCondition h) && (h.probablyNeedsAssistance || h.probablyInjured)

/-- The same on the concurring reading of "physical condition". -/
def preventingConditionBroad (h : Health) : Bool :=
  (h.sickness || physicalConditionBroad h) && (h.probablyNeedsAssistance || h.probablyInjured)

/-- The voter `v` with the (a)(1) fact read from `h`. -/
def withHealth (h : Health) (v : Voter) : Voter :=
  { v with preventingCondition := preventingConditionOf h }

/-- § 82.002 as in force on `d`: (a) with former (b) before 1 September 2021;
(a)(1) with (c), or (a)(2), since. `none` before 1 September 1997 (not modelled). -/
def s82_002On (d : Day) (e : Election) (v : Voter) : Option Bool :=
  if d < date 1997 9 1 then none
  else if d < date 2021 9 1 then some (s82_002a1 v || v.likelyConfinedElectionDay)
  else some ((s82_002a1 v && s82_002c v) || s82_002a2 e v)

/-- `eligible` under the text of § 82.002 in force on `d`. The other grounds it
reads (§§ 82.001, 82.003, 82.004) were last amended by 1997. -/
def eligibleOn (d : Day) (e : Election) (v : Voter) : Option Bool :=
  (s82_002On d e v).map fun s2 =>
    v.qualified && (s82_001 e v || s2 || s82_003 e v || s82_004a e v)

/-- From 1 September 2021, `eligibleOn` is `eligible`. -/
theorem eligibleOn_current (d : Day) (e : Election) (v : Voter) (h : date 2021 9 1 ≤ d) :
    eligibleOn d e v = some (eligible e v) := by
  have h1 : ¬ d < date 2021 9 1 := Nat.not_lt.mpr h
  have h2 : ¬ d < date 1997 9 1 := fun hd =>
    h1 (Nat.lt_trans hd (by decide : (date 1997 9 1).n < (date 2021 9 1).n))
  simp only [eligibleOn, s82_002On, ite_eq_right h1, ite_eq_right h2, Option.map_some, eligible,
    Bool.or_assoc]

/-- A voter whose only bodily fact is lack of immunity has no (a)(1) condition on
the Court's reading, however the likelihood is found; the concurring reading
gives one when injury is probable. -/
theorem lack_of_immunity_alone (injured help feared : Bool) :
    preventingConditionOf
        { lacksImmunity := true, probablyInjured := injured,
          probablyNeedsAssistance := help, fearsInfection := feared } = false ∧
    preventingConditionBroad { lacksImmunity := true, probablyInjured := true } = true :=
  ⟨rfl, rfl⟩

/-- Fear is in neither reading. -/
theorem fear_alone (p : Bool) :
    preventingConditionOf { fearsInfection := true, probablyInjured := p } = false ∧
    preventingConditionBroad { fearsInfection := true, probablyInjured := p } = false :=
  ⟨rfl, rfl⟩

-- A condition without a probability of injury or need for help is not enough.
example : preventingConditionOf { bodilyAilment := true } = false := by decide
-- Before 2021 no statement had to be agreed to; since, it must.
example :
    let e : Election := { day := 100, date := ⟨2020, 11, 3⟩, evStart := 88 }
    let v : Voter := { preventingCondition := true }
    eligibleOn (date 2020 11 3) e v = some true ∧ eligibleOn (date 2022 11 8) e v = some false := by
  decide
-- Former (b): likely confinement on election day itself qualified in 2020.
example :
    let e : Election := { day := 100, date := ⟨2020, 11, 3⟩, evStart := 88 }
    s82_002On (date 2020 11 3) e { likelyConfinedElectionDay := true } = some true := by decide

/-! ## 6. Who may send the application form: §§ 84.012, 84.0111, 84.0121, 276.016

§ 84.012 has the early voting clerk mail a form "to each applicant requesting
the clerk to send" one. Until S.B. 1 (2021) the code did not say whether an
official could send one unasked. *State v. Hollins* held that an early voting
clerk had no such authority, express or implied: "We hold that the Election Code
does not authorize an early-voting clerk to send an application to vote by mail
to a voter who has not requested one". From 2 December 2021 § 84.0111 forbids it
in words, "[e]xcept as provided by Subsection (c) or as otherwise authorized by
this code", and § 276.016 makes it a state jail felony. From 18 June 2023 §
84.0121 has a clerk with a website post the form there.

**Not modelled.** § 84.0111(b) (public funds used to help another person send
unrequested forms) and § 276.016(a)(1), (3), (4). -/

/-- One sending of an application form for an early voting ballot by mail. -/
structure Sending where
  /-- The sender is an officer or employee of the state or a political
  subdivision (an early voting clerk is), or a public or election official. -/
  official : Bool := true
  /-- The sender is the early voting clerk. -/
  earlyVotingClerk : Bool := true
  /-- The sender acts as a candidate for office or for a political party. -/
  asCandidateOrParty : Bool := false
  /-- The person it goes to asked for it. -/
  requested : Bool := false
  /-- The person it goes to is 65 or older on election day. -/
  recipientAtLeast65 : Bool := false
  /-- The sender knew what they were doing. (§ 276.016(a)) -/
  knowingly : Bool := true
  /-- The "distribution" is access to the form on a publicly accessible
  website. (§ 276.016(c)) -/
  byWebsite : Bool := false
  deriving DecidableEq, Repr

/-- What the words themselves say about sending on `d`: `some true`, the sender
must (§ 84.012; § 84.0121 for the clerk's website from 18 June 2023) or may
(§ 84.0111(c)); `some false`, forbidden (§ 84.0111(a), from 2 December 2021);
`none`, the code is silent. Access on a public website is not treated as sending
the form to a person. -/
def textOnSending (d : Day) (s : Sending) : Option Bool :=
  if s.earlyVotingClerk && s.requested then some true
  else if s.byWebsite then
    if s.earlyVotingClerk && date 2023 6 18 ≤ d then some true else none
  else if date 2021 12 2 ≤ d then
    if s.asCandidateOrParty then some true
    else if s.official && !s.requested then some false
    else none
  else none

/-- May the form be sent? Where the words are silent: an official may not without
a request (*Hollins*, for an early voting clerk, whose authority must be express
or necessarily implied; taken here to hold for other officials too), and a
private sender, party or candidate may (§ 84.013 contemplates it). Website
access is assumed to be outside *Hollins*, which spoke of sending. -/
def maySend (d : Day) (s : Sending) : Bool :=
  (textOnSending d s).getD (s.asCandidateOrParty || !s.official || s.requested || s.byWebsite)

/-- § 276.016(a)(2), from 2 December 2021: an official "distributes an
application to vote by mail to a person who did not request the application
unless the distribution is expressly authorized by another provision of this
code", "knowingly" and "while acting in an official capacity", subject to (c) (a
public website) and (e)(2) (acting as a candidate). A state jail felony ((b)).
The "unless" clause is carried by `requested` (§ 84.012) and by
`asCandidateOrParty` (§ 84.0111(c), which covers a party as well as a
candidate). -/
def s276_016a2 (d : Day) (s : Sending) : Bool :=
  date 2021 12 2 ≤ d && s.official && !s.asCandidateOrParty && s.knowingly
    && !s.requested && !s.byWebsite

/-- Before S.B. 1 the text is silent about an unrequested form; the answer
*Hollins* gave does not come from any words forbidding it. -/
theorem silent_before_sb1 :
    textOnSending (date 2020 8 25) {} = none ∧ maySend (date 2020 8 25) {} = false := by decide

/-- **What *Hollins* did not decide, the text now does.** The clerk's earlier
mailing to voters 65 and older was "not before us"; since S.B. 1 an unrequested
form to them is forbidden like any other. -/
theorem sb1_reaches_the_over_65_mailing :
    let s : Sending := { recipientAtLeast65 := true }
    textOnSending (date 2022 1 3) s = some false ∧ s276_016a2 (date 2022 1 3) s = true := by
  decide

/-- The mailing *Hollins* enjoined would now be a felony; a mailing on request, a
candidate's mailing and a website posting are not. -/
theorem hollins_plan_after_sb1 :
    s276_016a2 (date 2022 1 3) {} = true ∧
    s276_016a2 (date 2022 1 3) { requested := true } = false ∧
    s276_016a2 (date 2022 1 3) { asCandidateOrParty := true } = false ∧
    s276_016a2 (date 2022 1 3) { byWebsite := true } = false ∧
    s276_016a2 (date 2020 8 25) {} = false := by decide

/-- The clerk's website posting is required by words added in 2023, and was not
treated as sending before them. -/
theorem website_posting :
    textOnSending (date 2022 1 3) { byWebsite := true } = none ∧
    textOnSending (date 2024 1 3) { byWebsite := true } = some true ∧
    maySend (date 2024 1 3) { byWebsite := true } = true := by decide

/-- The sections whose amendments since 1997 the dated rules account for. -/
def versioned : List (Code × String) := [(.EL, "82.002")]

/-! ### Questions for case law -/

namespace CaseLaw

/-- `s82_002a1`, `Voter.preventingCondition`, `eligible`. -/
def transportationAssistance : OpenQuestion where
  sections := [(.EL, "82.002")]
  question := "Under § 82.002(a)(1) and (b)(1), does a voter whose only likelihood of \
    needing 'personal assistance' to appear at the polling place comes from lacking \
    transportation (needing a ride) have a qualifying physical condition, or is that \
    a 'lack of transportation' that is not sufficient cause? More generally, can \
    (b)(1) or (b)(3) defeat a voter who otherwise has an (a)(1) condition?"
  assumed := "The (a)(1) fact (`preventingCondition`) is found without counting lack \
    of transportation or a work requirement as the reason; given such a condition, \
    (b)(1) and (b)(3) never defeat it (`s82_002a1` does not read them)."

/-- `businessDaysBetween`, `s84_007b1`, `s84_007c_lastDay`. -/
def businessDayMeaning : OpenQuestion where
  sections := [(.EL, "84.007"), (.EL, "31.122")]
  question := "Is a 'business day' in § 84.007(b-1), and a 'regular business day' in \
    § 84.007(c), every day that is not a Saturday, Sunday, or legal state or national \
    holiday, or only a day on which the early voting clerk's office actually conducts \
    regular business (the meaning § 31.122(b) gives 'regular business day' for that \
    section only)?"
  assumed := "Every day that is not a Saturday, Sunday, or legal state or national \
    holiday (`businessDaysBetween`, `s84_007c_lastDay`)."

/-- `timely`, `timelyBothCopies`, `mailed_copy_readings_differ`. -/
def mailedCopyDeadline : OpenQuestion where
  sections := [(.EL, "84.007")]
  question := "When an application is faxed or e-mailed under § 84.007(b)(3)–(4) and \
    received by the § 84.007(c) deadline, must the mailed copy required by (b-1) also \
    be received by that deadline, or only within four business days after the \
    transmission?"
  assumed := "Only within four business days; the deadline is tested on the first \
    receipt (`timely`), not on both (`timelyBothCopies`)."

/-- `maySend`, for `recipientAtLeast65` and no request, before 2 December 2021. -/
def unsolicitedToThoseOver65 : OpenQuestion where
  sections := [(.EL, "84.012"), (.EL, "82.003")]
  question := "Before S.B. 1, could an early voting clerk send an unrequested application \
    to voters 65 or older, all of whom are eligible to vote by mail? Hollins stated its \
    holding for any voter who had not requested one, and also said the clerk's mailing to \
    voters 65 and older was not before the Court."
  assumed := "No: the holding's words reach every voter who has not requested one (`maySend`)."

theorem unsolicitedToThoseOver65_settled : Settled unsolicitedToThoseOver65 := sorry
theorem transportationAssistance_settled : Settled transportationAssistance := sorry
theorem businessDayMeaning_settled : Settled businessDayMeaning := sorry
theorem mailedCopyDeadline_settled : Settled mailedCopyDeadline := sorry

end CaseLaw

end TxLaw.Rules.EL.MailBallotEligibility
