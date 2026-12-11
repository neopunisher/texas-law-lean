import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.OnSiteSewage

/-!
# Norms of shard S37b

Chapter 42, Subchapter 42B, the county's on-site sewage facility (OSSF)
order (Ord. of 5-5-2009): § 285.33 Criteria for Effluent Disposal Systems
(the § 285.32 half of shard S37 is `TxLaw.Harris.Norms.S37a`), formalized as
`TxLaw.Harris.Norm.Norm`s following `data/harris/norms/BRIEF.md`.

"Of this title" references to §§ 285.x are read as the county's adopted copy
of those sections in Chapter 42; "§ 285.91(n)" is read by the order of the
§ 285.91 list (Table n), as the `OnSiteSewage` rules block does; "§ 285.90(n)"
is Figure n (drawings: only titles are in the text).

Findings recorded as `issues`:
* (b)(1)(A)(vi) (rock horizon) says the depth "shall comply with clause (i)",
  but the depth limits are in the next clause; (A)(vi)(VI) bars "No single
  pipe drainfields ... or no systems using serial loading", a double negative.
* The geotextile table (b)(1)(E) is flattened: each value is printed at the
  start of the next property's line; "spun-bounded" for spun-bonded.
* (b)(2)(A): clay liner permeability printed "10 -7 centimeters/second".
* (b)(2)(F): "Normally, an excavation must be removed from service for two to
  three dry months" mixes "must" with "normally".
* (b)(3)(B): no figure for a one-bedroom dwelling.
* (c)(1)(D): "W = 2.0 feet" is a "drainfield width" for the 8-inch pipe and
  "W = 2.5" (no unit) an "excavation width" for the 10-inch pipe.
* (c)(2)(B) bars leaching chambers in Class Ia soils, while Table XIII marks
  leaching chambers after secondary treatment suitable ("S(5)") in Class Ia
  (`leaching_chamber_Ia_conflict`). Leaching chamber formulas coincide once
  Table III's water-saving column is used (`leaching_formulas_coincide`).
* (d) lets the permitting authority review planning materials for (1)-(5)
  and § 285.5 review; (d)(6) sends the others to the executive director.
* (d)(1): "UNC-S82-03 (1982)" for low-pressure dosing, "UNC-SG-82-04 (1982)"
  for mounds; the design criteria of the first are required, those of the
  second are referred to for "construction requirements not addressed".
* (d)(1) line 124 repeats line 80 (cluster D425, differing only in caption and
  "its"/"the"); formalized in full with a `.differs`.
* (d)(2)(F) relies on Figure 1 (§ 285.90(1)) for `Ri`, but the figure's rates
  are not in the text.
* (d)(2)(K): Chapter 210 of 30 TAC (reclaimed water) is not in the corpus;
  "Effective 365 days after the effective date of these rules" does not say
  which effective date.
* (d)(3)(E): distribution lines "must extend to 12 inches of the end".
* (d)(4): "Class IV soils or Class IV soils with greater than 30% gravel" is
  redundant; the Class Ia permission is stated twice.
* (d)(5)(A)(ii) says sizing "should" use Class III rates where (i) says "shall"
  use Class Ib rates; (d)(5)(B) disinfects "as indicated in § 285.32(e)", which
  sets effluent quality and says nothing of disinfection.
* Harris insertions: ANSI/NSF Standard 46 for disinfection devices after
  October 1, 2006; direct discharge under TPDES General Permit No. TXG5300000
  and the Memorandum of Agreement approved 25 May 2004.
-/

namespace TxLaw.Harris.Norms.S37b

open TxLaw TxLaw.Rules TxLaw.Harris.Norm

/-- The provisions of shard S37b: the second item of
`python3 -I tools/harris_shards.py . lean S37`. -/
def items : List (Nat × String) := [
  (42, "Section_285.33_Criteria_For_Effluent_Disposal_Systems")]

/-! ## Helpers -/

def s32name : String := "Section_285.32_Criteria_For_Sewage_Treatment_Systems"
def s33name : String := "Section_285.33_Criteria_For_Effluent_Disposal_Systems"
def s (l : List Nat) : Src := src 42 s33name l
def r32 (l : List Nat) : Ref := .county 42 s32name l
def r33 (l : List Nat) : Ref := .county 42 s33name l
def tblI : Ref := .county 42 "TABLE_I_EFFLUENT_LOADING_REQUIREMENTS_BASED_ON_SOIL_CLASSIFICATION"
def tblIII : Ref := .county 42 "(3)_Table_III_Wastewater_Usage_Rate"
def tblIV : Ref := .county 42 "Table_IV_Required_Testing_And_Reporting_-_Replace_With_Harris_County's_Table_IV_-_Required_Testing_And_Reporting"
def tblVII : Ref := .county 42 "TABLE_VII_ANNUAL_AVERAGE_NET_EVAPORATION_(EVAPORATION_-_RAINFALL)"
def tblVIII : Ref := .county 42 "Table_VIII_OSSF_Excavation_Length_(3_Feet_In_Width_Or_Less)"
def tblX : Ref := .county 42 "Table_X_Minimum_Required_Separation_Distances_For_On-Site_Sewage_Facilities"
def tblXIII : Ref := .county 42 "TABLE_XIII:_DISPOSAL_AND_TREATMENT_SELECTION_CRITERIA"
def fig1 : Ref := .county 42 "30_TAC_Section_285.90(1)"
def fig4 : Ref := .county 42 "Figure:_30_TAC_Section_285.90(4)"
def fig5 : Ref := .county 42 "30_TAC_Section_285.90(5)"
def s285_3 : Ref := .county 42 "Section_285.3_General_Requirements"
def s285_5 : Ref := .county 42 "Section_285.5_Submittal_Requirements_For_Planning_Materials"
def s285_7 : Ref := .county 42 "Section_285.7_Maintenance_Requirements"
def s285_30 : Ref := .county 42 "Section_285.30_Site_Evaluation"
def s285_31 : Ref := .county 42 "Section_285.31_Selection_Criteria_For_Treatment_And_Disposal_Systems"
def s285_34b : Ref := .county 42 "Section_285.34_Other_Requirements" (lns 2 5)
def s285_34c : Ref := .county 42 "Section_285.34_Other_Requirements" [6]
/-- § 285.33(b)(1)(E), the geotextile fabric. -/
def geo : Ref := r33 (lns 52 59)
/-- § 285.33(b)(1)(A)(vii), the absorptive area formulas. -/
def vii : Ref := r33 (lns 23 38)
/-- § 285.33(d)(1), low-pressure dosed drainfields. -/
def lpd : Ref := r33 (lns 113 126)
/-- § 285.32(e), effluent quality. -/
def e32 : Ref := r32 (lns 65 82)

def ed : Party := .official "executive director"
def pa : Party := .official "permitting authority"

/-- A norm from the given lines of § 285.33. -/
def n (id : String) (l : List Nat) (k : Kind) (act : String) (who : Party := .unspecified) : Norm :=
  { id := id, src := s l, kind := k, act := act, who := who }

/-! ## (a) General requirements -/

def normsA : List Norm := [
  { n "42.33.a.treat" [2] .standard
      "all disposal systems in this section have an approved treatment system as specified in § 285.32(b)-(d)" with
    refs := [r32 (lns 8 64)] },
  n "42.33.a.atc" [3] .procedure
    "issue an authorization to construct only after all criteria in this section are met" pa,
  { n "42.33.a.pipe" [4] .standard
      "the pipe between all treatment tanks, and the pipe from the final treatment tank to a gravity disposal system, is ASTM 3034, SDR 35 PVC pipe, or a pipe with an equivalent or stronger pipe stiffness at a 5% deflection" with
    vals := [⟨"pipe diameter", .ge (qty 3 .inch)⟩, ⟨"deflection at which stiffness is compared", .eq (qty 5 .percent)⟩],
    refs := [.ext "American Society for Testing and Materials (ASTM) 3034", .ext "Standard dimension ratio (SDR) 35"] },
  n "42.33.a.fall" [4] .standard "the pipe maintains a continuous fall to the disposal system",
  { n "42.33.a.length" [5] .standard "the pipe from the final treatment tank to a gravity disposal system" with
    vals := [⟨"pipe length", .ge (qty 5 .foot)⟩] },
  { n "42.33.a.pressure" [6] .standard
      "pipe under internal pressure within any part of an on-site sewage facility system meets the minimum requirements of ASTM Schedule 40" with
    except := [.fact "drip irrigation tubing"],
    refs := [.ext "ASTM Schedule 40"] }
]

/-! ## (b)(1) Absorptive drainfields -/

def normsB1 : List Norm := [
  { id := "42.33.b.standard", src := s [7], kind := .definition, term := "acceptable standard disposal methods",
    act := "a drainfield to disperse the effluent either into adjacent soil (absorptive) or into the surrounding air through evapotranspiration (evaporation and transpiration)" },
  n "42.33.b1.suitable" [8] .standard "an absorptive drainfield is only used in suitable soil",
  { n "42.33.b1.sep" [8] .standard
      "there is suitable soil from the bottom of the excavation to either a restrictive horizon or to groundwater" with
    vals := [⟨"suitable soil below the bottom of the excavation", .ge (qty 2 .foot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.textDepths, ``TxLaw.Harris.Rules.OnSiteSewage.tableXIII_depths_match_text] },
  { n "42.33.b1.A.soils" [9] .standard
      "the excavation is made in suitable soils as described in § 285.31(b)" with
    refs := [s285_31] },
  { n "42.33.b1.A.depth" [10] .standard
      "the excavation depth is at least 18 inches and does not exceed either three feet or six inches below the soil freeze depth, whichever is deeper" with
    vals := [⟨"excavation depth", .ge (qty 18 .inch)⟩,
             ⟨"excavation depth (three feet or six inches below the soil freeze depth, whichever is deeper)",
               .le (.max [qty 3 .foot, .sum [.var "soil freeze depth", qty 6 .inch]])⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.excavationOk] },
  { n "42.33.b1.A.single" [10] .standard "a single excavation's length" with
    vals := [⟨"single excavation length", .le (qty 150 .foot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.maxSingleExcavationFt, ``TxLaw.Harris.Rules.OnSiteSewage.tableVIII_over_150],
    issues := [.conflict tblVIII "many Table VIII excavation lengths exceed 150 feet, so they can only be built as several excavations (tableVIII_over_150)"] },
  { n "42.33.b1.A.dry" [11] .standard
      "the maximum permissible excavation depth is five feet" with
    cond := [.cmp "annual precipitation" (.lt (qty 26 (.quot .inch .year))),
             .fact "suitable soils (Class Ib, II, or III) lie below unsuitable soil caps"],
    vals := [⟨"maximum excavation depth", .le (qty 5 .foot)⟩],
    refs := [.ext "Climatic Atlas of Texas (1983), Texas Department of Water Resources"],
    gloss := "precipitation as identified in the Climatic Atlas of Texas (1983) or other standards approved by the executive director" },
  { n "42.33.b1.A.multi" [12] .standard
      "multiple excavations are separated horizontally by undisturbed soil" with
    vals := [⟨"undisturbed soil between excavations", .ge (qty 3 .foot)⟩] },
  n "42.33.b1.A.scarify" [12] .standard "the sidewalls and bottom of the excavation are scarified as needed",
  n "42.33.b1.A.loop" [12] .recommendation "when there are multiple excavations, the ends should be looped together",
  { n "42.33.b1.A.width" [13] .standard "the bottom of the excavation" with
    vals := [⟨"excavation bottom width", .ge (qty 18 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.excavationOk, ``TxLaw.Harris.Rules.OnSiteSewage.min_widths_agree] },
  { n "42.33.b1.A.level" [14] .standard
      "the bottom of the excavation is level to within one inch over each 25 feet of excavation or within three inches over the entire excavation, whichever is less" with
    vals := [⟨"deviation from level per 25 feet of excavation", .le (qty 1 .inch)⟩,
             ⟨"deviation from level over the entire excavation", .le (qty 3 .inch)⟩] },
  { n "42.33.b1.A.rock" [15] .permission
      "use a standard subsurface disposal system where the site evaluation borings or backhoe pits encounter a rock horizon" .anyPerson with
    cond := [.fact "the site evaluation shows suitable soil from the bottom of the rock horizon to two feet below the bottom of the proposed excavation",
             .fact "no groundwater anywhere within two feet of the bottom of the proposed excavation",
             .ref (r33 (lns 16 22))],
    vals := [⟨"suitable soil below the bottom of the proposed excavation", .ge (qty 2 .foot)⟩] },
  { n "42.33.b1.A.rock.depth" [16] .standard "the depth of the excavation complies with clause (i) of this subparagraph" with
    cond := [.fact "rock horizon"],
    refs := [r33 [9], r33 [10]],
    issues := [.ambiguous "clause (i) is the suitable-soil clause (line 9); the depth limits are in the next clause (line 10)"] },
  { n "42.33.b1.A.rock.above" [17] .standard "the rock horizon lies above the bottom of the excavation" with
    vals := [⟨"rock horizon above the bottom of the excavation", .ge (qty 6 .inch)⟩] },
  n "42.33.b1.A.rock.runoff" [18] .standard "surface runoff is prevented from flowing over the disposal area (rock horizon sites)",
  n "42.33.b1.A.rock.sub" [19] .standard
    "subsurface flow along the top of the rock horizon is prevented from flowing into the excavation",
  n "42.33.b1.A.rock.side" [20] .construction
    "on rock horizon sites the sidewall area is not counted toward the required absorptive area",
  { n "42.33.b1.A.rock.formula" [21] .construction
      "on rock horizon sites the formulas in clause (vii)(I)-(III) are adjusted so that no credit is given for sidewall area" with
    refs := [r33 (lns 27 38)] },
  { n "42.33.b1.A.rock.nosingle" [22] .prohibition
      "on rock horizon sites, use single pipe drainfields on sloping ground (as shown in § 285.90(5)) or systems using serial loading" .anyPerson with
    refs := [fig5],
    issues := [.ambiguous "\"No single pipe drainfields ... or no systems using serial loading shall be used\" is a double negative; read as a prohibition of both"] },
  { n "42.33.b1.A.size" (lns 23 26) .standard
      "the size of the excavation is calculated using data from § 285.91(1) and (3) (Tables I and III); the total absorptive area is A = Q/Ra, where A = absorptive area, Q = average daily sewage flow in gallons per day, Ra = soil application rate in gallons per square foot per day" with
    refs := [tblI, tblIII],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.absorptiveArea, ``TxLaw.Harris.Rules.OnSiteSewage.tableI, ``TxLaw.Harris.Rules.OnSiteSewage.area_monotone] },
  { n "42.33.b1.A.ra" [23] .construction
      "the soil application rate is based on the most restrictive horizon along the media, or within two feet below the bottom of the excavation" with
    vals := [⟨"depth below the excavation bottom considered", .le (qty 2 .foot)⟩] },
  { n "42.33.b1.A.area" (lns 27 30) .construction
      "the absorptive area is the bottom area (L x W) of the excavation plus the total absorptive area along the excavated perimeter 2(L+W) multiplied by one foot: Absorptive Area = (L x W) + 2 (L+W) x 1.0 ft, where L = excavation length and W = excavation width (in feet)" with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.excavationAreaTenths] },
  { n "42.33.b1.A.length" (lns 31 34) .permission
      "determine the length of the excavation, when the area and width are known, as L = (A-2W)/(W+2), where A = absorptive area and W = excavation width" .anyPerson with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.lengthExact] },
  { n "42.33.b1.A.short" (lns 35 38) .standard
      "for excavations three feet wide or less, L is determined by L = A/(W+2), where A = absorptive area and W = excavation width, or by § 285.91(8) (Table VIII)" with
    cond := [.cmp "excavation width" (.le (qty 3 .foot))],
    refs := [tblVIII],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.lengthShort, ``TxLaw.Harris.Rules.OnSiteSewage.short_formula_is_longer, ``TxLaw.Harris.Rules.OnSiteSewage.short_formula_covers,
              ``TxLaw.Harris.Rules.OnSiteSewage.tableVIII_is_formula, ``TxLaw.Harris.Rules.OnSiteSewage.tableVIII_rounds_short],
    issues := [.conflict tblVIII "Table VIII rounds A/(Ra(W+2)) to the nearest foot, so some of its lengths give less absorptive area than the formula requires (tableVIII_rounds_short)"] },
  n "42.33.b1.B.media" [39] .standard
      "the media consists of clean, washed and graded gravel, broken concrete, rock, crushed stone, chipped tires, or similar aggregate that is generally one uniform size and approved by the executive director",
  { n "42.33.b1.B.size" [39] .standard "the size of the media, measured along its greatest dimension" with
    vals := [⟨"media size", .between (dec 75 2 .inch) (dec 20 1 .inch)⟩],
    except := [.fact "chipped tires (clause (i))"] },
  { n "42.33.b1.B.tires.geo" [41] .standard
      "a geotextile fabric heavier than specified in subparagraph (E) is used" with
    cond := [.fact "chipped tires are used as media"], refs := [geo] },
  { n "42.33.b1.B.tires.size" [40, 42] .standard "the size of the chipped tires, measured along their greatest dimension" with
    cond := [.fact "chipped tires are used as media"],
    vals := [⟨"chipped tire size", .le (qty 3 .inch)⟩] },
  n "42.33.b1.B.soft" [43] .prohibition "use soft media such as oyster shell and soft limestone" .anyPerson,
  { n "42.33.b1.C.drainline" (lns 44 50) .standard
      "the drainline is constructed of perforated distribution pipe and fittings complying with any one of: three- or four-inch diameter PVC pipe with an SDR of 35 or stronger; four-inch diameter corrugated polyethylene, ASTM F405, in rigid ten foot joints; three- or four-inch diameter polyethylene smoothwall, ASTM F810; three- or four-inch diameter PVC ASTM D2729 pipe; three- or four-inch diameter polyethylene ASTM F892 corrugated pipe with a smoothwall interior and fittings; or any other pipe approved by the executive director" with
    refs := [.ext "ASTM F405", .ext "ASTM F810", .ext "ASTM D2729", .ext "ASTM F892"] },
  { n "42.33.b1.D.place" [51] .standard
      "the drainline is placed in the media with media between the bottom of the excavation and the bottom of the drainline" with
    vals := [⟨"media below the drainline", .ge (qty 6 .inch)⟩] },
  { n "42.33.b1.D.cover" [51] .standard
      "the drainline is completely covered by the media and the drainline perforations are below the horizontal center line of the pipe" with
    refs := [fig5] },
  { n "42.33.b1.D.parallel" [51] .standard "the distance between parallel drainlines, center to center" with
    cond := [.cmp "excavation width" (.gt (qty 4 .foot))],
    vals := [⟨"distance between parallel drainlines (center to center)", .le (qty 4 .foot)⟩] },
  n "42.33.b1.D.manifold" [51] .standard "multiple drainlines are manifolded together with solid or perforated pipe",
  n "42.33.b1.D.ends" [51] .standard
    "the ends of multiple drainlines opposite the manifolded end are either manifolded together with a solid line, looped together using a perforated pipe and media, or capped",
  { n "42.33.b1.E.geo" [52] .standard
      "geotextile fabric is used as the permeable soil barrier, placed between the top of the media and the excavation backfill, and conforms to the specifications for unwoven, spun-bonded polypropylene, polyester, or nylon filter wrap" with
    issues := [.typo "\"spun-bounded\": read as spun-bonded"] },
  { n "42.33.b1.E.values" (lns 53 59) .standard "the geotextile fabric meets minimum values" with
    table := [
      { label := "Weight oz/sq yd (ASTM D3776)",
        vals := [⟨"minimum value", .ge (dec 70 2 (.quot (.other "ounce") .sqYard))⟩] },
      { label := "Grab Strength lbs (ASTM D4632)",
        vals := [⟨"minimum value", .ge (qty 11 .pound)⟩] },
      { label := "Air Permeability cfm/sq ft (ASTM D737)",
        vals := [⟨"minimum value", .ge (qty 500 (.quot (.quot .cuFoot .minute) .sqFoot))⟩] },
      { label := "Water Flow Rate gpm/sq ft @ 3\" head (ASTM D4491)",
        vals := [⟨"minimum value", .ge (qty 33 (.quot .gallonsPerMinute .sqFoot))⟩] },
      { label := "Trapezoidal Tear Strength Lbs (ASTM D4533)",
        vals := [⟨"minimum value", .ge (qty 6 .pound)⟩] }],
    refs := [.ext "ASTM D3776", .ext "ASTM D4632", .ext "ASTM D737", .ext "ASTM D4491", .ext "ASTM D4533"],
    issues := [.ambiguous "the table is flattened: each value is printed at the start of the next property's line (\"0.70Grab Strength ...\", the last value 6 alone); each value is read as belonging to the property printed before it"] },
  { n "42.33.b1.F.backfill" [60] .standard
      "only Class Ib, II, or III soils as described in § 285.30 are used for backfill" with
    refs := [s285_30] },
  n "42.33.b1.F.noIaIV" [60] .prohibition "use Class Ia or IV soils as a backfill material" .anyPerson,
  n "42.33.b1.F.mound" [60] .standard
    "the backfill material is mounded over the excavated area so that the center of the backfilled area slopes down to the outer perimeter of the excavated area to allow for settling",
  n "42.33.b1.F.runoff" [60] .prohibition "allow surface runoff to impact the disposal area" .anyPerson,
  n "42.33.b1.F.divert" [60] .obligation
    "address the method of diverting surface runoff during development of the planning materials",
  { n "42.33.b1.G.terrain" [61] .permission
      "construct a multiple line drainfield along descending contours as shown in § 285.90(5)" .anyPerson with
    cond := [.cmp "ground slope" (.gt (qty 15 .percent)), .cmp "ground slope" (.lt (qty 30 .percent))],
    refs := [fig5] },
  n "42.33.b1.G.overflow" [61] .standard
    "on irregular terrain, an overflow line is provided from the upper excavations to the lower excavations",
  { n "42.33.b1.G.overflow.pipe" [61] .standard
      "the overflow line is solid pipe with an SDR of 35 or stronger, and the excavation carrying the overflow pipe is backfilled with soil only" with
    refs := [.ext "SDR 35"] },
  { n "42.33.b1.H.plans" [62] .record
      "sketches, specifications, and details for drainfield construction are provided in § 285.90(4) and (5)" with
    refs := [fig4, fig5],
    issues := [.gap "Figures 4 and 5 are drawings; only their titles are in the text"] }
]

/-! ## (b)(2) Evapotranspirative systems, (b)(3) pumped effluent drainfields -/

def normsB2 : List Norm := [
  { n "42.33.b2.use" [63] .permission
      "use an ET system in soils classified as unsuitable for standard subsurface absorption systems under § 285.31(b) with respect to texture, restrictive horizons, or groundwater" .anyPerson with
    refs := [s285_31] },
  { n "42.33.b2.water" [63] .standard "water saving devices are used if an ET system is to be installed" with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.etNeedsWaterSaving] },
  { n "42.33.b2.evap" [63] .standard
      "ET systems are only used in areas of the state where the annual average evaporation exceeds the annual rainfall" with
    refs := [tblVII],
    gloss := "evaporation data is provided in § 285.91(7) (Table VII)" },
  { n "42.33.b2.A.liner" [64] .standard
      "an impervious liner is used between the excavated surface and the ET system" with
    cond := [.any [.fact "Class Ia soils", .fact "seasonal groundwater tables penetrate the excavation",
                   .cmp "suitable soil between the excavated surface and either a restrictive horizon or groundwater" (.lt (qty 2 .foot))]] },
  { n "42.33.b2.A.material" [64] .standard
      "liners are rubber, plastic, reinforced concrete, gunite, or compacted clay (one foot thick or more)" with
    vals := [⟨"compacted clay liner thickness", .ge (qty 1 .foot)⟩] },
  { n "42.33.b2.A.plastic" [64] .standard "a rubber or plastic liner is impervious, and each layer is at least 20 mils thick" with
    vals := [⟨"thickness of each layer", .ge (qty 20 (.other "mil"))⟩] },
  { n "42.33.b2.A.cushion" [64] .standard
      "rubber or plastic liners are protected from exposed rocks and stones by covering the excavated surface with a uniform sand cushion" with
    vals := [⟨"sand cushion thickness", .ge (qty 4 .inch)⟩] },
  { n "42.33.b2.A.clay" [64] .standard "clay liners have a permeability tested by a certified soil laboratory" with
    vals := [⟨"permeability", .le (dec 1 7 (.quot .centimeter .second))⟩],
    issues := [.typo "printed \"10 -7 centimeters/second\": read as 10^-7"] },
  { n "42.33.b2.B.size" (lns 65 69) .standard
      "the top surface area of an ET system is calculated as A = 1.6 Q/Ret, where A = total top surface area of the excavations, Q = estimated daily water usage in gallons/day in § 285.91(3) (Table III), and Ret = net local evaporation rate in § 285.91(7) (Table VII)" with
    refs := [tblIII, tblVII],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.etArea, ``TxLaw.Harris.Rules.OnSiteSewage.houstonRet] },
  { n "42.33.b2.B.advise" [70] .obligation "advise the owner of the ET system of the limits placed on the system by the Q selected"
      (.role "person preparing the planning materials") with
    whom := some (.role "owner") },
  { n "42.33.b2.B.lowq" [70] .obligation
      "include the flow rate as a condition to the permit, and state it in an affidavit properly filed and recorded in the deed records of the county as specified in § 285.3(b)(3)" with
    cond := [.fact "the Q is less than required by § 285.91(3) (Table III)"],
    refs := [tblIII, s285_3],
    issues := [.gap "passive: does not say who files the affidavit"] },
  { n "42.33.b2.C.backfill" [71] .standard "ET backfill material consists of Class II soil as described in § 285.30" with
    refs := [s285_30] },
  { n "42.33.b2.C.media" [71] .standard "all drainlines are surrounded by media" with
    vals := [⟨"media around the drainlines", .ge (qty 1 .foot)⟩] },
  n "42.33.b2.C.fill" [71] .standard
    "backfill fills the excavation between the media so that the backfill material contacts the bottom of the excavation",
  n "42.33.b2.D.veg" [72] .standard
    "the final grade is covered with vegetation fully capable of taking maximum advantage of transpiration",
  n "42.33.b2.D.bushes" [72] .permission
    "plant evergreen bushes with shallow root systems in the disposal area to assist in water uptake" .anyPerson,
  n "42.33.b2.D.overseed" [72] .standard "grasses with dormant periods are overseeded to provide year-round transpiration",
  { n "42.33.b2.E.divide" [73] .standard
      "ET systems are divided into two or more equal excavations connected by flow control valves" with
    vals := [⟨"excavations", .ge (qty 2 .count)⟩] },
  n "42.33.b2.E.rest" [73] .permission
    "remove one excavation from service for an extended period of time to allow it to dry out and decompose biological material which might plug the excavation" .anyPerson,
  { n "42.33.b2.E.reduce" [73] .obligation
      "reduce the daily water usage to prevent overloading of the excavation(s) still in operation" with
    cond := [.fact "one of the excavations is removed from service"] },
  { n "42.33.b2.E.months" [73] .standard
      "an excavation removed from service stays out of service for biological breakdown to occur" with
    vals := [⟨"dry months out of service", .between (qty 2 .month) (qty 3 .month)⟩],
    issues := [.ambiguous "\"Normally, an excavation must be removed from service for two to three dry months\": \"normally\" weakens \"must\"; read as the usual duration of a rest, not a binding minimum"] },
  { n "42.33.b2.F.plans" [74] .record "sketches for ET system construction are provided in § 285.90(4) and (5)" with
    refs := [fig4, fig5] },
  { n "42.33.b3.lpd" [75] .standard
      "pumped effluent drainfields use the specifications for low-pressure dosed drainfields in subsection (d)(1), with the exceptions in paragraph (3)" with
    refs := [lpd] },
  { n "42.33.b3.A.slope" [76] .prohibition "use pumped effluent drainfields" .anyPerson with
    cond := [.cmp "slope of the site" (.gt (dec 20 1 .percent))],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.pumpedAllowed] },
  { n "42.33.b3.A.sfd" [76] .scope "pumped effluent drainfields may only be used by single family dwellings" with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.pumpedAllowed] },
  { n "42.33.b3.B.length" [77] .standard "perforated pipe in a pumped effluent drainfield" with
    vals := [⟨"perforated pipe for a two bedroom single family dwelling", .ge (qty 1000 .foot)⟩,
             ⟨"additional perforated pipe for each additional bedroom", .ge (qty 400 .foot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.pumpedPipeFt],
    issues := [.gap "no figure for a one-bedroom dwelling"] },
  { n "42.33.b3.B.line" [77] .standard "each individual distribution line, measured from the header" with
    vals := [⟨"individual distribution line length from the header", .le (qty 70 .foot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.pumpedMinLines] },
  { n "42.33.b3.C.width" [78] .standard "the excavated area of a pumped effluent drainfield" with
    vals := [⟨"excavation width", .ge (qty 6 .inch)⟩, ⟨"separation between trenches", .ge (qty 3 .foot)⟩] },
  { n "42.33.b3.D.depth" [79] .standard "drainfield laterals of a pumped effluent drainfield" with
    vals := [⟨"lateral depth (between 18 inches and three feet)", .ge (qty 18 .inch)⟩,
             ⟨"lateral depth (between 18 inches and three feet)", .le (qty 3 .foot)⟩,
             ⟨"vertical separation from the bottom of the excavation to a restrictive horizon", .ge (qty 1 .foot)⟩,
             ⟨"vertical separation from the bottom of the excavation to groundwater", .ge (qty 2 .foot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.textDepths, ``TxLaw.Harris.Rules.OnSiteSewage.tableXIII_depths_match_text] },
  { n "42.33.b3.E.media" [80] .standard
      "each dosing pipe is placed with the drain holes facing down on top of media (pea gravel or media up to two inches measured along its greatest dimension)" with
    vals := [⟨"media under the dosing pipe", .ge (qty 6 .inch)⟩, ⟨"media size", .le (qty 2 .inch)⟩] },
  { n "42.33.b3.F.pipe" [81] .standard "the distribution (dosing) and manifold (header) pipe diameter" with
    vals := [⟨"pipe diameter", .between (dec 125 2 .inch) (dec 15 1 .inch)⟩] },
  { n "42.33.b3.F.manifold" [81] .permission
      "make the manifold larger in diameter than the distribution pipe, but not more than 1.5 inches" .anyPerson with
    vals := [⟨"manifold diameter", .le (dec 15 1 .inch)⟩] },
  { n "42.33.b3.F.holes" [81] .standard "distribution (dosing) pipe holes" with
    vals := [⟨"hole diameter", .between (.frac 3 16 .inch) (.frac 1 4 .inch)⟩,
             ⟨"hole spacing", .eq (qty 5 .foot)⟩] },
  { n "42.33.b3.G.pump" [82] .standard "pumped effluent drainfields use a pump" with
    vals := [⟨"pump size", .ge (.frac 1 2 (.other "horsepower"))⟩] },
  { n "42.33.b3.H.backfill" [83] .standard
      "only Class Ib, II, or III soils as described in § 285.30(b)(1)(A) are used for backfill" with
    refs := [s285_30] }
]

/-! ## (c) Proprietary disposal systems -/

def normsC : List Norm := [
  n "42.33.c1.A.site" [85] .standard
    "gravel-less pipe is used only on sites suitable for standard subsurface sewage disposal methods",
  { n "42.33.c1.A.pipe" [85] .standard "gravel-less pipe is eight-inch or ten-inch diameter corrugated perforated polyethylene pipe" with
    vals := [⟨"pipe diameter", .oneOf [qty 8 .inch, qty 10 .inch]⟩] },
  n "42.33.c1.A.wrap" [85] .standard
    "the gravel-less pipe is enclosed in a layer of unwoven spun-bonded polypropylene, polyester, or nylon filter wrap",
  { n "42.33.c1.A.astm" [85] .standard
      "gravel-less pipe meets ASTM F-667 Standard Specifications for large diameter corrugated high density polyethylene (ASTM D 1248) tubing" with
    refs := [.ext "ASTM F-667", .ext "ASTM D 1248"] },
  { n "42.33.c1.A.cloth" [85] .standard
      "the filter cloth meets the material specifications in subsection (b)(1)(E)" with refs := [geo] },
  n "42.33.c1.B.sub" [86] .permission
    "substitute gravel-less drainfield pipe for drainline pipe in both absorptive and ET systems" .anyPerson,
  { n "42.33.c1.B.nomedia" [86] .exemption "media is not required" with
    cond := [.fact "gravel-less pipe is substituted for drainline pipe"],
    refs := [.norm "42.33.c1.B.sub"] },
  n "42.33.c1.B.et" [86] .standard "ET systems using gravel-less pipe are backfilled with Class II soils only",
  { n "42.33.c1.B.other" [86] .scope
      "all other planning parameters for absorptive or ET systems apply to drainfields using gravel-less pipe" with
    refs := [r33 (lns 7 74)] },
  n "42.33.c1.C.connect" [87] .standard
      "the connection from the solid line leaving the treatment tank to the gravel-less line is made using an eight or ten-inch offset connector",
  n "42.33.c1.C.lay" [87] .standard
    "the gravel-less line is laid level with the continuous stripe up, and the lines are joined together with couplings",
  n "42.33.c1.C.joint" [87] .standard "a filter cloth is pulled over each joint to eliminate soil infiltration",
  n "42.33.c1.C.hold" [87] .standard "the gravel-less pipe is held in place during initial backfilling to prevent movement of the pipe",
  n "42.33.c1.C.end" [87] .standard
    "the end of each gravel-less line has an end cap and an inspection port, which allows easy monitoring of the amount of sludge or suspended solids in the line and allows the distribution lines to be back-flushed",
  { n "42.33.c1.D.size" (lns 88 91) .standard
      "gravel-less drainfield sizing uses W = 2.0 feet for an eight-inch diameter pipe and W = 2.5 for a ten-inch pipe in L = A/(W+2), where A = absorptive area as calculated in subsection (b)(1)(A)(vii) and W = excavation width" with
    vals := [⟨"W for eight-inch pipe", .eq (dec 20 1 .foot)⟩, ⟨"W for ten-inch pipe", .eq (dec 25 1 .foot)⟩],
    refs := [vii],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.gravellessWidth10, ``TxLaw.Harris.Rules.OnSiteSewage.lengthShort],
    issues := [.typo "\"W = 2.5\" has no unit and is an \"excavation width\" where the 8-inch figure is a \"drainfield width\"; read as feet"] },
  { id := "42.33.c2.def", src := s [92], kind := .definition, term := "Leaching chambers",
    act := "bottomless chambers that are installed in a drainfield excavation with the open bottom of the chamber in direct contact with the excavation" },
  n "42.33.c2.ends" [92] .standard "the ends of the chamber rows are linked together with non-perforated sewer pipe",
  n "42.33.c2.cover" [92] .standard
    "the chambers completely cover the excavation, and adjacent chambers are in contact with each other so that they will not separate",
  { n "42.33.c2.edge" [92] .standard
      "to obtain the reduction in drainfield size allowed in subparagraph (A)(i) and (ii) for excavations wider than the chambers, the chambers are placed edge to edge" with
    refs := [r33 (lns 93 101)] },
  { n "42.33.c2.A.nosave" (lns 93 97) .standard
      "the length of an excavation using leaching chambers without water saving devices is L = 0.6A/(W+2), where A = minimum absorptive area calculated with no flow reduction and W = leaching chamber panel width" with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.leachingLength] },
  { n "42.33.c2.A.save" (lns 98 101) .standard
      "the length of an excavation using leaching chambers with water saving devices is L = 0.75A/(W+2), where A = minimum absorptive area calculated with flow reduction and W = leaching chamber panel width" with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.leachingLength, ``TxLaw.Harris.Rules.OnSiteSewage.leaching_formulas_coincide],
    issues := [.ambiguous "with Table III's water-saving rates (four fifths of the others) the two formulas give the same length (leaching_formulas_coincide), so water saving devices earn no reduction"] },
  { n "42.33.c2.B.no" [102] .prohibition "use leaching chambers for absorptive drainfields in Class Ia or IV soils" .anyPerson with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.leachingChamberAllowedIn, ``TxLaw.Harris.Rules.OnSiteSewage.leaching_chamber_Ia_conflict],
    issues := [.conflict tblXIII "Table XIII marks leaching chambers after secondary treatment suitable (\"S(5)\") in Class Ia (leaching_chamber_Ia_conflict)"] },
  n "42.33.c2.B.instead" [102] .permission
    "use leaching chambers instead of media in ET systems, low-pressure dosed drainfields, and soil substitution drainfields" .anyPerson,
  n "42.33.c2.B.nosmaller" [102] .standard
      "when leaching chambers are used instead of media, the size of the drainfield is not reduced from the required area",
  n "42.33.c2.C.backfill" [103] .standard "backfill covering leaching chambers is Class Ib, II, or III soil",
  n "42.33.c3.use" [104] .permission
    "use drip irrigation systems using secondary treatment in all soil classes, including Class IV soils" .anyPerson,
  { n "42.33.c3.filter" [104] .standard
      "the drip irrigation system is equipped with a filtering device capable of filtering particles larger than 100 microns and that meets the manufacturer's requirements" with
    vals := [⟨"particle size the filter must remove", .gt (qty 100 (.other "micron"))⟩] },
  { n "42.33.c3.A.layout" [105] .standard
      "the drainfield consists of a matrix of small-diameter pressurized lines and pressure reducing emitters" with
    vals := [⟨"burial depth of the lines", .ge (qty 6 .inch)⟩, ⟨"emitter spacing", .le (qty 30 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.dripEmitters] },
  n "42.33.c3.A.emitter" [105] .standard
    "the pressure reducing emitter restricts the flow of effluent to a flow rate low enough to ensure equal distribution of effluent throughout the drainfield",
  { n "42.33.c3.B.secondary" [106] .standard
      "the treatment preceding a drip irrigation system treats the wastewater to secondary treatment as described in § 285.32(e)" with
    except := [.fact "the drip irrigation system has been approved by the executive director as a proprietary disposal system without the use of secondary treatment"],
    refs := [e32],
    issues := [.ambiguous "line 104 permits drip irrigation \"using secondary treatment\", while this line and line 109 provide for drip systems approved without secondary treatment"] },
  n "42.33.c3.C.intermittent" [107] .standard
    "when intermittent flushing is used, the system is equipped to flush the contents of the lines back to the pretreatment unit",
  n "42.33.c3.C.continuous" [107] .standard
    "if continuous flushing is used during the pumping cycle, the contents of the lines are returned to the pump tank",
  { n "42.33.c3.D.rates" [108] .permission
      "use pressure reducing emitters in all classes of soils using loading rates specified in § 285.91(1) (Table I)" .anyPerson with
    refs := [tblI] },
  { n "42.33.c3.D.wet" [108] .construction
      "pressure reducing emitters are assumed to wet four square feet of absorptive area per emitter; overlapping areas are counted only once toward absorptive area requirements" with
    vals := [⟨"absorptive area credited per emitter", .eq (qty 4 .sqFoot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.dripEmitters] },
  { n "42.33.c3.D.horizon" [108] .construction
      "the loading rate is based on the most restrictive soil horizon within one foot of the pressure reducing emitter" with
    vals := [⟨"depth considered from the emitter", .le (qty 1 .foot)⟩] },
  { n "42.33.c3.D.rock" [108] .construction "the loading rate is based on Class IV soils" with
    cond := [.cmp "depth of solid rock below the pressure reducing emitter" (.lt (qty 12 .inch))] },
  { n "42.33.c3.E.sep" [109] .standard "soil between the pressure reducing emitter and groundwater and rock" with
    vals := [⟨"soil between the emitter and groundwater", .ge (qty 1 .foot)⟩,
             ⟨"soil between the emitter and solid or fractured rock", .ge (qty 6 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.textDepths, ``TxLaw.Harris.Rules.OnSiteSewage.tableXIII_depths_match_text] },
  { n "42.33.c3.E.sep.nonsec" [109] .standard "soil between the pressure reducing emitter and groundwater and rock" with
    cond := [.fact "proprietary disposal system that does not pretreat to secondary treatment"],
    vals := [⟨"soil between the groundwater and the emitter", .eq (qty 2 .foot)⟩,
             ⟨"soil between solid or fractured rock and the emitter", .eq (qty 1 .foot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.textDepths],
    issues := [.ambiguous "\"there shall be two feet ... and one foot\" states no \"minimum\" as the first sentence does; read as minima"] },
  { n "42.33.c3.F.label" [110] .standard
      "all drip irrigation system devices are either labeled by the manufacturer as suitable for use with domestic sewage, or on the list of approved devices maintained by the executive director according to § 285.32(c)(4)" with
    refs := [r32 (lns 36 49)] },
  { n "42.33.c4.approve" [111] .obligation
      "obtain the executive director's approval of a proprietary disposal system, other than those described in this section, before it may be used" with
    timing := [.priorTo "use of the proprietary disposal system"] },
  { n "42.33.c4.proc" [111] .procedure
      "approve proprietary disposal systems using the procedures established in § 285.32(c)(4)(B)" ed with
    refs := [r32 (lns 38 49)] }
]

/-! ## (d) Nonstandard disposal systems -/

def normsD1 : List Norm := [
  { id := "42.33.d.def", src := s [112], kind := .definition, term := "nonstandard disposal systems",
    act := "all disposal systems not described or defined in subsections (b) and (c) of this section",
    refs := [r33 (lns 7 111)] },
  n "42.33.d.plans" [112] .standard
    "planning materials for nonstandard disposal systems are developed by a professional engineer or professional sanitarian using basic engineering and scientific principles",
  { n "42.33.d.submit" [112] .procedure
      "submit the planning materials for paragraphs (1)-(5) of this subsection to the permitting authority" with
    whom := some pa, refs := [r33 (lns 113 184)] },
  { n "42.33.d.review" [112] .procedure
      "review and either approve or disapprove the planning materials on a case-by-case basis according to § 285.5" pa with
    refs := [s285_5] },
  { n "42.33.d.wiring" [112] .standard
      "electrical wiring for nonstandard disposal systems is installed according to § 285.34(c)" with
    refs := [s285_34c] },
  { n "42.33.d.atc" [112] .obligation "issue an authorization to construct" pa with
    timing := [.upon "approval of the planning materials"] },
  n "42.33.d.limited" [112] .scope
    "approval for a nonstandard disposal system is limited to the specific system described in the planning materials for the specific location",
  { n "42.33.d.both" [112] .standard
      "the systems identified in paragraphs (1)-(5) meet these requirements in addition to the requirements identified for each specific system in this section" with
    refs := [r33 (lns 113 184)] },
  n "42.33.d1.pump" [113] .standard
    "effluent from a low-pressure dosed drainfield is pumped, under low pressure, into a solid wall force main and then into a perforated distribution pipe installed within the drainfield area",
  n "42.33.d1.A.range" [114] .standard
    "the effluent pump in the pump tank is capable of an operating range that assures that effluent is delivered to the most distant point of the perforated piping network, yet not so excessive that blowouts occur",
  n "42.33.d1.B.switch" [115] .standard "a start/stop switch or timer is included in the system to control the dosing pump",
  n "42.33.d1.B.alarm" [115] .standard
    "an audible and visible high water alarm, on an electric circuit separate from the pump, is provided",
  { n "42.33.d1.C.design" [116] .standard
      "pressure dosing systems are installed according to either the design criteria in the North Carolina State University Sea Grant College Publication UNC-S82-03 (1982) or other publications containing criteria or data on pressure dosed systems which are acceptable to the permitting authority" with
    refs := [.ext "North Carolina State University Sea Grant College Publication UNC-S82-03 (1982)"],
    issues := [.gap "the design criteria are in the cited publication, which is not in the corpus",
               .ambiguous "\"UNC-S82-03\" here, \"UNC-SG-82-04\" for mounds in (d)(3): the form of the designation differs (missing \"G\"?)"] },
  { n "42.33.d1.C.override" [116] .construction
      "the sizing parameters of paragraph (1) are required for all low-pressure dosed drainfields and are used in place of the sizing parameters in the North Carolina State University Sea Grant College Publication or other acceptable publications" with
    refs := [r33 (lns 117 123)] },
  { n "42.33.d1.C.size" [117] .standard
      "the low-pressure dosed drainfield area is sized according to the effluent loading rates in § 285.91(1) (Table I) and the wastewater usage rates in § 285.91(3) (Table III)" with
    refs := [tblI, tblIII] },
  { n "42.33.d1.C.ra" [117] .construction
      "the effluent loading rate (Ra) is based on the most restrictive horizon one foot below the bottom of the excavation" with
    refs := [tblI] },
  { n "42.33.d1.C.spacing" [117] .permission "place excavated areas as close as three feet apart, measured center to center" .anyPerson with
    vals := [⟨"spacing of excavations, center to center", .ge (qty 3 .foot)⟩] },
  { n "42.33.d1.C.width" [117] .standard "all low-pressure dosed excavations" with
    vals := [⟨"excavation width", .ge (qty 6 .inch)⟩] },
  { n "42.33.d1.C.deep" (lns 117 120) .standard
      "the length of the excavation is L = A/(w+2), where L = excavation length, A = absorptive area, and w = the width of the excavation for excavations one foot wide or greater, or w = 1 for all excavations less than one foot wide" with
    cond := [.cmp "depth of media in the excavation" (.ge (qty 1 .foot))],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.lpdLength] },
  { n "42.33.d1.C.shallow" (lns 121 123) .standard
      "the length of the excavation is L = A/(w + 2H), where H = the depth of the media in feet, and w = the width of the excavation for excavations one foot wide or greater, or w = 1 for all excavations less than one foot wide" with
    cond := [.cmp "depth of media in the excavation" (.lt (qty 1 .foot))],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.lpdLength, ``TxLaw.Harris.Rules.OnSiteSewage.lpd_formulas_meet] },
  { n "42.33.d1.D.media" [124] .standard
      "each dosing pipe is placed with the drain holes facing down on top of media (pea gravel or media up to two inches measured along the greatest dimension)" with
    vals := [⟨"media under the dosing pipe", .ge (qty 6 .inch)⟩, ⟨"media size", .le (qty 2 .inch)⟩],
    issues := [.differs (r33 [80]) "D425" "repeats line 80 (pumped effluent drainfields) without the caption \"Media.\" and with \"the greatest dimension\" for \"its greatest dimension\"; no difference in rule"] },
  { n "42.33.d1.E.geo" [125] .standard
      "geotextile fabric meeting the criteria in subsection (b)(1)(E) is placed over the media" with refs := [geo] },
  n "42.33.d1.E.backfill" [125] .standard "the excavation is backfilled with Class Ib, II, or III soil",
  { n "42.33.d1.F.sep" [126] .standard "soil below the bottom of a low-pressure dosed excavation" with
    vals := [⟨"soil between the bottom of the excavation and solid or fractured rock", .ge (qty 1 .foot)⟩,
             ⟨"soil between the bottom of the excavation and groundwater", .ge (qty 2 .foot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.textDepths, ``TxLaw.Harris.Rules.OnSiteSewage.tableXIII_depths_match_text] }
]

def normsD2 : List Norm := [
  { id := "42.33.d2.def", src := s [127], kind := .definition, term := "Surface application systems",
    act := "include those systems that spray treated effluent onto the ground" },
  { n "42.33.d2.A.ok" [128] .standard
      "land acceptable for surface application has a flat terrain and is covered with grasses, evergreen shrubs, bushes, trees, or landscaped beds containing mixed vegetation" with
    vals := [⟨"slope", .le (qty 15 .percent)⟩] },
  { n "42.33.d2.A.clear" [128] .standard
      "there is nothing in the surface application area near the sprinkler which would interfere with the uniform application of the effluent" with
    vals := [⟨"clear distance from the sprinkler", .ge (qty 10 .foot)⟩] },
  { n "42.33.d2.A.sloped" [128] .exemption
      "sloped land may be acceptable for surface application if it is properly landscaped and terraced to minimize runoff" with
    cond := [.cmp "slope" (.gt (qty 15 .percent))],
    refs := [.norm "42.33.d2.A.ok"] },
  n "42.33.d2.B.no" [129] .prohibition
    "use for surface application land that is used for growing food, gardens, orchards, or crops that may be used for human consumption, or unseeded bare ground" .anyPerson,
  { n "42.33.d2.C.report" [130] .obligation
      "prepare a technical report for any system using surface application and submit it with the planning materials required in § 285.5(a)"
      (.inferred (.anyOf [.role "professional engineer", .role "professional sanitarian"])) with
    refs := [s285_5, .norm "42.33.d.plans"],
    issues := [.gap "passive: does not say who prepares the report; read as the professional engineer or professional sanitarian who develops the planning materials for nonstandard systems (line 112)"] },
  n "42.33.d2.C.contents" [130] .standard
    "the technical report describes the operation of the entire OSSF system and includes construction drawings, calculations, and the system flow diagram",
  n "42.33.d2.C.aerobic" [130] .permission
    "proprietary aerobic systems may reference the executive director's approval list instead of furnishing construction drawings for the system" (.role "proprietary aerobic system"),
  n "42.33.d2.D.disinfect" [131] .standard "treated effluent is disinfected before surface application",
  n "42.33.d2.D.methods" [131] .standard
    "approved disinfection methods include chlorination, ozonation, ultraviolet radiation, or other method approved by the executive director",
  n "42.33.d2.D.tablet" [131] .standard
    "tablet or other dry chlorinators use calcium hypochlorite properly labeled for wastewater disinfection",
  { n "42.33.d2.D.monitor" [131] .procedure
      "the effectiveness of the disinfection procedure is established by monitoring either the fecal coliform count or total chlorine residual from representative effluent grab samples, as directed in the testing and reporting schedule; the frequency of testing, the type of tests, and the required results are in § 285.91(4) (Table IV)" with
    refs := [tblIV] },
  { n "42.33.d2.D.nsf46" [132] .standard
      "all disinfection devices approved for use in Harris County are listed by the National Sanitation Foundation as having passed ANSI/NSF Standard 46 for effluent disinfection devices" with
    timing := [.from_ (date 2006 10 1)],
    refs := [.ext "ANSI/NSF Standard 46"],
    gloss := "Harris County insertion (Adopted May 5, 2009 - Effective July 1, 2009); \"After October 1, 2006\"" },
  { n "42.33.d2.D.upgrade" [132] .obligation
      "upgrade the disinfection device to one meeting ANSI/NSF Standard 46 upon any upgrade or alteration of a system equipped with a disinfection device after October 1, 2006" with
    timing := [.from_ (date 2006 10 1)],
    refs := [.ext "ANSI/NSF Standard 46"] },
  { n "42.33.d2.F.area" [133] .standard
      "the minimum surface application area is the daily usage rate (Q) from § 285.91(3) (Table III) divided by the allowable surface application rate (Ri, effective loading rate in gallons per square foot per day) in § 285.90(1) (Figure 1) or as approved by the permitting authority" with
    vals := [⟨"surface application rate Ri", .eq (.paramRef "maximum application rate for surface application" fig1)⟩],
    refs := [tblIII, fig1],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.surfaceArea],
    issues := [.gap "Figure 1 (§ 285.90(1)) is a map; its rates are not in the text"] },
  { n "42.33.d2.F.reduce" [134] .permission
      "reduce the minimum application area of a surface application system if designed according to all the requirements in the report Evaluation of Surface Application Rates for Texas OSSF Systems prepared by Clifford B. Fedler PhD, P. E." .anyPerson with
    refs := [.ext "Evaluation of Surface Application Rates for Texas OSSF Systems, Clifford B. Fedler PhD, P. E."],
    issues := [.gap "the reduction depends on the requirements of the cited report, which is not in the corpus"],
    gloss := "Harris County insertion (Adopted May 5, 2009 - Effective July 1, 2009)" },
  n "42.33.d2.G.plan" [135] .standard
    "applications for surface application disposal systems include a landscape plan describing in detail the type of vegetation to be maintained in the disposal area",
  n "42.33.d2.G.existing" [135] .permission
    "apply treated and disinfected effluent upon areas with existing vegetation" (.role "surface application system"),
  { n "42.33.d2.G.bare" [135] .deadline
      "seed or cover with sod any bare ground within the proposed surface application area, so that the vegetation is capable of growth" with
    timing := [.priorTo "system start-up"] },
  n "42.33.d2.H.uniform" [136] .standard
    "distribution pipes, sprinklers, and other application methods or devices provide uniform distribution of treated effluent",
  n "42.33.d2.H.runoff" [136] .standard "the application rate is adjusted so that there is no runoff",
  { n "42.33.d2.I.pressure" [137] .standard "sprinkler inlet pressure" with
    vals := [⟨"maximum inlet pressure", .le (qty 40 .psi)⟩] },
  { n "42.33.d2.I.nozzle" [137] .standard
      "low angle nozzles are used in the sprinklers to keep the spray stream low and reduce aerosols" with
    vals := [⟨"nozzle trajectory", .le (qty 15 .degree)⟩] },
  { n "42.33.d2.I.timer" [137] .standard
      "sprinkler operation is controlled by commercial irrigation timers set to spray between midnight and 5:00 a.m." with
    cond := [.cmp "separation between the property line and the edge of the surface application area" (.lt (qty 20 .foot))],
    timing := [.daily (.clock 0) (.clock 500)],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.sprinklerTimerRequired, ``TxLaw.Harris.Rules.OnSiteSewage.timer_rules_agree] },
  n "42.33.d2.J.overlap" [138] .permission
    "overlap circular spray patterns to cover all irrigated area, including rectangular shapes; the overlapped area is counted only once toward the total application area" .anyPerson,
  n "42.33.d2.J.multi" [138] .recommendation "for large systems, multiple sprinkler heads are preferred to single gun delivery systems",
  { n "42.33.d2.K.timer" [140] .standard
      "storage in the pump tank of a system controlled by a commercial irrigation timer and required to spray between midnight and 5:00 a.m." with
    vals := [⟨"storage between the alarm-on level and the pump-on level", .ge (qty 1 .day)⟩,
             ⟨"storage volume between the alarm-on level and the inlet to the pump tank, as a share of daily flow", .eq (.frac 1 3 .dimensionless)⟩] },
  { n "42.33.d2.K.notimer" [141] .standard
      "dosing and storage of a system not controlled by a commercial irrigation timer" with
    vals := [⟨"minimum dosing volume", .ge (.times ⟨5, 1⟩ (.var "daily flow"))⟩,
             ⟨"storage volume between the alarm-on level and the inlet to the pump tank, as a share of daily flow", .eq (.frac 1 3 .dimensionless)⟩] },
  { n "42.33.d2.K.tank" [142] .standard "pump tank construction and installation is according to § 285.34(b)" with
    refs := [s285_34b] },
  n "42.33.d2.L.below" [143] .standard "distribution piping is installed below the ground surface",
  n "42.33.d2.L.hose" [143] .prohibition "connect hose bibs to the distribution piping outside the pump tank" .anyPerson,
  n "42.33.d2.L.port" [143] .standard "an unthreaded sampling port is provided in the treated effluent line in the pump tank",
  { n "42.33.d2.M.purple" [144] .standard
      "all new distribution piping, fittings, valve box covers, and sprinkler tops are permanently colored purple to identify the system as a reclaimed water system according to Chapter 210 of this title (Use of Reclaimed Water)" with
    timing := [.after (qty 365 .day) "the effective date of these rules"],
    refs := [.ext "30 TAC Chapter 210 (Use of Reclaimed Water)"],
    issues := [.dangling "Chapter 210 of this title is not part of the county code or the corpus",
               .ambiguous "\"the effective date of these rules\" is not identified (the state rule, the 2008 adoption or the 2009 order)"] }
]

def normsD3 : List Norm := [
  { id := "42.33.d3.def", src := s [145], kind := .definition, term := "Mound drainfield",
    act := "an absorptive drainfield constructed above the native soil surface, consisting of a distribution area installed within fill material placed on the native soil surface; the required area of the fill material is a function of the texture of the native soil surface, the depth of the native soil, basal area sizing considerations, and sideslope requirements" },
  { n "42.33.d3.nc" [145] .record
      "a description of mound construction, and construction requirements not addressed in this section, can be found in the North Carolina State University Sea Grant College Publication UNC-SG-82-04 (1982)" with
    refs := [.ext "North Carolina State University Sea Grant College Publication UNC-SG-82-04 (1982)"],
    issues := [.gap "whether the publication's construction requirements bind is not said; it is not in the corpus"] },
  { n "42.33.d3.A.native" [146] .standard "a mound drainfield is only installed where there is native soil" with
    vals := [⟨"native soil depth", .ge (qty 1 .foot)⟩] },
  { n "42.33.d3.A.less" [146] .power
      "approve installation on sites with less than one foot of native soil on a case-by-case basis" pa with
    refs := [.norm "42.33.d3.A.native"] },
  n "42.33.d3.B.contour" [147] .standard
    "mounds and mound distribution systems are constructed with the longest dimension parallel to the contour of the site",
  n "42.33.d3.C.chapter" [148] .standard
    "soil classification, loading rates (R(a)), and wastewater usage rates (Q) are all obtained from this chapter",
  { n "42.33.d3.D.depth" [149] .standard
      "soil material (with less than 30% gravel), including both the fill and the native soil, lies between the bottom of the media and a restrictive horizon or groundwater" with
    vals := [⟨"soil depth to the restrictive horizon", .ge (dec 15 1 .foot)⟩,
             ⟨"soil depth to groundwater", .ge (qty 2 .foot)⟩,
             ⟨"gravel content of the soil material", .lt (qty 30 .percent)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.textDepths, ``TxLaw.Harris.Rules.OnSiteSewage.tableXIII_depths_match_text] },
  { id := "42.33.d3.E.area", src := s [150], kind := .definition, term := "distribution area",
    act := "the interface area between the media containing the distribution piping and the fill material or the native soil, if applicable" },
  { id := "42.33.d3.E.length", src := s [150], kind := .definition, term := "distribution length",
    act := "the dimension parallel with the contour, equivalent to the length of the distribution media, which also runs parallel with the contour" },
  { n "42.33.d3.E.lines" [150] .standard
      "the distribution lines within the distribution media extend to within 12 inches of the end of the distribution media" with
    vals := [⟨"distance from the end of the line to the end of the media", .le (qty 12 .inch)⟩],
    issues := [.typo "printed \"must extend to 12 inches of the end\": read as to within 12 inches"] },
  { id := "42.33.d3.E.width", src := s [150], kind := .definition, term := "distribution width",
    act := "the distribution area divided by the distribution length" },
  { n "42.33.d3.F.Ad" (lns 151 154) .standard
      "the minimum required distribution area of the mound is A(d) = Q/R(a), where A(d) = minimum required distribution absorptive area in square feet, Q = design wastewater usage rate in gallons per day, and R(a) = the most restrictive application rate between the fill material or the soil surface if the soil surface is within four inches of the bottom of the distribution media (gallons per square foot per day)" with
    vals := [⟨"soil surface within this distance of the bottom of the distribution media counts", .le (qty 4 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.absorptiveArea] },
  n "42.33.d3.G.continuous" [155, 156] .construction
    "if the distribution area consists of a continuous six-inch layer of media over the fill, the area credited toward the minimum required distribution area is the bottom interface area between the media and the soil beneath the media",
  { n "42.33.d3.G.rows" [157] .construction
      "if the distribution area consists of rows of media and distribution piping, the credited area can be calculated using the formulas in paragraph (1)(C)(i)(I) or (II) of this subsection, depending on the depth of the media" with
    refs := [r33 (lns 118 123)] },
  { n "42.33.d3.H.ratio7" [158] .standard "the length to width ratio of the distribution area" with
    cond := [.cmp "slope" (.gt (qty 2 .percent)),
             .fact "solid bedrock, saturated zones, or class IV horizons within two feet of the native soil surface"],
    vals := [⟨"length to width ratio of the distribution area", .ge (.ratio (qty 7 .dimensionless) (qty 1 .dimensionless))⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.moundMinRatio] },
  { n "42.33.d3.H.ratio4" [158] .standard "the length to width ratio of the distribution area" with
    cond := [.cmp "slope" (.gt (qty 2 .percent)),
             .fact "no solid bedrock, saturated zones, or class IV horizons within two feet of the native soil surface"],
    vals := [⟨"length to width ratio of the distribution area", .ge (.ratio (qty 4 .dimensionless) (qty 1 .dimensionless))⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.moundMinRatio] },
  { n "42.33.d3.H.none" [158] .exemption "no length to width ratio is required" with
    cond := [.cmp "slope" (.le (qty 2 .percent))],
    refs := [.norm "42.33.d3.H.ratio7", .norm "42.33.d3.H.ratio4"],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.moundMinRatio] },
  n "42.33.d3.I.dose" [159] .standard
    "effluent is pressure dosed into the distribution piping to ensure equal distribution and to control application rates",
  { n "42.33.d3.J.lines" [160] .standard "dosing lines in a continuous layer of media" with
    vals := [⟨"spacing of dosing lines", .le (qty 3 .foot)⟩] },
  { n "42.33.d3.J.rows" [160] .permission "place rows of media as close as three feet apart, measured edge to edge" .anyPerson with
    vals := [⟨"spacing of rows, edge to edge", .ge (qty 3 .foot)⟩] },
  { n "42.33.d3.K.holes" [161] .standard "dosing holes" with
    vals := [⟨"spacing of dosing holes", .le (qty 3 .foot)⟩] },
  { id := "42.33.d3.L.basal", src := s [162], kind := .definition, term := "basal area",
    act := "the interface area between the native soil surface and the fill material" },
  { n "42.33.d3.L.Ab" (lns 162 165) .standard
      "the minimum required basal area of the mound is A(b) = Q/R(a), where A(b) = minimum required basal absorptive area in square feet, Q = design wastewater usage rate in gallons per day, and R(a) = application rate of the native soil surface in gallons per square foot per day" with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.absorptiveArea] },
  { n "42.33.d3.L.slope" [166] .construction
      "on sites with greater than 2% slope, the area credited toward the required minimum basal area is the length of the distribution system multiplied by the distance from the upslope edge of the distribution system to the downslope toe of the mound" with
    cond := [.cmp "slope" (.gt (qty 2 .percent))] },
  { n "42.33.d3.L.flat" [167] .construction
      "on sites with 2% slopes or less, the area credited toward the minimum required basal area includes all areas below the distribution system as well as the side slope area on all side slope areas greater than six inches deep" with
    cond := [.cmp "slope" (.le (qty 2 .percent))],
    vals := [⟨"depth of side slope areas credited", .gt (qty 6 .inch)⟩] },
  { n "42.33.d3.M.slope" [168] .standard "mounds are only installed on sites below a maximum slope" with
    vals := [⟨"site slope", .lt (qty 10 .percent)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.moundAllowed] },
  n "42.33.d3.N.toe" [169] .construction "the toe of the mound is considered the edge of the soil absorption system",
  { n "42.33.d3.O.side" [170] .standard "the side slopes of the mound are no steeper than three to one" with
    vals := [⟨"side slope, horizontal to vertical (no steeper than)", .ge (.ratio (qty 3 (.item "horizontal")) (qty 1 (.item "vertical")))⟩] },
  { n "42.33.d3.P.cover" [171] .standard
      "there is backfill over the distribution media and the mound is crowned to shed water" with
    vals := [⟨"backfill over the distribution media", .ge (qty 6 .inch)⟩] }
]

def normsD4 : List Norm := [
  { n "42.33.d4.where" [172] .permission
      "construct soil substitution drainfields in Class Ia soils, highly permeable fractured rock, highly permeable fissured rock, or Class II and III soils with greater than 30% gravel" .anyPerson with
    vals := [⟨"gravel content of Class II and III soils", .gt (qty 30 .percent)⟩] },
  { n "42.33.d4.A.noIV" [173] .prohibition
      "use a soil substitution drainfield in Class IV soils or Class IV soils with greater than 30% gravel" .anyPerson with
    issues := [.ambiguous "\"Class IV soils or Class IV soils with greater than 30% gravel\" is redundant; the second may be meant to be another class"] },
  n "42.33.d4.A.subst" [173] .prohibition
    "use Class III or IV soil as the substituted soil in a soil substitution drainfield" .anyPerson,
  { n "42.33.d4.A.gw" [173] .standard "substituted soil lies between the bottom of the media and groundwater" with
    vals := [⟨"substituted soil between the media and groundwater", .ge (qty 2 .foot)⟩] },
  { n "42.33.d4.B.buffer" [174] .standard
      "a soil substitution drainfield is constructed similar to a standard absorptive drainfield, except that a Class Ib or Class II soil buffer is placed below and on all sides of the drainfield excavation, extending at least to the top of the media" with
    vals := [⟨"buffer thickness", .ge (qty 2 .foot)⟩],
    refs := [r33 (lns 8 62)] },
  n "42.33.d4.B.credit" [174] .construction
    "the two-foot buffer area along the sides of the excavation is not credited as bottom area in calculating absorptive area; the interface between the media and the substituted soil is credited as absorptive area",
  n "42.33.d4.C.compact" [175] .standard
    "soil substitution drainfields are designed to address soil compaction to prevent unlevel disposal",
  n "42.33.d4.C.lpd" [175] .recommendation "low-pressure dosing should be used for effluent distribution in soil substitution drainfields",
  { n "42.33.d4.C.edge" [175] .construction
      "the edge of the substituted soil is considered the edge of the soil absorption drainfield in determining the separation distances listed in § 285.91(10) (Table X)" with
    refs := [tblX] },
  { n "42.33.d4.D.Ia" [176] .purpose
      "Class Ia soils do not provide adequate treatment of wastewater through soil contact; a soil substitution drainfield may be constructed in them to provide adequate soil for treatment" with
    refs := [.norm "42.33.d4.where"] },
  { n "42.33.d4.D.size" [176] .standard
      "in Class Ia soils, absorptive area sizing is based on the textural class of the substituted soil and follows the formulas in subsection (b)(1)(A)(vii)(I)" with
    refs := [r33 (lns 27 30)] },
  { n "42.33.d4.E.rock" [177] .purpose
      "highly permeable fractured and fissured rock containing soil in the fractures and fissures does not provide adequate treatment of wastewater through soil contact; a soil substitution drainfield can be constructed in it to provide adequate soil for treatment" with
    refs := [.norm "42.33.d4.where"] },
  { n "42.33.d4.E.size" [177] .standard
      "in fractured and fissured rock, absorptive area sizing is based on the most restrictive textural class between the native soil residing in the fractures or fissures and the substituted soil, and follows the formulas in subsection (b)(1)(A)(vii)(I)" with
    refs := [r33 (lns 27 30)] },
  { n "42.33.d4.F.gravel" [178] .purpose
      "Class II and III soils with greater than 30% gravel do not provide adequate treatment of wastewater through soil contact; a soil substitution drainfield can be constructed in them to provide adequate soil for treatment" with
    refs := [.norm "42.33.d4.where"] },
  { n "42.33.d4.F.size" [178] .standard
      "in Class II or III soils with greater than 30% gravel, absorptive area sizing is based on the most restrictive textural class between the non-gravel portion of the native soil and the substituted soil, and follows the formulas in subsection (b)(1)(A)(vii)(I)" with
    refs := [r33 (lns 27 30)] },
  { n "42.33.d5.where" [179] .permission
      "construct subsurface drainfields following secondary treatment and disinfection in Class Ia soils, fractured rock, fissured rock, or other conditions where insufficient soil depth would allow septic tank effluent to reach fractured or fissured rock" .anyPerson with
    cond := [.ref (r33 (lns 180 184))] },
  { n "42.33.d5.A.Ia" [181] .standard
      "the disposal area sizing is based on the application rate for Class Ib soil, and some form of pressure distribution is used for effluent disposal" with
    cond := [.fact "the unsuitable feature is Class Ia soil"], refs := [tblI] },
  { n "42.33.d5.A.rock" [182] .recommendation "the system sizing should be based on the application rate for Class III soil" with
    cond := [.fact "the unsuitable feature is fractured or fissured rock"], refs := [tblI],
    issues := [.ambiguous "\"should\" here, where the Class Ia clause before it says \"shall\""] },
  { n "42.33.d5.A.rock.press" [182] .standard
      "some form of pressure distribution system is used for effluent disposal" with
    cond := [.fact "the unsuitable feature is fractured or fissured rock"] },
  { n "42.33.d5.B.disinfect" [183] .standard
      "treated effluent is disinfected as indicated in § 285.32(e) before discharging into the drainfield" with
    refs := [e32],
    issues := [.dangling "§ 285.32(e) sets effluent quality criteria and says nothing about disinfection"] },
  { n "42.33.d5.C.other" [184] .scope
      "the affidavit, maintenance, and testing and reporting requirements of § 285.3(b)(3) and § 285.7(a) and (d) apply to drainfields following secondary treatment and disinfection" with
    refs := [s285_3, s285_7] },
  { n "42.33.d6.submit" [185] .procedure
      "submit the planning materials for all non-standard disposal systems not described in paragraphs (1)-(5) to the executive director for review according to § 285.5(b)(2), before the systems can be installed" with
    whom := some ed,
    timing := [.priorTo "installation of the systems"],
    refs := [s285_5],
    issues := [.ambiguous "paragraphs (1)-(5) go to the permitting authority (line 112); these go to the executive director"] },
  { n "42.33.d6.ditch" [186] .permission
      "direct discharge to the roadside ditch or storm sewer" (.role "certain systems") with
    cond := [.ref (.ext "TPDES General Permit No. TXG5300000")],
    refs := [.ext "TPDES General Permit No. TXG5300000"],
    issues := [.gap "\"Certain systems\" are not identified; the conditions are in the cited general permit, which is not in the corpus"],
    gloss := "Harris County insertion (Adopted May 5, 2009 - Effective July 1, 2009)" },
  n "42.33.d6.ditch.review" [186] .procedure
      "each design for a system discharging to a roadside ditch or storm sewer is reviewed by the TCEQ staff as well as Harris County" (.outside "TCEQ staff"),
  { n "42.33.d6.ditch.moa" [186] .obligation
      "follow all provisions of the Memorandum of Agreement between Harris County and the TCEQ as approved by Commissioners Court on 25 May 2004" with
    refs := [.ext "Memorandum of Agreement between Harris County and the TCEQ, approved by Commissioners Court on 25 May 2004"],
    issues := [.gap "the Memorandum of Agreement is not in the corpus"] }
]

def norms : List Norm := normsA ++ normsB1 ++ normsB2 ++ normsC ++ normsD1 ++ normsD2 ++ normsD3 ++ normsD4

def sameAs : List SameAs := []

def asides : List Aside := [
  { src := s [1], kind := .caption, gloss := "General requirements." },
  { src := s [84], kind := .caption, gloss := "Proprietary disposal systems." },
  { src := s [139], kind := .caption, gloss := "Effluent storage and pumping requirements." },
  { src := s [180], kind := .caption, gloss := "Drainfield sizing." },
  { src := s [187], kind := .history, gloss := "(Ord. of 5-5-2009, § 285.33)" },
  { src := s [188, 189], kind := .history, gloss := "Adopted August 20, 2008; Effective September 11, 2008" }
]

def shard : Shard := { id := "S37b", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S37b
