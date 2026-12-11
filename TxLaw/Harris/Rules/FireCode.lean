import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 38: the Harris County Fire Code

Chapter 38 adopts the International Fire Code by reference ("The 2021
International Fire Code, including Appendices B, C, D, H and I") and prints
only the county's replacements and additions. The IFC's own text is not in
this project, so this block models **only the numbers the county text itself
states**; where the county amends a section whose base IFC text is not in the
data, the county's numbers are modelled on their own and the comment says so.
Written from `data/derived/harris/text.jsonl` (chapter 38), in three passes as
in `TxLaw.Rules.Theft`:

1. **Types** – the facts the provisions ask about.
2. **The text, clause by clause** – permits (§ 105, § 107), violations and
   citation fines (§ 112), the numeric definitions of § 202, the R-occupancy
   cooking and equipment rules (§§ 308, 313), mobile food vendor vehicles and
   parks (§§ 319, 325), battery storage (§ 322), fire service features
   (FC Chapter 5), fire protection systems (FC Chapter 9), and explosives and
   fireworks (FC Chapter 56).
3. **Statements and proofs**, then worked cases.

**Units.** Distances in feet unless a name ends in `In` (inches); small
lettering in *eighths of an inch* (`32` is 4 in); areas in square feet;
battery volumes in *tenths of a cubic foot* (`150` is 15 cu ft, `75` is 7.5);
gas in cubic feet at NTP; liquids in gallons; weights in pounds; durations in
days (a year is 365 days, a choice); money in cents.

Findings stated as theorems rather than settled silently:
* "Temporary" (§ 202) is "no more than 180 days"; § 5609.2.1 makes a
  fireworks structure temporary for "less than 180 days" and § 5609.2.2
  permanent for "more than 180 days", so a 180-day fireworks structure is
  neither, and temporary only under § 202 (`day_180_gap`). A 180-day vendor
  park is "Temporary" under § 202 and yet needs the vendor park permit of
  § 105.5.68, not a special event permit (`vendor_park_at_180_days`).
* § 202 "Foster Group Home" (7 to 12 children) and "General Residential
  Operation" (more than 7) overlap at 8–12 children (`foster_overlap`).
* § 202 "Substantial Improvement" (a) reaches only public buildings,
  commercial establishments and multifamily dwellings of four or more units;
  the state definition it copies (Loc. Gov't Code § 233.0615(a)(2)(A)) has no
  four-unit floor (`county_substantial_narrower`).
* The lithium battery permit (§§ 105.5.58, 322.2) counts an "accumulation";
  limited storage (§ 322.4.1) is counted "per fire area". Two fire areas each
  within the limit can together need a permit (`fire_areas_vs_accumulation`).
* § 503.6.1 lets an electric gate have a manual override *or* a fail-safe;
  § 506.1.3.3 requires a gated community's electric gate to open on power
  loss. A gate can satisfy the first and fail the second (`gate_rules_differ`).
* § 5609.4.4 Exception 1, an "exception" to the separation table, is
  stricter than it: 50 ft from buildings instead of 20 (`trailer_exception_stricter`).
* Table 112.4.2's "Plus Double Permit Fees" can be read as double in total or
  double on top (`double_fee_readings_differ`).
* § 322.4.3.6 item 4 says "20 feet (4572mm)"; 4572 mm is 15 ft. Every other
  metric conversion in § 322 matches its feet (`battery_mm_conversions`).

Cross-reference and drafting errors, named where they occur:
* The Introduction adopts the **2021** IFC, but the Appendix B amendment,
  Exhibit A and Exhibit B speak of the **2018** edition.
* § 105.6 lists "Sections 105.6.1 through 105.6.27"; the list ends at 105.6.26.
* § 105.4's opening limits revocation to false statements or
  misrepresentation "including ... any one of the following", but items 1–3
  and 5–7 are not false statements.
* §§ 105.3.6 and 105.3.8 say nearly the same thing twice.
* § 322.1.1 points to "Sections 322.2 through 322.4.3.3", but § 322.4.3 runs to
  322.4.3.6; § 322.4.2 excepts storage "complying with Section 320.4.1",
  evidently meaning 322.4.1.
* The FC Chapter 9 heading lists 902.1, 903.2.13, 903.4.4, 907.1.4 and
  915.1.7 as amended or added, but none of them is printed; 901.4.6.2, 907.2.3,
  907.2.6.4.1 and 907.5.2.2.2 are printed but not listed. § 907.2 counts
  "Sections 907.2.1 through 907.2.23" while the county adds 907.2.24.
* The Group I-1 definition (§ 202) says to comply with IBC Section 420, and its
  "Occupancy Conditions" paragraph with Section 407.
* § 5609.4.4 cites "Table 5609.2.1.5"; the table printed is "Table 5609.4.1",
  which is also the number of the address section. The FC Chapter 56 heading
  does not list § 5604.5.2.3, which is printed.
* § 319.12 requires NFPA 96, "current addition" (edition).

What the county text does *not* contain, though the task list expected it:
no permit fee amounts (§ 107.2 leaves them to a Commissioners Court schedule),
no hydrant spacing (Chapter 5 amendments have none; Appendix C is adopted but
its text is not in the data; Appendix B is amended only at B103.3), and no
fireworks sale periods (those are state law, Occupations Code § 2154.202(g),
not restated in chapter 38).

Not modelled: the IFC base text; Sections 101–104, 106, 108–111, 113–114;
Sections 323, 324, 403–405; FC Chapters 11, 12, 28, 31, 32, 50, 80; the BC
chapters; the hazardous-materials table (published only as a PDF link); and
every requirement that is not a quantity. This is a reading aid, not legal or
engineering advice.
-/

namespace TxLaw.Harris.Rules.FireCode

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Rows of Table 105.5.9, "Permit amounts for compressed gases". The two
carbon dioxide rows (enrichment systems, beverage dispensing) share 875 cu ft. -/
inductive Gas where
  | carbonDioxide | corrosive | flammable | highlyToxic | inert | oxidizing
  | pyrophoric | toxic
  deriving DecidableEq, Repr

/-- Liquid classes § 105.5.18 gives quantities for. Class IIIB is permitted by
use (fueling tanks), not by quantity, and is left out. -/
inductive LiquidClass where
  | classI | classII | classIIIA
  deriving DecidableEq, Repr

/-- What § 105.5.49 asks about a tent. -/
structure Tent where
  /-- Area in square feet. -/
  area : Nat
  /-- Exception 1: "used exclusively for recreational camping purposes". -/
  camping : Bool := false
  /-- Exception 2: "open on all sides". -/
  openAllSides : Bool := false
  /-- Exception 2(b): the aggregate area of this tent and those placed side by
  side with it without a 12-foot fire break. -/
  aggregateArea : Nat
  /-- Exception 2(c): clearance to structures and other tents, in feet. -/
  clearance : Nat
  deriving DecidableEq, Repr

/-- What § 105.5.65 and § 202 "Special Event" ask about an event. -/
structure Event where
  /-- "estimated number of participants and spectators" -/
  attendees : Nat
  /-- Set up outdoors in a parking lot, roadside, open land or other outdoor
  premises not normally used for assembly. -/
  outdoors : Bool
  /-- In a building not permitted and constructed as an assembly occupancy. -/
  nonAssemblyBuilding : Bool
  deriving DecidableEq, Repr

/-- The kinds of building § 202 "Substantial Improvement" (a) names. -/
inductive Use where
  | publicBuilding
  | commercial
  /-- A multifamily residential dwelling with this many units. -/
  | multifamily (units : Nat)
  | singleFamily
  deriving DecidableEq, Repr

/-- A § 112.4.2 citation, by the row of Table 112.4.2. -/
inductive Citation where
  | debrisAfterFire          -- 104.12.4
  | occupancyBeforeApproval  -- 105.3.3
  | workingWithoutPermit     -- 112.1
  | failureToComply          -- 112.3.2, 113.4
  | tampering                -- 112.3.4
  | overcrowding             -- 109.6, 114.2
  | obstructingFireLane      -- 503.4 (IFC base text, not in the data)
  | obstructingEgress        -- 1032.3 (IFC base text, not in the data)
  | failureToReport          -- 109.3.1
  | rOccupancyEquipment      -- 308.1.4.1, 313.2
  | other                    -- "All other violations"
  deriving DecidableEq, Repr

/-- How outdoor lithium battery storage is protected, § 322.4.3.2 items 1–4. -/
inductive OutdoorMethod where
  /-- Item 1: no special protection. -/
  | plain
  /-- Item 2: a 2-hour assembly without openings extending 5 ft above and to the sides. -/
  | barrier2h
  /-- Item 3: approved prefabricated portable structures, complete 2-hour enclosure. -/
  | prefab2h
  /-- Item 4: batteries packaged to DOTn shipping rules; volume in tenths of a
  cubic foot, and whether the building has non-combustible exterior walls. -/
  | dotPacked (volume : Nat) (nonCombustibleWalls : Bool)
  deriving DecidableEq, Repr

/-- What § 319.1.1 and § 319.1.3 measure for a mobile food vendor vehicle in
operation. Distances in feet unless marked. -/
structure MfuSite where
  toStructure : Nat
  toOtherMfu : Nat
  toCombustibleWaste : Nat
  toOtherVehicles : Nat
  /-- Uses gas appliances or a solid fuel ignition source. -/
  gasOrSolidFuel : Bool := false
  /-- To the nearest flammable or combustible liquid dispensing or filling point. -/
  toFuelDispensing : Nat
  /-- Accessory weather protection, square feet (0 if none). -/
  canopyArea : Nat := 0
  /-- Sides of the accessory weather protection left open. -/
  canopyOpenSides : Nat := 4
  /-- Clear opening width of the egress pathway, inches. -/
  egressIn : Nat
  deriving DecidableEq, Repr

/-- What § 503.1.1 asks about a building and its fire apparatus access road. -/
structure AccessCase where
  /-- Farthest point of the first-story exterior walls from the access road,
  feet, measured by an approved route around the exterior. -/
  dist : Nat
  /-- Group H or I occupancy, high-piled combustible storage, or a high-rise:
  Exception 1 is unavailable. -/
  excluded : Bool := false
  /-- Exception 1.1: sprinklered throughout under 903.3.1.1–903.3.1.3. -/
  sprinklered : Bool := false
  /-- Exception 1.2: roads cannot be installed, alternative protection provided. -/
  impractical : Bool := false
  /-- Exception 1.3: "not more than two Group R-3 or Group U occupancies". -/
  fewR3orU : Bool := false
  deriving DecidableEq, Repr

/-- What the § 510.1 exceptions ask about a new building. -/
structure ErrcsBuilding where
  totalArea : Nat
  stories : Nat
  largestFloor : Nat
  belowGradeOccupied : Bool := false
  /-- Exception 5: single-family detached dwelling or multifamily building. -/
  residential : Bool := false
  deriving DecidableEq, Repr

/-- An electrically operated vehicular gate. -/
structure Gate where
  /-- § 503.6.1 item 1: a manual override. -/
  manualOverride : Bool
  /-- A fail-safe: opens without key, card, code or key switch if power is lost. -/
  failSafe : Bool
  /-- At a gated community or multi-unit housing project (§ 506.1.3). -/
  gatedCommunity : Bool
  deriving DecidableEq, Repr

/-- Occupancies FC Chapter 9's alarm rules name. -/
inductive AlarmOcc where
  | groupA | groupA2 | groupE | groupI4 | other
  deriving DecidableEq, Repr

/-- Exposures in Table 5609.4.1. -/
inductive Exposure where
  | trailer | vehicle | building | combustibles | cooking | fuelDispenser
  deriving DecidableEq, Repr

/-- A consumer fireworks retail facility, for the 2005 grandfather clauses of
§§ 5609.5.9.2–5609.5.9.4. -/
structure LegacySite where
  area : Nat
  /-- "in existence and continuously permitted before January 1, 2005" -/
  permittedBefore2005 : Bool
  /-- "enlarged or expanded beyond their January 1, 2005 operation" -/
  enlarged : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 105: permits -/

/-- § 105.2.3: an application is "deemed to have been abandoned 180 days after
the date of filing" unless prosecuted or issued; the official may grant
extensions "not exceeding 90 days each". The last day before abandonment,
with every extension at its longest. -/
def applicationAbandonDay (filed extensions : Nat) : Nat := filed + 180 + 90 * extensions

/-- § 105.3.1: a construction permit becomes invalid unless work "is commenced
within 180 days after its issuance"; § 105.3.2 extensions are "not more than
180 days each". Choice: work begun on day 180 is in time. -/
def commencedInTime (daysAfterIssue extensions : Nat) : Bool :=
  daysAfterIssue ≤ 180 + 180 * extensions

/-- § 105.3.1: a permit is invalid if work "is suspended or abandoned for a
period of 180 days". -/
def suspensionInvalidates (daysSuspended : Nat) : Bool := 180 ≤ daysSuspended

/-- § 105.3.1: the fee to recommence "shall be one-half the amount required
for a new permit" if the construction documents are unchanged and the
suspension "has not exceeded one year". Otherwise the text is silent;
`none` means the half-fee rule does not apply. Rounded down to the cent. -/
def recommenceFee (newFee : Nat) (docsUnchanged : Bool) (daysSuspended : Nat) : Option Nat :=
  if docsUnchanged && daysSuspended ≤ 365 then some (newFee / 2) else none

/-- § 105.7.4: a Certificate of Exemption lasts "for a period not to exceed 3 years". -/
def exemptionCurrent (ageDays : Nat) : Bool := ageDays ≤ 3 * 365

/-- Table 105.5.9, cubic feet at NTP; `none` is "Any Amount". -/
def gasThreshold : Gas → Option Nat
  | .carbonDioxide => some 875
  | .corrosive => some 200
  | .flammable => some 200
  | .inert => some 6_000
  | .oxidizing => some 504
  | .highlyToxic | .pyrophoric | .toxic => none

/-- § 105.5.9: a permit for compressed gases "in excess of the amounts listed".
"Any Amount" read as any positive amount. -/
def gasPermitRequired (g : Gas) (cuft : Nat) : Bool :=
  match gasThreshold g with
  | some t => t < cuft
  | none => 0 < cuft

/-- § 105.5.18 items 2 and 3: gallons above which a permit is required,
inside (`true`) or outside a building. -/
def liquidThreshold : LiquidClass → (inside : Bool) → Nat
  | .classI, true => 5
  | .classI, false => 10
  | .classII, true | .classIIIA, true => 25
  | .classII, false | .classIIIA, false => 60

def liquidPermitRequired (c : LiquidClass) (inside : Bool) (gal : Nat) : Bool :=
  liquidThreshold c inside < gal

/-- § 105.5.49: tents "having an area in excess of 400 square feet", unless
for camping (Exception 1) or open on all sides with each tent at most 700 sq
ft, side-by-side tents at most 700 sq ft together, and 12 ft clearance
(Exception 2). -/
def tentPermitRequired (t : Tent) : Bool :=
  400 < t.area && !t.camping &&
    !(t.openAllSides && t.area ≤ 700 && t.aggregateArea ≤ 700 && 12 ≤ t.clearance)

/-- § 105.5.54: a battery powered device "with a battery capacity greater than
300 Whs" needs an operational permit. -/
def devicePermitRequired (wattHours : Nat) : Bool := 300 < wattHours

/-- § 105.5.58 and § 322.2: a permit for "an accumulation of more than 15
cubic feet" of lithium-ion or lithium metal batteries. Tenths of a cubic foot. -/
def lithiumPermitRequired (accumulation : Nat) : Bool := 150 < accumulation

/-- § 105.5.59: LP gas at a special event "shall not exceed 100 lbs. in each
vendor area" without advance approval, and "The aggregate storage capacity of
any one installation or event shall not exceed 8,000 lbs." -/
def lpEventOk (vendorLbs : List Nat) (approved : Bool) : Bool :=
  vendorLbs.all (fun l => l ≤ 100 || approved) && vendorLbs.sum ≤ 8_000

/-- § 105.5.65 (and § 202 "Special Event"): 100 or more people outdoors at a
place not used for assembly, or 50 or more in a building not built as an
assembly occupancy. -/
def specialEventPermitRequired (e : Event) : Bool :=
  (e.outdoors && 100 ≤ e.attendees) || (e.nonAssemblyBuilding && 50 ≤ e.attendees)

/-- § 105.5.65: an outdoor assembly venue "hosting an event that is over the
normal daily average of attendance by 100 attendees". Choice: exactly 100
over counts. -/
def venueEventPermitRequired (dailyAverage attendees : Nat) : Bool :=
  dailyAverage + 100 ≤ attendees

/-- § 105.5.68: three or more vendors "for more than or equal to one hundred
and eighty days" is a Vendor Park; "Less than one hundred and eighty days, see
Special Events". -/
def vendorPark (vendors days : Nat) : Bool := 3 ≤ vendors && 180 ≤ days

/-- § 105.5.67: four or more units for rent. § 105.5.64: two or more RV sites.
§ 105.5.56: six or more persons for K-12 education. -/
def transientLivingPermit (units : Nat) : Bool := 4 ≤ units
def rvParkPermit (sites : Nat) : Bool := 2 ≤ sites
def educationPermit (persons : Nat) : Bool := 6 ≤ persons

/-! ### § 112 and Table 112.4.2: violations -/

/-- § 112.4: "a misdemeanor, punishable by a fine of not more than $500.00". -/
def maxFinePerOffense : Nat := 500_00

/-- § 112.4: "Each day that a violation continues after due notice has been
served shall be deemed a separate offense." -/
def maxFineOverDays (days : Nat) : Nat := days * maxFinePerOffense

/-- Table 112.4.2, (lowest, highest) fine in cents. Court costs are extra. -/
def fineRange : Citation → Nat × Nat
  | .tampering => (100_00, 250_00)
  | .overcrowding => (500_00, 500_00)
  | _ => (200_00, 500_00)

/-- Table 112.4.2, "Working without permits (Plus Double Permit Fees)", read
as: the permit fee paid becomes twice the fee. -/
def feeWithoutPermitDoubled (fee : Nat) : Nat := 2 * fee

/-- The same, read as: double the fee is charged on top of the fee. -/
def feeWithoutPermitPlusDouble (fee : Nat) : Nat := fee + 2 * fee

/-! ### § 202: definitions with numbers -/

/-- "Foster Home": "not more than six children on a 24-hour basis". -/
def fosterHome (children : Nat) : Bool := children ≤ 6
/-- "Foster Group Home": "seven to 12 children". -/
def fosterGroupHome (children : Nat) : Bool := 7 ≤ children && children ≤ 12
/-- "General Residential Operation": "more than 7 children for 24 hours a day". -/
def generalResidential (children : Nat) : Bool := 7 < children

/-- "Child Day Care Facility": "more than five children older than 2 ½ years"
for less than 24 hours is Group E. Age in months: older than 30. -/
def childDayCareE (childrenOver30Months : Nat) (care24h : Bool) : Bool :=
  5 < childrenOver30Months && !care24h

/-- "Institutional Group I-1": "more than 16 persons, excluding staff". -/
def groupI1 (residents : Nat) : Bool := 16 < residents
/-- "Residential Group R-3": "Congregate living facilities (non-transient) with
16 or fewer occupants". -/
def congregateR3 (occupants : Nat) : Bool := occupants ≤ 16
/-- "Institutional Group I-2": medical care "for more than five persons". -/
def groupI2 (persons : Nat) : Bool := 5 < persons

/-- "Mid-Rise Building": an occupied floor "more than two stories and less
than 75 feet" above the lowest fire department vehicle access. -/
def midRise (storiesAbove heightFt : Nat) : Bool := 2 < storiesAbove && heightFt < 75

/-- "Single-Family Dwelling": not more than two units, or one unit plus a
detached secondary unit of not more than 900 sq ft. -/
def singleFamily (units secondaryArea : Nat) : Bool := units ≤ 2 || (units = 1 && secondaryArea ≤ 900)

/-- R-3: a transient lodging house "with five or fewer guestrooms and 10 or
fewer occupants" may be classed as a single-family dwelling (with seven more
conditions not modelled). -/
def lodgingAsSingleFamily (guestrooms occupants : Nat) : Bool := guestrooms ≤ 5 && occupants ≤ 10

/-- R-3, boarding houses, items 7 and 8: "not ... less than 200 square feet per
person" and not "greater than 16 for all occupants". -/
def boardingLoadOk (area occupants : Nat) : Bool := 200 * occupants ≤ area && occupants ≤ 16

/-- "Assisted Living Facility": "four or more persons" unrelated to the proprietor. -/
def assistedLiving (persons : Nat) : Bool := 4 ≤ persons

/-- "Critical Facilities": type E occupancies with "occupant load greater than 1000". -/
def criticalE (occupantLoad : Nat) : Bool := 1_000 < occupantLoad

/-- "Incipient Firefighting": handlines "flowing up to 125 gallons per minute";
"Advanced Exterior Firefighting": "up to 300". -/
def incipientFlow (gpm : Nat) : Bool := gpm ≤ 125
def advancedExteriorFlow (gpm : Nat) : Bool := gpm ≤ 300

/-- "Mobile Food Vendor Vehicle Park": "five or more mobile food vendor vehicles". -/
def mfuPark (vehicles : Nat) : Bool := 5 ≤ vehicles

/-- "Temporary": "in operation for no more than 180 days". -/
def temporary202 (days : Nat) : Bool := days ≤ 180

/-- "Unincorporated Area": not in a city "or within 2,500 feet of the
centerline of the Houston Ship Channel". Exactly 2,500 ft is within. -/
def unincorporated (inCity : Bool) (fromShipChannel : Nat) : Bool :=
  !inCity && 2_500 < fromShipChannel

/-- § 202 "Substantial Improvement" (a) and (b): the cost "exceeds 50 percent of
the building's value" (compared without rounding) for the named kinds, or a
change in occupancy classification. -/
def countySubstantial (u : Use) (cost value : Nat) (occupancyChange : Bool) : Bool :=
  let covered := match u with
    | .publicBuilding | .commercial => true
    | .multifamily n => 4 ≤ n
    | .singleFamily => false
  (covered && value < 2 * cost) || occupancyChange

/-- Loc. Gov't Code § 233.0615(a)(2): the same test for any "building", which
"includes an establishment or multifamily dwelling". Choice: every `Use`
counts as a building. -/
def stateSubstantial (_u : Use) (cost value : Nat) (occupancyChange : Bool) : Bool :=
  value < 2 * cost || occupancyChange

/-! ### §§ 308, 313: R occupancies -/

/-- §§ 308.1.4.1 and 313.2: charcoal burners, LP-gas or open-flame cooking,
generators and the like may not be used or stored on a balcony or patio or
"within 10 feet" of the building. Choice: exactly 10 ft is within. -/
def rEquipmentDistanceOk (ft : Nat) : Bool := 10 < ft

/-! ### §§ 319, 325: mobile food vendor vehicles and parks -/

/-- § 319.1.1 items 1–6 and § 319.1.3: 20 ft from structures, other MFUs,
combustible waste and other vehicles; 50 ft from fuel dispensing if using gas
or solid fuel; weather protection at most 700 sq ft, open on at least three
sides; egress at least 28 inches. -/
def mfuOk (s : MfuSite) : Bool :=
  20 ≤ s.toStructure && 20 ≤ s.toOtherMfu && 20 ≤ s.toCombustibleWaste
    && 20 ≤ s.toOtherVehicles && (!s.gasOrSolidFuel || 50 ≤ s.toFuelDispensing)
    && s.canopyArea ≤ 700 && 3 ≤ s.canopyOpenSides && 28 ≤ s.egressIn

/-- § 319.8.5.1 and § 325.2: no smoking "within 10 feet" of an MFU. -/
def smokingAllowedAt (ft : Nat) : Bool := 10 < ft

/-- § 325.4: occupant load signs where the boundary "is enclosed more than 50
percent"; the load is "calculated at 15 square feet per occupant" (rounded down). -/
def parkSignsRequired (enclosedPercent : Nat) : Bool := 50 < enclosedPercent
def parkOccupantLoad (area : Nat) : Nat := area / 15

/-- § 325.3: park egress pathways at least 44 inches. -/
def parkEgressOk (widthIn : Nat) : Bool := 44 ≤ widthIn

/-! ### § 322: battery storage (volumes in tenths of a cubic foot) -/

/-- § 322.1 Exceptions 3 and 6: lithium-ion batteries "rated at 300 watt-hours
or less", lithium metal batteries with "25 grams or less of lithium metal". -/
def liIonExempt (wattHours : Nat) : Bool := wattHours ≤ 300
def liMetalExempt (grams : Nat) : Bool := grams ≤ 25

/-- § 322.4.1: "A maximum volume of 15 cubic feet ... per fire area". -/
def limitedIndoorOk (perFireArea : Nat) : Bool := perFireArea ≤ 150

/-- § 322.4.1.1 item 2: containers and groups of containers at most 7.5 cu ft. -/
def collectionContainerOk (volume : Nat) : Bool := volume ≤ 75

/-- § 322.4.1.1 item 3: a second container or group "separated by not less
than 3 feet ... of open space or 10 feet ... of space that contains
combustible materials". -/
def collectionSpacingOk (ft : Nat) (combustiblesBetween : Bool) : Bool :=
  if combustiblesBetween then 10 ≤ ft else 3 ≤ ft

/-- § 322.4.1.1 item 4: "not less than 5 feet" from exits. -/
def collectionExitOk (ft : Nat) : Bool := 5 ≤ ft

/-- § 322.4.2.6: reduced requirements where the state of charge does not exceed
30 percent and verifying procedures are approved. -/
def reducedRequirements (stateOfChargePct : Nat) (procedures : Bool) : Bool :=
  stateOfChargePct ≤ 30 && procedures

/-- § 322.4.3.2: the least distance (feet) from buildings, lot lines, public
ways and egress. Item 4 is available only for at most 15 cu ft, and (for a
building) only where its exterior walls are non-combustible; otherwise item
1's 20 ft applies. -/
def outdoorMinDistance : OutdoorMethod → Nat
  | .plain => 20
  | .barrier2h => 3
  | .prefab2h => 3
  | .dotPacked v nc => if v ≤ 150 && nc then 3 else 20

/-- § 322.4.3.3: a pile at most 900 sq ft and 10 ft high. -/
def pileOk (area heightFt : Nat) : Bool := area ≤ 900 && heightFt ≤ 10

/-- § 322.4.3.3: storage areas separated by "not less than 20 feet". -/
def pileSeparationOk (ft : Nat) : Bool := 20 ≤ ft

/-- § 322.4.3.4: detection for piles "exceeding an aggregate area of 900
square feet". -/
def detectionRequired (pileAreas : List Nat) : Bool := 900 < pileAreas.sum

/-- § 322.4.3.6: weather protection counts as outdoor if walls block at most
one side and 25 percent of the perimeter, and the roof is at most 3,600 sq ft. -/
def weatherProtectionOutdoor (wallSides wallPct roofArea : Nat) : Bool :=
  wallSides ≤ 1 && wallPct ≤ 25 && roofArea ≤ 3_600

/-- § 322.5: other battery types above 15 cu ft per fire area. -/
def otherBatteryRulesApply (perFireArea : Nat) : Bool := 150 < perFireArea

/-- § 322.5.4: exhaust limits flammable gas to 25 percent of the LFL. -/
def exhaustOk (pctOfLfl : Nat) : Bool := pctOfLfl ≤ 25

/-- The metric figures § 322 prints, as (feet, millimetres). -/
def batteryConversions : List (Nat × Nat) :=
  [(3, 914), (5, 1524), (10, 3048), (20, 6096), (20, 4572)]

/-- A conversion is right if it is within 1 mm of feet × 304.8. -/
def conversionOk (p : Nat × Nat) : Bool :=
  let exact10 := p.1 * 3048   -- tenths of a millimetre
  exact10 ≤ p.2 * 10 + 10 && p.2 * 10 ≤ exact10 + 10

/-! ### FC Chapter 5: fire service features -/

/-- § 503.1.1: the road reaches "within 150 feet" of every part of the first
story; the official "is authorized to increase" it "up to 200 feet" under
Exception 1. The function gives the most that may be allowed. -/
def maxAccessDistance (c : AccessCase) : Nat :=
  if !c.excluded && (c.sprinklered || c.impractical || c.fewR3orU) then 200 else 150

def accessOk (c : AccessCase) : Bool := c.dist ≤ maxAccessDistance c

/-- § 503.2.1: unobstructed width "not less than 20 feet" and vertical
clearance "not less than 13 feet 6 inches" (162 inches). -/
def roadOk (widthFt clearanceIn : Nat) : Bool := 20 ≤ widthFt && 162 ≤ clearanceIn

/-- § 503.3: boundary lines at least 6 in wide (48 eighths), 4-inch letters
(32 eighths), legends at intervals "no greater than 25 feet". -/
def fireLaneMarkingOk (lineWidth letterHeight interval : Nat) : Bool :=
  48 ≤ lineWidth && 32 ≤ letterHeight && interval ≤ 25

/-- Minimum character height and stroke, in eighths of an inch. -/
structure Lettering where
  height : Nat
  stroke : Nat
  deriving DecidableEq, Repr

/-- § 505.1: address characters "not less than 4 inches" high, stroke ½ inch. -/
def addressLettering : Lettering := ⟨32, 4⟩
/-- § 505.1.1: multi-tenant exit doors, 2½ inches, stroke ¼ inch. -/
def suiteLettering : Lettering := ⟨20, 2⟩
/-- § 901.4.6.2: riser and pump room doors, 2 inches, stroke 3/8 inch. -/
def riserDoorLettering : Lettering := ⟨16, 3⟩
/-- § 506.3: "FIRE DEPT" on key boxes, "not less than 1 inch" (no stroke given). -/
def keyBoxLettering : Lettering := ⟨8, 0⟩
/-- § 5609.4.1: fireworks site address, four inches, ½ inch stroke. -/
def fireworksAddressLettering : Lettering := ⟨32, 4⟩

def Lettering.ok (req actual : Lettering) : Bool :=
  req.height ≤ actual.height && req.stroke ≤ actual.stroke

/-- § 503.6.1 item 2: the EAAP "shall not exceed a height of 5 feet". -/
def eaapOk (heightFt : Nat) : Bool := heightFt ≤ 5

/-- § 506.1: "a minimum of three representatives" on the after-hours list. -/
def representativesOk (n : Nat) : Bool := 3 ≤ n

/-- § 506.1.2 item 6: key box "within 20 feet of the main elevator bank". -/
def keyBoxNearElevator (ft : Nat) : Bool := ft ≤ 20

/-- § 503.6.1 item 1: a manual override or fail-safe system. -/
def gateOk503 (g : Gate) : Bool := g.manualOverride || g.failSafe

/-- § 506.1.3.3: a gated community's electric gate "must be designed to open
without the use of a key, card, code or key switch if the gate loses
electrical power". -/
def gateOk506 (g : Gate) : Bool := !g.gatedCommunity || g.failSafe

/-- § 510.1 Exceptions 4–6 (1–3 are discretionary and not modelled): buildings
under 50,000 sq ft; single-family and multifamily; and buildings under four
stories with under 50,000 sq ft per floor and no occupied space below grade. -/
def errcsExempt (b : ErrcsBuilding) : Bool :=
  b.totalArea < 50_000 || b.residential
    || (b.stories < 4 && b.largestFloor < 50_000 && !b.belowGradeOccupied)

def errcsRequired (b : ErrcsBuilding) : Bool := !errcsExempt b

/-- § 510.6.1: annual tests, plus "full system re-permitting every five (5)
years". Years since the last re-permit. -/
def errcsRepermitDue (yearsSince : Nat) : Bool := 5 ≤ yearsSince

/-! ### FC Chapter 9: fire protection systems -/

/-- § 901.4.6.3: riser and pump rooms "not less than 40°F". -/
def riserRoomTempOk (fahrenheit : Nat) : Bool := 40 ≤ fahrenheit

/-- § 903.7: "A minimum pressure safety factor of five psi shall be added". -/
def sprinklerDesignPressure (calculatedPsi : Nat) : Nat := calculatedPsi + 5

/-- § 904.12.1: the manual actuation device for a kitchen hood system. -/
def pullStationOk (fromHoodFt heightIn forceLb travelIn pathIn : Nat) : Bool :=
  10 ≤ fromHoodFt && fromHoodFt ≤ 20 && 42 ≤ heightIn && heightIn ≤ 48
    && forceLb ≤ 40 && travelIn ≤ 14 && 36 ≤ pathIn

/-- § 907.2: smoke detectors in "storage rooms larger than 200 square feet". -/
def storageRoomDetector (area : Nat) : Bool := 200 < area

/-- §§ 907.2.1, 907.2.1.3, 907.2.3, 907.2.6.4.1: a manual fire alarm system.
Group A at 100 or more; A-2 where alcohol is consumed at any load; Group E and
licensed day care (I-4) always (the E exceptions only drop the boxes, not the
system). `other` is outside what the county text says. -/
def manualAlarmRequired (o : AlarmOcc) (load : Nat) (alcohol : Bool) : Bool :=
  match o with
  | .groupA => 100 ≤ load
  | .groupA2 => alcohol || 100 ≤ load
  | .groupE | .groupI4 => true
  | .other => false

/-- §§ 907.2.1.1, 907.2.3 Exc. 1, 907.2.6.4.1 Exc.: emergency voice/alarm
communication. Group A at 300 or more; E and I-4 above 100. -/
def evacsRequired (o : AlarmOcc) (load : Nat) : Bool :=
  match o with
  | .groupA | .groupA2 => 300 ≤ load
  | .groupE | .groupI4 => 100 < load
  | .other => false

/-- § 907.2.1.1 Exception: the prerecorded announcement may be silenced "not
to exceed three minutes". -/
def liveVoiceWindowOk (minutes : Nat) : Bool := minutes ≤ 3

/-- § 913.7: the utility's outage report covers "the past 24 months". -/
def outageReportMonths : Nat := 24

/-- § 914.7.1: special amusement buildings are sprinklered, except (Exc. 1) a
temporary one under 1,000 sq ft with exit access travel under 50 ft. -/
def amusementSprinklersRequired (temporary : Bool) (area travel : Nat) : Bool :=
  !(temporary && area < 1_000 && travel < 50)

/-- § 918.2: remote hose connection pipe, "four inch ... for up to 1,000 ft.,
or 6 inch ... for over 1,000 ft." -/
def remotePipeDiameterIn (lengthFt : Nat) : Nat := if lengthFt ≤ 1_000 then 4 else 6

/-- § 918.2.1: connection 18–48 inches high and within 10 ft of an access door
or egress. -/
def remoteConnectionOk (heightIn distFt : Nat) : Bool :=
  18 ≤ heightIn && heightIn ≤ 48 && distFt ≤ 10

/-- § 918.4: every portion "within 150 feet of fire hose lay", "increased up
to 200 feet" if sprinklered. -/
def maxHoseLay (sprinklered : Bool) : Nat := if sprinklered then 200 else 150

/-! ### FC Chapter 56: explosives and fireworks -/

/-- § 5601.2.4.2: "a general liability insurance policy in the amount of $1 million". -/
def displayInsurance : Nat := 1_000_000_00

/-- § 5603.3: loss or theft reported "within 24 hours". -/
def lossReportedInTime (hours : Nat) : Bool := hours ≤ 24

/-- Table 5604.5.2(3), Division 1.4 explosives: the table has one row, "over
50" pounds, "Not Limited" above; every distance is 50 ft, and footnote (a)
makes intermagazine and intraline distance 100 ft for buildings other than
Type I or II construction; footnote (b) needs no intermagazine separation for
earth-covered magazines. The table is silent at 50 lb or less: `none`. -/
def intermagazineDistance (netLb : Nat) (typeIorII earthCovered : Bool) : Option Nat :=
  if netLb ≤ 50 then none
  else if earthCovered then some 0
  else some (if typeIorII then 50 else 100)

/-- § 5604.5.2.3: where 1.4G magazines cannot meet 50 ft, "only two magazines
will be allowed on same property". `none` is no limit from this clause. -/
def magazinesAllowed (meets50 : Bool) : Option Nat := if meets50 then none else some 2

/-- Table 5604.5.2(3) footnote b items 1–2: stones no heavier than 10 lb or
larger than 6 in; at least 2 ft of cover. -/
def earthCoverOk (stoneLb stoneIn coverFt : Nat) : Bool := stoneLb ≤ 10 && stoneIn ≤ 6 && 2 ≤ coverFt

/-- § 5609.2.1: temporary is "less than 180 days"; § 5609.2.2: permanent is
"more than 180 days". -/
def temporary5609 (days : Nat) : Bool := days < 180
def permanent5609 (days : Nat) : Bool := 180 < days

/-- § 5609.4.3: 125 lb of pyrotechnic material per control area, doubled
("increased 100 percent") if sprinklered throughout. Exception 2 (Group H-3,
by approval) is not modelled. -/
def maqLb (sprinklered : Bool) : Nat := if sprinklered then 250 else 125

/-- § 5609.4.3: without approved documentation, "25 percent of the gross
weight ... will be used"; compared as gross ≤ 4 × limit to avoid rounding. -/
def withinMaq (sprinklered : Bool) (documentedPyroLb : Option Nat) (grossLb : Nat) : Bool :=
  match documentedPyroLb with
  | some p => p ≤ maqLb sprinklered
  | none => grossLb ≤ 4 * maqLb sprinklered

/-- § 5609.4.2: fireworks in a residential building above 125 lb of
pyrotechnic material are a change in occupancy. -/
def residentialChangeOfOccupancy (pyroLb : Nat) : Bool := 125 < pyroLb

/-- Table 5609.4.1, minimum distances in feet. -/
def tableDistance : Exposure → Nat
  | .trailer => 0
  | .vehicle => 10
  | .building => 20
  | .combustibles => 30
  | .cooking => 50
  | .fuelDispenser => 100

/-- § 5609.4.4 Exception 1: trailers, semi-trailers and containers "used for
storage only must be separated by at least 50 feet from any building or
structure other than other trailers". -/
def requiredDistance (storageOnlyTrailer : Bool) (e : Exposure) : Nat :=
  if storageOnlyTrailer && e = .building then 50 else tableDistance e

/-- § 5609.4.4 Exception 3: stands on one property at least 10 ft apart, or
joined with no separation "if stands do not exceed 70 feet in length". Reading
chosen: the joined row's total length. -/
def standsSeparationOk (sepFt joinedLengthFt : Nat) : Bool :=
  10 ≤ sepFt || (sepFt = 0 && joinedLengthFt ≤ 70)

/-- § 5609.4.5.2: temporary power "for up to 180 days". -/
def temporaryPowerOk (days : Nat) : Bool := days ≤ 180

/-- § 5609.4.5.4.1–3: generator at least 10 ft away, fuel at least 10 ft away
and at most 10 gallons, a 6 B:C extinguisher within 75 ft. -/
def generatorOk (genFt fuelFt fuelGal extFt : Nat) : Bool :=
  10 ≤ genFt && 10 ≤ fuelFt && fuelGal ≤ 10 && extFt ≤ 75

/-- § 5609.4.6.1: a stand "less than 16 feet in length" needs one outward walk
door; "16 feet or longer", two. -/
def standDoorsRequired (lengthFt : Nat) : Nat := if lengthFt < 16 then 1 else 2

/-- §§ 5609.4.6.2–5609.4.6.4: travel at most 35 ft; doors at least 28 × 72 in;
6 ft from the counter front to the back; exit aisles at least 28 in. -/
def standEgressOk (travelFt doorW doorH counterFt aisleIn : Nat) : Bool :=
  travelFt ≤ 35 && 28 ≤ doorW && 72 ≤ doorH && 6 ≤ counterFt && 28 ≤ aisleIn

/-- § 5609.4.7.3: in stands, flame breaks "every 8-10 feet" make control
areas of at most 125 lb each. The text gives no sprinkler doubling here. -/
def standControlAreaOk (spacingFt pyroLb : Nat) : Bool :=
  8 ≤ spacingFt && spacingFt ≤ 10 && pyroLb ≤ 125

/-- §§ 5609.5.7.1–5609.5.7.4: indoor sites other than stands: at least three
exits, travel at most 75 ft, aisles 48 in, doors 36 in wide with 32 in clear. -/
def indoorEgressOk (exits travelFt aisleIn doorIn clearIn : Nat) : Bool :=
  3 ≤ exits && travelFt ≤ 75 && 48 ≤ aisleIn && 36 ≤ doorIn && 32 ≤ clearIn

/-- §§ 5609.5.8.2–5609.5.8.3: displays at most 6 ft inside the sales area, 12
ft along its perimeter. -/
def displayHeightOk (perimeter : Bool) (heightFt : Nat) : Bool :=
  heightFt ≤ (if perimeter then 12 else 6)

/-- § 5609.5.9.1.1: not fewer than two extinguishers, and one "for each 1,000
square feet". Choice: a part of 1,000 sq ft needs one more. -/
def extinguishersRequired (area : Nat) : Nat := max 2 ((area + 999) / 1_000)

/-- The 2005 grandfather clauses: existing, continuously permitted, not enlarged. -/
def LegacySite.legacy (s : LegacySite) : Bool := s.permittedBefore2005 && !s.enlarged

/-- § 5609.5.9.2: fire alarm exemption, under 3,000 sq ft. -/
def alarmExempt (s : LegacySite) : Bool := s.legacy && s.area < 3_000
/-- § 5609.5.9.3: sprinkler exemption, under 6,000 sq ft. -/
def sprinklerExempt (s : LegacySite) : Bool := s.legacy && s.area < 6_000
/-- § 5609.5.9.4: smoke and heat vent exemption, under 50,000 sq ft. -/
def ventExempt (s : LegacySite) : Bool := s.legacy && s.area < 50_000

/-- Occupations Code § 2154.251(a)(2): no retail sale of fireworks "within 100
feet of a place where flammable liquids or flammable compressed gasses are
stored and dispensed". -/
def stateFuelDistance : Nat := 100

/-- Loc. Gov't Code § 233.067(a): civil penalty "not to exceed $200 for each
day". -/
def stateCivilPerDay : Nat := 200_00

/-! ## 3. Statements and proofs -/

/-- `a < b` as a test is the negation of `b ≤ a`. -/
private theorem lt_eq_not_le (a b : Nat) : decide (a < b) = !decide (b ≤ a) := by
  by_cases h : a < b
  · have h' : ¬ b ≤ a := by omega
    simp [h, h']
  · have h' : b ≤ a := by omega
    simp [h, h']

/-! ### Permits -/

/-- An application with no extensions is abandoned at day 180; each extension
adds at most 90. -/
theorem abandon_day_monotone (filed e : Nat) :
    applicationAbandonDay filed e + 90 = applicationAbandonDay filed (e + 1) := by
  unfold applicationAbandonDay; omega

/-- **The half-fee window.** A suspension of 180 days to one year both voids
the permit and still qualifies for the half fee to recommence; past one year
the half-fee rule is gone. -/
theorem half_fee_window (fee d : Nat) (h1 : 180 ≤ d) (h2 : d ≤ 365) :
    suspensionInvalidates d = true ∧ recommenceFee fee true d = some (fee / 2) := by
  simp [suspensionInvalidates, recommenceFee, h1, h2]

theorem no_half_fee_after_a_year (fee d : Nat) (h : 365 < d) (u : Bool) :
    recommenceFee fee u d = none := by
  simp [recommenceFee]; intro _; omega

/-- Permits grow with quantity: more gas never removes a permit requirement. -/
theorem gas_permit_monotone (g : Gas) (a b : Nat) (hab : a ≤ b)
    (h : gasPermitRequired g a = true) : gasPermitRequired g b = true := by
  unfold gasPermitRequired at *
  cases hg : gasThreshold g <;> simp [hg] at h ⊢ <;> omega

/-- Highly toxic, pyrophoric and toxic gases need a permit in any amount. -/
theorem toxic_any_amount (n : Nat) (h : 0 < n) :
    gasPermitRequired .highlyToxic n = true ∧ gasPermitRequired .pyrophoric n = true
      ∧ gasPermitRequired .toxic n = true := by
  simp [gasPermitRequired, gasThreshold, h]

/-- For every liquid class the inside threshold is below the outside one. -/
theorem inside_threshold_lower (c : LiquidClass) :
    liquidThreshold c true < liquidThreshold c false := by
  cases c <;> decide

/-- Open-sided tents with clearance need no permit up to 700 sq ft; at 701 they do. -/
theorem open_tent_700 (a c : Nat) (hc : 12 ≤ c) (ha : a ≤ 700) :
    tentPermitRequired { area := a, openAllSides := true, aggregateArea := a, clearance := c } = false := by
  simp [tentPermitRequired, ha, hc]

/-- § 105.5.54 and § 322.1 Exceptions 3 and 6 meet exactly: a lithium-ion
device needs a permit if and only if its battery is not exempt. -/
theorem device_permit_iff_not_exempt (wh : Nat) :
    devicePermitRequired wh = !liIonExempt wh := by
  simp only [devicePermitRequired, liIonExempt]; exact lt_eq_not_le _ _

/-- Within one fire area, the permit line and the limited-storage line are the
same 15 cubic feet: limited storage never needs a permit, and anything that
needs one must be stored under § 322.4.2 or § 322.4.3. -/
theorem permit_iff_beyond_limited (v : Nat) :
    lithiumPermitRequired v = !limitedIndoorOk v := by
  simp only [lithiumPermitRequired, limitedIndoorOk]; exact lt_eq_not_le _ _

/-- **Accumulation is not per fire area.** Two fire areas holding 15 cu ft
each are each within limited storage, yet the 30 cu ft accumulation needs a
permit, if "accumulation" means the whole premises. -/
theorem fire_areas_vs_accumulation :
    limitedIndoorOk 150 = true ∧ lithiumPermitRequired (150 + 150) = true := by decide

/-- **The 180-day point.** A vendor park running exactly 180 days is
"Temporary" under § 202, yet it is a Vendor Park under § 105.5.68 (and so not
sent to Special Events). -/
theorem vendor_park_at_180_days : temporary202 180 = true ∧ vendorPark 3 180 = true := by decide

/-! ### Violations -/

/-- Every row of Table 112.4.2 is within § 112.4's $500 cap and its low end is
not above its high end. -/
theorem table_within_cap (c : Citation) :
    (fineRange c).1 ≤ (fineRange c).2 ∧ (fineRange c).2 ≤ maxFinePerOffense := by
  cases c <;> decide

/-- § 112.4's cap is the Class C maximum fine (Penal Code § 12.23). -/
theorem cap_is_class_C : maxFine .classC * 100 = maxFinePerOffense := by decide

/-- **"Plus Double Permit Fees" is ambiguous.** For any positive fee, the two
readings differ by one fee. -/
theorem double_fee_readings_differ (fee : Nat) (h : 0 < fee) :
    feeWithoutPermitDoubled fee < feeWithoutPermitPlusDouble fee := by
  simp [feeWithoutPermitDoubled, feeWithoutPermitPlusDouble]; omega

/-- A week of continued violation after notice: up to $3,500. -/
theorem week_of_violations : maxFineOverDays 7 = 3_500_00 := by decide

/-! ### Definitions -/

/-- **Foster Group Home and General Residential Operation overlap** at 8–12
children; at 7 only the first applies, at 13 only the second. -/
theorem foster_overlap (n : Nat) :
    (fosterGroupHome n = true ∧ generalResidential n = true) ↔ (8 ≤ n ∧ n ≤ 12) := by
  simp [fosterGroupHome, generalResidential]; omega

/-- Foster Home and Foster Group Home partition 0–12 children. -/
theorem foster_home_partition (n : Nat) (h : n ≤ 12) :
    fosterHome n = !fosterGroupHome n := by
  unfold fosterHome fosterGroupHome
  by_cases h6 : n ≤ 6
  · have h7 : ¬ 7 ≤ n := by omega
    simp [h6, h7]
  · have h7 : 7 ≤ n := by omega
    simp [h6, h7, h]

/-- I-1 and congregate R-3 split exactly at 16. -/
theorem i1_r3_partition (n : Nat) : groupI1 n = !congregateR3 n := by
  simp only [groupI1, congregateR3]; exact lt_eq_not_le _ _

/-- A boarding house never holds more than one occupant per 200 sq ft, and 16 at most. -/
theorem boarding_cap (area n : Nat) (h : boardingLoadOk area n = true) :
    n ≤ area / 200 ∧ n ≤ 16 := by
  simp [boardingLoadOk] at h
  exact ⟨(Nat.le_div_iff_mul_le (by decide)).2 (by omega), h.2⟩

/-- **County substantial improvement is narrower than the state's.** Whatever
the county definition catches, the state's does too; a triplex rebuilt at 60%
of value is caught only by the state's. -/
theorem county_substantial_narrower (u : Use) (c v : Nat) (o : Bool)
    (h : countySubstantial u c v o = true) : stateSubstantial u c v o = true := by
  unfold countySubstantial at h; unfold stateSubstantial
  simp only [Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq] at h ⊢
  rcases h with ⟨_, h⟩ | h
  · exact Or.inl h
  · exact Or.inr h

theorem triplex_differs :
    countySubstantial (.multifamily 3) 60 100 false = false
      ∧ stateSubstantial (.multifamily 3) 60 100 false = true := by decide

/-- **180 days is the hinge three definitions disagree about.** Under § 5609.2 a
180-day fireworks structure is neither temporary nor permanent; under § 202 it
is temporary. Every other duration falls in exactly one § 5609.2 class. -/
theorem day_180_gap :
    temporary5609 180 = false ∧ permanent5609 180 = false ∧ temporary202 180 = true := by decide

theorem fireworks_durations_partition (d : Nat) (h : d ≠ 180) :
    temporary5609 d = !permanent5609 d := by
  unfold temporary5609 permanent5609
  by_cases hd : d < 180
  · have h' : ¬ 180 < d := by omega
    simp [hd, h']
  · have h' : 180 < d := by omega
    simp [hd, h']

/-! ### Batteries -/

/-- A single compliant outdoor pile never triggers § 322.4.3.4 detection; only
several piles together can. -/
theorem single_pile_no_detection (a h : Nat) (hp : pileOk a h = true) :
    detectionRequired [a] = false := by
  simp only [pileOk, Bool.and_eq_true, decide_eq_true_eq] at hp
  unfold detectionRequired
  apply decide_eq_false
  simp only [List.sum_cons, List.sum_nil]
  omega

theorem two_piles_can_need_detection :
    pileOk 500 8 = true ∧ detectionRequired [500, 500] = true := by decide

/-- Every protection method needs at least 3 ft and none more than 20. -/
theorem outdoor_distance_bounds (m : OutdoorMethod) :
    3 ≤ outdoorMinDistance m ∧ outdoorMinDistance m ≤ 20 := by
  cases m with
  | dotPacked v nc => simp only [outdoorMinDistance]; split <;> decide
  | _ => decide

/-- **§ 322.4.3.6's "20 feet (4572mm)" is wrong**: every other metric figure in
§ 322 matches its feet, and 4572 mm is 15 ft. -/
theorem battery_mm_conversions :
    (batteryConversions.filter (fun p => !conversionOk p)) = [(20, 4572)]
      ∧ conversionOk (15, 4572) = true := by decide

/-! ### Fire service features -/

/-- Access distance is always 150 or 200 ft; buildings Exception 1 excludes
(H, I, high-piled, high-rise) never get past 150. -/
theorem access_distance_bounds (c : AccessCase) :
    150 ≤ maxAccessDistance c ∧ maxAccessDistance c ≤ 200 := by
  unfold maxAccessDistance; split <;> decide

theorem excluded_capped_150 (c : AccessCase) (h : c.excluded = true) :
    maxAccessDistance c = 150 := by
  simp [maxAccessDistance, h]

/-- The § 918.4 hose lay mirrors § 503.1.1: 150 ft, or 200 if sprinklered. -/
theorem hose_lay_mirrors_access (c : AccessCase) (h1 : c.excluded = false) :
    maxAccessDistance { c with impractical := false, fewR3orU := false } = maxHoseLay c.sprinklered := by
  cases hs : c.sprinklered <;> simp [maxAccessDistance, maxHoseLay, h1]

/-- **The gate rules differ.** A gated community's electric gate with only a
manual override satisfies § 503.6.1 but not § 506.1.3.3. A fail-safe gate
satisfies both. -/
theorem gate_rules_differ :
    let g : Gate := { manualOverride := true, failSafe := false, gatedCommunity := true }
    gateOk503 g = true ∧ gateOk506 g = false := by decide

theorem failsafe_satisfies_both (g : Gate) (h : g.failSafe = true) :
    gateOk503 g = true ∧ gateOk506 g = true := by
  simp [gateOk503, gateOk506, h]

/-- For a low-rise non-residential building with nothing below grade, § 510
coverage turns on one floor reaching 50,000 sq ft. -/
theorem errcs_low_rise (b : ErrcsBuilding) (hs : b.stories < 4) (hb : b.belowGradeOccupied = false)
    (hr : b.residential = false) (hle : b.largestFloor ≤ b.totalArea) :
    errcsRequired b = true ↔ 50_000 ≤ b.largestFloor := by
  simp [errcsRequired, errcsExempt, hs, hb, hr]; omega

/-- Of the lettering rules, the address (and fireworks address) is the largest. -/
theorem address_lettering_largest :
    [suiteLettering, riserDoorLettering, keyBoxLettering].all
      (fun l => l.height ≤ addressLettering.height && l.stroke ≤ addressLettering.stroke) = true
      ∧ fireworksAddressLettering = addressLettering := by decide

/-! ### Fire protection systems -/

/-- Where voice/alarm communication is required, so is a manual alarm system. -/
theorem evacs_implies_manual (o : AlarmOcc) (n : Nat) (a : Bool)
    (h : evacsRequired o n = true) : manualAlarmRequired o n a = true := by
  cases o <;> simp [evacsRequired, manualAlarmRequired] at * <;> omega

/-- An A-2 occupancy serving alcohol needs a manual alarm at any load, though
Group A in general starts at 100. -/
theorem a2_alcohol_any_load (n : Nat) : manualAlarmRequired .groupA2 n true = true := by
  simp [manualAlarmRequired]

/-- The remote hose pipe size is 4 inches through 1,000 ft and 6 beyond. -/
theorem remote_pipe_two_sizes (l : Nat) :
    remotePipeDiameterIn l = 4 ∨ remotePipeDiameterIn l = 6 := by
  unfold remotePipeDiameterIn; split <;> simp

/-- Only temporary amusement buildings can escape sprinklers. -/
theorem permanent_amusement_sprinklered (a t : Nat) :
    amusementSprinklersRequired false a t = true := by
  simp [amusementSprinklersRequired]

/-! ### Explosives and fireworks -/

/-- The grandfather clauses are nested: an alarm exemption implies a
sprinkler exemption, which implies a vent exemption. -/
theorem grandfather_nested (s : LegacySite) :
    (alarmExempt s = true → sprinklerExempt s = true) ∧
      (sprinklerExempt s = true → ventExempt s = true) := by
  simp [alarmExempt, sprinklerExempt, ventExempt]
  constructor <;> intro h1 h2 <;> exact ⟨h1, by omega⟩

/-- Without documentation, a control area may hold 500 lb gross (1,000 if
sprinklered), and the residential trigger equals the unsprinklered limit. -/
theorem undocumented_gross_limits :
    withinMaq false none 500 = true ∧ withinMaq false none 501 = false
      ∧ withinMaq true none 1_000 = true ∧ residentialChangeOfOccupancy (maqLb false) = false
      ∧ residentialChangeOfOccupancy (maqLb false + 1) = true := by decide

/-- **The trailer "exception" is stricter than the table**: 50 ft from
buildings, not 20. For every other exposure it changes nothing. -/
theorem trailer_exception_stricter :
    tableDistance .building < requiredDistance true .building
      ∧ ∀ e, e ≠ .building → requiredDistance true e = tableDistance e := by
  refine ⟨by decide, fun e he => ?_⟩
  simp [requiredDistance, he]

/-- The county's 100 ft from fuel dispensers matches the state's 100 ft retail
sales rule; the cooking distance in the table matches § 5609.4.7.2's 50 ft. -/
theorem fuel_and_cooking_distances :
    tableDistance .fuelDispenser = stateFuelDistance ∧ tableDistance .cooking = 50 := by decide

/-- Table 5604.5.2(3) is silent at or below 50 lb. -/
theorem qd_table_silent_at_50 (t e : Bool) : intermagazineDistance 50 t e = none := by
  simp [intermagazineDistance]

/-- Stands under 16 ft need one door; from 16 ft, two. -/
theorem stand_doors (l : Nat) : standDoorsRequired l = if l < 16 then 1 else 2 := rfl

/-- Extinguishers grow with area and are never fewer than two. -/
theorem extinguishers_at_least_two (a : Nat) : 2 ≤ extinguishersRequired a :=
  Nat.le_max_left _ _

/-- § 112.4's $500 a day is more than the state civil penalty's $200 a day. -/
theorem criminal_cap_exceeds_state_civil : stateCivilPerDay < maxFinePerOffense := by decide

/-! ### Worked cases -/

-- 300 cu ft of oxygen needs no permit; 505 cu ft does.
example : gasPermitRequired .oxidizing 300 = false ∧ gasPermitRequired .oxidizing 505 = true := by decide
-- Six gallons of gasoline (Class I) inside needs a permit; outside it does not.
example : liquidPermitRequired .classI true 6 = true ∧ liquidPermitRequired .classI false 6 = false := by decide
-- A 600 sq ft closed tent needs a permit; the same tent open on all sides with 12 ft clearance does not.
example : tentPermitRequired { area := 600, aggregateArea := 600, clearance := 12 } = true
    ∧ tentPermitRequired { area := 600, openAllSides := true, aggregateArea := 600, clearance := 12 } = false := by
  decide
-- 120 people at an outdoor cook-off need a special event permit; 40 in a warehouse do not.
example : specialEventPermitRequired { attendees := 120, outdoors := true, nonAssemblyBuilding := false } = true
    ∧ specialEventPermitRequired { attendees := 40, outdoors := false, nonAssemblyBuilding := true } = false := by
  decide
-- Three vendors with 90 lb each and one with 150 lb (unapproved): the event fails § 105.5.59.
example : lpEventOk [90, 90, 90] false = true ∧ lpEventOk [90, 90, 150] false = false := by decide
-- A permit suspended 200 days with unchanged plans: half of a $1,000 fee to recommence.
example : recommenceFee 1_000_00 true 200 = some 500_00 := by decide
-- A taco truck 25 ft from everything, using propane, 60 ft from a gas pump, 30-inch door: compliant.
example : mfuOk
    { toStructure := 25, toOtherMfu := 25, toCombustibleWaste := 25, toOtherVehicles := 25,
      gasOrSolidFuel := true, toFuelDispensing := 60, egressIn := 30 } = true := by decide
-- A 3,000 sq ft enclosed food truck park: 200 occupants.
example : parkOccupantLoad 3_000 = 200 ∧ parkSignsRequired 60 = true := by decide
-- A 4,500 sq ft fireworks store: five extinguishers.
example : extinguishersRequired 4_500 = 5 := by decide
-- A legacy 4,000 sq ft store from 2003 needs an alarm but no sprinklers or vents.
example : alarmExempt { area := 4_000, permittedBefore2005 := true } = false
    ∧ sprinklerExempt { area := 4_000, permittedBefore2005 := true } = true
    ∧ ventExempt { area := 4_000, permittedBefore2005 := true } = true := by decide
-- An 80,000 sq ft, three-story office (about 26,700 sq ft a floor) needs no radio coverage system.
example : errcsRequired { totalArea := 80_000, stories := 3, largestFloor := 26_700 } = false := by decide
-- A 200-lb magazine of 1.4 explosives in a Type V building: 100 ft from the next magazine.
example : intermagazineDistance 200 false false = some 100 := by decide
-- A wall 210 ft from the access road is too far; 190 ft in a sprinklered building is allowed under Exception 1.1.
example : accessOk { dist := 210 } = false ∧ accessOk { dist := 190, sprinklered := true } = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(38, "Introduction"),
   (38, "Note_Concerning_FC_Chapter_1"),
   (38, "Section_105_Permits"),
   (38, "Section_107_Fees"),
   (38, "Section_112_Violations"),
   (38, "Section_202_Definitions"),
   (38, "Section_308"),
   (38, "Section_313"),
   (38, "Section_319"),
   (38, "Section_322_Battery_Storage"),
   (38, "Section_325_Mobile_Food_Vendor_Vehicle_Parks"),
   (38, "FC_Chapter_5_Fire_Service_Features"),
   (38, "FC_Chapter_9_Fire_Protection_Systems"),
   (38, "FC_Chapter_56_Explosives_And_Fireworks"),
   (38, "FC_Amendment_To_IFC_Appendix_B:_Fire-Flow_Requirements_For_Buildings"),
   (38, "FC_Exhibit_A_Additions,_Insertions,_Deletions_And_Changes_To_International_Fire_Code_2018_Edition")]

#guard countyCitesExist countyCites

/-- State sections the chapter rests on or this file compares with. -/
def cites : List (Code × String) :=
  [(.LG, "233.061"), (.LG, "233.0615"), (.LG, "233.065"), (.LG, "233.067"),
   (.LG, "352.016"), (.OC, "2154.202"), (.OC, "2154.251")]

#guard citesExist cites

end TxLaw.Harris.Rules.FireCode
