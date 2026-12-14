import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.GameRooms
import TxLaw.Harris.Rules.BusinessMetalRecycling
import TxLaw.Harris.Rules.BusinessSOB

/-!
# Norms of shard S17

Chapter 28: the end of the Game Room Regulations (Subchapter 28C, §§ 3.8–3.15:
prohibited employment, distancing, memberships, machine tax permits, illegal
machines, the charitable bingo and food and beverage exemptions, ownership
defenses, injunctions), the whole of the Metal Recycling Entity Regulations
(Subchapter 28E, Order of 12-4-2012, §§ 1–20), and the start of the Sexually
Oriented Business Regulations (Subchapter 28F, §§ 1.1–1.4, 2.1–2.2), formalized
as `TxLaw.Harris.Norm.Norm`s following `data/harris/norms/BRIEF.md`.

Findings recorded as `issues`:
* GR § 3.8(b) bars anyone *ever* convicted of a § 2.2(b)(1) offense, with no
  look-back, undoing § 2.2(b)(1)'s two- and five-year periods.
* GR § 3.8 line 5 (cluster D247) makes "an Owner or Operator" the offender
  where the sibling subsections say "a Person".
* GR § 3.9(e) (cluster D250) drops the per-door clause of § 3.2(e), as it must.
* GR § 3.9(f)(1) exempts Game Rooms meeting "Subsection 3.13(c)", read as the
  food and beverage exemption (§ 3.13 calls its sworn-statement list
  "3.13(c)(3)"); the charitable bingo exemption then gives no distance relief.
* GR § 3.9(f)(2) repeats the § 3.9(d) grandfather exemption.
* GR § 3.11(b) sets the county machine fee at 25% of the State fee, § 3.11(d)
  sets the cost of a tax permit for a locked machine at $100; the State fee
  is not cited.
* GR § 3.11 states the duty to display the "video tax stamp decal" only in
  its penalty clause.
* GR § 3.12 has no Class A clause of its own (LG § 234.138 supplies one), and
  is the only subsection with mandatory denial/revocation.
* GR § 3.12(b) and (c) both price illegal-gambling machines at $10,000; whether
  they are cumulative is not said.
* GR § 3.13(c)(2)(5) measures 51% of "total net income", § 3.13(c)(7)(b) a
  "51 percent or more food or beverage sales threshold".
* GR § 3.13(c) says an applicant must meet "Subsections (1)-(7)", which include
  definitions, recordkeeping and examination powers, not only conditions.
* GR § 3.14 says "under this Section", though it defines no offense.
* GR § 3.15 lets the County recover mediation fees, which LG § 234.137 omits.
* MR § 1 (cluster D117) says "regulations" for Ch 9's "Rules"; its
  Occupations Code pin cites are malformed ("1956(4)", "1956.-001(8)").
* MR § 1 "Sheriff" includes an "appointed designee"; Ch 1 § 2.1 speaks of
  employees of the Sheriff's Office assigned by the Sheriff.
* MR § 2 takes ordinary-course sellers outside the article, yet § 8(c) sets
  record conditions for exactly those sales.
* MR § 3 sets no penalty for operating without a license.
* MR § 4(c) says the County "refuses to issue an application" (a license).
* MR § 6(a)(4) requires verified evidence the transferor is 18 or over, while
  § 9(a) permits receipts from a minor with a parent's consent.
* MR § 6(d) makes a failure a "misdemeanor" with no grade or fine.
* MR § 8(a) uses "dealer", undefined; "holidays" undefined; whether the
  24-hour can period excludes weekends is not said.
* MR § 8(c)(3) is garbled ("which the metal recycling entity, provided that")
  and asks for the license "and" tax number where either qualifies.
* MR § 10 speaks of a "new license" and an "amended license" for the same
  instrument, and of approval of the "new site" even for a name change.
* MR § 11 says "this chapter" (Ch 28 as a whole?).
* MR § 12(b)(3) lists an extension request among the "unless" cases that end
  the ban on removal; read as extending the hold.
* MR § 13(a) lists §§ 6–10 and 12, including § 10 (name/address change) and
  omitting § 11.
* MR § 14(b) reaches County property ("political subdivisions") on a receipt,
  where § 14(a) requires a Purchasing Agent bill of sale or Court order.
* MR §§ 15 and 18(g) say "recycling entity" and "recycled metal facility".
* MR § 17 exempts window units, but air conditioning units are building
  construction materials under § 1, so § 13(b) still applies.
* MR § 18(c)(1) has "fence or all"; its street-side rule repeats the six-foot
  height of § 18(c)(2).
* MR § 18(b), (j) "County Fire Marshall" (misspelt).
* MR § 18(m) (cluster D039) repeats § 12(c) for Section 18.
* MR § 19(a), (c) say "permit" for license; § 19(a) has the Sheriff decide
  where § 4(b) has the County; § 19(a) omits "refusal of" before "renewal".
* MR § 19(c): "Upon receipt of such notice" read as receipt of the appeal.
* MR § 19(d) delivers the decision "in the same manner as a notice under
  subsection D(1) above": there is no D(1); the notice rule is § 19(b).
* SOB § 1.1 line 3 (cluster D254) differs from line 2: Chapter 243 for 234,
  regulation of SOBs for prohibition of Massage Parlors, adds human
  trafficking; line 6 (D231) says "and any other law(s)" for "or".
* SOB § 1.2 line 1 (D232) "All Peace Officers" for "Any Peace Officer";
  line 4 cites "Section 243" for Chapter 243.
* SOB § 1.4: "Church" has "worship of for propagating"; "Interlocal
  Agreement" has "incorporate municipality"; "Fire Safety Official" has
  "Marshall"; "Residential Neighborhood" is a single structure; "Harris County"
  means only the unincorporated area; "School" includes colleges where Ch 1
  § 2.1 does not; "SOB" may or may not apply the primary-business test to the
  named kinds; "Nudity" and "Semi-Nude" differ on the male chest.
* SOB § 1.4 "SOB Owner" (D187–D189) and "SOB Permit Administrator" (D235)
  differ from the Boarding Home and Game Room definitions only in the business
  named and "10" for "ten".
* SOB § 2.1 (D190–D198, D221, D237) differs from the Boarding Home and Game
  Room application rules: up to three inspections the Administrator "shall
  conduct", "initial" for "first", "and/or" for "or", copy of the diagram.
* SOB § 2.1(a) mandates approval once the SOB "passes inspection", though
  § 2.2 lists other mandatory denial grounds.
* SOB § 2.1(d) (last para.): failure to give (d)(9) denies "the distance
  exemption", but any missing item already denies the application.
* SOB § 2.1(e) makes an *attempt* to transfer a violation; the Class A clause
  reaches only actual transfers.
* SOB § 2.2(a)(2) includes persons "currently charged", for whom the
  look-back dates (violation, conviction, release) may not exist.
* SOB § 2.2(b) gives notice by posting on the door of an SOB that, for a
  first application, is only proposed.
-/

namespace TxLaw.Harris.Norms.S17

open TxLaw TxLaw.Rules TxLaw.Harris.Norm

/-- The provisions of shard S17, as (chapter, anchor name). Generated by
`python3 -I tools/harris_shards.py . lean S17`; do not edit. -/
def items : List (Nat × String) := [
  (28, "3.8_Prohibited_Employment"),
  (28, "3.9_Distancing_Restrictions"),
  (28, "3.10_Game_Room_Memberships"),
  (28, "3.11_Machines_Located_In_A_Game_Room"),
  (28, "3.12_Illegal_Machines"),
  (28, "3.13_Requirements_To_Qualify_For_Food_And_Beverage_Sales_Or_Charitable_Bingo_Exemptions"),
  (28, "3.14_Owners_Of_An_Illegal_Game_Room"),
  (28, "3.15_Injunction_And_Civil_Penalty"),
  (28, "Sec_1_Definitions_Metal_Recycling"),
  (28, "Sec_2_Regulations_Inapplicable_To_Certain_Activities"),
  (28, "Sec_3_License_Required"),
  (28, "Sec_4a_Information_On_Application"),
  (28, "Sec_4b_Review_By_County"),
  (28, "Sec_4c_Provision_For_Hearing"),
  (28, "Sec_4d_Change_In_Information"),
  (28, "Sec_5_Licenses_Fees"),
  (28, "Sec_6a_Information_Required_For_Each_Item"),
  (28, "Sec_6b_Forwarding_Records_To_Website"),
  (28, "Sec_6c_Numbered_Receipts"),
  (28, "Sec_6d_Inspection_And_Copying"),
  (28, "Sec_6e_Video_Recordings"),
  (28, "Sec_7_Stock_To_Be_Open_For_Examination"),
  (28, "Sec_8a_Hold_Period"),
  (28, "Sec_8b_Peace_Officer_Hold"),
  (28, "Sec_8c_Exceptions"),
  (28, "Sec_9a_Items_From_A_Minor"),
  (28, "Sec_9b_Records"),
  (28, "Sec_10_Change_In_Business_Name_Or_Address"),
  (28, "Sec_11_Investigations"),
  (28, "Sec_12a_Report_To_Sheriff"),
  (28, "Sec_12b_Holds_By_Peace_Officer"),
  (28, "Sec_12c_Failure_To_Comply"),
  (28, "Sec_13a_Compliance_With_Other_Sections"),
  (28, "Sec_13b_Additional_Requirements"),
  (28, "Sec_14a_Harris_County_Property"),
  (28, "Sec_14b_Other_Governmental_Property"),
  (28, "Sec_14c_Public_Utility_Company"),
  (28, "Sec_15_Original_Packaging"),
  (28, "Sec_16_Property_Inscribed_With_Company_Name"),
  (28, "Sec_17_Air_Conditioning_Unit_Parts"),
  (28, "Sec_18a_Compliance"),
  (28, "Sec_18b_Flammable_Liquids_In_Vehicles"),
  (28, "Sec_18c_Fencing,_Wall_Requirements"),
  (28, "Sec_18d_Construction,_Maintenance_Of_Fence_Or_Wall"),
  (28, "Sec_18e_Wall,_Door_As_Part_Of_Fence"),
  (28, "Sec_18f_Gates"),
  (28, "Sec_18g_Use_Of_Premises_Outside_Enclosure"),
  (28, "Sec_18h_Arrangement_Of_Materials"),
  (28, "Sec_18i_Control_Of_Vegetation"),
  (28, "Sec_18j_Compliance_With_Regulations"),
  (28, "Sec_18k_Improved_Surface"),
  (28, "Sec_18l_Vector_And_Rodent_Control"),
  (28, "Sec_18m_Violations_And_Penalties"),
  (28, "Sec_18n_Hours_For_Purchasing_Regulated_Material"),
  (28, "Sec_19a_Grounds_For_Rejection"),
  (28, "Sec_19b_Notice"),
  (28, "Sec_19c_Appeal"),
  (28, "Sec_19d_Hearings"),
  (28, "Sec_20_Enforcement_Proceedings"),
  (28, "Sec_1.1_Authority_To_Regulate_SOB"),
  (28, "Sec_1.2_Administration_Of_SOB_Regulations"),
  (28, "Sec_1.3_Areas_Covered_By_SOB_Regulations"),
  (28, "Sec_1.4_General_Definitions_SOB"),
  (28, "Sec_2.1_Application_For_SOB_Permit"),
  (28, "Sec_2.2_Denial_Of_A_Class_1_SOB_Permit")]

/-! ## Shared helpers -/

def c28 (name : String) (l : List Nat) : Src := src 28 name l

/-- "a civil penalty not to exceed $10,000 per violation". -/
def civil10k : Sanction := .civilPenalty (.le (usd 10000))
/-- "grounds for denial, revocation, or suspension of a Game Room permit". -/
def grGrounds : List Sanction :=
  [.discretionary .denyPermit, .discretionary .revokePermit, .discretionary .suspendPermit]

/-! ## Subchapter 28C, Game Rooms, §§ 3.8–3.15 -/

def g38 (l : List Nat) : Src := c28 "3.8_Prohibited_Employment" l
def g39 (l : List Nat) : Src := c28 "3.9_Distancing_Restrictions" l
def g310 (l : List Nat) : Src := c28 "3.10_Game_Room_Memberships" l
def g311 (l : List Nat) : Src := c28 "3.11_Machines_Located_In_A_Game_Room" l
def g312 (l : List Nat) : Src := c28 "3.12_Illegal_Machines" l
def g313 (l : List Nat) : Src :=
  c28 "3.13_Requirements_To_Qualify_For_Food_And_Beverage_Sales_Or_Charitable_Bingo_Exemptions" l
def g314 (l : List Nat) : Src := c28 "3.14_Owners_Of_An_Illegal_Game_Room" l
def g315 (l : List Nat) : Src := c28 "3.15_Injunction_And_Civil_Penalty" l

/-- "any Owner or Operator". -/
def owOp : Party := .anyOf [.role "Owner", .role "Operator"]
def grm : Party := .role "Game Room"
def grOperator : Party := .role "Person who Operates a Game Room"
def grpa : Party := .official "Game Room Permit Administrator"
def fbHolder : Party := .role "holder of a food and beverage sales exemption"

/-- Machines "described in Subsection 1.4(a)(1)-(2)". -/
def machines14 : Ref := .county 28 "1.4_Definitions" [2, 3, 4]
/-- "any offense set forth in Subsection 2.2(b)(1)". -/
def gr22b1 : Ref := .county 28 "2.2_Grounds_For_Denial,_Revocation,_Or_Suspension_Of_A_Game_Room_Permit" (lns 3 9)
/-- § 3.13(c), the food and beverage sales exemption. -/
def gr313c : Ref :=
  .county 28 "3.13_Requirements_To_Qualify_For_Food_And_Beverage_Sales_Or_Charitable_Bingo_Exemptions" (lns 4 31)

def gameRooms : List Norm := [
  -- § 3.8 Prohibited employment (line 1: SameAs D249; line 6: SameAs D248)
  { id := "28.GR.3.8.b.convicted", lest := ["28.GR.3.8.d.civil", "28.GR.3.8.e.classA", "28.GR.3.15.injunction"], src := g38 [2], kind := .prohibition,
    who := .anyOf [.role "Owner", .role "Operator", .role "employee of a Game Room", .agentOf grm,
                   .role "any other individual acting for, or acting on behalf of a Game Room"],
    act := "to have been previously convicted of, entered a plea of nolo contendere or guilty, or received deferred adjudication for any offense set forth in Subsection 2.2(b)(1)",
    refs := [gr22b1],
    model := [``TxLaw.Harris.Rules.GameRooms.s3_8_violated, ``TxLaw.Harris.Rules.GameRooms.lookback_is_ineffective],
    issues := [.gap "the § 3.8 permit-ground clause (line 6) is recorded as SameAs of § 3.1 (D248), in another shard, so it is not linked here",
               .conflict gr22b1 "§ 2.2(b)(1) bars an Applicant, Owner or Operator only for two (misdemeanor) or five (felony) years; § 3.8(b) has no look-back, so anyone ever convicted is barred and the § 2.2 periods never help",
               .ambiguous "the clause forbids a status (having been convicted), not conduct; read as forbidding a Game Room to have such a person act for it"] },
  { id := "28.GR.3.8.c.check", lest := ["28.GR.3.8.d.civil", "28.GR.3.8.e.classA", "28.GR.3.15.injunction"], src := g38 [3], kind := .obligation, who := owOp,
    act := "conduct a criminal background check on every Owner, Operator, employee, and/or any other individual acting for, or acting on behalf of a Game Room",
    issues := [.gap "the § 3.8 permit-ground clause (line 6) is recorded as SameAs of § 3.1 (D248), in another shard, so it is not linked here",
               .gap "the text does not say when or how often the check is done, or what records of it are kept"] },
  { id := "28.GR.3.8.d.civil", src := g38 [4], kind := .penalty, who := owOp,
    act := "failure to comply with any requirement of § 3.8: civil penalty assessed against any Owner or Operator, per violation; every prohibited individual convicted of (or pleading to, or deferred on) a § 2.2(b)(1) offense, and every individual not subjected to a criminal background check, is a separate violation",
    sanctions := [civil10k,
      .eachSeparate "prohibited Owner, Operator, employee, and/or other individual acting for, or acting on behalf of the Game Room who was convicted of, entered a plea of nolo contendere or guilty, or received deferred adjudication for a § 2.2(b)(1) offense",
      .eachSeparate "Owner, Operator, employee, and/or other individual acting for, or acting on behalf of the Game Room not subjected to a criminal background check",
      .eachDaySeparate],
    refs := [gr22b1],
    model := [``TxLaw.Harris.Rules.GameRooms.civilPenaltyCap] },
  { id := "28.GR.3.8.e.classA", src := g38 [5], kind := .penalty, who := owOp,
    act := "an Owner or Operator commits an offense if they intentionally or knowingly Operate a Game Room in violation of § 3.8",
    sanctions := [.offense (some .classA)],
    model := [``TxLaw.Harris.Rules.GameRooms.offenseGrade],
    issues := [.differs (.county 28 "2.8_Penalty_For_Operating_Without_A_Game_Room_Permit" [2]) "D247"
      "\"an Owner or Operator\" for \"A Person\": the offender is limited to Owners and Operators"] },
  -- § 3.9 Distancing (line 1 D249, line 8 D247, line 12 D248)
  { id := "28.GR.3.9.b1.sensitive", lest := ["28.GR.3.9.e.civil", "28.GR.3.15.injunction"], src := g39 [2, 3], kind := .prohibition, who := grm,
    act := "be located, while in operation, within 1,500 feet from any existing or planned school, regular place of religious worship, or residential neighborhood",
    vals := [⟨"distance from an existing or planned school, regular place of religious worship or residential neighborhood", .le (qty 1500 .foot)⟩],
    model := [``TxLaw.Harris.Rules.GameRooms.s3_9_b1, ``TxLaw.Harris.Rules.GameRooms.distancingViolation],
    issues := [.gap "the § 3.9 Class A clause (line 8) and permit-ground clause (line 12) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here"] },
  { id := "28.GR.3.9.planned", src := g39 [3], kind := .definition, term := "Planned",
    act := "steps have been taken toward the facility's or structure's development including but not limited to a permit received, a plat approved, design work started, a bond received, or an order approved by a governmental entity's governing body" },
  { id := "28.GR.3.9.b2.cluster", lest := ["28.GR.3.9.e.civil", "28.GR.3.15.injunction"], src := g39 [2, 4], kind := .prohibition, who := grm,
    act := "be located, while in operation, within a distance of 2,000 feet from where two or more other Game Rooms are located",
    vals := [⟨"distance from two or more other Game Rooms", .le (qty 2000 .foot)⟩,
             ⟨"other Game Rooms within that distance", .ge (qty 2 .count)⟩],
    model := [``TxLaw.Harris.Rules.GameRooms.s3_9_b2, ``TxLaw.Harris.Rules.GameRooms.one_neighbor_is_allowed],
    issues := [.gap "the § 3.9 Class A clause (line 8) and permit-ground clause (line 12) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here"] },
  { id := "28.GR.3.9.c.measure", src := g39 [5], kind := .construction,
    act := "distances under § 3.9 are measured in a straight line from the nearest portion of the building or appurtenances used by the Game Room to the nearest portion of the building or appurtenances used for the purposes identified in Subsection (b)",
    refs := [.norm "28.GR.3.9.b1.sensitive", .norm "28.GR.3.9.b2.cluster"],
    issues := [.ambiguous "\"the purposes identified in Subsection (b)\": (b)(1) names purposes (school, worship, residence) but (b)(2) names other Game Rooms; read as measuring to their buildings too"] },
  { id := "28.GR.3.9.d.grandfather", src := g39 [6], kind := .exemption, who := grm,
    act := "is exempt from the distancing restrictions",
    cond := [.fact "proof that the Applicant continuously owned and operated the Game Room at the same location and under the same name",
             .cmp "start of continuous ownership and operation" (.lt (date 2014 6 1))],
    except := [.fact "the Game Room changes its name, its Owner, and/or adds another Owner after June 1, 2014",
               .fact "its permit was suspended or revoked, or denied renewal, or allowed to lapse"],
    refs := [.norm "28.GR.3.9.b1.sensitive", .norm "28.GR.3.9.b2.cluster"],
    model := [``TxLaw.Harris.Rules.GameRooms.grandfathered],
    gloss := "a Game Room within an exception is considered a new Game Room and not exempt" },
  { id := "28.GR.3.9.d.claimBy", src := g39 [6], kind := .deadline, who := .role "Applicant",
    act := "submit every application claiming a distance exemption under § 3.9",
    timing := [.by_ (date 2015 4 30)],
    model := [``TxLaw.Harris.Rules.GameRooms.grandfather_closed] },
  { id := "28.GR.3.9.e.civil", src := g39 [7], kind := .penalty, who := grOperator,
    act := "Operating a Game Room in violation of § 3.9: civil penalty per violation",
    sanctions := [civil10k, .eachDaySeparate],
    model := [``TxLaw.Harris.Rules.GameRooms.civilPenaltyCap],
    issues := [.differs (.county 28 "3.2_Game_Room_Sign_Required" [5]) "D250" "drops \"Each outside door not marked is considered a separate violation\""] },
  { id := "28.GR.3.9.f.foodBev", src := g39 [9, 10], kind := .exemption, who := grm,
    act := "Game Rooms that meet the requirements of Subsection 3.13(c) are exempt from the distancing requirements",
    refs := [gr313c, .norm "28.GR.3.9.b1.sensitive", .norm "28.GR.3.9.b2.cluster"],
    model := [``TxLaw.Harris.Rules.GameRooms.distanceExempt, ``TxLaw.Harris.Rules.GameRooms.bingo_exempts_hours_not_distance],
    issues := [.ambiguous "\"Subsection 3.13(c)\" is read as the food and beverage sales exemption (§ 3.13 calls its sworn-statement list \"3.13(c)(3)\"); a charitable bingo exemption then gives no distance relief, though §§ 3.2, 3.4 and 3.5 exempt both"] },
  { id := "28.GR.3.9.f.grandfather", src := g39 [9, 11], kind := .exemption, who := grm,
    act := "Game Rooms that meet the requirements of Subsection 3.9(d) are exempt from the distancing requirements",
    refs := [.norm "28.GR.3.9.d.grandfather"],
    model := [``TxLaw.Harris.Rules.GameRooms.distanceExempt],
    gloss := "repeats the exemption of § 3.9(d)" },
  -- § 3.10 Memberships (line 1 D249, line 7 D247, line 8 D248)
  { id := "28.GR.3.10.b.none", lest := ["28.GR.3.10.f.civil", "28.GR.3.15.injunction"], src := g310 [2], kind := .prohibition, who := grm,
    act := "have Game Room memberships, for any purpose",
    model := [``TxLaw.Harris.Rules.GameRooms.s3_10_violated],
    issues := [.gap "the § 3.10 Class A clause (line 7) and permit-ground clause (line 8) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here"] },
  { id := "28.GR.3.10.c.entry", lest := ["28.GR.3.10.f.civil", "28.GR.3.15.injunction"], src := g310 [3], kind := .prohibition, who := grm,
    act := "restrict entry to a Game Room and/or prohibit the participation in any activity inside a Game Room by a patron through the requirement of a Game Room membership",
    model := [``TxLaw.Harris.Rules.GameRooms.s3_10_violated],
    issues := [.gap "the § 3.10 Class A clause (line 7) and permit-ground clause (line 8) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here"] },
  { id := "28.GR.3.10.d.cards", lest := ["28.GR.3.10.f.civil", "28.GR.3.15.injunction"], src := g310 [4], kind := .prohibition, who := grm,
    act := "issue membership cards to any individual for any purpose",
    model := [``TxLaw.Harris.Rules.GameRooms.s3_10_violated, ``TxLaw.Harris.Rules.GameRooms.one_card_violates],
    issues := [.gap "the § 3.10 Class A clause (line 7) and permit-ground clause (line 8) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here"] },
  { id := "28.GR.3.10.e.checkin", lest := ["28.GR.3.10.f.civil", "28.GR.3.15.injunction"], src := g310 [5], kind := .prohibition, who := grm,
    act := "have, make use of, employ, and/or require check-in procedures of any kind prior to entering or before exiting a Game Room",
    model := [``TxLaw.Harris.Rules.GameRooms.s3_10_violated],
    issues := [.gap "the § 3.10 Class A clause (line 7) and permit-ground clause (line 8) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here"] },
  { id := "28.GR.3.10.f.civil", src := g310 [6], kind := .penalty, who := grOperator,
    act := "Operating a Game Room in violation of § 3.10: civil penalty per violation",
    sanctions := [civil10k, .eachSeparate "person denied entry", .eachSeparate "membership card issued",
                 .eachSeparate "individual subjected to any check in procedure prior to entering or before exiting a Game Room",
                 .eachDaySeparate],
    model := [``TxLaw.Harris.Rules.GameRooms.s3_10_violations],
    issues := [.ambiguous "how the per-person, per-card and per-day counts combine (added, or multiplied by days) is not said"] },
  -- § 3.11 Machines (line 1 D249, line 8 D247, line 9 D248)
  { id := "28.GR.3.11.a.taxPermit", lest := ["28.GR.3.11.f.civil", "28.GR.3.15.injunction"], src := g311 [2], kind := .obligation, who := grm,
    act := "obtain an occupation tax permit from the Harris County and State of Texas Tax Assessor-Collector for each Machine described in Subsection 1.4(a)(1)-(2) located in the Game Room",
    refs := [machines14],
    issues := [.gap "the § 3.11 Class A clause (line 8) and permit-ground clause (line 9) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here",
               .ambiguous "\"the Harris County and State of Texas Tax Assessor-Collector\": one permit from the county officer, or a county and a State permit (line 7 speaks of a decal \"from Harris County and the State of Texas\")"] },
  { id := "28.GR.3.11.b.fee", src := g311 [3], kind := .fee, who := grm, whom := some .taxAssessorCollector,
    act := "pay the Harris County Tax Assessor-Collector an annual fee per machine equal to 25 percent of the State's annual fee per machine",
    vals := [⟨"county annual fee per machine", .eq (.pctOf ⟨25, 0⟩ (.param "State's annual fee per machine" (.outside "State of Texas")))⟩],
    timing := [.every (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.GameRooms.countyMachineFee, ``TxLaw.Harris.Rules.GameRooms.county_machine_fee_le_state],
    issues := [.gap "the State statute fixing the State's annual fee is not cited"] },
  { id := "28.GR.3.11.c.location", src := g311 [4], kind := .obligation, who := .role "applicant for a Machine tax permit",
    act := "indicate on every Machine tax permit application the location where the Machines described in Subsection 1.4(a)(1)-(2) are physically located",
    refs := [machines14] },
  { id := "28.GR.3.11.d.lock", hence := ["28.GR.3.11.d.locked"], src := g311 [5], kind := .obligation,
    who := .anyOf [.taxAssessorCollector, .lawEnforcement],
    act := "lock a machine described in Subsection 1.4(a)(1)-(2)",
    cond := [.fact "the machine is found not to be in compliance as to tax permits"],
    refs := [machines14],
    gloss := "printed in the passive voice: \"it shall be locked by the Tax Assessor-Collector's Office or any Peace Officer\"" },
  { id := "28.GR.3.11.d.locked", lest := ["28.GR.3.15.injunction"], src := g311 [5], kind := .prohibition, who := .role "Owner",
    act := "use a locked machine before the Owner purchases a tax permit for it and pays the unlock fee",
    model := [``TxLaw.Harris.Rules.GameRooms.unlockCost] },
  { id := "28.GR.3.11.d.unlockFee", src := g311 [5], kind := .fee, who := .role "Owner",
    act := "to unlock a machine: purchase a tax permit for the machine, regardless of which quarter of the year the unlock fee is paid, then pay an \"unlock fee\" per machine",
    vals := [⟨"tax permit for a locked machine", .eq (usd 100)⟩, ⟨"unlock fee", .eq (.per (usd 5) (.item "machine"))⟩],
    model := [``TxLaw.Harris.Rules.GameRooms.unlockCost],
    issues := [.ambiguous "line 3 makes the county fee 25 percent of the State fee, line 5 prices the tax permit for a locked machine at $100 \"regardless of which quarter\"; whether $100 replaces the 25 percent fee for such machines is not said",
               .gap "to whom the unlock fee is paid is not said"] },
  { id := "28.GR.3.11.e.entry", lest := ["28.GR.3.11.f.civil", "28.GR.3.15.injunction"], src := g311 [6], kind := .obligation, who := grm,
    act := "allow a Peace Officer, Fire Safety Official, and designated County Employee entry to the Game Room to inspect for violations of § 3.11",
    issues := [.gap "the § 3.11 Class A clause (line 8) and permit-ground clause (line 9) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here"] },
  { id := "28.GR.3.11.f.decal", lest := ["28.GR.3.11.f.civil", "28.GR.3.15.injunction"], src := g311 [7], kind := .obligation, who := grm,
    act := "register each machine described in Subsection 1.4(a)(1)-(2) located in the Game Room with a valid current year video tax stamp decal from Harris County and the State of Texas, prominently displayed on each machine",
    refs := [machines14],
    issues := [.gap "the § 3.11 Class A clause (line 8) and permit-ground clause (line 9) are recorded as SameAs of § 2.8 (D247) and § 3.1 (D248), in another shard, so they are not linked here",
               .gap "the decal duty appears only in the penalty clause of § 3.11"] },
  { id := "28.GR.3.11.f.civil", src := g311 [7], kind := .penalty, who := grOperator,
    act := "Operating a Game Room in violation of § 3.11: civil penalty per violation",
    sanctions := [civil10k,
      .eachSeparate "machine described in Subsection 1.4(a)(1)-(2) located in the Game Room that is not registered with a valid current year video tax stamp decal from Harris County and the State of Texas prominently displayed on it",
      .eachDaySeparate],
    model := [``TxLaw.Harris.Rules.GameRooms.civilPenaltyCap] },
  -- § 3.12 Illegal machines
  { id := "28.GR.3.12.a.devices", lest := ["28.GR.3.12.b.civil", "28.GR.3.12.c.civil", "28.GR.3.12.d.mandatory", "28.GR.3.15.injunction"], src := g312 [1], kind := .prohibition, who := grm,
    act := "keep, exhibit, operate, display, or maintain any gambling device that is prohibited by the constitution of this state or Chapter 47 of the Texas Penal Code",
    refs := [.stateCh .PE "47", .ext "Constitution of the State of Texas"] },
  { id := "28.GR.3.12.b.civil", src := g312 [2], kind := .penalty, who := grOperator,
    act := "for any machine described in Subsection 1.4(a)(1)-(2) located in the Game Room that is being used and/or has been used for illegal gambling, additionally a civil penalty on the Person who Operates the Game Room",
    sanctions := [civil10k],
    refs := [machines14],
    model := [``TxLaw.Harris.Rules.GameRooms.maxGamblingPenalty, ``TxLaw.Harris.Rules.GameRooms.machinesInViolation],
    issues := [.ambiguous "\"Additionally\": whether the (b) penalty per machine used for gambling is cumulative with the (c) penalty per violation is not said"] },
  { id := "28.GR.3.12.c.deemed", src := g312 [3], kind := .construction,
    act := "if a law enforcement agency determines through an investigation that a Game Room was in operation violating Chapter 47 of the Texas Penal Code, every machine described in Subsection 1.4(a)(1)-(2) located in the Game Room is considered in violation of § 3.12",
    refs := [.stateCh .PE "47", machines14],
    model := [``TxLaw.Harris.Rules.GameRooms.machinesInViolation, ``TxLaw.Harris.Rules.GameRooms.finding_reaches_every_machine] },
  { id := "28.GR.3.12.c.civil", src := g312 [3], kind := .penalty, who := grOperator,
    act := "Operating a Game Room in violation of § 3.12: civil penalty per violation",
    sanctions := [civil10k, .eachDaySeparate],
    model := [``TxLaw.Harris.Rules.GameRooms.maxGamblingPenalty, ``TxLaw.Harris.Rules.GameRooms.finding_never_lowers] },
  { id := "28.GR.3.12.d.mandatory", src := g312 [4], kind := .ground,
    act := "any violation of § 3.12: grounds for mandatory denial and/or mandatory revocation of a Game Room permit",
    sanctions := [.denyPermit, .revokePermit],
    refs := [.state .LG "234.138"],
    model := [``TxLaw.Harris.Rules.GameRooms.sanctionFor, ``TxLaw.Harris.Rules.GameRooms.s3_12_differs, ``TxLaw.Harris.Rules.GameRooms.hasOwnClassAClause],
    issues := [.gap "§ 3.12 has no Class A misdemeanor clause of its own, unlike §§ 3.1–3.11; LG § 234.138 (restated in § 1.2) makes knowing operation in violation a Class A misdemeanor anyway"] },
  { id := "28.GR.3.12.e.noDefense", src := g312 [5], kind := .construction,
    act := "an individual's compliance with these Regulations, including Operating a Game Room under a permit issued pursuant to these Regulations, is not a defense to prosecution for an offense under Chapter 47 of the Texas Penal Code",
    refs := [.stateCh .PE "47"],
    model := [``TxLaw.Harris.Rules.GameRooms.ch47Defense, ``TxLaw.Harris.Rules.GameRooms.no_paper_defenses] },
  -- § 3.13 Exemptions
  { id := "28.GR.3.13.a.multiple", src := g313 [1], kind := .permission, who := .role "Game Room permit holder",
    act := "apply for multiple exemptions" },
  { id := "28.GR.3.13.a.stated", src := g313 [2], kind := .obligation,
    act := "clearly state any exemption granted on the Game Room permit" },
  { id := "28.GR.3.13.b.bingo", src := g313 [3], kind := .eligibility, who := .role "Applicant",
    act := "qualifies for a charitable bingo exemption",
    cond := [.fact "the Applicant can show a valid and current Texas Lottery Commission Charitable Bingo License as described in Chapter 2001 of the Texas Occupations Code"],
    refs := [.stateCh .OC "2001"],
    model := [``TxLaw.Harris.Rules.GameRooms.Exemptions, ``TxLaw.Harris.Rules.GameRooms.bingo_exempts_hours_not_distance] },
  { id := "28.GR.3.13.b.showing", src := g313 [3], kind := .procedure, who := .role "Applicant",
    act := "an original certificate or copy of the charitable bingo license presented with the complete Game Room permit application at the time of application or permit renewal is sufficient to show it" },
  { id := "28.GR.3.13.c.all", src := g313 [4], kind := .eligibility, who := .role "Applicant",
    act := "qualifies for a Food and Beverage Sales exemption if it meets all requirements of Subsections 3.13(c)(1)-(7)",
    refs := [gr313c],
    issues := [.ambiguous "Subsections (1)-(7) include definitions, the sworn statement, renewal, grounds for denial, examination and recordkeeping, not only the qualifying conditions, which (c)(2) restates"] },
  { id := "28.GR.3.13.c1.meanings", src := g313 [5], kind := .construction,
    act := "the following words and terms, when used in § 3.13(c), have the following meaning unless the context clearly indicates otherwise" },
  { id := "28.GR.3.13.c1.service", src := g313 [6], kind := .definition, term := "Food or Beverage Service",
    act := "cooking or assembling food on premises, primarily for on premises consumption; commercially pre-packaged items which require no heating, cooking, or assembly and which may be purchased off-premises do not constitute food or beverage service" },
  { id := "28.GR.3.13.c1.entree", src := g313 [7], kind := .definition, term := "Entrée", act := "main dish of a meal" },
  { id := "28.GR.3.13.c1.multiple", src := g313 [8], kind := .definition, term := "Multiple Entrées",
    act := "no fewer than eight different entrees per meal period must be available to customers",
    vals := [⟨"different entrées available per meal period", .ge (qty 8 .count)⟩],
    model := [``TxLaw.Harris.Rules.GameRooms.seven_entrees_never_qualify] },
  { id := "28.GR.3.13.c1.facilities", src := g313 [9], kind := .definition, term := "Food Service Facilities",
    act := "a portion of the licensed premises where food is stored and prepared primarily for on premises consumption" },
  { id := "28.GR.3.13.c2.conditions", src := g313 (lns 10 15), kind := .eligibility, who := .role "Applicant",
    act := "qualifies for a Food and Beverage Sales exemption",
    cond := [.fact "with respect to the operation of a Game Room, the Applicant's primary business on the premises is Food or Beverage Service",
             .fact "multiple entrees are available to customers",
             .fact "Food Service Facilities are maintained on the premises",
             .fact "the hours of operation for sale and Food or Beverage Service are the same as the hours of operation of the Game Room",
             .cmp "share of the Game Room's total net income derived from the sale of food or beverages" (.ge (qty 51 .percent))],
    model := [``TxLaw.Harris.Rules.GameRooms.foodBeverageQualifies, ``TxLaw.Harris.Rules.GameRooms.FoodService],
    issues := [.conflict (.county 28 "3.13_Requirements_To_Qualify_For_Food_And_Beverage_Sales_Or_Charitable_Bingo_Exemptions" [29])
      "(c)(2)(5) measures 51 percent of \"total net income\"; (c)(7)(b) speaks of \"the 51 percent or more food or beverage sales threshold\" (sales, not net income)"] },
  { id := "28.GR.3.13.c3.sworn", lest := ["28.GR.3.13.c5.grounds"], src := g313 [16], kind := .obligation, who := .role "Applicant for a Food and Beverage Sale Exemption",
    act := "submit a sworn statement attesting that Food or Beverage Service is maintained on the premises and is the primary business on the premises" },
  { id := "28.GR.3.13.c3.furnish", lest := ["28.GR.3.13.c5.grounds"], src := g313 [16, 17, 18, 19, 20, 21, 23], kind := .obligation,
    who := .role "Applicant for a Food and Beverage Sale Exemption",
    act := "furnish: the menu or, if no menu is available, a listing of the food and beverage items; hours of operation of Food or Beverage Service; sales data or, if not available, projection of sales; listing of equipment used in preparation and Food or Beverage Service versus the equipment used in operation of a Game Room; copies of floorplans of the licensed premises indicating areas devoted primarily to the preparation and Food and Beverage Service and those devoted primarily to operation of a Game Room; the Food Service permit from the appropriate entity" },
  { id := "28.GR.3.13.c3.breakdown", src := g313 [19], kind := .recommendation, who := .role "Applicant for a Food and Beverage Sale Exemption",
    act := "include in the sales data or projection sufficient breakdown of revenues of food, alcoholic beverages, and Game Room operation proceeds" },
  { id := "28.GR.3.13.c3.tabc", lest := ["28.GR.3.13.c5.grounds"], src := g313 [16, 22], kind := .obligation, who := .role "Applicant for a Food and Beverage Sale Exemption",
    act := "furnish the TABC license or permit as applicable with the TABC food and beverage certificate as applicable",
    cond := [.fact "alcoholic beverages are served"] },
  { id := "28.GR.3.13.c4.renewal", lest := ["28.GR.3.13.c5.grounds"], src := g313 [24], kind := .obligation, who := .role "Applicant for renewal of a Food and Beverage Sales Exemption",
    act := "resubmit the information required in Subsection 3.13(c)(3)(a)-(g)",
    refs := [.norm "28.GR.3.13.c3.furnish", .norm "28.GR.3.13.c3.tabc"] },
  { id := "28.GR.3.13.c5.grounds", src := g313 [25], kind := .ground,
    act := "failure to meet all requirements of § 3.13 or accurately maintain required records",
    sanctions := [.discretionary (.administrative "denial of a Food and Beverage Sales Exemption"),
                  .discretionary (.administrative "revocation of a Food and Beverage Sales Exemption")] },
  { id := "28.GR.3.13.c6.examine", src := g313 [26], kind := .power, who := grpa, whom := some fbHolder,
    act := "in verifying that the exemption holder is maintaining Food or Beverage Service as the primary business on the premises, examine all books, papers, records, documents, supplies, and equipment of the exemption holder" },
  { id := "28.GR.3.13.c7.totals", lest := ["28.GR.3.13.c5.grounds", "28.GR.3.15.injunction"], src := g313 [27, 28], kind := .obligation, who := fbHolder,
    act := "maintain records to reflect separate totals for beverage sales, food sales, and other major sales categories at the location, including proceeds from machines described in Subsection 1.4(a)(1)-(2) located in the Game Room",
    refs := [machines14] },
  { id := "28.GR.3.13.c7.invoices", lest := ["28.GR.3.13.c5.grounds", "28.GR.3.15.injunction"], src := g313 [27, 28], kind := .obligation, who := fbHolder,
    act := "maintain purchase invoices to reflect the total purchases of beverages, food, and other major purchase categories" },
  { id := "28.GR.3.13.c7.comps", src := g313 [29], kind := .construction,
    act := "complimentary food and beverages, including alcoholic beverages, are not calculated in determining whether the premises meets the 51 percent or more food or beverage sales threshold",
    vals := [⟨"food or beverage sales threshold", .ge (qty 51 .percent)⟩],
    refs := [.norm "28.GR.3.13.c2.conditions"] },
  { id := "28.GR.3.13.c7.retain", lest := ["28.GR.3.13.c5.grounds", "28.GR.3.15.injunction"], src := g313 [30], kind := .obligation, who := fbHolder,
    act := "maintain all records for four years and make them available to authorized representatives of the Game Room Permit Administrator upon reasonable request",
    timing := [.lasting (qty 4 .year)] },
  { id := "28.GR.3.13.c7.compute", src := g313 [31], kind := .power, who := grpa,
    act := "in examining the food or beverage sales, compute and determine the percentage of food and beverage sales upon the basis of information filed with the Game Room Permit Administrator or held by the permit holder, or, if such information is insufficient, upon any records or information which is available" },
  -- § 3.14
  { id := "28.GR.3.14.noDefense", src := g314 [1], kind := .construction,
    act := "it is not a defense to prosecution under this Section if an individual does not have the DBAs in his/her name and/or does not lease the property in his/her name",
    model := [``TxLaw.Harris.Rules.GameRooms.ownershipDefense, ``TxLaw.Harris.Rules.GameRooms.no_paper_defenses],
    issues := [.ambiguous "\"under this Section\": § 3.14 defines no offense of its own; read as prosecution under these Regulations"] },
  -- § 3.15
  { id := "28.GR.3.15.injunction", src := g315 [1], kind := .power,
    who := .anyOf [.countyAttorney, .agentOf .countyAttorney],
    act := "sue in district court for an injunction to prohibit the violation or threatened violation of these Regulations adopted under Section 234.133 of the Texas Local Government Code",
    refs := [.state .LG "234.133"] },
  { id := "28.GR.3.15.expenses", src := g315 [1], kind := .power, who := .county,
    act := "recover reasonable expenses incurred in obtaining injunctive relief, civil penalties, or both, including reasonable attorney's fees, court costs, mediation fees, and investigatory costs",
    model := [``TxLaw.Harris.Rules.GameRooms.recoverableCounty, ``TxLaw.Harris.Rules.GameRooms.mediation_fees_beyond_statute],
    issues := [.conflict (.state .LG "234.137") "the statute's list of recoverable expenses (attorney's fees, court costs, investigatory costs) has no mediation fees"] },
  { id := "28.GR.3.15.cumulative", src := g315 [1], kind := .construction,
    act := "this civil remedy is cumulative of all other remedies available to Harris County" }]

def gameRoomSameAs : List SameAs := [
  { src := g38 [1], canon := c28 "3.2_Game_Room_Sign_Required" [1], cluster := "D249" },
  { src := g38 [6], canon := c28 "3.1_Inspection_By_A_Peace_Officer" [8], cluster := "D248" },
  { src := g39 [1], canon := c28 "3.2_Game_Room_Sign_Required" [1], cluster := "D249" },
  { src := g39 [8], canon := c28 "2.8_Penalty_For_Operating_Without_A_Game_Room_Permit" [2], cluster := "D247" },
  { src := g39 [12], canon := c28 "3.1_Inspection_By_A_Peace_Officer" [8], cluster := "D248" },
  { src := g310 [1], canon := c28 "3.2_Game_Room_Sign_Required" [1], cluster := "D249" },
  { src := g310 [7], canon := c28 "2.8_Penalty_For_Operating_Without_A_Game_Room_Permit" [2], cluster := "D247" },
  { src := g310 [8], canon := c28 "3.1_Inspection_By_A_Peace_Officer" [8], cluster := "D248" },
  { src := g311 [1], canon := c28 "3.2_Game_Room_Sign_Required" [1], cluster := "D249" },
  { src := g311 [8], canon := c28 "2.8_Penalty_For_Operating_Without_A_Game_Room_Permit" [2], cluster := "D247" },
  { src := g311 [9], canon := c28 "3.1_Inspection_By_A_Peace_Officer" [8], cluster := "D248" }]

def gameRoomAsides : List Aside := [
  { src := g38 [7], kind := .history, gloss := "Order of 12-17-2013, § 3.8; amended 5-20-2014, 3-10-2015, 8-25-2015" },
  { src := g39 [13], kind := .history, gloss := "Order of 12-17-2013, § 3.9; amended 5-20-2014, 3-10-2015, 8-25-2015" },
  { src := g310 [9], kind := .history, gloss := "Order of 12-17-2013, § 3.10; amended 5-20-2014, 3-10-2015, 8-25-2015" },
  { src := g311 [10], kind := .history, gloss := "Order of 12-17-2013, § 3.11; amended 5-20-2014, 3-10-2015, 8-25-2015" },
  { src := g312 [6], kind := .history, gloss := "Order of 12-17-2013, § 3.12; amended 5-20-2014, 3-10-2015, 8-25-2015" },
  { src := g313 [32], kind := .history, gloss := "Order of 12-17-2013, § 3.13; amended 5-20-2014, 3-10-2015, 8-25-2015" },
  { src := g314 [2], kind := .history, gloss := "Order of 12-17-2013, § 3.14; amended 5-20-2014, 3-10-2015, 8-25-2015" },
  { src := g315 [2], kind := .history, gloss := "Order of 12-17-2013, § 3.15; amended 5-20-2014, 3-10-2015, 8-25-2015" }]

/-! ## Subchapter 28E, Metal Recycling Entities, §§ 1–20 -/

def mr1 (l : List Nat) : Src := c28 "Sec_1_Definitions_Metal_Recycling" l
def mr2 (l : List Nat) : Src := c28 "Sec_2_Regulations_Inapplicable_To_Certain_Activities" l
def mr3 (l : List Nat) : Src := c28 "Sec_3_License_Required" l
def mr4a (l : List Nat) : Src := c28 "Sec_4a_Information_On_Application" l
def mr4b (l : List Nat) : Src := c28 "Sec_4b_Review_By_County" l
def mr4c (l : List Nat) : Src := c28 "Sec_4c_Provision_For_Hearing" l
def mr4d (l : List Nat) : Src := c28 "Sec_4d_Change_In_Information" l
def mr5 (l : List Nat) : Src := c28 "Sec_5_Licenses_Fees" l
def mr6a (l : List Nat) : Src := c28 "Sec_6a_Information_Required_For_Each_Item" l
def mr6b (l : List Nat) : Src := c28 "Sec_6b_Forwarding_Records_To_Website" l
def mr6c (l : List Nat) : Src := c28 "Sec_6c_Numbered_Receipts" l
def mr6d (l : List Nat) : Src := c28 "Sec_6d_Inspection_And_Copying" l
def mr6e (l : List Nat) : Src := c28 "Sec_6e_Video_Recordings" l
def mr7 (l : List Nat) : Src := c28 "Sec_7_Stock_To_Be_Open_For_Examination" l
def mr8a (l : List Nat) : Src := c28 "Sec_8a_Hold_Period" l
def mr8b (l : List Nat) : Src := c28 "Sec_8b_Peace_Officer_Hold" l
def mr8c (l : List Nat) : Src := c28 "Sec_8c_Exceptions" l
def mr9a (l : List Nat) : Src := c28 "Sec_9a_Items_From_A_Minor" l
def mr9b (l : List Nat) : Src := c28 "Sec_9b_Records" l
def mr10 (l : List Nat) : Src := c28 "Sec_10_Change_In_Business_Name_Or_Address" l
def mr11 (l : List Nat) : Src := c28 "Sec_11_Investigations" l
def mr12a (l : List Nat) : Src := c28 "Sec_12a_Report_To_Sheriff" l
def mr12b (l : List Nat) : Src := c28 "Sec_12b_Holds_By_Peace_Officer" l
def mr12c (l : List Nat) : Src := c28 "Sec_12c_Failure_To_Comply" l
def mr13a (l : List Nat) : Src := c28 "Sec_13a_Compliance_With_Other_Sections" l
def mr13b (l : List Nat) : Src := c28 "Sec_13b_Additional_Requirements" l
def mr14a (l : List Nat) : Src := c28 "Sec_14a_Harris_County_Property" l
def mr14b (l : List Nat) : Src := c28 "Sec_14b_Other_Governmental_Property" l
def mr14c (l : List Nat) : Src := c28 "Sec_14c_Public_Utility_Company" l
def mr15 (l : List Nat) : Src := c28 "Sec_15_Original_Packaging" l
def mr16 (l : List Nat) : Src := c28 "Sec_16_Property_Inscribed_With_Company_Name" l
def mr17 (l : List Nat) : Src := c28 "Sec_17_Air_Conditioning_Unit_Parts" l
def mr18a (l : List Nat) : Src := c28 "Sec_18a_Compliance" l
def mr18b (l : List Nat) : Src := c28 "Sec_18b_Flammable_Liquids_In_Vehicles" l
def mr18c (l : List Nat) : Src := c28 "Sec_18c_Fencing,_Wall_Requirements" l
def mr18d (l : List Nat) : Src := c28 "Sec_18d_Construction,_Maintenance_Of_Fence_Or_Wall" l
def mr18e (l : List Nat) : Src := c28 "Sec_18e_Wall,_Door_As_Part_Of_Fence" l
def mr18f (l : List Nat) : Src := c28 "Sec_18f_Gates" l
def mr18g (l : List Nat) : Src := c28 "Sec_18g_Use_Of_Premises_Outside_Enclosure" l
def mr18h (l : List Nat) : Src := c28 "Sec_18h_Arrangement_Of_Materials" l
def mr18i (l : List Nat) : Src := c28 "Sec_18i_Control_Of_Vegetation" l
def mr18j (l : List Nat) : Src := c28 "Sec_18j_Compliance_With_Regulations" l
def mr18k (l : List Nat) : Src := c28 "Sec_18k_Improved_Surface" l
def mr18l (l : List Nat) : Src := c28 "Sec_18l_Vector_And_Rodent_Control" l
def mr18m (l : List Nat) : Src := c28 "Sec_18m_Violations_And_Penalties" l
def mr18n (l : List Nat) : Src := c28 "Sec_18n_Hours_For_Purchasing_Regulated_Material" l
def mr19a (l : List Nat) : Src := c28 "Sec_19a_Grounds_For_Rejection" l
def mr19b (l : List Nat) : Src := c28 "Sec_19b_Notice" l
def mr19c (l : List Nat) : Src := c28 "Sec_19c_Appeal" l
def mr19d (l : List Nat) : Src := c28 "Sec_19d_Hearings" l
def mr20 (l : List Nat) : Src := c28 "Sec_20_Enforcement_Proceedings" l

def mre : Party := .role "metal recycling entity"
def licensee : Party := .role "licensee"
def mrApplicant : Party := .role "applicant for a metal recycling entity license"
def permitOffice : Party := .dept "Harris County Permit Office"
def countyPeace : Party := .role "County Peace Officer"

/-- "grounds for the revocation of or the refusal to issue or renew any license
required of a metal recycling entity ... and all other remedies". -/
def mrGrounds (rest : String) : List Sanction :=
  [.discretionary .revokePermit, .discretionary .denyPermit, .discretionary .refuseRenewal,
   .asProvided (.county 28 "Sec_20_Enforcement_Proceedings" [1]) rest]

/-- The § 19 procedure (rejection, notice, appeal, hearing). -/
def sec19 : List Ref :=
  [.county 28 "Sec_19a_Grounds_For_Rejection", .county 28 "Sec_19b_Notice",
   .county 28 "Sec_19c_Appeal", .county 28 "Sec_19d_Hearings"]

/-- "retain ... for a period of not less than three years". -/
def threeYears : Val := ⟨"retention period", .ge (qty 3 .year)⟩

def metalA : List Norm := [
  -- § 1 Definitions
  { id := "28.MR.1.scope", src := mr1 [1], kind := .construction,
    act := "the words, terms and phrases of § 1, when used in these regulations, have the meanings ascribed to them in § 1, except where the context clearly indicates a different meaning",
    issues := [.differs (.county 9 "Sec_1_Definitions" [1]) "D117" "\"regulations\" for \"Rules\""] },
  { id := "28.MR.1.bcm", src := mr1 [2], kind := .definition, term := "Building construction materials",
    act := "copper pipe, tubing, or wiring, aluminum wire, aluminum siding, plumbing supplies, electrical supplies, window glass, window frames, doors, doorframes, downspouts, gutters, lumber, air conditioning units and other similar materials",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.buildingMaterialsListed] },
  { id := "28.MR.1.thumb", src := mr1 [3], kind := .definition, term := "Clear thumbprint impression",
    act := "an intentional recording of the friction ridge detail on the volar pads of the thumb" },
  { id := "28.MR.1.cpo", src := mr1 [4], kind := .definition, term := "County Peace Officer",
    act := "the Harris County Sheriff or a Harris County Constable or any of their deputies",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.CountyPeaceOfficer] },
  { id := "28.MR.1.licensee", src := mr1 [5], kind := .definition, term := "Licensee",
    act := "a person who holds a license under these regulations to conduct business as a metal recycling entity" },
  { id := "28.MR.1.minor", src := mr1 [6], kind := .definition, term := "Minor",
    act := "any person under 18 years of age", vals := [⟨"age", .lt (qty 18 .year)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.isMinor] },
  { id := "28.MR.1.permitOffice", src := mr1 [7], kind := .definition, term := "Permit Office",
    act := "the Harris County Permit Office, 10555 Northwest Freeway Suite 120, Houston, Texas 77092" },
  { id := "28.MR.1.database", src := mr1 [8], kind := .definition, term := "Real-time electronic web-based database",
    act := "an electronic filing system approved and specified by the County Sheriff in which data is organized by fields and records and that is capable of transmitting a file or responding to input immediately via the internet" },
  { id := "28.MR.1.sheriff", src := mr1 [9], kind := .definition, term := "Sheriff",
    act := "the Sheriff of Harris County or his appointed designee",
    refs := [.county 1 "Sec_2_Definitions_And_Rules_Of_Construction" [43]],
    issues := [.ambiguous "the cross-referenced Ch 1 § 2.1 \"Sheriff\" means the Sheriff and employees of the Sheriff's Office assigned by the Sheriff or his designee; this definition says \"his appointed designee\""] },
  { id := "28.MR.1.adopt1956", src := mr1 [10], kind := .adoption,
    act := "adopts and incorporates for all purposes the definitions in Texas Occupations Code Section 1956.001, as amended, including but not limited to Aluminum Material, Bronze material, Copper or brass material, Metal recycling entity, Personal identification document, Regulated material and Regulated metal",
    refs := [.state .OC "1956.001"],
    issues := [.typo "the pin cites are malformed: \"1956(4)\" for 1956.001(4), \"1956.-001(8)\" for 1956.001(8), and the bracket after it is not closed"] },
  -- § 2
  { id := "28.MR.2.ordinary", src := mr2 [1, 2], kind := .scope,
    act := "the article does not apply to a purchase of regulated material from a public utility or a manufacturing, industrial, commercial, retail, or other seller that sells regulated material in the ordinary course of the seller's business",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec2Exempt, ``TxLaw.Harris.Rules.BusinessMetalRecycling.sec2_swallows_8c],
    issues := [.conflict (.county 28 "Sec_8c_Exceptions" [1]) "§ 8(c) sets record-keeping conditions for purchases from exactly such ordinary-course sellers, which § 2 takes outside the article altogether"] },
  { id := "28.MR.2.steel", src := mr2 [1, 3], kind := .scope,
    act := "the article does not apply to a purchase of regulated material by a manufacturer whose primary business is the manufacture of iron and steel products made from melting scrap iron and scrap steel",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec2Exempt] },
  { id := "28.MR.2.transport", src := mr2 [1, 4], kind := .scope,
    act := "the article does not apply to the transport or hauling of recyclable materials to or from the metal recycling entity",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec2Exempt] },
  -- § 3
  { id := "28.MR.3.license", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr3 [1], kind := .prohibition, who := .anyPerson,
    act := "act as a metal recycling entity in the unincorporated areas of Harris County without a license under these regulations",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.licensed],
    issues := [.gap "no penalty is stated for acting without a license; § 20 leaves enforcement to the County Attorney"] },
  { id := "28.MR.3.singleLocation", src := mr3 [1], kind := .scope,
    act := "the provisions of these regulations requiring that certain records be kept apply to all businesses carried on at a single location" },
  { id := "28.MR.3.perLocation", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr3 [1], kind := .obligation, who := mre,
    act := "obtain a separate license for each permanent location of the business",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.licensed] },
  { id := "28.MR.3.posted", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr3 [1], kind := .obligation, who := licensee,
    act := "post the license in a conspicuous place upon the licensed premises",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.posted] },
  -- § 4
  { id := "28.MR.4a.apply", src := mr4a [1], kind := .procedure, who := .role "person desiring a license", whom := some permitOffice,
    act := "make application in writing to the Harris County Permit Office, 10555 Northwest Freeway Suite 120, Houston, Texas 77092, on an application form provided for that purpose" },
  { id := "28.MR.4a.basic", lest := ["28.MR.19a.grounds"], hence := ["28.MR.4b.issue"], src := mr4a [1, 2, 3, 4, 9, 13, 14], kind := .obligation, who := mrApplicant,
    act := "set forth on the application: the full name and residential address of the applicant; a statement whether the applicant is a citizen of the United States or an alien legally residing in the United States; the applicant's business federal tax identification number; the regular days and hours of operation; the signature of the applicant; a sworn and notarized statement that all matters stated in the application are true and correct",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Application.complete] },
  { id := "28.MR.4a.partners", lest := ["28.MR.19a.grounds"], src := mr4a [1, 5], kind := .obligation, who := mrApplicant,
    act := "set forth the full name and address of each partner", cond := [.fact "the applicant is a partnership"] },
  { id := "28.MR.4a.officers", lest := ["28.MR.19a.grounds"], src := mr4a [1, 6], kind := .obligation, who := mrApplicant,
    act := "set forth the full name and address of each officer and director", cond := [.fact "the applicant is a corporation"] },
  { id := "28.MR.4a.otherEntity", lest := ["28.MR.19a.grounds"], src := mr4a [1, 7], kind := .obligation, who := mrApplicant,
    act := "set forth the full name, addresses and titles of the owners, officers and managers of the entity, and such other information as determined to be necessary by the County",
    cond := [.fact "the applicant is a business entity other than a corporation or partnership"] },
  { id := "28.MR.4a.location", lest := ["28.MR.19a.grounds"], src := mr4a [1, 8], kind := .obligation, who := mrApplicant,
    act := "set forth the fixed and permanent location where the business is to be conducted and proof of ownership of the private property or a written statement including the name, address and telephone number of the property owner or authorized agent, granting permission for operation of the business at the proposed location" },
  { id := "28.MR.4a.locationEntity", lest := ["28.MR.19a.grounds"], src := mr4a [8], kind := .obligation, who := mrApplicant,
    act := "include in the property owner's statement the name, address, and telephone number of one of the partners or one of the principals, prior to issuance of any license",
    cond := [.fact "the property owner is a partnership or corporation"] },
  { id := "28.MR.4a.residence", lest := ["28.MR.19a.grounds"], src := mr4a [1, 10], kind := .obligation, who := mrApplicant,
    act := "set forth the applicant's date of birth, place of birth, and each address where the applicant has resided in the five years immediately preceding the application",
    vals := [⟨"residence history before the application", .eq (qty 5 .year)⟩] },
  { id := "28.MR.4a.criminal", lest := ["28.MR.19a.grounds"], src := mr4a [1, 11], kind := .obligation, who := mrApplicant,
    act := "set forth a statement of whether the individual applicant, any partner in a partnership, or any officer or director of a corporation, has been arrested, charged, or convicted for any criminal offense in this state or any other state or country, and, if arrested or jailed for any such offense, the offense, the date of the arrest or confinement, and the place, court and case number of the case" },
  { id := "28.MR.4a.revocation", lest := ["28.MR.19a.grounds"], src := mr4a [1, 12], kind := .obligation, who := mrApplicant,
    act := "set forth a statement that neither the applicant nor any business partner, nor, in the case of a corporation, any corporate officer or director, has, during the past one year period, had a license under these regulations revoked",
    vals := [⟨"period without a revocation", .eq (qty 1 .year)⟩],
    issues := [.gap "the text does not say what follows if a license was revoked within the year (the statement cannot be made); no rule bars the application as such"] },
  { id := "28.MR.4a.age", lest := ["28.MR.19a.grounds"], src := mr4a [1, 15], kind := .obligation, who := mrApplicant,
    act := "give evidence that the applicant is at least 18 years of age by presentation of a personal identification document, including a photograph showing the face of the applicant",
    vals := [⟨"applicant's age", .ge (qty 18 .year)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.under18_incomplete] },
  { id := "28.MR.4b.issue", src := mr4b [1], kind := .obligation, who := .county,
    act := "review and approve the application and issue a license",
    except := [.fact "it finds the information provided in the application is incomplete, materially false or incorrect",
               .fact "the applicant has failed in any material way to comply with this article and applicable rules and regulations"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.mustIssue] },
  { id := "28.MR.4c.hearing", src := mr4c [1], kind := .procedure,
    act := "if the County rejects or refuses to issue an application, the provisions of Section 19 apply",
    refs := sec19,
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.refusalProcedure],
    issues := [.typo "\"refuses to issue an application\": read as refuses to issue a license"] },
  { id := "28.MR.4d.change", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr4d [1], kind := .deadline, who := licensee, whom := some permitOffice,
    act := "notify the Harris County Permit Office, in writing, of any change in the information provided in its application",
    timing := [.within (qty 7 .day) "the change"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.changeNoticeDays, ``TxLaw.Harris.Rules.BusinessMetalRecycling.changeNoticeTimely] },
  -- § 5
  { id := "28.MR.5.fee", src := mr5 [1], kind := .fee, who := mrApplicant,
    act := "pay the license fee for a metal recycling entity, yearly, prior to the issuance of the license",
    vals := [⟨"license fee", .eq (.per (usd 250) .year)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.licenseFee, ``TxLaw.Harris.Rules.BusinessMetalRecycling.feesOver] },
  { id := "28.MR.5.term", src := mr5 [1], kind := .validity,
    act := "a license is valid for one year from the date of issuance, unless revoked as provided in these regulations, and is subject to renewal from year to year",
    timing := [.lasting (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.expiresOn] },
  -- § 6
  { id := "28.MR.6a.scope", src := mr6a [1], kind := .scope,
    act := "the provisions of § 6 apply to all businesses carried on at a single location" },
  { id := "28.MR.6a.record", lest := ["28.MR.6d.misdemeanor", "28.MR.19a.grounds", "28.MR.20.enforce"], hence := ["28.MR.6b.forward"], src := mr6a [1], kind := .obligation, who := mre,
    act := "keep at the place of business a record in a real-time electronic web-based database, in a form and method approved by the County, and enter daily, in English, a full description of each transaction in which personal property is purchased or otherwise received at its place of business",
    except := [.fact "the sale or transfer of aluminum cans"],
    timing := [.every (qty 1 .day)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec6aSatisfied] },
  { id := "28.MR.6a.contents", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6a [1, 2, 3, 4, 6, 7, 8, 9, 10], kind := .obligation, who := mre,
    except := [.fact "the sale or transfer of aluminum cans"],
    act := "include in each transaction description: the date and time of receipt of any item; the full name and current address of the person or place of business from whom each item was received; a clear thumbprint impression of that person; a description of the motor vehicle and/or trailer or other mode of transportation in or on which each item was carried, delivered or transported to the entity, including state and license plate number; the individual transaction number assigned by the licensee to each item; a description of the items received including, where customary in the business, the size, weight, material, length, capacity, and other customary designations; a digital photograph of each item received; the name or employee number of the employee who facilitates or conducts the transaction",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Record.complete] },
  { id := "28.MR.6a.age", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6a [1, 5], kind := .obligation, who := mre,
    except := [.fact "the sale or transfer of aluminum cans"],
    act := "include verified evidence that the person transferring, selling or otherwise giving the items is at least 18 years of age by presentation of a personal identification document including a photograph of the face of that person",
    vals := [⟨"transferor's age", .ge (qty 18 .year)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.canVerify18, ``TxLaw.Harris.Rules.BusinessMetalRecycling.minor_with_parent_cannot_be_recorded],
    issues := [.conflict (.county 28 "Sec_9a_Items_From_A_Minor" [2]) "§ 9(a) permits receiving items from a minor accompanied by a consenting parent, but such a transaction cannot be recorded with evidence that the transferor is at least 18"] },
  { id := "28.MR.6a.ownership", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6a [1, 11, 12, 13], kind := .obligation, who := mre,
    except := [.fact "the sale or transfer of aluminum cans"],
    act := "include whether the person either presented a written document evidencing that the person is the legal owner or is lawfully entitled to sell the regulated material, or signed a written statement that the person is the legal owner of or is lawfully entitled to sell the regulated material offered for sale",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Record.complete] },
  { id := "28.MR.6b.forward", lest := ["28.MR.6b.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6b [1], kind := .deadline, who := mre,
    act := "forward the required record and descriptions set forth in Section 6a, other than the thumbprint, in an electronic format to the designated website",
    timing := [.priorTo "the close of business on each day on which the metal recycling entity is open for business"],
    refs := [.county 28 "Sec_6a_Information_Required_For_Each_Item"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec6bSatisfied],
    issues := [.gap "who designates the website is not said"] },
  { id := "28.MR.6b.thumbprint", lest := ["28.MR.6d.misdemeanor", "28.MR.6b.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6b [1], kind := .obligation, who := mre,
    act := "maintain the thumbprint and make it available at the request of the Sheriff or a County Peace Officer",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.thumbprintRetention] },
  { id := "28.MR.6b.grounds", src := mr6b [1], kind := .ground, who := mre,
    act := "failure to comply with any provision of § 6(b)",
    sanctions := mrGrounds "all other remedies set forth in these regulations",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.isGround, ``TxLaw.Harris.Rules.BusinessMetalRecycling.specific_grounds_redundant],
    issues := [.ambiguous "\"any license required of a metal recycling entity under this Code\": \"this Code\" where the sibling clauses say \"these regulations\""] },
  { id := "28.MR.6c.receipt", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6c [1], kind := .obligation,
    who := .anyOf [mre, .agentOf mre, .role "employee of the metal recycling entity"],
    act := "obtain a consecutively numbered receipt from the seller or transferor of the property, dated on the actual date of the transaction and listing the items sold or otherwise transferred",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.receiptOk] },
  { id := "28.MR.6c.printed", src := mr6c [1], kind := .construction,
    act := "a printed version of the record as input and transmitted to the real-time electronic web-based database satisfies the requirement of obtaining a written receipt",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.receiptOk] },
  { id := "28.MR.6c.retain", lest := ["28.MR.6d.misdemeanor", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6c [1], kind := .obligation, who := mre,
    act := "retain an accurate copy or record of all receipts from the date of each transaction",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.receiptRetention] },
  { id := "28.MR.6d.exhibit", lest := ["28.MR.6d.misdemeanor", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6d [1], kind := .obligation, who := mre,
    act := "upon request, submit and exhibit the records required to be maintained under § 6 for inspection or copying by any peace officer or authorized inspector of the Sheriff" },
  { id := "28.MR.6d.misdemeanor", src := mr6d [1], kind := .penalty, who := mre,
    act := "failure to maintain the records, or to permit their examination or copying when requested",
    sanctions := [.offense none],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec6dOffense, ``TxLaw.Harris.Rules.BusinessMetalRecycling.sec6dPenalty],
    issues := [.gap "the misdemeanor has no grade, fine or statutory source in the text"] },
  { id := "28.MR.6e.video", lest := ["28.MR.6d.misdemeanor", "28.MR.6e.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6e [1], kind := .obligation, who := mre,
    act := "record each transaction by video device and maintain each video recording from the date of the latest transaction recorded on it",
    vals := [⟨"video retention", .eq (qty 1 .year)⟩], timing := [.lasting (qty 1 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec6eSatisfied, ``TxLaw.Harris.Rules.BusinessMetalRecycling.videoRetention, ``TxLaw.Harris.Rules.BusinessMetalRecycling.video_shortest_retention] },
  { id := "28.MR.6e.notice", lest := ["28.MR.6e.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr6e [1], kind := .obligation, who := mre,
    act := "post a notice in each place of business regarding the recording of the transaction via video device pursuant to specifications established by the Sheriff",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec6eSatisfied] },
  { id := "28.MR.6e.spec", src := mr6e [1], kind := .power, who := .sheriff,
    act := "specify the information to be set out on the video notice, the size of the print, the colors, and the location where the notice is placed" },
  { id := "28.MR.6e.grounds", src := mr6e [1], kind := .ground, who := mre,
    act := "failure to comply with any provision of § 6(e)",
    sanctions := mrGrounds "subject to all available remedies",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.isGround] },
  -- § 7
  { id := "28.MR.7.stock", lest := ["28.MR.7.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr7 [1], kind := .obligation, who := mre,
    act := "keep its stock or inventory accessible for examination by any peace officer at any time during ordinary business hours",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec7Violated] },
  { id := "28.MR.7.grounds", src := mr7 [1], kind := .ground, who := mre,
    act := "failure to comply with any provision of § 7",
    sanctions := mrGrounds "other available remedies",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.isGround] },
  -- § 8
  { id := "28.MR.8a.hold", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr8a [1], kind := .prohibition, who := mre,
    act := "sell, dismantle, deface or in any manner alter or dispose of any item purchased or otherwise received by the licensee at its licensed place of business before 72 hours after receipt, excluding weekends and holidays",
    timing := [.after (qty 72 .hour) "receipt, excluding weekends and holidays"],
    refs := [.county 28 "Sec_8b_Peace_Officer_Hold", .county 28 "Sec_8c_Exceptions"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.mayDispose, ``TxLaw.Harris.Rules.BusinessMetalRecycling.holdHours, ``TxLaw.Harris.Rules.BusinessMetalRecycling.hold_at_least_72],
    issues := [.gap "\"holidays\" are not defined"] },
  { id := "28.MR.8a.cans", src := mr8a [1], kind := .exemption, who := licensee,
    act := "is not required to keep aluminum cans for more than 24 hours",
    vals := [⟨"hold period for aluminum cans", .le (qty 24 .hour)⟩],
    refs := [.norm "28.MR.8a.hold"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.canHoldHours],
    issues := [.ambiguous "whether the 24 hours, like the 72, exclude weekends and holidays is not said"] },
  { id := "28.MR.8a.storage", within := ["28.MR.8a.hold"], lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr8a [1], kind := .obligation, who := mre,
    act := "during the 72-hour period, store or display all items of property at the dealer's business location, in the exact form received, and in a manner so as to be identifiable from the description entered in the database",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.heldProperly],
    issues := [.ambiguous "\"the dealer's business location\": \"dealer\" is not defined; read as the metal recycling entity"] },
  { id := "28.MR.8a.examinable", within := ["28.MR.8a.hold"], lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr8a [1], kind := .prohibition, who := mre,
    act := "keep held property in such a manner as to prevent or impede its examination",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.heldProperly] },
  { id := "28.MR.8b.officerHold", src := mr8b [1], kind := .power, who := .lawEnforcement, whom := some mre,
    act := "place on hold an item of regulated material in the possession of a metal recycling entity, in the manner provided by Section 1956.037 of the Texas Occupations Code",
    cond := [.fact "the peace officer has reasonable suspicion to believe the item is stolen"],
    refs := [.state .OC "1956.037"] },
  { id := "28.MR.8c.license", src := mr8c [1, 2], kind := .exemption, who := mre,
    act := "is not required to comply with Section 8a",
    cond := [.fact "the entity verifies that the person or entity seeking to sell or otherwise transfer the metal items has a valid city or county issued metal recycling entity license, establishing that it is a manufacturing, industrial, commercial, retail, or other seller that sells regulated material in the ordinary course of its business",
             .fact "the entity records the license by photocopying it or recording the license number in connection with the sale"],
    refs := [.norm "28.MR.8a.hold"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec8cExempt, ``TxLaw.Harris.Rules.BusinessMetalRecycling.officer_hold_beats_8c] },
  { id := "28.MR.8c.permit", src := mr8c [1, 3], kind := .exemption, who := mre,
    act := "is not required to comply with Section 8a",
    cond := [.fact "the entity verifies that the seller has a valid city or county issued construction, demolition, electrical, plumbing or heating, ventilation, air conditioning (HVAC) permit",
             .fact "the entity photocopies the permit or records the project number located on the permit in connection with the sale"],
    refs := [.norm "28.MR.8a.hold"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec8cExempt] },
  { id := "28.MR.8c.stateLicense", src := mr8c [1, 4], kind := .exemption, who := mre,
    act := "is not required to comply with Section 8a",
    cond := [.fact "the entity verifies that the seller has a valid state issued professional license or a sales tax identification number issued by the Texas Comptroller",
             .fact "the entity photocopies the license and tax identification number, or records the license number and tax identification number, in connection with the sale"],
    refs := [.norm "28.MR.8a.hold"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec8cExempt],
    issues := [.typo "\"which the metal recycling entity, provided that the metal recycling entity photocopies\": the sentence is garbled",
               .ambiguous "a professional license \"or\" a sales tax number qualifies, but the record must be of the license \"and\" the tax number"] },
  { id := "28.MR.8c.retain", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr8c [2, 3, 4], kind := .obligation, who := mre,
    act := "maintain the § 8(c) record of the seller's license, permit or tax number; for permits, state licenses and tax numbers, subject to inspection upon request by the Sheriff or a County Peace Officer",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.credentialRetention] },
  -- § 9
  { id := "28.MR.9a.minor", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr9a [1, 2, 3], kind := .prohibition, who := mre,
    act := "purchase or otherwise receive in the course of business any item, ownership of which is claimed by any minor, or which may be in the possession of or under control of a minor",
    except := [.fact "the minor is accompanied by the minor's parent or guardian, who states in writing that the transaction is taking place with the parent's or guardian's full knowledge and consent",
               .fact "the only items offered for sale by the minor are aluminum cans"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec9aAllows, ``TxLaw.Harris.Rules.BusinessMetalRecycling.minor_with_parent_cannot_be_recorded],
    issues := [.conflict (.county 28 "Sec_6a_Information_Required_For_Each_Item" [5]) "the parent-consent exception cannot be used outside aluminum cans: § 6(a)(4) requires verified evidence that the transferor is at least 18 (and § 6(a) does not reach aluminum cans)"] },
  { id := "28.MR.9b.consent", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr9b [1], kind := .obligation, who := mre,
    act := "preserve and keep on file, and available for inspection, the written statements of parental consent",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.consentRetention] },
  -- § 10
  { id := "28.MR.10.reapply", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], hence := ["28.MR.10.issue"], src := mr10 [1], kind := .obligation, who := licensee, whom := some permitOffice,
    act := "make application to the Permit Office for a new license and pay the full license fee",
    cond := [.any [.fact "the licensee changes the name of the licensee's business",
                   .fact "the licensee moves the place of business from the place designated in the license to a new address"]],
    timing := [.upon "the change of name or address"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Change.newLicenseIssues, ``TxLaw.Harris.Rules.BusinessMetalRecycling.feesOver] },
  { id := "28.MR.10.fee", src := mr10 [1], kind := .fee, who := licensee,
    act := "pay the full license fee again on a change of business name or address",
    vals := [⟨"license fee", .eq (.paramRef "full license fee" (.county 28 "Sec_5_Licenses_Fees" [1]))⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.feesOver] },
  { id := "28.MR.10.issue", src := mr10 [1], kind := .procedure, who := .county,
    act := "issue a new license reflecting the new business name or address",
    cond := [.fact "the new site is approved by the County"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Change.newLicenseIssues],
    issues := [.gap "for a change of name only there is no new site to approve"] },
  { id := "28.MR.10.surrender", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr10 [1], kind := .obligation, who := licensee, whom := some .county,
    act := "surrender the original license to the County at the time the amended license is issued",
    issues := [.ambiguous "the same instrument is called a \"new license\" and an \"amended license\""] },
  -- § 11
  { id := "28.MR.11.violations", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr11 [1], kind := .prohibition, who := mre,
    act := "violate any provision of this chapter or any health regulation of the county or the state, or any state or federal statute involving the criminal offense of theft, or the provisions of Section 37.09 or Section 37.10 of the Texas Penal Code",
    refs := [.state .PE "37.09", .state .PE "37.10"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec11Forbidden],
    issues := [.ambiguous "\"this chapter\": Chapter 28 of the Code as a whole, or these regulations"] },
  { id := "28.MR.11.falsify", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr11 [1], kind := .prohibition, who := mre,
    act := "falsify an original application for a license, any renewal application, or any other information kept or provided under these regulations",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec11Forbidden] },
  { id := "28.MR.11.investigate", src := mr11 [1], kind := .power, who := .sheriff,
    act := "make such investigations as deemed necessary in regard to alleged or suspected violations" },
  -- § 12
  { id := "28.MR.12a.offer", lest := ["28.MR.12c.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr12a [1], kind := .obligation, who := mre, whom := some .sheriff,
    act := "report immediately to the Sheriff by filing a formal complaint any offer to sell to the entity property that the entity, its agents or employees have actual knowledge to be stolen or by reasonable diligence should know to be stolen, together with the identity, when known, and description of the person or persons making the offer",
    timing := [.upon "the offer"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.mustReport] },
  { id := "28.MR.12a.acquired", lest := ["28.MR.12c.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr12a [1], kind := .obligation, who := mre, whom := some .sheriff,
    act := "report any property acquired by the entity that the entity, its agents or employees subsequently determine or reasonably suspect to be stolen property",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.mustReport] },
  { id := "28.MR.12a.furnish", lest := ["28.MR.12c.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr12a [1], kind := .obligation, who := mre,
    act := "furnish such other information as might be helpful to law enforcement in investigating the matter" },
  { id := "28.MR.12b.hold", lest := ["28.MR.12c.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr12b [1], kind := .obligation, who := mre,
    act := "hold all suspected stolen property in a secure place upon request by a peace officer, notwithstanding the provisions of Section 8",
    timing := [.lasting (qty 60 .day)],
    refs := [.county 28 "Sec_8a_Hold_Period", .county 28 "Sec_8c_Exceptions"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.officerHoldDays, ``TxLaw.Harris.Rules.BusinessMetalRecycling.mayDisposeOverall, ``TxLaw.Harris.Rules.BusinessMetalRecycling.officer_hold_beats_8c] },
  { id := "28.MR.12b.notify", lest := ["28.MR.12c.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr12b [1], kind := .obligation, who := mre, whom := some .sheriff,
    act := "immediately notify the Sheriff of the hold", timing := [.upon "the peace officer's hold request"] },
  { id := "28.MR.12b.noRemoval", lest := ["28.MR.12c.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr12b (lns 1 5), kind := .prohibition, who := mre,
    act := "process or allow removal of the held property from the entity's premises before the 60th day after receipt of the request from a peace officer to hold the property",
    timing := [.after (qty 60 .day) "receipt of the peace officer's request to hold the property"],
    except := [.fact "the item is released into a peace officer's care, custody and control at an earlier time",
               .fact "a peace officer releases the hold on the property upon an earlier date",
               .fact "a peace officer(s) makes a written request to extend the holding period for up to 24 months from the date the request is received",
               .fact "a court orders release of the property"],
    vals := [⟨"longest extension of the holding period", .le (qty 24 .month)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.mayRemove12b, ``TxLaw.Harris.Rules.BusinessMetalRecycling.maxExtensionDays, ``TxLaw.Harris.Rules.BusinessMetalRecycling.extension_capped],
    issues := [.ambiguous "the written extension request is listed among the \"unless\" cases that lift the ban on removal before day 60; read as extending the hold for up to 24 months, not as releasing it"] },
  { id := "28.MR.12c.grounds", src := mr12c [1], kind := .ground, who := mre,
    act := "failure to comply with any provision of § 12",
    sanctions := mrGrounds "all other available remedies",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.isGround] }]

def metalB : List Norm := [
  -- § 13
  { id := "28.MR.13a.comply", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr13a [1], kind := .prohibition, who := mre,
    act := "receive, sell, dismantle, deface or in any manner alter or dispose of any building construction material received by it, unless it complies with Sections 6, 7, 8, 9 and 10 and Section 12 of these regulations",
    refs := [.county 28 "Sec_6a_Information_Required_For_Each_Item", .county 28 "Sec_7_Stock_To_Be_Open_For_Examination",
             .county 28 "Sec_8a_Hold_Period", .county 28 "Sec_9a_Items_From_A_Minor",
             .county 28 "Sec_10_Change_In_Business_Name_Or_Address", .county 28 "Sec_12a_Report_To_Sheriff",
             .county 28 "Sec_12b_Holds_By_Peace_Officer"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec13aSections, ``TxLaw.Harris.Rules.BusinessMetalRecycling.sec13a_list],
    issues := [.ambiguous "the list includes § 10 (change of business name or address), which says nothing about items, and omits § 11"] },
  { id := "28.MR.13b.prior", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr13b [1, 2, 3], kind := .prohibition, who := mre,
    act := "receive, sell, dismantle, deface or in any manner alter or dispose of any building construction material received by it, unless beforehand it records, along with the description of the property, the serial number or other identifying characteristics of each part or piece, and obtains a written, signed statement from the seller attesting to lawful ownership of the property, a receipt from the lawful owner, or a written, signed statement from the lawful owner providing that the seller has authorization to sell or otherwise transfer the property",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec13bSatisfied, ``TxLaw.Harris.Rules.BusinessMetalRecycling.window_unit_still_section13] },
  -- § 14
  { id := "28.MR.14a.county", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr14a [1, 2], kind := .prohibition, who := mre,
    act := "purchase or receive an item of property, including but not limited to street signs, traffic signals, manhole covers, road and bridge guard rails, street light poles and fixtures, on which are written or affixed the words \"Property of Harris County\" or other words or markings demonstrating ownership by the County",
    except := [.all [.fact "the sale is by the County, either pursuant to an order of Commissioners Court to make such a sale or through the procedure for sale of surplus and salvage property by the County Purchasing Agent",
                     .fact "the entity has received a bill of sale from the County Purchasing Agent, a certified copy of a Commissioners Court order authorizing the sale, or a bill of sale for the property signed by the County Purchasing Agent"]],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec14aAllows, ``TxLaw.Harris.Rules.BusinessMetalRecycling.county_property_14b_allows_14a_forbids],
    issues := [.ambiguous "\"a bill of sale from the County Purchasing Agent\" and \"a bill of sale ... signed by the County Purchasing Agent\" are listed as alternatives but are the same document"] },
  { id := "28.MR.14a.retain", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr14a [2], kind := .obligation, who := mre,
    act := "keep the County bill of sale or Court order on file, and available for inspection",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.saleDocRetention] },
  { id := "28.MR.14b.government", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr14b [1, 2, 3], kind := .prohibition, who := mre,
    act := "purchase or receive an item of property that is marked with any form of the name or initials of a governmental agency, including but not limited to the City of Houston, State of Texas and the United States of America and their agencies and political subdivisions, or that the entity, its agents or employees know or should reasonably be expected to know belongs to a governmental agency, including but not limited to street signs, traffic signals, manhole covers, road and bridge guard rails, street light poles and fixtures",
    except := [.fact "the person offering the property for sale is an employee of the governmental agency authorized by that agency to make such a sale and provides the entity with a written authorization from the agency for the sale",
               .fact "the person offering the property for sale presents at the time of the offer a valid receipt from the governmental agency evidencing the purchase of the property by that person"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec14bAllows, ``TxLaw.Harris.Rules.BusinessMetalRecycling.governmental],
    issues := [.conflict (.county 28 "Sec_14a_Harris_County_Property" [2]) "\"political subdivisions\" include Harris County, whose property § 14(b) then allows on an agency receipt or authorization, while § 14(a) requires a Purchasing Agent bill of sale or Commissioners Court order"] },
  { id := "28.MR.14b.retain", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr14b [2, 3], kind := .obligation, who := mre,
    act := "keep the agency's written authorization or receipt on file, and available for inspection",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.saleDocRetention] },
  { id := "28.MR.14c.utility", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr14c [1], kind := .prohibition, who := mre,
    act := "purchase or receive an item of property that is marked with any form of the name or initials of an electrical, telephone, cable, or other public utility company or that the entity, its agents or employees know or should reasonably be expected to know belongs to a public utility",
    except := [.fact "the person offering the property for sale presents at the time of the offer a valid receipt from the public utility company evidencing the purchase of the property by that person"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec14cAllows] },
  { id := "28.MR.14c.retain", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr14c [1], kind := .obligation, who := mre,
    act := "keep the utility's receipt on file, and available for inspection",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.saleDocRetention] },
  -- §§ 15–17
  { id := "28.MR.15.packaging", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr15 [1], kind := .prohibition, who := mre,
    act := "purchase or receive an item of property in its original packaging",
    except := [.fact "the person offering the item presents a receipt or proof of purchase for that property"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec15Allows],
    issues := [.ambiguous "\"A recycling entity\" is not a defined term; read as a metal recycling entity"] },
  { id := "28.MR.15.retain", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr15 [1], kind := .obligation, who := mre,
    act := "keep the receipt or proof of purchase on file, and available for inspection",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.saleDocRetention] },
  { id := "28.MR.16.company", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr16 [1], kind := .prohibition, who := mre,
    act := "purchase or receive an item of property that is marked with any form of the name or initials of a private company or that the entity knows or should reasonably be expected to know belongs to a private company",
    except := [.fact "the person offering the property for sale presents at the time of the offer a written, signed statement from the seller attesting to lawful ownership of the property, a receipt from the lawful owner, or a written, signed statement from the lawful owner providing that the seller has authorization to sell or otherwise transfer the property"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec16Allows] },
  { id := "28.MR.16.retain", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr16 [1], kind := .obligation, who := mre,
    act := "keep the statement or receipt on file, and available for inspection",
    vals := [threeYears], timing := [.lasting (qty 3 .year)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.saleDocRetention] },
  { id := "28.MR.17.hvac", lest := ["28.MR.19a.grounds", "28.MR.20.enforce"], src := mr17 [1], kind := .prohibition, who := mre,
    act := "purchase or receive any central air conditioning unit parts from any person offering such property for sale",
    except := [.fact "the person presents a valid city issued HVAC permit or state issued HVAC license"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec17Allows] },
  { id := "28.MR.17.window", src := mr17 [1], kind := .scope,
    act := "§ 17 does not apply to window air conditioning units",
    refs := [.norm "28.MR.17.hvac"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.window_unit_still_section13],
    issues := [.ambiguous "window units remain \"air conditioning units\", hence building construction materials under § 1, so § 13(b) still applies to them"] },
  -- § 18
  { id := "28.MR.18a.scope", src := mr18a [1], kind := .scope,
    act := "all lots or tracts of land used for the purpose of carrying on the business or trade of metal recycling entities in the unincorporated areas of Harris County must comply with § 18",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec18Applies] },
  { id := "28.MR.18b.drain", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18b [1], kind := .obligation, who := mre,
    act := "completely drain and remove all gasoline, gasohol and diesel fuel from any junked, wrecked or abandoned automotive vehicle before the vehicle is placed in any yard owned or operated by a metal recycling entity in the County",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec18bSatisfied] },
  { id := "28.MR.18b.store", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18b [1], kind := .obligation, who := mre,
    act := "store all flammable liquids drained from any vehicle in a safe manner and in strict accordance with the requirements of the County Fire Marshall",
    refs := [.ext "requirements of the County Fire Marshal"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec18bSatisfied],
    issues := [.typo "\"Fire Marshall\" for Fire Marshal"] },
  { id := "28.MR.18c.enclose", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18c [1], kind := .standard, who := mre,
    act := "every equipment and inventory storage and processing yard owned or operated by a metal recycling entity within the unincorporated areas of the County is completely surrounded and enclosed by a solid fence or wall",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.enclosureComplies] },
  { id := "28.MR.18c.street", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18c [1, 2], kind := .standard, who := mre,
    act := "any side of the yard which extends generally parallel to, and within 100 feet of, any public street right-of-way is bounded by a solid fence or wall",
    cond := [.cmp "distance of the side from a public street right-of-way" (.le (qty 100 .foot))],
    vals := [⟨"fence or wall height", .ge (qty 6 .foot)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.streetSideMinIn, ``TxLaw.Harris.Rules.BusinessMetalRecycling.minHeight, ``TxLaw.Harris.Rules.BusinessMetalRecycling.street_side_rule_is_idle],
    issues := [.typo "\"a solid fence or all\" for \"fence or wall\"",
               .ambiguous "the street-side rule sets the same six-foot height as the rule for all other sides, so the distinction does nothing"] },
  { id := "28.MR.18c.other", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18c [1, 3], kind := .standard, who := mre,
    act := "all sides of the yard not within item (1) are bounded by a solid fence or wall",
    vals := [⟨"fence or wall height", .ge (qty 6 .foot)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.otherSideMinIn, ``TxLaw.Harris.Rules.BusinessMetalRecycling.minHeight] },
  { id := "28.MR.18c.solid", src := mr18c [4], kind := .definition, term := "solid",
    act := "constructed and maintained so that the outer surface is continuous and without interstices, gaps, spaces or holes" },
  { id := "28.MR.18c.chainLink", src := mr18c [4], kind := .construction,
    act := "\"solid\" is not construed to prohibit spaces or gaps left by a properly constructed and maintained chain link fence with strips or slats as provided in § 18(d)",
    refs := [.norm "28.MR.18d.chainLink"] },
  { id := "28.MR.18d.repair", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18d [1], kind := .obligation, who := mre,
    act := "construct and maintain every required fence or wall in good repair as provided in § 18(d)" },
  { id := "28.MR.18d.materials", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18d [2], kind := .standard, who := mre,
    act := "all fences are constructed of wood, masonry, corrugated sheet metal, chain link, or any combination of them, but any one side is bounded by a fence or wall constructed of only one of those materials",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.allowedMaterials, ``TxLaw.Harris.Rules.BusinessMetalRecycling.sideComplies] },
  { id := "28.MR.18d.chainLink", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18d [3], kind := .standard, who := mre,
    act := "chain link fences are constructed of galvanized chain link fencing with wood or metal slats or strips run through all links of the fence",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sideComplies] },
  { id := "28.MR.18d.ground", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18d [4], kind := .standard, who := mre,
    act := "all fences or walls extend downward to within three inches of the ground and test plumb and square at all times",
    vals := [⟨"gap between the bottom of the fence or wall and the ground", .le (qty 3 .inch)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sideComplies] },
  { id := "28.MR.18d.flood", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18d [5], kind := .standard, who := mre,
    act := "all fences or walls are constructed in compliance with all applicable provisions of the Regulations of Harris County for Flood Plain Management",
    refs := [.county 19 "Chapter_19_Flood_Plain_Management"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sideComplies] },
  { id := "28.MR.18e.building", src := mr18e [1], kind := .permission, who := mre,
    act := "make any part of a fence or wall required by Section 18c consist, in whole or in part, of a solid wall and door, or walls and doors of any completely enclosed building on the premises",
    cond := [.fact "the wall or door meets all construction requirements of § 18(c)–(d)"],
    refs := [.norm "28.MR.18c.enclose"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.enclosureComplies] },
  { id := "28.MR.18f.gates", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18f [1], kind := .standard, who := mre,
    act := "openings in the enclosure necessary to permit reasonable access to the yard are equipped with a gate or gates, constructed and maintained in accordance with the requirements for a fence or wall",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.gateOk] },
  { id := "28.MR.18f.locked", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18f [1], kind := .obligation, who := mre,
    act := "keep the gates closed and securely locked at all times except during normal business hours",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.gateOk] },
  { id := "28.MR.18g.outside", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18g [1], kind := .prohibition, who := mre,
    act := "display, store or work on any junked or wrecked automotive vehicle, or the parts, accessories or junk from it, or any other new or used metal materials outside of the required fence or wall",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec18gViolated],
    issues := [.ambiguous "\"recycled metal facility\" is not a defined term; read as a metal recycling entity"] },
  { id := "28.MR.18h.access", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18h [1], kind := .standard, who := mre,
    act := "all automotive vehicles, parts and other materials located in or on the premises of any yard owned or operated by a metal recycling entity in the unincorporated areas of the County are arranged to allow reasonable access to, and inspection of, the premises by authorized fire, health and law enforcement officials" },
  { id := "28.MR.18h.height", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18h [1], kind := .standard, who := mre,
    act := "no materials are stored at a height greater than six feet within 10 feet of the required fence",
    cond := [.cmp "distance from the fence" (.le (qty 10 .foot))],
    vals := [⟨"height of stored materials", .le (qty 6 .foot)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.stackOk] },
  { id := "28.MR.18i.vegetation", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18i [1], kind := .prohibition, who := mre,
    act := "allow grass or other vegetation to grow to a height of more than nine inches above the ground on the premises of any yard owned or operated by the entity in the unincorporated areas of the County",
    vals := [⟨"height of grass or other vegetation", .le (qty 9 .inch)⟩],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.vegetationOk] },
  { id := "28.MR.18j.health", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18j [1], kind := .obligation, who := mre,
    act := "keep all yards at all times in full compliance with all County and State rules and regulations regarding health and safety, including specifically, without limitation, all requirements of the County Fire Marshall",
    refs := [.ext "requirements of the County Fire Marshal"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.sec18jSatisfied],
    issues := [.typo "\"Fire Marshall\" for Fire Marshal"] },
  { id := "28.MR.18k.surface", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18k [1], kind := .standard, who := mre,
    act := "all lots or tracts of land used as a yard have an all-weather surface of concrete, asphalt, black-top, stone, macadam, limestone, iron ore, gravel, shell, slag or other hard fill surface and appropriate drainage",
    except := [.fact "areas of the yard utilized for purposes of inventory storage and processing"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.surfaceOk] },
  { id := "28.MR.18l.storage", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18l [1], kind := .standard, who := mre,
    act := "materials stored in a yard owned and operated by a metal recycling entity are stored in a manner which will allow adequate vector and rodent control measures" },
  { id := "28.MR.18l.control", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18l [1], kind := .obligation, who := .anyOf [.role "owner", .role "operator"],
    act := "provide for vector and rodent control at least once within a 90-day period or more frequently as needed",
    timing := [.every (qty 90 .day)],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.vectorControlOk] },
  { id := "28.MR.18m.grounds", src := mr18m [1], kind := .ground, who := mre,
    act := "failure to comply with any provisions of § 18",
    sanctions := mrGrounds "all other available remedies",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.isGround],
    issues := [.differs (.county 28 "Sec_12c_Failure_To_Comply" [1]) "D039" "\"provisions\" for \"provision\"; \"this section\" here is § 18, there § 12"] },
  { id := "28.MR.18n.hours", lest := ["28.MR.18m.grounds", "28.MR.19a.grounds", "28.MR.20.enforce"], src := mr18n [1], kind := .prohibition, who := mre,
    act := "purchase regulated material or regulated metal from the general public",
    cond := [.not (.time (.anyOf [.onDays [.mon, .tue, .wed, .thu, .fri] (.daily (.clock 600) (.clock 1900)),
                                  .onDays [.sat] (.daily (.clock 900) (.clock 1700))]))],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.mayPurchaseAt, ``TxLaw.Harris.Rules.BusinessMetalRecycling.hoursRuleOk, ``TxLaw.Harris.Rules.BusinessMetalRecycling.no_sunday],
    gloss := "printed as a permission (\"may purchase ... only on Monday through Friday between the hours of 6:00 am and 7:00 pm and Saturday between the hours of 9:00 am and 5:00 pm\"); the prohibition applies outside those windows, so none on Sunday" },
  -- § 19
  { id := "28.MR.19a.reject", src := mr19a [1], kind := .power, who := .county,
    act := "reject an original application, reject an application for a renewal of any existing license, or terminate an existing permit",
    cond := [.fact "the Sheriff determines that the applicant's place of business is not in compliance with or violates any provision of these regulations, or that the applicant has in any way violated the requirements of these regulations"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.mayReject],
    issues := [.ambiguous "\"existing permit\" for the instrument called a license elsewhere; read as the license",
               .ambiguous "§ 4(b) has the County find the grounds; § 19(a) turns on what the Sheriff determines"] },
  { id := "28.MR.19a.grounds", src := mr19a [1], kind := .ground,
    act := "failure to comply with any provision of these regulations",
    sanctions := [.discretionary .denyPermit, .discretionary .refuseRenewal, .discretionary .revokePermit],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.generalGround, ``TxLaw.Harris.Rules.BusinessMetalRecycling.specific_grounds_redundant],
    issues := [.typo "\"grounds for the rejection of an original application, renewal or revocation\": \"refusal of\" is missing before \"renewal\""] },
  { id := "28.MR.19b.notice", hence := ["28.MR.19c.appeal"], src := mr19b [1], kind := .obligation, who := .county, whom := some mrApplicant,
    act := "give written notice by certified mail to the applicant at the address stated in the application, specifically setting forth the reasons for the rejection, refusal or revocation",
    cond := [.fact "the County rejects an application, refuses to renew or revokes a license for failure to comply with any provision of these regulations"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.noticeOk] },
  { id := "28.MR.19c.appeal", hence := ["28.MR.19c.hearingNotice"], src := mr19c [1], kind := .deadline, who := mre, whom := some permitOffice,
    act := "appeal the rejection, refusal or revocation of its license to the Permit Office",
    timing := [.within (qty 30 .day) "the mailing of the notice of rejection, refusal or revocation"],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.appealDays, ``TxLaw.Harris.Rules.BusinessMetalRecycling.appealTimely] },
  { id := "28.MR.19c.hearingNotice", hence := ["28.MR.19d.decide"], src := mr19c [1], kind := .obligation, who := .county, whom := some mre,
    act := "notify the metal recycling entity of the date and time of the hearing, to be held at the earliest time practicable",
    timing := [.upon "receipt of such notice"],
    issues := [.ambiguous "\"Upon receipt of such notice\": the only notice is the County's own; read as receipt of the appeal"] },
  { id := "28.MR.19c.inEffect", src := mr19c [1], kind := .validity,
    act := "if renewal of an existing permit is denied or an existing permit is revoked, the permit remains in effect until the 30 days have expired and, if a request for appeal is timely made, pending determination of the appeal",
    cond := [.any [.fact "renewal of an existing permit is denied", .fact "an existing permit is revoked"]],
    timing := [.latest [.through (qty 30 .day) "the mailing of the notice of rejection, refusal or revocation",
                        .during "the pendency of a timely appeal, until its determination"]],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.stillInEffect, ``TxLaw.Harris.Rules.BusinessMetalRecycling.original_never_in_effect] },
  { id := "28.MR.19d.officer", src := mr19d [1], kind := .procedure, who := .commissionersCourt,
    act := "all hearings are held before a hearing officer appointed by Commissioners Court" },
  { id := "28.MR.19d.copy", src := mr19d [1], kind := .permission, who := .official "hearing officer",
    act := "receive, prior to the hearing, a copy of the notice given to the applicant or license holder" },
  { id := "28.MR.19d.rules", src := mr19d [2], kind := .procedure, who := .county,
    act := "establish rules for hearings consistent with the informal nature of the proceedings, subject to the rules of § 19(d)(1)-(4)" },
  { id := "28.MR.19d.attorney", src := mr19d [2, 3], kind := .procedure, who := .role "party to a hearing",
    act := "has the right to representation by an attorney licensed to practice in Texas, though an attorney is not required",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Hearing.ok] },
  { id := "28.MR.19d.witnesses", src := mr19d [2, 4], kind := .permission, who := .role "party to a hearing",
    act := "present witnesses",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Hearing.ok] },
  { id := "28.MR.19d.cross", src := mr19d [2, 5], kind := .procedure, who := .role "party to a hearing",
    act := "has the right to cross examine all witnesses",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Hearing.ok] },
  { id := "28.MR.19d.evidence", src := mr19d [2, 6], kind := .procedure, who := .official "hearing officer",
    act := "only evidence presented before the hearing officer at the hearing is considered in rendering the decision",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.Hearing.ok] },
  { id := "28.MR.19d.decide", src := mr19d [7], kind := .power, who := .official "hearing officer",
    act := "affirm or reverse a license rejection, refusal to renew or a license revocation" },
  { id := "28.MR.19d.deliver", src := mr19d [7], kind := .obligation, who := .official "hearing officer",
    act := "deliver the decision in writing to the applicant or license holder in the same manner as a notice under subsection D(1)",
    refs := [.county 28 "Sec_19b_Notice" [1]],
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.no_subsection_d1_notice],
    issues := [.dangling "there is no subsection D(1); the notice rule is § 19(b) (certified mail to the application address)"] },
  -- § 20
  { id := "28.MR.20.enforce", src := mr20 [1], kind := .power, who := .countyAttorney,
    act := "take actions necessary to enforce the requirements of these regulations, including but not limited to the seeking of an injunction",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.remedyAvailable] },
  { id := "28.MR.20.noLimit", src := mr20 [1], kind := .construction,
    act := "nothing within these regulations should be construed to limit the remedies available under law for its enforcement or to limit enforcement by the State of Texas or the State Attorney General",
    model := [``TxLaw.Harris.Rules.BusinessMetalRecycling.remedyAvailable] }]

def metalAsides : List Aside := [
  { src := mr1 [11], kind := .history, gloss := "Order of 12-4-2012, § 1" },
  { src := mr2 [5], kind := .history, gloss := "Order of 12-4-2012, § 2" },
  { src := mr3 [2], kind := .history, gloss := "Order of 12-4-2012, § 3" },
  { src := mr4a [16], kind := .history, gloss := "Order of 12-4-2012, § 4" },
  { src := mr4b [2], kind := .history, gloss := "Order of 12-4-2012, § 4" },
  { src := mr4c [2], kind := .history, gloss := "Order of 12-4-2012, § 4" },
  { src := mr4d [2], kind := .history, gloss := "Order of 12-4-2012, § 4" },
  { src := mr5 [2], kind := .history, gloss := "Order of 12-4-2012, § 5" },
  { src := mr6a [14], kind := .history, gloss := "Order of 12-4-2012, § 6" },
  { src := mr6b [2], kind := .history, gloss := "Order of 12-4-2012, § 6" },
  { src := mr6c [2], kind := .history, gloss := "Order of 12-4-2012, § 6" },
  { src := mr6d [2], kind := .history, gloss := "Order of 12-4-2012, § 6" },
  { src := mr6e [2], kind := .history, gloss := "Order of 12-4-2012, § 6" },
  { src := mr7 [2], kind := .history, gloss := "Order of 12-4-2012, § 7 (printed with a doubled opening parenthesis)" },
  { src := mr8a [2], kind := .history, gloss := "Order of 12-4-2012, § 8" },
  { src := mr8b [2], kind := .history, gloss := "Order of 12-4-2012, § 8" },
  { src := mr8c [5], kind := .history, gloss := "Order of 12-4-2012, § 8" },
  { src := mr9a [4], kind := .history, gloss := "Order of 12-4-2012, § 9" },
  { src := mr9b [2], kind := .history, gloss := "Order of 12-4-2012, § 9" },
  { src := mr10 [2], kind := .history, gloss := "Order of 12-4-2012, § 10" },
  { src := mr11 [2], kind := .history, gloss := "Order of 12-4-2012, § 11" },
  { src := mr12a [2], kind := .history, gloss := "Order of 12-4-2012, § 12" },
  { src := mr12b [6], kind := .history, gloss := "Order of 12-4-2012, § 12" },
  { src := mr12c [2], kind := .history, gloss := "Order of 12-4-2012, § 12" },
  { src := mr13a [2], kind := .history, gloss := "Order of 12-4-2012, § 13" },
  { src := mr13b [4], kind := .history, gloss := "Order of 12-4-2012, § 13" },
  { src := mr14a [3], kind := .history, gloss := "Order of 12-4-2012, § 14" },
  { src := mr14b [4], kind := .history, gloss := "Order of 12-4-2012, § 14" },
  { src := mr14c [2], kind := .history, gloss := "Order of 12-4-2012, § 14" },
  { src := mr15 [2], kind := .history, gloss := "Order of 12-4-2012, § 15" },
  { src := mr16 [2], kind := .history, gloss := "Order of 12-4-2012, § 16" },
  { src := mr17 [2], kind := .history, gloss := "Order of 12-4-2012, § 17" },
  { src := mr18a [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18b [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18c [5], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18d [6], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18e [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18f [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18g [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18h [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18i [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18j [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18k [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18l [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18m [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr18n [2], kind := .history, gloss := "Order of 12-4-2012, § 18" },
  { src := mr19a [2], kind := .history, gloss := "Order of 12-4-2012, § 19" },
  { src := mr19b [2], kind := .history, gloss := "Order of 12-4-2012, § 19" },
  { src := mr19c [2], kind := .history, gloss := "Order of 12-4-2012, § 19" },
  { src := mr19d [8], kind := .history, gloss := "Order of 12-4-2012, § 19" },
  { src := mr20 [2], kind := .history, gloss := "Order of 12-4-2012, § 20" }]

/-! ## Subchapter 28F, Sexually Oriented Businesses, §§ 1.1–2.2 -/

def s11 (l : List Nat) : Src := c28 "Sec_1.1_Authority_To_Regulate_SOB" l
def s12 (l : List Nat) : Src := c28 "Sec_1.2_Administration_Of_SOB_Regulations" l
def s13 (l : List Nat) : Src := c28 "Sec_1.3_Areas_Covered_By_SOB_Regulations" l
def s14 (l : List Nat) : Src := c28 "Sec_1.4_General_Definitions_SOB" l
def s21 (l : List Nat) : Src := c28 "Sec_2.1_Application_For_SOB_Permit" l
def s22 (l : List Nat) : Src := c28 "Sec_2.2_Denial_Of_A_Class_1_SOB_Permit" l

def sobpa : Party := .official "SOB Permit Administrator"
def sobApp : Party := .role "Applicant for a Class 1 SOB Permit"
def sob : Party := .role "SOB"

/-- A § 1.4 definition. -/
def defS (id : String) (lines : List Nat) (term act : String) (model : List Lean.Name := [])
    (refs : List Ref := []) (issues : List Issue := []) (vals : List Val := []) (gloss : String := "") : Norm :=
  { id := id, src := s14 lines, kind := .definition, term := term, act := act,
    model := model, refs := refs, issues := issues, vals := vals, gloss := gloss }

/-- § 2.2(a): "A Class 1 SOB Permit shall be denied upon a finding by the SOB
Permit Administrator of any of the following facts". -/
def denyIf (id : String) (lines : List Nat) (ground : Cond) (vals : List Val := [])
    (refs : List Ref := []) (model : List Lean.Name := []) (issues : List Issue := []) : Norm :=
  { id := id, src := s22 (1 :: lines), kind := .ground, who := sobpa, whom := some sobApp,
    act := "a fact which, upon a finding by the SOB Permit Administrator, requires denial of the Class 1 SOB Permit",
    cond := [ground], sanctions := [.denyPermit], vals := vals, refs := refs,
    model := ``TxLaw.Harris.Rules.BusinessSOB.denied :: model, issues := issues }

def sobGeneral : List Norm := [
  -- § 1.1
  { id := "28.SOB.1.1.authority", src := s11 [1], kind := .purpose,
    act := "these Regulations are promulgated pursuant to and in conformity with Chapter 234 and Chapter 243 of the Texas Local Government Code, as amended",
    refs := [.stateCh .LG "234", .stateCh .LG "243"] },
  { id := "28.SOB.1.1.massage", src := s11 [2], kind := .purpose, who := .commissionersCourt,
    act := "to exercise its police power, as established under Chapter 234 of the Texas Local Government Code, to prohibit Massage Parlors in order to promote and protect the health, safety, and general welfare of the citizens of Unincorporated Harris County, and to prohibit business activities which merely serve as a front for criminal activities, including but not limited to, prostitution and the promotion of prostitution",
    refs := [.stateCh .LG "234"] },
  { id := "28.SOB.1.1.sob", src := s11 [3], kind := .purpose, who := .commissionersCourt,
    act := "to exercise its police power, as established under Chapter 243 of the Texas Local Government Code, to establish reasonable and uniform regulations of Sexually Oriented Businesses (\"SOB\" or \"SOBs\") to promote and protect the health, safety, and general welfare of the citizens of Unincorporated Harris County, and to prohibit business activities that merely serve as a front for criminal activities, including but not limited to, prostitution, human trafficking, and the promotion of prostitution",
    refs := [.stateCh .LG "243"],
    issues := [.differs (.county 28 "Sec_1.1_Authority_To_Regulate_SOB" [2]) "D254" "Chapter 243 for 234; \"establish reasonable and uniform regulations of Sexually Oriented Businesses\" for \"prohibit Massage Parlors in order\"; \"that\" for \"which\"; adds human trafficking"] },
  { id := "28.SOB.1.1.content", src := s11 [4], kind := .construction,
    act := "the provisions of these Regulations have neither the intent nor the effect of imposing limits or restrictions on the content of any communicative material, including sexually oriented material",
    model := [``TxLaw.Harris.Rules.BusinessSOB.regulatesContent] },
  { id := "28.SOB.1.1.access", src := s11 [5], kind := .construction,
    act := "the provisions of these Regulations have neither the intent nor the effect of imposing limits or restrictions on an adult's access to sexually oriented material protected by the First Amendment",
    refs := [.ext "First Amendment to the United States Constitution"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.regulatesContent] },
  { id := "28.SOB.1.1.noLegalize", src := s11 [6], kind := .construction,
    act := "these Regulations do not legalize anything prohibited under the Texas Penal Code and any other law(s) or regulation(s)",
    model := [``TxLaw.Harris.Rules.BusinessSOB.lawfulOverall, ``TxLaw.Harris.Rules.BusinessSOB.no_legalization],
    issues := [.differs (.county 28 "1.1_Authority_To_Regulate_Game_Rooms" [3]) "D231" "\"and any other law(s)\" for \"or any other law(s)\""] },
  -- § 1.2
  { id := "28.SOB.1.2.investigate", src := s12 [1], kind := .obligation, who := .body "any law enforcement agency",
    act := "investigate for violations of these Regulations, as designated and directed by the Harris County Commissioners Court" },
  { id := "28.SOB.1.2.enforce", src := s12 [1], kind := .power, who := .lawEnforcement,
    act := "enforce these Regulations (all Peace Officers certified by the State of Texas)",
    model := [``TxLaw.Harris.Rules.BusinessSOB.mayEnforce],
    issues := [.differs (.county 28 "1.2_Administration,_Game_Room_Regulations" [1]) "D232" "\"All Peace Officers ... may enforce\" for \"Any Peace Officer ... may enforce\" (the first sentence of the line is identical)"] },
  { id := "28.SOB.1.2.designate", src := s12 [2], kind := .designation, who := .commissionersCourt,
    act := "designates the Harris County Sheriff, or his/her duly authorized agent, as the SOB Permit Administrator for Unincorporated Harris County",
    model := [``TxLaw.Harris.Rules.BusinessSOB.administratorFor] },
  { id := "28.SOB.1.2.office", src := s12 [2], kind := .obligation, who := sobpa,
    act := "supervise, control, and operate the SOB Permit Office" },
  { id := "28.SOB.1.2.powers", src := s12 [2], kind := .obligation, who := sobpa,
    act := "investigate, deny, issue, attach conditions to, administratively suspend, and/or revoke SOB Permits issued pursuant to these Regulations",
    model := [``TxLaw.Harris.Rules.BusinessSOB.hasPower, ``TxLaw.Harris.Rules.BusinessSOB.Power.all],
    issues := [.ambiguous "printed \"shall investigate, deny, issue, attach conditions to, administratively suspend, and/or revoke\": mandatory as printed, but \"and/or\" over mutually exclusive acts (issue vs deny) makes it a power exercised as each application requires"] },
  { id := "28.SOB.1.2.classA", src := s12 [3], kind := .penalty, who := .anyPerson,
    act := "pursuant to Section 243.010(b) of the Local Government Code, a person commits an offense if the person violates a county regulation adopted under Chapter 243",
    sanctions := [.offense (some .classA)],
    refs := [.state .LG "243.010"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.classAMisdemeanor, ``TxLaw.Harris.Rules.BusinessSOB.every_rule_is_class_a] },
  { id := "28.SOB.1.2.injunction", src := s12 [4], kind := .power, who := .county,
    act := "sue in the district court for an injunction to prohibit the violation of a regulation adopted under Chapter 243, pursuant to Section 243.010(a) of the Local Government Code",
    refs := [.state .LG "243.010"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.injunctionAvailable],
    issues := [.typo "\"a regulation adopted under Section 243\": Chapter 243 is meant"] },
  { id := "28.SOB.1.2.cities", src := s12 [5], kind := .permission, who := .body "incorporated city or town in Harris County that has executed an interlocal agreement with Harris County",
    act := "designate its own SOB Permit Administrator",
    model := [``TxLaw.Harris.Rules.BusinessSOB.administratorFor] },
  { id := "28.SOB.1.2.cityOffice", src := s12 [5], kind := .obligation, who := .official "SOB Permit Administrator designated by a city or town",
    act := "supervise, control, and operate the Permit Office" },
  { id := "28.SOB.1.2.cityPowers", src := s12 [5], kind := .obligation, who := .official "SOB Permit Administrator designated by a city or town",
    act := "investigate, deny, issue, attach conditions to, administratively suspend, and/or revoke SOB Permits issued pursuant to these Regulations",
    model := [``TxLaw.Harris.Rules.BusinessSOB.administrators_alike],
    issues := [.ambiguous "printed \"shall\" with \"and/or\" over mutually exclusive acts; see 28.SOB.1.2.powers"] },
  -- § 1.3
  { id := "28.SOB.1.3.sob", src := s13 [1], kind := .scope,
    act := "pursuant to Section 243.003(c) of the Local Government Code, these Regulations apply to SOBs located in the parts of Harris County outside the corporate limits of a municipality",
    refs := [.state .LG "243.003"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.applies, ``TxLaw.Harris.Rules.BusinessSOB.applies_outside_cities] },
  { id := "28.SOB.1.3.massage", src := s13 [2], kind := .scope,
    act := "these Regulations apply to Massage Parlors located in the unincorporated area of Harris County",
    model := [``TxLaw.Harris.Rules.BusinessSOB.applies] },
  -- § 1.4 definitions
  defS "28.SOB.1.4.applicant" [1] "Applicant"
    "an individual, business, company, corporation, or other legal entity that is required to obtain, or has applied for, a Class 1 or Class 2 SOB Permit",
  defS "28.SOB.1.4.childCare" [2] "Child Care Facility"
    "a facility, building, or portion of a building, whether situated within Harris County or not, used as a day nursery, children's boarding home, child placement agency, or other place for the care and/or custody of children under 15 years of age"
    (vals := [⟨"age of the children cared for", .lt (qty 15 .year)⟩])
    (model := [``TxLaw.Harris.Rules.BusinessSOB.childCareAge]),
  defS "28.SOB.1.4.church" [3] "Church; Regular Place of Religious Worship"
    "a facility, building, or portion of a building, whether situated within Harris County or not, in which person(s) regularly assemble for religious worship and which is intended primarily for purposes connected with such worship or for propagating a particular form of religious belief"
    (issues := [.typo "\"worship of for propagating\": \"or\" is meant"]),
  defS "28.SOB.1.4.fireSafety" [4] "Fire Safety Official"
    "the Harris County Fire Marshall or the department official having competent jurisdiction to conduct a fire and life safety inspection"
    (issues := [.typo "\"Fire Marshall\" for Fire Marshal"]),
  defS "28.SOB.1.4.harris" [5] "Harris County"
    "the parts of Harris County, Texas outside the corporate limits of a municipality"
    (refs := [.county 1 "Sec_2_Definitions_And_Rules_Of_Construction" [6, 51]])
    (issues := [.ambiguous "\"Harris County\" means only the unincorporated area, yet these Regulations also use the name for the county as a body (\"Harris County may sue\", interlocal agreements \"between Harris County and\" a city); Ch 1 § 2.1 defines County as the whole political subdivision"]),
  defS "28.SOB.1.4.interlocal" [6] "Interlocal Agreement; Cooperative Agreement"
    "a cooperative agreement between Harris County and an incorporated municipality"
    (issues := [.typo "\"an incorporate municipality\" for incorporated"]),
  defS "28.SOB.1.4.live" [7] "Live Entertainment"
    "any activity provided for pleasure, enjoyment, recreation, relaxation, diversion, or other similar purpose by a person or persons who are physically present when providing an activity to a patron or group of patrons who are physically present",
  defS "28.SOB.1.4.nude" [8] "Nude; Nudity"
    "wearing no clothes; naked: a state of undress so as to expose the human male or female genitals, pubic area or buttocks with less than a fully opaque covering, or the showing of the female breast with less than a fully opaque covering of any portion thereof below the top of the nipple"
    (model := [``TxLaw.Harris.Rules.BusinessSOB.isNude, ``TxLaw.Harris.Rules.BusinessSOB.bare_male_chest_semi_nude_not_nude])
    (issues := [.ambiguous "\"Nudity\" reaches only the female breast, but \"State of Nudity\" / \"Semi-Nude\" (line 53) any uncovered \"areola of the breast\": a bare male chest is semi-nude but not nude"]),
  defS "28.SOB.1.4.regulations" [9] "Regulations; the Regulations; these Regulations"
    "these Regulations of Harris County for the operation of SOBs",
  defS "28.SOB.1.4.residential" [10] "Residential Neighborhood"
    "any home, house, or other structure, whether situated within Harris County or not, in which a person lives and/or resides"
    (refs := [.county 1 "Sec_2_Definitions_And_Rules_Of_Construction" [38]])
    (gloss := "a single residence is a \"neighborhood\""),
  defS "28.SOB.1.4.school" [11] "School"
    "a facility, including all attached playgrounds, dormitories, stadiums, or other appurtenances that are part of the facility, whether situated within Harris County or not, used for the primary purpose of instruction or education, including primary and secondary schools, colleges, and universities, both public and private"
    (refs := [.county 1 "Sec_2_Definitions_And_Rules_Of_Construction" [41]])
    (gloss := "includes colleges and universities, which the cross-referenced Ch 1 § 2.1 definition excludes unless the context indicates otherwise"),
  defS "28.SOB.1.4.sob" [12] "Sexually Oriented Business (SOB, SOBs)"
    "a sex parlor, nude studio, modeling studio, love parlor, adult bookstore, adult movie theater, adult video arcade, adult movie arcade, adult video store, adult motel, or other commercial enterprise the primary business of which is the offering of a service or the selling, renting, or exhibiting of devices or any other items intended to provide sexual stimulation or sexual gratification to the customer"
    (model := [``TxLaw.Harris.Rules.BusinessSOB.isSOB, ``TxLaw.Harris.Rules.BusinessSOB.isSOBPerSe, ``TxLaw.Harris.Rules.BusinessSOB.sob_readings_differ])
    (issues := [.ambiguous "whether \"the primary business of which\" qualifies every named kind or only \"other commercial enterprise\""]),
  defS "28.SOB.1.4.customer" (lns 13 16) "SOB Customer; SOB Patron"
    "any person who (1) is allowed to enter a SOB in return for the payment of an admission fee or any other form of consideration or gratuity; (2) enters a SOB and purchases, rents, or otherwise partakes in any merchandise, goods, entertainment, or other services offered therein; or (3) is a member of, and on the premises of, a SOB"
    (model := [``TxLaw.Harris.Rules.BusinessSOB.isCustomer]),
  defS "28.SOB.1.4.employee" (lns 17 28) "SOB Employee"
    "any person who does one or more of the following at a SOB: operates a cash register, cash drawer, virtual currency, or other depository on the premises where cash funds or records of credit card or other credit transactions generated by the operation of the SOB or its activities are kept; displays or takes orders from any patron for any merchandise, goods, entertainment, or other services offered on the premises; delivers or provides to any patron any such merchandise, goods, entertainment, or services; offers a service or sells, rents, or exhibits devices or other items intended to provide sexual stimulation or sexual gratification on the premises; acts as a door attendant to regulate entry of patrons or other persons; provides security services; works as a cook, chef, kitchen worker, restroom attendant, parking lot attendant, or house mom; works as a dancer, entertainer, or other service provider; supervises or manages other persons in the performance of any of the foregoing activities on the premises; acts as an in-house accountant; or applies for a Class 2 SOB Permit"
    (model := [``TxLaw.Harris.Rules.BusinessSOB.isEmployee, ``TxLaw.Harris.Rules.BusinessSOB.EmployeeActivity, ``TxLaw.Harris.Rules.BusinessSOB.class2_applicant_is_employee]),
  defS "28.SOB.1.4.owner" (lns 29 40) "SOB Owner"
    "an individual, business, company, corporation, or other legal entity that: has an ownership interest in, or receives profits from, a SOB; is a partner, director, designated agent, or officer of a business, company, corporation, or other legal entity that has an ownership interest in a SOB; is a shareholder that holds more than 10 percent of the outstanding shares of such an entity; has been issued by the County Clerk an assumed name certificate for a business that owns a SOB; signs a lease for a SOB; receives a certificate of occupancy for a SOB; pays for advertising for a SOB; signs an alarm permit for a SOB; opens an account for utilities for a SOB; signs for, or applies for, a license issued by the Texas Alcoholic Beverage Commission for a SOB; or applies for a Class 1 SOB Permit"
    (vals := [⟨"shareholding that makes a shareholder an SOB Owner", .gt (qty 10 .percent)⟩])
    (model := [``TxLaw.Harris.Rules.BusinessSOB.isOwner, ``TxLaw.Harris.Rules.BusinessSOB.bigShareholder, ``TxLaw.Harris.Rules.BusinessSOB.applicant_is_owner])
    (issues := [.differs (.county 28 "1.4_General_Definitions" [9]) "D187" "\"SOB\" for \"Boarding Home\"",
                .differs (.county 28 "1.4_General_Definitions" [10]) "D188" "\"10\" for \"ten\"; \"SOB\" for \"Boarding Home\"",
                .differs (.county 28 "1.4_General_Definitions" [11]) "D189" "\"SOB\" for \"Boarding Home\""]),
  defS "28.SOB.1.4.administrator" [41] "SOB Permit Administrator"
    "the Sheriff of Harris County, the Sheriff's designated agent, or the designated official for a cooperating municipality"
    (model := [``TxLaw.Harris.Rules.BusinessSOB.Administrator])
    (issues := [.differs (.county 28 "1.4_Definitions" [37]) "D235" "\"SOB Permit Administrator\" for \"Game Room Permit Administrator\""]),
  defS "28.SOB.1.4.office" [42] "SOB Permit Office"
    "the location designated by the SOB Permit Administrator where commercial businesses and/or individuals apply for a Class 1 or Class 2 SOB Permit",
  defS "28.SOB.1.4.areas" (lns 43 47) "Specified Anatomical Areas"
    "any of the following: human genitals, pubic region or pubic hair; buttock; areola of the breast; or any combination of the foregoing"
    (model := [``TxLaw.Harris.Rules.BusinessSOB.showsSpecifiedArea]),
  defS "28.SOB.1.4.activities" (lns 48 52) "Specified Sexual Activities"
    "any of the following: the fondling or other erotic touching of another's or one's own human genitals, pubic region, pubic hair, perineum, buttocks, anus, or female breasts; sex acts, actual or simulated, including intercourse, oral copulation, or sodomy; masturbation, actual or simulated, on oneself or another; or excretory functions as part of or in connection with any of those activities"
    (model := [``TxLaw.Harris.Rules.BusinessSOB.SexualActivity]),
  defS "28.SOB.1.4.seminude" [53] "State of Nudity; Semi-Nude"
    "any state of dress which fails to cover a human buttock, anus, genitalia, and/or areola of the breast"
    (model := [``TxLaw.Harris.Rules.BusinessSOB.isSemiNude])]

def sobApplication : List Norm := [
  -- § 2.1(a)
  { id := "28.SOB.2.1.permitRequired", lest := ["28.SOB.2.1.permitRequired.classA", "28.SOB.2.1.permitRequired.injunction", "28.SOB.2.2.a1.violation", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [1], kind := .prohibition,
    who := .anyPerson,
    act := "operate a SOB in Harris County, for any period of time, that has not been issued a Class 1 SOB Permit pursuant to these Regulations",
    gloss := "printed \"any person, individual, business, company, corporation, or other legal entity\": anyone",
    model := [``TxLaw.Harris.Rules.BusinessSOB.mayOperate] },
  { id := "28.SOB.2.1.permitRequired.classA", src := s21 [1], kind := .penalty, who := .anyPerson,
    act := "pursuant to Section 243.010(b) of the Local Government Code, a person commits an offense if the person operates a SOB in violation of § 2.1(a)",
    sanctions := [.offense (some .classA)], refs := [.state .LG "243.010"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.classAMisdemeanor] },
  { id := "28.SOB.2.1.permitRequired.injunction", src := s21 [1], kind := .power, who := .county,
    whom := some (.anyOf [.role "SOB Owner", .role "SOB Employee",
                          .role "any other person or entity who maintains, owns, uses, or is a party to the use of the SOB",
                          .role "owner of the real property where the violation or threatened violation of § 2.1(a) is occurring and/or has occurred"]),
    act := "sue in district court for an injunction to prohibit the violation of § 2.1(a), pursuant to Section 243.010(a) of the Local Government Code",
    refs := [.state .LG "243.010"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.injunctionAvailable] },
  { id := "28.SOB.2.1.file", src := s21 [2], kind := .procedure, who := sobApp, whom := some sobpa,
    act := "file a complete application with the SOB Permit Administrator on the form provided by the SOB Permit Administrator",
    issues := [.differs (.county 28 "3.1_Application" [4]) "D221" "\"SOB Permit Administrator\" for \"Boarding Home Permit Administrator\" (three times)"] },
  { id := "28.SOB.2.1.hours", src := s21 [2], kind := .obligation, who := sobpa,
    act := "establish the hours when an application can be submitted" },
  { id := "28.SOB.2.1.inPerson", lest := ["28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [3], kind := .obligation, who := sobApp,
    act := "apply in person",
    model := [``TxLaw.Harris.Rules.BusinessSOB.properApplicant] },
  { id := "28.SOB.2.1.owners", src := s21 [4], kind := .eligibility, who := sobApp,
    act := "the Applicant(s) shall be the SOB's Owner(s)",
    model := [``TxLaw.Harris.Rules.BusinessSOB.properApplicant, ``TxLaw.Harris.Rules.BusinessSOB.applicant_is_owner] },
  { id := "28.SOB.2.1.feeSchedule", src := s21 [5], kind := .obligation, who := sobpa, whom := some sobApp,
    act := "provide the fee schedule to the Applicant(s)" },
  { id := "28.SOB.2.1.feeBasis", src := s21 [5], kind := .fee, who := sobpa,
    act := "pursuant to Section 243.009 of the Local Government Code, the fees must be based on the cost of processing the applications and investigating the applicants",
    vals := [⟨"application fee", .eq (.param "SOB permit fee schedule" sobpa)⟩],
    refs := [.state .LG "243.009"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.FeeSchedule] },
  { id := "28.SOB.2.1.inspections", hence := ["28.SOB.2.1.firstLetter", "28.SOB.2.1.second", "28.SOB.2.1.passes", "28.SOB.2.1.thirdFails"], src := s21 [7], kind := .obligation, who := sobpa,
    act := "once a complete application has been received, conduct up to three inspections of the Applicant(s)' proposed SOB to ensure compliance with these Regulations",
    vals := [⟨"inspections", .le (qty 3 .count)⟩],
    model := [``TxLaw.Harris.Rules.BusinessSOB.maxInspections],
    issues := [.differs (.county 28 "2.1_Application" [8]) "D192" "\"the SOB Permit Administrator shall conduct up to three inspections\" for \"the Permit Administrator will coordinate all needed inspections\"; \"these inspections\" for \"any inspection\""] },
  { id := "28.SOB.2.1.present", lest := ["28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [7], kind := .obligation, who := sobApp,
    act := "be present in person during the inspections" },
  { id := "28.SOB.2.1.interpreter", lest := ["28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [7], kind := .obligation, who := sobApp,
    act := "provide an interpreter if necessary during the inspection(s)" },
  { id := "28.SOB.2.1.firstLetter", src := s21 [8], kind := .procedure, who := sobpa, whom := some sobApp,
    act := "after the initial inspection, inform the Applicant(s) in writing of what corrections must be made to the proposed SOB in order to comply with these Regulations",
    model := [``TxLaw.Harris.Rules.BusinessSOB.correctionLetters],
    issues := [.differs (.county 28 "2.1_Application" [9]) "D193" "\"SOB\" for \"Boarding Home\""] },
  { id := "28.SOB.2.1.second", src := s21 [9], kind := .procedure, who := sobpa, whom := some sobApp,
    act := "perform a second inspection if necessary and again inform the Applicant(s) in writing of what corrections must be made",
    model := [``TxLaw.Harris.Rules.BusinessSOB.correctionLetters] },
  { id := "28.SOB.2.1.thirdFails", hence := ["28.SOB.2.2.b.letter"], src := s21 [10], kind := .obligation, who := sobpa,
    act := "deny the application",
    cond := [.fact "after the third and final inspection the proposed SOB fails to comply with these Regulations"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.inspectionApproved] },
  { id := "28.SOB.2.1.passes", src := s21 [11], kind := .obligation, who := sobpa,
    act := "approve the application", cond := [.fact "the proposed SOB passes inspection"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.inspectionApproved],
    issues := [.ambiguous "approval is mandatory once the SOB passes inspection, yet § 2.2 requires denial on other grounds (priors, age, fees, etc.); read as subject to § 2.2"] },
  { id := "28.SOB.2.1.ninetyDays", lest := ["28.SOB.2.2.a9.inspection", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [12], kind := .deadline, who := sobApp,
    act := "complete the inspection process; failure results in denial of the application; it is the obligation of the Applicant to ensure the process is completed",
    timing := [.within (qty 90 .day) "the initial inspection"],
    sanctions := [.denyPermit],
    model := [``TxLaw.Harris.Rules.BusinessSOB.inspectionWindow, ``TxLaw.Harris.Rules.BusinessSOB.inspectionApproved],
    issues := [.differs (.county 28 "2.1_Application" [14]) "D194" "\"initial\" for \"first\""] },
  { id := "28.SOB.2.1.badInfo", src := s21 [13], kind := .ground, who := sobApp,
    act := "failure to provide any information required by § 2.1, or a determination by the SOB Permit Administrator that inaccurate, erroneous, or incomplete information has been submitted",
    sanctions := [.discretionary .denyPermit],
    issues := [.differs (.county 28 "2.1_Application" [15]) "D195" "\"SOB Permit Administrator\" for \"Boarding Home Permit Administrator\""] },
  { id := "28.SOB.2.1.cityEntity", src := s21 [14], kind := .obligation,
    who := .body "municipality",
    cond := [.fact "the municipality has elected to adopt the Harris County SOB Regulations", .fact "Harris County Commissioners Court has approved an Interlocal Agreement between the municipality and Harris County"],
    act := "designate an entity to receive and process SOB Permit applications",
    model := [``TxLaw.Harris.Rules.BusinessSOB.applies] },
  { id := "28.SOB.2.1.cityProcedure", src := s21 [14], kind := .obligation,
    who := .body "municipality",
    cond := [.fact "the municipality has elected to adopt the Harris County SOB Regulations", .fact "Harris County Commissioners Court has approved an Interlocal Agreement between the municipality and Harris County"],
    act := "adopt a common operating procedure with requirements and processes reasonably similar to those set out by these Regulations" },
  -- § 2.1(d)
  { id := "28.SOB.2.1.d.docs", lest := ["28.SOB.2.1.d.denyMissing", "28.SOB.2.1.badInfo", "28.SOB.2.1.d.denyExemption", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], hence := ["28.SOB.2.1.inspections"], src := s21 [15, 17, 18, 23, 24, 25, 26, 27], kind := .obligation, who := sobApp,
    act := "accompany each complete Class 1 SOB Permit application with: a copy of the certificate of occupancy and/or certificate of compliance issued by the appropriate entity for the proposed SOB; a copy of the diagram and/or floorplan to include the designed occupancy load prepared by a licensed architect or engineer and approved by the entity with competent jurisdiction; a color photocopy of the Applicant's driver's license or government-issued photo identification; proof that the proposed SOB is in compliance with, or exempt from, the applicable distance restriction; a complete and accurate list of all SOB Employees with color photocopies of their driver's licenses or government-issued identification papers; proof, as required by Section 3, that all SOB Owners and/or Employees of the proposed SOB have applied for a valid Class 2 SOB Permit; a copy of the current and valid lease agreement between the Applicant and the owner of the real property, with the Applicant listed as owner of the proposed SOB, or proof that the Applicant owns the real property",
    refs := [.county 28 "Sec_2.10_Distance_Restrictions", .county 28 "Sec_3.1_Application"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.required, ``TxLaw.Harris.Rules.BusinessSOB.complete, ``TxLaw.Harris.Rules.BusinessSOB.Doc.all, ``TxLaw.Harris.Rules.BusinessSOB.thirteen_items],
    issues := [.differs (.county 28 "2.1_Application,_Game_Rooms" [18]) "D237" "adds \"a copy of the\"; \"and/or\" for \"or\"; adds \"the\"",
               .differs (.county 28 "2.1_Application" [25]) "D198" "\"SOB\" for \"Boarding Home\""] },
  { id := "28.SOB.2.1.d.tabc", lest := ["28.SOB.2.1.d.denyMissing", "28.SOB.2.1.badInfo", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [15, 19], kind := .obligation, who := sobApp,
    act := "accompany the application with a copy of the proposed SOB's TABC license(s) and/or permit(s)",
    cond := [.fact "applicable"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.required] },
  { id := "28.SOB.2.1.d.dba", lest := ["28.SOB.2.1.d.denyMissing", "28.SOB.2.1.badInfo", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [15, 20], kind := .obligation, who := sobApp,
    act := "accompany the application with a true and correct copy of the assumed name certificate filed in the office of the Harris County Clerk, bearing the file mark or stamp that evidences its filing",
    cond := [.fact "the SOB will be operating under an assumed name"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.required],
    issues := [.differs (.county 28 "2.1_Application" [21]) "D196" "\"SOB\" for \"Boarding Home\""] },
  { id := "28.SOB.2.1.d.fee", src := s21 [15, 22], kind := .fee, who := sobApp,
    act := "accompany the application with a non-refundable application fee, by cashier's check or money order only",
    vals := [⟨"application fee", .eq (.param "application fee" sobpa)⟩],
    model := [``TxLaw.Harris.Rules.BusinessSOB.refund, ``TxLaw.Harris.Rules.BusinessSOB.fee_never_refunded] },
  { id := "28.SOB.2.1.d.certify", lest := ["28.SOB.2.1.d.denyMissing", "28.SOB.2.1.badInfo", "28.SOB.2.1.d.misrep", "28.SOB.2.2.a3.misleading", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [15, 28], kind := .obligation, who := sobApp,
    act := "accompany the application with a certification that all of its contents and the material presented are true and correct under the penalty of perjury as defined by Section 37.02 of the Texas Penal Code",
    refs := [.state .PE "37.02"] },
  { id := "28.SOB.2.1.d.misrep", src := s21 [28], kind := .penalty, who := sobApp,
    act := "any misrepresentation by the Applicant(s) on the application is an offense as defined by Section 37.10 of the Texas Penal Code",
    sanctions := [.offense (some .third)],
    refs := [.state .PE "37.10"] },
  { id := "28.SOB.2.1.d.denyMissing", src := s21 [29], kind := .ground, who := sobApp,
    act := "failure to produce all documents and information required by Subsection 2.1(d)(1)-(13) with a Class 1 SOB Permit application",
    sanctions := [.denyPermit],
    refs := [.norm "28.SOB.2.1.d.docs", .norm "28.SOB.2.1.d.tabc", .norm "28.SOB.2.1.d.dba", .norm "28.SOB.2.1.d.fee", .norm "28.SOB.2.1.d.certify"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.complete] },
  { id := "28.SOB.2.1.d.denyExemption", src := s21 [29], kind := .penalty, who := sobApp,
    act := "failure to provide the distance proof required by Subsection 2.1(d)(9)",
    sanctions := [.administrative "denial of the distance exemption"],
    refs := [.county 28 "Sec_2.10_Distance_Restrictions"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.distanceExemptionDenied, ``TxLaw.Harris.Rules.BusinessSOB.missing_distance_proof_denies_application],
    issues := [.ambiguous "the preceding sentence already denies the whole application for any missing item, so this narrower consequence never acts alone; \"the distance exemption required by these Regulations\" is not a requirement"] },
  -- § 2.1(f)–(g)
  { id := "28.SOB.2.1.f.pending", lest := ["28.SOB.2.2.a1.violation", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [30], kind := .prohibition, who := sob,
    act := "operate during the pendency of the application, or until the Class 1 SOB Permit application has been approved and the Class 1 SOB Permit issued and displayed",
    model := [``TxLaw.Harris.Rules.BusinessSOB.mayOperate, ``TxLaw.Harris.Rules.BusinessSOB.no_operation_while_pending],
    issues := [.differs (.county 28 "2.1_Application" [2]) "D190" "\"SOB\" for \"Boarding Home\" (three times); drops \"is\" before \"issued\""] },
  { id := "28.SOB.2.1.e.transfer", lest := ["28.SOB.2.1.e.classA", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [31], kind := .prohibition, who := .anyPerson,
    act := "transfer, assign or divide, or attempt to transfer, assign or divide, a Class 1 SOB Permit, which is not transferable, assignable, or divisible",
    model := [``TxLaw.Harris.Rules.BusinessSOB.permittedAfter] },
  { id := "28.SOB.2.1.e.newOwner", src := s21 [31], kind := .construction,
    act := "if ownership of a SOB changes, the SOB is deemed unpermitted",
    model := [``TxLaw.Harris.Rules.BusinessSOB.permittedAfter, ``TxLaw.Harris.Rules.BusinessSOB.ownership_change_unpermits] },
  { id := "28.SOB.2.1.e.reapply", lest := ["28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [31], kind := .obligation, who := .role "new SOB Owner(s)",
    act := "reapply and be issued a Class 1 SOB Permit before the SOB may operate",
    cond := [.fact "ownership of the SOB changes"] },
  { id := "28.SOB.2.1.e.classA", src := s21 [32], kind := .penalty, who := .anyPerson,
    act := "pursuant to Section 243.010(b) of the Local Government Code, a person commits an offense if the person transfers, assigns, or divides a Class 1 SOB Permit in violation of § 2.1(e)",
    sanctions := [.offense (some .classA)], refs := [.state .LG "243.010"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.classAMisdemeanor],
    issues := [.gap "§ 2.1(e) makes an attempt to transfer, assign or divide a violation, but the Class A clause names only actual transfers, assignments and divisions (§ 1.2(c) still reaches any violation)"] },
  { id := "28.SOB.2.1.g.sign", lest := ["28.SOB.2.2.a1.violation", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [33], kind := .deadline, who := sobApp,
    act := "prominently post an outdoor sign at the location stating that a SOB is intended to be located on the premises and providing the name and business address of the Applicant(s)",
    cond := [.fact "the Class 1 SOB Permit is sought for a location not currently licensed or permitted"],
    timing := [.before (qty 60 .day) "the date the application is filed"],
    refs := [.state .LG "243.0075"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.signPostedInTime, ``TxLaw.Harris.Rules.BusinessSOB.needsPreFilingSign] },
  { id := "28.SOB.2.1.g.signSize", lest := ["28.SOB.2.2.a1.violation", "28.SOB.1.2.classA", "28.SOB.1.2.injunction"], src := s21 [33], kind := .standard, who := sobApp,
    act := "the pre-filing sign is at least 24 by 36 inches in size and written in lettering at least two inches in size",
    vals := [⟨"one dimension of the sign (24 by 36)", .ge (qty 24 .inch)⟩, ⟨"other dimension of the sign (24 by 36)", .ge (qty 36 .inch)⟩, ⟨"lettering size", .ge (qty 2 .inch)⟩],
    model := [``TxLaw.Harris.Rules.BusinessSOB.preFilingSignOk],
    issues := [.ambiguous "which side is 24 and which 36 inches is not said; either orientation read as complying"] },
  -- § 2.2 Denial (provision cluster D040 canonical)
  denyIf "28.SOB.2.2.a1.violation" [2]
    (.fact "the proposed SOB has violated, or is not in compliance with, any applicable Section or Subsection of these Regulations")
    (model := [``TxLaw.Harris.Rules.BusinessSOB.display_may_vs_shall]),
  denyIf "28.SOB.2.2.a2.priors" (lns 3 17)
    (.all [.fact "the Applicant(s), or, if the applicant is a corporation, partnership, limited liability company or other business entity, any officer, director, member, partner or participant required to be identified in the application, has been convicted of, entered a plea of nolo contendere or guilty, received deferred adjudication, or is currently charged with any of: prostitution, promotion of prostitution, aggravated promotion of prostitution, compelling prostitution, obscenity, sale, distribution, or display of harmful material to a minor, sexual performance by child, or possession of child pornography (Penal Code ch. 43); an offense under Penal Code ch. 20, ch. 21, or ch. 34; sexual assault or aggravated sexual assault (Penal Code ch. 22); incest, solicitation of a child or harboring a runaway child (Penal Code ch. 25); gambling, gambling promotion, keeping a gambling place, communicating gambling information, possession of gambling devices or equipment, or possession of gambling paraphernalia (Penal Code ch. 47); forgery, credit card abuse or commercial bribery (Penal Code ch. 32); an offense under Health & Safety Code ch. 481 Subchapter D; an offense under Local Government Code ch. 352 Subchapter B; a violation of Occupations Code ch. 455; criminal attempt, conspiracy, or solicitation to commit any of these; or an offense under the laws of another state or of the United States that would be punishable as one of them if committed in this State",
           .any [.all [.fact "the violation or conviction was a misdemeanor offense",
                       .cmp "time elapsed since the later of the violation, the conviction, or release from confinement imposed by the conviction" (.lt (qty 2 .year))],
                 .all [.fact "the violation or conviction was a felony offense",
                       .cmp "time elapsed since the later of the violation, the conviction, or release from confinement imposed by the conviction" (.lt (qty 5 .year))]]])
    (refs := [.stateCh .PE "43", .stateCh .PE "20", .stateCh .PE "21", .stateCh .PE "22", .stateCh .PE "25",
              .stateCh .PE "47", .stateCh .PE "32", .stateCh .HS "481", .stateCh .PE "34", .stateCh .LG "352",
              .stateCh .OC "455"])
    (model := [``TxLaw.Harris.Rules.BusinessSOB.a2, ``TxLaw.Harris.Rules.BusinessSOB.Prior.bars, ``TxLaw.Harris.Rules.BusinessSOB.Prior.lookback, ``TxLaw.Harris.Rules.BusinessSOB.prior_denies, ``TxLaw.Harris.Rules.BusinessSOB.employment_bar_is_denial_bar])
    (issues := [.ambiguous "a person \"currently charged\" has no conviction or release date and may have no fixed violation date, so how the two- and five-year periods apply to a pending charge is unclear",
                .typo "\"sale distribution, or display\" lacks a comma; \"as described in a Chapter 32\"; \"has been convicted of ... or who is currently charged\" mixes constructions"]),
  denyIf "28.SOB.2.2.a3.misleading" [18]
    (.fact "the Applicant(s) made a misleading statement in the application for a SOB Permit, provided false, fraudulent, or untruthful information in it, and/or withheld pertinent information in it"),
  denyIf "28.SOB.2.2.a4.age" [19] (.cmp "Applicant's age" (.lt (qty 18 .year)))
    (model := [``TxLaw.Harris.Rules.BusinessSOB.a4, ``TxLaw.Harris.Rules.BusinessSOB.minor_denied]),
  denyIf "28.SOB.2.2.a5.denied" [20]
    (.fact "the Applicant(s) has had a Class 1 or Class 2 SOB Permit denied within the 365 day period immediately preceding the date the application was filed")
    (vals := [⟨"period before filing in which a denial bars", .eq (qty 365 .day)⟩])
    (model := [``TxLaw.Harris.Rules.BusinessSOB.within365, ``TxLaw.Harris.Rules.BusinessSOB.reapply_clears_denial_bar]),
  denyIf "28.SOB.2.2.a6.revoked" [21]
    (.fact "the Applicant(s) has had a Class 1 or Class 2 SOB Permit revoked within the 365 day period immediately preceding the date the application was filed")
    (vals := [⟨"period before filing in which a revocation bars", .eq (qty 365 .day)⟩])
    (model := [``TxLaw.Harris.Rules.BusinessSOB.within365]),
  denyIf "28.SOB.2.2.a7.delinquent" [22]
    (.fact "the Applicant(s) is delinquent in the payment to the county of taxes, fees, fines, or penalties assessed or imposed regarding the operation of a SOB"),
  denyIf "28.SOB.2.2.a8.fee" [23]
    (.fact "an application or renewal fee required by these Regulations has not been paid"),
  denyIf "28.SOB.2.2.a9.inspection" [24]
    (.fact "the inspection process was not completed within the 90 day period described in Subsection 2.1")
    (vals := [⟨"inspection period", .eq (qty 90 .day)⟩])
    (refs := [.county 28 "Sec_2.1_Application_For_SOB_Permit" [12]])
    (model := [``TxLaw.Harris.Rules.BusinessSOB.a9]),
  denyIf "28.SOB.2.2.a10.ch125" [25]
    (.fact "the Applicant(s) has operated any business that has been sued, and judgment entered against the business, pursuant to Chapter 125 of the Texas Civil Practices & Remedies Code within five years immediately preceding the date the application was filed")
    (vals := [⟨"look-back for a Chapter 125 judgment", .eq (qty 5 .year)⟩])
    (refs := [.stateCh .CP "125"])
    (model := [``TxLaw.Harris.Rules.BusinessSOB.a10])
    (issues := [.typo "\"Texas Civil Practices & Remedies Code\" as printed, for the Civil Practice and Remedies Code"]),
  { id := "28.SOB.2.2.b.letter", src := s22 [26], kind := .deadline, who := sobpa, whom := some sobApp,
    act := "document the reason for denial in a denial letter, which provides the reason(s) for the action, and give notice to the Applicant(s) by posting a copy of the denial letter on an entrance door of the SOB",
    cond := [.fact "any of the stated events or conditions providing a basis for denial of a Class 1 SOB Permit have occurred"],
    timing := [.within (qty 30 .day) "the date on which the denial letter was drafted"],
    model := [``TxLaw.Harris.Rules.BusinessSOB.noticeDays, ``TxLaw.Harris.Rules.BusinessSOB.noticeTimely],
    issues := [.ambiguous "notice is by posting on an entrance door \"of the SOB\", which on a first application is only a proposed SOB; nor does the 30 days run from the finding, but from the drafting of the letter"] }]

def sobSameAs : List SameAs := [
  { src := s21 [6], canon := c28 "2.1_Application" [7], cluster := "D191" },
  { src := s21 [16], canon := c28 "2.1_Application,_Game_Rooms" [16], cluster := "D236" },
  { src := s21 [21], canon := c28 "2.1_Application" [22], cluster := "D197" }]

def sobAsides : List Aside := [
  { src := s11 [7], kind := .history, gloss := "Order of 8-6-1996, § 1.1; Order of 10-09-2012; Order of 10-23-2018" },
  { src := s12 [6], kind := .history, gloss := "Order of 8-6-1996, § 1.2; Order of 10-23-2018" },
  { src := s13 [3], kind := .history, gloss := "Order of 8-6-1996, § 1.3; Order of 10-23-2018" },
  { src := s14 [54], kind := .history, gloss := "Order of 8-6-1996, § 1.4; Order of 10-23-2018" },
  { src := s21 [34], kind := .history, gloss := "Order of 8-6-1996, § 2.1; Order of 10-23-2018" },
  { src := s22 [27], kind := .history, gloss := "Order of 8-6-1996, § 2.2; Order of 10-23-2018" }]

def norms : List Norm := gameRooms ++ metalA ++ metalB ++ sobGeneral ++ sobApplication
def sameAs : List SameAs := gameRoomSameAs ++ sobSameAs
def asides : List Aside := gameRoomAsides ++ metalAsides ++ sobAsides

def shard : Shard := { id := "S17", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S17
