import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article VI: hotels

Written from the printed code (Supplement No. 92): Division 1, §§ 28-201 to
28-210, where a hotel may be built (frontage, entrances, distances to
schools and parks, buffers, residential areas, variances); and Division 2,
§§ 28-211 to 28-216, human-trafficking training, signs and the fines for them.

What the text leaves open, each stated as a theorem:

* **§ 28-212(g) charges its late fee for failing "subsection (e)"** (training
  new hires within 30 days), but speaks of "the date of the certification",
  which is subsection (f), the March 31 certificate (`late_fee_points_at_e`).
* **One primary entrance allows no secondary one.** Secondary entrances may
  not exceed "75 percent of the total of primary entrances either in number or
  aggregate width"; with one primary entrance, even one secondary entrance is
  100 percent (`one_primary_no_secondary`). This rests on reading "either in
  number or aggregate width" as two limits that both bind; if either test
  alone suffices, a narrow secondary entrance beside one wide primary passes
  on width (`one_primary_width_reading`).
* **The March deadlines meet exactly.** An employee hired on March 1 must be
  trained within 30 days, by March 31, the day the certificate covering
  everyone "hired by March 1" is due (`march_deadlines_meet`).
* **"In each direction".** A residential street is one where 30 percent of the
  frontage "consists, in each direction along the blockface," of residential
  yards. **A choice:** each direction must reach 30 percent; pooling both
  gives a different answer (`residential_street_readings_differ`).
* **The residential test area exists only where (a)(5) needs it.** Its radius
  is set for hotels of 75 or fewer units, and (a)(5) applies only to them
  (`test_area_covers_a5`).

Not modelled: the central business district's boundaries and the parking
management area beyond their square-footage test; variance hardship findings
(§ 28-209(a), Bool inputs); appeals by § 42-87 (§ 28-206); training content;
that primary entrances open onto the § 28-202(a)(1) street.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28Hotels

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State authority for the § 1-6 fine the article uses. -/
def cites : List (Code × String) := [(.LG, "54.001"), (.LG, "51.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-201", "28-202", "28-203", "28-204", "28-205", "28-207", "28-208", "28-209",
   "28-211", "28-212", "28-213", "28-214", "28-215"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions: § 28-201 -/

/-- "Bed and breakfast facility": "A building on residential property with rooms
for rent on a daily basis, with a resident owner, occupant or manager and no
more than ten sleeping rooms for rent." -/
def isBedAndBreakfast (rooms : Nat) (onResidentialProperty rentsDaily residentManager : Bool) : Bool :=
  onResidentialProperty && rentsDaily && residentManager && rooms ≤ 10

/-- "Parking management area": "a minimum of 3,500,000 square feet of gross
floor area and a minimum floor area ratio of one". FAR in hundredths. -/
def isParkingManagementArea (grossSqFt farHundredths : Nat) (unifiedMgmt nearTransit : Bool) : Bool :=
  3_500_000 ≤ grossSqFt && 100 ≤ farHundredths && unifiedMgmt && nearTransit

/-- "Residential test area": radius "1,500 feet" for "50 or fewer separately
rentable units", "1,000 feet" for "51 through 75"; none above. -/
def testRadius (units : Nat) : Option Nat :=
  if units ≤ 50 then some 1_500 else if units ≤ 75 then some 1_000 else none

/-- A tract in the test area, with multi-unit tracts counted "on the basis of
each one-eighth acre of land, or any fraction thereof ... within the test
area". Square feet (5,445 to an eighth acre). -/
inductive Tract where
  | residence
  | multiUnit (sqFtInArea : Nat)
  | other
  deriving DecidableEq, Repr

def Tract.weight : Tract → Nat
  | .multiUnit a => (a + 5_444) / 5_445
  | _ => 1

def Tract.isRes : Tract → Bool
  | .other => false
  | _ => true

/-- "Residential area": "50 percent or more residential tracts". -/
def residentialArea (ts : List Tract) : Bool :=
  let res := ((ts.filter Tract.isRes).map Tract.weight).sum
  let tot := (ts.map Tract.weight).sum
  0 < tot && tot ≤ 2 * res

/-- "Residential street": "30 percent or more of the frontage ... within a
distance of 250 feet or the distance to the nearest four-way public street
intersection, whichever is greater, from the tract ... consists, in each
direction along the blockface, of front, side or rear yards of residential
uses". Frontage in feet. -/
def measuredLength (distToIntersection : Nat) : Nat := max 250 distToIntersection

/-- `directions`: for each direction along the blockface from the tract, the
residential and the total frontage, both sides of the street. **A choice:**
every direction must reach 30 percent. -/
def residentialStreet (directions : List (Nat × Nat)) : Bool :=
  !directions.isEmpty && directions.all fun (res, tot) => 0 < tot && 3 * tot ≤ 10 * res

/-- "Suites hotel": at least 75 units "with service facilities; provided that the
service facilities may not include a restaurant or cocktail lounge", a kitchen
in each, at least 75 percent suites, no rental under 24 hours. -/
def isSuitesHotel (units suites : Nat) (serviceFacilities kitchens noRestaurant minimum24h : Bool) : Bool :=
  75 ≤ units && serviceFacilities && 3 * units ≤ 4 * suites && kitchens && noRestaurant && minimum24h

/-! ## 2. Location: § 28-202 -/

/-- § 28-202(a)(1): the street the tract has direct frontage on and takes
primary access from. -/
structure FrontStreet where
  majorThoroughfare : Bool
  residential : Bool
  limitedAccessHighway : Bool
  movingLanes : Nat
  connectsToNonresidentialMajor : Bool

/-- § 28-202(a)(1): a. "At least one major thoroughfare that is not a
residential street"; b. a limited-access highway; or c. a street "not a
residential street" with "at least four lanes of moving traffic" that connects
to such a thoroughfare, which may be residential for "the conversion of an
existing apartment complex of 75 or more units to a suites hotel".
`aptUnitsToSuites`: the units of an apartment complex being so converted. -/
def frontageOk (s : FrontStreet) (aptUnitsToSuites : Option Nat) : Bool :=
  (s.majorThoroughfare && !s.residential) || s.limitedAccessHighway ||
    (4 ≤ s.movingLanes && s.connectsToNonresidentialMajor &&
      (!s.residential || aptUnitsToSuites.any (75 ≤ ·)))

/-- § 28-202(a)(4): "No premises located on a residential street shall be
converted to a suites hotel other than an apartment complex with 75 or more
units." `aptUnits`: `none` if the premises is not an apartment complex. -/
def suitesConversionOk (onResidentialStreet : Bool) (aptUnits : Option Nat) : Bool :=
  !onResidentialStreet || aptUnits.any (75 ≤ ·)

/-- § 28-202(a)(1): an entrance, in feet. -/
structure Entrances where
  primaryWidths : List Nat
  secondaryWidths : List Nat

/-- Primaries "at least 20 feet in width"; secondaries "not more than 15 feet
in width" and not more than "75 percent of the total of primary entrances
either in number or aggregate width". **A choice:** both the number and the
width limit apply. -/
def entrancesOk (e : Entrances) : Bool :=
  e.primaryWidths.all (20 ≤ ·) && e.secondaryWidths.all (· ≤ 15) &&
  4 * e.secondaryWidths.length ≤ 3 * e.primaryWidths.length &&
  4 * e.secondaryWidths.sum ≤ 3 * e.primaryWidths.sum

/-- § 28-202(a)(2): no shared-street frontage within 750 feet of a school,
library, church, day care, health facility or park, unless "120 or more
separately rentable units and service facilities". -/
def sharedStreetOk (units : Nat) (serviceFacilities sharesStreet : Bool) (distFt : Nat) : Bool :=
  (120 ≤ units && serviceFacilities) || !sharesStreet || 750 < distFt

/-- § 28-202(a)(3): the buffer along a residential line, in feet. -/
structure Buffer where
  setbackFt : Nat
  canopyTrees : Nat
  ornamentalTrees : Nat
  shrubs : Nat
  fenceFt : Nat
  solidWoodOrMasonry : Bool

/-- Counts "per 100 lineal feet", rounded up. -/
def per100 (n lineFt : Nat) : Nat := (n * lineFt + 99) / 100

/-- The buffer requirements, § 28-202(a)(3)a.–e. -/
inductive BufferItem where
  | setback | canopyTrees | ornamentalTrees | shrubs | fence
  deriving DecidableEq, Repr

def bufferItems : List BufferItem := [.setback, .canopyTrees, .ornamentalTrees, .shrubs, .fence]

/-- e.: "Solid wood or masonry fence at least eight feet in height." -/
def BufferItem.met (lineFt : Nat) (b : Buffer) : BufferItem → Bool
  | .setback => 10 ≤ b.setbackFt
  | .canopyTrees => per100 1 lineFt ≤ b.canopyTrees
  | .ornamentalTrees => per100 2 lineFt ≤ b.ornamentalTrees
  | .shrubs => per100 16 lineFt ≤ b.shrubs
  | .fence => b.solidWoodOrMasonry && 8 ≤ b.fenceFt

def bufferOk (lineFt : Nat) (b : Buffer) : Bool := bufferItems.all (·.met lineFt b)

/-- A waiver: "Upon request by the applicant in writing, the director may waive
any of the buffer requirements ... upon finding the following: (i) the project
is a conversion of another premises to a suites hotel", (ii) not contrary to the
public interest, health, safety or welfare, and (iii) no other violation. -/
structure Waiver where
  requestedInWriting : Bool
  conversionToSuites : Bool
  notContraryToPublicInterest : Bool
  noOtherViolation : Bool
  waived : List BufferItem

def Waiver.covers (w : Waiver) (i : BufferItem) : Bool :=
  w.requestedInWriting && w.conversionToSuites && w.notContraryToPublicInterest &&
    w.noOtherViolation && w.waived.contains i

/-- § 28-202(a)(3): a hotel of "50 or fewer" units may not abut residential;
larger ones need each buffer requirement, unless it is waived. -/
def abuttingOk (units : Nat) (abutsResidential : Bool) (lineFt : Nat) (b : Buffer)
    (waiver : Option Waiver) : Bool :=
  !abutsResidential ||
    (50 < units && bufferItems.all fun i => i.met lineFt b || waiver.any (·.covers i))

/-- § 28-202(a)(5): a hotel with "75 or fewer" units may not be in a residential
area, unless on a limited-access highway taking access from its frontage road,
"provided that the hotel may not take secondary access from any residential
street". -/
def residentialAreaOk (units : Nat)
    (inResidentialArea highwayFrontage secondaryFromResidentialStreet : Bool) : Bool :=
  75 < units || !inResidentialArea || (highwayFrontage && !secondaryFromResidentialStreet)

/-- § 28-205: defenses for a bed and breakfast, a central business district or
parking management area, or a permit filed "on or before June 16, 1992". -/
def exempt (bnb inCbdOrPma : Bool) (applicationDay : Day) : Bool :=
  bnb || inCbdOrPma || decide (applicationDay ≤ date 1992 6 16)

-- § 28-203: punished under § 1-6, a fine "not exceeding $500.00":
-- `Common.generalFineCap`, each day separate (`Common.generalMaxFine`).

/-! ## 3. Variances: §§ 28-207 to 28-210 -/

/-- § 28-204: a permit "that purports to allow any action in contravention of
this division shall be void"; the inspection fee is not charged to a § 28-205
exempt hotel. -/
def permitValid (contravenesDivision : Bool) : Bool := !contravenesDivision
def inspectionFeeCharged (exemptUnder205 : Bool) : Bool := !exemptUnder205

/-- § 28-207(a): a variance may be sought "from the requirements of this
division other than those requirements which may be made the basis of a
request for a waiver under item 28-202(3)" (the buffer). -/
def varianceAvailable (fromBufferRequirement : Bool) : Bool := !fromBufferRequirement

/-- § 28-208(b): publication, mailing (to owners "within a distance of 750
feet") and posting "at least 15 days before" the hearing; (d) an affidavit of
publication "within one week". -/
def varianceNoticeOk (pubDays mailDays signDays affidavitDays : Nat) : Bool :=
  15 ≤ pubDays && 15 ≤ mailDays && 15 ≤ signDays && affidavitDays ≤ 7

/-- § 28-208(a): a public hearing only for relief from § 28-202(a)(2). -/
def hearingRequired (reliefFromA2 : Bool) : Bool := reliefFromA2

/-- § 28-209(a): "majority vote of those members present and voting", on four findings. -/
def varianceGranted (yes voting : Nat) (hardship notSelfCreated purposeKept notInjurious : Bool) : Bool :=
  voting < 2 * yes && hardship && notSelfCreated && purposeKept && notInjurious

/-! ## 4. Human-trafficking training: §§ 28-211 to 28-215 -/

/-- § 28-212(a): "at least 20 minutes of annual training". -/
def trainingLongEnough (minutes : Nat) : Bool := 20 ≤ minutes

/-- § 28-212(e): new employees trained "within 30 days after the employee's
hire". -/
def trainingDeadline (hireDay : Day) : Day := hireDay.plus 30

/-- § 28-212(f): certify "by no later than March 31" for employees "hired by
March 1", in each year. -/
def march1 (year : Nat) : Day := date year 3 1
def march31 (year : Nat) : Day := date year 3 31

/-- § 28-212(h): records within "72 hours"; (i) the director keeps them "at
least two years". -/
def recordsProducedTimely (hours : Nat) : Bool := hours ≤ 72

/-- § 28-213(b): signs in English, Spanish and "any other language that is
spoken by at least 10% of the hotel's employees". -/
def signLanguageRequired (speakers employees : Nat) : Bool := 10 * speakers ≥ employees

/-- § 28-214: no reprisal for a good-faith report. -/
def retaliation (adverseAction goodFaithReport becauseOfReport : Bool) : Bool :=
  adverseAction && goodFaithReport && becauseOfReport

/-- § 28-215(a): after notice the operator "must within 30 days either cure the
violation or demonstrate to the director that the finding of non-compliance was
incorrect" (`cured`, `shownIncorrect`: did so in that time); (b) "$100.00" for
the first violation, "$500.00" for later ones, each day separate. -/
def penaltyApplies (daysSinceNotice : Nat) (cured shownIncorrect : Bool) : Bool :=
  30 < daysSinceNotice && !cured && !shownIncorrect

def trainingFine (priorViolations : Nat) : Cents :=
  if priorViolations = 0 then dollars 100 else dollars 500

/-- Subsections of § 28-212. -/
inductive Sub212 where
  | e | f
  deriving DecidableEq, Repr

def sub212Is : Sub212 → String
  | .e => "train new hires within 30 days" | .f => "certify by March 31"

/-- § 28-212(g): "fails to comply with subsection (e)". -/
def lateFeeRef : Sub212 := .e

/-! ## 5. Statements and proofs -/

theorem late_fee_points_at_e :
    sub212Is lateFeeRef = "train new hires within 30 days" ∧ lateFeeRef ≠ .f := by decide

theorem one_primary_no_secondary :
    entrancesOk ⟨[30], []⟩ = true ∧ entrancesOk ⟨[30], [10]⟩ = false ∧
    entrancesOk ⟨[20, 20, 20, 20], [15, 15, 15]⟩ = true := by decide

/-- Every hire on or before March 1 is due for training on or before March 31. -/
theorem march_deadlines_meet (y : Nat) (h : Day) (hh : h ≤ march1 y) :
    trainingDeadline h ≤ march31 y := by
  have e : (march31 y).n = (march1 y).n + 30 := by
    simp [march1, march31, Date.date_n]
  have hh' : h.n ≤ (march1 y).n := hh
  show h.n + 30 ≤ (march31 y).n
  omega

theorem test_area_covers_a5 (u : Nat) (h : u ≤ 75) : (testRadius u).isSome := by
  unfold testRadius
  by_cases h1 : u ≤ 50
  · simp [h1]
  · have h2 : u ≤ 75 := h
    simp [h1, h2]

/-- The other reading of § 28-202(a)(1): either the number or the width test
suffices. One 30-foot primary and one 10-foot secondary pass on width. -/
def entrancesOkEither (e : Entrances) : Bool :=
  e.primaryWidths.all (20 ≤ ·) && e.secondaryWidths.all (· ≤ 15) &&
  (4 * e.secondaryWidths.length ≤ 3 * e.primaryWidths.length ||
   4 * e.secondaryWidths.sum ≤ 3 * e.primaryWidths.sum)

theorem one_primary_width_reading :
    entrancesOk ⟨[30], [10]⟩ = false ∧ entrancesOkEither ⟨[30], [10]⟩ = true := by decide

/-- 50 units: 1,500 feet; 51: 1,000 feet; 76: none. -/
example : testRadius 50 = some 1_500 ∧ testRadius 51 = some 1_000 ∧ testRadius 76 = none := by decide

/-- A 50-unit hotel may never abut a residential tract; a 51-unit one may with a buffer. -/
theorem fifty_cannot_abut (l : Nat) (b : Buffer) (w : Option Waiver) :
    abuttingOk 50 true l b w = false := by
  simp [abuttingOk]

/-- A 250-foot line needs 3 canopy trees, 5 ornamental trees and 40 shrubs. -/
example : per100 1 250 = 3 ∧ per100 2 250 = 5 ∧ per100 16 250 = 40 := by decide

/-- Half the test area residential is a residential area. -/
example : residentialArea [.residence, .other] = true ∧ residentialArea [.residence, .other, .other] = false := by
  decide

/-- § 28-202(a)(2): a 120-room hotel with a restaurant may share a street with a
school 100 feet away; a 119-room one may not. -/
example : sharedStreetOk 120 true true 100 = true ∧ sharedStreetOk 119 true true 100 = false := by decide

/-- Fines under § 28-215: three days after the cure period, a first violator
owes up to $300; a repeat one $1,500. -/
example : perDay (trainingFine 0) 3 = dollars 300 ∧ perDay (trainingFine 1) 3 = dollars 1_500 := by
  decide

/-- A 74-unit suites hotel is not one; 75 with 57 suites is (75 percent is 56.25),
if it has service facilities. -/
example : isSuitesHotel 74 74 true true true true = false ∧
    isSuitesHotel 75 57 true true true true = true ∧
    isSuitesHotel 75 56 true true true true = false ∧
    isSuitesHotel 80 80 false true true true = false := by decide

/-- An eight-room inn on commercial property is not a bed and breakfast. -/
example : isBedAndBreakfast 8 true true true = true ∧ isBedAndBreakfast 8 false true true = false ∧
    isBedAndBreakfast 8 true false true = false ∧ isBedAndBreakfast 11 true true true = false := by decide

/-- The other reading of "Residential street": 30 percent of both directions
taken together. -/
def residentialStreetPooled (directions : List (Nat × Nat)) : Bool :=
  let res := (directions.map Prod.fst).sum
  let tot := (directions.map Prod.snd).sum
  0 < tot && 3 * tot ≤ 10 * res

/-- One direction 60 percent residential, the other not at all: not a
residential street, though pooled it is 30 percent. -/
theorem residential_street_readings_differ :
    residentialStreet [(300, 500), (0, 500)] = false ∧
    residentialStreetPooled [(300, 500), (0, 500)] = true := by decide

example : residentialStreet [(150, 500), (150, 500)] = true := by decide

/-- § 28-202(a)(1): a two-lane residential street will not do; a residential
four-lane connector serves only a suites conversion of 75 or more apartments. -/
example :
    frontageOk ⟨false, true, false, 2, false⟩ none = false ∧
    frontageOk ⟨true, false, false, 2, false⟩ none = true ∧
    frontageOk ⟨true, true, false, 2, false⟩ none = false ∧
    frontageOk ⟨false, false, false, 4, true⟩ none = true ∧
    frontageOk ⟨false, true, false, 4, true⟩ none = false ∧
    frontageOk ⟨false, true, false, 4, true⟩ (some 75) = true ∧
    frontageOk ⟨false, true, false, 4, true⟩ (some 74) = false := by decide

/-- § 28-202(a)(4): on a residential street, only an apartment complex of 75 or
more units may become a suites hotel. -/
example : suitesConversionOk true none = false ∧ suitesConversionOk true (some 50) = false ∧
    suitesConversionOk true (some 75) = true ∧ suitesConversionOk false none = true := by decide

/-- § 28-202(a)(3)e.: an eight-foot chain-link fence is not enough, and only a
suites conversion can have it waived. -/
example :
    let b : Buffer := ⟨10, 3, 5, 40, 8, false⟩
    bufferOk 250 b = false ∧ bufferOk 250 { b with solidWoodOrMasonry := true } = true ∧
    abuttingOk 100 true 250 b (some ⟨true, false, true, true, [.fence]⟩) = false ∧
    abuttingOk 100 true 250 b (some ⟨true, true, true, true, [.fence]⟩) = true ∧
    abuttingOk 100 true 250 b (some ⟨true, true, true, true, [.shrubs]⟩) = false := by decide

/-- § 28-202(a)(5): the highway exception is lost by secondary access from a
residential street. -/
example : residentialAreaOk 60 true true false = true ∧ residentialAreaOk 60 true true true = false ∧
    residentialAreaOk 76 true false true = true := by decide

/-- § 28-215(a): showing the finding was wrong avoids the penalty too. -/
example : penaltyApplies 31 false false = true ∧ penaltyApplies 31 false true = false ∧
    penaltyApplies 31 true false = false ∧ penaltyApplies 30 false false = false := by decide

/-- The variance vote: 3 of 5 voting passes; 2 of 4 does not. -/
example : varianceGranted 3 5 true true true true = true ∧ varianceGranted 2 4 true true true true = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def residentialStreetDirections : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 28-201 'Residential street': must 30 percent of the frontage be \
    residential yards in each direction along the blockface, or of both directions taken together?"
  assumed := "In each direction (`residential_street_readings_differ`)."

theorem residentialStreetDirections_settled : Settled residentialStreetDirections := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28Hotels
