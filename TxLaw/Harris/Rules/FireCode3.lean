import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 38: Fire Code, technical amendments (part 3)

The county's amendments that `TxLaw.Harris.Rules.FireCode` and `FireCode2`
leave aside: battery-powered devices (§ 323) and lithium battery research,
testing, manufacturing and recycling (§ 324); emergency planning (§§ 403–405);
existing buildings (FC Chapter 11); energy systems (FC Chapter 12); lumber
yards (FC Chapter 28); temporary special event structures (FC Chapter 31);
high-piled storage (FC Chapter 32); hazardous materials (FC Chapter 50);
reference standards (FC Chapter 80); and the IBC amendments (BC Chapters 3, 4,
5, 10 and 31).

Layout as in `TxLaw/Rules/Theft.lean`: 1. Types, 2. the text clause by clause,
3. statements and proofs.

**Units.** Lengths in feet unless a name ends in `In` (inches); battery energy
in watt-hours; pH in tenths (`50` is 5.0); spill fractions in tenths of a
percent (`30` is 3.0 %); minutes and hours as named; areas in square feet.

**Values pointed to but not stated**, kept as parameters:
* Table 1103.1 ("shall be modified as follows: Click here for PDF version") –
  the modified table is only a PDF link: `table1103_1`;
* the listing standards (UL 2272, 2849, 3100, 3300, 2595, 1487, 4900, ASTM
  F2200, UL 325), NFPA 13/13D/72/70 and NFPA 1 § 20.5 / NFPA 101 ch. 33 are
  adopted by reference; compliance with them is a `Bool` fact.

Findings stated as theorems or comments:
* §§ 403.7.1.1 item 4 and 403.7.2.1 item 6 require back-up power for services
  "outlined in section 1203.2.21"; the county's § 1203.2 lists only
  1203.2.1 through 1203.2.19 (`backup_power_cross_reference_missing`).
* § 403.1 requires plans under "Sections 403.2 through 403.11.3.3" but
  evacuation drills only where §§ 403.2–403.10.6 require a plan.
* Table 405.3's footnote **a** reads as a rule about Group B buildings
  (occupant load 500, or more than 100 above or below exit discharge) but is
  attached to the "on each shift" entries of A, I and R-1 occupancies; markers
  **c** and **d** have no text; footnote **b** is about Group R-2 but marks
  Group B rows (`table_405_footnote_markers`).
* Table 405.3 lists Group B twice ("Group Bb"), with different participation:
  all occupants and staff (`group_B_listed_twice`).
* § 323.1.4 item 1 reads "a pH between 5.0 and 9.0.2" (a stray ".2").
* § 323.2.1 sends lead-acid charging to § 323.2.2.8, the *device* separation
  rule, not § 323.2.2.7 for removable batteries.
* § 323.1.2.1 is followed by 323.1.2.1.2; there is no 323.1.2.1.1.
* BC § 308.3.3 sends "Six to 16 persons receiving custodial care" to § 428;
  § 428.2 defines board and care as "at least four but not more than 16"
  (`custodial_ranges_differ`).
* § 428.2 classes 4–16 residents as "Small" and more than 16 as "Large";
  Table 428.3 splits small into 4–8 and 9–16, both NFPA 13D (`rbc_small_13D`).
* § 1101.2.1 makes a building with no record of a permit or certificate
  subject to review "regardless if any construction is required".
-/

namespace TxLaw.Harris.Rules.FireCode3

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Occupancy groups the amendments name. -/
inductive Group where
  | A | A1 | A2 | B | Bambulatory | Bclinic | E | F | H | I1 | I2 | I3 | I4
  | R1 | R2 | R3 | R4 | S2 | F2 | U | oneTwoFamily
  deriving DecidableEq, Repr

/-- § 323.1: what kind of battery-powered thing. -/
inductive Device where
  | micromobility | industrialTruck | industrialEquipment | robotic | appliance
  | automatedMobilePlatform | personalMobility
  deriving DecidableEq, Repr

/-- § 323.2: an indoor lithium-ion charging area. -/
structure IndoorCharging where
  sprinklered : Bool
  detection : Bool
  /-- Each charger plugs directly into a receptacle; no cords or power taps. -/
  directReceptacles : Bool
  combustibleStorage : Bool
  inEgress : Bool
  /-- Least spacing between removable batteries while charging, inches. -/
  batterySpacingIn : Nat
  /-- Least spacing between the batteries of charging devices, inches. -/
  deviceSpacingIn : Nat
  /-- Batteries isolated by fire-resistant material or in an approved rack/cabinet. -/
  isolatedOrRacked : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § 323: battery-powered devices -/

/-- § 323.1 Exceptions: under 300 Wh, or a powered mobility device for its
owner's personal use. -/
def s323Applies (d : Device) (wh : Nat) (ownerPersonalUse : Bool) : Bool :=
  300 ≤ wh && !(d == .personalMobility && ownerPersonalUse)

/-- § 323.1.2.1.2–.5, 323.6, 323.7.2, 323.10: the listing standard for each
kind, as the county names it (the standards themselves are external). -/
def listingStandards : Device → List String
  | .micromobility => ["UL 2272", "UL 2849"]
  | .automatedMobilePlatform => ["UL 3100"]
  | .robotic => ["UL 3300"]
  | .appliance | .industrialEquipment => ["UL 2595"]
  | _ => []

/-- § 323.6: battery containment enclosure: UL 1487 or specially designed and
approved. § 323.7.2, 323.10: exchange and multi-unit charging: UL 4900. -/
def enclosureStandard : String := "UL 1487"
def exchangeChargerStandard : String := "UL 4900"

/-- § 323.1.4: neutralize to pH between 5.0 and 9.0 (tenths). Free-flowing
electrolyte: the whole capacity of the largest cell; immobilized: 3.0 % of it
(tenths of a percent, so 1000 is the whole). -/
def neutralizedPHOk (pHTenths : Nat) : Bool := 50 ≤ pHTenths && pHTenths ≤ 90

def spillCapacityTenthsPct (immobilized : Bool) : Nat := if immobilized then 30 else 1000

/-- § 323.1.5.1: places where repair or charging *for business purposes* is
prohibited. -/
def businessChargingProhibited (g : Group) (sleepingRoomOrEgress : Bool) : Bool :=
  match g with
  | .oneTwoFamily | .R2 | .R3 | .R4 => true
  | .R1 => sleepingRoomOrEgress
  | _ => false

/-- § 323.2.2.1–323.2.2.8 for lithium-ion indoor charging. Spacing of 18 in
(457.2 mm) unless isolated or racked (323.2.2.7); devices 18 in apart always
(323.2.2.8) unless an enclosure under 323.6 is used. -/
def indoorLithiumOk (c : IndoorCharging) : Bool :=
  c.sprinklered && c.detection && c.directReceptacles && !c.combustibleStorage && !c.inEgress &&
    (c.isolatedOrRacked || 18 ≤ c.batterySpacingIn) &&
    (c.isolatedOrRacked || 18 ≤ c.deviceSpacingIn)

/-- § 323.2.1: lead-acid indoor charging needs § 323.1 and § 323.2.2.8 only
(device spacing), not sprinklers or detection. -/
def indoorLeadAcidOk (c : IndoorCharging) : Bool :=
  c.isolatedOrRacked || 18 ≤ c.deviceSpacingIn

/-- § 323.8: charging damaged devices or batteries is prohibited. -/
def mayCharge (damaged : Bool) : Bool := !damaged

/-- § 323.9.1: micromobility batteries and chargers: OEM, or compatible per the
manufacturer's instructions; anything else (aftermarket) is prohibited. -/
def micromobilityBatteryOk (oem compatiblePerManufacturer : Bool) : Bool :=
  oem || compatiblePerManufacturer

/-- § 323.1.1, 323.7.1: operational permits (§ 105.5 / 105.5.53). -/
def s323PermitRequired (applies : Bool) : Bool := applies

/-! ### § 324: lithium battery research, testing, manufacturing, recycling -/

/-- § 324.2: operations that bring an occupancy under § 324. -/
inductive Operation where
  | testing | research | manufacturing | recycling | collectionOnly
  deriving DecidableEq, Repr

/-- § 324.2.1: collection and collation only is not regulated here (goes to § 322). -/
def s324Applies : Operation → Bool
  | .collectionOnly => false
  | _ => true

/-- § 324.5: the technical report must evaluate twelve listed items. -/
def s324ReportItems : Nat := 12

/-- § 324.5 item 6: high-piled storage rules where storage exceeds 6 ft. -/
def highPiledEvaluated (heightFt : Nat) : Bool := 6 < heightFt

/-- § 324.10: rooms needing 2-hour fire barriers: research/manufacturing
charging or testing more than 2 kWh (watt-hours here), any destructive testing,
any recycling. -/
def needsTwoHourSeparation (op : Operation) (chargedWh : Nat) (destructive : Bool) : Bool :=
  match op with
  | .research | .manufacturing => 2000 < chargedWh || destructive
  | .testing => destructive
  | .recycling => true
  | .collectionOnly => false

def separationHours : Nat := 2

/-- §§ 324.3, 324.4, 324.8, 324.9: permit, fire safety plan, sprinklers and
detection for every regulated operation. -/
def s324Complies (op : Operation) (permit plan report sprinklers detection : Bool) : Bool :=
  !s324Applies op || (permit && plan && report && sprinklers && detection)

/-! ### §§ 403–405: emergency planning -/

/-- § 403.7.1.1, 403.7.2.1: hours within which back-up power must be provided
in assisted living (I-1 and I-2). -/
def backupPowerHours : Nat := 3

/-- § 403.7.1.1, 403.7.2.1: the section whose services the back-up power must
maintain. -/
def backupPowerSection : Nat := 21

/-- § 1203.2 (as amended): emergency and standby power where required by
§§ 1203.2.1 through 1203.2.19. -/
def s1203_2Subsections : List Nat := List.range' 1 19

/-- § 403.10.6 Exceptions: no lithium plan for new or refurbished batteries in
or packed with equipment, retail-packaged cells ≤ 300 Wh (lithium-ion) or
≤ 25 g lithium metal, or personal use in dwellings and R-1/R-2 units. -/
def lithiumPlanRequired (lithiumActivity installedOrPacked : Bool) (retailWh lithiumGrams : Option Nat)
    (personalDwellingUse : Bool) : Bool :=
  let smallRetail := match retailWh, lithiumGrams with
    | some w, _ => w ≤ 300
    | _, some g => g ≤ 25
    | none, none => false
  lithiumActivity && !installedOrPacked && !smallRetail && !personalDwellingUse

/-- § 403.11.3.1: crowd managers – at least two, and one for each 250 persons
or portion thereof. Exceptions 1 and 2 remove the duty; Exception 3 lets the
official reduce it (not modelled as a number). -/
def crowdManagers (persons : Nat) (outdoor religiousWorship : Bool) : Nat :=
  if outdoor && persons < 500 then 0
  else if religiousWorship && persons ≤ 1000 then 0
  else max 2 ((persons + 249) / 250)

/-- § 404.3: plans reviewed at least annually (months), or sooner on change. -/
def planReviewMonths : Nat := 12

/-- Table 405.3: drills per year and who takes part, row by row as printed. -/
inductive Who where
  | staff | allOccupants | employees
  deriving DecidableEq, Repr

structure DrillRow where
  group : Group
  perYear : Nat
  eachShift : Bool
  who : Who
  /-- Footnote markers printed on the row. -/
  markers : List Char
  deriving DecidableEq, Repr

def table405 : List DrillRow :=
  [⟨.A, 4, false, .staff, []⟩,
   ⟨.B, 1, false, .allOccupants, ['b']⟩,
   ⟨.Bambulatory, 4, true, .staff, ['c', 'a']⟩,
   ⟨.Bclinic, 1, false, .staff, ['b']⟩,
   ⟨.E, 4, false, .allOccupants, []⟩,
   ⟨.F, 1, false, .employees, []⟩,
   ⟨.I1, 2, true, .allOccupants, ['a']⟩,
   ⟨.I2, 4, true, .staff, ['a']⟩,
   ⟨.I3, 4, true, .staff, ['a']⟩,
   ⟨.I4, 12, true, .allOccupants, ['a']⟩,
   ⟨.R1, 4, true, .employees, []⟩,
   ⟨.R2, 4, false, .allOccupants, ['d']⟩,
   ⟨.R4, 2, true, .allOccupants, ['a']⟩]

/-- Footnotes with text under Table 405.3. -/
def table405FootnotesWithText : List Char := ['a', 'b']

/-- Table 405.3 footnote a: drills required in Group B buildings with an
occupant load of 500 or more, or more than 100 above or below the lowest
level of exit discharge. -/
def footnoteADrillsRequired (load aboveOrBelowDischarge : Nat) : Bool :=
  500 ≤ load || 100 < aboveOrBelowDischarge

/-! ### FC Chapter 11: existing buildings -/

/-- § 1101.2.1: an existing building is subject to review if (1) it was
permitted after 1 Jan 2005 with a certificate and then closed or unused more
than 30 days, (2) it has no record of a permit or certificate, or (3) any
construction beyond interior finish maintenance takes place. The official may
also require compliance in the interest of safety. -/
def ch11Review (permittedAfter2005WithCO : Bool) (daysClosed : Nat) (noRecord construction
    officialRequires : Bool) : Bool :=
  (permittedAfter2005WithCO && 30 < daysClosed) || noRecord || construction || officialRequires

/-- Table 1103.1 as modified is only a PDF link; its content is a parameter. -/
abbrev Table1103_1 := Group → Bool

/-- § 1103.5.1: an A-2 with alcohol and an occupant load of 300 or more needs
sprinklers. Separated A-2 areas sharing circulation aggregate their loads. -/
def a2Sprinklers (alcohol : Bool) (loads : List Nat) (shareCirculation : Bool) : Bool :=
  alcohol && if shareCirculation then 300 ≤ loads.sum else loads.any (300 ≤ ·)

/-- § 1103.7.1: manual alarm in A-1/A-2 with load ≥ 300 or alcohol. -/
def aManualAlarm (load : Nat) (alcohol : Bool) : Bool := 300 ≤ load || alcohol

/-- § 1103.7.6.1: R-1 hotel/motel manual alarm if more than three stories or
more than 20 sleeping units, unless an exception applies. -/
def r1ManualAlarm (stories units : Nat) (exception : Bool) : Bool :=
  (3 < stories || 20 < units) && !exception

/-- § 1103.7.7: R-2 manual alarm if more than three stories or more than 16
units, unless an exception applies. -/
def r2ManualAlarm (stories units : Nat) (exception : Bool) : Bool :=
  (3 < stories || 16 < units) && !exception

/-- § 1103.7.7 Exception 1: units separated by at least 3/4-hour barriers
(minutes: 45) with independent exits. -/
def r2Exception1 (barrierMinutes : Nat) (independentExit : Bool) : Bool :=
  45 ≤ barrierMinutes && independentExit

/-! ### FC Chapter 12: energy systems -/

/-- § 1203.2.19: critical facilities need standby and emergency power. -/
inductive Load where
  | smokeControl | smokeproofVentilation | electricFirePump | elevators
  | voiceAlarm | fireAlarm | fireDetection | elevatorCarLighting | egressLighting
  deriving DecidableEq, Repr

/-- § 1203.2.19.1.1 (standby) and 1203.2.19.2.1 (emergency). -/
def isStandby : Load → Bool
  | .smokeControl | .smokeproofVentilation | .electricFirePump | .elevators => true
  | _ => false

def isEmergency (l : Load) : Bool := !isStandby l

/-- § 1203.1.8: I-2 generators in a flood hazard area follow the county
floodplain regulations (ch. 19). -/
def generatorFollowsFloodRules (groupI2 inFloodHazard newGenerator : Bool) : Bool :=
  groupI2 && inFloodHazard && newGenerator

/-! ### FC Chapter 28: lumber yards -/

/-- § 2808.4: piles 30 ft apart in all directions. -/
def pileSeparationFt : Nat := 30

/-- § 2808.11: examples of acceptable water supply; hydrants within 1,000 ft,
or a system giving at least 60 psi and 250 gpm everywhere. -/
def hydrantDistanceFt : Nat := 1000
def systemOk (psi gpm : Nat) : Bool := 60 ≤ psi && 250 ≤ gpm

/-- § 2808.13: entry gates at least 14 ft wide. -/
def gateOk (widthFt : Nat) : Bool := 14 ≤ widthFt

/-- § 2808.10, 2808.12: plan submitted and approved; name, address and a
24-hour contact posted at the main entrance. -/
def lumberYardOk (pileGapFt : Nat) (planApproved namePosted contactPosted : Bool) (gateFt : Nat) :
    Bool :=
  pileSeparationFt ≤ pileGapFt && planApproved && namePosted && contactPosted && gateOk gateFt

/-! ### FC Chapter 31: temporary special event structures -/

/-- § 3105.6.1–3105.6.2: an as-built certificate from the design professional,
or an independent inspector whose report goes to the official; uncorrected
discrepancies go to the official. -/
def tsesOk (asBuiltCertificate inspectorReportFiled : Bool) : Bool :=
  asBuiltCertificate || inspectorReportFiled

def discrepancyReported (corrected : Bool) : Bool := !corrected

/-! ### FC Chapters 32, 50: engineered plans -/

/-- § 3201.5 and § 5001.7: high-piled storage and Group H need a Texas-licensed
engineer specializing in fire protection. -/
def needsFireEngineer (highPiled groupH : Bool) : Bool := highPiled || groupH

/-! ### FC Chapter 80: reference standards -/

/-- Chapter 80 opening paragraph: if the state has adopted a listed standard,
"the more stringent and/or more current" applies. Larger is stricter. -/
def stateOrListed (listed stateAdopted : Option Nat) : Option Nat :=
  match listed, stateAdopted with
  | some a, some b => some (max a b)
  | some a, none => some a
  | none, b => b

/-- Chapter 80 additions: NFPA 1 § 20.5 and NFPA 101 ch. 33, current state
editions. -/
def addedStandards : List String := ["NFPA 1 Section 20.5", "NFPA 101 Chapter 33"]

/-! ### BC Chapters 3 and 4: board and care -/

/-- BC § 308.3.3: "Six to 16 persons receiving custodial care" refer to § 428. -/
def bc308Range (n : Nat) : Bool := 6 ≤ n && n ≤ 16

/-- BC § 428.2: Residential Board and Care: at least four, not more than 16. -/
def bc428Range (n : Nat) : Bool := 4 ≤ n && n ≤ 16

/-- BC § 403.4.7: smoke removal for floors more than 75 ft above fire
department vehicle access. -/
def smokeRemoval (heightFt : Nat) : Bool := 75 < heightFt

/-- Table 428.3 classifications. -/
inductive RBC where
  | rbc8A | rbc16A | i1 | rbc8B | rbc16B | i2 | notRBC
  deriving DecidableEq, Repr

/-- Table 428.3: by residents (licensed maximum; unlicensed → RBC-16B per
footnote a) and whether all can move to safety within 3 minutes (footnote b). -/
def classifyRBC (residents : Nat) (licensed : Bool) (evacuationMinutes : Nat) : RBC :=
  if !licensed then .rbc16B
  else if residents < 4 then .notRBC
  else
    let capable := evacuationMinutes ≤ 3
    if residents ≤ 8 then (if capable then .rbc8A else .rbc8B)
    else if residents ≤ 16 then (if capable then .rbc16A else .rbc16B)
    else (if capable then .i1 else .i2)

/-- Table 428.3 / §§ 428.4.1–428.4.2: sprinkler standard. -/
def sprinklerStandard : RBC → String
  | .rbc8A | .rbc16A | .rbc8B | .rbc16B => "NFPA 13D"
  | .i1 | .i2 => "NFPA 13"
  | .notRBC => ""

/-- § 428.5, Table note f: alarms per NFPA 72 for all. -/
def alarmStandard (_ : RBC) : String := "NFPA 72"

/-- § 428.3: not allowed in multifamily or mixed use unless the whole building
is Group I. -/
def rbcLocationOk (multifamilyOrMixed wholeBuildingI : Bool) : Bool :=
  !multifamilyOrMixed || wholeBuildingI

/-- § 428.2: where state or federal rules conflict, the more stringent applies. -/
def moreStringent (county stateFed : Nat) : Nat := max county stateFed

/-! ### BC Chapters 5, 10, 31 -/

/-- BC Table 508.4 footnote g: B need not be separated from F-2, S-2 or U
unless the building or fire code official requires it. -/
def separationRequired (a b : Group) (officialRequires : Bool) : Bool :=
  match a, b with
  | .B, .F2 | .B, .S2 | .B, .U => officialRequires
  | _, _ => true

/-- BC Table 1004.5: escape/panic gaming rooms, 11 net sq ft per occupant;
occupant load rounds up. -/
def escapeRoomLoad (netSqFt : Nat) : Nat := (netSqFt + 10) / 11

/-- BC § 3110.4: an electric vehicular gate has a manual override or
fail-safe (approved), an EAAP outside near the entrance no higher than 5 ft,
and a key switch or lock box. -/
def gateHardwareOk (overrideOrFailSafe : Bool) (eaapHeightFt : Nat) (keySwitchOrLockBox
    keypadClear : Bool) : Bool :=
  overrideOrFailSafe && eaapHeightFt ≤ 5 && keySwitchOrLockBox && keypadClear

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. FC Exhibit B (a note introducing the
BC chapters) is in the coverage CSV. -/
def countyCites : List (Nat × String) :=
  [(38, "Section_323_Battery-Powered_Devices,_Trucks,_Equipment_And_Appliances"),
   (38, "Section_324_Lithium-Ion_And_Lithium_Metal_Battery_Research,_Testing,_Manufacturing_Or_Recyling"),
   (38, "Section_403"), (38, "Section_404"), (38, "Section_405"),
   (38, "FC_Chapter_11_Construction_Requirements_For_Existing_Buildings"),
   (38, "FC_Chapter_12_Energy_Systems"),
   (38, "FC_Chapter_28_Lumber_Yards_And_Agro-Industrial,_Solid_Biomass_And_Woodworking_Facilities"),
   (38, "FC_Chapter_31_Tents,_Temporary_Special_Event_Structures_And_Other_Membrane_Structures"),
   (38, "FC_Chapter_32_High_Piled_Combustible_Storage"),
   (38, "FC_Chapter_50_Hazardous_Materials-\x2dGeneral_Provisions"),
   (38, "FC_Chapter_80_Reference_Standards"),
   (38, "BC_Chapter_3_Occupancy,_Classification_And_Use"),
   (38, "BC_Chapter_4_Special_Detailed_Requirements_Based_On_Use_And_Occupancy"),
   (38, "BC_Chapter_5_General_Buildings_Heights_And_Areas"),
   (38, "BC_Chapter_10_Means_Of_Egress"), (38, "BC_Chapter_31_Special_Construction")]

#guard countyCitesExist countyCites

/-- **A cross-reference to nothing.** The back-up power duty points to
§ 1203.2.21; the county's § 1203.2 runs only to 1203.2.19. -/
theorem backup_power_cross_reference_missing : backupPowerSection ∉ s1203_2Subsections := by
  decide

/-- **Table 405.3's footnotes.** Markers c and d are printed but have no text,
and footnote b (about R-2) is printed on Group B rows. -/
theorem table_405_footnote_markers :
    (table405.any fun r => r.markers.contains 'c') = true ∧
    table405FootnotesWithText.contains 'c' = false ∧
    table405FootnotesWithText.contains 'd' = false ∧
    (table405.filter fun r => r.markers.contains 'b').map (·.group) = [.B, .Bclinic] := by
  decide

/-- **Group B twice**, with different participation. -/
theorem group_B_listed_twice :
    (table405.filter fun r => r.group == .B || r.group == .Bclinic).map (·.who) =
      [.allOccupants, .staff] := by decide

/-- I-4 (day care) drills most often: monthly on each shift. -/
theorem i4_most_frequent (r : DrillRow) (h : r ∈ table405) : r.perYear ≤ 12 := by
  simp [table405] at h
  rcases h with h | h | h | h | h | h | h | h | h | h | h | h | h <;> subst h <;> decide

/-- Crowd managers: at least two whenever any are needed; 1,001 people need five. -/
theorem crowd_managers_floor (n : Nat) (h : 500 ≤ n) : 2 ≤ crowdManagers n true false := by
  have : ¬ n < 500 := by omega
  simp [crowdManagers, this]
  omega

example : crowdManagers 1001 false false = 5 := by decide
example : crowdManagers 499 true false = 0 := by decide
example : crowdManagers 1000 false true = 0 := by decide
example : crowdManagers 100 false false = 2 := by decide

/-- One manager for each 250 or portion: never fewer than persons / 250. -/
theorem crowd_managers_ratio (n : Nat) : n / 250 ≤ crowdManagers n false false := by
  simp [crowdManagers]
  omega

/-- § 323: a 299 Wh battery is exempt; a commuter's own scooter is exempt; a
rental fleet's is not. -/
theorem s323_exceptions :
    s323Applies .micromobility 299 false = false ∧
    s323Applies .personalMobility 500 true = false ∧
    s323Applies .micromobility 500 false = true := by decide

/-- Business charging in an R-1 lobby is allowed by § 323.1.5.1; in an R-1
sleeping room it is not; in an R-2 anywhere it is not. -/
theorem business_charging_places :
    businessChargingProhibited .R1 false = false ∧ businessChargingProhibited .R1 true = true ∧
    businessChargingProhibited .R2 false = true := by decide

/-- Batteries 17 inches apart fail unless isolated or racked. -/
theorem seventeen_inches_fails :
    indoorLithiumOk ⟨true, true, true, false, false, 17, 18, false⟩ = false ∧
    indoorLithiumOk ⟨true, true, true, false, false, 17, 18, true⟩ = true := by decide

/-- Lead-acid charging needs no sprinklers under § 323.2.1. -/
theorem lead_acid_no_sprinklers : indoorLeadAcidOk ⟨false, false, true, false, false, 0, 18, false⟩ = true := by
  decide

/-- Immobilized electrolyte: 3 % of the full spill capacity. -/
theorem spill_fraction : spillCapacityTenthsPct true * 1000 = 30 * spillCapacityTenthsPct false := rfl

/-- § 324.10: recycling any quantity needs 2-hour separation; research at
exactly 2 kWh without destructive testing does not. -/
theorem separation_thresholds :
    needsTwoHourSeparation .recycling 0 false = true ∧
    needsTwoHourSeparation .research 2000 false = false ∧
    needsTwoHourSeparation .research 2001 false = true := by decide

/-- A collection point is outside § 324 whatever it lacks. -/
theorem collection_outside_324 : s324Complies .collectionOnly false false false false false = true := rfl

/-- Lithium plan exceptions: a retail 300 Wh pack needs no plan; 301 Wh does. -/
theorem lithium_plan_threshold :
    lithiumPlanRequired true false (some 300) none false = false ∧
    lithiumPlanRequired true false (some 301) none false = true := by decide

/-- Chapter 11: one day over 30 brings a permitted building under review. -/
theorem ch11_31_days : ch11Review true 31 false false false = true ∧
    ch11Review true 30 false false false = false := by decide

/-- § 1103.5.1: two A-2 areas of 200 sharing circulation need sprinklers;
separately they would not. -/
theorem a2_aggregate : a2Sprinklers true [200, 200] true = true ∧
    a2Sprinklers true [200, 200] false = false := by decide

/-- R-2's unit threshold (16) is lower than R-1's (20). -/
theorem r2_stricter_than_r1 : r2ManualAlarm 2 18 false = true ∧ r1ManualAlarm 2 18 false = false := by
  decide

/-- Standby and emergency loads partition the list. -/
theorem loads_partition (l : Load) : isStandby l = !isEmergency l := by
  cases l <;> rfl

/-- Lumber yards: 29 ft between piles fails. -/
theorem pile_29_fails (p a c : Bool) (g : Nat) : lumberYardOk 29 p a c g = false := by
  simp [lumberYardOk, pileSeparationFt]

/-- 60 psi at 249 gpm fails § 2808.11 item 4. -/
theorem system_flow : systemOk 60 250 = true ∧ systemOk 60 249 = false := by decide

/-- **Two custodial-care ranges.** BC § 308.3.3 starts at six; § 428.2 at four. -/
theorem custodial_ranges_differ : bc428Range 4 = true ∧ bc308Range 4 = false := by decide

/-- Every RBC-small class uses NFPA 13D; large uses NFPA 13. -/
theorem rbc_small_13D (n m : Nat) (h1 : 4 ≤ n) (h2 : n ≤ 16) :
    sprinklerStandard (classifyRBC n true m) = "NFPA 13D" := by
  have : ¬ n < 4 := by omega
  simp only [classifyRBC, this, Bool.not_true, ite_false]
  by_cases h8 : n ≤ 8
  · by_cases hc : m ≤ 3 <;> simp [h8, hc, sprinklerStandard]
  · by_cases hc : m ≤ 3 <;> simp [h8, h2, hc, sprinklerStandard]

/-- An unlicensed home is RBC-16B whatever its size (footnote a). -/
theorem unlicensed_16B (n m : Nat) : classifyRBC n false m = .rbc16B := by simp [classifyRBC]

/-- The more stringent of county and state/federal applies. -/
theorem stringent_wins (a b : Nat) : a ≤ moreStringent a b ∧ b ≤ moreStringent a b := by
  simp [moreStringent]; omega

/-- B next to S-2 needs no separation unless an official requires it. -/
theorem b_s2 : separationRequired .B .S2 false = false ∧ separationRequired .B .A false = true := by
  decide

/-- A 550 sq ft escape room holds 50; 551 holds 51. -/
theorem escape_room_loads : escapeRoomLoad 550 = 50 ∧ escapeRoomLoad 551 = 51 := by decide

/-- An EAAP at 6 ft fails. -/
theorem eaap_height : gateHardwareOk true 6 true true = false ∧ gateHardwareOk true 5 true true = true := by
  decide

/-- Chapter 80: never weaker than either source. -/
theorem ch80_never_weaker (a b : Nat) : stateOrListed (some a) (some b) = some (max a b) := rfl

/-- § 3105.6: one of the two routes suffices. -/
theorem tses_routes : tsesOk true false = true ∧ tsesOk false true = true ∧ tsesOk false false = false := by
  decide

/-- Table 1103.1 is a parameter: whatever the PDF says for a group, this file
neither adds to nor subtracts from it. -/
def table1103Requires (t : Table1103_1) (g : Group) : Bool := t g

theorem table1103_is_parameter (t : Table1103_1) (g : Group) : table1103Requires t g = t g := rfl

end TxLaw.Harris.Rules.FireCode3
