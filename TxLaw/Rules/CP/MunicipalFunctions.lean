import TxLaw.Rules.Core

/-!
# Civil Practice and Remedies Code § 101.0215: a city's governmental and proprietary functions

From the official text, current through 2025 (last amended 2013).

**Modelled.** The 36 listed governmental functions ((a)), the three listed
proprietary ones ((b)) and the rule between them ((c)).

**Case law.** *Wasson Interests, Ltd. v. City of Jacksonville*, 559 S.W.3d 142
(Tex. 2018): an act is not governmental just because another part of the wider
activity is, or because it is associated with or touches upon a governmental
function. This limits what goes in `Activity.listed`. It was decided on a
contract claim, using (a)–(c) as guides.

**Not modelled.** Whether an activity falls within a listed head (a finding,
including how close its tie to the head is), the general test for unlisted ones
beyond its two words, and the waiver of immunity itself (§ 101.021). A reading
aid, not legal advice.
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
  /-- The heads of (a) that the city's relevant act itself falls within. This
  includes an act closely related to or necessary for a listed function, but a
  proprietary action is treated as governmental only if it is essential to the
  city's governmental actions (*Wasson*). Leave out a head that the act is only
  associated with or touches upon, or that only another part of the wider
  activity falls within. -/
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

/-- *Wasson*: the city's lease of lots around its water-supply lake was tied to
the heads in (a)(11), (19) and (32) but was not essential to the city's operation
or maintenance of the lake, so no head is listed. The Court held the lease
proprietary on the general definitions, which this file does not apply: here the
result is only that it is not governmental. -/
def lakefrontLease : Activity := { listed := [] }
example : classify lakefrontLease ≠ .governmental := by decide
example : chapterApplies lakefrontLease = false := by decide

namespace CaseLaw

/-- `classify` on an activity that is both. -/
def mixedActivity : OpenQuestion where
  sections := [(.CP, "101.0215")]
  question := "§ 101.0215(c) keeps listed activities out of the proprietary functions. How is a \
    city's act classified when part of the activity is listed and part is not?"
  assumed := "A listed head counts only where the act itself falls within it, and touching a \
    governmental function is not enough (`Activity.listed`); first written as any listed head \
    making it governmental."

def mixedActivity_ruling : Ruling mixedActivity where
  citation := "Wasson Interests, Ltd. v. City of Jacksonville, 559 S.W.3d 142 (Tex. 2018)"
  opinion := 4318917
  court := .highest
  words := "if any one component of a function is governmental, the entire function will be \
    considered governmental ... We disagree. We have long held that not all activities \
    “associated” with a governmental function are “governmental.” ... governmental functions \
    encompass activities that are closely related to or necessary for performance of the \
    governmental activities designated by statute ... We agree this statement more closely \
    depicts the proper rule. The fact that a city’s ... proprietary action “touches upon” a \
    governmental function is insufficient to render the proprietary action governmental. ... \
    Instead, a city’s proprietary action may be treated as governmental only if it is essential \
    to the city’s governmental actions"
  holding := "A city's act is not governmental merely because one component of the activity is, or \
    because it is associated with or touches upon a governmental function. Governmental \
    functions encompass activities closely related to or necessary for a listed one, and a \
    proprietary action may be treated as governmental only if essential to the city's \
    governmental actions. Decided on a contract claim, using the Tort Claims Act's list and \
    definitions as guides."
  changed := true
  currency := "Sec. 101.0215 was last amended in 2013, before this opinion. The case is a contract claim \
    that applies the Tort Claims Act's list and definitions."

end CaseLaw

end TxLaw.Rules.CP.MunicipalFunctions
