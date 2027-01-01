import TxLaw.Rules.Core

/-!
# Penal Code § 38.04: evading arrest or detention, and how it is graded

From the official text, current through 2025 (last amended by Acts 2023, 88th
Leg., 3rd C.S., ch. 2, eff. February 6, 2024).

**Two subsections (b).** The printed section carries two subsections both
labelled (b), each opening "An offense under this section is a Class A
misdemeanor, except that the offense is". This file calls them `V1` (printed
first) and `V2` (printed second). The page's markers give `V1` to 2011 ch. 839
(H.B. 3423), § 4, and ch. 391 (S.B. 496), § 1, and `V2` to ch. 920 (S.B. 1416),
§ 3, acts of one session; they do not give the dates of enactment.
Both are modelled, clause by clause (`bGrade`, `bDash1`). Read one at a time:

* a first flight in a vehicle is a state jail felony under V1 and a third
  degree felony under V2 (`first_vehicle_flight_two_grades`);
* a watercraft appears only in V1, a tire deflation device only in V2
  (`watercraft_only_in_v1`, `tire_device_only_in_v2`);
* neither version is always the harsher (`neither_version_dominates`);
* without a vehicle, watercraft or tire device, and with a peace officer as
  pursuer, they agree (`versions_agree_on_common_facts`). That both name a fact
  does not make them agree on it: both name a vehicle and prior convictions, yet
  differ on a first vehicle flight; both name serious injury and death, yet, on
  V2's literal "officer", differ where a federal special investigator's attempt
  to apprehend causes either one on a flight on foot, with no tire device and
  (b-1) not shown. (With a car, say, both can reach third degree by different
  clauses.)

**How the two are read together.** The Code Construction Act, made applicable by
Penal Code § 1.05(b), says same-session amendments "shall be harmonized, if
possible, so that effect may be given to each"; if irreconcilable, "the latest
in date of enactment prevails" (Gov't Code § 311.025(b)). Text reenacted only
because of Tex. Const. art. III, § 36 is not irreconcilable with another act's
additions or omissions in it (§ 311.025(c)). *Adetomiwa v. State*, 421 S.W.3d
922, 926-27 (Tex. App.—Fort Worth 2014, no pet.), applying these to § 38.04,
held that H.B. 3423 and S.B. 496 essentially reenacted the former punishment
scheme while adding "federal special investigator" and "watercraft", that S.B.
1416 changed the scheme, and that a flight using a vehicle is therefore a third
degree felony, with or without a prior conviction; S.B. 1416, enacted last,
would prevail even if the acts were irreconcilable. *Mims v. State*, 434 S.W.3d
265 (Tex. App.—Houston [1st Dist.] 2014, no pet.), also applies S.B. 1416.

`gradeCombined` follows that: a combined text with S.B. 1416's vehicle rule and
the additions of the other acts (`withBothAdditions .v2`). The opinion did not
decide the grade of a flight by watercraft; the state jail felony given for a
first one is this file's own harmonizing choice, as is keeping V1's "officer or
investigator" for injury and death (`CaseLaw.combinedTextBeyondVehicle`).
`grade` is different: it reads whichever printed (b) it is given, alone.

**Modelled.** (a) as a test of its elements (`grade` and `gradeCombined` return
`none` when it is not met; the other grading functions assume it is); the elements under the
1973 text, in force until September 1, 1987 (`aOn`); both versions of (b);
(b-1) under two readings; the combined text `gradeCombined` uses and the
higher-grade rule; the punishment ranges that follow from the grade (Core).

**Not modelled.** Whether a particular device is a "vehicle" (Transportation
Code § 541.201(23)), "watercraft" (§ 49.01(4)) or "tire deflation device"
(§ 46.01(17)) — those are taken as facts; what "previously convicted" counts;
the text of (a) between September 1, 1987 and today's, and the grades before
today's (b); (d) (prosecution under this and another law); enhancement under §§ 12.35(c),
12.42 and 12.425. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.EvadingArrest

/-! ## 1. Types -/

/-- Whom the actor flees from. (a): "a peace officer or federal special investigator". -/
inductive Pursuer where
  | peaceOfficer
  | federalSpecialInvestigator
  deriving DecidableEq, Repr

/-- The elements of the offense in (a). `knowsWhoPursuerIs` is about whichever
pursuer `Facts.pursuer` names; both kinds of pursuer satisfy (a). -/
structure Conduct where
  /-- "intentionally flees". (a) -/
  intentionallyFlees : Bool := true
  /-- "from a person he knows is a peace officer or federal special investigator". (a) -/
  knowsWhoPursuerIs : Bool := true
  /-- The pursuer is "attempting lawfully to arrest or detain him". (a) -/
  lawfulAttempt : Bool := true
  /-- The actor knows the pursuer is attempting to arrest or detain him: "from
  a person he knows is a peace officer ... attempting lawfully to arrest or
  detain him". (a) **A choice:** "he knows" is read to reach the attempt, not
  only the pursuer's office, and not the attempt's lawfulness. Rodriguez v.
  State (Tex. Crim. App. 1990) treats knowledge of the attempt as an element;
  Johnson v. State (Tex. Crim. App. 1982), over a concurrence and a dissent,
  had held that it is not. -/
  knowsAttemptingArrestOrDetention : Bool := true
  /-- What is attempted is an arrest, not only a detention. Today's (a) reaches
  both ("arrest or detain"), so `a` does not read this; the 1973 text says only
  "attempting to arrest him" (`aOn`). -/
  attemptIsArrest : Bool := true
  deriving DecidableEq, Repr

/-- The facts the two subsections (b) and (b-1) ask about. Grading by these
alone assumes the offense in (a) is made out; `grade` and `gradeCombined`
check it. -/
structure Facts where
  /-- Who is attempting the arrest or detention. (a); V1 (b)(2)(B), (b)(3) say
  "officer or investigator", V2 (b)(2)(B)–(C), (b)(3)(A) say "officer". -/
  pursuer : Pursuer := .peaceOfficer
  /-- "the actor has been previously convicted under this section".
  V1 (b)(1)(A)–(B), (b)(2)(A); V2 (b)(1). -/
  priorConviction : Bool := false
  /-- "the actor uses a vehicle ... while the actor is in flight".
  V1 (b)(1)(B), (b)(2)(A); V2 (b)(2)(A). -/
  usedVehicle : Bool := false
  /-- "the actor uses a ... watercraft while the actor is in flight". V1 only. -/
  usedWatercraft : Bool := false
  /-- "another suffers serious bodily injury as a direct result of an attempt by
  the officer [or investigator] ... to apprehend the actor while the actor is in
  flight". V1 (b)(2)(B); V2 (b)(2)(B). -/
  sbiFromApprehension : Bool := false
  /-- "another suffers death as a direct result of an attempt by the officer [or
  investigator] ... to apprehend the actor". V1 (b)(3); V2 (b)(3)(A). -/
  deathFromApprehension : Bool := false
  /-- "the actor uses a tire deflation device against the officer while the
  actor is in flight". V2 (b)(2)(C) only. -/
  tireDeviceAgainstPursuer : Bool := false
  /-- "another suffers serious bodily injury as a direct result of the actor's
  use of a tire deflation device". V2 (b)(3)(B) only. -/
  sbiFromTireDevice : Bool := false
  /-- Shown on the trial that the actor "committed the offense in the course of
  committing an offense under Section 20.05(a)(2)". (b-1) -/
  smugglingShown : Bool := false
  deriving DecidableEq, Repr

/-- The two printed subsections (b). -/
inductive Version where
  /-- The first (b): vehicle or watercraft; "officer or investigator". -/
  | v1
  /-- The second (b): vehicle only; tire deflation device; "officer". -/
  | v2
  deriving DecidableEq, Repr

/-- The higher of two grades. -/
def higher (a b : Grade) : Grade := if a.rank ≤ b.rank then b else a

/-- The grade a set of met exceptions gives, highest first; Class A when none is
met ("a Class A misdemeanor, except that"). See the choice recorded on `bGrade`. -/
def highest (e : Grade → Bool) : Grade :=
  if e .second then .second
  else if e .third then .third
  else if e .stateJail then .stateJail
  else .classA

/-! ## 2. The text, clause by clause -/

/-- (a): "intentionally flees from a person he knows is a peace officer or
federal special investigator attempting lawfully to arrest or detain him". -/
def a (c : Conduct) : Bool :=
  c.intentionallyFlees && c.knowsWhoPursuerIs && c.knowsAttemptingArrestOrDetention &&
    c.lawfulAttempt

/-! ### The 1973 text

Acts 1973, 63rd Leg., ch. 399, effective January 1, 1974, and not amended until
Acts 1987, 70th Leg., ch. 504, effective September 1, 1987. The words, as quoted
in the concurrence in Johnson v. State, 634 S.W.2d 695 (Tex. Crim. App. 1982):
"(a) A person commits an offense if he intentionally flees from a person he
knows is a peace officer attempting to arrest him. (b) It is an exception to the
application of this section that the attempted arrest is unlawful." -/

/-- Whether the offense is made out under the 1973 text, on an offense committed
on day `d`; `none` outside the days that text was in force. It reaches a peace
officer only, and an arrest only. The unlawfulness of the arrest is an exception
in (b) rather than an element of (a): who must plead and prove it differs, but
the conduct reached does not, and `lawfulAttempt` covers it. -/
def aOn (d : Day) (c : Conduct) (pursuer : Pursuer := .peaceOfficer) : Option Bool :=
  if date 1974 1 1 ≤ d ∧ d < date 1987 9 1 then
    some (c.intentionallyFlees && c.knowsWhoPursuerIs && pursuer == .peaceOfficer &&
      c.knowsAttemptingArrestOrDetention && c.attemptIsArrest && c.lawfulAttempt)
  else none

/-! ### The first subsection (b) -/

/-- V1 (b)(1)(A): state jail felony if "the actor has been previously convicted
under this section". -/
def v1_b1A (f : Facts) : Bool := f.priorConviction

/-- V1 (b)(1)(B): state jail felony if "the actor uses a vehicle or watercraft
while the actor is in flight and the actor has not been previously convicted". -/
def v1_b1B (f : Facts) : Bool := (f.usedVehicle || f.usedWatercraft) && !f.priorConviction

/-- V1 (b)(2)(A): third degree if "the actor uses a vehicle or watercraft ...
and the actor has been previously convicted under this section". -/
def v1_b2A (f : Facts) : Bool := (f.usedVehicle || f.usedWatercraft) && f.priorConviction

/-- V1 (b)(2)(B): third degree if "another suffers serious bodily injury" from
the attempt "by the officer or investigator" to apprehend. Either pursuer counts. -/
def v1_b2B (f : Facts) : Bool := f.sbiFromApprehension

/-- V1 (b)(3): second degree if "another suffers death" from the attempt "by
the officer or investigator" to apprehend. Either pursuer counts. -/
def v1_b3 (f : Facts) : Bool := f.deathFromApprehension

/-! ### The second subsection (b)

**A choice:** V2 speaks of "the officer from whom the actor is fleeing" where
V1 says "the officer or investigator", and (a) names "a peace officer or
federal special investigator" as two things. These definitions read V2's
"officer" literally, as the peace officer, so V2 (b)(2)(B), (b)(2)(C) and
(b)(3)(A) need `pursuer = .peaceOfficer`. A court could read "officer" more
broadly; `investigator_death_literal` shows what turns on it. -/

/-- Whether the pursuer is "the officer" of V2. -/
def officer (f : Facts) : Bool := f.pursuer == .peaceOfficer

/-- V2 (b)(1): state jail felony if "the actor has been previously convicted
under this section". -/
def v2_b1 (f : Facts) : Bool := f.priorConviction

/-- V2 (b)(2)(A): third degree if "the actor uses a vehicle while the actor is
in flight". No watercraft, and no condition on prior convictions. -/
def v2_b2A (f : Facts) : Bool := f.usedVehicle

/-- V2 (b)(2)(B): third degree if "another suffers serious bodily injury" from
an attempt "by the officer" to apprehend. -/
def v2_b2B (f : Facts) : Bool := f.sbiFromApprehension && officer f

/-- V2 (b)(2)(C): third degree if "the actor uses a tire deflation device
against the officer while the actor is in flight". -/
def v2_b2C (f : Facts) : Bool := f.tireDeviceAgainstPursuer && officer f

/-- V2 (b)(3)(A): second degree if "another suffers death" from an attempt "by
the officer" to apprehend. -/
def v2_b3A (f : Facts) : Bool := f.deathFromApprehension && officer f

/-- V2 (b)(3)(B): second degree if "another suffers serious bodily injury as a
direct result of the actor's use of a tire deflation device". No officer named. -/
def v2_b3B (f : Facts) : Bool := f.sbiFromTireDevice

/-! ### Each version as a whole -/

/-- Which exceptions of version `v` of (b) are met, by the grade they give.
Class A is the grade when none is: "a Class A misdemeanor, except that". -/
def exception (v : Version) (f : Facts) : Grade → Bool
  | .stateJail => match v with
    | .v1 => v1_b1A f || v1_b1B f
    | .v2 => v2_b1 f
  | .third => match v with
    | .v1 => v1_b2A f || v1_b2B f
    | .v2 => v2_b2A f || v2_b2B f || v2_b2C f
  | .second => match v with
    | .v1 => v1_b3 f
    | .v2 => v2_b3A f || v2_b3B f
  | _ => false

/-- The grade under version `v` of (b). **A choice:** when more than one
exception is met (`each_version_gives_two_grades`), the highest governs. The
text does not say so. Gov't Code § 311.021(2) presumes "the entire statute is
intended to be effective"; under a lowest-governs reading (b)(2)(B) and (b)(3)
would have no effect for an actor with a prior conviction. -/
def bGrade (v : Version) (f : Facts) : Grade := highest (exception v f)

/-- **A choice:** (b-1) is read as replacing (b), downward included;
`bDash1Floor` is the other reading; see `bDash1_can_lower` and
`CaseLaw.doesBDash1Lower`. (b-1): "Notwithstanding Subsection (b), an offense
under this section is a felony of the third degree if" the § 20.05(a)(2) course
of conduct is shown. The literal reading has support in Gov't Code § 311.026
(the specific provision prevails); Penal Code § 1.05(a) ("to promote justice")
and Gov't Code § 311.021(3) ("a just and reasonable result") could support the
floor reading. Every result below stated through `bDash1` carries this choice. -/
def bDash1 (v : Version) (f : Facts) : Grade :=
  if f.smugglingShown then .third else bGrade v f

/-- (b-1) read instead as a floor: third degree at least. Not what the words
say ("is a felony of the third degree"); computed to show what turns on it. -/
def bDash1Floor (v : Version) (f : Facts) : Grade :=
  if f.smugglingShown then higher .third (bGrade v f) else bGrade v f

/-- Take the higher grade either version gives. As a rule of law that is not
the reason for anything here, but it computes the same grades as the combined
text `gradeCombined` uses (`harmonized_sides_with_v2`,
`gradeCombined_eq_harmonized`). -/
def harmonized (f : Facts) : Grade := higher (bDash1 .v1 f) (bDash1 .v2 f)

/-- The exceptions of a § 311.025(c)-style combined text: V1's watercraft and
"officer or investigator", V2's tire deflation device, and the vehicle rule of
version `veh`. *Adetomiwa* takes V2's (S.B. 1416's) vehicle rule; `.v1` is kept
to show what that holding decides. -/
def bothExceptions (veh : Version) (f : Facts) : Grade → Bool
  | .stateJail => f.priorConviction ||
      (match veh with
       | .v1 => v1_b1B f
       | .v2 => f.usedWatercraft && !f.priorConviction)
  | .third => v1_b2B f || v2_b2C f ||
      (match veh with
       | .v1 => v1_b2A f
       | .v2 => v2_b2A f || (f.usedWatercraft && f.priorConviction))
  | .second => v1_b3 f || v2_b3B f
  | _ => false

/-- A § 311.025(c)-style combined text: give effect to the watercraft added in
V1 and the tire deflation device added in V2. With `veh := .v2`, the vehicle
rule of S.B. 1416 (*Adetomiwa*, 421 S.W.3d at 926-27), it is what
`gradeCombined` uses.
**A choice:** it also takes V1's broader "officer or investigator" for injury
and death, and it grades a first watercraft flight as a state jail felony and a
repeat one as third degree. The opinion names H.B. 3423's and S.B. 496's
additions but decided neither point (`CaseLaw.combinedTextBeyondVehicle`).
(b-1) is applied as in `bDash1`. -/
def withBothAdditions (veh : Version) (f : Facts) : Grade :=
  if f.smugglingShown then .third else highest (bothExceptions veh f)

/-- The offense and its grade under one printed (b) read alone: `none` when (a)
is not met. This shows what version `v` says, not how the two are read together;
for a first vehicle flight `.v1` gives a state jail felony, which *Adetomiwa*
rejects for the section as a whole. Use `gradeCombined` for that. -/
def grade (c : Conduct) (v : Version) (f : Facts) : Option Grade :=
  if a c then some (bDash1 v f) else none

/-- The offense and its grade on today's text, with the 2011 acts read together:
`none` when (a) is not met. The grade is that of the combined text with
S.B. 1416's vehicle rule (`withBothAdditions .v2`), as *Adetomiwa v. State*,
421 S.W.3d 922, 926-27, reads them. -/
def gradeCombined (c : Conduct) (f : Facts) : Option Grade :=
  if a c then some (withBothAdditions .v2 f) else none

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "38.04"), (.PE, "20.05"), (.PE, "46.01"), (.PE, "49.01"), (.TN, "541.201"),
   (.PE, "1.05"), (.GV, "311.021"), (.GV, "311.025"), (.GV, "311.026"),
   (.GV, "311.031"), (.CN, "3.36"),
   (.PE, "12.21"), (.PE, "12.33"), (.PE, "12.34"), (.PE, "12.35"),
   (.PE, "12.42"), (.PE, "12.425")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- The cited sections whose later amendments the dated rule `aOn` accounts for:
it reads the 1973 words of § 38.04(a) and its exception, and answers `none` once
the 1987 amendment takes effect. The other rules read only today's text. -/
def versioned : List (Code × String) := [(.PE, "38.04")]

/-- **Knowledge of the attempt is needed under either text.** An actor who knows
the pursuer is a peace officer, but not that the officer is trying to arrest or
detain him, commits no offense. -/
theorem knowledge_of_attempt_required (c : Conduct)
    (h : c.knowsAttemptingArrestOrDetention = false) :
    a c = false ∧ ∀ d p, aOn d c p ≠ some true := by
  refine ⟨by simp [a, h], fun d p => ?_⟩
  unfold aOn
  split <;> simp [h]

/-- On an attempted arrest by a peace officer, the 1973 text and today's (a)
give the same answer for every day the 1973 text was in force. -/
theorem aOn_agrees_with_a (d : Day) (c : Conduct)
    (hd : date 1974 1 1 ≤ d ∧ d < date 1987 9 1) (ha : c.attemptIsArrest = true) :
    aOn d c = some (a c) := by
  simp [aOn, a, hd, ha]

/-- **The two subsections (b) grade a first vehicle flight differently.** No
prior conviction, a car, nobody hurt: a state jail felony under V1 (b)(1)(B), a
third degree felony under V2 (b)(2)(A). The maximum confinement is two years
under one and ten years under the other. -/
theorem first_vehicle_flight_two_grades :
    bDash1 .v1 { usedVehicle := true } = .stateJail ∧
    bDash1 .v2 { usedVehicle := true } = .third ∧
    maxConfinement (bDash1 .v1 { usedVehicle := true }) = .years 2 ∧
    maxConfinement (bDash1 .v2 { usedVehicle := true }) = .years 10 := by decide

/-- A first flight by boat: a state jail felony under V1 (b)(1)(B); V2 never
mentions a watercraft, so under it the offense stays a Class A misdemeanor. -/
theorem watercraft_only_in_v1 :
    bDash1 .v1 { usedWatercraft := true } = .stateJail ∧
    bDash1 .v2 { usedWatercraft := true } = .classA := by decide

/-- Using a tire deflation device against the officer, on foot: a third degree
felony under V2 (b)(2)(C); V1 never mentions the device, so Class A. -/
theorem tire_device_only_in_v2 :
    bDash1 .v1 { tireDeviceAgainstPursuer := true } = .classA ∧
    bDash1 .v2 { tireDeviceAgainstPursuer := true } = .third := by decide

/-- **Neither version is always the harsher.** A first flight by car is graded
higher by V2; a repeat flight by boat is third degree under V1 (b)(2)(A) and
only a state jail felony under V2 (b)(1). So "pick the harsher version" and
"pick V1" or "pick V2" are three different rules. -/
theorem neither_version_dominates :
    (∃ f : Facts, (bDash1 .v1 f).rank < (bDash1 .v2 f).rank) ∧
    (∃ f : Facts, (bDash1 .v2 f).rank < (bDash1 .v1 f).rank) :=
  ⟨⟨{ usedVehicle := true }, by decide⟩,
   ⟨{ usedWatercraft := true, priorConviction := true }, by decide⟩⟩

/-- Taking the higher grade of the two versions is a third answer, not one of
them: it differs from V1 on one set of facts and from V2 on another. -/
theorem harmonized_is_not_either_version :
    (∃ f : Facts, harmonized f ≠ bDash1 .v1 f) ∧
    (∃ f : Facts, harmonized f ≠ bDash1 .v2 f) :=
  ⟨⟨{ usedVehicle := true }, by decide⟩,
   ⟨{ usedWatercraft := true }, by decide⟩⟩

/-- **Outside vehicle, watercraft and tire-device flights, and with a peace
officer as pursuer, the versions agree**, whatever the prior conviction,
injury, death or (b-1) facts. -/
theorem versions_agree_on_common_facts (f : Facts) (hp : f.pursuer = .peaceOfficer)
    (hv : f.usedVehicle = false) (hw : f.usedWatercraft = false)
    (ht : f.tireDeviceAgainstPursuer = false) (hs : f.sbiFromTireDevice = false) :
    bDash1 .v1 f = bDash1 .v2 f := by
  obtain ⟨pu, pr, ve, wa, sb, de, ti, st, sm⟩ := f
  simp only at hp hv hw ht hs
  subst hp hv hw ht hs
  cases pr <;> cases sb <;> cases de <;> cases sm <;> decide

/-- V1 (b)(1)(B) and (b)(2)(A) split every vehicle or watercraft flight by
prior conviction: exactly one of them is met, never both, never neither. -/
theorem v1_vehicle_split (f : Facts) (h : (f.usedVehicle || f.usedWatercraft) = true) :
    (v1_b1B f != v1_b2A f) = true := by
  simp only [v1_b1B, v1_b2A, h]
  cases f.priorConviction <;> rfl

/-- **Within one version, two grades for one set of facts.** A repeat offender
whose flight leads to serious bodily injury is a state jail felony under V1
(b)(1)(A) and third degree under V1 (b)(2)(B); the same under V2 (b)(1) and
(b)(2)(B). Neither version says which governs; `bGrade` takes the highest. -/
theorem each_version_gives_two_grades :
    ∃ f : Facts, exception .v1 f .stateJail = true ∧ exception .v1 f .third = true ∧
      exception .v2 f .stateJail = true ∧ exception .v2 f .third = true :=
  ⟨{ priorConviction := true, sbiFromApprehension := true }, by decide⟩

/-- **(b-1) read as written can lower the grade.** A flight in the course of
smuggling under § 20.05(a)(2) in which someone dies: (b)(3) of either version
makes it second degree, but (b-1) applies "notwithstanding Subsection (b)" and
says it "is a felony of the third degree". Read as a floor, it stays second
degree. The words give the first answer; the second avoids the anomaly. -/
theorem bDash1_can_lower (v : Version) :
    bGrade v { deathFromApprehension := true, smugglingShown := true } = .second ∧
    bDash1 v { deathFromApprehension := true, smugglingShown := true } = .third ∧
    bDash1Floor v { deathFromApprehension := true, smugglingShown := true } = .second := by
  cases v <;> decide

/-- What turns on V2's "officer": a death caused by a federal special
investigator's attempt to apprehend is second degree under V1 (b)(3), which
says "officer or investigator", and, on the literal reading chosen above, not
within V2 (b)(3)(A) at all. -/
theorem investigator_death_literal :
    bDash1 .v1 { pursuer := .federalSpecialInvestigator, deathFromApprehension := true }
      = .second ∧
    bDash1 .v2 { pursuer := .federalSpecialInvestigator, deathFromApprehension := true }
      = .classA := by decide

/-- Every grade either version gives is a Class A misdemeanor at least and a
second degree felony at most: confinement of at most 20 years (§ 12.33). -/
theorem grade_range (v : Version) (f : Facts) :
    Grade.classA ≤ bDash1 v f ∧ bDash1 v f ≤ Grade.second := by
  show Grade.classA.rank ≤ (bDash1 v f).rank ∧ (bDash1 v f).rank ≤ Grade.second.rank
  unfold bDash1 bGrade highest
  repeat' split
  all_goals simp [Grade.rank]

/-- A prior conviction under this section never lowers the grade, under
either version. (Under V1 it moves a vehicle flight from (b)(1)(B) to (b)(2)(A).) -/
theorem prior_never_lowers (v : Version) (f : Facts) :
    bDash1 v f ≤ bDash1 v { f with priorConviction := true } := by
  show (bDash1 v f).rank ≤ (bDash1 v { f with priorConviction := true }).rank
  obtain ⟨pu, pr, ve, wa, sb, de, ti, st, sm⟩ := f
  cases v <;> cases pu <;> cases pr <;> cases ve <;> cases wa <;> cases sb <;>
    cases de <;> cases ti <;> cases st <;> cases sm <;> decide

/-- Using a vehicle never lowers the grade, under either version. -/
theorem vehicle_never_lowers (v : Version) (f : Facts) :
    bDash1 v f ≤ bDash1 v { f with usedVehicle := true } := by
  show (bDash1 v f).rank ≤ (bDash1 v { f with usedVehicle := true }).rank
  obtain ⟨pu, pr, ve, wa, sb, de, ti, st, sm⟩ := f
  cases v <;> cases pu <;> cases pr <;> cases ve <;> cases wa <;> cases sb <;>
    cases de <;> cases ti <;> cases st <;> cases sm <;> decide

/-- **"Take the higher grade" sides with V2 on the conflict.** It is exactly the
§ 311.025(c)-style combined text with V2's vehicle rule: so it is not neutral
between the versions on a first vehicle flight. -/
theorem harmonized_sides_with_v2 (f : Facts) :
    harmonized f = withBothAdditions .v2 f := by
  obtain ⟨pu, pr, ve, wa, sb, de, ti, st, sm⟩ := f
  cases pu <;> cases pr <;> cases ve <;> cases wa <;> cases sb <;>
    cases de <;> cases ti <;> cases st <;> cases sm <;> decide

/-- On a vehicle flight without a watercraft, pursued by a peace officer, the
higher-grade rule is simply V2. -/
theorem harmonized_eq_v2_on_vehicle_flights (f : Facts) (hp : f.pursuer = .peaceOfficer)
    (hv : f.usedVehicle = true) (hw : f.usedWatercraft = false) :
    harmonized f = bDash1 .v2 f := by
  obtain ⟨pu, pr, ve, wa, sb, de, ti, st, sm⟩ := f
  simp only at hp hv hw
  subst hp hv hw
  cases pr <;> cases sb <;> cases de <;> cases ti <;> cases st <;> cases sm <;> decide

/-- **Giving effect to both additions does not by itself settle the vehicle
grade.** The combined text grades a boat flight as V1 does and a tire-device
flight as V2 does, whichever vehicle rule it takes; but a first vehicle flight
is a state jail felony on V1's vehicle rule and third degree on V2's. What picks
V2's is the holding that S.B. 1416 changed the scheme (`gradeCombined`). -/
theorem withBothAdditions_leaves_vehicle_open :
    (∀ veh, withBothAdditions veh { usedWatercraft := true } = .stateJail ∧
      withBothAdditions veh { usedWatercraft := true, priorConviction := true } = .third ∧
      withBothAdditions veh { tireDeviceAgainstPursuer := true } = .third ∧
      withBothAdditions veh { sbiFromTireDevice := true } = .second) ∧
    withBothAdditions .v1 { usedVehicle := true } = .stateJail ∧
    withBothAdditions .v2 { usedVehicle := true } = .third := by
  refine ⟨fun veh => ?_, by decide, by decide⟩
  cases veh <;> decide

/-- When (a) is met, `gradeCombined` is the higher of the two printed
versions. -/
theorem gradeCombined_eq_harmonized (c : Conduct) (f : Facts) (h : a c = true) :
    gradeCombined c f = some (harmonized f) := by
  simp [gradeCombined, h, harmonized_sides_with_v2]

/-- **A first flight using a vehicle is a third degree felony**, up to ten years
(*Adetomiwa*), although the first printed (b) read alone says state jail felony
(`first_vehicle_flight_two_grades`). -/
theorem first_vehicle_flight_third_degree :
    gradeCombined {} { usedVehicle := true } = some .third ∧
      maxConfinement .third = .years 10 := by decide

/-! ### Worked cases -/

-- (a): no offense, so no grade, if the attempt to arrest or detain is not lawful.
example : a {} = true ∧ grade { lawfulAttempt := false } .v2 { usedVehicle := true } = none ∧
    grade {} .v2 { usedVehicle := true } = some .third := by decide
-- A first flight by car: third degree with the acts read together; state jail felony
-- under the first printed (b) read alone. No offense without a lawful attempt.
example : gradeCombined {} { usedVehicle := true } = some .third ∧
    grade {} .v1 { usedVehicle := true } = some .stateJail ∧
    gradeCombined { lawfulAttempt := false } { usedVehicle := true } = none := by decide
-- The combined text: a first flight by boat, a spike strip used against the officer,
-- and a death from a federal special investigator's attempt to apprehend.
example : gradeCombined {} { usedWatercraft := true } = some .stateJail ∧
    gradeCombined {} { tireDeviceAgainstPursuer := true } = some .third ∧
    gradeCombined {} { pursuer := .federalSpecialInvestigator, deathFromApprehension := true }
      = some .second := by decide
-- The 1973 text: an arrest by a peace officer, not a detention, not a federal
-- investigator; nothing from September 1, 1987, when the first amendment took effect.
example : aOn (date 1986 1 28) {} = some true ∧
    aOn (date 1986 1 28) { attemptIsArrest := false } = some false ∧
    aOn (date 1986 1 28) {} .federalSpecialInvestigator = some false ∧
    a { attemptIsArrest := false } = true ∧
    aOn (date 1987 8 31) {} = some true ∧ aOn (date 1987 9 1) {} = none ∧
    aOn (date 1973 12 31) {} = none := by decide
-- On foot, first time, nobody hurt: Class A under both, at most one year (§ 12.21).
example : bDash1 .v1 {} = .classA ∧ bDash1 .v2 {} = .classA ∧
    maxConfinement (bDash1 .v1 {}) = .years 1 := by decide
-- On foot with a prior: state jail felony under both.
example : bDash1 .v1 { priorConviction := true } = .stateJail ∧
    bDash1 .v2 { priorConviction := true } = .stateJail := by decide
-- By car with a prior: third degree under both (V1 (b)(2)(A), V2 (b)(2)(A)).
example : bDash1 .v1 { usedVehicle := true, priorConviction := true } = .third ∧
    bDash1 .v2 { usedVehicle := true, priorConviction := true } = .third := by decide
-- Spike strip that seriously injures a bystander: second degree under V2 (b)(3)(B),
-- Class A under V1, which knows nothing of the device.
example : bDash1 .v2 { sbiFromTireDevice := true } = .second ∧
    bDash1 .v1 { sbiFromTireDevice := true } = .classA := by decide
-- Serious injury from a federal special investigator's attempt to apprehend:
-- third degree under V1 (b)(2)(B), not within V2 (b)(2)(B) as read here.
example : bDash1 .v1 { pursuer := .federalSpecialInvestigator, sbiFromApprehension := true } = .third ∧
    bDash1 .v2 { pursuer := .federalSpecialInvestigator, sbiFromApprehension := true } = .classA := by
  decide
-- (b-1) on a first flight on foot raises Class A to third degree under either reading.
example : bDash1 .v1 { smugglingShown := true } = .third ∧
    bDash1Floor .v2 { smugglingShown := true } = .third := by decide

/-! ### Questions the text leaves open

Written down, not decided. See `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- Two subsections (b) (`first_vehicle_flight_two_grades`,
`neither_version_dominates`, `withBothAdditions_leaves_vehicle_open`). The
vehicle grade is settled by *Adetomiwa* (`gradeCombined`); what else the
combined text holds is `combinedTextBeyondVehicle`. -/
def whichSubsectionBGoverns : OpenQuestion where
  sections := [(.PE, "38.04"), (.GV, "311.025"), (.CN, "3.36"), (.PE, "1.05")]
  question := "§ 38.04 prints two subsections (b) from 2011 acts of one session. They differ \
    on a first vehicle flight, on watercraft and on tire deflation devices. Under Gov't Code \
    § 311.025(c), text reenacted because of Tex. Const. art. III, § 36 'is not considered to \
    be irreconcilable with additions or omissions in the same text made by another \
    amendment', regardless of the dates of enactment. The watercraft and tire-device \
    differences look like such additions. Is either version's vehicle grade a change or a \
    mere reenactment of the pre-2011 text (not in this corpus)? Only if both are changes \
    does § 311.025(b)'s 'latest in date of enactment' decide."
  assumed := "A first evading using a vehicle is a third degree felony, the later additions read \
    together with S.B. 1416 (`gradeCombined`); first written as leaving the vehicle grade \
    open."

/-- Several exceptions in one version (`each_version_gives_two_grades`). -/
def whichExceptionGoverns : OpenQuestion where
  sections := [(.PE, "38.04"), (.GV, "311.021")]
  question := "When more than one exception in (b) is met, which grade governs?"
  assumed := "The highest (`bGrade`), so that the whole statute has effect (§ 311.021(2))."

/-- (b-1) against (b)(3) (`bDash1_can_lower`). -/
def doesBDash1Lower : OpenQuestion where
  sections := [(.PE, "38.04"), (.PE, "20.05")]
  question := "(b-1) applies 'Notwithstanding Subsection (b)', so on the words a death case \
    in the course of § 20.05(a)(2) smuggling is third degree, not second. Is (b-1) a \
    replacement or a floor?"
  assumed := "A replacement, as the words go (`bDash1`); `bDash1Floor` is the other reading."

/-- V2's "officer" (`investigator_death_literal`). -/
def doesOfficerIncludeInvestigator : OpenQuestion where
  sections := [(.PE, "38.04")]
  question := "In the second (b), does 'the officer from whom the actor is fleeing' include a \
    federal special investigator?"
  assumed := "No, read literally (`officer`). In `gradeCombined` this reaches only the tire \
    deflation device used against the officer, (b)(2)(C): injury and death from an attempt \
    to apprehend come there under the first (b)'s 'officer or investigator' \
    (`combinedTextBeyondVehicle`)."

/-- The choices in the combined text that *Adetomiwa* did not decide
(`withBothAdditions`). -/
def combinedTextBeyondVehicle : OpenQuestion where
  sections := [(.PE, "38.04"), (.GV, "311.025")]
  question := "With the 2011 acts read together, what grade is a flight by watercraft, and does \
    the first (b)'s 'officer or investigator' survive S.B. 1416 for serious bodily injury and \
    death? S.B. 1416 makes a vehicle flight third degree with or without a prior conviction but \
    does not mention watercraft, and the official text of its (b) says 'officer'. Adetomiwa \
    decided neither point, although its block quotation of § 38.04 prints 'officer or \
    investigator' in the injury clause it credits to H.B. 3423 and S.B. 1416. Ex parte Carner, \
    364 S.W.3d 896, 899-900 n.5 (Tex. Crim. App. 2012), says in a footnote, without discussing \
    the two versions, that a vehicle or watercraft flight is third degree with or without a \
    prior conviction, and says in footnote 3 that it expresses no opinion on how amendments after \
    2009 affected the statute."
  assumed := "Watercraft: a first flight is a state jail felony and a repeat one third degree, \
    absent a higher ground. Investigator: yes, the words survive, so a federal special \
    investigator's attempt to apprehend counts, third degree for serious bodily injury and \
    second for death, subject to (b-1) (`withBothAdditions .v2`)."

def whichSubsectionBGoverns_ruling : Ruling whichSubsectionBGoverns where
  citation := "Adetomiwa v. State, 421 S.W.3d 922, 926-27 (Tex. App.—Fort Worth 2014, no pet.)"
  opinion := 3094863
  court := .appeals
  words := "Because each amendment makes substantive changes that the other does not, the amendments \
    are reconcilable ... That is, harmonizing all three amendments to give effect to each, \
    Senate Bill 1416 amended the punishment scheme of section 38.04 to provide that evading \
    arrest is a third degree felony if the actor uses a vehicle in flight."
  holding := "The vehicle grade is not open. S.B. 496 and H.B. 3423 essentially reenacted the former \
    scheme while adding 'watercraft' and 'federal special investigator'; S.B. 1416 changed the \
    scheme, so a first flight using a vehicle is a third degree felony. The court added that \
    S.B. 1416, enacted last, would prevail even if the acts were irreconcilable. Mims v. \
    State, 434 S.W.3d 265 (Tex. App.—Houston [1st Dist.] 2014), and other courts agree. The \
    grade of a first flight by watercraft was not before the court."
  changed := true
  currency := "PE 38.04 was amended in 2013 (nonsubstantive) and 2023 (adding (b-1)), and both 2011 \
    versions of (b) are still printed. Ex parte Jones, 440 S.W.3d 628 (Tex. Crim. App. 2014), \
    rejected a single-subject challenge to S.B. 1416 and stated that if the amendment is valid \
    a first evading with a motor vehicle is a third degree felony."

theorem whichExceptionGoverns_settled : Settled whichExceptionGoverns := sorry
theorem doesBDash1Lower_settled : Settled doesBDash1Lower := sorry
theorem doesOfficerIncludeInvestigator_settled : Settled doesOfficerIncludeInvestigator := sorry
theorem combinedTextBeyondVehicle_settled : Settled combinedTextBeyondVehicle := sorry

end CaseLaw

end TxLaw.Rules.PE.EvadingArrest
