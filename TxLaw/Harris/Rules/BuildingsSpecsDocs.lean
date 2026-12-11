import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 40: electronic submittals, landscaping, joint sealers, doors

Four of the Facilities & Property Management (FPM) construction standards in
chapter 40 (County Buildings and Improvements, Order of 2016):

* **14.18.3 Electronic Documentation and Data Submittal Specifications** – the
  definitions, the 30-day close-out clocks, equipment tags, as-built drawings,
  the five document kinds to be submitted electronically, the tests for a
  "maintained asset", the vendor, preventive-maintenance and spare-parts data,
  the *Typical Maintainable Assets* table, and the spreadsheet headers.
* **Section 01234 Landscaping Requirements** – plant selection, the hard-freeze
  test north of Little York Road, drip irrigation, sprinkler risers.
* **Section 07900 Joint Sealers** – the sealant for each joint.
* **Section 08200 Doors and Frames.**

Written from the text in `data/derived/harris/text.jsonl`, in three passes as in
`TxLaw.Rules.Theft`: 1. types, 2. the text clause by clause, 3. statements and
proofs.

Units: days for clocks (day numbers counted from any origin), money in cents,
lengths in inches, temperatures in °F (`Int`), durations in hours, horsepower
in whole Hp.

Findings stated as theorems rather than settled silently:
* 14.18.3 says all close-out submittals "shall be completed within a *minimum*
  of 30 days from substantial completion or Owner Occupancy, whichever occurs
  first"; the conveyance software clause repeats "within a minimum of 30 days".
  Read as a deadline ("within") and as a floor ("minimum"), the two readings
  share exactly one day (`minimum_reading_one_day`). The as-built drawing
  clause says plainly "within 30 days".
* As-built drawings go "in AutoCAD format on CD" only; the other documents "on
  CD or USB flash drive" (`asbuilt_usb_not_allowed`).
* The *Typical Maintainable Assets* table has five columns (Base Asset, Motor
  Specific, PM, Spare Parts, Company Contact) but the text keeps only the marks,
  not their columns: for rows with fewer than five marks, which data are due
  cannot be read from the text (`ambiguous_rows`, 49 of 75 rows).
* The headers are given for Motor, PM, Spare Parts and Company Contact data but
  not for Base Asset Data, which "the contractor will provide ... for all
  maintainable assets" (`base_asset_headers_missing`).
* "Unit or assembly cost greater than $2,000": an item at exactly $2,000 does not
  meet this criterion (`two_thousand_exactly_not_enough`).
* Section 07900 lists "Roof Repairs — Materials — Compounds — Welds &
  Fastenings" with no content, and its building-joint list names no product for
  a joint with metal (`building_metal_joint_unspecified`); every joint to wood
  takes Dow 790 in both lists (`wood_joints_agree`).
* Section 01234 says "xerographic plants" (read as xerophytic) and its plant rule
  is a "priority", not a requirement.

Not modelled: the purpose sentence of 14.18.3 ("The intent is to support the
Owner's computerized asset ... systems"); the full list of what counts as a
maintained asset is open ("include but are not limited to"). This is a reading
aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.BuildingsSpecsDocs

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- 14.18.3 "Project participants – Contractor(s), sub-contractors,
tier-subcontractors, vendors, testing and balancing firms, and any Commissioning
Agents." -/
inductive Participant where
  | contractor
  | subcontractor
  | tierSubcontractor
  | vendor
  | testingAndBalancing
  | commissioningAgent
  deriving DecidableEq, Repr

/-- The clocks of 14.18.3, as day numbers. -/
structure Project where
  substantialCompletion : Nat
  ownerOccupancy : Nat
  deriving DecidableEq, Repr

/-- An item on the drawings or specifications. -/
structure Item where
  /-- Requires periodic maintenance and/or inspections. -/
  periodicMaintenance : Bool
  /-- Subject of a separate and distinct warranty provision. -/
  separateWarranty : Bool
  /-- Tracked per regulatory requirements (fire extinguishers, emergency lighting). -/
  regulatoryTracking : Bool
  /-- Unit or assembly cost, cents. -/
  unitCost : Nat
  /-- Cost of the group purchase it belongs to, cents. -/
  groupCost : Nat
  /-- Clearly distinct from surrounding items, not part of a larger assembly. -/
  distinct : Bool
  /-- Part of a major system but disconnectable without disabling it. -/
  disconnectable : Bool
  /-- A bulk or general construction item (concrete, structural steel, siding,
  casework, wall, floor or ceiling materials). -/
  bulk : Bool
  /-- Roofing, or an element needing routine or scheduled maintenance per the
  manufacturer's written recommendations (the exception to the bulk exclusion). -/
  roofingOrRoutineMaintenance : Bool
  deriving DecidableEq, Repr

/-- Media for submittals. -/
inductive Medium where
  | cd
  | usb
  | paperOnly
  deriving DecidableEq, Repr

/-- Electronic formats named for documents. -/
inductive Format where
  | msWord
  | msExcel
  | pdf
  | autocad
  | other
  deriving DecidableEq, Repr

/-- The five document kinds to be provided electronically. -/
inductive DocKind where
  | drawings
  | submittals
  | omManuals
  | testingAndBalancing
  | commissioning
  deriving DecidableEq, Repr

/-- The five data categories (the table's columns). -/
inductive DataCat where
  | baseAsset
  | motorSpecific
  | pm
  | spareParts
  | companyContact
  deriving DecidableEq, Repr

/-- PM frequencies. -/
inductive Frequency where
  | annual
  | semiannual
  | quarterly
  | monthly
  | weekly
  | daily
  | asOEMRecommends
  deriving DecidableEq, Repr

/-- A preventive maintenance task as delivered. -/
structure PMTask where
  frequency : Frequency
  /-- Contains all steps without referencing other tasks or documents. -/
  selfContained : Bool
  /-- Lists consumables and replacement or spare parts. -/
  listsMaterials : Bool
  /-- Gives EHS precautions, MSDS sheets, special tools and training. -/
  listsSafety : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### 14.18.3 Definitions and the maintained asset tests -/

/-- 14.18.3, "Asset Data Collection": the criteria that "can be used to identify
maintained assets". Read as: meeting any one criterion suffices (a choice; the
text does not say how many). Cost: unit over $2,000 or group purchase over $25,000. -/
def meetsAssetCriteria (i : Item) : Bool :=
  i.periodicMaintenance || i.separateWarranty || i.regulatoryTracking ||
  2_000_00 < i.unitCost || 25_000_00 < i.groupCost || i.distinct || i.disconnectable

/-- 14.18.3, definition of Maintained assets: bulk and general construction items
are excluded "with the exception of roofing or any other element requiring
routine or scheduled periodic maintenance". -/
def isMaintainedAsset (i : Item) : Bool :=
  meetsAssetCriteria i && (!i.bulk || i.roofingOrRoutineMaintenance)

/-! ### The clocks -/

/-- "from substantial completion or Owner Occupancy, whichever occurs first". -/
def Project.trigger (p : Project) : Nat := min p.substantialCompletion p.ownerOccupancy

/-- Deadline reading of "within a minimum of 30 days": submitted by day trigger + 30. -/
def onTimeDeadline (p : Project) (day : Nat) : Bool := day ≤ p.trigger + 30

/-- Floor reading of "a minimum of 30 days": not before day trigger + 30. -/
def onTimeMinimum (p : Project) (day : Nat) : Bool := p.trigger + 30 ≤ day

/-- Close-out submittals and the conveyance software/hardware clause (both
"within a minimum of 30 days"), read as a deadline. -/
def closeoutOnTime (p : Project) (day : Nat) : Bool := onTimeDeadline p day

/-- "Any performance related data should be submitted no later than 30 days after
its measurement and recording in the field." -/
def performanceDataOnTime (measured submitted : Nat) : Bool := submitted ≤ measured + 30

/-- Conveyance systems (elevators, escalators, lifts, hoists, cranes): all
diagnostic, maintenance and programming software and hardware delivered to and
owned by Harris County within the 30-day window. -/
def conveyanceToolsOk (p : Project) (delivered : Option Nat) (ownedByCounty : Bool) : Bool :=
  match delivered with
  | none => false
  | some d => ownedByCounty && closeoutOnTime p d

/-- "Updated As-Built Drawings": AutoCAD on CD within 30 days of the trigger. -/
def asBuiltOk (p : Project) (fmt : Format) (m : Medium) (day : Nat) : Bool :=
  fmt == .autocad && m == .cd && day ≤ p.trigger + 30

/-- "Submittal of Construction Documents": paper documents also provided
electronically (Word, Excel or PDF) on CD or USB flash drive. -/
def docSubmittalOk (fmt : Format) (m : Medium) : Bool :=
  (fmt == .msWord || fmt == .msExcel || fmt == .pdf) && (m == .cd || m == .usb)

/-- The five document kinds that "need to be provided in electronic format". -/
def requiredDocs : List DocKind :=
  [.drawings, .submittals, .omManuals, .testingAndBalancing, .commissioning]

/-- "Equipment Tagging": manufacturer's permanent tag with model and serial number,
fixed and easily accessible after installation, on every maintainable item. -/
def tagOk (fixed accessible hasModel hasSerial : Bool) : Bool :=
  fixed && accessible && hasModel && hasSerial

/-! ### Vendor, PM and spare-parts data -/

/-- "Vendors": the data each maintainable asset's firms must carry. -/
def vendorFields : List String :=
  ["firm name", "address", "contact person", "phone number", "e-mail address",
   "web site address", "date of acceptance", "warranty provider", "warranty term"]

/-- "Preventive Maintenance": every OEM-recommended PM task, structured by a
frequency, self-contained, listing materials and safety information. -/
def pmTaskOk (t : PMTask) : Bool := t.selfContained && t.listsMaterials && t.listsSafety

/-- For multiple identical assets, PM data need be given only once, naming the
other assets it applies to: the number of PM data sets due. -/
def pmSetsDue (identicalGroups : List Nat) : Nat := (identicalGroups.filter (0 < ·)).length

/-- "Motor Specific Data ... for any motors greater than 5Hp." -/
def motorDataDue (hp : Nat) : Bool := 5 < hp

/-- "Only one electronic copy of each O&M manual is required." -/
def omCopiesRequired : Nat := 1

/-- The spreadsheet headers given (TOP Data Formats). Base Asset Data has none. -/
def headers : DataCat → List String
  | .baseAsset => []
  | .motorSpecific => ["Equipment ID", "Motor Mfg", "Frame", "Model", "Motor Serial Number",
      "Horsepower", "Volts/Phase", "Amps", "Motor RPM"]
  | .pm => ["Equipment ID", "PM Name", "PM Description or Document #", "Frequency", "Shop",
      "Task #", "Task Description"]
  | .spareParts => ["Equipment ID", "Part Number", "Part Description", "Qty", "Vendor Name",
      "Unit of Measure", "Unit Cost", "MSDS Reference", "Comments"]
  | .companyContact => ["Equipment ID", "Company Name", "Contact Name", "Address", "City",
      "State", "Zip", "Phone", "Fax", "Email Address", "Website"]

/-! ### The Typical Maintainable Assets table -/

/-- One row: group heading, asset, and the number of X marks (out of five
columns). The source keeps the marks but not their columns. -/
structure Row where
  group : String
  asset : String
  marks : Nat
  deriving DecidableEq, Repr

/-- The table as printed (75 rows). -/
def table : List Row :=
  [⟨"Door and Windows", "Roll-up or coiling doors", 5⟩,
   ⟨"Door and Windows", "Handicap access doors", 5⟩,
   ⟨"Door and Windows", "Electrically operated doors or windows", 5⟩,
   ⟨"Door and Windows", "Revolving doors", 5⟩,
   ⟨"Door and Windows", "Hardware, locks and keys", 2⟩,
   ⟨"Specialties", "Display systems", 3⟩,
   ⟨"Specialties", "Large internal / external signage", 3⟩,
   ⟨"Specialties", "Pedestrian control devices", 3⟩,
   ⟨"Specialties", "Fire protection, local", 3⟩,
   ⟨"Specialties", "Operable partitions", 3⟩,
   ⟨"Specialties", "Security and emergency equipment", 3⟩,
   ⟨"Miscellaneous equipment", "Kitchen / food-prep / cafeterias", 3⟩,
   ⟨"Miscellaneous equipment", "Barber / beauty shops", 3⟩,
   ⟨"Miscellaneous equipment", "Laundry equipment", 3⟩,
   ⟨"Miscellaneous equipment", "Vending machines", 3⟩,
   ⟨"Miscellaneous equipment", "Audio / visual equipment", 3⟩,
   ⟨"Miscellaneous equipment", "Vehicles", 3⟩,
   ⟨"Miscellaneous equipment", "Parking gates", 3⟩,
   ⟨"Miscellaneous equipment", "Ticket / key and card control units", 3⟩,
   ⟨"Miscellaneous equipment", "Loading dock equipment", 3⟩,
   ⟨"Miscellaneous equipment", "Solid waste handling equipment", 3⟩,
   ⟨"Miscellaneous equipment", "Fluid waste treatment and disposal", 3⟩,
   ⟨"Miscellaneous equipment", "Dark room equipment", 3⟩,
   ⟨"Miscellaneous equipment", "Athletic, recreational and therapeutic equipment", 3⟩,
   ⟨"Miscellaneous equipment", "Office equipment", 3⟩,
   ⟨"Miscellaneous equipment", "Medical equipment", 3⟩,
   ⟨"Conveying Systems", "Elevators", 5⟩,
   ⟨"Conveying Systems", "Escalators", 5⟩,
   ⟨"Conveying Systems", "Hoists and cranes", 5⟩,
   ⟨"Mechanical / Fire protection", "Pumps", 4⟩,
   ⟨"Mechanical / Fire protection", "Water towers", 5⟩,
   ⟨"Plumbing (potable water)", "Circulation pumps", 5⟩,
   ⟨"Plumbing (potable water)", "Backflow Preventers", 3⟩,
   ⟨"Plumbing (potable water)", "Water heaters", 3⟩,
   ⟨"Plumbing (potable water)", "Sewage pumps", 5⟩,
   ⟨"Plumbing (potable water)", "Drinking fountains", 3⟩,
   ⟨"Plumbing (potable water)", "Fixtures (count and type)", 2⟩,
   ⟨"HVAC", "Pumps", 4⟩,
   ⟨"HVAC", "Expansion Tanks", 3⟩,
   ⟨"HVAC", "Chemical Water Treatment", 3⟩,
   ⟨"HVAC", "Heat Exchangers", 3⟩,
   ⟨"HVAC", "Boilers", 5⟩,
   ⟨"HVAC", "Furnaces", 5⟩,
   ⟨"HVAC", "Water Chillers", 5⟩,
   ⟨"HVAC", "Refrigeration Systems", 5⟩,
   ⟨"HVAC", "Energy Storage Devices", 4⟩,
   ⟨"HVAC", "Air Compressors", 5⟩,
   ⟨"HVAC", "Cooling Towers", 5⟩,
   ⟨"HVAC", "Heat Pumps", 5⟩,
   ⟨"HVAC", "Split Systems", 5⟩,
   ⟨"HVAC", "Packaged Air Conditioning Units", 5⟩,
   ⟨"HVAC", "Humidifiers / Dehumidifiers", 5⟩,
   ⟨"HVAC", "Air Handling Units", 5⟩,
   ⟨"HVAC", "Make-up Air Units", 5⟩,
   ⟨"HVAC", "Air Terminal Units", 5⟩,
   ⟨"HVAC", "Unit Heaters", 5⟩,
   ⟨"HVAC", "Fans", 5⟩,
   ⟨"HVAC", "Vacuum Systems", 5⟩,
   ⟨"Electrical", "Substations", 3⟩,
   ⟨"Electrical", "Switchgear", 3⟩,
   ⟨"Electrical", "Transformers", 3⟩,
   ⟨"Electrical", "Panels", 3⟩,
   ⟨"Electrical", "Motor Control Centers", 3⟩,
   ⟨"Electrical", "Emergency lighting", 3⟩,
   ⟨"Electrical", "Uninterrupted Power Supplies", 3⟩,
   ⟨"Electrical", "Emergency Generators", 3⟩,
   ⟨"Electrical", "Automatic Transfer Switches", 3⟩,
   ⟨"Electrical", "Battery Power Systems", 3⟩,
   ⟨"Electrical", "Communication - telephone systems", 3⟩,
   ⟨"Electrical", "Public Address", 3⟩,
   ⟨"Electrical", "Lighting fixtures (count and type)", 3⟩,
   ⟨"Controls", "Lighting", 3⟩,
   ⟨"Controls", "Environmental Systems", 3⟩,
   ⟨"Controls", "Building Management Systems", 3⟩,
   ⟨"Controls", "Energy Management Systems", 3⟩]

/-- A row whose five marks fix every category: all five data sets are due. -/
def Row.allDue (r : Row) : Bool := r.marks == 5

/-- A row whose due categories the text does not fix. -/
def Row.ambiguous (r : Row) : Bool := r.marks < 5

/-! ### Section 01234 Landscaping -/

/-- A plant considered for a county property. -/
structure Plant where
  /-- Xerophytic ("xerographic") native to the upper Gulf Coast and adjacent northern counties. -/
  nativeXeric : Bool
  /-- Tolerates or thrives in both drought and heavy rain. -/
  droughtAndRainTolerant : Bool
  /-- Coldest temperature (°F) it survives for six or more hours. -/
  survivesTempF : Int
  /-- Hours it survives at that temperature. -/
  survivesHours : Nat
  deriving DecidableEq, Repr

/-- "landscaping priority shall be" the first two kinds: a priority, so the test
says whether a plant is in the priority class. -/
def priorityPlant (p : Plant) : Bool := p.nativeXeric || p.droughtAndRainTolerant

/-- North of the line along Little York Road: survive a "hard freeze", 32 °F or
below for six or more hours. -/
def plantOk (northOfLittleYork : Bool) (p : Plant) : Bool :=
  !northOfLittleYork || (decide (p.survivesTempF ≤ 32) && 6 ≤ p.survivesHours)

/-- Irrigation in a bedding area for trees, bushes, shrubs, herbs and flowers. -/
inductive Irrigation where
  | drip
  | spray
  | popUp
  deriving DecidableEq, Repr

/-- "Only Drip Irrigation systems shall be used in bedding areas". -/
def beddingIrrigationOk (i : Irrigation) : Bool := i == .drip

/-- A pop-up sprinkler riser for lawn and turf. -/
structure Riser where
  /-- HDP flexible pipe riser with HDP insert-ell threaded fittings having a
  self-locking ridge and spiral barbs. -/
  hdpWithBarbedInsertElls : Bool
  /-- The alternative: preassembled swing riser with PVC ells and o-ring sealed swivels. -/
  swingRiserWithOringSwivels : Bool
  /-- Length of flexible riser pipe, inches. -/
  lengthIn : Nat
  /-- Pipe bent to position the sprinkler during installation. -/
  bentToPosition : Bool
  /-- Distance from the head to the nearest curb, walkway or landscape border, inches. -/
  clearanceIn : Nat
  deriving DecidableEq, Repr

/-- Section 01234, sprinkler rules: the riser type, length at most 15", no
bending, and not within 6" of curbs, walkways and borders (read: at least 6"). -/
def riserOk (r : Riser) : Bool :=
  (r.hdpWithBarbedInsertElls || r.swingRiserWithOringSwivels) && r.lengthIn ≤ 15 &&
  !r.bentToPosition && 6 ≤ r.clearanceIn

/-! ### Section 07900 Joint sealers -/

/-- Materials named in the joint list. -/
inductive Material where
  | masonry
  | concrete
  | metal
  | wood
  deriving DecidableEq, Repr

/-- The kinds of joint. -/
inductive JointKind where
  | building
  | window
  | expansion
  deriving DecidableEq, Repr

/-- Preferred sealant products. -/
inductive Sealant where
  | dow790
  | dow795
  | dow799
  | sonolasticSL1
  deriving DecidableEq, Repr

/-- Section 07900: the preferred product for a joint between two materials
(order-free), or `none` where the list is silent. All listed building and
window sealants are silicone; expansion joints take "Joint Sealant" SL-1. -/
def sealantFor : JointKind → Material → Material → Option Sealant
  | .expansion, _, _ => some .sonolasticSL1
  | .building, .wood, _ | .building, _, .wood => some .dow790
  | .building, .masonry, .masonry => some .dow790
  | .building, .masonry, .concrete | .building, .concrete, .masonry => some .dow795
  | .building, .concrete, .concrete => some .dow795
  | .building, _, _ => none
  | .window, .metal, .metal => some .dow799
  | .window, .concrete, .metal | .window, .metal, .concrete => some .dow795
  | .window, .masonry, .metal | .window, .metal, .masonry => some .dow795
  | .window, .wood, _ | .window, _, .wood => some .dow790
  | .window, _, _ => none

/-! ### Section 08200 Doors and frames -/

/-- A door as supplied. -/
structure DoorSpec where
  exterior : Bool
  /-- Interior: plastic laminate finish on a wood door. -/
  plasticLaminateWood : Bool
  /-- Interior: RACO knock-down frame. -/
  racoKnockDownFrame : Bool
  /-- Exterior: painted hollow metal door and frame. -/
  paintedHollowMetal : Bool
  /-- Stop: wall stop or kick-down, Ives FS544SP28. -/
  ivesStop : Bool
  deriving DecidableEq, Repr

/-- Section 08200 ("Try to match the existing pattern" is a preference, not tested). -/
def doorOk (d : DoorSpec) : Bool :=
  (if d.exterior then d.paintedHollowMetal else d.plasticLaminateWood && d.racoKnockDownFrame) &&
  d.ivesStop

/-! ## 3. Statements and proofs -/

/-- **"Within a minimum of 30 days" read both ways meets on one day only.** -/
theorem minimum_reading_one_day (p : Project) (day : Nat) :
    (onTimeDeadline p day = true ∧ onTimeMinimum p day = true) ↔ day = p.trigger + 30 := by
  simp only [onTimeDeadline, onTimeMinimum, decide_eq_true_eq]; omega

/-- Occupancy before completion starts the clock at occupancy. -/
example : ({ substantialCompletion := 100, ownerOccupancy := 80 } : Project).trigger = 80 := by decide

/-- A submittal 31 days after the trigger is late on the deadline reading. -/
theorem day_31_late (p : Project) : closeoutOnTime p (p.trigger + 31) = false := by
  simp [closeoutOnTime, onTimeDeadline]

/-- Earlier occupancy never extends the deadline. -/
theorem trigger_le_completion (p : Project) : p.trigger ≤ p.substantialCompletion := by
  simp [Project.trigger]; omega

/-- **As-built drawings may not go on a USB drive**, though other documents may. -/
theorem asbuilt_usb_not_allowed (p : Project) (day : Nat) :
    asBuiltOk p .autocad .usb day = false ∧ docSubmittalOk .pdf .usb = true := by
  simp [asBuiltOk, docSubmittalOk]

/-- Bulk items are maintained assets only by the roofing/routine exception. -/
theorem bulk_needs_exception (i : Item) (hb : i.bulk = true)
    (hr : i.roofingOrRoutineMaintenance = false) : isMaintainedAsset i = false := by
  simp [isMaintainedAsset, hb, hr]

/-- An item that meets no criterion. -/
def plainItem : Item :=
  { periodicMaintenance := false, separateWarranty := false, regulatoryTracking := false,
    unitCost := 0, groupCost := 0, distinct := false, disconnectable := false, bulk := false,
    roofingOrRoutineMaintenance := false }

/-- A $2,000.00 item meets no criterion on cost alone; $2,000.01 does. -/
theorem two_thousand_exactly_not_enough :
    meetsAssetCriteria { plainItem with unitCost := 2_000_00 } = false ∧
    meetsAssetCriteria { plainItem with unitCost := 2_000_01 } = true ∧
    meetsAssetCriteria { plainItem with groupCost := 25_000_00 } = false := by
  decide

/-- A 5 Hp motor needs no motor data; 6 Hp does. -/
example : motorDataDue 5 = false ∧ motorDataDue 6 = true := by decide

/-- The table has 75 rows. -/
theorem table_rows : table.length = 75 := by decide

/-- **49 of the 75 rows have fewer than five marks**: which data are due for them
cannot be read from the text. -/
theorem ambiguous_rows : (table.filter Row.ambiguous).length = 49 ∧
    (table.filter Row.allDue).length = 26 := by decide

/-- Every row has at least two marks and at most five. -/
theorem marks_bounded : table.all (fun r => 2 ≤ r.marks && r.marks ≤ 5) = true := by decide

/-- **No headers are given for Base Asset Data**, unlike the other four categories. -/
theorem base_asset_headers_missing :
    headers .baseAsset = [] ∧ (headers .motorSpecific).length = 9 ∧ (headers .pm).length = 7 ∧
    (headers .spareParts).length = 9 ∧ (headers .companyContact).length = 11 := by decide

/-- Every non-empty header list starts with the Equipment ID key. -/
theorem headers_keyed (c : DataCat) (h : c ≠ .baseAsset) : (headers c).head? = some "Equipment ID" := by
  cases c <;> simp_all [headers]

/-- Three identical groups of assets: three PM data sets. -/
example : pmSetsDue [4, 1, 2] = 3 := by decide

/-- Section 01234: a plant hardy only to 35 °F fails north of Little York but not south. -/
example : plantOk true ⟨true, true, 35, 12⟩ = false ∧ plantOk false ⟨true, true, 35, 12⟩ = true := by
  decide

/-- A 16-inch riser always fails. -/
theorem riser_too_long (r : Riser) (h : 15 < r.lengthIn) : riserOk r = false := by
  have : decide (r.lengthIn ≤ 15) = false := by simp; omega
  simp [riserOk, this]

/-- **Every wood joint takes Dow 790**, in both the building and window lists. -/
theorem wood_joints_agree (m : Material) :
    sealantFor .building .wood m = some .dow790 ∧ sealantFor .window .wood m = some .dow790 := by
  cases m <;> decide

/-- **No product for a building joint with metal.** -/
theorem building_metal_joint_unspecified :
    sealantFor .building .metal .metal = none ∧ sealantFor .building .masonry .metal = none ∧
    sealantFor .building .concrete .metal = none := by decide

/-- The window list is silent on masonry or concrete joints within itself. -/
example : sealantFor .window .masonry .masonry = none := by decide

/-- Section 08200: an exterior door never needs the RACO frame. -/
example : doorOk ⟨true, false, false, true, true⟩ = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(40, "14.18.3_ELECTRONIC_DOCUMENTATION_AND_DATA_SUBMITTAL_SPECIFICATIONS"),
   (40, "Section_01234_Landscaping_Requirements"),
   (40, "Section_07900_Joint_Sealers"),
   (40, "Section_08200_Doors_And_Frames")]

#guard countyCitesExist countyCites

end TxLaw.Harris.Rules.BuildingsSpecsDocs
