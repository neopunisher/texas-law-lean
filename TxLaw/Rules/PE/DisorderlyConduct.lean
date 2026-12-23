import TxLaw.Rules.Core

/-!
# Penal Code § 42.01: disorderly conduct

From the official text, current through 2025 (last amended by Acts 2023, 88th
Leg., R.S., ch. 188).

**What turns on the words.** (d) makes only (a)(7) and (a)(8) Class B. (a)(7)
leaves out firing on a public road, which is only (a)(9), a Class C misdemeanor
(`firing_on_a_road_is_class_C`). A shot from another public place across a road
meets both.

**Modelled.** (a)(1)–(11), (a-1), (b), (d), (e), (e-1), (f), (g) and the noise
presumption in (c)(2); the repeat rule of § 12.43(c).

**Not modelled.** Whether words tend to incite, an odor is noxious, noise is
unreasonable, a display is calculated to alarm (findings); (c)(1) on where an
act is "deemed to occur", folded into the place fields; unlawful carrying
(§ 46.02) and deadly conduct (§ 22.05). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.DisorderlyConduct

/-- The paragraph of (a)(11). -/
inductive Peeping where
  /-- "enters on the property of another and looks into a dwelling". (A) -/
  | dwelling
  /-- "looks into a guest room not the person's own". (B) -/
  | hotelGuestRoom
  /-- "looks into an area such as a restroom ... designed to provide privacy", while
  on the premises of a public place. (C) -/
  | privacyAreaInPublicPlace
  deriving DecidableEq, Repr

/-- What the actor did, with the findings each subdivision asks for. -/
inductive Conduct where
  | language (incitesImmediateBreach : Bool)
  | gesture (incitesImmediateBreach : Bool)
  | chemicalOdor (noxiousAndUnreasonable : Bool)
  | abuseOrThreat (obviouslyOffensive : Bool)
  /-- `lawfulSpaceFlight`: from space flight activities "if lawfully conducted". (g) -/
  | noise (unreasonable : Bool) (lawfulSpaceFlight : Bool)
  | fight
  | dischargeFirearm (onOrAcrossPublicRoad : Bool)
  | displayDeadlyWeapon (calculatedToAlarm : Bool)
  | exposure (recklessAboutOthers : Bool)
  | peeping (where_ : Peeping) (lewdOrUnlawfulPurpose : Bool)
  deriving DecidableEq, Repr

structure Facts where
  /-- One incident can be several of these. -/
  conduct : List Conduct
  /-- "intentionally or knowingly". (a) -/
  mental : Culpability := .intentional
  /-- A public place (§ 1.07(a)(40)), which includes a public school campus and
  grounds (a-1). -/
  publicPlace : Bool := true
  /-- The public place is itself a public road. (a)(7) -/
  onPublicRoad : Bool := false
  /-- "a sport shooting range". (a)(5), (7) -/
  sportShootingRange : Bool := false
  /-- "in or near a private residence that he has no right to occupy". (a)(5) -/
  nearAnothersResidence : Bool := false
  /-- The actor's age, if a student. (f) -/
  studentAge : Option Nat := none
  atPublicSchoolCampus : Bool := false
  duringRegularSchoolHours : Bool := false
  /-- "significant provocation". (b) -/
  significantProvocation : Bool := false
  /-- "a reasonable fear of bodily injury ... by a dangerous wild animal". (e) -/
  fearOfWildAnimal : Bool := false
  /-- A Parks and Wildlife employee acting within authority. (e-1) -/
  parksAndWildlifeDuty : Bool := false
  /-- The day of the offense. -/
  on : Day := date 2026 1 1
  /-- The days of the earlier offenses under § 42.01 or § 49.02 of which the
  person "has been before convicted". § 12.43(c) -/
  priorOffenseDays : List Day := []
  deriving DecidableEq, Repr

/-- (c)(2): noise "is presumed to be unreasonable" if it "exceeds a decibel level
of 85 after" a magistrate or peace officer gives notice. The presumption is for
the factfinder (§ 2.05); it does not set `Conduct.noise`. -/
def noisePresumedUnreasonable (decibels : Nat) (noticed : Bool) : Bool :=
  noticed && decide (85 < decibels)

/-- The subdivisions of (a) one act falls under. -/
def subdivisionsOf (f : Facts) : Conduct → List Nat
  | .language inciting => if f.publicPlace && inciting then [1] else []
  | .gesture inciting => if f.publicPlace && inciting then [2] else []
  | .chemicalOdor noxious => if f.publicPlace && noxious then [3] else []
  | .abuseOrThreat offensive => if f.publicPlace && offensive then [4] else []
  | .noise unreasonable spaceFlight =>
    if unreasonable && !spaceFlight &&
      ((f.publicPlace && !f.sportShootingRange) || f.nearAnothersResidence) then [5] else []
  | .fight => if f.publicPlace then [6] else []
  | .dischargeFirearm acrossRoad =>
    (if f.publicPlace && !f.onPublicRoad && !f.sportShootingRange then [7] else []) ++
      (if f.onPublicRoad || acrossRoad then [9] else [])
  | .displayDeadlyWeapon calculated => if f.publicPlace && calculated then [8] else []
  | .exposure reckless => if f.publicPlace && reckless then [10] else []
  | .peeping where_ lewd =>
    if lewd && (where_ != .privacyAreaInPublicPlace || f.publicPlace) then [11] else []

/-- (f): a student "younger than 12 years of age" at a public school campus
"during regular school hours". -/
def youngStudentAtSchool (f : Facts) : Bool :=
  f.studentAge.any (· < 12) && f.atPublicSchoolCampus && f.duringRegularSchoolHours

/-- (f) and (e-1): where subdivision `n` "does not apply". -/
def excepted (f : Facts) (n : Nat) : Bool :=
  (youngStudentAtSchool f && [1, 2, 3, 5, 6].contains n) || (n == 9 && f.parksAndWildlifeDuty)

/-- (b) and (e). -/
def defended (f : Facts) (n : Nat) : Bool :=
  (n == 4 && f.significantProvocation) || ((n == 7 || n == 9) && f.fearOfWildAnimal)

/-- § 12.43(c): convicted "three times" before, "and each prior offense was
committed in the 24 months preceding" this one. -/
def repeatOffender (f : Facts) : Bool :=
  decide (3 ≤ (f.priorOffenseDays.filter fun d =>
    decide (d < f.on) && decide (f.on ≤ plusMonths d 24)).length)

/-- (d): Class C "unless committed under Subsection (a)(7) or (a)(8)". -/
def baseGrade (n : Nat) : Grade := if n == 7 || n == 8 then .classB else .classC

/-- The range of punishment: § 12.43(c) gives a repeat offender's Class C offense
a fine to $2,000 and confinement to 180 days, which is Class B's range. -/
def grade (f : Facts) (n : Nat) : Grade :=
  if baseGrade n == .classC && repeatOffender f then .classB else baseGrade n

/-- (a): every subdivision the facts make out that no exception or defense
answers, with its grade. -/
def offenses (f : Facts) : List (Nat × Grade) :=
  if f.mental.proves .knowing then
    ((f.conduct.flatMap (subdivisionsOf f)).filter fun n => !excepted f n && !defended f n).map
      fun n => (n, grade f n)
  else []

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "42.01"), (.PE, "1.07"), (.PE, "2.05"), (.PE, "46.02"), (.PE, "22.05"),
   (.PE, "12.22"), (.PE, "12.23"), (.PE, "12.43")]

#guard citesExist cites

/-- **Firing on a public road is only the Class C offense.** -/
theorem firing_on_a_road_is_class_C :
    offenses { conduct := [.dischargeFirearm false], onPublicRoad := true } = [(9, .classC)] ∧
    offenses { conduct := [.dischargeFirearm false] } = [(7, .classB)] := by decide

/-- Provocation answers (a)(4) and nothing else. -/
theorem provocation_only_for_a4 (f : Facts) (n : Nat) (h : n ≠ 4) (x : Bool) :
    defended { f with significantProvocation := x } n = defended f n := by
  have h4 : (n == 4) = false := by simp [h]
  simp [defended, h4]

example : offenses { conduct := [.language true] } = [(1, .classC)] := by decide
/-- A fourth fight within two years is punished in Class B's range. -/
example : offenses {
    conduct := [.fight], on := date 2026 6 1,
    priorOffenseDays := [date 2025 1 1, date 2025 6 1, date 2026 1 1] } = [(6, .classB)] := by
  decide
/-- Profanity that incites nothing is not an offense. -/
example : offenses { conduct := [.language false] } = [] := by decide
example : offenses {
    conduct := [.fight], studentAge := some 10, atPublicSchoolCampus := true,
    duringRegularSchoolHours := true } = [] := by decide
/-- A vulgar threat, answered as a threat by provocation but not as language. -/
example : offenses {
    conduct := [.language true, .abuseOrThreat true],
    significantProvocation := true } = [(1, .classC)] := by decide
/-- Loud noise outside another's home, off any public place. -/
example : offenses {
    conduct := [.noise true false], publicPlace := false,
    nearAnothersResidence := true } = [(5, .classC)] := by decide
example : offenses { conduct := [.displayDeadlyWeapon true] } = [(8, .classB)] := by decide
/-- Looking through a window needs no public place; looking into a restroom does. -/
example : offenses { conduct := [.peeping .dwelling true], publicPlace := false }
    = [(11, .classC)] := by decide
example : offenses { conduct := [.peeping .privacyAreaInPublicPlace true], publicPlace := false }
    = [] := by decide
/-- Firing from a park across a road. -/
example : offenses { conduct := [.dischargeFirearm true] } = [(7, .classB), (9, .classC)] := by
  decide
example : noisePresumedUnreasonable 86 true = true ∧ noisePresumedUnreasonable 85 true = false := by
  decide

end TxLaw.Rules.PE.DisorderlyConduct
