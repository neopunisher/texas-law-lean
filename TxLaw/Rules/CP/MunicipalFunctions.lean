import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code § 101.0215: a city's governmental and proprietary functions

From the official text, current through 2025 (last amended 2013).

**Modelled.** The 36 listed governmental functions ((a)), the three listed
proprietary ones ((b)) and the rule between them ((c)).

**Not modelled.** Whether an activity falls within a listed head (a finding),
the general test for unlisted ones beyond its two words, and the waiver of
immunity itself (§ 101.021). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.CP.MunicipalFunctions

/-- The heads of (a). -/
inductive Listed where
  /-- (1): police and fire protection and control. -/
  | policeAndFire
  /-- (2): health and sanitation services. -/
  | healthAndSanitation
  /-- (3): street construction and design. -/
  | streetConstruction
  /-- (4): bridge construction and maintenance and street maintenance. -/
  | bridgeAndStreetMaintenance
  /-- (5): cemeteries and cemetery care. -/
  | cemeteries
  /-- (6): garbage and solid waste removal, collection, and disposal. -/
  | solidWaste
  /-- (7): establishment and maintenance of jails. -/
  | jails
  /-- (8): hospitals. -/
  | hospitals
  /-- (9): sanitary and storm sewers. -/
  | sewers
  /-- (10): airports. -/
  | airports
  /-- (11): waterworks. -/
  | waterworks
  /-- (12): repair garages. -/
  | repairGarages
  /-- (13): parks and zoos. -/
  | parksAndZoos
  /-- (14): museums. -/
  | museums
  /-- (15): libraries and library maintenance. -/
  | libraries
  /-- (16): civic, convention centers, or coliseums. -/
  | civicCenters
  /-- (17): community, neighborhood, or senior citizen centers. -/
  | communityCenters
  /-- (18): operation of emergency ambulance service. -/
  | ambulance
  /-- (19): dams and reservoirs. -/
  | damsAndReservoirs
  /-- (20): warning signals. -/
  | warningSignals
  /-- (21): regulation of traffic. -/
  | trafficRegulation
  /-- (22): transportation systems. -/
  | transportation
  /-- (23): recreational facilities. -/
  | recreation
  /-- (24): vehicle and motor driven equipment maintenance. -/
  | vehicleMaintenance
  /-- (25): parking facilities. -/
  | parking
  /-- (26): tax collection. -/
  | taxCollection
  /-- (27): firework displays. -/
  | fireworks
  /-- (28): building codes and inspection. -/
  | buildingInspection
  /-- (29): zoning, planning, and plat approval. -/
  | zoning
  /-- (30): engineering functions. -/
  | engineering
  /-- (31): maintenance of traffic signals, signs, and hazards. -/
  | trafficSignals
  /-- (32): water and sewer service. -/
  | waterAndSewer
  /-- (33): animal control. -/
  | animalControl
  /-- (34): community development or urban renewal. -/
  | communityDevelopment
  /-- (35): latchkey programs. -/
  | latchkey
  /-- (36): enforcement of land use restrictions. -/
  | landUseEnforcement
  deriving DecidableEq, Repr

def allListed : List Listed :=
  [.policeAndFire, .healthAndSanitation, .streetConstruction, .bridgeAndStreetMaintenance,
   .cemeteries, .solidWaste, .jails, .hospitals, .sewers, .airports, .waterworks,
   .repairGarages, .parksAndZoos, .museums, .libraries, .civicCenters, .communityCenters,
   .ambulance, .damsAndReservoirs, .warningSignals, .trafficRegulation, .transportation,
   .recreation, .vehicleMaintenance, .parking, .taxCollection, .fireworks, .buildingInspection,
   .zoning, .engineering, .trafficSignals, .waterAndSewer, .animalControl,
   .communityDevelopment, .latchkey, .landUseEnforcement]

example : allListed.length = 36 := by decide

theorem listed_complete (x : Listed) : x ∈ allListed := by cases x <;> decide

structure Activity where
  /-- The heads of (a) the activity falls within. -/
  listed : List Listed := []
  /-- (b)(1)–(3). -/
  publicUtility : Bool := false
  ownedAmusement : Bool := false
  abnormallyDangerous : Bool := false
  /-- The general words of (a): enjoined by law and given by the state as part of
  its sovereignty, in the interest of the general public. -/
  enjoinedSovereign : Bool := false
  deriving Repr

inductive Function where
  | governmental | proprietary
  /-- Neither list nor the general words decide it. -/
  | undetermined
  deriving DecidableEq, Repr

/-- (c) first: a listed activity is never proprietary. -/
def classify (a : Activity) : Function :=
  if !a.listed.isEmpty then .governmental
  else if a.publicUtility || a.ownedAmusement || a.abnormallyDangerous then .proprietary
  else if a.enjoinedSovereign then .governmental
  else .undetermined

/-- (a) and (b): does chapter 101 govern the city's liability? -/
def chapterApplies (a : Activity) : Bool := classify a == .governmental

def cites : List (Code × String) := [(.CP, "101.0215"), (.CP, "101.021")]

#guard citesExist cites

/-- **A listed function stays governmental** however dangerous, and even if it
is also a public utility or an amusement. -/
theorem listed_governs (a : Activity) (h : a.listed ≠ []) : classify a = .governmental := by
  cases hl : a.listed with
  | nil => exact absurd hl h
  | cons x xs => simp [classify, hl]

/-- A city waterworks is a public utility in ordinary speech, and (a)(11) wins. -/
def cityWaterworks : Activity := { listed := [.waterworks], publicUtility := true }
example : classify cityWaterworks = .governmental := by decide

def cityElectric : Activity := { publicUtility := true }
/-- A city's electric utility is not listed. -/
example : classify cityElectric = .proprietary := by decide
example : classify {} = .undetermined := by decide

namespace CaseLaw

/-- `classify` on an activity that is both. -/
def mixedActivity : OpenQuestion where
  sections := [(.CP, "101.0215")]
  question := "§ 101.0215(c) keeps listed activities out of the proprietary functions. How is a \
    city's act classified when part of the activity is listed and part is not?"
  assumed := "Falling within any listed head makes it governmental."

theorem mixedActivity_settled : Settled mixedActivity := sorry

end CaseLaw

end TxLaw.Rules.CP.MunicipalFunctions
