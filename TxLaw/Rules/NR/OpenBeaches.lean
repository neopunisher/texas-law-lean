import TxLaw.Rules.Core

/-!
# Natural Resources Code §§ 61.001, 61.011, 61.013, 61.020, 61.021, 61.0171: the Open Beaches Act

What counts as a "public beach" on the Gulf, what may not be put on one, and
what the Act presumes about the dry beach. Written from the official text as
downloaded (current through 2025), with Tex. Const. art. I § 33 and § 11.012(c)
read beside it.

The Act does not say what happens to the public's right when the line of
vegetation moves landward onto ground over which no right was ever proven.
Severance v. Patterson, 370 S.W.3d 705 (Tex. 2012), answered that for the
common-law easement: it moves with gradual erosion and accretion and does not
move onto new ground after an avulsive event. That answer is the default
reading here (`Carry.gradualOnly`); the other readings are kept so the
difference can be seen (`readings_differ_after_a_storm`).

Four things in the text are stated rather than settled quietly.
* The ways the public can have "acquired" the right are listed three different
  ways: § 61.001(8) has presumption; §§ 61.011(a), 61.012, 61.013(a) and Tex.
  Const. art. I § 33(a) do not; § 61.013(c) has estoppel and no presumption
  (`the_lists_differ`).
* § 61.013(c) reads "any beach ... that extends inland from the line of mean low
  tide to the natural line of vegetation ..., or such larger contiguous area to
  which the public has acquired a right". Read by its grammar, the first branch
  asks for no acquired right (`c013_literal_needs_no_right`). § 61.0183(a)
  uses that definition for removal orders.
* § 61.020(a) makes dry-beach location prima facie evidence of a public
  easement, and § 61.001(8) asks that the right have been acquired; a spot can
  have the first without the second (`presumption_without_proof`).
* § 61.021(a) takes only island and peninsula beaches that no public road or
  ferry reaches out of the subchapter, but §§ 61.001(8) and 61.013(c) say their
  definitions leave out "a beach that is not accessible ... as provided in
  Section 61.021". Read by those words, a mainland beach nothing reaches is not a
  "public beach", while §§ 61.011(a) and 61.020(a) still apply to it
  (`mainland_without_road`).

Not modelled: the penalties' daily counting; local beach access plans and
construction certificates (§§ 61.015, 61.013(b)); removal orders
(§ 61.0183) beyond the definition they use; § 61.018(a-2) (repair of an
exempted house); the two-year, now three-year, suspension of suits to remove
a house (§ 61.0185); vehicle closures; the disclosure to buyers (§ 61.025);
how the line of vegetation is found (§§ 61.016, 61.017); takings. Whether a
movement of the line was gradual or sudden, and whether a ground of acquisition
has been proven, are findings of fact taken as given. This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.NR.OpenBeaches

/-! ## 1. Types -/

/-- The ways a section says the public can have come by a right over a beach. -/
inductive Ground where
  | prescription | dedication | presumption | estoppel
  /-- "by virtue of continuous right in the public since time immemorial" -/
  | continuousRight
  deriving DecidableEq, Repr

/-- Where a spot lies today, relative to the tide lines and the line of vegetation. -/
inductive Position where
  /-- Seaward of the line of mean low tide. -/
  | submerged
  /-- Between mean low tide and mean high tide. -/
  | wetBeach
  /-- Between mean high tide and the line of vegetation. -/
  | dryBeach
  /-- Landward of the line of vegetation. -/
  | upland
  deriving DecidableEq, Repr

/-- How the line of vegetation came to be where it is. A finding of fact. -/
inductive Change where
  /-- By erosion or accretion: gradual and imperceptible. -/
  | gradual
  /-- By an avulsive event: sudden and perceptible, such as a hurricane. -/
  | avulsive
  deriving DecidableEq, Repr

/-- A spot on the Gulf shore. -/
structure Spot where
  position : Position
  /-- "bordering on the Gulf of Mexico". § 61.001(8) -/
  borderingGulf : Bool := true
  /-- A public road or public ferry reaches the beach. §§ 61.001(8), 61.013(c),
  61.021(a) -/
  accessible : Bool := true
  /-- The beach is on an island or a peninsula. § 61.021(a) -/
  onIslandOrPeninsula : Bool := false
  /-- The State holds title to this ground for a reason other than its lying
  under the tide (that case is `stateOwnedByTide`): a State-owned dry beach.
  Ground owned by a city or county is left `false`: § 61.001(8) says "whether
  publicly or privately owned", so it needs an acquired right like any other. -/
  stateOwned : Bool := false
  /-- Grounds of acquisition proven (by judgment or evidence) over **this
  ground**, not over a neighbouring strip. -/
  established : List Ground := []
  /-- Grounds proven over a strip that lay seaward of this spot, where the
  public beach used to be. -/
  provenSeaward : List Ground := []
  /-- How the line of vegetation moved from that strip to here. -/
  change : Change := .gradual
  /-- A house, fence or other improvement stands on the spot. §§ 61.013(a), 61.018(a) -/
  structureOnIt : Bool := false
  deriving DecidableEq, Repr

/-- What § 61.018(a-1) and (a-3) ask about a house the State would sue to
remove. -/
structure House where
  /-- (a-1)(1): the line of vegetation "moved as a result of a meteorological
  event that occurred before January 1, 2009". -/
  movedByEventBefore2009 : Bool
  /-- (a-1)(2): "located landward of the natural line of vegetation before the
  meteorological event". -/
  wasLandwardBefore : Bool
  /-- (a-1)(3): "a portion of the house continues to be located landward". -/
  partStillLandward : Bool
  /-- (a-1)(4): on a peninsula, in a county within the population bracket the
  subdivision states, that borders the Gulf. The bracket has been changed by
  later acts; which county it picks out is a fact supplied here. -/
  onListedPeninsula : Bool
  /-- (a-3): damaged or destroyed by the event, and the owner failed "to repair
  or rebuild the house before September 1, 2013". -/
  damagedAndNotRebuilt : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- § 61.001(8): "by prescription, dedication, presumption, or has retained a
right by virtue of continuous right in the public since time immemorial". -/
def s61_001_8_grounds : List Ground := [.prescription, .dedication, .presumption, .continuousRight]

/-- § 61.011(a): "by prescription, dedication, or has retained a right by virtue
of continuous right in the public". §§ 61.012 and 61.013(a) say the same. -/
def s61_011a_grounds : List Ground := [.prescription, .dedication, .continuousRight]

/-- § 61.013(c): "by prescription, dedication, or estoppel, or has retained a
right by virtue of continuous right in the public since time immemorial". -/
def s61_013c_grounds : List Ground := [.prescription, .dedication, .estoppel, .continuousRight]

/-- Tex. Const. art. I § 33(a): "by prescription or dedication or has
established and retained a right by virtue of continuous right in the public
under Texas common law". -/
def cn1_33a_grounds : List Ground := [.prescription, .dedication, .continuousRight]

/-- Is any of the proven grounds one the section lists? -/
def reaches (listed proven : List Ground) : Bool := proven.any listed.contains

/-- § 11.012(c): the State owns "all land which is covered by the Gulf of Mexico
... either at low tide or high tide". -/
def stateOwnedByTide (p : Position) : Bool := p == .submerged || p == .wetBeach

/-- "from the line of mean low tide to the line of vegetation". §§ 61.001(8),
61.011(a), 61.020(a) -/
def inBeachArea (s : Spot) : Bool := s.position == .wetBeach || s.position == .dryBeach

/-- What happens to a right proven over ground that lay seaward when the line
of vegetation moves landward. The text does not say. -/
inductive Carry where
  /-- Only what was proven over this very ground counts. -/
  | fixed
  /-- It moves with gradual erosion and accretion, not after an avulsive event
  (Severance). -/
  | gradualOnly
  /-- It moves wherever the line of vegetation goes ("rolling"). -/
  | rolling
  deriving DecidableEq, Repr

/-- The grounds that count over this spot. A beach easement moves with the
beach, so what was proven seaward is carried only to ground that is now between
mean low tide and the line of vegetation, never to upland. -/
def groundsHere (s : Spot) (r : Carry := .gradualOnly) : List Ground :=
  s.established ++
    (match r with
     | .fixed => []
     | .gradualOnly => if inBeachArea s && s.change == .gradual then s.provenSeaward else []
     | .rolling => if inBeachArea s then s.provenSeaward else [])

/-- § 61.021(a): "None of the provisions of this subchapter apply to beaches on
islands or peninsulas that are not accessible by a public road or ferry
facility for as long as the condition exists." `true` means the spot is left
out. -/
def s61_021a (s : Spot) : Bool := s.onIslandOrPeninsula && !s.accessible

/-- § 61.001(8): "'Public beach' means any beach area, whether publicly or
privately owned, extending inland from the line of mean low tide to the line of
vegetation bordering on the Gulf of Mexico to which the public has acquired the
right of use or easement ... This definition does not include a beach that is
not accessible by a public road or public ferry". **A choice:** State-owned
ground in that strip (the wet beach, § 11.012(c), and any State-owned dry
beach) is counted without proof of a listed ground, as §§ 61.011(a) does for
"state-owned beaches" and Severance does for both; the words of § 61.001(8)
itself ask for an acquired right "whether publicly or privately owned". All
other dry beach needs a listed ground. **A choice:** the last sentence is read
by its own words, "a beach that is not accessible by a public road or public
ferry", mainland included (§ 61.013(c) repeats them). The other reading takes
"as provided in Section 61.021" to bring in § 61.021(a)'s limit to islands and
peninsulas; see `CaseLaw.definitionAccess`. -/
def s61_001_8 (s : Spot) (r : Carry := .gradualOnly) : Bool :=
  s.borderingGulf && s.accessible && inBeachArea s &&
    (stateOwnedByTide s.position || s.stateOwned ||
      reaches s61_001_8_grounds (groundsHere s r))

/-- § 61.011(a): the public "shall have the free and unrestricted right of
ingress and egress" to the state-owned beaches, and to the larger area "if the
public has acquired a right of use or easement to or over an area". It does not
use the defined term "public beach": the only access exclusion is
§ 61.021(a)'s. -/
def s61_011a (s : Spot) (r : Carry := .gradualOnly) : Bool :=
  s.borderingGulf && !s61_021a s && inBeachArea s &&
    (stateOwnedByTide s.position || s.stateOwned ||
      reaches s61_011a_grounds (groundsHere s r))

/-- § 61.013(c) read with its qualifier on both branches: the public beach is
ground over which the public has the right. Severance cites § 61.013(a), (c) as
asking for a right "retained" or "proven". -/
def s61_013c_qualified (s : Spot) (r : Carry := .gradualOnly) : Bool :=
  s.borderingGulf && s.accessible &&
    ((inBeachArea s && (stateOwnedByTide s.position || s.stateOwned)) ||
      reaches s61_013c_grounds (groundsHere s r))

/-- § 61.013(c) read by its grammar: "any beach bordering on the Gulf of Mexico
that extends inland from the line of mean low tide to the natural line of
vegetation ..., **or** such larger contiguous area to which the public has
acquired a right". The first branch asks for no right. -/
def s61_013c_literal (s : Spot) (r : Carry := .gradualOnly) : Bool :=
  s.borderingGulf && s.accessible &&
    (inBeachArea s || reaches s61_013c_grounds (groundsHere s r))

/-- § 61.013(a): it "is an offense against the public policy of this state" to
erect an obstruction interfering with the public's right on "any public beach
or any larger area ... if the public has acquired a right of use or easement".
Read with the right required, as in `s61_013c_qualified`. -/
def s61_013a (s : Spot) (r : Carry := .gradualOnly) : Bool :=
  s.structureOnIt && s61_013c_qualified s r

/-- § 61.018(a): a suit "to remove or prevent any improvement, maintenance,
obstruction, barrier, or other encroachment on a public beach". -/
def s61_018a (s : Spot) (r : Carry := .gradualOnly) : Bool :=
  s.structureOnIt && s61_001_8 s r

/-- § 61.018(a-1) (from 1 January 2010, H.B. 770): no suit "to remove a house
from a public beach if" all four of (1)–(4) are true. -/
def s61_018a_1 (h : House) : Bool :=
  h.movedByEventBefore2009 && h.wasLandwardBefore && h.partStillLandward && h.onListedPeninsula

/-- Is a suit to remove this house barred on day `d`? (a-1), unless (a-3)
applies: the damaged house was not repaired or rebuilt before 1 September
2013. -/
def suitBarredOn (d : Day) (h : House) : Bool :=
  date 2010 1 1 ≤ d && s61_018a_1 h && !(date 2013 9 1 ≤ d && h.damagedAndNotRebuilt)

/-- § 61.018(c): "a civil penalty of not less than $50 nor more than $2,000",
each day a separate violation. -/
def s61_018c (penalty : Cents) : Bool := 50_00 ≤ penalty && penalty ≤ 2_000_00

/-- § 61.020(a): "a showing that the area in question is located in the area
from mean low tide to the line of vegetation is prima facie evidence that" the
owner's title does not include the right to keep the public out and that "there
is imposed on the area a common law right or easement in favor of the public".
Prima facie: evidence that can be met, not a conclusion. The subchapter does not
apply to an island or peninsula beach no public road or ferry reaches
(§ 61.021(a)); a mainland beach is not left out for want of one. -/
def s61_020a (s : Spot) : Bool := s.borderingGulf && !s61_021a s && inBeachArea s

/-- § 61.0171(a) (from 1 September 2013): after the line of vegetation is
"obliterated", and "[f]or the duration of the order, the public beach shall
extend to a line 200 feet inland from the line of mean low tide". `none` before
the section existed. No ground of acquisition is asked. It takes no `Spot`:
check `s61_021a` first, since § 61.0171 is in the subchapter that § 61.021(a)
takes unreached island and peninsula beaches out of. -/
def s61_0171a (d : Day) (orderInForce : Bool) (feetFromLowTide : Nat) : Option Bool :=
  if date 2013 9 1 ≤ d then some (orderInForce && feetFromLowTide ≤ 200) else none

/-- Tex. Const. art. I § 33(a) (added 3 November 2009): the constitutional
"public beach", the state-owned beach and the larger area over which the public
has a right. -/
def cn1_33a (s : Spot) (r : Carry := .gradualOnly) : Bool :=
  s.borderingGulf && inBeachArea s &&
    (stateOwnedByTide s.position || reaches cn1_33a_grounds (groundsHere s r))

/-! ## 3. The text on a date

§ 61.001(8) has read as above since 7 June 1991 (H.B. 2623 and H.B. 3459 (2013)
added subdivisions (4-a) and (7-a) and left (8) alone). § 61.011(a),
§ 61.013 and the two presumptions of § 61.020(a) have not changed in substance
since then; later amendments of § 61.011 are to subsection (d), and H.B. 2819
(2007) added "or administrative proceeding" to § 61.020(a) and subsection (b).
H.B. 3461 (2009) added § 61.021(c). -/

/-- § 61.001(8) as in force on day `d`. -/
def publicBeachOn (d : Day) (s : Spot) (r : Carry := .gradualOnly) : Option Bool :=
  if date 1991 6 7 ≤ d then some (s61_001_8 s r) else none

/-- Whether a suit to remove the structure lies on day `d` (§ 61.018(a)). Give
`house` when the structure is a house: (a-1) may then bar the suit. An order
suspending suits under § 61.0185 is not modelled. -/
def removableOn (d : Day) (s : Spot) (r : Carry := .gradualOnly)
    (house : Option House := none) : Option Bool :=
  if date 1991 6 7 ≤ d then some (s61_018a s r && !(house.any (suitBarredOn d))) else none

/-- Sections the dated rules account for. -/
def versioned : List (Code × String) :=
  [(.NR, "61.001"), (.NR, "61.011"), (.NR, "61.013"), (.NR, "61.018"), (.NR, "61.020"),
   (.NR, "61.021"), (.NR, "61.0171")]

/-- Every section read for this file. -/
def cites : List (Code × String) :=
  [(.NR, "61.001"), (.NR, "61.011"), (.NR, "61.012"), (.NR, "61.013"), (.NR, "61.018"),
   (.NR, "61.020"), (.NR, "61.021"), (.NR, "61.0171"), (.NR, "61.016"), (.NR, "61.017"),
   (.NR, "61.0183"), (.NR, "61.0185"), (.NR, "61.025"), (.NR, "11.012"), (.CN, "1.33")]

#guard citesExist cites

/-! ## 4. Statements and proofs -/

/-- Dry beach behind a strip on which the public had an easement, after a storm. -/
def afterStorm : Spot :=
  { position := .dryBeach, provenSeaward := [.prescription], change := .avulsive,
    structureOnIt := true }

/-- **The three readings part on exactly this.** After an avulsive change the
ground is public only if the easement "rolls". -/
theorem readings_differ_after_a_storm :
    s61_001_8 afterStorm .fixed = false ∧ s61_001_8 afterStorm .gradualOnly = false ∧
    s61_001_8 afterStorm .rolling = true := by decide

/-- After gradual erosion the adopted reading and the rolling one agree. -/
theorem gradual_carries (s : Spot) (h : s.change = .gradual) :
    groundsHere s .gradualOnly = groundsHere s .rolling := by
  simp [groundsHere, h]

/-- No reading carries a beach easement onto ground landward of the line of
vegetation. -/
theorem nothing_carried_to_upland (s : Spot) (r : Carry) (h : s.position = .upland) :
    groundsHere s r = s.established := by
  cases r <;> simp [groundsHere, inBeachArea, h]

/-- A right proven over this very ground is not lost by any reading. -/
theorem proven_here_counts (s : Spot) (r : Carry) (g : Ground) (h : g ∈ s.established) :
    g ∈ groundsHere s r := by
  simp only [groundsHere, List.mem_append]
  exact Or.inl h

/-- **The statute's lists differ.** A right by presumption alone makes a public
beach under § 61.001(8) but not under §§ 61.011(a), 61.013(c) or art. I § 33(a);
a right by estoppel alone only under § 61.013(c). -/
theorem the_lists_differ :
    let p : Spot := { position := .dryBeach, established := [.presumption] }
    let e : Spot := { position := .dryBeach, established := [.estoppel] }
    (s61_001_8 p = true ∧ s61_011a p = false ∧ s61_013c_qualified p = false ∧ cn1_33a p = false) ∧
    (s61_001_8 e = false ∧ s61_011a e = false ∧ s61_013c_qualified e = true ∧ cn1_33a e = false) := by
  decide

/-- **§ 61.013(c) read by its grammar reaches private dry beach with no right
proven**, which the other definitions do not. -/
theorem c013_literal_needs_no_right :
    let s : Spot := { position := .dryBeach }
    s61_013c_literal s = true ∧ s61_013c_qualified s = false ∧ s61_001_8 s = false := by decide

/-- **The presumption of § 61.020(a) applies to ground that is not yet shown to
be a public beach.** -/
theorem presumption_without_proof :
    s61_020a afterStorm = true ∧ s61_001_8 afterStorm = false := by decide

/-- **A mainland beach no public road or ferry reaches.** § 61.021(a) does not
touch it, so the prima facie evidence of § 61.020(a) arises and a proven
easement gives the right of § 61.011(a); by the words of §§ 61.001(8) and
61.013(c) it is still not a "public beach". -/
theorem mainland_without_road :
    let s : Spot := { position := .dryBeach, accessible := false, established := [.prescription] }
    s61_020a s = true ∧ s61_011a s = true ∧
    s61_001_8 s = false ∧ s61_013c_qualified s = false := by decide

/-- **§ 61.0171(a), added after Severance, puts the first 200 feet from low tide
in the public beach for the length of an order, asking for no proven right.**
Whether that may be done consistently with Severance is not answered by the
text. -/
theorem order_asks_no_ground :
    s61_0171a (date 2014 1 1) true 150 = some true ∧
    s61_0171a (date 2014 1 1) true 201 = some false ∧
    s61_0171a (date 2012 3 30) true 150 = none := by decide

/-- Upland is not public beach under § 61.001(8), whatever was proven seaward. -/
theorem upland_is_not_beach (s : Spot) (r : Carry) (h : s.position = .upland) :
    s61_001_8 s r = false := by
  simp [s61_001_8, inBeachArea, h]

-- The State's wet beach is public with nothing proven.
example : s61_001_8 { position := .wetBeach } = true := by decide
-- Submerged land is not "beach ... inland from the line of mean low tide".
example : s61_013c_qualified { position := .submerged } = false := by decide
-- An island beach no road or ferry reaches is outside the definition and the subchapter.
example :
    let s : Spot := { position := .wetBeach, accessible := false, onIslandOrPeninsula := true }
    s61_001_8 s = false ∧ s61_011a s = false ∧ s61_020a s = false := by decide
-- § 61.021(a) is for islands and peninsulas only, and only while nothing reaches them.
example : s61_020a { position := .dryBeach, accessible := false } = true ∧
    s61_020a { position := .dryBeach, onIslandOrPeninsula := true } = true := by decide
-- A house (a-1) protects: no suit from 2010, unless it was damaged and not rebuilt by 1 September 2013.
example :
    let s : Spot := { position := .dryBeach, established := [.prescription], structureOnIt := true }
    let h : House := { movedByEventBefore2009 := true, wasLandwardBefore := true,
                       partStillLandward := true, onListedPeninsula := true }
    removableOn (date 2009 12 31) s .gradualOnly (some h) = some true ∧
    removableOn (date 2012 1 1) s .gradualOnly (some h) = some false ∧
    removableOn (date 2014 1 1) s .gradualOnly (some { h with damagedAndNotRebuilt := true })
      = some true ∧
    removableOn (date 2012 1 1) s .gradualOnly (some { h with onListedPeninsula := false })
      = some true := by decide
-- A civil penalty of $2,000 is within § 61.018(c); $2,001 and $49 are not.
example : s61_018c 2_000_00 = true ∧ s61_018c 2_001_00 = false ∧ s61_018c 49_00 = false := by decide

namespace CaseLaw

/-- `groundsHere` (and so `s61_001_8`, `publicBeachOn`, `removableOn`); compare
`readings_differ_after_a_storm`. -/
def rollingEasement : OpenQuestion where
  sections := [(.NR, "61.001"), (.NR, "61.011")]
  question := "Does a public beach easement proven over one strip move onto ground not \
    previously burdened when the line of vegetation moves landward?"
  assumed := "Only with gradual erosion or accretion; not after an avulsive event, when a right \
    over the new dry beach must be proven (`Carry.gradualOnly`)."

/-- `s61_013c_qualified`, `s61_013a`; compare `s61_013c_literal`,
`c013_literal_needs_no_right`. -/
def c013Qualifier : OpenQuestion where
  sections := [(.NR, "61.013"), (.NR, "61.0183")]
  question := "In § 61.013(c), does 'to which the public has acquired a right' qualify the whole \
    definition of 'public beach', or only the 'larger contiguous area'?"
  assumed := "The whole definition: a right must have been acquired (`s61_013c_qualified`)."

/-- `s61_020a`, `presumption_without_proof`. -/
def presumptionEffect : OpenQuestion where
  sections := [(.NR, "61.020")]
  question := "May the prima facie evidence of § 61.020(a) by itself support a public easement \
    over privately owned dry beach where no prescription, dedication or custom is proven, and is \
    the presumption constitutional? Severance says its constitutionality was not before it."
  assumed := "No: a public beach needs a listed ground (`s61_001_8`); `s61_020a` is evidence only."

/-- `s61_0171a`. -/
def lineOrder : OpenQuestion where
  sections := [(.NR, "61.0171"), (.NR, "61.016")]
  question := "May an order under § 61.0171(a) put privately owned ground over which no right is \
    proven in the public beach, given Severance?"
  assumed := "The text is read as written (`s61_0171a`); nothing here says it is enforceable."

/-- `s61_001_8`, `s61_013c_qualified`; compare `s61_021a`,
`mainland_without_road`. -/
def definitionAccess : OpenQuestion where
  sections := [(.NR, "61.001"), (.NR, "61.013"), (.NR, "61.021")]
  question := "Do §§ 61.001(8) and 61.013(c), in leaving out 'a beach that is not accessible by \
    a public road or public ferry as provided in Section 61.021', leave out every such beach, or \
    only those on islands or peninsulas, which are all § 61.021(a) names?"
  assumed := "Every such beach, by the definitions' own words (`s61_001_8`, \
    `s61_013c_qualified`); §§ 61.011(a) and 61.020(a) lose only the island and peninsula beaches \
    of § 61.021(a)."

def rollingEasement_ruling : Ruling rollingEasement where
  citation := "Severance v. Patterson, 370 S.W.3d 705 (Tex. 2012) (on rehearing; certified \
    questions)"
  opinion := 5110067
  court := .highest
  words := "Easements for public use of private dry beach property change size and shape \
    along with the gradual and imperceptible erosion or accretion ... in the coastal landscape. \
    But, avulsive events such as storms and hurricanes that drastically alter pre-existing \
    littoral boundaries do not have the effect of allowing a public use easement to migrate \
    onto previously unencumbered property."
  holding := "Only with gradual movement. A public easement over private dry beach follows the \
    vegetation line as it moves by gradual erosion or accretion. After an avulsive event it does \
    not move onto previously unencumbered ground; the State must prove a new easement there."
  changed := false
  currency := "Since the 2012 opinion § 61.001 has been amended only by H.B. 2623 and H.B. 3459 \
    (2013), which left subdivision (8) alone, and § 61.011 by later acts that left subsection \
    (a) alone. The answer is one of common law. The opinion noted Tex. Const. art. I, § 33 \
    (2009) as not at issue in the case."
theorem c013Qualifier_settled : Settled c013Qualifier := sorry
theorem presumptionEffect_settled : Settled presumptionEffect := sorry
theorem lineOrder_settled : Settled lineOrder := sorry
theorem definitionAccess_settled : Settled definitionAccess := sorry

end CaseLaw

end TxLaw.Rules.NR.OpenBeaches
