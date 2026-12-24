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

Days are `Day`s; Core's calendar says which are Saturdays and Sundays, and a case
supplies the legal holidays (`Holidays`). Times of day are minutes after midnight.

Not modelled: what makes a "qualified voter" (§ 11.002, taken as a fact); the
other mail grounds (§ 82.007 address confidentiality, § 82.008 civil commitment);
the contents of the application (§ 84.002) beyond the (c) statement; personal
delivery (§ 84.008) and jail delivery (§ 84.009), except that § 84.008 uses the same
deadline; annual applications under § 86.0015; the e-mail address of § 84.007(e);
how § 85.001 fixes the first and last days of early voting (taken as facts; the
corpus prints two versions of § 85.001(a), 17th and 12th day before election day);
which days of that period have regular early voting hours (every day of it is
treated as having some), the hours left on the day an application is received, and
an expected absence in more than one stretch (one `Stretch` of days); whether the
voter was in fact absent on the day the application was submitted (a finding).

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.EL.MailBallotEligibility

/-! ## 1. Types -/

/-- The election. -/
structure Election where
  /-- Election day (§§ 82.001–82.004, 84.007(c)). -/
  day : Day
  /-- "The first day of the period for early voting by personal appearance"
  (§ 82.001(b)), as fixed by § 85.001. -/
  evStart : Day
  /-- The last day of that period (§ 82.001(a), "remaining after"), as fixed by § 85.001. -/
  evEnd : Day
  deriving DecidableEq, Repr

/-- The days `first` through `last`, both included. -/
structure Stretch where
  first : Day
  last : Day
  deriving DecidableEq, Repr

def Stretch.covers (s : Stretch) (d : Day) : Bool := s.first ≤ d && d ≤ s.last

/-- Why a jailed voter is confined, for § 82.004(a). -/
inductive JailBasis where
  /-- (a)(1): serving a misdemeanor sentence for a term that ends on this day. -/
  | misdemeanorSentence (endsOn : Day)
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
  "submitted" (§ 84.007(d)); used by §§ 82.001 and 82.004. The default, day 0,
  is before any election. -/
  submittedOn : Day := ⟨0⟩
  /-- § 82.001(a): the days on which the voter "expects to be absent from the
  county of the voter's residence", if any. -/
  expectedAbsence : Option Stretch := none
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
  expectedBirth : Option Day := none
  /-- § 82.003: date of birth. -/
  born : Day := date 2000 1 1
  /-- § 82.004(a): confined in jail at the time the application is submitted. (`s82_004b`
  reads it as of the time the voter would vote in person.) -/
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
  day : Day
  minute : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 82.001: absence from the county -/

/-- The first day of early voting "remaining after" an application received on
`v.submittedOn`. **Simplification:** whole days after the day of receipt; any regular
hours left on the day of receipt itself are not tested. -/
def remainingFrom (e : Election) (v : Voter) : Day := ⟨max (v.submittedOn.n + 1) e.evStart.n⟩

/-- § 82.001(a), election-day part: "expects to be absent from the county ... on
election day". -/
def s82_001a_day (e : Election) (v : Voter) : Bool := v.expectedAbsence.any (·.covers e.day)

/-- § 82.001(a), early voting part: absent "during the regular hours for conducting early
voting at the main early voting polling place for that part of the period for early
voting by personal appearance remaining after the voter's early voting ballot application
is submitted". Vacuous when no part remains. -/
def s82_001a_rest (e : Election) (v : Voter) : Bool :=
  e.evEnd < remainingFrom e v ||
    v.expectedAbsence.any fun s => s.first ≤ remainingFrom e v && e.evEnd ≤ s.last

/-- § 82.001(a): "expects to be absent from the county ... on election day and during
the regular hours for conducting early voting ... for that part of the period ...
remaining after the ... application is submitted". -/
def s82_001a (e : Election) (v : Voter) : Bool := s82_001a_day e v && s82_001a_rest e v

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
  | some b => e.day ≤ b.plus threeWeeks && b ≤ e.day.plus threeWeeks
  | none => false

/-! ### § 82.003: age

The voter turns 65 on the day Core's `plusYears` gives. EL § 1.003(a) applies the
Code Construction Act: a "year" is "12 consecutive months" (GV § 311.005(12)), and a
period of months counted from a day "ends on the same numerical day in the concluding
month ..., unless there are not that many days in the concluding month, in which case
the period ends on the last day of that month" (GV § 311.014(c)). So 780 months from a
birth date ends on the same month and day, except that February 29 becomes February 28
in a common year. (GV § 311.005 yields where "the statute or context ... requires a
different definition"; nothing in § 82.003 does.) -/

/-- § 82.003: "65 years of age or older on election day". -/
def s82_003 (e : Election) (v : Voter) : Bool := plusYears v.born 65 ≤ e.day

example : plusYears (date 1960 2 29) 65 = date 2025 2 28 ∧
    plusYears (date 1961 11 3) 65 = date 2026 11 3 := by decide

/-- The reading GV § 311.014(c) rejects, for contrast only: the same month and day 65
years on, so that a February 29 birthday, having no date in a common year, reaches 65 only
after February 28 (in effect March 1). So this one compares year, month and day, not
`plusYears`. See `leap_day_construction_matters`. -/
def s82_003_sameDay (e : Election) (v : Voter) : Bool :=
  (Date.mk ((Date.ofDay v.born).year + 65) (Date.ofDay v.born).month (Date.ofDay v.born).day).le
    (Date.ofDay e.day)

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

/-- § 82.004(b): "A voter confined in jail who is eligible for early voting is not entitled
to vote by personal appearance unless the authority in charge of the jail, in the
authority's discretion, permits the voter to do so." `true` means (b) does not bar voting
by personal appearance.

**A choice:** "eligible for early voting" is not limited to the four situations of (a),
which (b) does not mention. Every qualified voter is eligible for early voting by personal
appearance (§ 82.005), so (b) reaches every qualified voter confined in jail, whatever
`jailBasis` (`CaseLaw.jailedPersonalAppearance`). -/
def s82_004b (v : Voter) (jailPermits : Bool) : Bool :=
  !(v.confinedInJail && v.qualified) || jailPermits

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

/-- A day that is a Saturday, Sunday or legal state or national holiday, the last two
as defined for this code by EL § 1.006(f) and supplied by a case as `holiday`.
**A choice:** a "business day" (b-1) and a "regular business day" (c) are taken to be
any other day (Core's `isBusinessDay`); neither phrase is defined for § 84.007 (EL
§ 31.122(b) defines "regular business day" only "in this section", as a day the main
business office is regularly open). -/
def closed (holiday : Holidays) (d : Day) : Bool := !isBusinessDay holiday d

/-- § 84.007(b-1): the mailed copy must be "received ... not later than the fourth
business day after the transmission ... is received". Received on day `m` after a fax
or e-mail received on day `t`: in time exactly when fewer than four business days lie
strictly between them (after `t`, up to the day before `m`). -/
def s84_007b1 (holiday : Holidays) (t m : Day) : Bool :=
  businessDaysBetween holiday t (m.minus 1) < 4

/-- The latest day on or before `d` that is not `closed`, looking at most `fuel` days
back; `none` if there is none. Core rolls only forward (`Day.rollPast`). -/
def backTo (closed : Day → Bool) (d : Day) : (fuel : Nat := 31) → Option Day
  | 0 => none
  | k + 1 => if closed d then backTo closed (d.minus 1) k else some d

/-- § 84.007(c): the last day is "the 11th day before election day unless that day is a
Saturday, Sunday, or legal state or national holiday, in which case the last day is the
first preceding regular business day". -/
def s84_007c_lastDay (holiday : Holidays) (e : Election) : Option Day :=
  backTo (closed holiday) (e.day.minus 11)

/-- 12 noon, in minutes after midnight. -/
def noon : Nat := 12 * 60

/-- § 84.007(c): "not later than the close of regular business in the early voting
clerk's office or 12 noon, whichever is later", on the last day. `yearStart` is the
first day of "the year of the election". -/
def s84_007c (holiday : Holidays) (e : Election) (yearStart : Day) (closeOfBusiness : Nat)
    (r : Receipt) : Bool :=
  match s84_007c_lastDay holiday e with
  | some k => yearStart ≤ r.day && (r.day < k || (r.day == k && r.minute ≤ max closeOfBusiness noon))
  | none => false

/-- §§ 84.007(b)–(d), reading (c) against the first receipt only: the application is
"submitted" when the clerk receives it ((d)), so the deadline of (c) is tested against
that receipt, and a fax or e-mail is then made effective by a mailed copy received within
(b-1)'s four business days, even after the last day. **A choice**; see
`mailed_copy_readings_differ` and `timelyBothCopies`. -/
def timely (holiday : Holidays) (e : Election) (yearStart : Day) (closeOfBusiness : Nat)
    (m : Method) (first : Receipt) (mailedCopy : Option Receipt) : Bool :=
  s84_007b m && s84_007c holiday e yearStart closeOfBusiness first &&
    (!needsMailedCopy m ||
      match mailedCopy with
      | some c => s84_007b1 holiday first.day c.day
      | none => false)

/-- The other reading: the mailed copy is itself "an application" that "must be
submitted" by the deadline of (c). -/
def timelyBothCopies (holiday : Holidays) (e : Election) (yearStart : Day) (closeOfBusiness : Nat)
    (m : Method) (first : Receipt) (mailedCopy : Option Receipt) : Bool :=
  timely holiday e yearStart closeOfBusiness m first mailedCopy &&
    (!needsMailedCopy m ||
      match mailedCopy with
      | some c => s84_007c holiday e yearStart closeOfBusiness c
      | none => false)

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.EL, "82.001"), (.EL, "82.002"), (.EL, "82.003"), (.EL, "82.004"), (.EL, "84.007"),
   (.EL, "84.002"), (.EL, "84.008"), (.EL, "84.009"), (.EL, "86.0015"), (.EL, "85.001"),
   (.EL, "1.006"), (.EL, "11.002"), (.EL, "82.005"), (.EL, "82.007"), (.EL, "82.008"),
   (.EL, "1.003"), (.EL, "31.122"), (.GV, "311.005"), (.GV, "311.014"),
   (.EL, "84.012"), (.EL, "84.0111"), (.EL, "84.0121"), (.EL, "84.013"), (.EL, "276.016"), (.EL, "1.010"),
   (.EL, "83.001"), (.EL, "1.005")]

#guard citesExist cites

/-- Election day, Tuesday 3 November 2026, with early voting from Monday
19 October through Friday 30 October, under the prior text of § 85.001(a) (before
S.B. 2753, 2025): the 17th through the fourth day before. The 17th day before is
a Saturday, so § 85.001(c) begins the period on the next regular business day
(`EarlyVotingPeriod.versions_differ`, which also gives the amended text's dates). -/
def nov2026 : Election := { day := date 2026 11 3, evStart := date 2026 10 19, evEnd := date 2026 10 30 }

/-! ### Age -/

/-- § 82.003 on years, months and days: the 65th birthday, rolled back by GV
§ 311.014(c) where it must be, is on or before election day. -/
theorem s82_003_eq (e : Election) (v : Voter) :
    s82_003 e v = ((Date.ofDay v.born).plusYears 65).le (Date.ofDay e.day) := by
  obtain ⟨hv, hn, hx⟩ := Date.ofDay_spec v.born
  obtain ⟨hv', hn', hx'⟩ := Date.ofDay_spec e.day
  have hb := (Date.valid_iff _).1 hv
  have hp : (Date.ofDay v.born).plusYears 65 = (Date.ofDay v.born).plusMonths (12 * 65) :=
    Date.plusYears_eq_plusMonths 65 ⟨hb.1, hb.2.1⟩
  have hpv : ((Date.ofDay v.born).plusYears 65).valid = true :=
    hp ▸ Date.plusMonths_valid _ hb.2.2.1
  have hd : plusYears v.born 65 = ((Date.ofDay v.born).plusYears 65).toDay := by
    rw [hp]; exact plusMonths_eq v.born _
  have h := Date.toDay_le_iff hpv hv' (Or.inl (by simp only [Date.plusYears]; omega)) hn'
  rw [hx', ← hd] at h
  rw [Bool.eq_iff_iff, s82_003, decide_eq_true_eq]
  exact h

/-- A voter who turns 65 on election day qualifies under § 82.003. (For a February 29
birthday in a common year the hypothesis names a date that does not exist, and this
still holds because February 28 comes first.) -/
theorem turns_65_on_election_day (e : Election) (v : Voter)
    (h : e.day.ymd = (v.born.ymd.1 + 65, v.born.ymd.2.1, v.born.ymd.2.2)) :
    s82_003 e v = true := by
  rw [s82_003_eq, Date.le_iff]
  simp [Date.ofDay, Date.plusYears, h, Nat.min_le_left]

/-- One day short is not enough: on the day before the 65th birthday the voter is not yet
65. February 29 birthdays are excluded (they are handled by the roll-back to February 28
and by `leap_day_construction_matters`), and the birthday must be on day 2 or later of its
month so that the day before is a date in the same month. -/
theorem one_day_short (e : Election) (v : Voter)
    (h : e.day.ymd = (v.born.ymd.1 + 65, v.born.ymd.2.1, v.born.ymd.2.2 - 1))
    (hd : 2 ≤ v.born.ymd.2.2) (hl : ¬ (v.born.ymd.2.1 = 2 ∧ v.born.ymd.2.2 = 29)) :
    s82_003 e v = false := by
  have hb := (Date.valid_iff _).1 (Date.ofDay_spec v.born).1
  rw [s82_003_eq, Bool.eq_false_iff, ne_eq, Date.le_iff]
  simp only [Date.ofDay, Date.plusYears, h] at hb ⊢
  have f1 := daysInMonth_feb v.born.ymd.1
  have f2 := daysInMonth_feb (v.born.ymd.1 + 65)
  rcases Date.month_cases hb.1 hb.2.1 with hm | hm | hm | hm | hm | hm | hm | hm | hm | hm | hm | hm <;>
    simp [hm, daysInMonth_table] at hb hl f1 f2 ⊢ <;> omega

/-- An older voter (born on or before a qualifying voter) also qualifies. -/
theorem age_monotone (e : Election) (v w : Voter)
    (hold : w.born ≤ v.born) (hv : s82_003 e v = true) :
    s82_003 e w = true := by
  have h := plusYears_mono (Nat.le_refl 65) hold
  simp only [s82_003, decide_eq_true_eq, Day.le_def] at *
  omega

/-- A real February 29 birthday falls in a leap year, and 65 years later is never a leap
year (65 is odd), so § 82.003 always rolls such a birthday back to February 28. -/
theorem leap_birth_never_leap_at_65 (y : Nat) (h : isLeapYear y = true) :
    isLeapYear (y + 65) = false := by
  simp only [isLeapYear, Bool.and_eq_true, beq_iff_eq] at *
  have : (y + 65) % 4 ≠ 0 := by omega
  simp [this]

/-- **GV § 311.014(c) decides the leap-day birthday.** Born February 29, 1960, the voter
is 65 on February 28, 2025 under § 82.003 as construed (`s82_003`); under the rejected
same-day reading (`s82_003_sameDay`) the voter would not be. -/
theorem leap_day_construction_matters :
    let e : Election := { day := date 2025 2 28, evStart := date 2025 2 11, evEnd := date 2025 2 24 }
    let v : Voter := { born := date 1960 2 29 }
    s82_003 e v = true ∧ s82_003_sameDay e v = false := by decide

/-- **The age is reckoned on election day.** Born 4 November 1961, the voter is 64 on
3 November 2026 and does not qualify; born a day earlier, the voter is 65 and does. -/
example : s82_003 nov2026 { born := date 1961 11 4 } = false ∧
    s82_003 nov2026 { born := date 1961 11 3 } = true := by decide

/-! ### Childbirth -/

/-- A sanity check on the encoding of § 82.002(a)(2): expecting to give birth `k` days
before election day qualifies exactly when `k` days after does. (This follows from the
encoding, not from how the 21st day is counted.) -/
theorem birth_window_symmetric (e : Election) (v : Voter) (k : Nat) (hk : k ≤ e.day.n) :
    s82_002a2 e { v with expectedBirth := some (e.day.minus k) } =
      s82_002a2 e { v with expectedBirth := some (e.day.plus k) } := by
  simp only [s82_002a2, threeWeeks, Day.plus, Day.minus, Day.le_def]
  by_cases h : k ≤ 21
  · have h1 : e.day.n ≤ e.day.n - k + 21 := by omega
    have h2 : e.day.n - k ≤ e.day.n + 21 := by omega
    have h3 : e.day.n ≤ e.day.n + k + 21 := by omega
    have h4 : e.day.n + k ≤ e.day.n + 21 := by omega
    simp [h1, h2, h3, h4]
  · have h1 : ¬ e.day.n ≤ e.day.n - k + 21 := by omega
    have h4 : ¬ e.day.n + k ≤ e.day.n + 21 := by omega
    simp [h1, h4]

-- Under GV § 311.014(a) the 21st day after election day (3 November 2026) is inside the
-- window; the 22nd is not. Likewise before.
example : s82_002a2 nov2026 { expectedBirth := some (date 2026 11 24) } = true := by decide
example : s82_002a2 nov2026 { expectedBirth := some (date 2026 11 25) } = false := by decide
example : s82_002a2 nov2026 { expectedBirth := some (date 2026 10 13) } = true := by decide
example : s82_002a2 nov2026 { expectedBirth := some (date 2026 10 12) } = false := by decide

/-! ### Absence -/

/-- Under (a) alone, a later application asks about a shorter part of early voting, so
an absent voter who qualifies under (a) still does if the application arrives later. -/
theorem absence_a_later_no_harder (e : Election) (v : Voter) (d : Day) (hd : v.submittedOn ≤ d)
    (h : s82_001a e v = true) : s82_001a e { v with submittedOn := d } = true := by
  have hd' : v.submittedOn.n ≤ d.n := hd
  have hm : (remainingFrom e v).n ≤ (remainingFrom e { v with submittedOn := d }).n := by
    simp only [remainingFrom]
    omega
  simp only [s82_001a, s82_001a_day, s82_001a_rest, Bool.and_eq_true, Bool.or_eq_true,
    decide_eq_true_eq] at *
  obtain ⟨he, hr | hr⟩ := h
  · exact ⟨he, Or.inl (Nat.lt_of_lt_of_le hr hm)⟩
  · refine ⟨he, Or.inr ?_⟩
    cases hs : v.expectedAbsence with
    | none => simp [hs] at hr
    | some s =>
      simp only [hs, Option.any_some, Bool.and_eq_true, decide_eq_true_eq, Day.le_def] at hr ⊢
      exact ⟨Nat.le_trans hr.1 hm, hr.2⟩

/-- **The election-day absence is part of the test.** Away 17 October through
2 November, back home on election day: (a) fails, though the voter is away for all
the early voting that remains. Away through election day, it holds. -/
example :
    let v : Voter := { submittedOn := date 2026 10 16,
                       expectedAbsence := some ⟨date 2026 10 17, date 2026 11 2⟩ }
    s82_001a_rest nov2026 v = true ∧ s82_001a nov2026 v = false ∧
      s82_001a nov2026 { v with expectedAbsence := some ⟨date 2026 10 17, date 2026 11 3⟩ } = true := by
  decide

/-- **Applying earlier can hurt under (a).** Early voting runs from 19 to 30 October,
election day is 3 November. The voter is home 19–22 October and away from 23 October
through election day. Received on 23 October while the voter is away, the application
satisfies (a) and (b); received on 16 October, before early voting, it fails (a), because
the voter does not expect to be away on 19–22 October. -/
theorem absence_earlier_can_hurt :
    let v : Voter := { submittedOn := date 2026 10 23, absentWhenSubmitted := true,
                       expectedAbsence := some ⟨date 2026 10 23, date 2026 11 3⟩ }
    s82_001 nov2026 v = true ∧
      s82_001 nov2026 { v with submittedOn := date 2026 10 16, absentWhenSubmitted := false } = false := by
  decide

/-- **(b) is stricter than (a).** A voter who expects to be away from 24 October through
election day satisfies (a) with an application received on 23 October, but is home that
day, so (b) bars it; the same expected absence from 17 October qualifies with an
application received on 16 October, before early voting starts. -/
theorem absence_b_bites :
    let v : Voter := { submittedOn := date 2026 10 23,
                       expectedAbsence := some ⟨date 2026 10 24, date 2026 11 3⟩ }
    s82_001a nov2026 v = true ∧ eligible nov2026 v = false ∧
      eligible nov2026 { v with submittedOn := date 2026 10 16,
                                 expectedAbsence := some ⟨date 2026 10 17, date 2026 11 3⟩ } = true := by
  decide

/-- § 82.001(b) restricts only the absence ground: the same voter, at home after early
voting starts, still qualifies if 65 on election day. -/
theorem b_restricts_only_absence :
    let v : Voter := { submittedOn := date 2026 10 23,
                       expectedAbsence := some ⟨date 2026 10 24, date 2026 11 3⟩,
                       born := date 1961 11 3 }
    s82_001 nov2026 v = false ∧ eligible nov2026 v = true := by decide

-- An application received on 17 or 18 October 2026 precedes early voting, which § 85.001(c)
-- opens on the 19th: (b) does not apply, and (a) asks only about the 19th on.
example :
    let v : Voter := { submittedOn := date 2026 10 17,
                       expectedAbsence := some ⟨date 2026 10 19, date 2026 11 3⟩ }
    s82_001 nov2026 v = true := by decide

/-! ### Disability -/

-- A preventing condition qualifies under (a)(1) only with the (c) statement.
example : eligible nov2026 { preventingCondition := true } = false := by decide
example : eligible nov2026 { preventingCondition := true, agreedToStatement := true } = true := by decide

/-! ### Jail -/

/-- § 82.004(a)(1): a misdemeanor term ending on election day qualifies; one ending the
day before does not. -/
theorem misdemeanor_term_edge (e : Election) (v : Voter) (h : v.confinedInJail = true)
    (hd : 1 ≤ e.day.n) :
    s82_004a e { v with jailBasis := .misdemeanorSentence e.day } = true ∧
    s82_004a e { v with jailBasis := .misdemeanorSentence (e.day.minus 1) } = false := by
  simp [s82_004a, s82_004basis, h, Day.minus, Day.le_def]
  omega

-- § 82.004(b): a jailed voter eligible under (a)(2) may vote in person only if the jail
-- authority permits.
example :
    let v : Voter := { confinedInJail := true, jailBasis := .pendingTrialBailDenied }
    s82_004b v false = false ∧ s82_004b v true = true := by
  decide

-- So may a jailed voter outside (a), here on a bailable offense with release likely, who
-- is eligible for early voting by age and by § 82.005. A voter not in jail needs no leave.
example :
    let v : Voter := { confinedInJail := true, jailBasis := .bailableOffense false,
                       born := date 1950 1 1 }
    s82_004a nov2026 v = false ∧ eligible nov2026 v = true ∧ s82_004b v false = false ∧
      s82_004b { v with confinedInJail := false } false = true := by
  decide

/-! ### The deadline -/

theorem backTo_le (c : Day → Bool) : ∀ (fuel : Nat) (d k : Day), backTo c d fuel = some k → k ≤ d
  | 0, d, k, h => by simp [backTo] at h
  | f + 1, d, k, h => by
    simp only [backTo] at h
    split at h
    · have := backTo_le c f _ k h
      simp only [Day.le_def, Day.minus] at *
      omega
    · cases h
      exact Nat.le_refl _

theorem backTo_open (c : Day → Bool) : ∀ (fuel : Nat) (d k : Day), backTo c d fuel = some k → c k = false
  | 0, d, k, h => by simp [backTo] at h
  | f + 1, d, k, h => by
    simp only [backTo] at h
    split at h
    · exact backTo_open c f _ k h
    · cases h
      simp_all

theorem backTo_latest (c : Day → Bool) :
    ∀ (fuel : Nat) (d k : Day), backTo c d fuel = some k → ∀ j : Day, k < j → j ≤ d → c j = true
  | 0, d, k, h, _, _, _ => by simp [backTo] at h
  | f + 1, d, k, h, j, hkj, hjd => by
    simp only [backTo] at h
    split at h
    · rename_i hc
      by_cases hj : j = d
      · subst hj; exact hc
      · have hn : j.n ≠ d.n := fun e => hj (by cases j; cases d; simp_all)
        exact backTo_latest c f _ k h j hkj (by simp only [Day.le_def, Day.lt_def, Day.minus] at *; omega)
    · cases h
      simp only [Day.le_def, Day.lt_def] at *
      omega

theorem backTo_self (c : Day → Bool) (d : Day) (f : Nat) (h : c d = false) :
    backTo c d (f + 1) = some d := by
  simp [backTo, h]

/-- After the roll-back of § 84.007(c), the last day is never later than the 11th day
before election day, is itself a business day, and is the latest business day on or
before the 11th day. -/
theorem lastDay_characterized (hol : Holidays) (e : Election) (k : Day) (h11 : 11 ≤ e.day.n)
    (h : s84_007c_lastDay hol e = some k) :
    k.plus 11 ≤ e.day ∧ isBusinessDay hol k = true ∧
      ∀ j : Day, k < j → j.plus 11 ≤ e.day → isBusinessDay hol j = false := by
  simp only [s84_007c_lastDay] at h
  refine ⟨?_, ?_, fun j hkj hj => ?_⟩
  · have := backTo_le _ _ _ k h
    simp only [Day.le_def, Day.plus, Day.minus] at *
    omega
  · simpa [closed] using backTo_open _ _ _ k h
  · have := backTo_latest _ _ _ k h j hkj (by simp only [Day.le_def, Day.plus, Day.minus] at *; omega)
    simpa [closed] using this

/-- No roll-back when the 11th day is open for business. -/
theorem no_rollback_on_business_day (hol : Holidays) (e : Election)
    (h : isBusinessDay hol (e.day.minus 11) = true) :
    s84_007c_lastDay hol e = some (e.day.minus 11) :=
  backTo_self _ _ 30 (by simp [closed, h])

/-- 12 noon on the last day is always in time, whenever the clerk's office closes. -/
theorem noon_always_in_time (hol : Holidays) (e : Election) (ys : Day) (cob : Nat) (k : Day)
    (h : s84_007c_lastDay hol e = some k) (hy : ys ≤ k) :
    s84_007c hol e ys cob { day := k, minute := noon } = true := by
  simp [s84_007c, h, hy]
  omega

/-- **§ 84.007(c) rolls back where § 1.006(a) would roll forward.** With election day on
Tuesday 3 November 2026 and the 11th day before it, Friday 23 October, a holiday, the last
day under (c) is Thursday 22 October; § 1.006(a)'s "next regular business day" (Core's
`Day.rollPast`) would give Monday 26 October. Not a conflict: § 1.006(a) yields "except as
otherwise provided by this code", and (c) so provides. -/
theorem rollback_not_forward :
    let hol : Holidays := fun d => d == date 2026 10 23
    (date 2026 10 23).weekday = 4 ∧
    s84_007c_lastDay hol nov2026 = some (date 2026 10 22) ∧
    (date 2026 10 23).rollPast (closed hol) = date 2026 10 26 := by decide

/-! ### The mailed copy of a fax or e-mail -/

/-- Core's `businessDaysBetween` never falls as the later day moves later. -/
theorem businessDaysBetween_mono (hol : Holidays) (a b b' : Day) (h : b ≤ b') :
    businessDaysBetween hol a b ≤ businessDaysBetween hol a b' := by
  have h' : b.n ≤ b'.n := h
  unfold businessDaysBetween daysBetween
  obtain ⟨n, hn⟩ : ∃ n, b'.n - a.n = (b.n - a.n) + n := ⟨(b'.n - a.n) - (b.n - a.n), by omega⟩
  rw [hn, List.range_add, List.filter_append, List.length_append]
  omega

/-- A mailed copy that arrives earlier is never worse under (b-1). -/
theorem mailed_copy_earlier_never_worse (hol : Holidays) (t m m' : Day) (h : m ≤ m')
    (h' : s84_007b1 hol t m' = true) : s84_007b1 hol t m = true := by
  simp only [s84_007b1, decide_eq_true_eq] at *
  have := businessDaysBetween_mono hol t (m.minus 1) (m'.minus 1)
    (by simp only [Day.le_def, Day.minus] at *; omega)
  omega

-- A fax received on Thursday 22 October 2026: the business days after are Friday 23,
-- Monday 26, Tuesday 27, Wednesday 28. A mailed copy is in time on Wednesday, not on Thursday.
example : s84_007b1 noHolidays (date 2026 10 22) (date 2026 10 28) = true := by decide
example : s84_007b1 noHolidays (date 2026 10 22) (date 2026 10 29) = false := by decide

/-- **(b-1) and (c) do not say whether the mailed copy must also beat the deadline.** A
fax received at 9:00 on the last day (Friday 23 October 2026, before the Tuesday
3 November election), with the mailed copy received the next Monday (26 October, the
first business day after): timely if (c) is tested on the fax alone, untimely if the
mailed copy must also arrive by the last day. -/
theorem mailed_copy_readings_differ :
    timely noHolidays nov2026 (date 2026 1 1) (17 * 60) (.fax true)
      { day := date 2026 10 23, minute := 9 * 60 } (some { day := date 2026 10 26 }) = true ∧
    timelyBothCopies noHolidays nov2026 (date 2026 1 1) (17 * 60) (.fax true)
      { day := date 2026 10 23, minute := 9 * 60 } (some { day := date 2026 10 26 }) = false := by
  decide

-- A fax with no mailed copy is never effective.
example : timely noHolidays nov2026 (date 2026 1 1) (17 * 60)
    (.fax true) { day := date 2026 10 9 } none = false := by decide
-- A mailed application received at 4:30 p.m. on the last day, office closing at 5:00, is in time;
-- at 5:01 it is late.
example : timely noHolidays nov2026 (date 2026 1 1) (17 * 60)
    .mail { day := date 2026 10 23, minute := 16 * 60 + 30 } none = true := by decide
example : timely noHolidays nov2026 (date 2026 1 1) (17 * 60)
    .mail { day := date 2026 10 23, minute := 17 * 60 + 1 } none = false := by decide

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

/-- The texts of § 82.002 modelled. -/
inductive Version where
  /-- In force from 1 September 1997: (a), and former (b) on childbirth. -/
  | v1997
  /-- H.B. 3920, from 1 September 2021: (a)(1) with (c), and (a)(2). -/
  | hb3920
  deriving DecidableEq, Repr

/-- The day each text took effect. -/
def Version.since : Version → Day
  | .v1997 => date 1997 9 1
  | .hb3920 => date 2021 9 1

/-- The text of § 82.002 in force on `d`; `none` before 1 September 1997 (not modelled). -/
def versionOn (d : Day) : Option Version := inForceOn Version.since [.v1997, .hb3920] d

/-- § 82.002 as in force on `d`: (a) with former (b) before 1 September 2021;
(a)(1) with (c), or (a)(2), since. `none` before 1 September 1997 (not modelled). -/
def s82_002On (d : Day) (e : Election) (v : Voter) : Option Bool :=
  (versionOn d).map fun
    | .v1997 => s82_002a1 v || v.likelyConfinedElectionDay
    | .hb3920 => (s82_002a1 v && s82_002c v) || s82_002a2 e v

/-- `eligible` under the text of § 82.002 in force on `d`. The other grounds it
reads (§§ 82.001, 82.003, 82.004) were last amended by 1997. -/
def eligibleOn (d : Day) (e : Election) (v : Voter) : Option Bool :=
  (s82_002On d e v).map fun s2 =>
    v.qualified && (s82_001 e v || s2 || s82_003 e v || s82_004a e v)

example : versionOn (date 1997 8 31) = none ∧ versionOn (date 1997 9 1) = some .v1997 ∧
    versionOn (date 2021 8 31) = some .v1997 ∧ versionOn (date 2021 9 1) = some .hb3920 := by
  decide

/-- From 1 September 2021, `eligibleOn` is `eligible`. -/
theorem eligibleOn_current (d : Day) (e : Election) (v : Voter) (h : date 2021 9 1 ≤ d) :
    eligibleOn d e v = some (eligible e v) := by
  have h2 : date 1997 9 1 ≤ d :=
    Nat.le_trans (by decide : (date 1997 9 1).n ≤ (date 2021 9 1).n) h
  have hv : versionOn d = some .hb3920 := by
    simp only [versionOn, inForceOn, List.foldl, Version.since, h, h2, ite_true]
    decide
  simp only [eligibleOn, s82_002On, hv, Option.map_some, eligible, Bool.or_assoc]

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
    let e : Election := { day := date 2020 11 3, evStart := date 2020 10 13, evEnd := date 2020 10 30 }
    let v : Voter := { preventingCondition := true }
    eligibleOn (date 2020 11 3) e v = some true ∧ eligibleOn (date 2022 11 8) e v = some false := by
  decide
-- Former (b): likely confinement on election day itself qualified in 2020.
example :
    let e : Election := { day := date 2020 11 3, evStart := date 2020 10 13, evEnd := date 2020 10 30 }
    s82_002On (date 2020 11 3) e { likelyConfinedElectionDay := true } = some true := by decide

/-! ## 6. Who may send the application form: §§ 84.012, 84.0111, 84.0121, 276.016

§ 84.012 has the early voting clerk mail a form "to each applicant requesting
the clerk to send" one. Until S.B. 1 (2021) the code did not say whether an
official could send one unasked. *State v. Hollins* held that an early voting
clerk had no such authority, express or implied: "We hold that the Election Code
does not authorize an early-voting clerk to send an application to vote by mail
to a voter who has not requested one". From 2 December 2021 § 84.0111 forbids it
in words, "[e]xcept as provided by Subsection (c) or as otherwise authorized by
this code", and § 276.016 makes it a state jail felony for a public official or
election official acting in an official capacity. From 18 June 2023 §
84.0121 has a clerk with a website post the form there.

**Not modelled.** § 84.0111(b) (public funds used to help another person send
unrequested forms) and § 276.016(a)(1), (3), (4). -/

/-- Who sends the form. -/
inductive Sender where
  /-- The early voting clerk (§§ 84.012, 84.0121), an officer of a political subdivision. -/
  | earlyVotingClerk
  /-- Another "public official or election official" (§ 276.016(a); "election official"
  as § 1.005(4-a) lists them), taken here to be an "officer or employee" under
  § 84.0111(a) too. (§ 1.005(4-a)(V)–(W) also lists party chairs, who may be neither;
  one distributing for the party is `asCandidateOrParty`.) -/
  | otherOfficial
  /-- An "officer or employee of this state or of a political subdivision of this state"
  (§ 84.0111(a)) who is neither a public official nor an election official. -/
  | otherEmployee
  /-- Anyone else: a private person or organization. -/
  | privatePerson
  deriving DecidableEq, Repr

/-- The sender is an "officer or employee" of the state or a political subdivision
(§ 84.0111(a)). -/
def Sender.isOfficial (s : Sender) : Bool := s != .privatePerson

/-- The sender is a "public official or election official" (§ 276.016(a)), which an
employee need not be. The early voting clerk is an election official (§ 1.005(4-a)(G)). -/
def Sender.isPublicOrElectionOfficial (s : Sender) : Bool :=
  s == .earlyVotingClerk || s == .otherOfficial

/-- One sending of an application form for an early voting ballot by mail. -/
structure Sending where
  sender : Sender := .earlyVotingClerk
  /-- The sender is "acting in an official capacity" (§ 276.016(a)). § 84.0111(a) has
  no such words. -/
  inOfficialCapacity : Bool := true
  /-- The sender acts as a candidate for office or for a political party. -/
  asCandidateOrParty : Bool := false
  /-- The person it goes to asked for it. -/
  requested : Bool := false
  /-- The age, in completed years on election day, of the person it goes to, if shown. -/
  recipientAge : Option Nat := none
  /-- The sender knew what they were doing. (§ 276.016(a)) -/
  knowingly : Bool := true
  /-- The "distribution" is access to the form on a publicly accessible
  website. (§ 276.016(c)) -/
  byWebsite : Bool := false
  deriving DecidableEq, Repr

/-- The person it goes to is eligible by age under § 82.003: "65 years of age or older
on election day". The mailing *Hollins* left aside went to these voters
(`CaseLaw.unsolicitedToThoseOver65`); no rule below turns on it. -/
def Sending.toVoter65OrOlder (s : Sending) : Bool := s.recipientAge.any (65 ≤ ·)

example : Sending.toVoter65OrOlder { recipientAge := some 64 } = false ∧
    Sending.toVoter65OrOlder { recipientAge := some 65 } = true ∧
    Sending.toVoter65OrOlder {} = false := by decide

/-- What the words themselves say about sending on `d`: `some true`, the sender
must (§ 84.012; § 84.0121 for the clerk's website from 18 June 2023) or may
(§ 84.0111(c)); `some false`, forbidden (§ 84.0111(a), from 2 December 2021);
`none`, the code is silent. Access on a public website is not treated as sending
the form to a person. -/
def textOnSending (d : Day) (s : Sending) : Option Bool :=
  if s.sender == .earlyVotingClerk && s.requested then some true
  else if s.byWebsite then
    if s.sender == .earlyVotingClerk && date 2023 6 18 ≤ d then some true else none
  else if date 2021 12 2 ≤ d then
    if s.asCandidateOrParty then some true
    else if s.sender.isOfficial && !s.requested then some false
    else none
  else none

/-- May the form be sent? Where the words are silent: an official or employee acting
as such may not without a request (*Hollins*, for an early voting clerk, whose
authority must be express or necessarily implied; taken here to hold for other
officials and employees too), and a private sender (or an official not acting as one,
who exercises no authority), party or candidate may (§ 84.013 contemplates it). Website
access is assumed to be outside *Hollins*, which spoke of sending. -/
def maySend (d : Day) (s : Sending) : Bool :=
  (textOnSending d s).getD (s.asCandidateOrParty || !(s.sender.isOfficial && s.inOfficialCapacity)
    || s.requested || s.byWebsite)

/-- § 276.016(a)(2), from 2 December 2021: a "public official or election official"
"distributes an application to vote by mail to a person who did not request the
application unless the distribution is expressly authorized by another provision of
this code", "knowingly" and "while acting in an official capacity", subject to (c) (a
public website) and (e)(2) (acting as a candidate). A state jail felony ((b)).
The "unless" clause is carried by `requested` (§ 84.012) and by
`asCandidateOrParty` (§ 84.0111(c), which covers a party as well as a
candidate). -/
def s276_016a2 (d : Day) (s : Sending) : Bool :=
  date 2021 12 2 ≤ d && s.sender.isPublicOrElectionOfficial && s.inOfficialCapacity
    && !s.asCandidateOrParty && s.knowingly && !s.requested && !s.byWebsite

/-- Before S.B. 1 the text is silent about an unrequested form; the answer
*Hollins* gave does not come from any words forbidding it. -/
theorem silent_before_sb1 :
    textOnSending (date 2020 8 25) {} = none ∧ maySend (date 2020 8 25) {} = false := by decide

/-- **What *Hollins* did not decide, the text now does.** The clerk's earlier
mailing to voters 65 and older was "not before us"; since S.B. 1 an unrequested
form to them is forbidden like any other. -/
theorem sb1_reaches_the_over_65_mailing :
    let s : Sending := { recipientAge := some 70 }
    s.toVoter65OrOlder = true ∧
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

-- Acting privately, an official commits no § 276.016 offense, though § 84.0111(a), which
-- has no capacity words, still forbids the sending. An employee who is neither a public nor
-- an election official is likewise forbidden to send and commits no § 276.016 offense.
example :
    let s : Sending := { sender := .otherOfficial, inOfficialCapacity := false }
    s276_016a2 (date 2022 1 3) s = false ∧ textOnSending (date 2022 1 3) s = some false ∧
      s276_016a2 (date 2022 1 3) { s with inOfficialCapacity := true } = true := by decide
example :
    let s : Sending := { sender := .otherEmployee }
    s276_016a2 (date 2022 1 3) s = false ∧ textOnSending (date 2022 1 3) s = some false ∧
      maySend (date 2020 8 25) s = false := by decide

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

/-- `s82_004b`. -/
def jailedPersonalAppearance : OpenQuestion where
  sections := [(.EL, "82.004"), (.EL, "82.005")]
  question := "Does § 82.004(b) bar every qualified voter confined in jail from voting by \
    personal appearance without the jail authority's permission, or only a voter who is \
    eligible to vote by mail under § 82.004(a)?"
  assumed := "Every qualified voter confined in jail: all are eligible for early voting \
    (§ 82.005), and (b) is not limited to Subsection (a) (`s82_004b`)."

/-- `closed`, and through it `s84_007b1` and `s84_007c_lastDay`. -/
def businessDayMeaning : OpenQuestion where
  sections := [(.EL, "84.007"), (.EL, "31.122")]
  question := "Is a 'business day' in § 84.007(b-1), and a 'regular business day' in \
    § 84.007(c), every day that is not a Saturday, Sunday, or legal state or national \
    holiday, or only a day on which the early voting clerk's office actually conducts \
    regular business (the meaning § 31.122(b) gives 'regular business day' for that \
    section only)?"
  assumed := "Every day that is not a Saturday, Sunday, or legal state or national \
    holiday (`closed`: Core's `isBusinessDay`, used by `s84_007b1` and `s84_007c_lastDay`)."

/-- `timely`, `timelyBothCopies`, `mailed_copy_readings_differ`. -/
def mailedCopyDeadline : OpenQuestion where
  sections := [(.EL, "84.007")]
  question := "When an application is faxed or e-mailed under § 84.007(b)(3)–(4) and \
    received by the § 84.007(c) deadline, must the mailed copy required by (b-1) also \
    be received by that deadline, or only within four business days after the \
    transmission?"
  assumed := "Only within four business days; the deadline is tested on the first \
    receipt (`timely`), not on both (`timelyBothCopies`)."

/-- `maySend`, for a `Sending` with `toVoter65OrOlder` and no request, before 2 December 2021. -/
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
theorem jailedPersonalAppearance_settled : Settled jailedPersonalAppearance := sorry

end CaseLaw

end TxLaw.Rules.EL.MailBallotEligibility
