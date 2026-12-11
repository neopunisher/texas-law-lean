import TxLaw.Rules.Core

/-!
# Government Code §§ 551.041, 551.043(a), 551.045: notice periods for an open meeting

What a notice must say (§ 551.041), how long before the meeting it must be
posted (§ 551.043(a)), and the one-hour emergency exception (§ 551.045).
Written from the official text as downloaded (current through the 89th
Legislature, 2025, whose § 551.043(a) counts "three business days"):

1. **Types** – days as numbers, and the facts each section asks about.
2. **The text, clause by clause** – one definition per subdivision.
3. **Statements and proofs** – what follows from the text as written.

What the text leaves open is stated rather than settled quietly:

* Chapter 551 does not define "business day"; § 552.0031 defines it "in this
  chapter", meaning chapter 552. The calendar is therefore an input, and
  `business_day_reading_matters` shows the answer turns on it.
* § 551.043(a) does not say whether the day of posting is one of the three.
  § 311.014(a) does not settle it: counted forward from posting it leaves the
  posting day out, counted back from "the scheduled date of the meeting" it
  keeps it in. `aTime` chooses the first; see `posting_day_reading_matters`.

Choices resolved by a rule of construction are recorded, not announced as
gaps: § 551.045(b)(2) lists kinds of event after "including", and
§ 311.005(13) makes that a term of enlargement, so `b2` counts a listed kind
without a separate showing of unforeseeability (`listed_kind_choice_matters`
shows the choice has effect).
* § 551.043(a) names § 551.1281 among its exceptions. That section exists, but
  as printed it concerns meeting materials posted "as early as practicable",
  broadcasts and archives, and states no posting period for the notice itself.

Not modelled: who is a governmental body and what is a meeting (§ 551.001);
the place half of § 551.043(a) and Internet posting under (b); budget notices
under (c)–(c-1); the exceptions in §§ 551.044, 551.046 and 551.1281;
§ 551.0411; where each kind of body posts (§§ 551.048–551.056); § 551.045(d)
(the person posting takes the stated reason at face value); § 551.047; hours
of the day under § 551.043 (it counts dates); remedies (§§ 551.141, 551.142).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.GV.OpenMeetingsNotice

/-! ## 1. Types -/

/-- A day, as a whole number. Consecutive days have consecutive numbers, and
`n % 7 = 0` is a Monday (… `5` a Saturday, `6` a Sunday): the numbering used in
`TxLaw.Rules.GV.ComputationOfTime`. -/
local notation "Day" => Nat

/-- "a Saturday", as in § 311.014(b). -/
def isSaturday (d : Day) : Bool := d % 7 == 5

/-- "Sunday", as in § 311.014(b). -/
def isSunday (d : Day) : Bool := d % 7 == 6

/-- A business day, given a holiday calendar: not a Saturday, a Sunday or a
holiday, the three kinds of day § 311.014(b) passes over.

**A choice:** chapter 551 does not define "business day". This takes the
ordinary sense and leaves `holiday` to the caller. The general results below
hold for any calendar `business`, so they do not depend on this one. -/
def businessDay (holiday : Day → Bool) (d : Day) : Bool :=
  !(isSaturday d || isSunday d || holiday d)

/-- What § 551.041 requires a notice to be and to state. -/
structure Notice where
  /-- "written notice" -/
  written : Bool := true
  /-- "of the date" -/
  date : Bool := true
  /-- "hour" -/
  hour : Bool := true
  /-- "place" -/
  place : Bool := true
  /-- "and subject of each meeting" -/
  subject : Bool := true
  deriving DecidableEq, Repr

/-- The kinds of event listed in § 551.045(b)(2)(A)–(D). -/
inductive Listed where
  /-- (A) "fire, flood, earthquake, hurricane, tornado, or wind, rain, or snow storm" -/
  | disaster
  /-- (B) "power failure, transportation failure, or interruption of communication facilities" -/
  | failure
  /-- (C) "epidemic" -/
  | epidemic
  /-- (D) "riot, civil disturbance, enemy attack, or other actual or threatened
  act of lawlessness or violence" -/
  | violence
  deriving DecidableEq, Repr

/-- What § 551.045(b) and (e) ask about the situation. -/
structure Situation where
  /-- "immediate action is required of a governmental body because of" the
  threat in (b)(1) or the situation in (b)(2). (b) This records the causal
  link, not merely that some immediate action is needed: a need to act at once
  for an unrelated reason makes it `false`. -/
  immediateActionRequired : Bool := false
  /-- "an imminent threat to public health and safety". (b)(1) -/
  imminentThreat : Bool := false
  /-- "a reasonably unforeseeable situation". (b)(2) -/
  unforeseeable : Bool := false
  /-- An event of a kind listed in (b)(2)(A)–(D), if any. -/
  listed : Option Listed := none
  /-- "the sudden relocation of a large number of residents from the area of a
  declared disaster to a governmental body's jurisdiction". (e) -/
  suddenRelocation : Bool := false
  /-- Within "a reasonable period immediately following the relocation". (e) -/
  reasonablePeriodAfter : Bool := false
  deriving DecidableEq, Repr

/-- The two notices § 551.045(a) speaks of. -/
inductive Kind where
  /-- "the notice of a meeting to deliberate or take action on the emergency" -/
  | emergencyMeeting
  /-- "the supplemental notice to add the deliberation or taking of action on
  the emergency ... as an item to the agenda" of a meeting already noticed -/
  | supplemental
  deriving DecidableEq, Repr

/-- What § 551.045(a) and (c) ask about the notice. -/
structure EmergencyNotice where
  /-- Which of the two notices in (a) this is. -/
  kind : Kind
  /-- Minutes the notice is posted "before the meeting is convened". (a) -/
  minutesPosted : Nat
  /-- The notice "clearly identif[ies] the emergency or urgent public necessity". (c) -/
  identifiesEmergency : Bool := true
  /-- For a supplemental notice: the meeting is one "for which notice has been
  posted in accordance with this subchapter". (a) -/
  earlierNoticeInAccordance : Bool := false
  deriving DecidableEq, Repr

/-- A matter the body wants to deliberate or act on at the meeting. -/
structure Matter where
  /-- A subject for which notice "has ... been given as required by this
  subchapter". §§ 551.041, 551.042(a) -/
  noticeGiven : Bool := true
  /-- "directly related to responding to the emergency or urgent public
  necessity". § 551.045(a-1)(1) -/
  directlyRelated : Bool := false
  /-- "an agenda item listed on a notice of the meeting before the supplemental
  notice was posted". § 551.045(a-1)(2) -/
  listedBeforeSupplemental : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

`s041` is § 551.041 and `aTime` is § 551.043(a). The single letters are
§ 551.045: `a`, `b`, `c`, `e`, with a dash written as an underscore, so `a_1_2`
is (a-1)(2). -/

/-- § 551.041: "written notice of the date, hour, place, and subject of each
meeting". The section has no subdivisions. -/
def s041 (n : Notice) : Bool := n.written && n.date && n.hour && n.place && n.subject

/-- What may be taken up on ordinary notice. § 551.041 requires notice of the
subject; § 551.042(b) limits deliberation on an inquiry about a subject without
notice "to a proposal to place the subject on the agenda for a subsequent
meeting".

**A choice:** neither section says in terms that a noticed subject may be
deliberated and no other; that is the rule the two presuppose. -/
def onOrdinaryNotice (m : Matter) : Bool := m.noticeGiven

/-- How many of the `n` days after `start` are business days. -/
def businessDaysAfter (business : Day → Bool) (start : Day) : Nat → Nat
  | 0 => 0
  | n + 1 => businessDaysAfter business start n + (if business (start + n + 1) then 1 else 0)

/-- § 551.043(a), time: posted "for at least three business days before the
scheduled date of the meeting". The business days counted are those strictly
between the posting date and the meeting date. The day of the meeting is out
on the words themselves ("before the scheduled date").

**A choice:** the text does not say whether the day of posting is one of the
three, and § 311.014(a) ("the first day is excluded and the last day is
included") answers both ways. Counted forward from posting, the posting day is
the first day and is excluded. Counted back from the meeting date, which the
words make the fixed point, the meeting day is excluded and the last day
counted is the posting day, which is included (`aTimeCountingPostingDay`).
The forward count is chosen because a notice posted partway through a day has
not been posted "for" that whole business day, and because it is the cautious
reading: whatever it accepts the other reading accepts too
(`aTime_le_countingPostingDay`). -/
def aTime (business : Day → Bool) (posted meeting : Day) : Bool :=
  3 ≤ businessDaysAfter business posted (meeting - posted - 1)

/-- The other reading of § 551.043(a), § 311.014(a) applied counting back from
the meeting date: a posting day that is itself a business day counts as the
first of the three. See `posting_day_reading_matters`. -/
def aTimeCountingPostingDay (business : Day → Bool) (posted meeting : Day) : Bool :=
  posted < meeting &&
    3 ≤ businessDaysAfter business posted (meeting - posted - 1) + (if business posted then 1 else 0)

/-- § 551.045(e): the sudden relocation "is considered a reasonably
unforeseeable situation for a reasonable period immediately following". -/
def e (s : Situation) : Bool := s.suddenRelocation && s.reasonablePeriodAfter

/-- § 551.045(b)(1): "an imminent threat to public health and safety, including
a threat described by Subdivision (2) if imminent". -/
def b1 (s : Situation) : Bool := s.imminentThreat

/-- § 551.045(b)(2): "a reasonably unforeseeable situation, including" the
kinds in (A)–(D), and the relocation in (e).

**A choice:** an event of a listed kind is counted without a separate showing
that it was reasonably unforeseeable. The basis is § 311.005(13): "'Includes'
and 'including' are terms of enlargement and not of limitation", so the listed
kinds are within "a reasonably unforeseeable situation". `b2Narrow` is the
reading not taken, in which the list only illustrates. -/
def b2 (s : Situation) : Bool := s.unforeseeable || s.listed.isSome || e s

/-- (b)(2) read so that the listed kinds are illustrations only: the situation
must in fact be reasonably unforeseeable, or deemed so by (e). -/
def b2Narrow (s : Situation) : Bool := s.unforeseeable || e s

/-- § 551.045(b): an emergency or urgent public necessity "exists only if
immediate action is required of a governmental body because of" (1) or (2).

**A choice:** "only if" states a condition an emergency must meet, not a
definition of one. This test is used below as the whole of what (a) means by
"an emergency", since the section gives no other.

"Because of" is not a separate test here: it is carried by
`immediateActionRequired`, which is true only when the immediate action is
required because of the (b)(1) threat or (b)(2) situation. -/
def b (s : Situation) : Bool := s.immediateActionRequired && (b1 s || b2 s)

/-- `b` under the narrow reading of (b)(2). -/
def bNarrow (s : Situation) : Bool := s.immediateActionRequired && (b1 s || b2Narrow s)

/-- § 551.045(a): "In an emergency or when there is an urgent public
necessity", the notice or supplemental notice "is sufficient if ... posted for
at least one hour before the meeting is convened". A supplemental notice is one
for "a meeting for which notice has been posted in accordance with this
subchapter". Time is in minutes. -/
def a (s : Situation) (n : EmergencyNotice) : Bool :=
  b s && 60 ≤ n.minutesPosted && (n.kind == .emergencyMeeting || n.earlierNoticeInAccordance)

/-- § 551.045(c): the body "shall clearly identify the emergency or urgent
public necessity in the notice or supplemental notice".

**A choice:** the text states this as a duty and does not say that (a)'s
"sufficient" depends on it, so `a` does not test it. Its effect here is
through (a-1)(1); see `a_1_1`. -/
def c (n : EmergencyNotice) : Bool := n.identifiesEmergency

/-- § 551.045(a-1)(1): "a matter directly related to responding to the
emergency or urgent public necessity identified in the notice or supplemental
notice of the meeting as provided by Subsection (c)".

**A choice:** a matter qualifies only if the notice meets (c), on the reading
that "identified ... as provided by Subsection (c)" refers to an emergency the
notice actually identifies, so a notice that identifies none leaves nothing to
be related to. The alternative is that (a-1)(1) reaches matters directly
related to the emergency in fact, whether or not (c) was met. -/
def a_1_1 (n : EmergencyNotice) (m : Matter) : Bool := c n && m.directlyRelated

/-- § 551.045(a-1)(2): "an agenda item listed on a notice of the meeting before
the supplemental notice was posted".

**A choice:** this is read to apply only where the notice under (a) is a
supplemental notice, since only then is there a "before the supplemental
notice". The alternative is that it reaches items on any earlier notice of the
same meeting, even where the notice under (a) was a stand-alone emergency
notice. -/
def a_1_2 (n : EmergencyNotice) (m : Matter) : Bool :=
  n.kind == .supplemental && m.listedBeforeSupplemental

/-- § 551.045(a-1): at a meeting noticed under (a) the body "may not deliberate
or take action on a matter ... other than" (1) or (2). -/
def a_1 (n : EmergencyNotice) (m : Matter) : Bool := a_1_1 n m || a_1_2 n m

/-- What may be taken up at a meeting noticed under § 551.045(a): the ordinary
requirement of notice still applies, and (a-1) is a further limit. -/
def onEmergencyNotice (n : EmergencyNotice) (m : Matter) : Bool := onOrdinaryNotice m && a_1 n m

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. §§ 551.041, 551.043(a) and 551.045 are
formalized; the rest were read for what they define, except or presuppose. -/
def cites : List (Code × String) :=
  [(.GV, "551.041"), (.GV, "551.043"), (.GV, "551.045"), (.GV, "551.001"), (.GV, "551.0411"),
   (.GV, "551.042"), (.GV, "551.044"), (.GV, "551.046"), (.GV, "551.047"), (.GV, "551.048"),
   (.GV, "551.049"), (.GV, "551.050"), (.GV, "551.051"), (.GV, "551.053"), (.GV, "551.054"),
   (.GV, "551.055"), (.GV, "551.056"), (.GV, "551.1281"), (.GV, "551.1283"), (.GV, "551.141"),
   (.GV, "551.142"), (.GV, "552.0031"), (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.011"),
   (.GV, "311.014"), (.GV, "662.003"), (.GV, "662.021"), (.TX, "1.04"), (.TX, "26.04")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 551.043(a): three business days -/

/-- Counting lemma: one more business day than `k` means a business day with
`k` business days before it. -/
theorem after_succ_le_iff (business : Day → Bool) (d k n : Nat) :
    k + 1 ≤ businessDaysAfter business d n ↔
      ∃ j, j < n ∧ business (d + j + 1) = true ∧ k ≤ businessDaysAfter business d j := by
  induction n with
  | zero => simp [businessDaysAfter]
  | succ n ih =>
    simp only [businessDaysAfter]
    constructor
    · intro h
      by_cases hb : business (d + n + 1) = true
      · by_cases hk : k ≤ businessDaysAfter business d n
        · exact ⟨n, by omega, hb, hk⟩
        · simp [hb] at h; omega
      · simp [hb] at h
        have ⟨j, hj, hbj, hkj⟩ := ih.mp h
        exact ⟨j, by omega, hbj, hkj⟩
    · rintro ⟨j, hj, hb, hk⟩
      by_cases hjn : j = n
      · subst hjn; simp [hb]; omega
      · have := ih.mpr ⟨j, by omega, hb, hk⟩
        split <;> omega

/-- **A posting is in time exactly when three business days lie strictly
between the posting date and the meeting date**, whatever the calendar. -/
theorem a_iff_three_business_days (business : Day → Bool) (posted meeting : Nat) :
    aTime business posted meeting = true ↔
      ∃ d₁ d₂ d₃, posted < d₁ ∧ d₁ < d₂ ∧ d₂ < d₃ ∧ d₃ < meeting ∧
        business d₁ = true ∧ business d₂ = true ∧ business d₃ = true := by
  simp only [aTime, decide_eq_true_eq]
  constructor
  · intro h
    have ⟨j₃, h₃, b₃, c₃⟩ := (after_succ_le_iff business posted 2 _).mp h
    have ⟨j₂, h₂, b₂, c₂⟩ := (after_succ_le_iff business posted 1 _).mp c₃
    have ⟨j₁, h₁, b₁, _⟩ := (after_succ_le_iff business posted 0 _).mp c₂
    exact ⟨posted + j₁ + 1, posted + j₂ + 1, posted + j₃ + 1, by omega, by omega, by omega,
      by omega, b₁, b₂, b₃⟩
  · rintro ⟨d₁, d₂, d₃, h₀, h₁, h₂, h₃, b₁, b₂, b₃⟩
    have e : ∀ x, posted < x → posted + (x - posted - 1) + 1 = x := fun x hx => by omega
    have c₁ := (after_succ_le_iff business posted 0 (d₂ - posted - 1)).mpr
      ⟨d₁ - posted - 1, by omega, by rw [e d₁ h₀]; exact b₁, Nat.zero_le _⟩
    have c₂ := (after_succ_le_iff business posted 1 (d₃ - posted - 1)).mpr
      ⟨d₂ - posted - 1, by omega, by rw [e d₂ (by omega)]; exact b₂, c₁⟩
    exact (after_succ_le_iff business posted 2 (meeting - posted - 1)).mpr
      ⟨d₃ - posted - 1, by omega, by rw [e d₃ (by omega)]; exact b₃, c₂⟩

/-- Whatever the calendar, the meeting is at least four days after the posting
date: three whole days must lie between them. -/
theorem a_needs_four_days (business : Day → Bool) (posted meeting : Nat)
    (h : aTime business posted meeting = true) : posted + 4 ≤ meeting := by
  have ⟨d₁, d₂, d₃, _, _, _, _, _⟩ := (a_iff_three_business_days business posted meeting).mp h
  omega

/-- Posting earlier, or meeting later, never turns a sufficient posting into
an insufficient one. -/
theorem a_monotone (business : Day → Bool) (p p' m m' : Nat) (hp : p' ≤ p) (hm : m ≤ m')
    (h : aTime business p m = true) : aTime business p' m' = true := by
  have ⟨d₁, d₂, d₃, h₀, h₁, h₂, h₃, hb⟩ := (a_iff_three_business_days business p m).mp h
  exact (a_iff_three_business_days business p' m').mpr
    ⟨d₁, d₂, d₃, by omega, h₁, h₂, by omega, hb⟩

/-- If the day after posting is not a business day, posting a day later would
have done exactly as well. -/
theorem day_after_posting_not_business (business : Day → Bool) (p m : Nat)
    (h : business (p + 1) = false) : aTime business (p + 1) m = aTime business p m := by
  rw [Bool.eq_iff_iff]
  constructor
  · exact a_monotone business (p + 1) p m m (by omega) (Nat.le_refl _)
  · intro ht
    have ⟨d₁, d₂, d₃, h₀, h₁, h₂, h₃, b₁, hb⟩ := (a_iff_three_business_days business p m).mp ht
    have hne : d₁ ≠ p + 1 := fun heq => by rw [heq, h] at b₁; cases b₁
    exact (a_iff_three_business_days business (p + 1) m).mpr
      ⟨d₁, d₂, d₃, by omega, h₁, h₂, h₃, b₁, hb⟩

/-- **Weekend days never count** (under the forward count chosen in `aTime`).
Under any holiday calendar, a notice posted on Saturday or on Sunday stands
exactly where one posted on the Friday before stands, for every meeting date.
This depends on that choice: see `weekend_posting_under_other_reading`. -/
theorem weekend_days_never_count (holiday : Day → Bool) (friday meeting : Nat)
    (h : friday % 7 = 4) :
    aTime (businessDay holiday) (friday + 1) meeting = aTime (businessDay holiday) friday meeting ∧
    aTime (businessDay holiday) (friday + 2) meeting = aTime (businessDay holiday) friday meeting := by
  have hsat : businessDay holiday (friday + 1) = false := by
    have : (friday + 1) % 7 = 5 := by omega
    simp [businessDay, isSaturday, this]
  have hsun : businessDay holiday (friday + 1 + 1) = false := by
    have : (friday + 1 + 1) % 7 = 6 := by omega
    simp [businessDay, isSunday, this]
  have e₁ := day_after_posting_not_business (businessDay holiday) friday meeting hsat
  have e₂ := day_after_posting_not_business (businessDay holiday) (friday + 1) meeting hsun
  exact ⟨e₁, e₂.trans e₁⟩

/-- No holidays near the dates in question: Monday to Friday are business days. -/
def weekdays : Nat → Bool := businessDay fun _ => false

/-- **The deadline two ways.** With no holiday in the way, counting business
days agrees with a table by weekday of posting: the meeting may be four days on
from a Monday, Tuesday or Sunday posting, five from a Saturday, six from a
Wednesday, Thursday or Friday. -/
theorem no_holidays_deadline (posted meeting : Nat) :
    aTime weekdays posted meeting = true ↔
      posted + (if posted % 7 ≤ 1 ∨ posted % 7 = 6 then 4
        else if posted % 7 = 5 then 5 else 6) ≤ meeting := by
  have key : ∃ g, (if posted % 7 ≤ 1 ∨ posted % 7 = 6 then 4
        else if posted % 7 = 5 then 5 else 6) = g ∧
      aTime weekdays posted (posted + g) = true ∧ aTime weekdays posted (posted + g - 1) = false := by
    have h : posted % 7 = 0 ∨ posted % 7 = 1 ∨ posted % 7 = 2 ∨ posted % 7 = 3 ∨ posted % 7 = 4
        ∨ posted % 7 = 5 ∨ posted % 7 = 6 := by omega
    have m : ∀ k, (posted + k) % 7 = (posted % 7 + k) % 7 := fun k => by omega
    rcases h with h | h | h | h | h | h | h <;>
      simp [aTime, weekdays, businessDaysAfter, businessDay, isSaturday, isSunday,
        Nat.add_assoc, m, h]
  obtain ⟨g, hg, hgood, hbad⟩ := key
  rw [hg]
  constructor
  · intro ht
    cases Nat.lt_or_ge meeting (posted + g) with
    | inr h' => exact h'
    | inl h' =>
      have := a_monotone weekdays posted posted meeting (posted + g - 1) (Nat.le_refl _)
        (by omega) ht
      rw [hbad] at this
      cases this
  · exact fun h' => a_monotone weekdays posted posted _ meeting (Nat.le_refl _) h' hgood

/-- **The text does not say whether the day of posting counts, and § 311.014(a)
gives either answer.** A notice posted on a Monday (day 0) for a Thursday
meeting (day 3). Counting forward from posting, § 311.014(a) excludes Monday,
leaving Tuesday and Wednesday: two business days, late. Counting back from the
scheduled date, it excludes Thursday and includes the last day reached:
Wednesday, Tuesday, Monday, three business days, in time. `aTime` takes the
forward count as a marked choice. -/
theorem posting_day_reading_matters :
    aTime weekdays 0 3 = false ∧ aTimeCountingPostingDay weekdays 0 3 = true := by decide

/-- The chosen reading is the cautious one: a posting in time under `aTime` is
in time under the backward count as well, for any calendar. -/
theorem aTime_le_countingPostingDay (business : Day → Bool) (p m : Nat)
    (h : aTime business p m = true) : aTimeCountingPostingDay business p m = true := by
  have h4 := a_needs_four_days business p m h
  simp only [aTime, decide_eq_true_eq] at h
  simp only [aTimeCountingPostingDay, Bool.and_eq_true, decide_eq_true_eq]
  constructor
  · omega
  · split <;> omega

/-- Under the backward count, `weekend_days_never_count` fails: a Friday
posting (day 4) is in time for the Wednesday after (day 9), counting Friday,
Monday and Tuesday, but a Saturday posting is not. -/
theorem weekend_posting_under_other_reading :
    aTimeCountingPostingDay weekdays 4 9 = true ∧
    aTimeCountingPostingDay weekdays 5 9 = false := by decide

/-- Christmas week 2026, day 0 being Monday, 21 December, with the legal
holidays of § 662.021: of that week, only 25 December (day 4). -/
def legalHolidays662 (d : Nat) : Bool := d == 4

/-- The same week if a business day also excludes every state holiday, as
§ 552.0031(a)(3) provides for chapter 552: 24, 25 and 26 December (days 3–5),
§ 662.003(a)(9), (b)(7), (b)(8). -/
def allStateHolidays (d : Nat) : Bool := d == 3 || d == 4 || d == 5

/-- **Chapter 551 does not define "business day", and the answer turns on it.**
A notice posted Monday, 21 December 2026 for a meeting on Monday, 28 December
is in time if Thursday the 24th is a business day and late if it is not.
§ 552.0031 would make it a holiday, but that definition is limited to
chapter 552; § 662.021 does not list it as a legal holiday. -/
theorem business_day_reading_matters :
    aTime (businessDay legalHolidays662) 0 7 = true ∧
    aTime (businessDay allStateHolidays) 0 7 = false := by decide

/-! ### § 551.045: the emergency exception -/

/-- **The choice in `b2` has effect** (a recorded reading, resolved by
§ 311.005(13), not a silence in the text). A flood forecast well ahead, not
yet an imminent threat to health and safety, that requires immediate action:
an emergency under `b`, where "including" enlarges (b)(2); none under the
narrow reading in which the list only illustrates. -/
theorem listed_kind_choice_matters : ∃ s : Situation, b s = true ∧ bNarrow s = false :=
  ⟨{ immediateActionRequired := true, listed := some .disaster }, by decide⟩

/-- **(a-1) shuts out a subject that was properly noticed but is not directly
related to the emergency.** An emergency meeting noticed two hours ahead in a
real emergency, with the emergency identified as (c) requires: the notice is
sufficient under (a), the subject was noticed, so it could be taken up on
ordinary notice, yet (a-1) bars it. -/
theorem a_1_excludes_noticed_unrelated_subject :
    ∃ (s : Situation) (n : EmergencyNotice) (m : Matter),
      a s n = true ∧ c n = true ∧ onOrdinaryNotice m = true ∧ onEmergencyNotice n m = false :=
  ⟨{ immediateActionRequired := true, imminentThreat := true },
    { kind := .emergencyMeeting, minutesPosted := 120 }, {}, by decide⟩

-- What the marked choices in `a_1_1` and `a_1_2` do, case by case.
-- `a_1_2`: at a stand-alone emergency meeting an item "listed before" does not
-- come in, since there is no supplemental notice; a directly related matter does.
example : a_1 { kind := .emergencyMeeting, minutesPosted := 60 }
      { listedBeforeSupplemental := true } = false
    ∧ a_1 { kind := .emergencyMeeting, minutesPosted := 60 } { directlyRelated := true } = true := by
  decide
-- `a_1_1`: a supplemental notice that fails (c) brings in no emergency matter;
-- only the earlier agenda survives.
example : a_1 { kind := .supplemental, minutesPosted := 60, identifiesEmergency := false }
      { directlyRelated := true } = false
    ∧ a_1 { kind := .supplemental, minutesPosted := 60, identifiesEmergency := false }
      { listedBeforeSupplemental := true } = true := by decide

/-! ### Worked cases -/

-- A notice missing the hour does not meet § 551.041.
example : s041 { hour := false } = false := by decide
-- For a Monday meeting (day 7), a notice posted the Tuesday before (day 1) is
-- in time: Wednesday, Thursday, Friday. One posted on Wednesday is not.
example : aTime weekdays 1 7 = true ∧ aTime weekdays 2 7 = false := by decide
-- Thanksgiving week 2026 (day 0 is Monday, 23 November; Thursday and Friday
-- are legal holidays, § 662.003(a)(8), (b)(6)): posted Monday, the three
-- business days are Tuesday, Wednesday and the next Monday, so Tuesday,
-- 1 December (day 8) is the first good meeting date.
example : aTime (businessDay fun d => d == 3 || d == 4) 0 7 = false
    ∧ aTime (businessDay fun d => d == 3 || d == 4) 0 8 = true := by decide
-- A listed event with no need for immediate action is not an emergency.
example : b { listed := some .failure } = false := by decide

/-- A burst water main: immediate action is required, and the threat is imminent. -/
def burstMain : Situation := { immediateActionRequired := true, imminentThreat := true }

/-- An emergency item added, an hour ahead, to a meeting already noticed. -/
def supplement : EmergencyNotice :=
  { kind := .supplemental, minutesPosted := 60, earlierNoticeInAccordance := true }

-- An emergency meeting on 90 minutes' notice: sufficient. On 45 minutes': not.
example : a burstMain { kind := .emergencyMeeting, minutesPosted := 90 } = true
    ∧ a burstMain { kind := .emergencyMeeting, minutesPosted := 45 } = false := by decide
-- The supplemental route needs an earlier notice posted in accordance with the subchapter.
example : a burstMain supplement = true
    ∧ a burstMain { supplement with earlierNoticeInAccordance := false } = false := by decide
-- At the supplemented meeting the posted agenda survives under (a-1)(2) and the
-- emergency item comes in under (a-1)(1); an unrelated item added with it does not.
example : onEmergencyNotice supplement { listedBeforeSupplemental := true } = true
    ∧ onEmergencyNotice supplement { directlyRelated := true } = true
    ∧ onEmergencyNotice supplement { } = false := by decide

namespace CaseLaw

/-- `businessDay`, `weekdays` and `business_day_reading_matters` depend on this. -/
def whatIsABusinessDay : OpenQuestion where
  sections := [(.GV, "551.043"), (.GV, "552.0031"), (.GV, "662.003")]
  question := "Chapter 551 does not define \"business day\" for § 551.043(a). Is it every day \
    but Saturday, Sunday and a legal holiday, or are other state holidays (as § 552.0031 \
    provides for chapter 552) also excluded?"
  assumed := "The ordinary sense: not a Saturday, Sunday or holiday, with the holiday \
    calendar left as an input (`businessDay`)."

/-- `aTime` and the deadline theorems for § 551.043(a) depend on this. -/
def isPostingDayCounted : OpenQuestion where
  sections := [(.GV, "551.043"), (.GV, "311.014")]
  question := "Under § 551.043(a), \"for at least three business days before the scheduled \
    date of the meeting\", is the day the notice is posted one of the three?"
  assumed := "No: the business days strictly between posting and the meeting are counted \
    (`aTime`), not the reading that counts a business-day posting day \
    (`aTimeCountingPostingDay`)."

/-- `b2`, `b`, `a` and `listed_kind_choice_matters` depend on this. -/
def listedKindsNeedNoShowing : OpenQuestion where
  sections := [(.GV, "551.045"), (.GV, "311.005")]
  question := "Under § 551.045(b)(2), is an event of a kind listed in (A)-(D) (for example \
    a flood) a reasonably unforeseeable situation without a separate showing that it was \
    reasonably unforeseeable?"
  assumed := "Yes, by § 311.005(13) (`b2`), not the narrow reading in which the list only \
    illustrates (`b2Narrow`)."

/-- `b` and `a` depend on this. -/
def onlyIfIsTheWholeTest : OpenQuestion where
  sections := [(.GV, "551.045")]
  question := "§ 551.045(b) says an emergency or urgent public necessity exists \"only if\" \
    immediate action is required because of (b)(1) or (b)(2). Is meeting that condition \
    enough for an emergency under (a), or may something further be required?"
  assumed := "It is enough: `b` is used as the whole test of an emergency in `a`."

/-- `a` and `c` depend on this. -/
def identifyingTheEmergencyIsCondition : OpenQuestion where
  sections := [(.GV, "551.045")]
  question := "If a notice under § 551.045(a) does not clearly identify the emergency or \
    urgent public necessity as (c) requires, is the notice still \"sufficient\" under (a)?"
  assumed := "Yes: `a` does not test (c); failing (c) matters only through (a-1)(1) (`a_1_1`)."

/-- `a_1_1`, `a_1` and `onEmergencyNotice` depend on this. -/
def relatedMatterNeedsIdentifiedEmergency : OpenQuestion where
  sections := [(.GV, "551.045")]
  question := "Under § 551.045(a-1)(1), may a body take up a matter directly related to the \
    emergency when the notice does not identify the emergency as (c) requires?"
  assumed := "No: a matter qualifies only if the notice meets (c) (`a_1_1`)."

/-- `a_1_2`, `a_1` and `onEmergencyNotice` depend on this. -/
def priorAgendaOnlyForSupplemental : OpenQuestion where
  sections := [(.GV, "551.045")]
  question := "Does § 551.045(a-1)(2), \"an agenda item listed on a notice of the meeting \
    before the supplemental notice was posted\", apply only where the notice under (a) is a \
    supplemental notice, or also to items on an earlier notice of a meeting noticed by a \
    stand-alone emergency notice?"
  assumed := "Only to a supplemental notice (`a_1_2`)."

theorem whatIsABusinessDay_settled : Settled whatIsABusinessDay := sorry
theorem isPostingDayCounted_settled : Settled isPostingDayCounted := sorry
theorem listedKindsNeedNoShowing_settled : Settled listedKindsNeedNoShowing := sorry
theorem onlyIfIsTheWholeTest_settled : Settled onlyIfIsTheWholeTest := sorry
theorem identifyingTheEmergencyIsCondition_settled : Settled identifyingTheEmergencyIsCondition := sorry
theorem relatedMatterNeedsIdentifiedEmergency_settled : Settled relatedMatterNeedsIdentifiedEmergency := sorry
theorem priorAgendaOnlyForSupplemental_settled : Settled priorAgendaOnlyForSupplemental := sorry

end CaseLaw

end TxLaw.Rules.GV.OpenMeetingsNotice
