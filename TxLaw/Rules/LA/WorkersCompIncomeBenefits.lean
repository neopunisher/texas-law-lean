import TxLaw.Rules.Core

/-!
# Labor Code §§ 408.061, 408.062, 408.082, 408.083, 408.103, 408.121, 408.126:
# workers' compensation temporary and impairment income benefits

What seven sections of the Workers' Compensation Act say about the weekly amount
of temporary income benefits (TIBs) and impairment income benefits (IIBs), the
waiting period before income benefits accrue, and how long IIBs run. Written
from the official text as downloaded (current through 2025):

1. **Types** – the facts the sections ask about.
2. **The text, clause by clause** – one definition per subdivision, named
   `s061a`, `s082b`, `s103a2` … after the section (last three digits) and
   subdivision.
3. **Statements and proofs** – what follows from the text as written.

Money is in cents. Days are whole days numbered from the date of the injury
(day 0). A week is seven consecutive days (Gov't Code § 311.005(10)). The state
average weekly wage (§ 408.047) is published each year, not printed in the
statute, so it is a parameter (`saww`); every figure used for it below is made
up for the example.

Things the text leaves open are stated as theorems rather than settled quietly:

* § 408.103(a)(1) and (a)(2) are joined by "or", and the (b) cap can leave the
  75 percent tier *below* the 70 percent tier (`a_gives_two_amounts`). The
  specific clause is taken to control, which is a recorded choice.
* The (b) cap and the § 408.062 minimum can collide; the text does not say
  which is applied last (`b_order_matters_iff`, `a_gives_two_amounts`).
* "Rounded to the nearest whole dollar" has no rule for exactly 50 cents
  (`nearest_dollar_tie`), and in § 408.061(b) does not say whether the wage or
  the product is rounded (`rounding_attachment_matters`).
* § 408.082(b) sends a disability that begins within eight days of the injury
  to the *injury* date for its accrual day, so a later onset means a shorter
  wait, down to none on the eighth day (`pays_every_day_iff`).
* § 408.121(a) lists two endings for IIBs; § 408.083 adds a third
  (`a1_can_outlast_401_weeks`), which `iibEnds` and `iibDays` apply.

Gov't Code § 311.014(b), which carries the last day of a period past a weekend or
holiday, is applied by `s121bOn` (the carrier's time to begin payment) only.

Not modelled: entitlement itself (§§ 408.101, 408.122: disability, maximum
medical improvement, objective findings); how the average weekly wage is found
(§§ 408.041–408.0446); the presumptions and rebuttal in § 408.103(b)(1)–(3),
(c) and the reporting duty in (d) (which still names the Texas Employment
Commission; § 301.001(c) reads that as the Texas Workforce Commission); what
makes an offer "bona fide" in (e);
§ 408.061(c)–(e) (supplemental, death and lifetime benefits) and the October 1
computation in § 408.061(f), § 408.062(b); reductions, commutation and
acceleration of IIBs (§§ 408.127–408.129); contribution (§ 408.084); whether an
injury is an occupational disease (§ 408.083(b) takes it as given); interest and
monthly payment (§§ 408.064, 408.081).
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.WorkersCompIncomeBenefits

/-! ## 1. Types -/

/-- What § 408.103 asks about an employee for one week of temporary income benefits. -/
structure Tib where
  /-- "the employee's average weekly wage" (§ 408.041), in cents. § 408.103(a) -/
  aww : Cents := 0
  /-- "the employee's weekly earnings after the injury", what was actually
  earned that week, in cents. § 408.103(a) -/
  earningsAfter : Cents := 0
  /-- "the weekly wage for the position offered", if the employee was offered a
  bona fide position the employee is reasonably capable of performing; `none`
  if there was no such offer. § 408.103(e) -/
  offeredWage : Option Cents := none
  /-- What "the employee earns ... an hour", in cents. The text does not say as
  of when (before the injury, or now). § 408.103(a)(2) -/
  hourly : Cents
  /-- Which week this is, 1 being the first. The text says "for the first 26
  weeks" without saying of what. § 408.103(a)(2) -/
  week : Nat := 1
  /-- "the employee's actual earnings for the previous year", as a weekly
  figure, in cents. § 408.103(b)
  **A choice:** (b) speaks of earnings for a year but caps a weekly benefit; the
  weekly figure is taken because the presumptions in (b)(1) and (b)(2) divide by
  52 and 13. (b)(3) gives no divisor. -/
  prevYearWeekly : Cents
  deriving DecidableEq, Repr

/-- What § 408.082 asks about a disability. -/
structure Disability where
  /-- Days from the date of the injury to the date the disability begins; 0 is
  "at once after the injury occurs". § 408.082(b) -/
  onset : Nat := 0
  /-- Days the disability continues after the date it begins. § 408.082(a)–(c)
  **A choice:** the date it begins is not counted and the last day is, as
  Gov't Code § 311.014(a) counts a period of days; (a)–(c) all use this count. -/
  days : Nat := 0
  deriving DecidableEq, Repr

/-- What § 408.121 asks about. Days are counted from the date of the injury. -/
structure Iib where
  /-- The impairment rating in whole percentage points (§ 401.011(24)). § 408.121(a)(1) -/
  rating : Nat := 0
  /-- The day the employee reaches maximum medical improvement. § 408.121(a) -/
  mmi : Nat := 0
  /-- The day of the employee's death, if the employee has died. § 408.121(a)(2) -/
  death : Option Nat := none
  /-- "the carrier's reasonable assessment of the correct rating", if the
  carrier disputes the rating. § 408.121(c) -/
  carrierRating : Option Nat := none
  /-- If the employee "incurs an occupational disease", "the date on which
  benefits began to accrue"; `none` for any other injury. § 408.083(b) -/
  diseaseAccrual : Option Nat := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "rounded to the nearest whole dollar": `pct` percent of `saww` cents, to the
nearest dollar, in cents. `pct * saww` is in hundredths of a cent, so a dollar
is 10,000 and half a dollar 5,000.
**A choice:** exactly 50 cents goes up. §§ 408.061–408.062 do not say; Labor
Code § 207.002(c)(2), the section § 408.047 borrows its wage figure from, rounds
50 cents up for unemployment benefits. See `nearest_dollar_tie`.
**A choice:** the product is rounded, not the wage. The last-antecedent canon
favours rounding the wage in § 408.061, where no comma precedes "rounded"; the
comma in § 408.062(a), and the aim of a whole-dollar maximum and minimum, favour
rounding the product. The product is chosen. See `rounding_attachment_matters`. -/
def nearestDollar (pct : Nat) (saww : Cents) : Cents := (pct * saww + 5000) / 10000 * 100

/-- § 408.061(a): a weekly temporary income benefit "may not exceed 100 percent
of the state average weekly wage ... rounded to the nearest whole dollar".
§ 408.061(g): the figure in effect on the date of injury governs throughout. -/
def s061a (saww : Cents) : Cents := nearestDollar 100 saww

/-- § 408.061(b): a weekly impairment income benefit "may not exceed 70 percent
of the state average weekly wage rounded to the nearest whole dollar". -/
def s061b (saww : Cents) : Cents := nearestDollar 70 saww

/-- § 408.062(a): "The minimum weekly income benefit is 15 percent of the state
average weekly wage ..., rounded to the nearest whole dollar." § 408.062(c): the
figure in effect on the date of injury governs throughout. -/
def s062a (saww : Cents) : Cents := nearestDollar 15 saww

/-- "Subject to Sections 408.061 and 408.062" (§§ 408.103(a), 408.126): no more
than the maximum, no less than the minimum.
**A choice:** the minimum lifts any amount the formula gives, however small.
§ 408.062 states no threshold. See `floor_can_exceed_wage_loss`. -/
def subjectTo (lo hi amount : Cents) : Cents := max lo (min amount hi)

/-- A percentage of an amount of money.
**A choice:** a fraction of a cent is dropped. The sections round the maximum
and minimum but say nothing about rounding the benefit itself. -/
def pctOf (pct : Nat) (amount : Cents) : Cents := amount * pct / 100

/-- § 408.103(e): on a bona fide offer, "the employee's weekly earnings after the
injury are equal to the weekly wage for the position offered".
**A choice:** read literally, the offered wage replaces actual earnings whether
they are lower or higher. See `e_offer_below_actual_earnings`. -/
def s103e (f : Tib) : Cents := f.offeredWage.getD f.earningsAfter

/-- § 408.103(a): "the amount computed by subtracting the employee's weekly
earnings after the injury from the employee's average weekly wage". Nothing is
left when earnings reach the wage. -/
def s103aLoss (f : Tib) : Cents := f.aww - s103e f

/-- § 408.103(a)(1): "70 percent of the amount computed", subject to §§ 408.061
and 408.062. -/
def s103a1 (saww : Cents) (f : Tib) : Cents :=
  subjectTo (s062a saww) (s061a saww) (pctOf 70 (s103aLoss f))

/-- § 408.103(a)(2), the condition: "for the first 26 weeks ... if the employee
earns less than $10 an hour". -/
def s103a2Applies (f : Tib) : Bool := f.week ≤ 26 && f.hourly < 10_00

/-- § 408.103(b): a benefit under (a)(2) "may not exceed the employee's actual
earnings for the previous year". -/
def s103b (f : Tib) (amount : Cents) : Cents := min amount f.prevYearWeekly

/-- § 408.103(a)(2): "75 percent of the amount computed", subject to §§ 408.061
and 408.062, and then to the cap in (b).
**A choice:** the (b) cap is applied last, because (b) speaks of "a temporary
income benefit under Subsection (a)(2)", which is the amount after the opening
words of (a) have done their work. See `b_order_matters_iff`. -/
def s103a2 (saww : Cents) (f : Tib) : Cents :=
  s103b f (subjectTo (s062a saww) (s061a saww) (pctOf 75 (s103aLoss f)))

/-- The other order: the (b) cap first, the § 408.062 minimum last. -/
def s103a2FloorLast (saww : Cents) (f : Tib) : Cents :=
  subjectTo (s062a saww) (s061a saww) (s103b f (pctOf 75 (s103aLoss f)))

/-- § 408.103(a): the weekly temporary income benefit.
**A choice:** (a)(1) and (a)(2) are joined by "or" and (a)(1) has no condition,
so both apply to a low-wage employee in the first 26 weeks. The specific clause
is taken to control the general one. See `a_gives_two_amounts`.
Entitlement (§ 408.101(a): a "disability", § 401.011(16)) is assumed, not
tested: when earnings reach the wage the loss is 0 and this still returns the
§ 408.062 minimum, although such an employee has no disability and so no
entitlement. -/
def weeklyTib (saww : Cents) (f : Tib) : Cents :=
  if s103a2Applies f then s103a2 saww f else s103a1 saww f

/-- § 408.126: "Subject to Sections 408.061 and 408.062, an impairment income
benefit is equal to 70 percent of the employee's average weekly wage." -/
def s126 (saww aww : Cents) : Cents := subjectTo (s062a saww) (s061b saww) (pctOf 70 aww)

/-- § 408.082(a): income benefits "may not be paid ... for an injury that does
not result in disability for at least one week". True when (a) does not bar payment. -/
def s082a (d : Disability) : Bool := 7 ≤ d.days

/-- § 408.082(b), the condition of the first sentence: "If the disability
continues for longer than one week". -/
def s082bApplies (d : Disability) : Bool := 7 < d.days

/-- § 408.082(b): the day weekly income benefits begin to accrue. First
sentence: "the eighth day after the date of the injury". Second sentence, only
"[i]f the disability does not begin at once after the injury occurs or within
eight days of the occurrence": "the eighth day after the date on which the
disability began".
**A choice:** an onset on the eighth day itself is "within eight days". -/
def s082b (d : Disability) : Nat := if 8 < d.onset then d.onset + 8 else 8

/-- § 408.082(c): "If the disability continues for two weeks or longer after the
date it begins, compensation shall be computed from the date the disability begins." -/
def s082c (d : Disability) : Bool := 14 ≤ d.days

/-- Days of disability for which income benefits are computed under § 408.082:
every day from the onset under (c); from the accrual day through the last day
(`onset + days`) under (b); none otherwise. -/
def paidDays (d : Disability) : Nat :=
  if s082c d then d.days + 1
  else if s082bApplies d then d.onset + d.days + 1 - s082b d
  else 0

/-- § 408.121(a): entitlement "begins on the day after the date the employee
reaches maximum medical improvement". -/
def s121aBegins (f : Iib) : Nat := f.mmi + 1

/-- § 408.121(a)(1): "the date of expiration of a period computed at the rate of
three weeks for each percentage point of impairment".
**A choice:** the period starts when entitlement begins; (a)(1) does not say. -/
def s121a1 (f : Iib) : Nat := f.mmi + 7 * (3 * f.rating)

/-- § 408.121(a): entitlement "ends on the earlier of" the (a)(1) date or
"(2) the date of the employee's death".
**A choice:** an entitlement that "ends on" a date includes that date, so the
day of death is counted as the last day; § 408.081(d) ("terminates on the death
of the employee") could be read to exclude it. -/
def s121aEnds (f : Iib) : Nat :=
  match f.death with
  | some d => min (s121a1 f) d
  | none => s121a1 f

/-- § 408.083(a): eligibility for temporary, impairment and supplemental income
benefits "terminates on the expiration of 401 weeks after the date of injury". -/
def s083a : Nat := 7 * 401

/-- § 408.083: the last day of eligibility, numbered from the date of the injury.
(a), or for an occupational disease (b): 401 weeks "after the date on which
benefits began to accrue".
**A choice:** the last of the 401 weeks is not carried past a weekend or holiday
by Gov't Code § 311.014(b). -/
def s083 (f : Iib) : Nat := f.diseaseAccrual.getD 0 + s083a

/-- The last day of impairment income benefits: the § 408.121(a) end, or the
§ 408.083 termination of eligibility if that comes first. -/
def iibEnds (f : Iib) : Nat := min (s121aEnds f) (s083 f)

/-- Days of entitlement to impairment income benefits: from the day § 408.121(a)
begins them through `iibEnds`. -/
def iibDays (f : Iib) : Nat := iibEnds f + 1 - s121aBegins f

/-- § 408.121(b): the carrier "shall begin to pay ... not later than the fifth
day after the date on which the insurance carrier receives the doctor's report
certifying maximum medical improvement". This is the fifth day itself; `s121bOn`
is the last day to begin when that day is a weekend or holiday. -/
def s121b (reportReceived : Nat) : Nat := reportReceived + 5

/-- § 408.121(b) with Gov't Code § 311.014(b) (Labor Code § 1.002): if the fifth
day is a Saturday, Sunday or legal holiday, the period "is extended to include the
next day that is not". A calendar day, not a day numbered from the injury, because
the weekday matters; `holiday` marks the legal holidays. -/
def s121bOn (holiday : Holidays) (reportReceived : Day) : Day :=
  (reportReceived.plus 5).rollPast fun d => isWeekend d || holiday d

/-- § 408.121(b)–(c): the weeks the carrier must pay for meanwhile, "a period
based on the impairment rating, unless that rating is disputed", and then on
"the carrier's reasonable assessment of the correct rating". -/
def s121c (f : Iib) : Nat := 3 * f.carrierRating.getD f.rating

/-! ## 3. Statements and proofs -/

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.LA, "408.061"), (.LA, "408.062"), (.LA, "408.082"), (.LA, "408.103"),
   (.LA, "408.121"), (.LA, "408.126"), (.LA, "408.047"), (.LA, "408.041"),
   (.LA, "408.081"), (.LA, "408.083"), (.LA, "408.101"), (.LA, "408.102"),
   (.LA, "408.104"), (.LA, "408.122"), (.LA, "408.127"), (.LA, "408.003"),
   (.LA, "401.011"), (.LA, "301.001"), (.LA, "207.002"), (.LA, "1.002"),
   (.GV, "311.002"), (.GV, "311.005"), (.GV, "311.014")]

#guard citesExist cites

/-- `omega` does not look through the `Cents` abbreviation; this unfolds it first. -/
local macro "omega_cents" : tactic => `(tactic| ((try unfold Cents at *); omega))

/-! ### §§ 408.061–408.062: the maximum and the minimum -/

/-- The rounded figure is within 50 cents of the exact percentage (stated in
hundredths of a cent), and is a whole number of dollars. -/
theorem nearest_dollar_is_nearest (pct saww : Nat) :
    nearestDollar pct saww * 100 ≤ pct * saww + 5000 ∧
    pct * saww < nearestDollar pct saww * 100 + 5000 ∧
    nearestDollar pct saww % 100 = 0 := by
  unfold nearestDollar
  generalize pct * saww = n
  omega_cents

/-- **The text does not say what "nearest" means at exactly 50 cents.** With a
state average weekly wage of $990.00 the minimum is 15 percent = $148.50, and
$148 and $149 are equally near. This file gives $149. -/
theorem nearest_dollar_tie :
    15 * 990_00 = 148_50 * 100 ∧ 149_00 - 148_50 = 148_50 - 148_00 ∧
    nearestDollar 15 990_00 = 149_00 := by decide

/-- **§ 408.061(b) does not say what is rounded.** "70 percent of the state
average weekly wage rounded to the nearest whole dollar": at a wage of $1,000.60,
70 percent is $700.42, which rounds to $700.00; rounding the wage first gives
$1,001, and 70 percent of that is $700.70. Neither rounding lands on a
50-cent tie, so the difference does not depend on `nearest_dollar_tie`. -/
theorem rounding_attachment_matters :
    70 * 1_000_60 = 700_42 * 100 ∧ nearestDollar 70 1_000_60 = 700_00 ∧
    nearestDollar 100 1_000_60 = 1_001_00 ∧ pctOf 70 (nearestDollar 100 1_000_60) = 700_70 := by
  decide

/-- The minimum never exceeds the impairment maximum, which never exceeds the
temporary maximum: the limits of §§ 408.061 and 408.062 can always both be met. -/
theorem min_le_max (saww : Cents) : s062a saww ≤ s061b saww ∧ s061b saww ≤ s061a saww := by
  simp only [s062a, s061a, s061b, nearestDollar]
  omega_cents

/-! ### § 408.103: temporary income benefits -/

/-- The (a)(1) benefit and the impairment income benefit are always between
the minimum and their own maximum. -/
theorem a1_and_s126_within_bounds (saww : Cents) (f : Tib) (aww : Cents) :
    (s062a saww ≤ s103a1 saww f ∧ s103a1 saww f ≤ s061a saww) ∧
    (s062a saww ≤ s126 saww aww ∧ s126 saww aww ≤ s061b saww) := by
  have := min_le_max saww
  simp only [s103a1, s126, subjectTo]
  omega_cents

/-- No temporary income benefit exceeds the § 408.061(a) maximum, whichever clause applies. -/
theorem weeklyTib_le_max (saww : Cents) (f : Tib) : weeklyTib saww f ≤ s061a saww := by
  have := min_le_max saww
  simp only [weeklyTib, s103a2, s103a1, s103b, subjectTo]
  split <;> omega_cents

/-- The benefit is at least the § 408.062 minimum unless (a)(2) applies and the
previous year's earnings fall below that minimum. -/
theorem weeklyTib_ge_min (saww : Cents) (f : Tib)
    (h : s103a2Applies f = false ∨ s062a saww ≤ f.prevYearWeekly) :
    s062a saww ≤ weeklyTib saww f := by
  have := min_le_max saww
  simp only [weeklyTib, s103a2, s103a1, s103b, subjectTo]
  split <;> simp_all <;> omega_cents

/-- Which of the (b) cap and the minimum is applied last matters exactly when
the previous year's weekly earnings are below the minimum. -/
theorem b_order_matters_iff (saww : Cents) (f : Tib) :
    s103a2 saww f = s103a2FloorLast saww f ↔ s062a saww ≤ f.prevYearWeekly := by
  have := min_le_max saww
  simp only [s103a2, s103a2FloorLast, s103b, subjectTo]
  omega_cents

/-- The 75 percent tier pays at least the 70 percent tier exactly when the (b)
cap does not cut below the 70 percent figure; where the cap does not bite, it
never pays less. -/
theorem a2_at_least_a1_iff (saww : Cents) (f : Tib) :
    s103a1 saww f ≤ s103a2 saww f ↔ s103a1 saww f ≤ f.prevYearWeekly := by
  simp only [s103a2, s103a1, s103b, subjectTo, pctOf]
  omega_cents

/-- **(a)(1) and (a)(2) give two amounts for one set of facts, and the "higher"
tier can be the lower.** An employee paid $9.50 an hour, average weekly wage
$380, previous year $100 a week, first week, state average weekly wage $1,107:
(a)(1), which has no condition, gives 70 percent = $266; (a)(2) gives 75
percent = $285, cut by (b) to $100 (below the $166 minimum of § 408.062, so the
(b) cap and the minimum collide), or $166 if the minimum is applied last. "Or"
does not say which clause governs. Taking the specific clause to control, as
`weeklyTib` does, is the usual rule of construction; it leaves this employee
with less than (a)(1) alone would. -/
theorem a_gives_two_amounts :
    ∃ (saww : Cents) (f : Tib), s103a2Applies f = true ∧ s103a1 saww f = 266_00 ∧
      s103a2 saww f = 100_00 ∧ s103a2FloorLast saww f = 166_00 ∧
      weeklyTib saww f < s062a saww :=
  ⟨1_107_00, { aww := 380_00, hourly := 9_50, prevYearWeekly := 100_00 }, by decide⟩

/-- More earnings after the injury never mean a larger benefit, other facts held fixed. -/
theorem more_earnings_never_more (saww : Cents) (f : Tib) (e e' : Cents) (h : e ≤ e') :
    weeklyTib saww { f with earningsAfter := e' } ≤ weeklyTib saww { f with earningsAfter := e } := by
  have ha : ∀ x, s103a2Applies { f with earningsAfter := x } = s103a2Applies f := fun _ => rfl
  simp only [weeklyTib, ha, s103a2, s103a1, s103b, subjectTo, pctOf, s103aLoss, s103e]
  cases f.offeredWage <;> cases s103a2Applies f <;>
    simp only [Option.getD_some, Option.getD_none, Bool.false_eq_true, ite_true, ite_false] <;>
    omega_cents

/-- **The minimum is not tied to the wage loss.** Average weekly wage $1,000,
back at work for $990: 70 percent of the $10 loss is $7, the minimum is $166,
and wages plus benefit exceed the pre-injury wage. -/
theorem floor_can_exceed_wage_loss :
    ∃ (saww : Cents) (f : Tib), pctOf 70 (s103aLoss f) = 7_00 ∧ weeklyTib saww f = 166_00 ∧
      f.aww < f.earningsAfter + weeklyTib saww f :=
  ⟨1_107_00, { aww := 1_000_00, earningsAfter := 990_00, hourly := 25_00,
               prevYearWeekly := 1_000_00 }, by decide⟩

/-- Under (e), read literally, a bona fide offer displaces what the employee
actually earns, so an offer below actual earnings raises the benefit: wage $800,
earning $300 elsewhere, offered a $200 position. The text does not limit (e) to
an offer the employee declines. -/
theorem e_offer_below_actual_earnings :
    weeklyTib 1_107_00 { aww := 800_00, earningsAfter := 300_00, hourly := 20_00,
                         prevYearWeekly := 800_00 } = 350_00 ∧
    weeklyTib 1_107_00 { aww := 800_00, earningsAfter := 300_00, offeredWage := some 200_00,
                         hourly := 20_00, prevYearWeekly := 800_00 } = 420_00 := by decide

/-! ### § 408.126: the weekly impairment income benefit -/

/-- Both benefits start from 70 percent of the wage, but the impairment maximum
is lower: an employee with no earnings after the injury, paid under (a)(1),
never gets more a week in impairment benefits than in temporary benefits. -/
theorem iib_le_tib_when_not_working (saww : Cents) (f : Tib)
    (h₁ : s103a2Applies f = false) (h₂ : f.earningsAfter = 0) (h₃ : f.offeredWage = none) :
    s126 saww f.aww ≤ weeklyTib saww f := by
  have := min_le_max saww
  simp only [weeklyTib, h₁, s126, s103a1, subjectTo, s103aLoss, s103e, h₂, h₃, Option.getD_none]
  simp only [Bool.false_eq_true, ite_false, Nat.sub_zero]
  omega_cents

/-! ### § 408.082: the waiting period -/

/-- (a) ("at least one week") and (b) ("longer than one week") use thresholds a
day apart, but nothing turns on it: a disability of exactly one week passes (a),
and because accrual would start on the eighth day it is paid for no day anyway. -/
theorem exactly_one_week (d : Disability) (h : d.days = 7) :
    s082a d = true ∧ paidDays d = 0 := by
  simp [s082a, paidDays, s082c, s082bApplies, h]

/-- A longer disability never means fewer compensated days. -/
theorem longer_never_fewer (d : Disability) (n m : Nat) (h : n ≤ m) :
    paidDays { d with days := n } ≤ paidDays { d with days := m } := by
  simp only [paidDays, s082c, s082bApplies, s082b, decide_eq_true_eq]
  repeat' split
  all_goals omega_cents

/-- The retroactivity threshold. A disability that begins at once and lasts 13
days is paid for 6 of its 14 days; one more day and (c) reaches back to the
date of the injury, paying all 15. -/
theorem two_weeks_reaches_back :
    paidDays { days := 13 } = 6 ∧ paidDays { days := 14 } = 15 := by decide

/-- Short of two weeks, a disability that begins at once or within eight days
goes unpaid for `8 - onset` of its days: the date of the injury and seven more
when it begins at once, fewer the later it begins. -/
theorem wait_shrinks_with_onset (d : Disability) (h₀ : d.onset ≤ 8)
    (h₁ : 7 < d.days) (h₂ : d.days < 14) : paidDays d + (8 - d.onset) = d.days + 1 := by
  simp only [paidDays, s082c, s082bApplies, s082b, decide_eq_true_eq]
  repeat' split
  all_goals omega_cents

/-- A disability that begins after the eighth day waits exactly as one that
begins at once: the second sentence of (b) restarts the count. -/
theorem late_onset_same_as_at_once (d : Disability) (h : 8 < d.onset) :
    paidDays d = paidDays { d with onset := 0 } := by
  simp only [paidDays, s082c, s082bApplies, s082b, decide_eq_true_eq]
  repeat' split
  all_goals omega_cents

/-- **Every day of a disability is compensated in exactly two cases:** it lasts
two weeks or longer ((c)), or it lasts longer than one week and began on the
eighth day after the injury. The second case is (b) as written: an onset
"within eight days of the occurrence" is left to the first sentence, whose
accrual day is "the eighth day after the date of the injury", the day this
disability starts. (If the eighth day is not "within eight days", this case
goes; `wait_shrinks_with_onset` still holds for onsets on days 1 to 7.) -/
theorem pays_every_day_iff (d : Disability) :
    paidDays d = d.days + 1 ↔ 14 ≤ d.days ∨ (d.onset = 8 ∧ 7 < d.days) := by
  simp only [paidDays, s082c, s082bApplies, s082b, decide_eq_true_eq]
  repeat' split
  all_goals omega_cents

/-! ### § 408.121: how long impairment income benefits run -/

/-- Counting from the day after maximum medical improvement gives exactly three
weeks of days for each percentage point, unless § 408.083 ends eligibility first. -/
theorem three_weeks_per_point (f : Iib) (h : f.death = none) :
    iibDays f = min (7 * (3 * f.rating)) (s083 f - f.mmi) := by
  simp only [iibDays, iibEnds, s121aEnds, h, s121a1, s121aBegins]
  omega_cents

/-- Death can only shorten the period: (a)(2) never adds a day. -/
theorem death_only_shortens (f : Iib) : iibDays f ≤ 7 * (3 * f.rating) := by
  simp only [iibDays, iibEnds, s121aEnds, s121a1, s121aBegins]
  split <;> omega_cents

/-- A zero rating gives no impairment income benefits: the period expires on
the date of maximum medical improvement, the day before entitlement would begin. -/
theorem zero_rating_no_benefits (f : Iib) (h : f.rating = 0) : iibDays f = 0 := by
  simp only [iibDays, iibEnds, s121aEnds, s121a1, s121aBegins, h]
  split <;> omega_cents

/-- **§ 408.121(a) names two endings; § 408.083(a) adds a third.** A 100 percent
rating runs 300 weeks. With maximum medical improvement at the statutory limit
(104 weeks after an eighth-day accrual, § 401.011(30)(B)), the (a)(1) date falls
after the 401st week from the injury. § 408.121(a)'s "earlier of" does not
mention the stop at 401 weeks; `iibEnds` applies it. -/
theorem a1_can_outlast_401_weeks :
    ∃ f : Iib, f.rating ≤ 100 ∧ f.mmi ≤ 8 + 7 * 104 ∧ f.death = none ∧ s083a < s121aEnds f :=
  ⟨{ rating := 100, mmi := 736 }, by decide⟩

/-- No impairment income benefit day falls after § 408.083 ends eligibility. -/
theorem iib_ends_by_083 (f : Iib) : iibEnds f ≤ s083 f := Nat.min_le_right _ _

/-- With maximum medical improvement no later than that limit, only ratings of
99 and 100 can run into the 401-week bar. -/
theorem ratings_through_98_finish_in_time (f : Iib) (hm : f.mmi ≤ 8 + 7 * 104)
    (hr : f.rating ≤ 98) : s121aEnds f ≤ s083a := by
  simp only [s121aEnds, s121a1, s083a]
  split <;> omega_cents

/-! ### Worked cases

The state average weekly wage of $1,107.00 is made up; it gives a temporary
maximum of $1,107, an impairment maximum of $775 and a minimum of $166. -/

example : s061a 1_107_00 = 1_107_00 ∧ s061b 1_107_00 = 775_00 ∧ s062a 1_107_00 = 166_00 := by
  decide
-- Wage $360 at $9 an hour, week 10, last year $350 a week: 75 percent = $270.
example : weeklyTib 1_107_00
    { aww := 360_00, hourly := 9_00, week := 10, prevYearWeekly := 350_00 } = 270_00 := by decide
-- The same employee in week 27: 70 percent = $252.
example : weeklyTib 1_107_00
    { aww := 360_00, hourly := 9_00, week := 27, prevYearWeekly := 350_00 } = 252_00 := by decide
-- Wage $2,000: 70 percent is $1,400, capped at $1,107 for temporary benefits
-- and at $775 for impairment benefits.
example : weeklyTib 1_107_00 { aww := 2_000_00, hourly := 50_00, prevYearWeekly := 2_000_00 }
    = 1_107_00 ∧ s126 1_107_00 2_000_00 = 775_00 := by decide
-- A 10 percent rating, MMI on day 200: days 201 through 410; death on day 300: 100 days.
example : s121aEnds { rating := 10, mmi := 200 } = 410 ∧
    iibDays { rating := 10, mmi := 200, death := some 300 } = 100 := by decide
-- A 100 percent rating, MMI on day 736: (a)(1) runs to day 2836, but eligibility ends on
-- day 2807 (401 weeks), leaving days 737 through 2807. For an occupational disease whose
-- benefits began to accrue on day 100, the 401 weeks run from there and all 2100 days are paid.
example : iibDays { rating := 100, mmi := 736 } = 2071 ∧
    iibDays { rating := 100, mmi := 736, diseaseAccrual := some 100 } = 2100 := by decide
-- Report received on Monday, 27 July 2026: the fifth day is Saturday, 1 August, so payment
-- may begin on Monday the 3rd, or the 4th if the 3rd were a legal holiday.
example : s121bOn noHolidays (date 2026 7 27) = date 2026 8 3 ∧
    s121bOn (· == date 2026 8 3) (date 2026 7 27) = date 2026 8 4 := by decide
-- Report certifying MMI received on day 203: the fifth day is day 208. If
-- the carrier disputes the 10 and reasonably assesses 6, it pays 18 weeks meanwhile.
example : s121b 203 = 208 ∧
    s121c { rating := 10, mmi := 200, carrierRating := some 6 } = 18 := by decide

namespace CaseLaw

/-- `nearestDollar`, hence `s061a`, `s061b`, `s062a` (`nearest_dollar_tie`). -/
def fiftyCentTie : OpenQuestion where
  sections := [(.LA, "408.061"), (.LA, "408.062")]
  question := "When 'rounded to the nearest whole dollar' in § 408.061(a)-(b) and \
    § 408.062(a) meets exactly 50 cents, does it round up or down?"
  assumed := "Up, as Labor Code § 207.002(c)(2) does for unemployment benefits (`nearestDollar`)."

/-- `nearestDollar`, hence the maximum and minimum (`rounding_attachment_matters`). -/
def whatIsRounded : OpenQuestion where
  sections := [(.LA, "408.061"), (.LA, "408.062")]
  question := "In § 408.061(a)-(b) and § 408.062(a), is the state average weekly wage rounded \
    to the nearest dollar before the percentage is taken, or is the percentage of it rounded?"
  assumed := "The product (the percentage of the wage) is rounded (`nearestDollar`)."

/-- `subjectTo`, hence `s103a1`, `s103a2`, `s126` (`floor_can_exceed_wage_loss`). -/
def minimumLiftsAnyAmount : OpenQuestion where
  sections := [(.LA, "408.062"), (.LA, "408.103"), (.LA, "408.126")]
  question := "Does the § 408.062(a) minimum raise every weekly benefit computed under \
    § 408.103(a) or § 408.126, even one far below it or above the employee's wage loss?"
  assumed := "Yes: the minimum lifts any amount the formula gives (`subjectTo`)."

/-- `pctOf`, hence every weekly benefit amount. -/
def fractionOfCent : OpenQuestion where
  sections := [(.LA, "408.103"), (.LA, "408.126")]
  question := "When 70 or 75 percent under § 408.103(a) or § 408.126 is not a whole number \
    of cents, how is the benefit rounded?"
  assumed := "The fraction of a cent is dropped (`pctOf`)."

/-- `s103e`, hence `s103aLoss` and `weeklyTib` (`e_offer_below_actual_earnings`). -/
def offeredWageBelowActual : OpenQuestion where
  sections := [(.LA, "408.103")]
  question := "Under § 408.103(e), when the employee actually earns more than the wage for \
    the bona fide position offered, is the lower offered wage still deemed the earnings after injury?"
  assumed := "Yes: the offered wage replaces actual earnings whether higher or lower (`s103e`)."

/-- `s103a2` versus `s103a2FloorLast` (`b_order_matters_iff`). -/
def capBeforeOrAfterMinimum : OpenQuestion where
  sections := [(.LA, "408.103"), (.LA, "408.062")]
  question := "Is the § 408.103(b) cap (actual earnings for the previous year) applied after \
    the §§ 408.061-408.062 limits named in § 408.103(a), so it can take the benefit below the minimum?"
  assumed := "Yes: the (b) cap is applied last (`s103a2`), not the minimum (`s103a2FloorLast`)."

/-- `weeklyTib` (`a_gives_two_amounts`). -/
def a2ControlsA1 : OpenQuestion where
  sections := [(.LA, "408.103")]
  question := "When both § 408.103(a)(1) and (a)(2) apply (a worker under $10 an hour in the \
    first 26 weeks), and the (b) cap makes (a)(2) the smaller amount, which governs?"
  assumed := "(a)(2), the specific clause, controls (a)(1) (`weeklyTib`)."

/-- `Tib.prevYearWeekly`, hence `s103b`. -/
def previousYearAsWeekly : OpenQuestion where
  sections := [(.LA, "408.103")]
  question := "Is the § 408.103(b) cap, 'the employee's actual earnings for the previous year', \
    measured as a weekly figure against the weekly benefit?"
  assumed := "Yes: a weekly figure, as (b)(1) and (b)(2) divide by 52 and 13 (`Tib.prevYearWeekly`, `s103b`)."

/-- `Disability.days`, hence `s082a`, `s082bApplies`, `s082c`, `paidDays`. -/
def disabilityDayCount : OpenQuestion where
  sections := [(.LA, "408.082"), (.GV, "311.014")]
  question := "In § 408.082(a)-(c), is the length of a disability ('at least one week', \
    'longer than one week', 'two weeks or longer') counted excluding the day it begins and \
    including the last day?"
  assumed := "Yes, as Gov't Code § 311.014(a) counts a period of days (`Disability.days`)."

/-- `s082b`, hence `paidDays` (`pays_every_day_iff`). -/
def eighthDayOnset : OpenQuestion where
  sections := [(.LA, "408.082")]
  question := "Under § 408.082(b), is a disability that begins on the eighth day after the \
    injury one that begins 'within eight days of the occurrence'?"
  assumed := "Yes (`s082b`)."

/-- `s121a1`, hence `s121aEnds` and `iibDays`. -/
def iibPeriodStart : OpenQuestion where
  sections := [(.LA, "408.121")]
  question := "From what date does the § 408.121(a)(1) period of three weeks per percentage \
    point run?"
  assumed := "From the start of entitlement, the day after maximum medical improvement (`s121a1`)."

/-- `s121aEnds`, hence `iibDays`. -/
def dayOfDeathCounted : OpenQuestion where
  sections := [(.LA, "408.121"), (.LA, "408.081")]
  question := "Is the date of death an impairment income benefit day, given § 408.121(a)(2) \
    ('ends on ... the date of the employee's death') and § 408.081(d) ('terminates on the death')?"
  assumed := "Yes: the day of death is the last day of entitlement (`s121aEnds`)."

/-- `s121a1`, `s083`, hence `iibEnds` and `iibDays`. -/
def benefitPeriodsNotExtended : OpenQuestion where
  sections := [(.LA, "408.121"), (.LA, "408.083"), (.GV, "311.014")]
  question := "When the last day of the § 408.121(a)(1) period or of the § 408.083 period of \
    401 weeks is a Saturday, Sunday or legal holiday, does Gov't Code § 311.014(b) extend \
    entitlement to the next day that is not?"
  assumed := "No: § 311.014(b) is applied to the carrier's time to begin payment (`s121bOn`), \
    not to the periods that measure how long benefits run (`s121a1`, `s083`)."

theorem fiftyCentTie_settled : Settled fiftyCentTie := sorry
theorem whatIsRounded_settled : Settled whatIsRounded := sorry
theorem minimumLiftsAnyAmount_settled : Settled minimumLiftsAnyAmount := sorry
theorem fractionOfCent_settled : Settled fractionOfCent := sorry
theorem offeredWageBelowActual_settled : Settled offeredWageBelowActual := sorry
theorem capBeforeOrAfterMinimum_settled : Settled capBeforeOrAfterMinimum := sorry
theorem a2ControlsA1_settled : Settled a2ControlsA1 := sorry

def previousYearAsWeekly_statute : StatuteAnswer previousYearAsWeekly where
  citation := "Tex. Lab. Code § 408.103(b)(1)"
  code := .LA
  sect := "408.103"
  words := "the sum of the employee's wages as reported in the most recent four quarterly wage reports \
    to the Texas Workforce Commission divided by 52;"
  holding := "The statute presumes the 'actual earnings for the previous year' to equal a year's wages \
    divided by 52 (or a quarter's divided by 13). The cap is therefore a weekly figure set \
    against the weekly benefit."
  changed := false

theorem disabilityDayCount_settled : Settled disabilityDayCount := sorry

def eighthDayOnset_statute : StatuteAnswer eighthDayOnset where
  citation := "Tex. Gov't Code § 311.014(a)"
  code := .GV
  sect := "311.014"
  words := "In computing a period of days, the first day is excluded and the last day is included."
  holding := "Excluding the day of the injury and including the last day, the eighth day after the \
    injury is within eight days of the occurrence. Lab. Code § 1.002 applies ch. 311 to § \
    408.082(b)."
  changed := false

def iibPeriodStart_statute : StatuteAnswer iibPeriodStart where
  citation := "Tex. Lab. Code § 408.121(a)"
  code := .LA
  sect := "408.121"
  words := "An employee's entitlement to impairment income benefits begins on the day after the date \
    the employee reaches maximum medical improvement and ends on the earlier of:"
  holding := "The (a)(1) period measures the entitlement that begins the day after maximum medical \
    improvement and ends when the period expires. It therefore runs from that first day of \
    entitlement."
  changed := false

theorem dayOfDeathCounted_settled : Settled dayOfDeathCounted := sorry
theorem benefitPeriodsNotExtended_settled : Settled benefitPeriodsNotExtended := sorry

end CaseLaw

end TxLaw.Rules.LA.WorkersCompIncomeBenefits
