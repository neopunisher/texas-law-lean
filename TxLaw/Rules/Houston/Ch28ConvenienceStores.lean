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

§ 28-410 makes "Any failure to comply with any applicable provision" an
offense. **A choice:** each subsection, or sentence of § 28-411, is a
provision, so two failures in one section are two offenses
(`CaseLaw.oneProvision`). § 28-403(a) asks for training "at least annually".
**A choice:** no more than one calendar year after the last completion
(`CaseLaw.annualTraining`).

Not modelled: the training program's content (§ 28-403), the trespass
affidavit's form (§ 28-404), alarm permits under chapter 11, producing the
training statements on request (§ 28-403(b)), and a prior
owner's notice that he no longer holds an interest (§ 28-402(c)).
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
gasoline) and "less than 10,000 square feet of retail floor space"; not "any
business where there is no retail floor space accessible to the public".
`retailSqFt` is all of it, `publicSqFt` the part the public can reach. -/
def isConvenienceStore (primarilyConvenience : Bool) (retailSqFt publicSqFt : Nat) : Bool :=
  primarilyConvenience && retailSqFt < 10_000 && 0 < publicSqFt

/-! ## 2. Requirements: §§ 28-402 to 28-411 -/

/-- § 28-402(d): a new store registers "not later than the thirtieth day
following completion of construction or new opening ..., whichever occurs
first". -/
def newStoreTimely (days : Nat) : Bool := days ≤ 30

/-- § 28-403(a): training again "at least annually thereafter". **A choice:**
within one calendar year of the last completion. -/
def retrainingTimely (last now : Day) : Bool := now.n ≤ (plusYears last 1).n

/-- A store's facts, in the units the sections use (inches, feet, days,
thousandths of a footcandle). -/
structure Store where
  registered : Bool
  /-- for a new store, days since construction was completed or it opened,
  whichever came first; `none` for an established store -/
  daysSinceOpened : Option Nat
  /-- days since an ownership change, if one is unreported -/
  unreportedChangeDays : Option Nat
  decalAndStatementPosted : Bool
  /-- an employee, manager or supervisor on duty who never completed training -/
  untrainedOnDuty : Bool
  /-- of those trained, the one trained longest ago: that day and the day
  judged; `none` if there is no one -/
  oldestTraining : Option (Day × Day)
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
  /-- color digital high-resolution cameras -/
  colorCameras : Nat
  /-- one viewing the counter and register, another the main entrance and exit -/
  counterAndEntranceViews : Bool
  dateTimeOnRecording : Bool
  /-- a clear, identifiable full frame of the face at the entrance -/
  faceIdentifiableAtEntrance : Bool
  camerasAlwaysOn : Bool
  /-- police asked for images for an investigation and did not get them -/
  imagesWithheldFromPolice : Bool
  daysOfVideoKept : Nat
  cameraSigns : Bool
  /-- lowest exterior illumination at five feet, thousandths of a footcandle -/
  milliFootcandles : Nat
  /-- exterior lighting "directed to illuminate a neighboring residential property" -/
  lightsAimedAtResidence : Bool
  lightsSunsetToSunrise : Bool

/-- Each failure, labelled by subsection (§ 28-411 by sentence). -/
def violations (s : Store) : List String :=
  let newStore := match s.daysSinceOpened with
    | some d => newStoreTimely d
    | none => false
  let provisions : List (String × Bool) :=
    [("28-402(a)", s.registered || newStore),
     ("28-402(c)", match s.unreportedChangeDays with
       | some d => d ≤ 30
       | none => true),
     -- the duty to post arises "After a convenience store complies"
     ("28-402(e)", !s.registered || s.decalAndStatementPosted),
     ("28-403(a)", !s.untrainedOnDuty && (match s.oldestTraining with
       | some (last, now) => retrainingTimely last now
       | none => true)),
     ("28-403(b)", 2 ≤ s.trainingRecordYears),
     ("28-404", s.trespassAffidavitPosted),
     ("28-405(a)", 2 ≤ s.signLetterInches && s.signsBilingualEverySide),
     ("28-405(b)", s.heightStrips),
     ("28-406", s.clearFromIn ≤ 36 && 72 ≤ s.clearToIn),
     ("28-407(a)", s.panicButton),
     ("28-407(b)", s.alarmSigns),
     ("28-408(a)", s.boltedDropSafe),
     ("28-408(b)", s.cashPolicy),
     ("28-408(c)", s.safeSigns),
     ("28-409(a)", 2 ≤ s.colorCameras && s.counterAndEntranceViews && s.dateTimeOnRecording),
     ("28-409(b)", s.faceIdentifiableAtEntrance),
     ("28-409(c)", s.camerasAlwaysOn),
     ("28-409(d)", !s.imagesWithheldFromPolice),
     ("28-409(e)", 30 ≤ s.daysOfVideoKept),
     ("28-409(f)", s.cameraSigns),
     ("28-411 illumination", 6_000 ≤ s.milliFootcandles),
     ("28-411 residence", !s.lightsAimedAtResidence),
     ("28-411 nightly", s.lightsSunsetToSunrise)]
  (provisions.filter fun p => !p.2).map (·.1)

/-- § 28-410: "punishable as provided in section 1-6", a fine up to $500 per
violation (`Common.generalFineCap`), each day separate. In cents. -/
def maxFine (s : Store) (days : Nat) : Cents := perDay (generalFineCap * (violations s).length) days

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
  { registered := true, daysSinceOpened := none, unreportedChangeDays := none,
    decalAndStatementPosted := true, untrainedOnDuty := false, oldestTraining := none,
    trainingRecordYears := 2, trespassAffidavitPosted := true, signLetterInches := 2,
    signsBilingualEverySide := true, heightStrips := true, clearFromIn := 36, clearToIn := 72,
    panicButton := true, alarmSigns := true, boltedDropSafe := true, cashPolicy := true,
    safeSigns := true, colorCameras := 2, counterAndEntranceViews := true,
    dateTimeOnRecording := true, faceIdentifiableAtEntrance := true, camerasAlwaysOn := true,
    imagesWithheldFromPolice := false, daysOfVideoKept := 30, cameraSigns := true,
    milliFootcandles := 6_000, lightsAimedAtResidence := false, lightsSunsetToSunrise := true }

/-! ## 3. Statements and proofs -/

/-- Six footcandles is 64.58 lux, under the 65 the parenthesis states; 6.02
footcandles (64.80 lux) meets six footcandles and not 65 lux. -/
theorem footcandles_vs_lux :
    centiLux 6_000 = 6_458 ∧ centiLux 6_020 < 6_500 ∧ 6_000 ≤ 6_020 := by decide

/-- The visibility band: clear from 3 feet up to 6 feet. -/
theorem visibility_band :
    violations good = [] ∧ violations { good with clearFromIn := 37 } = ["28-406"] ∧
    violations { good with clearToIn := 71 } = ["28-406"] := by decide

/-- 9,999 square feet is a convenience store; 10,000 is not, even if the public
reaches only 8,000 of 12,000. -/
example : isConvenienceStore true 9_999 9_999 = true ∧ isConvenienceStore true 10_000 10_000 = false ∧
    isConvenienceStore true 12_000 8_000 = false := by decide

/-- One camera and 29 days of video: two violations, $1,000 a day. -/
example : violations { good with colorCameras := 1, daysOfVideoKept := 29 } =
      ["28-409(a)", "28-409(e)"] ∧
    maxFine { good with colorCameras := 1, daysOfVideoKept := 29 } 1 = dollars 1_000 ∧
    maxFine { good with colorCameras := 1 } 3 = dollars 1_500 := by decide

/-- Lights aimed next door, and cameras that miss the counter and entrance or
show no date and time. -/
example : violations { good with lightsAimedAtResidence := true } = ["28-411 residence"] ∧
    violations { good with counterAndEntranceViews := false, dateTimeOnRecording := false } =
      ["28-409(a)"] := by decide

/-- A store open 5 days need not be registered yet; at 31 days it must be. -/
example : violations { good with registered := false, daysSinceOpened := some 5 } = [] ∧
    violations { good with registered := false, daysSinceOpened := some 31 } = ["28-402(a)"] := by
  decide

/-- Training three years old is a violation; a year old to the day is not. -/
example :
    violations { good with oldestTraining := some (date 2024 1 5, date 2027 1 5) } = ["28-403(a)"] ∧
    violations { good with oldestTraining := some (date 2026 1 5, date 2027 1 5) } = [] := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def oneProvision : OpenQuestion where
  sections := [(.LG, "250.003")]
  question := "Houston Code § 28-410: are failures under two subsections (or sentences) of one \
    section of article XIII two offenses, or one?"
  assumed := "Two: each subsection, or sentence of § 28-411, is a 'provision' (`violations`)."

def annualTraining : OpenQuestion where
  sections := [(.LG, "250.003")]
  question := "Houston Code § 28-403(a): does training 'at least annually' mean within one \
    year of the last completion, or once in each January to December year?"
  assumed := "Within one calendar year of the last completion (`retrainingTimely`)."

theorem oneProvision_settled : Settled oneProvision := sorry
theorem annualTraining_settled : Settled annualTraining := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28ConvenienceStores
