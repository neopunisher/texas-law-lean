import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 37: public utilities and cable television

Written from the printed code (Supplement No. 92; Chapter 37 as replaced by
Ord. No. 2023-1079), in three passes:

1. **Types** – a utility (electric, gas, water and sewer; class A to D), a
   rate filing, a system improvement charge application, a discovery request.
2. **The text, section by section** – the scope rule (§ 37-2); the
   relocation duty (§ 37-3); filing duties and waivers (§§ 37-11, 37-13);
   the rate filing packages and deadlines for water (§ 37-20), gas (§ 37-30)
   and electric utilities (§ 37-40); the system improvement charge (§ 37-22);
   reduced rates for elderly customers (§ 37-23); the gas annual report
   (§ 37-31) and electric reports (§ 37-41); the discovery deadlines and the
   voluminous-material rule (§§ 37-52 to 37-57); supplemental rebuttal
   deadlines (§ 37-68(4)); the PEG channel application (§§ 37-82, 37-83).
   Chapter 37 names no penalty of its own, so § 1-6 applies to what it makes
   "unlawful": a fine "not exceeding $500.00", each day a separate offense.
3. **Statements and proofs.**

Money is in cents; rates of return in basis points; meter multipliers in
hundredths.

What the text leaves open, each stated as a theorem:

* **The SIC calculation points to the wrong subsection.** § 37-22(c)(2)
  requires "A calculation of the system improvement charge in accordance with
  subsection (f) of this section"; (f) is about reconciliation ("shall be
  conducted in accordance with 16 Tex. Admin. Code § 24.76(i)"), and the
  formula is in (d) (`sic_calculation_reference`).
* **Filing completeness that refers to itself.** § 37-30(c) and § 37-40(b) say
  an application is not "properly filed until all items listed in
  subparagraphs (a)-(c) of this section have been filed". In § 37-40, (b) is
  that very sentence and (c) a duty to give public notice; in § 37-30, (c) is
  the sentence. Neither lists "items" (`completeness_self_reference`). The
  over-wide reference is mostly harmless: the items listed in (a)–(c) are the
  items of (a). What it leaves open is whether proof of the public notice that
  (b) or (c) requires is itself an "item" that must be filed
  (`CaseLaw.completenessItems`).
* **A loose reference in the water completeness rule.** § 37-20(e) requires
  "all items listed in subsection (1)—(5)", i.e. (a)(1)–(5). This is a floor
  ("shall not consider ... properly filed until"), not a definition, so it does
  not make a filing without the (b)–(c) testimony or affidavits or the (d) proof
  of notice "properly filed"; (d) separately says proof of notice "must be
  filed ... as part of the rate change application". The (e) gate alone just
  does not catch those omissions (`water_completeness_readings`).
* **"Voluminous" is defined only from below.** § 37-53(d) relies on material
  "voluminous, as defined in section 37-54", but § 37-54(1) says only that
  responses "of less than 1000 pages are not voluminous"; whether 1,000 pages or
  more is voluminous is not said (`voluminous_one_sided`). Read as the
  complement, it is.
* **Objections before answers, by calendar.** Objections are due in 5
  calendar days, answers in 10 (§§ 37-57, 37-52); the director may move either
  (§§ 37-52, 37-56). The defaults are consistent: every objection deadline
  falls before the answer it suspends (`objections_before_answers`).

Choices, each marked "**A choice:**" where made: "not older than N years" is
measured to the anniversary; the garbled meter table of § 37-22(d)(11) is read
as the AWWA meter-equivalent scale it reproduces.

Not modelled: the information files and reports as lists of documents
(§§ 37-10 to 37-17, 37-21) beyond their deadlines; hearing procedure
(§§ 37-60 to 37-69) beyond the rebuttal deadlines; standards of service adopted
by reference (§ 37-70); the PEG channel fee, left to the city fee schedule
(§ 37-84). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch37Utilities

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state definitions § 37-1 adopts: "Electric utility" (Utilities Code
§ 31.002(6)), "Gas utility" (§ 101.003(7)), "Telecommunications utility"
(§ 51.002(11)), "Water and sewer utility" (Water Code § 13.002(23)). -/
def cites : List (Code × String) :=
  [(.UT, "31.002"), (.UT, "101.003"), (.UT, "51.002"), (.WA, "13.002")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["37-2", "37-3", "37-11", "37-13", "37-20", "37-22", "37-23", "37-30", "37-31", "37-40",
   "37-41", "37-52", "37-53", "37-54", "37-55", "37-56", "37-57", "37-68", "37-82", "37-83"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types and general rules -/

/-- § 37-1 "Public utility means an electric utility, gas utility, or water and
sewer utility". -/
inductive Kind where
  | electric | gas | waterSewer
  deriving DecidableEq, Repr

/-- Water and sewer utility classes (A largest to D smallest). -/
inductive WClass where
  | A | B | C | D
  deriving DecidableEq, Repr

/-- § 37-2: "The provisions of this chapter shall not apply to any
municipally-owned public utility of the city." -/
def chapterApplies (cityOwned : Bool) : Bool := !cityOwned

/-- § 1-6(a): the fine for a violation of what § 37-3(a) makes "unlawful",
lasting `days` days, is Common's `generalMaxFine days`. -/
example : generalMaxFine 3 = dollars 1_500 := rfl

/-- § 37-3(a): work in the streets or public property "without first notifying
and receiving consent from the city" is unlawful. -/
def workOffense (notified consented : Bool) : Bool := !(notified && consented)

/-- § 37-3(b): relocate facilities "within thirty (30) calendar days after
receipt of written request by the director ... at no expense to the city". -/
def relocationTimely (daysAfterRequest : Nat) : Bool := daysAfterRequest ≤ 30

/-- § 37-11(b): amendments to the permanent file "without exception, prior to
filing any statement of intent to change rates". Days are day numbers. -/
def permanentFileUpdatedInTime (updateDay intentDay : Nat) : Bool := updateDay < intentDay

/-- § 37-13: a waiver "shall be effective only if requested by the utility in
writing and granted by the director in writing", and only for a report "not
otherwise required to be provided by law". -/
def waiverEffective (requestedInWriting grantedInWriting requiredByLaw : Bool) : Bool :=
  requestedInWriting && grantedInWriting && !requiredByLaw

/-! ## 2. Rate filings: §§ 37-20, 37-30, 37-40 -/

/-- §§ 37-20(a), 37-30(a), 37-40(a): the statement of intent is filed "at least
35 days before the effective date". -/
def filedEarlyEnough (daysBeforeEffective : Nat) : Bool := 35 ≤ daysBeforeEffective

/-- What a water and sewer filing contains. -/
structure WaterFiling where
  /-- (a)(1)–(5): the rate filing package items -/
  packageItems : Nat
  /-- (b)(2) or (c)(2): testimony (class A) or affidavits (B to D) -/
  support : Bool
  /-- (d): proof of notice -/
  proofOfNotice : Bool
  deriving Repr

/-- § 37-20(e): "The director shall not consider an application to change
rates to be properly filed until all items listed in subsection (1)—(5) of this
section have been filed" – the five package items only. A necessary condition
(the (e) gate), not a sufficient one. -/
def WaterFiling.properLiteral (f : WaterFiling) : Bool := 5 ≤ f.packageItems

/-- § 37-20 read whole: the package, the (b)/(c) support and the (d) proof of
notice, which "must be filed ... as part of the rate change application". -/
def WaterFiling.properWhole (f : WaterFiling) : Bool :=
  5 ≤ f.packageItems && f.support && f.proofOfNotice

/-- § 37-20(a)(1)–(2): the bill comparisons are at 5,000 and 10,000 gallons of
water and 5,000 gallons of sewer. -/
def comparisonVolumes : List Nat × List Nat := ([5_000, 10_000], [5_000])

/-- The subsections of §§ 37-30 and 37-40, and what each one is. -/
inductive Sub where
  /-- a list of package items -/
  | items
  /-- the "not ... properly filed until all items listed in subparagraphs
  (a)-(c)" rule itself -/
  | completenessRule
  /-- a duty to give public notice -/
  | noticeDuty
  deriving DecidableEq, Repr

/-- § 37-30: (a) items, (b) notice, (c) the completeness rule. -/
def gasSubs : List Sub := [.items, .noticeDuty, .completenessRule]

/-- § 37-40: (a) items, (b) the completeness rule, (c) notice. -/
def electricSubs : List Sub := [.items, .completenessRule, .noticeDuty]

/-- § 37-31: the gas annual report for a calendar year is "due not later than
April 1" of the next year. Month and day of filing in that next year. -/
def gasReportTimely (month day : Nat) : Bool := month < 4 || (month == 4 && day ≤ 1)

/-! ## 3. System improvement charge: § 37-22 -/

/-- § 37-22(b)(1): the newest base rate case may be no older than "a. Four
years for ... Class A ... b. Six years for ... Class B ... c. Eight years for
... Class C or Class D". -/
def sicMaxAgeYears : WClass → Nat
  | .A => 4 | .B => 6 | .C | .D => 8

/-- § 37-22(b)(1): eligible if "the latter of" the approving ordinance and the
Commission's final order "is not older than" the class limit. **A choice:**
measured to the anniversary. -/
def sicEligibleByAge (c : WClass) (ordinance order today : Day) : Bool :=
  let latest := if ordinance.n ≤ order.n then order else ordinance
  decide (today.n ≤ (anniversary latest (sicMaxAgeYears c)).n)

/-- § 37-22(b)(3), (4): "not ... more than once each calendar year", and not
"while it has a comprehensive rate proceeding pending". -/
def sicMayApply (adjustedThisYear proceedingPending : Bool) : Bool :=
  !adjustedThisYear && !proceedingPending

/-- § 37-22(c)(5): a utility earning "more than 75 basis points above the
return established" in its last base rate case must also file a statement
that the rates are just and reasonable. Returns in basis points. -/
def needsJustReasonableStatement (earnedBp authorizedBp : Nat) : Bool :=
  authorizedBp + 75 < earnedBp

/-- The inputs to the § 37-22(d) formula, in cents a year and basis points. -/
structure SicInputs where
  /-- original cost of eligible plant installed after the test year -/
  originalCost : Cents
  /-- accumulated depreciation on it -/
  accumulatedDepreciation : Cents
  /-- plant provided by customer agreements or contributions in aid of construction -/
  contributed : Cents
  /-- (10) the after-tax overall rate of return, in basis points -/
  rorBp : Nat
  federalIncomeTax : Cents
  depreciation : Cents
  adValorem : Cents
  otherRevenueTaxes : Cents
  /-- (11) "the most recent month's total customer meter equivalents" -/
  monthlyMeterEquivalents : Nat
  deriving Repr

/-- § 37-22(d)(3): "Reconcilable Cost = the original costs of eligible plant ...
less: a. Accumulated depreciation; and b. Any costs for plant provided by
explicit customer agreements or funded by customer contributions". -/
def SicInputs.reconcilableCost (s : SicInputs) : Cents :=
  s.originalCost - s.accumulatedDepreciation - s.contributed

/-- § 37-22(d): "SIC RR = (Reconcilable Cost * ROR) + Federal Income Taxes +
Depreciation + ad valorem taxes + other revenue related taxes". -/
def SicInputs.revenueRequirement (s : SicInputs) : Cents :=
  s.reconcilableCost * s.rorBp / 10_000 + s.federalIncomeTax + s.depreciation + s.adValorem +
    s.otherRevenueTaxes

/-- § 37-22(d)(11): "annualized meter equivalents, derived using the most recent
month's total customer meter equivalents multiplied by 12. The base SIC must be
calculated as the SIC RR divided by annual meter equivalents." Cents a year per
meter equivalent. -/
def SicInputs.baseSic (s : SicInputs) : Cents := s.revenueRequirement / (12 * s.monthlyMeterEquivalents)

/-- Meter sizes, in the § 37-22(d)(11) table. -/
inductive Meter where
  | fiveEighths | threeQuarters | one | oneHalf | two | three
  deriving DecidableEq, Repr

/-- § 37-22(d)(11): "The SIC for each meter size must be calculated as the base
SIC multiplied by the multiplier for that meter size." Multipliers in
hundredths: 1.00, 1.50, 2.50, 5.00, 8.00, 15.00. **A choice:** the printed
table, whose size labels are garbled, is read in the standard order. -/
def multiplier : Meter → Nat
  | .fiveEighths => 100 | .threeQuarters => 150 | .one => 250
  | .oneHalf => 500 | .two => 800 | .three => 1_500

def SicInputs.sicFor (s : SicInputs) (m : Meter) : Cents := s.baseSic * multiplier m / 100

/-- § 37-22(e): notice "By the first business day after it files"; "The
intervention deadline is 25 days from the date service of notice is complete." -/
def interventionDeadline (serviceCompleteDay : Nat) : Nat := serviceCompleteDay + 25

/-- § 37-22(c)(2): the subsection the calculation is to follow, as printed. -/
def calculationRefPrinted : Char := 'f'

/-- What subsections (d) and (f) of § 37-22 are about. -/
def subjectOf : Char → String
  | 'd' => "revenue requirement formula"
  | 'f' => "reconciliation"
  | _ => "other"

/-- § 37-23: reduced rates "for customers 65 years of age or older", without
recovering the cost "through charges to the utility's other customer classes". -/
def elderlyRateOk (age : Nat) (recoveredFromOtherClasses : Bool) : Bool :=
  decide (65 ≤ age) && !recoveredFromOtherClasses

/-! ## 4. Electric reports: § 37-41 -/

/-- An interruption's affected group: minutes out and customers affected. -/
abbrev Outage := List (Nat × Nat)

/-- § 37-41(2): "the total number of customer-minutes of the significant
interruption (sum of the interruption durations times the number of customers
affected)". -/
def customerMinutes (o : Outage) : Nat := (o.map fun (m, c) => m * c).sum

/-- § 37-41(2): a summary report is due "within five working days ... after the
end of a significant interruption lasting more than 24 hours". -/
def summaryRequired (durationMinutes : Nat) : Bool := minutesPerDay < durationMinutes

def summaryTimely (workingDaysAfterEnd : Nat) : Bool := workingDaysAfterEnd ≤ 5

/-! ## 5. Discovery: §§ 37-52 to 37-57 -/

/-- § 37-52: answers "within 10 calendar days after receipt"; § 37-57:
objections "within five calendar days of receipt". The director may move
either (§§ 37-52, 37-56): `extension` days added. -/
def answerDue (receivedDay extension : Nat) : Nat := receivedDay + 10 + extension
def objectionDue (receivedDay extension : Nat) : Nat := receivedDay + 5 + extension

/-- § 37-57(2): a privilege index "within two working days of the filing of
the objections"; (3) or "within three working days of receipt of an order"
overruling a relevance objection. Working-day counts. -/
def privilegeIndexDue (objectionsFiledWd : Nat) : Nat := objectionsFiledWd + 2
def postponedIndexDue (orderReceivedWd : Nat) : Nat := orderReceivedWd + 3

/-- § 37-54(1): "Responses to particular questions that consist of less than
1000 pages are not voluminous". That is all the text says. -/
def notVoluminous (pages : Nat) : Bool := pages < 1_000

/-- § 37-54, read as the complement: 1,000 pages or more is voluminous. -/
def voluminousComplement (pages : Nat) : Bool := 1_000 ≤ pages

/-- § 37-54(2), (3): voluminous material is made available where the director
designates, unless it "exceeds eight linear feet", in which case where it is
kept. Linear inches. -/
def availableAtDesignatedPlace (linearInches : Nat) : Bool := linearInches ≤ 8 * 12

/-- § 37-55: amend a response "within five working days of acquiring the
information". -/
def supplementTimely (workingDays : Nat) : Bool := workingDays ≤ 5

/-! ## 6. Hearings: § 37-68(4) -/

/-- § 37-68(4): "Written supplemental rebuttal ... shall be filed no later than
three working days after the date the evidence being rebutted was admitted."
Working-day numbers. -/
def writtenRebuttalTimely (admittedWd filedWd : Nat) : Bool := filedWd ≤ admittedWd + 3

/-- § 37-68(4): "Oral supplemental rebuttal shall be limited to evidence offered
to rebut evidence admitted less than five working days before". -/
def oralRebuttalAllowed (admittedWd offeredWd : Nat) : Bool := offeredWd < admittedWd + 5

/-! ## 7. PEG channels: §§ 37-82, 37-83 -/

/-- § 37-82(a): an application "shall contain" items (1)–(9). § 37-83: the
director "shall grant" a complying application and "shall deny" one that does
not. `items`: which of the nine are present. -/
def pegGranted (items : List Bool) : Bool := items.length == 9 && items.all id

/-! ## 8. Statements and proofs -/

/-- § 37-22(c)(2) sends the calculation to subsection (f), which is about
reconciliation; the formula is subsection (d). -/
theorem sic_calculation_reference :
    subjectOf calculationRefPrinted = "reconciliation" ∧
    subjectOf 'd' = "revenue requirement formula" := by decide

/-- In both §§ 37-30 and 37-40 the "(a)-(c)" whose "items" must be filed
include the completeness rule itself and a notice duty; only (a) lists items. -/
theorem completeness_self_reference :
    gasSubs.contains .completenessRule = true ∧ electricSubs.contains .completenessRule = true ∧
    (gasSubs.filter (· == .items)).length = 1 ∧ (electricSubs.filter (· == .items)).length = 1 := by
  decide

/-- A water filing with the five package items but no proof of notice passes
the § 37-20(e) gate and still fails § 37-20 read whole: (e) does not catch the
missing (d) proof, but (d) itself requires it. -/
theorem water_completeness_readings :
    WaterFiling.properLiteral ⟨5, true, false⟩ = true ∧
    WaterFiling.properWhole ⟨5, true, false⟩ = false := by decide

/-- The whole reading is the stricter: what it accepts the literal one accepts. -/
theorem whole_implies_literal (f : WaterFiling) (h : f.properWhole = true) : f.properLiteral = true := by
  simp only [WaterFiling.properWhole, WaterFiling.properLiteral, Bool.and_eq_true] at *
  exact h.1.1

/-- § 37-54 says 999 pages is not voluminous and says nothing of 1,000: the
"not voluminous" test fails at 1,000, and only the complement reading calls it
voluminous. -/
theorem voluminous_one_sided :
    notVoluminous 999 = true ∧ notVoluminous 1_000 = false ∧ voluminousComplement 1_000 = true := by
  decide

/-- With the same extension, an objection is always due five days before the
answer it suspends (§ 37-57(4)). -/
theorem objections_before_answers (r e : Nat) : objectionDue r e + 5 = answerDue r e := by
  simp [objectionDue, answerDue]; omega

/-- Class A must have had a rate case in the last four years: an order of
1 June 2020 supports an application on 1 June 2024 and not on 2 June 2024; a
class C utility has until 2028. -/
example : sicEligibleByAge .A (date 2019 1 1) (date 2020 6 1) (date 2024 6 1) = true ∧
    sicEligibleByAge .A (date 2019 1 1) (date 2020 6 1) (date 2024 6 2) = false ∧
    sicEligibleByAge .C (date 2019 1 1) (date 2020 6 1) (date 2028 6 1) = true := by decide

/-- The later of ordinance and order counts: an old ordinance with a recent
order is eligible. -/
example : sicEligibleByAge .A (date 2023 1 1) (date 2015 1 1) (date 2025 1 1) = true := by decide

/-- The age limits grow with smaller classes. -/
theorem sic_age_monotone : sicMaxAgeYears .A ≤ sicMaxAgeYears .B ∧
    sicMaxAgeYears .B ≤ sicMaxAgeYears .C ∧ sicMaxAgeYears .C = sicMaxAgeYears .D := by decide

/-- A worked SIC: $1,000,000 of plant, $100,000 depreciated, nothing
contributed, 8 percent return, $20,000 tax, $30,000 depreciation, $10,000 ad
valorem, no other taxes, 1,000 meter equivalents a month. Revenue requirement
$132,000; base SIC $11.00 a year; a 2-inch meter $88.00. -/
example :
    let s : SicInputs := ⟨1_000_000_00, 100_000_00, 0, 800, 20_000_00, 30_000_00, 10_000_00, 0, 1_000⟩
    s.reconcilableCost = 900_000_00 ∧ s.revenueRequirement = 132_000_00 ∧ s.baseSic = 11_00 ∧
      s.sicFor .two = 88_00 := by decide

/-- The meter multipliers rise with size. -/
theorem multipliers_increase :
    [Meter.fiveEighths, .threeQuarters, .one, .oneHalf, .two, .three].map multiplier =
      [100, 150, 250, 500, 800, 1_500] := by decide

/-- 75 basis points over is not "more than 75"; 76 is. -/
example : needsJustReasonableStatement 975 900 = false ∧ needsJustReasonableStatement 976 900 = true := by
  decide

example : interventionDeadline 3 = 28 := by decide

/-- The 35-day filing rule: 35 days before the effective date is enough, 34 is not. -/
example : filedEarlyEnough 35 = true ∧ filedEarlyEnough 34 = false := by decide

example : gasReportTimely 4 1 = true ∧ gasReportTimely 4 2 = false ∧ gasReportTimely 3 31 = true := by
  decide

/-- Two groups out 30 hours (1,800 minutes) and 25 hours: a summary is due; the
customer-minutes add up. -/
example : summaryRequired 1_800 = true ∧ summaryRequired (24 * 60) = false ∧
    customerMinutes [(1_800, 1_000), (1_500, 200)] = 2_100_000 := by decide

/-- Eight linear feet stays at the designated place; an inch more does not. -/
example : availableAtDesignatedPlace 96 = true ∧ availableAtDesignatedPlace 97 = false := by decide

example : writtenRebuttalTimely 10 13 = true ∧ writtenRebuttalTimely 10 14 = false := by decide
example : oralRebuttalAllowed 10 14 = true ∧ oralRebuttalAllowed 10 15 = false := by decide

example : elderlyRateOk 65 false = true ∧ elderlyRateOk 64 false = false ∧ elderlyRateOk 70 true = false := by
  decide

example : waiverEffective true true false = true ∧ waiverEffective true false false = false := by decide

example : chapterApplies true = false ∧ relocationTimely 30 = true ∧ relocationTimely 31 = false := by
  decide

example : pegGranted (List.replicate 9 true) = true ∧ pegGranted (List.replicate 8 true) = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def completenessItems : OpenQuestion where
  sections := [(.UT, "31.002"), (.UT, "101.003")]
  question := "Houston Code §§ 37-30(c), 37-40(b): which 'items listed in subparagraphs (a)-(c)' \
    must be filed before a gas or electric rate application is 'properly filed', when only (a) \
    lists items?"
  assumed := "The (a) items are required; whether proof of the (b)/(c) public notice must also \
    be filed is not decided (`completeness_self_reference`)."

def waterCompleteness : OpenQuestion where
  sections := [(.WA, "13.002")]
  question := "Houston Code § 37-20(e): may the director treat a water rate application as \
    'properly filed' once the (a)(1)–(5) items are in, though the (b)–(d) testimony, affidavits \
    or proof of notice are missing?"
  assumed := "(e) is read as a floor only (`WaterFiling.properLiteral`); the whole section, \
    including (d), is `WaterFiling.properWhole`."

theorem completenessItems_settled : Settled completenessItems := sorry
theorem waterCompleteness_settled : Settled waterCompleteness := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch37Utilities
