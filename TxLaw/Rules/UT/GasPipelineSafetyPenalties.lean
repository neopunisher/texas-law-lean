import TxLaw.Rules.Core

/-!
# Utilities Code §§ 121.206, 121.211, 121.310: gas pipeline safety penalties and fees

Three money rules for gas pipeline safety, written from the official text as
downloaded (current through 2025):

* § 121.206 — the railroad commission's administrative penalty: $200,000 per
  violation and $2 million per related series under (b); $1,000,000 per
  violation of a weatherization rule adopted under § 121.2015(a)(3) under (b-1);
  and (e), which lets such a penalty exceed $5,000 only if circumstances
  justify the enhancement.
* § 121.211(c)–(f) — (c)'s limit of estimated fee collections to the program's
  estimated costs not fully funded by federal sources; the annual fee of at most
  $1 per service line and $100 per master metered system; and the 10 percent
  late payment penalty after 30 days.
* § 121.310 — the criminal offense: a fine of $50 to $1,000 for an offense not
  related to pipeline safety, up to $2 million for one that is, optional jail of
  10 days to six months, and (c)'s cap on cumulative safety fines.

Money is in cents (`100_00` is $100). Time is in calendar days (`Day`), counted
as Government Code § 311.014 says, which § 1.002 applies to this code: the first
day excluded, a last day on a weekend or holiday carried to the next day that is
neither, and months counted to the same numerical day.

Open points are stated, not settled quietly: whether (b)'s $2 million series cap
survives "notwithstanding Subsection (b)" in (b-1) (`b1_readings_differ`);
whether (e)'s $5,000 limit, a requirement on the guidelines, binds an actual
assessment (`e_readings_differ`); whether the jail term of § 121.310(b) reaches
an offense not related to pipeline safety (`jail_readings_differ`); and what "the
maximum amount imposed on conviction of a single offense" in § 121.310(c) means
(`c_readings_differ`).

Money is modelled in whole cents, so a 10 percent late penalty on a total that
is not a multiple of 10 cents has no exact representation here
(`penalty_not_representable_in_whole_cents`). That is a limit of this file's
encoding, not a gap in § 121.211(f), which names one amount.

Not modelled: whether a violation or offense occurred (§§ 121.201, 121.2015,
Chapter 122); the guideline factors of § 121.206(d)(1)–(6) and how the amount is
chosen within the cap; a related series mixing (a)(3) and other violations;
§ 121.211(a)–(b) fee structure, (g) surcharge recovery and tax treatment (its
exclusion from the Chapter 122 tax base is in the gas utility tax block), and
(h) deposit; an assessment never paid, and partial payment of one (the late
penalty is taken on the full total, i.e. nothing was paid within 30 days); credit
against a jail term (the term is counted from the day it begins); how Penal Code
§ 3.03 treats fines for offenses not related to pipeline safety.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.UT.GasPipelineSafetyPenalties

open TxLaw.Rules

/-! ## 1. Types -/

/-- Which rule a violation is of, for § 121.206. -/
inductive RuleKind where
  /-- § 121.201, or a safety standard or other rule under the subchapter: (a), (b). -/
  | general
  /-- A rule adopted under § 121.2015(a)(3) (weatherization): (b-1), (e). -/
  | weather
  deriving DecidableEq, Repr

/-- One related series of violations assessed together under § 121.206. -/
structure Series where
  /-- (b) or (b-1): what kind of rule was violated. -/
  kind : RuleKind
  /-- The penalty assessed for each violation, in cents. Under (b) and (b-1)
  "each day a violation continues may be considered a separate violation", so
  a continuing violation counted by days is one entry per day. -/
  amounts : List Cents
  /-- (e): "circumstances justify the enhancement of the penalty". One flag
  for the whole series: it applies to every violation in it. A series where
  only some days justify enhancement is not expressible; split it, or check
  the days separately. -/
  enhancementJustified : Bool := false
  deriving DecidableEq, Repr

/-- Which subsection of § 121.211 an annual fee is assessed under. -/
inductive FeeSub where
  /-- (d): per service line, for operators of gas distribution systems. -/
  | d
  /-- (e): per master metered system, for operators of such systems. -/
  | e
  deriving DecidableEq, Repr

/-- One annual fee assessment under § 121.211(d) or (e). -/
structure Assessment where
  /-- (d) or (e). -/
  sub : FeeSub
  /-- (d): service lines "reported by the system on the Distribution Annual
  Report"; (e): master metered systems. -/
  units : Nat
  /-- The fee per unit set by the commission, in cents. -/
  rate : Cents
  /-- The year of the assessment: (d) "The fee is due March 15 of each year",
  (e) "The fee is due June 30 of each year". -/
  year : Nat
  /-- (f): the day the assessment was paid. -/
  paid : Day
  deriving DecidableEq, Repr

/-- The roles listed in § 121.310(a)(1). -/
inductive Role where
  | owner | officer | director | agent | employee
  deriving DecidableEq, Repr

/-- The facts § 121.310(a) asks about the accused. -/
structure Accused where
  /-- (a)(1): the accused's role, if any of those listed. -/
  role : Option Role := none
  /-- (a)(1): the role is "of a person or corporation owning, operating, or
  controlling a pipeline of a gas utility". -/
  ofGasUtilityPipelineController : Bool := false
  /-- (a)(2): "wilfully violates this chapter or Chapter 122". -/
  wilfullyViolates : Bool := false
  deriving DecidableEq, Repr

/-- One offense under § 121.310 and its sentence. -/
structure Offense where
  /-- (b): the offense "is related to pipeline safety". -/
  safety : Bool
  /-- (b): the fine imposed, in cents. -/
  fine : Cents
  /-- (b): days of jail confinement imposed; 0 if none. -/
  jailDays : Nat := 0
  /-- (b): the day the term of confinement is counted from. Whether a term in
  days is "more than six months" depends on which months they are, so no term
  passes without it. -/
  jailBegins : Option Day := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 121.206 -/

/-- § 121.206(b): "The penalty for each violation may not exceed $200,000" and
"the maximum penalty ... for any related series of violations may not exceed
$2 million." -/
def b (amounts : List Cents) : Bool :=
  amounts.all (· ≤ 200_000_00) && decide (amounts.sum ≤ 2_000_000_00)

/-- § 121.206(b-1): "Notwithstanding Subsection (b), the penalty for each
violation may not exceed $1,000,000" for a § 121.2015(a)(3) rule. (b-1) states
no series cap. **A choice:** "notwithstanding Subsection (b)" is read as
displacing all of (b), so no series cap applies; see `b1WithSeriesCap` and
`b1_readings_differ`. -/
def b1 (amounts : List Cents) : Bool :=
  amounts.all (· ≤ 1_000_000_00)

/-- The other reading of (b-1): it displaces only (b)'s $200,000 per-violation
cap, and (b)'s $2 million series cap still applies. -/
def b1WithSeriesCap (amounts : List Cents) : Bool :=
  b1 amounts && decide (amounts.sum ≤ 2_000_000_00)

/-- § 121.206(e): "a penalty in an amount that exceeds $5,000 for a violation"
of a § 121.2015(a)(3) rule "may be assessed only if circumstances justify the
enhancement". Read per violation, as the words "for a violation" say.
**A choice:** (e) is a requirement on the guidelines, and (c) says only that the
commission "shall consider" them; this treats the guidelines as followed; see
`allowedIgnoringGuidelines` and `e_readings_differ`. -/
def e (s : Series) : Bool :=
  s.enhancementJustified || s.amounts.all (· ≤ 5_000_00)

/-- An assessment for one related series is within § 121.206. -/
def allowed (s : Series) : Bool :=
  match s.kind with
  | .general => b s.amounts
  | .weather => b1 s.amounts && e s

/-- The other reading of (e): it binds only the guidelines, which (c) says the
commission must "consider", so an assessment is limited by (b-1) alone. -/
def allowedIgnoringGuidelines (s : Series) : Bool :=
  match s.kind with
  | .general => b s.amounts
  | .weather => b1 s.amounts

/-- The most (b) allows for a violation counted over `days` days. -/
def maxGeneral (days : Nat) : Cents := min (days * 200_000_00) 2_000_000_00

/-! ### § 121.211 -/

/-- § 121.211(d): "an annual fee not to exceed one dollar for each service line". -/
def d (rate : Cents) : Bool := rate ≤ 1_00

/-- § 121.211(e): "an annual fee not to exceed $100 for each master metered system". -/
def e' (rate : Cents) : Bool := rate ≤ 100_00

/-- The cap per unit under (d) or (e). -/
def capPerUnit : FeeSub → Cents
  | .d => 1_00
  | .e => 100_00

/-- The rate is within the subsection it is assessed under. -/
def rateOk (a : Assessment) : Bool :=
  match a.sub with
  | .d => d a.rate
  | .e => e' a.rate

/-- "The total assessment due under Subsection (d) or (e)". -/
def total (a : Assessment) : Cents := a.units * a.rate

/-- "the annual due date established by the applicable subsection": 15 March
under (d), 30 June under (e). -/
def dueDate (a : Assessment) : Day :=
  match a.sub with
  | .d => date a.year 3 15
  | .e => date a.year 6 30

/-- The last day to pay "within 30 days after the annual due date": the 30th
day after it, the due date itself not counted, and if that day "is a Saturday,
Sunday, or legal holiday" then "the next day that is not" (Government Code
§ 311.014(a), (b)). -/
def fLastDay (holiday : Holidays) (a : Assessment) : Day :=
  ((dueDate a).plus 30).rollPast fun d => isWeekend d || holiday d

/-- § 121.211(f): the assessment is "not paid within 30 days after the annual
due date". Paying on day 30 is within 30 days. -/
def fLate (holiday : Holidays) (a : Assessment) : Bool := fLastDay holiday a < a.paid

/-- § 121.211(f): `p` is "a late payment penalty of 10 percent of the total
assessment due" that may be assessed. Stated as `10 * p = total`, so no
rounding is assumed. The penalty is taken on the full total: this assumes
nothing was paid within the 30 days (partial payment is not modelled). -/
def fPenaltyIs (holiday : Holidays) (a : Assessment) (p : Cents) : Bool :=
  fLate holiday a && 10 * p == total a

/-- § 121.211(c): estimated fee collections "may not exceed" the estimated cost
of the program, "excluding costs that are fully funded by federal sources".
`federallyFunded` is the federally funded part of `costs`; written as a sum so
no subtraction is needed. -/
def c' (estimatedFees costs federallyFunded : Cents) : Bool :=
  estimatedFees + federallyFunded ≤ costs

/-! ### § 121.310 -/

/-- § 121.310(a): (1) one of the listed roles of a person or corporation
controlling a gas utility pipeline, and (2) a wilful violation of ch. 121 or 122. -/
def a (x : Accused) : Bool :=
  x.role.isSome && x.ofGasUtilityPipelineController && x.wilfullyViolates

/-- § 121.310(b), fine: not related to pipeline safety, "not less than $50 and
not more than $1,000"; related to pipeline safety, "not more than $2 million". -/
def bFine (o : Offense) : Bool :=
  if o.safety then o.fine ≤ 2_000_000_00 else 50_00 ≤ o.fine && o.fine ≤ 1_000_00

/-- "nor more than six months": the term, counted from the day it begins, ends
no later than six months from that day, which is "the same numerical day in the
concluding month", or that month's last day if it is shorter (Government Code
§ 311.014(c), which `plusMonths` computes). -/
def jailWithinSixMonths (o : Offense) : Bool :=
  o.jailBegins.any fun b => b.plus o.jailDays ≤ plusMonths b 6

/-- § 121.310(b), confinement: none, or "not less than 10 days nor more than six
months". The term must also be at most 184 days: no six consecutive calendar
months are longer (July–December), so the test is implied by
`jailWithinSixMonths`, but it is kept so that `jail_ceiling` holds without
reasoning about the calendar.
**A choice:** "the offense may be punishable by confinement" is read to reach
every offense under the section, not only the safety offense named in the
sentence just before it; see `bJailSafetyOnly` and `jail_readings_differ`. -/
def bJail (o : Offense) : Bool :=
  o.jailDays == 0 || (10 ≤ o.jailDays && o.jailDays ≤ 184 && jailWithinSixMonths o)

/-- The other reading of (b)'s last sentence: "the offense" is the one "related
to pipeline safety" of the sentence before, so any other offense is fine-only. -/
def bJailSafetyOnly (o : Offense) : Bool :=
  if o.safety then bJail o else o.jailDays == 0

/-- "The maximum amount imposed on conviction of a single offense under this
section": the larger of (b)'s two maxima, $2 million. -/
def singleOffenseMax : Cents := 2_000_000_00

/-- The fines for offenses related to pipeline safety. -/
def safetyFines (os : List Offense) : List Cents := (os.filter (·.safety)).map (·.fine)

/-- The fines for the other offenses. -/
def otherFines (os : List Offense) : List Cents := (os.filter (!·.safety)).map (·.fine)

/-- § 121.310(c): "the cumulative total of fines imposed under this section for
offenses related to pipeline safety may not exceed the maximum amount imposed on
conviction of a single offense". **A choice:** that maximum is the statutory
maximum (`singleOffenseMax`); see `cOther` and `c_readings_differ`. -/
def c (os : List Offense) : Bool :=
  os.all bFine && decide ((safetyFines os).sum ≤ singleOffenseMax)

/-- The other reading of (c): the cap is the largest fine actually imposed on
any one of the safety offenses. -/
def cOther (os : List Offense) : Bool :=
  os.all bFine && decide ((safetyFines os).sum ≤ (safetyFines os).foldr max 0)

/-- § 121.310(c): the safety offenses' "sentences of confinement shall run
concurrently", so the time served is the longest of them. -/
def concurrentJail (os : List Offense) : Nat :=
  (os.filter (·.safety)).foldr (fun o m => max o.jailDays m) 0

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.UT, "121.206"), (.UT, "121.211"), (.UT, "121.310"), (.UT, "121.201"),
   (.UT, "121.2015"), (.PE, "3.03"), (.UT, "1.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

theorem sum_le_length_mul (l : List Nat) (k : Nat) (h : l.all (· ≤ k) = true) :
    l.sum ≤ l.length * k := by
  induction l with
  | nil => simp
  | cons x xs ih =>
    simp only [List.all_cons, Bool.and_eq_true, decide_eq_true_eq] at h
    simp only [List.sum_cons, List.length_cons, Nat.succ_mul]
    have := ih h.2
    omega

/-! ### Administrative penalties, § 121.206 -/

/-- Under (b), a series of violations never totals more than `maxGeneral` of
its length: $200,000 a day until the $2 million cap. -/
theorem general_total_le (s : Series) (hk : s.kind = .general) (h : allowed s = true) :
    s.amounts.sum ≤ maxGeneral s.amounts.length := by
  simp only [allowed, hk, b, Bool.and_eq_true, decide_eq_true_eq] at h
  have := sum_le_length_mul _ _ h.1
  simp only [maxGeneral]
  unfold Cents at *
  omega

/-- **The (b) series cap binds after 10 days.** Assessing the per-violation
maximum every day is allowed exactly for series of 10 days or fewer. -/
theorem series_cap_binds_after_ten_days (days : Nat) :
    allowed { kind := .general, amounts := List.replicate days 200_000_00 } = true
      ↔ days ≤ 10 := by
  simp [allowed, b]
  unfold Cents at *
  omega

/-- From day 10 on, more days add nothing to the (b) maximum. -/
theorem maxGeneral_flat (days : Nat) (h : 10 ≤ days) : maxGeneral days = 2_000_000_00 := by
  simp only [maxGeneral]
  unfold Cents at *
  omega

/-- **Under the reading chosen in `b1`, a weatherization violation has no series
cap**: for any amount, a long enough enhanced series exceeds it. -/
theorem weather_unbounded (N : Nat) :
    ∃ s : Series, s.kind = .weather ∧ allowed s = true ∧ N < s.amounts.sum :=
  ⟨{ kind := .weather, amounts := List.replicate (N + 1) 1_000_000_00,
     enhancementJustified := true }, rfl, by simp [allowed, b1, e], by simp [Cents]; omega⟩

/-- **(b-1) read two ways.** Three days of an enhanced weatherization violation
at $1,000,000 a day ($3 million) are within (b-1) read alone, and outside it if
(b)'s $2 million series cap survives "notwithstanding Subsection (b)". -/
theorem b1_readings_differ :
    ∃ l : List Cents, b1 l = true ∧ b1WithSeriesCap l = false :=
  ⟨List.replicate 3 1_000_000_00, by simp [b1], by simp [b1WithSeriesCap, b1]⟩

/-- Without an enhancement, (e) keeps a weatherization penalty to $5,000 a
violation, so a series totals at most $5,000 a day. -/
theorem weather_unenhanced_total_le (s : Series) (hk : s.kind = .weather)
    (hn : s.enhancementJustified = false) (h : allowed s = true) :
    s.amounts.sum ≤ s.amounts.length * 5_000_00 := by
  simp only [allowed, hk, e, hn, Bool.false_or, Bool.and_eq_true] at h
  exact sum_le_length_mul _ _ h.2

/-- (e)'s $5,000 is per violation, not per series: two days at $5,000 total
$10,000 without any enhancement. -/
example : allowed { kind := .weather, amounts := [5_000_00, 5_000_00] } = true := by decide

/-- **(e) read two ways.** One cent over $5,000 for one weatherization
violation, without a justified enhancement: outside `allowed` (the (e) limit
binds the assessment) but inside `allowedIgnoringGuidelines` (it binds only the
guidelines the commission must consider). -/
theorem e_readings_differ :
    ∃ s : Series, allowed s = false ∧ allowedIgnoringGuidelines s = true :=
  ⟨{ kind := .weather, amounts := [5_000_01] }, by decide, by decide⟩

/-- Both readings of (e) agree on general violations and on enhanced series. -/
theorem e_readings_agree (s : Series) (h : s.kind = .general ∨ s.enhancementJustified = true) :
    allowed s = allowedIgnoringGuidelines s := by
  rcases h with h | h
  · simp [allowed, allowedIgnoringGuidelines, h]
  · cases hk : s.kind <;> simp [allowed, allowedIgnoringGuidelines, hk, e, h]

/-- One cent over $5,000 needs the enhancement; with it, up to $1,000,000. -/
example : allowed { kind := .weather, amounts := [5_000_01] } = false ∧
    allowed { kind := .weather, amounts := [1_000_000_00], enhancementJustified := true } = true ∧
    allowed { kind := .weather, amounts := [1_000_000_01], enhancementJustified := true } = false := by
  decide

/-- A one-day general violation: $200,000 is allowed, a cent more is not. -/
example : allowed { kind := .general, amounts := [200_000_00] } = true ∧
    allowed { kind := .general, amounts := [200_000_01] } = false := by decide

/-! ### Fees, § 121.211 -/

/-- The annual fee never exceeds the per-unit cap times the units. -/
theorem total_le_cap (x : Assessment) (h : rateOk x = true) :
    total x ≤ x.units * capPerUnit x.sub := by
  unfold total
  cases hs : x.sub <;> simp only [rateOk, hs, d, e', decide_eq_true_eq] at h <;>
    simp only [capPerUnit] <;> exact Nat.mul_le_mul_left _ h

/-- At the cap, the 10 percent late penalty is a whole number of cents:
10 cents a service line, $10 a master metered system. -/
theorem penalty_at_cap (hol : Holidays) (x : Assessment) (hl : fLate hol x = true)
    (hr : x.rate = capPerUnit x.sub) :
    fPenaltyIs hol x (x.units * (capPerUnit x.sub / 10)) = true := by
  simp only [fPenaltyIs, hl, total, hr, Bool.true_and, beq_iff_eq]
  cases x.sub <;> simp only [capPerUnit] <;> unfold Cents at * <;> omega

/-- **A limit of the whole-cent encoding, not of (f).** A fee set at 55 cents
a line on one line, paid late: (f)'s penalty is 5.5 cents, a well-defined
amount, but no whole number of cents is 10 percent of it, so `fPenaltyIs` holds
for no `p`. -/
theorem penalty_not_representable_in_whole_cents :
    ∃ x : Assessment, rateOk x = true ∧ fLate noHolidays x = true ∧
      ∀ hol p, fPenaltyIs hol x p = false :=
  ⟨{ sub := .d, units := 1, rate := 55, year := 2025, paid := date 2025 4 15 },
    by decide, by decide, by
    intro hol p
    simp only [fPenaltyIs, fLate, total, Bool.and_eq_false_iff, beq_eq_false_iff_ne]
    right
    unfold Cents at *
    omega⟩

/-- § 121.211(c): with program costs of $1.5 million of which $600,000 is
fully federally funded, estimated fees may reach $900,000 but not $1 million. -/
example : c' 900_000_00 1_500_000_00 600_000_00 = true ∧
    c' 1_000_000_00 1_500_000_00 600_000_00 = false := by decide

/-- § 121.211(c): more federal funding never raises the cap on estimated fees. -/
theorem c'_federal_antitone (fees costs fed fed' : Cents) (h : fed' ≤ fed)
    (hc : c' fees costs fed = true) : c' fees costs fed' = true := by
  simp only [c', decide_eq_true_eq] at *
  unfold Cents at *
  omega

/-- The (d) fee for 2025 is due Saturday 15 March; the 30th day after is Monday
14 April. Paid that day: no penalty. Paid on the 15th: penalty. -/
example :
    let x : Assessment := { sub := .d, units := 1, rate := 1_00, year := 2025, paid := date 2025 4 14 }
    dueDate x = date 2025 3 15 ∧ fLate noHolidays x = false ∧
    fLate noHolidays { x with paid := date 2025 4 15 } = true := by decide

/-- **The weekend rule matters.** For 2024 the 30th day after 15 March is Sunday
14 April, so payment on Monday the 15th is within the 30 days; were that Monday
a legal holiday, Tuesday the 16th would be. The (e) fee, due 30 June, runs to
30 July. -/
example :
    let x : Assessment := { sub := .d, units := 1, rate := 1_00, year := 2024, paid := date 2024 4 15 }
    fLate noHolidays x = false ∧ fLate noHolidays { x with paid := date 2024 4 16 } = true ∧
    fLate (· == date 2024 4 15) { x with paid := date 2024 4 16 } = false ∧
    fLastDay noHolidays { x with sub := .e } = date 2024 7 30 := by decide

-- 50,000 service lines at $1, paid 45 days late: fee $50,000, penalty $5,000.
example :
    let x : Assessment :=
      { sub := .d, units := 50_000, rate := 1_00, year := 2025, paid := date 2025 4 29 }
    total x = 50_000_00 ∧ fPenaltyIs noHolidays x 5_000_00 = true := by decide

/-! ### Criminal penalty, § 121.310 -/

/-- Every fine allowed for an offense not related to pipeline safety is also
allowed for one that is: the $50–$1,000 band sits inside the $0–$2 million band. -/
theorem other_band_inside_safety (f : Cents) (h : bFine { safety := false, fine := f } = true) :
    bFine { safety := true, fine := f } = true := by
  simp [bFine] at *
  unfold Cents at *
  omega

/-- The safety band has no floor: a $10 fine is allowed for a safety offense
but is below the $50 minimum for any other offense under this section. -/
example : bFine { safety := true, fine := 10_00 } = true ∧
    bFine { safety := false, fine := 10_00 } = false := by decide

/-- Jail of 1 to 9 days is never allowed; 10 days within six months is. -/
theorem jail_floor (o : Offense) (h₁ : 0 < o.jailDays) (h₂ : o.jailDays < 10) :
    bJail o = false ∧
      ∀ b : Day, b.plus 10 ≤ plusMonths b 6 →
        bJail { o with jailDays := 10, jailBegins := some b } = true := by
  constructor
  · simp [bJail]
    omega
  · intro b hb
    simp [bJail, jailWithinSixMonths, hb]

/-- No term over 184 days passes, whenever it begins. -/
theorem jail_ceiling (o : Offense) (h : 184 < o.jailDays) : bJail o = false := by
  simp [bJail]
  omega

/-- **"Six months" depends on the months.** A term of 182 days is within six
months counted from 1 July 2025 (to 1 January 2026, 184 days) and more than six
months counted from 1 February 2025 (to 1 August, 181 days). Ten days pass
from either day; no term passes without the day it begins. -/
example :
    let o : Offense := { safety := true, fine := 0, jailDays := 182 }
    bJail { o with jailBegins := some (date 2025 7 1) } = true ∧
    bJail { o with jailBegins := some (date 2025 2 1) } = false ∧
    bJail { o with jailBegins := some (date 2025 2 1), jailDays := 181 } = true ∧
    bJail { o with jailBegins := some (date 2025 2 1), jailDays := 10 } = true ∧
    bJail o = false := by decide

/-- **(b)'s jail sentence read two ways.** Thirty days for an offense not related
to pipeline safety: within `bJail`, outside `bJailSafetyOnly`. -/
theorem jail_readings_differ :
    ∃ o : Offense, o.safety = false ∧ bJail o = true ∧ bJailSafetyOnly o = false :=
  ⟨{ safety := false, fine := 100_00, jailDays := 30, jailBegins := some (date 2025 7 1) },
    rfl, by decide, by decide⟩

/-- Both readings agree on every safety offense. -/
theorem jail_readings_agree (o : Offense) (h : o.safety = true) :
    bJail o = bJailSafetyOnly o := by
  simp [bJailSafetyOnly, h]

theorem fines_split (os : List Offense) :
    (os.map (·.fine)).sum = (safetyFines os).sum + (otherFines os).sum := by
  induction os with
  | nil => simp [safetyFines, otherFines]
  | cons o os ih =>
    simp only [safetyFines, otherFines] at *
    cases h : o.safety <;> simp [h, ih, Cents] <;> omega

theorem otherFines_le (os : List Offense) (h : os.all bFine = true) :
    (otherFines os).sum ≤ (os.filter (!·.safety)).length * 1_000_00 := by
  induction os with
  | nil => simp [otherFines]
  | cons o os ih =>
    simp only [List.all_cons, Bool.and_eq_true] at h
    have := ih h.2
    simp only [otherFines] at *
    cases hs : o.safety
    · have hf := h.1
      simp [bFine, hs] at hf
      simp [hs, Nat.succ_mul]
      unfold Cents at *
      omega
    · simp [hs]
      unfold Cents at *
      omega

/-- **Cumulative fines.** In one prosecution, however many safety offenses are
joined, the fines total at most $2 million plus $1,000 for each offense not
related to pipeline safety. -/
theorem cumulative_fines_le (os : List Offense) (h : c os = true) :
    (os.map (·.fine)).sum ≤ 2_000_000_00 + (os.filter (!·.safety)).length * 1_000_00 := by
  simp only [c, Bool.and_eq_true, singleOffenseMax] at h
  have := otherFines_le os h.1
  rw [fines_split]
  have h2 : (safetyFines os).sum ≤ 2_000_000_00 := of_decide_eq_true h.2
  unfold Cents at *
  omega

/-- (c) caps the total, not each fine: two safety fines of $2 million each are
each within (b), but not together. -/
example : (List.replicate 2 ({ safety := true, fine := 2_000_000_00 } : Offense)).all bFine = true ∧
    c (List.replicate 2 { safety := true, fine := 2_000_000_00 }) = false := by decide

/-- **(c) read two ways.** Two safety fines of $700,000 total $1.4 million: within
a $2 million statutory maximum, but above the largest single fine imposed. -/
theorem c_readings_differ :
    ∃ os : List Offense, c os = true ∧ cOther os = false :=
  ⟨List.replicate 2 { safety := true, fine := 700_000_00 }, by decide, by decide⟩

/-- Concurrent confinement never exceeds a bound that every safety offense's term meets. -/
theorem concurrentJail_le (os : List Offense) (k : Nat)
    (h : ∀ o ∈ os, o.safety = true → o.jailDays ≤ k) : concurrentJail os ≤ k := by
  induction os with
  | nil => simp [concurrentJail]
  | cons o os ih =>
    have ih' := ih (fun x hx => h x (List.mem_cons_of_mem _ hx))
    simp only [concurrentJail] at *
    cases hs : o.safety
    · simp [hs]; exact ih'
    · have := h o List.mem_cons_self hs
      simp [hs]
      unfold Cents at *
      omega

-- Three safety offenses sentenced to 30, 90 and 60 days: 90 days served.
example : concurrentJail [{ safety := true, fine := 0, jailDays := 30 },
    { safety := true, fine := 0, jailDays := 90 },
    { safety := true, fine := 0, jailDays := 60 }] = 90 := by decide

-- An employee of a gas utility pipeline operator who wilfully violates ch. 121.
example : a { role := some .employee, ofGasUtilityPipelineController := true,
               wilfullyViolates := true } = true := by decide

/-! ### Questions for case law

Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `b1`, `allowed`, `weather_unbounded` depend on this (`b1_readings_differ`). -/
def b1SeriesCap : OpenQuestion where
  sections := [(.UT, "121.206")]
  question := "Does § 121.206(b-1), 'notwithstanding Subsection (b)', displace (b)'s $2 million \
    cap on a related series of violations for rules adopted under § 121.2015(a)(3), or only (b)'s \
    $200,000 per-violation cap?"
  assumed := "It displaces all of (b): no series cap for (a)(3) violations (`b1`), not \
    `b1WithSeriesCap`."

/-- `e` and `allowed` depend on this (`e_readings_differ`). -/
def guidelinesBinding : OpenQuestion where
  sections := [(.UT, "121.206")]
  question := "§ 121.206(e) requires the guidelines to allow a penalty over $5,000 for an \
    (a)(3) violation only on justified enhancement, but (c) says only that the commission \
    'shall consider' the guidelines. Is the $5,000 limit binding on an assessment?"
  assumed := "Yes: an (a)(3) penalty over $5,000 per violation requires justified enhancement (`e`)."

/-- `bJail` depends on this (`jail_readings_differ`). -/
def jailForWhichOffense : OpenQuestion where
  sections := [(.UT, "121.310")]
  question := "In § 121.310(b), does 'the offense may be punishable by confinement in jail' \
    reach every offense under the section, or only one related to pipeline safety, named in \
    the sentence just before?"
  assumed := "Every offense under the section (`bJail`), not `bJailSafetyOnly`."

/-- `c`, `cumulative_fines_le` depend on this (`c_readings_differ`). -/
def singleOffenseMaximum : OpenQuestion where
  sections := [(.UT, "121.310")]
  question := "In § 121.310(c), is 'the maximum amount imposed on conviction of a single offense \
    under this section' the statutory maximum ($2 million under (b)) or the largest fine actually \
    imposed on one of the offenses?"
  assumed := "The statutory maximum, $2 million (`singleOffenseMax`, `c`), not `cOther`."

theorem b1SeriesCap_settled : Settled b1SeriesCap := sorry
theorem guidelinesBinding_settled : Settled guidelinesBinding := sorry
theorem singleOffenseMaximum_settled : Settled singleOffenseMaximum := sorry
theorem jailForWhichOffense_settled : Settled jailForWhichOffense := sorry

end CaseLaw

end TxLaw.Rules.UT.GasPipelineSafetyPenalties
