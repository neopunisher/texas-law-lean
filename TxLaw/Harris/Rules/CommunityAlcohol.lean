import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 11, Subchapter 11A: alcoholic beverage sales near a church, school, day-care or public hospital

The Commissioners Court order (8-23-1983, amended 2-27-1996 and 9-20-2001)
prohibiting, from September 25, 2001, the sale of alcoholic beverages by a
dealer within 300 feet of a church, school, day-care center, child-care
facility or public hospital, in the unincorporated area, with the statute's
measurement rules and a direction that permit decisions conform with Alcoholic
Beverage Code §§ 109.33, 109.331 and 109.59. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the protected place, the business, how distances were measured.
2. **The text, clause by clause** – territory, date, the 300-foot rule, the
   two measurement methods and the fifth-story rule, and the conformance
   clause with what it imports from §§ 109.331 and 109.59.
3. **Statements and proofs.**

Distances in feet; dates as `yyyymmdd` numbers.

Findings stated as theorems rather than settled silently:
* The fifth-story clause says the distance "shall be a direct line across
  intersections and vertically up the building at the property line to the base
  of the floor"; § 109.33(b)(2) measures the direct line from property line to
  property line *and* the vertical rise. Read literally the county text drops
  the horizontal leg: a fifth-floor business 280 feet away and 60 feet up is
  340 feet off by the statute's measure and 90 by the literal one, so it is
  outside the prohibition on the first reading and inside it on the second
  (`fifth_story_literal_drops_horizontal`). `countyDistance` follows the
  statute; the literal reading is `literalFifthStoryDistance`.
* The school sentence's subject names "public schools, private schools,
  day-care centers or child-care facilities", but the "from the property line of"
  clause lists only "the public school, day-care center or child-care facility"
  (`private_school_missing_from_origin`). Private schools are measured the same
  way here, as § 109.33(b) does.
* § 109.331(c)–(d) exempt a day-care or child-care facility on another story of
  the same building, or in a separate building where either is on the second
  story or higher, and family homes; the county prohibition on *sales* has no
  such exceptions, while its conformance clause imports them for permit
  decisions (`daycare_story_exception_only_for_permits`).
* § 109.59 deems premises that met the distance rules when the original permit
  was granted to meet them on every renewal; the county sales prohibition
  itself says nothing of that (`grandfathered_renewal`).
* "within 300 feet" is read as 300 feet or less (a choice: the text does not
  say whether a business at exactly 300 feet is within).

Not modelled: § 109.33(a)(2)–(3) 1,000-foot rules (the order does not adopt
them), § 109.33(c) notice to schools, § 109.33(e) variances (the order grants
none). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.CommunityAlcohol

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The protected places the order names. -/
inductive Protected where
  | church
  | publicSchool
  /-- "private school, including parochial school". -/
  | privateSchool
  | dayCareCenter
  | childCareFacility
  | publicHospital
  deriving DecidableEq, Repr

/-- The two measurement methods. -/
inductive Method where
  /-- Along the property lines of the street fronts, front door to front door,
  in direct line across intersections. -/
  | frontDoor
  /-- In a direct line from property line to property line, and in direct line
  across intersections. -/
  | propertyLine
  deriving DecidableEq, Repr

/-- A dealer's place of business and its relation to one protected place. -/
structure Facts where
  place : Protected
  /-- In the territory of Harris County outside incorporated cities and towns. -/
  unincorporated : Bool := true
  /-- Sells alcoholic beverages as a dealer. -/
  dealerSells : Bool := true
  /-- Distance along the street fronts, front door to front door, feet. -/
  frontDoorFeet : Nat
  /-- Direct-line distance between property lines, feet. -/
  propertyLineFeet : Nat
  /-- The story on which the business is located (1 = ground). -/
  story : Nat := 1
  /-- Vertical rise at the property line to the base of the business's floor, feet. -/
  verticalFeet : Nat := 0
  /-- The part of the direct line that crosses intersections, feet. -/
  crossingFeet : Nat := 0
  /-- Calendar date, `yyyymmdd`. -/
  date : Nat := 20260101
  deriving DecidableEq, Repr

/-- For the § 109.331 and § 109.59 conformance clause. -/
structure PermitFacts where
  /-- § 109.331(a): permit or license under ch. 25, 28, 32, 69 or 74. -/
  listedPermitChapter : Bool := true
  /-- § 109.331(a): holds a food and beverage certificate. -/
  foodAndBeverageCertificate : Bool := false
  /-- § 109.331(c)(1): business and facility on different stories of one building. -/
  differentStoriesSameBuilding : Bool := false
  /-- § 109.331(c)(2): separate buildings, one of them on the second story or higher. -/
  separateBuildingsUpperStory : Bool := false
  /-- § 109.331(d): a family home, specialized child-care home or agency foster home. -/
  familyHome : Bool := false
  /-- § 109.59(a): a renewal, and the premises met the distance rules when the
  original permit was granted. -/
  renewalOfCompliantOriginal : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- "effective the 25th day of September 2001". -/
def effectiveDate : Nat := 20010925

/-- The distance limit, feet. -/
def limitFeet : Nat := 300

/-- Which method applies: front door for a church or public hospital; property
line for schools, day-care centers and child-care facilities. -/
def method : Protected → Method
  | .church | .publicHospital => .frontDoor
  | _ => .propertyLine

/-- The places the school sentence's "from the property line of" clause names
(the text: "the public school, day-care center or child-care facility"). -/
def namedAsOrigin : Protected → Bool
  | .publicSchool | .dayCareCenter | .childCareFacility => true
  | _ => false

/-- "on or above the fifth story of a multistory building". -/
def fifthStoryRule (f : Facts) : Bool := f.story ≥ 5

/-- The distance as § 109.33(b) measures it, which the order follows: front door,
or property line, plus the vertical rise on or above the fifth story. -/
def countyDistance (f : Facts) : Nat :=
  match method f.place with
  | .frontDoor => f.frontDoorFeet
  | .propertyLine => f.propertyLineFeet + (if fifthStoryRule f then f.verticalFeet else 0)

/-- The literal fifth-story clause: "a direct line across intersections and
vertically up the building" — crossings and rise only. -/
def literalFifthStoryDistance (f : Facts) : Nat := f.crossingFeet + f.verticalFeet

/-- The prohibition: in the unincorporated area, on or after the effective date,
no sale by a dealer within 300 feet. -/
def saleProhibited (f : Facts) : Bool :=
  f.unincorporated && f.dealerSells && effectiveDate ≤ f.date && countyDistance f ≤ limitFeet

/-- § 109.331(a), (c), (d), imported by the conformance clause for a day-care
center or child-care facility. -/
def stateDayCareRuleApplies (p : Protected) (q : PermitFacts) : Bool :=
  match p with
  | .dayCareCenter | .childCareFacility =>
      q.listedPermitChapter && !q.foodAndBeverageCertificate &&
        !q.differentStoriesSameBuilding && !q.separateBuildingsUpperStory && !q.familyHome
  | _ => true

/-- The conformance clause: "Application of this Order granting or renewing an
alcoholic beverage permit or license shall conform with" §§ 109.33, 109.331,
109.59. A permit decision is blocked by the order only where the sale is
prohibited, the state day-care rule reaches the case, and the premises are not
grandfathered under § 109.59(a). -/
def permitBlocked (f : Facts) (q : PermitFacts) : Bool :=
  saleProhibited f && stateDayCareRuleApplies f.place q && !q.renewalOfCompliantOriginal

/-! ## 3. Statements and proofs -/

/-- Exactly 300 feet is within; 301 is not (the reading taken). -/
theorem three_hundred_edge :
    saleProhibited { place := .church, frontDoorFeet := 300, propertyLineFeet := 0 } = true ∧
    saleProhibited { place := .church, frontDoorFeet := 301, propertyLineFeet := 0 } = false := by
  decide

/-- A church is measured door to door, a school line to line: the same pair of
distances can give opposite answers. -/
theorem methods_differ :
    saleProhibited { place := .church, frontDoorFeet := 500, propertyLineFeet := 200 } = false ∧
    saleProhibited { place := .publicSchool, frontDoorFeet := 500, propertyLineFeet := 200 } = true := by
  decide

/-- The fifth-story rise counts only from the fifth story up. -/
theorem fourth_story_no_rise :
    countyDistance { place := .publicSchool, frontDoorFeet := 0, propertyLineFeet := 250,
                     story := 4, verticalFeet := 40 } = 250 ∧
    countyDistance { place := .publicSchool, frontDoorFeet := 0, propertyLineFeet := 250,
                     story := 5, verticalFeet := 60 } = 310 := by decide

/-- The literal fifth-story clause drops the horizontal leg: 280 feet away and
60 up is outside 300 feet by the statute's measure (340) and inside by the
literal one (crossings 30 + rise 60). -/
theorem fifth_story_literal_drops_horizontal :
    let f : Facts := { place := .privateSchool, frontDoorFeet := 0, propertyLineFeet := 280,
                       story := 5, verticalFeet := 60, crossingFeet := 30 }
    countyDistance f = 340 ∧ literalFifthStoryDistance f = 90 := by decide

/-- The literal reading never measures more than the statute's when the crossings
are part of the direct line. -/
theorem literal_le_statute (f : Facts) (h5 : fifthStoryRule f = true)
    (hm : method f.place = .propertyLine) (hc : f.crossingFeet ≤ f.propertyLineFeet) :
    literalFifthStoryDistance f ≤ countyDistance f := by
  simp [countyDistance, literalFifthStoryDistance, hm, h5]; omega

/-- The private school is in the sentence's subject but not named as an origin. -/
theorem private_school_missing_from_origin :
    method .privateSchool = .propertyLine ∧ namedAsOrigin .privateSchool = false := by decide

/-- Nothing is prohibited before September 25, 2001, or in a city. -/
theorem before_effective_date (f : Facts) (h : f.date < 20010925) : saleProhibited f = false := by
  have : ¬ effectiveDate ≤ f.date := by simp [effectiveDate]; omega
  simp [saleProhibited, this]

theorem city_outside (f : Facts) (h : f.unincorporated = false) : saleProhibited f = false := by
  simp [saleProhibited, h]

/-- A bar on the ground floor of a building whose third floor holds a day-care
center: the sale is within the county prohibition, but § 109.331(c)(1), imported
for permit decisions, takes the case out. -/
theorem daycare_story_exception_only_for_permits :
    let f : Facts := { place := .dayCareCenter, frontDoorFeet := 0, propertyLineFeet := 0 }
    saleProhibited f = true ∧ permitBlocked f { differentStoriesSameBuilding := true } = false := by
  decide

/-- § 109.59(a): a renewal of a permit whose premises complied at the original
grant is not blocked, even if a church has since opened next door. -/
theorem grandfathered_renewal :
    let f : Facts := { place := .church, frontDoorFeet := 50, propertyLineFeet := 10 }
    saleProhibited f = true ∧ permitBlocked f { renewalOfCompliantOriginal := true } = false := by
  decide

/-- For churches, schools and hospitals the day-care exceptions do nothing. -/
theorem daycare_exceptions_irrelevant_elsewhere (q : PermitFacts) :
    stateDayCareRuleApplies .church q = true ∧ stateDayCareRuleApplies .publicHospital q = true := by
  simp [stateDayCareRuleApplies]

/-- A permit decision is never blocked where the sale is not prohibited. -/
theorem blocked_implies_prohibited (f : Facts) (q : PermitFacts) (h : permitBlocked f q = true) :
    saleProhibited f = true := by
  simp [permitBlocked] at h; exact h.1.1

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(11, "Subchapter_11A_-_Alcoholic_Beverage_Sales_Within_300_Feet_Of_Church,_School,_Day-Care_Or_Public_Hospital")]

#guard countyCitesExist countyCites

def cites : List (Code × String) := [(.AL, "109.33"), (.AL, "109.331"), (.AL, "109.59")]

#guard citesExist cites

end TxLaw.Harris.Rules.CommunityAlcohol
