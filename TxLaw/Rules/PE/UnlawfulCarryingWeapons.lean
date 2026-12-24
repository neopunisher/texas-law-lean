import TxLaw.Rules.Core

/-!
# Penal Code §§ 46.02 and 46.04: unlawful carrying of weapons, unlawful possession of a firearm

From the official text, current through 2025 (§ 46.02 last amended by Acts
2021, 87th Leg., ch. 809; § 46.04 by the same act).

**Modelled.**
* § 46.02(a), (a-1), (a-4), (a-5), (a-6), (a-7): each offense as a test of its
  elements, the premises and vehicle exceptions, the age tests (under 21 for a
  handgun, under 18 for a location-restricted knife) and the five-year look-back
  of (a)(2)(B) on prior offenses under §§ 22.01(a)(1), 22.05, 22.07 and
  42.01(a)(7)–(8).
* § 46.02(b), (d), (e): grading, including (e)'s dependence on which subsection
  of § 46.04 bars the actor.
* § 46.04(a), (a-1), (b), (c), (e): who is barred from possessing a firearm,
  when and where, with the five-year windows measured from the later release.
* § 46.04(f), (g): what counts as a "felony": three tests and an override.

Dates are whole calendar dates written as `yyyymmdd` numbers (`20250610` is
June 10, 2025). Ordering such numbers is ordering the dates, and the fifth
anniversary of a date is the number plus `5_00_00` (`fifth`). That puts the
anniversary of a February 29 date between February 28 and March 1 of a
non-leap year; that is a choice, not something the text says (see `fifth`).

Two things the text gives two answers to are stated as theorems:
* (a-1)(1)'s holster clause can be parsed two ways (`holster_readings_differ`);
* § 46.02(e)(1) and (e)(2) both apply to an actor barred under § 46.04(a) and
  (b) at once (`e_gives_two_grades`).
The text is silent on when the window of § 46.04(a)(1) or (b) closes for a
person never confined and never supervised, does not fix the boundary day of
(a)(2)(B)'s "five-year period", and does not say when the fifth anniversary of a
February 29 falls. Each choice made is listed in `CaseLaw`.

Worth noting, not a defect: carrying a handgun away from home while barred
under § 46.04(a) is graded higher by § 46.02(e)(1) (second degree, five-year
minimum) than the possession itself by § 46.04(e) (third degree), and (a-8)
allows prosecution under both (`carrying_outranks_possession`).

**Dates.** § 46.02 is modelled as H.B. 1927 (87th Leg., 2021) left it. Its § 22
rewrote (a), (a-1) and (b) and added (a-5), (a-6), (a-7), (a-8) and (e); § 29
put it in force on September 1, 2021; and by § 28 an offense committed before
that day (any element of it) is governed by the former law. `offenses02` gives
`none` for such a date. The tests of the single subsections of § 46.02 (`a`
through `a7Sentence`) read the words above and do not look at its date.

Two parts of § 46.04 are dated. (a-1) was added by H.B. 1927 § 24, so `a1Gang`
is false before September 1, 2021 (§§ 28, 29). (f) and (g) were added by
H.B. 2730 (81st Leg., 2009) § 11.24, for offenses committed on or after
September 1, 2009 (§§ 11.30, 11.31); for an earlier possession `a1`, `a2` and so
`barredA` and `offenses04` take "felony" from § 1.07(a) instead
(`isFelonyBefore2009`, a choice). `isFelony` and `convictedFelon` take no date
and read (f)–(g).

**Not modelled.** § 46.02 before September 1, 2021. The other dates of § 46.04:
(a) is read as S.B. 1067 (73rd Leg.) rewrote it for every date, though before
September 1, 1994 former § 46.05 governed; (b) and (c) came after S.B. 1067, by
acts not read here, and are applied to every date. The culpable mental
states (taken as met by `handgun`, `restrictedKnife`); what is a "premises",
"watercraft", "intoxicated", "criminal street gang", "public place" or "plain
view" (taken as facts; see (a-2), (a-3), § 71.01); the licence itself (Gov't
Code ch. 411, subch. H); § 46.02(a-8) beyond the remark that it allows
prosecution under both laws; § 46.04(d) (Family Code ch. 71 meanings);
foreign-country convictions (§ 46.04(f) names only this state, another state and
the United States); defenses and exceptions in § 46.15; enhancement under
ch. 12. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.PE.UnlawfulCarryingWeapons

/-! ## 1. Types -/

/-- One kind of release that § 46.04(a)(1) or (b) measures a window from. -/
inductive Release where
  /-- There was no such confinement or supervision. -/
  | none
  /-- Still confined or under supervision at the time of possession. -/
  | pending
  /-- Released on this date (`yyyymmdd`). -/
  | on (date : Nat)
  deriving DecidableEq, Repr

/-- Where a five-year window ends. -/
inductive WindowEnd where
  /-- Some release has not happened yet: the window has not begun to run. -/
  | notYet
  /-- The window is measured from this release date. -/
  | since (date : Nat)
  /-- Neither release exists: the text gives no date to measure from. -/
  | noDate
  deriving DecidableEq, Repr

/-- The prior offense in § 46.04(a), with the tests of (f) and (g). -/
structure PriorOffense where
  /-- (f)(1): "designated by a law of this state as a felony", at the time committed. -/
  designatedWhenCommitted : Bool := false
  /-- (f)(2): "contains all the elements of an offense designated ... as a felony", at the time committed. -/
  elementsWhenCommitted : Bool := false
  /-- (f)(3): "punishable by confinement for one year or more in a penitentiary", at the time committed. -/
  penitentiaryYear : Bool := false
  /-- (g)(1), negated: designated a felony by Texas law at the time of possession. -/
  designatedAtPossession : Bool := false
  /-- (g)(2), negated: contains all the elements of a Texas felony at the time of possession. -/
  elementsAtPossession : Bool := false
  deriving DecidableEq, Repr

/-- An ordinary Texas felony: designated one when committed and still. -/
def PriorOffense.texas : PriorOffense :=
  { designatedWhenCommitted := true, elementsWhenCommitted := true, penitentiaryYear := true,
    designatedAtPossession := true, elementsAtPossession := true }

/-- Who the actor is: what § 46.02(a)(2) and § 46.04 ask about the person. -/
structure Person where
  /-- Age in whole years at the time of the offense, computed by § 1.06 (taken
  as given, so § 1.06's February 29 question is not modelled).
  § 46.02(a)(2)(A), (a-1)(1), (a-4)(2) -/
  age : Nat := 30
  /-- Dates on which offenses under § 22.01(a)(1), 22.05, 22.07 or 42.01(a)(7)–(8)
  were *committed*, for each of which the person has been convicted before the
  instant offense. § 46.02(a)(2)(B) -/
  listedPriors : List Nat := []
  /-- Licensed to carry a handgun under Gov't Code ch. 411, subch. H. § 46.02(a-1)(1) -/
  licensed : Bool := false
  /-- Some law other than § 46.04 prohibits the person from possessing a firearm. § 46.02(a-1)(2)(B) -/
  otherFirearmBar : Bool := false
  /-- An offense the person has been convicted of; whether it is a felony is
  decided by § 46.04(f)–(g). § 46.04(a) -/
  conviction : Option PriorOffense := none
  /-- "release from confinement following conviction of the felony". § 46.04(a)(1) -/
  felonyConfinement : Release := .none
  /-- "release from supervision under community supervision, parole, or mandatory supervision". § 46.04(a)(1) -/
  felonySupervision : Release := .none
  /-- Convicted of an offense under § 22.01, punishable as a Class A misdemeanor
  and involving a member of the person's family or household. § 46.04(b) -/
  familyAssault : Bool := false
  /-- "release from confinement following conviction of the misdemeanor". § 46.04(b)(1) -/
  assaultConfinement : Release := .none
  /-- "release from community supervision following conviction of the misdemeanor". § 46.04(b)(2) -/
  assaultSupervision : Release := .none
  /-- Subject to a protective or magistrate's order of a kind listed in § 46.04(c). -/
  underOrder : Bool := false
  /-- Has received notice of that order. § 46.04(c) -/
  orderNoticed : Bool := false
  /-- That order has expired. § 46.04(c) -/
  orderExpired : Bool := false
  /-- A peace officer actively engaged in employment as a sworn, full-time paid
  employee of a state agency or political subdivision. § 46.04(c) -/
  activePeaceOfficer : Bool := false
  /-- A member of a criminal street gang (§ 71.01). § 46.04(a-1) -/
  gangMember : Bool := false
  deriving DecidableEq, Repr

/-- What the actor was doing, and where. -/
structure Scene where
  /-- Date of the instant offense (`yyyymmdd`). -/
  date : Nat
  /-- Carries a handgun on or about the person (§ 46.01(5): a firearm "designed,
  made, or adapted to be fired with one hand"). § 46.02(a)(1), (a-1), (a-5), (a-6), (a-7)(1) -/
  handgun : Bool := false
  /-- Possesses some other firearm. § 46.04(a)–(c) -/
  otherFirearm : Bool := false
  /-- Carries a knife with "a blade over five and one-half inches" (§ 46.01(6)). § 46.02(a-4)(1) -/
  restrictedKnife : Bool := false
  /-- "on the person's own premises or premises under the person's control". § 46.02(a)(3)(A), (a-4)(3)(A), (a-7)(2)(A) -/
  ownPremises : Bool := false
  /-- At "the premises at which the person lives". § 46.04(a)(2) -/
  whereLives : Bool := false
  /-- Inside a motor vehicle or watercraft owned by or under the control of the person. § 46.02(a-1) -/
  insideOwnVehicle : Bool := false
  /-- Directly en route to such a vehicle or watercraft. § 46.02(a)(3)(B) -/
  enRouteOwnVehicle : Bool := false
  /-- In any motor vehicle or watercraft (`a1Gang` also counts `insideOwnVehicle`). § 46.04(a-1) -/
  inAnyVehicle : Bool := false
  /-- The handgun is in plain view. § 46.02(a-1)(1) -/
  plainView : Bool := false
  /-- The handgun is carried in a holster. § 46.02(a-1)(1), (a-5) -/
  holster : Bool := false
  /-- Engaged in criminal activity. § 46.02(a-1)(2)(A) -/
  criminalActivity : Bool := false
  /-- That activity is only a Class C misdemeanor regulating traffic or boating. § 46.02(a-1)(2)(A) -/
  onlyTrafficClassC : Bool := false
  /-- "under the direct supervision of a parent or legal guardian". § 46.02(a-4)(3)(C) -/
  parentSupervision : Bool := false
  /-- "intentionally displays the handgun in plain view of another person in a public place". § 46.02(a-5) -/
  displaysInPublic : Bool := false
  /-- Intoxicated. § 46.02(a-6)(1) -/
  intoxicated : Bool := false
  /-- On own or controlled property, or private property with the owner's
  consent. (`a_6` also counts `ownPremises`: one's own premises are one's own
  property.) § 46.02(a-6)(2)(A) -/
  propertyWithConsent : Bool := false
  /-- Inside of or directly en route to a vehicle or watercraft with the consent
  of its owner or operator. § 46.02(a-6)(2)(B)(ii) -/
  vehicleWithConsent : Bool := false
  deriving DecidableEq, Repr

/-- A punishment: a grade, and any minimum term the section itself sets. -/
structure Sentence where
  grade : Grade
  /-- A minimum term of imprisonment in years set by the section, if any. -/
  minYears : Option Nat := none
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The fifth anniversary of a `yyyymmdd` date.
**A choice:** for a February 29 date, `fifth` gives the non-existent February 29
five years on, so the anniversary falls after February 28 and before March 1:
on February 28 a person is still "before the fifth anniversary". The Penal Code
adopts Gov't Code § 311.014 (§ 1.05(b)), and § 311.014(c) ends a period counted
in months "on the last day of that month" when the day does not exist; read
across to five years (sixty months), that arguably makes February 28 the
anniversary, the opposite answer for that one day. § 1.06 (age "on the day of
the anniversary of his birthdate") has the same gap. See
`CaseLaw.leapDayAnniversary`, `leap_day_choice`. -/
def fifth (d : Nat) : Nat := d + 5_00_00

/-! ### § 46.04(f)–(g): what is a felony -/

/-- (f)(1)–(3): any one of the three tests, each "at the time it is committed". -/
def f (o : PriorOffense) : Bool :=
  o.designatedWhenCommitted || o.elementsWhenCommitted || o.penitentiaryYear

/-- (g): "not considered a felony ... if, at the time the person possesses a
firearm, the offense: (1) is not designated ... as a felony; and (2) does not
contain all the elements of any offense designated ... as a felony". -/
def g (o : PriorOffense) : Bool := !o.designatedAtPossession && !o.elementsAtPossession

/-- (f) "except as provided by Subsection (g)". -/
def isFelony (o : PriorOffense) : Bool := f o && !g o

/-- "A person who has been convicted of a felony", by (f)–(g), whatever the date.
`a1` and `a2` use `convictedFelonOn`, which differs before September 1, 2009.
§ 46.04(a) -/
def convictedFelon (p : Person) : Bool :=
  match p.conviction with
  | some o => isFelony o
  | none => false

/-- (f) and (g) reach "only ... an offense committed on or after the effective
date" (H.B. 2730 § 11.30), September 1, 2009 (§ 11.31). -/
def sinceFG : Nat := 20090901

/-- A felony for a possession before `sinceFG`: "an offense so designated by law
or punishable by death or confinement in a penitentiary" (§ 1.07(a)(23), as
S.B. 1067 numbered it). **A choice:** both are judged when the prior offense was
committed, so a later reduction does not lift the bar; (f)(2)'s matching of
elements is not read back; and `penitentiaryYear` stands for penitentiary
confinement. See `CaseLaw.felonyBefore2009`. -/
def isFelonyBefore2009 (o : PriorOffense) : Bool :=
  o.designatedWhenCommitted || o.penitentiaryYear

/-- "Convicted of a felony", for a possession on `date`. -/
def convictedFelonOn (date : Nat) (p : Person) : Bool :=
  match p.conviction with
  | some o => if date < sinceFG then isFelonyBefore2009 o else isFelony o
  | none => false

/-! ### § 46.04: the windows -/

/-- "whichever date is later" ((a)(1)); "the later of" ((b)). -/
def later : Release → Release → WindowEnd
  | .pending, _ => .notYet
  | _, .pending => .notYet
  | .on a, .on b => .since (max a b)
  | .on a, .none => .since a
  | .none, .on b => .since b
  | .none, .none => .noDate

/-- "before the fifth anniversary of" the later release, on date `t`.
**A choice:** with neither a confinement nor a supervision to be released from
(say, a fine only), the text names no date; this takes the window to be empty
(`noDate` gives `false`). See `CaseLaw.noReleaseWindow`. -/
def within (e : WindowEnd) (t : Nat) : Bool :=
  match e with
  | .notYet => true
  | .since d => t < fifth d
  | .noDate => false

/-- (a)(1): a felon possesses "after conviction and before the fifth anniversary"
of the later release. -/
def a1 (p : Person) (s : Scene) : Bool :=
  convictedFelonOn s.date p && within (later p.felonyConfinement p.felonySupervision) s.date

/-- (a)(2): "after the period described by Subdivision (1), at any location other
than the premises at which the person lives". -/
def a2 (p : Person) (s : Scene) : Bool :=
  convictedFelonOn s.date p && !within (later p.felonyConfinement p.felonySupervision) s.date
    && !s.whereLives

/-- Barred under § 46.04(a). -/
def barredA (p : Person) (s : Scene) : Bool := a1 p s || a2 p s

/-- Barred under § 46.04(b): a family-violence Class A assault, "before the fifth
anniversary of the later of" release from confinement or community supervision. -/
def barredB (p : Person) (s : Scene) : Bool :=
  p.familyAssault && within (later p.assaultConfinement p.assaultSupervision) s.date

/-- Barred under § 46.04(c): subject to an order, not an active peace officer,
"after receiving notice of the order and before expiration of the order". -/
def barredC (p : Person) : Bool :=
  p.underOrder && !p.activePeaceOfficer && p.orderNoticed && !p.orderExpired

/-- Possesses a firearm; a handgun is one (§ 46.01(5)). -/
def possesses (s : Scene) : Bool := s.handgun || s.otherFirearm

/-- The effective date of H.B. 1927 (87th Leg.), § 29: "This Act takes effect
September 1, 2021." -/
def since02 : Nat := 20210901

/-- § 46.04(a-1): a gang member carries a handgun in a motor vehicle or watercraft.
Added by H.B. 1927 § 24: false for an offense before `since02` (§ 28). -/
def a1Gang (p : Person) (s : Scene) : Bool :=
  decide (since02 ≤ s.date) && p.gangMember && s.handgun &&
    (s.inAnyVehicle || s.insideOwnVehicle)

/-- § 46.04(e): "(a) is a felony of the third degree. ... (a-1), (b), or (c) is a
Class A misdemeanor." Offenses committed, with their grades. (a-1) and the
meaning of "felony" follow the date of the possession (`a1Gang`,
`convictedFelonOn`); (a), (b) and (c) do not (see "Not modelled"). -/
def offenses04 (p : Person) (s : Scene) : List Grade :=
  (if possesses s && barredA p s then [.third] else []) ++
  (if a1Gang p s then [.classA] else []) ++
  (if possesses s && barredB p s then [.classA] else []) ++
  (if possesses s && barredC p then [.classA] else [])

/-! ### § 46.02: the offenses -/

/-- (a)(2)(A): "younger than 21 years of age". -/
def a2A (p : Person) : Bool := p.age < 21

/-- Prior offense committed on `prior` lies "in the five-year period preceding
the date the instant offense was committed" (`t`).
**A choice:** the period includes the date five years before `t` and excludes
`t` itself. Gov't Code § 311.014(a) (exclude the first day, include the last)
and (c) (a month-counted period ends on the same numerical day), made applicable
by § 1.05(b), support this by analogy, but they speak of days and months, not a
period of years preceding a date. See `CaseLaw.lookbackBoundary`. -/
def inLookback (t prior : Nat) : Bool := prior < t && t ≤ fifth prior

/-- (a)(2)(B): convicted of a listed offense committed in that period. -/
def a2B (p : Person) (s : Scene) : Bool := p.listedPriors.any (inLookback s.date)

/-- (a)(3), (a-7)(2): "on the person's own premises" or "inside of or directly en
route to" an owned or controlled vehicle or watercraft. -/
def premisesOrVehicle (s : Scene) : Bool :=
  s.ownPremises || s.insideOwnVehicle || s.enRouteOwnVehicle

/-- § 46.02(a). -/
def a (p : Person) (s : Scene) : Bool :=
  s.handgun && (a2A p || a2B p s) && !premisesOrVehicle s

/-- (a-1)(1): "the handgun is in plain view, unless the person is 21 years of
age or older or is licensed ..., and the handgun is carried in a holster".
**A choice:** the holster requirement qualifies both alternatives:
plain view is excused only by (21 or older, or licensed) *and* a holster.
See `a11Other`, `holster_readings_differ`, `CaseLaw.holsterReading`. -/
def a11 (p : Person) (s : Scene) : Bool :=
  s.plainView && !((21 ≤ p.age || p.licensed) && s.holster)

/-- The other parse of (a-1)(1): 21 or older, or (licensed and holstered). -/
def a11Other (p : Person) (s : Scene) : Bool :=
  s.plainView && !(21 ≤ p.age || (p.licensed && s.holster))

/-- (a-1)(2)(A): criminal activity "other than a Class C misdemeanor that is a
violation of a law or ordinance regulating traffic or boating". -/
def a12A (s : Scene) : Bool := s.criminalActivity && !s.onlyTrafficClassC

/-- (a-1)(2)(B): "prohibited by law from possessing a firearm". -/
def a12B (p : Person) (s : Scene) : Bool :=
  p.otherFirearmBar || barredA p s || barredB p s || barredC p

/-- § 46.02(a-1): carrying in one's own vehicle or watercraft while (1) or (2). -/
def a_1 (p : Person) (s : Scene) : Bool :=
  s.handgun && s.insideOwnVehicle && (a11 p s || a12A s || a12B p s)

/-- § 46.02(a-4): a location-restricted knife, "younger than 18", and not on
premises, in or en route to a vehicle, or under a parent's direct supervision. -/
def a_4 (p : Person) (s : Scene) : Bool :=
  s.restrictedKnife && p.age < 18 && !(premisesOrVehicle s || s.parentSupervision)

/-- § 46.02(a-5), with its exception: "partially or wholly visible but was
carried in a holster". -/
def a_5 (s : Scene) : Bool := s.handgun && s.displaysInPublic && !s.holster

/-- § 46.02(a-6): carries a handgun while intoxicated, outside the places in (2):
(A) "the person's own property or property under the person's control or ...
private property with the consent of the owner", (B) in or en route to an owned,
controlled or consented-to vehicle or watercraft. -/
def a_6 (s : Scene) : Bool :=
  s.handgun && s.intoxicated &&
    !(s.ownPremises || s.propertyWithConsent || s.insideOwnVehicle || s.enRouteOwnVehicle ||
      s.vehicleWithConsent)

/-- § 46.02(a-7): carries a handgun away from premises and vehicle while
"prohibited from possessing a firearm under Section 46.04(a), (b), or (c)". -/
def a_7 (p : Person) (s : Scene) : Bool :=
  s.handgun && !premisesOrVehicle s && (barredA p s || barredB p s || barredC p)

/-- § 46.02(e)(1): "a felony of the second degree with a minimum term of
imprisonment of five years, if ... prohibited ... under Section 46.04(a)". -/
def e1 (p : Person) (s : Scene) : Bool := a_7 p s && barredA p s

/-- § 46.02(e)(2): "a felony of the third degree, if ... prohibited ... under
Section 46.04(b) or (c)". -/
def e2 (p : Person) (s : Scene) : Bool := a_7 p s && (barredB p s || barredC p)

/-- Every sentence (e) gives for an (a-7) offense, (e)(1)'s first. -/
def a7Sentences (p : Person) (s : Scene) : List Sentence :=
  (if e1 p s then [{ grade := .second, minYears := some 5 }] else []) ++
  (if e2 p s then [{ grade := .third }] else [])

/-- The sentence for an (a-7) offense. **A choice:** when (e)(1) and (e)(2)
both apply, (e)(1) governs (the higher). See `e_gives_two_grades`,
`CaseLaw.a7TwoBars`. -/
def a7Sentence (p : Person) (s : Scene) : Sentence :=
  if barredA p s then { grade := .second, minYears := some 5 } else { grade := .third }

/-- The § 46.02 offenses, with their sentences. § 46.02(b), (d): (a-4) is Class
C; the rest but (a-7) are Class A. `none` for an offense before `since02`: "An
offense committed before the effective date of this Act is governed by the law in
effect on the date the offense was committed" (H.B. 1927 § 28), and that law is
not modelled. `some []` means no offense under § 46.02. -/
def offenses02 (p : Person) (s : Scene) : Option (List Sentence) :=
  if s.date < since02 then none else some (
    (if a p s then [{ grade := .classA }] else []) ++
    (if a_1 p s then [{ grade := .classA }] else []) ++
    (if a_4 p s then [{ grade := .classC }] else []) ++
    (if a_5 s then [{ grade := .classA }] else []) ++
    (if a_6 s then [{ grade := .classA }] else []) ++
    (if a_7 p s then [a7Sentence p s] else []))

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.PE, "46.02"), (.PE, "46.04"), (.PE, "46.01"), (.PE, "1.07"), (.PE, "22.01"), (.PE, "22.05"),
   (.PE, "22.07"), (.PE, "42.01"), (.PE, "2.02"), (.PE, "12.33"), (.PE, "12.34"),
   (.PE, "1.05"), (.PE, "1.06"), (.GV, "311.014")]

#guard citesExist cites

/-! ### The date of § 46.02 -/

/-- No answer on § 46.02 for an offense before September 1, 2021. -/
theorem no_answer_before_2021 (p : Person) (s : Scene) (h : s.date < since02) :
    offenses02 p s = none := by simp [offenses02, h]

/-- A felon carrying a handgun in 2019 gets no answer, not (e)(1)'s second degree
felony; the same facts on September 1, 2021 are that felony. -/
example :
    let p : Person := { conviction := some .texas, felonyConfinement := .on 20180101 }
    offenses02 p { date := 20190601, handgun := true } = none ∧
    offenses02 p { date := 20210831, handgun := true } = none ∧
    offenses02 p { date := 20210901, handgun := true } =
      some [{ grade := .second, minYears := some 5 }] := by decide

/-! ### The dates of § 46.04 -/

/-- From September 1, 2009, "felony" for a possession is what (f) and (g) say. -/
theorem convictedFelonOn_since_2009 (p : Person) (d : Nat) (h : sinceFG ≤ d) :
    convictedFelonOn d p = convictedFelon p := by
  have : ¬ d < sinceFG := Nat.not_lt.mpr h
  simp only [convictedFelonOn, convictedFelon, this, ite_false]

/-- A prior that was a felony when committed and is one no longer: a firearm away
from home is a third degree felony on August 31, 2009, and no offense the next
day, under (g). -/
example :
    let p : Person := { conviction := some { designatedWhenCommitted := true } }
    offenses04 p { date := 20090831, otherFirearm := true } = [.third] ∧
    offenses04 p { date := 20090901, otherFirearm := true } = [] := by decide

/-- No offense under (a-1) before September 1, 2021. -/
example :
    let p : Person := { gangMember := true }
    offenses04 p { date := 20210831, handgun := true, inAnyVehicle := true } = [] ∧
    offenses04 p { date := 20210901, handgun := true, inAnyVehicle := true } = [.classA] := by
  decide

/-! ### The windows of § 46.04 -/

/-- "Whichever date is later", computed two ways: a person is inside the window
measured from the later release exactly when inside a five-year window from
either release. -/
theorem later_two_ways (c d t : Nat) :
    within (later (.on c) (.on d)) t = true ↔ (t < fifth c ∨ t < fifth d) := by
  simp only [later, within, decide_eq_true_eq]
  unfold fifth
  omega

/-- A later release never shortens the window. -/
theorem later_release_extends (c c' t : Nat) (r : Release) (h : c ≤ c')
    (hw : within (later (.on c) r) t = true) : within (later (.on c') r) t = true := by
  cases r with
  | none =>
    simp only [later, within, decide_eq_true_eq] at *
    unfold fifth at *
    omega
  | pending => simp [later, within]
  | on d =>
    rw [later_two_ways] at *
    simp only [fifth] at *
    omega

/-- After conviction, a felon is barred from possessing a firearm anywhere other
than where the person lives, on every date: (a)(1) or (a)(2) always applies. -/
theorem felon_always_barred_away_from_home (p : Person) (s : Scene)
    (hf : convictedFelonOn s.date p = true) (hh : s.whereLives = false) : barredA p s = true := by
  simp only [barredA, a1, a2, hf, hh]
  cases within (later p.felonyConfinement p.felonySupervision) s.date <;> rfl

/-- After the five years, a felon is barred only away from home: once the
fifth anniversary of the later release (confinement or supervision, whichever
`later` picks) has passed, at the premises where the person lives (a) no longer
reaches. -/
theorem after_five_years_home_is_free (p : Person) (s : Scene) (d : Nat)
    (hl : later p.felonyConfinement p.felonySupervision = .since d)
    (ht : fifth d ≤ s.date) (hh : s.whereLives = true) : barredA p s = false := by
  simp only [barredA, a1, a2, hl, hh, within]
  have : ¬ s.date < fifth d := Nat.not_lt.mpr ht
  simp [this]

/-- The leap-day choice made concrete (`fifth`): released February 29, 2024, a
felon at home on February 28, 2029 is still within (a)(1) under this file; on
March 1, 2029 he is not. Reading § 311.014(c) across would free him a day
earlier. -/
theorem leap_day_choice :
    let p : Person := { conviction := some .texas, felonyConfinement := .on 20240229 }
    barredA p { date := 20290228, whereLives := true } = true ∧
    barredA p { date := 20290301, whereLives := true } = false := by decide

/-- Within the five years, home is no refuge: (a)(1) has no location limit. -/
theorem within_five_years_home_too (p : Person) (s : Scene) (d : Nat)
    (hf : convictedFelonOn s.date p = true)
    (hc : p.felonyConfinement = .on d) (hs : p.felonySupervision = .none)
    (ht : s.date < fifth d) : barredA p s = true := by
  simp [barredA, a1, hf, hc, hs, later, within, ht]

/-- (b) has no (a)(2): once its window closes, the family-violence bar ends
everywhere, while a felon stays barred away from home (`felon_always_barred_away_from_home`). -/
theorem b_ends_everywhere (p : Person) (s : Scene) (d : Nat)
    (hc : p.assaultConfinement = .on d) (hs : p.assaultSupervision = .none)
    (ht : fifth d ≤ s.date) : barredB p s = false := by
  simp only [barredB, hc, hs, later, within]
  have : ¬ s.date < fifth d := Nat.not_lt.mpr ht
  simp [this]

/-! ### § 46.04(f)–(g): felony -/

/-- What (f) and (g) together come to: an offense counts as a felony exactly when
one of (f)'s tests was met when it was committed **and** Texas law, when the
firearm is possessed, designates it a felony or has a felony with all its
elements. -/
theorem felony_iff (o : PriorOffense) :
    isFelony o = true ↔
      (o.designatedWhenCommitted || o.elementsWhenCommitted || o.penitentiaryYear) = true ∧
      (o.designatedAtPossession || o.elementsAtPossession) = true := by
  cases o with
  | mk d e y dp ep => cases d <;> cases e <;> cases y <;> cases dp <;> cases ep <;> decide

/-- (g) overrides (f)(3): an out-of-state offense punishable by a year or more in
a penitentiary is not a felony if it is neither designated a felony nor has all
the elements of one under Texas law when the firearm is possessed. -/
theorem penitentiary_alone_is_not_enough :
    isFelony { penitentiaryYear := true } = false := by decide

/-- (f) and (g) look at different times. An offense designated a felony when
committed, but reduced below a felony by the time of possession (and matching no
Texas felony), is not a felony. -/
theorem reduced_since_commission :
    isFelony { designatedWhenCommitted := true, elementsWhenCommitted := true } = false := by
  decide

/-- (f)(3) can decide the case. An offense that, when committed, was neither
designated a Texas felony nor had all the elements of one, but was punishable by
a year or more in a penitentiary, is a felony if Texas law designates it one by
the time of possession: (f)(3) supplies the "when committed" test and the later
designation keeps (g) away. -/
theorem penitentiary_with_later_designation :
    isFelony { penitentiaryYear := true, designatedAtPossession := true } = true ∧
    isFelony { designatedAtPossession := true } = false := by decide

/-- The other direction: an offense that was not a felony by any test of (f) when
committed is not one, even if Texas law designates it a felony at possession. -/
theorem raised_since_commission :
    isFelony { designatedAtPossession := true, elementsAtPossession := true } = false := by
  decide

/-! ### § 46.02(e): grading of (a-7) depends on § 46.04 -/

/-- A felon released from prison on January 1, 2023, carrying a handgun on a
sidewalk on June 1, 2025. -/
def felon : Person := { conviction := some .texas, felonyConfinement := .on 20230101 }
def sidewalk : Scene := { date := 20250601, handgun := true }

/-- A person convicted of family-violence assault, released from community
supervision on January 1, 2022; the assault was committed January 1, 2019. -/
def assaulter : Person :=
  { age := 25, familyAssault := true, assaultSupervision := .on 20220101,
    listedPriors := [20190101] }

/-- (a-7)'s grade turns on which subsection of § 46.04 bars the actor: the same
conduct is a second degree felony with a five-year minimum for the felon, a
third degree felony for the family-violence assaulter. -/
theorem a7_grade_depends_on_46_04 :
    offenses02 felon sidewalk = some [{ grade := .second, minYears := some 5 }] ∧
    offenses02 assaulter sidewalk = some [{ grade := .third }] := by decide

/-- **(e) gives two grades for one set of facts.** A felon also under § 46.04(b)
(family-violence assault, still on community supervision) carrying a handgun
on a sidewalk is barred under § 46.04(a) and (b) at once: (e)(1) makes the
offense a second degree felony and (e)(2) a third degree felony. Nothing in (e)
says which governs. -/
theorem e_gives_two_grades :
    ∃ p s, a7Sentences p s =
      [{ grade := .second, minYears := some 5 }, { grade := .third }] :=
  ⟨{ felon with familyAssault := true, assaultSupervision := .pending }, sidewalk, by decide⟩

/-- The same handgun on the same day, by the same felon, is graded higher under
§ 46.02(a-7) (second degree) than the possession itself under § 46.04(a) (third
degree); (a-8) lets the State prosecute under both. -/
theorem carrying_outranks_possession :
    offenses04 felon sidewalk = [.third] ∧
    (a7Sentence felon sidewalk).grade = .second := by decide

/-- Stepping out of the car. In the felon's own car, handgun concealed, the only
§ 46.02 offense is (a-1), a Class A misdemeanor (via (a-1)(2)(B)); on the
sidewalk it is (a-7), second degree. § 46.04(a) is third degree in both places. -/
theorem stepping_out_of_the_car :
    offenses02 felon { sidewalk with insideOwnVehicle := true, inAnyVehicle := true } =
      some [{ grade := .classA }] ∧
    offenses02 felon sidewalk = some [{ grade := .second, minYears := some 5 }] ∧
    offenses04 felon { sidewalk with insideOwnVehicle := true, inAnyVehicle := true } = [.third] := by
  decide

/-- The premises exceptions differ. A felon past the five years, at a shop he
owns but does not live in, commits § 46.04(a)(2) (only "the premises at which
the person lives" is excepted) but not § 46.02(a-7) (which excepts "the person's
own premises"). -/
theorem own_shop_is_not_home :
    let s : Scene := { date := 20290101, handgun := true, ownPremises := true }
    offenses04 felon s = [.third] ∧ a_7 felon s = false := by decide

/-! ### § 46.02(a): two clocks for the same assault -/

/-- The look-back of § 46.02(a)(2)(B) runs from when the prior offense was
*committed*; § 46.04(b) runs from *release*. The 2019 family-violence assault is
more than five years before June 1, 2025, so (a)(2)(B) does not reach a
25-year-old; but the supervision ended in 2022, so § 46.04(b) still bars him
and (a-7) applies. -/
theorem same_assault_two_clocks :
    a2B assaulter sidewalk = false ∧ a assaulter sidewalk = false ∧
    barredB assaulter sidewalk = true ∧ a_7 assaulter sidewalk = true := by decide

/-- The look-back is a closed window of five years: a listed offense committed on
June 1, 2020 counts for an offense on June 1, 2025; one committed a day earlier
does not. (The boundary is `inLookback`'s choice.) -/
example : inLookback 20250601 20200601 = true ∧ inLookback 20250601 20200531 = false := by
  decide

/-- Two age lines. A 19-year-old with a location-restricted knife on a sidewalk
commits no offense under (a-4) (under 18 only); with a handgun, (a) (under 21). -/
theorem two_age_lines :
    let p : Person := { age := 19 }
    offenses02 p { date := 20250601, restrictedKnife := true } = some [] ∧
    offenses02 p { date := 20250601, handgun := true } = some [{ grade := .classA }] := by decide

/-- (a-4) is a Class C misdemeanor; a parent's direct supervision takes it away. -/
example :
    let p : Person := { age := 16 }
    offenses02 p { date := 20250601, restrictedKnife := true } = some [{ grade := .classC }] ∧
    offenses02 p { date := 20250601, restrictedKnife := true, parentSupervision := true } =
      some [] := by
  decide

/-! ### § 46.02(a-1)(1): the holster clause -/

/-- **(a-1)(1) parses two ways.** "unless the person is 21 years of age or older or
is licensed ..., and the handgun is carried in a holster": if the holster clause
qualifies both alternatives, an unlicensed 25-year-old with an unholstered
handgun in plain view in his own car commits (a-1); if it qualifies only the
licence, he does not. -/
theorem holster_readings_differ :
    ∃ p s, a11 p s = true ∧ a11Other p s = false :=
  ⟨{ age := 25 },
   { date := 20250601, handgun := true, plainView := true, insideOwnVehicle := true },
   by decide⟩

/-- Everywhere else the two parses agree: they differ only for a person 21 or
older (licensed or not) with a handgun in plain view and no holster. -/
theorem holster_readings_differ_only_unholstered_adult (p : Person) (s : Scene)
    (h : a11 p s ≠ a11Other p s) : 21 ≤ p.age ∧ s.plainView = true ∧ s.holster = false := by
  simp only [a11, a11Other] at h
  cases hv : s.plainView <;> cases hh : s.holster <;> cases hl : p.licensed <;>
    simp_all <;> omega

/-! ### § 46.02(a-5), (a-6) -/

/-- (a-5)'s exception: a holstered handgun, even wholly visible, is not "displayed"
within the offense. -/
example : a_5 { date := 20250601, handgun := true, displaysInPublic := true, holster := true }
    = false := by decide

/-- (a-6)'s places are wider than (a)'s: private property with the owner's
consent excuses an intoxicated carrier, but not an under-21 one under (a). -/
example :
    let s : Scene := { date := 20250601, handgun := true, intoxicated := true,
                       propertyWithConsent := true }
    a_6 s = false ∧ a { age := 20 } s = true := by decide

/-! ### Questions for case law

Each answer above that needed a choice, written as a question the courts
settle. Proved by `sorry` on purpose: see `OpenQuestion` in `TxLaw.Rules.Core`. -/

namespace CaseLaw

/-- `within` (and so `a1`, `a2`, `barredB`) depends on this. -/
def noReleaseWindow : OpenQuestion where
  sections := [(.PE, "46.04")]
  question := "Under § 46.04(a)(1) and (b), when does the five-year window end for a person \
    who was never confined and never on community supervision, parole or mandatory \
    supervision (for example, a fine-only sentence), so that there is no release to measure from?"
  assumed := "There is no window: (a)(1) and (b) do not apply, and a felon is at once in the \
    period after (a)(1), barred only away from home under (a)(2) (`within` on `noDate`)."

/-- `inLookback` and so `a2B` depend on this. -/
def lookbackBoundary : OpenQuestion where
  sections := [(.PE, "46.02")]
  question := "Under § 46.02(a)(2)(B), does 'the five-year period preceding the date the \
    instant offense was committed' include the calendar date exactly five years before?"
  assumed := "Yes (`inLookback`: prior < t and t ≤ fifth anniversary of prior). Gov't Code \
    § 311.014(a) and (c), applied by § 1.05(b), point this way by analogy but address days and \
    months, not a period of years."

/-- `fifth`, and so `within`, `inLookback`, `a1`, `a2`, `barredB`, `a2B`, depend on this
(`leap_day_choice`). -/
def leapDayAnniversary : OpenQuestion where
  sections := [(.PE, "46.04"), (.PE, "46.02"), (.PE, "1.05"), (.GV, "311.014")]
  question := "When the release date in § 46.04(a)(1) or (b), or the prior offense date in \
    § 46.02(a)(2)(B), is February 29, is the fifth anniversary in a non-leap year February 28 \
    (as Gov't Code § 311.014(c), applied by § 1.05(b), would give for a month-counted period) \
    or does it fall after February 28?"
  assumed := "After February 28 and before March 1 (`fifth`: the date number plus 5_00_00), so \
    February 28 is still before the anniversary."

/-- `isFelonyBefore2009`, and so `a1`, `a2` and `offenses04` for a possession
before September 1, 2009, depend on this. -/
def felonyBefore2009 : OpenQuestion where
  sections := [(.PE, "46.04"), (.PE, "1.07")]
  question := "For a firearm possessed before September 1, 2009, before § 46.04(f) and (g), \
    which prior offenses made a person 'convicted of a felony': is it judged when the prior was \
    committed or when the firearm was possessed, and does an out-of-state offense count for \
    having the elements of a Texas felony?"
  assumed := "Judged when committed, by § 1.07(a)(23): designated a felony, or punishable in a \
    penitentiary; matching elements alone do not count (`isFelonyBefore2009`)."

/-- `a11`, and so `a_1`, depend on this (`holster_readings_differ`). -/
def holsterReading : OpenQuestion where
  sections := [(.PE, "46.02")]
  question := "In § 46.02(a-1)(1), does 'and the handgun is carried in a holster' qualify both \
    '21 years of age or older' and 'licensed', or only 'licensed'?"
  assumed := "Both (`a11`), not only the licence (`a11Other`)."

/-- `a7Sentence` depends on this (`e_gives_two_grades`). -/
def a7TwoBars : OpenQuestion where
  sections := [(.PE, "46.02"), (.PE, "46.04")]
  question := "When an actor under § 46.02(a-7) is prohibited under § 46.04(a) and also under \
    § 46.04(b) or (c), does (e)(1) (second degree, five-year minimum) or (e)(2) (third degree) govern?"
  assumed := "(e)(1), the higher (`a7Sentence`)."

theorem noReleaseWindow_settled : Settled noReleaseWindow := sorry
theorem lookbackBoundary_settled : Settled lookbackBoundary := sorry
theorem leapDayAnniversary_settled : Settled leapDayAnniversary := sorry
theorem holsterReading_settled : Settled holsterReading := sorry
theorem a7TwoBars_settled : Settled a7TwoBars := sorry
theorem felonyBefore2009_settled : Settled felonyBefore2009 := sorry

end CaseLaw

end TxLaw.Rules.PE.UnlawfulCarryingWeapons
