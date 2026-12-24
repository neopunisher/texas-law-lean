import TxLaw.Rules.Core

/-!
# Special District Local Laws Code §§ 3798.905–3798.906: what must be done
# before a management district issues assessment bonds, and before it collects

These two sections are a template: the same words stand in chapters 3795,
3798, 3964, 3965, 3972, 3974 and 3976, with two wording differences found by
comparing the printed texts: § 3795.906(4) says "city or county standards"
where the others say "municipal or county standards", and § 3972.0705(1) says
"submits to the Texas Commission on Environmental Quality" where the others say
"submits to the commission". Chapter 3972's definitions (§ 3972.0101) do not
define "commission"; in each of the other chapters "commission" is defined as
that same agency, so the second difference does not change the meaning. This file
reads them in chapter 3798 (Celina Municipal Management District No. 2), from
the official text as downloaded (current through 2025), with the sections of
the same subchapter they sit beside: § 3798.901 (the subchapter applies "only
to bonds payable wholly or partly from revenue derived from assessments on
real property"), § 3798.902 (the subchapter prevails over any other law),
§ 3798.904 (25 percent before advertising), and the definition of
"commission" in § 3798.001(3) (the Texas Commission on Environmental Quality).

The usual three parts: types, the text clause by clause, statements and proofs.
Money is in cents. "At least p percent of T is complete" is tested as
`p * T ≤ 100 * done`, so the thresholds meet exactly with no rounding.

By § 3798.901, `s904` and `s905` forbid nothing for bonds that are not payable
even partly from assessment revenue (for example ad valorem tax bonds under
§ 3798.251(a)); `true` there says only that these two sections do not stand in the
way. `s906` is about collecting an assessment used to pay bonds, so its bonds are
always within § 3798.901.

What the text leaves open is stated, not settled quietly:

* § 3798.906(1) and (3) each list several kinds of facility ("lift station,
  water plant, and sewage treatment plant capacity"). Whether 95 percent is
  measured kind by kind or over the total gives different answers
  (`s906_3_two_readings`). The kind-by-kind reading is used and is the stricter
  one (`s906_3_implies_aggregate`).
* "Level or decreasing" in § 3798.905(1)(B)(iii) can mean "never rises" or
  "either flat throughout or falling every year" (`level_or_decreasing_two_readings`).
* § 3798.905 does not require any of what § 3798.906 requires: bonds may be
  issued while none of the utilities and roads they finance is built; only
  collection waits for them (`issue_without_collect`). The converse is not
  stated as a theorem. § 3798.906 does not itself repeat the § 3798.905 tests,
  but it governs collecting "an assessment to be used for the payment of
  bonds", which presupposes bonds already issued, and those could be issued
  only once § 3798.905 was met. So in operation § 3798.905 binds at the
  earlier stage, and a district meeting § 3798.906 without ever having met
  § 3798.905 describes no lawful collection.

Not modelled: § 3798.903 (the special-appraisal waiver agreement, also a
precondition to issuing); § 3798.251(d) (notice to the city 30 days before a
bond sale); what the engineer's report must contain beyond its being submitted;
whether the market study is "independent" or the firm "recognized" (taken as
one flag); how the 18 months of § 3798.906(3) enter the engineer's figure for
capacity (whether "the connections constructed in the project" are those built
already or those to be built in the period) — the required capacity is taken
as given; the unit in which § 3798.906(1), (3) and (4) measure completion
(cost, length, capacity) — the text names none, and each `Progress` is taken
in whatever unit the engineer certifies. Nothing in either section requires
the commission to approve what is submitted; only submission is modelled,
because only submission is required. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.SD.DistrictBondPreconditionsTemplate

/-! ## 1. Types -/

/-- How much of something called for is complete. -/
structure Progress where
  /-- Amount complete. -/
  done : Nat := 0
  /-- Amount the text calls for (the whole of which a percentage is taken). -/
  total : Nat := 0
  deriving DecidableEq, Repr

/-- One year of the cash flow analysis of § 3798.905(1)(B). -/
structure Year where
  /-- That year's debt service requirement, in cents. (1)(B)(i) -/
  debtService : Cents := 0
  /-- The ending balance for debt service, in cents. (1)(B)(i)–(ii) -/
  endingBalance : Cents := 0
  /-- Interest income shown on the ending balance for debt service, in cents. (1)(B)(ii) -/
  interestIncome : Cents := 0
  /-- The projected rate of assessment, in any fixed unit. (1)(B)(iii) -/
  rate : Nat := 0
  deriving DecidableEq, Repr

/-- The cash flow analysis "to determine the projected rate of assessment". § 3798.905(1)(B). -/
structure CashFlow where
  /-- The years of the analysis, first year first. (1)(B)(i)–(iii) -/
  years : List Year := []
  /-- "The life of the bonds issued by the district", in years. (1)(B)(iii) -/
  bondLife : Nat := 0
  deriving DecidableEq, Repr

/-- What §§ 3798.904–3798.906 ask about a district. -/
structure District where
  /-- The bonds are "payable wholly or partly from revenue derived from
  assessments on real property in the district". § 3798.901 -/
  paidFromAssessments : Bool := true
  /-- The engineer's report describing the project has been submitted to the
  commission. § 3798.905(1)(A) -/
  engineersReport : Bool := false
  /-- A cash flow analysis has been submitted to the commission. § 3798.905(1)(B) -/
  cashFlowSubmitted : Bool := false
  /-- The analysis submitted. § 3798.905(1)(B)(i)–(iii) -/
  cashFlow : CashFlow := {}
  /-- Projected value (cents) of "the improvements, including houses and other
  buildings, that are liable for district assessments and necessary to support
  the district bonds", and the part complete. §§ 3798.904, 3798.905(2) -/
  improvements : Progress := {}
  /-- An independent market study from a recognized firm supporting the
  development projects. § 3798.905(3) -/
  marketStudy : Bool := false
  /-- Underground water facilities financed from bond proceeds and necessary to
  serve the projected build-out. § 3798.906(1) -/
  water : Progress := {}
  /-- Underground wastewater facilities, as for `water`. § 3798.906(1) -/
  wastewater : Progress := {}
  /-- Underground drainage facilities, as for `water`. § 3798.906(1) -/
  drainage : Progress := {}
  /-- The engineer has certified the figures for (1). § 3798.906(1) -/
  undergroundCertified : Bool := false
  /-- The groundwater, surface water and water discharge permits necessary to
  secure capacity have been secured. § 3798.906(2) -/
  permitsSecured : Bool := false
  /-- Lift station capacity: complete, against the capacity "sufficient to
  serve the connections constructed in the project for a period of not less
  than 18 months". § 3798.906(3) -/
  liftStation : Progress := {}
  /-- Water plant capacity, as for `liftStation`. § 3798.906(3) -/
  waterPlant : Progress := {}
  /-- Sewage treatment plant capacity, as for `liftStation`. § 3798.906(3) -/
  sewagePlant : Progress := {}
  /-- The engineer has certified the figures for (3). § 3798.906(3) -/
  plantCertified : Bool := false
  /-- Streets and roads necessary to provide access to the areas served by
  utilities and financed by bond proceeds. § 3798.906(4) -/
  roads : Progress := {}
  /-- The engineer has certified the figures for (4). § 3798.906(4) -/
  roadsCertified : Bool := false
  /-- The roads are "constructed in accordance with municipal or county
  standards". § 3798.906(4) -/
  roadsToStandards : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "The completion of at least `p` percent of" `x.total`. **A choice:** when
nothing is called for (`total = 0`) the test is met; the text does not
address a district with none of the listed facilities. -/
def atLeastPct (p : Nat) (x : Progress) : Bool := p * x.total ≤ 100 * x.done

/-- Consecutive pairs of a list: each year and "the following year". -/
def consecutive {α : Type} (l : List α) : List (α × α) := l.zip l.tail

/-- § 3798.901: "This subchapter applies only to bonds payable wholly or partly
from revenue derived from assessments on real property in the district." -/
def s901 (d : District) : Bool := d.paidFromAssessments

/-- § 3798.905(1)(A): "an engineer's report describing the project for which
the bonds will provide funding" has been submitted to the commission. -/
def s905_1A (d : District) : Bool := d.engineersReport

/-- § 3798.905(1)(B)(i): "each ending balance for debt service in the analysis
is not less than 25 percent of the following year's debt service requirement".
**A choice:** the last year of the analysis has no following year and is not
tested. -/
def s905_1Bi (cf : CashFlow) : Bool :=
  (consecutive cf.years).all fun (y, next) => 25 * next.debtService ≤ 100 * y.endingBalance

/-- § 3798.905(1)(B)(ii): "interest income is only shown on the ending balance
for debt service for the first two years". **A choice:** read as "no interest
income is shown after the second year of the analysis". -/
def s905_1Bii (cf : CashFlow) : Bool :=
  (cf.years.drop 2).all fun y => y.interestIncome == 0

/-- "Level or decreasing", read as "never rises from one year to the next". -/
def levelOrDecreasing (rates : List Nat) : Bool :=
  (consecutive rates).all fun (a, b) => b ≤ a

/-- The other reading of "level or decreasing": flat throughout, or falling every year. -/
def levelOrStrictlyDecreasing (rates : List Nat) : Bool :=
  (consecutive rates).all (fun (a, b) => b == a) || (consecutive rates).all (fun (a, b) => b < a)

/-- § 3798.905(1)(B)(iii): "the projected rate of assessment is level or
decreasing for the life of the bonds". **A choice:** the analysis must run at
least the life of the bonds, and the rate must never rise within it
(`levelOrDecreasing`; see `level_or_decreasing_two_readings`). -/
def s905_1Biii (cf : CashFlow) : Bool :=
  cf.bondLife ≤ cf.years.length && levelOrDecreasing ((cf.years.take cf.bondLife).map (·.rate))

/-- § 3798.905(1)(B): a cash flow analysis "which includes the following
assumptions" (i)–(iii) has been submitted. -/
def s905_1B (d : District) : Bool :=
  d.cashFlowSubmitted && s905_1Bi d.cashFlow && s905_1Bii d.cashFlow && s905_1Biii d.cashFlow

/-- § 3798.905(2): "the completion of at least 75 percent of the projected
value of the improvements". -/
def s905_2 (d : District) : Bool := atLeastPct 75 d.improvements

/-- § 3798.905(3): "an independent market study ... supporting the development projects". -/
def s905_3 (d : District) : Bool := d.marketStudy

/-- § 3798.905: "The district may not issue bonds until" (1), (2) and (3), for
the bonds § 3798.901 reaches; `true` for other bonds, which it does not forbid.
This is necessary, not sufficient, for issuing: § 3798.903 (the written
special-appraisal waiver agreement, required "Before the district may issue
bonds") is also required and is not modelled. -/
def s905 (d : District) : Bool :=
  !s901 d || (s905_1A d && s905_1B d && s905_2 d && s905_3 d)

/-- § 3798.904: "may not advertise for an issuance of bonds until the
completion of at least 25 percent of the projected value of the improvements".
Only for the bonds § 3798.901 reaches. -/
def s904 (d : District) : Bool := !s901 d || atLeastPct 25 d.improvements

/-- § 3798.906(1): "at least 95 percent of the underground water, wastewater,
and drainage facilities ... as certified by the district's engineer".
**A choice:** 95 percent of each kind (see `s906_3_two_readings` for (3)). -/
def s906_1 (d : District) : Bool :=
  atLeastPct 95 d.water && atLeastPct 95 d.wastewater && atLeastPct 95 d.drainage
    && d.undergroundCertified

/-- § 3798.906(2): the necessary "groundwater, surface water, and water
discharge permits" have been secured. -/
def s906_2 (d : District) : Bool := d.permitsSecured

/-- § 3798.906(3): "at least 95 percent of lift station, water plant, and
sewage treatment plant capacity sufficient to serve the connections ... for a
period of not less than 18 months, as certified by the district's engineer".
**A choice:** 95 percent of each kind of plant. Their capacities are measured
in different terms (pumping, treatment), which a sum would mix. -/
def s906_3 (d : District) : Bool :=
  atLeastPct 95 d.liftStation && atLeastPct 95 d.waterPlant && atLeastPct 95 d.sewagePlant
    && d.plantCertified

/-- The other reading of (3): 95 percent of the three capacities taken together. -/
def s906_3Aggregate (d : District) : Bool :=
  atLeastPct 95 ⟨d.liftStation.done + d.waterPlant.done + d.sewagePlant.done,
                 d.liftStation.total + d.waterPlant.total + d.sewagePlant.total⟩
    && d.plantCertified

/-- § 3798.906(4): "at least 95 percent of the streets and roads ... as
certified by the district's engineer and constructed in accordance with
municipal or county standards". -/
def s906_4 (d : District) : Bool :=
  atLeastPct 95 d.roads && d.roadsCertified && d.roadsToStandards

/-- § 3798.906: "The district may not collect an assessment to be used for the
payment of bonds until" (1)–(4). Necessary, not sufficient: the bonds must
also have been lawfully issued (§§ 3798.903, 3798.905). -/
def s906 (d : District) : Bool := s906_1 d && s906_2 d && s906_3 d && s906_4 d

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.SD, "3798.001"), (.SD, "3798.006"), (.SD, "3798.008"), (.SD, "3798.204"),
   (.SD, "3798.251"), (.SD, "3798.302"), (.SD, "3798.901"), (.SD, "3798.902"),
   (.SD, "3798.903"), (.SD, "3798.904"), (.SD, "3798.905"), (.SD, "3798.906"),
   (.SD, "3795.001"), (.SD, "3795.905"), (.SD, "3795.906"),
   (.SD, "3964.0101"), (.SD, "3964.0605"), (.SD, "3964.0606"),
   (.SD, "3965.0101"), (.SD, "3965.0805"), (.SD, "3965.0806"),
   (.SD, "3972.0101"), (.SD, "3972.0705"), (.SD, "3972.0706"),
   (.SD, "3974.0101"), (.SD, "3974.1005"), (.SD, "3974.1006"),
   (.SD, "3976.0101"), (.SD, "3976.0705"), (.SD, "3976.0706")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- More work done never undoes a percentage test that was met. -/
theorem atLeastPct_mono (p : Nat) (x : Progress) (more : Nat) (h : atLeastPct p x = true) :
    atLeastPct p { x with done := x.done + more } = true := by
  simp only [atLeastPct, decide_eq_true_eq] at *
  omega

/-- A higher threshold met implies a lower one met. -/
theorem atLeastPct_lower (p q : Nat) (x : Progress) (hpq : q ≤ p) (h : atLeastPct p x = true) :
    atLeastPct q x = true := by
  simp only [atLeastPct, decide_eq_true_eq] at *
  exact Nat.le_trans (Nat.mul_le_mul_right _ hpq) h

/-- §§ 3798.904 and 3798.905(2) are in order: completion enough to issue is
always completion enough to advertise, so § 3798.904 never blocks a bond that
§ 3798.905(2) allows. -/
theorem issue_completion_allows_advertising (d : District) (h : s905_2 d = true) :
    s904 d = true := by
  have h25 : atLeastPct 25 d.improvements = true := atLeastPct_lower 75 25 _ (by decide) h
  simp [s904, h25]

/-- But not the reverse: at half the projected value a district may advertise
and may not issue. -/
theorem advertise_before_issue :
    ∃ d : District, s904 d = true ∧ s905_2 d = false :=
  ⟨{ improvements := ⟨50, 100⟩ }, by decide⟩

-- § 3798.901: with nothing built and nothing submitted, bonds payable from
-- assessments may be neither advertised nor issued; §§ 3798.904–3798.905 forbid
-- neither for bonds payable solely from ad valorem taxes.
#guard !s904 { improvements := ⟨0, 100⟩ } && !s905 { improvements := ⟨0, 100⟩ }
#guard s904 { paidFromAssessments := false, improvements := ⟨0, 100⟩ }
  && s905 { paidFromAssessments := false, improvements := ⟨0, 100⟩ }

/-- The 75 percent line falls exactly on the cent: with $10,000,000 of projected
improvements, $7,500,000 complete meets § 3798.905(2) and one cent less does not. -/
theorem s905_2_boundary :
    s905_2 { improvements := ⟨7_500_000_00, 10_000_000_00⟩ } = true ∧
    s905_2 { improvements := ⟨7_499_999_99, 10_000_000_00⟩ } = false := by
  simp [s905_2, atLeastPct]

/-- Raise the ending balance of each year of an analysis by the matching
amount in `ms` (years past the end of `ms` are left alone). A helper for
`s905_1Bi_raise`. -/
def raise : List Year → List Nat → List Year
  | y :: ys, m :: ms => { y with endingBalance := y.endingBalance + m } :: raise ys ms
  | ys, _ => ys

/-- Raising ending balances leaves every year's debt service as it was. -/
theorem raise_debtService (ys : List Year) (ms : List Nat) :
    (raise ys ms).map (·.debtService) = ys.map (·.debtService) := by
  induction ys generalizing ms with
  | nil => cases ms <;> rfl
  | cons y ys ih => cases ms with
    | nil => rfl
    | cons m ms => simp [raise, ih]

/-- (1)(B)(i) year by year: the first year's test, then the rest. -/
theorem s905_1Bi_cons_cons (a b : Year) (rest : List Year) (n : Nat) :
    s905_1Bi { years := a :: b :: rest, bondLife := n } =
      (decide (25 * b.debtService ≤ 100 * a.endingBalance)
        && s905_1Bi { years := b :: rest, bondLife := n }) := by
  simp [s905_1Bi, consecutive]

/-- Raising any years' ending balances, by any amounts, never breaks
(1)(B)(i): a more cautious analysis that met the 25 percent test still meets it. -/
theorem s905_1Bi_raise (cf : CashFlow) (ms : List Nat) (h : s905_1Bi cf = true) :
    s905_1Bi { cf with years := raise cf.years ms } = true := by
  obtain ⟨ys, n⟩ := cf
  simp only at *
  induction ys generalizing ms with
  | nil => cases ms <;> simpa [raise] using h
  | cons a t ih =>
    cases ms with
    | nil => simpa [raise] using h
    | cons m ms =>
      cases t with
      | nil => cases ms <;> simp [raise, s905_1Bi, consecutive]
      | cons b rest =>
        rw [s905_1Bi_cons_cons] at h
        simp only [Bool.and_eq_true, decide_eq_true_eq] at h
        have ih' := ih ms h.2
        have hd := raise_debtService (b :: rest) ms
        cases hr : raise (b :: rest) ms with
        | nil => simp [hr] at hd
        | cons b' rest' =>
          rw [hr] at ih' hd
          simp only [List.map_cons, List.cons.injEq] at hd
          simp only [raise, hr, s905_1Bi_cons_cons, Bool.and_eq_true, decide_eq_true_eq]
          refine ⟨?_, ih'⟩
          rw [hd.1]
          exact Nat.le_trans h.1 (Nat.mul_le_mul_left _ (Nat.le_add_right _ _))

/-- A worked analysis: level debt service of $1,000,000 a year, ending balances
of $250,000, interest shown only in years 1–2, a level rate over a three-year
bond life. It meets (1)(B)(i)–(iii); $249,999.99 in year 1 fails (i). -/
theorem worked_cash_flow :
    let y : Year := { debtService := 1_000_000_00, endingBalance := 250_000_00, rate := 10 }
    let cf : CashFlow := { years := [{ y with interestIncome := 5_000_00 },
                                     { y with interestIncome := 4_000_00 }, y], bondLife := 3 }
    (s905_1Bi cf && s905_1Bii cf && s905_1Biii cf) = true ∧
    s905_1Bi { cf with years := { y with endingBalance := 249_999_99 } :: cf.years.tail } = false := by
  simp [s905_1Bi, s905_1Bii, s905_1Biii, consecutive, levelOrDecreasing]

/-- An analysis that shows interest income in year 3 fails (1)(B)(ii). -/
example : s905_1Bii { years := [{}, {}, { interestIncome := 1 }] } = false := by decide

/-- An analysis shorter than the life of the bonds cannot show the rate level
for that life (the choice in `s905_1Biii`). -/
example : s905_1Biii { years := [{ rate := 5 }, { rate := 5 }], bondLife := 3 } = false := by decide

/-- **"Level or decreasing" has two readings.** A rate held at 10 for two years
and then cut to 8 never rises, but it is neither level throughout nor
decreasing every year. -/
theorem level_or_decreasing_two_readings :
    levelOrDecreasing [10, 10, 8] = true ∧ levelOrStrictlyDecreasing [10, 10, 8] = false := by
  decide

/-- The stricter reading is narrower: a schedule that is level throughout or
falling every year never rises. -/
theorem strict_reading_narrower (rates : List Nat)
    (h : levelOrStrictlyDecreasing rates = true) : levelOrDecreasing rates = true := by
  simp only [levelOrStrictlyDecreasing, levelOrDecreasing, Bool.or_eq_true, List.all_eq_true,
    beq_iff_eq, decide_eq_true_eq] at *
  intro p hp
  rcases h with h | h
  · exact Nat.le_of_eq (h p hp)
  · exact Nat.le_of_lt (h p hp)

/-- 95 percent of each kind of plant implies 95 percent of the three together:
the reading this file uses is the stricter one, so a district that meets it
meets § 3798.906(3) on either reading. -/
theorem s906_3_implies_aggregate (d : District) (h : s906_3 d = true) :
    s906_3Aggregate d = true := by
  simp [s906_3, s906_3Aggregate, atLeastPct] at *
  exact ⟨by omega, h.2⟩

/-- **Each kind, or all together?** Lift station and water plant complete, the
sewage plant at 85 percent: 285 of 300 units is 95 percent of the total, but the
sewage plant is short of 95 percent. -/
theorem s906_3_two_readings :
    ∃ d : District, s906_3Aggregate d = true ∧ s906_3 d = false :=
  ⟨{ liftStation := ⟨100, 100⟩, waterPlant := ⟨100, 100⟩, sewagePlant := ⟨85, 100⟩,
     plantCertified := true }, by decide⟩

/-- A district where everything § 3798.906 asks about is complete. -/
def infrastructureDone : District :=
  { water := ⟨1, 1⟩, wastewater := ⟨1, 1⟩, drainage := ⟨1, 1⟩, undergroundCertified := true,
    permitsSecured := true,
    liftStation := ⟨1, 1⟩, waterPlant := ⟨1, 1⟩, sewagePlant := ⟨1, 1⟩, plantCertified := true,
    roads := ⟨1, 1⟩, roadsCertified := true, roadsToStandards := true }

/-- An engineer's certificate is part of (1), (3) and (4), apart from
completion: with every facility, plant and road complete, withholding any one
of the three certificates fails that subdivision and blocks collection. -/
theorem certification_needed :
    s906_1 { infrastructureDone with undergroundCertified := false } = false ∧
    s906 { infrastructureDone with undergroundCertified := false } = false ∧
    s906_3 { infrastructureDone with plantCertified := false } = false ∧
    s906 { infrastructureDone with plantCertified := false } = false ∧
    s906_4 { infrastructureDone with roadsCertified := false } = false ∧
    s906 { infrastructureDone with roadsCertified := false } = false := by
  decide

/-- **Issuing does not require what collecting requires.** Reports and a
compliant analysis submitted, 75 percent of the improvements complete, a market
study in hand, and none of the underground facilities, plants or roads built:
§ 3798.905 is met and § 3798.906 is not. Nothing in § 3798.905 (or in
§ 3798.903, the other precondition to issuing) asks about those facilities, so
bonds may be issued before the utilities they finance are built; collecting to
pay them must wait. -/
theorem issue_without_collect :
    ∃ d : District, s905 d = true ∧ s906 d = false ∧ s906_1 d = false
      ∧ s906_3 d = false ∧ s906_4 d = false :=
  ⟨{ engineersReport := true, cashFlowSubmitted := true,
     cashFlow := { years := [{ debtService := 4, endingBalance := 1, rate := 1 }], bondLife := 1 },
     improvements := ⟨75, 100⟩, marketStudy := true,
     water := ⟨0, 1⟩, liftStation := ⟨0, 1⟩, roads := ⟨0, 1⟩ }, by decide⟩

/-- Every subdivision of § 3798.906 counts: dropping any one of them (here,
the permits of (2)) blocks collection even with all facilities complete. -/
example : s906 { infrastructureDone with permitsSecured := false } = false := by decide
example : s906 infrastructureDone = true := by decide

/-- 95 percent, not 100: a road network 95 percent complete is enough for (4),
94 percent is not. -/
example : s906_4 { roads := ⟨95, 100⟩, roadsCertified := true, roadsToStandards := true } = true ∧
    s906_4 { roads := ⟨94, 100⟩, roadsCertified := true, roadsToStandards := true } = false := by
  decide

namespace CaseLaw

/-- `atLeastPct` (and so `s905_2`, `s904`, `s906_1`, `s906_3`, `s906_4`) when nothing is called for. -/
def nothingCalledFor : OpenQuestion where
  sections := [(.SD, "3798.905"), (.SD, "3798.906")]
  question := "Is a percentage-completion test of § 3798.905(2) or § 3798.906(1), (3) or (4) \
    met when the district has none of the listed improvements, facilities, plants or roads \
    (nothing is called for), or is the test then unmet or inapplicable?"
  assumed := "Met: `atLeastPct` holds when `total = 0`."

/-- `s905_1Bi`: the last year of the analysis. -/
def lastYearBalance : OpenQuestion where
  sections := [(.SD, "3798.905")]
  question := "§ 3798.905(1)(B)(i) compares each ending balance with 'the following year's' \
    debt service. Is the last year of the analysis, which has no following year, tested at all?"
  assumed := "No: `s905_1Bi` tests only consecutive pairs of years, so the last year is not tested."

/-- `s905_1Bii`: what 'only shown ... for the first two years' forbids. -/
def interestFirstTwoYears : OpenQuestion where
  sections := [(.SD, "3798.905")]
  question := "Does § 3798.905(1)(B)(ii) ('interest income is only shown on the ending balance \
    for debt service for the first two years') mean that no interest income may be shown in any \
    year after the second year of the analysis?"
  assumed := "Yes: `s905_1Bii` requires zero interest income in every year after the second, \
    and puts no limit on years 1 and 2."

/-- `s905_1Biii` and `levelOrDecreasing` (see `level_or_decreasing_two_readings`). -/
def levelOrDecreasingMeaning : OpenQuestion where
  sections := [(.SD, "3798.905")]
  question := "Does 'level or decreasing' in § 3798.905(1)(B)(iii) mean the projected rate never \
    rises from one year to the next, or that it is either flat throughout or falling every year?"
  assumed := "Never rises (`levelOrDecreasing`), not `levelOrStrictlyDecreasing`."

/-- `s905_1Biii`: the length of the analysis. -/
def analysisCoversBondLife : OpenQuestion where
  sections := [(.SD, "3798.905")]
  question := "Does § 3798.905(1)(B)(iii) ('for the life of the bonds') require the cash flow \
    analysis to project the rate for at least the whole life of the bonds?"
  assumed := "Yes: `s905_1Biii` fails when the analysis has fewer years than `bondLife`."

/-- `s906_1` and `s906_3` (see `s906_3_two_readings`, `s906_3_implies_aggregate`). -/
def eachKindOrTotal : OpenQuestion where
  sections := [(.SD, "3798.906")]
  question := "In § 3798.906(1) and (3), is 'at least 95 percent' measured separately for each \
    listed kind (water, wastewater, drainage; lift station, water plant, sewage treatment plant) \
    or over all the listed kinds taken together?"
  assumed := "Each kind separately (`s906_1`, `s906_3`), not the aggregate (`s906_3Aggregate`)."

theorem nothingCalledFor_settled : Settled nothingCalledFor := sorry
theorem lastYearBalance_settled : Settled lastYearBalance := sorry
theorem interestFirstTwoYears_settled : Settled interestFirstTwoYears := sorry
theorem levelOrDecreasingMeaning_settled : Settled levelOrDecreasingMeaning := sorry
theorem analysisCoversBondLife_settled : Settled analysisCoversBondLife := sorry
theorem eachKindOrTotal_settled : Settled eachKindOrTotal := sorry

end CaseLaw

end TxLaw.Rules.SD.DistrictBondPreconditionsTemplate
