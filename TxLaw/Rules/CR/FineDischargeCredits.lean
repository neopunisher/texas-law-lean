import TxLaw.Rules.Core

/-!
# Code of Criminal Procedure art. 43.09: discharging fines and costs by credit

Written from the official text as downloaded (current through the 89th
Legislature, 2nd Called Session, 2025).

**Modelled:**
* (a): who may discharge a fine by jail or labor; confinement and labor each
  rated at $150 a day, and both earned on a day that has both; paying only the
  balance after credit earned.
* (b): the court's optional separate credit toward fine and toward costs, and
  optional credit for days served as punishment.
* (c): concurrent (not consecutive) misdemeanor sentences credited per offense.
* (d): two additional days of credit per day served in an approved program.
* (e): who may be required to use electronic monitoring, which discharges "in
  the same manner" as jail.
* (f), (g), (j), (k): community service: who may be required to perform it
  (neither (e) nor (f) has (a)'s misdemeanor or felony-jail gate, `e_f_without_a`),
  what the order must specify, the
  16-hours-a-week ceiling absent a no-undue-hardship determination, and $150
  per eight hours.
* (n): the article does not apply to a court governed by Chapter 45A (a
  justice or municipal court, art. 45A.003(a)).

Computed: credit per day, balance owed, days needed, hours needed, and weeks
needed at the (j) ceiling.

**Stated as theorems, not settled quietly:** (k) is silent on hours short of a
full eight (`k_fraction_readings_differ`); (b), second sentence, does not say
whether punishment days get the separate fine/costs credit of the first
(`b_punishment_readings_differ`); (d) does not say what "two days credit" is
worth on a day that earns both labor and confinement credit
(`d_readings_differ`); (c) does not say whether the (d) credit counts toward
each offense (`cd_readings_differ`).

**Recorded choices** (each listed under `CaseLaw` at the end): a (b) order
credits each day toward the fine and, separately, toward the costs, as its words
name two credits and the rival reading would leave the order without effect
(`b_order_effect`; Gov't Code 311.021(2)); which days are "served" for (d).

**Not modelled:** what the jail industries program, workhouse, farm and
projects are (art. 43.10); whether the defendant is able to pay; the kinds of
community service in (h) and supervision under (h-1); bail under (i); the
immunity in (l); the one-day sentence deduction for manual labor in
art. 43.10(6). This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.CR.FineDischargeCredits

/-! ## 1. Types -/

/-- The rate in (a) ("$150 for each day") and (k) ("$150 ... for each eight hours"). -/
def rate : Cents := 150_00

/-- What (a), (e), (f) and (n) ask about the defendant and the court. -/
structure Defendant where
  /-- (a): "convicted of a misdemeanor and the defendant's punishment is assessed
  at a pecuniary fine". -/
  misdemeanorFine : Bool := false
  /-- (a): "confined in a jail after conviction of a felony for which a fine is imposed". -/
  felonyJailFine : Bool := false
  /-- "Unable to pay the fine and costs" (a); "unable to pay a fine or costs"
  (e), (f). -/
  unableToPay : Bool := false
  /-- (n): the court is "governed by Chapter 45A" (a justice or municipal court,
  art. 45A.003(a)). -/
  court45A : Bool := false
  /-- (e): the court is "in a county that operates an electronic monitoring
  program or contracts with a private vendor to operate" one under Local Gov't
  Code § 351.904, "or ... is served by a community supervision and corrections
  department that operates" an approved one. -/
  monitoringProgram : Bool := false
  deriving DecidableEq, Repr

/-- One day the defendant spends discharging the judgment. -/
structure Day where
  /-- (a): confined in jail that day. -/
  confined : Bool := true
  /-- (e): in an electronic monitoring program that day, which discharges "as if
  the defendant were confined in county jail". -/
  monitored : Bool := false
  /-- (a): performed labor under the article that day. -/
  labor : Bool := false
  /-- (d): "participating in an approved work program under this article or a
  rehabilitation, restitution, or education program". -/
  inProgram : Bool := false
  deriving DecidableEq, Repr

/-- The discretionary orders of (b), (c) and (d). -/
structure Orders where
  /-- (b), first sentence: credit "toward payment of the pecuniary fine and
  credit toward payment of costs" for each day's confinement. -/
  bSeparate : Bool := false
  /-- (b), second sentence: credit for "each day's confinement served by the
  defendant as punishment for the offense". -/
  bPunishment : Bool := false
  /-- (c): credit "for each separate offense" ordered. -/
  cConcurrent : Bool := false
  /-- (d): the court or the sheriff grants "an additional two days credit". -/
  dGranted : Bool := false
  deriving DecidableEq, Repr

/-- The defendant's misdemeanor sentences, for (c). -/
structure Sentences where
  /-- (c): the number of misdemeanors the defendant is serving sentences for. -/
  misdemeanors : Nat := 1
  /-- (c): the sentences are "concurrent, but not consecutive". -/
  concurrent : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- (a): jail or county labor reaches a misdemeanor fine, or a felony fine while
confined after conviction, and only a defendant "unable to pay the fine and
costs". This gate is (a)'s own; (e) and (f) state theirs. -/
def a (d : Defendant) : Bool := (d.misdemeanorFine || d.felonyJailFine) && d.unableToPay

/-- (n): "This article does not apply to a court governed by Chapter 45A." -/
def n (d : Defendant) : Bool := !d.court45A

/-- Both (a) and (n): eligible to discharge by jail or county labor. -/
def eligible (d : Defendant) : Bool := a d && n d

/-- (e): a court with a monitoring program "may require a defendant who is unable
to pay a fine or costs" to discharge them through it. -/
def e (d : Defendant) : Bool := d.monitoringProgram && d.unableToPay

/-- (f): "A court may require a defendant who is unable to pay a fine or costs"
to discharge them "by performing community service". -/
def f (d : Defendant) : Bool := d.unableToPay

/-- Both (e) and (n): may be required to discharge by electronic monitoring. -/
def eligibleMonitoring (d : Defendant) : Bool := e d && n d

/-- Both (f) and (n): may be required to discharge by community service. -/
def eligibleService (d : Defendant) : Bool := f d && n d

/-- (a), (e): "rating such confinement at $150 for each day"; a day of electronic
monitoring counts "as if the defendant were confined in county jail". -/
def aConfinement (x : Day) : Cents := if x.confined || x.monitored then rate else 0

/-- (a): "rating such labor at $150 for each day".
**A choice:** labor earns its $150 whether or not the defendant is confined that
day; (a) rates labor "for each day" with no condition of confinement, and its
last sentence adds confinement credit when both happen. Together with `d`, a
labor day out of custody earns (a) credit but no (d) credit
(`d_needs_a_day_served`, `CaseLaw.dayServed`). -/
def aLabor (x : Day) : Cents := if x.labor then rate else 0

/-- (a), last sentence: a defendant who labors "during a day in which the
defendant is confined is entitled to both the credit for confinement and the
credit for labor". -/
def aDay (x : Day) : Cents := aConfinement x + aLabor x

/-- (d): "an additional two days credit for each day served" in a program.
**A choice:** a "day" of credit is taken at the $150 rating of (a), and a day
"served" by an "inmate" is a day of confinement or, by (e), monitoring
(`CaseLaw.dayServed`). The text does not say whether a day that earns both labor
and confinement credit makes each extra day worth $300 instead (`dExtraAlt`,
`d_readings_differ`, `CaseLaw.extraDayValue`). -/
def d (o : Orders) (x : Day) : Cents :=
  if o.dGranted && x.inProgram && (x.confined || x.monitored) then 2 * rate else 0

/-- The other reading of (d): each extra day is worth what the day itself earned. -/
def dExtraAlt (o : Orders) (x : Day) : Cents :=
  if o.dGranted && x.inProgram && (x.confined || x.monitored) then 2 * aDay x else 0

/-- Credit one day earns toward one offense's fine and costs: (a) plus (d). -/
def dayCredit (o : Orders) (x : Day) : Cents := aDay x + d o x

/-- (c): how many offenses each day is credited toward. Two or more misdemeanors,
"concurrent, but not consecutive", and the order made; otherwise one. -/
def c (o : Orders) (s : Sentences) : Nat :=
  if o.cConcurrent && s.concurrent && 2 ≤ s.misdemeanors then s.misdemeanors else 1

/-- (c) with (d): what one day earns across all the offenses.
**A choice:** the whole day's credit, (d) included, counts toward each offense.
(c) gives credit toward each offense "for each day served"; the text does not
say whether the "additional two days credit" of (d) is credit for a day served
in that sense, or is given once (`cTotalAlt`, `cd_readings_differ`). -/
def cTotal (o : Orders) (s : Sentences) (x : Day) : Cents := c o s * dayCredit o x

/-- The other reading: (c) multiplies only the (a) credit for the day, and the
(d) credit is added once. -/
def cTotalAlt (o : Orders) (s : Sentences) (x : Day) : Cents := c o s * aDay x + d o x

/-- Credit for a run of days, toward each offense it is credited to. -/
def credit (o : Orders) (days : List Day) : Cents := (days.map (dayCredit o)).foldl (· + ·) 0

/-- (a), proviso: the defendant "shall only be required to pay the balance of
the pecuniary fine" after "the credit earned under this subsection". -/
def aBalance (owed earned : Cents) : Cents := owed - earned

/-- (b), second sentence: the confinement days that count. Days served as
punishment count only if the court orders "credit under this article" for them.
**A choice:** fed to `bOwed`, punishment days also get the separate fine/costs
credit of the first sentence when that is ordered. The text does not say whether
"credit under this article" includes it (`bOwedAlt`,
`b_punishment_readings_differ`, `CaseLaw.punishmentDaysSeparate`). -/
def bDays (o : Orders) (dischargeDays punishmentDays : Nat) : Nat :=
  dischargeDays + (if o.bPunishment then punishmentDays else 0)

/-- What is owed after `days` days of plain confinement, under (a) and (b).
Without a (b) order the $150 a day goes against "fine and costs" together. With
one, **a choice:** each day's $150 is credited toward the fine and, separately,
toward the costs, as (b) names "credit toward payment of the pecuniary fine and
credit toward payment of costs". Reading the order as only letting the one (a)
credit reach costs too would give nothing (a) does not already give ("the full
amount of fine and costs"), so the order would be surplusage, against the
presumption that "the entire statute is intended to be effective" (Gov't Code
311.021(2), applied to later amendments by 311.002(2)). See `b_order_effect`. -/
def bOwed (o : Orders) (fine costs days : Nat) : Cents :=
  if o.bSeparate then (fine - days * rate) + (costs - days * rate)
  else (fine + costs) - days * rate

/-- The other reading of (b), second sentence: punishment days earn only the
joint $150 a day, even when the first sentence's separate credit is ordered for
discharge days. -/
def bOwedAlt (o : Orders) (fine costs dischargeDays punishmentDays : Nat) : Cents :=
  bOwed o fine costs dischargeDays - (if o.bPunishment then punishmentDays * rate else 0)

/-- Whole days needed to discharge `amount` at `perDay` a day. -/
def daysNeeded (amount perDay : Cents) : Nat := (amount + perDay - 1) / perDay

/-- (k): "$150 of fines or costs for each eight hours of community service".
**A choice:** only whole blocks of eight hours count. The text is silent on a
remainder (`kProRata`, `k_fraction_readings_differ`). -/
def k (hours : Nat) : Cents := (hours / 8) * rate

/-- The other reading of (k): hours short of eight count pro rata. -/
def kProRata (hours : Nat) : Cents := hours * rate / 8

/-- (j): "may not order a defendant to perform more than 16 hours per week ...
unless the court determines that requiring ... additional hours does not impose
an undue hardship". -/
def j (hoursPerWeek : Nat) (noUndueHardship : Bool) : Bool :=
  hoursPerWeek ≤ 16 || noUndueHardship

/-- Hours of community service needed to discharge `amount` under (k). -/
def hoursNeeded (amount : Cents) : Nat := 8 * daysNeeded amount rate

/-- Weeks needed to work `hours` at `perWeek` hours a week. -/
def weeksNeeded (hours perWeek : Nat) : Nat := (hours + perWeek - 1) / perWeek

/-- The community service order of (g). -/
structure ServiceOrder where
  /-- (g)(1): "the number of hours of community service". -/
  hours : Option Nat := none
  /-- (g)(2): whether the community supervision and corrections department or a
  court-related services office performs the administrative duties. -/
  administrator : Option Bool := none
  /-- (g)(3): the date (as a day number) by which documentation is due. -/
  documentationDue : Option Nat := none
  deriving DecidableEq, Repr

/-- (g): "the court must specify" (1), (2) and (3). -/
def g (s : ServiceOrder) : Bool :=
  s.hours.isSome && s.administrator.isSome && s.documentationDue.isSome

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.CR, "43.09"), (.CR, "43.10"), (.CR, "45A.002"), (.CR, "45A.003"),
   (.GV, "311.002"), (.GV, "311.021"), (.LG, "351.904")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- (k): eight hours discharge exactly $150, and `8 * m` hours exactly `m` times $150. -/
theorem k_eight_hours (m : Nat) : k (8 * m) = m * 150_00 := by
  simp only [k, rate]
  try unfold Cents at *
  omega

/-- (k): more hours never discharge less. -/
theorem k_monotone (h₁ h₂ : Nat) (h : h₁ ≤ h₂) : k h₁ ≤ k h₂ := by
  simp only [k, rate]
  have : h₁ / 8 ≤ h₂ / 8 := Nat.div_le_div_right h
  try unfold Cents at *
  omega

/-- `hoursNeeded` is enough to discharge the amount. -/
theorem hoursNeeded_suffices (amount : Cents) : amount ≤ k (hoursNeeded amount) := by
  simp only [k, hoursNeeded, daysNeeded, rate]
  try unfold Cents at *
  omega

/-- ... and no smaller number of hours is. -/
theorem hoursNeeded_least (amount h : Nat) (hk : amount ≤ k h) : hoursNeeded amount ≤ h := by
  simp only [k, hoursNeeded, daysNeeded, rate] at *
  try unfold Cents at *
  omega

/-- (j) with (k): absent a no-undue-hardship determination, a week's order
discharges at most $300. -/
theorem j_caps_week_at_300 (hpw : Nat) (hj : j hpw false = true) : k hpw ≤ 300_00 := by
  simp only [j, k, rate] at *
  simp at hj
  try unfold Cents at *
  omega

/-- Weeks needed at the (j) ceiling, computed two ways: through the hours of (k),
or directly at $300 a week. They agree. -/
theorem weeks_two_ways (amount : Cents) :
    weeksNeeded (hoursNeeded amount) 16 = daysNeeded amount 300_00 := by
  simp only [weeksNeeded, hoursNeeded, daysNeeded, rate]
  try unfold Cents at *
  omega

/-- **(k) is silent on hours short of eight.** Twelve hours discharge $150 if only
whole blocks of eight count, $225 if hours count pro rata. -/
theorem k_fraction_readings_differ : k 12 = 150_00 ∧ kProRata 12 = 225_00 := by
  simp [k, kProRata, rate]

/-- The two readings of (k) agree on whole blocks of eight. -/
theorem k_readings_agree_on_blocks (m : Nat) : k (8 * m) = kProRata (8 * m) := by
  simp only [k, kProRata, rate]
  try unfold Cents at *
  omega

/-- The whole-block reading of (k) never discharges more than the pro rata one. -/
theorem k_le_prorata (h : Nat) : k h ≤ kProRata h := by
  simp only [k, kProRata, rate]
  try unfold Cents at *
  omega

/-- (a), last sentence: a day of confinement with labor earns twice a day of
confinement alone. -/
theorem labor_day_doubles :
    aDay { confined := true, labor := true } = 2 * aDay { confined := true } := by
  simp [aDay, aConfinement, aLabor, rate]

/-- (e): a day of electronic monitoring earns the (a) credit a day in jail earns,
with or without labor. A check of the encoding in `aConfinement`; whether a
monitored day is also a day "served" for (d) is a separate choice
(`CaseLaw.dayServed`). -/
theorem e_monitoring_as_jail (lab : Bool) :
    aDay { confined := false, monitored := true, labor := lab }
      = aDay { confined := true, monitored := false, labor := lab } := by
  simp [aDay, aConfinement, aLabor]

/-- (d): a program day with the extra credit granted earns three times a plain
day of confinement. -/
theorem d_triples :
    dayCredit { dGranted := true } { inProgram := true } = 3 * dayCredit {} {} := by
  simp [dayCredit, aDay, aConfinement, aLabor, d, rate]

/-- Sanity check of `d`'s guard: a program day out of custody, with no
confinement or monitoring, earns nothing extra, even a day of labor in an
approved work program. This rests on reading "inmate" and "day served" in (d)
as requiring confinement or monitoring (`CaseLaw.dayServed`). -/
theorem d_needs_a_day_served (lab : Bool) :
    d { dGranted := true } { confined := false, labor := lab, inProgram := true } = 0 := by
  simp [d]

/-- **(d) does not say what a "day" of credit is worth.** On a program day with
labor and confinement, the two extra days are $300 at the (a) rating, $600 if
each is worth what the day earned. -/
theorem d_readings_differ :
    d { dGranted := true } { labor := true, inProgram := true } = 300_00 ∧
    dExtraAlt { dGranted := true } { labor := true, inProgram := true } = 600_00 := by
  simp [d, dExtraAlt, aDay, aConfinement, aLabor, rate]

/-- More credit-earning facts never lower a day's credit: adding labor, or a
program, or a (d) grant. -/
theorem dayCredit_monotone (o o' : Orders) (x x' : Day)
    (hc : (x.confined || x.monitored) = true → (x'.confined || x'.monitored) = true)
    (hl : x.labor = true → x'.labor = true) (hp : x.inProgram = true → x'.inProgram = true)
    (hd : o.dGranted = true → o'.dGranted = true) : dayCredit o x ≤ dayCredit o' x' := by
  simp only [dayCredit, aDay, aConfinement, aLabor, d]
  repeat' split
  all_goals simp_all
  all_goals (try unfold Cents at *); all_goals omega

/-- Sanity check of `c`'s guard: consecutive sentences get no per-offense
credit, however many offenses. -/
theorem c_not_consecutive (o : Orders) (m : Nat) :
    c o { misdemeanors := m, concurrent := false } = 1 := by
  simp [c]

/-- (c): with the order and concurrent sentences, three misdemeanors are each
credited, so a plain jail day discharges $450 across them. -/
example : cTotal { cConcurrent := true } { misdemeanors := 3 } {} = 450_00 := by
  simp [cTotal, c, dayCredit, aDay, aConfinement, aLabor, d, rate]

/-- **(c) does not say whether the (d) credit counts toward each offense.** Three
concurrent misdemeanors, a (c) order and a (d) grant, one program day in jail:
$1,350 across the offenses if the whole day's credit counts toward each, $750 if
(c) multiplies only the (a) credit and the (d) credit is given once. -/
theorem cd_readings_differ :
    cTotal { cConcurrent := true, dGranted := true } { misdemeanors := 3 } { inProgram := true }
      = 1_350_00 ∧
    cTotalAlt { cConcurrent := true, dGranted := true } { misdemeanors := 3 } { inProgram := true }
      = 750_00 := by
  simp [cTotal, cTotalAlt, c, dayCredit, aDay, aConfinement, aLabor, d, rate]

/-- The two readings of (c) with (d) agree whenever there is no (d) grant, and
the reading chosen never gives less. -/
theorem cd_readings_agree_without_d (o : Orders) (s : Sentences) (x : Day) :
    (o.dGranted = false → cTotal o s x = cTotalAlt o s x) ∧ cTotalAlt o s x ≤ cTotal o s x := by
  have h1 : 1 ≤ c o s := by
    simp only [c]; split
    · simp_all
      omega
    · exact Nat.le_refl 1
  simp only [cTotal, cTotalAlt, dayCredit, d]
  constructor
  · intro h; simp [h]
  · rw [Nat.mul_add]
    have := Nat.le_mul_of_pos_left
      (if o.dGranted && x.inProgram && (x.confined || x.monitored) then 2 * rate else 0) h1
    try unfold Cents at *
    omega

/-- (b): a separate-credit order never leaves more owed than no order. -/
theorem b_never_worse (fine costs days : Nat) :
    bOwed { bSeparate := true } fine costs days ≤ bOwed {} fine costs days := by
  simp only [bOwed, rate]
  simp
  try unfold Cents at *
  omega

/-- What a (b), first-sentence order does: a $300 fine and $150 costs after one
day leave $300 owed with no order and $150 with one (`bOwed`,
`CaseLaw.separateCredit`). -/
theorem b_order_effect :
    bOwed {} 300_00 150_00 1 = 300_00 ∧ bOwed { bSeparate := true } 300_00 150_00 1 = 150_00 := by
  simp [bOwed, rate]

/-- (b), second sentence: a $1,500 fine and $1,500 costs, 5 days served to
discharge and 5 more served as punishment. With no (b) order, $2,250 is left;
with the punishment-days order alone, $1,500. -/
example : bOwed {} 1_500_00 1_500_00 (bDays {} 5 5) = 2_250_00 := by
  simp [bOwed, bDays, rate]
example : bOwed { bPunishment := true } 1_500_00 1_500_00
    (bDays { bPunishment := true } 5 5) = 1_500_00 := by
  simp [bOwed, bDays, rate]

/-- **(b) does not say whether punishment days get the separate credit.** The
same facts with both (b) orders: the 10 days clear everything if punishment days
are credited toward fine and costs separately (`bDays` with `bOwed`), and $750 is
left if they earn only the joint $150 a day (`bOwedAlt`). -/
theorem b_punishment_readings_differ :
    bOwed { bSeparate := true, bPunishment := true } 1_500_00 1_500_00
      (bDays { bSeparate := true, bPunishment := true } 5 5) = 0 ∧
    bOwedAlt { bSeparate := true, bPunishment := true } 1_500_00 1_500_00 5 5 = 750_00 := by
  simp [bOwed, bOwedAlt, bDays, rate]

/-- `daysNeeded` is enough, and no fewer days are, at any positive rate. -/
theorem daysNeeded_suffices (amount p : Nat) (hp : 0 < p) :
    amount ≤ daysNeeded amount p * p := by
  unfold daysNeeded
  have h1 := Nat.div_add_mod (amount + p - 1) p
  have h2 := Nat.mod_lt (amount + p - 1) hp
  generalize (amount + p - 1) / p = q at *
  generalize (amount + p - 1) % p = r at *
  rw [Nat.mul_comm] at h1
  try unfold Cents at *
  omega

theorem daysNeeded_least (amount p m : Nat) (hp : 0 < p) (hm : amount ≤ m * p) :
    daysNeeded amount p ≤ m := by
  unfold daysNeeded
  apply Nat.le_of_lt_succ
  rw [Nat.div_lt_iff_lt_mul hp, Nat.succ_mul]
  try unfold Cents at *
  omega

/-- (a) proviso: paying after credit never costs more than paying in full, and
credit at least the amount owed leaves nothing. -/
theorem aBalance_facts (owed earned : Cents) :
    aBalance owed earned ≤ owed ∧ (owed ≤ earned → aBalance owed earned = 0) := by
  simp only [aBalance]
  try unfold Cents at *
  omega

/-- Sanity check of (n): no defendant before a Chapter 45A court is eligible,
whatever else is true. -/
theorem n_excludes (dft : Defendant) (h : dft.court45A = true) :
    eligible dft = false ∧ eligibleMonitoring dft = false ∧ eligibleService dft = false := by
  simp [eligible, eligibleMonitoring, eligibleService, n, h]

/-- **(e) and (f) do not depend on (a)'s gate.** A defendant unable to pay, with
no misdemeanor fine and not confined on a felony (say, costs only on a
misdemeanor punished by jail, or a felony fine while on community supervision),
cannot be put to work or confined under (a), but may be required to do community
service, or monitoring where there is a program. -/
theorem e_f_without_a :
    let dft : Defendant := { unableToPay := true, monitoringProgram := true }
    eligible dft = false ∧ eligibleMonitoring dft = true ∧ eligibleService dft = true := by
  decide

/-! ### Worked cases -/

-- A $1,500 fine and costs by community service: 80 hours, 5 weeks at 16 a week.
example : hoursNeeded 1_500_00 = 80 := by simp [hoursNeeded, daysNeeded, rate]
example : weeksNeeded 80 16 = 5 := by simp [weeksNeeded]
-- The same in jail: 10 days; 4 days with the (d) extra credit ($450 a day).
example : daysNeeded 1_500_00 (dayCredit {} {}) = 10 := by
  simp [daysNeeded, dayCredit, aDay, aConfinement, aLabor, d, rate]
example : daysNeeded 1_500_00 (dayCredit { dGranted := true } { inProgram := true }) = 4 := by
  simp [daysNeeded, dayCredit, aDay, aConfinement, aLabor, d, rate]
-- Two weeks of jail, then the defendant pays: $2,000 owed less 14 days' credit.
example : aBalance 2_000_00 (credit {} (List.replicate 14 {})) = 0 := by
  simp [aBalance, credit, dayCredit, aDay, aConfinement, aLabor, d, rate]
example : aBalance 3_000_00 (credit {} (List.replicate 14 {})) = 900_00 := by
  simp [aBalance, credit, dayCredit, aDay, aConfinement, aLabor, d, rate]
-- A misdemeanor fine the defendant cannot pay, in county court: eligible.
example : eligible { misdemeanorFine := true, unableToPay := true } = true := by decide
-- A county court, a defendant unable to pay costs, no fine: community service
-- under (f); no monitoring without a program.
example : eligibleService { unableToPay := true } = true
    ∧ eligibleMonitoring { unableToPay := true } = false := by decide
-- A (g) order missing the documentation date is incomplete.
example : g { hours := some 40, administrator := some true } = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

/-- `k`, `hoursNeeded`, `weeks_two_ways` depend on this (`k_fraction_readings_differ`). -/
def partialHours : OpenQuestion where
  sections := [(.CR, "43.09")]
  question := "Under art. 43.09(k), do hours of community service short of a full eight \
    discharge a proportional part of $150, or nothing until eight are complete?"
  assumed := "Only whole blocks of eight hours count (`k`), not pro rata (`kProRata`)."

/-- `bOwed`, `b_never_worse` and `b_order_effect` depend on this. -/
def separateCredit : OpenQuestion where
  sections := [(.CR, "43.09"), (.GV, "311.021")]
  question := "Does an order under art. 43.09(b), first sentence, give each day's \
    confinement a $150 credit toward the fine and another toward the costs, or only allow \
    the one credit of (a) to be applied to costs as well (which would give the order no \
    effect beyond (a))?"
  assumed := "Two credits: $150 toward the fine and $150 toward the costs (`bOwed`), as the \
    words name two credits and Gov't Code 311.021(2) presumes every provision effective."

/-- `bDays` fed to `bOwed` depends on this (`b_punishment_readings_differ`). -/
def punishmentDaysSeparate : OpenQuestion where
  sections := [(.CR, "43.09")]
  question := "When a court makes both orders of art. 43.09(b), does the 'credit under this \
    article' for days served as punishment (second sentence) include the separate credit \
    toward fine and toward costs of the first sentence?"
  assumed := "Yes: punishment days counted by `bDays` get the same credit in `bOwed` as \
    discharge days (not `bOwedAlt`)."

/-- `d`, `dayCredit` and the worked cases with (d) depend on this (`d_readings_differ`). -/
def extraDayValue : OpenQuestion where
  sections := [(.CR, "43.09")]
  question := "Under art. 43.09(d), is each of the 'additional two days credit' worth the \
    $150 rating of (a), or what the day served earned (e.g. $300 with labor and confinement)?"
  assumed := "Each extra day is worth $150 (`d`, not `dExtraAlt`)."

/-- `d`, `aLabor` and `d_needs_a_day_served` depend on this. -/
def dayServed : OpenQuestion where
  sections := [(.CR, "43.09")]
  question := "Under art. 43.09(d), is a day of electronic monitoring under (e), or a day of \
    labor under (a) performed out of custody, a 'day served' by an 'inmate' that can earn the \
    additional two days credit?"
  assumed := "A monitored day counts and an out-of-custody labor day does not (`d`); labor \
    still earns its (a) credit with or without confinement (`aLabor`)."

/-- `cTotal` depends on this (`cd_readings_differ`). -/
def concurrentWithProgram : OpenQuestion where
  sections := [(.CR, "43.09")]
  question := "When a court orders per-offense credit under art. 43.09(c), 'for each day \
    served', and the defendant also receives the additional credit of (d), is the (d) credit \
    applied toward each separate offense as well, or given once?"
  assumed := "Toward each offense: the whole day's credit, (d) included, is multiplied \
    (`cTotal`, not `cTotalAlt`)."

theorem partialHours_settled : Settled partialHours := sorry
theorem separateCredit_settled : Settled separateCredit := sorry
theorem punishmentDaysSeparate_settled : Settled punishmentDaysSeparate := sorry
theorem extraDayValue_settled : Settled extraDayValue := sorry
theorem dayServed_settled : Settled dayServed := sorry
theorem concurrentWithProgram_settled : Settled concurrentWithProgram := sorry

end CaseLaw

end TxLaw.Rules.CR.FineDischargeCredits
