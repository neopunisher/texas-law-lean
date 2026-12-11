import TxLaw.Harris.Rules.Core

/-!
# Harris County Code, Chapter 43: Pool and Spa Safety

The county's pool rules (Order of 11-15-2022, in effect January 1, 2023), read
from the text as downloaded, in three passes:

1. **Types** – the facts the rules ask about: what kind of facility, where,
   whom it serves, who runs it, the water test results.
2. **The text, clause by clause** – who needs a permit (Secs 1, 2, 3A, 3D),
   the fee exemption (3B), the ownership notice (3E), conditions on a permit
   (4C), the operator's certificate (4E), the hearing clock (6C), the closure
   triggers (Sec 11 A), the criminal and civil penalties (Sec 8) and the fee
   schedule (Exhibit A).
3. **Statements and proofs** – what follows, including where the text is
   silent or pulls two ways.

Money is in cents. pH and chlorine are in hundredths (pH 7.0 is `700`,
1.0 ppm is `100`), so the closure bounds meet exactly.

**Not in the text, so not modelled:** the chapter sets no fence or barrier
heights, gate rules or depth markings of its own. Those live in 25 TAC ch. 265,
which Secs 2 and 4F incorporate by reference and which is not in this project.
Also not modelled: the application contents (4A), plan review procedure (4D),
hearing procedure (6D–6F), appeals (Sec 7), injunctions (Sec 9) and accounting
(Secs 10A–10D). This is a reading aid, not legal advice.

Findings stated below as theorems or comments:
* Sec 3A requires a permit "for each pool", but Exhibit A charges the pool/spa
  permit "per separate filter system" (`permit_count_and_fee_measure_differently`).
* Sec 3A's two application deadlines are joined by "or" without saying which
  governs (`deadline_readings_differ`).
* Sec 3A cites 25 TAC § 265.182 for "interactive water features and fountains";
  Sec 2 cites § 265.302 (`iwf_definition_cites_differ`).
* The closure list in Sec 11 A names pools, spas and interactive features but
  not artificial swimming lagoons, though the next sentence locks lagoon gates
  (`lagoon_not_in_closure_list`).
* Sec 8 A(3)'s enhanced punishment (up to $1,000 and 30 days' jail) is outside
  what a Class C misdemeanor carries under Penal Code § 12.23
  (`enhanced_exceeds_class_C`).
* Exhibit A prices a first, second and third re-inspection; a fourth has no
  listed fee (`no_fourth_reinspection_fee`).
* Two provisions carry the label "Sec 12": Severability and Effective Date.
* Sec 8 B(4) raises the civil penalty for one who "has previously violated this
  section", but Sec 8 itself imposes no duties; it also speaks of a "trial of
  the defendant" for a civil penalty. Read here as a prior violation of these
  rules (`civilRange`).
-/

namespace TxLaw.Harris.Rules.PoolSpa

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The four kinds of facility the rules reach (Preface, Sec 1). A spa is a
"pool" under Sec 2; it is kept apart here because Exhibit A names it. -/
inductive Kind where
  | pool | spa | interactiveWaterFeature | lagoon
  deriving DecidableEq, Repr

/-- What Secs 1–3 ask about one facility. -/
structure Facility where
  kind : Kind
  /-- In the unincorporated county, ETJ included (Sec 3A). -/
  unincorporated : Bool := true
  /-- `some n` if it serves only `n` dwellings (a home or duplex); `none` if it
  serves the public or anything else. (Sec 1) -/
  servesOnlyDwellings : Option Nat := none
  /-- Use for swimming or bathing abandoned or discontinued. (Sec 2) -/
  abandoned : Bool := false
  /-- "filled to the surface with earth, bank sand or other similar material". (Sec 2) -/
  filledToSurface : Bool := false
  /-- Separate filter systems, for Exhibit A's pool/spa permit fee. -/
  filterSystems : Nat := 1
  /-- "operated solely by an educational institution/school or Harris County agency". (Sec 3B) -/
  schoolOrCountyAgency : Bool := false
  deriving DecidableEq, Repr

/-- A water test, in hundredths. (Sec 11 A) -/
structure WaterTest where
  /-- pH × 100. -/
  pH : Nat
  /-- Chlorine, ppm × 100. -/
  chlorine : Nat
  /-- Disinfectant below the minimum set by the Department of State Health
  Services. The minimum itself is not in the text. -/
  disinfectantBelowStateMin : Bool := false
  /-- `some false` if the main drain cannot be seen; `none` if there is no
  main drain ("if applicable"). -/
  mainDrainVisible : Option Bool := some true
  /-- "Any other imminent health hazards". -/
  otherImminentHazard : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Sec 1: a facility "serving only one or two dwellings (a single-family home
or duplex) ... is exempt from these rules". -/
def sec1Exempt (f : Facility) : Bool :=
  match f.servesOnlyDwellings with
  | some n => 1 ≤ n && n ≤ 2
  | none => false

/-- Sec 2: an abandoned pool "shall nevertheless remain a pool ... unless
filled to the surface". -/
def sec2IsPool (f : Facility) : Bool := !f.filledToSurface

/-- Sec 2: such a pool "shall be recognized as a nonactive pool and will
require annual surveillance". -/
def sec2Nonactive (f : Facility) : Bool := f.abandoned && sec2IsPool f

/-- Secs 3A and 3D: a facility in the unincorporated county needs its own
permit, unless Sec 1 exempts it or Sec 2 says it is no longer a pool. -/
def sec3ANeedsPermit (f : Facility) : Bool :=
  f.unincorporated && !sec1Exempt f && sec2IsPool f

/-- Sec 3A: "a separate valid permit ... for each pool". Permits for a property. -/
def sec3APermitCount (fs : List Facility) : Nat := (fs.filter sec3ANeedsPermit).length

/-- Sec 3A: "The permit will be valid for one year." In months. -/
def permitTermMonths : Nat := 12

/-- Sec 4E: an operator's certificate is "valid for a period of two years". -/
def operatorCertificateMonths : Nat := 24

/-- Sec 3A, first deadline: "within 180 days after the date of recorded regulation". -/
def sec3ADaysAfterRecording : Nat := 180

/-- Sec 3A, second deadline: "within 30 days after permit notice by PHS". -/
def sec3ADaysAfterNotice : Nat := 30

/-- Last day to apply, counted from recording, on the reading that the owner
has whichever deadline is **later**. `notice` is the day PHS gave notice, if it did. -/
def deadlineLater (notice : Option Nat) : Nat :=
  match notice with
  | some n => max sec3ADaysAfterRecording (n + sec3ADaysAfterNotice)
  | none => sec3ADaysAfterRecording

/-- The other reading: whichever deadline comes **first**. -/
def deadlineEarlier (notice : Option Nat) : Nat :=
  match notice with
  | some n => min sec3ADaysAfterRecording (n + sec3ADaysAfterNotice)
  | none => sec3ADaysAfterRecording

/-- Sec 3B: no permit, inspection or re-inspection fee for a facility run
solely by a school or a county agency. Compliance is still required. -/
def sec3BFeeExempt (f : Facility) : Bool := f.schoolOrCountyAgency

/-- Sec 3E: the new owner "shall notify PHS within ten days after assuming ownership". -/
def sec3ENoticeTimely (daysAfterAssuming : Nat) : Bool := daysAfterAssuming ≤ 10

/-- Sec 4C: conditions may be placed on a permit "where violations are out four
or more times in the past two years (rolling) and has also been out one or more
times in the past year (rolling)". Counts are of inspections with violations out. -/
def sec4CMayCondition (outPast2Years outPastYear : Nat) : Bool :=
  4 ≤ outPast2Years && 1 ≤ outPastYear

/-- Sec 6C: business days to request a hearing after receiving notice. -/
def sec6CRequestDays : Nat := 3

/-- Sec 6C: the hearing "must be held within 15 business days" of the request. -/
def sec6CHearingDays : Nat := 15

/-- Sec 11 A(2): "pH below 7.0 or above 7.8". -/
def closePH (w : WaterTest) : Bool := w.pH < 700 || 780 < w.pH

/-- Sec 11 A(4): "Chlorine levels below 1.0 ppm or above 8 ppm". -/
def closeChlorine (w : WaterTest) : Bool := w.chlorine < 100 || 800 < w.chlorine

/-- Sec 11 A(3): "Inability to see main drain, if applicable". -/
def closeDrain (w : WaterTest) : Bool := w.mainDrainVisible == some false

/-- Sec 11 A: "A public pool, spa or interactive water features and fountains
shall be closed if any of the following conditions occur". -/
def mustCloseWater (w : WaterTest) : Bool :=
  w.disinfectantBelowStateMin || closePH w || closeDrain w || closeChlorine w
    || w.otherImminentHazard

/-- The kinds the Sec 11 A list names. Lagoons are not among them. -/
def closureListNames : Kind → Bool
  | .pool | .spa | .interactiveWaterFeature => true
  | .lagoon => false

/-- The kinds whose gates the sentence after the list says shall be locked. -/
def gateLockNames : Kind → Bool
  | _ => true

/-- Sec 11 A as written: a closure for a listed kind of facility. -/
def mustClose (k : Kind) (w : WaterTest) : Bool := closureListNames k && mustCloseWater w

/-! ### Exhibit A: Pool, Spa, Lagoon Fees -/

/-- Each line of Exhibit A. -/
inductive FeeItem where
  | permitPoolSpaPerFilter | permitInteractiveFeature | permitLagoon
  | reinspection1 | reinspection2 | reinspection3
  | facilityPlanReview | nonactiveSurveillance | planReviewReinspection
  | changeOfOwnership | changeOfOwnershipReinspection
  | duplicateOrReplacementPermit | poolTrainingClass
  deriving DecidableEq, Repr

/-- Exhibit A, line by line, in cents. -/
def fee : FeeItem → Cents
  | .permitPoolSpaPerFilter => 125_00
  | .permitInteractiveFeature => 125_00
  | .permitLagoon => 125_00
  | .reinspection1 => 200_00
  | .reinspection2 => 350_00
  | .reinspection3 => 500_00
  | .facilityPlanReview => 125_00
  | .nonactiveSurveillance => 75_00
  | .planReviewReinspection => 50_00
  | .changeOfOwnership => 125_00
  | .changeOfOwnershipReinspection => 50_00
  | .duplicateOrReplacementPermit => 40_00
  | .poolTrainingClass => 50_00

/-- Every line of Exhibit A, once each, in the order printed. -/
def allItems : List FeeItem :=
  [.permitPoolSpaPerFilter, .permitInteractiveFeature, .permitLagoon,
   .reinspection1, .reinspection2, .reinspection3, .facilityPlanReview,
   .nonactiveSurveillance, .planReviewReinspection, .changeOfOwnership,
   .changeOfOwnershipReinspection, .duplicateOrReplacementPermit, .poolTrainingClass]

/-- Exhibit A: "Permit (Swimming Pool/Spa) per separate filter system"; the
interactive feature and lagoon permits are flat. -/
def permitFee (f : Facility) : Cents :=
  match f.kind with
  | .pool | .spa => fee .permitPoolSpaPerFilter * f.filterSystems
  | .interactiveWaterFeature => fee .permitInteractiveFeature
  | .lagoon => fee .permitLagoon

/-- The `n`th re-inspection after a failed inspection (Sec 5C, Exhibit A).
Exhibit A lists only the first three. -/
def reinspectionFee : Nat → Option Cents
  | 1 => some (fee .reinspection1)
  | 2 => some (fee .reinspection2)
  | 3 => some (fee .reinspection3)
  | _ => none

/-- The yearly charge for one facility. **A choice:** a nonactive pool pays the
"Nonactive Pool Surveillance Fee" instead of a permit fee. Sec 3A literally
asks a permit "for each pool", and Sec 2 keeps a nonactive pool a pool; the
text does not say whether the surveillance fee replaces or adds to the permit fee. -/
def annualFee (f : Facility) : Cents :=
  if !sec3ANeedsPermit f || sec3BFeeExempt f then 0
  else if sec2Nonactive f then fee .nonactiveSurveillance
  else permitFee f

/-! ### Sec 8: Penalties -/

/-- Sec 8 A(3): a conviction "under this chapter within a year before" the
offense being tried. -/
def priorWithinYear (daysSincePrior : Option Nat) : Bool :=
  match daysSincePrior with
  | some d => d ≤ 365
  | none => false

/-- Highest fine for one offense, in cents. Without the enhancement Sec 8 A(2)
says only "class C misdemeanor ... punishable by a fine set forth by the Justice
of the Peace"; the Class C ceiling is from Penal Code § 12.23. -/
def criminalMaxFine (daysSincePrior : Option Nat) : Cents :=
  if priorWithinYear daysSincePrior then 1_000_00 else maxFine .classC * 100

/-- Lowest fine. Sec 8 A(3) sets $10 when enhanced; otherwise none is stated. -/
def criminalMinFine (daysSincePrior : Option Nat) : Cents :=
  if priorWithinYear daysSincePrior then 10_00 else 0

/-- Longest jail for one offense, in days: Sec 8 A(3) allows 30 when enhanced. -/
def criminalMaxJailDays (daysSincePrior : Option Nat) : Nat :=
  if priorWithinYear daysSincePrior then 30 else 0

/-- Sec 8 A(4): "Each day of a continuing violation is a separate offense." -/
def criminalMaxTotal (daysSincePrior : Option Nat) (days : Nat) : Cents :=
  days * criminalMaxFine daysSincePrior

/-- Sec 8 B(3)–(4): the civil penalty range "for each violation and for each
day", in cents. `prior` reads B(4)'s "previously violated this section" as a
prior violation of these rules. -/
def civilRange (prior : Bool) : Cents × Cents :=
  if prior then (10_00, 1_000_00) else (10_00, 200_00)

/-- The most civil penalty for `violations` violations each lasting `days` days. -/
def civilMaxTotal (prior : Bool) (violations days : Nat) : Cents :=
  violations * days * (civilRange prior).2

/-! ### Cross-references -/

/-- Sec 2: the TAC section defining "interactive water features and fountains". -/
def iwfDefinitionSec2 : String := "25 TAC 265.302"

/-- Sec 3A: the TAC section it cites for the same term. -/
def iwfDefinitionSec3A : String := "25 TAC 265.182"

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(43, "Sec_1_Purposes"), (43, "Sec_2_Definitions,_Pool_And_Spa"),
   (43, "Sec_3A_Separate_Permit_For_Each_Pool"), (43, "Sec_3B_Exemption_From_Fees"),
   (43, "Sec_3D_Permit_Required"), (43, "Sec_3E_Nontransferable_(Change_Of_Ownership)"),
   (43, "Sec_4C_Inspection_By_PHS"), (43, "Sec_4E_Operator's_Certificate"),
   (43, "Sec_5C_Re-Inspection"), (43, "Sec_6C_Right_To_Request_A_Hearing"),
   (43, "Sec_8_Penalties"), (43, "Sec_11_Enforcement,_Pools_And_Spas"),
   (43, "Sec_12,_Severability,_Pools_And_Spas"), (43, "Sec_12_Effective_Date"),
   (43, "Exhibit_A,_Pool,_Spa,_Lagoon_Fees")]

#guard countyCitesExist countyCites

/-- The state section relied on: the Class C ceiling. -/
def cites : List (Code × String) := [(.PE, "12.23")]

#guard citesExist cites

/-- Exhibit A is listed whole and once: every line is in `allItems`, no line twice. -/
theorem allItems_complete (i : FeeItem) : i ∈ allItems := by
  cases i <;> decide

theorem allItems_nodup : allItems.Nodup := by decide

/-- Every fee in Exhibit A is between $40 and $500. -/
theorem fees_bounded (i : FeeItem) : 40_00 ≤ fee i ∧ fee i ≤ 500_00 := by
  cases i <;> decide

/-- Re-inspections get dearer: $200, $350, $500. -/
theorem reinspection_escalates :
    reinspectionFee 1 = some 200_00 ∧ reinspectionFee 2 = some 350_00 ∧
    reinspectionFee 3 = some 500_00 := by decide

/-- **A gap:** Exhibit A lists no fee for a fourth or later re-inspection, though
Sec 5C requires "a passing re-inspection" after every failure. -/
theorem no_fourth_reinspection_fee (n : Nat) (h : 4 ≤ n) : reinspectionFee n = none := by
  unfold reinspectionFee
  split <;> first | omega | rfl

/-- A home or duplex pool needs no permit; a triplex's does. Sec 1's exemption
stops at two dwellings. -/
theorem two_dwellings_exempt_three_not :
    sec3ANeedsPermit { kind := .pool, servesOnlyDwellings := some 2 } = false ∧
    sec3ANeedsPermit { kind := .pool, servesOnlyDwellings := some 3 } = true := by decide

/-- An abandoned pool still needs a permit (and is nonactive) until it is filled
to the surface; once filled it is not a pool at all. -/
theorem abandoned_pool_stays_a_pool :
    sec3ANeedsPermit { kind := .pool, abandoned := true } = true ∧
    sec2Nonactive { kind := .pool, abandoned := true } = true ∧
    sec3ANeedsPermit { kind := .pool, abandoned := true, filledToSurface := true } = false := by
  decide

/-- **Per pool or per filter?** Sec 3A asks one permit for each pool; Exhibit A
charges the pool/spa permit per filter system. One pool on two filter systems
is one permit costing $250. -/
theorem permit_count_and_fee_measure_differently :
    let p : Facility := { kind := .pool, filterSystems := 2 }
    sec3APermitCount [p] = 1 ∧ annualFee p = 250_00 := by decide

/-- A pool/spa permit fee grows with the number of filter systems. -/
theorem permitFee_monotone_filters (k : Kind) (n m : Nat) (h : n ≤ m) :
    permitFee { kind := k, filterSystems := n } ≤ permitFee { kind := k, filterSystems := m } := by
  cases k <;> simp only [permitFee, fee] <;>
    first | exact Nat.le_refl _ | exact Nat.mul_le_mul_left _ h

/-- Sec 3B: a school's or county agency's pool owes nothing however many filters
it has. -/
theorem school_pool_pays_nothing (n : Nat) :
    annualFee { kind := .pool, filterSystems := n, schoolOrCountyAgency := true } = 0 := by
  simp [annualFee, sec3BFeeExempt]

/-- Nothing outside the unincorporated county is charged. -/
theorem city_pool_pays_nothing (f : Facility) (h : f.unincorporated = false) :
    annualFee f = 0 := by
  simp [annualFee, sec3ANeedsPermit, h]

/-- **Sec 3A's deadlines.** "within 180 days after the date of recorded
regulation or within 30 days after permit notice by PHS": with notice on day
10, an owner has until day 180 on one reading and day 40 on the other. -/
theorem deadline_readings_differ : deadlineLater (some 10) = 180 ∧ deadlineEarlier (some 10) = 40 := by
  decide

/-- The readings agree whenever notice comes on day 150 or later. -/
theorem deadline_readings_agree_late_notice (n : Nat) (h : 150 ≤ n) :
    deadlineLater (some n) = n + 30 ∧ deadlineEarlier (some n) = 180 := by
  simp [deadlineLater, deadlineEarlier, sec3ADaysAfterRecording, sec3ADaysAfterNotice]
  omega

/-- Sec 4C: four or more violations in two years are not enough by themselves;
one must fall within the past year. -/
theorem old_violations_alone_no_conditions : sec4CMayCondition 10 0 = false := by decide

/-- Sec 4C needs at least four in two years whatever happened in the past year. -/
theorem conditions_need_four (a b : Nat) (h : sec4CMayCondition a b = true) : 4 ≤ a := by
  simp [sec4CMayCondition] at h
  omega

/-- An operator's certificate outlasts two yearly permits. -/
theorem certificate_spans_two_permits : operatorCertificateMonths = 2 * permitTermMonths := rfl

/-- Sec 6C: from notice to the latest permissible hearing, at most 18 business days. -/
theorem hearing_within_18_business_days : sec6CRequestDays + sec6CHearingDays = 18 := rfl

/-- Sec 11 A's pH and chlorine bounds are inclusive: water at exactly pH 7.0,
pH 7.8, 1.0 ppm and 8.0 ppm passes on those two tests. -/
theorem bounds_inclusive :
    mustCloseWater { pH := 700, chlorine := 100 } = false ∧
    mustCloseWater { pH := 780, chlorine := 800 } = false ∧
    mustCloseWater { pH := 699, chlorine := 100 } = true ∧
    mustCloseWater { pH := 700, chlorine := 801 } = true := by decide

/-- With nothing else wrong, a pool must close exactly when pH or chlorine is
out of its band. -/
theorem closure_iff_out_of_band (p c : Nat) :
    mustCloseWater { pH := p, chlorine := c } = true ↔
      (p < 700 ∨ 780 < p) ∨ (c < 100 ∨ 800 < c) := by
  simp [mustCloseWater, closePH, closeChlorine, closeDrain] <;> omega

/-- **Lagoons are missing from the closure list.** Sec 11 A lists pools, spas
and interactive features; the next sentence says lagoon gates "shall be
locked until all violations have been corrected". -/
theorem lagoon_not_in_closure_list :
    mustClose .lagoon { pH := 500, chlorine := 0 } = false ∧
    mustClose .pool { pH := 500, chlorine := 0 } = true ∧
    gateLockNames .lagoon = true := by decide

/-- **The enhancement leaves Class C behind.** Sec 8 A(2) makes an offense
Class C "unless otherwise noted or enhanced"; under A(3) a repeat offender
within a year faces up to $1,000 and 30 days in jail, while Class C carries
at most $500 and no confinement (Penal Code § 12.23). -/
theorem enhanced_exceeds_class_C :
    criminalMaxFine (some 100) > maxFine .classC * 100 ∧
    criminalMaxJailDays (some 100) = 30 ∧ maxConfinement .classC = .none := by decide

/-- A prior conviction more than a year back does not enhance. -/
theorem old_prior_not_enhanced : criminalMaxFine (some 366) = 500_00 := by decide

/-- A prior never lowers the most a court may fine. -/
theorem prior_never_lowers_fine (d : Option Nat) :
    criminalMaxFine none ≤ criminalMaxFine d := by
  cases d with
  | none => exact Nat.le_refl _
  | some x =>
    simp only [criminalMaxFine, priorWithinYear, maxFine]
    by_cases hx : x ≤ 365 <;> simp [hx]

/-- Sec 8 B: a prior violation multiplies the civil ceiling by five and leaves
the floor at $10. -/
theorem civil_prior_five_times :
    (civilRange true).2 = 5 * (civilRange false).2 ∧
    (civilRange true).1 = (civilRange false).1 := by decide

/-- Every day of every violation adds to the civil ceiling. -/
theorem civilMaxTotal_monotone_days (p : Bool) (v d e : Nat) (h : d ≤ e) :
    civilMaxTotal p v d ≤ civilMaxTotal p v e := by
  unfold civilMaxTotal
  exact Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ h)

/-- **Two citations for one term.** Sec 2 defines "interactive water features
and fountains" by 25 TAC § 265.302; Sec 3A cites § 265.182. -/
theorem iwf_definition_cites_differ : iwfDefinitionSec2 ≠ iwfDefinitionSec3A := by decide

/-! ### Worked cases -/

-- An apartment pool with one filter: $125 a year.
example : annualFee { kind := .pool } = 125_00 := by decide
-- An HOA spa on three filter systems: $375.
example : annualFee { kind := .spa, filterSystems := 3 } = 375_00 := by decide
-- A splash pad and a lagoon at one development: two permits, $125 each.
example : sec3APermitCount [{ kind := .interactiveWaterFeature }, { kind := .lagoon }] = 2 ∧
    annualFee { kind := .lagoon } = 125_00 := by decide
-- An abandoned, unfilled hotel pool: the $75 surveillance fee (on this file's choice).
example : annualFee { kind := .pool, abandoned := true } = 75_00 := by decide
-- pH 7.4 and 3 ppm chlorine with the drain visible: stays open.
example : mustClose .pool { pH := 740, chlorine := 300 } = false := by decide
-- Cloudy water, drain invisible: closed even with good chemistry.
example : mustClose .spa { pH := 740, chlorine := 300, mainDrainVisible := some false } = true := by
  decide
-- Ten days of a continuing violation, second offense within the year: up to $10,000.
example : criminalMaxTotal (some 200) 10 = 10_000_00 := by decide
-- Civil: two violations for five days, no prior: up to $2,000.
example : civilMaxTotal false 2 5 = 2_000_00 := by decide
-- New owner who notifies on day 11 is late.
example : sec3ENoticeTimely 11 = false := by decide

end TxLaw.Harris.Rules.PoolSpa
