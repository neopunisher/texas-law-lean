import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XVI: regulation of towers

Written from the printed code (Supplement No. 92), §§ 28-521 to 28-543: which
towers need a permit, the exemptions, the location rules (residential area,
setback of one and one-half times the height, 1,000-foot spacing, historic
districts, scenic areas and parks), fences, landscaping, signs and lights,
the 30-day review and 37-day protest clock, the notices, the waiver tests,
abandonment, construction hours, the commission's quorum, and the fine.

What the text leaves open, each stated as a theorem:

* **Exemption (4) adds almost nothing.** § 28-523(2) exempts every tower
  "less than 60 feet"; (4) exempts a rooftop tower not exceeding "60 feet or
  the height of the building ..., whichever is less". The only tower (4) reaches
  that (2) does not is a rooftop tower exactly 60 feet tall on a building at
  least 60 feet tall (`rooftop_exemption_adds_only_sixty`).
* **The site sign can come down before protests close.** § 28-531(b) requires
  the sign for "a minimum of 30 calendar days" starting no later than day 6;
  protests run to day 37 (§ 28-533(a)). A sign put up on day 1 may lawfully
  come down on day 31 (`sign_can_lapse_before_protest_deadline`).
* **Screening band.** Screening is excused beyond twice the tower's height
  (§ 28-527(c)(1)); the setback is one and one-half times the height
  (§ 28-524(g)). Every permitted tower near homes falls in the band between or
  is excused (`screening_band`).
* **§ 28-543 covers every section** of the article exactly once
  (`transition_partition`).

Not modelled: whether a design "blends into the surrounding environment",
sight lines (§ 28-524(e)(2)), the waiver findings (Bool inputs), the survey
measurement alternatives, and the director's spacing-precedence rules.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28Towers

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State law the article borrows. -/
def cites : List (Code × String) := [(.LG, "54.001"), (.GV, "551.002")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-521", "28-522", "28-523", "28-524", "28-526", "28-527", "28-528", "28-530", "28-531", "28-532", "28-533", "28-534", "28-536", "28-538", "28-539", "28-540",
   "28-543"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Scope: §§ 28-521 to 28-523 -/

/-- § 28-521 "Residential test area": radius 375 feet at 100 feet or less, 600
feet to 150 feet, 800 feet above. -/
def testRadius (towerFt : Nat) : Nat :=
  if towerFt ≤ 100 then 375 else if towerFt ≤ 150 then 600 else 800

/-- § 28-521 "Residence": a multi-unit complex counts one tract per one-eighth
acre "or any fraction thereof" inside the test area. Area in square feet. -/
def complexTracts (sqft : Nat) : Nat := (sqft + 5444) / 5445

/-- § 28-521 "Residential area": "fifty percent or more tracts" residential. -/
def isResidentialArea (residential total : Nat) : Bool := 0 < total && total ≤ 2 * residential

/-- The structural exemptions of § 28-523. -/
structure Tower where
  heightFt : Nat
  onBuilding : Bool
  buildingFt : Nat
  bellTowerOrSymbol : Bool := false
  amateurRadio : Bool := false
  utilityLand : Bool := false
  highMast : Bool := false
  publicSafetyLand : Bool := false
  crane : Bool := false

def exempt2 (t : Tower) : Bool := t.heightFt < 60
def exempt4 (t : Tower) : Bool := t.onBuilding && t.heightFt ≤ min 60 t.buildingFt

/-- § 28-523: the article does not apply. -/
def exempt (t : Tower) : Bool :=
  t.bellTowerOrSymbol || exempt2 t || t.amateurRadio || exempt4 t || t.utilityLand || t.highMast ||
    t.publicSafetyLand || t.crane

/-- § 28-522(c): a pre-April 14, 1998 tower may be replaced once without a new
permit, "not more than 20 feet higher", "not more than 50 feet from" the old
one, and no closer to the nearest residence. -/
def replacementOk (oldFt newFt movedFt : Nat) (oldToHome newToHome : Nat) (replacedBefore : Bool) : Bool :=
  newFt ≤ oldFt + 20 && movedFt ≤ 50 && oldToHome ≤ newToHome && !replacedBefore

/-! ## 2. Location: § 28-524 -/

/-- Site facts, distances in feet. -/
structure Site where
  heightFt : Nat
  deedBars : Bool
  residentialArea : Bool
  toNearestResidentialLot : Nat
  historicDistrict : Bool
  camouflageAndCOA : Bool
  scenicOrPark : Bool
  toNearestApprovedTower : Option Nat

/-- § 28-524(g): "at least one and one-half times the height". -/
def setbackOk (heightFt dist : Nat) : Bool := 3 * heightFt ≤ 2 * dist

/-- § 28-524(h): not "within 1,000 feet of an approved tower structure". -/
def spacingOk : Option Nat → Bool
  | none => true
  | some d => 1000 ≤ d

def locationOk (s : Site) : Bool :=
  !s.deedBars && !s.residentialArea && setbackOk s.heightFt s.toNearestResidentialLot &&
    (!s.historicDistrict || s.camouflageAndCOA) && !s.scenicOrPark && spacingOk s.toNearestApprovedTower

/-! ## 3. Site requirements: §§ 28-525 to 28-529, 28-538 -/

/-- § 28-526: security fence "shall not be less than eight feet in height", gaps not "larger than
four inches"; existing sites with fences "at least six feet" excused. -/
def securityFenceOk (heightIn gapIn : Nat) (existingSite : Bool) : Bool :=
  (96 ≤ heightIn && gapIn ≤ 4) || (existingSite && 72 ≤ heightIn)

/-- § 28-527(c)(1): no screening fence if "more than two times the height"
from all residential lots. -/
def screeningRequired (heightFt toNearestResidentialLot : Nat) : Bool :=
  toNearestResidentialLot ≤ 2 * heightFt

/-- § 28-528(b), (c): one shrub per four linear feet (at least eight); one
street tree per 50 linear feet (at least one per bordering right-of-way). -/
def shrubsRequired (fenceFt : Nat) : Nat := max 8 ((fenceFt + 3) / 4)
def treesRequired (fenceFt rightsOfWay : Nat) : Nat := max rightsOfWay ((fenceFt + 49) / 50)

/-- § 28-538: work "between the hours of 7:00 a.m. and 9:00 p.m.", except
emergencies and quiet regular maintenance. Minutes after midnight. -/
def workAllowed (minute : Nat) (emergency quietMaintenance : Bool) : Bool :=
  inWindow (hm 7 0) (hm 21 0) minute || emergency || quietMaintenance

/-! ## 4. Procedure: §§ 28-530 to 28-534, 28-536, 28-539 -/

/-- Day numbers after the completed application is filed. -/
def decisionBy : Nat := 30      -- § 28-530(e)
def signBy : Nat := 6            -- § 28-531(b)
def signDays : Nat := 30         -- § 28-531(b)
def publishBy : Nat := 7         -- § 28-531(e)
def mailBy : Nat := 10           -- § 28-531(d)
def protestBy : Nat := 37        -- § 28-533(a)

/-- § 28-532(b), 28-533(b): waiver or appeal by 2:00 p.m. on day 7 after disapproval. -/
def appealTimely (day minute : Nat) : Bool := day < 7 || (day == 7 && minute ≤ hm 14 0)

/-- § 28-534(a): the permit lapses at 180 days without a building permit. -/
def permitValid (daysSinceFinal : Nat) (buildingPermit : Bool) : Bool := buildingPermit || daysSinceFinal ≤ 180

/-- § 28-536: abandoned after six months unused (all users); removal within 90
days of notice. -/
def mustRemove (monthsUnused daysSinceNotice : Nat) (anyUserActive : Bool) : Bool :=
  !anyUserActive && 6 ≤ monthsUnused && 90 < daysSinceNotice

/-- § 28-539(c): seven members, four a quorum; majority of those present. -/
def commissionActs (present yes : Nat) : Bool := 4 ≤ present && present ≤ 7 && present < 2 * yes

/-- § 28-540: "not less than $100.00 or more than $500.00" a day. -/
def fineOk (f : Cents) : Bool := inRange (dollars 100) (dollars 500) f

/-- § 28-543(a): the sections that apply to towers built "after December 11, 1991". -/
def list1991 : List Nat :=
  [521, 522, 523, 524, 527, 528, 530, 531, 532, 533, 534, 535, 537, 538, 540, 542, 543]
/-- § 28-543(b): "after April 8, 1998". -/
def list1998 : List Nat := [525, 529, 536, 539, 541]
/-- § 28-543(c): "all towers subject to this article". -/
def listAll : List Nat := [526]

/-- Which date each section applies from (1991, 1998, or `0` for all towers). -/
def appliesFrom (n : Nat) : Option Nat :=
  if list1991.contains n then some 1991
  else if list1998.contains n then some 1998
  else if listAll.contains n then some 0
  else none

/-! ## 5. Statements and proofs -/

theorem rooftop_exemption_adds_only_sixty (t : Tower) (h : exempt4 t = true) (h2 : exempt2 t = false) :
    t.heightFt = 60 ∧ 60 ≤ t.buildingFt := by
  simp [exempt4, exempt2] at h h2; omega

example : exempt4 ⟨60, true, 80, false, false, false, false, false, false⟩ = true ∧
    exempt2 ⟨60, true, 80, false, false, false, false, false, false⟩ = false := by decide

theorem sign_can_lapse_before_protest_deadline : 1 + signDays < protestBy ∧ signBy + signDays < protestBy := by
  decide

/-- A permitted tower near a home is at least 1.5h away; screening is excused
only beyond 2h. -/
theorem screening_band (h d : Nat) (hs : setbackOk h d = true) (hr : screeningRequired h d = true) :
    3 * h ≤ 2 * d ∧ d ≤ 2 * h := by
  simp [setbackOk, screeningRequired] at hs hr; omega

/-- A 150-foot tower: 225 feet of setback, screening to 300 feet, test radius 600. -/
example : setbackOk 150 225 = true ∧ setbackOk 150 224 = false ∧ screeningRequired 150 300 = true ∧
    screeningRequired 150 301 = false ∧ testRadius 150 = 600 := by decide

theorem test_radius_bands : testRadius 100 = 375 ∧ testRadius 101 = 600 ∧ testRadius 151 = 800 := by decide

/-- The three lists of § 28-543, as printed, name each of §§ 28-521 to 28-543
exactly once. -/
theorem transition_partition :
    (List.range 23).all (fun i =>
      (list1991.count (521 + i) + list1998.count (521 + i) + listAll.count (521 + i)) == 1) = true ∧
    (list1991 ++ list1998 ++ listAll).length = 23 ∧ appliesFrom 544 = none := by
  decide

/-- Half the tracts residential makes a residential area; a 1/4-acre complex counts two. -/
example : isResidentialArea 5 10 = true ∧ isResidentialArea 4 10 = false ∧ complexTracts 10_890 = 2 ∧
    complexTracts 10_891 = 3 := by decide

/-- 40 feet of fence needs 10 shrubs; 20 feet still needs 8. -/
example : shrubsRequired 40 = 10 ∧ shrubsRequired 20 = 8 ∧ treesRequired 120 1 = 3 := by decide

/-- Three of four present carry a vote; two of four do not. -/
example : commissionActs 4 3 = true ∧ commissionActs 4 2 = false ∧ commissionActs 3 3 = false := by decide

theorem fine_within_cap (f : Cents) (h : fineOk f = true) : f ≤ dollars 500 := by
  simp only [fineOk, inRange, Bool.and_eq_true] at h
  exact of_decide_eq_true h.2

end TxLaw.Rules.Houston.Ch28Towers
