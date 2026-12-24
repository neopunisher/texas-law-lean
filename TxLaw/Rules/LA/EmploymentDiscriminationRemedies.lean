import TxLaw.Rules.Core

/-!
# Labor Code §§ 21.125(b), 21.128(c), 21.202, 21.256, 21.2585: TCHRA deadlines, bars
# on relief and damage caps

Written from the official text as downloaded (current through 2025), with the
sections these depend on: § 21.002 (definitions: "complainant",
"demonstrates", "employee", "respondent"), § 21.141 and § 21.142 (sexual
harassment as an unlawful employment practice), § 21.201 (filing a complaint),
§ 21.254 (60 days after notice of the right to sue), § 21.258 (back pay and
other equitable relief), Labor Code § 1.002 and Government Code §§ 311.005(12)
("year" means 12 consecutive months) and 311.014 (computation of time).

§ 21.202(a-1) was added by H.B. 21, 87th Leg. (2021). Under §§ 3–4 of that act
it applies only to conduct on or after 1 September 2021; harassment before then
keeps the former law's 180 days (`harassmentDays`).

1. **Types** – the facts the sections ask about. Dates are `Day`s
   (`date 2025 6 15`); money is in cents (`50_000_00` is $50,000).
2. **The text, clause by clause** – one definition per subdivision, named
   `s202a`, `s202a1`, `s2585d3` … after the section (last three or four
   digits) and subdivision.
3. **Statements and proofs** – what follows from the text as written.

Things the text leaves open, stated rather than settled quietly:

* Whether (a-1)'s 300 days reach the other allegations in a complaint that
  also alleges sexual harassment (`dismissal_readings_differ`).
* What the second anniversary of 29 February is (`feb29_two_readings`).
* How § 21.2585(e)'s "requisite number ... for each of 20 or more calendar
  weeks" fits bands with an upper limit: read literally, a fluctuating
  workforce can fall in two bands or in none (`e_bands_can_overlap`,
  `e_bands_can_leave_gap`); and whether weeks of the two years can be pooled
  (`pooling_weeks_differs`).
* Whether § 21.128(c)'s bar on "damages" also reaches back pay (`totalMoney`
  keeps it).

Not modelled: whether an unlawful employment practice occurred, or was
intentional, and what § 21.125(b) and § 21.128(c) ask the respondent to
demonstrate (all taken as findings); the declaratory relief, injunctive relief
and attorney's fees and costs § 21.125(b) still allows; amendment and
relation back (§ 21.201(e)–(f)); which calendar year is "current" for
§ 21.2585(e) (the two years' weekly headcounts are given as facts); how a
reduction under (d) is split between compensatory and punitive damages (only
the total is computed); § 21.258(c)'s two-year back-pay limit and offsets
(back pay is taken as already awarded); attorney's fees (§ 21.259).
Gov't Code § 311.014(b), which carries the last day of "any period" past a weekend
or holiday, is applied by `s202aOn`, `s202a1On`, `s254On` and `s256On`; the other
functions use the unextended last day.

This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.EmploymentDiscriminationRemedies

/-! ## 1. Types -/

/-- What an allegation in a complaint is about, for § 21.202(a) and (a-1). -/
inductive Kind where
  /-- "A complaint ... alleging sexual harassment". (a-1) -/
  | sexualHarassment
  /-- Any other "alleged unlawful employment practice". (a) -/
  | otherPractice
  deriving DecidableEq, Repr

/-- One alleged practice in a complaint. -/
structure Allegation where
  /-- (a) or (a-1). -/
  kind : Kind := .otherPractice
  /-- (a): "the date the alleged unlawful employment practice occurred"; for
  sexual harassment, (a-1): "the date the alleged sexual harassment occurred". -/
  occurred : Day
  deriving DecidableEq, Repr

/-- A complaint filed with the commission. § 21.201. -/
structure Complaint where
  /-- The day the complaint is filed. § 21.202(a), (a-1). -/
  filed : Day
  /-- The practices it alleges. § 21.201(c)(1)–(2). -/
  allegations : List Allegation
  deriving DecidableEq, Repr

/-- Employees on the respondent's payroll, week by week. § 21.2585(e). -/
structure Workforce where
  /-- (e): the number employed in each calendar week of the current calendar year. -/
  current : List Nat := []
  /-- (e): the same for the preceding calendar year. -/
  preceding : List Nat := []
  deriving DecidableEq, Repr

/-- The four headcount bands of § 21.2585(d)(1)–(4). -/
inductive Band where
  | d1 | d2 | d3 | d4
  deriving DecidableEq, Repr

/-- The respondent. § 21.002(13). -/
structure Respondent where
  /-- § 21.2585(b): "a respondent that is a governmental entity". -/
  governmental : Bool := false
  /-- § 21.2585(d)–(e). -/
  workforce : Workforce := {}
  deriving DecidableEq, Repr

/-- What the court found. -/
structure Finding where
  /-- § 21.2585(a): "an unlawful intentional employment practice as alleged in a complaint". -/
  intentional : Bool := true
  /-- § 21.2585(b): the complainant "demonstrates" (§ 21.002(5)) malice or
  reckless indifference to state-protected rights. -/
  maliceOrRecklessIndifference : Bool := false
  /-- § 21.125(b): the complainant proved the violation under § 21.125(a) (a
  protected trait was "a motivating factor") and the "respondent demonstrates
  that the respondent would have taken the same action in the absence of the
  impermissible motivating factor". -/
  sameActionAnyway : Bool := false
  /-- § 21.128(c): "a discriminatory employment practice involves the provision
  of a reasonable workplace accommodation under this chapter". -/
  involvesAccommodation : Bool := false
  /-- § 21.128(c): "the respondent demonstrates good faith efforts, in
  consultation with the otherwise qualified individual with a disability who has
  informed the respondent that accommodation is needed, to identify and make a
  reasonable workplace accommodation that would provide the individual with an
  equally effective opportunity and would not cause an undue hardship". -/
  goodFaithAccommodationEfforts : Bool := false
  deriving DecidableEq, Repr

/-- Amounts found, in cents, before the cap. -/
structure Award where
  /-- § 21.2585(c)(1); awarded, if at all, under § 21.258(b)(1). -/
  backPay : Nat := 0
  /-- § 21.2585(c)(2). -/
  backPayInterest : Nat := 0
  /-- Compensatory damages for past pecuniary losses: not listed in (d). -/
  pastPecuniary : Nat := 0
  /-- (d): "future pecuniary losses". -/
  futurePecuniary : Nat := 0
  /-- (d): "emotional pain, suffering, inconvenience, mental anguish, loss of
  enjoyment of life, and other nonpecuniary losses". -/
  nonpecuniary : Nat := 0
  /-- (a)(2), (b), (d). -/
  punitive : Nat := 0
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 21.202(a): "not later than the 180th day after the date the alleged
unlawful employment practice occurred". Gov't Code § 311.014(a): the first day
is excluded and the last included. -/
def s202a (occurred filed : Day) : Bool := filed ≤ occurred.plus 180

/-- H.B. 21, 87th Leg., § 3: the act "applies only to a sexual harassment
complaint based on conduct occurring on or after the effective date of this
Act"; a complaint based on earlier conduct "is governed by the law in effect on
the date the conduct occurred". § 4: "This Act takes effect September 1,
2021." -/
def a1Governs (occurred : Day) : Bool := date 2021 9 1 ≤ occurred

/-- The days to file for sexual harassment on `occurred`: (a-1)'s 300, or for
earlier conduct the 180 of the former § 21.202(a), which made no exception for
harassment. The one date given is taken both as the date of the conduct and,
under the former law, as the date of the practice. -/
def harassmentDays (occurred : Day) : Nat := if a1Governs occurred then 300 else 180

/-- § 21.202(a-1): "alleging sexual harassment must be filed not later than the
300th day after the date the alleged sexual harassment occurred"; 180 days for
harassment before 1 September 2021 (`harassmentDays`). -/
def s202a1 (occurred filed : Day) : Bool := filed ≤ occurred.plus (harassmentDays occurred)

/-- Each allegation on its own clock: (a-1), with H.B. 21's transition rule, for
sexual harassment, (a) otherwise. -/
def Allegation.onTime (al : Allegation) (filed : Day) : Bool :=
  match al.kind with
  | .sexualHarassment => s202a1 al.occurred filed
  | .otherPractice => s202a al.occurred filed

/-- § 21.202(b): "The commission shall dismiss an untimely complaint."
**A choice:** the allegations to dismiss are those late on their own clock, so a
complaint alleging sexual harassment does not lend its 300 days to another
practice. (a-1) measures from "the date the alleged sexual harassment
occurred", which says nothing about the other practice's date. The other
reading is `s202bWhole`; see `dismissal_readings_differ`. -/
def s202b (c : Complaint) : List Allegation :=
  c.allegations.filter fun al => !al.onTime c.filed

/-- Does the complaint allege sexual harassment that (a-1) governs, that is, on
or after 1 September 2021 (`a1Governs`)? -/
def allegesSexualHarassment (c : Complaint) : Bool :=
  c.allegations.any fun al => al.kind == .sexualHarassment && a1Governs al.occurred

/-- The other reading of (a), (a-1) and (b): the unit is the complaint. A
complaint alleging sexual harassment that (a-1) governs is "except[ed]" from
(a) and is timely if each harassment it alleges is timely under `s202a1`; any
other complaint must meet (a). `true` means the whole complaint is dismissed. -/
def s202bWhole (c : Complaint) : Bool :=
  if allegesSexualHarassment c then
    !c.allegations.all fun al => al.kind != .sexualHarassment || s202a1 al.occurred c.filed
  else
    !c.allegations.all fun al => s202a al.occurred c.filed

/-- "The second anniversary of the date": the same month and day two years on
(Gov't Code § 311.005(12): a year is 12 consecutive months).
**A choice:** the second anniversary of 29 February is 28 February (what
`plusYears` gives), by analogy with Gov't Code § 311.014(c), under which a
count of months that ends in a month too short "ends on the last day of that
month". § 311.014(c) speaks of months, not anniversaries; see
`feb29_two_readings`. -/
def secondAnniversary (d : Day) : Day := plusYears d 2

/-- The other reading for 29 February: the day after 28 February. -/
def secondAnniversaryMarch1 (d : Day) : Day :=
  let (y, m, dd) := d.ymd
  if m == 2 && dd == 29 then date (y + 2) 3 1 else plusYears d 2

/-- § 21.256: "A civil action may not be brought ... later than the second
anniversary of the date the complaint relating to the action is filed." -/
def s256 (complaintFiled actionBrought : Day) : Bool :=
  actionBrought ≤ secondAnniversary complaintFiled

/-- § 21.254: "Within 60 days after the date a notice of the right to file a
civil action is received, the complainant may bring a civil action". -/
def s254 (noticeReceived actionBrought : Day) : Bool := actionBrought ≤ noticeReceived.plus 60

/-- § 21.2585(a): compensatory and punitive damages only "on finding that a
respondent engaged in an unlawful intentional employment practice". -/
def s2585a (f : Finding) : Bool := f.intentional

/-- § 21.125(b): where the respondent would have taken the same action anyway,
the court "may not award damages or issue an order requiring an admission,
reinstatement, hiring, promotion, or back pay". `true` means the bar applies. -/
def s125b (f : Finding) : Bool := f.sameActionAnyway

/-- § 21.128(c): in an accommodation complaint, "damages may not be awarded
under Subchapter F if the respondent demonstrates good faith efforts". § 21.2585
is in Subchapter F. `true` means the bar applies. -/
def s128c (f : Finding) : Bool := f.involvesAccommodation && f.goodFaithAccommodationEfforts

/-- § 21.2585(b): punitive damages "against a respondent, other than a
respondent that is a governmental entity", on malice or reckless indifference. -/
def s2585b (r : Respondent) (f : Finding) : Bool := !r.governmental && f.maliceOrRecklessIndifference

/-- § 21.2585(c): compensatory damages "may not include" back pay, interest on
it, or other § 21.258(b) relief: they are the three loss fields, never back pay. -/
def s2585c (aw : Award) : Nat := aw.pastPecuniary + aw.futurePecuniary + aw.nonpecuniary

/-- § 21.2585(d), opening words: the sum of compensatory damages "for future
pecuniary losses, emotional pain, ... and other nonpecuniary losses and the
amount of punitive damages". Past pecuniary losses are not in the list. -/
def s2585dSum (r : Respondent) (f : Finding) (aw : Award) : Nat :=
  aw.futurePecuniary + aw.nonpecuniary + (if s2585b r f then aw.punitive else 0)

/-- (d)(1): "fewer than 101 employees" -/
def s2585d1 (n : Nat) : Bool := n < 101
/-- (d)(2): "more than 100 and fewer than 201 employees" -/
def s2585d2 (n : Nat) : Bool := 100 < n && n < 201
/-- (d)(3): "more than 200 and fewer than 501 employees" -/
def s2585d3 (n : Nat) : Bool := 200 < n && n < 501
/-- (d)(4): "more than 500 employees" -/
def s2585d4 (n : Nat) : Bool := 500 < n

def inBand : Band → Nat → Bool
  | .d1 => s2585d1 | .d2 => s2585d2 | .d3 => s2585d3 | .d4 => s2585d4

/-- The cap for each band: $50,000, $100,000, $200,000, $300,000. -/
def capOf : Band → Nat
  | .d1 => 50_000_00 | .d2 => 100_000_00 | .d3 => 200_000_00 | .d4 => 300_000_00

/-- The band of a headcount. -/
def bandOf (n : Nat) : Band :=
  if n < 101 then .d1 else if n < 201 then .d2 else if n < 501 then .d3 else .d4

/-- The cap for a respondent with `n` employees. -/
def cap (n : Nat) : Nat := capOf (bandOf n)

/-- § 21.2585(e): "the requisite number of employees must be employed by the
respondent for each of 20 or more calendar weeks" of one year. -/
def heldFor20 (weeks : List Nat) (p : Nat → Bool) : Bool := 20 ≤ (weeks.filter p).length

/-- (e): ... "in the current or preceding calendar year". -/
def s2585e (w : Workforce) (p : Nat → Bool) : Bool := heldFor20 w.current p || heldFor20 w.preceding p

/-- (d) with (e), literally: band `b` applies if in the current or preceding
year the headcount was in that band's range for 20 or more weeks. -/
def bandHolds (w : Workforce) (b : Band) : Bool := s2585e w (inBand b)

/-- The largest number employed in each of 20 or more weeks of one year. -/
def yearCount (weeks : List Nat) : Nat :=
  (weeks.filter fun n => heldFor20 weeks (n ≤ ·)).foldl max 0

/-- The number of employees for (d). **A choice:** "the requisite number"
is read as a floor: the largest `n` such that at least `n` were employed in
each of 20 or more weeks of the current year, or of the preceding year (weeks
of the two years are not pooled). This gives one band for every workforce,
unlike `bandHolds`; see `e_bands_can_overlap`, `e_bands_can_leave_gap`,
`pooling_weeks_differs`. -/
def employeesForCap (w : Workforce) : Nat := max (yearCount w.current) (yearCount w.preceding)

/-- The other reading of "current or preceding calendar year": weeks of both pooled. -/
def employeesPooled (w : Workforce) : Nat := yearCount (w.current ++ w.preceding)

/-- (d): the sum "may not exceed" the cap: the excess is cut off. -/
def capped (amount limit : Nat) : Nat := amount - (amount - limit)

/-- What § 21.2585 lets the complainant recover: past pecuniary losses in
full, plus the (d) sum cut to the cap; nothing without an intentional practice,
or where § 21.125(b) or § 21.128(c) bars damages. -/
def recovery (r : Respondent) (f : Finding) (aw : Award) : Nat :=
  if s2585a f && !s125b f && !s128c f then
    aw.pastPecuniary + capped (s2585dSum r f aw) (cap (employeesForCap r.workforce))
  else 0

/-- Back pay and damages, not attorney's fees or costs: back pay and its
interest (§ 21.258, outside § 21.2585 by (c)), unless § 21.125(b) bars back pay,
plus `recovery`.
**A choice:** § 21.128(c) bars only "damages", so back pay, which § 21.258(b)(1)
gives as "equitable relief" and § 21.125(b) names apart from damages, is kept. -/
def totalMoney (r : Respondent) (f : Finding) (aw : Award) : Nat :=
  (if s125b f then 0 else aw.backPay + aw.backPayInterest) + recovery r f aw

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.LA, "21.202"), (.LA, "21.256"), (.LA, "21.2585"), (.LA, "21.002"), (.LA, "21.141"),
   (.LA, "21.142"), (.LA, "21.125"), (.LA, "21.128"), (.LA, "21.201"), (.LA, "21.208"),
   (.LA, "21.252"), (.LA, "21.254"),
   (.LA, "21.258"), (.LA, "21.259"), (.LA, "1.002"), (.GV, "311.005"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### § 21.202 -/

/-- Counted from the same day, the sexual harassment deadline is never the
shorter: whatever is on time under (a) is on time under (a-1). -/
theorem harassment_deadline_never_shorter (d filed : Day) (h : s202a d filed = true) :
    s202a1 d filed = true := by
  simp [s202a, s202a1, harassmentDays, Day.le_def, Day.plus] at *
  split <;> omega

/-- …but the two clocks start at different events: (a) at "the alleged
unlawful employment practice", (a-1) at "the alleged sexual harassment". Under
§ 21.142 the practice is the employer's failure to act on harassment, which can
come later. Harassment on 1 January 2025 and a failure to act on 31 May (day
150): 17 November (day 320) would be within 180 days of the practice but is
past 300 days from the harassment.
Not a conflict, since (a) yields to (a-1), but "300 is longer than 180" holds
only when the start days agree. -/
theorem harassment_clock_starts_elsewhere :
    ∃ practice harassment filed : Day, harassment ≤ practice ∧
      s202a practice filed = true ∧ s202a1 harassment filed = false :=
  ⟨date 2025 5 31, date 2025 1 1, date 2025 11 17, by decide⟩

/-- **Two readings of (a-1) for a mixed complaint.** Sexual harassment and
race discrimination both on 1 January 2025, complaint filed on 8 September
(day 250). Allegation by
allegation (`s202b`), the race allegation is late under (a) and is dismissed;
reading the complaint as a unit (`s202bWhole`), it alleges sexual harassment,
is within 300 days of it, and nothing is dismissed. -/
theorem dismissal_readings_differ :
    ∃ c : Complaint, s202b c ≠ [] ∧ s202bWhole c = false :=
  ⟨⟨date 2025 9 8, [⟨.sexualHarassment, date 2025 1 1⟩, ⟨.otherPractice, date 2025 1 1⟩]⟩,
    by decide⟩

/-- The question arises only for complaints that allege sexual harassment:
otherwise the two readings dismiss the same complaints. -/
theorem readings_agree_without_harassment (c : Complaint)
    (h : ∀ al ∈ c.allegations, al.kind = .otherPractice) :
    (s202b c = []) ↔ s202bWhole c = false := by
  have hn : allegesSexualHarassment c = false := by
    simp only [allegesSexualHarassment, List.any_eq_false]
    intro al hal
    simp [h al hal]
  simp only [s202bWhole, hn, s202b, List.filter_eq_nil_iff, Bool.not_eq_true',
    Bool.not_eq_false', List.all_eq_true, Bool.false_eq_true, ite_false]
  constructor
  · intro hall al hal
    have := hall al hal
    simp [Allegation.onTime, h al hal] at this
    exact this
  · intro hall al hal
    simp [Allegation.onTime, h al hal, hall al hal]

/-! ### § 21.256 -/

/-- **29 February has no second anniversary**: two years after a leap year is
never a leap year. -/
theorem feb29_has_no_second_anniversary (y : Nat) (h : isLeapYear y = true) :
    isLeapYear (y + 2) = false := by
  simp [isLeapYear] at *
  omega

/-- So "the second anniversary" of a complaint filed on 29 February 2024 needs
a reading. An action brought on 1 March 2026 is timely if the anniversary is
1 March, late if it is 28 February (`s256`'s choice). -/
theorem feb29_two_readings :
    secondAnniversary (date 2024 2 29) = date 2026 2 28 ∧
    s256 (date 2024 2 29) (date 2026 3 1) = false ∧
    date 2026 3 1 ≤ secondAnniversaryMarch1 (date 2024 2 29) := by decide

/-- "The second anniversary" is not 730 days: from 1 March 2023 it is 731
days (29 February 2024 falls between), from 1 March 2024 it is 730. -/
theorem two_years_is_not_730_days :
    daysBetween (date 2023 3 1) (secondAnniversary (date 2023 3 1)) = 731 ∧
    daysBetween (date 2024 3 1) (secondAnniversary (date 2024 3 1)) = 730 := by decide

/-- § 21.254's 60 days after notice and § 21.256's two years both apply, and
the second can cut the first short. Complaint filed 10 January 2024, notice
received 20 December 2025, suit on 1 February 2026: 43 days after notice, but
after 10 January 2026. -/
theorem sixty_day_window_can_outrun_two_years :
    s254 (date 2025 12 20) (date 2026 2 1) = true ∧
    s256 (date 2024 1 10) (date 2026 2 1) = false := by decide

/-! ### § 21.2585(d)–(e): the bands and the cap -/

/-- The four bands of (d) cover every headcount, and only once: no gap at 100
or 101, 200 or 201, 500 or 501, and no overlap. -/
theorem bands_partition (n : Nat) (b : Band) : inBand b n = true ↔ b = bandOf n := by
  cases b <;> simp [inBand, bandOf, s2585d1, s2585d2, s2585d3, s2585d4] <;>
    (repeat' split) <;> simp_all <;> omega

/-- More employees never means a lower cap. -/
theorem cap_monotone (n m : Nat) (h : n ≤ m) : cap n ≤ cap m := by
  simp only [cap, bandOf]
  repeat' split
  all_goals simp [capOf]
  all_goals omega

/-- Every respondent has a cap, from $50,000 to $300,000. -/
theorem cap_range (n : Nat) : 50_000_00 ≤ cap n ∧ cap n ≤ 300_000_00 := by
  simp only [cap, bandOf]
  repeat' split
  all_goals simp [capOf]

/-- With a steady workforce of `n` in every week of both years, (e) makes no
difference: exactly one band holds, the band of `n`. -/
theorem steady_workforce_literal (n k : Nat) (hk : 20 ≤ k) (b : Band) :
    bandHolds ⟨List.replicate k n, List.replicate k n⟩ b = true ↔ b = bandOf n := by
  rw [← bands_partition]
  simp only [bandHolds, s2585e, heldFor20, List.filter_replicate, Bool.or_self]
  split <;> simp_all <;> omega

theorem foldl_max_replicate (a n k : Nat) :
    (List.replicate (k + 1) n).foldl max a = max a n := by
  induction k generalizing a with
  | zero => simp
  | succ k ih =>
    rw [List.replicate_succ, List.foldl_cons, ih]
    simp only [Nat.max_def]
    repeat' split
    all_goals omega

/-- The chosen count agrees: a steady `n` is counted as `n`. -/
theorem steady_workforce_choice (n k : Nat) (hk : 20 ≤ k) :
    employeesForCap ⟨List.replicate k n, List.replicate k n⟩ = n := by
  obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
  have hheld : heldFor20 (List.replicate (j + 1) n) (n ≤ ·) = true := by
    simp [heldFor20]
    omega
  simp [employeesForCap, yearCount, hheld, foldl_max_replicate]

/-- A year of 52 weeks: 26 at one headcount, 26 at another. -/
def halfAndHalf (x y : Nat) : List Nat := List.replicate 26 x ++ List.replicate 26 y

/-- **Read literally, (e) can put a respondent in two bands.** 50 employees
for 26 weeks and 600 for 26 weeks: "fewer than 101" for 20 or more weeks
((d)(1), $50,000) and "more than 500" for 20 or more weeks ((d)(4),
$300,000). The chosen count is 600. -/
theorem e_bands_can_overlap :
    bandHolds ⟨halfAndHalf 50 600, halfAndHalf 50 600⟩ .d1 = true ∧
    bandHolds ⟨halfAndHalf 50 600, halfAndHalf 50 600⟩ .d4 = true ∧
    employeesForCap ⟨halfAndHalf 50 600, halfAndHalf 50 600⟩ = 600 := by decide

/-- A year of 52 weeks, 13 in each band. -/
def quarters : List Nat :=
  List.replicate 13 50 ++ List.replicate 13 150 ++ List.replicate 13 300 ++ List.replicate 13 600

/-- **Read literally, (e) can put a respondent in no band.** 13 weeks each at
50, 150, 300 and 600 employees, both years: no band's range is held for 20
weeks, so (d) names no cap. The chosen count is 300 (at least 300 in 26 weeks),
band (d)(3). -/
theorem e_bands_can_leave_gap :
    (∀ b, bandHolds ⟨quarters, quarters⟩ b = false) ∧
    employeesForCap ⟨quarters, quarters⟩ = 300 := by
  refine ⟨?_, by decide⟩
  intro b
  cases b <;> decide

/-- A year of 52 weeks: 600 employees for 10, 50 for 42. -/
def tenBusyWeeks : List Nat := List.replicate 10 600 ++ List.replicate 42 50

/-- **Pooling the two years matters.** More than 500 employees for 10 weeks in
each year: 20 weeks pooled, but not 20 "in the current or preceding calendar
year" taken one at a time. -/
theorem pooling_weeks_differs :
    employeesForCap ⟨tenBusyWeeks, tenBusyWeeks⟩ = 50 ∧
    employeesPooled ⟨tenBusyWeeks, tenBusyWeeks⟩ = 600 := by decide +kernel

/-! ### § 21.2585(a)–(d): what is recovered -/

/-- Cutting off the excess is taking the smaller of award and cap. -/
theorem capped_eq_min (amount limit : Nat) : capped amount limit = min amount limit := by
  simp only [capped]
  omega

/-- The capped heads of damages never exceed the cap, and an award under the
cap is recovered in full. -/
theorem recovery_bounds (r : Respondent) (f : Finding) (aw : Award) :
    recovery r f aw ≤ aw.pastPecuniary + cap (employeesForCap r.workforce) ∧
    (s2585a f = true → s125b f = false → s128c f = false →
      s2585dSum r f aw ≤ cap (employeesForCap r.workforce) →
      recovery r f aw = aw.pastPecuniary + s2585dSum r f aw) := by
  simp only [recovery, capped]
  constructor
  · split <;> omega
  · intro ha hb hc hle
    simp [ha, hb, hc]
    omega

/-- **Past pecuniary losses are outside the cap.** (d) lists "future pecuniary
losses" and nonpecuniary losses, not past ones. A respondent with 50 employees
(cap $50,000) found to have caused $80,000 of past medical expenses and
$100,000 of mental anguish pays $130,000 under § 21.2585. -/
theorem past_pecuniary_outside_cap :
    recovery { workforce := ⟨List.replicate 52 50, []⟩ } {}
      { pastPecuniary := 80_000_00, nonpecuniary := 100_000_00 } = 130_000_00 := by decide

/-- Against a governmental entity, the amount of punitive damages found makes
no difference to what is recovered, whatever malice is shown. (b) -/
theorem government_punitive_irrelevant (r : Respondent) (f : Finding) (aw : Award) (p : Nat)
    (hg : r.governmental = true) :
    recovery r f { aw with punitive := p } = recovery r f aw := by
  simp [recovery, s2585dSum, s2585b, hg]

/-- Against a private respondent, punitive damages count against the same cap
as the capped compensatory damages: once the cap is reached, more punitive
damages add nothing. -/
theorem punitive_shares_the_cap (r : Respondent) (f : Finding) (aw : Award) (p : Nat)
    (hfull : cap (employeesForCap r.workforce) ≤ aw.futurePecuniary + aw.nonpecuniary) :
    recovery r f { aw with punitive := p } = recovery r f aw := by
  simp only [recovery, s2585dSum, capped]
  cases s2585a f <;> cases s125b f <;> cases s128c f <;> cases s2585b r f <;> simp <;> omega

/-- **Back pay is never capped.** (c) keeps it out of compensatory damages, so
unless § 21.125(b) bars it, each dollar of back pay found is a dollar more
recovered. -/
theorem back_pay_not_capped (r : Respondent) (f : Finding) (aw : Award) (x : Nat)
    (h : s125b f = false) :
    totalMoney r f { aw with backPay := aw.backPay + x } = totalMoney r f aw + x := by
  simp [totalMoney, recovery, s2585dSum, h]
  omega

/-- No § 21.2585 damages without an intentional practice; back pay may remain. (a) -/
theorem no_damages_without_intent (r : Respondent) (aw : Award) :
    totalMoney r { intentional := false } aw = aw.backPay + aw.backPayInterest := by
  simp [totalMoney, recovery, s2585a, s125b]

/-- **Same action anyway: neither damages nor back pay**, whatever was intended
and however malicious. § 21.125(b) still lets the court award "attorney's fees
and costs demonstrated to be directly attributable only to the pursuit of a
complaint under Subsection (a)", which `totalMoney` does not count. -/
theorem same_action_no_money (r : Respondent) (f : Finding) (aw : Award)
    (h : s125b f = true) : totalMoney r f aw = 0 := by
  simp [totalMoney, recovery, h]

/-- Good-faith accommodation efforts take away the damages and leave the back
pay. § 21.128(c) -/
theorem good_faith_leaves_back_pay (r : Respondent) (f : Finding) (aw : Award)
    (h : s128c f = true) (hb : s125b f = false) :
    recovery r f aw = 0 ∧ totalMoney r f aw = aw.backPay + aw.backPayInterest := by
  simp [totalMoney, recovery, h, hb]

/-! ### Worked cases -/

-- 100 employees all year: $50,000 cap; 101: $100,000.
example : cap (employeesForCap ⟨List.replicate 52 100, []⟩) = 50_000_00 := by decide
example : cap (employeesForCap ⟨List.replicate 52 101, []⟩) = 100_000_00 := by decide
-- A 300-employee private employer acting with malice: $150,000 anguish and
-- $250,000 punitive are cut to $200,000; $40,000 back pay is added on top.
example : totalMoney { workforce := ⟨List.replicate 52 300, []⟩ }
    { maliceOrRecklessIndifference := true }
    { backPay := 40_000_00, nonpecuniary := 150_000_00, punitive := 250_000_00 }
    = 240_000_00 := by decide
-- The same facts against a governmental entity: no punitive damages; $190,000.
example : totalMoney { governmental := true, workforce := ⟨List.replicate 52 300, []⟩ }
    { maliceOrRecklessIndifference := true }
    { backPay := 40_000_00, nonpecuniary := 150_000_00, punitive := 250_000_00 }
    = 190_000_00 := by decide
-- The 300-employee employer would have discharged anyway (§ 21.125(b)): no
-- damages and no back pay.
#guard totalMoney { workforce := ⟨List.replicate 52 300, []⟩ } { sameActionAnyway := true }
  { backPay := 40_000_00, nonpecuniary := 150_000_00 } == 0
-- Good-faith accommodation efforts (§ 21.128(c)): no damages; back pay stays.
-- Efforts outside an accommodation complaint bar nothing.
#guard recovery { workforce := ⟨List.replicate 52 50, []⟩ }
  { involvesAccommodation := true, goodFaithAccommodationEfforts := true }
  { nonpecuniary := 30_000_00 } == 0
#guard totalMoney { workforce := ⟨List.replicate 52 50, []⟩ }
  { involvesAccommodation := true, goodFaithAccommodationEfforts := true }
  { backPay := 10_000_00, nonpecuniary := 30_000_00 } == 10_000_00
#guard recovery { workforce := ⟨List.replicate 52 50, []⟩ }
  { goodFaithAccommodationEfforts := true } { nonpecuniary := 30_000_00 } == 30_000_00
-- Harassment on 1 July 2021, before H.B. 21: a complaint on 1 April 2022 (day 274) is
-- late. On 31 August 2021 the limit is still day 180; from 1 September it is day 300.
#guard s202b ⟨date 2022 4 1, [⟨.sexualHarassment, date 2021 7 1⟩]⟩ != []
#guard !s202a1 (date 2021 8 31) (date 2022 2 28)
#guard s202a1 (date 2021 9 1) (date 2022 6 28) && !s202a1 (date 2021 9 1) (date 2022 6 29)
-- Race discrimination on 1 January 2025: a complaint on 30 June (day 180) is on time, on
-- 1 July it is not; for sexual harassment on 1 January, 28 October (day 300) is on time
-- and 29 October is not.
example : s202b ⟨date 2025 6 30, [⟨.otherPractice, date 2025 1 1⟩]⟩ = [] ∧
    s202b ⟨date 2025 7 1, [⟨.otherPractice, date 2025 1 1⟩]⟩ ≠ [] ∧
    s202b ⟨date 2025 10 28, [⟨.sexualHarassment, date 2025 1 1⟩]⟩ = [] ∧
    s202b ⟨date 2025 10 29, [⟨.sexualHarassment, date 2025 1 1⟩]⟩ ≠ [] := by decide
-- Complaint filed 15 June 2025: suit by 15 June 2027 is in time, 16 June is not.
example : s256 (date 2025 6 15) (date 2027 6 15) = true ∧
    s256 (date 2025 6 15) (date 2027 6 16) = false := by decide

/-! ## Weekends and holidays (Gov't Code § 311.014(b)) -/

/-- The last day of a period, carried past a weekend or holiday. -/
def extended (holiday : Holidays) (d : Day) : Day := d.rollPast fun x => isWeekend x || holiday x

/-- `s202a` with § 311.014(b). -/
def s202aOn (holiday : Holidays) (occurred filed : Day) : Bool :=
  filed ≤ extended holiday (occurred.plus 180)

/-- `s202a1` with § 311.014(b). -/
def s202a1On (holiday : Holidays) (occurred filed : Day) : Bool :=
  filed ≤ extended holiday (occurred.plus (harassmentDays occurred))

/-- `s254` with § 311.014(b). -/
def s254On (holiday : Holidays) (noticeReceived actionBrought : Day) : Bool :=
  actionBrought ≤ extended holiday (noticeReceived.plus 60)

/-- `s256` with § 311.014(b): the period ending on the second anniversary. -/
def s256On (holiday : Holidays) (complaintFiled actionBrought : Day) : Bool :=
  actionBrought ≤ extended holiday (secondAnniversary complaintFiled)

/-- 13 June 2026 is a Saturday. -/
example : s256 (date 2024 6 13) (date 2026 6 15) = false ∧
    s256On noHolidays (date 2024 6 13) (date 2026 6 15) = true := by decide

/-- An act of 1 June 2026: day 180 is Saturday 28 November, so Monday the 30th is in
time. -/
example : s202a (date 2026 6 1) (date 2026 11 30) = false ∧
    s202aOn noHolidays (date 2026 6 1) (date 2026 11 30) = true ∧
    s202aOn noHolidays (date 2026 6 1) (date 2026 12 1) = false := by decide

-- Harassment on 31 August 2021, before H.B. 21: day 180 is Sunday 27 February 2022, so
-- Monday the 28th is in time.
#guard s202a1On noHolidays (date 2021 8 31) (date 2022 2 28)
#guard !s202a1On noHolidays (date 2021 8 31) (date 2022 3 1)

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `s202b` and `dismissal_readings_differ` depend on this. -/
def mixedComplaintDeadline : OpenQuestion where
  sections := [(.LA, "21.202")]
  question := "When a complaint alleges sexual harassment and also another unlawful employment \
    practice, does § 21.202(a-1)'s 300-day period govern the whole complaint, or does each other \
    practice still have to be filed within 180 days under § 21.202(a)?"
  assumed := "Each allegation on its own clock: the other practice is dismissed under § 21.202(b) \
    if late under (a) (`s202b`), not the whole-complaint reading (`s202bWhole`)."

/-- `secondAnniversary`, `s256` and `feb29_two_readings` depend on this. -/
def feb29Anniversary : OpenQuestion where
  sections := [(.LA, "21.256"), (.GV, "311.014")]
  question := "When a complaint is filed on 29 February, what is 'the second anniversary of the \
    date the complaint ... is filed' under § 21.256: 28 February or 1 March two years later?"
  assumed := "28 February, by analogy with Gov't Code § 311.014(c) (`secondAnniversary`)."

/-- `employeesForCap`, `recovery` and `e_bands_can_overlap`/`e_bands_can_leave_gap` depend on this. -/
def headcountForCap : OpenQuestion where
  sections := [(.LA, "21.2585")]
  question := "Under § 21.2585(e), how is 'the requisite number of employees ... for each of 20 or \
    more calendar weeks' applied to the bands of (d), which have upper limits, when the headcount \
    varies, so that a respondent meets two bands' ranges for 20 weeks, or none?"
  assumed := "The headcount is the largest number employed in each of 20 or more weeks of one year \
    (a floor), and the band is the band of that number (`employeesForCap`)."

/-- `employeesForCap` and `pooling_weeks_differs` depend on this. -/
def poolingYears : OpenQuestion where
  sections := [(.LA, "21.2585")]
  question := "Under § 21.2585(e), must the 20 or more calendar weeks all fall in the current \
    calendar year or all in the preceding one, or may weeks of the two years be added together?"
  assumed := "All in one year (`employeesForCap`), not pooled (`employeesPooled`)."

/-- `s128c`, `totalMoney` and `good_faith_leaves_back_pay` depend on this. -/
def accommodationBackPay : OpenQuestion where
  sections := [(.LA, "21.128"), (.LA, "21.258"), (.LA, "21.125")]
  question := "When the respondent demonstrates the good faith accommodation efforts of \
    § 21.128(c), so that 'damages may not be awarded under Subchapter F', may the court still \
    award back pay?"
  assumed := "Yes: back pay is equitable relief under § 21.258(b), not damages, and only \
    damages are barred (`totalMoney`)."

theorem accommodationBackPay_settled : Settled accommodationBackPay := sorry
theorem mixedComplaintDeadline_settled : Settled mixedComplaintDeadline := sorry
theorem feb29Anniversary_settled : Settled feb29Anniversary := sorry
theorem headcountForCap_settled : Settled headcountForCap := sorry
theorem poolingYears_settled : Settled poolingYears := sorry

end CaseLaw

end TxLaw.Rules.LA.EmploymentDiscriminationRemedies
