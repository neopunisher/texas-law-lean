import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XIII: convenience stores

Written from the printed code (Supplement No. 92), §§ 28-401 to 28-411: which
stores are covered, registration, training, signs, visibility, alarm, drop
safe, cameras, exterior lighting, and the § 1-6 fine.

What the text leaves open, each stated as a theorem:

* **Six footcandles is not 65 lux.** § 28-411 requires "not less than six
  footcandles (65 lux)". Six footcandles is 64.58 lux; a reading of 64.8 lux
  meets the first and fails the second (`footcandles_vs_lux`). Read as six
  footcandles, the parenthesis being a rounded conversion.
* **The visibility band.** § 28-406's clear view runs "from three feet above
  the ground to at least six feet" (`visibility_band`).

Not modelled: the training program's content (§ 28-403), the trespass
affidavit's form (§ 28-404), alarm permits under chapter 11.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28ConvenienceStores

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections § 28-402(f) says registration satisfies. -/
def cites : List (Code × String) := [(.LG, "250.003"), (.LG, "250.004")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-401", "28-402", "28-403", "28-404", "28-405", "28-406", "28-407", "28-408", "28-409",
   "28-410", "28-411"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Coverage: § 28-401 -/

/-- "Convenience store": primarily convenience goods (with or without
gasoline), "less than 10,000 square feet of retail floor space", and some
retail floor space open to the public. -/
def isConvenienceStore (primarilyConvenience : Bool) (publicSqFt : Nat) : Bool :=
  primarilyConvenience && 0 < publicSqFt && publicSqFt < 10_000

/-! ## 2. Requirements: §§ 28-402 to 28-411 -/

/-- A store's facts, in the units the sections use (inches, feet, days,
thousandths of a footcandle). -/
structure Store where
  registered : Bool
  /-- days since an ownership change, if one is unreported -/
  unreportedChangeDays : Option Nat
  decalAndStatementPosted : Bool
  /-- days since hire before training, for any untrained employee -/
  untrainedOnDuty : Bool
  trainingRecordYears : Nat
  trespassAffidavitPosted : Bool
  signLetterInches : Nat
  signsBilingualEverySide : Bool
  heightStrips : Bool
  /-- lowest and highest clear height through windows, inches -/
  clearFromIn : Nat
  clearToIn : Nat
  panicButton : Bool
  alarmSigns : Bool
  boltedDropSafe : Bool
  cashPolicy : Bool
  safeSigns : Bool
  colorCameras : Nat
  camerasAlwaysOn : Bool
  daysOfVideoKept : Nat
  cameraSigns : Bool
  /-- lowest exterior illumination at five feet, thousandths of a footcandle -/
  milliFootcandles : Nat
  lightsSunsetToSunrise : Bool

/-- Each failure, labelled by section. -/
def violations (s : Store) : List String :=
  (if s.registered && s.decalAndStatementPosted &&
      (match s.unreportedChangeDays with
       | some d => d ≤ 30
       | none => true) then [] else ["28-402"]) ++
  (if !s.untrainedOnDuty && 2 ≤ s.trainingRecordYears then [] else ["28-403"]) ++
  (if s.trespassAffidavitPosted then [] else ["28-404"]) ++
  (if 2 ≤ s.signLetterInches && s.signsBilingualEverySide && s.heightStrips then [] else ["28-405"]) ++
  (if s.clearFromIn ≤ 36 && 72 ≤ s.clearToIn then [] else ["28-406"]) ++
  (if s.panicButton && s.alarmSigns then [] else ["28-407"]) ++
  (if s.boltedDropSafe && s.cashPolicy && s.safeSigns then [] else ["28-408"]) ++
  (if 2 ≤ s.colorCameras && s.camerasAlwaysOn && 30 ≤ s.daysOfVideoKept && s.cameraSigns then []
   else ["28-409"]) ++
  (if 6_000 ≤ s.milliFootcandles && s.lightsSunsetToSunrise then [] else ["28-411"])

/-- § 28-410: "punishable as provided in section 1-6", a fine up to $500 per
violation (`Common.generalFineCap`), each day separate. In cents. -/
def maxFine (s : Store) (days : Nat) : Cents := perDay (generalFineCap * (violations s).length) days

/-- § 28-402(d): a new store registers "not later than the thirtieth day". -/
def newStoreTimely (days : Nat) : Bool := days ≤ 30

/-- § 28-403(a): current staff trained "not later than the ninetieth day"
after the ordinance took effect. -/
def existingStaffTimely (days : Nat) : Bool := days ≤ 90

/-- § 28-411: six footcandles, as lux: one footcandle is 10.7639 lux. Here in
ten-thousandths of a lux per footcandle. -/
def luxPerFootcandle10k : Nat := 107_639

/-- Lux, in hundredths, of a reading in thousandths of a footcandle. -/
def centiLux (milliFc : Nat) : Nat := milliFc * luxPerFootcandle10k / 100_000

/-- A compliant store. -/
def good : Store :=
  ⟨true, none, true, false, 2, true, 2, true, true, 36, 72, true, true, true, true, true, 2, true, 30,
   true, 6_000, true⟩

/-! ## 3. Statements and proofs -/

/-- Six footcandles is 64.58 lux, under the 65 the parenthesis states; 6.02
footcandles (64.80 lux) meets six footcandles and not 65 lux. -/
theorem footcandles_vs_lux :
    centiLux 6_000 = 6_458 ∧ centiLux 6_020 < 6_500 ∧ 6_000 ≤ 6_020 := by decide

/-- The visibility band: clear from 3 feet up to 6 feet. -/
theorem visibility_band :
    violations good = [] ∧ violations { good with clearFromIn := 37 } = ["28-406"] ∧
    violations { good with clearToIn := 71 } = ["28-406"] := by decide

/-- 9,999 square feet is a convenience store; 10,000 is not. -/
example : isConvenienceStore true 9_999 = true ∧ isConvenienceStore true 10_000 = false := by decide

/-- One camera and 29 days of video: one violation, $500 a day. -/
example : violations { good with colorCameras := 1, daysOfVideoKept := 29 } = ["28-409"] ∧
    maxFine { good with colorCameras := 1 } 3 = dollars 1_500 := by decide

end TxLaw.Rules.Houston.Ch28ConvenienceStores
