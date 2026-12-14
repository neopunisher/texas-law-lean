import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.RoadsDriveways
import TxLaw.Harris.Rules.SignsTollRoad
import TxLaw.Harris.Rules.RoadsTollFreePassage
import TxLaw.Harris.Rules.RoadsFatalityMarkers
import TxLaw.Harris.Rules.RoadsPlats

/-!
# Norms of shard S32

Chapter 41: Subchapter 41C (driveways and culverts in county easements and
rights-of-way, Order of 9-27-2005, §§ 2–8, 10, plus the narrative § 9
severability clause), Subchapter 41F (signs visible from a county toll road,
Order of 2-10-1998 as amended 12-8-2009, §§ 1–13, plus the narrative § 14
severability clause), the HCTRA free-passage policy (Sections 3.1–3.3, printed
inside 41F) and Subchapter 41J (traffic fatality markers, Order of
12-10-1991). Chapter 42: the head of Subchapter 42A (infrastructure approval
and acceptance): the Preface, §§ 1.01–1.02 and § 2 (Use of Terms). Formalized
as `TxLaw.Harris.Norm.Norm`s following `data/harris/norms/BRIEF.md`.

Findings recorded as `issues`:
* 41C § 3 refers to "Section 3D of these Regulations"; § 3 has no lettered
  subsections as published.
* 41C § 3 says permit fees "shall not be refundable", then lets inspection fees
  be refunded on written request and Court approval, then repeats that permit
  fees are not refundable.
* 41C § 3 island clause: "No island shall be placed inside the curb line ... or
  no closer than six feet to the edge of pavement" read literally forbids
  every island on a ditch street that is not too close.
* 41C § 3 permit exemption for sidewalk repairs uses November 1, 2005, two weeks
  before the November 15, 2005 implementation date; "easements on
  rights-of-way" (§ 3 line 1) for "easements or rights-of-way".
* 41C § 3 line 17 (cluster D386) is the culvert-only version of line 3.
* 41C § 5(c)'s removal order reaches unpermitted construction (not repair) and
  driveways or culverts (not sidewalks) only.
* 41C §§ 3, 4 cite the Architectural Barriers Act, "Article 9102 Texas Civil
  Statutes", now Gov't Code ch. 469 (the bracketed notes say so).
* 41F §§ 4, 5 send revocation "notice and hearing" to § 8, which has neither;
  they are in § 9.
* 41F § 5 cites "Section 3(b)(2)" for portable signs; § 3 has no such labels.
* 41F § 5: a 40 sq ft window sign needs a permit (exception is "less than 40"),
  a 40 sq ft construction sign does not ("not over 40").
* 41F § 5 permits projecting marquee signs "which conform to Section 10"
  (electrical requirements); the marquee rules are in § 12.
* 41F § 5 lines 30–34 follow the "No permit may be granted for the following"
  list without saying whether they are more items of it or outright bans.
* 41F § 11 Table "A": the 500 ft and "500+" rows, with rounding down, make the
  1,000 sq ft row unreachable; Table "B": a single business at exactly 250 ft
  is in both rows (75 and 100 sq ft); a combined multi-business wall sign is
  capped at twice the smallest Table "A" figure (150 sq ft).
* 41F § 12 uses "ground sign" under the heading "Berm Signs"; "ground sign" is
  not defined.
* 41F § 10 "lighting circuits of one 120 volts" reads two ways.
* 41F history: "Order of 2-10-1998" in the notes, "Adopted February 10, 1988"
  at the end (§ 14); "Order of 12-8-2009" versus the editor's "December 9,
  2009" (Subchapter heading).
* 41F § 6 lets the agent's address be filed "with the County Engineer or the
  City of Houston".
* Free passage § 3.1: free passage for special plates needs a linked toll tag,
  and the next sentence says the plate "is not required to be linked"; the
  take-home vehicle reimbursement "should include" commuting.
* Free passage § 3.2: HCTRA employees at the three duty stations pass free and
  may also be reimbursed for the same toll; Auditor's Procedure "1.1-2" is
  printed "I.1-2" once.
* Free passage § 3.3: a foreseen large-scale evacuation falls both under the
  Commissioners Court requirement and the County Judge's authority; the
  45-day test period limit is only a "should".
* 41J: an intoxicated victim killed by a drunk driver meets the criteria but is
  barred; the last paragraph says a marker "will be placed", while the Court
  "will decide whether or not"; "the following must be considered" for
  criteria that read as requirements.
* 42A Preface (cluster D016) is the Floodplain Management preface reprinted:
  "this Regulation" here is the infrastructure regulation.
* 42A § 2 says its terms are for "Subchapter 42B"; these regulations are 42A.
* 42A § 2.09 ties design rainfall to TP-40, the Preface to NOAA Atlas 14.
* 42A § 2.11 uses NAVD 1988 but defines elevation above mean sea level, which
  § 2.20 defines by the 1929 datum.
* 42A § 2.22: the 3-year storm "33%" (not 1/3); every other row is exact.
* 42A § 2: two definitions numbered "2.14" (2.14.a and 2.14); an AASHTO-only
  lab is an Accredited Laboratory (§ 2.01) but cannot serve a Geotechnical
  Engineer outside roadway design (§ 2.14); § 2.27 "ten acres or more" vs
  § 4.04 "more than 10 acres"; the floodplain easement covers any part of a
  lot in the floodplain while §§ 4.03, 4.07 trigger on the buildable area.
* 42A § 2 near-duplicates of the Ch 19 definitions (clusters D161–D170) differ
  in numbering, "(BFE)", "Harris County Engineering Department" and "FEMA"
  Flood Insurance Study (2.05), "Flood Insurance Rate Map" (2.11), the cross
  reference (2.21), "buildings lots" (2.27), and the Port of Houston wording
  (2.29). § 2.22's 500-year row (D401) is the 5-year row with other numbers.
* 41C § 9 (D033) and 41F § 14 (D116) severability clauses differ in wording
  from their canonicals in Ch 24 and Ch 5.
-/

namespace TxLaw.Harris.Norms.S32

open TxLaw TxLaw.Rules TxLaw.Harris.Norm

/-- The provisions of shard S32, as (chapter, anchor name). Generated by
`python3 -I tools/harris_shards.py . lean S32`; with the narrative provisions
(41, "Sec_9_Severability") and (41, "Sec_14_Severability") added in document
order (BRIEF section 7). -/
def items : List (Nat × String) := [
  (41, "Subchapter_41C_-_Regulations_For_The_Construction_Off_Driveways_And/Or_Culverts_On_County_Easements_And_Rights-Of-Way"),
  (41, "Sec_2_Definitions_In_These_Driveway_Regulations"),
  (41, "Sec_3_General_Provisions"),
  (41, "Sec_4_Construction_And_Inspection"),
  (41, "Sec_5_Enforcement"),
  (41, "Sec_6_Exceptions"),
  (41, "Sec_7_Records"),
  (41, "Sec_8_Effective_Date"),
  (41, "Sec_9_Severability"),
  (41, "Sec_10_Fees,_Driveways_And_Culverts"),
  (41, "Subchapter_41F_-_Toll_Road_Sign_Regulations"),
  (41, "Sec_1_Scope"),
  (41, "Sec_2_Definitions,_Toll_Road_Sign_Regulations"),
  (41, "Sec_3_Sign_Classifications"),
  (41, "Sec_4_Administration_And_Enforcement"),
  (41, "Sec_5_Sign_Permits"),
  (41, "Sec_6_Permit_Application"),
  (41, "Sec_7_Sign_Maintenance"),
  (41, "Sec_8_Sign_Removal_And_Relocation;_Permit_Revocation"),
  (41, "Sec_9_-_Removal_And_Revocation_Procedure"),
  (41, "Sec_10_Construction_Requirements"),
  (41, "Sec_11_Height,_Size,_And_Quantity_Limitations"),
  (41, "Sec_12_Restrictions_On_Certain_Signs"),
  (41, "Sec_13_Definition_Of_Offense;_Penalties"),
  (41, "Sec_14_Severability"),
  (41, "Section_3.1_Vehicles"),
  (41, "Section_3.2_Individuals"),
  (41, "Section_3.3_Circumstances"),
  (41, "Subchapter_41J_-_Traffic_Fatality_Markers"),
  (42, "Subchapter_42A_-_Infrastructure_Approval_And_Acceptance"),
  (42, "Preface_To_Infrastructure_Regulations"),
  (42, "Sec_1.01_Authority_For_Infrastructure_Regulations"),
  (42, "Sec_1.02_-_Area_Covered_By_Infrastructure_Regulations"),
  (42, "Sec_2_Use_Of_Terms")]

/-! ## Shared helpers -/

def ce : Party := .countyEngineer
def cc : Party := .commissionersCourt
def anyP : Party := .anyPerson
def applicant : Party := .role "applicant"
def ch1s2 (l : List Nat) : Ref := .county 1 "Sec_2_Definitions_And_Rules_Of_Construction" l
def ch1s11 : Ref := .county 1 "Sec_11_Severability"

/-- A definition. -/
def dfn (id : String) (s : Src) (term act : String) (refs : List Ref := [])
    (model : List Lean.Name := []) (issues : List Issue := []) (gloss : String := "") : Norm :=
  { id := id, src := s, kind := .definition, term := term, act := act,
    refs := refs, model := model, issues := issues, gloss := gloss }

/-! ## Subchapter 41C: driveways and culverts -/

def a41C : String := "Subchapter_41C_-_Regulations_For_The_Construction_Off_Driveways_And/Or_Culverts_On_County_Easements_And_Rights-Of-Way"
def h41C (l : List Nat) : Src := src 41 a41C l
def d2 (l : List Nat) : Src := src 41 "Sec_2_Definitions_In_These_Driveway_Regulations" l
def d3 (l : List Nat) : Src := src 41 "Sec_3_General_Provisions" l
def d4 (l : List Nat) : Src := src 41 "Sec_4_Construction_And_Inspection" l
def d5 (l : List Nat) : Src := src 41 "Sec_5_Enforcement" l
def d6 (l : List Nat) : Src := src 41 "Sec_6_Exceptions" l
def drawings : Ref := .ext "Harris County Engineering Department Drawings"
def aba : Ref := .ext "Texas Architectural Barriers Act, Article 9102, Texas Civil Statutes"
def abaStale : Issue :=
  .stale "Article 9102, Texas Civil Statutes is cited; the bracketed note in the text says it is now codified in Texas Government Code chapter 469"
def rbLog : Ref := .ext "the County's Road and Bridge Units and Sections Log"

def c41Chead : List Norm := [
  { id := "41C.0.recital", src := h41C [2], kind := .record, who := cc,
    act := "sitting as the governing body of Harris County, upon motion of Commissioner Jerry Eversole, seconded by Commissioner Steve Radack, duly put and carried, made the order amending the driveway and culvert regulations",
    timing := [.on (date 2005 9 27)] },
  { id := "41C.0.whereas.adopted", src := h41C [3], kind := .record, who := cc,
    act := "adopted Regulations of Harris County for the Construction of Driveways and/or Culverts on County Easements and Rights of Way",
    timing := [.on (date 1983 1 1)] },
  { id := "41C.0.whereas.amended", src := h41C [4], kind := .record, who := cc,
    act := "amended the Regulations on October 25, 1983, May 10, 1988, June 22, 1993, January 4, 1994 and November 28, 1995" },
  { id := "41C.0.whereas.clarify", src := h41C [5], kind := .purpose, who := cc,
    act := "desires to further amend the Regulations to include changes needed to clarify various provisions" },
  { id := "41C.0.finding", src := h41C [6], kind := .purpose, who := cc,
    act := "finds, determines and declares that the amended regulations should be adopted" },
  { id := "41C.0.adopt", src := h41C [7], kind := .amendment, who := cc,
    act := "adopts the amended Regulations of Harris County, Texas, for the Construction of Driveways and Culvert in County Easements and Rights-of-Way, amending the regulations of January 1, 1983 as amended",
    refs := [.ext "Regulations of Harris County for the Construction of Driveways and/or Culverts on County Easements and Rights of Way (adopted January 1, 1983)"] },
  { id := "41C.0.effective", src := h41C [7], kind := .effective,
    act := "the regulations are adopted effective September 27, 2005",
    timing := [.on (date 2005 9 27)],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.orderEffective] },
  { id := "41C.0.implementation", src := h41C [7], kind := .effective,
    act := "the regulations have a November 15, 2005 implementation date",
    timing := [.on (date 2005 11 15)],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.orderImplementation],
    issues := [.gap "the text does not say what the implementation date, as distinct from the effective date, changes"] }]

def c41C2 : List Norm := [
  { id := "41C.2.intro", src := d2 [1], kind := .construction,
    act := "as used in these Regulations, the following words and phrases have the meanings given in Sec 2" },
  dfn "41C.2.row" (d2 [2]) "County or public easements or rights-of-way"
    "any right, title or interest in land acquired, claimed or maintained by Harris County for road and road drainage"
    (model := [``TxLaw.Harris.Rules.RoadsDriveways.isCountyRightOfWay]),
  dfn "41C.2.person" (d2 [3]) "Person"
    "any individual, corporation, partnership, limited partnership, joint venture or other entity"
    (refs := [ch1s2 [34]]),
  dfn "41C.2.ce" (d2 [4]) "County Engineer" "the County Engineer of Harris County, Texas"
    (refs := [ch1s2 [8]]),
  dfn "41C.2.roadway" (d2 [5]) "Roadway"
    "the portion of the improved surface of the County or public easement or right-of-way used for travel by vehicular traffic, usually constructed of concrete, asphalt, gravel, shell or other material providing a hard surface",
  dfn "41C.2.driveway" (d2 [6]) "Driveway"
    "an improved surface used for vehicular access from the edge of a County roadway to the right-of-way or easement line",
  dfn "41C.2.culvert" (d2 [7]) "Culvert"
    "a hollow structure of concrete which provides waterway openings to conduct water for drainage purposes"
    (model := [``TxLaw.Harris.Rules.RoadsDriveways.isCulvert]),
  dfn "41C.2.sidewalk" (d2 [8]) "Sidewalk"
    "an improved surface used for pedestrian traffic along the County right-of-way or easement",
  dfn "41C.2.start" (d2 [9]) "Start of Construction"
    "the commencement of any grading, excavation, removal of concrete curb, or setting of culvert pipe on County or public easements or rights-of-way"
    (model := [``TxLaw.Harris.Rules.RoadsDriveways.startsConstruction])]

def c41C3a : List Norm := [
  { id := "41C.3.permit", lest := ["41C.5.attempt", "41C.5.enjoin.nopermit", "41C.5.remove"],
    src := d3 [1], kind := .prohibition, who := anyP,
    act := "construct driveways, sidewalks, culverts whenever applicable, or replace existing driveways, sidewalks or culverts, on County or public easements or rights-of-way without first securing a permit",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.permitRequired],
    issues := [.typo "\"County or public easements on rights-of-way\": elsewhere the text says \"easements or rights-of-way\""] },
  { id := "41C.3.apply", src := d3 [2], kind := .procedure, who := applicant, whom := some ce,
    act := "make applications for permits for the construction of driveways, sidewalks and culverts on County or public easements or rights-of-way to the County Engineer",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.applicationsTo] },
  { id := "41C.3.data.location", src := d3 [3, 4], kind := .obligation, who := applicant, whom := some ce,
    act := "when an application for a driveway with or without culvert or sidewalk is filed, provide the County Engineer with the data needed to determine the location of the driveway, sidewalk and/or culvert within the County or public easement and right-of-way" },
  { id := "41C.3.data.objects", src := d3 [5], kind := .obligation, who := applicant, whom := some ce,
    act := "provide the data needed to determine the location of all physical objects such as drainage inlets or catch basins within the portion of the driveway or sidewalk within the County or public easement or right-of-way that might conflict with the construction of the driveway" },
  { id := "41C.3.data.manmade", src := d3 [5], kind := .obligation, who := applicant,
    act := "provide the location of all man-made objects within the portion of the driveway or sidewalk which is within the County or public easement or right-of-way" },
  { id := "41C.3.data.items", src := d3 [3, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16], kind := .obligation, who := applicant, whom := some ce,
    act := "when an application for a driveway with or without culvert or sidewalk is filed, provide the County Engineer with the data needed to determine the following (stated in the text as \"That ...\" items): that a driveway on a concrete curb and gutter street is designed per the Drawings; that a driveway over a roadside ditch culvert conforms to at least the geometric requirements of the Drawings; the maximum widths of single family/agricultural and commercial driveways; the island width and placement limits; that a corner lot driveway is not shown within any portion of public street curb radii; whether a special design is required; that the proposed culvert conforms to Section 3D; the 20 foot separation of driveways on the same property; that sidewalks are built per the Drawings; and the wheel chair ramp on a corner lot sidewalk",
    refs := [.norm "41C.3.curb.design", .norm "41C.3.ditch.geometry", .norm "41C.3.width.sf", .norm "41C.3.width.commercial",
             .norm "41C.3.island.width", .norm "41C.3.island.curb", .norm "41C.3.island.ditch", .norm "41C.3.island.residential",
             .norm "41C.3.corner", .norm "41C.3.special", .norm "41C.3.culvert.3D", .norm "41C.3.separation",
             .norm "41C.3.sidewalk.design", .norm "41C.3.ramp"],
    issues := [.ambiguous "lines 6-16 are phrased as data the applicant provides to determine each matter; the matters are also recorded as standards on their own (the text does not otherwise state who must meet them)"] },
  { id := "41C.3.curb.design", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [6], kind := .standard,
    act := "a driveway connecting to a concrete curb and gutter street or road is designed in accordance with Harris County Engineering Department Drawings and any subsequent amendments or revisions thereto as promulgated by the County Engineer",
    refs := [drawings], model := [``TxLaw.Harris.Rules.RoadsDriveways.drivewayApproved] },
  { id := "41C.3.ditch.geometry", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [7], kind := .standard,
    act := "a driveway constructed over a roadside ditch culvert conforms to at least the geometric requirements of the Harris County Engineering Department Drawings",
    refs := [drawings] },
  { id := "41C.3.width.sf", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [8], kind := .standard,
    act := "maximum width of a driveway serving a single family dwelling or an agricultural property and connected to a County street or road with roadside ditches",
    vals := [⟨"driveway width", .le (qty 36 .foot)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.maxWidth, ``TxLaw.Harris.Rules.RoadsDriveways.widthOk] },
  { id := "41C.3.width.commercial", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [9], kind := .standard,
    act := "maximum width of a commercial driveway over a roadside ditch",
    vals := [⟨"driveway width", .le (qty 96 .foot)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.maxWidth, ``TxLaw.Harris.Rules.RoadsDriveways.widthOk] },
  { id := "41C.3.island.width", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [10], kind := .standard,
    act := "an island proposed within a commercial driveway on a curb and gutter street has a maximum width of two times the total width of the driveway, including the return radii, divided by eight",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.islandMax, ``TxLaw.Harris.Rules.RoadsDriveways.islandMax_quarter] },
  { id := "41C.3.island.curb", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [10], kind := .prohibition, who := anyP,
    act := "place an island inside the curb line on a concrete curb and gutter street",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.islandOk] },
  { id := "41C.3.island.ditch", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [10], kind := .prohibition, who := anyP,
    act := "place an island \"no closer than six feet\" to the edge of pavement on a street with roadside ditches",
    vals := [⟨"distance from island to edge of pavement", .lt (qty 6 .foot)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.islandDitchLiteral, ``TxLaw.Harris.Rules.RoadsDriveways.island_double_negative],
    issues := [.ambiguous "\"No island shall be placed ... or no closer than six feet to the edge of pavement\": read literally, the double negative forbids every island that is not closer than six feet; the evident reading (used in vals) is that an island may be no closer than six feet"] },
  { id := "41C.3.island.residential", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [10], kind := .prohibition, who := anyP,
    act := "place an island within the right-of-way of a residential street" },
  { id := "41C.3.corner", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [11], kind := .standard,
    act := "a driveway proposed to be located on a corner lot is not located within any portion of public street curb radii" },
  { id := "41C.3.special", src := d3 [12], kind := .procedure, who := ce,
    act := "determine whether a special design is required whenever the driveway may be proposed in a location hazardous to traffic safety",
    issues := [.gap "\"hazardous to traffic safety\" is not defined; the determination is listed among the data the applicant provides"] },
  { id := "41C.3.culvert.3D", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [13], kind := .standard,
    act := "the proposed culvert conforms to Section 3D of these Regulations",
    refs := [.ext "Section 3D of these Regulations"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.section3D_missing],
    issues := [.dangling "Sec 3 has no lettered subsection \"3D\" as published; the culvert rules are in Sec 3 lines 17-34"] },
  { id := "41C.3.separation", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [14], kind := .standard,
    act := "driveways located on the same property are separated",
    vals := [⟨"separation between driveways on the same property", .ge (qty 20 .foot)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.separationOk] },
  { id := "41C.3.sidewalk.design", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit"],
    src := d3 [15], kind := .standard,
    act := "sidewalks constructed in the County right-of-way or easements are constructed in accordance with the Harris County Engineering Department drawings and any subsequent amendments or revisions thereto as promulgated by the County Engineer",
    refs := [drawings] },
  { id := "41C.3.ramp", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit"],
    src := d3 [16], kind := .standard,
    act := "any sidewalk constructed on a corner lot has a wheel chair ramp constructed in accordance with the latest requirements of the Texas Architectural Barriers Act",
    cond := [.fact "the sidewalk is on a corner lot"],
    except := [.fact "the ramp is already in place"],
    refs := [aba, .stateCh .GV "469", .state .GV "469.001"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.rampRequired],
    issues := [abaStale] }]

def c41C3b : List Norm := [
  { id := "41C.3.culvert.data", hence := ["41C.3.review"],
    src := d3 [17, 19], kind := .obligation, who := applicant, whom := some ce,
    act := "when an application for only a culvert is filed, provide the County Engineer with the data needed to determine whether the culvert will provide ultimate access to a single family dwelling or will serve another type of land use",
    issues := [.differs (.county 41 "Sec_3_General_Provisions" [3]) "D386" "the culvert-only version of line 3: adds \"only\" and drops \"driveway with or without\" and \"or sidewalk\""] },
  { id := "41C.3.culvert.stake", hence := ["41C.3.review"],
    src := d3 [18], kind := .obligation, who := applicant,
    act := "show the location of the culvert by staking the beginning and the end of the proposed culvert on the ground and showing the distance from the nearest property corner or intersecting street or road" },
  { id := "41C.3.culvert.type", hence := ["41C.3.review"],
    src := d3 [20], kind := .obligation, who := applicant,
    act := "provide the data needed to determine the type of culvert structure" },
  { id := "41C.3.culvert.concrete", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [20], kind := .standard,
    act := "all culverts are constructed of reinforced concrete",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.pipeOk] },
  { id := "41C.3.culvert.pipe", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [20], kind := .standard,
    act := "all pre-cast conduits or pipe are new, tongue and groove, reinforced Class III pipe; bell ended pipe shall not be used",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.pipeOk, ``TxLaw.Harris.Rules.RoadsDriveways.bell_end_fails],
    issues := [.typo "\"tongue and grove\" for \"tongue and groove\""] },
  { id := "41C.3.culvert.used", src := d3 [20], kind := .exemption, who := .inferred ce,
    act := "an exception may be granted for the use of used reinforced concrete pipe for residential use only",
    cond := [.fact "an inspection of the pipe by a County Commissioner's Precinct Superintendent and the County Engineer determines that the quality of the used pipe is equivalent to new pipe"],
    refs := [.norm "41C.3.culvert.pipe"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.used_pipe_residential_only],
    issues := [.gap "passive voice: the text does not say who grants the exception; read as the County Engineer, who issues the permits (Sec 3 line 36) and takes part in the inspection of the pipe"] },
  { id := "41C.3.len.sf.walk", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [21, 22, 23], kind := .standard,
    act := "length of a proposed culvert for a walkway serving a single family dwelling",
    vals := [⟨"culvert length", .ge (qty 1 (.item "joint of pipe"))⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.lengthOk] },
  { id := "41C.3.len.sf.drive", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [22, 24, 25], kind := .standard,
    act := "length of a proposed culvert for a driveway serving a single family dwelling",
    vals := [⟨"culvert length", .between (qty 16 .foot) (qty 40 .foot)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.lengthOk, ``TxLaw.Harris.Rules.RoadsDriveways.sf_culvert_within_other] },
  { id := "41C.3.len.other", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [26, 27], kind := .standard,
    act := "length of a proposed culvert for all other driveways",
    vals := [⟨"culvert length", .between (qty 16 .foot) (qty 100 .foot)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.lengthOk] },
  { id := "41C.3.inlets", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [28], kind := .standard,
    act := "inlets are spaced 50 feet or in the mid-point of any culvert over 50 feet in length",
    cond := [.cmp "culvert length" (.gt (qty 50 .foot))],
    vals := [⟨"inlet spacing", .eq (qty 50 .foot)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.inletsRequired],
    issues := [.ambiguous "\"spaced 50 feet or in the mid-point\" does not say who chooses between spacing at 50 feet and a single mid-point inlet"] },
  { id := "41C.3.len.street", src := d3 [29, 30], kind := .power, who := ce,
    act := "determine the length of culverts for new street crossings or connections to existing streets",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.lengthOk] },
  { id := "41C.3.bedding", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [31], kind := .standard,
    act := "all culverts are bedded and backfilled with cement stabilized sand from a point six inches below the culvert to one foot below the subgrade of the proposed driveway",
    vals := [⟨"bedding depth below the culvert", .eq (qty 6 .inch)⟩,
             ⟨"top of backfill below the driveway subgrade", .eq (qty 1 .foot)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.stabilizedSandRequired] },
  { id := "41C.3.bedding.exempt", src := d3 [31], kind := .exemption,
    act := "temporary culverts, culverts used for access to property used for agricultural purposes and culverts for access to single family dwellings are exempt from the cement stabilized sand requirement",
    refs := [.norm "41C.3.bedding"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.stabilizedSandRequired] },
  { id := "41C.3.review", src := d3 [32, 33, 34], kind := .procedure, who := ce,
    act := "review the application and supporting information and determine the size of culvert and whether the proposed culvert conforms to all other requirements of these regulations",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.culvertApproved] },
  { id := "41C.3.diameter", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d3 [33], kind := .standard,
    act := "minimum culvert diameter (bracketed in the text)",
    vals := [⟨"culvert diameter", .ge (qty 18 .inch)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.minDiameterIn] },
  { id := "41C.3.term", lest := ["41C.5.contempt"],
    src := d3 [35], kind := .deadline, who := .role "permittee",
    act := "permits stipulate that construction pursuant to the permit will be commenced within six months and be completed within nine months from the date of the permit",
    timing := [.within (qty 6 .month) "the date of the permit (commencement)",
               .within (qty 9 .month) "the date of the permit (completion)"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.withinTerm] },
  { id := "41C.3.norefund", src := d3 [35], kind := .prohibition, who := .county,
    act := "refund fees collected for permits (permits shall stipulate that the fees are not refundable)",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.refundableBySentence1],
    issues := [.conflict (.county 41 "Sec_3_General_Provisions" [35]) "the next sentence lets inspection fees be refunded on written request and Court approval (refund_sentences_conflict)"] },
  { id := "41C.3.refund.inspection", src := d3 [35], kind := .power, who := cc,
    act := "approve the refund of inspection fees; inspection fees may only be refunded upon written request by the permittee and after approval by Commissioners Court",
    cond := [.fact "written request by the permittee"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.refundableBySentence2, ``TxLaw.Harris.Rules.RoadsDriveways.refund_sentences_conflict],
    issues := [.conflict (.county 41 "Sec_3_General_Provisions" [35]) "the preceding sentence says fees collected for permits shall not be refundable"] },
  { id := "41C.3.refund.permitfee", src := d3 [35], kind := .prohibition, who := .county,
    act := "refund permit fees",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.permit_fee_never_refunded] },
  { id := "41C.3.obtain", lest := ["41C.5.attempt", "41C.5.enjoin.nopermit", "41C.5.remove"],
    src := d3 [36], kind := .obligation, who := anyP, whom := some ce,
    act := "obtain permits for the installation of driveways, sidewalks or culverts from the County Engineer prior to the start of construction",
    timing := [.priorTo "the start of construction"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.permitRequired] },
  { id := "41C.3.exempt.curb", src := d3 [36, 37], kind := .exemption,
    act := "no permit is required for the repairs of driveways constructed on concrete curb and gutter public streets prior to May 10, 1988",
    vals := [⟨"construction date of the driveway", .lt (date 1988 5 10)⟩],
    refs := [.norm "41C.3.obtain"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.exempt, ``TxLaw.Harris.Rules.RoadsDriveways.ditch_repairs_need_permit] },
  { id := "41C.3.exempt.offlog", src := d3 [38], kind := .exemption,
    act := "no permit is required for the repair, replacement or installation of culverts on roads that are not on the County's Road and Bridge Units and Sections Log",
    refs := [.norm "41C.3.obtain", rbLog],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.exempt] },
  { id := "41C.3.exempt.sidewalk", src := d3 [39], kind := .exemption,
    act := "no permit is required for the repair of sidewalks constructed prior to November 1, 2005",
    vals := [⟨"construction date of the sidewalk", .lt (date 2005 11 1)⟩],
    refs := [.norm "41C.3.obtain"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.exempt, ``TxLaw.Harris.Rules.RoadsDriveways.sidewalk_cutoff_before_implementation],
    issues := [.ambiguous "the cut-off (November 1, 2005) is two weeks before the November 15, 2005 implementation date; sidewalks built in between are neither exempt nor clearly subject to the new regulations"] },
  { id := "41C.3.conformance", src := d3 [40], kind := .obligation, who := ce,
    act := "require, in all permits issued for the construction of driveways, sidewalks or culverts on a County or public easement or right-of-way, conformance with these Regulations including Harris County Engineering Department Drawings and any subsequent amendments or revisions thereto as promulgated by the County Engineer",
    refs := [drawings] },
  { id := "41C.3.forms", src := d3 [41], kind := .obligation, who := ce,
    act := "promulgate forms to be used in the administration of these Regulations",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.formsBy] }]

def c41C4 : List Norm := [
  { id := "41C.4.curb", src := d4 [1], kind := .procedure, who := .inferred .county,
    act := "driveways connecting to concrete curb and gutter roadways are inspected after the placement of reinforcing steel and prior to the placing of concrete, and again after the concrete placement, for conformance with County standards",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.curbDrivewaySequenceOk, ``TxLaw.Harris.Rules.RoadsDriveways.inspectionsRequired],
    issues := [.gap "passive voice: the inspecting party is not named; read as Harris County, which Sec 4 lines 4-5 name for the culvert grade stakes and inspection (Sec 4 line 8 also lets the County Engineer make additional inspections)"] },
  { id := "41C.4.asphalt", src := d4 [2], kind := .procedure,
    act := "driveways connecting to asphalt roadways without curbs and gutters are inspected after the placement of materials for conformance with the geometric requirements of these Regulations",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.inspectionsRequired] },
  { id := "41C.4.culvert.stakes", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d4 [3, 4], kind := .prohibition, who := anyP,
    act := "set culverts before grade stakes are provided by Harris County",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.culvertSequenceOk] },
  { id := "41C.4.culvert.backfill", lest := ["41C.5.attempt", "41C.5.enjoin.offpermit", "41C.5.remove"],
    src := d4 [5], kind := .prohibition, who := anyP,
    act := "backfill culverts before an inspection is conducted by Harris County to determine that the elevation and grade of the culverts have been correctly set",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.culvertSequenceOk] },
  { id := "41C.4.culvert.final", src := d4 [6], kind := .procedure,
    act := "culverts are also inspected upon completion of the placement of cement stabilized backfill and prior to commencement of driveway construction",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.culvertSequenceOk] },
  { id := "41C.4.special", src := d4 [7], kind := .procedure,
    act := "all driveways requiring special geometric design are inspected for conformance with drawings" },
  { id := "41C.4.additional", src := d4 [8], kind := .power, who := ce,
    act := "make any additional inspections deemed necessary to administer these Regulations" },
  { id := "41C.4.sidewalk", src := d4 [9], kind := .procedure,
    act := "sidewalks are inspected after placement of concrete; the inspection verifies nominal thickness of concrete and compliance with the Architectural Barriers Act, and covers location, slope and obstruction by improperly elevated manholes, water valves, etc.",
    refs := [aba, .stateCh .GV "469", .state .GV "469.001"],
    issues := [abaStale, .typo "\"compliance with the with the Architectural Barriers Act\""] }]

def c41C5 : List Norm := [
  { id := "41C.5.charge", src := d5 [1], kind := .obligation, who := ce,
    act := "enforce these Regulations (is charged with their enforcement)" },
  { id := "41C.5.attempt", src := d5 [1], kind := .obligation, who := ce,
    act := "attempt to obtain compliance with these Regulations",
    cond := [.fact "a person violates any provision of these Regulations"] },
  { id := "41C.5.report", src := d5 [1], kind := .power, who := ce, whom := some cc,
    act := "report to the Commissioners Court, after which the remedies of Sec 5(a)-(c) may be pursued",
    cond := [.fact "the County Engineer is unable to obtain compliance within a reasonable time"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.remediesOpen],
    issues := [.gap "\"a reasonable time\" is not quantified"] },
  { id := "41C.5.enjoin.nopermit", src := d5 [2], kind := .power, who := cc, whom := some .countyAttorney,
    act := "direct the County Attorney to file suit to enjoin the violation of these Regulations",
    cond := [.fact "a person engages in the construction or repair of a driveway, sidewalk or culvert crossing a County easement or right-of-way without a permit",
             .fact "the County Engineer is unable to obtain compliance within a reasonable time (the lead-in of Sec 5 line 1 to the remedies)"],
    sanctions := [.injunction],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.injunctionAvailable],
    issues := [.ambiguous "Sec 5 line 1 says the County Engineer \"may so report\" to Commissioners Court \"and the following remedies may be pursued\": whether the inability to obtain compliance, or the report, is a precondition of the remedy is not stated"] },
  { id := "41C.5.enjoin.offpermit", src := d5 [3], kind := .power, who := cc, whom := some .countyAttorney,
    act := "direct the County Attorney to file suit to enjoin the violation of these Regulations",
    cond := [.fact "a person engages in the construction or repair of a driveway, sidewalk or culvert in any manner except as specified in the permit issued therefor by the County Engineer",
             .fact "the County Engineer is unable to obtain compliance within a reasonable time (the lead-in of Sec 5 line 1 to the remedies)"],
    sanctions := [.injunction],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.injunctionAvailable],
    issues := [.ambiguous "Sec 5 line 1 says the County Engineer \"may so report\" to Commissioners Court \"and the following remedies may be pursued\": whether the inability to obtain compliance, or the report, is a precondition of the remedy is not stated"] },
  { id := "41C.5.remove", src := d5 [4], kind := .power, who := cc, whom := some (.role "landowner"),
    act := "order the landowner to remove or repair the driveway or culvert at the landowner's expense",
    cond := [.any [.fact "a person engages in the construction of a driveway, sidewalk or culvert crossing a County easement or right-of-way without a permit",
                   .fact "a person engages in the construction or repair of a driveway or culvert in any manner except as specified in the permit"],
             .fact "the County Engineer is unable to obtain compliance within a reasonable time (the lead-in of Sec 5 line 1 to the remedies)"],
    sanctions := [.abatementAtCost "the landowner removes or repairs the driveway or culvert at the landowner's expense"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.removalOrderAvailable, ``TxLaw.Harris.Rules.RoadsDriveways.removal_order_narrower],
    issues := [.ambiguous "Sec 5 line 1 says the County Engineer \"may so report\" to Commissioners Court \"and the following remedies may be pursued\": whether the inability to obtain compliance, or the report, is a precondition of the remedy is not stated", .gap "the removal order reaches unpermitted construction but not unpermitted repair, and reaches only \"the driveway or culvert\" although an unpermitted sidewalk triggers it; Sec 5(a)-(b) reach all three"] },
  { id := "41C.5.certify", lest := ["41C.5.contempt"],
    src := d5 [6], kind := .obligation, who := .role "person securing a permit", whom := some cc,
    act := "certify to Commissioners Court that the terms, provisions and conditions of the permit will be complied with" },
  { id := "41C.5.contempt", src := d5 [6], kind := .penalty,
    act := "violation of the certification to Commissioners Court constitutes contempt of Commissioners Court",
    sanctions := [.contempt],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.contempt] },
  { id := "41C.5.punish", src := d5 [7], kind := .power, who := cc,
    act := "if it finds a person guilty of contempt, enter such orders consistent with general law as it deems appropriate to punish the person guilty of contempt",
    sanctions := [.contempt] },
  { id := "41C.5.enforce", src := d5 [7], kind := .power, who := cc,
    act := "enter such order and further orders enforceable by civil and criminal contempt, consistent with its authority under general law, as it deems necessary to enforce and protect its jurisdiction over the matter and to uphold the integrity of these Regulations",
    sanctions := [.contempt] },
  { id := "41C.5.procedure", src := d5 [8], kind := .procedure, who := cc,
    act := "conduct contempt proceedings consistently with procedures in actions before other courts in this state for enforcement of court orders and for the protection of the jurisdiction of courts by process of contempt" },
  { id := "41C.5.notice", src := d5 [8], kind := .deadline, who := .unspecified, whom := some (.role "person charged with contempt"),
    act := "give the person notice of the contempt proceeding by certified or registered mail, return receipt requested",
    timing := [.before (qty 10 .day) "the contempt proceeding"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.contemptNoticeOk],
    issues := [.ambiguous "\"10 days notice\" is read as at least 10 days before the proceeding; whether calendar days, and from mailing or receipt, is not stated"] }]

def c41C6to10 : List Norm := [
  { id := "41C.6.basis", src := d6 [1], kind := .procedure,
    act := "an appeal for exception to these Regulations will be considered on the basis of Sec 6 and only after good and sufficient cause has been demonstrated by the applicant for an exception",
    cond := [.fact "good and sufficient cause has been demonstrated by the applicant"] },
  { id := "41C.6.appeal", hence := ["41C.6.findings"],
    src := d6 [2], kind := .permission, who := applicant, whom := some ce,
    act := "upon denial of permit, appeal the County Engineer's decision by stating and submitting his reasons in writing to the County Engineer",
    timing := [.within (qty 10 .day) "the denial of the permit"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.appealTimely] },
  { id := "41C.6.findings", hence := ["41C.6.copy", "41C.6.appear"],
    src := d6 [3], kind := .deadline, who := ce, whom := some cc,
    act := "review the appeal, reduce his findings to writing and submit his findings and recommendation to Commissioners Court",
    timing := [.within (qty 15 .day) "receipt of the appeal"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.engineerDeadline, ``TxLaw.Harris.Rules.RoadsDriveways.appeal_timeline] },
  { id := "41C.6.copy", src := d6 [3], kind := .obligation, who := .inferred ce, whom := some applicant,
    act := "provide the applicant with a copy of the County Engineer's recommendations",
    issues := [.gap "passive voice: who provides the copy, and when, is not stated; read as the County Engineer, who prepares the recommendations and submits them to Commissioners Court"] },
  { id := "41C.6.appear", src := d6 [3], kind := .permission, who := applicant, whom := some cc,
    act := "appear before Commissioners Court to support his appeal",
    issues := [.gap "the text does not say how or when Commissioners Court decides the appeal"] },
  { id := "41C.7.records", src := src 41 "Sec_7_Records" [1], kind := .obligation, who := ce,
    act := "maintain all applications and file copies of permits issued pursuant to these Regulations as part of the permanent records of his office",
    model := [``TxLaw.Harris.Rules.RoadsDriveways.mayDiscard] },
  { id := "41C.8.effective", src := src 41 "Sec_8_Effective_Date" [1], kind := .effective,
    act := "these revised Regulations become effective upon adoption by Commissioners Court",
    timing := [.upon "adoption by Commissioners Court"],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.sec8Effective, ``TxLaw.Harris.Rules.RoadsDriveways.effective_dates_agree] },
  { id := "41C.9.severable", src := src 41 "Sec_9_Severability" [1], kind := .severability,
    act := "the provisions of these Regulations are severable; if any word, phrase, clause, sentence, section, provision, or part is held invalid or unconstitutional, it does not affect the validity of the remaining provisions, and Commissioners Court declares its intent that the Regulations would have been adopted as to the remaining portions regardless of the invalidity of any part",
    issues := [.differs (.county 24 "Sec_7_Severability" [1]) "D033" "\"regulations\" for \"rules\" throughout, adds \"the\" and the cross reference to Chapter 1, Section 11"] },
  { id := "41C.10.fees", src := src 41 "Sec_10_Fees,_Driveways_And_Culverts" [1], kind := .fee, who := applicant,
    act := "pay the fees for permits and inspections in accordance with the fee schedule adopted by Commissioners Court",
    vals := [⟨"permit and inspection fees", .eq (.param "driveway and culvert permit and inspection fee schedule" cc)⟩],
    model := [``TxLaw.Harris.Rules.RoadsDriveways.feeDue] }]

def c41Casides : List Aside := [
  { src := h41C [1], kind := .caption, gloss := "title of the amending order" },
  { src := h41C [8], kind := .caption, gloss := "title of the regulations" },
  { src := d2 [10], kind := .history },
  { src := d3 [42], kind := .history },
  { src := d4 [10], kind := .history },
  { src := d5 [5], kind := .editorNote,
    gloss := "bracketed note: Loc. Gov't Code § 81.023 lets Commissioners Court punish contempt by fine not to exceed $25.00 or imprisonment not to exceed 24 hours",
    refs := [.state .LG "81.023"] },
  { src := d5 [9], kind := .history },
  { src := d6 [4], kind := .history },
  { src := src 41 "Sec_7_Records" [2], kind := .history },
  { src := src 41 "Sec_8_Effective_Date" [2], kind := .history },
  { src := src 41 "Sec_9_Severability" [2], kind := .editorNote, gloss := "Cross Reference Chapter 1, Section 11 (Severability)", refs := [ch1s11] },
  { src := src 41 "Sec_9_Severability" [3], kind := .history },
  { src := src 41 "Sec_10_Fees,_Driveways_And_Culverts" [2], kind := .history }]

/-! ## Subchapter 41F: toll road signs -/

def h41F (l : List Nat) : Src := src 41 "Subchapter_41F_-_Toll_Road_Sign_Regulations" l
def f1 (l : List Nat) : Src := src 41 "Sec_1_Scope" l
def f2 (l : List Nat) : Src := src 41 "Sec_2_Definitions,_Toll_Road_Sign_Regulations" l
def f3 (l : List Nat) : Src := src 41 "Sec_3_Sign_Classifications" l
def f4 (l : List Nat) : Src := src 41 "Sec_4_Administration_And_Enforcement" l
def f5 (l : List Nat) : Src := src 41 "Sec_5_Sign_Permits" l
def f6 (l : List Nat) : Src := src 41 "Sec_6_Permit_Application" l
def f8 (l : List Nat) : Src := src 41 "Sec_8_Sign_Removal_And_Relocation;_Permit_Revocation" l
def f9 (l : List Nat) : Src := src 41 "Sec_9_-_Removal_And_Revocation_Procedure" l
def f11 (l : List Nat) : Src := src 41 "Sec_11_Height,_Size,_And_Quantity_Limitations" l
def f12 (l : List Nat) : Src := src 41 "Sec_12_Restrictions_On_Certain_Signs" l
def sec8F : Ref := .county 41 "Sec_8_Sign_Removal_And_Relocation;_Permit_Revocation"
def sec9F : Ref := .county 41 "Sec_9_-_Removal_And_Revocation_Procedure"
def sec13F : Ref := .county 41 "Sec_13_Definition_Of_Offense;_Penalties"
def ch395 : Ref := .stateCh .TN "395"
def i42D (l : List Nat) : Ref := .county 42 "I_Definitions" l
def signResp : Party := .anyOf [.role "owner", .role "lessee", .role "permittee", .role "other person responsible for the sign"]
def hearingEx : Party := .official "County Hearing Examiner (a member of Commissioners Court appointed by Commissioners Court as hearing examiner)"
def sqft (n : Nat) : Qty := qty n .sqFoot

def c41F1to3 : List Norm := [
  { id := "41F.1.scope", src := f1 [1], kind := .scope,
    act := "these Regulations apply to all signs, as defined herein, which are visible from the main-traveled way of a toll road within Harris County and are erected for the purpose of having the message seen from the main-traveled way of a toll road within Harris County",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.inScope] },
  { id := "41F.1.authority", src := f1 [2], kind := .record, who := cc,
    act := "adopted these Regulations acting as the governing body of the Harris County Toll Road Authority of Harris County, pursuant to Chapter 395 of the Texas Transportation Code",
    refs := [ch395] },
  { id := "41F.2.intro", src := f2 [1], kind := .construction,
    act := "the Sec 2 definitions apply to these Regulations" },
  dfn "41F.2.building" (f2 [2]) "Building" "a structure served by utilities that has normal ingress and egress requirements",
  dfn "41F.2.business" (f2 [3]) "Business"
    "a commercial enterprise, public building or non-profit organization (including but not limited to schools and churches) occupying real property or building(s)",
  dfn "41F.2.cc" (f2 [4]) "Commissioners Court"
    "the Commissioners Court of Harris County, acting as the governing body of the Harris County Toll Road Authority of Harris County"
    (refs := [ch1s2 [4]]),
  dfn "41F.2.ce" (f2 [5]) "County Engineer"
    "the Harris County Engineer or the Harris County Engineer's designated agents and employees responsible for administrating and enforcing these Regulations as provided in Section 4"
    (refs := [ch1s2 [8], .county 41 "Sec_4_Administration_And_Enforcement" [2]]),
  dfn "41F.2.tollroad" (f2 [6]) "County Toll Road"
    "any toll road in Harris County which was constructed pursuant to Chapter 284 of the Texas Transportation Code"
    (refs := [.stateCh .TN "284"]) (model := [``TxLaw.Harris.Rules.SignsTollRoad.isCountyTollRoad]),
  dfn "41F.2.frontage" (f2 [7]) "Frontage"
    "that portion of any tract of land that abuts a public road or street right of way or permanent access easement",
  dfn "41F.2.grade" (f2 [8]) "Grade" "the natural level of the ground upon which the sign structure is placed",
  dfn "41F.2.mip" (f2 [9]) "Motorist Information Panel"
    "a rectangular panel placed on a toll road that contains at least one business sign advertising a business available within a certain distance of that interchange as authorized under Chapter 395 of the Texas Transportation Code"
    (refs := [ch395]) (issues := [.gap "\"a certain distance\" is not stated"]),
  dfn "41F.2.offpremise" (f2 [10]) "Off-Premise Sign"
    "a sign displaying advertising that pertains to a business, person, organization, activity, event, place, service, or product not principally located or primarily manufactured or sold on the premises on which the sign is located"
    (issues := [.typo "\"on which the sign in located\""]),
  dfn "41F.2.onpremise" (f2 [11]) "On-Premise Sign"
    "a freestanding sign identifying or advertising a business, person or activity, and installed and maintained on the same premises as the business, person, or activity"
    (refs := [i42D [2]]) (model := [``TxLaw.Harris.Rules.SignsTollRoad.isOnPremise]),
  dfn "41F.2.person" (f2 [12]) "Person" "an individual, corporation, association, or any other entity"
    (refs := [ch1s2 [34]]),
  dfn "41F.2.sign" (f2 [13]) "Sign"
    "a structure, display, light device, figure, painting, drawing, message, plaque, poster, billboard, logo or other thing designed, intended, or used to advertise or inform, including but not limited to strings, pennants, flags, twirlers, propellers, flares, balloons, noise creating wind devices, inflatable displays and similar devices of carnival character, including wind devices activated by natural or artificial means"
    (refs := [i42D [1]]),
  dfn "41F.2.structure" (f2 [14]) "Sign Structure"
    "any structure which supports or is capable of supporting any sign; it may be a single pole and may or may not be an integral part of a building",
  dfn "41F.2.visible" (f2 [15]) "Visible"
    "in connection with visibility of a sign from a County Toll Road: any message bearing part of the sign is legible from a County Toll Road"
    (model := [``TxLaw.Harris.Rules.SignsTollRoad.visible]),
  { id := "41F.2.visible.presume", src := f2 [15], kind := .construction,
    act := "any sign within 660 feet of the edge of pavement of the main-traveled way of a County Toll Road is presumed visible from that road and erected for the purpose of having the message seen from the main-traveled way; there is no presumption that signs beyond 660 feet are not visible",
    vals := [⟨"distance from edge of pavement of the main-traveled way", .le (qty 660 .foot)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.visible, ``TxLaw.Harris.Rules.SignsTollRoad.inScope],
    issues := [.ambiguous "\"within 660 feet\" is read as at most 660 feet"] },
  { id := "41F.3.types", src := f3 [2], kind := .construction,
    act := "to enforce these Regulations, all signs, whether off-premise or on-premise, are classified into one of the following types: berm, marquee, projecting, roof, wall" },
  dfn "41F.3.berm" (f3 [3]) "Berm Sign"
    "any sign whose components are permanently affixed, constructed with any combination of masonry, wood, concrete, rock, metal or plastic with the sign structure and/or embellishments beginning at grade, or within six inches of grade and, if illuminated, permanently wired for low intensity lighting"
    (model := [``TxLaw.Harris.Rules.SignsTollRoad.isBerm]),
  dfn "41F.3.marquee" (f3 [4]) "Marquee sign"
    "a projecting sign attached to or hung from a canopy or covered structure projecting from and supported by a frame or pipe support extending beyond a building",
  dfn "41F.3.projecting" (f3 [5]) "Projecting sign"
    "any sign which is affixed to any building wall or structure and extends beyond the building wall or structure more than 12 inches"
    (model := [``TxLaw.Harris.Rules.SignsTollRoad.isProjecting]),
  dfn "41F.3.roof" (f3 [6]) "Roof sign" "any sign erected, constructed or maintained above the roof of any building",
  dfn "41F.3.wall" (f3 [7]) "Wall sign" "any sign affixed to or painted upon the wall of any building",
  { id := "41F.3.functions", src := f3 [8], kind := .construction,
    act := "any on-premise or off-premise sign of any type may also be included within one or more of the following classifications according to special functions: electrical, portable, spectacular, temporary",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.specialFunctions] },
  dfn "41F.3.electrical" (f3 [9]) "Electrical sign"
    "any sign containing electrical wiring or utilizing electric current, but not including signs illuminated by an exterior light source",
  dfn "41F.3.portable" (f3 [10]) "Portable sign"
    "any sign designed or constructed to be easily moved from one location to another, including signs mounted upon or designed to be mounted upon a trailer, bench, wheeled carrier, or other non-motorized mobile structure; a portable sign with its wheels removed is still a portable sign; trailer signs and signs on benches are portable signs"
    (model := [``TxLaw.Harris.Rules.SignsTollRoad.isPortable]),
  dfn "41F.3.spectacular" (f3 [11]) "Spectacular sign"
    "any sign which has automatically changing advertising, which contains glaring or rotating strobe lights, spot lights, or flashing or blinking lights, or which moves, rotates, or has any moving parts whatsoever"
    (model := [``TxLaw.Harris.Rules.SignsTollRoad.isSpectacular]),
  { id := "41F.3.spectacular.change", src := f3 [11], kind := .construction,
    act := "a changing message that does not change more than once every five minutes is not \"automatically changing advertising\"",
    vals := [⟨"interval between message changes", .ge (qty 5 .minute)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.isSpectacular] },
  dfn "41F.3.temporary" (f3 [12]) "Temporary sign"
    "any sign constructed of cloth, canvas, light fabric, cardboard, wallboard, or other light materials; portable signs are not temporary signs"
    (model := [``TxLaw.Harris.Rules.SignsTollRoad.isTemporary])]

def c41F4 : List Norm := [
  { id := "41F.4.duties", src := f4 [2], kind := .obligation, who := ce,
    act := "enforce and carry out all provisions of these Regulations (authorized and directed), including issuing permits, insuring that all signs comply, making necessary inspections, initiating appropriate action to correct noncompliance, and investigating complaints of alleged violations" },
  { id := "41F.4.powers", src := f4 [4], kind := .power, who := ce,
    act := "administer and enforce these Regulations" },
  { id := "41F.4.inspect", src := f4 [4], kind := .power, who := ce,
    act := "inspect and approve every sign for which a permit is required (every such sign is subject to the County Engineer's inspection and approval)" },
  { id := "41F.4.stop.power", src := f4 [5], kind := .power, who := ce,
    act := "issue a written stop order and notice on work on any sign which violates these Regulations",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.stopOrderValid] },
  { id := "41F.4.stop.cease", lest := ["41F.4.punish", "41F.4.revoke", "41F.4.equity"],
    src := f4 [5], kind := .obligation, who := .role "person doing work on the sign",
    act := "cease work on the sign immediately",
    cond := [.fact "notice and issuance of a stop order from the County Engineer"],
    timing := [.upon "notice and issuance of the stop order"] },
  { id := "41F.4.stop.form", src := f4 [5], kind := .standard, who := ce,
    act := "the notice and the stop order are in writing, given to the permit holder or permit applicant, or to the designated agent of the permit holder or applicant, or to the person doing the work, and state the conditions under which work may be resumed",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.stopOrderValid] },
  { id := "41F.4.stop.enforce", src := f4 [5], kind := .obligation, who := ce,
    act := "after issuing a stop order, initiate enforcement proceedings as necessary to obtain compliance, including but not limited to the revocation of any permit issued for the sign consistent with Section 8",
    refs := [sec8F],
    issues := [.ambiguous "revocation \"consistent with Section 8\": Sec 8 grants the power to revoke but the notice and hearing procedure is in Sec 9"] },
  { id := "41F.4.revoke", src := f4 [6], kind := .power, who := ce,
    act := "revoke all permits authorized by these Regulations for violations of any provisions of these Regulations pursuant to Section 8",
    refs := [sec8F],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.mayRevoke] },
  { id := "41F.4.punish", src := f4 [8], kind := .penalty,
    act := "any person violating any provision of these Regulations is punished according to Section 13",
    sanctions := [.offense (some .classC)], refs := [sec13F] },
  { id := "41F.4.equity", src := f4 [8], kind := .power, who := .countyAttorney,
    act := "take all equitable actions to assure compliance with these Regulations",
    cond := [.fact "upon the written request of the County Engineer"],
    sanctions := [.injunction] },
  { id := "41F.4.appeal", hence := ["41F.4.appeal.hearing"],
    src := f4 [10], kind := .permission, who := anyP,
    act := "appeal a decision of the County Engineer's Office by delivering notice of appeal to the County Engineer's Office",
    timing := [.within (qty 30 .day) "the decision"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.appealTimely] },
  { id := "41F.4.appeal.hearing", src := f4 [10], kind := .obligation, who := hearingEx,
    act := "hold a hearing on the decision, giving the appealing party the opportunity to present relevant facts and legal arguments" },
  { id := "41F.4.examiner", src := f4 [10], kind := .composition, who := hearingEx,
    act := "the County Hearing Examiner is a member of Commissioners Court appointed by Commissioners Court as hearing examiner" },
  { id := "41F.4.apa", src := f4 [10], kind := .procedure, who := hearingEx,
    act := "hold the hearing in accordance with the Administrative Procedure Act, Texas Government Code Sections 2001.001-2001.902, as amended",
    refs := [.stateCh .GV "2001", .state .GV "2001.001", .state .GV "2001.902"] },
  { id := "41F.4.variance", src := f4 [12], kind := .power, who := cc, whom := some applicant,
    act := "in its sole discretion, grant an applicant a variance as to one or more of these regulations",
    cond := [.fact "the general purpose of this order is maintained",
             .fact "compliance would create undue hardship on the applicant due to unusual situations which make strict compliance unfeasible"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.varianceGranted] },
  { id := "41F.4.variance.criteria", src := f4 [12, 13, 14, 15], kind := .power, who := cc,
    act := "consider, among other criteria: economic hardship of the applicant caused by compliance; the effect of compliance or non-compliance on adjacent land; the use of the applicant's land and adjacent land; and the aesthetic and safety effects of compliance or noncompliance" },
  { id := "41F.4.variance.request", src := f4 [16], kind := .procedure, who := .role "person desiring a variance", whom := some ce,
    act := "submit a written request to the County Engineer office citing the specific regulation from which a variance is sought, the specific facts or reasons a variance is needed, and all possible effects of the variance",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.VarianceRequest] },
  { id := "41F.4.variance.hearing", src := f4 [16], kind := .procedure, who := .official "hearing examiner appointed by Commissioners Court",
    act := "conduct the variance process in a public hearing posted in accordance with the Texas Open Meetings Act",
    refs := [.stateCh .GV "551", .ext "Texas Open Meetings Act"] },
  { id := "41F.4.variance.recommend", src := f4 [16], kind := .power, who := .official "hearing examiner appointed by Commissioners Court", whom := some cc,
    act := "recommend the granting of the requested variance or alternative variances to Commissioners Court" },
  { id := "41F.4.variance.vote", src := f4 [16], kind := .composition, who := cc,
    act := "a variance may only be granted by a majority of the Commissioners Court present at the meeting at which the variance is presented",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.varianceGranted] },
  { id := "41F.4.variance.findings", src := f4 [16], kind := .obligation, who := cc,
    act := "base the variance on specific findings incorporated in the official minutes of the meeting at which the variance is granted" }]

/-- A § 5 exception: no permit is required for the sign described. -/
def exc (id : String) (l : List Nat) (act : String) (vals : List Val := []) (cond : List Cond := [])
    (timing : List Timing := []) (refs : List Ref := []) (model : List Lean.Name := [])
    (issues : List Issue := []) : Norm :=
  { id := id, src := f5 l, kind := .exemption, act := "no permit is required for " ++ act,
    vals := vals,
    cond := .fact "listed in Sec 5 \"Exceptions\" under \"the following on-premise signs\"" :: cond,
    timing := timing, refs := .norm "41F.5.permit" :: refs,
    model := ``TxLaw.Harris.Rules.SignsTollRoad.exceptionApplies :: model, issues := issues }

/-- A § 5 "No permit may be granted for the following" item. -/
def noPermit (id : String) (l : List Nat) (what : String) (except : List Cond := [])
    (refs : List Ref := []) (model : List Lean.Name := []) (issues : List Issue := []) : Norm :=
  { id := id, src := f5 l, kind := .prohibition, who := ce,
    act := "grant a permit for " ++ what, except := except, refs := refs,
    model := ``TxLaw.Harris.Rules.SignsTollRoad.prohibited :: model, issues := issues }

/-- A § 5 prohibited-sign item printed after the "no permit" list. -/
def banned (id : String) (l : List Nat) (what : String) (except : List Cond := [])
    (issues : List Issue := []) : Norm :=
  { id := id, src := f5 l, kind := .prohibition, who := anyP,
    act := "erect or maintain " ++ what, except := except,
    model := [``TxLaw.Harris.Rules.SignsTollRoad.prohibited],
    issues := .ambiguous "printed under \"Prohibited Signs\" after the \"No permit may be granted for the following\" list; read as a prohibition of the sign, it may instead be one more item for which no permit may be granted" :: issues }

def c41F5a : List Norm := [
  { id := "41F.5.permit", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.4.stop.power", "41F.4.equity"],
    src := f5 [2], kind := .prohibition, who := anyP,
    act := "erect, construct, reconstruct, alter, maintain or use a sign visible from the main-traveled way of a County toll road for the purpose of having the message seen from the main-traveled way without first having secured a written permit from the County Engineer",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.permitRequired] },
  exc "41F.5.exc.glass" [4] "on-premise signs painted on glass surfaces or windows or doors less than 40 square feet in size"
    (vals := [⟨"sign area", .lt (sqft 40)⟩])
    (model := [``TxLaw.Harris.Rules.SignsTollRoad.forty_square_feet_boundary])
    (issues := [.ambiguous "\"less than 40 square feet\" here and \"not over 40 square feet\" for construction signs: a 40 sq ft window sign needs a permit, a 40 sq ft construction sign does not"]),
  exc "41F.5.exc.gov" [5] "signs erected by the County, the State of Texas (including its political subdivisions such as cities and school districts), or the Federal Government, and the lessees of such governmental entities"
    (issues := [.ambiguous "listed under \"the following on-premise signs\", but governmental signs need not be on-premise"]),
  exc "41F.5.exc.rail" [6] "railroad safety signs",
  exc "41F.5.exc.legal" [7] "legal notices and house numbers",
  exc "41F.5.exc.construction" [8] "signs explaining that a building or other structure is under repair or construction or advertising the sale, rental, or future development of the premises"
    (vals := [⟨"sign area", .le (sqft 40)⟩])
    (cond := [.fact "the signs comply with all other provisions of these regulations related to height and placement"])
    (model := [``TxLaw.Harris.Rules.SignsTollRoad.forty_square_feet_boundary]),
  exc "41F.5.exc.temporary" [9] "temporary signs"
    (vals := [⟨"temporary signs on any premise per frontage road", .le (qty 1 .count)⟩,
              ⟨"days displayed (consecutive) in any 30 day period", .le (qty 7 .day)⟩,
              ⟨"sign area", .le (sqft 30)⟩])
    (cond := [.fact "the signs are displayed on consecutive days"]),
  exc "41F.5.exc.law" [10] "signs required by Federal, State, or local laws",
  exc "41F.5.exc.election" [11] "signs erected solely for or relating to a public election"
    (vals := [⟨"sign area", .le (sqft 50)⟩])
    (cond := [.fact "the unpermitted sign is located on private property only",
              .fact "the sign is constructed of lightweight material"])
    (timing := [.before (qty 60 .day) "the public election (start of the period)",
                .within (qty 10 .day) "the public election (end of the period)"]),
  exc "41F.5.exc.directional" [12] "on-premise signs setting forth the location of or directions to parking or buildings located on the premises, or regulating the flow of on-premise traffic"
    (vals := [⟨"sign area", .le (sqft 10)⟩]),
  { id := "41F.5.exc.directional.lit", src := f5 [12], kind := .permission, who := .role "owner of an on-premise directional sign",
    act := "light such directional signs, consistent with the requirements of any applicable building codes",
    refs := [.ext "applicable building codes"] },
  exc "41F.5.exc.canopy" [13] "signs which form an integral part of a canopy or marquee entrance and state only the street number"
    (vals := [⟨"sign area", .le (sqft 10)⟩])
    (cond := [.fact "the number of such signs does not exceed the number of entrances for the premises"]),
  exc "41F.5.exc.noncommercial" [14] "signs carrying only non-commercial or non-profit messages"
    (cond := [.fact "the signs conform to the requirements in Sections 10, 11, and 12 of these Regulations"])
    (refs := [.county 41 "Sec_10_Construction_Requirements", .county 41 "Sec_11_Height,_Size,_And_Quantity_Limitations",
              .county 41 "Sec_12_Restrictions_On_Certain_Signs"]),
  exc "41F.5.exc.mip" [15] "\"motorist information panel\" signs authorized by order of Commissioners Court pursuant to Subchapter B of Chapter 395 of the Texas Transportation Code"
    (refs := [ch395, .ext "Subchapter B of Chapter 395, Texas Transportation Code"]),
  noPermit "41F.5.no.nonconforming" [17] "signs which do not conform to these Regulations",
  noPermit "41F.5.no.offpremise" [18] "off-premise signs including billboards, leased signs or other advertising signs"
    (except := [.fact "authorized by an operating permit as provided in this Section"]),
  noPermit "41F.5.no.roof" [19] "roof signs" (model := [``TxLaw.Harris.Rules.SignsTollRoad.roof_prohibited]),
  noPermit "41F.5.no.projecting" [20] "projecting signs"
    (except := [.fact "marquee signs which conform to Section 10"])
    (refs := [.county 41 "Sec_10_Construction_Requirements", .county 41 "Sec_12_Restrictions_On_Certain_Signs" [7]])
    (issues := [.ambiguous "marquee signs must \"conform to Section 10\" (electrical requirements); the marquee construction rules are in Section 12"]),
  noPermit "41F.5.no.motion" [21] "signs employing a stereoptician or motion picture machine",
  noPermit "41F.5.no.lights" [22] "signs containing lights which are not effectively shielded to prevent beams or rays of light from being directed at any portion of the main-traveled way of a County Toll Road",
  noPermit "41F.5.no.spectacular" [23] "spectacular signs"
    (except := [.fact "otherwise conforming signs which use moving or intermittent lights to give time, date, temperature, weather, or stock market reports"]),
  { id := "41F.5.carnival", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f5 [24], kind := .prohibition, who := anyP,
    act := "erect and maintain strings, pennants, flags, twirlers, propellers, flares, balloons, noise creating wind devices, inflatable displays and similar devices of carnival character, including wind devices activated by natural or artificial means",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.prohibited] },
  { id := "41F.5.carnival.govflags", src := f5 [24], kind := .exemption,
    act := "National, State, and local governmental flags as well as flags of other political subdivisions are excepted, provided they are properly displayed from either freestanding or wall-mounted flagpoles",
    refs := [.norm "41F.5.carnival"] },
  { id := "41F.5.carnival.corpflags", src := f5 [25], kind := .exemption,
    act := "corporate and institutional flags properly displayed from permanently located freestanding or wall mounted flagpoles are excepted",
    vals := [⟨"flags per frontage road", .le (qty 1 .count)⟩, ⟨"flags per premises", .le (qty 2 .count)⟩],
    refs := [.norm "41F.5.carnival"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.corporateFlagsOk] },
  { id := "41F.5.carnival.holiday", src := f5 [26], kind := .exemption,
    act := "holiday decorations in season are excepted, provided they are removed within 20 calendar days of the passing holiday to which they pertain",
    timing := [.within (qty 20 .calendarDay) "the passing holiday to which they pertain"],
    refs := [.norm "41F.5.carnival"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.holidayOk] },
  { id := "41F.5.carnival.opening", src := f5 [27], kind := .exemption,
    act := "streamers, pennants, and displays calling attention to the grand opening of a completely new business are permitted; no premises may use such devices for more than 60 consecutive calendar days",
    timing := [.lasting (qty 60 .calendarDay)],
    refs := [.norm "41F.5.carnival"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.grandOpeningOk] },
  { id := "41F.5.carnival.noncommercial", src := f5 [28], kind := .exemption,
    act := "displays used strictly for non-commercial or non-profit purposes are excepted, provided they conform to applicable building, fire, and safety codes, and contain no flashing, blinking, or searching lights or mechanically moving parts",
    refs := [.norm "41F.5.carnival", .ext "applicable building, fire, and safety codes"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.nonCommercialDisplayOk] },
  { id := "41F.5.portable", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f5 [29], kind := .prohibition, who := anyP,
    act := "place a portable sign as defined in Section 3(b)(2) along any Harris County Toll Road",
    refs := [.county 41 "Sec_3_Sign_Classifications" [10]],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.portable_prohibited, ``TxLaw.Harris.Rules.SignsTollRoad.portable_is_3b2],
    issues := [.dangling "Sec 3 has no subsection labels as published; \"Section 3(b)(2)\" is taken to be the portable sign definition, the second special-function class"] },
  { banned "41F.5.ban.sight" [30] "signs obstructing the view of motorists entering or exiting roads, railroads, on-ramps, off-ramps or toll roads, or interfering with the driver's view of approaching, merging or intersecting traffic"
    with lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"] },
  { banned "41F.5.ban.imitation" [31] "any non-governmental sign resembling a public safety warning or traffic sign"
    with lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"] },
  { banned "41F.5.ban.natural" [32] "signs constructed or maintained upon trees and utility poles or painted or drawn upon natural rock formations or other natural features"
    with lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"] },
  { banned "41F.5.ban.traffic" [33] "signs that obscure or physically interfere with an official traffic control sign, signal or device"
    with lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"] },
  { banned "41F.5.ban.row" [34] "signs within any road or toll road right-of-way"
    (except := [.fact "signs listed in these regulations"])
    with lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"] }]

def c41F5b : List Norm := [
  { id := "41F.5.relocate", src := f5 [36, 37, 38], kind := .permission, who := .role "holder of a valid operating permit for an on-premise sign",
    act := "relocate an on-premise sign which has a valid operating permit and exceeds the height and size limitations of these Regulations on the same premises, notwithstanding this Section",
    cond := [.fact "the sign is removed from its present location because Harris County acquired the property upon which the sign is located through eminent domain or purchase",
             .fact "the sign is relocated at the height and size indicated on the sign's current permit and without any substantial alterations in the construction materials of the sign",
             .fact "the sign otherwise conforms with all other provisions of these Regulations at the time of relocation"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.mayRelocate] },
  { id := "41F.5.relocate.removal", src := f5 [39], kind := .construction,
    act := "nothing in this section restricts the right of the County Engineer to remove the sign pursuant to Section 8",
    refs := [sec8F] },
  { id := "41F.5.existing", src := f5 [39], kind := .exemption,
    act := "any existing sign subject to these Regulations which is authorized through a permit issued under a previous version of these Regulations, including an operating permit, is not in violation so long as the sign remains in compliance with the previously secured permit or these amended Regulations",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.existingSignLawful] },
  { id := "41F.5.existing.newpermit", src := f5 [39], kind := .permission, who := .role "owner of an existing sign",
    act := "secure a new permit for a sign upon submission of an application showing that the sign is in compliance with these Regulations, as amended" },
  { id := "41F.5.reerect", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f5 [40], kind := .prohibition, who := anyP,
    act := "re-erect or reconstruct a sign, or a substantial part thereof, that was blown down, taken down, destroyed, or removed for any purpose other than maintenance or the changing of letters, symbols or other matter on the sign, except in full compliance with these Regulations",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.mustFullyComply] },
  { id := "41F.5.damaged", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f5 [40], kind := .deadline, who := .unspecified,
    act := "fully repair in compliance with these regulations, or completely remove, any sign blown down or damaged",
    timing := [.within (qty 30 .day) "the sign is blown down or damaged"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.damageCured],
    issues := [.gap "passive voice: the text does not say who must repair or remove the sign, nor from what event the 30 days run beyond the sign being blown down or damaged"] },
  { id := "41F.5.cabinet", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f5 [41], kind := .obligation, who := .unspecified,
    act := "bring an existing sign into full compliance with these Regulations upon a voluntary can or cabinet change",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.mustFullyComply],
    issues := [.gap "passive voice: the text does not say who must comply"] },
  { id := "41F.5.subterfuge", src := f5 [43], kind := .penalty,
    act := "any permit secured before or after the effective date of these Regulations through subterfuge and not in full compliance with these Regulations is void",
    sanctions := [.voidPermit],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.voidForSubterfuge] },
  { id := "41F.5.subterfuge.procedure", src := f5 [43], kind := .procedure, who := ce,
    act := "determine whether a permit is void in conformity with the revocation provisions of Section 8 regarding notice and hearing",
    refs := [sec8F, sec9F],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.notice_and_hearing_in_9, ``TxLaw.Harris.Rules.SignsTollRoad.sec8Procedure],
    issues := [.dangling "Section 8 contains no notice or hearing provisions; they are in Section 9"] },
  { id := "41F.5.identify", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f5 [45], kind := .standard,
    who := .inferred (.anyOf [.role "owner", .role "lessee", .role "sign company erecting and maintaining the sign"]),
    act := "every sign for which a permit is required is plainly marked with the name of the owner, lessee or the sign company erecting and maintaining the sign and has affixed a numbered sticker from the County Engineer in a location conspicuous and easily identifiable from an adjacent public street",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.identified],
    issues := [.gap "passive voice: who must mark the sign is not stated; read as the owner, lessee or sign company the text says the name is of"] },
  { id := "41F.5.lapse", src := f5 [47], kind := .deadline, who := .role "permittee",
    act := "a permit for construction of a sign terminates and has no further effect if the sign is not completed within 180 days from the date the permit was issued",
    timing := [.within (qty 180 .day) "the date the permit was issued"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.permitTerminated] }]

def c41F6to13 : List Norm := [
  { id := "41F.6.form", src := f6 [2], kind := .procedure, who := applicant, whom := some ce,
    act := "submit the application for a permit in such form as the County Engineer may prescribe, accompanied by drawings and descriptive data to verify compliance with these Regulations" },
  { id := "41F.6.verify", lest := ["41F.4.revoke", "41F.4.equity"], hence := ["41F.6.issue"],
    src := f6 [2], kind := .obligation, who := .anyOf [.role "owner of the premises", .role "authorized lessee of the premises"],
    act := "execute and verify every application (by the owner of the premises upon which the sign is to be or has been constructed, or the authorized lessee of such premises)",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.mustIssue] },
  { id := "41F.6.issue", src := f6 [2], kind := .obligation, who := ce,
    act := "issue the permit",
    cond := [.fact "the sign's plans and specifications conform to all requirements of these Regulations"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.mustIssue] },
  { id := "41F.6.otherlaw", src := f6 [2], kind := .construction,
    act := "a permit issued under these Regulations does not authorize construction of a sign in violation of any other land use restriction, ordinance, regulation or statute" },
  { id := "41F.6.agent", lest := ["41F.4.revoke", "41F.4.equity"],
    src := f6 [4], kind := .obligation, who := .role "person applying for a permit",
    act := "at all times maintain an office or an agent within Harris County, and file the current address of the office or agent with the County Engineer or the City of Houston",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.serviceOk],
    issues := [.ambiguous "the address may be filed \"with the County Engineer or the City of Houston\": the City is not otherwise part of these county regulations"] },
  { id := "41F.7.repair", lest := ["41F.7.notice", "41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := src 41 "Sec_7_Sign_Maintenance" [1], kind := .standard,
    act := "all signs are kept in good repair and, unless of galvanized or non-corroding metal or treated with appropriate wood preservative, thoroughly painted as often as good maintenance necessitates; all braces, bolts, clips, supporting frame and fastenings are free from deterioration, termite infestation, rot or loosening",
    issues := [.gap "the party responsible for maintenance is not named (the notice goes to the permit holder or authorized agent)"] },
  { id := "41F.7.notice", src := src 41 "Sec_7_Sign_Maintenance" [1], kind := .deadline, who := ce,
    whom := some (.anyOf [.role "permit holder", .agentOf (.role "permit holder")]),
    act := "give written notice to maintain or to remove the sign if any sign is not appropriately maintained; the sign must be maintained or removed within 30 days from the date of the notice",
    timing := [.within (qty 30 .day) "the date of the notice"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.maintenanceDeadline] },
  { id := "41F.8.enforce", src := f8 [2], kind := .power, who := ce, whom := some (.anyOf [.role "property owner", .role "other person responsible for the sign"]),
    act := "initiate enforcement proceedings as authorized in these Regulations, including but not limited to seeking criminal charges, initiating revocation proceedings, or requesting that the County Attorney file suit for injunctive relief",
    cond := [.fact "a sign is installed, erected, constructed or maintained in violation of any provisions of these Regulations"],
    sanctions := [.asProvided (.norm "41F.13.offense") "seeking criminal charges", .revokePermit, .injunction],
    refs := [.norm "41F.13.offense"] },
  { id := "41F.8.nocomp", src := f8 [2], kind := .construction,
    act := "removal of an unlawful sign installed, erected, or constructed in violation of a permit or these Regulations is not subject to the compensation requirements of Chapter 395 of the Transportation Code",
    refs := [ch395],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.compensationOwed, ``TxLaw.Harris.Rules.SignsTollRoad.unlawful_no_compensation] },
  { id := "41F.8.existing", src := f8 [4], kind := .power, who := ce,
    act := "remove at any time any sign existing at the date of passage of these Regulations which does not conform to them, if it was legally and properly permitted or legally and properly exempt from a permit prior to passage",
    cond := [.fact "compensation is paid as provided in Section 395.005 of the Texas Transportation Code, and in accordance with other applicable laws including but not limited to Chapter 21 of the Texas Property Code"],
    refs := [.state .TN "395.005", .stateCh .PR "21"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.compensationOwed] },
  { id := "41F.8.revoke", src := f8 [6], kind := .power, who := ce,
    act := "revoke any permit authorized by these Regulations",
    cond := [.fact "the permitted sign is maintained, or constructed, in violation of these Regulations"],
    sanctions := [.revokePermit],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.mayRevoke] },
  { id := "41F.8.remove", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.4.equity"],
    src := f8 [6], kind := .obligation, who := signResp,
    act := "remove the sign if the permit is revoked",
    issues := [.gap "no time limit for removal after revocation is stated"] },
  { id := "41F.9.notice", src := f9 [1], kind := .procedure, who := ce, whom := some signResp,
    act := "give all written notices to alter or remove a sign by certified mail or written notice served upon the property owner, lessee, permittee, or other person responsible for the sign",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.sec9Procedure] },
  { id := "41F.9.hearing.notice", src := f9 [1], kind := .deadline, who := ce, whom := some signResp,
    act := "give notice of a hearing to revoke the permit if the sign is not conforming within 10 days",
    cond := [.fact "the sign is not conforming"],
    timing := [.after (qty 10 .day) "the notice to alter or remove the sign"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.hearingNoticeDue] },
  { id := "41F.9.hearing.present", src := f9 [1], kind := .procedure, who := signResp,
    act := "is given the opportunity to present relevant facts and legal arguments at the hearing" },
  { id := "41F.9.hearing.examiner", src := f9 [1], kind := .composition,
    who := .official "hearing examiner (a member of Commissioners Court appointed by Commissioners Court)",
    act := "the hearing is conducted by a member of the Commissioners Court, appointed by the Commissioners Court as hearing examiner" },
  { id := "41F.10.electrical", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := src 41 "Sec_10_Construction_Requirements" [1], kind := .standard,
    act := "all electrical signs are limited to not more than 10 bulbs of 100 watts or less and to lighting circuits of one 120 volts, contain a sunshade screen dimmer, and do not use reflectorized lights as part of the face of the sign",
    vals := [⟨"bulbs", .le (qty 10 .count)⟩, ⟨"wattage per bulb", .le (qty 100 .watt)⟩,
             ⟨"lighting circuit voltage", .eq (qty 120 .volt)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.electricalOk],
    issues := [.ambiguous "\"lighting circuits of one 120 volts\": one circuit of 120 volts, or circuits of 120 volts each"] },
  dfn "41F.10.reflectorized" (src 41 "Sec_10_Construction_Requirements" [1]) "reflectorized lights"
    "any lamp constructed with reflector-type materials so as to focus, intensify, flood, or spot such lamp in a certain direction, including, but not limited to, lamps designated by the manufacturers as flood, spot, reflector or flood, reflector spot, reflector light, or clear reflector",
  { id := "41F.11.berm.height", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f11 [1], kind := .standard,
    act := "no berm sign exceeds 12 feet in height above grade",
    vals := [⟨"berm sign height above grade", .le (qty 12 .foot)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.bermHeightOk] },
  { id := "41F.11.tables", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f11 [2], kind := .standard,
    act := "signs are no larger than prescribed in Table \"A\" and \"B\"",
    refs := [.norm "41F.11.tableA", .norm "41F.11.tableB"] },
  { id := "41F.11.tableA", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f11 [3, 4, 5, 6, 7, 8], kind := .standard,
    act := "Table \"A\": maximum square footage of wall signs by distance from the main-traveled way of a County Toll Road (in feet)",
    table := [{ label := "<100", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.lt (qty 100 .foot))], vals := [⟨"maximum square footage", .le (sqft 75)⟩] },
              { label := "100", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 100 .foot))], vals := [⟨"maximum square footage", .le (sqft 100)⟩] },
              { label := "150", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 150 .foot))], vals := [⟨"maximum square footage", .le (sqft 200)⟩] },
              { label := "200", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 200 .foot))], vals := [⟨"maximum square footage", .le (sqft 300)⟩] },
              { label := "250", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 250 .foot))], vals := [⟨"maximum square footage", .le (sqft 400)⟩] },
              { label := "300", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 300 .foot))], vals := [⟨"maximum square footage", .le (sqft 500)⟩] },
              { label := "350", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 350 .foot))], vals := [⟨"maximum square footage", .le (sqft 600)⟩] },
              { label := "400", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 400 .foot))], vals := [⟨"maximum square footage", .le (sqft 700)⟩] },
              { label := "450", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 450 .foot))], vals := [⟨"maximum square footage", .le (sqft 800)⟩] },
              { label := "500", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.eq (qty 500 .foot))], vals := [⟨"maximum square footage", .le (sqft 900)⟩] },
              { label := "500+", cond := [.cmp "distance from the main-traveled way of a County Toll Road (intermediate distances rounded down)" (.ge (qty 500 .foot))], vals := [⟨"maximum square footage", .le (sqft 1000)⟩] }],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.tableA, ``TxLaw.Harris.Rules.SignsTollRoad.tableAPlus,
              ``TxLaw.Harris.Rules.SignsTollRoad.tableA_monotone],
    issues := [.ambiguous "the table is printed run together (\"<10075100100150200...500+1000\"); read as the rows <100: 75, 100: 100, 150: 200, ..., 500: 900, 500+: 1000"] },
  { id := "41F.11.tableA.round", src := f11 [8], kind := .construction,
    act := "intermediate distances are rounded down for the maximum square footage of signs (Table \"A\")",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.tableA, ``TxLaw.Harris.Rules.SignsTollRoad.tableA_500_plus_unreachable],
    issues := [.ambiguous "with rounding down, every distance over 500 ft falls in the 500 ft row (900 sq ft), so the \"500+\" row (1,000 sq ft) is never reached unless \"500+\" means any distance over 500"] },
  { id := "41F.11.tableB", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f11 (List.range' 9 15), kind := .standard,
    act := "Table \"B\": maximum square footage of berm signs by type of building and distance from the main-traveled way of a County Toll Road (in feet)",
    table := [{ label := "Single Business", cond := [.cmp "distance from the main-traveled way of a County Toll Road" (.between (qty 0 .foot) (qty 250 .foot))],
                 vals := [⟨"maximum square footage", .le (sqft 75)⟩] },
              { label := "Single Business", cond := [.cmp "distance from the main-traveled way of a County Toll Road" (.ge (qty 250 .foot))],
                 vals := [⟨"maximum square footage", .le (sqft 100)⟩] },
              { label := "Multi-Tenant", cond := [.cmp "businesses" (.between (qty 2 .count) (qty 3 .count)), .fact "distance: \"infinite\" (any distance)"],
                 vals := [⟨"maximum square footage", .le (sqft 200)⟩], notes := ["* Individual business sign area shall not exceed 100 square feet."] },
              { label := "Multi-Tenant", cond := [.cmp "businesses" (.gt (qty 3 .count)), .fact "distance: \"infinite\" (any distance)"],
                 vals := [⟨"maximum square footage", .le (sqft 300)⟩], notes := ["* Individual business sign area shall not exceed 100 square feet."] }],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.tableBSingle, ``TxLaw.Harris.Rules.SignsTollRoad.tableBMulti,
              ``TxLaw.Harris.Rules.SignsTollRoad.tableB_250_overlap],
    issues := [.ambiguous "a single business at exactly 250 ft is in both the \"0 - 250\" (75 sq ft) and \"250+\" (100 sq ft) rows"] },
  { id := "41F.11.tableB.individual", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f11 [24], kind := .standard,
    act := "on a multi-tenant berm sign, individual business sign area does not exceed 100 square feet",
    vals := [⟨"individual business sign area", .le (sqft 100)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.multiBermOk] },
  { id := "41F.11.area", src := f11 [26], kind := .construction,
    act := "the area of a sign is the rectangle enclosing the signboard, excluding the supporting structure, plus the actual area of cutouts or facings extending beyond the rectangle; for double faced, back-to-back, or V-type signs each face is a separate sign in computing face area",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.faceArea] },
  { id := "41F.11.berm.qty", src := f11 [28], kind := .permission, who := .role "business",
    act := "erect one berm sign on each frontage road, and one additional berm sign per 1,000 feet of frontage along the Toll road where frontage exceeds 1,000 feet, each meeting the size requirement in Table \"B\"",
    vals := [⟨"berm signs per frontage road", .le (qty 1 .count)⟩,
             ⟨"frontage along the Toll road for an additional berm sign", .gt (qty 1000 .foot)⟩,
             ⟨"frontage per additional berm sign", .eq (qty 1000 .foot)⟩,
             ⟨"separation between berm signs", .ge (qty 500 .foot)⟩,
             ⟨"total berm signs per business", .le (qty 5 .count)⟩],
    cond := [.fact "the signs are separated a minimum of 500 feet apart"],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.bermSignsAllowed, ``TxLaw.Harris.Rules.SignsTollRoad.bermSpacingOk,
              ``TxLaw.Harris.Rules.SignsTollRoad.berm_cap] },
  { id := "41F.11.wall.qty", src := f11 [28], kind := .permission, who := .role "business",
    act := "erect one wall sign or one marquee sign for each traveled direction visible from the Toll Road",
    vals := [⟨"wall or marquee signs per business", .le (qty 2 .count)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.wallSignsAllowed, ``TxLaw.Harris.Rules.SignsTollRoad.wall_cap] },
  { id := "41F.11.combined", src := f11 [28], kind := .permission, who := .role "businesses on a multi-business site",
    act := "combine the allowable square footage of said signs into one sign for each traveled direction visible from the Toll Road, the one sign no larger than twice the smallest allowable single wall sign listed in Table \"A\", not to exceed two per business",
    vals := [⟨"combined signs per business", .le (qty 2 .count)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.combinedSignMax, ``TxLaw.Harris.Rules.SignsTollRoad.combined_sign_cap_small],
    issues := [.ambiguous "\"twice the smallest allowable single wall sign listed in Table A\" is 150 sq ft whatever the distance, less than a single business may have at 150 ft or more"] },
  { id := "41F.12.reflectors", src := f12 [2], kind := .permission, who := .role "sign owner",
    act := "lighting reflectors on ground signs may project beyond the face of the sign",
    issues := [.ambiguous "\"ground sign\" is not defined; it is printed under the heading \"Berm Signs\""] },
  { id := "41F.12.wind", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f12 [3], kind := .standard,
    act := "every ground sign provides rigid construction to withstand wind action in all directions",
    issues := [.ambiguous "\"ground sign\" is not defined; it is printed under the heading \"Berm Signs\""] },
  { id := "41F.12.wallface", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f12 [5], kind := .standard,
    act := "the surface face of all sign bulletins is of sheet metal, wood or plastic; the ornamental molding surrounding the face may be of wood construction",
    model := [``TxLaw.Harris.Rules.SignsTollRoad.wallFaceOk] },
  { id := "41F.12.marquee.attach", src := f12 [7], kind := .permission, who := .role "sign owner",
    act := "attach marquee signs to or hang them from a marquee, attach them to the sides and front of a marquee, and extend a sign the entire length and width of the marquee" },
  { id := "41F.12.marquee.limits", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f12 [7], kind := .standard,
    act := "the lowest point of a sign hung from a marquee is at least eight feet above the sidewalk or ground level; such signs do not extend or project beyond the corners of the marquee; no sign extends more than six feet above nor one foot below the marquee, nor has a vertical dimension greater than eight feet",
    vals := [⟨"clearance of the lowest point above the sidewalk or ground", .ge (qty 8 .foot)⟩,
             ⟨"extension above the marquee", .le (qty 6 .foot)⟩,
             ⟨"extension below the marquee", .le (qty 1 .foot)⟩,
             ⟨"vertical dimension", .le (qty 8 .foot)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.marqueeOk] },
  { id := "41F.12.vtype", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f12 [9], kind := .standard,
    act := "the angle between the faces of V-type signs is no greater than 45 degrees measured back-to-back, and the maximum distance at the nearest point between the two backs, measured at the apex, does not exceed one and one-half feet",
    vals := [⟨"angle between faces", .le (qty 45 .degree)⟩,
             ⟨"distance between backs at the apex", .le (.frac 3 2 .foot)⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.vTypeOk] },
  { id := "41F.12.backtoback", lest := ["41F.13.offense", "41F.4.punish", "41F.8.enforce", "41F.8.revoke", "41F.4.stop.power", "41F.4.equity"],
    src := f12 [10], kind := .standard,
    act := "back-to-back signs are on common supports, and the nearest point between the two backs does not exceed one foot plus the diameter of the intervening upright or support",
    vals := [⟨"distance at the nearest point between the two backs", .le (.sum [qty 1 .foot, .var "diameter of the intervening upright or support"])⟩],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.backToBackOk] },
  { id := "41F.13.offense", src := src 41 "Sec_13_Definition_Of_Offense;_Penalties" [1], kind := .penalty, who := anyP,
    act := "knowingly placing, erecting or maintaining, or causing the placement, erection or maintenance of, any sign that violates these Regulations; the offense may be prosecuted as such pursuant to State law",
    sanctions := [.offense (some .classC), .eachDaySeparate],
    model := [``TxLaw.Harris.Rules.SignsTollRoad.offense, ``TxLaw.Harris.Rules.SignsTollRoad.grade,
              ``TxLaw.Harris.Rules.SignsTollRoad.maxExposure] },
  { id := "41F.14.severable", src := src 41 "Sec_14_Severability" [1], kind := .severability,
    act := "if any provision of these Regulations or their applicability to any person or circumstance is held invalid for any reason, the invalidity does not affect any other provision or applicability which can be given effect without the invalid provision or application; the provisions are declared severable",
    issues := [.differs (.county 5 "Sec_13_Severability" [1]) "D116" "\"their applicability\" for \"its application\", singular \"circumstance\" and \"provision\", adds \"to be\" and drops \"a\""] }]

def c41Fasides : List Aside := [
  { src := h41F [1], kind := .editorNote, gloss := "the order is labeled Part 1. Standard Sign Regulation; there is no Part 2" },
  { src := h41F [2], kind := .editorNote,
    gloss := "the Order adopted on December 9, 2009 was effective on January 1, 2010 (the history notes say Order of 12-8-2009)" },
  { src := h41F [3], kind := .caption, gloss := "title of the regulations" },
  { src := h41F [4], kind := .placeholder, gloss := "link to the Harris County Toll Road Authority System Map" },
  { src := f1 [3], kind := .history },
  { src := f2 [16], kind := .history },
  { src := f3 [1], kind := .caption }, { src := f3 [13], kind := .history },
  { src := f4 [1], kind := .caption }, { src := f4 [3], kind := .caption }, { src := f4 [7], kind := .caption },
  { src := f4 [9], kind := .caption }, { src := f4 [11], kind := .caption },
  { src := f5 [1], kind := .caption }, { src := f5 [3], kind := .caption }, { src := f5 [16], kind := .caption },
  { src := f5 [35], kind := .caption }, { src := f5 [42], kind := .caption }, { src := f5 [44], kind := .caption },
  { src := f5 [46], kind := .caption }, { src := f5 [48], kind := .history },
  { src := f6 [1], kind := .caption }, { src := f6 [3], kind := .caption }, { src := f6 [5], kind := .history },
  { src := src 41 "Sec_7_Sign_Maintenance" [2], kind := .history },
  { src := f8 [1], kind := .caption }, { src := f8 [3], kind := .caption }, { src := f8 [5], kind := .caption },
  { src := f8 [7], kind := .history },
  { src := f9 [2], kind := .history },
  { src := src 41 "Sec_10_Construction_Requirements" [2], kind := .history },
  { src := f11 [25], kind := .caption }, { src := f11 [27], kind := .caption }, { src := f11 [29], kind := .history },
  { src := f12 [1], kind := .caption }, { src := f12 [4], kind := .caption }, { src := f12 [6], kind := .caption },
  { src := f12 [8], kind := .caption }, { src := f12 [11], kind := .history },
  { src := src 41 "Sec_13_Definition_Of_Offense;_Penalties" [2], kind := .history },
  { src := src 41 "Sec_14_Severability" [2], kind := .editorNote, gloss := "Cross Reference Chapter 1, Section 11 (Severability)", refs := [ch1s11] },
  { src := src 41 "Sec_14_Severability" [3], kind := .history },
  { src := src 41 "Sec_14_Severability" [4], kind := .editorNote, gloss := "State law reference: Tex. Transp. Code Ann. Ch. 395", refs := [ch395] },
  { src := src 41 "Sec_14_Severability" [5], kind := .history,
    gloss := "\"Adopted February 10, 1988 amended December 8, 2009\"; the history notes say Order of 2-10-1998" }]

/-! ## Free passage on the toll roads (Sections 3.1–3.3) -/

def v31 (l : List Nat) : Src := src 41 "Section_3.1_Vehicles" l
def i32 (l : List Nat) : Src := src 41 "Section_3.2_Individuals" l
def c33 (l : List Nat) : Src := src 41 "Section_3.3_Circumstances" l
def hctra : Party := .dept "Harris County Toll Road Authority (HCTRA)"
def hctraED : Party := .official "Executive Director of HCTRA"
def auditorProc : Ref := .ext "Harris County Auditor's Office Accounting Procedure 1.1-2, Mileage Reimbursement"

/-- A free-passage rule: the vehicles or persons described "are permitted free passage". -/
def free (id : String) (s : Src) (who : Party) (act : String) (cond : List Cond := [])
    (refs : List Ref := []) (model : List Lean.Name := []) (issues : List Issue := []) : Norm :=
  { id := id, src := s, kind := .permission, who := who, act := act, cond := cond,
    refs := refs, model := model, issues := issues }

def freePassageNorms : List Norm := [
  free "tp.3.1.emergency" (v31 [1]) (.eachOf [.role "marked police vehicles", .role "fire department vehicles", .role "ambulances"])
    "pass free on the toll roads" (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freePassage]),
  free "tp.3.1.authorized" (v31 [2]) (.role "authorized emergency vehicles identified in Tex. Transp. Code Ann. § 541.201, as amended")
    "pass free on the toll roads" (refs := [.state .TN "541.201"])
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freePassage]),
  free "tp.3.1.disaster" (v31 [3]) (.role "vehicles designated by the Department of Public Safety as emergency vehicles")
    "pass free on the Toll Roads" (cond := [.fact "during disasters declared by the governor of Texas"])
    (refs := [.state .TN "546.006"]) (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freePassage]),
  free "tp.3.1.military" (v31 [4]) (.eachOf [.role "individual military vehicles of this state, another state, or the United States, including unmarked military vehicles operated by military personnel conducting an emergency preparedness, response, or recovery operation or participating in a training exercise for an emergency preparedness, response, or recovery operation", .role "military convoys of this state, another state, or the United States"])
    "pass free on the toll roads to the greatest extent practicable, considering the technological and personnel limitations of operating the toll project"
    (refs := [.state .TN "362.901"]) (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freePassage]),
  free "tp.3.1.military.lanes" (v31 [4]) (.role "vehicles clearly identifiable as military vehicles")
    "use the electronic tolling lanes with an electronic toll transponder",
  { id := "tp.3.1.military.declare", src := v31 [4], kind := .obligation,
    who := .role "operator of a Non-Tagged Vehicle not clearly identifiable as a military vehicle", whom := some hctra,
    act := "upon receipt of an invoice, return the invoice along with a Toll Declaration Form",
    refs := [.ext "Toll Declaration Form"],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.militaryMustDeclare] },
  free "tp.3.1.funeral" (v31 [5, 6, 7, 8, 9]) (.role "vehicles that are part of a funeral procession")
    "pass free on the toll road system"
    (cond := [.fact "HCTRA's Executive Director determines that it is in the interest of public safety that the procession be routed onto the toll road system",
              .fact "HCTRA is notified of the procession at least 24 hours in advance",
              .cmp "advance notice to HCTRA" (.ge (qty 24 .hour)),
              .fact "the procession is escorted by commissioned peace officers",
              .fact "the procession enters and exits the toll road system outside of these hours",
              .not (.time (.onDays [.mon, .tue, .wed, .thu, .fri] (.anyOf [.daily (.clock 600) (.clock 900), .daily (.clock 1600) (.clock 1900)])))])
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.funeralFree, ``TxLaw.Harris.Rules.RoadsTollFreePassage.peak]),
  free "tp.3.1.dignitary" (v31 [10]) (.role "processions and motorcades for heads-of-state and dignitaries")
    "pass free on the toll roads"
    (cond := [.fact "the procession or motorcade is escorted by the United States Secret Service, Texas Department of Public Safety, or other law enforcement agency charged with the safety and security of the head-of-state/dignitary"])
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freePassage]),
  free "tp.3.1.county" (v31 [11]) (.role "Harris County owned/leased vehicles")
    "pass free on the toll road system while used in the performance of County business"
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freePassage]),
  { id := "tp.3.1.county.reimburse", src := v31 [11], kind := .obligation,
    who := .role "Harris County employee assigned a County vehicle and authorized to take it home", whom := some hctra,
    act := "reimburse HCTRA for tolls incurred when not doing County business",
    except := [.fact "authorized emergency vehicles covered in Section 3.1.2"],
    refs := [.county 41 "Section_3.1_Vehicles" [2]],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.employeeReimbursesHCTRA],
    issues := [.ambiguous "\"Section 3.1.2\" is read as the second paragraph of Section 3.1 (authorized emergency vehicles); the section is not numbered that way as published"] },
  { id := "tp.3.1.county.commuting", src := v31 [11], kind := .recommendation,
    who := .role "Harris County employee assigned a take-home County vehicle",
    act := "include in the reimbursement to HCTRA all commuting and any de minimis personal usage throughout the day",
    issues := [.ambiguous "\"should include\" after a mandatory reimbursement duty: the scope of the duty may be meant to be binding"] },
  free "tp.3.1.metro" (v31 [12]) (.role "METRO public transit vehicles actually engaged in service")
    "pass free on the toll road system" (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freePassage]),
  { id := "tp.3.1.metro.tag", src := v31 [12], kind := .standard, who := .outside "Metropolitan Transit Authority of Harris County (METRO)",
    act := "qualifying vehicles are equipped with a HCTRA EZ-Tag on an active EZ-Tag account maintained by METRO or one of its operating contractors",
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freePassage] },
  { id := "tp.3.1.metro.approve", src := v31 [12], kind := .obligation, who := .official "METRO department head",
    act := "approve and authorize the EZ-Tags for qualifying vehicles" },
  { id := "tp.3.1.metro.excluded", src := v31 [12], kind := .scope,
    act := "non-revenue vehicles, vehicles not in service and vanpool/carpool vehicles are not included in METRO free passage",
    refs := [.norm "tp.3.1.metro"],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.vanpool_pays] },
  free "tp.3.1.plates" (v31 [13]) (.role "vehicles with qualifying Texas license plates for Disabled Veterans, Purple Heart recipients, Medal of Honor recipients and Legion of Valor recipients")
    "pass free on the toll road system"
    (cond := [.fact "the vehicle has an electronic toll tag linked to the qualifying license plate",
              .fact "the vehicle is registered with HCTRA"])
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.plateFree])
    (issues := [.conflict (.county 41 "Section_3.1_Vehicles" [13]) "the next sentence says a qualified license plate is not required to be linked to an electronic toll tag"]),
  { id := "tp.3.1.plates.nolink", src := v31 [13], kind := .construction,
    act := "a qualified license plate is not required to be linked to an electronic toll tag",
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.plateLinkRequired, ``TxLaw.Harris.Rules.RoadsTollFreePassage.plate_tag_conflict],
    issues := [.conflict (.county 41 "Section_3.1_Vehicles" [13]) "the preceding sentence makes the linked tag a condition of free passage"] },
  { id := "tp.3.1.plates.recommend", src := v31 [13], kind := .recommendation, who := .role "holder of a qualifying license plate",
    act := "link the qualified license plate to an electronic toll tag (highly recommended for greater access and convenience)" },
  { id := "tp.3.2.intro", src := i32 [1], kind := .scope,
    act := "the individuals listed in Section 3.2 are permitted free passage in the specified situations" },
  free "tp.3.2.military" (i32 [2]) (.role "current active federal and state military members")
    "pass free on the toll road system" (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.personFree]),
  { id := "tp.3.2.military.declare", src := i32 [2], kind := .obligation, who := .role "active military member whose vehicle is a Non-Tagged Vehicle",
    whom := some hctra,
    act := "upon receipt of an invoice, return the invoice along with a Toll Declaration Form",
    refs := [.ext "Toll Declaration Form"],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.memberMustDeclare] },
  { id := "tp.3.2.military.nolink", src := i32 [2], kind := .construction,
    act := "an active federal or state military member is not required to link a vehicle to an electronic toll tag" },
  { id := "tp.3.2.military.recommend", src := i32 [2], kind := .recommendation, who := .role "active federal or state military member",
    act := "link a vehicle to an electronic toll tag (highly recommended for greater access and convenience)" },
  free "tp.3.2.station" (i32 [3]) (.role "HCTRA employees who must incur a toll to access or depart their duty station")
    "pass free for that purpose"
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.personFree]),
  { id := "tp.3.2.station.list", src := i32 [3], kind := .record, who := hctra,
    act := "the duty stations are the Hardy South Toll Plaza, Sam Houston North Toll Plaza, and Sam Houston South Toll Plaza",
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.freeDutyStations],
    issues := [.typo "\"These duty stations are the, Hardy South Toll Plaza\""] },
  free "tp.3.2.station.reimburse" (i32 [3]) (.role "HCTRA employees who must incur a toll to access or depart their duty station")
    "obtain a reimbursement for the incurred toll through the Harris County reimbursement process detailed in Auditor's Office Accounting Procedure 1.1-2, Mileage Reimbursement"
    (refs := [auditorProc])
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.reimbursable, ``TxLaw.Harris.Rules.RoadsTollFreePassage.free_and_reimbursed])
    (issues := [.ambiguous "the same employees pass free for that purpose and may also be reimbursed for the \"incurred toll\""]),
  free "tp.3.2.bridge" (i32 [4]) (.role "HCTRA employees assigned to the Sam Houston Toll Bridge or Sam Houston East Plaza whose most practical and reasonable route to work includes crossing the Toll Bridge")
    "obtain a reimbursement for the incurred toll through the Harris County reimbursement process (Auditor's Procedure 1.1-2)"
    (refs := [auditorProc])
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.reimbursable, ``TxLaw.Harris.Rules.RoadsTollFreePassage.bridge_reimbursed_not_free]),
  free "tp.3.2.business" (i32 [5]) (.role "HCTRA employees who during their work day must use the Toll Roads on HCTRA-related business in their private vehicles")
    "obtain a reimbursement for the incurred toll through the Harris County reimbursement process (Auditor's Procedure 1.1-2)"
    (refs := [auditorProc]) (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.reimbursable]),
  free "tp.3.2.county" (i32 [6]) (.role "all Harris County employees")
    "use the Harris County reimbursement process to obtain reimbursement for tolls incurred in carrying out County business"
    (refs := [.ext "Harris County Auditor's Office Accounting Procedure I.1-2, Mileage Reimbursement"])
    (model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.reimbursable])
    (issues := [.typo "the procedure is cited as \"I.1-2\" here and \"1.1-2\" in the three paragraphs before"]),
  { id := "tp.3.3.purpose", src := c33 [1], kind := .purpose,
    act := "to authorize personnel to react quickly to emergencies and events that endanger public safety and/or jeopardize human life while staying within the guidelines provided by applicable bond indentures; when the emergency or event is unexpected or unforeseen, to delegate authority to persons in the best position to exercise informed judgment timely and appropriately",
    refs := [.ext "applicable bond indentures"] },
  { id := "tp.3.3.court", src := c33 [1], kind := .obligation, who := .unspecified, whom := some cc,
    act := "obtain authority to permit free passage on the Toll Roads from Commissioners Court",
    cond := [.fact "sufficient notice of an impending catastrophic event allows a reasonable opportunity for Commissioners Court to convene and act"],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.courtRequired] },
  { id := "tp.3.3.judge", src := c33 [2], kind := .power, who := .countyJudge,
    act := "permit free passage on part or all of the Toll Roads",
    cond := [.fact "a large-scale emergency or calamity (natural or man-made) threatens public safety and necessitates the immediate evacuation or relocation of large numbers of people that may obstruct or impede rapid movement on the Toll Roads"],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.authorized, ``TxLaw.Harris.Rules.RoadsTollFreePassage.foreseen_evacuation_overlap],
    issues := [.ambiguous "a foreseen large-scale evacuation with time for the Court to convene falls both under this authority and under the requirement that authority be obtained from Commissioners Court"] },
  { id := "tp.3.3.officer", src := c33 [3], kind := .power, who := .official "on-site Incident Management certified peace officer",
    act := "permit limited free passage in the event of a localized emergency or condition (such as refinery explosions, gas leaks, hazardous material spills, flooding, traffic accidents, lane closures, etc.) that substantially threatens public safety and mobility",
    timing := [.lasting (qty 1 .hour)],
    vals := [⟨"period of free passage", .le (qty 1 .hour)⟩],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.localizedOk, ``TxLaw.Harris.Rules.RoadsTollFreePassage.officer_one_hour] },
  { id := "tp.3.3.extend", src := c33 [3], kind := .obligation, who := .unspecified,
    act := "obtain approval of the County Judge or the Executive Director of HCTRA to extend free passage beyond the initial one-hour period",
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.localizedOk] },
  { id := "tp.3.3.transtar", src := c33 [3], kind := .obligation, who := hctra, whom := some (.outside "TranStar"),
    act := "notify TranStar of localized emergencies and provide the coordination the circumstances require" },
  { id := "tp.3.3.closures.plan", src := c33 [4], kind := .recommendation, who := .unspecified,
    act := "plan and coordinate lane and road closures required for construction and maintenance of the Toll Roads so as to have the least impact on traffic flow" },
  { id := "tp.3.3.closures.free", src := c33 [4], kind := .power, who := hctraED,
    act := "permit free passage (personally or through a designee)",
    cond := [.fact "lane or road closures are expected to substantially and adversely affect traffic flow and/or threaten public safety"],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.authorized] },
  { id := "tp.3.3.test", src := c33 [5], kind := .power, who := hctraED,
    act := "designate a time period where free passage may be permitted to allow for testing of the infrastructure supporting the toll collection process when opening a new road project or segment",
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.testPeriodLawful] },
  { id := "tp.3.3.test.extend", src := c33 [5], kind := .recommendation, who := hctraED, whom := some cc,
    act := "obtain authorization from Commissioners Court to extend the test period",
    cond := [.cmp "test period" (.gt (qty 45 .day))],
    model := [``TxLaw.Harris.Rules.RoadsTollFreePassage.courtAuthorizationAdvised, ``TxLaw.Harris.Rules.RoadsTollFreePassage.test_period_soft_limit],
    issues := [.ambiguous "\"should obtain authorization\": the 45-day limit is not enforceable as written"] }]

def freePassageAsides : List Aside := [
  { src := c33 [6], kind := .history }]

/-! ## Subchapter 41J: traffic fatality markers -/

def fm (l : List Nat) : Src := src 41 "Subchapter_41J_-_Traffic_Fatality_Markers" l
def precinctCommissioner : Party := .official "Commissioner of the precinct in which the fatality occurred"
def requester : Party := .role "requester"
def roadLaw1B : Ref := .county 41 "Section_1-B_Fatality_Markers"

def c41J : List Norm := [
  { id := "41J.encourage", src := fm [1], kind := .recommendation, who := cc,
    act := "encourages the use of markers that would designate the location of certain traffic accidents in which fatalities occurred" },
  { id := "41J.adopt", src := fm [2], kind := .record, who := cc,
    act := "adopts the following guidelines for fatality markers in accordance with Act of May 26, 1985, 69th Leg., R.S., ch. 572, 1985 Tex. Gen. Laws 2191 (effective August 26, 1985)",
    refs := [.ext "Act of May 26, 1985, 69th Leg., R.S., ch. 572, 1985 Tex. Gen. Laws 2191", roadLaw1B] },
  { id := "41J.request", src := fm [3, 4, 5, 6, 7], kind := .procedure, who := requester, whom := some precinctCommissioner,
    act := "submit a request for placement of a fatality marker in writing to the Commissioner of the precinct in which the fatality occurred, containing: name of victim; location of accident; date of accident; name, address, phone number and relationship of requester to the fatality victim",
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.requestComplete] },
  { id := "41J.eligible", src := fm [8, 9, 10], kind := .eligibility, who := .role "deceased person",
    act := "to be considered for a fatality marker",
    cond := [.fact "the deceased was killed by a motor vehicle being operated by a party under the influence of alcohol",
             .fact "the deceased was not the operator or a passenger in the vehicle being operated by the party under the influence of alcohol"],
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.eligible],
    issues := [.ambiguous "\"the following must be considered\" introduces what read as requirements (\"must have been killed\")"] },
  { id := "41J.investigate", src := fm [11], kind := .procedure, who := precinctCommissioner,
    act := "research and investigate the request and determine if it meets the Harris County criteria" },
  { id := "41J.submit", src := fm [12], kind := .procedure, who := precinctCommissioner, whom := some cc,
    act := "submit the request to Commissioners Court at its regular meeting" },
  { id := "41J.decide", src := fm [12], kind := .power, who := cc,
    act := "decide whether or not a marker should be placed in the county road right-of-way and the location for that marker",
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.placed, ``TxLaw.Harris.Rules.RoadsFatalityMarkers.placement_mandatory_vs_discretionary],
    issues := [.conflict (.county 41 "Subchapter_41J_-_Traffic_Fatality_Markers" [19]) "line 19 says a marker \"will be placed\" when the victim was struck and killed by a drunk driver"] },
  { id := "41J.othergov", src := fm [13], kind := .obligation, who := precinctCommissioner,
    act := "ask for written permission of the governmental unit to install a county marker at a site to be proposed by that commissioner",
    cond := [.fact "the fatality occurred on a roadway of another governmental unit"],
    refs := [.county 41 "Section_1-B_Fatality_Markers" [3]],
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.permissionNeeded] },
  { id := "41J.standard", src := fm [14], kind := .recommendation, who := .commissioner,
    act := "use a standard marker of uniform size and shape made of redwood, cedar or metal (each commissioner is encouraged)",
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.encouragedMaterial],
    issues := [.gap "the standard size and shape are not given"] },
  { id := "41J.nameplate", src := fm [15], kind := .permission, who := .role "marker",
    act := "each marker may have a name plate containing the name of the person(s) who died, his or her date of birth, and the date of death" },
  { id := "41J.nameplate.size", src := fm [15], kind := .standard, who := requester,
    act := "the name plate is not larger than 3 1/4\" x 6\" and is furnished by the requester",
    vals := [⟨"name plate width (printed 3 1/4\")", .le (.frac 13 4 .inch)⟩,
             ⟨"name plate length", .le (qty 6 .inch)⟩],
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.namePlateOk] },
  { id := "41J.locate", src := fm [16], kind := .obligation, who := cc,
    act := "locate the marker so that pedestrian and vehicular traffic will not be impeded nor endangered, and so that maintenance of the right-of-way will not be impaired",
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.siteOk] },
  { id := "41J.install", src := fm [17], kind := .deadline, who := .commissioner,
    act := "provide for the purchase and installation of markers in his precinct with funds from his precinct budget",
    timing := [.within (qty 30 .day) "the above requirements have been met"],
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.installDeadline] },
  { id := "41J.maintain", src := fm [18], kind := .obligation, who := requester,
    act := "maintain the marker (maintenance of each marker is the responsibility of the requester)",
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.maintainer] },
  { id := "41J.alcohol.place", src := fm [19], kind := .obligation, who := .unspecified,
    act := "place a fatality marker at the requested location",
    cond := [.fact "alcohol contributed to the accident", .fact "the victim was struck and killed by a drunk driver"],
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.mustPlace],
    issues := [.conflict (.county 41 "Subchapter_41J_-_Traffic_Fatality_Markers" [12]) "Commissioners Court \"will decide whether or not a marker should be placed\""] },
  { id := "41J.alcohol.bar", src := fm [19], kind := .prohibition, who := .unspecified,
    act := "place a fatality marker",
    cond := [.any [.fact "the individual was a passenger with an intoxicated driver", .fact "the victim was intoxicated"]],
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.barred, ``TxLaw.Harris.Rules.RoadsFatalityMarkers.intoxicated_victim_conflict],
    issues := [.conflict (.county 41 "Subchapter_41J_-_Traffic_Fatality_Markers" [9, 10]) "an intoxicated pedestrian killed by a drunk driver meets the line 9-10 criteria but is barred here"] },
  { id := "41J.supersede", src := fm [20], kind := .amendment, who := cc,
    act := "the Policy For Traffic Fatality Markers supersedes the Policy For Traffic Fatality Markers adopted by Commissioners Court on July 14, 1987",
    refs := [.ext "Policy For Traffic Fatality Markers adopted July 14, 1987"],
    model := [``TxLaw.Harris.Rules.RoadsFatalityMarkers.supersedes] }]

def c41Jasides : List Aside := [
  { src := fm [21], kind := .history },
  { src := fm [22], kind := .editorNote, gloss := "State law reference: Harris County Road Law Section 1-B", refs := [roadLaw1B] },
  { src := fm [23], kind := .history }]

/-! ## Subchapter 42A: heading, Preface, §§ 1.01–1.02, § 2 -/

def h42A (l : List Nat) : Src := src 42 "Subchapter_42A_-_Infrastructure_Approval_And_Acceptance" l
def pre (l : List Nat) : Src := src 42 "Preface_To_Infrastructure_Regulations" l
def t2 (l : List Nat) : Src := src 42 "Sec_2_Use_Of_Terms" l
def preface19 (l : List Nat) : Ref := .county 19 "Preface_And_Official_Title" l
def preDiffers (l : Nat) (g : String) : Issue :=
  .differs (preface19 [l]) "D016" ("the Floodplain Management preface reprinted for the infrastructure regulations (\"this Regulation\" here is these regulations); the provision drops the official title and the re-codification note" ++ g)
def ch19 (name : String) : Ref := .county 19 name [1]

def c42pre : List Norm := [
  { id := "42A.pre.firms", src := pre [1], kind := .purpose,
    act := "this Regulation is being revised and approved based on the knowledge that the effective Flood Insurance Rate Maps (FIRMs) do not accurately define flood risks because they are based on rainfall information that has since been updated",
    issues := [preDiffers 3 ""] },
  { id := "42A.pre.atlas14", src := pre [2], kind := .purpose,
    act := "NOAA Atlas 14 precipitation frequency analysis indicates that the updated 100-year frequency rainfall approximates the current 500-year frequency rainfall; therefore this Regulation has been adjusted to reflect that fact",
    refs := [.ext "National Oceanic and Atmospheric Administration (NOAA) Atlas 14 precipitation frequency analysis"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.prefaceRainfallBasis, ``TxLaw.Harris.Rules.RoadsPlats.prefaceUpdated100MatchesOld],
    issues := [preDiffers 4 "",
               .conflict (.county 42 "Sec_2_Use_Of_Terms" [11]) "§ 2.09 ties design rainfall to Technical Paper No. 40, not Atlas 14 (rainfall_source_conflict)"] },
  { id := "42A.pre.maapnext", src := pre [3], kind := .purpose,
    act := "upon issuance of the new FIRMs using updated rainfall data as part of the MAAPnext project of the Harris County Flood Control District and FEMA, and concurrent with their adoption, this Regulation may require adjustments to more accurately regulate flood risks",
    refs := [.ext "MAAPnext project (Harris County Flood Control District and FEMA)"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.mayNeedAdjustment],
    issues := [preDiffers 5 "; \"MAAPnext\" for \"MAAP next\""] },
  { id := "42A.pre.maapnext.heading", src := h42A [7], kind := .purpose,
    act := "upon issuance of the new FIRMs using updated rainfall data as part of the MAAP next project undertaken by the Harris County Flood Control District and FEMA, and concurrent with their adoption, this Regulation may require adjustments to more accurately regulate flood risks",
    refs := [.ext "MAAPnext project (Harris County Flood Control District and FEMA)"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.mayNeedAdjustment],
    issues := [.differs (.county 42 "Preface_To_Infrastructure_Regulations" [3]) "containment" "reprint of the Preface paragraph in the Subchapter heading, with \"MAAP next\" (two words) where the Preface has \"MAAPnext\"; not formalized as a SameAs because the text is not identical"] },
  { id := "42A.1.01.adopted", src := src 42 "Sec_1.01_Authority_For_Infrastructure_Regulations" [1], kind := .record, who := cc,
    act := "adopted these Regulations acting in its capacity as the governing body of Harris County and the Harris County Flood Control District",
    model := [``TxLaw.Harris.Rules.RoadsPlats.adoptedFor] },
  { id := "42A.1.01.authority", src := src 42 "Sec_1.01_Authority_For_Infrastructure_Regulations" [1], kind := .record,
    act := "the authority of Harris County to adopt these Regulations and for their contents is derived from Chapter 232 of the Texas Local Government Code, Local Government Code Section 240.901, Transportation Code Sections 251.001-251.059 and 254.001-254.019, as amended, the Harris County Road Law, as amended (Special Laws of the 33rd Texas Legislature, Regular Session, 1913, Chapter 17), and the Flood Control and Insurance Act, as amended",
    refs := [.stateCh .LG "232", .state .LG "240.901", .state .TN "251.001", .state .TN "251.059",
             .state .TN "254.001", .state .TN "254.019",
             .ext "Harris County Road Law (Special Laws of the 33rd Texas Legislature, Regular Session, 1913, Chapter 17)",
             .ext "Flood Control and Insurance Act"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.authorityStatutes] },
  { id := "42A.1.01.amend", src := src 42 "Sec_1.01_Authority_For_Infrastructure_Regulations" [1], kind := .power, who := cc,
    act := "amend these Regulations at any time by a majority of Commissioners Court",
    model := [``TxLaw.Harris.Rules.RoadsPlats.mayAmendOfMembers, ``TxLaw.Harris.Rules.RoadsPlats.mayAmendOfVoting,
              ``TxLaw.Harris.Rules.RoadsPlats.amendment_readings_differ],
    issues := [.ambiguous "\"a majority of Commissioners Court\": a majority of the Court's members, or of those voting"] },
  { id := "42A.1.02.area", src := src 42 "Sec_1.02_-_Area_Covered_By_Infrastructure_Regulations" [1], kind := .scope,
    act := "these Regulations apply in all unincorporated areas of Harris County, Texas, and in those areas where Harris County maintains the rights-of-way",
    model := [``TxLaw.Harris.Rules.RoadsPlats.regulationsApply] }]

def c42t2a : List Norm := [
  { id := "42A.2.intro", src := t2 [1], kind := .construction,
    act := "unless the context demonstrates a different application, the § 2 words have the meanings given for the purposes of the Regulations of Harris County, Texas for the Approval and Acceptance of Infrastructure",
    refs := [.county 42 "Subchapter_42B_-_Residential_Building_Code_Standards"],
    issues := [.typo "the regulations are called \"Subchapter 42B of the Harris County Code\"; in the code they are Subchapter 42A, and 42B is the Residential Building Code Standards"] },
  dfn "42A.2.01.lab" (t2 [2]) "Accredited Laboratory"
    "a laboratory accredited by the American Association for Laboratory Accreditation (A2LA) or the American Association of State Highway and Transportation Officials (AASHTO) in the field of construction materials testing"
    (refs := [.ext "A2LA accreditation", .ext "AASHTO accreditation"])
    (model := [``TxLaw.Harris.Rules.RoadsPlats.accreditedLab, ``TxLaw.Harris.Rules.RoadsPlats.aashto_lab_accredited_but_not_geotechnical]),
  dfn "42A.2.01a.complete" (t2 [3]) "Administratively Complete"
    "a completed permit application that is submitted to the County Engineer along with all required fees and includes all the required documents or Plans listed on the Administratively Complete Checklist provided on the Harris County Engineering - Permits website"
    (refs := [.ext "Administratively Complete Checklist, Harris County Engineering - Permits website"])
    (model := [``TxLaw.Harris.Rules.RoadsPlats.administrativelyComplete])
    (issues := [.differs (ch19 "Sec_2.03_Administratively_Complete") "D161" "numbered 2.01.a; \"Engineering – Permits\" with an en dash for a hyphen; otherwise the same text"]),
  { id := "42A.2.01a.review", src := t2 [3], kind := .construction,
    act := "an Administratively Complete permit application is ready for technical review",
    model := [``TxLaw.Harris.Rules.RoadsPlats.readyForTechnicalReview, ``TxLaw.Harris.Rules.RoadsPlats.no_review_without_fees],
    issues := [.differs (ch19 "Sec_2.03_Administratively_Complete") "D161" "numbered 2.01.a; \"Engineering – Permits\" with an en dash for a hyphen; otherwise the same text"] },
  dfn "42A.2.02.baseflood" (t2 [4]) "Base Flood"
    "the national standard on which the floodplain management and insurance requirements of the National Flood Insurance Program (NFIP) are based; Special Flood Hazard Areas (SFHAs), depicted on FEMA Flood Insurance Rate Maps (FIRMs), are areas subject to inundation by the base flood having a one percent or greater probability of being equaled or exceeded during any given year (a 1% or 100-year flood event)"
    (refs := [.ext "National Flood Insurance Program (NFIP)", .ext "FEMA Flood Insurance Rate Maps (FIRMs)"])
    (model := [``TxLaw.Harris.Rules.RoadsPlats.inSfha, ``TxLaw.Harris.Rules.RoadsPlats.base_flood_is_100_year])
    (issues := [.differs (ch19 "Sec_2.04_Base_Flood") "D162" "numbered 2.02 and begins \"A\"; \"one percent\" for \"one-percent\""]),
  dfn "42A.2.03.bfe" (t2 [5]) "Base Flood Elevation (BFE)"
    "the calculated elevation or level above mean sea level that flood waters may reach during the base flood"
    (issues := [.differs (ch19 "Sec_2.05_Base_Flood_Elevation") "D163" "numbered 2.03; adds the abbreviation \"(BFE)\""]),
  dfn "42A.2.04.buildable" (t2 [6]) "Buildable Area"
    "that portion of a residential lot shown on a final plat upon which a single-family dwelling unit or a multi-family residential structure may be lawfully constructed, located or placed, including a site built home, modular home, manufactured home, duplex, townhouse, or a multi-unit residential building, in accordance with applicable building restriction lines, covenants, plat notations, and setbacks, if any",
  dfn "42A.2.05.coastal" (t2 [7]) "Coastal Areas"
    "areas which border on bays or estuaries or other waterways subject to tidal action which are subject to possible flooding or increased flood levels because of tidal action, hurricane surge or rising water due to storms, hurricanes or tsunamis; a coastal area is not necessarily in a \"V\" Zone"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.coastalArea])
    (issues := [.differs (ch19 "Sec_2.09_Coastal_Areas") "D164" "numbered 2.05; \"means\" for \"mean\""]),
  { id := "42A.2.05.fis", src := t2 [7], kind := .obligation, who := .dept "Harris County Engineering Department",
    act := "refer to the FEMA Flood Insurance Study in cases where there is a question as to whether an area is a coastal area",
    refs := [.ext "FEMA Flood Insurance Study"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.coastalArea],
    issues := [.differs (ch19 "Sec_2.09_Coastal_Areas") "D164" "the Harris County Engineering Department (not the County Engineer) refers to the FEMA Flood Insurance Study (not \"the Flood Insurance Study\")"] },
  dfn "42A.2.06.conduit" (t2 [8]) "Conduit" "any open or closed device for conveying flowing water",
  dfn "42A.2.07.ce" (t2 [9]) "County Engineer"
    "the holder of the statutory position of the County Engineer for Harris County or the employee designated by the County Engineer to perform a task required by these Regulations"
    (refs := [ch1s2 [8]])
    (model := [``TxLaw.Harris.Rules.RoadsPlats.actsAsCountyEngineer]),
  dfn "42A.2.08.curb" (t2 [10]) "Curb and Gutter Section"
    "a full width concrete pavement with curb, either doweled on six-inch curbs or doweled four-inch by twelve-inch curb, or combined curb and gutter sections for asphalt concrete pavement"
    (issues := [.typo "the history tag \"{Revised by Order of 10-10-2023)\" opens with a brace and closes with a parenthesis"]),
  dfn "42A.2.09.design" (t2 [11]) "Design Storm Event"
    "the rainfall intensity upon which the drainage facility will be sized",
  { id := "42A.2.09.tp40", src := t2 [11], kind := .construction,
    act := "references to rainfall conditions in these specifications apply to \"Technical Paper No. 40, U. S. Weather Bureau\", published by the U. S. Department of Agriculture, Soil Conservation Service",
    refs := [.ext "Technical Paper No. 40, U. S. Weather Bureau"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.designStormSource, ``TxLaw.Harris.Rules.RoadsPlats.rainfall_source_conflict],
    issues := [.conflict (.county 42 "Preface_To_Infrastructure_Regulations" [2]) "the Preface says the Regulation has been adjusted to NOAA Atlas 14 rainfall",
               .ambiguous "a U.S. Weather Bureau paper is said to be published by the Department of Agriculture, Soil Conservation Service"] },
  dfn "42A.2.10.dam" (t2 [12]) "Drainage Area Map"
    "the area map of a watershed, which is subdivided to show the area served by each subsystem",
  dfn "42A.2.11.elevation" (t2 [13]) "Elevation" "height above mean sea level"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.elevationDefinedFrom])
    (issues := [.differs (ch19 "Sec_2.17_Elevation") "D165" "numbered 2.11; spells out \"Flood Insurance Rate Map (FIRM)\""]),
  { id := "42A.2.11.datum", src := t2 [13], kind := .standard,
    act := "the North American Vertical Datum (NAVD) of 1988 (2001 Adjusted) is used; any future studies changing the Flood Insurance Rate Map (FIRM) which are referenced to a later re-leveling of the vertical control system are used whenever a revised FIRM becomes effective",
    refs := [.ext "North American Vertical Datum (NAVD) of 1988 (2001 Adjusted)"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.elevationDatum, ``TxLaw.Harris.Rules.RoadsPlats.elevation_datum_conflict],
    issues := [.conflict (.county 42 "Sec_2_Use_Of_Terms" [23]) "elevation is height above mean sea level, which § 2.20 defines by the 1929 Coast and Geodetic Survey datum, not NAVD 1988",
               .differs (ch19 "Sec_2.17_Elevation") "D165" "numbered 2.11; spells out \"Flood Insurance Rate Map (FIRM)\""] },
  dfn "42A.2.12.extreme" (t2 [14]) "Extreme Event"
    "a rainfall event which exceeds the Design Storm Event up-to and including the 100-year frequency, resulting in surcharge of the underground storm sewer system and overland sheet flow"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.extremeEvent, ``TxLaw.Harris.Rules.RoadsPlats.five_hundred_year_not_extreme]),
  dfn "42A.2.13.fema" (t2 [15]) "FEMA" "the Federal Emergency Management Agency",
  dfn "42A.2.14a.easement" (t2 [16]) "Floodplain Easement"
    "the area of a residential lot shown on a final plat that is within the 100-year floodplain as determined by the current Flood Insurance Rate Map (FIRM)"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.easementAreaByDefinition, ``TxLaw.Harris.Rules.RoadsPlats.easement_definition_wider_than_trigger])
    (issues := [.ambiguous "the easement covers any part of a residential lot in the floodplain, while §§ 4.03 and 4.07 require it when the buildable area is in the floodplain",
                .typo "two definitions are numbered 2.14 (2.14.a Floodplain Easement and 2.14 Geotechnical Engineer)"]),
  { id := "42A.2.14a.notice", src := t2 [16], kind := .construction,
    act := "the Floodplain Easement provides notice that the residential lot is subject to special development and permitting requirements by local governments implementing flood hazard area regulations as part of a flood management program developed in compliance with the National Flood Insurance Program or Texas Water Code Section 16.315; it encumbers that portion of a residential lot that may be used for residential purposes which may be flood prone or in a flood hazard area based on the current FIRM; improvements constructed or placed in it, including single-family and multi-family dwelling units, may be subject to additional floodplain management regulations",
    refs := [.ext "National Flood Insurance Program", .state .WA "16.315"] },
  dfn "42A.2.14.geotech" (t2 [17]) "Geotechnical Engineer"
    "a registered Professional Engineer in the State of Texas who works for or with an engineering firm registered in the State of Texas that maintains current accreditation by the American Association for Laboratory Accreditation (A2LA) in the area of geotechnical soils testing specified by Harris County"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.geotechnicalEngineer]),
  { id := "42A.2.14.lab", src := t2 [17], kind := .standard, who := .role "Geotechnical Engineer",
    act := "all geotechnical soils laboratory testing done in support of the work of the Geotechnical Engineer is performed by the A2LA accredited laboratory, and the accreditation includes the specific geotechnical soils testing requested",
    refs := [.ext "A2LA accreditation"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.geotechnicalEngineer] },
  { id := "42A.2.14.aashto", src := t2 [17], kind := .permission, who := .role "Geotechnical Engineer",
    act := "use laboratory accreditation by AASHTO for the requested laboratory and/or field testing in lieu of A2LA accreditation",
    cond := [.fact "the Geotechnical Engineer is performing design-related services for a roadway construction project"],
    refs := [.ext "AASHTO accreditation"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.geotechnicalEngineer, ``TxLaw.Harris.Rules.RoadsPlats.aashto_lab_accredited_but_not_geotechnical],
    issues := [.ambiguous "an AASHTO-only laboratory is an Accredited Laboratory under § 2.01 but cannot serve a Geotechnical Engineer outside roadway design"] },
  { id := "42A.2.14.proof", src := t2 [17], kind := .obligation, who := .role "Geotechnical Engineer",
    act := "provide proof of usage of an engineering firm whose laboratory maintains A2LA and/or AASHTO accreditation for the services to be provided",
    issues := [.gap "to whom and when the proof is provided is not stated"] },
  dfn "42A.2.15.hcfcd" (t2 [18]) "HCFCD" "the Harris County Flood Control District" (refs := [ch1s2 [18]]),
  dfn "42A.2.16.hgl" (t2 [19]) "Hydraulic Grade Line"
    "the line representing the pressure head available at any given point within the drainage system",
  dfn "42A.2.17.infill" (t2 [20]) "In-fill Development"
    "the development of open tracts of land in areas where the storm drainage infrastructure is already in place and takes advantage of the existing infrastructure as a drainage outlet",
  dfn "42A.2.18.latent" (t2 [21]) "Latent Defects"
    "a defect or condition of construction which does not comply with the construction documents or design intent, generally a hidden or concealed defect which cannot be discovered by reasonable or customary inspection, examination or observation at either the time of construction or substantial completion, but which manifests over time"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.latentDefect])
    (issues := [.typo "\"the construction documents or designs intent\""]),
  dfn "42A.2.19.lot" (t2 [22]) "Lot" "any platted lot, parcel, or reserve"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.isLot]),
  dfn "42A.2.20.msl" (t2 [23]) "Mean Sea Level"
    "the average height of the surface of the sea for all states of the tide as was established by the United States Coastal and Geodetic Survey in 1929"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.meanSeaLevelDatum, ``TxLaw.Harris.Rules.RoadsPlats.elevation_datum_conflict])
    (issues := [.differs (ch19 "Sec_2.34_Mean_Sea_Level") "D166" "numbered 2.20; otherwise the same text"]),
  dfn "42A.2.21.person" (t2 [24]) "Person"
    "any individual or group of individuals, corporation, partnership, association, or any other organized group of persons, including State and Local governments and agencies thereof"
    (refs := [ch1s2 [34]]) (model := [``TxLaw.Harris.Rules.RoadsPlats.isPerson])
    (issues := [.differs (ch19 "Sec_2.39_Person") "D167" "numbered 2.21; the cross reference to Chapter 1, Section 2.1 is inline"])]

/-- A § 2.22 rainfall frequency definition. -/
def freq (id : String) (line years : Nat) (yearsWord pctWord : String) (pct : Qty)
    (issues : List Issue := []) : Norm :=
  { id := id, src := t2 [line], kind := .definition, term := s!"{years}-year frequency",
    act := s!"a rainfall intensity having a {pctWord} probability of occurrence in any given year, or nominally likely to occur once every {yearsWord}",
    vals := [⟨"annual probability of occurrence", .eq pct⟩],
    model := [``TxLaw.Harris.Rules.RoadsPlats.statedProbability, ``TxLaw.Harris.Rules.RoadsPlats.rainfallFrequencies],
    issues := issues }

def c42t2b : List Norm := [
  dfn "42A.2.22.rainfall" (t2 [25]) "Rainfall Frequency"
    "the probability of a rainfall event of defined characteristics occurring in any given year"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.statedProbability]),
  { id := "42A.2.22.nws", src := t2 [25], kind := .construction,
    act := "information on rainfall frequency is published by the National Weather Service; for the purpose of storm drainage design, the frequencies listed in § 2.22 (1)-(7) are applicable",
    refs := [.ext "National Weather Service rainfall frequency information"],
    model := [``TxLaw.Harris.Rules.RoadsPlats.rainfallFrequencies] },
  freq "42A.2.22.2yr" 26 2 "two years" "50%" (qty 50 .percent),
  freq "42A.2.22.3yr" 27 3 "three years" "33%" (qty 33 .percent)
    (issues := [.ambiguous "\"33%\" is an approximation of 1/3; every other row's percentage is exactly 1/N (rainfall_table_exact_but_three_year)"]),
  freq "42A.2.22.5yr" 28 5 "five years" "20%" (qty 20 .percent),
  freq "42A.2.22.10yr" 29 10 "ten years" "10%" (qty 10 .percent),
  freq "42A.2.22.25yr" 30 25 "twenty-five years" "4%" (qty 4 .percent),
  freq "42A.2.22.100yr" 31 100 "one hundred years" "1%" (qty 1 .percent),
  freq "42A.2.22.500yr" 32 500 "five hundred years" "0.2%" (dec 2 1 .percent)
    (issues := [.differs (.county 42 "Sec_2_Use_Of_Terms" [28]) "D401" "the same sentence as the 5-year row with \"(7) 500-year\", \"0.2%\" and \"five hundred years\""]),
  dfn "42A.2.23.redevelopment" (t2 [33]) "Redevelopment"
    "a change in land use that alters the impervious cover from one type of development to either the same type or another type and takes advantage of the existing infrastructure in place as a drainage outlet",
  dfn "42A.2.24.reslot" (t2 [34]) "Residential lot"
    "a lot, parcel or reserve within a subdivision on which a single-family dwelling unit or a multi-family residential structure may be lawfully constructed, located or placed, including a site built home, modular home, manufactured home, townhouse, duplex or a multi-unit residential building",
  dfn "42A.2.24A.ressub" (t2 [35]) "Residential subdivision"
    "(or \"subdivision\") a Subdivision (as defined in Section 2.27), planned unit development, townhouse regime, or similar planned development that is subject to restrictions of record in the Official Public Records of Real Property of Harris County, Texas, that limit a majority of the land, excluding streets, common areas, and public areas, to residential use for single-family homes, townhomes, or duplexes only"
    (refs := [.norm "42A.2.27.subdivision", .ext "Official Public Records of Real Property of Harris County, Texas"])
    (model := [``TxLaw.Harris.Rules.RoadsPlats.residentialSubdivision])
    (issues := [.ambiguous "\"subdivision\" is defined here as a residential subdivision and in § 2.27 as any division of land into two or more parts"]),
  dfn "42A.2.24B.restrictions" (t2 [36]) "Restrictions"
    "one or more restrictive covenants contained or incorporated by reference in a properly recorded map, plat, replat, declaration, or other instrument filed in the real property records or map or plat records, including any amendment or extension of the restrictions",
  dfn "42A.2.24C.covenant" (t2 [37]) "Restrictive covenant"
    "any covenant, condition, or restriction contained in a dedicatory instrument, whether mandatory, prohibitive, permissive, or administrative",
  dfn "42A.2.25.ditch" (t2 [38]) "Roadside Ditch Sections"
    "ditch sections adjacent to either full width reinforced concrete pavement or asphaltic concrete pavement",
  dfn "42A.2.26.sheet" (t2 [39]) "Sheet Flow"
    "the overland storm runoff that is not conveyed in a defined conduit and is typically in excess of the capacity of the conduit or roadside ditch",
  dfn "42A.2.27.subdivision" (t2 [40]) "Subdivision"
    "a division of any tract of land into two or more parts for the purpose of laying out any subdivision or any tract of land or any addition to the city, or for laying out suburban lots or building lots, or any lots, and streets, alleys or parts of other portions intended for public use or the use of the purchasers or owners of lots fronting thereon or adjacent thereto; it includes re-subdivision (replat) but not the division of land in parcels or tracts of ten acres or more and not involving any new streets, alleys or easements of access"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.isSubdivision, ``TxLaw.Harris.Rules.RoadsPlats.ten_acre_lots])
    (issues := [.differs (ch19 "Sec_2.44_Subdivision") "D168" "numbered 2.27; \"buildings lots\" for \"building lots\"",
                .typo "\"suburban lots or buildings lots\"",
                .ambiguous "\"ten acres or more\" here; § 4.04 excepts lots \"more than 10 acres\", so an exactly-10-acre division is neither a subdivision nor excepted"]),
  { id := "42A.2.27.statutes", src := t2 [40], kind := .construction,
    act := "the Subdivision definition is based on current state statutes; should the statutes be changed, the new definition governs",
    issues := [.gap "the statutes are not named"] },
  dfn "42A.2.28.substantial" (t2 [41]) "Substantial modification"
    "changes to the approved plans, plat, and/or drainage report or change of use that will increase impervious cover, or the volume and/or peak discharge of the stormwater runoff from portions of, or the whole of the project, or any other change that would affect the volume or peak discharge of stormwater runoff that would cause adverse impacts to off-site properties"
    (model := [``TxLaw.Harris.Rules.RoadsPlats.substantialModification])
    (issues := [.differs (ch19 "Sec_2.46_Substantial_Modification") "D169" "numbered 2.28; \"plans\" lower case"]),
  dfn "42A.2.29.unincorporated" (t2 [42]) "Unincorporated Area"
    "the area in Harris County, Texas, which is not within an incorporated area of a city, town, and village or within the jurisdiction of the Port of Houston Authority of Harris County, Texas, being that area within 2,500 feet of the thread of the Houston Ship Channel that is eligible for limited purpose annexation pursuant to Texas Local Government Code Section 43.136"
    (refs := [.state .LG "43.136", ch1s2 [51]])
    (model := [``TxLaw.Harris.Rules.RoadsPlats.unincorporatedArea])
    (issues := [.differs (ch19 "Sec_2.48_Unincorporated_Area") "D170" "numbered 2.29; \"which\" for \"that\"; \"city, town, and village\"; \"Port of Houston Authority of Harris County, Texas\" for \"Port of Houston Authority Navigation District\"; inline cross reference",
                .typo "the quotation opened before \"jurisdiction of the Port of Houston Authority\" is never closed"])]

def c42asides : List Aside := [
  { src := h42A [1], kind := .caption, gloss := "title of the regulations" },
  { src := h42A [2], kind := .editorNote, gloss := "the amendatory orders of 2019, 2020 and 2021 were effective upon adoption" },
  { src := h42A [3], kind := .history },
  { src := h42A [4], kind := .caption },
  { src := h42A [8], kind := .history },
  { src := h42A [9], kind := .caption, gloss := "title of the regulations, repeated" },
  { src := pre [4], kind := .history },
  { src := src 42 "Sec_1.01_Authority_For_Infrastructure_Regulations" [2], kind := .history },
  { src := src 42 "Sec_1.02_-_Area_Covered_By_Infrastructure_Regulations" [2], kind := .history },
  { src := t2 [43], kind := .history }]

/-! ## Assembly -/

def norms : List Norm :=
  c41Chead ++ c41C2 ++ c41C3a ++ c41C3b ++ c41C4 ++ c41C5 ++ c41C6to10 ++
  c41F1to3 ++ c41F4 ++ c41F5a ++ c41F5b ++ c41F6to13 ++
  freePassageNorms ++ c41J ++ c42pre ++ c42t2a ++ c42t2b

/-- The Subchapter 42A heading reprints the Preface (containment, no paragraph
cluster); "MAAP next" there, "MAAPnext" in the Preface. -/
def sameAs : List SameAs := [
  { src := h42A [5], canon := pre [1], cluster := "containment" },
  { src := h42A [6], canon := pre [2], cluster := "containment" }]

def asides : List Aside :=
  c41Casides ++ c41Fasides ++ freePassageAsides ++ c41Jasides ++ c42asides

def shard : Shard := { id := "S32", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S32
