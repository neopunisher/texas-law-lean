import TxLaw.Rules.Core
import TxLaw.Rules.TX.PropertyTaxProtestDeadline

/-!
# Tax Code §§ 6.01, 23.51, 33.07, 33.47 and 41.45: appraisal districts, open-space land, collection penalties, tax records and protest hearings

Written from the official text as downloaded (current through the 89th
Legislature): the facts asked about, the text clause by clause, what follows.

Modelled:

* § 6.01(a)–(c), with § 6.02(a): one appraisal district a county, what it appraises.
* § 23.51(1)–(7): qualified open-space land, agricultural use (bees, logs and
  posts, the government-program proviso), categories, net to land, income
  capitalization (with the rate of § 23.53 and the market-value ceiling of
  § 23.52(a)), exotic animals and the three kinds of wildlife management. The
  disease-or-pest sentences of (4) apply only to tax years beginning on or after
  January 1, 2024 (H.B. 260, 88th Leg., § 2).
* § 33.07(a)–(d): the 20 percent collection penalty's conditions, ceiling, lien,
  notice window and bar on attorney's fees (§§ 6.30(c), (e), 33.48(a)(5)), with
  the outside bars of §§ 33.06(d), 33.065(g) and 33.11(e)(2).
* § 33.47(a)–(c), with § 31.075(b): what is prima facie evidence of what.
* § 41.45(a)–(o): scheduling, appearance, remote hearings, panels, postponement,
  new hearing, good cause, suit to compel, exchange of material, affidavits.
  (b-1) is dated: H.B. 1533 (89th Leg., §§ 6, 13) moved the deadline of an owner
  without an agent from the 10th to the 5th day, only for protests whose notice
  is filed on or after September 1, 2025.

§ 1.06 (a last day on a weekend or holiday) is applied to the notice of protest
behind § 41.45(a) (through that block's `hearingOn`), the 90th day of
§ 41.45(a), the counted-back days of (b-1) and (b-4)(2), the fourth day of (e-1),
and in § 33.07 to the last day to pay (also after a deferral or abatement) and
the last day for the notice. Its clause for a day the collector's office is
closed (H.B. 1392, from January 1, 2026) is applied only to payments.

Not modelled: § 6.02(b) (consolidated districts) and the rest of chapter 6;
§ 23.51(8) (terms borrowed from Parks and Wildlife Code § 83.011, taken as
findings); eligibility and procedure outside the definitions (§§ 23.54–23.57,
including the city-limits and foreign-owner bars of § 23.56) and the wildlife
standards of § 23.521; the comptroller's manuals; how a disease or pest changes
net income (the text only says to consider it); § 33.08 and § 33.11's own
penalty; waiver (§ 33.011), the military deferral of § 31.02(b) and delivery
rules (§ 1.07); the defenses to a tax suit; § 41.45(p) (rulemaking) and the
comptroller's form in (k); the hearing notice (§ 41.46) and hearing procedure
(§§ 41.66–41.67); older texts of §§ 23.51, 33.07 and 33.47, and § 41.45(b-1)
before 2022. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TX.AppraisalDistrictsAndDelinquentCollection

/-- A Saturday, Sunday or legal holiday: the days § 1.06(1)(A) names. -/
def off (holiday : Holidays) : Day → Bool := fun d => isWeekend d || holiday d

/-- § 1.06: "the act is performed on the next regular business day". -/
def lastDay (holiday : Holidays) (d : Day) : Day := d.rollPast (off holiday)

/-- § 1.06(1)(B): "in the case of a payment of taxes imposed by a taxing unit, a
day on which the office of the collector for the taxing unit is closed", beside
the days of (A). H.B. 1392 added it from January 1, 2026, so an earlier closure
does not count. -/
def payClosed (holiday officeClosed : Holidays) : Day → Bool :=
  fun d => off holiday d || (decide (date 2026 1 1 ≤ d) && officeClosed d)

/-- § 1.06 for a payment of taxes. -/
def lastPayDay (holiday officeClosed : Holidays) (d : Day) : Day :=
  d.rollPast (payClosed holiday officeClosed)

/-! ## 1. § 6.01: appraisal districts -/

/-- A county, by name. -/
abbrev County := String

/-- An appraisal district. § 6.02(a): its boundaries "are the same as the
county's boundaries", so the county identifies it. -/
structure AppraisalDistrict where
  county : County
  deriving DecidableEq, Repr

/-- § 6.01(a): "An appraisal district is established in each county." -/
def s601_a (c : County) : AppraisalDistrict := ⟨c⟩

/-- One taxing unit's reach to one property. -/
structure Levy where
  /-- The county the property is in. -/
  county : County
  /-- The taxing unit "imposes ad valorem taxes on property" here. -/
  imposesAdValorem : Bool := true
  deriving DecidableEq, Repr

/-- § 6.01(b): "The district is responsible for appraising property in the
district for ad valorem tax purposes of each taxing unit that imposes ad
valorem taxes on property in the district." -/
def s601_b (d : AppraisalDistrict) (l : Levy) : Bool :=
  decide (l.county = d.county) && l.imposesAdValorem

/-- What kind of body a district is. -/
inductive Status where
  | politicalSubdivision
  deriving DecidableEq, Repr

/-- § 6.01(c): "An appraisal district is a political subdivision of the state." -/
def s601_c (_ : AppraisalDistrict) : Status := .politicalSubdivision

#guard s601_b (s601_a "Harris") { county := "Harris" }
#guard !s601_b (s601_a "Harris") { county := "Travis" }
#guard !s601_b (s601_a "Harris") { county := "Harris", imposesAdValorem := false }
example : s601_c (s601_a "Loving") = .politicalSubdivision := rfl

/-- Every levied property has one responsible district, and only one. -/
theorem one_district (l : Levy) (h : l.imposesAdValorem = true) :
    s601_b (s601_a l.county) l = true ∧ ∀ d, s601_b d l = true → d = s601_a l.county := by
  refine ⟨by simp [s601_b, s601_a, h], fun d hd => ?_⟩
  obtain ⟨c⟩ := d
  simp [s601_b, h] at hd
  simp [s601_a, hd]

/-- A unit with property in two counties is served by two districts, each for
the property inside it. -/
theorem straddling_unit_two_districts :
    s601_b (s601_a "Harris") { county := "Harris" } = true ∧
    s601_b (s601_a "Fort Bend") { county := "Fort Bend" } = true ∧
    s601_b (s601_a "Harris") { county := "Fort Bend" } = false := by decide

/-! ## 2. § 23.51: open-space land -/

/-! ### (6) exotic animals -/

/-- The kinds (6) lists by name. -/
inductive AnimalKind where
  | axisDeer | nilgaAntelope | redSheep | otherClovenHoofedRuminant
  /-- "exotic fowl as defined by Section 142.001, Agriculture Code" -/
  | exoticFowl
  | other
  deriving DecidableEq, Repr

structure Animal where
  indigenous : Bool
  /-- A species of game. -/
  game : Bool := false
  kind : AnimalKind := .other
  deriving DecidableEq, Repr

/-- (6): "a species of game not indigenous to this state, including axis deer,
nilga antelope, red sheep, other cloven-hoofed ruminant mammals, or exotic
fowl".

A choice: each listed kind, "other cloven-hoofed ruminant mammals" among them,
counts when not indigenous without a separate finding that it is game, since
"including" is a term of enlargement (Gov't Code § 311.005(13), applied by Tax
Code § 1.03). On this reading a domestic goat is an exotic animal
(`CaseLaw.exoticRuminantGame`). -/
def s6 (a : Animal) : Bool := !a.indigenous && (a.game || a.kind != .other)

#guard s6 { indigenous := false, kind := .axisDeer }
#guard s6 { indigenous := false, game := true }
#guard !s6 { indigenous := true, game := true, kind := .otherClovenHoofedRuminant }
#guard !s6 { indigenous := false }
-- The choice's far end: a goat, not indigenous and not game.
#guard s6 { indigenous := false, kind := .otherClovenHoofedRuminant }

/-! ### (7) wildlife management -/

/-- (7)(A)(i)–(vii): the seven ways. -/
inductive Way where
  | habitatControl | erosionControl | predatorControl | supplementalWater
  | supplementalFood | shelters | census
  deriving DecidableEq, Repr

def allWays : List Way :=
  [.habitatControl, .erosionControl, .predatorControl, .supplementalWater,
   .supplementalFood, .shelters, .census]

/-- How the land was appraised "at the time the wildlife-management use began". -/
inductive PriorAppraisal where
  /-- qualified open-space land (subchapter D) -/
  | openSpace
  /-- qualified timber land (subchapter E) -/
  | timber
  | neither
  deriving DecidableEq, Repr

/-- "a sustaining breeding, migrating, or wintering population" -/
inductive Population where
  | breeding | migrating | wintering
  deriving DecidableEq, Repr

/-- The facts (7)(A) asks about. -/
structure Propagation where
  activelyUsing : Bool := true
  prior : PriorAppraisal
  ways : List Way
  /-- The sustaining population the use propagates; `none` if none. -/
  sustaining : Option Population := some .breeding
  indigenousWildAnimals : Bool := true
  /-- "for human use, including food, medicine, or recreation" -/
  forHumanUse : Bool := true
  deriving DecidableEq, Repr

/-- How many of the seven ways are in use; repeats do not count twice. -/
def waysUsed (ws : List Way) : Nat := (allWays.filter fun w => ws.contains w).length

/-- (7)(A): land appraised as open-space or timber land when the use began,
actively used "in at least three of the following ways". -/
def s7_A (p : Propagation) : Bool :=
  p.activelyUsing && p.prior != .neither && decide (3 ≤ waysUsed p.ways)
    && p.sustaining.isSome && p.indigenousWildAnimals && p.forHumanUse

/-- The facts (7)(B) asks about. -/
structure Endangered where
  activelyUsing : Bool := true
  /-- "to protect federally listed endangered species" -/
  protectsListedSpecies : Bool
  federalPermit : Bool
  /-- (B)(i): "included in a habitat preserve" -/
  inHabitatPreserve : Bool := false
  /-- (B)(i): "subject to a conservation easement created under Chapter 183" -/
  conservationEasement : Bool := false
  /-- (B)(ii): "part of a conservation development under a federally approved
  habitat conservation plan that restricts the use of the land" -/
  inApprovedRestrictingPlan : Bool := false
  deriving DecidableEq, Repr

/-- (7)(B): (i) needs both the preserve and the easement; (ii) is the other route. -/
def s7_B (e : Endangered) : Bool :=
  e.activelyUsing && e.protectsListedSpecies && e.federalPermit
    && ((e.inHabitatPreserve && e.conservationEasement) || e.inApprovedRestrictingPlan)

/-- The statutes (7)(C) names. -/
inductive DamageStatute where
  /-- Comprehensive Environmental Response, Compensation, and Liability Act of 1980 -/
  | cercla
  | oilPollutionAct
  | waterPollutionControlAct
  /-- Chapter 40, Natural Resources Code -/
  | naturalResourcesCode40
  | other
  deriving DecidableEq, Repr

structure Restoration where
  activelyUsing : Bool := true
  /-- A "conservation or restoration project to provide compensation for natural
  resource damages" under this law; `none` if not such a project. -/
  compensationUnder : Option DamageStatute
  deriving DecidableEq, Repr

/-- (7)(C). -/
def s7_C (r : Restoration) : Bool :=
  r.activelyUsing && r.compensationUnder.any (· != .other)

/-- The wildlife facts about a tract, under whichever paragraph is claimed. -/
structure Wildlife where
  a : Option Propagation := none
  b : Option Endangered := none
  c : Option Restoration := none
  deriving DecidableEq, Repr

/-- (7)(B) or (C), which (1)'s last sentence singles out. -/
def s7_BorC (w : Wildlife) : Bool := w.b.any s7_B || w.c.any s7_C

/-- (7): (A), (B) "or" (C). -/
def wildlifeManagement (w : Wildlife) : Bool := w.a.any s7_A || s7_BorC w

#guard s7_A { prior := .openSpace, ways := [.habitatControl, .predatorControl, .census] }
#guard s7_A { prior := .timber, ways := [.shelters, .supplementalFood, .supplementalWater] }
#guard !s7_A { prior := .openSpace, ways := [.census, .census, .shelters] }
#guard !s7_A { prior := .neither, ways := allWays }
#guard s7_B { protectsListedSpecies := true, federalPermit := true, inHabitatPreserve := true,
              conservationEasement := true }
#guard !s7_B { protectsListedSpecies := true, federalPermit := true, inHabitatPreserve := true }
#guard s7_B { protectsListedSpecies := true, federalPermit := true, inApprovedRestrictingPlan := true }
#guard s7_C { compensationUnder := some .oilPollutionAct }
#guard !s7_C { compensationUnder := some .other }
#guard wildlifeManagement { c := some { compensationUnder := some .cercla } }
#guard !wildlifeManagement {}

/-! ### (2) agricultural use -/

/-- Why exotic animals are raised or kept. -/
inductive ExoticPurpose where
  | humanFood
  /-- "fiber, leather, pelts, or other tangible products", with whether the
  product has "a commercial value" -/
  | tangibleProducts (commercialValue : Bool)
  /-- Anything else, such as viewing or hunting. -/
  | otherPurpose
  deriving DecidableEq, Repr

/-- Why bees are raised or kept. -/
inductive BeePurpose where
  | pollination | humanFood
  | tangibleProducts (commercialValue : Bool)
  | otherPurpose
  deriving DecidableEq, Repr

/-- What the land is used for. -/
inductive Activity where
  | cultivatingSoil
  /-- "producing crops for human food, animal feed, or planting seed or for the
  production of fibers" -/
  | producingCrops
  /-- "floriculture, viticulture, and horticulture" -/
  | floricultureViticultureHorticulture
  | raisingLivestock
  | raisingExotic (animal : Animal) (purpose : ExoticPurpose)
  /-- "planting cover crops or leaving land idle for the purpose of participating
  in a governmental program" -/
  | governmentProgram (residential inconsistentPurpose : Bool)
  /-- cover crops or idle "in conjunction with normal crop or livestock rotation procedure" -/
  | rotation
  /-- logs and posts for fences, pens, barns "or other agricultural improvements" -/
  | logsAndPosts (forAdjacentImprovements adjacentIsQualified sameOwner adjacentDifferentUse : Bool)
  | wildlife (w : Wildlife)
  /-- Bees; the land used, in hundredths of an acre. -/
  | bees (purpose : BeePurpose) (hundredthAcres : Nat)
  /-- Not named: (2) "includes but is not limited to" the listed activities. -/
  | unlisted (foundAgricultural : Bool)
  deriving DecidableEq, Repr

/-- The bee clause: "provided that the land used is not less than 5 or more than
20 acres". Both ends are in. -/
def beeAcreage (hundredthAcres : Nat) : Bool := decide (500 ≤ hundredthAcres ∧ hundredthAcres ≤ 2000)

/-- (2): "Agricultural use". The residential proviso sits inside the
government-program clause and does not reach the rotation clause.

A choice: bees kept on less than 5 or more than 20 acres are not agricultural
use, although the list is "not limited to" what it names (see
`CaseLaw.beesOutsideAcreage`). -/
def s2 : Activity → Bool
  | .cultivatingSoil | .producingCrops | .floricultureViticultureHorticulture
  | .raisingLivestock | .rotation => true
  | .raisingExotic animal purpose =>
    s6 animal && (match purpose with
      | .humanFood => true
      | .tangibleProducts value => value
      | .otherPurpose => false)
  | .governmentProgram residential inconsistent => !residential && !inconsistent
  | .logsAndPosts forAdjacent qualified sameOwner different =>
    forAdjacent && qualified && sameOwner && different
  | .wildlife w => wildlifeManagement w
  | .bees purpose acres =>
    beeAcreage acres && (match purpose with
      | .pollination | .humanFood => true
      | .tangibleProducts value => value
      | .otherPurpose => false)
  | .unlisted found => found

#guard s2 .cultivatingSoil && s2 .raisingLivestock && s2 .rotation
#guard s2 (.raisingExotic { indigenous := false, kind := .axisDeer } .humanFood)
#guard !s2 (.raisingExotic { indigenous := false, kind := .axisDeer } .otherPurpose)
#guard s2 (.governmentProgram false false) && !s2 (.governmentProgram true false)
#guard s2 (.logsAndPosts true true true true) && !s2 (.logsAndPosts true true false true)
#guard s2 (.bees .pollination 500) && s2 (.bees .humanFood 2000)
#guard !s2 (.bees .pollination 499) && !s2 (.bees .pollination 2001)
#guard !s2 (.unlisted false) && s2 (.unlisted true)

/-! ### (1) qualified open-space land -/

/-- The principal current use of the land. -/
inductive CurrentUse where
  /-- One of the activities (2) is asked about. -/
  | devotedTo (activity : Activity)
  /-- "used principally as an ecological laboratory by a public or private college or university" -/
  | collegeLaboratory
  | otherUse
  deriving DecidableEq, Repr

/-- The principal use in one preceding year. -/
inductive YearUse where
  | agricultural | timberOrForest | collegeLaboratory | otherUse
  deriving DecidableEq, Repr

structure Land where
  current : CurrentUse
  /-- "to the degree of intensity generally accepted in the area" -/
  acceptedIntensity : Bool := true
  /-- The preceding years, the latest first. Only seven count. -/
  history : List YearUse := []
  deriving DecidableEq, Repr

/-- Years of agricultural use or timber production among "the preceding seven". -/
def agOrTimberYears (h : List YearUse) : Nat :=
  ((h.take 7).filter fun y => y == .agricultural || y == .timberOrForest).length

/-- Years as a college's ecological laboratory among "the preceding seven". -/
def laboratoryYears (h : List YearUse) : Nat :=
  ((h.take 7).filter (· == .collegeLaboratory)).length

/-- (1), first sentence, first route: currently devoted principally to
agricultural use at the accepted intensity, and so devoted (or to timber) for
"five of the preceding seven years".

A choice: agricultural years and timber years add together (see
`CaseLaw.mixedYears`). -/
def s1_agricultural (l : Land) : Bool :=
  match l.current with
  | .devotedTo a => s2 a && l.acceptedIntensity && decide (5 ≤ agOrTimberYears l.history)
  | _ => false

/-- (1), first sentence, second route: a college ecological laboratory, with the
same use for five of seven years. No intensity test is stated. -/
def s1_laboratory (l : Land) : Bool :=
  l.current == .collegeLaboratory && decide (5 ≤ laboratoryYears l.history)

/-- (1), last sentence: "Notwithstanding the other provisions of this
subdivision", current principal wildlife management "as defined by Subdivision
(7)(B) or (C)" at the accepted intensity qualifies "regardless of the manner in
which the land was used in any preceding year". (7)(A) is not named. -/
def s1_wildlife (l : Land) : Bool :=
  match l.current with
  | .devotedTo (.wildlife w) => s7_BorC w && l.acceptedIntensity
  | _ => false

/-- (1): "Qualified open-space land". -/
def s1 (l : Land) : Bool := s1_agricultural l || s1_laboratory l || s1_wildlife l

/-- What may stand on or in the land. -/
inductive Appurtenance where
  | privateRoad | dam | reservoir | waterWell | canal | ditch | terrace
  /-- "other reshapings of the soil" -/
  | soilReshaping
  | fence | riparianWaterRight
  | other
  deriving DecidableEq, Repr

/-- (1): "appurtenances to the land means" the listed things. -/
def s1_appurtenance (x : Appurtenance) : Bool := x != .other

/-- (1): "Qualified open-space land includes all appurtenances to the land." -/
def s1_includes (l : Land) (x : Appurtenance) : Bool := s1 l && s1_appurtenance x

def fiveAg : List YearUse :=
  [.agricultural, .agricultural, .agricultural, .agricultural, .agricultural]

#guard s1 { current := .devotedTo .raisingLivestock, history := fiveAg }
#guard !s1 { current := .devotedTo .raisingLivestock, history := fiveAg.drop 1 }
#guard !s1 { current := .devotedTo .raisingLivestock, acceptedIntensity := false, history := fiveAg }
#guard !s1 { current := .otherUse, history := fiveAg }
-- Five of the last eight, but only four of the last seven.
#guard !s1 { current := .devotedTo .rotation,
             history := [.otherUse, .otherUse, .otherUse] ++ fiveAg }
#guard s1 { current := .collegeLaboratory, history := List.replicate 5 .collegeLaboratory }
#guard !s1 { current := .collegeLaboratory, history := fiveAg }
#guard s1 { current := .devotedTo (.wildlife { c := some { compensationUnder := some .cercla } }) }
#guard s1_includes { current := .devotedTo .raisingLivestock, history := fiveAg } .fence
#guard !s1_includes { current := .devotedTo .raisingLivestock, history := fiveAg } .other

/-- Land under (7)(B) or (C) needs no history. -/
theorem wildlife_BC_needs_no_history (w : Wildlife) (h : List YearUse) (hw : s7_BorC w = true) :
    s1 { current := .devotedTo (.wildlife w), history := h } = true := by
  simp [s1, s1_wildlife, hw]

/-- Land under (7)(A) alone is on the ordinary route: without five of seven
years it does not qualify, however many ways it is managed. -/
theorem wildlife_A_needs_history (w : Wildlife) (h : List YearUse) (hw : s7_BorC w = false)
    (hh : agOrTimberYears h < 5) :
    s1 { current := .devotedTo (.wildlife w), history := h } = false := by
  simp [s1, s1_agricultural, s1_laboratory, s1_wildlife, hw]
  omega

/-- Years before the preceding seven change nothing. -/
theorem only_seven_years (c : CurrentUse) (i : Bool) (h : List YearUse) :
    s1 { current := c, acceptedIntensity := i, history := h } =
      s1 { current := c, acceptedIntensity := i, history := h.take 7 } := by
  simp only [s1, s1_agricultural, s1_laboratory, s1_wildlife, agOrTimberYears, laboratoryYears,
    List.take_take, Nat.min_self]
  rfl

/-! ### (3) categories -/

inductive Category where
  | irrigatedCropland | dryCropland | improvedPasture | nativePasture | orchard | waste
  /-- "The chief appraiser may establish additional categories." -/
  | additional (name : String)
  deriving DecidableEq, Repr

/-- The six the chief appraiser "shall distinguish between". -/
def requiredCategories : List Category :=
  [.irrigatedCropland, .dryCropland, .improvedPasture, .nativePasture, .orchard, .waste]

/-- (3): a district's classification distinguishes all six. -/
def s3 (used : List Category) : Bool := requiredCategories.all fun c => used.contains c

/-- § 23.52(g): wildlife land keeps "the category of the land ... before the
wildlife-management use began". -/
def categoryFor (underSubdivision7 : Bool) (before now : Category) : Category :=
  if underSubdivision7 then before else now

#guard s3 requiredCategories && s3 (requiredCategories ++ [.additional "hay meadow"])
#guard !s3 (requiredCategories.drop 1)
#guard categoryFor true .nativePasture .waste == .nativePasture
#guard categoryFor false .nativePasture .waste == .waste

/-! ### (4) net to land, (5) income capitalization -/

/-- (4): the years of "the five-year period preceding the year before the
appraisal". For a 2026 appraisal, 2020 through 2024. -/
def s4_years (appraisalYear : Nat) : List Nat :=
  [appraisalYear - 6, appraisalYear - 5, appraisalYear - 4, appraisalYear - 3, appraisalYear - 2]

#guard s4_years 2026 == [2020, 2021, 2022, 2023, 2024]

/-- One year of the period, in cents. -/
structure YearIncome where
  /-- Income "due to the owner of the land" under the lease typical in the area. -/
  ownerLease : Cents
  /-- "all expenses directly attributable to the agricultural use of the land by the owner" -/
  agExpenses : Cents := 0
  /-- The "reasonable deduction" for depletion of underground water. -/
  waterDepletion : Cents := 0
  /-- "income received from hunting or recreational leases" -/
  huntingLease : Cents := 0
  deriving DecidableEq, Repr

/-- (4): one year's net. Hunting income counts, except that for land that
"qualifies under Subdivision (7)" the chief appraiser "may not consider" it. -/
def s4_year (underSubdivision7 : Bool) (y : YearIncome) : Int :=
  (y.ownerLease : Int) - y.agExpenses - y.waterDepletion
    + (if underSubdivision7 then 0 else (y.huntingLease : Int))

/-- (4): "Net to land" is "the average annual net income" over the five years,
`income` giving each year's figures.

A choice: fractions of a cent are rounded down (see `CaseLaw.netToLandRounding`). -/
def s4 (underSubdivision7 : Bool) (appraisalYear : Nat) (income : Nat → YearIncome) : Int :=
  ((s4_years appraisalYear).map fun y => s4_year underSubdivision7 (income y)).sum / 5

/-- (4), disease or pest area: the chief appraiser "shall take into
consideration" its effect for land "located in or adjacent to" one. H.B. 260
§ 2: only for "a tax year that begins on or after" January 1, 2024. -/
def s4_mustConsiderDisease (taxYear : Nat) (inOrAdjacent : Bool) : Bool :=
  decide (2024 ≤ taxYear) && inOrAdjacent

/-- § 23.53: "10 percent or the interest rate specified by the Farm Credit Bank
of Texas ... plus 2-1/2 percentage points, whichever percentage is greater", in
basis points. -/
def capitalizationRate (farmCreditBp : Nat) : Nat := max 1000 (farmCreditBp + 250)

/-- (5): "dividing net to land by the capitalization rate". A net at or below
zero gives a value of zero (the same rounding question). -/
def s5 (netToLand : Int) (rateBp : Nat) : Cents := (netToLand * 10000 / rateBp).toNat

/-- § 23.52(a): the value so determined "may not exceed the market value". -/
def appraisedValue (netToLand : Int) (farmCreditBp : Nat) (marketValue : Cents) : Cents :=
  min (s5 netToLand (capitalizationRate farmCreditBp)) marketValue

def steady : Nat → YearIncome := fun _ =>
  { ownerLease := 3000_00, agExpenses := 500_00, waterDepletion := 100_00, huntingLease := 600_00 }

#guard s4 false 2026 steady == 3000_00 && s4 true 2026 steady == 2400_00
#guard capitalizationRate 500 == 1000 && capitalizationRate 900 == 1150
#guard s5 3000_00 1000 == 30_000_00
#guard appraisedValue 3000_00 500 50_000_00 == 30_000_00
#guard appraisedValue 3000_00 500 20_000_00 == 20_000_00
#guard s4_mustConsiderDisease 2024 true && !s4_mustConsiderDisease 2023 true

/-- The rate is never under 10 percent, and the value never over market. -/
theorem valuation_bounds (net : Int) (bp : Nat) (market : Cents) :
    1000 ≤ capitalizationRate bp ∧ appraisedValue net bp market ≤ market := by
  unfold appraisedValue capitalizationRate
  exact ⟨Nat.le_max_left _ _, Nat.min_le_right _ _⟩

/-! ## 3. § 33.07: the collection penalty for taxes due before June 1 -/

/-- Whose contract with an attorney under § 6.30: "the unit or district or
another unit that collects taxes for the unit". -/
inductive Contracting where
  | unit | district | collectingUnit
  deriving DecidableEq, Repr

structure Contract where
  party : Contracting := .unit
  /-- The compensation the contract specifies for collecting these taxes. -/
  compensation : Cents
  /-- The "delinquent tax, penalty, and interest collected" it is paid on. -/
  collected : Cents
  deriving DecidableEq, Repr

/-- § 6.30(c), (e): compensation "may not exceed 20 percent" of the amount
collected, and a contract that does not conform "is void". -/
def contractValid (c : Contract) : Bool := decide (c.compensation * 100 ≤ c.collected * 20)

/-- Which deferral or abatement covered the taxes. -/
inductive DeferralKind where
  /-- § 33.06 (elderly, disabled or disabled veteran owner's homestead) -/
  | s3306
  /-- § 33.065 (appreciating residence homestead) -/
  | s33065
  deriving DecidableEq, Repr

structure Deferral where
  kind : DeferralKind
  /-- The day the deferral affidavit was filed, or the judgment abating the suit entered. -/
  filed : Day
  /-- The day the deferral or abatement period expired; `none` while it runs. -/
  expired : Option Day
  deriving DecidableEq, Repr

structure Collection where
  /-- The day the taxes became delinquent. -/
  delinquency : Day
  /-- The day they were paid; `none` if unpaid. -/
  paid : Option Day := none
  /-- The unit or district provided for the penalty "in the manner required by
  law for official action by the body". -/
  officialAction : Bool := true
  /-- The § 6.30 contract, if any. -/
  contract : Option Contract
  /-- (d): the day the notice of delinquency and of the penalty was delivered. -/
  noticeDelivered : Option Day
  /-- § 33.11(e)(2): a delinquent personal property tax for which a § 33.11
  penalty is provided. -/
  personalPropertyEarlyPenalty : Bool := false
  deferral : Option Deferral := none
  deriving DecidableEq, Repr

/-- The calendar year "in which they become delinquent". -/
def yearOf (d : Day) : Nat := d.ymd.1

/-- (a): "delinquent on or after February 1 of a year but not later than May 1
of that year". -/
def a_window (d : Day) : Bool :=
  decide (date (yearOf d) 2 1 ≤ d ∧ d ≤ date (yearOf d) 5 1)

/-- The last day to pay before the penalty: June 30, moved by § 1.06.
`officeClosed` marks the days the collector's office is closed.

A choice: a tax paid on July 1 itself has remained delinquent "on July 1" (see
`CaseLaw.julyFirstPayment`). -/
def a_lastPayDay (holiday : Holidays) (d : Day) (officeClosed : Holidays := noHolidays) : Day :=
  lastPayDay holiday officeClosed (date (yearOf d) 6 30)

/-- (a): the taxes "remain delinquent on July 1 of the year in which they become delinquent". -/
def a_remains (holiday : Holidays) (c : Collection) (officeClosed : Holidays := noHolidays) :
    Bool :=
  c.paid.all fun p => decide (a_lastPayDay holiday c.delinquency officeClosed < p)

/-- (a): there is a § 6.30 contract, and it is not void. -/
def a_contract (c : Collection) : Bool := c.contract.any contractValid

/-- The first day (d) allows: 60 days before July 1, which is May 2. -/
def d_first (year : Nat) : Day := (date year 7 1).minus 60

/-- The last: 30 days before July 1, which is June 1, moved by § 1.06. The
office-closure clause does not reach it: delivering a notice is not a payment.

A choice: § 1.06 reaches this day counted back from July 1, so when June 1 is a
weekend or holiday a notice delivered fewer than 30 days before July 1 is in
time (`CaseLaw.noticeDayRolls`). -/
def d_last (holiday : Holidays) (year : Nat) : Day := lastDay holiday ((date year 7 1).minus 30)

#guard d_first 2026 == date 2026 5 2 && (date 2026 7 1).minus 30 == date 2026 6 1

/-- (d): notice delivered "at least 30 and not more than 60 days before July 1".

Timely delivery is a condition of the penalty (`CaseLaw.noticeIsCondition_ruling`). -/
def s3307_d (holiday : Holidays) (c : Collection) : Bool :=
  c.noticeDelivered.any fun n =>
    decide (d_first (yearOf c.delinquency) ≤ n ∧ n ≤ d_last holiday (yearOf c.delinquency))

/-- §§ 33.06(d), 33.065(g). A § 33.07 penalty "incurred or imposed" before the
affidavit is filed (or the judgment entered) is "preserved"; here that is one
incurred on a July 1 before that day. Otherwise the penalty may be imposed
"only if" the taxes remain delinquent on or after the 181st (homestead of an
elderly or disabled owner) or 91st (appreciating homestead) day after the
period expires. So the last day to pay without it is the 180th or 90th day.

A choice: as for June 30, that day moves under § 1.06, and a payment on the next
business day is in time (`CaseLaw.julyFirstPayment`). -/
def deferralAllows (c : Collection) (holiday : Holidays := noHolidays)
    (officeClosed : Holidays := noHolidays) : Bool :=
  match c.deferral with
  | none => true
  | some df =>
    decide (date (yearOf c.delinquency) 7 1 < df.filed)
      || df.expired.any fun e =>
        let last := lastPayDay holiday officeClosed
          (e.plus (match df.kind with | .s3306 => 180 | .s33065 => 90))
        c.paid.all fun p => decide (last < p)

/-- (a), with (d) and the outside bars: the taxes "incur an additional penalty". -/
def s3307_a (holiday : Holidays) (c : Collection) (officeClosed : Holidays := noHolidays) :
    Bool :=
  c.officialAction && a_window c.delinquency && a_remains holiday c officeClosed && a_contract c
    && s3307_d holiday c && !c.personalPropertyEarlyPenalty
    && deferralAllows c holiday officeClosed

/-- (a), second sentence: the amount "may not exceed the amount of the
compensation specified in the contract". -/
def a_amountAllowed (c : Contract) (penalty : Cents) : Bool := decide (penalty ≤ c.compensation)

/-- (b): "A tax lien attaches to the property on which the tax is imposed to
secure payment of the penalty." -/
def s3307_b (holiday : Holidays) (c : Collection) (officeClosed : Holidays := noHolidays) :
    Bool :=
  s3307_a holiday c officeClosed

/-- (c), with § 33.48(a)(5): the attorney's fees a unit may recover in a suit to
collect delinquent taxes: 15 percent of taxes, penalties and interest due,
but none where the § 33.07 penalty is imposed. Fractions of a cent are dropped.
§§ 33.08(e) and 33.11(e)(1) bar fees for their own penalties; neither is
modelled here. -/
def s3307_c (penaltyImposed : Bool) (due : Cents) : Cents :=
  if penaltyImposed then 0 else due * 15 / 100

def usual : Collection :=
  { delinquency := date 2026 2 1,
    contract := some { compensation := 150_00, collected := 1000_00 },
    noticeDelivered := some (date 2026 5 15) }

#guard s3307_a noHolidays usual && s3307_b noHolidays usual
#guard s3307_a noHolidays { usual with paid := some (date 2026 7 1) }
#guard !s3307_a noHolidays { usual with paid := some (date 2026 6 30) }
#guard a_window (date 2026 5 1) && !a_window (date 2026 5 2) && !a_window (date 2026 1 31)
#guard s3307_d noHolidays { usual with noticeDelivered := some (date 2026 5 2) }
#guard !s3307_d noHolidays { usual with noticeDelivered := some (date 2026 5 1) }
#guard !s3307_d noHolidays { usual with noticeDelivered := some (date 2026 6 2) }
-- June 1, 2025 is a Sunday: notice on Monday the 2nd is in time.
#guard d_last noHolidays 2025 == date 2025 6 2
#guard !s3307_a noHolidays { usual with officialAction := false }
#guard !s3307_a noHolidays { usual with contract := none }
#guard !a_contract { usual with contract := some { compensation := 201_00, collected := 1000_00 } }
#guard !s3307_a noHolidays { usual with personalPropertyEarlyPenalty := true }
def elderly : Deferral := { kind := .s3306, filed := date 2026 3 1, expired := none }

#guard !s3307_a noHolidays { usual with deferral := some elderly }
-- Incurred on July 1, 2026, before an affidavit filed in August: preserved.
#guard s3307_a noHolidays { usual with deferral := some { elderly with filed := date 2026 8 1 } }
def elderlyEnded : Deferral := { elderly with filed := date 2025 3 1, expired := some (date 2026 1 1) }

#guard deferralAllows { usual with deferral := some elderlyEnded }
-- Expired January 1, 2026: a payment on June 30 is before the 181st day.
#guard !deferralAllows { usual with paid := some (date 2026 6 30), deferral := some elderlyEnded }
-- Expired January 4, 2027: the 180th day is Saturday July 3, so Monday July 5 is in time.
#guard !s3307_a noHolidays
  { usual with
    paid := some (date 2027 7 5)
    deferral := some { elderly with expired := some (date 2027 1 4) } }
#guard s3307_a noHolidays
  { usual with
    paid := some (date 2027 7 6)
    deferral := some { elderly with expired := some (date 2027 1 4) } }
-- The collector's office closed on Tuesday June 30, 2026: payment on July 1 is in time.
#guard !s3307_a noHolidays { usual with paid := some (date 2026 7 1) } (fun d => d == date 2026 6 30)
-- Before January 1, 2026 a closure moved nothing.
#guard a_lastPayDay noHolidays (date 2025 2 1) (fun d => d == date 2025 6 30) == date 2025 6 30
-- A closure does not stretch the time to deliver the notice.
#guard !s3307_a noHolidays { usual with noticeDelivered := some (date 2026 6 2) }
  (fun d => d == date 2026 6 1)
#guard a_amountAllowed { compensation := 150_00, collected := 1000_00 } 150_00
#guard !a_amountAllowed { compensation := 150_00, collected := 1000_00 } 150_01
#guard s3307_c true 1000_00 == 0 && s3307_c false 1000_00 == 150_00

/-- An allowed penalty under a contract that is not void is never more than
20 percent of the amount collected. -/
theorem penalty_at_most_a_fifth (c : Contract) (p : Cents) (hv : contractValid c = true)
    (hp : a_amountAllowed c p = true) : p * 100 ≤ c.collected * 20 := by
  simp only [contractValid, a_amountAllowed, decide_eq_true_eq] at hv hp
  exact Nat.le_trans (Nat.mul_le_mul_right 100 hp) hv

/-- The penalty and § 33.48 attorney's fees are never both had. -/
theorem penalty_or_fees (holiday officeClosed : Holidays) (c : Collection) (due : Cents)
    (h : s3307_a holiday c officeClosed = true) :
    s3307_c (s3307_a holiday c officeClosed) due = 0 := by
  simp [s3307_c, h]

/-- A tax that becomes delinquent between May 2 and May 31 is outside (a), and
is not delinquent "on or after June 1" as § 33.08 asks: neither penalty's
delinquency window reaches it. -/
theorem mid_may_is_outside : a_window (date 2026 5 2) = false ∧
    a_window (date 2026 5 31) = false ∧ date 2026 5 31 < date 2026 6 1 := by decide

/-! ## 4. § 33.47: tax records as evidence -/

inductive Suit where
  | collectDelinquentTax
  /-- A suit to collect a tax not yet delinquent. -/
  | collectTax
  | otherProceeding
  deriving DecidableEq, Repr

/-- What the taxing unit puts in. -/
structure Records where
  /-- The unit's "current tax roll" -/
  currentRoll : Bool := false
  /-- and "delinquent tax roll" -/
  delinquentRoll : Bool := false
  /-- "certified copies of the entries showing the property and the amount of
  the tax and penalties imposed and interest accrued" -/
  certifiedEntries : Bool := false
  deriving DecidableEq, Repr

/-- (a): what may be offered: "current tax roll and delinquent tax roll or
certified copies of the entries".

A choice: one roll alone, uncertified, is not enough (see `CaseLaw.oneRollAlone`). -/
def a47_records (r : Records) : Bool :=
  (r.currentRoll && r.delinquentRoll) || r.certifiedEntries

/-- (a): "prima facie evidence that each person charged with a duty ... has
complied with all requirements of law and that the amount of tax alleged to be
delinquent ... and the amount of penalties and interest ... as listed are the
correct amounts". -/
def s3347_a (s : Suit) (r : Records) : Bool := s == .collectDelinquentTax && a47_records r

/-- The prima facie case the records make out: by the courts' reading, on
"every material fact necessary to establish its cause of action", not only the
two things (a) names (`CaseLaw.primaFacieReach_ruling`). Prima facie evidence
can be answered: `rebutted` is the finding that competent evidence did so. -/
def factPresumed (s : Suit) (r : Records) (rebutted : Bool) : Bool := s3347_a s r && !rebutted

/-- (b): "If the description of a property in the tax roll or delinquent tax
roll is insufficient to identify the property, the records of the appraisal
office are admissible to identify the property." -/
def s3347_b (descriptionSufficient : Bool) : Bool := !descriptionSufficient

inductive ReceiptForm where
  | receipt | electronicReplica | otherPaper
  deriving DecidableEq, Repr

structure Receipt where
  /-- "issued under Section 31.075" -/
  issuedUnder31075 : Bool := true
  form : ReceiptForm := .receipt
  /-- It "states that a tax has been paid". -/
  statesPaid : Bool := true
  deriving DecidableEq, Repr

/-- (c): in "a suit to collect a tax" (delinquent or not) such a receipt "is
prima facie evidence that the tax has been paid as stated". -/
def s3347_c (s : Suit) (x : Receipt) : Bool :=
  s != .otherProceeding && x.issuedUnder31075 && x.form != .otherPaper && x.statesPaid

/-- § 31.075(b): the receipt itself is such evidence "In any judicial proceeding". -/
def s31075_b (x : Receipt) : Bool := x.issuedUnder31075 && x.form == .receipt && x.statesPaid

#guard s3347_a .collectDelinquentTax { certifiedEntries := true }
#guard s3347_a .collectDelinquentTax { currentRoll := true, delinquentRoll := true }
#guard !s3347_a .collectDelinquentTax { delinquentRoll := true }
#guard !s3347_a .otherProceeding { certifiedEntries := true }
#guard factPresumed .collectDelinquentTax { certifiedEntries := true } false
#guard !factPresumed .collectDelinquentTax { certifiedEntries := true } true
#guard s3347_b false && !s3347_b true
#guard s3347_c .collectDelinquentTax { form := .electronicReplica } && s3347_c .collectTax {}
#guard !s3347_c .collectTax { statesPaid := false }
#guard s31075_b {} && !s31075_b { form := .electronicReplica }

/-- In one suit the rolls can be prima facie evidence that the tax is owed and
a receipt prima facie evidence that it was paid; § 33.47 ranks neither. -/
theorem roll_and_receipt_both : ∃ (r : Records) (x : Receipt),
    s3347_a .collectDelinquentTax r = true ∧ s3347_c .collectDelinquentTax x = true :=
  ⟨{ certifiedEntries := true }, {}, by decide⟩

/-! ## 5. § 41.45: the hearing on a protest -/

/-! ### (a) scheduling -/

/-- (a): "On the filing of a notice as required by Section 41.44, the appraisal
review board shall schedule a hearing on the protest." Whether the notice is one
§ 41.44 allows, with § 1.06, is that block's `hearingOn`. -/
def s41_a_mustSchedule (holiday : Holidays) (f : PropertyTaxProtestDeadline.Facts) : Bool :=
  PropertyTaxProtestDeadline.hearingOn holiday f != .none

/-- (a): "not later than the 90th day after the date the board approves the
appraisal records", moved by § 1.06. "As soon as practicable" is not modelled. -/
def s41_a_lastHearingDay (holiday : Holidays) (approved : Day) : Day :=
  lastDay holiday (approved.plus 90)

structure Protest where
  property : Nat
  owner : Nat
  timely : Bool := true
  deriving DecidableEq, Repr

/-- (a): "a single hearing on all timely filed protests relating to the
property": the properties that get one. -/
def s41_a_hearings (ps : List Protest) : List Nat :=
  ((ps.filter (·.timely)).map (·.property)).eraseDups

/-- (a): the protests heard at a property's hearing, so that "all owners who
have timely filed a protest" of an undivided or fractional interest may take part. -/
def s41_a_heard (ps : List Protest) (property : Nat) : List Protest :=
  ps.filter fun p => p.timely && p.property == property

#guard s41_a_mustSchedule noHolidays { year := 2026, filed := date 2026 5 1 }
#guard !s41_a_mustSchedule noHolidays { year := 2026, filed := date 2026 5 16 }
-- May 15, 2027 is a Saturday: a notice filed Monday the 17th is timely.
#guard s41_a_mustSchedule noHolidays { year := 2027, filed := date 2027 5 17 }
#guard s41_a_lastHearingDay noHolidays (date 2026 7 20) == date 2026 10 19  -- the 90th day is a Sunday
#guard s41_a_hearings [⟨1, 10, true⟩, ⟨1, 11, true⟩, ⟨2, 12, false⟩] == [1]
#guard s41_a_heard [⟨1, 10, true⟩, ⟨1, 11, true⟩, ⟨1, 12, false⟩] 1 == [⟨1, 10, true⟩, ⟨1, 11, true⟩]

/-- Every timely protest is heard, at the one hearing for its property. -/
theorem timely_protest_heard (ps : List Protest) (p : Protest) (hp : p ∈ ps) (ht : p.timely = true) :
    p.property ∈ s41_a_hearings ps ∧ p ∈ s41_a_heard ps p.property := by
  constructor
  · simp only [s41_a_hearings, List.mem_eraseDups, List.mem_map, List.mem_filter]
    exact ⟨p, ⟨hp, ht⟩, rfl⟩
  · simp [s41_a_heard, hp, ht]

/-! ### (b), (b-2), (b-3), (b-6): how an owner appears -/

inductive Appearance where
  | inPerson | telephone | videoconference
  /-- "by affidavit without personally appearing" -/
  | affidavitOnly
  deriving DecidableEq, Repr

inductive Offering where
  | evidence | argument
  deriving DecidableEq, Repr

/-- (b): what the owner may offer, and whether it must be by affidavit. A
remote appearance is "to offer argument", and "must offer any evidence by
affidavit". -/
def s41_b_may (how : Appearance) (what : Offering) (byAffidavit : Bool) : Bool :=
  match how, what with
  | .inPerson, _ => true
  | .telephone, .argument | .videoconference, .argument => true
  | .telephone, .evidence | .videoconference, .evidence => byAffidavit
  | .affidavitOnly, _ => byAffidavit

/-- (b): the affidavit goes to the board "before the board begins the hearing";
the two are instants on one clock. -/
def s41_b_affidavitInTime (submitted began : Nat) : Bool := decide (submitted < began)

/-- (b): "The chief appraiser may inspect the affidavit and is entitled to a
copy on request." -/
def s41_b_appraiserGetsCopy (requested : Bool) : Bool := requested

/-- (b): "On receipt of an affidavit, the board shall notify the chief
appraiser." -/
def s41_b_mustNotifyAppraiser (affidavitReceived : Bool) : Bool := affidavitReceived

/-- What (b-2)(1) has the board provide. -/
inductive AccessDetail where
  | telephoneNumber | internetAddress
  deriving DecidableEq, Repr

/-- (b-2)(1): a number for a telephone hearing, a URL for a videoconference;
nothing for other appearances. (b-2)(2), the equipped room, goes with either. -/
def s41_b2 : Appearance → Option AccessDetail
  | .telephone => some .telephoneNumber
  | .videoconference => some .internetAddress
  | _ => none

/-- (b-3): the owner, not the board, provides access to a person "that the
owner invites". -/
def s41_b3_ownerProvidesAccess (invitedByOwner : Bool) : Bool := invitedByOwner

/-- (b-6): the board need not hold a videoconference hearing if its county has
"a population of less than 100,000" and it "lacks the technological capability". -/
def s41_b6_excused (countyPopulation : Nat) (capable : Bool) : Bool :=
  decide (countyPopulation < 100000) && !capable

#guard s41_b_may .inPerson .evidence false && s41_b_may .telephone .argument false
#guard !s41_b_may .videoconference .evidence false && s41_b_may .videoconference .evidence true
#guard !s41_b_may .affidavitOnly .argument false && s41_b_may .affidavitOnly .argument true
#guard s41_b_affidavitInTime 5 6 && !s41_b_affidavitInTime 6 6
#guard s41_b_appraiserGetsCopy true
#guard s41_b_mustNotifyAppraiser true && !s41_b_mustNotifyAppraiser false
#guard s41_b2 .telephone == some .telephoneNumber && s41_b2 .inPerson == none
#guard s41_b3_ownerProvidesAccess true
#guard s41_b6_excused 99999 false && !s41_b6_excused 100000 false && !s41_b6_excused 50000 true

/-! ### (b-1): electing a remote hearing, by date -/

/-- The two texts of (b-1) modelled. -/
inductive B1Text where
  /-- As reenacted in 2021: "not later than the 10th day before the date of the
  hearing", agent or not. -/
  | from2022
  /-- H.B. 1533 (2025). -/
  | hb1533
  deriving DecidableEq, Repr

def B1Text.since : B1Text → Day
  | .from2022 => date 2022 1 1
  | .hb1533 => date 2025 9 1

/-- H.B. 1533 § 13: the amendment applies to a protest "for which a notice of
protest is filed by a property owner on or after" September 1, 2025. -/
def b1Version (noticeFiled : Day) : Option B1Text :=
  inForceOn B1Text.since [.from2022, .hb1533] noticeFiled

#guard b1Version (date 2025 8 31) == some .from2022
#guard b1Version (date 2025 9 1) == some .hb1533
#guard b1Version (date 2021 12 31) == none

/-- (b-1)(1)–(2): the fifth day before the hearing without an agent, the 10th
with one. -/
def b1_daysBefore : B1Text → Bool → Nat
  | .from2022, _ => 10
  | .hb1533, false => 5
  | .hb1533, true => 10

structure Election where
  mode : Appearance
  /-- The day the notice of protest was filed. -/
  protestFiled : Day
  /-- The intention is stated in the notice of protest. -/
  inProtestNotice : Bool := false
  /-- The day a separate written notice of it was filed with the board. -/
  writtenNotice : Option Day := none
  /-- An agent is designated under § 1.111 "to represent the owner at the hearing". -/
  agent : Bool := false
  hearingDay : Day
  deriving DecidableEq, Repr

/-- The last day for a counted-back filing: the `k`th day before the hearing,
moved forward by § 1.06.

A choice: § 1.06 moves a counted-back last day forward, not back (see
`CaseLaw.countBackRoll`). -/
def beforeHearing (holiday : Holidays) (hearingDay : Day) (k : Nat) : Day :=
  lastDay holiday (hearingDay.minus k)

/-- (b-1): the owner elected in time, by the text the protest's filing date picks. -/
def s41_b1_elected (holiday : Holidays) (e : Election) : Bool :=
  (e.mode == .telephone || e.mode == .videoconference)
    && (b1Version e.protestFiled).any fun v =>
      e.inProtestNotice
        || e.writtenNotice.any (· ≤ beforeHearing holiday e.hearingDay (b1_daysBefore v e.agent))

/-- (b-1), with (b-6) ("Notwithstanding any other provision"): the board shall
conduct the hearing the way elected, unless excused from a videoconference. -/
def s41_b1_mustConduct (holiday : Holidays) (e : Election) (countyPopulation : Nat)
    (capable : Bool) : Bool :=
  s41_b1_elected holiday e
    && !(e.mode == .videoconference && s41_b6_excused countyPopulation capable)

def phone : Election :=
  { mode := .telephone, protestFiled := date 2026 5 1, writtenNotice := some (date 2026 6 12),
    hearingDay := date 2026 6 17 }

-- The fifth day before Wednesday June 17, 2026 is Friday June 12.
#guard s41_b1_elected noHolidays phone
#guard !s41_b1_elected noHolidays { phone with writtenNotice := some (date 2026 6 15) }
#guard !s41_b1_elected noHolidays { phone with agent := true }
#guard s41_b1_elected noHolidays { phone with agent := true, inProtestNotice := true }
-- The same notice for a protest filed before September 1, 2025 is late.
#guard !s41_b1_elected noHolidays { phone with protestFiled := date 2025 5 1 }
#guard s41_b1_mustConduct noHolidays phone 5000 false
#guard !s41_b1_mustConduct noHolidays { phone with mode := .videoconference } 5000 false

/-- H.B. 1533 only eased the deadline: a number of days enough under the former
text is never stricter under the new one. -/
theorem hb1533_never_stricter (agent : Bool) :
    b1_daysBefore .hb1533 agent ≤ b1_daysBefore .from2022 agent := by
  cases agent <;> decide

/-! ### (b-4), (b-5), (c), (d)–(d-3): panels -/

/-- (b-4): a single-member panel if requested "in the notice of protest" or "in
writing submitted to the board not later than the 10th day before the date of
the hearing". -/
def s41_b4 (holiday : Holidays) (inProtestNotice : Bool) (written : Option Day)
    (hearingDay : Day) : Bool :=
  inProtestNotice || written.any (· ≤ beforeHearing holiday hearingDay 10)

/-- What the board may do when it does not accept a panel's recommendation. -/
inductive AfterRejection where
  | referForRehearing | boardDetermines
  deriving DecidableEq, Repr

/-- (b-5): rehearing by "a member who did not hear the original protest", "or
the board may determine the protest". -/
def s41_b5 (membersWhoDidNotHear : Nat) : List AfterRejection :=
  (if 1 ≤ membersWhoDidNotHear then [.referForRehearing] else []) ++ [.boardDetermines]

/-- (c): "The chief appraiser shall appear at each protest hearing." -/
def s41_c_appraiserMustAppear : Bool := true

/-- (d): a board "consisting of more than three members may sit in panels of not
fewer than three members". (d) does not reach single-member or special panels. -/
def s41_d_panelAllowed (boardMembers panelMembers : Nat) : Bool :=
  decide (3 < boardMembers ∧ 3 ≤ panelMembers ∧ panelMembers ≤ boardMembers)

/-- (d): the board "may refer the matter for rehearing to a panel composed of
members who did not hear the original protest or, if there are not at least three
members who did not hear the original protest, the board may determine the
protest".

A choice: with three or more such members the sentence does not offer the board
a determination without rehearing (see `CaseLaw.determineWithSpareMembers`). -/
def s41_d_rejected (membersWhoDidNotHear : Nat) : List AfterRejection :=
  if 3 ≤ membersWhoDidNotHear then [.referForRehearing] else [.boardDetermines]

/-- § 6.425(b)(2): the classifications. -/
inductive PropertyClass where
  | commercial | utility | industrialManufacturing | multifamilyResidential | otherClass
  deriving DecidableEq, Repr

/-- § 6.425(b): value "equal to or greater than the minimum eligibility amount"
and one of the four classifications. -/
def s6425_b (value minimum : Cents) (k : PropertyClass) : Bool :=
  decide (minimum ≤ value) && k != .otherClass

/-- (d-1): a special panel may hear property "only if" it is described by
§ 6.425(b) "and the property owner has requested" a special panel, "or if the
protest is assigned" to it under § 6.425(f). -/
def s41_d1_mayHear (described requested assigned : Bool) : Bool :=
  (described && requested) || assigned

/-- (d-1): another special panel, or, "if there are not at least three other
special panel members who did not hear the original protest", the board. The
same reading as `s41_d_rejected`. -/
def s41_d1_rejected (otherSpecialWhoDidNotHear : Nat) : List AfterRejection :=
  if 3 ≤ otherSpecialWhoDidNotHear then [.referForRehearing] else [.boardDetermines]

inductive Decider where
  | panel | board
  deriving DecidableEq, Repr

/-- (d-2): a protest heard by a panel "must be" determined "by the board". -/
def s41_d2 : Decider := .board

/-- (d-3): notice of the hearing or meeting to determine, or to rehear, a
panel-heard protest. -/
def s41_d3_noticeRequired (heardByPanel : Bool) : Bool := heardByPanel

#guard s41_b4 noHolidays true none (date 2026 6 17)
#guard s41_b4 noHolidays false (some (date 2026 6 8)) (date 2026 6 17)  -- the 10th day is Sunday the 7th
#guard !s41_b4 noHolidays false (some (date 2026 6 9)) (date 2026 6 17)
#guard s41_b5 0 == [.boardDetermines] && s41_b5 1 == [.referForRehearing, .boardDetermines]
#guard s41_c_appraiserMustAppear
#guard s41_d_panelAllowed 4 3 && !s41_d_panelAllowed 3 3 && !s41_d_panelAllowed 9 2
#guard s41_d_rejected 3 == [.referForRehearing] && s41_d_rejected 2 == [.boardDetermines]
#guard s6425_b 50_000_000_00 50_000_000_00 .commercial && !s6425_b 60_000_000_00 50_000_000_00 .otherClass
#guard s41_d1_mayHear true true false && !s41_d1_mayHear true false false && s41_d1_mayHear false false true
#guard s41_d1_rejected 2 == [.boardDetermines] && s41_d2 == .board && s41_d3_noticeRequired true

/-- A single-member panel's rejected recommendation leaves the board free to
determine the protest even with three or more members who did not hear it; a
panel's under (d) does not, **on the reading chosen** in `s41_d_rejected`, which
is open (`CaseLaw.determineWithSpareMembers`). -/
theorem b5_and_d_differ (n : Nat) (h : 3 ≤ n) :
    AfterRejection.boardDetermines ∈ s41_b5 n ∧
    AfterRejection.boardDetermines ∉ s41_d_rejected n := by
  simp [s41_b5, s41_d_rejected, h]

/-! ### (e), (e-1), (e-2), (g): postponement, new hearing, good cause -/

structure Cause where
  /-- The reason is "an error or mistake". -/
  errorOrMistake : Bool := false
  /-- The error or mistake was "intentional or the result of conscious
  indifference". -/
  intentionalOrIndifferent : Bool := false
  /-- The error or mistake would "cause undue delay or other injury to the person
  authorized" to extend the deadline or grant a rescheduling. -/
  unduePrejudice : Bool := false
  /-- A reason apart from any error or mistake that the board finds good. -/
  otherGoodReason : Bool := false
  deriving DecidableEq, Repr

/-- (e-2): "'good cause' means a reason that includes an error or mistake that:
(1) was not intentional or the result of conscious indifference; and (2) will
not cause undue delay or other injury".

A choice: "includes" leaves other reasons possible, but an error or mistake
counts only if it meets both. One that does not takes nothing from a separate
reason (see `CaseLaw.goodCauseBeyondMistake`). -/
def s41_e2 (c : Cause) : Bool :=
  (c.errorOrMistake && !c.intentionalOrIndifferent && !c.unduePrejudice) || c.otherGoodReason

/-- The four conditions of (g). -/
structure Conflict where
  /-- (1): the owner or agent is also scheduled before another district's board. -/
  alsoScheduledElsewhere : Bool := true
  /-- (2): the day of the other hearing. -/
  otherDay : Day
  /-- (3): postmark of the other board's notice of hearing. -/
  otherPostmark : Day
  /-- (3): postmark of this board's notice. -/
  thisPostmark : Day
  /-- (3): a postponement of the other hearing was requested. -/
  requestedOtherPostponement : Bool := false
  /-- (4): a copy of the other notice comes with the request. -/
  copyIncluded : Bool := true
  deriving DecidableEq, Repr

/-- (g)(1)–(4), all of them. -/
def s41_g (thisDay : Day) (c : Conflict) : Bool :=
  c.alsoScheduledElsewhere && c.otherDay == thisDay
    && (decide (c.otherPostmark < c.thisPostmark)
        || (c.otherPostmark == c.thisPostmark && !c.requestedOtherPostponement))
    && c.copyIncluded

/-- How (e) lets a request be made. -/
inductive RequestMethod where
  | writing | fax | email | telephone | inPerson | otherMethod
  deriving DecidableEq, Repr

/-- (e): "in writing, including by facsimile transmission or electronic mail,
by telephone, or in person". -/
def s41_e_method (m : RequestMethod) : Bool := m != .otherMethod

structure Request where
  /-- The day the request is made. -/
  requestedOn : Day
  /-- "the date scheduled for the hearing when the postponement is sought" -/
  hearingDay : Day
  agent : Bool := false
  /-- The one postponement without cause has been had. -/
  freeUsed : Bool := false
  cause : Cause := {}
  appraiserConsents : Bool := false
  conflict : Option Conflict := none
  deriving DecidableEq, Repr

/-- (e), first sentence: "before the date of the hearing", an owner without an
agent has "one postponement ... without showing cause". -/
def s41_e_free (r : Request) : Bool :=
  decide (r.requestedOn < r.hearingDay) && !r.agent && !r.freeUsed

/-- The board must postpone: (e)'s free one, good cause, the chief appraiser's
consent, or (g). -/
def s41_e_mustPostpone (r : Request) : Bool :=
  s41_e_free r || s41_e2 r.cause || r.appraiserConsents || r.conflict.any (s41_g r.hearingDay)

/-- (e), third sentence: not "less than five or more than 30 days after" the
scheduled date, "unless" the chairman (or representative), the owner and the
chief appraiser agree to the day and time. Agreement lifts the window only: a
postponement is still "to a later date".

A choice: the window limits postponements under (g) too (see
`CaseLaw.windowReachesG`). -/
def s41_e_newDayAllowed (hearingDay newDay : Day) (agreedByAll : Bool) : Bool :=
  decide (hearingDay < newDay)
    && (agreedByAll || decide (hearingDay.plus 5 ≤ newDay ∧ newDay ≤ hearingDay.plus 30))

/-- (e): the chairman may act alone "if the hearing ... is scheduled to occur
before the next regular meeting of the board". -/
def s41_e_chairMayAct (hearingDay nextRegularMeeting : Day) : Bool :=
  decide (hearingDay < nextRegularMeeting)

/-- (e), last sentence: granting a postponement needs no further written notice. -/
def s41_e_writtenNoticeRequired : Bool := false

/-- (e-1): an owner or designated agent "who fails to appear" gets a new hearing
on a written statement showing good cause and requesting one, filed "not later
than the fourth day after the date the hearing occurred" (§ 1.06 applies). -/
def s41_e1 (holiday : Holidays) (failedToAppear : Bool) (occurred : Day)
    (statementFiled : Option Day) (requestsNewHearing : Bool) (cause : Cause) : Bool :=
  failedToAppear && statementFiled.any (· ≤ lastDay holiday (occurred.plus 4))
    && requestsNewHearing && s41_e2 cause

def honestMistake : Cause := { errorOrMistake := true }

def conflictHere : Conflict :=
  { otherDay := date 2026 6 17, otherPostmark := date 2026 5 1, thisPostmark := date 2026 5 4 }

def req : Request := { requestedOn := date 2026 6 16, hearingDay := date 2026 6 17 }

#guard s41_e2 honestMistake && !s41_e2 { honestMistake with intentionalOrIndifferent := true }
#guard !s41_e2 { honestMistake with unduePrejudice := true } && s41_e2 { otherGoodReason := true }
#guard s41_e2 { honestMistake with intentionalOrIndifferent := true, otherGoodReason := true }
#guard s41_g (date 2026 6 17) conflictHere
#guard !s41_g (date 2026 6 18) conflictHere
#guard s41_g (date 2026 6 17) { conflictHere with thisPostmark := date 2026 5 1 }
#guard !s41_g (date 2026 6 17)
    { conflictHere with thisPostmark := date 2026 5 1, requestedOtherPostponement := true }
#guard !s41_g (date 2026 6 17) { conflictHere with copyIncluded := false }
#guard s41_e_method .email && s41_e_method .telephone && !s41_e_method .otherMethod
#guard s41_e_free req && !s41_e_free { req with requestedOn := date 2026 6 17 }
#guard !s41_e_mustPostpone { req with agent := true }
#guard s41_e_mustPostpone { req with agent := true, appraiserConsents := true }
#guard s41_e_mustPostpone { req with freeUsed := true, cause := honestMistake }
#guard s41_e_newDayAllowed (date 2026 6 17) (date 2026 6 22) false
#guard !s41_e_newDayAllowed (date 2026 6 17) (date 2026 6 21) false
#guard s41_e_newDayAllowed (date 2026 6 17) (date 2026 7 17) false
#guard !s41_e_newDayAllowed (date 2026 6 17) (date 2026 7 18) false
#guard s41_e_newDayAllowed (date 2026 6 17) (date 2026 6 18) true
#guard !s41_e_newDayAllowed (date 2026 6 17) (date 2026 6 17) true
#guard !s41_e_newDayAllowed (date 2026 6 17) (date 2026 6 3) true
#guard s41_e_chairMayAct (date 2026 6 17) (date 2026 6 18) && !s41_e_writtenNoticeRequired
-- The fourth day after Wednesday June 17 is Sunday the 21st: Monday is in time.
#guard s41_e1 noHolidays true (date 2026 6 17) (some (date 2026 6 22)) true honestMistake
#guard !s41_e1 noHolidays true (date 2026 6 17) (some (date 2026 6 23)) true honestMistake
#guard !s41_e1 noHolidays false (date 2026 6 17) (some (date 2026 6 18)) true honestMistake

/-- An owner with an agent has no postponement as of right without cause,
consent or a (g) conflict. -/
theorem agent_has_no_free_postponement (r : Request) (ha : r.agent = true)
    (hc : s41_e2 r.cause = false) (hk : r.appraiserConsents = false) (hg : r.conflict = none) :
    s41_e_mustPostpone r = false := by
  simp [s41_e_mustPostpone, s41_e_free, ha, hc, hk, hg]

/-! ### (f): suit to compel a hearing -/

structure Remedy where
  mustOrderHearing : Bool
  mayAwardCostsAndFees : Bool
  deriving DecidableEq, Repr

/-- (f): "If the property owner is entitled to the hearing, the court shall
order the hearing to be held and may award court costs and reasonable attorney
fees". `denied` is the (f) precondition for bringing the suit. -/
def s41_f (denied entitled : Bool) : Remedy :=
  { mustOrderHearing := denied && entitled, mayAwardCostsAndFees := denied && entitled }

#guard s41_f true true == ⟨true, true⟩ && s41_f true false == ⟨false, false⟩
#guard s41_f false true == ⟨false, false⟩

/-! ### (h)–(o): material, affidavits, who else appears -/

/-- When a person hands the other side material. -/
inductive Exchange where
  | beforeHearing | immediatelyAfterBegins | later | never
  deriving DecidableEq, Repr

/-- (h): "Before the hearing on a protest or immediately after the hearing
begins", each side gives the other what it "intends to offer or submit". The
text states no consequence of a failure. -/
def s41_h (intendsToOffer : Bool) (when_ : Exchange) : Bool :=
  !intendsToOffer || when_ == .beforeHearing || when_ == .immediatelyAfterBegins

structure Affidavit where
  /-- "attested to before an officer authorized to administer oaths" -/
  attested : Bool := true
  /-- (i)(1) -/
  ownerName : Bool := true
  /-- (i)(2) -/
  propertyDescription : Bool := true
  /-- (i)(3): evidence, or argument other than a (j) statement. -/
  evidenceOrArgument : Bool := true
  /-- (j): a statement specifying the determination or action "from which the
  property owner seeks relief". -/
  statementOfRelief : Bool := false
  /-- (k), (l): it is on the comptroller's form. -/
  onComptrollerForm : Bool := false
  deriving DecidableEq, Repr

/-- (i), (j): validity. A (j) statement "constitutes sufficient argument"; the
comptroller's form is not required (l). -/
def s41_i (a : Affidavit) : Bool :=
  a.attested && a.ownerName && a.propertyDescription
    && (a.evidenceOrArgument || a.statementOfRelief)

/-- (m): who may appear for the public owner of a leased or possessory interest. -/
inductive PublicOwner where
  | state | politicalSubdivision
  deriving DecidableEq, Repr

inductive Representative where
  | attorneyGeneral | stateAgency | subdivisionDesignee | otherPerson
  deriving DecidableEq, Repr

/-- (m): "If the protest relates to a taxable leasehold or other possessory
interest in real property that is owned by" the state or a political
subdivision. `possessoryInterest` is that the protest does. -/
def s41_m (possessoryInterest : Bool) (owner : PublicOwner) (who : Representative) : Bool :=
  possessoryInterest &&
    match owner, who with
    | .state, .attorneyGeneral | .state, .stateAgency => true
    | .politicalSubdivision, .subdivisionDesignee => true
    | _, _ => false

/-- What the affidavit says about attending. -/
inductive Stated where
  | willNotAppear
  /-- will appear, and the affidavit is to be used only if not in person -/
  | willAppear
  | silent
  deriving DecidableEq, Repr

/-- (n): silence without a remote election is taken as not intending to appear. -/
def s41_n_takenAsNotAppearing (s : Stated) (electedRemote : Bool) : Bool :=
  s == .willNotAppear || (s == .silent && !electedRemote)

/-- (n): the board "may consider an affidavit ... only if the property owner
does not appear in person", and it must be valid (i) and in time (b). -/
def s41_n_mayConsider (a : Affidavit) (inTime appearsInPerson : Bool) : Bool :=
  s41_i a && inTime && !appearsInPerson

/-- (n), last sentence: the board "is not required to consider the affidavit at
the scheduled hearing" and may use a hearing set for processing affidavits. -/
def s41_n_mayDefer (s : Stated) (electedRemote : Bool) : Bool :=
  s41_n_takenAsNotAppearing s electedRemote

/-- (n), first sentence: neither an affidavit nor a remote election waives the
right to appear in person. -/
def s41_n_mayStillAppear (_submittedAffidavit _electedRemote : Bool) : Bool := true

/-- (o): if the chief appraiser uses audiovisual equipment, the owner or agent
gets the same general type. -/
def s41_o_mustProvide (appraiserUsesAV : Bool) : Bool := appraiserUsesAV

#guard s41_h true .immediatelyAfterBegins && !s41_h true .later && s41_h false .never
#guard s41_i {} && s41_i { evidenceOrArgument := false, statementOfRelief := true }
#guard !s41_i { attested := false } && !s41_i { evidenceOrArgument := false }
#guard s41_m true .state .stateAgency && !s41_m true .politicalSubdivision .attorneyGeneral
#guard !s41_m false .state .attorneyGeneral
#guard s41_n_takenAsNotAppearing .silent false && !s41_n_takenAsNotAppearing .silent true
#guard !s41_n_mayDefer .willAppear false
#guard s41_n_mayConsider {} true false && !s41_n_mayConsider {} true true
#guard s41_n_mayStillAppear true true && s41_o_mustProvide true

/-- An owner who appears in person has no affidavit considered, however it reads. -/
theorem affidavit_only_if_not_in_person (a : Affidavit) (inTime : Bool) :
    s41_n_mayConsider a inTime true = false := by simp [s41_n_mayConsider]

/-! ## 6. Citations and open questions -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TX, "6.01"), (.TX, "6.02"), (.TX, "6.30"), (.TX, "6.425"), (.TX, "23.51"), (.TX, "23.52"),
   (.TX, "23.53"), (.TX, "23.56"), (.TX, "31.075"), (.TX, "33.06"), (.TX, "33.065"),
   (.TX, "33.07"), (.TX, "33.08"), (.TX, "33.11"), (.TX, "33.47"), (.TX, "33.48"),
   (.TX, "41.12"), (.TX, "41.44"), (.TX, "41.45"), (.TX, "1.06"), (.TX, "1.111"),
   (.TX, "1.03"), (.GV, "311.005"), (.AG, "142.001"), (.PW, "83.011")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

namespace CaseLaw

/-- `s1_agricultural`. -/
def mixedYears : OpenQuestion where
  sections := [(.TX, "23.51")]
  question := "For \"five of the preceding seven years\" in § 23.51(1), may years of agricultural \
    use and years of timber or forest production be added together?"
  assumed := "Yes (`agOrTimberYears`)."

/-- `s2`. -/
def beesOutsideAcreage : OpenQuestion where
  sections := [(.TX, "23.51")]
  question := "Can bees kept on less than 5 or more than 20 acres be \"agricultural use\", given \
    that § 23.51(2) is \"not limited to\" the activities it lists?"
  assumed := "No: outside 5 to 20 acres the bee keeping is not agricultural use."

/-- `s4`, `s5`. -/
def netToLandRounding : OpenQuestion where
  sections := [(.TX, "23.51")]
  question := "How are a fraction of a cent in average net to land or in the capitalized value, \
    and a net to land below zero, to be treated?"
  assumed := "Fractions are rounded down and a negative net gives a value of zero."

/-- `s6`. -/
def exoticRuminantGame : OpenQuestion where
  sections := [(.TX, "23.51")]
  question := "Must an \"other cloven-hoofed ruminant mammal\" (or another listed kind) also be a \
    species of game to be an exotic animal under § 23.51(6), so that domestic goats and cattle \
    are left out?"
  assumed := "No: a listed kind that is not indigenous is exotic without a separate finding (`s6`)."

/-- `a_lastPayDay`, `a_remains`, `deferralAllows`. -/
def julyFirstPayment : OpenQuestion where
  sections := [(.TX, "33.07"), (.TX, "33.06"), (.TX, "33.065"), (.TX, "1.06")]
  question := "Do taxes paid on July 1 \"remain delinquent on July 1\" under § 33.07(a), and does \
    § 1.06 move a June 30 that is a weekend or holiday to the next business day? Does it likewise \
    move the 180th or 90th day after a deferral or abatement expires (§§ 33.06(d), 33.065(g))?"
  assumed := "Yes to all: the last day to pay without the penalty is June 30, or that 180th or \
    90th day, moved by § 1.06."

/-- `d_last`. -/
def noticeDayRolls : OpenQuestion where
  sections := [(.TX, "33.07"), (.TX, "1.06")]
  question := "When the 30th day before July 1 is a weekend or holiday, does § 1.06 let the \
    collector deliver the § 33.07(d) notice on the next business day, fewer than 30 days before \
    July 1?"
  assumed := "Yes (`d_last`)."

/-- `s3307_d`, `s3307_a`. -/
def noticeIsCondition : OpenQuestion where
  sections := [(.TX, "33.07")]
  question := "Is delivery of the notice § 33.07(d) requires, within its window, a condition of \
    the penalty, or only a duty of the collector?"
  assumed := "A condition: without a timely notice the penalty is not incurred (`s3307_a`)."

/-- `a47_records`. -/
def oneRollAlone : OpenQuestion where
  sections := [(.TX, "33.47")]
  question := "Under § 33.47(a), is an uncertified current tax roll alone, or delinquent tax roll \
    alone, prima facie evidence?"
  assumed := "No: both rolls, or certified copies of the entries."

/-- `factPresumed`. -/
def primaFacieReach : OpenQuestion where
  sections := [(.TX, "33.47")]
  question := "Do the records of § 33.47(a) make a prima facie case only of compliance with the \
    law and of the amounts, which the subsection names, or of every fact the taxing unit must \
    prove to collect?"
  assumed := "Of every material fact necessary to the cause of action (`factPresumed`)."

/-- `s41_e2`. -/
def goodCauseBeyondMistake : OpenQuestion where
  sections := [(.TX, "41.45")]
  question := "Does § 41.45(e-2)'s \"means a reason that includes an error or mistake\" allow good \
    cause with no error or mistake, and can an error that fails (1) or (2) still be good cause?"
  assumed := "Other reasons can be good cause; an error or mistake must meet both (1) and (2), \
    and one that fails them leaves a separate good reason standing."

/-- `beforeHearing`, used by `s41_b1_elected` and `s41_b4`. -/
def countBackRoll : OpenQuestion where
  sections := [(.TX, "41.45"), (.TX, "1.06")]
  question := "When the 5th or 10th day before a protest hearing is a weekend or holiday, does \
    § 1.06 allow the notice on the next business day?"
  assumed := "Yes: the last day moves forward, toward the hearing."

/-- `s41_d_rejected`, `s41_d1_rejected`. -/
def determineWithSpareMembers : OpenQuestion where
  sections := [(.TX, "41.45")]
  question := "Under § 41.45(d) and (d-1), when the board does not accept a panel's \
    recommendation and at least three members who did not hear the protest are available, may \
    the board determine the protest without a rehearing?"
  assumed := "No: determination is offered only when a rehearing panel cannot be made up."

/-- `s41_e_newDayAllowed`. -/
def windowReachesG : OpenQuestion where
  sections := [(.TX, "41.45")]
  question := "Does § 41.45(e)'s limit of 5 to 30 days after the scheduled date apply to a \
    postponement required by § 41.45(g)?"
  assumed := "Yes: \"The hearing may not be postponed\" is general."

def mixedYears_statute : StatuteAnswer mixedYears where
  citation := "Tex. Tax Code § 23.51(1)"
  code := .TX
  sect := "23.51"
  words := "has been devoted principally to agricultural use or to production of timber or forest \
    products for five of the preceding seven years"
  holding := "Yes. The count is of years in which the land was devoted to either use, so a year of \
    either one counts toward the five."
  changed := false

theorem exoticRuminantGame_settled : Settled exoticRuminantGame := sorry
theorem noticeDayRolls_settled : Settled noticeDayRolls := sorry

def beesOutsideAcreage_statute : StatuteAnswer beesOutsideAcreage where
  citation := "Tex. Tax Code § 23.51(2)"
  code := .TX
  sect := "23.51"
  words := "provided that the land used is not less than 5 or more than 20 acres."
  holding := "No. Bee keeping is brought into 'agricultural use' on an express acreage condition, and \
    reading 'not limited to' to let it in outside that range would erase the proviso. This \
    does not disqualify land that meets the definition through some other agricultural \
    activity."
  changed := false

theorem netToLandRounding_settled : Settled netToLandRounding := sorry
theorem julyFirstPayment_settled : Settled julyFirstPayment := sorry

def noticeIsCondition_ruling : Ruling noticeIsCondition where
  citation := "City of Houston v. First City, 827 S.W.2d 462, 474 (Tex. App.—Houston [1st Dist.] \
    1992)"
  opinion := 2428170
  court := .appeals
  words := "three separate actions must be taken before the penalty may be imposed pursuant to \
    section 33.07. They are: (1) the taxing unit must contract with an attorney pursuant to § 6.30 \
    of the Tax Code; (2) the taxing unit must take action \"in the manner required by law for \
    official action by the body\" to impose the penalty (such as passing a resolution as in this \
    case); and (3) notice of the delinquency and of the penalty must be delivered to the property \
    owner within the required period of time."
  holding := "A § 33.07 penalty needs a § 6.30 contract, official action adopting it, and notice \
    delivered in time. The court, following Salvaggio (Tex. App.—Houston [14th Dist.] 1988), \
    denied the penalty where nothing showed official action or timely notice."
  changed := false
  currency := "§ 33.07 was amended in 1999 and 2001. The text of (a) the court quoted had no \
    February 1 to May 1 window and capped the penalty at 15 percent; subsection (d) reads the \
    same today."

theorem oneRollAlone_settled : Settled oneRollAlone := sorry

def primaFacieReach_ruling : Ruling primaFacieReach where
  citation := "Aldine Indep. Sch. Dist. v. Ogg, 122 S.W.3d 257, 264 (Tex. App.—Houston [1st \
    Dist.] 2003, no pet.)"
  opinion := 1880986
  court := .appeals
  words := "Once the taxing unit introduces these records, it establishes a prima facie case as \
    to every material fact necessary to establish its cause of action."
  holding := "Introducing the tax records of § 33.47(a) makes a prima facie case on every \
    material fact of the suit, with a rebuttable presumption that required notices were \
    delivered; the taxpayer must then answer with competent evidence."
  changed := false
  currency := "The court applied § 33.47(a) as amended in 1999, the present text."

theorem goodCauseBeyondMistake_settled : Settled goodCauseBeyondMistake := sorry

def countBackRoll_statute : StatuteAnswer countBackRoll where
  citation := "Tex. Tax Code § 1.06"
  code := .TX
  sect := "1.06"
  words := "An act is timely if: (1) the last day for the performance of the act is: (A) a Saturday, \
    Sunday, or legal state or national holiday; ... and (2) the act is performed on the next \
    regular business day."
  holding := "Yes. § 41.45(b-1) and (b-4) require the owner's notice not later than the 5th or 10th day \
    before the hearing, which is the last day for performing that act. If it is a Saturday, \
    Sunday or legal holiday, § 1.06 makes the act timely on the next regular business day. Its \
    words do not distinguish deadlines counted backward."
  changed := false

theorem determineWithSpareMembers_settled : Settled determineWithSpareMembers := sorry
theorem windowReachesG_settled : Settled windowReachesG := sorry

end CaseLaw

end TxLaw.Rules.TX.AppraisalDistrictsAndDelinquentCollection
