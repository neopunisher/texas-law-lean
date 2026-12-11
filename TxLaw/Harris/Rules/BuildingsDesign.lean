import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40: General Building Design Requirements and space allocation

The FPM *General Building Design Requirements* (Order of 2016, printed under
§ 17903 pt. 6): contract custodial spaces, the basement loading dock, public
spaces, the building exterior and interior, and the *Harris County Space
Management Allocation* table (offices, workstations, conference rooms, break
rooms, with law-enforcement rank equivalents).

Written from `data/derived/harris/text.jsonl` in the three passes of
`TxLaw.Rules.Theft`. "Should" and "preferred" items are kept apart from the
"must"/"required"/"will not be permitted" items: `Design.mandatory` is what the
text requires, `Design.recommended` what it prefers. Areas are in square feet,
lengths in feet or eighths of an inch.

Findings stated as theorems rather than settled silently:
* The history note places these requirements in "§ 17903(pt. 6)", the
  building automation system's sequences of operation (comment only).
* "All wall surfaces must be a durable hard surface" in public spaces, but
  painted sheet rock is "open to discussion": the mandatory rule has an
  undefined exception (`sheetrock_exception_open`).
* The table pairs ranks with office classes: a Captain (OF6, 150 sq ft) gets
  more than a Lieutenant (OF7, 120) but the Sergeant row is the *shared*
  technical support room (OF9, 120 for two people), i.e. 60 per person, half
  of a Lieutenant (`sergeant_half_of_lieutenant`).
* Two people sharing an OF8 professionals office get 75 sq ft each, less than
  a WS2 technical workstation (80) (`shared_office_smaller_than_workstation`).
* WS2 and WS3 are both "Workstation – Technical" with different areas (80 and
  64) and nothing says which applies (`two_technical_workstations`).
* Conference and break rooms "will be determined by FPM during the design
  phase": the table's figures for them are defaults, so they are a parameter
  (`fpm_rooms_parameter`).

Not modelled: "Consider use of low height cubicles" (a consideration, no
test). This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsDesign

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The space classes of the allocation table. -/
inductive SpaceClass where
  | OF1 | OF2 | OF3 | OF4 | OF5 | OF6 | OF7 | OF8 | OF9
  | WS1 | WS2 | WS3 | WS4 | WS5 | WS6
  | CF1 | CF2 | CF3 | CF4
  | BR1 | BR2 | BR3
  deriving DecidableEq, Repr

/-- Positions of the table (civil column). -/
inductive Position where
  | commissionerOrCountyJudge | judge | otherElected | execDirectorOMSorPID
  | departmentDirector | deputyDirector | assistantDirector | divisionManager | manager
  | sectionManager | professional | sharedProfessionals | sharedTechSupport
  | seniorTechnical | technical | clerical | intern | fieldOrShift
  deriving DecidableEq, Repr

/-- Law enforcement ranks of the table's second column. -/
inductive Rank where
  | sheriffOrConstable | chiefDeputy | majorOrAsstChief | captain | lieutenant | sergeant
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- The allocation table: square feet per class. Conference (CF) and break
rooms (BR) are "determined by FPM during the design phase"; their figures are
the table's and are replaced by `fpmSize` in `allocation`. -/
def tableSqFt : SpaceClass → Nat
  | .OF1 => 350 | .OF2 => 300 | .OF3 => 250 | .OF4 => 200 | .OF5 => 175 | .OF6 => 150
  | .OF7 => 120 | .OF8 => 150 | .OF9 => 120
  | .WS1 => 100 | .WS2 => 80 | .WS3 => 64 | .WS4 => 50 | .WS5 => 36 | .WS6 => 18
  | .CF1 => 600 | .CF2 => 400 | .CF3 => 250 | .CF4 => 150
  | .BR1 => 250 | .BR2 => 150 | .BR3 => 100

/-- Occupants of a class (OF8 and OF9 are "(2 People)"). -/
def occupants : SpaceClass → Nat
  | .OF8 | .OF9 => 2
  | _ => 1

/-- Whether FPM sets the size in design (the `*` and `**` notes). -/
def fpmDetermined : SpaceClass → Bool
  | .CF1 | .CF2 | .CF3 | .CF4 | .BR1 | .BR2 | .BR3 => true
  | _ => false

/-- The allocation used: the table, except for FPM-determined rooms, whose
size is the parameter `fpmSize` (set by FPM in design). -/
def allocation (fpmSize : SpaceClass → Nat) (c : SpaceClass) : Nat :=
  if fpmDetermined c then fpmSize c else tableSqFt c

/-- Conference seat ranges (seats low, high). -/
def seats : SpaceClass → Option (Nat × Nat)
  | .CF1 => some (20, 25) | .CF2 => some (12, 14) | .CF3 => some (8, 10) | .CF4 => some (4, 6)
  | _ => none

/-- Civil positions to classes. WS2/WS3 are both "Technical"; the class is
a choice the text leaves open, given here by `techClass`. -/
def positionClass (techClass : SpaceClass) : Position → SpaceClass
  | .commissionerOrCountyJudge | .judge => .OF1
  | .otherElected | .execDirectorOMSorPID => .OF2
  | .departmentDirector => .OF3
  | .deputyDirector => .OF4
  | .assistantDirector | .divisionManager | .manager => .OF5
  | .sectionManager => .OF6
  | .professional => .OF7
  | .sharedProfessionals => .OF8
  | .sharedTechSupport => .OF9
  | .seniorTechnical => .WS1
  | .technical => techClass
  | .clerical => .WS4
  | .intern => .WS5
  | .fieldOrShift => .WS6

/-- Law enforcement ranks to classes, by the row each is printed on. -/
def rankClass : Rank → SpaceClass
  | .sheriffOrConstable => .OF2
  | .chiefDeputy => .OF3
  | .majorOrAsstChief => .OF4
  | .captain => .OF6
  | .lieutenant => .OF7
  | .sergeant => .OF9

/-- Square feet per person. -/
def perPerson (c : SpaceClass) : Nat := tableSqFt c / occupants c

/-- "Coffee bars will be the standard for departments that are 5,000 S.F. or
less": does a department of this area get a coffee bar rather than a break
room? -/
def coffeeBarStandard (deptSqFt : Nat) : Bool := deptSqFt ≤ 5000

/-- A building design for the general requirements. -/
structure Design where
  /-- FPM custodial supply storage on every occupied floor ("required on all floors"). -/
  custodialStorageEveryFloor : Bool
  /-- Separate from but adjacent to the mop sink areas ("should"). -/
  storageAdjacentSeparate : Bool
  shelvingAndMopHolders : Bool
  /-- Shelving holds at least a one-day supply for the floor ("should"). -/
  oneDaySupplyShelving : Bool
  cartSpace : Bool
  hasBasementDock : Bool
  /-- Secure storage at or easily accessible from the dock ("needs to be provided"). -/
  secureDockStorage : Bool
  /-- Space for at least one week of products and VCT equipment ("should"). -/
  oneWeekDockStorage : Bool
  /-- Public space walls durable hard surface ("must"); painted sheet rock
  only by agreement. -/
  publicWallsHard : Bool
  sheetrockAgreed : Bool
  /-- Outlets so that 20-foot cords reach all corridor and meeting areas ("should"). -/
  outletsFor20ftCords : Bool
  /-- Entrance protection: vestibule, or overhang depth in feet ("preferred", at least 6'). -/
  vestibule : Bool
  overhangFt : Nat
  trenchDrains : Bool
  largeHighTraffic : Bool
  /-- Recessed mat well depth in eighths of an inch (3/8" = 3), framed. -/
  matWellEighths : Nat
  /-- EFIS exterior cladding ("No EFIS ... will be permitted"). -/
  efisCladding : Bool
  deriving Repr

/-- The mandatory items: custodial storage on every floor, secure dock storage
when there is a basement dock, hard public walls (or agreed sheet rock), no
EFIS. -/
def Design.mandatory (d : Design) : Bool :=
  d.custodialStorageEveryFloor && (!d.hasBasementDock || d.secureDockStorage)
    && (d.publicWallsHard || d.sheetrockAgreed) && !d.efisCladding

/-- The recommended and preferred items. -/
def Design.recommended (d : Design) : Bool :=
  d.storageAdjacentSeparate && d.shelvingAndMopHolders && d.oneDaySupplyShelving && d.cartSpace
    && (!d.hasBasementDock || d.oneWeekDockStorage) && d.outletsFor20ftCords
    && (d.vestibule || d.overhangFt ≥ 6) && d.trenchDrains
    && (!d.largeHighTraffic || d.matWellEighths == 3)

/-! ## 3. Statements and proofs -/

/-- EFIS cladding fails whatever else. -/
theorem no_efis (d : Design) (h : d.efisCladding = true) : d.mandatory = false := by
  simp [Design.mandatory, h]

/-- A basement dock without secure storage fails. -/
theorem dock_needs_storage (d : Design) (hb : d.hasBasementDock = true)
    (hs : d.secureDockStorage = false) : d.mandatory = false := by
  simp [Design.mandatory, hb, hs]

/-- Finding: painted sheet rock passes only through the undefined agreement. -/
theorem sheetrock_exception_open (d : Design) (hw : d.publicWallsHard = false)
    (hc : d.custodialStorageEveryFloor = true) (he : d.efisCladding = false)
    (hb : d.hasBasementDock = false) : d.mandatory = d.sheetrockAgreed := by
  simp [Design.mandatory, hw, hc, he, hb]

/-- A 4-foot overhang without a vestibule misses the preference. -/
theorem short_overhang (d : Design) (hv : d.vestibule = false) (ho : d.overhangFt = 4) :
    d.recommended = false := by
  simp [Design.recommended, hv, ho]

/-- Offices shrink down the OF ladder from OF1 to OF7. -/
theorem office_ladder :
    [SpaceClass.OF1, .OF2, .OF3, .OF4, .OF5, .OF6, .OF7].map tableSqFt = [350, 300, 250, 200, 175, 150, 120] :=
  rfl

/-- Workstations shrink from WS1 to WS6. -/
theorem workstation_ladder :
    [SpaceClass.WS1, .WS2, .WS3, .WS4, .WS5, .WS6].map tableSqFt = [100, 80, 64, 50, 36, 18] := rfl

/-- Finding: a Sergeant's space per person is half a Lieutenant's. -/
theorem sergeant_half_of_lieutenant :
    perPerson (rankClass .sergeant) * 2 = perPerson (rankClass .lieutenant) := by decide

/-- Rank order is respected otherwise. -/
theorem rank_order :
    perPerson (rankClass .captain) > perPerson (rankClass .lieutenant)
      ∧ perPerson (rankClass .majorOrAsstChief) > perPerson (rankClass .captain) := by decide

/-- Finding: a shared professional office gives each person less than a WS2
technical workstation. -/
theorem shared_office_smaller_than_workstation : perPerson .OF8 < tableSqFt .WS2 := by decide

/-- Finding: "Workstation – Technical" has two sizes. -/
theorem two_technical_workstations (f : SpaceClass → Nat) :
    allocation f (positionClass .WS2 .technical) ≠ allocation f (positionClass .WS3 .technical) := by
  simp [allocation, positionClass, fpmDetermined, tableSqFt]

/-- Finding: FPM-determined rooms take FPM's size whatever the table says;
offices and workstations always take the table. -/
theorem fpm_rooms_parameter (f : SpaceClass → Nat) :
    allocation f .CF1 = f .CF1 ∧ allocation f .OF1 = 350 := by
  simp [allocation, fpmDetermined, tableSqFt]

/-- Coffee bars at 5,000 sq ft, not at 5,001. -/
example : coffeeBarStandard 5000 = true ∧ coffeeBarStandard 5001 = false := by decide

/-- Larger conference rooms seat more. -/
example : seats .CF1 = some (20, 25) ∧ seats .CF4 = some (4, 6) := ⟨rfl, rfl⟩

/-! ## Citations -/

def countyCites : List (Nat × String) :=
  [(40, "General_Building_Design_Requirements")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsDesign
