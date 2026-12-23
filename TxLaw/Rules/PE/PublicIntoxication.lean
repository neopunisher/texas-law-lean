import TxLaw.Rules.AL.MinorAlcoholOffenses

/-!
# Penal Code § 49.02: public intoxication

From the official text, current through 2025 (last amended by Acts 2007, 80th
Leg., R.S., ch. 68). For a person under 21, (e) borrows the punishment of
Alcoholic Beverage Code § 106.071, taken from `AL.MinorAlcoholOffenses`.

**What turns on the words.** § 106.071(c) raises the range for a minor "who has
been previously convicted at least twice of an offense to which this section
applies", a list of Alcoholic Beverage Code sections that does not include
§ 49.02. So, on the reading taken here, earlier public intoxication convictions
never raise a minor's range (`CaseLaw.priorPublicIntoxication`). An adult is
different: § 12.43(c) raises the punishment after three recent convictions under
§ 49.02 or § 42.01.

**Modelled.** (a), (a-1), (b), (c) and (e), with "intoxicated" from § 49.01(2)
and the repeat rule of § 12.43(c) for an adult.

**Not modelled.** Whether a place is public or a degree of intoxication
endangers (findings); (d), which concerns the verdict at a § 49.04 trial;
§ 106.071(d)'s community service and licence suspension (see that block), (i)'s
bar on deferred disposition, and the awareness or education program § 106.115
requires of a minor convicted under § 49.02. A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.PublicIntoxication

open AL.MinorAlcoholOffenses (Defendant Range b071)

structure Facts where
  /-- "appears in a public place". (a) -/
  inPublicPlace : Bool
  /-- "a premises licensed or permitted under the Alcoholic Beverage Code". (a-1) -/
  onLicensedPremises : Bool := false
  /-- "not having the normal use of mental or physical faculties by reason of the
  introduction of" alcohol, a drug or another substance. § 49.01(2)(A) -/
  lostNormalUse : Bool := true
  /-- The alcohol concentration in thousandths: 0.08 is 80. § 49.01(2)(B) -/
  alcoholConcentration : Nat := 0
  /-- "to the degree that the person may endanger the person or another". (a) -/
  mayEndanger : Bool := true
  /-- "administered for therapeutic purposes and as a part of the person's
  professional medical treatment by a licensed physician". (b) -/
  medicalTreatment : Bool := false
  /-- Age in whole years when the offense was committed. (e) -/
  ageAtOffense : Nat
  /-- The day of the offense. -/
  on : Day := date 2026 1 1
  /-- The days of the earlier offenses under § 42.01 or § 49.02 of which the
  person "has been before convicted". § 12.43(c) -/
  priorOffenseDays : List Day := []
  /-- The defendant as § 106.071 asks, when under 21 at the offense. -/
  minorRecord : Defendant := { ageAtTrial := ageAtOffense }
  deriving Repr

/-- § 49.01(2): either way, "having an alcohol concentration of 0.08 or more"
being the second. -/
def intoxicated (f : Facts) : Bool := f.lostNormalUse || decide (80 ≤ f.alcoholConcentration)

/-- (a) and (a-1). -/
def a (f : Facts) : Bool :=
  (f.inPublicPlace || f.onLicensedPremises) && intoxicated f && f.mayEndanger

inductive Result where
  | noOffense
  /-- (b): a defense. -/
  | defense
  /-- (c): a Class C misdemeanor. -/
  | classC
  /-- § 12.43(c): a Class C offense "punished by" a fine to $2,000, confinement to
  180 days, or both. -/
  | classCRepeat
  /-- (e): "punishable in the same manner as if the minor committed an offense to
  which Section 106.071, Alcoholic Beverage Code, applies". -/
  | asMinor (r : Range)
  deriving DecidableEq, Repr

/-- § 12.43(c): convicted "three times" before, "and each prior offense was
committed in the 24 months preceding" this one. -/
def repeatOffender (f : Facts) : Bool :=
  decide (3 ≤ (f.priorOffenseDays.filter fun d =>
    decide (d < f.on) && decide (f.on ≤ plusMonths d 24)).length)

/-- § 49.02, with § 12.43(c). **A choice:** (c) is not applied to a person under
21, who is punished under (e); see `CaseLaw.repeatMinor`. -/
def result (f : Facts) : Result :=
  if !a f then .noOffense
  else if f.medicalTreatment then .defense
  else if f.ageAtOffense < 21 then .asMinor (b071 f.minorRecord)
  else if repeatOffender f then .classCRepeat
  else .classC

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "49.02"), (.PE, "49.01"), (.AL, "106.071"), (.AL, "106.01"), (.AL, "106.115"), (.PE, "12.23"), (.PE, "12.43")]

#guard citesExist cites

/-- **A licensed premises is a public place** for this section. -/
theorem licensed_premises_is_public (f : Facts) (h : f.onLicensedPremises = true)
    (hi : intoxicated f = true) (he : f.mayEndanger = true) : a f = true := by
  simp [a, h, hi, he]

/-- Intoxication that endangers no one is not an offense, anywhere. -/
theorem harmless_is_no_offense (f : Facts) (h : f.mayEndanger = false) :
    result f = .noOffense := by
  simp [result, a, h]

example : result { inPublicPlace := true, ageAtOffense := 30 } = .classC := by decide
/-- Three convictions within two years raise an adult's punishment; an older one
does not count. -/
example : result {
    inPublicPlace := true, ageAtOffense := 30, on := date 2026 6 1,
    priorOffenseDays := [date 2025 1 1, date 2025 6 1, date 2026 1 1] }
    = .classCRepeat := by decide
example : result {
    inPublicPlace := true, ageAtOffense := 30, on := date 2026 6 1,
    priorOffenseDays := [date 2023 1 1, date 2025 6 1, date 2026 1 1] }
    = .classC := by decide
/-- 0.10 with normal faculties is still intoxicated. -/
example : result {
    inPublicPlace := true, lostNormalUse := false, alcoholConcentration := 100,
    ageAtOffense := 30 } = .classC := by decide
example : result { inPublicPlace := false, onLicensedPremises := true, ageAtOffense := 30 }
    = .classC := by decide
example : result { inPublicPlace := true, medicalTreatment := true, ageAtOffense := 30 }
    = .defense := by decide
example : result { inPublicPlace := true, ageAtOffense := 19 } = .asMinor .classC := by decide
/-- A 19-year-old with two earlier minor-in-possession convictions: the
enhanced range. -/
example : result {
    inPublicPlace := true, ageAtOffense := 19,
    minorRecord := {
      ageAtTrial := 19, priors :=
      [{ section_ := .s106_05 }, { section_ := .s106_05 }] } }
    = .asMinor .enhanced := by decide
/-- The same record, tried at 21: no longer "a minor" at trial (§ 106.071(c)). -/
example : result {
    inPublicPlace := true, ageAtOffense := 20,
    minorRecord := {
      ageAtTrial := 21, ageAtOffense := 20, priors :=
      [{ section_ := .s106_05 }, { section_ := .s106_05 }] } }
    = .asMinor .classC := by decide

namespace CaseLaw

/-- `AL.MinorAlcoholOffenses.f071` counts no § 49.02 prior. -/
def priorPublicIntoxication : OpenQuestion where
  sections := [(.PE, "49.02"), (.AL, "106.071")]
  question := "§ 49.02(e) punishes a person under 21 'in the same manner as if the minor \
    committed an offense to which Section 106.071' applies. Does an earlier public intoxication \
    conviction of a minor then count as a prior 'offense to which this section applies' under \
    § 106.071(c)?"
  assumed := "No: § 106.071(a) lists only Alcoholic Beverage Code sections, so only those priors \
    count (`result`)."

theorem priorPublicIntoxication_settled : Settled priorPublicIntoxication := sorry

/-- `result` for a repeat offender under 21. -/
def repeatMinor : OpenQuestion where
  sections := [(.PE, "49.02"), (.PE, "12.43")]
  question := "§ 12.43(c) reaches an offense 'punishable as a Class C misdemeanor under Section \
    42.01 or 49.02'. Does it reach a person under 21, whom § 49.02(e) punishes as under \
    Alcoholic Beverage Code § 106.071?"
  assumed := "No: such a person is punished under (e) only (`result`)."

theorem repeatMinor_settled : Settled repeatMinor := sorry

end CaseLaw

end TxLaw.Rules.PE.PublicIntoxication
