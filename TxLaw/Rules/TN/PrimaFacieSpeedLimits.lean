import TxLaw.Rules.Core

/-!
# Transportation Code §§ 545.351–545.352: the speed rule and the prima facie limits

Written from the official text as downloaded (current through the 89th
Legislature, 2025), in three passes:

1. **Types** – the place, the vehicle, the territory beside the road, and what
   the driver did.
2. **The text, clause by clause** – § 545.352(b)(1)–(6), (c), (d)(3), then (a)
   and the opening words of (b), then § 545.351(a)–(c).
3. **Statements and proofs** – what follows from the text as written.

What is modelled: which speed § 545.352(b) states for a place and a vehicle,
read with § 542.001 (a provision on operating a vehicle "applies only to the
operation of a vehicle on a highway unless the provision specifically applies to
a different place");
the "urban district" test of (d)(3) beside the different test of § 541.102(3);
the school bus speeds of (b)(4); that a speed over the limit is *evidence* of a
violation of § 545.351 under (a), while the violation itself is driving faster
than is reasonable and prudent; the list in § 545.351(c).

What the text leaves open is stated rather than settled quietly:
* two subdivisions of (b) can each state a speed for the same facts, on a
  declared county road by a public beach (`two_speeds_exactly_when`);
* "15 miles per hour in an alley" may or may not be confined to an urban
  district (`rural_alley_readings_differ`);
* "on either side of the highway" may mean one side or both
  (`either_side_readings_differ`);
* (c) does not except a school bus that is also run for hire
  (`c_meets_b4_on_a_school_bus_for_hire`);
* § 545.351(c) joins five separate situations with "and"
  (`c351_and_or_differ`).
None is announced as an error: a rule of construction or the plainer reading
settles each, and the definition that takes that reading is marked "A choice".

Not modelled: limits set or altered "under another provision of this
subchapter" (§§ 545.353–545.362), so every limit here is the unposted statutory
one; § 545.351(b)(2) (controlling speed to avoid a collision); minimum speeds
(§ 545.363); § 545.352(e) (same limit day and night); what counts as a "beach"
or a "public beach"; who is a "school bus" beyond the yes/no of § 541.201(16);
the law of evidence beyond "prima facie is not conclusive"; any penalty.
Because a beach is taken not to be a highway (`Site.isHighway`), § 542.001
would keep § 545.351 itself, which names no place, from reaching a beach, while
(b)(5) names the beach and so (a) still makes a speed over 15 there prima facie
evidence; `a351` is not gated on the place and so does not show this.
(d)(1) defines "interstate highway" for a section that never uses the term, and
(d)(2) repeats the "light truck" of § 541.201(7); neither leaves anything to
model. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.PrimaFacieSpeedLimits

/-! ## 1. Types -/

/-- One side of a highway, as (d)(3) measures it. Lengths in feet. -/
structure Side where
  /-- The widest interval between neighbouring structures along the run. (d)(3) -/
  widestGap : Nat
  /-- Length of the run of structures. A quarter mile is 1,320 feet. (d)(3) -/
  run : Nat
  /-- The structures on this side "are used for business, industry, or dwelling
  houses". (d)(3) -/
  qualifyingUse : Bool := true
  deriving DecidableEq, Repr

/-- "The territory adjacent to and including a highway". (d)(3), § 541.102(3) -/
structure Territory where
  /-- One side of the highway. (d)(3) -/
  sideA : Side
  /-- The other side. (d)(3) -/
  sideB : Side
  /-- The territory is in a municipality. Asked by § 541.102(3)(A), not by (d)(3). -/
  inMunicipality : Bool := false
  deriving DecidableEq, Repr

/-- Where the vehicle is. "Highway or street" is one defined term
(§ 541.302(5)), and an alley is a street (§ 541.302(1)), so the first four are
all highways and all streets.

**A choice:** because "highway or street" is one defined term, a highway in an
urban district (a numbered highway, a county road) is taken to be "a street
other than an alley" for (b)(1), and so carries 30 there. Read narrowly,
"street" would leave an urban numbered highway with no speed from (b) at all;
`some_speed_is_stated` depends on this choice. -/
inductive Site where
  /-- A highway or street that is none of the kinds below. (b)(1), (b)(3) -/
  | street
  /-- "a street that is not used primarily for through traffic" and gives rear
  access. § 541.302(1); (b)(1) -/
  | alley
  /-- "a highway numbered by this state or the United States ... including a
  farm-to-market or ranch-to-market road". (b)(2), (b)(4)(A) -/
  | numbered
  /-- "a county road adjacent to a public beach". (b)(6) -/
  | countyRoadByBeach
  /-- "on a beach". (b)(5) -/
  | beach
  deriving DecidableEq, Repr

/-- The place: the facts (b) asks about other than the vehicle. -/
structure Place where
  /-- In an "urban district". (b)(1)–(4), (d)(3) -/
  urban : Bool
  /-- (b)(1)–(6) -/
  site : Site
  /-- The 15 mile per hour limit has been "declared by the commissioners court
  of the county". Matters only on a county road by a public beach. (b)(6) -/
  declared : Bool := false
  deriving DecidableEq, Repr

/-- The vehicle. The default is a passenger car. -/
structure Vehicle where
  /-- A "school bus", § 541.201(16). (b)(4) -/
  schoolBus : Bool := false
  /-- "has passed a commercial motor vehicle inspection under Section 548.201".
  (b)(4)(A), (b)(4)(B)(i) -/
  passedInspection : Bool := false
  /-- One of the kinds listed in (c): a bus or other vehicle carrying passengers
  for compensation or hire, a highway post office vehicle, a light truck, a
  school activity bus. (c) -/
  listedInC : Bool := false
  deriving DecidableEq, Repr

/-- One act of driving, with the one thing a trier of fact has to find. -/
structure Driving where
  place : Place
  vehicle : Vehicle := {}
  /-- Speed driven, in miles per hour. § 545.351(a), § 545.352(a) -/
  mph : Nat
  /-- The greatest speed that was "reasonable and prudent under the conditions
  and having regard for actual and potential hazards then existing", as the
  trier of fact finds it. § 545.351(a), (b)(1). **A choice:** a speed slower
  than a prudent speed is taken to be prudent too; § 545.363 (driving too
  slowly) is elsewhere. -/
  prudentMax : Nat
  deriving DecidableEq, Repr

/-- The situations listed in § 545.351(c)(1)–(5). -/
structure Situation where
  /-- (c)(1): "approaching and crossing an intersection or railroad grade crossing" -/
  crossing : Bool := false
  /-- (c)(2): "approaching and going around a curve" -/
  curve : Bool := false
  /-- (c)(3): "approaching a hill crest" -/
  hillCrest : Bool := false
  /-- (c)(4): "traveling on a narrow or winding roadway" -/
  narrowOrWinding : Bool := false
  /-- (c)(5): "a special hazard exists with regard to traffic, including
  pedestrians, or weather or highway conditions" -/
  specialHazard : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause

Speeds are in miles per hour. A subdivision of (b) is `some n` when its
conditions are met and it states `n`, and `none` when it does not speak. -/

/-- A quarter mile, in feet. -/
def quarterMile : Nat := 1_320

/-- (d)(3), one side: structures "located at intervals of less than 100 feet
for a distance of at least one-quarter mile". -/
def Side.builtUp (s : Side) : Bool :=
  s.qualifyingUse && s.widestGap < 100 && quarterMile ≤ s.run

/-- § 545.352(d)(3): "Urban district", for "this section". **A choice:** "on
either side of the highway" is read as *one side is enough*. The other reading
is `d3BothSides`; see `either_side_readings_differ`. -/
def d3 (t : Territory) : Bool := t.sideA.builtUp || t.sideB.builtUp

/-- (d)(3) with "either side" read as *each of the two sides*. -/
def d3BothSides (t : Territory) : Bool := t.sideA.builtUp && t.sideB.builtUp

/-- § 541.102(3): "Urban district" for the subtitle. The same words as (d)(3),
plus (A): the territory "is not in a municipality". -/
def urban541 (t : Territory) : Bool := !t.inMunicipality && d3 t

/-- "Highway or street", § 541.302(5). **A choice:** a beach is taken not to be
one. The text does not say; if it were, (b)(1) or (b)(3) would also speak on a
beach. With this choice, § 542.001 confines every subdivision of (b) that does
not name another place to highways, so on a beach only (b)(5) speaks
(`beach_states_only_15`). -/
def Site.isHighway : Site → Bool
  | .beach => false
  | _ => true

/-- "numbered by this state or the United States". (b)(2)–(4). **A choice:** a
county road by a beach is taken not to be so numbered. -/
def Site.isNumbered : Site → Bool
  | .numbered => true
  | _ => false

/-- (b)(1), first half: "30 miles per hour in an urban district on a street
other than an alley". -/
def b1Street (p : Place) : Option Nat :=
  if p.urban && p.site.isHighway && p.site != .alley then some 30 else none

/-- (b)(1), second half: "and 15 miles per hour in an alley". **A choice:** "in
an urban district" is read as governing both halves, so that (1) and (3) do not
both speak in a rural alley. The other reading is `b1AlleyAnywhere`. -/
def b1Alley (p : Place) : Option Nat :=
  if p.urban && p.site == .alley then some 15 else none

/-- (b)(1), second half, read as standing alone: 15 in any alley. -/
def b1AlleyAnywhere (p : Place) : Option Nat :=
  if p.site == .alley then some 15 else none

/-- (b)(2): "except as provided by Subdivision (4), 70 miles per hour on a
highway numbered by this state or the United States outside an urban district".
The exception is written as "not a school bus"; `b4_takes_every_rural_school_bus`
shows that is all Subdivision (4) provides for. -/
def b2 (p : Place) (v : Vehicle) : Option Nat :=
  if !p.urban && p.site.isNumbered && !v.schoolBus then some 70 else none

/-- (b)(3): "except as provided by Subdivision (4), 60 miles per hour on a
highway that is outside an urban district and not a highway numbered by this
state or the United States". -/
def b3 (p : Place) (v : Vehicle) : Option Nat :=
  if !p.urban && p.site.isHighway && !p.site.isNumbered && !v.schoolBus then some 60 else none

/-- (b)(4)(A): "outside an urban district: 60 miles per hour if the vehicle is
a school bus that has passed a commercial motor vehicle inspection under
Section 548.201 and is on a highway numbered by the United States or this
state, including a farm-to-market road". -/
def b4A (p : Place) (v : Vehicle) : Option Nat :=
  if !p.urban && v.schoolBus && v.passedInspection && p.site.isNumbered then some 60 else none

/-- (b)(4)(B)(i): a school bus that "has not passed a commercial motor vehicle
inspection under Section 548.201". No kind of road is named, so § 542.001
confines it to a highway: it "applies only to the operation of a vehicle on a
highway unless the provision specifically applies to a different place". (Every
other subdivision of (b) except (5) already names a highway, street or alley.) -/
def b4Bi (p : Place) (v : Vehicle) : Bool :=
  !p.urban && v.schoolBus && !v.passedInspection && p.site.isHighway

/-- (b)(4)(B)(ii): a school bus that "is traveling on a highway not numbered by
the United States or this state". -/
def b4Bii (p : Place) (v : Vehicle) : Bool :=
  !p.urban && v.schoolBus && p.site.isHighway && !p.site.isNumbered

/-- (b)(4)(B): "50 miles per hour if the vehicle is a school bus that" meets (i) or (ii). -/
def b4B (p : Place) (v : Vehicle) : Option Nat :=
  if b4Bi p v || b4Bii p v then some 50 else none

/-- (b)(5): "on a beach, 15 miles per hour". -/
def b5 (p : Place) : Option Nat := if p.site == .beach then some 15 else none

/-- (b)(6): "on a county road adjacent to a public beach, 15 miles per hour, if
declared by the commissioners court of the county". -/
def b6 (p : Place) : Option Nat :=
  if p.site == .countyRoadByBeach && p.declared then some 15 else none

/-- Every speed (b)(1)–(6) states for these facts, in the order of the subdivisions. -/
def stated (p : Place) (v : Vehicle) : List Nat :=
  [b1Street p, b1Alley p, b2 p v, b3 p v, b4A p v, b4B p v, b5 p, b6 p].filterMap id

/-- "The limits established by Subsection (b)", as one number. **A choice:**
where two subdivisions speak, this takes the lower. That happens only on a
declared county road by a public beach (`two_speeds_exactly_when`), where the
lower is (6), the one written for the particular place, and Gov't Code
§ 311.026 lets the special provision prevail. The `0` is
never reached (`some_speed_is_stated`). -/
def limit (p : Place) (v : Vehicle) : Nat :=
  match stated p v with
  | [] => 0
  | n :: ns => ns.foldl min n

/-- § 545.352(c): for a vehicle of a listed kind the limits "are the same as
required for a passenger car at the same time and location". -/
def c (p : Place) (v : Vehicle) : Option Nat :=
  if v.listedInC then some (limit p {}) else none

/-- § 545.352(a): "A speed in excess of the limits established by Subsection
(b) ... is prima facie evidence that the speed is not reasonable and prudent
and that the speed is unlawful." This is the evidence, not the offense. -/
def a (d : Driving) : Bool := limit d.place d.vehicle < d.mph

/-- § 545.352(b), opening words: "a special hazard exists that requires a
slower speed for compliance with Section 545.351(b)" — slower, that is, than
the speed (b) states. **A choice:** read through § 545.351(b)(1) alone, as "the
prudent speed is below the limit". ("Special hazard" is the phrase of
§ 545.351(c)(5); (b)(1) itself says "actual and potential hazards".) -/
def hazardRequiresSlower (d : Driving) : Bool := d.prudentMax < limit d.place d.vehicle

/-- § 545.352(b): "Unless a special hazard exists ..., the following speeds are
lawful". **A choice:** a speed below the stated one is treated as lawful too;
(b) names only the top speed. -/
def bLawful (d : Driving) : Bool := !hazardRequiresSlower d && d.mph ≤ limit d.place d.vehicle

/-- § 545.351(a), (b)(1): an operator "may not drive at a speed greater than is
reasonable and prudent". `true` when the driving complies. -/
def a351 (d : Driving) : Bool := d.mph ≤ d.prudentMax

/-- § 545.351(c): the operator "shall ... drive at an appropriate reduced speed
if" (1); (2); (3); (4); "and" (5). **A choice:** the five are read as
alternatives. Read as written they are cumulative (`c351AsWritten`); the
presumption of a reasonable result, Gov't Code § 311.021(3), supports this one. -/
def c351 (s : Situation) : Bool :=
  s.crossing || s.curve || s.hillCrest || s.narrowOrWinding || s.specialHazard

/-- § 545.351(c) with its "and" taken literally: all five at once. -/
def c351AsWritten (s : Situation) : Bool :=
  s.crossing && s.curve && s.hillCrest && s.narrowOrWinding && s.specialHazard

/-! ## 3. Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "542.001"), (.TN, "545.351"), (.TN, "545.352"), (.TN, "545.353"), (.TN, "545.363"), (.TN, "541.102"),
   (.TN, "541.201"), (.TN, "541.302"), (.TN, "548.201"), (.TN, "1.002"),
   (.GV, "311.021"), (.GV, "311.026")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ### Which speed (b) states -/

/-- (b) is never silent: some subdivision states a speed for every place and vehicle. -/
theorem some_speed_is_stated (p : Place) (v : Vehicle) : stated p v ≠ [] := by
  obtain ⟨u, s, d⟩ := p
  obtain ⟨sb, pi, lc⟩ := v
  cases u <;> cases s <;> cases d <;> cases sb <;> cases pi <;> cases lc <;> decide

/-- On an ordinary road — a street, an alley or a numbered highway — exactly
one subdivision speaks, whatever the vehicle: (1)–(4) leave no gap and do not
overlap there. -/
theorem ordinary_road_gets_one_speed (p : Place) (v : Vehicle)
    (h : p.site = .street ∨ p.site = .alley ∨ p.site = .numbered) :
    stated p v = [limit p v] := by
  obtain ⟨u, s, d⟩ := p
  obtain ⟨sb, pi, lc⟩ := v
  cases s <;> simp at h <;>
    cases u <;> cases d <;> cases sb <;> cases pi <;> cases lc <;> decide

/-- **Where (b) states two speeds.** Never more than two, and two exactly when
the place is a county road by a public beach with the limit declared. -/
theorem two_speeds_exactly_when (p : Place) (v : Vehicle) :
    (stated p v).length ≤ 2 ∧
    ((stated p v).length = 2 ↔ p.site = .countyRoadByBeach ∧ p.declared = true) := by
  obtain ⟨u, s, d⟩ := p
  obtain ⟨sb, pi, lc⟩ := v
  cases u <;> cases s <;> cases d <;> cases sb <;> cases pi <;> cases lc <;> decide

/-- A declared county road by a public beach: (6) says 15, and the road is still
a street in an urban district (30) or an unnumbered highway outside one (60).
Neither (1) nor (3) says "except as provided by Subdivision (6)". (6) is the
special provision, so this is an overlap to record, not an error. -/
theorem declared_county_road_has_two_speeds :
    stated { urban := true, site := .countyRoadByBeach, declared := true } {} = [30, 15] ∧
    stated { urban := false, site := .countyRoadByBeach, declared := true } {} = [60, 15] := by
  decide

/-- **What § 542.001 does here.** (b)(4)(B)(i) names no road, but § 542.001
keeps it to highways; so on a beach, urban or not, (b) states 15 and nothing
else, for every vehicle, including an uninspected school bus. -/
theorem beach_states_only_15 (u d : Bool) (v : Vehicle) :
    stated { urban := u, site := .beach, declared := d } v = [15] := by
  obtain ⟨sb, pi, lc⟩ := v
  cases u <;> cases d <;> cases sb <;> cases pi <;> cases lc <;> decide

/-- No limit in (b) is above 70 or below 15. Anything higher comes from
another section (§ 545.353). -/
theorem limit_between_15_and_70 (p : Place) (v : Vehicle) :
    15 ≤ limit p v ∧ limit p v ≤ 70 := by
  obtain ⟨u, s, d⟩ := p
  obtain ⟨sb, pi, lc⟩ := v
  cases u <;> cases s <;> cases d <;> cases sb <;> cases pi <;> cases lc <;> decide

/-- **The alley clause has two readings.** In an alley outside an urban
district the reading taken here gives 60 under (3) alone; read as "15 in any
alley", (1) gives 15 and (3) still gives 60. -/
theorem rural_alley_readings_differ :
    ∃ p : Place, stated p {} = [60] ∧ b1Alley p = none ∧ b1AlleyAnywhere p = some 15 :=
  ⟨{ urban := false, site := .alley }, by decide⟩

/-! ### School buses and the vehicles of (c) -/

/-- Subdivision (4) takes every school bus on a highway outside an urban
district, and by exactly one of (A) and (B). So "except as provided by
Subdivision (4)" in (2) and (3) removes all such school buses and nothing else. -/
theorem b4_takes_every_rural_school_bus (p : Place) (v : Vehicle)
    (hu : p.urban = false) (hh : p.site.isHighway = true) (hb : v.schoolBus = true) :
    (b4A p v).isSome = !(b4B p v).isSome := by
  obtain ⟨u, s, d⟩ := p
  obtain ⟨sb, pi, lc⟩ := v
  simp only at hu hb
  subst hu hb
  cases s <;> simp [Site.isHighway] at hh <;> cases d <;> cases pi <;> cases lc <;> decide

/-- At the same place, a school bus is never allowed more than a vehicle that
is not one. -/
theorem school_bus_never_faster (p : Place) (pi lc : Bool) :
    limit p { schoolBus := true, passedInspection := pi, listedInC := lc }
      ≤ limit p { schoolBus := false, passedInspection := pi, listedInC := lc } := by
  obtain ⟨u, s, d⟩ := p
  cases u <;> cases s <;> cases d <;> cases pi <;> cases lc <;> decide

/-- Passing the § 548.201 inspection never lowers a school bus's limit. (It
raises it in one place only, a numbered highway outside an urban district.) -/
theorem inspection_never_lowers (p : Place) (lc : Bool) :
    limit p { schoolBus := true, passedInspection := false, listedInC := lc }
      ≤ limit p { schoolBus := true, passedInspection := true, listedInC := lc } := by
  obtain ⟨u, s, d⟩ := p
  cases u <;> cases s <;> cases d <;> cases lc <;> decide

/-- Under (b) as it now reads, (c) changes nothing for a vehicle that is not a
school bus: (b) already gives every such vehicle the passenger car's limit. -/
theorem c_agrees_with_b (p : Place) (v : Vehicle) (hb : v.schoolBus = false)
    (hc : v.listedInC = true) : c p v = some (limit p v) := by
  obtain ⟨u, s, d⟩ := p
  obtain ⟨sb, pi, lc⟩ := v
  simp only at hb hc
  subst hb hc
  cases u <;> cases s <;> cases d <;> cases pi <;> decide

/-- **(c) does not say "other than a school bus".** If a school bus is also "a
bus ... engaged in the business of transporting passengers for compensation or
hire", (c) gives it the passenger car's 70 on a rural numbered highway and
(b)(4)(A) gives it 60. Whether any school bus is such a bus is a question of
fact this file does not decide. § 541.201(16) narrows it: "school bus" "does not
include a school-chartered bus or a bus operated by a mass transit authority",
so the witness needs a school bus run for compensation that is neither, such
as a contractor's route bus. If there is one, (b)(4) is the special provision. -/
theorem c_meets_b4_on_a_school_bus_for_hire :
    ∃ (p : Place) (v : Vehicle), v.schoolBus = true ∧ c p v = some 70 ∧ b4A p v = some 60 :=
  ⟨{ urban := false, site := .numbered },
   { schoolBus := true, passedInspection := true, listedInC := true }, by decide⟩

/-! ### "Urban district" -/

/-- **Two definitions of one term.** A built-up block inside a municipality is
an urban district under § 545.352(d)(3) and not under § 541.102(3). (d)(3)
speaks "in this section" and so governs here; with the other definition an
unnumbered city street would carry 60, not 30. -/
theorem city_block_30_or_60 :
    ∃ t : Territory, d3 t = true ∧ urban541 t = false ∧
      limit { urban := d3 t, site := .street } {} = 30 ∧
      limit { urban := urban541 t, site := .street } {} = 60 :=
  ⟨{ sideA := { widestGap := 60, run := 2_000 }, sideB := { widestGap := 60, run := 2_000 },
     inMunicipality := true }, by decide⟩

/-- **"On either side of the highway."** Houses 50 feet apart for half a mile
on one side and open land on the other: an urban district if one side is
enough, not if both are needed. -/
theorem either_side_readings_differ :
    ∃ t : Territory, d3 t = true ∧ d3BothSides t = false :=
  ⟨{ sideA := { widestGap := 50, run := 2_640 },
     sideB := { widestGap := 0, run := 0, qualifyingUse := false } }, by decide⟩

/-! ### Evidence and offense -/

/-- **Within the limit is no safe harbor.** At the limit, in conditions where
only a lower speed is prudent, § 545.351 is broken though the speed is one (b)
lists: the opening words of (b) ("unless a special hazard exists that requires
a slower speed") withdraw the "lawful", and (a) gives no evidence either way.
Here 70 in a 70 where 40 is prudent. -/
theorem at_the_limit_is_no_safe_harbor :
    ∃ d : Driving, d.mph ≤ limit d.place d.vehicle ∧ a351 d = false ∧ bLawful d = false ∧
      a d = false :=
  ⟨{ place := { urban := false, site := .numbered }, mph := 70, prudentMax := 40 }, by decide⟩

/-- **Prima facie, not conclusive.** A speed over the limit is evidence under
(a); the offense is driving faster than is reasonable and prudent. The two can
come apart: 75 in a 70 where the trier of fact finds 80 was prudent. -/
theorem over_the_limit_is_evidence_not_offense :
    ∃ d : Driving, a d = true ∧ a351 d = true :=
  ⟨{ place := { urban := false, site := .numbered }, mph := 75, prudentMax := 80 }, by decide⟩

/-- A remark on the definitions above rather than a finding about the text:
every speed falls in one of three zones, declared lawful by (b); prima facie
evidence under (a); or at or under the limit with a special hazard, where
§ 545.352 says nothing either way and § 545.351 alone decides. (The first two
cannot overlap, since one is `mph ≤ limit` and the other `limit < mph`.) -/
theorem three_zones (d : Driving) :
    bLawful d = true ∨ a d = true ∨
      (hazardRequiresSlower d = true ∧ d.mph ≤ limit d.place d.vehicle) := by
  simp [bLawful, a, hazardRequiresSlower]
  omega

/-- **§ 545.351(c) says "and".** Approaching a hill crest, with none of the
other four: a duty to slow if the five are alternatives, none if all five must
be present at once. -/
theorem c351_and_or_differ :
    ∃ s : Situation, c351 s = true ∧ c351AsWritten s = false :=
  ⟨{ hillCrest := true }, by decide⟩

/-! ### Worked cases -/

-- A passenger car on a city street, in an alley, on a state highway, on an unnumbered rural road.
example : limit { urban := true, site := .street } {} = 30 := by decide
example : limit { urban := true, site := .alley } {} = 15 := by decide
example : limit { urban := false, site := .numbered } {} = 70 := by decide
example : limit { urban := false, site := .street } {} = 60 := by decide
-- An inspected school bus on a farm-to-market road: 60. Uninspected: 50.
example : limit { urban := false, site := .numbered }
    { schoolBus := true, passedInspection := true } = 60 := by decide
example : limit { urban := false, site := .numbered } { schoolBus := true } = 50 := by decide
-- An inspected school bus on an unnumbered rural road is still held to 50 by (b)(4)(B)(ii).
example : limit { urban := false, site := .street }
    { schoolBus := true, passedInspection := true } = 50 := by decide
-- A county road by a public beach is 60 until the commissioners court declares 15.
example : limit { urban := false, site := .countyRoadByBeach } {} = 60 := by decide
-- (d)(3): 99-foot gaps for exactly a quarter mile qualify; 100-foot gaps or 1,319 feet do not.
example : d3 { sideA := ⟨99, 1_320, true⟩, sideB := ⟨0, 0, false⟩ } = true
    ∧ d3 { sideA := ⟨100, 1_320, true⟩, sideB := ⟨0, 0, false⟩ } = false
    ∧ d3 { sideA := ⟨99, 1_319, true⟩, sideB := ⟨0, 0, false⟩ } = false := by decide
-- Qualifying use on one side and close spacing on the other is not an urban district.
example : d3 { sideA := ⟨50, 2_640, false⟩, sideB := ⟨0, 0, true⟩ } = false := by decide
-- 31 in a 30 is prima facie evidence; 30 is not.
example : a { place := { urban := true, site := .street }, mph := 31, prudentMax := 30 } = true
    ∧ a { place := { urban := true, site := .street }, mph := 30, prudentMax := 30 } = false := by
  decide

namespace CaseLaw

/-- `Site.isHighway`, `beach_states_only_15`, and every subdivision of (b) gated on a highway. -/
def isBeachAHighway : OpenQuestion where
  sections := [(.TN, "541.302"), (.TN, "542.001"), (.TN, "545.352")]
  question := "Is a beach open to vehicles a \"highway or street\" under § 541.302(5), so that \
    § 545.352(b)(1), (b)(3) or (b)(4)(B)(i) (and § 545.351) can apply there besides (b)(5)?"
  assumed := "No: a beach is not a highway (`Site.isHighway`), so on a beach only (b)(5) \
    states a speed (`beach_states_only_15`)."

/-- `b1Street` and `some_speed_is_stated`. -/
def isUrbanHighwayAStreet : OpenQuestion where
  sections := [(.TN, "541.302"), (.TN, "545.352")]
  question := "Is a numbered highway or a county road inside an urban district \"a street \
    other than an alley\" for the 30 mph limit of § 545.352(b)(1)?"
  assumed := "Yes, because § 541.302(5) defines \"highway or street\" as one term; `b1Street` \
    gives 30 on every non-alley highway in an urban district."

/-- `b1Alley`, `rural_alley_readings_differ`. -/
def doesAlleyLimitNeedUrbanDistrict : OpenQuestion where
  sections := [(.TN, "545.352")]
  question := "Does \"in an urban district\" in § 545.352(b)(1) govern \"15 miles per hour in \
    an alley\" too, or is the 15 mph alley limit good in any alley?"
  assumed := "Only in an urban district (`b1Alley`); a rural alley takes 60 under (b)(3)."

/-- `limit`, `two_speeds_exactly_when`, `declared_county_road_has_two_speeds`. -/
def whichLimitOnDeclaredBeachRoad : OpenQuestion where
  sections := [(.TN, "545.352"), (.GV, "311.026")]
  question := "On a county road adjacent to a public beach where the commissioners court has \
    declared 15 mph, § 545.352(b)(6) states 15 and (b)(1) or (b)(3) states 30 or 60: which \
    is the prima facie limit?"
  assumed := "The lower, 15, under (b)(6) as the special provision (`limit` takes the minimum)."

/-- `d3`, `either_side_readings_differ`. -/
def eitherSideMeansOne : OpenQuestion where
  sections := [(.TN, "545.352")]
  question := "In § 545.352(d)(3), does \"on either side of the highway\" mean the spaced \
    structures on one side are enough, or must both sides qualify?"
  assumed := "One side is enough, tested side by side for use, spacing and run (`d3`, \
    not `d3BothSides`)."

/-- `hazardRequiresSlower`, `bLawful`, `three_zones`. -/
def whatSpecialHazardRequiresSlower : OpenQuestion where
  sections := [(.TN, "545.351"), (.TN, "545.352")]
  question := "When does \"a special hazard exist that requires a slower speed for compliance \
    with Section 545.351(b)\" under § 545.352(b): whenever the reasonable and prudent speed \
    under § 545.351(b)(1) is below the listed limit, or only for a hazard of the kind in \
    § 545.351(c)(5)?"
  assumed := "Whenever the prudent speed is below the limit (`hazardRequiresSlower`)."

/-- `c351`, `c351_and_or_differ`. -/
def reducedSpeedSituationsAlternative : OpenQuestion where
  sections := [(.TN, "545.351"), (.GV, "311.021")]
  question := "Are the five situations of § 545.351(c)(1)-(5), joined by \"and\", each \
    enough by itself to require an appropriate reduced speed, or must all be present at once?"
  assumed := "Each is enough by itself (`c351`, not `c351AsWritten`)."

theorem isBeachAHighway_settled : Settled isBeachAHighway := sorry
theorem isUrbanHighwayAStreet_settled : Settled isUrbanHighwayAStreet := sorry
theorem doesAlleyLimitNeedUrbanDistrict_settled : Settled doesAlleyLimitNeedUrbanDistrict := sorry
theorem whichLimitOnDeclaredBeachRoad_settled : Settled whichLimitOnDeclaredBeachRoad := sorry
theorem eitherSideMeansOne_settled : Settled eitherSideMeansOne := sorry
theorem whatSpecialHazardRequiresSlower_settled : Settled whatSpecialHazardRequiresSlower := sorry
theorem reducedSpeedSituationsAlternative_settled : Settled reducedSpeedSituationsAlternative := sorry

end CaseLaw

end TxLaw.Rules.TN.PrimaFacieSpeedLimits
