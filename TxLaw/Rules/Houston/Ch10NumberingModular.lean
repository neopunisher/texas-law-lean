import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 10, Articles V–VII: numbering, modular housing, abattoirs

Written from the printed code (Supplement No. 92), Chapter 10, Article V
(Numbering, §§ 10-211 to 10-218), Article VI (Modular Housing, §§ 10-231 to
10-258) and Article VII (Location of Abattoirs and Rendering Plants, §§ 10-271
to 10-273).

What is written out: the directory for four or more units within eight feet of
each entrance (§ 10-212); unit numbers within 18 inches (§ 10-213) or, for
commercial buildings, 36 inches (§ 10-216); the directions rule for buildings of
more than two inside units and the end-of-building numbers for four or more
(§ 10-213.1); the number heights by date (§§ 10-215, 10-216); the ten-day notice
and $100–$500 daily fine (§ 10-217); the modular-home setback, fire zones,
permits, certificate of compliance, sales-lot permit, one office per lot, and
$100–$500 daily fine (§§ 10-233 to 10-253); the industrialized-building height
limit and state stamp and decal (§§ 10-254 to 10-258); and the 3,000-foot and
600-foot buffers for abattoirs and rendering plants, with their grandfather
dates (§§ 10-272, 10-273).

Findings, each stated as a theorem:

* **A later rule swallows an exception.** § 10-215(b)(4) lets units in a
  building with § 10-213.1 directions use numbers "two inches or more in
  height"; § 10-215(b)(5) requires "a minimum of 4 inches" for any building with
  a building permit issued after January 1, 2010. Both apply to a post-2010
  apartment building, and the stricter governs: the two-inch exception is dead
  for every building permitted after 2010 (`two_inch_exception_swallowed`).
  Read literally, *any* permit after 2010 (a re-roof) triggers the 4-inch rule
  for an old building (`any_permit_triggers_four_inches`).
* **The modular setback is at least six feet between buildings.** § 10-234's
  "property line" includes "an imaginary line midway between a modular home and
  any other structure on the same property"; three feet on each side of that line
  means six feet between them (`modular_six_feet_from_neighbors`), and twice the
  Construction Code's distance where that is more than three feet.
* **Stale state references.** §§ 10-231(3), (4), (6) and 10-245 rest on "Article
  5221f, Vernon's Texas Civil Statutes" and the "Texas Department of Labor and
  Standards"; both are gone (the statute was codified as Occupations Code
  chapter 1201, the department abolished). § 10-256, amended in 2021, cites the
  Occupations Code correctly (`stale_vernon_reference`).
* **Restaurants and abattoirs.** § 10-273 keeps rendering plants 600 feet from an
  "established eating place"; § 10-272 has no eating-place buffer for abattoirs,
  so an abattoir may stand 1,000 feet from a restaurant where a rendering plant
  could not stand 500 feet from it, and a rendering plant may stand 700 feet from
  a dwelling where an abattoir could not (`buffers_not_nested`). And only
  § 10-272(b) bars the building permit; § 10-273 makes the rendering plant
  unlawful but says nothing of the permit.
* **Penalties.** Article VII names no penalty, so § 1-6(a)'s $500 ceiling applies.

Not modelled: the Construction Code and Chapter 26 parking minima that
§§ 10-233, 10-234, 10-246 adopt; Fire Zones One and Two (§ 10-235) as places,
taken as an input. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch10NumberingModular

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- Occupations Code ch. 1202 (industrialized housing), which § 10-256 cites, and
ch. 1201 (manufactured housing), which took the place of Article 5221f. -/
def cites : List (Code × String) := [(.OC, "1202.002"), (.OC, "1201.003"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["10-211", "10-212", "10-213", "10-213.1", "10-214", "10-215", "10-216", "10-217",
   "10-231", "10-232", "10-233", "10-234", "10-235", "10-236", "10-237", "10-238", "10-239", "10-240",
   "10-241", "10-242", "10-243", "10-244", "10-245", "10-246", "10-247", "10-248", "10-249", "10-250",
   "10-251", "10-252", "10-253", "10-254", "10-255", "10-256", "10-257", "10-258",
   "10-271", "10-272", "10-273"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## Article V: numbering -/

/-- § 10-212: "Whenever there are four or more residential units on the same
premises, there shall be a directory posted and maintained within eight feet or
less of the front of the driveway of each vehicular entrance", unless each unit's
number "is clearly visible from the public street", or all units are in one
building meeting § 10-213.1. -/
def directoryRequired (units : Nat) (numbersVisibleFromStreet oneBuildingWith213_1 : Bool) : Bool :=
  decide (4 ≤ units) && !numbersVisibleFromStreet && !oneBuildingWith213_1

/-- § 10-212: the directory is "within eight feet or less" of each entrance. Inches. -/
def directoryPlacementOk (inchesFromDriveway : Nat) : Bool := inchesFromDriveway ≤ 96

/-- § 10-213, § 10-215(b): residential and lodging unit numbers "on or within 18
inches of the principal entrance ... or such greater distance as the fire marshal
may approve". Inches. -/
def residentialNumberPlacementOk (inches : Nat) (marshalApproved : Option Nat) : Bool :=
  decide (inches ≤ 18) ||
  match marshalApproved with
  | some d => decide (inches ≤ d)
  | none => false

/-- § 10-216(a): commercial numbers "on or within 36 inches of the principal
entrance". -/
def commercialNumberPlacementOk (inches : Nat) : Bool := inches ≤ 36

/-- § 10-213.1(a): directions are required "If a building contains more than two
residential or lodging units which cannot be entered directly from outside". -/
def directionsRequired (insideUnits : Nat) : Bool := 2 < insideUnits

/-- § 10-213.1(b): numbers at each end of the building "If a building contains four
or more residential or lodging units"; only one end where only one end is
visible from a street or private driveway. The number of ends to mark. -/
def endsToMark (units : Nat) (endAVisible endBVisible : Bool) : Nat :=
  if units < 4 then 0
  else if endAVisible && !endBVisible || endBVisible && !endAVisible then 1
  else 2

/-- A three-unit walk-up needs directions but no end numbers. -/
example : directionsRequired 3 = true ∧ endsToMark 3 true true = 0 := by decide

/-- A building's dates, for the number-height rules. -/
structure NumberDates where
  /-- built for first occupancy after May 22, 1979 -/
  builtAfter1979 : Bool
  /-- a building permit "was issued after January 1, 2010" -/
  permitAfter2010 : Bool
  /-- the unit is in a building with § 10-213.1 directions -/
  has213_1 : Bool
  deriving DecidableEq, Repr

/-- § 10-215(b)(3)–(5): the least height a residential number may have, in
tenths of an inch. (3) "at least two inches" before May 22, 1979; (4) "at least
three inches" after, "except" two inches in a § 10-213.1 building; (5) after a
2010 permit, "a minimum of 4 inches". Every applicable rule must be met, so the
largest minimum governs (§ 1-2, `controllingFloor`). -/
def residentialMinHeight (d : NumberDates) : Nat :=
  let byAge := if d.builtAfter1979 then (if d.has213_1 then 20 else 30) else 20
  if d.permitAfter2010 then controllingFloor byAge 40 else byAge

/-- The § 10-215(b)(4) two-inch exception survives only where no permit issued
after January 1, 2010. -/
theorem two_inch_exception_swallowed :
    residentialMinHeight ⟨true, false, true⟩ = 20 ∧ residentialMinHeight ⟨true, true, true⟩ = 40 := by
  decide

/-- Read literally, any permit after 2010 (the text does not say what for) raises
a 1975 building's numbers from two inches to four. -/
theorem any_permit_triggers_four_inches :
    residentialMinHeight ⟨false, false, false⟩ = 20 ∧ residentialMinHeight ⟨false, true, false⟩ = 40 := by
  decide

/-- The required height never falls below two inches, and with a 2010 permit is
always four. -/
theorem residential_height_bounds (d : NumberDates) :
    20 ≤ residentialMinHeight d ∧ (d.permitAfter2010 = true → residentialMinHeight d = 40) := by
  cases d with
  | mk a b c => cases a <;> cases b <;> cases c <;> decide

/-- § 10-215(b)(5)(iii), § 10-216(c)(4): a minimum stroke of "0.5 inches", in
tenths, for post-2010 permits. -/
def minStroke (permitAfter2010 : Bool) : Nat := if permitAfter2010 then 5 else 0

/-- § 10-216(b), (c): commercial numbers "At least three inches" for a permit "on
or before January 1, 2010", "a minimum of 4 inches" after. Tenths of an inch.
The two dates meet with no gap. -/
def commercialMinHeight (permitAfter2010 : Bool) : Nat := if permitAfter2010 then 40 else 30

/-- A number meets the height rule. -/
def heightOk (minTenths actualTenths : Nat) : Bool := minTenths ≤ actualTenths

/-- § 10-215(b)(6): post-2010 multiunit residential numbers "required to be
illuminated". -/
def illuminationRequired (multiunit permitAfter2010 : Bool) : Bool := multiunit && permitAfter2010

/-- § 10-214: "It shall not be necessary to list the occupants of any unit on any
sign or directory". -/
def occupantListingRequired : Bool := false

/-- § 10-217(b): charges may be filed only after written notice and failure to
comply "within ten days of the date such person received notice". -/
def mayCharge (noticeGiven : Bool) (daysSinceReceipt : Nat) (complied : Bool) : Bool :=
  noticeGiven && decide (10 < daysSinceReceipt) && !complied

/-- § 10-217(c): "a fine of not less than $100.00 nor more than $500.00 for each
offense. Each day ... shall constitute a separate offense." Cents, `days`. -/
def numberingFine (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)

example : mayCharge true 10 false = false ∧ mayCharge true 11 false = true := by decide

/-! ## Article VI: modular housing -/

/-- § 10-231(4): a "Modular home" is factory built, transportable, designed for a
permanent foundation and a permanent dwelling; not a manufactured home, nor a
module with concrete or masonry as the primary structural component. -/
def isModularHome (offsite transportable permanentFoundation manufactured masonry : Bool) : Bool :=
  offsite && transportable && permanentFoundation && !manufactured && !masonry

/-- § 10-234: "No portion of any modular home may be less than three feet from
any property line and may not be nearer to any property line than that distance
specified in the Construction Code"; "property line" includes "an imaginary line
midway between a modular home and any other structure on the same property", so
both distances run to that line too. Inches to the nearest true property or
easement line, to the nearest structure, and the Construction Code's figure. -/
def setbackOk (inchesToLine inchesToStructure constructionCodeInches : Nat) : Bool :=
  decide (36 ≤ inchesToLine) && decide (constructionCodeInches ≤ inchesToLine) &&
  decide (36 ≤ inchesToStructure / 2) && decide (constructionCodeInches ≤ inchesToStructure / 2)

/-- A Construction Code distance of 60 inches runs to the midway line: 72 inches
from another structure is too close, 120 is enough. -/
example : setbackOk 100 72 60 = false ∧ setbackOk 100 119 60 = false ∧
    setbackOk 100 120 60 = true := by decide

/-- Six feet from any other structure on the lot: the midway line puts three
feet on each side. -/
theorem modular_six_feet_from_neighbors :
    setbackOk 36 72 0 = true ∧ setbackOk 36 71 0 = false := by decide

/-- § 10-233: a former modular home used other than as a dwelling, a sales-lot
model or a retailer's office must meet the Construction Code. -/
inductive ModularUse where
  | dwelling | model | retailOffice | other
  deriving DecidableEq, Repr

def mustMeetConstructionCode (u : ModularUse) : Bool := u == .other

/-- § 10-235: no modular home on property "within Fire Zones One and Two"; the
section does not prohibit transportation through them on the public streets "when
such transportation is accomplished in compliance with all other applicable
statutes and ordinances". **A choice:** only compliant transit is excepted, so
a home moved through the zone without complying with other law violates this
section too (`CaseLaw.transitThroughFireZone`). -/
def fireZoneViolation (inFireZone inTransitOnStreet compliesWithOtherLaw : Bool) : Bool :=
  inFireZone && !(inTransitOnStreet && compliesWithOtherLaw)

/-- Moved through the zone without complying with other law: not excepted. -/
example : fireZoneViolation true true false = true ∧ fireZoneViolation true true true = false := by
  decide

/-- § 10-236: a permit is required unless the property "is a factory lot" or the
home "was permanently installed on the property prior to May 1, 1980". -/
def placementPermitRequired (factoryLot installedBeforeMay1980 : Bool) : Bool :=
  !factoryLot && !installedBeforeMay1980

/-- § 10-237(a)(1)–(8): the eight items of the residential placement application. -/
def placementApplicationItems : Nat := 8

/-- § 10-238: the permit issues on a proper application and fee unless the
placement "would violate any provision of the ordinances of the city or laws of
the state" or "adequate utilities are not available". -/
def placementPermitIssues (proper feePaid violates utilitiesAvailable : Bool) : Bool :=
  proper && feePaid && !violates && utilitiesAvailable

/-- §§ 10-239, 10-244: the permit and the certificate are valid only for the home
and location in the application. -/
def validFor (homeMatches locationMatches : Bool) : Bool := homeMatches && locationMatches

/-- § 10-241: no utility connected and no residential occupancy "unless a
certificate of compliance has been issued". -/
def occupancyViolation (connectedOrOccupied certificate : Bool) : Bool :=
  connectedOrOccupied && !certificate

/-- §§ 10-242, 10-243: a certificate issues after the applicant gives the permit
number, placement date and serial numbers, and inspection finds the home meets
"all applicable requirements". -/
def certificateIssues (infoGiven inspected meetsRequirements : Bool) : Bool :=
  infoGiven && inspected && meetsRequirements

/-- §§ 10-240, 10-249: the placement and sales-lot permit fees (in the city fee
schedule) "shall be in addition to all other applicable fees". Cents. -/
def totalPermitFees (thisFee otherFees : Cents) : Cents := thisFee + otherFees

theorem fee_is_additional (f o : Cents) : f ≤ totalPermitFees f o ∧ o ≤ totalPermitFees f o := by
  exact ⟨Nat.le_add_right f o, Nat.le_add_left o f⟩

/-- § 10-245: no residential placement without the state "seal, decal or label";
§ 10-246: nor without the Chapter 26 parking spaces for this and all other
residential structures on the lot. -/
def residentialPlacementOk (sealAffixed : Bool) (spaces spacesRequired : Nat) : Bool :=
  sealAffixed && decide (spacesRequired ≤ spaces)

/-- § 10-247(1)–(8): the sales-lot application's eight items, including the
§ 1-11 declaration. -/
def salesLotApplicationItems : Nat := 8

/-- § 10-248: the sales-lot permit issues unless the placement violates any law
or a recorded restriction. -/
def salesLotPermitIssues (proper feePaid violatesLaw violatesRestriction : Bool) : Bool :=
  proper && feePaid && !violatesLaw && !violatesRestriction

/-- § 10-250: a sales-lot permit "shall be valid for one year from the date of
issuance", and "null, void and of no effect" if the use violates a recorded
restriction. § 1-2: "year" means a calendar year. **A choice:** valid through the
anniversary of issuance (28 February for one issued on 29 February, as
`plusYears` counts). -/
def salesLotPermitValid (issued today : Day) (violatesRestriction : Bool) : Bool :=
  decide (issued ≤ today ∧ today ≤ plusYears issued 1) && !violatesRestriction

/- The year from 1 March 2027 takes in 29 February 2028 and is 366 days. -/
example : salesLotPermitValid (date 2027 3 1) (date 2028 3 1) false = true ∧
    salesLotPermitValid (date 2027 3 1) (date 2028 3 2) false = false ∧
    salesLotPermitValid (date 2028 2 29) (date 2029 3 1) false = false := by decide

/-- § 10-251: "No modular home located on a factory lot or a sales lot may be used
as a residence or dwelling." -/
def lotResidenceViolation (onFactoryOrSalesLot usedAsResidence : Bool) : Bool :=
  onFactoryOrSalesLot && usedAsResidence

/-- § 10-252: "No more than one modular home shall be used on any one sales lot as
an office"; adjoining lots of one retailer count as one. Offices on each lot of
the group. -/
def officeLimitOk (officesPerAdjoiningLot : List Nat) : Bool := officesPerAdjoiningLot.sum ≤ 1

/-- Two adjoining lots of one retailer, one office each: a violation. -/
example : officeLimitOk [1, 1] = false ∧ officeLimitOk [1, 0, 0] = true := by decide

/-- § 10-253: "$100.00 nor more than $500.00", each day a separate offense. -/
def modularFine (days : Nat) : Cents × Cents := (perDay (dollars 100) days, perDay (dollars 500) days)

/-- § 10-254: industrialized housing and buildings exclude any structure "in
excess of three stories or 49 feet in height". Stories, feet. -/
def industrializedEligible (stories feet : Nat) : Bool := decide (stories ≤ 3) && decide (feet ≤ 49)

example : industrializedEligible 3 49 = true ∧ industrializedEligible 4 40 = false ∧
    industrializedEligible 3 50 = false := by decide

/-- §§ 10-232, 10-255: placement "shall be deemed the construction of a
structure", so every construction rule applies. -/
def isConstruction (_placement : Bool) : Bool := true

/-- §§ 10-256 to 10-258: an industrialized structure is installed only if built to
the Industrialized Building Code Council's rules, with stamped plans submitted
before the permit, and an approved decal. -/
def industrializedInstallOk (councilStandards stampedPlans decal : Bool) : Bool :=
  councilStandards && stampedPlans && decal

/-- The statutes Article VI names, and whether they are current Texas law. -/
def stateRefsCurrent : List (String × Bool) :=
  [("Article 5221f, Vernon's Texas Civil Statutes (§§ 10-231, 10-245)", false),
   ("Texas Department of Labor and Standards (§§ 10-245, 10-258)", false),
   ("Chapter 1202 of the Texas Occupations Code (§ 10-256)", true)]

/-- Two of the three state references are stale; the 2021 one is current. -/
theorem stale_vernon_reference : (stateRefsCurrent.filter (·.2 == false)).length = 2 := by decide

/-! ## Article VII: abattoirs and rendering plants -/

/-- What is near, for §§ 10-272(a), 10-273(a). -/
inductive Neighbor where
  | church | publicPark | school | hospital | college
  /-- an "established eating place" -/
  | eatingPlace
  /-- a dwelling "resided in by anyone other than the applicant or employees" -/
  | dwelling
  /-- a dwelling of the applicant or employees -/
  | ownDwelling
  deriving DecidableEq, Repr

/-- § 10-272(a): the abattoir buffer: "within 3,000 feet" of a church, park,
school, hospital, college or third-party dwelling. Feet, measured per (b) from
the neighbor's property line to the nearest part of the plant. **A choice:**
"within" includes the 3,000th foot. -/
def abattoirBarred (n : Neighbor) (feet : Nat) : Bool :=
  match n with
  | .eatingPlace | .ownDwelling => false
  | _ => decide (feet ≤ 3_000)

/-- § 10-273(a): the rendering-plant buffer of 600 feet, with eating places. -/
def renderingBarred (n : Neighbor) (feet : Nat) : Bool :=
  match n with
  | .ownDwelling => false
  | _ => decide (feet ≤ 600)

/-- The two buffers are not nested: a restaurant bars a rendering plant but never
an abattoir; a dwelling at 700 feet bars an abattoir but not a rendering plant. -/
theorem buffers_not_nested :
    abattoirBarred .eatingPlace 500 = false ∧ renderingBarred .eatingPlace 500 = true ∧
    abattoirBarred .dwelling 700 = true ∧ renderingBarred .dwelling 700 = false := by decide

/-- Except for eating places, whatever bars a rendering plant bars an abattoir. -/
theorem abattoir_buffer_wider (n : Neighbor) (f : Nat) (hn : n ≠ .eatingPlace)
    (h : renderingBarred n f = true) : abattoirBarred n f = true := by
  cases n <;> simp_all [renderingBarred, abattoirBarred] <;> omega

/-- §§ 10-272(c), 10-273(c): plants existing on January 23, 1957 (abattoirs) or
October 27, 1965 (rendering plants) are grandfathered "to the extent that they
were then in existence", but not their "additions and extensions". -/
def grandfathered (existedOnDate isAddition : Bool) : Bool := existedOnDate && !isAddition

/-- The location rule is broken by new work inside the buffer that is not
grandfathered. -/
def locationViolation (barred existedOnDate isAddition : Bool) : Bool :=
  barred && !grandfathered existedOnDate isAddition

/-- § 10-272(b): "No building permit shall be issued" for an abattoir in the
buffer; § 10-273 has no such sentence. -/
def permitBarredByText (abattoir barred : Bool) : Bool := abattoir && barred

example : permitBarredByText false true = false := by decide

/-! Article VII names no penalty: § 1-6(a), "not exceeding $500.00", is Common's
`generalFineCap` (and `generalMaxFine` for a continuing violation). -/

/-! ### Questions for case law -/

namespace CaseLaw

def transitThroughFireZone : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 10-235 bars a modular home on a person's property within Fire \
    Zones One and Two, and 'shall not prohibit' transporting one through them on the public \
    streets 'in compliance with all other applicable statutes and ordinances'. Is transport \
    that breaks some other law also a violation of § 10-235, or only of that other law?"
  assumed := "Also a violation of § 10-235: only compliant transit is excepted \
    (`fireZoneViolation`)."

theorem transitThroughFireZone_settled : Settled transitThroughFireZone := sorry

def salesLotPermitYear : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 10-250: is a sales-lot permit 'valid for one year from the date \
    of issuance' still good on the anniversary, and when does one issued on 29 February end?"
  assumed := "Good through the anniversary; 28 February for a 29 February permit \
    (`salesLotPermitValid`)."

theorem salesLotPermitYear_settled : Settled salesLotPermitYear := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch10NumberingModular
