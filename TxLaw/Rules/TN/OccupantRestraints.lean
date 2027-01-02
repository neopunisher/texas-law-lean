import TxLaw.Rules.Core

/-!
# Transportation Code §§ 545.412–545.413: child safety seats and safety belts

Written from the official text as downloaded (current through the 89th
Legislature, 2025). Modelled: § 545.001(3); § 545.412(a), (b), (c), (e), (f)(2);
§ 545.413(a), (b), (b-1), (c), (d), (e); the general penalty of § 542.401; the
belt requirement of § 547.601 that § 545.413(c) borrows; § 12.41(3), Penal Code;
the weekend and holiday rule of Gov't Code § 311.014(b) for the ten days of
§ 545.413(e)(2) (`e2On`, `defended413On`).
That is: the age and height test of § 545.412(a) (younger than 8, unless taller
than 4 feet 9 inches); the belt offenses of § 545.413(a) (the rider, at 15 and
older) and (b), (b-1) (the person who lets a child under 17 ride unbelted); the
fine ranges; the defences and exemptions.

What the text leaves open is stated rather than settled quietly:
* whether "not required ... under Section 545.412(a)" counts the exemptions of
  § 545.412(e) (`for_hire_readings_differ`);
* § 545.413(c) deems "a seat" equipped when "the vehicle" must have belts under
  § 547.601, which asks only for front belts (`c_readings_differ`);
* (b-1) has no fine in (d), so § 542.401 supplies one, and one ride can be an
  offense under (b) and (b-1) with different fines (`b_and_b1_reach_one_ride`);
* (b) asks whether the operator was "requiring" the belt, not whether the child
  wore it (`requiring_not_belting`).

Vehicle kinds are one exclusive list, a modelling choice: the text's categories
can overlap (a small school bus may also be a "passenger car" under
§ 541.201(12)); a vehicle that is both is entered here as the passenger vehicle.

Not modelled: whether a seat system "meets the federal standards" or is used
"according to the instructions of the manufacturer" (a yes/no fact);
§ 545.4121 (dismissal on obtaining a seat system; read, not modelled);
§ 545.412(h), § 545.413(j) (fines to the comptroller); § 545.413(f); what a
"sport utility vehicle" is; court costs. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.OccupantRestraints

/-! ## 1. Types -/

/-- The kinds of vehicle the sections name. **A choice:** exclusive, so `.schoolBus`
and `.multifunctionBus` (§ 541.201(11-a)) mean ones that are not also a passenger
car, light truck, or passenger van of 15 or fewer. -/
inductive Kind where
  | passengerCar | lightTruck | suv | passengerVan | truck | truckTractor
  | schoolBus | multifunctionBus | bus | motorcycle | other
  deriving DecidableEq, Repr

/-- The vehicle. -/
structure Vehicle where
  /-- What it is. § 545.001(3), § 545.412(f)(2), § 545.413(a)(2), (b-1) -/
  kind : Kind := .passengerCar
  /-- Passengers it is "designed to transport ..., including the driver". Read
  only for a passenger van. § 545.412(f)(2), § 545.413(b-1) -/
  designedPassengers : Nat := 5
  /-- It actually has safety belts. § 545.413(b)(1) -/
  hasBelts : Bool := true
  /-- Safety belt anchorages "were part of the manufacturer's original
  equipment". § 547.601(1) -/
  originalAnchorages : Bool := true
  /-- An assembled vehicle that contains safety belt anchorages. § 547.601(2) -/
  assembledWithAnchorages : Bool := false
  /-- A school bus "equipped with a safety belt for the operator's seat". § 545.413(a)(2) -/
  operatorSeatBelt : Bool := true
  /-- "Transporting passengers for hire". § 545.412(e)(1) -/
  forHire : Bool := false
  /-- A third-party provider carrying clients under a contract for nonemergency
  Medicaid transportation. § 545.412(e)(1) -/
  medicaidContract : Bool := false
  /-- "All seating positions equipped with child passenger safety seat systems
  or safety belts are occupied." § 545.412(e)(2) -/
  allPositionsOccupied : Bool := false
  deriving DecidableEq, Repr

/-- The ride. -/
structure Ride where
  /-- The vehicle. -/
  vehicle : Vehicle := {}
  /-- The vehicle "is being operated". § 545.412(a), § 545.413(a)(1)(B), (b)(1) -/
  operated : Bool := true
  /-- Operated "in an emergency or for a law enforcement purpose". § 545.412(c) -/
  emergencyOrLawEnforcement : Bool := false
  deriving DecidableEq, Repr

/-- One person in the vehicle. -/
structure Rider where
  /-- Age in completed years, the usual reading of "years of age".
  § 545.412(a), § 545.413(a)(1)(A), (b)(2), (b-1) -/
  age : Nat
  /-- Height in hundredths of an inch; 4 feet 9 inches is `57_00`. § 545.412(a) -/
  height : Nat
  /-- Secured in a child passenger safety seat system according to the
  manufacturer's instructions. § 545.412(a) -/
  inChildSeat : Bool := false
  /-- "Secured by a safety belt", in the sense of § 545.412(f)(4). § 545.413(a)(1)(D), (b)(2) -/
  belted : Bool := false
  /-- Secured "individually by a safety belt". § 545.413(b-1) -/
  beltedIndividually : Bool := belted
  /-- The operator was "requiring the child to be secured by a safety belt";
  by default, whether the child was. § 545.413(b)(2) -/
  operatorRequired : Bool := belted
  /-- The seat the rider occupies actually has a safety belt. § 545.413(a)(1)(C), (b)(2) -/
  seatHasBelt : Bool := true
  /-- The rider is the operator. § 545.413(a)(2) -/
  isOperator : Bool := false
  deriving DecidableEq, Repr

/-- What § 545.413(e) asks about the defendant ("the person"). -/
structure BeltDefense where
  /-- Possesses a physician's written statement. (e)(1) -/
  holdsPhysicianStatement : Bool := false
  /-- Days after the date of the offense on which a physician's statement was
  presented to the court, if it was. (e)(2) -/
  presentedOnDay : Option Nat := none
  /-- Postal Service duty servicing boxes or with frequent entry and exit. (e)(3) -/
  postalDuty : Bool := false
  /-- Delivering newspapers from a vehicle. (e)(4) -/
  newspaperDelivery : Bool := false
  /-- Utility meter reading or similar duty. (e)(5) -/
  utilityDuty : Bool := false
  /-- Operating a commercial vehicle registered as a farm vehicle under § 502.433. (e)(6) -/
  farmVehicle : Bool := false
  /-- Gross weight, in pounds. (e)(6) -/
  grossWeight : Nat := 0
  /-- Registered weight, in pounds. (e)(6) -/
  registeredWeight : Nat := 0
  /-- Gross weight rating, in pounds. (e)(6) -/
  weightRating : Nat := 0
  /-- Operator of or passenger in a solid waste vehicle, with frequent entry and exit. (e)(7) -/
  solidWaste : Bool := false
  deriving DecidableEq, Repr

/-- A fine range in cents, both ends included. -/
structure FineRange where
  lo : Cents
  hi : Cents
  deriving DecidableEq, Repr

/-- The fine `x` is within the range. -/
def FineRange.allows (f : FineRange) (x : Cents) : Bool := f.lo ≤ x && x ≤ f.hi

/-- The four offenses. -/
inductive Offense where
  | seat412 | belt413a | belt413b | belt413b1
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 545.412(f)(2): "a passenger car, light truck, sport utility vehicle,
passenger van designed to transport 15 or fewer passengers, including the
driver, truck, or truck tractor". Adopted by § 545.413(h). -/
def f2 (v : Vehicle) : Bool :=
  match v.kind with
  | .passengerCar | .lightTruck | .suv | .truck | .truckTractor => true
  | .passengerVan => v.designedPassengers ≤ 15
  | _ => false

/-- 4 feet 9 inches, in hundredths of an inch. -/
abbrev fourNine : Nat := 57_00

/-- § 545.412(a), the child: "younger than eight years of age, unless the child
is taller than four feet, nine inches". -/
def a412child (r : Rider) : Bool := r.age < 8 && !(fourNine < r.height)

/-- § 545.412(a): the operator of a passenger vehicle "transports a child" of
that description "and does not keep the child secured ... in a child passenger
safety seat system". -/
def a412 (t : Ride) (r : Rider) : Bool :=
  f2 t.vehicle && t.operated && a412child r && !r.inChildSeat

/-- § 545.412(e)(1): "operating a vehicle transporting passengers for hire,
excluding third-party transport service providers" under a nonemergency Medicaid
contract. -/
def e412_1 (v : Vehicle) : Bool := v.forHire && !v.medicaidContract

/-- § 545.412(e)(2): all seating positions with seat systems or belts are occupied. -/
def e412_2 (v : Vehicle) : Bool := v.allPositionsOccupied

/-- § 545.412(a) as limited by (e): "This section does not apply to a person" in (e)(1)–(2). -/
def offense412 (t : Ride) (r : Rider) : Bool :=
  a412 t r && !e412_1 t.vehicle && !e412_2 t.vehicle

/-- § 545.412(c): "operating the vehicle in an emergency or for a law
enforcement purpose" is a defense. -/
def c412 (t : Ride) : Bool := t.emergencyOrLawEnforcement

/-- § 547.601: a motor vehicle "shall be equipped with" front safety belts if
anchorages were original equipment, or if it is an assembled vehicle with
anchorages. -/
def required547601 (v : Vehicle) : Bool := v.originalAnchorages || v.assembledWithAnchorages

/-- § 545.413(c), for the vehicle: "considered to be equipped with a safety belt
if the vehicle is required under Section 547.601" to have them. "If", not "only
if": a vehicle that has belts has them. -/
def cVehicle (v : Vehicle) : Bool := v.hasBelts || required547601 v

/-- § 545.413(c), for "a seat in a passenger vehicle". **A choice:** read as
written, the test is whether *the vehicle* must have belts, so every seat of a
vehicle that § 547.601 reaches is deemed equipped, though § 547.601 asks only
for front belts. See `cSeatOwn` and `c_readings_differ`. -/
def cSeat (v : Vehicle) (r : Rider) : Bool := r.seatHasBelt || required547601 v

/-- The other reading of (c): a seat is equipped only if it has a belt. -/
def cSeatOwn (_v : Vehicle) (r : Rider) : Bool := r.seatHasBelt

/-- § 545.413(a)(1)(A): "is at least 15 years of age". -/
def a1A (r : Rider) : Bool := 15 ≤ r.age

/-- § 545.413(a)(1)(B): "riding in a passenger vehicle while the vehicle is
being operated". **A choice:** the operator counts as riding. -/
def a1B (t : Ride) : Bool := f2 t.vehicle && t.operated

/-- § 545.413(a)(1)(C): "occupying a seat that is equipped with a safety belt". -/
def a1C (t : Ride) (r : Rider) : Bool := cSeat t.vehicle r

/-- § 545.413(a)(1)(D): "is not secured by a safety belt". -/
def a1D (r : Rider) : Bool := !r.belted

/-- § 545.413(a)(1): all of (A)–(D). The offender is the rider. -/
def a1 (t : Ride) (r : Rider) : Bool := a1A r && a1B t && a1C t r && a1D r

/-- § 545.001(3): in chapter 545 "'School bus' includes a multifunction school
activity bus". -/
def schoolBus545 (v : Vehicle) : Bool :=
  v.kind == .schoolBus || v.kind == .multifunctionBus

/-- § 545.413(a)(2): "as the operator of a school bus equipped with a safety belt
for the operator's seat, the person is not secured by the safety belt". Unlike
(a)(1)(B), no "being operated": an "operator" (§ 541.001(1-a)) is one who "drives
or has physical control". -/
def a2 (t : Ride) (r : Rider) : Bool :=
  schoolBus545 t.vehicle && t.vehicle.operatorSeatBelt && r.isOperator && !r.belted

/-- "Not required to be secured in a child passenger safety seat system under
Section 545.412(a)". **A choice:** this asks only (a)'s description of the
child, since the text names subsection (a), not the section with its
exemptions in (e). See `requiredInFact` and `for_hire_readings_differ`. -/
def notRequired (_t : Ride) (r : Rider) : Bool := !a412child r

/-- The other reading: a child is "required" only when § 545.412 actually
applies, after the exemptions of (e). -/
def requiredInFact (t : Ride) (r : Rider) : Bool :=
  a412child r && !e412_1 t.vehicle && !e412_2 t.vehicle

/-- § 545.413(b)(1): "operates a passenger vehicle that is equipped with safety belts". -/
def b1_ (t : Ride) : Bool := f2 t.vehicle && t.operated && cVehicle t.vehicle

/-- § 545.413(b)(2), with the reading of "not required" (`notReq`) and of a seat
"equipped with a safety belt" (`seatOk`) left as parameters: "allows a child who
is younger than 17 years of age and who is not required to be secured in a child
passenger safety seat system under Section 545.412(a) to ride ... without
requiring the child to be secured by a safety belt, provided the child is
occupying a seat that is equipped with a safety belt". **A choice:** the child
is someone other than the operator. **A choice:** "without requiring" is tested
on what the operator did (`operatorRequired`), not on whether the child was in
fact belted; see `requiring_not_belting`. -/
def b2With (notReq seatOk : Bool) (r : Rider) : Bool :=
  r.age < 17 && notReq && !r.operatorRequired && seatOk && !r.isOperator

/-- § 545.413(b): (1) and (2). The offender is the operator. -/
def b (t : Ride) (r : Rider) : Bool :=
  b1_ t && b2With (notRequired t r) (cSeat t.vehicle r) r

/-- § 545.413(b) under the other reading of "not required". -/
def bInFact (t : Ride) (r : Rider) : Bool :=
  b1_ t && b2With (!requiredInFact t r) (cSeat t.vehicle r) r

/-- § 545.413(b) under the seat-by-seat reading of (c). -/
def bOwn (t : Ride) (r : Rider) : Bool :=
  b1_ t && b2With (notRequired t r) (cSeatOwn t.vehicle r) r

/-- § 545.413(b-1): "allows a child who is younger than 17 years of age and who
is not required to be secured [under] Section 545.412(a) to ride in a passenger
van designed to transport 15 or fewer passengers, including the driver, without
securing the child individually by a safety belt, if the child is occupying a
seat that is equipped with a safety belt". The offender is whoever allows it;
no operating is required. **A choice:** the child is someone other than the
operator, as in (b). -/
def b_1 (t : Ride) (r : Rider) : Bool :=
  t.vehicle.kind == .passengerVan && t.vehicle.designedPassengers ≤ 15
    && r.age < 17 && notRequired t r && !r.beltedIndividually && cSeat t.vehicle r
    && !r.isOperator

/-- § 545.412(b): "a fine of not less than $25 and not more than $250". -/
abbrev b412 : FineRange := ⟨25_00, 250_00⟩

/-- § 545.413(d), first sentence: "not less than $25 or more than $50".
**A choice:** "or" is read as a range, as § 542.401 uses the same words. -/
abbrev d413a : FineRange := ⟨25_00, 50_00⟩

/-- § 545.413(d), second sentence: "not less than $100 or more than $200". -/
abbrev d413b : FineRange := ⟨100_00, 200_00⟩

/-- § 542.401: a misdemeanor under the subtitle "for which another penalty is
not provided" is fined "not less than $1 or more than $200". (d) names only (a)
and (b), so this is the fine for (b-1). -/
abbrev g542_401 : FineRange := ⟨1_00, 200_00⟩

/-- The fine for each offense. -/
def fine : Offense → FineRange
  | .seat412 => b412
  | .belt413a => d413a
  | .belt413b => d413b
  | .belt413b1 => g542_401

/-- § 12.41(3), Penal Code: an offense outside the code "punishable by fine
only" is a Class C misdemeanor, for purposes of that subchapter. -/
def classified (_o : Offense) : Grade := .classC

/-- § 545.413(e)(1): "possesses a written statement from a licensed physician". -/
def e1 (d : BeltDefense) : Bool := d.holdsPhysicianStatement

/-- § 545.413(e)(2): presents the statement "not later than the 10th day after
the date of the offense". This counts to the day the statute names; when that
day is a weekend or legal holiday the period runs on, which needs the date of the
offense: use `e2On`. -/
def e2 (d : BeltDefense) : Bool :=
  match d.presentedOnDay with
  | some n => n ≤ 10
  | none => false

/-- § 545.413(e)(3)–(5) and (7): the occupational defenses. -/
def e3 (d : BeltDefense) : Bool := d.postalDuty
def e4 (d : BeltDefense) : Bool := d.newspaperDelivery
def e5 (d : BeltDefense) : Bool := d.utilityDuty
def e7 (d : BeltDefense) : Bool := d.solidWaste

/-- § 545.413(e)(6): a registered farm vehicle "that does not have a gross weight,
registered weight, or gross weight rating of 48,000 pounds or more". All three
must be under 48,000. -/
def e6 (d : BeltDefense) : Bool :=
  d.farmVehicle && d.grossWeight < 48_000 && d.registeredWeight < 48_000
    && d.weightRating < 48_000

/-- Some defense of § 545.413(e). "The person" is the defendant, so in a
prosecution under (b) the facts are the operator's: read as written, the
operator's own physician statement or occupation is a defense to not belting a
child. -/
def defended413 (d : BeltDefense) : Bool := e1 d || e2 d || e3 d || e4 d || e5 d || e6 d || e7 d

/-- (e)(2) with Gov't Code § 311.014(b), which applies to this code
(Transportation Code § 1.002): "If the last day of any period is a Saturday,
Sunday, or legal holiday, the period is extended to include the next day that is
not a Saturday, Sunday, or legal holiday." `offense` is the date of the offense.
**A choice:** the ten days of (e)(2) are such a period; see
`CaseLaw.statementDueOnAWeekend`. -/
def e2On (holiday : Holidays) (offense : Day) (d : BeltDefense) : Bool :=
  match d.presentedOnDay with
  | some n => offense.plus n ≤ (offense.plus 10).rollPast fun x => isWeekend x || holiday x
  | none => false

/-- `defended413`, with (e)(2) counted by `e2On`. -/
def defended413On (holiday : Holidays) (offense : Day) (d : BeltDefense) : Bool :=
  e1 d || e2On holiday offense d || e3 d || e4 d || e5 d || e6 d || e7 d

/-- A plain ride: a passenger vehicle with belts, operated, neither exemption of
§ 545.412(e) present; a passenger in a belted seat, in no seat system, unbelted,
and not required by the operator to be belted. -/
def plain (t : Ride) (r : Rider) : Bool :=
  f2 t.vehicle && t.operated && t.vehicle.hasBelts && !t.vehicle.forHire
    && !t.vehicle.allPositionsOccupied && !r.isOperator && !r.inChildSeat
    && !r.belted && !r.operatorRequired && r.seatHasBelt

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "545.001"), (.TN, "545.412"), (.TN, "545.4121"), (.TN, "545.413"), (.TN, "547.601"),
   (.TN, "542.401"), (.TN, "542.301"), (.TN, "541.001"), (.TN, "541.201"),
   (.TN, "542.402"), (.TN, "502.433"), (.PE, "12.41"), (.PE, "12.23"),
   (.TN, "1.002"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-- **The seat rule and the belt rule never both bind the operator for one
child.** (b) takes only children § 545.412(a) does not describe. -/
theorem seat_and_belt_never_both (t : Ride) (r : Rider) :
    ¬ (offense412 t r = true ∧ b t r = true) := by
  intro ⟨h1, h2⟩
  simp only [offense412, a412, b, b2With, notRequired, Bool.and_eq_true] at h1 h2
  simp_all

/-- **On a plain ride, every child under 17 is covered by exactly one of them:**
the seat rule if § 545.412(a) describes the child, the belt rule if not. -/
theorem every_child_under_17_one_rule (t : Ride) (r : Rider)
    (hp : plain t r = true) (h : r.age < 17) :
    (offense412 t r = true ↔ a412child r = true) ∧ (b t r = true ↔ a412child r = false) := by
  simp only [plain, Bool.and_eq_true, Bool.not_eq_true'] at hp
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨hf, ho⟩, hb⟩, hh⟩, hocc⟩, hop⟩, hcs⟩, _⟩, hrq⟩, hs⟩ := hp
  have h17 : decide (r.age < 17) = true := by simp [h]
  constructor
  · simp [offense412, a412, e412_1, e412_2, hf, ho, hh, hocc, hcs]
  · simp [b, b1_, b2With, cVehicle, cSeat, notRequired, hf, ho, hb, hop, hrq, hs, h17]

/-- **Who answers shifts with age.** On a plain ride, for a passenger whom
§ 545.412(a) does not describe, the operator commits (b) exactly when the
passenger is under 17, and the passenger commits (a)(1) exactly when 15 or older. -/
theorem who_answers (t : Ride) (r : Rider) (hp : plain t r = true)
    (hc : a412child r = false) :
    (b t r = true ↔ r.age < 17) ∧ (a1 t r = true ↔ 15 ≤ r.age) := by
  simp only [plain, Bool.and_eq_true, Bool.not_eq_true'] at hp
  obtain ⟨⟨⟨⟨⟨⟨⟨⟨⟨hf, ho⟩, hb⟩, _⟩, _⟩, hop⟩, _⟩, hbl⟩, hrq⟩, hs⟩ := hp
  constructor
  · simp [b, b1_, b2With, cVehicle, cSeat, notRequired, hf, ho, hb, hop, hrq, hs, hc]
  · simp [a1, a1A, a1B, a1C, a1D, cSeat, hf, ho, hbl, hs]

/-- **At 15 and 16 both (a) and (b) reach the same ride**: a 16-year-old
passenger riding unbelted commits (a)(1), and the operator who allows it
commits (b). -/
theorem a_and_b_reach_one_ride :
    let t : Ride := {}
    let r : Rider := { age := 16, height := 66_00 }
    a1 t r = true ∧ b t r = true := by decide

/-- Below 15 only the operator answers; from 17 only the passenger. -/
theorem fourteen_and_seventeen :
    let t : Ride := {}
    (a1 t { age := 14, height := 60_00 } = false ∧ b t { age := 14, height := 60_00 } = true) ∧
    (a1 t { age := 17, height := 66_00 } = true ∧ b t { age := 17, height := 66_00 } = false) := by
  decide

/-- Growing older or taller never brings a child into § 545.412(a). -/
theorem seat_rule_antitone (r r' : Rider) (ha : r.age ≤ r'.age) (hh : r.height ≤ r'.height)
    (h : a412child r' = true) : a412child r = true := by
  simp [a412child] at *
  omega

/-- "Taller than four feet, nine inches" is strict: a 7-year-old exactly 4'9"
needs a seat system; one a hundredth of an inch taller is under the belt rule. -/
theorem height_boundary :
    a412child { age := 7, height := 57_00 } = true ∧
    a412child { age := 7, height := 57_01 } = false ∧
    b {} { age := 7, height := 57_01 } = true := by decide

/-- **"Not required ... under Section 545.412(a)" can be read two ways.** A
5-year-old rides unrestrained in a taxi. § 545.412(e)(1) says the section does
not apply. If "required under (a)" asks only (a)'s description of the child,
the child is outside (b) as well, and no one commits an offense; if it asks
whether § 545.412 actually applies, the driver commits (b). -/
theorem for_hire_readings_differ :
    let t : Ride := { vehicle := { forHire := true } }
    let r : Rider := { age := 5, height := 42_00 }
    offense412 t r = false ∧ b t r = false ∧ bInFact t r = true := by decide

/-- The Medicaid carve-out of (e)(1) puts a for-hire carrier back under the
seat rule. -/
theorem medicaid_carrier_not_exempt :
    offense412 { vehicle := { forHire := true, medicaidContract := true } }
      { age := 5, height := 42_00 } = true := by decide

/-- **(c) reaches seats with no belt.** A 10-year-old rides in a rear seat
without a belt in a car whose original equipment included belt anchorages. Read
as written, (c) deems the seat equipped because the vehicle must have (front)
belts under § 547.601, and the operator commits (b); read seat by seat, the
operator does not. -/
theorem c_readings_differ :
    let t : Ride := {}
    let r : Rider := { age := 10, height := 54_00, seatHasBelt := false }
    b t r = true ∧ bOwn t r = false := by decide

/-- **"Without requiring" is not "unbelted".** A 16-year-old whose operator told
them to buckle up rides unbelted: the passenger commits (a)(1), the operator not
(b). A 12-year-old buckles up unbidden: read as written, the operator who did not
require it still commits (b). -/
theorem requiring_not_belting :
    let t : Ride := {}
    (a1 t { age := 16, height := 66_00, operatorRequired := true } = true ∧
      b t { age := 16, height := 66_00, operatorRequired := true } = false) ∧
    b t { age := 12, height := 60_00, belted := true, operatorRequired := false } = true := by
  decide

/-- **(b) and (b-1) both reach one ride, with different fines.** A 10-year-old
rides unbelted in a 12-passenger van. The driver commits (b), fined $100–$200
under (d), and (b-1), for which (d) states no fine and § 542.401 sets $1–$200;
a $50 fine is within the second range and not the first. -/
theorem b_and_b1_reach_one_ride :
    let t : Ride := { vehicle := { kind := .passengerVan, designedPassengers := 12 } }
    let r : Rider := { age := 10, height := 54_00 }
    b t r = true ∧ b_1 t r = true ∧
      (fine .belt413b1).allows 50_00 = true ∧ (fine .belt413b).allows 50_00 = false := by
  decide

/-- (b-1) asks more than (b): "individually". For a child required to be belted
and belted, but not individually (whether two children sharing one belt are
"secured" under § 545.412(f)(4) the text does not say), there is no (b) offense
but a (b-1) offense. This rests on treating `belted` and `beltedIndividually` as
separate facts. -/
theorem shared_belt_only_b1 :
    let t : Ride := { vehicle := { kind := .passengerVan, designedPassengers := 12 } }
    let r : Rider := { age := 10, height := 54_00, belted := true, beltedIndividually := false }
    b t r = false ∧ b_1 t r = true := by decide

/-- A van designed for 16 is not a "passenger vehicle", so neither (a)(1), (b)
nor (b-1) reaches it. -/
theorem sixteen_passenger_van (r : Rider) :
    let t : Ride := { vehicle := { kind := .passengerVan, designedPassengers := 16 } }
    a1 t r = false ∧ b t r = false ∧ b_1 t r = false := by
  simp [a1, a1B, b, b1_, b_1, f2]

/-- A vehicle entered only as a school bus (including a multifunction school
activity bus, § 545.001(3)) is outside (a)(1) and (b), and its operator is
reached by (a)(2) even while parked. This holds of the encoding, where `Kind` is
exclusive; a school bus that is also a passenger car is entered as the car. -/
theorem school_bus_kind (r : Rider) (t : Ride) (h : schoolBus545 t.vehicle = true) :
    a1 t r = false ∧ b t r = false := by
  simp only [schoolBus545, Bool.or_eq_true, beq_iff_eq] at h
  rcases h with h | h <;> simp [a1, a1B, b, b1_, f2, h]

example : a2 { vehicle := { kind := .multifunctionBus }, operated := false }
    { age := 40, height := 70_00, isOperator := true } = true := by decide

/-- The two belt fines do not overlap, and the (b) fine is always the larger. -/
theorem belt_fines_apart (x y : Nat) (hx : d413a.allows x = true) (hy : d413b.allows y = true) :
    x < y := by
  simp only [FineRange.allows, Cents] at hx hy
  simp at hx hy
  omega

/-- Each offense is punishable by fine only, so § 12.41(3), Penal Code, classes
it as a Class C misdemeanor for purposes of Penal Code ch. 12, subch. D; each top
fine is within the $500 of § 12.23. -/
theorem within_class_C (o : Offense) : (fine o).hi ≤ maxFine (classified o) * 100 := by
  cases o <;> decide

/-- (e)(2): presenting the statement earlier never loses the defense. -/
theorem e2_earlier_ok (n m : Nat) (hm : m ≤ n) (h : e2 { presentedOnDay := some n } = true) :
    e2 { presentedOnDay := some m } = true := by
  simp [e2] at *
  omega

example : e2 { presentedOnDay := some 10 } = true ∧ e2 { presentedOnDay := some 11 } = false := by
  decide

/-- The weekend rule only adds time: a statement in time by `e2` is in time by
`e2On`. -/
theorem e2_implies_e2On (holiday : Holidays) (offense : Day) (d : BeltDefense)
    (h : e2 d = true) : e2On holiday offense d = true := by
  unfold e2 at h
  unfold e2On
  split at h
  · rename_i n _
    have hn : n ≤ 10 := of_decide_eq_true h
    have h1 : offense.plus n ≤ offense.plus 10 := Nat.add_le_add_left hn _
    exact decide_eq_true (Nat.le_trans h1 (LawCore.Day.le_rollPast _ _ _))
  · cases h

/-- An offense on Wednesday 2 December 2026: the 10th day is Saturday the 12th,
so a statement presented on Monday the 14th is in time and one on Tuesday the 15th
is not. With the Monday a holiday, the Tuesday is in time. -/
example : e2On noHolidays (date 2026 12 2) { presentedOnDay := some 12 } = true ∧
    defended413On noHolidays (date 2026 12 2) { presentedOnDay := some 12 } = true ∧
    e2On noHolidays (date 2026 12 2) { presentedOnDay := some 13 } = false ∧
    e2On (· == date 2026 12 14) (date 2026 12 2) { presentedOnDay := some 13 } = true := by
  decide

namespace CaseLaw

/-- `b2With`, `b` and `requiring_not_belting` depend on this. -/
def requiringNotBelting : OpenQuestion where
  sections := [(.TN, "545.413")]
  question := "Under § 545.413(b)(2), is the offense 'without requiring the child to be \
    secured by a safety belt' committed by what the operator required, or by the child in \
    fact being unbelted?"
  assumed := "What the operator required (`operatorRequired`, defaulting to whether the \
    child was belted), in `b2With` and `b`."

/-- `b2With`, `b` and `b_1` depend on this. -/
def childNotOperator : OpenQuestion where
  sections := [(.TN, "545.413")]
  question := "Can the 'child who is younger than 17' of § 545.413(b)(2) and (b-1) be the \
    operator, so that a 15- or 16-year-old driver who is unbelted also 'allows' a child to \
    ride unbelted?"
  assumed := "No: the child is someone other than the operator (`!r.isOperator` in \
    `b2With` and `b_1`)."

/-- `cSeat`, `a1C`, `b`, `b_1` and `c_readings_differ` depend on this. -/
def seatDeemedEquipped : OpenQuestion where
  sections := [(.TN, "545.413"), (.TN, "547.601")]
  question := "Under § 545.413(c), is every seat of a vehicle that § 547.601 requires to \
    have (front) safety belts 'considered to be equipped with a safety belt', or only a \
    seat that has one?"
  assumed := "Every seat of such a vehicle (`cSeat`); the seat-by-seat reading is kept \
    as `cSeatOwn` and `bOwn`."

/-- `notRequired`, `b`, `b_1` and `for_hire_readings_differ` depend on this. -/
def notRequiredUnder412a : OpenQuestion where
  sections := [(.TN, "545.413"), (.TN, "545.412")]
  question := "Is a child 'not required to be secured in a child passenger safety seat \
    system under Section 545.412(a)' (§ 545.413(b)(2), (b-1)) when § 545.412(e) makes \
    the section inapplicable (a for-hire vehicle, all positions occupied), or only when \
    the child falls outside (a)'s age and height description?"
  assumed := "Only (a)'s description of the child counts (`notRequired`); the reading \
    that applies the (e) exemptions is kept as `requiredInFact` and `bInFact`."

/-- `a1B` and `a1` depend on this. -/
def operatorIsRiding : OpenQuestion where
  sections := [(.TN, "545.413")]
  question := "Is the operator of a passenger vehicle 'riding in a passenger vehicle while \
    the vehicle is being operated' under § 545.413(a)(1)(B)?"
  assumed := "Yes: `a1B` and `a1` reach the operator as well as passengers."

/-- `a2` and the parked-bus example after `school_bus_kind` depend on this. -/
def a2WithoutMotion : OpenQuestion where
  sections := [(.TN, "545.413"), (.TN, "541.001")]
  question := "Does § 545.413(a)(2) reach the operator of a school bus who is unbelted \
    while the bus is not in motion, given that (a)(2), unlike (a)(1)(B), says nothing of \
    the vehicle 'being operated' and § 541.001(1-a) makes an operator anyone who 'drives \
    or has physical control'?"
  assumed := "Yes: `a2` does not test `operated`."

/-- `defended413` depends on this. -/
def defensesToOperatorUnderB : OpenQuestion where
  sections := [(.TN, "545.413")]
  question := "In a prosecution under § 545.413(b) for an unbelted child, do the defenses \
    of § 545.413(e) turn on the defendant operator's own facts (the operator's physician \
    statement or occupation), since (e) speaks of 'the person'?"
  assumed := "Yes: `defended413` takes the defendant's facts in every prosecution under \
    the section, including (b)."

/-- `e2On` and `defended413On`. -/
def statementDueOnAWeekend : OpenQuestion where
  sections := [(.TN, "545.413"), (.GV, "311.014")]
  question := "When the 10th day after the offense under § 545.413(e)(2) is a Saturday, \
    Sunday, or legal holiday, does Gov't Code § 311.014(b) let the physician's statement be \
    presented to the court on the next day that is none of these?"
  assumed := "Yes: `e2On` carries the 10th day past weekends and holidays; `e2` is the count \
    to the day the statute names. The case law has not been searched for this."

theorem requiringNotBelting_settled : Settled requiringNotBelting := sorry
theorem childNotOperator_settled : Settled childNotOperator := sorry
theorem seatDeemedEquipped_settled : Settled seatDeemedEquipped := sorry
theorem notRequiredUnder412a_settled : Settled notRequiredUnder412a := sorry
theorem operatorIsRiding_settled : Settled operatorIsRiding := sorry
theorem a2WithoutMotion_settled : Settled a2WithoutMotion := sorry
theorem defensesToOperatorUnderB_settled : Settled defensesToOperatorUnderB := sorry

def statementDueOnAWeekend_statute : StatuteAnswer statementDueOnAWeekend where
  citation := "Tex. Gov't Code § 311.014(b)"
  code := .GV
  sect := "311.014"
  words := "If the last day of any period is a Saturday, Sunday, or legal holiday, the period is \
    extended to include the next day that is not a Saturday, Sunday, or legal holiday."
  holding := "Yes. The 10th day after the offense under § 545.413(e)(2) is the last day of a period for \
    presenting the statement to the court. Chapter 311 applies through Transp. Code § 1.002."
  changed := false

end CaseLaw

end TxLaw.Rules.TN.OccupantRestraints
