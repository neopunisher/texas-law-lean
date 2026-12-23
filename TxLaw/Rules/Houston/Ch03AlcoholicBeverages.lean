import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 3: alcoholic beverages

Written from the printed code (Supplement No. 92; Chapter 3 as amended by
Ord. No. 2023-1001 and Ord. No. 2025-742). Written out:

* § 3-1: the grocery-store test and the permits that are not "permits";
* § 3-2: the 300-foot rule near churches, schools and hospitals, the
  1,000-foot alcohol-free school zone, and its exceptions: grocery stores,
  the 1940 grandfather, the downtown hotel test, restaurants near public
  schools, and the block-face count in mixed-use/entertainment zones;
* § 3-3: open containers and public drinking downtown, with the defenses;
* § 3-4: 300-foot zones around day-care centers, the 75% residential-area
  test with its one-eighth-acre count, the signs and the exceptions;
* §§ 3-16, 3-17: the city fee at half the state fee; § 3-19 the receipt;
  § 3-20 posting it; § 3-21 the $10–$200 fine; § 3-22 refunds.

Distances are in feet, areas in square feet, money in cents.

What the text leaves open, each stated as a theorem:

* **Not posting the receipt can cost more than not paying.** Selling without
  paying the city fee is fined $10 to $200 (§ 3-21); failing to display the
  receipt (§ 3-20) has no penalty of its own, so § 1-6's general penalty of
  up to $500 a day applies (`display_costs_more_than_nonpayment`).
* **The residential-area circle is centered on a dealer that may not exist.**
  § 3-4(a) recommends a day-care zone "only if the day-care center ... is
  located in a residential area", but defines that area by a circle whose
  center is "the midpoint of ... the tract on which the dealer's premises are
  located". When a zone is proposed there may be no dealer; and with two
  dealers the same day-care center can be in and out of a residential area
  (`residential_area_depends_on_dealer`).
* **Two prorations for a local-option refund.** § 3-22(a)(1) limits the
  refund to "the unexpired term", (b) prorates "on the basis of the date of
  surrender of the fee receipt"; when the receipt is surrendered after the
  election closes the business, they differ (`local_option_two_prorations`).
* **The restaurant exception and the alcohol-free school zone.** § 3-2(g)
  lifts subsection (a) for a restaurant "as related to its proximity to a
  public school"; whether that reaches the 1,000-foot alcohol-free school
  zone, also in (a), is open (`restaurant_in_school_zone_two_readings`).
* **An upper-story bar needs three bars below it.** § 3-2(h)(4) frees a
  "street level alcohol premises" when "not more than two other" are at street
  level on the block face, and "Alternatively, if three premises already exist
  at street level", lets "additional premises" exist "only if they are
  concealed" (basement or second story up). Read literally, a concealed
  premises on a block face with fewer than three street-level premises falls
  under neither clause and gets no (h)(4) exception, though one on a block
  face with three does (`concealed_needs_three_at_street_level`). Read
  instead as only limiting where the fourth may go, concealed premises are
  always allowed.

Not a finding: four or more street-level premises are closed by the first
clause ("not more than two other"), so the street-level count cannot pass
three by (h)(4) (`block_face_street_level_stays_at_three`).

Also proved: the half-fee rule and § 1-13's CPI increase cannot both hold
under Alcoholic Beverage Code § 11.38's half-fee cap, which § 1-13(d)(1)
resolves by excluding fees under "other limitations"
(`cpi_on_half_fee_would_breach_cap`).

Not modelled: how § 109.33 measures distance; the T.A.B.C. permit types beyond
the names § 3-4(b) lists; rule-making (§ 3-15); the tax collector's
examination (§ 3-18). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch03AlcoholicBeverages

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Alcoholic Beverage Code §§ 109.33 and 109.59 (distance and its
measurement, cited by § 3-2), 11.38 and 61.36 (the city's half-fee), Education
Code § 38.007 (alcohol-free school zones), Human Resources Code § 42.002
(day-care definitions, § 3-4(b)). -/
def cites : List (Code × String) :=
  [(.AL, "109.33"), (.AL, "109.59"), (.AL, "11.38"), (.AL, "61.36"), (.ED, "38.007"),
   (.HR, "42.002")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["3-1", "3-2", "3-3", "3-4", "3-16", "3-17", "3-19", "3-20", "3-21", "3-22"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## § 3-1: definitions -/

/-- § 3-1 "Alcoholic beverage": "more than one-half of one percent of alcohol
by volume". In tenths of a percent. -/
def alcoholic (tenthsPct : Nat) : Bool := 5 < tenthsPct

/-- The facts of a store, for the § 3-1 grocery-store test. -/
structure Store where
  floorSqFt : Nat
  generalLineOfFood : Bool
  /-- gross receipts excluding motor-fuel-taxed items, and the part from wine,
  beer and malt liquor, in cents -/
  receiptsExFuel : Nat
  wineBeerReceipts : Nat
  onPremisesConsumption : Bool
  sellsSpirits : Bool
  deriving DecidableEq, Repr

/-- § 3-1 "Grocery store means an establishment which has at least 10,000
square feet of interior floor space, selling ... a general line of food";
"Excluded ... are establishments that derive more than 25 percent of gross
receipts ... from the sale of wine, beer and malt liquors; also excluded are
establishments that allow on-premises consumption or that sell distilled spirits." -/
def groceryStore (s : Store) : Bool :=
  decide (10000 ≤ s.floorSqFt) && s.generalLineOfFood &&
  decide (s.wineBeerReceipts * 100 ≤ 25 * s.receiptsExFuel) &&
  !s.onPremisesConsumption && !s.sellsSpirits

/-- Exactly 25% of receipts from wine and beer still qualifies; a cent more does not. -/
example : groceryStore ⟨10000, true, 400, 100, false, false⟩ = true := by decide
example : groceryStore ⟨10000, true, 400, 101, false, false⟩ = false := by decide
example : groceryStore ⟨9999, true, 400, 0, false, false⟩ = false := by decide

/-- T.A.B.C. permits, as far as § 3-1 sorts them. -/
inductive TabcPermit where
  /-- § 3-1 "Permit" a.: agent's, airline, industrial, carrier's, private
  carrier's, private club registration, local cartage, storage, temporary wine
  and beer retailer's -/
  | excludedKind
  /-- b. a wine and beer retailer's permit for a dining, buffet or club car -/
  | diningCar
  /-- c. a mixed beverage permit; months since issued -/
  | mixedBeverage (monthsSinceIssue : Nat)
  | other
  deriving DecidableEq, Repr

/-- § 3-1 "Permit means any permit issued pursuant to the T.A.B.C., except":
a., b., and "c. A mixed beverage permit during the three-year period following
the issuance". -/
def isPermit : TabcPermit → Bool
  | .excludedKind | .diningCar => false
  | .mixedBeverage m => 36 ≤ m
  | .other => true

/-! ## § 3-2: distance from church, school, hospital -/

/-- What lies near the place of business. -/
inductive Protected where
  | church | publicSchool | publicHospital | privateSchool
  deriving DecidableEq, Repr

/-- The facts for § 3-2. -/
structure Dealer where
  /-- distance (feet, measured per § 109.33) to the nearest of each -/
  nearest : Protected → Option Nat
  inAlcoholFreeSchoolZone : Bool
  /-- the zone is around a public school -/
  zoneAroundPublicSchool : Bool
  grocery : Bool
  /-- (b) operated at the same address since April 24, 1940, continuously
  under a permit, promptly renewed, never lapsed, suspended or transferred
  except per (c) -/
  grandfathered1940 : Bool
  /-- (f) the downtown-hotel test holds -/
  hotelException : Bool
  /-- (g) a restaurant meeting (g)(1)–(2) with the planning director's approval -/
  restaurantException : Bool
  /-- (h) qualifies within a mixed land use/entertainment zone -/
  mixedUseException : Bool

/-- § 3-2(a): "within 300 feet of any church, public elementary, junior high or
high school, or public hospital or within 300 feet of a 'private school'". -/
def within300 (d : Dealer) (p : Protected) : Bool :=
  match d.nearest p with
  | some ft => ft ≤ 300
  | none => false

/-- § 3-2(g), first reading: the restaurant exception lifts only the 300-foot
rule for a public school. -/
def restaurantLiftsZoneNarrow (_d : Dealer) : Bool := false

/-- § 3-2(g), second reading: "as related to its proximity to a public school"
also reaches a 1,000-foot alcohol-free zone around a public school. -/
def restaurantLiftsZoneBroad (d : Dealer) : Bool := d.zoneAroundPublicSchool

/-- § 3-2(a), with its exceptions: the grocery store in (a), and the
defenses of (d) "(b), (c), (f), (g), and (h)". `broad` picks the reading of (g). -/
def unlawfulSale (broad : Bool) (d : Dealer) : Bool :=
  let near (p : Protected) : Bool :=
    within300 d p && !(d.restaurantException && p == .publicSchool)
  let zone := d.inAlcoholFreeSchoolZone &&
    !(d.restaurantException && (if broad then restaurantLiftsZoneBroad d else restaurantLiftsZoneNarrow d))
  (near .church || near .publicSchool || near .publicHospital || near .privateSchool || zone) &&
  !d.grocery && !d.grandfathered1940 && !d.hotelException && !d.mixedUseException

/-- A restaurant 600 feet from a public school, inside an alcohol-free zone
around that school. -/
def zoneRestaurant : Dealer where
  nearest := (fun p => if p == .publicSchool then some 600 else none)
  inAlcoholFreeSchoolZone := true
  zoneAroundPublicSchool := true
  grocery := false
  grandfathered1940 := false
  hotelException := false
  restaurantException := true
  mixedUseException := false

theorem restaurant_in_school_zone_two_readings :
    unlawfulSale false zoneRestaurant = true ∧ unlawfulSale true zoneRestaurant = false := by
  decide

/-- A dealer whose only neighbor is `p`, `ft` feet away, outside any zone. -/
def nearOnly (p : Protected) (ft : Nat) (restaurant : Bool) : Dealer :=
  { zoneRestaurant with
    nearest := (fun q => if q == p then some ft else none)
    inAlcoholFreeSchoolZone := false
    restaurantException := restaurant }

/-- The restaurant exception does not reach a private school: a restaurant
200 feet from one is barred, 200 feet from a public school it is not. -/
theorem restaurant_exception_public_only :
    unlawfulSale false (nearOnly .privateSchool 200 true) = true ∧
    unlawfulSale false (nearOnly .publicSchool 200 true) = false := by
  decide

/-- 300 feet exactly is "within"; 301 is not. **A choice:** "within" includes 300. -/
example : unlawfulSale false (nearOnly .church 300 false) = true := by decide
example : unlawfulSale false (nearOnly .church 301 false) = false := by decide

/-- § 3-2(e): the council "may designate areas within 1,000 feet of public
schools" (or private schools), on the school's written request. -/
def zoneDesignable (distanceFt : Nat) (writtenRequest : Bool) : Bool :=
  writtenRequest && decide (distanceFt ≤ 1000)

/-- § 3-2(f): the downtown hotel test. -/
structure Hotel where
  inCBD : Bool
  costPerRoom : Cents
  rooms : Nat
  threeMealsToPublic : Bool
  avgDailyRate : Cents
  roomServiceHours : Nat
  /-- (3) in the same structure, integral; a bar run by the owner or operator -/
  sameStructureIntegral : Bool
  /-- (4)a.–d.: interior access, no exterior signage or indicia, no outside seating -/
  concealed : Bool
  deriving DecidableEq, Repr

/-- § 3-2(f)(1)–(4): "central business district"; "total project cost per room
of $100,000.00, or more"; "80 or more separately rentable guest sleeping
accommodations"; three meals; "average daily room rental rate of $100.00 or
more"; "15 hours or more of on premises room service". -/
def hotelQualifies (h : Hotel) : Bool :=
  h.inCBD && decide (dollars 100_000 ≤ h.costPerRoom) && decide (80 ≤ h.rooms) &&
  h.threeMealsToPublic && decide (dollars 100 ≤ h.avgDailyRate) &&
  decide (15 ≤ h.roomServiceHours) && h.sameStructureIntegral && h.concealed

example : hotelQualifies ⟨true, dollars 100_000, 80, true, dollars 100, 15, true, true⟩ = true := by decide
example : hotelQualifies ⟨true, dollars 100_000, 79, true, dollars 100, 15, true, true⟩ = false := by decide

/-- § 3-2(h)(1): a mixed-use zone "shall be at least ten acres or ten city
blocks in size". Square feet (an acre is 43,560). -/
def zoneLargeEnough (sqFt blocks : Nat) : Bool := decide (435600 ≤ sqFt) || decide (10 ≤ blocks)

/-- § 3-2(h)(4): a street-level premises is allowed "provided that not more
than two other alcohol premises exists at street level in the same block face";
"if three premises already exist ... additional premises may exist, but only if
they are concealed" (basement or second story up, no visible indicia).
"three" read as "three or more". `literal`: a concealed premises is allowed
only under the second clause; otherwise always. -/
inductive Placement where
  | streetLevel | concealed
  deriving DecidableEq, Repr

def blockFaceAllows (literal : Bool) (othersAtStreetLevel : Nat) : Placement → Bool
  | .streetLevel => othersAtStreetLevel ≤ 2
  | .concealed => !literal || decide (3 ≤ othersAtStreetLevel)

/-- New street-level premises on a block face, one at a time, allowed under
(h)(4): the count stays at most three. -/
theorem block_face_street_level_stays_at_three (l : Bool) (n : Nat)
    (hok : blockFaceAllows l n .streetLevel = true) : n + 1 ≤ 3 := by
  simp [blockFaceAllows] at hok; omega

/-- A fourth premises may still open, concealed. -/
example : blockFaceAllows true 3 .streetLevel = false ∧ blockFaceAllows true 3 .concealed = true := by
  decide

/-- Read literally, a second-story bar over a block face with one street-level
bar has no (h)(4) exception; with three below, it does. -/
theorem concealed_needs_three_at_street_level :
    blockFaceAllows true 1 .concealed = false ∧ blockFaceAllows true 3 .concealed = true ∧
    blockFaceAllows false 1 .concealed = true := by decide

/-! ## § 3-3: central business district -/

/-- Where the act happened, for the § 3-3(d) defenses. -/
inductive Place where
  | motorVehicle | buildingNotCityControlled | residence
  /-- a sports venue or special event lot, during the authorized hours -/
  | sportsVenueAuthorizedHours
  | sportsVenueOtherHours
  | licensedPremises
  | street
  | cityBuilding
  deriving DecidableEq, Repr

/-- § 3-3(d): "It is a defense to prosecution ... that the alleged offense took
place in a motor vehicle; in a building not owned or controlled by the city; in
a residential structure; on the premises of a sports venue or special event lot
during the hours authorized ...; or on licensed premises". -/
def cbdDefense : Place → Bool
  | .motorVehicle | .buildingNotCityControlled | .residence | .sportsVenueAuthorizedHours
  | .licensedPremises => true
  | _ => false

/-- § 3-3(b), (c): "possession of an open container" or "public consumption"
in the central business district. -/
def cbdOffense (inCBD openContainer publicConsumption : Bool) (p : Place) : Bool :=
  inCBD && (openContainer || publicConsumption) && !cbdDefense p

example : cbdOffense true true false .street = true := rfl
example : cbdOffense true true false .sportsVenueOtherHours = true := rfl
/-- A city-owned building is not a defense. -/
example : cbdOffense true true false .cityBuilding = true := rfl
example : cbdOffense true true false .motorVehicle = false := rfl

/-! ## § 3-4: day-care centers -/

/-- A tract within the 1,500-foot circle. -/
inductive Tract where
  | residential
  /-- multifamily, by tax-records area in square feet -/
  | multifamily (sqFt : Nat)
  | nonresidential
  deriving DecidableEq, Repr

/-- § 3-4(a): "each one-eighth acre of land or fraction thereof shall be
equivalent to one residential tract". One-eighth acre is 5,445 square feet. -/
def tractCount : Tract → Nat
  | .residential => 1
  | .multifamily a => (a + 5444) / 5445
  | .nonresidential => 1

def residentialCount : Tract → Nat
  | .nonresidential => 0
  | t => tractCount t

/-- § 3-4(a): "an area in which 75 percent or more of the tracts within a
circular area ... are residential in character". **A choice:** multifamily
tracts counted multiply in the whole as well as the residential part. -/
def residentialArea (ts : List Tract) : Bool :=
  decide (75 * (ts.map tractCount).sum ≤ 100 * (ts.map residentialCount).sum)

/-- Two-fifths of an acre of apartments counts as four tracts. -/
example : tractCount (.multifamily 17424) = 4 := by decide
/-- Any fraction counts as one: 5,446 square feet is two tracts. -/
example : tractCount (.multifamily 5446) = 2 := by decide

/-- The circle is centered on "the tract on which the dealer's premises are
located"; with the same day-care center, two dealers can see different
circles. Dealer A's circle: three homes and a shop (75%). Dealer B's: two
homes and two shops (50%). -/
theorem residential_area_depends_on_dealer :
    residentialArea [.residential, .residential, .residential, .nonresidential] = true ∧
    residentialArea [.residential, .residential, .nonresidential, .nonresidential] = false := by
  decide

/-- An apartment complex lifts a mixed circle over 75%. -/
example : residentialArea [.multifamily 17424, .nonresidential, .residential] = true := by decide

/-- § 3-4(b): the T.A.B.C. chapters the zone binds. -/
inductive Chapter where
  | ch25 | ch28 | ch32 | ch69 | ch74 | other
  deriving DecidableEq, Repr

/-- The facts for a sale near a day-care center. -/
structure DaycareSale where
  zoneDesignated : Bool
  dealerInResidentialArea : Bool
  chapter : Chapter
  distanceFt : Nat
  /-- (c)(1)–(4) -/
  foodAndBeverageCertificate : Bool
  differentStories : Bool
  separateBuildingsOneUpstairs : Bool
  sameOwnerTracts : Bool
  /-- (c)(5): sales authorized before the day-care use began; months from the
  old permit's end to the new application, if any -/
  priorUse : Option (Option Nat)
  deriving DecidableEq, Repr

/-- § 3-4(c)(5): authorized before the day-care center, and "a new application
... is filed ... not later than one year after" the old permit ended. `none`
inside: the old permit is still running. **A choice:** a year is 12 months. -/
def priorUseExempt : Option (Option Nat) → Bool
  | some none => true
  | some (some m) => m ≤ 12
  | none => false

/-- § 3-4(b), (c): "unlawful for any dealer in a residential area holding a
permit or license under" chapters 25, 28, 32, 69 or 74 "to sell alcohol within
300 feet of a day-care center", unless an exception of (c) applies. -/
def daycareViolation (s : DaycareSale) : Bool :=
  s.zoneDesignated && s.dealerInResidentialArea && s.chapter != .other &&
  decide (s.distanceFt ≤ 300) &&
  !(s.foodAndBeverageCertificate || s.differentStories || s.separateBuildingsOneUpstairs ||
    s.sameOwnerTracts || priorUseExempt s.priorUse)

example : daycareViolation ⟨true, true, .ch28, 250, false, false, false, false, some (some 13)⟩ = true := by
  decide
example : daycareViolation ⟨true, true, .ch28, 250, false, false, false, false, some (some 12)⟩ = false := by
  decide

/-- § 3-4(d)(2): signs "at least 24 inches by 36 inches", posted "for a
minimum of 30 days", every letter "at least one and one-half inches by two
inches". Half-inches. -/
structure Sign where
  widthHalfIn : Nat
  heightHalfIn : Nat
  daysPosted : Nat
  letterWHalfIn : Nat
  letterHHalfIn : Nat
  deriving DecidableEq, Repr

def signOk (s : Sign) : Bool :=
  (decide (48 ≤ s.widthHalfIn ∧ 72 ≤ s.heightHalfIn) || decide (72 ≤ s.widthHalfIn ∧ 48 ≤ s.heightHalfIn)) &&
  decide (30 ≤ s.daysPosted) && decide (3 ≤ s.letterWHalfIn) && decide (4 ≤ s.letterHHalfIn)

example : signOk ⟨48, 72, 30, 3, 4⟩ = true := by decide
example : signOk ⟨48, 72, 29, 3, 4⟩ = false := by decide

/-- § 3-4(a), (g): a zone may be created around a day-care center in a
residential area, never in "a high density mixed land use development"; it
lasts "for as long as the ... center ... remains under the same ownership and
retains its license". -/
def zoneMayBeCreated (inResidentialArea highDensityMixedUse : Bool) : Bool :=
  inResidentialArea && !highDensityMixedUse

def zoneContinues (sameOwnership licensed : Bool) : Bool := sameOwnership && licensed

/-! ## §§ 3-16, 3-17: the city fee -/

/-- §§ 3-16, 3-17: "a city fee in an amount equal to one-half the
corresponding state license [permit] fee". Cents. **A choice:** half of an odd
number of cents rounds down. -/
def cityFee (stateFee : Cents) : Cents := stateFee / 2

/-- § 3-17 with § 3-1: no city permit fee for a mixed beverage permit in its
first three years, because it is not a "permit". -/
def cityPermitFeeDue (p : TabcPermit) (stateFee : Cents) : Cents :=
  if isPermit p then cityFee stateFee else 0

example : cityPermitFeeDue (.mixedBeverage 35) 600000 = 0 := by decide
example : cityPermitFeeDue (.mixedBeverage 36) 600000 = 300000 := by decide

/-- The state cap (Alcoholic Beverage Code §§ 11.38(a), 61.36(a)): city fees "may
not exceed one-half the statutory fee provided in this code as of August 31,
2021"; `stateFee` is that fee. Not `Common.withinStateCap` (Local Government
Code § 54.001(b)'s fine ceilings): this is the Alcoholic Beverage Code's fee cap. -/
def withinHalfFeeCap (stateFee fee : Cents) : Bool := 2 * fee ≤ stateFee

/-- § 1-13's CPI increase (a positive `bp` basis points), cents rounded down. -/
def cpiAdjust (fee : Cents) (bp : Nat) : Cents := fee + fee * bp / 10000

/-- Raised 2% under § 1-13, the city's half fee on a $1,000 state fee would
break the state cap; § 1-13(d)(1) excludes fees under "other limitations". -/
theorem cpi_on_half_fee_would_breach_cap :
    withinHalfFeeCap (dollars 1_000) (cityFee (dollars 1_000)) = true ∧
    withinHalfFeeCap (dollars 1_000) (cpiAdjust (cityFee (dollars 1_000)) 200) = false := by decide

/-- The city's half fee is within the cap when the state fee it halves is no more
than the statutory fee of August 31, 2021 (in particular when it is that fee). -/
theorem city_fee_within_cap (current statutory2021 : Nat) (h : current ≤ statutory2021) :
    withinHalfFeeCap statutory2021 (cityFee current) = true := by
  unfold withinHalfFeeCap cityFee
  exact decide_eq_true (show 2 * (current / 2) ≤ statutory2021 by omega)

/-- If the state fee now charged is above the statutory fee of August 31, 2021,
half of it is above the cap: a $1,200 fee against a $1,000 statutory fee. -/
theorem city_fee_above_2021_cap :
    withinHalfFeeCap (dollars 1_000) (cityFee (dollars 1_200)) = false := by decide

/-! ## §§ 3-19 to 3-21: receipt, posting, payment before sale -/

/-- § 3-19: the receipt sets forth "the name of the licensee or permittee, the
address of the premises, a description of the permit or license, the permit or
license number, the date issued, and the amount paid". -/
structure Receipt where
  name : Bool
  address : Bool
  description : Bool
  number : Bool
  dateIssued : Bool
  amountPaid : Bool
  deriving DecidableEq, Repr

def receiptComplete (r : Receipt) : Bool :=
  r.name && r.address && r.description && r.number && r.dateIssued && r.amountPaid

/-- § 3-21: "a fine of not less than $10.00 nor more than $200.00". -/
def nonpaymentFine : Cents × Cents := (dollars 10, dollars 200)

/-- § 3-21: selling "without first having paid any applicable city fees or
without having submitted an administratively complete application". -/
def nonpaymentOffense (sold paid completeApplication : Bool) : Bool :=
  sold && (!paid || !completeApplication)

/- § 3-20: "Failure ... to display his city fee receipt ... shall be
unlawful", with no penalty stated; § 1-6(a): "a fine of not exceeding $500.00",
"Each day ... a separate offense": `Common.generalMaxFine` over `days` days. -/

/-- § 3-21 states no per-day count; § 1-6(a)'s "Each day" rule reaches it too. -/
def nonpaymentMaxFine (days : Nat) : Cents := perDay nonpaymentFine.2 days

/-- On any day, failing to post a receipt can be fined more than selling
without paying at all. -/
theorem display_costs_more_than_nonpayment (days : Nat) (h : 0 < days) :
    nonpaymentMaxFine days < generalMaxFine days := by
  show 200 * 100 * days < 500 * 100 * days
  omega

/-! ## § 3-22: refunds -/

/-- § 3-22(a): the grounds for a refund. -/
inductive RefundGround where
  /-- (1) a local option election ends the business -/
  | localOption
  /-- (2) TABC lets the application be withdrawn and refunds -/
  | tabcWithdrawal
  /-- (3) issued through an error exclusive to city personnel -/
  | cityError
  deriving DecidableEq, Repr

/-- The facts of a refund request. Days of the fee's term. -/
structure Refund where
  ground : RefundGround
  fee : Cents
  termDays : Nat
  /-- days the premises operated under the receipt -/
  operatedDays : Nat
  /-- day of the term the business had to stop (local option) -/
  stopDay : Nat
  /-- day of the term the receipt was surrendered -/
  surrenderDay : Nat
  processingFee : Cents
  deriving DecidableEq, Repr

/-- § 3-22(a): "Except as provided in item (1) above, no refund shall ever be
allowable where a ... premises has been operated for any length of time". -/
def refundAllowed (r : Refund) : Bool := r.ground == .localOption || r.operatedDays == 0

/-- § 3-22(a)(1): "the proportionate amount ... covering the unexpired term". -/
def proratedByStop (r : Refund) : Cents := r.fee * (r.termDays - r.stopDay) / r.termDays

/-- § 3-22(b): "prorated on the basis of the date of surrender of the fee receipt". -/
def proratedBySurrender (r : Refund) : Cents := r.fee * (r.termDays - r.surrenderDay) / r.termDays

/-- § 3-22(c), (d): the processing fee, except for city error, which is
"refunded in full"; "If the amount of the refund ... is less than the amount of
the refund processing fee, then no refund shall be made." -/
def netRefund (gross : Cents) (r : Refund) : Cents :=
  if r.ground == .cityError then r.fee
  else if gross < r.processingFee then 0 else gross - r.processingFee

/-- An election ends the business on day 100 of a 360-day term; the receipt is
surrendered on day 190. The two prorations differ by a quarter of the fee. -/
theorem local_option_two_prorations :
    let r : Refund := ⟨.localOption, 36000, 360, 100, 100, 190, 0⟩
    proratedByStop r = 26000 ∧ proratedBySurrender r = 17000 := by decide

/-- Issued by city error and never used: the whole fee comes back, with no
processing fee. Used for a day: nothing. -/
theorem city_error_full_or_nothing :
    let r : Refund := ⟨.cityError, 36000, 360, 0, 0, 10, 2500⟩
    refundAllowed r = true ∧ netRefund 0 r = 36000 ∧
    refundAllowed { r with operatedDays := 1 } = false := by decide

/-- A refund smaller than the processing fee is no refund. -/
example : netRefund 2000 ⟨.tabcWithdrawal, 36000, 360, 0, 0, 0, 2500⟩ = 0 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def restaurantAndZone : OpenQuestion where
  sections := [(.AL, "109.33"), (.ED, "38.007")]
  question := "Houston Code § 3-2(g): does the restaurant exception 'as related to its \
    proximity to a public school' reach an alcohol-free school zone around a public school?"
  assumed := "Both readings modelled (`unlawfulSale false`, `unlawfulSale true`)."

def residentialCircleCenter : OpenQuestion where
  sections := [(.HR, "42.002")]
  question := "Houston Code § 3-4(a): when a day-care zone is proposed, where is the \
    1,500-foot residential-area circle centered, the definition naming 'the tract on \
    which the dealer's premises are located'?"
  assumed := "The circle is taken as given for each dealer (`residentialArea`); the zone \
    test can differ by dealer."

def refundProration : OpenQuestion where
  sections := [(.AL, "11.38")]
  question := "Houston Code § 3-22(a)(1), (b): is a local-option refund prorated from the \
    day the business had to stop or from the day the receipt is surrendered?"
  assumed := "Both modelled (`proratedByStop`, `proratedBySurrender`)."

def concealedPremises : OpenQuestion where
  sections := [(.AL, "109.33")]
  question := "Houston Code § 3-2(h)(4): may a concealed (basement or upper-story) alcohol \
    premises in a mixed land use/entertainment zone disregard subsection (a) when fewer \
    than three premises exist at street level on the block face?"
  assumed := "Both modelled (`blockFaceAllows true`, `blockFaceAllows false`)."

theorem restaurantAndZone_settled : Settled restaurantAndZone := sorry
theorem residentialCircleCenter_settled : Settled residentialCircleCenter := sorry
theorem refundProration_settled : Settled refundProration := sorry
theorem concealedPremises_settled : Settled concealedPremises := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch03AlcoholicBeverages
