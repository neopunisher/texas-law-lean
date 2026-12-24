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
* **The sign's 30 days can run out before protests close.** § 28-531(b)
  requires the sign for "a minimum of 30 calendar days" starting no later than
  day 6; protests run to day 37 (§ 28-533(a))
  (`sign_minimum_ends_before_protest_deadline`). The same subsection has the
  sign removed "after (i) the permit is obtained or (ii) the appeals process is
  complete"; read as keeping it up until then (`signMayComeDown`,
  `CaseLaw.signRemoval`).
* **Screening band.** Screening is excused beyond twice the tower's height
  (§ 28-527(c)(1)); the setback is one and one-half times the height
  (§ 28-524(g)). Every permitted tower near homes falls in the band between or
  is excused (`screening_band`).
* **§ 28-543 covers every section** of the article exactly once
  (`transition_partition`).

Not modelled: whether a design "blends into the surrounding environment",
sight lines (§ 28-524(e)(2)), how the commission reaches its waiver findings
(Bool inputs), the survey measurement alternatives, and the director's
spacing-precedence rules.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28Towers

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State law the article borrows. -/
def cites : List (Code × String) := [(.LG, "54.001"), (.GV, "551.002")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-521", "28-522", "28-523", "28-524", "28-526", "28-527", "28-528", "28-529", "28-530",
   "28-531", "28-532", "28-533", "28-534", "28-536", "28-538", "28-539", "28-540", "28-543"]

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

/-- § 28-522(b): no permit for a tower "repaired, replaced, or modified with no
resulting increase in height or dimension", nor for one "repaired, replaced or
modified in order to comply with" an FCC, FAA or other governmental
requirement. -/
def noPermitForWork (increasesHeightOrDimension toComply : Bool) : Bool :=
  !increasesHeightOrDimension || toComply

/-- A replacement under § 28-522(c). Distances in feet. -/
structure Replacement where
  towerPermitIssued : Day
  buildingPermitIssued : Day
  noticeToDirector : Bool
  /-- the new structure complies with §§ 28-526 through 28-529 -/
  meetsSiteSections : Bool
  /-- (i) "specifically designed to accommodate additional antenna arrays" -/
  takesMoreArrays : Bool
  oldFt : Nat
  newFt : Nat
  movedFt : Nat
  oldToHome : Nat
  newToHome : Nat
  replacedBefore : Bool

/-- § 28-522(c): a tower whose tower and building permits were "issued prior to
April 14, 1998" may be replaced once without a new permit, "upon written notice
to the director", if the new one meets §§ 28-526 to 28-529 and (i)–(iv). -/
def replacementOk (r : Replacement) : Bool :=
  decide (r.towerPermitIssued < date 1998 4 14) && decide (r.buildingPermitIssued < date 1998 4 14) &&
  r.noticeToDirector && r.meetsSiteSections && r.takesMoreArrays && r.newFt ≤ r.oldFt + 20 &&
  r.movedFt ≤ 50 && r.oldToHome ≤ r.newToHome && !r.replacedBefore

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
  /-- to the nearest approved tower that itself needs a permit -/
  toNearestApprovedTower : Option Nat
  /-- from the perimeter of the nearest historic district or landmark -/
  toHistoricOrLandmark : Option Nat

/-- § 28-524(g): "at least one and one-half times the height". -/
def setbackOk (heightFt dist : Nat) : Bool := 3 * heightFt ≤ 2 * dist

/-- § 28-524(h): not "within 1,000 feet of an approved tower structure", so
exactly 1,000 feet is too close. -/
def spacingOk : Option Nat → Bool
  | none => true
  | some d => 1000 < d

/-- § 28-524(e)(1): "within 1/4 mile" (1,320 feet) of a historic district or
landmark, at least the subsection (g) setback from its perimeter, "without
regard to the existence of any residential lot". The sight-line test (e)(2) is
not modelled. -/
def historicZoneOk (heightFt : Nat) : Option Nat → Bool
  | none => true
  | some d => 1_320 < d || setbackOk heightFt d

def locationOk (s : Site) : Bool :=
  !s.deedBars && !s.residentialArea && setbackOk s.heightFt s.toNearestResidentialLot &&
    (!s.historicDistrict || s.camouflageAndCOA) && historicZoneOk s.heightFt s.toHistoricOrLandmark &&
    !s.scenicOrPark && spacingOk s.toNearestApprovedTower

/-! ## 3. Site requirements: §§ 28-525 to 28-529, 28-538 -/

/-- §§ 28-526(c)(1), 28-527(c)(2): a tower "on a building that is not designed
or built primarily to support the tower, provided that the general public has
no physical access to the tower". -/
def rooftopExempt (onBuilding builtToSupportTower publicAccess : Bool) : Bool :=
  onBuilding && !builtToSupportTower && !publicAccess

/-- § 28-526: security fence "shall not be less than eight feet in height", gaps not "larger than
four inches", and gates and doors into the enclosure locked (`gatesLocked`:
true if there are none). Not required of a `rooftopExempt` tower, (c)(1), or an
existing site with a fence "at least six feet", (c)(2). -/
def securityFenceOk (heightIn gapIn : Nat) (gatesLocked existingSite rooftop : Bool) : Bool :=
  rooftop || (96 ≤ heightIn && gapIn ≤ 4 && gatesLocked) || (existingSite && 72 ≤ heightIn)

/-- § 28-527(c): no screening fence if (1) "more than two times the height"
from all residential lots, or (2) the tower is `rooftopExempt`. -/
def screeningRequired (heightFt toNearestResidentialLot : Nat) (rooftop : Bool) : Bool :=
  !rooftop && toNearestResidentialLot ≤ 2 * heightFt

/-- § 28-528(b), (c): one shrub per four linear feet (at least eight); one
street tree per 50 linear feet (at least one per bordering right-of-way).
(e): a site excluded from screening under § 28-527(c) is excluded from these
too. **A choice:** the minimums go with them, both rules being counted on the
"required screening fence" (`CaseLaw.unscreenedMinimums`). -/
def shrubsRequired (screening : Bool) (fenceFt : Nat) : Nat :=
  if screening then max 8 ((fenceFt + 3) / 4) else 0
def treesRequired (screening : Bool) (fenceFt rightsOfWay : Nat) : Nat :=
  if screening then max rightsOfWay ((fenceFt + 49) / 50) else 0

/-! § 28-529: signs and lights. -/

/-- § 28-529(a): no lettering or images legible to traffic on an adjacent
roadway, "other than as required" by FCC regulations or other law. -/
def towerSignageOk (legibleToTraffic requiredByLaw : Bool) : Bool :=
  !legibleToTraffic || requiredByLaw

/-- § 28-529(b): no artificial light "unless required by the FAA or other
applicable authority", and then "a design that reasonably minimizes
disturbance" to adjacent residences or landmarks. -/
def towerLightingOk (lit requiredByAuthority minimizesDisturbance : Bool) : Bool :=
  !lit || (requiredByAuthority && minimizesDisturbance)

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

/-- § 28-532(b), 28-533(b): waiver or appeal by 2:00 p.m. on day 7 after
disapproval; "The director shall waive" the deadline "upon a finding of good
cause". -/
def appealTimely (day minute : Nat) (goodCause : Bool) : Bool :=
  goodCause || day < 7 || (day == 7 && minute ≤ hm 14 0)

/-- § 28-534(a): the permit becomes invalid after 180 days from final approval
unless a required building permit "has been obtained before the expiration of
that 180-day period". `buildingPermitDay`: days after final approval. -/
def permitValid (daysSinceFinal : Nat) (buildingPermitDay : Option Nat) : Bool :=
  daysSinceFinal ≤ 180 || buildingPermitDay.any fun d => decide (d ≤ 180)

/-- § 28-531(b): the sign stays "for a minimum of 30 calendar days" and is
removed "after (i) the permit is obtained or (ii) the appeals process is
complete". **A choice:** the second sentence keeps it up until one of those
(`CaseLaw.signRemoval`). -/
def signMayComeDown (daysUp : Nat) (permitObtained appealsComplete : Bool) : Bool :=
  signDays ≤ daysUp && (permitObtained || appealsComplete)

/-- § 28-532(d): the five conditions the commission must find. -/
structure WaiverFindings where
  unnecessaryHardship : Bool
  notContraryToPublicInterest : Bool
  notDetrimental : Bool
  noOtherViolation : Bool
  noDeedOrZoningViolationNorParkSite : Bool

/-- § 28-532(e)(1)–(7): why no tower within 1,000 feet can take the antenna. -/
inductive NoColocation where
  | engineering | height | strength | interference | notAdaptable | termsRefused | otherFactors
  deriving DecidableEq, Repr

/-- § 28-532(d), (e): a waiver after public hearing and all five findings; from
the § 28-524(h) spacing rule, only if the commission also "finds that no approved
tower or tower structure can accommodate" the antenna (`noneCanAccommodate`)
"because the applicant has demonstrated" one of (e)(1)–(7). -/
def waiverMayBeGranted (publicHearing : Bool) (f : WaiverFindings) (fromSpacing : Bool)
    (noneCanAccommodate : Bool) (demonstrated : List NoColocation) : Bool :=
  publicHearing && f.unnecessaryHardship && f.notContraryToPublicInterest && f.notDetrimental &&
    f.noOtherViolation && f.noDeedOrZoningViolationNorParkSite &&
    (!fromSpacing || (noneCanAccommodate && !demonstrated.isEmpty))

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

theorem sign_minimum_ends_before_protest_deadline :
    1 + signDays < protestBy ∧ signBy + signDays < protestBy := by
  decide

/-- With no permit obtained and appeals still open, the sign stays. -/
theorem sign_stays_until_permit_or_appeals (d : Nat) : signMayComeDown d false false = false := by
  simp [signMayComeDown]

/-- A permitted tower near a home is at least 1.5h away; screening is excused
only beyond 2h. -/
theorem screening_band (h d : Nat) (hs : setbackOk h d = true)
    (hr : screeningRequired h d false = true) : 3 * h ≤ 2 * d ∧ d ≤ 2 * h := by
  simp [setbackOk, screeningRequired] at hs hr; omega

/-- A 150-foot tower: 225 feet of setback, screening to 300 feet, test radius 600. -/
example : setbackOk 150 225 = true ∧ setbackOk 150 224 = false ∧
    screeningRequired 150 300 false = true ∧ screeningRequired 150 301 false = false ∧
    testRadius 150 = 600 := by decide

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
example : shrubsRequired true 40 = 10 ∧ shrubsRequired true 20 = 8 ∧
    treesRequired true 120 1 = 3 := by decide

/-- A site excused from screening owes no shrubs or trees. -/
example : shrubsRequired (screeningRequired 100 201 false) 0 = 0 ∧
    treesRequired (screeningRequired 100 201 false) 0 1 = 0 := by decide

/-- A tower on an office building the public cannot reach needs neither fence;
an unlocked gate fails the security fence. -/
example : securityFenceOk 0 0 false false (rooftopExempt true false false) = true ∧
    screeningRequired 100 0 (rooftopExempt true false false) = false ∧
    securityFenceOk 96 4 false false false = false ∧
    securityFenceOk 96 4 true false false = true := by decide

/-- A tower exactly 1,000 feet away is within 1,000 feet. -/
example : spacingOk (some 1000) = false ∧ spacingOk (some 1001) = true := by decide

/-- A 100-foot tower needs 150 feet from a landmark. -/
example : locationOk ⟨100, false, false, 1000, false, false, false, none, some 50⟩ = false ∧
    locationOk ⟨100, false, false, 1000, false, false, false, none, some 150⟩ = true := by decide

/- A 2005 tower is not within § 28-522(c); a 1997 one is, unless the new tower
cannot take another array. -/
#guard !replacementOk ⟨date 2005 1 1, date 2005 1 1, true, true, true, 100, 100, 0, 100, 100, false⟩
#guard replacementOk ⟨date 1997 1 1, date 1997 1 1, true, true, true, 100, 120, 50, 100, 100, false⟩
#guard !replacementOk ⟨date 1997 1 1, date 1997 1 1, true, true, false, 100, 100, 0, 100, 100, false⟩

/-- Repair with no increase needs no permit; good cause saves a day-9 appeal; a
building permit obtained on day 200 is too late. -/
example : noPermitForWork false false = true ∧ noPermitForWork true false = false ∧
    appealTimely 9 0 true = true ∧ appealTimely 9 0 false = false ∧
    permitValid 200 (some 200) = false ∧ permitValid 200 (some 180) = true := by decide

/-- A spacing waiver needs a co-location reason, and the finding that no approved
tower can take the antenna, as well as the five findings. -/
example : waiverMayBeGranted true ⟨true, true, true, true, true⟩ true true [] = false ∧
    waiverMayBeGranted true ⟨true, true, true, true, true⟩ true false [.height] = false ∧
    waiverMayBeGranted true ⟨true, true, true, true, true⟩ true true [.height] = true ∧
    towerSignageOk true false = false ∧ towerLightingOk true false true = false := by decide

/-- Three of four present carry a vote; two of four do not. -/
example : commissionActs 4 3 = true ∧ commissionActs 4 2 = false ∧ commissionActs 3 3 = false := by decide

theorem fine_within_cap (f : Cents) (h : fineOk f = true) : f ≤ dollars 500 := by
  simp only [fineOk, inRange, Bool.and_eq_true] at h
  exact of_decide_eq_true h.2

/-! ### Questions for case law -/

namespace CaseLaw

def signRemoval : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-531(b) requires a tower application sign for 'a minimum of 30 \
    calendar days' and says the applicant 'shall remove the sign ... after (i) the permit is \
    obtained or (ii) the appeals process is complete.' May the sign come down after 30 days \
    while neither has happened?"
  assumed := "No: it stays until one of them (`signMayComeDown`)."

def unscreenedMinimums : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-528(e) excludes an unscreened tower site from the landscape \
    requirements 'for which any amount of linear footage of screening fence is required'. Does \
    that remove the minimum of eight shrubs and of one tree per right-of-way too?"
  assumed := "Yes (`shrubsRequired`, `treesRequired`)."

theorem signRemoval_settled : Settled signRemoval := sorry
theorem unscreenedMinimums_settled : Settled unscreenedMinimums := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28Towers
