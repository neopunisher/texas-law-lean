import TxLaw.Rules.Core

/-!
# Labor Code §§ 207.002, 207.021: the weekly unemployment benefit amount and who is eligible

Written from the official text as downloaded (current through 2025), in three passes:

1. **Types** – a base period of four quarters, the statewide limits, a claimant, a waiting week.
2. **The text, clause by clause** – § 207.002(a)–(e) and § 207.021(a)–(c), with §§ 207.005
   and 207.006 where the two sections lean on them, and the training exceptions of
   §§ 207.022(b) and 207.023(b)(3)(A)–(B).
3. **Statements and proofs** – the rate lies within the limits; the limits never cross; (c)
   moves an amount by at most 50 cents and its limbs cover every amount in whole cents; what
   the 37-times rule asks of wages outside the best quarter; when the two-quarter rule adds
   anything.

Money is in cents. A percentage of a wage need not be a whole cent, so the amounts of (b) are
kept exactly, in thousandths of a cent. **The rounding in § 207.002(c) is for the statewide
maximum and minimum only**; an individual's rate is adjusted by § 207.006, which always rounds up.

The one place the words are silent is a theorem: (c)(1)–(2) are written in whole cents
(`c_silent_on_a_fraction_of_a_cent`). Readings the file had to settle are marked
"**A choice:**": (c) rather than § 207.006 for the limits (`c_is_not_s006`, specific over
general); (c-1) limits increases only (`cDash1_binds_on_the_rise_only`); (a-2) caps at the
maximum as (c-1) limits it, the reading that gives (c-1) any effect on a payment
(`cDash1_reaches_the_rate`); (e) holds the statewide ceiling, not the individual's rate
(`e_holds_the_ceiling_not_the_floor`); § 207.021(b)(5) bars a week that fails either (a)(3)
or (a)(4); the waiting period is one week; approved training also lets a waiting week count
despite unavailability.

Not modelled: Chapter 215 (shared work), which § 207.021(a) excepts; what counts as wages
(§§ 201.081–201.082) and how they are credited to a quarter (§ 207.002(a-1)); § 207.004(b)–(c);
the October 1 dates of (c)–(d) beyond "last year" and "this year"; partial unemployment
(§ 207.003); the disqualifications of §§ 207.044–207.053 beyond the fact of one;
§§ 207.0211–207.0212; the rest of §§ 207.022–207.023 (refusal of work, leaving unsuitable work
to enter Trade Act training); the commission's rules. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.LA.UnemploymentBenefitAmount

/-! ## 1. Types -/

/-- Thousandths of a cent: 47.6 percent of `w` cents is exactly `476 * w` of these.
One dollar is `100_000`. -/
abbrev Thousandths := Nat

/-- The base period: four completed calendar quarters (§ 201.011(1)), with the wages credited
to each. **A choice:** the same figures serve as the "wages" of § 207.002(a) and the "benefit
wage credits" of § 207.021(a)(6); §§ 207.002(a), (f) and 207.004(a), (d) describe them in the
same words. § 207.004(b), which bars reusing wages, could make the credits smaller. -/
structure BasePeriod where
  q1 : Cents := 0
  q2 : Cents := 0
  q3 : Cents := 0
  q4 : Cents := 0
  deriving DecidableEq, Repr

/-- "that quarter in the individual's base period in which wages were highest". § 207.002(a) -/
def BasePeriod.highQuarter (b : BasePeriod) : Cents := max (max b.q1 b.q2) (max b.q3 b.q4)

/-- Benefit wage credits for the base period. § 207.021(a)(6)(B) -/
def BasePeriod.total (b : BasePeriod) : Cents := b.q1 + b.q2 + b.q3 + b.q4

/-- Calendar quarters with benefit wage credits. § 207.021(a)(6)(A) -/
def BasePeriod.quartersWithCredits (b : BasePeriod) : Nat :=
  (if 0 < b.q1 then 1 else 0) + (if 0 < b.q2 then 1 else 0) + (if 0 < b.q3 then 1 else 0)
    + (if 0 < b.q4 then 1 else 0)

/-- The statewide weekly limits in force. § 207.002(b)–(d) -/
structure Limits where
  /-- "maximum weekly benefit amount". § 207.002(b) -/
  max : Cents
  /-- "minimum weekly benefit amount". § 207.002(b) -/
  min : Cents
  deriving DecidableEq, Repr

/-- Training that carries an exception to the availability and work-search conditions. -/
inductive ApprovedTraining
  /-- "in training with the approval of the commission", obtained as its rules require.
  § 207.022(b)–(c) -/
  | commission
  /-- "training approved under Section 236(a)(1) of the Trade Act of 1974". § 207.023(a) -/
  | tradeAct
  deriving DecidableEq, Repr

/-- The week offered as the waiting period. § 207.021(a)(8), (b) -/
structure WaitingWeek where
  /-- Consecutive days "totally or partially unemployed". (a)(8) -/
  daysUnemployed : Nat := 7
  /-- "registered for work at an employment office in accordance with Subsection (a)(1)". (b)(1) -/
  registered : Bool := true
  /-- "after the filing of an initial claim". (b)(2) -/
  afterInitialClaim : Bool := true
  /-- "reports at an office of the commission and certifies". (b)(3) -/
  reportedAndCertified : Bool := true
  /-- "benefits have been paid or are payable with respect to the week". (b)(4) -/
  benefitsPaidOrPayable : Bool := false
  /-- Met (a)(3) in that week. (b)(5) -/
  able : Bool := true
  /-- Met (a)(4), as (b-1) qualifies it, in that week. (b)(5) -/
  available : Bool := true
  /-- "disqualified for benefits for the seven-day period" under a listed section. (b)(6) -/
  disqualified : Bool := false
  /-- The approved training the individual was in that week, if any. §§ 207.022, 207.023 -/
  training : Option ApprovedTraining := none
  deriving DecidableEq, Repr

/-- What § 207.021(a) asks about an unemployed individual for one benefit period. -/
structure Claimant where
  /-- (a)(6) -/
  base : BasePeriod
  /-- "registered for work ... and has continued to report". (a)(1) -/
  registeredAndReporting : Bool := true
  /-- "made a claim for benefits under Section 208.001". (a)(2) -/
  madeClaim : Bool := true
  /-- (a)(3) -/
  able : Bool := true
  /-- (a)(4), apart from (b-1). -/
  available : Bool := true
  /-- Suitable work "is available only in an occupation" that regularly drug-tests. (b-1) -/
  onlyDrugTestedWork : Bool := false
  /-- "complies with the applicable requirements" of the § 207.026 program. (b-1) -/
  compliesWithDrugProgram : Bool := false
  /-- (a)(5) -/
  activelySeeking : Bool := true
  /-- There is a "most recent prior benefit year". (a)(7) -/
  priorBenefitYear : Bool := false
  /-- Wages earned "after the beginning date" of that year. (a)(7) -/
  wagesSincePriorYear : Cents := 0
  /-- (a)(8) -/
  waiting : WaitingWeek := {}
  /-- The whole profiling determination of (a)(9)(A): "likely to exhaust eligibility for regular
  benefits and to need those services to obtain new employment". -/
  profiled : Bool := false
  /-- The commission has determined the individual "has completed participation". (a)(9)(A)(i) -/
  completedService : Bool := false
  /-- "reasonable cause ... for the individual's failure to participate". (a)(9)(A)(ii), (B) -/
  reasonableCause : Bool := false
  /-- The commission has determined that participation furthers the goals of (a)(9)(B)(i)–(v). -/
  furtheranceDetermined : Bool := false
  /-- "participates in reemployment services". (a)(9) -/
  participates : Bool := false
  /-- The approved training the individual is in for this benefit period, if any.
  §§ 207.022, 207.023 -/
  training : Option ApprovedTraining := none
  deriving DecidableEq, Repr

/-- What § 207.021(c) asks about a waiting period claim. -/
structure WaitingClaim where
  /-- Benefits "paid ... in the individual's current benefit year". (c) -/
  paid : Cents
  /-- "returned to full-time employment after" at least seven consecutive days unemployed. (c)(1) -/
  returnedFullTime : Bool := false
  /-- "exhausted ... regular benefits", apart from those for the waiting period. (c)(2) -/
  exhausted : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

### § 207.002 and the two sections it leans on -/

/-- § 207.006: a benefit rate that "is not a multiple of $1 ... is increased to the next
multiple of $1". For an amount in whole cents. -/
def s006 (amount : Cents) : Cents := (amount + 99) / 1_00 * 1_00

/-- § 207.002(a): "the rate of 1/25 of the wages ... during that quarter ... in which wages
were highest", as § 207.006 adjusts it. One twenty-fifth of a sum in cents need not be a whole
cent, so the next dollar is found from the wages themselves; see `a_is_next_dollar`. -/
def s002_a (b : BasePeriod) : Cents := (b.highQuarter + 24_99) / 25_00 * 1_00

/-- § 207.002(b): the maximum "is 47.6 percent of the average weekly wage in covered
employment in this state". Exact, in thousandths of a cent. -/
def s002_bMax (aww : Cents) : Thousandths := 476 * aww

/-- § 207.002(b): the minimum "is 7.6 percent" of the same wage. -/
def s002_bMin (aww : Cents) : Thousandths := 76 * aww

/-- The part of an amount below a whole dollar: what it "includes" in cents. § 207.002(c) -/
def centsPart (x : Thousandths) : Nat := x % 100_000

/-- § 207.002(c)(1): "at least one cent but not more than 49 cents" – round down. -/
def s002_c1 (x : Thousandths) : Bool := 1_000 ≤ centsPart x && centsPart x ≤ 49_000

/-- § 207.002(c)(2): "at least 50 cents but not more than 99 cents" – round up. -/
def s002_c2 (x : Thousandths) : Bool := 50_000 ≤ centsPart x && centsPart x ≤ 99_000

/-- § 207.002(c): the adjusted amount, in cents. **A choice:** where neither limb speaks (less
than one cent, between 49 and 50, above 99) the amount goes to "the nearest multiple of $1",
the words both limbs use. See `c_silent_on_a_fraction_of_a_cent`. -/
def s002_c (x : Thousandths) : Cents :=
  if centsPart x < 50_000 then x / 100_000 * 1_00 else (x / 100_000 + 1) * 1_00

/-- The other way to fill that silence: bring the amount to the nearest whole cent first. -/
def s002_cCentsFirst (x : Thousandths) : Cents := s002_c ((x + 500) / 1_000 * 1_000)

/-- § 207.002(c-1): "An increase ... may not exceed" `limit` "in any year" ($14 for the
maximum, $1 for the minimum). **A choice:** an amount computed lower than last year's is taken
as computed; (c-1) and (d) speak only of increases. -/
def s002_cDash1 (limit prior computed : Cents) : Cents :=
  if computed ≤ prior then computed else min computed (prior + limit)

/-- § 207.002(b)–(c-1) together: this year's limits from last year's and the average weekly wage. -/
def s002_limits (prior : Limits) (aww : Cents) : Limits where
  max := s002_cDash1 14_00 prior.max (s002_c (s002_bMax aww))
  min := s002_cDash1 1_00 prior.min (s002_c (s002_bMin aww))

/-- § 207.002(a-2): the rate "may not be more than the maximum weekly benefit amount computed
under Subsection (b) or less than the minimum". **A choice:** the limits meant are those in
force after (c) and (c-1). (c-1) limits "an increase in the maximum weekly benefit amount", the
term (a-2) uses, and its only effect on a payment is through this cap; reading (a-2) against
(b) alone would leave (c-1) with nothing to do. The canon against surplusage settles it. See
`cDash1_reaches_the_rate`. -/
def s002_aDash2 (lim : Limits) (rate : Cents) : Cents := min lim.max (max lim.min rate)

/-- The "benefit amount" of § 201.011(3): benefits "for one benefit period of total
unemployment", which is § 207.002(a) within (a-2). -/
def benefitAmount (lim : Limits) (b : BasePeriod) : Cents := s002_aDash2 lim (s002_a b)

/-- § 207.002(e): the maximum "on the effective date of a valid claim is the maximum benefit
amount payable to that individual until the individual establishes a new benefit year".
"The maximum benefit amount payable to an individual" can mean (1) the statewide ceiling in
force on the claim date, or (2) the individual's own rate on that date. **A choice:** the file
takes (1): only the ceiling is held, and the floor is the one in force "for each benefit
period" (a-2). Reading (2) would freeze a rate at the old minimum, against (a-2)'s floor.
See `e_holds_the_ceiling_not_the_floor`. -/
def s002_e (atClaim now : Limits) : Limits := { max := atClaim.max, min := now.min }

/-- § 207.005: benefits in a benefit year "may not exceed the lesser of" (1) "26 times the
individual's benefit amount" or (2) "27 percent of the individual's benefit wage credits".
In whole cents, before § 207.006, which could only raise it. -/
def s005 (ba credits : Cents) : Cents := min (26 * ba) (27 * credits / 100)

/-! ### §§ 207.022–207.023: approved training -/

/-- § 207.022(b): one in commission-approved training "may not be denied benefits for a benefit
period ... because of the provisions of Section 207.021 relating to the individual's" (1)
availability for work or (2) active search for work. -/
def s022_b (t : Option ApprovedTraining) : Bool := t == some .commission

/-- § 207.023(b)(3)(A)–(B): an otherwise eligible individual in Trade Act training "may not be
denied benefits for a week" because of the application to it of a provision relating to (A)
availability for work or (B) active search for work. -/
def s023_b3 (t : Option ApprovedTraining) : Bool := t == some .tradeAct

/-- Either section keeps the availability and work-search conditions from denying benefits. -/
def trainingExcuses (t : Option ApprovedTraining) : Bool := s022_b t || s023_b3 t

/-! ### § 207.021 -/

/-- (a)(1): registered and "continued to report". -/
def s021_a1 (c : Claimant) : Bool := c.registeredAndReporting

/-- (a)(2): "has made a claim for benefits under Section 208.001". -/
def s021_a2 (c : Claimant) : Bool := c.madeClaim

/-- (a)(3): "is able to work". -/
def s021_a3 (c : Claimant) : Bool := c.able

/-- (b-1): such an individual "is available for work for purposes of Subsection (a)(4) only
if the individual complies" with the § 207.026 program. -/
def s021_bDash1 (c : Claimant) : Bool := !c.onlyDrugTestedWork || c.compliesWithDrugProgram

/-- (a)(4): "is available for work", as (b-1) narrows it. -/
def s021_a4 (c : Claimant) : Bool := c.available && s021_bDash1 c

/-- (a)(5): "is actively seeking work". -/
def s021_a5 (c : Claimant) : Bool := c.activelySeeking

/-- (a)(6)(A): benefit wage credits "in at least two calendar quarters". -/
def s021_a6A (b : BasePeriod) : Bool := 2 ≤ b.quartersWithCredits

/-- (a)(6)(B): "in an amount not less than 37 times the individual's benefit amount". -/
def s021_a6B (b : BasePeriod) (ba : Cents) : Bool := 37 * ba ≤ b.total

/-- (a)(7): "after the beginning date of the individual's most recent prior benefit year, if
applicable, earned wages ... not less than six times the individual's benefit amount".
**A choice:** the benefit amount is the present one, as in (6)(B); the text does not say. -/
def s021_a7 (c : Claimant) (ba : Cents) : Bool :=
  !c.priorBenefitYear || 6 * ba ≤ c.wagesSincePriorYear

/-- (b)(1): not counted "unless the individual has registered for work". Like each of
(b)(1)–(6) below, true when the subdivision does not keep the week from counting. -/
def s021_b1 (w : WaitingWeek) : Bool := w.registered

/-- (b)(2): "unless it is after the filing of an initial claim". -/
def s021_b2 (w : WaitingWeek) : Bool := w.afterInitialClaim

/-- (b)(3): "unless the individual reports ... and certifies". -/
def s021_b3 (w : WaitingWeek) : Bool := w.reportedAndCertified

/-- (b)(4): not counted "if benefits have been paid or are payable with respect to the week". -/
def s021_b4 (w : WaitingWeek) : Bool := !w.benefitsPaidOrPayable

/-- (b)(5): not counted "if the individual does not meet the eligibility requirements of
Subsections (a)(3) and (a)(4)". **A choice:** the plain reading: an individual who fails
either one does not meet "the eligibility requirements of Subsections (a)(3) and (a)(4)", so either bars
the week. (That both must fail fits neither the words nor (a), which asks for each.)
**A choice:** a week in approved training is not barred for unavailability: (b)(5) is a
provision "relating to the individual's availability for work" (§§ 207.022(b)(1),
207.023(b)(3)(A)). Ability to work is not excused. -/
def s021_b5 (w : WaitingWeek) : Bool := w.able && (w.available || trainingExcuses w.training)

/-- (b)(6): not counted "if the individual has been disqualified ... for the seven-day period". -/
def s021_b6 (w : WaitingWeek) : Bool := !w.disqualified

/-- (b): the week may be counted as a waiting period week. -/
def s021_b (w : WaitingWeek) : Bool :=
  s021_b1 w && s021_b2 w && s021_b3 w && s021_b4 w && s021_b5 w && s021_b6 w

/-- (a)(8): "a waiting period of at least seven consecutive days"; (b) speaks of a "waiting
period week". **A choice:** the waiting period is modelled as one week of at least seven
consecutive days that (b) lets count. -/
def s021_a8 (c : Claimant) : Bool := 7 ≤ c.waiting.daysUnemployed && s021_b c.waiting

/-- (a)(9)(A): profiled, "unless" (i) completed or (ii) reasonable cause. -/
def s021_a9A (c : Claimant) : Bool := c.profiled && !c.completedService && !c.reasonableCause

/-- (a)(9)(B): "unless there is reasonable cause ... and regardless of the results of" the
profiling, the commission has determined that participation furthers the listed goals. -/
def s021_a9B (c : Claimant) : Bool := !c.reasonableCause && c.furtheranceDetermined

/-- (a)(9): "participates in reemployment services ... if" (A) "or" (B). -/
def s021_a9 (c : Claimant) : Bool := !(s021_a9A c || s021_a9B c) || c.participates

/-- (a): eligible "for a benefit period if the individual" meets (1) through (9), except that
in approved training (a)(4), with (b-1), and (a)(5) do not deny benefits (§§ 207.022(b),
207.023(b)(3)). The exception for Chapter 215 is not modelled. -/
def s021_a (lim : Limits) (c : Claimant) : Bool :=
  s021_a1 c && s021_a2 c && s021_a3 c
    && (s021_a4 c || trainingExcuses c.training) && (s021_a5 c || trainingExcuses c.training)
    && s021_a6A c.base && s021_a6B c.base (benefitAmount lim c.base)
    && s021_a7 c (benefitAmount lim c.base) && s021_a8 c && s021_a9 c

/-- (c): "Notwithstanding any other provision of this section", eligible on the waiting
period claim if paid benefits "equal to or exceeding two times the individual's benefit
amount and" (1) "or" (2). -/
def s021_c (ba : Cents) (w : WaitingClaim) : Bool :=
  2 * ba ≤ w.paid && (w.returnedFullTime || w.exhausted)

/-! ## 3. Statements and proofs

### Citations -/

/-- Every section read for this file. It includes every section §§ 207.002 and 207.021 name by
number; the chapters they name (61, 201, 215) are checked below. Nothing dangles. The
references that leave the corpus are federal: 29 U.S.C. § 3101 et seq. and an unnamed "United
States Department of Labor regulation" in (b-1), and the Trade Act of 1974 in § 207.023. -/
def cites : List (Code × String) :=
  [(.LA, "207.002"), (.LA, "207.021"), (.LA, "201.011"), (.LA, "201.081"), (.LA, "201.082"),
   (.LA, "207.001"), (.LA, "207.003"), (.LA, "207.004"), (.LA, "207.005"), (.LA, "207.006"),
   (.LA, "207.008"), (.LA, "207.022"), (.LA, "207.023"), (.LA, "207.026"), (.LA, "207.044"),
   (.LA, "207.045"), (.LA, "207.047"), (.LA, "207.048"), (.LA, "208.001")]

#guard citesExist cites
#guard ["61", "201", "215"].all fun n => (corpus .LA).any (·.id == n)

/-- `omega` does not look through the money abbreviations; this unfolds them first. -/
local macro "omega_money" : tactic =>
  `(tactic| ((try unfold Thousandths at *); (try unfold Cents at *); omega))

/-! ### § 207.002: the rate and its limits -/

/-- `s002_a` is the next multiple of $1 at or above one twenty-fifth of the best quarter. -/
theorem a_is_next_dollar (b : BasePeriod) :
    b.highQuarter ≤ 25 * s002_a b ∧ 25 * s002_a b < b.highQuarter + 25_00
      ∧ s002_a b % 1_00 = 0 := by
  unfold s002_a
  omega_money

/-- Why the next dollar is taken from the wages: $2,500.01 in the best quarter is a rate of
$100.0004, "not a multiple of $1", so $101; dropping the fraction of a cent first gives $100. -/
theorem cents_first_can_lose_a_dollar :
    s002_a { q1 := 2_500_01 } = 101_00 ∧ s006 (2_500_01 / 25) = 100_00 := by decide

/-- (c) moves an amount by at most 50 cents, to a multiple of $1; and where a limb of (c)
speaks, `s002_c` rounds down under (1) and up under (2), as it says. -/
theorem c_moves_at_most_fifty_cents (x : Thousandths) :
    1_000 * s002_c x ≤ x + 50_000 ∧ x < 1_000 * s002_c x + 50_000 ∧ s002_c x % 1_00 = 0
      ∧ (s002_c1 x = true → s002_c x = x / 100_000 * 1_00)
      ∧ (s002_c2 x = true → s002_c x = (x / 100_000 + 1) * 1_00) := by
  unfold s002_c1 s002_c2 s002_c centsPart
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  split <;> refine ⟨?_, ?_, ?_, ?_, ?_⟩ <;> (try intro _) <;> omega_money

/-- On an amount in whole cents the limbs of (c) leave no gap and do not overlap: one of
them applies exactly when the amount "includes cents", and never both. -/
theorem c_limbs_exhaustive_on_whole_cents (cents : Cents) :
    ((s002_c1 (1_000 * cents) = true ∨ s002_c2 (1_000 * cents) = true) ↔ cents % 1_00 ≠ 0)
      ∧ ¬ (s002_c1 (1_000 * cents) = true ∧ s002_c2 (1_000 * cents) = true) := by
  unfold s002_c1 s002_c2 centsPart
  simp only [Bool.and_eq_true, decide_eq_true_eq]
  omega_money

/-- **(c)(1)–(2) are written in whole cents; 47.6 percent of a wage is not.** With an average
weekly wage of $1,146 the maximum computes to $545.496: more than 49 cents and less than 50,
so neither limb applies. To the nearest dollar it is $545; brought to the nearest cent first
it is $545.50 and limb (2) makes it $546. -/
theorem c_silent_on_a_fraction_of_a_cent :
    s002_c1 (s002_bMax 1_146_00) = false ∧ s002_c2 (s002_bMax 1_146_00) = false
      ∧ centsPart (s002_bMax 1_146_00) = 49_600
      ∧ s002_c (s002_bMax 1_146_00) = 545_00 ∧ s002_cCentsFirst (s002_bMax 1_146_00) = 546_00 := by
  decide

/-- (c) and § 207.006 round differently: $605.20 goes down to $605 under (c)(1) and would go
up to $606 under § 207.006. (c) is the specific rule for the amounts "computed under this
subsection", so the file applies (c) to the limits and § 207.006 to the individual's rate. -/
theorem c_is_not_s006 : s002_c (1_000 * 605_20) = 605_00 ∧ s006 605_20 = 606_00 := by decide

/-- (c-1): the new amount is never above the computed one, nor above last year's plus the limit. -/
theorem cDash1_bounds (limit prior computed : Cents) :
    s002_cDash1 limit prior computed ≤ computed
      ∧ s002_cDash1 limit prior computed ≤ prior + limit := by
  unfold s002_cDash1
  split <;> omega_money

/-- Under the file's reading of (c-1), the limit binds on a rise and not on a fall: from last
year's amount, a computed amount above it is held to last year's plus the limit, and one below
it is taken as computed. Worked: from $500 a computed $600 becomes $514; from $600 a computed
$500 is $500. -/
theorem cDash1_binds_on_the_rise_only (limit prior computed : Cents) :
    (prior + limit ≤ computed → s002_cDash1 limit prior computed = prior + limit)
      ∧ (computed ≤ prior → s002_cDash1 limit prior computed = computed)
      ∧ s002_cDash1 14_00 500_00 600_00 = 514_00 ∧ s002_cDash1 14_00 600_00 500_00 = 500_00 := by
  unfold s002_cDash1
  refine ⟨?_, ?_, by decide, by decide⟩ <;> intro h <;> split <;> omega_money

/-- Limits in whole dollars stay in whole dollars. -/
theorem limits_whole_dollars (prior : Limits) (aww : Cents)
    (h₁ : prior.max % 1_00 = 0) (h₂ : prior.min % 1_00 = 0) :
    (s002_limits prior aww).max % 1_00 = 0 ∧ (s002_limits prior aww).min % 1_00 = 0 := by
  simp only [s002_limits]
  unfold s002_cDash1 s002_c centsPart
  constructor <;> repeat' split
  all_goals omega_money

/-- The minimum never passes the maximum, though the two are held back at different speeds. -/
theorem limits_never_cross (prior : Limits) (aww : Cents) (h : prior.min ≤ prior.max) :
    (s002_limits prior aww).min ≤ (s002_limits prior aww).max := by
  simp only [s002_limits]
  unfold s002_cDash1 s002_c s002_bMax s002_bMin centsPart
  repeat' split
  all_goals omega_money

/-- (c-1) reaches the individual's rate through (a-2), as the file reads (a-2). Last year's
maximum $500, average weekly wage $1,260, best quarter $15,000: (b) and (c) give a maximum of
$600, (c-1) holds it to $514, and the rate is $514. -/
theorem cDash1_reaches_the_rate :
    s002_c (s002_bMax 1_260_00) = 600_00 ∧ s002_a { q1 := 15_000_00 } = 600_00
      ∧ benefitAmount (s002_limits { max := 500_00, min := 80_00 } 1_260_00) { q1 := 15_000_00 }
          = 514_00 := by decide

/-- (a-2): the benefit amount lies between the minimum and the maximum. -/
theorem within_limits (lim : Limits) (b : BasePeriod) (h : lim.min ≤ lim.max) :
    lim.min ≤ benefitAmount lim b ∧ benefitAmount lim b ≤ lim.max := by
  unfold benefitAmount s002_aDash2
  omega_money

/-- A better best quarter never lowers the benefit amount. -/
theorem more_wages_never_lower_rate (lim : Limits) (b b' : BasePeriod)
    (h : b.highQuarter ≤ b'.highQuarter) : benefitAmount lim b ≤ benefitAmount lim b' := by
  unfold benefitAmount s002_aDash2 s002_a
  omega_money

/-- (e) as the file reads it (the statewide ceiling on the claim date). A claimant at the $73
minimum whose benefit year runs past an October 1 on which the minimum becomes $74 and the
maximum $605: the rate rises to $74, by (a-2) "for each benefit period"; a claimant at the old
$591 maximum stays at $591. Under the other reading of (e) (the individual's own rate) the
first claimant would stay at $73. -/
theorem e_holds_the_ceiling_not_the_floor :
    benefitAmount { max := 591_00, min := 73_00 } { q1 := 1_000_00 } = 73_00
      ∧ benefitAmount (s002_e { max := 591_00, min := 73_00 } { max := 605_00, min := 74_00 })
          { q1 := 1_000_00 } = 74_00
      ∧ benefitAmount (s002_e { max := 591_00, min := 73_00 } { max := 605_00, min := 74_00 })
          { q1 := 20_000_00 } = 591_00 := by decide

/-! ### § 207.021: wage credits -/

/-- Below the maximum, (6)(B) asks that base-period wages be at least 37/25 of the best
quarter: wages outside the best quarter of at least 48 percent of it. -/
theorem a6B_spread (lim : Limits) (b : BasePeriod) (hcap : s002_a b ≤ lim.max)
    (h : s021_a6B b (benefitAmount lim b) = true) : 37 * b.highQuarter ≤ 25 * b.total := by
  have ha := (a_is_next_dollar b).1
  unfold s021_a6B benefitAmount s002_aDash2 at h
  simp only [decide_eq_true_eq] at h
  omega_money

/-- So below the maximum the two-quarter rule of (6)(A) follows from (6)(B). -/
theorem a6A_follows_below_the_maximum (lim : Limits) (b : BasePeriod) (hcap : s002_a b ≤ lim.max)
    (hw : 0 < b.highQuarter) (h : s021_a6B b (benefitAmount lim b) = true) :
    s021_a6A b = true := by
  have hs := a6B_spread lim b hcap h
  unfold BasePeriod.total BasePeriod.highQuarter at hs
  unfold BasePeriod.highQuarter at hw
  unfold s021_a6A BasePeriod.quartersWithCredits
  simp only [decide_eq_true_eq]
  repeat' split
  all_goals omega_money

/-- So (6)(A) does its own work only at the maximum: $30,000 earned in one quarter, with a
$605 maximum, is more than 37 times the benefit amount and still fails the two-quarter rule. -/
theorem a6A_is_not_redundant :
    s021_a6B { q1 := 30_000_00 } (benefitAmount { max := 605_00, min := 77_00 } { q1 := 30_000_00 })
      = true ∧ s021_a6A { q1 := 30_000_00 } = false := by decide

/-- Whatever the amount and whichever the quarter, an individual whose base-period wages all
fall in one quarter is not eligible. -/
theorem one_quarter_never_eligible (lim : Limits) (c : Claimant)
    (h : c.base.total = c.base.highQuarter) : s021_a lim c = false := by
  have h6 : s021_a6A c.base = false := by
    unfold BasePeriod.total BasePeriod.highQuarter at h
    unfold s021_a6A BasePeriod.quartersWithCredits
    simp only [decide_eq_false_iff_not]
    repeat' split
    all_goals omega_money
  simp [s021_a, h6]

/-- More wages can cost eligibility: $5,000 and $2,500 in two quarters qualify ($200 a week,
37 times which is $7,400); $6,000 and $2,500 do not ($240 a week, $8,880). -/
theorem a_better_quarter_can_lose_eligibility :
    s021_a { max := 605_00, min := 77_00 } { base := { q1 := 5_000_00, q2 := 2_500_00 } } = true
      ∧ s021_a { max := 605_00, min := 77_00 } { base := { q1 := 6_000_00, q2 := 2_500_00 } }
          = false := by decide

/-! ### §§ 207.022–207.023: approved training -/

/-- In approved training, what the individual's availability and search for work were in the
benefit period makes no difference to eligibility. (The waiting week has its own facts.) -/
theorem training_ignores_availability_and_search (lim : Limits) (c : Claimant) (a s : Bool)
    (h : trainingExcuses c.training = true) :
    s021_a lim { c with available := a, activelySeeking := s } = s021_a lim c := by
  simp only [s021_a, h, Bool.or_true]
  rfl

/-! ### § 207.021: the waiting week, reemployment services, the waiting period claim -/

/-- Completing a service excuses under (9)(A)(i) and not under (9)(B), which has only the
reasonable-cause exception. -/
theorem completion_excuses_under_A_only :
    s021_a9 { base := {}, profiled := true, completedService := true } = true
      ∧ s021_a9 { base := {}, profiled := true, completedService := true,
                  furtheranceDetermined := true } = false := by decide

/-- An individual who met (6)(B) and has drawn the § 207.005 maximum, less at most one
benefit amount held for the waiting period, has been paid at least twice the benefit amount.
So under (c)(2) the two-times test adds nothing; it matters only for (c)(1). (27 percent of
37 benefit amounts is 9.99 of them.) -/
theorem exhaustion_meets_two_times (b : BasePeriod) (ba : Cents) (w : WaitingClaim)
    (h6 : s021_a6B b ba = true) (hx : w.exhausted = true)
    (hp : s005 ba b.total ≤ w.paid + ba) : s021_c ba w = true := by
  unfold s021_a6B at h6
  unfold s005 at hp
  unfold s021_c
  simp only [decide_eq_true_eq] at h6
  simp only [hx, Bool.or_true, Bool.and_true, decide_eq_true_eq]
  omega_money

/-! ### Worked cases -/

-- Average weekly wage $1,234.56: 47.6 percent is $587.65056, so $588, but from last year's $570
-- the maximum may rise only $14, to $584; 7.6 percent is $93.83, so the minimum goes from $93 to $94.
example : s002_limits { max := 570_00, min := 93_00 } 1_234_56 = { max := 584_00, min := 94_00 } := by
  decide
-- Quarters of $9,000, $9,500, $10,000 and $8,000: $400 a week, and eligible.
example : benefitAmount { max := 584_00, min := 94_00 }
      { q1 := 9_000_00, q2 := 9_500_00, q3 := 10_000_00, q4 := 8_000_00 } = 400_00
    ∧ s021_a { max := 584_00, min := 94_00 }
      { base := { q1 := 9_000_00, q2 := 9_500_00, q3 := 10_000_00, q4 := 8_000_00 } } = true := by
  decide
-- The same claimant with a prior benefit year and $2,000 earned since: six times $400 is $2,400.
example : s021_a { max := 584_00, min := 94_00 }
    { base := { q1 := 9_000_00, q2 := 9_500_00, q3 := 10_000_00, q4 := 8_000_00 },
      priorBenefitYear := true, wagesSincePriorYear := 2_000_00 } = false := by decide
-- The same claimant not actively seeking work is ineligible, but not while in commission-approved
-- training. Unavailable, in the benefit period and the waiting week, but in Trade Act training:
-- eligible. Training does not excuse being unable to work.
example : s021_a { max := 584_00, min := 94_00 }
      { base := { q1 := 9_000_00, q2 := 9_500_00, q3 := 10_000_00, q4 := 8_000_00 },
        activelySeeking := false } = false
    ∧ s021_a { max := 584_00, min := 94_00 }
      { base := { q1 := 9_000_00, q2 := 9_500_00, q3 := 10_000_00, q4 := 8_000_00 },
        activelySeeking := false, training := some .commission } = true
    ∧ s021_a { max := 584_00, min := 94_00 }
      { base := { q1 := 9_000_00, q2 := 9_500_00, q3 := 10_000_00, q4 := 8_000_00 },
        available := false, waiting := { available := false, training := some .tradeAct },
        training := some .tradeAct } = true
    ∧ s021_a { max := 584_00, min := 94_00 }
      { base := { q1 := 9_000_00, q2 := 9_500_00, q3 := 10_000_00, q4 := 8_000_00 },
        able := false, training := some .commission } = false := by decide
-- Six days unemployed is not a waiting period; nor is a week in which the individual was able
-- to work but not available (b)(5).
example : s021_a8 { base := {}, waiting := { daysUnemployed := 6 } } = false
    ∧ s021_a8 { base := {}, waiting := { available := false } } = false := by decide

/-! ### Questions only case law can settle

Each reading above that needed a choice, written as a question the courts settle. Proved by
`sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `BasePeriod`, used by both `s002_a` and `s021_a6A`/`s021_a6B`. -/
def wagesAreWageCredits : OpenQuestion where
  sections := [(.LA, "207.002"), (.LA, "207.021"), (.LA, "207.004")]
  question := "Are the base-period 'wages' of § 207.002(a) and the 'benefit wage credits' of \
    § 207.021(a)(6) the same quarterly figures, or can § 207.004(b) (no reuse of wages) make \
    the credits smaller than the wages?"
  assumed := "The same figures (`BasePeriod`); § 207.004(b) is not modelled."

/-- `s002_a` and `cents_first_can_lose_a_dollar`. -/
def rateFromExactWages : OpenQuestion where
  sections := [(.LA, "207.002"), (.LA, "207.006")]
  question := "When 1/25 of the best quarter's wages under § 207.002(a) is not a whole cent, \
    does § 207.006 raise the exact amount to the next $1, or is the fraction of a cent dropped \
    first (so $2,500.01 gives $101 or $100)?"
  assumed := "The exact amount is raised to the next $1 (`s002_a`)."

/-- `s002_c` and `c_silent_on_a_fraction_of_a_cent`. -/
def fractionOfACent : OpenQuestion where
  sections := [(.LA, "207.002")]
  question := "§ 207.002(c)(1)-(2) speak of 1-49 and 50-99 cents. How is a computed maximum or \
    minimum adjusted when its fraction of a dollar falls outside both limbs, e.g. $545.496 \
    (between 49 and 50 cents)?"
  assumed := "To the nearest multiple of $1, the words both limbs use (`s002_c`): $545, not \
    $546 as rounding to the cent first would give (`s002_cCentsFirst`)."

/-- `s002_limits` and `c_is_not_s006`. -/
def cNotS006ForLimits : OpenQuestion where
  sections := [(.LA, "207.002"), (.LA, "207.006")]
  question := "Are the statewide maximum and minimum weekly benefit amounts adjusted by \
    § 207.002(c) (round to nearest $1) or by § 207.006 (always up to the next $1)?"
  assumed := "§ 207.002(c), as the specific rule (`s002_limits`); § 207.006 applies to the \
    individual's rate (`s002_a`)."

/-- `s002_cDash1` and `cDash1_binds_on_the_rise_only`. -/
def decreaseUnlimited : OpenQuestion where
  sections := [(.LA, "207.002")]
  question := "§ 207.002(c-1) and (d) speak only of increases. When the computed maximum or \
    minimum is lower than last year's, does it take effect as computed?"
  assumed := "Yes: a lower computed amount is taken as computed (`s002_cDash1`)."

/-- `s002_aDash2`, `benefitAmount` and `cDash1_reaches_the_rate`. -/
def aDash2CapAfterCDash1 : OpenQuestion where
  sections := [(.LA, "207.002")]
  question := "Is the cap in § 207.002(a-2), 'the maximum weekly benefit amount computed under \
    Subsection (b)', the maximum as (c) and the $14 limit of (c-1) leave it, or (b)'s 47.6 \
    percent alone?"
  assumed := "The maximum as (c) and (c-1) leave it (`s002_limits` fed to `s002_aDash2`); \
    otherwise (c-1) would have no effect on a payment."

/-- `s002_e` and `e_holds_the_ceiling_not_the_floor`. -/
def eHoldsTheCeiling : OpenQuestion where
  sections := [(.LA, "207.002")]
  question := "In § 207.002(e), is 'the maximum benefit amount payable to an individual' on \
    the claim date the statewide maximum then in force, or the individual's own rate then; \
    and does a rise in the minimum during the benefit year raise a rate at the old minimum?"
  assumed := "The statewide maximum on the claim date is held for the benefit year; the \
    minimum is the one in force for each benefit period under (a-2), so the rate rises \
    (`s002_e`)."

/-- `s021_a7`. -/
def a7WhichBenefitAmount : OpenQuestion where
  sections := [(.LA, "207.021")]
  question := "In § 207.021(a)(7), is 'the individual's benefit amount' the amount for the \
    new benefit year, or the amount from the most recent prior benefit year?"
  assumed := "The present benefit amount, as in (a)(6)(B) (`s021_a7`)."

/-- `s021_b5`, `s021_b` and `s021_a8`. -/
def b5EitherFails : OpenQuestion where
  sections := [(.LA, "207.021")]
  question := "Under § 207.021(b)(5), is a week barred as a waiting period week when the \
    individual fails either (a)(3) (able) or (a)(4) (available), or only when both fail?"
  assumed := "Either failure bars the week (`s021_b5`)."

/-- `s021_a8` and `WaitingWeek`. -/
def waitingPeriodIsOneWeek : OpenQuestion where
  sections := [(.LA, "207.021")]
  question := "Is the 'waiting period of at least seven consecutive days' of § 207.021(a)(8) \
    met by one 'waiting period week' that (b) lets count, or can it require more than one \
    week, each tested under (b)?"
  assumed := "One week of at least seven consecutive days that (b) lets count (`s021_a8`)."

/-- `s021_b5`, hence `s021_a8`. -/
def trainingWaitingWeek : OpenQuestion where
  sections := [(.LA, "207.021"), (.LA, "207.022"), (.LA, "207.023")]
  question := "Do §§ 207.022(b) and 207.023(b)(3) let a week spent in approved training count \
    as a waiting period week although the individual was not available for work \
    (§ 207.021(b)(5))?"
  assumed := "Yes: (b)(5) is a provision relating to availability, so approved training lifts \
    that part of it (`s021_b5`)."

theorem wagesAreWageCredits_settled : Settled wagesAreWageCredits := sorry
theorem rateFromExactWages_settled : Settled rateFromExactWages := sorry
theorem fractionOfACent_settled : Settled fractionOfACent := sorry

def cNotS006ForLimits_statute : StatuteAnswer cNotS006ForLimits where
  citation := "Tex. Lab. Code § 207.002(c)"
  code := .LA
  sect := "207.002"
  words := "If a benefit amount computed under this subsection includes cents, the commission shall \
    adjust the benefit amount as follows:"
  holding := "(c) gives its own rounding rule, to the nearest dollar, for the maximum and minimum \
    amounts computed under it. That specific rule controls over § 207.006's general round-up, \
    which otherwise would make the (c)(1) round-down meaningless (Gov't Code §§ 311.021(2), \
    311.026, applied by Lab. Code § 1.002)."
  changed := false

def decreaseUnlimited_statute : StatuteAnswer decreaseUnlimited where
  citation := "Tex. Lab. Code § 207.002(b)"
  code := .LA
  sect := "207.002"
  words := "The maximum weekly benefit amount is 47.6 percent of the average weekly wage in covered \
    employment in this state. The minimum weekly benefit amount is 7.6 percent of the average \
    weekly wage in covered employment in this state."
  holding := "(b) fixes the amounts as percentages of the average weekly wage. (c-1) limits only 'an \
    increase', so nothing holds up a lower computed amount."
  changed := false

theorem aDash2CapAfterCDash1_settled : Settled aDash2CapAfterCDash1 := sorry
theorem eHoldsTheCeiling_settled : Settled eHoldsTheCeiling := sorry
theorem a7WhichBenefitAmount_settled : Settled a7WhichBenefitAmount := sorry

def b5EitherFails_statute : StatuteAnswer b5EitherFails where
  citation := "Tex. Lab. Code § 207.021(b)(5)"
  code := .LA
  sect := "207.021"
  words := "if the individual does not meet the eligibility requirements of Subsections (a)(3) and \
    (a)(4); and"
  holding := "The requirements of (a)(3) and (a)(4) are that the individual be able to work and \
    available for work. One who fails either does not meet the requirements of both, so the \
    week does not count."
  changed := false

theorem waitingPeriodIsOneWeek_settled : Settled waitingPeriodIsOneWeek := sorry
theorem trainingWaitingWeek_settled : Settled trainingWaitingWeek := sorry

end CaseLaw

end TxLaw.Rules.LA.UnemploymentBenefitAmount
