import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40: interior finishes and janitorial spaces

The Facilities & Property Management (FPM) finish standards of chapter 40
(County Buildings and Improvements, Order of 2016):

* **Section 09400** – in-wall blocking, drywall, tape and float levels,
  restroom/kitchen board, optional insulation.
* **Section 09500** – ceiling tile and grid, rated and non-rated.
* **Floor Finishes Policy** – where carpet, LVT or tile, vinyl sheet, carpet
  squares, ceramic tile and sealed concrete go; facility schedules; custodial
  instruction; regulatory and industry standards.
* **Section 09600** and its second version ***Section 09600** – carpet, LVT,
  VCT, cove base.
* **Carpet Specs** – the Shaw Peto II carpet tile.
* **Section 09900** – the county standard Coronado paints.
* **Janitorial Construction Specifications for New and Renovated Space** –
  mop sink closet and storage closets, recycling storage, lobby and corridors,
  general areas, restrooms and break rooms.

Written from the text in `data/derived/harris/text.jsonl`, in three passes as in
`TxLaw.Rules.Theft`. Units: inches, feet or square feet as each clause states
them, hours for fire ratings; carpet figures scaled to whole numbers (tenths,
hundredths or thousandths as noted). The janitorial clauses mostly say "should";
they are encoded as the standard a space meets, and "preferred" items are not
required.

Findings stated as theorems rather than settled silently:
* Floor policy: "LVT or Tile shall be installed in ... Labs" while DNA,
  toxicology, forensics and other science labs "all must use a (vinyl sheet
  flooring) Medintech flooring with welded seams": no floor meets both for a
  science lab (`science_lab_unsatisfiable`). "Public Corridors" take LVT or tile
  while "any other heavy traffic area" takes carpet squares: a heavy-traffic
  public corridor can meet neither (`busy_public_corridor_unsatisfiable`).
* The policy calls the FPM standards "the minimum acceptable" yet lets a
  facility's own schedule of special finishes "take precedent over the FPM
  standards" (`facility_schedule_overrides`).
* The two printings of Section 09600 differ: the first lists two carpet colors
  (Moonstruck 71505, Slate 71525) and Mannington Spacia 18"×18" LVT in three
  named colors with no "or equal"; the second lists Moonstruck only, the
  "assurance" LVT "or equal", VCT, and a library sub board
  (`two_09600_differ`).
* Carpet Specs give "Average density – 8.211 oz/yd(3)"; the usual formula
  (36 × tufted weight ÷ pile thickness) on the same sheet's 26.00 oz and
  0.114 in gives about 8,211, so the figure reads as thousands
  (`density_figure_in_thousands`). The two carpet entries differ only in color
  name and number (`carpet_entries_differ_only_in_color`).
* General Areas: "Latex semi-gloss paints shall be used"; the Section 09900
  table puts alkyd semi-gloss on interior wood and a satin finish on interior
  walls (`latex_rule_vs_paint_table`). Three paint rows have no color
  (`rows_without_color`).
* Section 09500's #895 2×4 rated tile is "for repairs only", so a new rated
  ceiling uses 2×2 tile (`new_rated_ceiling_is_2x2`).
* The Floor Finishes Policy's history note cites "§ 09500" (the ceiling
  section).

Not modelled: "FPM reserves the right to make changes to any of these standards
at any time" (09400) is kept as a note; "consideration shall be given to health
concerns; maintenance; and Facility type" is a duty to consider, a Bool.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsSpecsFinishes

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- A drywall partition (Section 09400). -/
structure Wall where
  /-- In public view (Level 4) or in a closet or unseen area (Level 3). -/
  publicView : Bool
  /-- In a restroom or kitchen. -/
  restroomOrKitchen : Bool
  /-- Sheetrock fire rating, hours. -/
  fireRatingHours : Nat
  /-- Tape and float finish level. -/
  finishLevel : Nat
  /-- Moisture and mildew resistant board. -/
  moistureResistant : Bool
  /-- In-wall blocking plywood fire rating, hours (`none` when there is no blocking). -/
  blockingRatingHours : Option Nat
  /-- Insulation was requested. -/
  insulationRequested : Bool
  /-- Insulation R-value installed (0 for none). -/
  insulationR : Nat
  /-- Unfaced batt. -/
  unfacedBatt : Bool
  /-- Studs are 3-5/8". -/
  studs3_58 : Bool
  deriving DecidableEq, Repr

/-- Ceiling tiles and grid parts named in Section 09500. -/
inductive CeilingPart where
  | armstrong895_2x4
  | armstrong896_2x2
  | donnFR2CrossT
  | donnFR4CrossT
  | donnFR12MainT
  | donnWallAngle
  | armstrong756_2x2
  | donnOrArmstrongGrid
  | other
  deriving DecidableEq, Repr

/-- Floor finishes. -/
inductive Floor where
  | carpetSquares
  | broadloom
  | lvt
  | tile
  | ceramicTile
  | vinylSheetWelded
  | sealedConcrete
  | vct
  deriving DecidableEq, Repr

/-- The facts about a space that the floor policy asks. -/
structure Space where
  basement : Bool := false
  coffeeBarKitchenOrBreak : Bool := false
  lab : Bool := false
  /-- DNA, toxicology, forensics or other science lab, or a medical clinic. -/
  scienceLabOrClinic : Bool := false
  multipurposeConference : Bool := false
  publicCorridor : Bool := false
  nonPublicCorridor : Bool := false
  heavyTraffic : Bool := false
  library : Bool := false
  courtroom : Bool := false
  openOffice : Bool := false
  restroom : Bool := false
  detentionHoldingOrWarehouse : Bool := false
  deriving DecidableEq, Repr

/-- A paint location in the Section 09900 table. -/
inductive PaintLoc where
  | interiorWalls
  | interiorWood
  | metalPrimer
  | metalDoorsFrames
  | intExtMetal
  | exteriorWalls
  | exteriorPrimer
  | exteriorStains
  | newMasonry
  | maintenanceEnamel
  | clearSealers
  | highHeatMetal
  | safetyFloors
  | parkingLot
  deriving DecidableEq, Repr

/-- Binder named in the product description. -/
inductive Binder where
  | acrylic
  | alkyd
  | unstated
  deriving DecidableEq, Repr

/-- Sheen named in the product description. -/
inductive Sheen where
  | semiGloss
  | satin
  | highGloss
  | unstated
  deriving DecidableEq, Repr

/-- A row of the Section 09900 table. -/
structure PaintRow where
  loc : PaintLoc
  topCoat : Bool
  product : String
  binder : Binder
  sheen : Sheen
  color : Option String
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Section 09400 -/

/-- Section 09400: blocking plywood 1 hr; sheetrock 1 hr; Level 4 in public view,
Level 3 elsewhere (read as minimums); restrooms and kitchens moisture and
mildew resistant; insulation "Only if requested": unfaced batt, R-11 on 3-5/8"
studs. -/
def wallOk (w : Wall) : Bool :=
  (match w.blockingRatingHours with | none => true | some h => 1 ≤ h) &&
  1 ≤ w.fireRatingHours &&
  (if w.publicView then 4 ≤ w.finishLevel else 3 ≤ w.finishLevel) &&
  (!w.restroomOrKitchen || w.moistureResistant) &&
  (!w.insulationRequested || (w.unfacedBatt && (!w.studs3_58 || w.insulationR == 11)))

/-! ### Section 09500 -/

/-- Section 09500: parts for a one-hour rated ceiling; the 2×4 tile only for repairs. -/
def ratedCeilingPartOk (repair : Bool) : CeilingPart → Bool
  | .armstrong895_2x4 => repair
  | .armstrong896_2x2 | .donnFR2CrossT | .donnFR4CrossT | .donnFR12MainT | .donnWallAngle => true
  | _ => false

/-- Section 09500: parts for a non-rated ceiling. -/
def nonRatedCeilingPartOk : CeilingPart → Bool
  | .armstrong756_2x2 | .donnOrArmstrongGrid => true
  | _ => false

/-! ### Floor Finishes Policy -/

/-- "Carpet shall not be installed in: Basements, Coffee bars, Kitchens, Lab areas". -/
def noCarpetRule (s : Space) (f : Floor) : Bool :=
  !(s.basement || s.coffeeBarKitchenOrBreak || s.lab || s.scienceLabOrClinic) ||
  (f != .carpetSquares && f != .broadloom)

/-- "LVT or Tile shall be installed in: Conference rooms doubling as multipurpose
rooms, Public Corridors, Basements, Coffee Bars/Kitchens/Break Areas, Labs". -/
def lvtOrTileRule (s : Space) (f : Floor) : Bool :=
  !(s.multipurposeConference || s.publicCorridor || s.basement || s.coffeeBarKitchenOrBreak ||
    s.lab) || (f == .lvt || f == .tile)

/-- "DNA, Toxicology, Forensics, other types of science labs, and medical clinics
all must use a (vinyl sheet flooring) Medintech flooring with welded seams". -/
def vinylSheetRule (s : Space) (f : Floor) : Bool := !s.scienceLabOrClinic || f == .vinylSheetWelded

/-- "Carpet Squares shall be installed in: Non-public corridors, and/or any other
heavy traffic area, Libraries, Courtrooms, Open Office Areas". -/
def carpetSquaresRule (s : Space) (f : Floor) : Bool :=
  !(s.nonPublicCorridor || s.heavyTraffic || s.library || s.courtroom || s.openOffice) ||
  f == .carpetSquares

/-- "Ceramic Tile shall be installed in: Restrooms". -/
def ceramicRule (s : Space) (f : Floor) : Bool := !s.restroom || f == .ceramicTile

/-- "Concrete-sealed: Detention, Holding cells, Warehouse areas". -/
def concreteRule (s : Space) (f : Floor) : Bool :=
  !s.detentionHoldingOrWarehouse || f == .sealedConcrete

/-- Section 09600: "Carpet is to be tile style only." -/
def carpetTileOnly (f : Floor) : Bool := f != .broadloom

/-- The FPM standard for a space: every rule that reaches it. -/
def fpmFloorOk (s : Space) (f : Floor) : Bool :=
  noCarpetRule s f && lvtOrTileRule s f && vinylSheetRule s f && carpetSquaresRule s f &&
  ceramicRule s f && concreteRule s f && carpetTileOnly f

/-- "new/renovated Facilities may establish a schedule of 'finishes' unique to
that Facility. These special finishes will take precedent over the FPM
standards": the facility's schedule (a parameter; `none` where it has none). -/
def floorOk (facilitySchedule : Space → Option Floor) (s : Space) (f : Floor) : Bool :=
  match facilitySchedule s with
  | some g => f == g
  | none => fpmFloorOk s f

/-- The installation duties of the policy. -/
structure FloorInstall where
  /-- Health, maintenance and facility type considered in selection. -/
  considered : Bool
  /-- Custodial staff instructed per the manufacturer's/industry methods and frequency. -/
  custodialInstructed : Bool
  /-- Meets regulatory requirements for public buildings and industry standards
  (off-gas/VOC, microbial growth, recycled content). -/
  meetsStandards : Bool
  /-- A variegated pattern selected (09600, LVT and VCT). -/
  variegated : Bool
  deriving DecidableEq, Repr

/-- The duties together. -/
def installOk (i : FloorInstall) : Bool :=
  i.considered && i.custodialInstructed && i.meetsStandards && i.variegated

/-! ### Section 09600 (two printings) -/

/-- What each printing of Section 09600 names. -/
structure Printing09600 where
  carpetColors : List Nat
  lvtOrEqual : Bool
  lvtColors : List String
  vctListed : Bool
  librarySubBoard : Bool
  deriving DecidableEq, Repr

/-- `Section_09600`. -/
def first09600 : Printing09600 :=
  { carpetColors := [71505, 71525], lvtOrEqual := false,
    lvtColors := ["SS5S6133", "SS5S2602", "SS5S3601"], vctListed := false,
    librarySubBoard := false }

/-- `*Section_09600`. -/
def second09600 : Printing09600 :=
  { carpetColors := [71505], lvtOrEqual := true, lvtColors := [], vctListed := true,
    librarySubBoard := true }

/-- Cove base products (both printings). -/
inductive CoveBase where
  | burkeMercerTP523Brown
  | burkeMercerTP701Black
  | roppe100Black
  | roppe193BlackBrown
  deriving DecidableEq, Repr

/-- Roll length each cove base must come in, feet: Burke Mercer 100', Roppe 120'. -/
def CoveBase.rollFeet : CoveBase → Nat
  | .burkeMercerTP523Brown | .burkeMercerTP701Black => 100
  | .roppe100Black | .roppe193BlackBrown => 120

/-- A cove base installation: product and roll length; in renovated areas it
must match the existing base. -/
def coveBaseOk (c : CoveBase) (rollFeet : Nat) (renovated matchesExisting : Bool) : Bool :=
  rollFeet == c.rollFeet && (!renovated || matchesExisting)

/-- Libraries "are to receive a sound absorbing sub board" (Cushion-worx,
polyethylene foam underlayment, 3 mm) – second printing and Carpet Specs. -/
def librarySubBoardOk (library : Bool) (subBoardMm : Nat) : Bool := !library || 3 ≤ subBoardMm

/-! ### Carpet Specs -/

/-- The carpet tile of Carpet Specs; figures scaled to whole numbers. -/
structure Carpet where
  styleNumber : Nat
  colorName : String
  colorNumber : Nat
  textureLoop : Bool
  /-- Gauge, as the denominator of 1/n inch. -/
  gaugeDenom : Nat
  /-- Stitches per inch, tenths. -/
  stitches10 : Nat
  /-- Tufted weight, hundredths of oz/yd². -/
  weight100 : Nat
  /-- Finished pile thickness, thousandths of an inch. -/
  pile1000 : Nat
  /-- Average density as printed, thousandths ("8.211" ↦ 8211). -/
  density1000 : Nat
  solutionDyedPct : Nat
  ecoworxBacking : Bool
  radiantPanelClass : Nat
  /-- NBS smoke (ASTM E 662). -/
  nbsSmoke : Nat
  /-- Electrostatic propensity, tenths of a kV. -/
  static10 : Nat
  lifetimeWarranty : Bool
  deriving DecidableEq, Repr

/-- The Moonstruck entry. -/
def moonstruck : Carpet :=
  { styleNumber := 59371, colorName := "Moonstruck", colorNumber := 71505, textureLoop := true,
    gaugeDenom := 10, stitches10 := 110, weight100 := 2600, pile1000 := 114, density1000 := 8211,
    solutionDyedPct := 100, ecoworxBacking := true, radiantPanelClass := 1, nbsSmoke := 449,
    static10 := 34, lifetimeWarranty := true }

/-- The Slate entry. -/
def slate : Carpet := { moonstruck with colorName := "Slate", colorNumber := 71525 }

/-- Carpet Specs as requirements on a supplied carpet: Peto II 59371 in one of
the two colors, the construction figures, class I radiant panel, NBS smoke less
than 450, static less than 3.5 kV, lifetime commercial limited warranty. -/
def carpetOk (c : Carpet) : Bool :=
  c.styleNumber == 59371 && (c.colorNumber == 71505 || c.colorNumber == 71525) && c.textureLoop &&
  c.gaugeDenom == 10 && c.stitches10 == 110 && c.weight100 == 2600 && c.pile1000 == 114 &&
  c.solutionDyedPct == 100 && c.ecoworxBacking && c.radiantPanelClass == 1 && c.nbsSmoke < 450 &&
  c.static10 < 35 && c.lifetimeWarranty

/-! ### Section 09900 paint -/

/-- "All paint related material shall be manufactured by Coronado." -/
def paintMakerOk (maker : String) : Bool := maker == "Coronado"

/-- The Section 09900 table as printed (36 rows). -/
def paintTable : List PaintRow :=
  [⟨.interiorWalls, true, "32-Line Super Kote 5000 Acrylic Semi-Gloss", .acrylic, .semiGloss, some "OW1 Gray"⟩,
   ⟨.interiorWalls, true, "32-Line Super Kote 5000 Acrylic Semi-Gloss", .acrylic, .semiGloss, some "OW2 Light Gray"⟩,
   ⟨.interiorWalls, true, "32-Line (2-6-1) Super Kote 5000 Acrylic Semi-Gloss", .acrylic, .semiGloss, some "OW31 White Pearl"⟩,
   ⟨.interiorWalls, true, "32-Line (1-8-1) Super Kote 5000 Acrylic Semi-Gloss", .acrylic, .semiGloss, some "OW32 Antique White"⟩,
   ⟨.interiorWalls, false, "116-11 Grip & Seal Stain Killer", .unstated, .unstated, some "White"⟩,
   ⟨.interiorWalls, true, "26-1 Gold Line", .unstated, .unstated, some "White"⟩,
   ⟨.interiorWalls, true, "34-32 Tough Walls Satin Finish", .unstated, .satin, some "Antique White"⟩,
   ⟨.interiorWood, true, "27-Line Super Kote 5000 Alkyd Semi-Gloss", .alkyd, .semiGloss, some "OW1 Gray"⟩,
   ⟨.interiorWood, true, "27-Line Super Kote 5000 Alkyd Semi-Gloss", .alkyd, .semiGloss, some "OW2 Light Gray"⟩,
   ⟨.interiorWood, true, "27-Line Super Kote 5000 Alkyd Semi-Gloss", .alkyd, .semiGloss, some "OW31 White Pearl"⟩,
   ⟨.interiorWood, true, "27-Line Super Kote 5000 Alkyd Semi-Gloss", .alkyd, .semiGloss, some "OW32 Antique White"⟩,
   ⟨.interiorWood, false, "37-11 Super Kote 5000 Alkyd Primer Under coater", .alkyd, .unstated, some "White"⟩,
   ⟨.metalPrimer, false, "820-211 Universal Primer", .unstated, .unstated, some "Gray"⟩,
   ⟨.metalPrimer, false, "V133-70 Shop Kote Primer", .unstated, .unstated, some "Gray"⟩,
   ⟨.metalDoorsFrames, true, "1231-424 Duro-donic Bronze Semi-Gloss", .unstated, .semiGloss, some "Bronze"⟩,
   ⟨.intExtMetal, false, "35-147 Rust Scat Alkyd Metal Primer", .alkyd, .unstated, some "Red"⟩,
   ⟨.intExtMetal, false, "35-111 Rust Scat Alkyd Metal Primer", .alkyd, .unstated, some "White"⟩,
   ⟨.intExtMetal, true, "13-Line Rustscat Semi-Gloss", .unstated, .semiGloss, none⟩,
   ⟨.intExtMetal, true, "31-Line Rustscat High Gloss", .unstated, .highGloss, none⟩,
   ⟨.exteriorWalls, true, "410-Line Acrylic House Paint", .acrylic, .unstated, none⟩,
   ⟨.exteriorWalls, false, "410-Line Acrylic House Primer", .acrylic, .unstated, some "White"⟩,
   ⟨.exteriorPrimer, false, "8-11 Super Kote", .unstated, .unstated, some "White"⟩,
   ⟨.exteriorStains, true, "M7501-27 Maxum", .unstated, .unstated, some "Exterior Stain Colors"⟩,
   ⟨.exteriorStains, true, "M2000-014 Maxum (Semi-Trans. Stain)", .unstated, .unstated, some "Navajo Red"⟩,
   ⟨.newMasonry, false, "940-11 Acrylic Masonry Conditioner", .acrylic, .unstated, some "White"⟩,
   ⟨.maintenanceEnamel, true, "80-136 Acrylic Rust Scat", .acrylic, .unstated, some "OSHA Red"⟩,
   ⟨.maintenanceEnamel, true, "80-151 Acrylic Rust Scat", .acrylic, .unstated, some "OSHA Yellow"⟩,
   ⟨.maintenanceEnamel, true, "80-138 Acrylic Rust Scat", .acrylic, .unstated, some "Mack Green"⟩,
   ⟨.clearSealers, false, "81-10 Dual Seal", .unstated, .unstated, some "Clear"⟩,
   ⟨.highHeatMetal, true, "G206-2 High Heat", .unstated, .unstated, some "Black"⟩,
   ⟨.safetyFloors, true, "50-105 Step Safer", .unstated, .unstated, some "Terrace Green"⟩,
   ⟨.parkingLot, true, "71-Line Super Kote Alkyd Traffic Paint", .alkyd, .unstated, some "Yellow"⟩,
   ⟨.parkingLot, true, "71-Line Super Kote Alkyd Traffic Paint", .alkyd, .unstated, some "White"⟩,
   ⟨.parkingLot, true, "71-Line Super Kote Alkyd Traffic Paint", .alkyd, .unstated, some "Red"⟩,
   ⟨.parkingLot, true, "71-Line Super Kote Alkyd Traffic Paint", .alkyd, .unstated, some "Blue"⟩,
   ⟨.parkingLot, true, "71-Line Super Kote Alkyd Traffic Paint", .alkyd, .unstated, some "Black"⟩]

/-- A paint is a county standard paint for a location if the table lists it there. -/
def standardPaint (loc : PaintLoc) (product : String) : Bool :=
  paintTable.any fun r => r.loc == loc && r.product == product

/-- General Areas: "Latex semi-gloss paints shall be used for easy cleaning
purposes." Acrylic is read as latex (a choice); alkyd is not. -/
def generalAreasPaintOk (r : PaintRow) : Bool := r.binder == .acrylic && r.sheen == .semiGloss

/-! ### Janitorial: mop sink closet and storage closets -/

/-- A janitorial closet. -/
structure JanitorCloset where
  /-- Floor space allows the mop sink, double mop bucket, floor buffer, vacuum,
  cleaning cart, and clear space to restock and service buckets without moving
  equipment into public areas. -/
  roomForEquipment : Bool
  /-- Sanitary mop holders, handle up. -/
  sanitaryMopHolders : Bool
  /-- How far the holders extend from the wall, inches. -/
  holderExtensionIn : Nat
  /-- Mounted above the floor-mounted mop sink. -/
  holderAboveSink : Bool
  /-- Stainless steel wall hooks or pegs, each for 100' of 16 gauge/3 wire cord. -/
  stainlessHooks : Nat
  /-- Mop sink: floor mounted, seamless deep-drawn bowl. -/
  floorMountedSeamlessSink : Bool
  /-- Bowl radii, inches. -/
  bowlRadiusIn : Nat
  /-- Cast brass drain with 2" IPS male threads. -/
  brassDrain2In : Bool
  /-- Heavy gauge type 304 stainless steel. -/
  stainless304 : Bool
  /-- Sink material is porcelain ("not recommended"). -/
  porcelain : Bool
  /-- Shelf depth and vertical clearance, inches; total linear feet. -/
  shelfDepthIn : Nat
  shelfClearanceIn : Nat
  shelvingFeet : Nat
  deriving DecidableEq, Repr

/-- Mop Sink Closet: the measurable "should" items. -/
def janitorClosetOk (c : JanitorCloset) : Bool :=
  c.roomForEquipment && c.sanitaryMopHolders && 4 ≤ c.holderExtensionIn && c.holderAboveSink &&
  2 ≤ c.stainlessHooks && c.floorMountedSeamlessSink && 3 ≤ c.bowlRadiusIn && c.brassDrain2In &&
  c.stainless304 && !c.porcelain && c.shelfDepthIn == 12 && 15 ≤ c.shelfClearanceIn &&
  12 ≤ c.shelvingFeet

/-- "STORAGE CLOSETS": at least 300 sq ft in a high rise, 150 in a low rise. -/
def storageClosetMin (highRise : Bool) : Nat := if highRise then 300 else 150

/-- Storage closet test. -/
def storageClosetOk (highRise : Bool) (sqft : Nat) : Bool := storageClosetMin highRise ≤ sqft

/-! ### Recycling, lobby and corridors -/

/-- A recycling storage area. -/
structure RecyclingArea where
  sqft : Nat
  /-- Height of bumper guards or protective wall panels from the floor, inches. -/
  bumperHeightIn : Nat
  /-- Accessible from the loading dock or a non-public entrance. -/
  nonPublicAccess : Bool
  deriving DecidableEq, Repr

/-- "minimum of 300 sq. ft."; bumper guards "a minimum of 3 1/2' from floor" (42");
easy non-public access. Double doors are preferred, not required. -/
def recyclingOk (r : RecyclingArea) : Bool :=
  300 ≤ r.sqft && 42 ≤ r.bumperHeightIn && r.nonPublicAccess

/-- Gaps between consecutive outlets along a corridor (positions in feet, in order). -/
def gaps : List Nat → List Nat
  | a :: b :: rest => (b - a) :: gaps (b :: rest)
  | _ => []

/-- Lobby and Corridors: "a maximum of 50' between each outlet". -/
def outletsOk (positions : List Nat) : Bool := (gaps positions).all (· ≤ 50)

/-- Lobby, corridors and general areas: stone floors and surfaces pre-treated,
finished, sealed or polished per manufacturer's specifications. -/
def stoneOk (perManufacturer : Bool) : Bool := perManufacturer

/-! ### General areas -/

/-- A general-area finish. -/
structure GeneralFinish where
  /-- Wall fabric with grooves or indentions that hold dirt. -/
  groovedWallCovering : Bool
  /-- Vinyl floor tile: manufacturer's seal stripped. -/
  sealStripped : Bool
  /-- Coats of floor finish/seal applied. -/
  finishCoats : Nat
  /-- Coats touch the baseboard. -/
  touchesBaseboard : Bool
  /-- Ceramic floor and wall coverings grouted, polished and sealed. -/
  ceramicSealed : Bool
  deriving DecidableEq, Repr

/-- General Areas. -/
def generalOk (g : GeneralFinish) : Bool :=
  !g.groovedWallCovering && g.sealStripped && 4 ≤ g.finishCoats && !g.touchesBaseboard &&
  g.ceramicSealed

/-! ### Restrooms and break rooms -/

/-- A restroom or break room as fitted. -/
structure Room where
  restroom : Bool
  womens : Bool
  unisex : Bool
  kitchenOrBreak : Bool
  shower : Bool
  /-- 9" twin jumbo toilet paper dispensers. -/
  twinJumbo9 : Bool
  /-- SMARTdri electric hand dryer. -/
  handDryer : Bool
  napkinDisposal : Bool
  soap : Bool
  waste : Bool
  lavatories : Nat
  mirrors : Nat
  adaLavatories : Nat
  adaMirrors : Nat
  stalls : Nat
  stallsWithHooks : Nat
  doorHook : Bool
  handicappedAccessories : Bool
  groutSealed : Bool
  deriving DecidableEq, Repr

/-- Restroom and Break Rooms, item by item. "one mirror above each lavatory" is
read as exactly one per lavatory. -/
def roomOk (r : Room) : Bool :=
  (!r.restroom || (r.twinJumbo9 && r.handDryer && r.mirrors == r.lavatories &&
    r.stallsWithHooks == r.stalls && r.handicappedAccessories)) &&
  (!(r.restroom && r.womens) || r.napkinDisposal) &&
  (!(r.restroom || r.kitchenOrBreak) || (r.soap && r.waste)) &&
  (r.adaLavatories == 0 || 1 ≤ r.adaMirrors) &&
  (!(r.restroom && r.unisex) || r.doorHook) &&
  (!(r.restroom || r.shower || r.kitchenOrBreak) || r.groutSealed)

/-! ## 3. Statements and proofs -/

/-- A Level 3 finish passes in a closet but not in public view. -/
theorem level3_closet_only (w : Wall) (h : w.finishLevel = 3) (hp : w.publicView = true) :
    wallOk w = false := by
  simp [wallOk, h, hp]

/-- **A new rated ceiling uses the 2×2 tile**: the 2×4 is for repairs only. -/
theorem new_rated_ceiling_is_2x2 :
    ratedCeilingPartOk false .armstrong895_2x4 = false ∧
    ratedCeilingPartOk false .armstrong896_2x2 = true ∧
    ratedCeilingPartOk true .armstrong895_2x4 = true := by decide

/-- Rated and non-rated tiles are disjoint. -/
theorem ceiling_lists_disjoint (p : CeilingPart) (r : Bool) :
    !(ratedCeilingPartOk r p && nonRatedCeilingPartOk p) = true := by
  cases p <;> cases r <;> decide

/-- **A science lab has no lawful floor** under the FPM standards: the lab list
demands LVT or tile, the science-lab sentence vinyl sheet. -/
theorem science_lab_unsatisfiable (f : Floor) :
    fpmFloorOk { lab := true, scienceLabOrClinic := true } f = false := by
  cases f <;> decide

/-- A medical clinic that is not a "Lab" has one: welded vinyl sheet. -/
example : fpmFloorOk { scienceLabOrClinic := true } .vinylSheetWelded = true := by decide

/-- **A heavy-traffic public corridor has no lawful floor.** -/
theorem busy_public_corridor_unsatisfiable (f : Floor) :
    fpmFloorOk { publicCorridor := true, heavyTraffic := true } f = false := by
  cases f <;> decide

/-- A quiet public corridor takes LVT or tile. -/
example : fpmFloorOk { publicCorridor := true } .lvt = true ∧
    fpmFloorOk { publicCorridor := true } .carpetSquares = false := by decide

/-- Basements: the no-carpet and the LVT-or-tile lists agree. -/
theorem basement_consistent : fpmFloorOk { basement := true } .tile = true ∧
    fpmFloorOk { basement := true } .carpetSquares = false := by decide

/-- Broadloom carpet is never an FPM floor. -/
theorem no_broadloom (s : Space) : fpmFloorOk s .broadloom = false := by
  simp [fpmFloorOk, carpetTileOnly]

/-- **A facility schedule overrides the "minimum" FPM standards**, even with a
floor the standards forbid. -/
theorem facility_schedule_overrides :
    floorOk (fun _ => some .carpetSquares) { basement := true } .carpetSquares = true ∧
    fpmFloorOk { basement := true } .carpetSquares = false := by decide

/-- Without a schedule the FPM standard governs. -/
theorem no_schedule_fpm (s : Space) (f : Floor) : floorOk (fun _ => none) s f = fpmFloorOk s f := rfl

/-- **The two printings of Section 09600 differ.** -/
theorem two_09600_differ :
    first09600.carpetColors.length = 2 ∧ second09600.carpetColors.length = 1 ∧
    first09600.lvtOrEqual = false ∧ second09600.lvtOrEqual = true ∧
    first09600.vctListed = false ∧ second09600.vctListed = true := by decide

/-- Both printings share Moonstruck 71505. -/
theorem moonstruck_common : first09600.carpetColors.contains 71505 = true ∧
    second09600.carpetColors.contains 71505 = true := by decide

/-- Cove base: a 100' roll of Roppe fails. -/
example : coveBaseOk .roppe100Black 100 false false = false ∧
    coveBaseOk .roppe100Black 120 false false = true := by decide

/-- **The carpet entries differ only in color.** -/
theorem carpet_entries_differ_only_in_color :
    slate = { moonstruck with colorName := "Slate", colorNumber := 71525 } ∧
    carpetOk moonstruck = true ∧ carpetOk slate = true := by decide

/-- **The density figure reads as thousands**: 36 × 26.00 ÷ 0.114 is 8,210.5,
which rounds to the printed digits 8211. -/
theorem density_figure_in_thousands :
    (36 * moonstruck.weight100 * 10 + moonstruck.pile1000 / 2) / moonstruck.pile1000 =
      moonstruck.density1000 := by decide

/-- The table has 36 rows, all of them Coronado by the section's first sentence. -/
theorem paint_rows : paintTable.length = 36 := by decide

/-- **Three paint rows have no color.** -/
theorem rows_without_color : (paintTable.filter (·.color.isNone)).length = 3 := by decide

/-- **The General Areas latex semi-gloss rule against the table**: no interior
wood top coat, and not every interior wall top coat, meets it. -/
theorem latex_rule_vs_paint_table :
    (paintTable.filter (fun r => r.loc == .interiorWood && r.topCoat)).all
        (fun r => !generalAreasPaintOk r) = true ∧
    (paintTable.filter (fun r => r.loc == .interiorWalls && r.topCoat)).any
        (fun r => !generalAreasPaintOk r) = true := by decide

/-- The four 32-Line wall colors do meet it. -/
theorem acrylic_wall_coats_ok :
    ((paintTable.filter (fun r => r.loc == .interiorWalls && r.topCoat)).filter
        generalAreasPaintOk).length = 4 := by decide

example : standardPaint .parkingLot "71-Line Super Kote Alkyd Traffic Paint" = true := by decide

/-- A storage closet of 200 sq ft passes in a low rise, fails in a high rise. -/
example : storageClosetOk false 200 = true ∧ storageClosetOk true 200 = false := by decide

/-- The high-rise storage closet and the recycling area share the 300 sq ft floor. -/
theorem recycling_equals_highrise_closet : storageClosetMin true = 300 := rfl

/-- Outlets at 0, 50 and 101 feet leave a 51-foot gap. -/
example : outletsOk [0, 50, 100] = true ∧ outletsOk [0, 50, 101] = false := by decide

/-- Three coats of floor finish never suffice. -/
theorem three_coats_fail (g : GeneralFinish) (h : g.finishCoats = 3) : generalOk g = false := by
  simp [generalOk, h]

/-- A restroom with two lavatories and one mirror fails. -/
def sampleRestroom : Room :=
  { restroom := true, womens := true, unisex := false, kitchenOrBreak := false, shower := false,
    twinJumbo9 := true, handDryer := true, napkinDisposal := true, soap := true, waste := true,
    lavatories := 2, mirrors := 2, adaLavatories := 1, adaMirrors := 1, stalls := 3,
    stallsWithHooks := 3, doorHook := false, handicappedAccessories := true, groutSealed := true }

example : roomOk sampleRestroom = true ∧ roomOk { sampleRestroom with mirrors := 1 } = false ∧
    roomOk { sampleRestroom with napkinDisposal := false } = false := by decide

/-- An ADA lavatory with no ADA mirror always fails. -/
theorem ada_mirror_needed (r : Room) (h1 : 0 < r.adaLavatories) (h2 : r.adaMirrors = 0) :
    roomOk r = false := by
  have : (r.adaLavatories == 0) = false := by simp; omega
  simp [roomOk, this, h2]

/-- A porcelain mop sink fails the closet standard. -/
theorem porcelain_fails (c : JanitorCloset) (h : c.porcelain = true) : janitorClosetOk c = false := by
  simp [janitorClosetOk, h]

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(40, "Section_09400"),
   (40, "Section_09500_Ceiling_Tile_And_Grid"),
   (40, "Floor_Finishes_Policy"),
   (40, "Section_09600"),
   (40, "*Section_09600"),
   (40, "Carpet_Specs"),
   (40, "Section_09900_County_Standard_Paint"),
   (40, "Janitorial_Mop_Sink_Closet_/_Storage_Closet"),
   (40, "Recycling_Storage_Area"),
   (40, "Lobby_And_Corridors"),
   (40, "General_Areas"),
   (40, "Restroom_And_Break_Rooms")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsSpecsFinishes
