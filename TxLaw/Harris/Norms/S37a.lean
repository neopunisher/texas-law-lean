import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.OnSiteSewage

/-!
# Norms of shard S37a

Chapter 42, Subchapter 42B, the county's on-site sewage facility (OSSF)
order (Ord. of 5-5-2009): § 285.32 Criteria for Sewage Treatment Systems
(the § 285.33 half of shard S37 is `TxLaw.Harris.Norms.S37b`), formalized as
`TxLaw.Harris.Norm.Norm`s following `data/harris/norms/BRIEF.md`.

"Of this title" references to §§ 285.x are read as the county's adopted copy
of those sections in Chapter 42; "§ 285.91(n)" is read by the order of the
§ 285.91 list (so § 285.91(2) is Table II, § 285.91(11) Table XI), as the
`OnSiteSewage` rules block does; "§ 285.90(n)" is Figure n.

Findings recorded as `issues`:
* (b)(1)(C)(i) repeats "the tank volume is located in the first compartment.
  Baffles shall be constructed the full width and height of" (a garble).
* (b)(1)(C) requires "two or three compartments" but (C)(ii) provides for four
  or more tanks in series.
* (b)(1)(D) "removal watertight caps" (removable); (b)(1)(E) "shall verity"
  (verify); the Harris insertion cites "IAMPO PS 1-93" for "IAPMO".
* (b)(1)(E) refers to "subparagraph (E) of this paragraph" from inside (E);
  "within 30 days of the effective date of this section" does not say which
  effective date (the state rule, the 2008 adoption or the 2009 order).
* (b)(2)(C) prints the formula as "Q/1 .2".
* (c) "This subsection does not apply to proprietary septic tanks described in
  subsection (b)(1)" although (b)(1) describes no proprietary septic tanks;
  (c)(1) says leak testing "shall be performed" per (b)(1)(H), which makes
  leak testing discretionary.
* (c)(4) "100 milligram per liger" (liter) and "between 010 mg/l and 350 mg/l".
* (c)(4)(B) repeats the replacement-at-manufacturer's-expense sentence twice.
* The Harris insertion in (c) requires approval "by the TCEQ and NSF" and then
  speaks of "approval by the TCEQ and/or NSF".
* (d) cites "§ 285.34(c)(4)", but § 285.34(c) has no paragraphs.
* (e)'s CBOD caption is split across two lines; it applies to "proprietary
  treatment systems tested after 1996", without saying tested how.
* Dates: the provision ends "(Ord. of 5-5-2009 ...)" and "Adopted August 20,
  2008 / Effective September 11, 2008", while the Harris insertions are
  tagged "Adopted May 5, 2009 - Effective July 1, 2009".
-/

namespace TxLaw.Harris.Norms.S37a

open TxLaw TxLaw.Rules TxLaw.Harris.Norm

/-- The provisions of shard S37a: the first item of
`python3 -I tools/harris_shards.py . lean S37`. -/
def items : List (Nat × String) := [
  (42, "Section_285.32_Criteria_For_Sewage_Treatment_Systems")]

/-! ## Helpers -/

def s32name : String := "Section_285.32_Criteria_For_Sewage_Treatment_Systems"
def s33name : String := "Section_285.33_Criteria_For_Effluent_Disposal_Systems"
def s (l : List Nat) : Src := src 42 s32name l
def r32 (l : List Nat) : Ref := .county 42 s32name l
def r33 (l : List Nat) : Ref := .county 42 s33name l
def tblII : Ref := .county 42 "Table_II_Septic_Tank_Minimum_Liquid_Capacity"
def tblXI : Ref := .county 42 "TABLE_XI_INTERMITTENT_SAND_FILTER_MEDIA_SPECIFICATIONS_(ASTM_C-33)"
def fig6 : Ref := .county 42 "30_TAC_Section_285.90(6)"
def fig7 : Ref := .county 42 "30_TAC_Section_285.90(7)" [1]
def fig8 : Ref := .county 42 "30_TAC_Section_285.90(7)" [2]
def fig9 : Ref := .county 42 "30_TAC_Section_285.90(7)" [3]
def s285_5 : Ref := .county 42 "Section_285.5_Submittal_Requirements_For_Planning_Materials"
def s285_7 : Ref := .county 42 "Section_285.7_Maintenance_Requirements"
def s285_34c : Ref := .county 42 "Section_285.34_Other_Requirements" [6]

def ed : Party := .official "executive director"
def pa : Party := .official "permitting authority"
def mfr : Party := .role "manufacturer"
def designer : Party := .role "designer"
def third : Party := .role "independent third party"

def mgl : UoM := .other "mg/l"

/-- A norm from the given lines of § 285.32. -/
def n (id : String) (l : List Nat) (k : Kind) (act : String) (who : Party := .unspecified) : Norm :=
  { id := id, src := s l, kind := k, act := act, who := who }

def nsf40 : Ref := .ext "NSF Standard 40 (1999)"
def certPol : Ref := .ext "Certification Policies for Wastewater Treatment Devices (1997)"

/-! ## (a) Pipe from building to treatment system -/

def normsA : List Norm := [
  { n "42.32.a.material" [1] .standard
      "the pipe from the sewer stub out to the treatment system is constructed of cast iron, ductile iron, polyvinyl chloride (PVC) Schedule 40, standard dimension ratio (SDR) 26, or other material approved by the executive director" with
    refs := [.ext "PVC Schedule 40", .ext "SDR 26"] },
  n "42.32.a.watertight" [2] .standard "the pipe is watertight",
  { n "42.32.a.slope" [3] .standard "the pipe slopes" with
    vals := [⟨"fall per foot of pipe", .ge (.frac 1 8 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.sewerSlopeOk] },
  n "42.32.a.shallow" [4] .recommendation "the sewer stub out should be as shallow as possible to facilitate gravity flow",
  n "42.32.a.cleanout" [5] .standard "a two-way cleanout plug is provided between the sewer stub out and the treatment tank",
  { n "42.32.a.fittings" [5] .standard
      "only sanitary type fittings constructed of PVC Schedule 40 or SDR 26 are used on the section of the sewer between the sewer stub out and the treatment tank" with
    refs := [.ext "PVC Schedule 40", .ext "SDR 26"] },
  { n "42.32.a.cleanout.more" [5] .standard
      "an additional cleanout plug is provided every 50 feet on long runs of pipe and within five feet of 90 degree bends" with
    vals := [⟨"spacing of additional cleanout plugs on long runs", .le (qty 50 .foot)⟩,
             ⟨"distance of a cleanout plug from a 90 degree bend", .le (qty 5 .foot)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.sewerPipeOk],
    issues := [.ambiguous "\"long runs of pipe\" is not defined: read as any run, every 50 feet"] },
  n "42.32.a.cleanout.single" [6] .standard "additional cleanout plugs are of the single sanitary type",
  { n "42.32.a.diameter" [7] .standard "the pipe has a minimum inside diameter" with
    vals := [⟨"inside diameter", .ge (qty 3 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.sewerPipeOk] },
  { n "42.32.a.common" [8] .standard
      "all sewer lines have a common connection prior to entering the main tank battery" with
    cond := [.fact "the structure has more than one sewer stub-out, or other such instances"],
    gloss := "Harris County insertion, tagged \"Adopted May 5, 2009 - Effective July 1, 2009\" in mid-line" }
]

/-! ## (b)(1) Septic tanks -/

def normsB1 : List Norm := [
  { n "42.32.b1.volume" [8] .standard
      "a septic tank's liquid volume, measured from the bottom of the outlet, is not less than established in § 285.91(2) (Table II)" with
    vals := [⟨"liquid volume", .ge (.paramRef "septic tank minimum liquid capacity" tblII)⟩],
    refs := [tblII],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.tankVolume, ``TxLaw.Harris.Rules.OnSiteSewage.tankVolume_min] },
  { n "42.32.b1.depth" [8] .standard "the liquid depth of a septic tank" with
    vals := [⟨"liquid depth", .ge (qty 30 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.tankShapeOk] },
  { n "42.32.b1.flowline" [9] .standard
      "the flowline of the tank's inlet device in the first compartment of a two-compartment tank, or in the first tank in a series of tanks, is higher than the flowline of the outlet device" with
    vals := [⟨"inlet flowline above outlet flowline", .ge (qty 3 .inch)⟩],
    refs := [fig6, fig7],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.tankShapeOk],
    gloss := "for a configuration of the tank and devices the text refers to § 285.90(6) and (7) (Figures 6 and 7, drawings not in the text)" },
  n "42.32.b1.inlet" [9] .standard
    "the inlet devices are \"T\" branch fittings, constructed baffles, or other structures or fittings approved by the executive director",
  n "42.32.b1.outlet" [9] .standard
    "the outlet devices use a \"T\" unless an executive director approved fitting is installed on the outlet",
  { n "42.32.b1.devices" [9] .standard
      "all inlet and outlet devices are installed water tight to the septic tank walls and have a minimum diameter" with
    vals := [⟨"inlet and outlet device diameter", .ge (qty 3 .inch)⟩] },
  { n "42.32.b1.nsf46" [10] .standard
      "any outlet device other than a \"T\", such as an effluent filter, is listed under ANSI/NSF Standard 46" with
    refs := [.ext "ANSI/NSF Standard 46"],
    gloss := "Harris County insertion (Adopted May 5, 2009 - Effective July 1, 2009)" },
  { n "42.32.b1.compartments" [11] .standard
      "all septic tanks are divided into two or three compartments by the use of baffles or by connecting two or more tanks in a series" with
    vals := [⟨"compartments", .between (qty 2 .count) (qty 3 .count)⟩],
    issues := [.ambiguous "\"two or three compartments\" conflicts in form with (C)(ii), which provides for four or more tanks in series; read as: baffles give two or three compartments, series tanks two or more"] },
  { n "42.32.b1.baffle.place" [11] .standard
      "in a baffled tank, the baffle is located so that one half to two thirds of the total tank volume is in the first compartment" with
    vals := [⟨"share of total tank volume in the first compartment", .between (.frac 1 2 .count) (.frac 2 3 .count)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.baffleOk] },
  { n "42.32.b1.baffle.size" [11] .standard
      "baffles are constructed the full width and height of the tank with a gap between the top of the baffle and the tank top" with
    issues := [.typo "the text repeats \"the tank volume is located in the first compartment. Baffles shall be constructed the full width and height of\" before \"the tank with a gap\""] },
  { n "42.32.b1.baffle.opening" [11] .standard
      "the baffle has an opening located below the liquid level of the tank at a depth between 25% and 50% of the liquid level" with
    vals := [⟨"depth of the baffle opening, as a share of the liquid level", .between (qty 25 .percent) (qty 50 .percent)⟩],
    refs := [fig6] },
  n "42.32.b1.baffle.slot" [11] .permission "the baffle opening may be a slot or hole",
  n "42.32.b1.baffle.t" [11] .standard
    "if a \"T\" is fitted to the slot or hole, the inlet to the fitting is at the depth stated in this paragraph (25% to 50% of the liquid level)",
  n "42.32.b1.baffle.steel" [11] .standard "any metal structures, fittings, or fastenings of baffled tanks are stainless steel",
  { n "42.32.b1.series" [12] .standard
      "two or more tanks are arranged in a series to attain the required liquid volume" with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.seriesOk] },
  { n "42.32.b1.series.two" [12] .standard "the first tank in a two-tank system contains at least one-half the required volume" with
    vals := [⟨"first tank's share of the required volume", .ge (.frac 1 2 .count)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.seriesOk] },
  { n "42.32.b1.series.three" [12] .standard
      "the first tank in a three-tank system contains at least one-third of the total required volume, but no less than 500 gallons" with
    vals := [⟨"first tank's share of the total required volume", .ge (.frac 1 3 .count)⟩,
             ⟨"first tank volume", .ge (qty 500 .gallon)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.seriesOk, ``TxLaw.Harris.Rules.OnSiteSewage.three_tank_floor_meets_baffle_ceiling] },
  { n "42.32.b1.series.four" [12] .standard
      "in a four or more tank system the first tank contains no less than 500 gallons and the last tank no more than one third of the total required volume" with
    vals := [⟨"first tank volume", .ge (qty 500 .gallon)⟩,
             ⟨"last tank's share of the total required volume", .le (.frac 1 3 .count)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.seriesOk, ``TxLaw.Harris.Rules.OnSiteSewage.four_tanks_weaker_first],
    issues := [.gap "with four or more tanks the first tank need not hold any share of the required volume, only 500 gallons, so it can hold less than with three tanks (four_tanks_weaker_first)"] },
  n "42.32.b1.series.elev" [12] .permission
    "interconnecting inlet and outlet devices may be installed at the same elevation for multiple tank installations",
  n "42.32.b1.ports" [13] .standard
    "all septic tanks have inspection or cleanout ports located on the tank top over the inlet and outlet devices",
  n "42.32.b1.ports.offset" [13] .standard "each inspection or cleanout port is offset to allow for pumping of the tank",
  { n "42.32.b1.ports.size" [13] .permission
      "the ports may be configured in any manner as long as the smallest dimension of the opening is at least 12 inches and the opening is large enough to provide for maintenance and for equipment removal" with
    vals := [⟨"smallest dimension of the port opening", .ge (qty 12 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.riserOk] },
  { n "42.32.b1.risers" [13] .standard "septic tanks have risers over the port openings" with
    cond := [.cmp "depth the tank is buried below the ground surface" (.gt (qty 12 .inch))],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.riserOk] },
  { n "42.32.b1.risers.top" [13] .standard "the risers extend from the tank surface to near the ground" with
    vals := [⟨"riser top below the ground", .le (qty 6 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.riserOk] },
  n "42.32.b1.risers.seal" [13] .standard "the risers are sealed to the tank",
  n "42.32.b1.risers.dia" [13] .standard
    "the risers have inside diameters equal to or larger than the inspection or cleanout ports",
  { n "42.32.b1.risers.caps" [13] .standard
      "the risers are fitted with removable watertight caps and prevent unauthorized access" with
    issues := [.typo "\"removal watertight caps\": read as removable"] },
  n "42.32.b1.sturdy" [14] .standard "the septic tank is of sturdy, water-tight construction",
  n "42.32.b1.joints" [14] .standard
    "the tank is designed and constructed so that all joints, seams, component parts, and fittings prevent groundwater from entering the tank and prevent wastewater from exiting the tank, except through designed inlet and outlet openings",
  n "42.32.b1.materials" [14] .standard
    "materials used are steel-reinforced poured-in-place concrete, steel-reinforced precast concrete, fiberglass, reinforced plastic polyethylene, or other materials approved by the executive director",
  n "42.32.b1.nometal" [14] .prohibition "use metal septic tanks" .anyPerson,
  n "42.32.b1.buckling" [14] .standard
    "the septic tank is structurally designed to resist buckling from internal hydraulic loading and exterior loading caused by earth fill and additional surface loads",
  n "42.32.b1.defects" [14] .prohibition "use tanks exhibiting deflections, leaks, or structural defects" .anyPerson,
  { n "42.32.b1.sweat" [14] .exemption "sweating at construction joints is acceptable on concrete tanks" with
    refs := [.norm "42.32.b1.sturdy", .norm "42.32.b1.joints"] },
  { n "42.32.b1.precast.astm" [14] .standard
      "in addition to the general requirements of subparagraph (E), precast concrete tanks conform to the Materials and Manufacture Section and the Structural Design Requirements Section of ASTM C 1227, Standard Specification for Precast Concrete Septic Tanks (2000), or to any other standards approved by the executive director" with
    refs := [.ext "American Society for Testing and Materials (ASTM) Designation: C 1227, Standard Specification for Precast Concrete Septic Tanks (2000)"],
    issues := [.ambiguous "\"subparagraph (E) of this paragraph\" is the subparagraph (design and construction materials) in which the sentence itself appears; read as the general requirements before \"Precast concrete tanks\""] },
  { n "42.32.b1.precast.verify" [14] .obligation
      "verify in writing that the manufacturer is in compliance with ASTM Standard C 1227" (.role "professional engineer") with
    refs := [.ext "ASTM Standard C 1227"],
    issues := [.typo "\"shall verity in writing\": read as verify"] },
  { n "42.32.b1.precast.submit" [14] .obligation
      "submit the professional engineer's verification to the permitting authority" mfr with
    whom := some pa },
  { n "42.32.b1.precast.new" [14] .deadline
      "complete a new verification, if the verification has not been previously submitted or accepted by the permitting authority" (.inferred (.role "professional engineer")) with
    timing := [.within (qty 30 .day) "the effective date of this section"],
    issues := [.gap "passive: does not say who completes the new verification; the professional engineer, who makes the verification under the sentence before, is read as the actor, though the duty to obtain it may fall on the manufacturer, who submits it",
               .ambiguous "\"the effective date of this section\" may be the state rule's, the county adoption of August 20, 2008 (effective September 11, 2008), or the Order of 5-5-2009 (effective July 1, 2009)"] },
  n "42.32.b1.frp.function" [15] .standard
    "fiberglass and plastic polyethylene tanks are fabricated to perform their intended function when installed",
  n "42.32.b1.frp.robust" [15] .standard
    "fiberglass and plastic polyethylene tanks are not adversely affected by normal vibration, shock, climate conditions, nor typical household chemicals",
  n "42.32.b1.frp.edges" [15] .standard
    "fiberglass and plastic polyethylene tanks are free of rough or sharp edges that would interfere with installation or service of the tank",
  n "42.32.b1.frp.collapse" [16] .standard
    "full or empty tanks do not collapse or rupture when subjected to earth and hydrostatic pressures",
  n "42.32.b1.pip.sound" [17] .standard "poured-in-place concrete tanks are structurally sound and water-tight",
  n "42.32.b1.pip.pe" [17] .standard "a poured-in-place concrete tank is designed by a professional engineer",
  n "42.32.b1.mark" [18] .standard
    "all precast or prefabricated tanks are clearly and permanently marked, tagged, or stamped with the manufacturer's name, address, and tank capacity",
  n "42.32.b1.mark.place" [18] .standard "the identification is near the level of the outlet and clearly visible",
  n "42.32.b1.mark.flow" [18] .standard
    "the direction of flow into and out of the tank is indicated by arrows or other identification, clearly marked at the inlet and outlet",
  { n "42.32.b1.hc.list" [19] .prohibition
      "use on systems installed under these rules septic and pump tanks that do not appear on the Harris County list of approved tanks" .anyPerson with
    refs := [.ext "Harris County list of approved tanks"],
    gloss := "Harris County insertion; \"The following additional standards apply\" introduces lines 19-22" },
  { n "42.32.b1.hc.concrete" [19] .obligation
      "demonstrate, through the submittal of drawings and specifications, that the tanks meet the structural portion of ASTM C1227" (.role "concrete tank manufacturer") with
    refs := [.ext "ASTM C1227"],
    gloss := "Harris County insertion (Adopted May 5, 2009 - Effective July 1, 2009)" },
  n "42.32.b1.hc.seal" [19] .standard "the concrete tank drawings are sealed by a Professional Engineer",
  { n "42.32.b1.hc.inspect" [19] .power
      "inspect concrete tanks and verify their compliance with the standard (ASTM C1227)" (.inferred .countyEngineer) with
    issues := [.gap "the tanks \"are subject to inspection and verification\" without saying by whom; the County Engineer, who may randomly inspect tank products under line 22, is read as the actor"] },
  { n "42.32.b1.hc.frp" [20] .standard
      "glass fiber reinforced polyester tanks meet the applicable provisions of ASTM D4021-81 and IAPMO PS 1-93 Section 5.3" with
    refs := [.ext "ASTM D4021-81", .ext "IAPMO PS 1-93 Section 5.3"] },
  { n "42.32.b1.hc.pe" [21] .standard
      "polyethylene tanks meet the applicable provisions of IAPMO PS 1-93 Section 4.4 and ASTM Standard D1248" with
    refs := [.ext "IAMPO PS 1-93 Section 4.4", .ext "ASTM Standard D1248"],
    issues := [.typo "\"IAMPO PS 1-93\" here, \"IAPMO PS 1-93\" on the line before"] },
  { n "42.32.b1.hc.pe.type" [21] .standard "the polyethylene of polyethylene tanks is type II or III and Category III" with
    refs := [.ext "ASTM Standard D1248"],
    gloss := "the types and categories are those of the cited standard, not given in the text" },
  { n "42.32.b1.hc.pe.method" [21] .procedure
      "the method of obtaining approval is provided at the request of the tank manufacturer" (.inferred .countyEngineer) with
    whom := some mfr,
    issues := [.gap "does not say who provides the method; the County Engineer, who keeps the Harris County list of approved tanks and inspects tank products (line 22), is read as the actor"] },
  { n "42.32.b1.hc.cert" [22] .obligation
    "at a minimum, provide a Professional Engineer's Certification of product and process, as well as a sealed drawing and specifications of the completed product" (.inferred (.role "tank manufacturer")) with
    issues := [.gap "passive (\"is required\"): does not say whose certification; the tank manufacturer is read as bound"] },
  { n "42.32.b1.hc.random" [22] .power "randomly inspect the product and compare it to submitted data" .countyEngineer with
    whom := some mfr },
  { n "42.32.b1.drop" [23] .standard
      "for gravity disposal systems, septic tanks are installed with a drop in elevation from the bottom of the outlet pipe to the bottom of the disposal area" with
    vals := [⟨"drop in elevation", .ge (qty 12 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.tankInstallOk] },
  { n "42.32.b1.bedding" [23] .standard
      "sand, sandy loam, clay loam, or pea gravel, free of rock larger than 1/2 inch in diameter, is placed under and around all tanks" with
    vals := [⟨"bedding thickness", .ge (qty 4 .inch)⟩, ⟨"largest rock in the bedding", .le (.frac 1 2 .inch)⟩],
    except := [.fact "poured-in-place concrete tanks"],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.tankInstallOk] },
  { n "42.32.b1.open" [23] .obligation "leave tank excavations open until they have been inspected by the permitting authority" with
    except := [.fact "otherwise approved by the permitting authority"] },
  { n "42.32.b1.backfill" [23] .standard
      "tank excavations are backfilled with soil or pea gravel that is free of rock larger than 1/2 inch in diameter" with
    vals := [⟨"largest rock in the backfill", .le (.frac 1 2 .inch)⟩] },
  { n "42.32.b1.backfill.no" [23] .prohibition
      "use Class IV soils, or gravel larger than one-half inch in diameter, as backfill material" .anyPerson with
    vals := [⟨"gravel diameter that is not acceptable", .gt (.frac 1 2 .inch)⟩] },
  { n "42.32.b1.mound" [23] .permission "mound soil over the tank to maintain slope to the drainfield" with
    cond := [.fact "the top of a septic tank extends above the ground surface"] },
  { n "42.32.b1.trash" [24] .power "require the use of a pretreatment (trash) tank" ed with
    cond := [.fact "an aerobic treatment unit does not prevent plastic and other non-digestible sewage from interfering with aeration lines and diffusers"] },
  n "42.32.b1.trash.std" [24] .standard "all pretreatment tanks meet all applicable structural and fitting requirements of this section",
  n "42.32.b1.leak" [25] .power
    "at its discretion, require leak testing using water filled to the inside level of the tank lid or to the top of the tank riser(s)" pa
]

/-! ## (b)(2) Intermittent sand filters -/

def normsB2 : List Norm := [
  { n "42.32.b2.layout" [26] .record
      "a typical layout and cross-section of an intermittent sand filter is presented in § 285.90(8) (Figure 8)" with
    refs := [fig8],
    issues := [.gap "Figure 8 is a drawing; only its title is in the text"] },
  { n "42.32.b2.media" [26] .standard
      "sand filter media meets ASTM C-33 specifications as outlined in § 285.91(11) (Table XI)" with
    refs := [.ext "ASTM C-33", tblXI] },
  { n "42.32.b2.loading" [27] .standard "the loading rate of an intermittent sand filter" with
    vals := [⟨"loading rate", .le (dec 12 1 (.quot .gallonsPerDay .sqFoot))⟩] },
  { n "42.32.b2.area" [28] .standard
      "the minimum surface area is calculated as Surface Area (square feet) = Q / 1.2, where Q is the wastewater flow in gallons per day" with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.sandFilterArea],
    issues := [.typo "the formula is printed \"Q/1 .2\""] },
  { n "42.32.b2.thick" [29] .standard "the sand media is at least the minimum thickness" with
    vals := [⟨"sand media thickness", .ge (qty 24 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.sandDepthOk] },
  n "42.32.b2.contain" [30] .standard "the filter bed containment is an impervious lined pit or tank",
  { n "42.32.b2.liner" [30] .standard "liners meet the specifications detailed in § 285.33(b)(2)(A)" with
    refs := [r33 [64]] },
  { n "42.32.b2.underdrain" [31] .standard
      "for gravity discharge of effluent to a drainfield, there is a layer of pea gravel over a layer of 0.75 inch gravel that contains the underdrain collection pipe" with
    vals := [⟨"pea gravel layer", .eq (qty 3 .inch)⟩, ⟨"0.75 inch gravel layer", .eq (qty 6 .inch)⟩,
             ⟨"gravel size of the lower layer", .eq (dec 75 2 .inch)⟩] },
  n "42.32.b2.pumpwell" [31] .standard
    "pumpwells used to pump the effluent from the underdrain to the drainfield are constructed of concrete or plastic sewer pipe",
  { n "42.32.b2.holes" [31] .standard
      "the pumpwell contains a sufficient number of holes so that effluent can flow from the gravel void space as rapidly as the effluent is pumped out of the pumpwell to the drainfield" with
    refs := [fig9] }
]

/-! ## (c) Proprietary treatment systems -/

def normsC : List Norm := [
  { n "42.32.c.scope" [32] .scope
      "subsection (c) (proprietary treatment systems) does not apply to proprietary septic tanks described in subsection (b)(1)" with
    refs := [r32 (lns 8 25)],
    issues := [.ambiguous "subsection (b)(1) describes septic tanks in general and mentions no proprietary septic tanks"] },
  { n "42.32.c.sizing" [32] .standard
      "proprietary treatment systems are designed using Table II, located in Figure: 30 TAC § 285.91(2)" with
    refs := [tblII],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.tankVolume],
    issues := [.typo "the caption reads \"Tank sizing, Proprietary\" and calls Table II a \"Figure\""] },
  { n "42.32.c.leak" [32] .standard "leak testing is performed in accordance with § 285.32(b)(1)(H)" with
    refs := [r32 [25]],
    issues := [.ambiguous "\"shall be performed\" here, while (b)(1)(H) leaves leak testing to the discretion of the permitting authority (\"may be required\")"] },
  n "42.32.c.install" [33] .standard "proprietary treatment systems are installed according to this subchapter",
  { n "42.32.c.stringent" [33] .obligation
      "submit to the executive director for review its installation specifications that are more stringent than given in this subchapter" mfr with
    whom := some ed,
    cond := [.fact "the manufacturer has installation specifications more stringent than this subchapter"] },
  { n "42.32.c.stringent.ok" [33] .permission
      "install the treatment systems according to the manufacturer's more stringent specifications" with
    cond := [.fact "approved by the executive director"] },
  { n "42.32.c.changes" [33] .obligation
      "obtain the executive director's approval of any subsequent change to the manufacturer's installation specifications before installation" (.inferred mfr) with
    timing := [.priorTo "installation"],
    issues := [.gap "passive (\"must be approved by the executive director\"): the manufacturer, whose specifications they are, is read as bound"] },
  { n "42.32.c.risers" [33] .standard
      "inspection, cleanout, or maintenance ports have risers installed according to the riser provisions in subsection (b)(1)(D)" with
    refs := [r32 [13]] },
  { n "42.32.c.backfill" [33] .standard
      "tank excavations are backfilled according to the backfill provisions in subsection (b)(1)(F)" with
    refs := [r32 [23]] },
  n "42.32.c.leak.disc" [33] .power
    "at its discretion, require leak testing using water filled to the inside level of the tank lid or to the top of the riser(s)" pa,
  { n "42.32.c.maint" [34] .obligation "have an ongoing maintenance contract for every proprietary treatment system" (.inferred (.role "owner")) with
    model := [``TxLaw.Harris.Rules.OnSiteSewage.proprietaryNeedsContract],
    issues := [.gap "the clause is passive (\"are required\"); the owner is read as bound"] },
  { n "42.32.c.maint.std" [34] .standard "the maintenance contract satisfies § 285.7(c)" with refs := [s285_7] },
  { n "42.32.c.wiring" [35] .standard "electrical wiring for proprietary systems is according to § 285.34(c)" with
    refs := [s285_34c] },
  { n "42.32.c4.prior" [36] .obligation
      "obtain the executive director's approval of a proprietary treatment system prior to its installation and use" with
    timing := [.priorTo "installation and use"] },
  n "42.32.c4.proc" [36] .procedure "approval of proprietary treatment systems follows the procedures found in this section" ed,
  { n "42.32.c4.list" [36] .eligibility
      "after the effective date of these rules, only systems tested according to subparagraph (A) or (B) of this paragraph will be placed on the list of approved systems" ed with
    refs := [r32 (lns 36 49)] },
  { n "42.32.c4.obtain" [36] .permission "obtain the list of approved systems from the executive director" .anyPerson with
    gloss := "\"The list may be obtained from the executive director.\"" },
  { n "42.32.c4.grandfather" [36] .effective
      "all systems on the list of approved systems on the effective date of these rules continue to be listed, subject to the retesting requirements in paragraph (5) of this subsection" with
    refs := [r32 (lns 50 58)] },
  n "42.32.c4.pending" [36] .procedure
    "all proprietary treatment systems undergoing testing under this paragraph on the effective date of these rules are considered for inclusion on the list of approved systems" ed,
  { n "42.32.c4.A.nsf" [36] .eligibility
      "considered for approval by the executive director: treatment systems tested by and currently listed by NSF International as Class I systems under NSF Standard 40 (1999), or tested and certified as Class I systems according to NSF Standard 40 (1999) by an American National Standard Institute (ANSI) accredited testing institution, or under any other standards approved by the executive director" ed with
    refs := [nsf40] },
  { n "42.32.c4.A.retest" [36] .effective
      "all systems approved by the executive director on the effective date of these rules continue to be listed on the list of approved systems, subject to retesting under NSF Standard 40 (1999) and Certification Policies for Wastewater Treatment Devices (1997) or any standards approved by the executive director" with
    refs := [nsf40, certPol] },
  { n "42.32.c4.A.comply" [36] .obligation
      "comply with all the provisions of NSF Standard 40 (1999) and Certification Policies for Wastewater Treatment Devices (1997) or any standards approved by the executive director"
      (.eachOf [.role "manufacturer of proprietary treatment systems", .role "accredited certification institution"]) with
    refs := [nsf40, certPol] },
  { n "42.32.c4.A.rated" [36] .scope
      "proprietary units under this section are approved to treat flows equal to or less than their rated capacity, with an influent wastewater strength of a 30-day average CBOD concentration between 100 mg/l and 300 mg/l and a 30-day average TSS concentration between 010 mg/l and 350 mg/l" with
    vals := [⟨"flow, as a share of rated capacity", .le (qty 100 .percent)⟩,
             ⟨"30-day average influent CBOD", .between (qty 100 mgl) (qty 300 mgl)⟩,
             ⟨"30-day average influent TSS", .between (qty 10 mgl) (qty 350 mgl)⟩],
    issues := [.typo "\"100 milligram per liger\": read as liter",
               .typo "\"between 010 mg/l and 350 mg/l\": the leading zero suggests a lost digit (100?); the value is taken as printed, 10"] },
  n "42.32.c4.A.strong" [37] .permission
      "use proprietary units as components in an overall treatment system treating influent stronger than the ranges listed in this section" .anyPerson,
  { n "42.32.c4.A.strong.ns" [37] .standard
      "an overall treatment system treating influent stronger than the listed ranges is considered a non-standard treatment system and meets the requirements of subsection (d)" with
    refs := [r32 (lns 60 64)] },
  n "42.32.c4.B.only" [38] .eligibility
      "treatment systems that will not be accepted for testing because of system size or type by NSF International or ANSI accredited third party testing institutions, and are not approved systems at the time of the effective date of these rules, may only be approved in the manner of subparagraph (B)" ed,
  { n "42.32.c4.B.test" [38] .obligation
      "test the proprietary system for two years before the system is marketed for sale in the state" third with
    timing := [.lasting (qty 2 .year), .priorTo "the system is marketed for sale in the state"] },
  { n "42.32.c4.B.submit" [38] .obligation
      "submit all the supporting data from the test to the executive director for review and approval, or denial, before the system is marketed for sale in the state" with
    whom := some ed,
    timing := [.priorTo "the system is marketed for sale in the state"],
    issues := [.gap "passive: does not say whether the manufacturer or the third party must submit the data; no reading is safe, so the actor is left unspecified"] },
  { n "42.32.c4.B.temp" [39] .obligation "obtain a temporary authorization from the executive director before testing" third with
    whom := some ed, timing := [.priorTo "testing"] },
  { n "42.32.c4.B.temp.number" [39] .standard "the temporary authorization states the number of systems to be tested" with
    vals := [⟨"systems to be tested", .between (qty 20 .count) (qty 50 .count)⟩] },
  n "42.32.c4.B.temp.sites" [40] .standard
      "the temporary authorization states the location of the test sites, which are typical of the sites where the system will be used if final authorization is granted",
  n "42.32.c4.B.temp.contents" (lns 41 44) .standard
    "the temporary authorization contains: provisions as to how the proprietary system will be installed and maintained; the testing protocol for collecting and analyzing samples from the system; the equipment monitoring procedures, if applicable; and provisions for recording data and data retention necessary to evaluate the performance as well as the effect of the proprietary system on public health, groundwater, and surface waters",
  { n "42.32.c4.B.atc" [45] .power "issue authorizations to construct upon receipt of the temporary authorization" pa with
    timing := [.upon "receipt of the temporary authorization"] },
  { n "42.32.c4.B.advise" [45] .obligation "advise the owner, in writing, that the system is temporarily approved for testing" (.inferred pa) with
    whom := some (.role "owner"),
    issues := [.gap "passive: does not say who advises the owner; the permitting authority, which issues the authorization to construct in the sentence before, is read as the actor (the manufacturer or the third party are possible readings)"] },
  n "42.32.c4.B.replace" [45] .obligation
      "replace, at the manufacturer's expense, a system that fails, regardless of the reason, with a system that meets the requirements of this subchapter" mfr,
  n "42.32.c4.B.respons" [45] .obligation
      "be responsible for a system installed under this subparagraph until the system has obtained final authorization by the executive director" mfr,
  { n "42.32.c4.B.report" [46] .obligation
      "require the independent third party to submit a detailed report on the performance of the system" ed with
    whom := some third,
    timing := [.upon "completion of the two-year test period"] },
  n "42.32.c4.B.decide" [46] .power
      "after evaluating the report, issue conditional approval of the system or deny use of the system" ed,
  n "42.32.c4.B.cond.area" [46] .scope
    "conditional approval authorizes installations only in areas similar to the area in which the system was tested",
  { n "42.32.c4.B.cond.term" [47] .standard
      "the conditional approval is for a specified performance and evaluation (monitoring) period" with
    vals := [⟨"additional monitoring period", .le (qty 5 .year)⟩] },
  n "42.32.c4.B.monitor" [47] .standard "the system is monitored according to a plan approved by the executive director",
  n "42.32.c4.B.basis" [47] .procedure
    "approval or disapproval of these systems is based on their performance during the monitoring period" ed,
  n "42.32.c4.B.fail" [47] .power
    "treat failure of one or more of the installed systems as cause for disapproval of the proprietary system" ed,
  { n "42.32.c4.B.advise.cond" [47] .obligation "advise the owner, in writing, that the system is conditionally approved" (.inferred ed) with
    whom := some (.role "owner"),
    issues := [.gap "passive: does not say who advises the owner; the executive director, who grants the conditional approval and approves the monitoring plan, is read as the actor"] },
  { n "42.32.c4.B.reasons" [48] .obligation "provide, in writing, the reasons for denying the use of the system" ed with
    cond := [.fact "the executive director denies use of the system after the two-year period"] },
  { n "42.32.c4.B.replace2" [48] .obligation
      "replace, at the manufacturer's expense, a system that fails, regardless of the reason, with a system that meets the requirements of this subchapter" mfr with
    issues := [.ambiguous "the sentence repeats line 45 word for word; placed after the denial sentence it may be read as applying only to denied systems or, like line 45, to every failed test system"] },
  { n "42.32.c4.B.final" [49] .power
      "lift the monitoring requirements and make the notice of approval permanent for the test systems; the systems are then deemed suitable for use in conditions similar to areas in which they were tested and monitored" ed with
    cond := [.fact "successful completion of the monitoring period"] },
  { n "42.32.c5.review" [50] .obligation
      "ensure that their systems are reviewed every seven years, or as often as deemed necessary by the executive director, starting from the date the system was originally added to the executive director's approved list"
      (.role "manufacturers of systems approved for listing under this section or included under § 285.33(c)") with
    timing := [.every (qty 7 .year)],
    refs := [r33 (lns 84 111)] },
  { n "42.32.c5.before" [50] .deadline "complete all reviews before the end of the seven-year period" (.inferred (.role "manufacturers of systems approved for listing under this section or included under § 285.33(c)")) with
    timing := [.priorTo "the end of the seven-year period"],
    issues := [.gap "passive (\"All reviews shall be completed\"): the manufacturers, who must ensure the reviews in the sentence before, are read as bound"] },
  { n "42.32.c5.old" [50] .deadline
      "complete a review of any system that was approved by the executive director more than seven years before the effective date of these rules" mfr with
    cond := [.cmp "time between approval and the effective date of these rules" (.gt (qty 7 .year))],
    timing := [.within (qty 365 .day) "the effective date of these rules"] },
  { n "42.32.c5.who" [50] .procedure
      "the review is performed by an ANSI accredited institution according to the reevaluation requirements in NSF Standard 40 (1999) and Certification Policies for Wastewater Treatment Devices (1997), or under any standards approved by the executive director, or, for systems not tested under NSF Standard 40, by an independent third party" with
    refs := [nsf40, certPol] },
  { n "42.32.c5.third" [51] .obligation
      "evaluate systems in the state that have been in operation for at least two years and are the same design as originally approved" third with
    cond := [.fact "the system being reviewed was not approved under the requirements of NSF Standard 40"],
    vals := [⟨"systems evaluated", .between (qty 20 .count) (qty 50 .count)⟩,
             ⟨"time in operation", .ge (qty 2 .year)⟩] },
  n "42.32.c5.scope" (lns 52 57) .standard
    "the review includes an evaluation of: the short-term and long-term effectiveness of the system; the structural integrity of the system; the maintenance of the system; owner access to maintenance support; any impacts that system failures may have had on the environment; and the effectiveness of the manufacturer's installer training program",
  n "42.32.c5.remove" [58] .procedure
    "any system that is not approved by the executive director as a result of the review is removed from the list of approved systems" ed,
  n "42.32.c5.support" [58] .obligation "ensure that maintenance support remains available for the existing systems" mfr,
  { n "42.32.c.hc.aerobic" [59] .standard
      "all proprietary aerobic plants meet the requirements of these rules and are approved by the TCEQ and NSF" with
    refs := [.ext "NSF Standard 40"],
    issues := [.ambiguous "\"approved by the TCEQ and NSF\", while the next sentence but one says \"approval by the TCEQ and/or NSF\""],
    gloss := "Harris County insertion (Adopted May 5, 2009 - Effective July 1, 2009)" },
  { n "42.32.c.hc.ce" [59] .procedure
      "review the report and determine if the unit meets the requirements of NSF Standard 40 and the additional Harris County requirements" .countyEngineer with
    refs := [.ext "NSF Standard 40"] },
  n "42.32.c.hc.notensure" [59] .construction
      "approval by the TCEQ and/or NSF does not ensure approval by the County Engineer",
  { n "42.32.c.hc.pretreat" [59] .standard "aerobic treatment units use a pretreatment tank" with
    cond := [.fact "the testing protocol requires the unit to have one", .fact "it is not manufactured as part of the plant"],
    vals := [⟨"pretreatment tank volume", .ge (qty 500 .gallon)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.aerobicOk] },
  { n "42.32.c.hc.port" [59] .standard "all aerobic units have an access port for inspection and service" with
    vals := [⟨"access port size", .ge (qty 12 .inch)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.aerobicOk] }
]

/-! ## (d) Non-standard treatment systems, (e) effluent quality, (f) design -/

def normsD : List Norm := [
  { id := "42.32.d.def", src := s [60], kind := .definition, term := "non-standard treatment systems",
    act := "all OSSFs not described or defined in subsections (b) and (c) of this section; they include all forms of the activated sludge process, rotating biological contactors, recirculating sand filters, trickling type filters, submerged rock biological filters, and sand filters not described in subsection (b)(2)",
    refs := [r32 (lns 8 59), r32 (lns 26 31)] },
  n "42.32.d.design" [60] .standard
    "non-standard treatment systems are designed by a professional engineer or a professional sanitarian",
  { n "42.32.d.submit" [60] .procedure
      "submit the planning materials to the permitting authority for review according to § 285.5(b)(2)" with
    whom := some pa, refs := [s285_5] },
  { n "42.32.d.atc" [60] .obligation "issue an authorization to construct" pa with
    cond := [.fact "the planning materials are approved"],
    timing := [.upon "approval of the planning materials"] },
  n "42.32.d.eval" [61] .procedure
    "planning materials for non-standard treatment systems are evaluated using the criteria established in this chapter, or basic engineering and scientific principles" pa,
  n "42.32.d.limited" [62] .scope
    "approval for a non-standard treatment system is limited to the specific system described in the planning materials, and is on a case-by-case basis only",
  { n "42.32.d.maint" [63] .power
      "determine the need for ongoing maintenance contracts based on the review required by § 285.5(b)" pa with
    refs := [s285_5] },
  { n "42.32.d.maint.std" [63] .standard "a required maintenance contract meets the requirements in § 285.7" with
    cond := [.fact "the permitting authority determines that a maintenance contract is required"],
    refs := [s285_7] },
  { n "42.32.d.wiring" [64] .standard
      "electrical wiring for non-standard treatment systems is installed according to § 285.34(c)(4)" with
    refs := [s285_34c],
    issues := [.dangling "§ 285.34(c) (electrical wiring) has no paragraph (4)"] },
  { n "42.32.e.scope" [65] .obligation
      "meet the effluent criteria of subsection (e), as treatment systems for those disposal systems listed in § 285.33 that require secondary treatment" (.role "treatment system") with
    refs := [r33 []] },
  { n "42.32.e.bod" (lns 66 74) .standard "effluent Biochemical Oxygen Demand (BOD) and Total Suspended Solids (TSS)" with
    table := [{ label := "30-day average", vals := [⟨"BOD and TSS", .le (qty 20 mgl)⟩] },
              { label := "seven-day average", vals := [⟨"BOD and TSS", .le (qty 30 mgl)⟩] },
              { label := "Daily Maximum", vals := [⟨"BOD and TSS", .le (qty 45 mgl)⟩] },
              { label := "Single Grab", vals := [⟨"BOD and TSS", .le (qty 65 mgl)⟩] }],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.bodLimits, ``TxLaw.Harris.Rules.OnSiteSewage.grab_limits_agree],
    issues := [.ambiguous "the table is printed flattened (caption, then label and value on alternate lines) and states no \"not to exceed\"; the limits are read as maxima"] },
  { n "42.32.e.ph" [75, 76] .standard "effluent pH" with
    vals := [⟨"pH, standard units", .between (dec 60 1 .pH) (dec 90 1 .pH)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.pHOk] },
  { n "42.32.e.cbod" (lns 77 81) .standard
      "effluent Carbonaceous Biochemical Oxygen Demand (CBOD), used instead of BOD for proprietary treatment systems tested after 1996" with
    cond := [.fact "proprietary treatment system tested after 1996"],
    table := [{ label := "30-day average", vals := [⟨"CBOD", .le (qty 15 mgl)⟩] },
              { label := "seven-day average", vals := [⟨"CBOD", .le (qty 25 mgl)⟩] },
              { label := "Daily Maximum", vals := [⟨"CBOD", .le (qty 40 mgl)⟩] },
              { label := "Single Grab", vals := [⟨"CBOD", .le (qty 60 mgl)⟩] }],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.cbodLimits],
    issues := [.typo "the CBOD caption is split over two lines and runs into the first value (\"30-day average15 mg/l\")",
               .gap "\"tested after 1996\" does not say tested how or by whom"] },
  n "42.32.e.avg" [82] .construction
    "the 30-day average is the average of all 30-day averages, and the seven-day average is the average of all seven-day averages, over the length of the testing period",
  { n "42.32.f.rest.min" [83] .standard
      "when designing for restaurants, food service establishments, or similar activities, the minimum design strength value is 1,200 mg/l BOD after a properly sized grease trap/interceptor" designer with
    vals := [⟨"minimum design strength, BOD", .eq (qty 1200 mgl)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.restaurantDesignBOD] },
  { n "42.32.f.rest.reduce" [83] .obligation
      "properly design a system which reduces the wastewater strength prior to disposal" designer with
    cond := [.fact "restaurants, food service establishments, or similar activities"],
    except := [.fact "secondary treatment levels are required"],
    vals := [⟨"wastewater strength prior to disposal, BOD", .le (qty 140 mgl)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.disposalBOD] },
  { n "42.32.f.high" [84] .obligation
      "justify sewage design strength estimations and properly design a system that reduces the wastewater strength prior to disposal" (.role "professional designer") with
    cond := [.fact "sewage as defined in this chapter is expected to be of a higher strength than residential sewage"],
    except := [.fact "secondary treatment levels are required"],
    vals := [⟨"wastewater strength prior to disposal, BOD", .le (qty 140 mgl)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.disposalBOD] },
  { id := "42.32.f.residential", src := s [84], kind := .definition, term := "Residential sewage",
    act := "sewage that has a strength of less than 300 mg/l BOD",
    vals := [⟨"strength of residential sewage, BOD", .lt (qty 300 mgl)⟩],
    model := [``TxLaw.Harris.Rules.OnSiteSewage.isResidentialStrength] },
  n "42.32.f.equal" [85] .recommendation
    "consider whether flow-equalization will be needed for the treatment system to function properly" designer
]

def norms : List Norm := normsA ++ normsB1 ++ normsB2 ++ normsC ++ normsD

def sameAs : List SameAs := []

def asides : List Aside := [
  { src := s [86], kind := .history, gloss := "(Ord. of 5-5-2009, § 285.32)" },
  { src := s [87, 88], kind := .history, gloss := "Adopted August 20, 2008; Effective September 11, 2008" }
]

def shard : Shard := { id := "S37a", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S37a
