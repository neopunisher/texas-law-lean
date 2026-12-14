import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.Animals3
import TxLaw.Harris.Rules.Animals
import TxLaw.Harris.Rules.Alarms
import TxLaw.Harris.Rules.Alarms2
import TxLaw.Harris.Rules.BuildingsIntrusion

/-!
# Norms of shard S06

Chapter 5, Subchapter 5B (Wild Animal Regulations for Unincorporated Harris
County, Order of 12-21-2010: Secs 1A–14 and Appendix A) and Chapter 9,
Subchapter 9A (Rules Governing the Operation and Regulation of Alarm Systems,
Order of 1-8-2013: Secs 1–9), formalized as `TxLaw.Harris.Norm.Norm`s following
`data/harris/norms/BRIEF.md`.

Findings recorded as `issues`:
* 5B Sec 3 "Board" (Texas Board of Health) and Secs 8A, 8U: H&S Code § 822.111
  in the corpus gives the caging standards to the executive commissioner; Sec 7C
  "Texas Department of Health": § 822.106 in the corpus names the Department of
  State Health Services.
* 5B Sec 3 "Registered Animal" cites Section 6 (registration is Section 5);
  "Secure Enclosure" cites Section 9 (enclosures are Section 8); "Restraint"
  says a secure enclosure is "defined in Section 8" (it is defined in Sec 3);
  Sec 11A(4) cites "Section 9" for sanitation (it is Sec 8J); Sec 9I redeems an
  unregistered animal "by licensing" it, though 5B registers, not licenses.
* 5B "Animal Control Officer" (Secs 3 "Impound", 9D, 9F, 9M) and "Exotic Animal
  Facility" (Secs 8C, 11A) are not defined in 5B; Sec 9C's "impoundment
  facility" is not the defined "Impounding facility".
* 5B Sec 3 "Local Health Authority" cross-references 5A's "Local Health
  Department", a different term.
* 5B Sec 3 definitions differing from 5A Sec 3 (paragraph clusters D096, D097,
  D099): "Person" adds joint stock company, foundation and association of
  individuals; "Commissioners Court" and "Unincorporated Harris County" differ
  only in wording.
* 5B Sec 4B bars keeping "at or within" 1,000 ft of a residence; Sec 5D's sworn
  statement says "not within 1000 feet" of "another residence"
  (`Animals3.thousand_feet_gap`).
* 5B Sec 4C does not say who reports the number of young.
* 5B Sec 4F counts 30 days from "the effective date of these amendments",
  which are not identified.
* 5B Sec 4G exempts a "dangerous animal" (not a defined term) for "less than one
  month".
* 5B Sec 5C(8) says "animal control" for HCPH VPH; Sec 5E(1) requires "the color
  photograph", while Sec 5C only asks for "a photograph".
* 5B Sec 5J requires a new application "by the proposed new owner" even when the
  animal only moves to a new location.
* 5B Sec 6A: whether the ten-day extension runs from day 30 is not said.
* 5B Sec 6D: "The filing of an appeal or the denial" reads as "of the denial".
* 5B Sec 8G ("should") and Secs 9C and 9G ("should") are hortatory under Sec
  2B, though placed among mandatory standards.
* 5B Sec 8I: "not less than nine gauge chain link" reads two ways (gauge number
  or wire strength).
* 5B Sec 8C's waiver of the perimeter fence does not say who grants it.
* 5B Secs 8O and 12B both require a veterinary log (8O for every dangerous wild
  animal or wild animal, 12B for dangerous wild animals only).
* 5B Sec 8P speaks of "any wild animal" only; Sec 12C of dangerous wild animals.
* 5B Sec 9A, 9B: "wild and dangerous animals" is not either defined term.
* 5B Sec 9K, 9L do not say who places or destroys an unredeemed animal.
* 5B Sec 11A: mere keeping, "whether or not the animal is registered", is
  stated to be a Class C misdemeanor; the eleven listed acts are the separate
  offenses.
* 5B Sec 12C: "designated carrier to intermediate handler" reads as "or".
* 5B Appendix A: the two-column list is run together ("bearscheetahs") and
  footnote 1 is joined to "jackals"; Sec 3 "Wild Animal" calls the appendix
  "attached". The block `Animals3.dangerousWild` omits the caracal that Sec 3
  "Dangerous Wild Animal" lists.
* 9A Sec 1 puts the rules' scope exclusions inside the definition of "Alarm
  System"; its health care facility exclusion is wider than LG § 233.093
  (`Alarms.health_care_exemption_wider`).
* 9A "EMS Alarm" (Secs 2e, 3a) is not defined.
* 9A: the rules are named "Rules Governing the Operation and Regulation of Alarm
  Systems in Harris County, Texas" (Sec 1) and "Revised Rules Governing the
  Regulation of Alarm Systems within Harris County, Texas" (Sec 3c).
* 9A Sec 1 "Permit" is valid 12 months from issuance; Sec 5a ends the term on
  the last day of the twelfth month (`Alarms.twelfth_month_readings`).
* 9A Sec 2b exempts the alarm business from "This section"; Sec 2 is printed as
  2a–2H.
* 9A Sec 2f makes only false alarms from undisclosed features unpermitted
  (`Alarms.undisclosed_true_alarm_readings_differ`).
* 9A Sec 2G: "that County Law Enforcement Official's governing responses"
  lacks a noun (agency).
* 9A Sec 2H speaks of "the Fire Alarm System" in a clause about any alarm permit.
* 9A Sec 3a(10)(1) "The assumed name on the registration" is garbled.
* 9A Sec 3d(3) needs money still owed, which 3d(2) already covers
  (`Alarms2.ground3_subsumed_by_ground2`).
* 9A Sec 5c: the notice says an unrenewed permit "shall be revoked"; Sec 5a has
  it expire.
* 9A Sec 5d ("on or before the expiration") and Sec 5g ("prior to the
  expiration date") disagree on the last day (`Alarms2.renewal_on_expiry_day`).
* 9A Sec 5f: "not timely renewed after having been revoked" is garbled.
* 9A Sec 6b: whether the reinstatement renewal fee is a "permit fee" is not
  said (`Alarms.seniorExemptCoversReinstatement`).
* 9A Sec 7a: "...that has changed or is out of date and filed with the Alarm
  Detail within 30 days" is garbled; its sanction points to "any Section herein".
* 9A Sec 8(3) counts 45 days from assessment; Sec 14a(2) counts 45 days from the
  Sheriff's notice (`Alarms.s8_breach_before_s14a2_clock`).
* 9A Sec 8(1) differs from Sec 3a(7) (cluster D118) by joining the three duties
  with "and".
-/

namespace TxLaw.Harris.Norms.S06

open TxLaw TxLaw.Rules TxLaw.Harris.Norm TxLaw.Harris.Rules

/-- The provisions of shard S06, as (chapter, anchor name). Generated by
`python3 -I tools/harris_shards.py . lean S06`; do not edit. -/
def items : List (Nat × String) := [
  (5, "Sec_1A_Statutory_Authority"),
  (5, "Sec_1C_Other_Remedy"),
  (5, "Sec_1D_Veterinary_Public_Health_Division"),
  (5, "Sec_1E_Area"),
  (5, "Sec_1F_Exempt_Entities"),
  (5, "Sec_2A_Code_Construction_Act"),
  (5, "Sec_2B_Shall"),
  (5, "Sec_2C_Regulation_Definition"),
  (5, "Sec_2D_Liberal_Construction"),
  (5, "Sec_3_Definitions_(Wild_Animal_Regulations}"),
  (5, "Sec_4A_School_Or_Child_Care_Facility."),
  (5, "Sec_4B_Residences"),
  (5, "Sec_4C_Birth_Of_Wild_Animals"),
  (5, "Sec_4D_Certificate_Of_Registration_Required"),
  (5, "Sec_4E_Secure_Enclosures"),
  (5, "Sec_4F_Date_For_Compliance"),
  (5, "Sec_4G_Veterinary_Exception"),
  (5, "Sec_5A_Form_Of_Application"),
  (5, "Sec_5B_Certificate_Of_Registration"),
  (5, "Sec_5C_Application_For_Certificate_Of_Registration"),
  (5, "Sec_5D_Sworn_Statement"),
  (5, "Sec_5E_Documentation"),
  (5, "Sec_5F_Fee"),
  (5, "Sec_5G_Annual_Renewals"),
  (5, "Sec_5H_Duplicate_Registration_Tag"),
  (5, "Sec_5I_Records"),
  (5, "Sec_5J_Certificates_Not_Transerable"),
  (5, "Sec_6A_Approval_Or_Denial"),
  (5, "Sec_6B_False_Information"),
  (5, "Sec_6C_Appeal"),
  (5, "Sec_6D_Stay"),
  (5, "Sec_6E_Cancellation"),
  (5, "Sec_7A_Display_Of_Certificate"),
  (5, "Sec_7B_Warning_Signs"),
  (5, "Sec_7C_Filing_With_Texas_Department_Of_Health"),
  (5, "Sec_7D_Snakes"),
  (5, "Sec_8A_Enclosures"),
  (5, "Sec_8B_Heating_And_Cooling"),
  (5, "Sec_8C_Perimeter_Fence"),
  (5, "Sec_8D_Lighting"),
  (5, "Sec_8E_Electrical_Power"),
  (5, "Sec_8F_Locks"),
  (5, "Sec_8G_Floor_Space"),
  (5, "Sec_8H_Top_Covers"),
  (5, "Sec_8I_Construction_Specifications"),
  (5, "Sec_8J_Sanitation"),
  (5, "Sec_8K_Inspections"),
  (5, "Sec_8L_Health_And_Diet"),
  (5, "Sec_8M_Waste"),
  (5, "Sec_8N_Cruelty_To_Animals"),
  (5, "Sec_8O_Veterinary_Care"),
  (5, "Sec_8P_Transportation"),
  (5, "Sec_8Q_Transportation_Enclosures"),
  (5, "Sec_8R_Transportation_Enclosure_Openings"),
  (5, "Sec_8S_Transportation_Enclosure_Size"),
  (5, "Sec_8T_Escape"),
  (5, "Sec_8U_Board_Regulations"),
  (5, "Sec_9A_Restraint"),
  (5, "Sec_9B_Authority_To_Impound"),
  (5, "Sec_9C_Impoundment_Facility"),
  (5, "Sec_9D_Officers'_Authority_To_Enter"),
  (5, "Sec_9E_Stray_Animals"),
  (5, "Sec_9F_Ownership_Known"),
  (5, "Sec_9G_Record_Of_Impounded_Animals"),
  (5, "Sec_9H_Redemption_Of_Registered_Animals"),
  (5, "Sec_9I_Redemption_Of_Unregistered_Animals"),
  (5, "Sec_9J_Holding_Period"),
  (5, "Sec_9K_Unclaimed_Animals"),
  (5, "Sec_9L_Unclaimed_Animals"),
  (5, "Sec_9M_Interference_With_Officer"),
  (5, "Sec_10A_Notification_Of_Attack"),
  (5, "Sec_10B_Notification_Of_Escape"),
  (5, "Sec_10C_No_Governmental_Liability"),
  (5, "Sec_10D_Violation_Of_Regulations"),
  (5, "Sec_11A_Misdemeanor"),
  (5, "Sec_11B_Civil_Penalty"),
  (5, "Sec_11C_Injunction"),
  (5, "Sec_12A_Animal_Welfare_Act"),
  (5, "Sec_12B_Written_Log"),
  (5, "Sec_12C_Transportation_Standards"),
  (5, "Sec_12D_Exempt_Persons"),
  (5, "Sec_14_Effective_Date"),
  (5, "Appendix_A_Wild_Animals_That_Are_Dangerous_And_In_Need_Of_Control_In_Harris_County"),
  (9, "Sec_1_Definitions"),
  (9, "Sec_2a_Permit_Required"),
  (9, "Sec_2b_Premises"),
  (9, "Sec_2c_Ownership_Or_Possession_Of_Premises"),
  (9, "Sec_2d_Permits_Not_Transferable"),
  (9, "Sec_2e_One_Permit_For_Each_Site"),
  (9, "Sec_2f_Undisclosed_Alarm_Features"),
  (9, "Sec_2G_Response_By_Law_Enforcement"),
  (9, "Sec_2H_No_Contractual_Duty"),
  (9, "Sec_3a_Information_Required_For_Application"),
  (9, "Sec_3b_Signature_And_Affirmations"),
  (9, "Sec_3c_Fees_And_Conditions"),
  (9, "Sec_3d_Issuance_Of_Permit"),
  (9, "Sec_3e_Denial_Of_Permit"),
  (9, "Sec_3f_Rules_For_Block_Permitting"),
  (9, "Sec_4_Alarm_Systems_In_Apartment_Complexes"),
  (9, "Sec_4a_Apartment_Units"),
  (9, "Sec_4b_Tenants"),
  (9, "Sec_4c_Owners_And_Property_Managers"),
  (9, "Sec_5a_Twelve_Month_Terms"),
  (9, "Sec_5b_Transfer_Or_Relinquisment"),
  (9, "Sec_5c_Notice_Of_Expiration_Date"),
  (9, "Sec_5d_Renewal_Application"),
  (9, "Sec_5e_No_Unpaid_Fees"),
  (9, "Sec_5f_Reinstatement"),
  (9, "Sec_5g_Renew_Before_Expiration"),
  (9, "6a_New_Permits"),
  (9, "6b_Exemption"),
  (9, "6c_No_Refunds"),
  (9, "7a_New_Information"),
  (9, "7b_Persons_Named_In_Application"),
  (9, "Sec_8_Duties_Of_Permit_Holder"),
  (9, "Sec_9_Duty_Of_Permit_Holder_To_Provide_Access_And_Assistance")]

/-! ## Chapter 5, Subchapter 5B: wild animals -/

def c5 (a : String) (l : List Nat) : Src := src 5 a l
def s3 : String := "Sec_3_Definitions_(Wild_Animal_Regulations}"
def appA : String := "Appendix_A_Wild_Animals_That_Are_Dangerous_And_In_Need_Of_Control_In_Harris_County"
/-- Subchapter 5A's definitions, which 5B's cross-references point to. -/
def s5A3 : String := "Sec_3_Definitions"
/-- Chapter 1 Sec 2 (definitions and rules of construction). -/
def c1 (l : List Nat) : Ref := .county 1 "Sec_2_Definitions_And_Rules_Of_Construction" l

def vph : Party := .dept "Veterinary Public Health Division of the Harris County Public Health Department (HCPH VPH)"
def wOwner : Party := .role "owner of a dangerous wild animal or wild animal"
def custodian : Party := .role "custodian"
def aco : Party := .official "Animal Control Officer"
def applicant5 : Party := .role "applicant for a certificate of registration"
def regHolder : Party := .role "holder of a certificate of registration"
def awa : Ref := .ext "Animal Welfare Act (7 U.S.C. Section 2131 et seq.), its subsequent amendments and its regulations"
def awaTypo : Issue := .typo "the citation is printed \"7. U.S.C.\" (and, in Secs 12A and 12C, \"et seq.). and\")"
def staleBoard : Issue :=
  .stale "the Texas Board of Health: H&S Code § 822.111 in the corpus gives caging requirements and standards to the executive commissioner"
def wildDang : Issue :=
  .ambiguous "\"wild and dangerous animals\" / \"wild or dangerous animal\" is neither defined term; read as \"dangerous wild animal or wild animal\""
def acoGap : Issue :=
  .gap "\"Animal Control Officer\" is not defined in 5B (5A Sec 3 line 3 defines it as a person employed by HCPH VPH to enforce \"these Regulations\")"

/-- A 5B Sec 3 definition. -/
def d3 (id : String) (line : Nat) (term act : String) (refs : List Ref := [])
    (model : List Lean.Name := []) (issues : List Issue := []) : Norm :=
  { id := id, src := c5 s3 [line], kind := .definition, term := term, act := act,
    refs := refs, model := model, issues := issues }

def ch5sec1to3 : List Norm := [
  -- Sec 1A
  { id := "5B.1A.authority", src := c5 "Sec_1A_Statutory_Authority" [1], kind := .record, who := .commissionersCourt,
    act := "these regulations are promulgated pursuant to and in conformity with LG ch. 240 (specifically LG 240.002) and HS ch. 822, Subchapter E (HS 822.101 et seq.)",
    refs := [.stateCh .LG "240", .state .LG "240.002", .stateCh .HS "822", .state .HS "822.101"],
    model := [``Animals3.cites] },
  -- Sec 1C
  { id := "5B.1C.remedy", src := c5 "Sec_1C_Other_Remedy" [1], kind := .construction,
    act := "these regulations do not limit nor expand any other legal remedy available to any person, or to the County, under the laws of Texas and the United States for any injury or claim related to the keeping of an animal" },
  { id := "5B.1C.nolegalize", src := c5 "Sec_1C_Other_Remedy" [1], kind := .construction,
    act := "these regulations do not serve to legalize any activity otherwise prohibited under the laws of Texas or the United States",
    model := [``Animals3.legalizes] },
  -- Sec 1D
  { id := "5B.1D.enforce", src := c5 "Sec_1D_Veterinary_Public_Health_Division" [1], kind := .power, who := vph,
    act := "the Public Health Department of Harris County, through its Veterinary Public Health Division, enforces these regulations",
    refs := [.state .HS "121.003", .stateCh .HS "822"], model := [``Animals3.applies] },
  { id := "5B.1D.cite", src := c5 "Sec_1D_Veterinary_Public_Health_Division" [1], kind := .power, who := vph,
    act := "issue citations in the unincorporated area of Harris County to enforce these regulations, pursuant to HS 121.003(e) and HS ch. 822",
    refs := [.state .HS "121.003", .stateCh .HS "822"] },
  -- Sec 1E
  { id := "5B.1E.uninc", src := c5 "Sec_1E_Area" [1], kind := .scope,
    act := "these rules apply to all portions of unincorporated Harris County", model := [``Animals3.applies] },
  { id := "5B.1E.cities", src := c5 "Sec_1E_Area" [1], kind := .scope,
    act := "these rules apply to incorporated cities or towns that adopt these regulations and execute cooperative agreements with Harris County for their enforcement",
    cond := [.fact "the city or town adopts these regulations", .fact "the city or town executes a cooperative agreement with Harris County for their enforcement"],
    model := [``Animals3.applies] },
  -- Sec 1F
  { id := "5B.1F.exempt", src := c5 "Sec_1F_Exempt_Entities" [1], kind := .scope,
    act := "these regulations do not apply to the entities exempt from HS ch. 822 as specifically enumerated in HS 822.102",
    refs := [.stateCh .HS "822", .state .HS "822.102"], model := [``Animals3.applies] },
  -- Sec 2
  { id := "5B.2A.cca", src := c5 "Sec_2A_Code_Construction_Act" [1], kind := .construction,
    act := "the Code Construction Act of Texas applies for the purpose of construing these regulations",
    except := [.fact "an alternative instruction, definition or application is contained in these regulations"],
    refs := [.stateCh .GV "311"] },
  { id := "5B.2B.shall", src := c5 "Sec_2B_Shall" [1], kind := .construction,
    act := "\"shall\" is mandatory and not directory as used in these regulations",
    model := [``Animals3.mandatory, ``Animals3.Modal] },
  { id := "5B.2C.regulation", src := c5 "Sec_2C_Regulation_Definition" [1], kind := .construction,
    act := "\"regulation\" includes \"rule\", \"ordinance\" or \"order\", and all have the same meaning as applied to these regulations",
    model := [``Animals3.regulationSynonyms] },
  { id := "5B.2D.liberal", src := c5 "Sec_2D_Liberal_Construction" [1], kind := .construction,
    act := "these regulations must be liberally construed to give effect to their purpose and intent",
    issues := [.typo "printed \"to give affect to\"; read \"effect\""] },
  -- Sec 3
  { id := "5B.3.intro", src := c5 s3 [1], kind := .construction,
    act := "the Sec 3 terms, whether or not capitalized, are defined as follows for the purposes of these regulations" },
  d3 "5B.3.animal" 2 "Animal" "non-human, warm-blooded and cold-blooded living creatures"
    (refs := [.county 5 s5A3 [2]]),
  d3 "5B.3.board" 3 "Board" "the Texas Board of Health" (issues := [staleBoard]),
  d3 "5B.3.certificate" 4 "Certificate of Registration" "a Certificate of Registration issued pursuant to Section 5 of these regulations"
    (refs := [.county 5 "Sec_5B_Certificate_Of_Registration"]),
  d3 "5B.3.childcare" 5 "Child Care Facility" "a facility used as a day nursery, children's boarding home, child placement agency or other place for the care or custody of children under fifteen (15) years of age, licensed by the State of Texas pursuant to HR ch. 42"
    (refs := [.stateCh .HR "42"]) (model := [``Animals3.childCareFacility]),
  { id := "5B.3.court", src := c5 s3 [6], kind := .definition, term := "Commissioners Court",
    act := "the Commissioners Court of Harris County, Texas", refs := [c1 [4]],
    issues := [.differs (.county 5 s5A3 [8]) "D096" "5A says \"means\"; 5B uses a colon; same meaning"] },
  d3 "5B.3.county" 7 "County" "Harris County, Texas" (refs := [c1 [6]]),
  d3 "5B.3.custodian" 8 "Custodian" "a person or agency, whether or not an owner, which feeds, shelters, harbors, has possession or control, or has the responsibility to control an animal"
    (refs := [.county 5 s5A3 [21]]),
  { id := "5B.3.custodian.owner", src := c5 s3 [8], kind := .construction,
    act := "the owner of an animal is deemed to be a custodian of the animal" },
  d3 "5B.3.dwa" 9 "Dangerous Wild Animal" "has the same meaning as in HS 822.101: a lion, a tiger, an ocelot, a cougar, a leopard, a cheetah, a jaguar, a bobcat, a lynx, a serval, a caracal, a hyena, a bear, a coyote, a jackal, a baboon, a chimpanzee, an orangutan, a gorilla or any hybrid of an animal listed"
    (refs := [.state .HS "822.101"]) (model := [``Animals3.dangerousWild, ``Animals3.dangerous_regulated])
    (issues := [.ambiguous "the block's `Animals3.Species` and `Animals3.dangerousWild` have no caracal, which the text lists; the norm follows the text"]),
  d3 "5B.3.domestic" 10 "Domestic" "as applied to a species, an animal domesticated by man so as to live and breed in a tame condition, adapted to life in intimate association with and to the advantage of man by modifying growth and traits through provision of food, protection from enemies and selective breeding during many generations, often to the extent that the domesticated form loses the ability to survive in nature; does not include an animal which has merely been raised domestically",
  d3 "5B.3.primary" 11 "Primary Enclosure" "a cage, case, compartment, crate, pen, corral, aquarium, run, room, building, or other place used solely to immediately restrict an animal to a limited amount of space, for the primary housing of an animal, or for the transportation of an animal",
  d3 "5B.3.impound" 12 "Impound" "the apprehending, catching, trapping, netting, tranquilizing, confining or, if necessary, the destruction of any wild or dangerous animal by an animal control officer"
    (refs := [.county 5 s5A3 [32]]) (issues := [acoGap]),
  d3 "5B.3.facility" 13 "Impounding facility" "any premises approved and designated by HCPH VPH for impounding or caring for all wild or dangerous animals found in violation of these Regulations, including but not limited to the animal shelter operated by HCPH VPH"
    (refs := [.county 5 s5A3 [33]]),
  d3 "5B.3.lha" 14 "Local Health Authority" "the agents and officers of the Harris County Public Health Department, specifically including its Veterinary Public Health Division as the duly appointed agency to enforce these regulations"
    (refs := [.county 5 s5A3 [37]])
    (issues := [.ambiguous "the cross reference points to 5A's \"Local Health Department\", a differently named term (which also includes the Local Rabies Authority)"]),
  d3 "5B.3.nontransferable" 15 "Non-transferable" "cannot be transferred from one owner to another, from one animal to another, nor from one location to another"
    (refs := [.county 5 s5A3 [38]]) (model := [``Animals3.transferable]),
  d3 "5B.3.owner" 16 "Owner" "any person that owns, harbors, or has custody or control of a dangerous wild animal or a wild animal or has part interest in any such animal"
    (refs := [.county 5 s5A3 [39]]),
  { id := "5B.3.owner.presume", src := c5 s3 [16], kind := .construction,
    act := "it is a rebuttable presumption that the occupant of any premises on which an animal remains for a period of seven days is harboring, sheltering or keeping the animal within the definition of owner",
    cond := [.cmp "period the animal remains on the premises" (.ge (qty 7 .day))],
    model := [``Animals3.presumedOwner] },
  { id := "5B.3.owner.minor", src := c5 s3 [16], kind := .construction,
    act := "if a minor owns an animal subject to these rules, his or her parent or guardian is deemed the owner of the animal" },
  d3 "5B.3.perimeter" 17 "Perimeter Fence" "a secondary barrier, in addition to the primary enclosure in which an animal is kept, which restricts the entrance of unauthorized persons or animals to the primary enclosure by being of sufficient strength and height, and which is capable of being securely locked so as to prevent entry",
  { id := "5B.3.perimeter.place", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s3 [17], kind := .standard, who := wOwner,
    act := "a perimeter fence placed with sufficient distance from the primary enclosure to prevent inadvertent contact with the animal inside the primary enclosure from outside the perimeter fence",
    refs := [.norm "5B.8C.contact"] },
  { id := "5B.3.person", src := c5 s3 [18], kind := .definition, term := "Person",
    act := "includes an individual, corporation, organization, government or governmental subdivision or agency, business trust, estate, trust, partnership, association, joint stock company, foundation, association of individuals, or any other legal entity",
    refs := [c1 [34]],
    issues := [.differs (.county 5 s5A3 [40]) "D097" "5B adds joint stock company, foundation and association of individuals to 5A's list"] },
  d3 "5B.3.residence" 19 "Residence" "a house, duplex, apartment, townhouse, condominium, mobile home or any other structure used as a human residence"
    (refs := [c1 [38]]),
  d3 "5B.3.registered" 20 "Registered Animal" "an animal registered with HCPH VPH pursuant to Section 6 of these regulations"
    (refs := [.county 5 "Sec_6A_Approval_Or_Denial"]) (model := [``Animals3.crossRefs, ``Animals3.wrong_section_refs])
    (issues := [.dangling "registration is in Section 5 (Secs 5A-5J); Section 6 is approval, denial, appeal and cancellation"]),
  d3 "5B.3.restraint" 21 "Restraint" "the control of a wild or dangerous animal by a secure enclosure as defined in Section 8 of these Regulations"
    (refs := [.county 5 "Sec_8A_Enclosures", .norm "5B.3.secure"])
    (issues := [.dangling "\"Secure Enclosure\" is defined in Sec 3 (pointing to Section 9), not in Section 8, which sets enclosure standards"]),
  d3 "5B.3.school" 22 "School" "primary and secondary public or private school facilities, including all attached playgrounds, dormitories, stadiums and other appurtenances which are part of the facility"
    (refs := [c1 [41]]),
  d3 "5B.3.secure" 23 "Secure Enclosure" "a fenced area or a structure that is in conformity with Section 9 of these regulations"
    (refs := [.county 5 "Sec_9A_Restraint"]) (model := [``Animals3.crossRefs, ``Animals3.wrong_section_refs])
    (issues := [.dangling "Section 9 is restraint and impoundment; enclosure standards are in Section 8 (Secs 8A-8U)"]),
  d3 "5B.3.state" 24 "State" "the State of Texas" (refs := [c1 [47]]),
  d3 "5B.3.stray" 25 "Stray" "any animal not under restraint as defined by these Regulations"
    (refs := [.norm "5B.3.restraint"]) (model := [``Animals3.stray]),
  { id := "5B.3.uninc", src := c5 s3 [26], kind := .definition, term := "Unincorporated Harris County",
    act := "that portion of Harris County that is not within the incorporated boundaries of a municipality, town, or village",
    refs := [c1 [51]],
    issues := [.differs (.county 5 s5A3 [51]) "D099" "5A says \"means\" and cites \"County Code Chapter 1\"; 5B uses a colon and cites \"Chapter 1\"; same meaning"] },
  d3 "5B.3.vph" 27 "Veterinary Public Health" "the Veterinary Public Health Division of the Harris County Public Health Department (HCPH VPH), its employees and agents",
  d3 "5B.3.wild" 28 "Wild Animal" "the species of nondomestic animals that the Commissioners Court has determined to be dangerous and in need of control in Harris County due to the animal's size or nature, zoonotic health concerns or other characteristics, listed in the attached Appendix A"
    (refs := [.county 5 appA]) (model := [``Animals3.wildAppendixA, ``Animals3.regulated]),
  { id := "5B.3.wild.amend", src := c5 s3 [28], kind := .power, who := .commissionersCourt,
    act := "amend the list of wild animals from time to time as Commissioners Court finds necessary to protect human health and safety",
    refs := [.county 5 appA] },
  { id := "5B.3.wild.overlap", src := c5 s3 [28], kind := .construction,
    act := "the term \"dangerous wild animal\" may include animals designated as \"wild animals\" in these regulations",
    refs := [.norm "5B.3.dwa"] },
  { id := "5B.3.wild.find", src := c5 s3 [28], kind := .power, who := .commissionersCourt,
    act := "find that a \"wild animal\" is also a \"dangerous wild animal\"" }]

def ch5sec1to3Asides : List Aside := [
  { src := c5 "Sec_1A_Statutory_Authority" [2], kind := .history },
  { src := c5 "Sec_1C_Other_Remedy" [2], kind := .history },
  { src := c5 "Sec_1D_Veterinary_Public_Health_Division" [2], kind := .history },
  { src := c5 "Sec_1E_Area" [2], kind := .history },
  { src := c5 "Sec_1F_Exempt_Entities" [2], kind := .history },
  { src := c5 "Sec_2A_Code_Construction_Act" [2], kind := .editorNote, refs := [c1 [56]] },
  { src := c5 "Sec_2B_Shall" [2], kind := .editorNote, refs := [c1 [57]] },
  { src := c5 "Sec_2B_Shall" [3], kind := .history },
  { src := c5 "Sec_2C_Regulation_Definition" [2], kind := .editorNote, refs := [c1 [58]] },
  { src := c5 "Sec_2C_Regulation_Definition" [3], kind := .history },
  { src := c5 "Sec_2D_Liberal_Construction" [2], kind := .editorNote, refs := [c1 [59]] },
  { src := c5 "Sec_2D_Liberal_Construction" [3], kind := .history },
  { src := c5 s3 [29], kind := .history, gloss := "printed with a doubled opening parenthesis" }]

def s4A : String := "Sec_4A_School_Or_Child_Care_Facility."
def s4B : String := "Sec_4B_Residences"
def s4C : String := "Sec_4C_Birth_Of_Wild_Animals"
def s5C : String := "Sec_5C_Application_For_Certificate_Of_Registration"
def s5D : String := "Sec_5D_Sworn_Statement"
def s5E : String := "Sec_5E_Documentation"
def s5J : String := "Sec_5J_Certificates_Not_Transerable"
def s6A : String := "Sec_6A_Approval_Or_Denial"
def s6C : String := "Sec_6C_Appeal"
def s6E : String := "Sec_6E_Cancellation"

def within1000 : Cond := .cmp "straight-line distance" (.le (qty 1000 .foot))

def ch5sec4to7 : List Norm := [
  -- Sec 4A
  { id := "5B.4A.school", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s4A [1], kind := .prohibition, who := .anyPerson,
    act := "keep a dangerous wild animal or wild animal within 1000 feet of a school or child care facility",
    cond := [within1000], vals := [⟨"distance from a school or child care facility", .le (qty 1000 .foot)⟩],
    model := [``Animals3.locationOk, ``Animals3.location_implies_sworn] },
  { id := "5B.4A.measure", src := c5 s4A [1], kind := .construction,
    act := "the distance is measured in a straight line from the nearest property line of the school or child care facility to the nearest portion of the building meeting the definition of a Primary Enclosure in which the animal is kept; if the animal is not kept within such a building, from the nearest portion of the enclosure in which it is kept to the nearest property line of the school or child care facility",
    refs := [.norm "5B.3.primary"] },
  { id := "5B.4A.extra", src := c5 s4A [1], kind := .scope,
    act := "the 1000-foot restriction applies even if the school or child care facility is not located in the unincorporated area of Harris County" },
  -- Sec 4B
  { id := "5B.4B.residence", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s4B [1], kind := .prohibition, who := .anyPerson,
    act := "keep a dangerous wild animal or wild animal in the unincorporated area of Harris County at or within 1000 feet of any residence",
    cond := [within1000], except := [.fact "the residence is the residence of the owner of the dangerous wild animal or wild animal"],
    vals := [⟨"distance from any residence other than the owner's (\"at or within\")", .le (qty 1000 .foot)⟩],
    model := [``Animals3.locationOk, ``Animals3.thousand_feet_gap],
    issues := [.conflict (.county 5 s5D [3]) "the Sec 5D sworn statement says only \"not within 1000 feet of another residence\"; at exactly 1000 feet the statement can be true while Sec 4B (\"at or within\") is violated"] },
  { id := "5B.4B.measure", src := c5 s4B [1], kind := .construction,
    act := "the distance is measured in a straight line from the nearest portion of the structure used as a residence to the nearest portion of the building meeting the definition of a Primary Enclosure in which the animal is kept; if the animal is not so kept, from the nearest portion of the enclosure in which the dangerous animal is kept to the nearest portion of the residential structure",
    refs := [.norm "5B.3.primary"] },
  { id := "5B.4B.extra", src := c5 s4B [1], kind := .scope,
    act := "the 1000-foot residence restriction applies even if the residence is not located in the unincorporated area of Harris County" },
  -- Sec 4C
  { id := "5B.4C.number", lest := ["5B.11A.5", "5B.6B.revoke", "5B.11C.injunction"], src := c5 s4C [1], kind := .deadline, who := .unspecified, whom := some vph,
    act := "report in writing to HCPH VPH the number of young born to a registered dangerous wild animal or wild animal",
    timing := [.within (qty 30 .day) "birth"],
    model := [``Animals3.birthReportDays, ``Animals3.birthDutiesMet],
    issues := [.gap "the sentence is passive: it does not say who reports the number of young (the next sentence binds the owner)"] },
  { id := "5B.4C.survivors", lest := ["5B.11A.5", "5B.6B.revoke", "5B.11C.injunction"], src := c5 s4C [1], kind := .deadline, who := wOwner, whom := some vph,
    act := "report to HCPH VPH, in writing and under oath, the location and ownership of each of the surviving young",
    timing := [.within (qty 12 .week) "the birth of any young"],
    model := [``Animals3.survivorReportWeeks, ``Animals3.birthDutiesMet] },
  { id := "5B.4C.register", lest := ["5B.11A.1", "5B.11B.civil", "5B.11C.injunction"], src := c5 s4C [1], kind := .obligation, who := .unspecified,
    act := "register each offspring remaining in the unincorporated area of Harris County past the age of 12 weeks",
    cond := [.cmp "age of the offspring" (.gt (qty 12 .week)), .fact "the offspring remains in the unincorporated area of Harris County"],
    model := [``Animals3.needsCertificate] },
  -- Sec 4D
  { id := "5B.4D.certificate", lest := ["5B.11A.1", "5B.11B.civil", "5B.11C.injunction"], src := c5 "Sec_4D_Certificate_Of_Registration_Required" [1], kind := .prohibition, who := .anyPerson,
    act := "keep a dangerous wild animal or wild animal over the age of 12 weeks without a certificate of registration anywhere in the unincorporated area of Harris County",
    cond := [.cmp "age of the animal" (.gt (qty 12 .week))],
    model := [``Animals3.needsCertificate, ``Animals3.twelve_weeks] },
  -- Sec 4E
  { id := "5B.4E.secure", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_4E_Secure_Enclosures" [1], kind := .obligation, who := .inferred wOwner,
    act := "keep dangerous wild animals or wild animals required to be registered under these regulations, whether or not in fact registered, in a secure enclosure which meets or surpasses the standards for size and strength set out in these rules",
    refs := [.norm "5B.3.secure"],
    issues := [.gap "passive (\"shall be kept\"): the owner is read as bound"] },
  { id := "5B.4E.presume", src := c5 "Sec_4E_Secure_Enclosures" [1], kind := .construction,
    act := "if a dangerous wild animal or a wild animal escapes from the enclosure in which it is confined, it is presumed that the enclosure was not a secure enclosure",
    model := [``Animals3.presumedSecure, ``Animals3.escape_consequences] },
  -- Sec 4F
  { id := "5B.4F.comply", src := c5 "Sec_4F_Date_For_Compliance" [1], kind := .deadline, who := .anyOf [.role "owner of a dangerous wild animal or wild animal subject to these regulations", .role "custodian of a dangerous wild animal or wild animal subject to these regulations"],
    act := "comply with these regulations", timing := [.within (qty 30 .day) "the effective date of these amendments"],
    model := [``Animals3.complianceDays],
    issues := [.ambiguous "\"these amendments\" are not identified; the regulations are an Order of 12-21-2010 effective January 30, 2011 (Sec 14); \"as set out in this section\" may refer to Sec 4 only"] },
  -- Sec 4G
  { id := "5B.4G.vet", src := c5 "Sec_4G_Veterinary_Exception" [1], kind := .exemption, who := .role "veterinarian authorized to practice in Texas under the Veterinary Licensing Act",
    act := "a dangerous animal in the custody of the veterinarian is not subject to these regulations",
    cond := [.fact "the dangerous wild animal or wild animal is owned by another person",
             .fact "the animal is in the veterinarian's custody for veterinary treatment or temporary housing",
             .cmp "period of custody" (.lt (qty 1 .month))],
    refs := [.ext "Veterinary Licensing Act"],
    model := [``Animals3.vetException, ``Animals3.vet_exception_month],
    issues := [.ambiguous "\"a dangerous animal\" is not a defined term; the rest of the sentence speaks of \"the dangerous wild animal or the wild animal\"; \"one month\" is not counted in days"] },
  -- Sec 5A
  { id := "5B.5A.apply", lest := ["5B.11A.1", "5B.11B.civil", "5B.11C.injunction"], hence := ["5B.6A.decide"], src := c5 "Sec_5A_Form_Of_Application" [1], kind := .obligation, who := .role "owner of an animal required to be registered", whom := some vph,
    act := "submit an application for a certificate of registration to HCPH VPH on the form provided by HCPH VPH or a legible copy of that form" },
  { id := "5B.5A.transport", lest := ["5B.11C.injunction"], src := c5 "Sec_5A_Form_Of_Application" [1], kind := .prohibition, who := .anyPerson,
    act := "transport an animal to a location where it is required to be registered until the registration number and tag have been issued by HCPH VPH",
    model := [``Animals3.mayTransportIn] },
  -- Sec 5B
  { id := "5B.5B.issue", src := c5 "Sec_5B_Certificate_Of_Registration" [1], kind := .procedure, who := .inferred vph,
    act := "issue a registration number and certificate upon satisfaction of the requirements of these regulations",
    issues := [.gap "the sentence is passive (\"will be issued\"); the issuer is HCPH VPH by Sec 6A"] },
  { id := "5B.5B.tag", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_5B_Certificate_Of_Registration" [1], kind := .obligation, who := .inferred wOwner,
    act := "attach the tag at all times to the enclosure in which each animal is kept",
    issues := [.gap "passive: does not say who attaches the tag; \"the tag\" is not mentioned in the first clause (Sec 5A speaks of the registration number and tag)"] },
  -- Sec 5C
  { id := "5B.5C.contents", lest := ["5B.6A.deny", "5B.6B.revoke"], src := c5 s5C (lns 1 7), kind := .obligation, who := applicant5,
    act := "include in the application: the full name, residential address and telephone of the owner, the name, address and telephone number of the custodian (if different), and the name and telephone number of an emergency contact if the owner or custodian is not available; a photograph of the animal clearly showing its face (both eyes, nose, ears and neck) and a description including species, age, sex, size (weight, height and length), color and/or markings and other distinguishing characteristics including identifying tattoos or microchips, and from where and from whom the animal was obtained; a statement whether the owner intends to breed the animal or whether it has been neutered or spayed; and a photograph and description of the enclosure, including the address of the location where the animal will be kept and a description of the materials of the enclosure (constructed or to be constructed), its dimensions or its construction plan",
    model := [``Animals3.Application, ``Animals3.applicationComplete] },
  { id := "5B.5C.photo", lest := ["5B.6A.deny"], src := c5 s5C [7], kind := .obligation, who := applicant5, whom := some vph,
    act := "submit a photograph of the enclosure once the enclosure is constructed",
    cond := [.fact "the application gave a construction plan for an enclosure not yet constructed"] },
  { id := "5B.5C.request", src := c5 s5C [8], kind := .power, who := vph, whom := some applicant5,
    act := "request additional information about the enclosure and require access to the enclosure to inspect it to confirm that it complies with the description and the requirements of these regulations" },
  { id := "5B.5C.hold", src := c5 s5C [8], kind := .procedure, who := vph,
    act := "do not issue the registration number until a request for further information or an inspection is satisfied",
    model := [``Animals3.Application],
    issues := [.ambiguous "the clause says \"animal control\" for the body that requests information; read as HCPH VPH"] },
  -- Sec 5D
  { id := "5B.5D.sworn", lest := ["5B.11A.6", "5B.6A.deny", "5B.6B.revoke"], src := c5 s5D [1, 2, 3, 7], kind := .obligation, who := applicant5,
    act := "include in the application a sworn statement that the location at which the animal is to be kept is not within 1000 feet of a school or child care facility, is not within 1000 feet of another residence, and that all information in the application is complete and accurate",
    vals := [⟨"distance from a school, child care facility or another residence (sworn \"not within\")", .gt (qty 1000 .foot)⟩],
    model := [``Animals3.swornLocation, ``Animals3.siteSwornOk, ``Animals3.thousand_feet_gap],
    issues := [.conflict (.county 5 s4B [1]) "Sec 4B forbids keeping \"at or within\" 1000 feet of \"any residence\" other than the owner's; the oath covers \"another residence\" and \"not within\" only"] },
  { id := "5B.5D.deed", lest := ["5B.11A.6", "5B.6A.deny", "5B.6B.revoke"], src := c5 s5D [4], kind := .obligation, who := applicant5,
    act := "swear that the location is not subject to deed restrictions, or, if it is, attach a letter from the community association confirming that keeping the animal does not violate the deed restrictions or that the owner has obtained a variance from them to keep the animal at that location",
    model := [``Animals3.siteSwornOk] },
  { id := "5B.5D.landowner", lest := ["5B.11A.6", "5B.6A.deny", "5B.6B.revoke"], src := c5 s5D [5], kind := .obligation, who := applicant5,
    act := "swear that the applicant owns the location at which the animal is to be kept or, if not, provide a letter from the owner of the property stating that the applicant is authorized to keep the animal at that location",
    model := [``Animals3.siteSwornOk] },
  { id := "5B.5D.insurance", lest := ["5B.11A.6", "5B.6A.deny", "5B.6B.revoke"], src := c5 s5D [6], kind := .obligation, who := applicant5,
    act := "swear that the applicant has liability insurance for liability for damages for destruction of or damage to property and death or bodily injury to a person caused by the dangerous wild animal or wild animal",
    vals := [⟨"liability insurance per occurrence", .ge (usd 100000)⟩],
    model := [``Animals3.siteSwornOk] },
  -- Sec 5E
  { id := "5B.5E.docs", lest := ["5B.6A.deny"], src := c5 s5E [1, 2, 3], kind := .obligation, who := applicant5,
    act := "include with the application the color photograph required by this section and proof, in a form acceptable to HCPH VPH, of the required liability insurance",
    refs := [.norm "5B.5C.contents", .norm "5B.5D.insurance"],
    model := [``Animals3.applicationComplete],
    issues := [.ambiguous "\"the color photograph required by this section\": Sec 5C requires photographs but does not say color"] },
  { id := "5B.5E.usda", lest := ["5B.6A.deny"], src := c5 s5E [4], kind := .obligation, who := applicant5,
    act := "include a clear and legible copy of the applicant's Class \"A\" or Class \"B\" dealer's license or Class \"C\" exhibitor's license issued by the USDA under the Animal Welfare Act",
    cond := [.fact "the applicant holds such a license"], refs := [awa], issues := [awaTypo] },
  { id := "5B.5E.renewal", lest := ["5B.6A.deny"], src := c5 s5E [5, 6, 7], kind := .obligation, who := applicant5,
    act := "for a renewal, include a statement from a veterinarian licensed in Texas that the veterinarian inspected each animal being registered and finds that the care and treatment of each animal of the owner meets or exceeds the standards of Subchapter E of HS ch. 822",
    cond := [.fact "the application is for renewal",
             .all [.fact "the veterinarian inspected each animal being registered",
                   .time (.opensBefore (qty 30 .day) "the date of the filing of the renewal application")]],
    refs := [.stateCh .HS "822"], model := [``Animals3.renewal_vet_window, ``Animals3.applicationComplete] },
  -- Sec 5F
  { id := "5B.5F.fee", src := c5 "Sec_5F_Fee" [1], kind := .fee, who := .role "person registering animals",
    act := "accompany each application with a nonrefundable fee for each animal registered, up to a total fee cap for each person, regardless of the number of animals owned",
    vals := [⟨"fee per animal registered", .eq (.per (usd 50) (.item "animal"))⟩,
             ⟨"total fee for each person registering animals", .le (usd 500)⟩],
    model := [``Animals3.registrationFee, ``Animals3.fee_cap, ``Animals3.fee_never_over_cap] },
  -- Sec 5G
  { id := "5B.5G.valid", src := c5 "Sec_5G_Annual_Renewals" [1], kind := .validity,
    act := "an original or renewal certificate of registration is valid for 12 months from the date of issuance",
    except := [.fact "the certificate is revoked"], timing := [.lasting (qty 12 .month)],
    model := [``Animals3.validMonths] },
  -- Sec 5H
  { id := "5B.5H.duplicate", src := c5 "Sec_5H_Duplicate_Registration_Tag" [1], kind := .permission, who := regHolder,
    act := "obtain a duplicate registration tag from HCPH VPH", cond := [.fact "the registration tag is lost"],
    model := [``Animals3.duplicateTagAvailable] },
  -- Sec 5I
  { id := "5B.5I.records", src := c5 "Sec_5I_Records" [1], kind := .obligation, who := vph,
    act := "keep a record of all applications and certificates of registration issued, showing the name and address of all persons issued certificates, the number of certificate of registration receipts issued, the date the certificates were issued and the sex and description of the registered animals",
    model := [``Animals3.recordFields] },
  -- Sec 5J
  { id := "5B.5J.nontransfer", src := c5 s5J [1], kind := .construction,
    act := "a certificate of registration is not transferable", model := [``Animals3.transferable] },
  { id := "5B.5J.notify", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s5J [1], kind := .obligation, who := regHolder, whom := some vph,
    act := "notify HCPH VPH of the pending transfer of ownership, as provided in Section 6(E)",
    cond := [.fact "the registered animal is moved to a new location or transferred to a new owner"],
    timing := [.upon "the pending move or transfer"], refs := [.county 5 s6E],
    issues := [.ambiguous "the trigger includes a move to a new location, but the notice is described as of a \"pending transfer of ownership\""] },
  { id := "5B.5J.newapp", hence := ["5B.5J.reissue"], src := c5 s5J [1], kind := .obligation, who := .role "proposed new owner",
    act := "submit a new application, and obtain approval of the new certificate of registration, prior to the transfer",
    timing := [.priorTo "the transfer"],
    model := [``Animals3.transferOk, ``Animals3.transfer_needs_prior_approval],
    issues := [.gap "for a move to a new location without a change of owner, a \"new owner\" application does not fit"] },
  { id := "5B.5J.reissue", src := c5 s5J [1], kind := .procedure, who := .inferred vph,
    act := "reissue the original registration number to the animal upon approval of the new certificate of registration",
    issues := [.gap "passive (\"shall be reissued\"): HCPH VPH is read as the issuer"] },
  -- Sec 6A
  { id := "5B.6A.decide", src := c5 s6A [1], kind := .deadline, who := vph,
    act := "act on an application for an original or renewal certificate of registration by issuing, extending or denying",
    timing := [.within (qty 30 .day) "receipt of the application"],
    model := [``Animals3.decisionDeadline, ``Animals3.Decision] },
  { id := "5B.6A.issue", src := c5 s6A [2], kind := .procedure, who := vph,
    act := "issue a certificate of registration number and tag upon approval of the application and confirmation that the Primary Enclosure in which the animal will be kept complies with these regulations",
    model := [``Animals3.mayIssue] },
  { id := "5B.6A.extend", src := c5 s6A [3], kind := .procedure, who := vph,
    act := "grant a ten-day extension to accommodate an inspection or submission of other information requested by HCPH VPH",
    vals := [⟨"extension", .eq (qty 10 .day)⟩], model := [``Animals3.decisionDeadline, ``Animals3.decision_days],
    issues := [.ambiguous "whether the ten days run from the end of the 30-day period (40 days in all, as the block reads it) or from the grant"] },
  { id := "5B.6A.deny", src := c5 s6A [4], kind := .procedure, who := vph, whom := some applicant5,
    act := "issue a letter of denial stating with specificity the grounds of denial, which may include but are not limited to: failure to provide all required information; failure to accommodate inspection of the Primary Enclosure or to provide additional information requested about it; a material misrepresentation in the application, including a material omission; a finding that the Primary Enclosure does not comply; a finding that keeping the animal at the location would violate these regulations; or any other violation of these regulations" },
  -- Sec 6B
  { id := "5B.6B.revoke", src := c5 "Sec_6B_False_Information" [1], kind := .power, who := vph, whom := some regHolder,
    act := "revoke the certificate of registration",
    cond := [.fact "HCPH VPH finds, after inspection", .any [.fact "the registered owner provided false information in or in connection with the application", .fact "the registered owner has not complied with these regulations"]],
    model := [``Animals3.mayRevoke] },
  { id := "5B.6B.notice", src := c5 "Sec_6B_False_Information" [1], kind := .power, who := vph, whom := some regHolder,
    act := "give the owner written notice of the revocation and the reasons for it", cond := [.fact "HCPH VPH revokes a certificate"],
    model := [``Animals3.mayRevoke],
    issues := [.ambiguous "\"may revoke ... and give the owner written notice\": \"may\" governs both verbs, so the notice is read as part of the permissive power; it may instead be read as mandatory once a certificate is revoked"] },
  -- Sec 6C
  { id := "5B.6C.appeal", hence := ["5B.6C.county"], src := c5 s6C [1], kind := .deadline, who := .anyPerson,
    act := "appeal the denial of an original or renewal certificate of registration or the revocation of a certificate to the justice court for the precinct in which the animal is located",
    timing := [.within (qty 15 .day) "the date the certificate of registration is denied or revoked"],
    model := [``Animals3.appealDays] },
  { id := "5B.6C.county", src := c5 s6C [1], kind := .permission, who := .role "either party",
    act := "appeal the decision of the justice court to a county court in Harris County",
    model := [``Animals3.nextCourt] },
  { id := "5B.6C.final", src := c5 s6C [1], kind := .construction,
    act := "the decision of the county court may not be appealed", model := [``Animals3.county_court_final] },
  -- Sec 6D
  { id := "5B.6D.stay", src := c5 "Sec_6D_Stay" [1], kind := .construction,
    act := "the filing of an appeal of the denial or revocation of a certificate of registration under Sec 6C stays the denial or revocation until the court rules on the appeal",
    refs := [.county 5 s6C], model := [``Animals3.inEffectPendingAppeal],
    issues := [.typo "printed \"The filing of an appeal or the denial or revocation\"; read \"of the denial\""] },
  -- Sec 6E
  { id := "5B.6E.cancel", src := c5 s6E [1], kind := .permission, who := regHolder,
    act := "cancel a certificate of registration at any time by providing HCPH VPH written notice, signed by the owner, that the animal has died or has been transferred to a new location or new owner",
    model := [``Animals3.cancellationNoticeOk] },
  { id := "5B.6E.transfer", src := c5 s6E [1], kind := .obligation, who := regHolder,
    act := "indicate in the notice the name and address of the proposed new owner and the location of the animal",
    cond := [.fact "the animal is being transferred to a new owner"], model := [``Animals3.cancellationNoticeOk] },
  { id := "5B.6E.death", src := c5 s6E [1], kind := .obligation, who := regHolder,
    act := "state in the notice the cause of death, date of death and disposition of the carcass",
    cond := [.fact "the animal has died"], model := [``Animals3.cancellationNoticeOk] },
  -- Sec 7
  { id := "5B.7A.display", lest := ["5B.11A.7", "5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_7A_Display_Of_Certificate" [1], kind := .obligation, who := regHolder,
    act := "prominently display the certificate at the premises where each animal that is the subject of the certificate is kept",
    model := [``Animals3.displayOk] },
  { id := "5B.7B.signs", lest := ["5B.11A.7", "5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_7B_Warning_Signs" [1], kind := .obligation, who := .inferred wOwner,
    act := "post all entrances to a building in which a dangerous wild animal or a wild animal required to be registered is kept with a warning sign notifying emergency response personnel of the presence of the animal, including a diagram of the building showing the location of the enclosure in which the animal is kept",
    model := [``Animals3.displayOk],
    issues := [.gap "passive (\"shall be posted\"): the owner is read as bound"] },
  { id := "5B.7C.file", lest := ["5B.11A.8", "5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_7C_Filing_With_Texas_Department_Of_Health" [1], kind := .deadline, who := .role "person who receives a certificate of registration",
    whom := some (.outside "Texas Department of Health"),
    act := "file a clear and legible copy of the certificate of registration with the Texas Department of Health",
    timing := [.within (qty 10 .day) "the date the person receives a certificate of registration"],
    refs := [.state .HS "822.106"], model := [``Animals3.tdhFilingDays, ``Animals3.displayOk],
    issues := [.stale "HS 822.106 in the corpus requires the filing with the Department of State Health Services"] },
  { id := "5B.7C.fee", src := c5 "Sec_7C_Filing_With_Texas_Department_Of_Health" [1], kind := .fee, who := .role "person who receives a certificate of registration",
    act := "pay the administrative fee, if any, associated with the filing",
    vals := [⟨"administrative filing fee, if any", .eq (.paramRef "administrative fee for filing a certificate of registration" (.state .HS "822.106"))⟩] },
  { id := "5B.7D.snakes", src := c5 "Sec_7D_Snakes" [1], kind := .recommendation, who := .role "person who keeps a constrictor snake or venomous snake at a property in Harris County",
    act := "post a notice sign at each entrance to alert emergency personnel of the presence and specific location of the snakes (not a requirement under these regulations)",
    model := [``Animals3.snakeSignRequired, ``Animals3.snakes_optional] }]

def ch5sec4to7Asides : List Aside := [
  { src := c5 s4A [2], kind := .history },
  { src := c5 s4B [2], kind := .history },
  { src := c5 s4C [2], kind := .history },
  { src := c5 "Sec_4D_Certificate_Of_Registration_Required" [2], kind := .history },
  { src := c5 "Sec_4E_Secure_Enclosures" [2], kind := .history },
  { src := c5 "Sec_4F_Date_For_Compliance" [2], kind := .history },
  { src := c5 "Sec_4G_Veterinary_Exception" [2], kind := .history },
  { src := c5 "Sec_5A_Form_Of_Application" [2], kind := .history },
  { src := c5 "Sec_5B_Certificate_Of_Registration" [2], kind := .history },
  { src := c5 s5C [9], kind := .history },
  { src := c5 s5D [8], kind := .history },
  { src := c5 s5E [8], kind := .history },
  { src := c5 "Sec_5F_Fee" [2], kind := .history },
  { src := c5 "Sec_5G_Annual_Renewals" [2], kind := .history },
  { src := c5 "Sec_5H_Duplicate_Registration_Tag" [2], kind := .history },
  { src := c5 "Sec_5I_Records" [2], kind := .history },
  { src := c5 s5J [2], kind := .history },
  { src := c5 s6A [5], kind := .history },
  { src := c5 "Sec_6B_False_Information" [2], kind := .history },
  { src := c5 s6C [2], kind := .history },
  { src := c5 "Sec_6D_Stay" [2], kind := .history },
  { src := c5 s6E [2], kind := .history },
  { src := c5 "Sec_7A_Display_Of_Certificate" [2], kind := .history },
  { src := c5 "Sec_7B_Warning_Signs" [2], kind := .history },
  { src := c5 "Sec_7C_Filing_With_Texas_Department_Of_Health" [2], kind := .history },
  { src := c5 "Sec_7D_Snakes" [2], kind := .history }]

def regd : Party := .role "owner of an animal required to be registered"
def s8C : String := "Sec_8C_Perimeter_Fence"
def s8I : String := "Sec_8I_Construction_Specifications"
def s8J : String := "Sec_8J_Sanitation"
def s8L : String := "Sec_8L_Health_And_Diet"
def s8O : String := "Sec_8O_Veterinary_Care"

def ch5sec8 : List Norm := [
  { id := "5B.8A.board", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8A_Enclosures" [1], kind := .standard, who := regd,
    act := "Primary Enclosures for animals required to be registered in Harris County meet the standards established by the Board pursuant to HS 822.111",
    refs := [.state .HS "822.111", .norm "5B.3.board"], model := [``Animals3.enclosureOk, ``Animals3.board_supersedes],
    issues := [staleBoard] },
  { id := "5B.8A.general", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8A_Enclosures" [1], kind := .standard, who := regd,
    act := "generally, Primary Enclosures must be designed and constructed so that they are structurally sound for the containment of the species to be housed; be kept in good repair; protect the animal from injury; contain the animal securely; and be sufficiently strong to prevent escape",
    model := [``Animals3.enclosureOk],
    issues := [.ambiguous "\"Generally\" may qualify the force of the listed \"must\" requirements or only introduce them"] },
  { id := "5B.8B.temperature", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8B_Heating_And_Cooling" [1], kind := .standard, who := regd,
    act := "enclosures heated and cooled if necessary to protect animals from temperature extremes and to provide for the health and well being of the species housed in accordance with generally accepted husbandry practices" },
  { id := "5B.8B.shelter", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8B_Heating_And_Cooling" [1], kind := .standard, who := regd,
    act := "the enclosure provides access to shelter from sun, rain, snow, wind and cold and other extreme weather conditions" },
  { id := "5B.8C.fence", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8C [1], kind := .standard, who := regd,
    act := "the outdoor area of a place at which animals required to be registered are kept, and every Exotic Animal Facility required to be registered, is enclosed by a perimeter fence at least eight feet high and at least three feet from each Primary Enclosure",
    vals := [⟨"perimeter fence height", .ge (qty 8 .foot)⟩, ⟨"distance from each Primary Enclosure", .ge (qty 3 .foot)⟩],
    refs := [.norm "5B.3.perimeter"], model := [``Animals3.fenceOk, ``Animals3.fence_height],
    issues := [.dangling "\"Exotic Animal Facility\" is not defined, and 5B provides no registration of facilities"] },
  { id := "5B.8C.locked", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8C [1], kind := .obligation, who := regd,
    act := "keep the perimeter fence securely locked to prevent access by any person",
    except := [.fact "the person is authorized to enter by the person who is responsible for the animal"],
    model := [``Animals3.fenceOk] },
  { id := "5B.8C.contact", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8C [1], kind := .standard, who := regd,
    act := "the perimeter fence is a sufficient distance from the Primary Enclosure to prevent physical contact between persons and animals outside the fence and the animal inside the Primary Enclosure" },
  { id := "5B.8C.waiver", src := c5 s8C [1], kind := .exemption, who := regd,
    act := "the perimeter fence requirement may be waived", refs := [.norm "5B.8C.fence"],
    cond := [.fact "the Primary Enclosure is contained within a building", .fact "a showing that the building is sufficiently secure to keep out unauthorized persons and animals"],
    model := [``Animals3.fenceOk],
    issues := [.gap "does not say who grants the waiver or how the showing is made"] },
  { id := "5B.8D.lighting", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8D_Lighting" [1], kind := .standard, who := regd,
    act := "Primary Enclosures lighted so as to permit routine inspection and cleaning of the facility and observation of the animals" },
  { id := "5B.8E.power", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_8E_Electrical_Power" [1], kind := .standard, who := regd,
    act := "reliable and adequate electrical power, if required to comply with other provisions of Sec 8, and adequate potable water available on the premises at which the Primary Enclosure is located" },
  { id := "5B.8F.locks", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8F_Locks" [1], kind := .standard, who := regd,
    act := "Primary Enclosures equipped with locks and locking mechanisms to prevent opening by unauthorized persons or by the animal kept in the enclosure",
    model := [``Animals3.enclosureOk] },
  { id := "5B.8G.floor", src := c5 "Sec_8G_Floor_Space" [1], kind := .recommendation, who := regd,
    act := "Primary Enclosures provide each animal, at minimum, floor space at least six times the area occupied by the animal when in a normal standing or reclining position",
    vals := [⟨"floor space for each animal", .ge (.times ⟨6, 0⟩ (.var "area occupied by the animal when in a normal standing or reclining position"))⟩],
    model := [``Animals3.floorSpaceModal, ``Animals3.floorSpaceAdvised, ``Animals3.floor_space_hortatory],
    issues := [.ambiguous "\"should\" among mandatory enclosure standards; under Sec 2B only \"shall\" is mandatory, so the rule is read as hortatory"] },
  { id := "5B.8H.primates", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8H_Top_Covers" [1], kind := .standard, who := regd,
    act := "all Primary Enclosures containing non-human primates covered at the top to prevent escape",
    model := [``Animals3.topOk, ``Animals3.primates_covered] },
  { id := "5B.8H.others", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8H_Top_Covers" [1], kind := .standard, who := regd,
    act := "all other Primary Enclosures covered at the top",
    except := [.fact "the enclosure is constructed at sufficient height and in such a manner as to prevent the escape of the species kept within it"],
    model := [``Animals3.topOk] },
  { id := "5B.8I.unlawful", lest := ["5B.11A.2", "5B.11C.injunction", "5B.11C.placement"], src := c5 s8I [1], kind := .prohibition, who := .anyPerson,
    act := "possess in Harris County any animal required to be registered unless the animal is confined in an enclosure which meets or exceeds the Sec 8I minimum construction specifications" },
  { id := "5B.8I.chainlink", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 s8I [2], kind := .standard, who := regd,
    act := "Primary Enclosure construction of not less than nine gauge chain link or equivalent for bears; non-domestic canids, including hybrids; hyenas; all non-human primates; and non-domestic ungulates",
    vals := [⟨"chain link gauge (\"not less than nine gauge\")", .ge (qty 9 .gauge)⟩],
    model := [``Animals3.requiredMaterial, ``Animals3.Material],
    issues := [.ambiguous "a smaller gauge number is a heavier wire: \"not less than nine gauge\" literally allows only nine gauge or lighter wire; read as at least as strong as nine gauge, the block's choice"] },
  { id := "5B.8I.rhino", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 s8I [3], kind := .standard, who := regd,
    act := "construction materials for Primary Enclosures for rhinoceros or elephants of steel bars, masonry block or the equivalent",
    model := [``Animals3.requiredMaterial] },
  { id := "5B.8I.braced", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 s8I [4], kind := .standard, who := regd,
    act := "all chain link Primary Enclosures braced and securely anchored at ground level, using metal corners, clamps, ties and braces of strength equivalent to the materials prescribed for that species" },
  { id := "5B.8I.frames", lest := ["5B.11A.2", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 s8I [5], kind := .standard, who := regd,
    act := "frames for Primary Enclosures, including corners, braces, and top and bottom rails, securely bolted or welded to provide maximum strength" },
  { id := "5B.8J.clean", lest := ["5B.11A.4", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 s8J [1], kind := .standard, who := regd,
    act := "Primary Enclosures in which animals required to be registered are kept are kept clean and in a sanitary condition",
    model := [``Animals3.enclosureOk] },
  { id := "5B.8J.drained", lest := ["5B.11A.4", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 s8J [1], kind := .standard, who := regd,
    act := "Primary Enclosures kept well drained to prevent unsanitary conditions likely to attract or harbor mosquitoes, rodents, vermin or disease carrying pests or any other condition which would be a possible and probable medium of disease transmission to humans" },
  { id := "5B.8J.removal", lest := ["5B.11A.4", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 s8J [1], kind := .obligation, who := regd,
    act := "make provision for the removal and disposal of animal and food wastes, bedding, dead animals, trash and debris from the Primary Enclosures on a routine basis" },
  { id := "5B.8J.disposal", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8J [1], kind := .standard, who := regd,
    act := "the provisions for disposal of waste products and other debris minimize risk of vermin infestation, odors and disease hazards and comply with applicable Federal, State and County laws relating to pollution control, public health nuisances and the protection of the environment",
    refs := [.ext "applicable Federal, State and County laws relating to pollution control, public health nuisances, and the protection of the environment"] },
  { id := "5B.8K.inspect", src := c5 "Sec_8K_Inspections" [1], kind := .power, who := vph,
    act := "make reasonable, periodic inspections of the Primary Enclosures where any registered animal is kept to confirm compliance with these regulations" },
  { id := "5B.8K.experts", src := c5 "Sec_8K_Inspections" [1], kind := .power, who := vph,
    act := "request the assistance and advice of animal care experts to evaluate and determine the security and appropriateness of an enclosure for a specific animal" },
  { id := "5B.8L.health", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8L [1], kind := .standard, who := regd,
    act := "an animal required to be registered is maintained in a manner consistent with general husbandry standards to maintain the health of the animal" },
  { id := "5B.8L.diet", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8L [1], kind := .standard, who := regd,
    act := "the diet is appropriate for the animal's size, age and condition, according to generally accepted professional and husbandry practices and nutritional standards" },
  { id := "5B.8L.food", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8L [1], kind := .standard, who := regd,
    act := "the food is clean, wholesome and palatable to the animal and of sufficient quantity and nutritive value to maintain a healthful condition and weight range and to meet its normal daily nutritional requirements" },
  { id := "5B.8L.receptacles", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8L [1], kind := .standard, who := regd,
    act := "food and food receptacles located so as to minimize risk of contamination by excreta and pests; food receptacles kept clean and readily accessible" },
  { id := "5B.8L.water", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8L [1], kind := .standard, who := regd,
    act := "fresh potable water available at all times; all water receptacles kept clean and sanitary" },
  { id := "5B.8M.waste", lest := ["5B.11A.4", "5B.6B.revoke", "5B.11C.injunction", "5B.11C.placement"], src := c5 "Sec_8M_Waste" [1], kind := .standard, who := regd,
    act := "excreta and food wastes removed from inside each enclosure as often as necessary to prevent accumulation of feces and food waste to reduce disease hazards, insects, pests and odors" },
  { id := "5B.8N.cruelty", src := c5 "Sec_8N_Cruelty_To_Animals" [1], kind := .construction,
    act := "a violation of Penal Code 42.09 or 42.092 (cruelty to animals) or of HS ch. 821, Subchapter A (HS 821.001 et seq.) is prima facie evidence that Sec 8 has been violated",
    refs := [.state .PE "42.09", .state .PE "42.092", .stateCh .HS "821", .state .HS "821.001"],
    model := [``Animals3.primaFacieS8Violation] },
  { id := "5B.8O.log", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8O [1], kind := .obligation, who := wOwner,
    act := "maintain a separate written log for each animal documenting its veterinary care",
    model := [``Animals3.LogEntry, ``Animals3.logOk],
    issues := [.ambiguous "overlaps Sec 12B, which requires the same log only of owners of dangerous wild animals; Sec 8O reaches wild animals too"] },
  { id := "5B.8O.contents", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8O [1], kind := .standard, who := wOwner,
    act := "the log identifies the animal treated, the date of treatment, the type or nature of the treatment, and the name of the attending veterinarian, if applicable",
    model := [``Animals3.logOk] },
  { id := "5B.8O.produce", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 s8O [1], kind := .obligation, who := wOwner, whom := some vph,
    act := "make the log available to HCPH VPH for inspection upon request", timing := [.upon "request"] },
  { id := "5B.8P.escapeproof", lest := ["5B.11C.injunction"], src := c5 "Sec_8P_Transportation" [1], kind := .standard, who := .role "person transporting a wild animal",
    act := "any wild animal being transported to or from a location is transported inside an escape-proof enclosure",
    model := [``Animals3.transportOk],
    issues := [.ambiguous "says \"any wild animal\" only; whether dangerous wild animals are covered (Sec 12C applies the Animal Welfare Act to them) is not said"] },
  { id := "5B.8P.strength", lest := ["5B.11C.injunction"], src := c5 "Sec_8P_Transportation" [1], kind := .standard, who := .role "person transporting a wild animal",
    act := "a transportation enclosure strong enough to contain the animal securely and comfortably and to withstand the normal rigors of travel",
    model := [``Animals3.transportOk] },
  { id := "5B.8P.sharp", lest := ["5B.11C.injunction"], src := c5 "Sec_8P_Transportation" [1], kind := .standard, who := .role "person transporting a wild animal",
    act := "the interior of the transportation enclosure has no sharp points, edges or protrusions that could injure the animal contained in it",
    model := [``Animals3.transportOk] },
  { id := "5B.8Q.contained", lest := ["5B.11C.injunction"], src := c5 "Sec_8Q_Transportation_Enclosures" [1], kind := .standard, who := .role "person transporting a wild animal",
    act := "the animal is at all times securely contained within the transportation enclosure and cannot put any part of its body outside it in a way that could injure the animal or persons or animals nearby",
    model := [``Animals3.transportOk] },
  { id := "5B.8Q.removal", lest := ["5B.11C.injunction"], src := c5 "Sec_8Q_Transportation_Enclosures" [1], kind := .standard, who := .role "person transporting a wild animal",
    act := "it is possible to quickly and easily remove the animal from the transportation enclosure in an emergency",
    model := [``Animals3.transportOk] },
  { id := "5B.8R.doors", lest := ["5B.11C.injunction"], src := c5 "Sec_8R_Transportation_Enclosure_Openings" [1], kind := .standard, who := .role "person transporting a wild animal",
    act := "the doors or other openings of the transportation enclosure are secured with mechanisms that prevent accidental opening, including opening by the animal within it",
    model := [``Animals3.transportOk] },
  { id := "5B.8R.air", lest := ["5B.11C.injunction"], src := c5 "Sec_8R_Transportation_Enclosure_Openings" [1], kind := .standard, who := .role "person transporting a wild animal",
    act := "adequate ventilation and appropriate temperature control for the species are provided for the transportation enclosure",
    model := [``Animals3.transportOk] },
  { id := "5B.8S.size", lest := ["5B.11C.injunction"], src := c5 "Sec_8S_Transportation_Enclosure_Size" [1], kind := .standard, who := .role "person transporting a wild animal",
    act := "the transportation enclosure is large enough that each animal in it has enough space to turn around freely in a normal manner and to sit upright without its head touching the top",
    model := [``Animals3.transportOk] },
  { id := "5B.8S.large", src := c5 "Sec_8S_Transportation_Enclosure_Size" [1], kind := .exemption, who := .role "person transporting a wild animal",
    act := "certain large species may be restricted in movement, in accordance with professionally accepted standards of care",
    cond := [.fact "greater freedom of movement would be dangerous to the animal, its handler or other persons"],
    refs := [.norm "5B.8S.size"], model := [``Animals3.transportOk] },
  { id := "5B.8T.escape", src := c5 "Sec_8T_Escape" [1], kind := .construction,
    act := "if the animal escapes from the transportation enclosure, it is presumed that the enclosure did not comply with these provisions",
    model := [``Animals3.transportOk] },
  { id := "5B.8U.intent", src := c5 "Sec_8U_Board_Regulations" [1], kind := .purpose,
    act := "the Primary Enclosure requirements of Sec 8 are intended to be compatible with those to be promulgated by the Board as required by HS 822.111",
    refs := [.state .HS "822.111"], issues := [staleBoard] },
  { id := "5B.8U.supersede", src := c5 "Sec_8U_Board_Regulations" [1], kind := .construction,
    act := "if the Board's regulations for Primary Enclosures conflict with these regulations, the Board's regulations supersede any nonconforming requirements contained in these regulations",
    refs := [.state .HS "822.111"], model := [``Animals3.board_supersedes, ``Animals3.enclosureOk], issues := [staleBoard] }]

def ch5sec8Asides : List Aside := [
  { src := c5 "Sec_8A_Enclosures" [2], kind := .history },
  { src := c5 "Sec_8B_Heating_And_Cooling" [2], kind := .history },
  { src := c5 s8C [2], kind := .history },
  { src := c5 "Sec_8D_Lighting" [2], kind := .history },
  { src := c5 "Sec_8E_Electrical_Power" [2], kind := .history },
  { src := c5 "Sec_8F_Locks" [2], kind := .history },
  { src := c5 "Sec_8G_Floor_Space" [2], kind := .history },
  { src := c5 "Sec_8H_Top_Covers" [2], kind := .history },
  { src := c5 s8I [6], kind := .history },
  { src := c5 s8J [2], kind := .history },
  { src := c5 "Sec_8K_Inspections" [2], kind := .history },
  { src := c5 s8L [2], kind := .history },
  { src := c5 "Sec_8M_Waste" [2], kind := .history },
  { src := c5 "Sec_8N_Cruelty_To_Animals" [2], kind := .history },
  { src := c5 s8O [2], kind := .history },
  { src := c5 "Sec_8P_Transportation" [2], kind := .history },
  { src := c5 "Sec_8Q_Transportation_Enclosures" [2], kind := .history },
  { src := c5 "Sec_8R_Transportation_Enclosure_Openings" [2], kind := .history },
  { src := c5 "Sec_8S_Transportation_Enclosure_Size" [2], kind := .history },
  { src := c5 "Sec_8T_Escape" [2], kind := .history },
  { src := c5 "Sec_8U_Board_Regulations" [2], kind := .history }]

def s9D : String := "Sec_9D_Officers'_Authority_To_Enter"
def s9F : String := "Sec_9F_Ownership_Known"
def s9J : String := "Sec_9J_Holding_Period"
def s11A : String := "Sec_11A_Misdemeanor"
def s11C : String := "Sec_11C_Injunction"

def ch5sec9to10 : List Norm := [
  { id := "5B.9A.restraint", lest := ["5B.11A.2", "5B.11C.injunction"], src := c5 "Sec_9A_Restraint" [1], kind := .obligation, who := .inferred custodian,
    act := "keep all wild and dangerous animals under restraint while in the unincorporated areas of Harris County",
    refs := [.norm "5B.3.restraint"], issues := [wildDang,
      .gap "the sentence is passive (\"must be kept\"); the custodian is read as bound from the next sentence"] },
  { id := "5B.9A.responsible", src := c5 "Sec_9A_Restraint" [1], kind := .construction, who := custodian,
    act := "the custodian of every wild or dangerous animal is responsible for any behavior of the animal under these Regulations" },
  { id := "5B.9B.impound", src := c5 "Sec_9B_Authority_To_Impound" (lns 1 4), kind := .power, who := vph,
    act := "HCPH VPH and other persons designated by HCPH VPH may impound: all stray wild or dangerous animals; any wild or dangerous animal that has bitten or scratched a person; and any wild or dangerous animal being housed or maintained in violation of these Regulations",
    model := [``Animals3.mayImpound], issues := [wildDang] },
  { id := "5B.9C.facility", src := c5 "Sec_9C_Impoundment_Facility" [1], kind := .recommendation, who := vph,
    act := "impound all animals seized and confined under Sec 9 in an impoundment facility designated by HCPH VPH",
    refs := [.norm "5B.3.facility"],
    issues := [.ambiguous "\"should\" (hortatory under Sec 2B); \"impoundment facility\" is not the defined \"Impounding facility\""] },
  { id := "5B.9D.enter", src := c5 s9D [1], kind := .power, who := aco,
    act := "enter any unsecured or unfenced lot, tract or parcel of land for the purpose of seizing any stray wild or dangerous animal",
    issues := [acoGap] },
  { id := "5B.9D.buildings", src := c5 s9D (lns 1 4), kind := .construction, who := aco,
    act := "nothing in these Regulations is construed as authority for Animal Control Officers, employees or their agents to enter buildings",
    except := [.any [.fact "the owner or other person with control over the premises consents to entry",
                      .fact "a valid warrant is obtained",
                      .fact "exigent circumstances exist such that there is necessity to act immediately to protect or preserve life or to prevent serious injury to a person or an animal"]],
    model := [``Animals3.mayEnterBuilding, ``Animals3.building_entry] },
  { id := "5B.9E.deliver", src := c5 "Sec_9E_Stray_Animals" [1], kind := .permission, who := .anyPerson,
    act := "take and deliver to an animal control officer or HCPH VPH any stray wild or dangerous animal which HCPH VPH is required by these Regulations to impound",
    issues := [.ambiguous "Sec 9B gives HCPH VPH authority (\"shall have the authority\") to impound, not a duty; which animals it is \"required\" to impound is not said"] },
  { id := "5B.9E.nuisance", src := c5 "Sec_9E_Stray_Animals" [1], kind := .construction,
    act := "each stray wild or dangerous animal is a public nuisance" },
  { id := "5B.9F.impound", src := c5 s9F [1, 2], kind := .power, who := aco, whom := some custodian,
    act := "impound the animal", cond := [.fact "a wild or dangerous animal is a stray and its ownership is known to the animal control officer"],
    model := [``Animals3.Response] },
  { id := "5B.9F.cite", src := c5 s9F [1, 3], kind := .power, who := aco, whom := some custodian,
    act := "cite the custodian of the animal to appear in a justice of the peace court to answer charges of violation of these Regulations",
    cond := [.fact "a wild or dangerous animal is a stray and its ownership is known to the animal control officer"],
    model := [``Animals3.Response] },
  { id := "5B.9F.both", src := c5 s9F [1, 4], kind := .power, who := aco, whom := some custodian,
    act := "impound the animal and cite the custodian to appear in a justice of the peace court to answer charges of violation of these Regulations",
    cond := [.fact "a wild or dangerous animal is a stray and its ownership is known to the animal control officer"],
    model := [``Animals3.Response],
    issues := [.differs (.county 5 s9F [3]) "D113" "adds \"impound the animal and\" to the citation option: both together, rather than either"] },
  { id := "5B.9G.record", src := c5 "Sec_9G_Record_Of_Impounded_Animals" [1], kind := .recommendation, who := vph,
    act := "upon receiving any wild or dangerous animal, make a complete record of the breed, color and sex of the animal and the place and time it was caught",
    issues := [.ambiguous "\"should\" (hortatory under Sec 2B)"] },
  { id := "5B.9G.tag", src := c5 "Sec_9G_Record_Of_Impounded_Animals" [1], kind := .obligation, who := vph,
    act := "include in the record the name and address of the custodian and the number of the vaccination and/or registration tag",
    cond := [.fact "the animal has a registration tag"],
    issues := [.ambiguous "\"is to be included\" in a record that itself only \"should\" be made; 5B has no vaccination tags"] },
  { id := "5B.9H.redeem", src := c5 "Sec_9H_Redemption_Of_Registered_Animals" [1], kind := .permission, who := custodian,
    act := "redeem a registered impounded animal during regular business hours of the HCPH VPH shelter, prior to the animal's adoption, sale or destruction, by meeting all the requirements of these Regulations",
    model := [``Animals3.mayRedeem] },
  { id := "5B.9I.redeem", src := c5 "Sec_9I_Redemption_Of_Unregistered_Animals" [1], kind := .permission, who := custodian,
    act := "redeem an unregistered impounded animal during regular business hours of the HCPH VPH shelter prior to its adoption, sale or destruction, by licensing the animal and meeting all the other requirements of these Regulations",
    model := [``Animals3.mayRedeem],
    issues := [.typo "\"by licensing said animal\": 5B provides for registration (Sec 5), not licenses"] },
  { id := "5B.9J.hold", src := c5 s9J [1], kind := .obligation, who := vph,
    act := "keep all healthy unclaimed wild or dangerous animals",
    vals := [⟨"holding period", .eq (qty 10 .workingDay)⟩], timing := [.lasting (qty 10 .workingDay)],
    model := [``Animals.s5B_9J_holdWorkingDays, ``Animals.wild_hold_longer] },
  { id := "5B.9J.dispose", src := c5 s9J [1], kind := .power, who := .inferred vph,
    act := "put the animal up for adoption, sell it, or humanely destroy it",
    cond := [.fact "the holding period has expired", .fact "the animal has not been claimed or redeemed by the owner"],
    timing := [.after (qty 10 .workingDay) "the start of the holding period"],
    model := [``Animals.s5B_9J_holdWorkingDays],
    issues := [.gap "passive (\"may be put up for adoption, sold, or humanely destroyed\"): HCPH VPH is read as the actor"] },
  { id := "5B.9J.awa", src := c5 s9J [1], kind := .obligation, who := vph,
    act := "conduct all actions under Sec 9J as required under the Animal Welfare Act", refs := [awa], issues := [awaTypo] },
  { id := "5B.9K.place", src := c5 "Sec_9K_Unclaimed_Animals" [1], kind := .power, who := .unspecified,
    act := "place an animal impounded under these Regulations and not redeemed with an established facility that cares for and maintains wild or dangerous animals and meets with the approval of HCPH VPH",
    cond := [.cmp "working days unredeemed" (.ge (qty 10 .workingDay))],
    model := [``Animals3.mayPlace], issues := [.gap "passive (\"may be placed\"): who places the animal is not said"] },
  { id := "5B.9L.destroy", src := c5 "Sec_9L_Unclaimed_Animals" [1], kind := .power, who := .unspecified,
    act := "humanely destroy all animals impounded under these Regulations that are not redeemed, adopted, placed, or sold as provided",
    issues := [.gap "passive (\"may be humanely destroyed\"): who decides is not said"] },
  { id := "5B.9M.interfere", lest := ["5B.11C.injunction"], src := c5 "Sec_9M_Interference_With_Officer" [1], kind := .prohibition, who := .anyPerson,
    act := "interfere with, hinder or molest any Animal Control Officer, or other party designated by HCPH VPH, in the performance of any duty delegated in these Regulations",
    model := [``Animals3.interferenceProhibited], issues := [acoGap] },
  { id := "5B.9M.release", lest := ["5B.11C.injunction"], src := c5 "Sec_9M_Interference_With_Officer" [1], kind := .prohibition, who := .anyPerson,
    act := "seek to release any animal impounded under these Regulations",
    except := [.fact "as provided in these Regulations (redemption, Secs 9H-9I)"],
    model := [``Animals3.interferenceProhibited] },
  -- Sec 10
  { id := "5B.10A.attack", lest := ["5B.11A.9", "5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_10A_Notification_Of_Attack" [1], kind := .deadline, who := wOwner, whom := some vph,
    act := "notify HCPH VPH of any attack of a human by the animal",
    timing := [.within (qty 48 .hour) "the attack"], model := [``Animals3.attackReportHours] },
  { id := "5B.10B.escape", lest := ["5B.11A.10", "5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_10B_Notification_Of_Escape" [1], kind := .obligation, who := wOwner,
    act := "notify HCPH VPH of any escape of the animal, and also either the Harris County Sheriff's Department or the constable of the precinct where the animal was housed at the time of its escape",
    timing := [.upon "the escape"], model := [``Animals3.escapeReportOk] },
  { id := "5B.10B.costs", src := c5 "Sec_10B_Notification_Of_Escape" [1], kind := .liability, who := wOwner,
    act := "is liable for all costs incurred in apprehending and confining the animal", cond := [.fact "the animal escapes"],
    sanctions := [.liability "all costs incurred in apprehending and confining the animal"] },
  { id := "5B.10C.noliability", src := c5 "Sec_10C_No_Governmental_Liability" [1], kind := .liability,
    who := .eachOf [vph, .role "law enforcement agency notified of the escape"], whom := some wOwner,
    act := "neither HCPH VPH nor the law enforcement agency notified of the escape is liable to an owner for damages arising in connection with the escape, including damage, injury or death caused by the animal during or after the escape, or injury to or death of the animal as a result of its apprehension or confinement after escape",
    model := [``Animals3.agencyLiable] },
  { id := "5B.10D.escape", src := c5 "Sec_10D_Violation_Of_Regulations" [1], kind := .construction,
    act := "any condition which results in the escape of a dangerous wild animal or a wild animal from its Primary Enclosure, or which results in injury to any person, is keeping the animal in an unsafe manner and is a violation of these regulations",
    model := [``Animals3.unsafeKeeping, ``Animals3.escape_consequences] }]

def ch5sec9to10Asides : List Aside := [
  { src := c5 "Sec_9A_Restraint" [2], kind := .history },
  { src := c5 "Sec_9B_Authority_To_Impound" [5], kind := .history },
  { src := c5 "Sec_9C_Impoundment_Facility" [2], kind := .history },
  { src := c5 s9D [5], kind := .history },
  { src := c5 "Sec_9E_Stray_Animals" [2], kind := .history },
  { src := c5 s9F [5], kind := .history },
  { src := c5 "Sec_9G_Record_Of_Impounded_Animals" [2], kind := .history },
  { src := c5 "Sec_9H_Redemption_Of_Registered_Animals" [2], kind := .history },
  { src := c5 "Sec_9I_Redemption_Of_Unregistered_Animals" [2], kind := .history },
  { src := c5 s9J [2], kind := .history },
  { src := c5 "Sec_9K_Unclaimed_Animals" [2], kind := .history },
  { src := c5 "Sec_9L_Unclaimed_Animals" [2], kind := .history },
  { src := c5 "Sec_9M_Interference_With_Officer" [2], kind := .history },
  { src := c5 "Sec_10A_Notification_Of_Attack" [2], kind := .history },
  { src := c5 "Sec_10B_Notification_Of_Escape" [2], kind := .history },
  { src := c5 "Sec_10C_No_Governmental_Liability" [2], kind := .history },
  { src := c5 "Sec_10D_Violation_Of_Regulations" [2], kind := .history }]

/-- A Sec 11A listed offense: Class C, each a separate offense, each day separate. -/
def off11 (id : String) (line : Nat) (act : String) (refs : List Ref := []) (issues : List Issue := []) : Norm :=
  { id := id, src := c5 s11A [1, line], kind := .penalty, who := .anyPerson, act := act,
    sanctions := [.offense (some .classC), .eachDaySeparate], refs := .state .LG "240.003" :: refs,
    model := [``Animals3.listedOffenses, ``Animals3.s11Grade, ``Animals3.maxCriminalTotal, ``Animals3.eleven_offenses],
    issues := issues }

def ch5sec11to14 : List Norm := [
  { id := "5B.11A.grade", src := c5 s11A [1], kind := .penalty,
    act := "an offense under Sec 11 is a Class C misdemeanor, as authorized by LG 240.003",
    sanctions := [.offense (some .classC)], refs := [.state .LG "240.003"], model := [``Animals3.s11Grade] },
  { id := "5B.11A.keeping", src := c5 s11A [1], kind := .penalty, who := .anyPerson,
    act := "keeping a dangerous wild animal or a wild animal in a location within the unincorporated area of Harris County subject to these regulations, including but not limited to an Exotic Animal Facility, whether or not the animal is registered",
    sanctions := [.offense (some .classC)], refs := [.state .LG "240.003"],
    issues := [.ambiguous "read literally, keeping a registered animal in compliance is itself a Class C misdemeanor; the clause may mean keeping in a location the regulations forbid",
               .dangling "\"Exotic Animal Facility\" is not defined"] },
  { id := "5B.11A.separate", src := c5 s11A [1], kind := .construction,
    act := "each of the listed acts is a separate offense, and each day a violation continues is a separate offense",
    model := [``Animals3.maxCriminalTotal] },
  off11 "5B.11A.1" 2 "failing to register an animal as required under these regulations" [.norm "5B.4D.certificate"],
  off11 "5B.11A.2" 3 "failing to keep an animal in a Primary Enclosure that complies with these regulations, including failure to comply with the minimum construction standards for a Primary Enclosure and failure to prevent the animal from escaping from it"
    [.norm "5B.8I.unlawful", .norm "5B.4E.secure"],
  { id := "5B.11A.2.nodefense", src := c5 s11A [3], kind := .construction,
    act := "it is not a defense to the Primary Enclosure offense that an unauthorized person released an animal from the Primary Enclosure",
    refs := [.norm "5B.11A.2"] },
  off11 "5B.11A.3" 4 "failing to allow HCPH VPH to inspect the Primary Enclosure in which an animal is kept" [.norm "5B.8K.inspect"],
  off11 "5B.11A.4" 5 "failing to maintain a Primary Enclosure in which an animal is kept clean and in a sanitary condition as required under Section 9"
    [.county 5 "Sec_8J_Sanitation"] [.dangling "cites Section 9; the sanitation requirement is Sec 8J"],
  off11 "5B.11A.5" 6 "failing to report the birth of young, and the disposition of the young, as provided by these regulations"
    [.norm "5B.4C.number", .norm "5B.4C.survivors"],
  off11 "5B.11A.6" 7 "making a material misrepresentation of any fact, including the intentional omission of material information, required to be provided to HCPH VPH under these regulations which, because of its nature, could hinder the effectiveness of these regulations to protect the health and safety of residents of Harris County",
  off11 "5B.11A.7" 8 "failing to display a certificate of registration or to clearly post a building or property where an animal registered under these regulations is kept with a sign to alert emergency personnel to the presence of the animal"
    [.norm "5B.7A.display", .norm "5B.7B.signs"],
  off11 "5B.11A.8" 9 "failing to furnish the Texas Department of Health with a copy of the certificate of registration" [.norm "5B.7C.file"],
  off11 "5B.11A.9" 10 "failing to report an attack by a dangerous wild animal or a wild animal as required by these regulations" [.norm "5B.10A.attack"],
  off11 "5B.11A.10" 11 "failing to report the escape of a dangerous wild animal or a wild animal as required by these regulations" [.norm "5B.10B.escape"],
  off11 "5B.11A.11" 12 "knowingly selling or transferring ownership of a dangerous wild animal or a wild animal to a person who does not have a certificate of registration for that animal",
  { id := "5B.11A.11.sale", lest := ["5B.11A.11", "5B.11C.injunction"], src := c5 s11A [12], kind := .prohibition, who := .anyPerson,
    act := "knowingly sell or transfer ownership of a dangerous wild animal or a wild animal to a person who does not have a certificate of registration for that animal as required by these regulations" },
  { id := "5B.11B.civil", src := c5 "Sec_11B_Civil_Penalty" [1], kind := .penalty, who := .anyPerson,
    act := "violating the registration requirement of these regulations",
    vals := [⟨"civil penalty for each animal with respect to which there is a violation, for each day", .between (usd 200) (usd 2000)⟩],
    sanctions := [.civilPenalty (.between (usd 200) (usd 2000)), .eachDaySeparate, .eachSeparate "animal with respect to which there is a violation"],
    refs := [.norm "5B.4D.certificate"],
    model := [``Animals3.civilRange, ``Animals3.civilMin, ``Animals3.civilMax, ``Animals3.civil_three_tigers, ``Animals3.civil_floor_le_ceiling] },
  { id := "5B.11C.injunction", src := c5 s11C [1], kind := .power, who := .countyAttorney,
    act := "file an action in a District Court to enjoin a violation or threatened violation of these regulations and to obtain injunctive relief as the facts may warrant, in addition or in the alternative to other remedies",
    cond := [.fact "upon receiving information from HCPH VPH that there is a threat of violation or that a violation is occurring"],
    sanctions := [.injunction] },
  { id := "5B.11C.placement", src := c5 s11C [1], kind := .power, who := .countyAttorney,
    act := "request an injunction requiring that the animal be placed at a facility approved by HCPH VPH until the owner is able to demonstrate that the return of the animal will not cause a threat to public health and safety",
    cond := [.fact "an immediate threat to public health and safety exists because of the failure to comply with minimum caging or sanitation requirements"],
    sanctions := [.injunction], model := [``Animals3.mayRequestPlacement] },
  -- Sec 12
  { id := "5B.12A.awa", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_12A_Animal_Welfare_Act" (lns 1 4), kind := .obligation, who := .role "owner of a dangerous wild animal",
    act := "for each dangerous wild animal, comply with all applicable standards of the Animal Welfare Act, its subsequent amendments and its regulations relating to facilities and operations; animal health and husbandry; and veterinary care",
    refs := [awa], model := [``Animals3.s12Ok], issues := [awaTypo] },
  { id := "5B.12B.log", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_12B_Written_Log" [1], kind := .obligation, who := .role "owner of a dangerous wild animal", whom := some vph,
    act := "maintain a separate written log for each dangerous wild animal documenting the animal's veterinary care and make the log available to HCPH VPH upon request",
    model := [``Animals3.LogEntry, ``Animals3.logOk, ``Animals3.s12Ok],
    issues := [.ambiguous "repeats Sec 8O's log duty for dangerous wild animals"] },
  { id := "5B.12B.contents", lest := ["5B.6B.revoke", "5B.11C.injunction"], src := c5 "Sec_12B_Written_Log" (lns 1 5), kind := .standard, who := .role "owner of a dangerous wild animal",
    act := "the log identifies the animal treated; provides the date of treatment; describes the type or nature of treatment; and provides the name of the attending veterinarian, if applicable",
    model := [``Animals3.logOk] },
  { id := "5B.12C.transport", lest := ["5B.11C.injunction"], src := c5 "Sec_12C_Transportation_Standards" [1], kind := .obligation,
    who := .anyOf [.role "owner of the dangerous wild animal", .role "designated carrier of the animal", .role "intermediate handler of the animal"],
    act := "when transporting a dangerous wild animal, comply with all transportation standards that apply to that animal under the Animal Welfare Act, its subsequent amendments or regulations adopted under it",
    refs := [awa], issues := [awaTypo, .typo "\"a designated carrier to intermediate handler\"; read \"or\""] },
  { id := "5B.12D.usda", src := c5 "Sec_12D_Exempt_Persons" [1], kind := .exemption,
    who := .role "person holding a Class \"A\" or \"B\" dealer's license or Class \"C\" exhibitor's license issued by the U.S. secretary of agriculture under the Animal Welfare Act",
    act := "is exempt from the requirements of Sec 12",
    cond := [.fact "the person is caring for, treating, or transporting an animal for which the person holds the license"],
    refs := [awa, .norm "5B.12A.awa", .norm "5B.12B.log", .norm "5B.12C.transport"],
    model := [``Animals3.usda_exempt, ``Animals3.s12Ok] },
  -- Sec 14
  { id := "5B.14.effective", src := c5 "Sec_14_Effective_Date" [1], kind := .effective,
    act := "these regulations become effective", timing := [.on (date 2011 1 30)], model := [``Animals3.effective] },
  -- Appendix A
  { id := "5B.A.animals", src := c5 appA (lns 1 12), kind := .definition, term := "Wild Animal (Appendix A animals)",
    act := "the following are found by Commissioners Court to be dangerous and in need of control in the unincorporated area of Harris County due to their size or nature, concerns of zoonotic disease transmission or other characteristics (determination made under LG ch. 240, specifically LG 240.002, and LG 240.001): apes; bears; cheetahs; cougars; elephants; hyenas; jaguars; leopards; lions; ocelots; rhinoceroses; tigers; wolves; binturongs; lesser pandas; bobcats; lynxes; servals; coyotes; jackals",
    refs := [.stateCh .LG "240", .state .LG "240.002", .state .LG "240.001", .norm "5B.3.wild"],
    model := [``Animals3.Species, ``Animals3.wildAppendixA, ``Animals3.regulated],
    issues := [.typo "the two-column list is run together (\"bearscheetahs\", \"cougarselephants\", ...), footnote markers are joined to words (\"Apes1\") and footnote 1 is printed on the \"jackals\" line"] },
  { id := "5B.A.fn1", src := c5 appA [12], kind := .construction,
    act := "baboons, chimpanzees, orangutans and gorillas are included within the \"dangerous wild animal\" definition of HS 822.101 and also in the class of non-human primates referred to in these regulations",
    refs := [.state .HS "822.101"] },
  { id := "5B.A.categories", src := c5 appA (lns 13 17), kind := .definition, term := "Wild Animal (Appendix A categories)",
    act := "the following categories of animals are found to be \"wild\": non-domestic canids, including hybrids; all non-domestic felids, including hybrids; non-domestic ungulates; non-human primates",
    model := [``Animals3.wildAppendixA] },
  { id := "5B.A.fn2", src := c5 appA [18], kind := .construction,
    act := "ungulates are hoofed animals; under these regulations llamas and camels are domesticated ungulates",
    model := [``Animals3.llamas_free] },
  { id := "5B.A.finding", src := c5 appA [20], kind := .purpose,
    act := "the identified wild animals and categories are found to be a potential threat to public health and safety because of the risk of serious traumatic injury and/or threat of disease transmission, including but not limited to rabies" },
  { id := "5B.A.regulate", src := c5 appA [20], kind := .power, who := .commissionersCourt,
    act := "to protect the health and safety of people in Harris County, the keeping of these wild animals shall be regulated by Commissioners Court as authorized under the laws of Texas and the United States" }]

def ch5sec11to14Asides : List Aside := [
  { src := c5 s11A [13], kind := .history },
  { src := c5 "Sec_11B_Civil_Penalty" [2], kind := .history },
  { src := c5 s11C [2], kind := .history },
  { src := c5 "Sec_12A_Animal_Welfare_Act" [5], kind := .history },
  { src := c5 "Sec_12B_Written_Log" [6], kind := .history },
  { src := c5 "Sec_12C_Transportation_Standards" [2], kind := .history },
  { src := c5 "Sec_12D_Exempt_Persons" [2], kind := .history },
  { src := c5 "Sec_14_Effective_Date" [2], kind := .history },
  { src := c5 appA [19], kind := .editorNote,
    gloss := "footnote 3: federal import restrictions on non-human primates since October 10, 1975 and the CDC's reasons; states no county rule",
    refs := [.ext "Public Health Service quarantine regulations", .ext "Department of Human Services Centers for Disease Control Advisory Memorandum No. 65, July 26, 1988"] },
  { src := c5 appA [21], kind := .history },
  { src := c5 appA [22], kind := .editorNote, refs := [.state .LG "240.002", .state .HS "822.101"] },
  { src := c5 appA [23], kind := .history }]

/-! ## Chapter 9, Subchapter 9A: alarm systems -/

def c9 (a : String) (l : List Nat) : Src := src 9 a l
def s91 : String := "Sec_1_Definitions"
def s93a : String := "Sec_3a_Information_Required_For_Application"
def s93d : String := "Sec_3d_Issuance_Of_Permit"
def s98 : String := "Sec_8_Duties_Of_Permit_Holder"

def alarmDetail : Party := .dept "Alarm Detail of the Harris County Sheriff's Office"
def holder : Party := .role "permit holder"
def applicant9 : Party := .role "applicant for an alarm permit"
def countyLEO : Party := .official "County law enforcement official"
def emsGap : Issue := .gap "\"EMS Alarm\" is listed as a feature but not defined in Sec 1"

/-- A 9A Sec 1 definition. -/
def d9 (id : String) (line : Nat) (term act : String) (refs : List Ref := [])
    (model : List Lean.Name := []) (issues : List Issue := []) : Norm :=
  { id := id, src := c9 s91 [line], kind := .definition, term := term, act := act,
    refs := refs, model := model, issues := issues }

def ch9sec1 : List Norm := [
  { id := "9A.1.intro", src := c9 s91 [1], kind := .construction,
    act := "the words, terms and phrases defined in Sec 1, when used in these Rules, have the meanings ascribed to them",
    except := [.fact "the context clearly indicates a different meaning"] },
  d9 "9A.1.administrator" 2 "Administrator" "the person designated by the Sheriff to supervise the Alarm Detail of the Harris County Sheriff's Office and to administer and enforce these Rules",
  d9 "9A.1.detail" 3 "Alarm Detail" "the administrative unit of the Harris County Sheriff's Office designated and authorized by the Sheriff to administer and enforce these Rules",
  d9 "9A.1.permit.alarm" 4 "Alarm Permit" "one of three types of official certificates issued by the Alarm Detail: a Security Alarm Permit, a Fire Alarm Permit, or a Security & Fire Alarm Permit"
    (model := [``Alarms.PermitKind]),
  d9 "9A.1.application" 5 "Alarm Permit Application" "an official form produced, disseminated, collected and maintained by the Alarm Detail which requires accurate and complete information as a condition for an applicant's valid alarm permit status in unincorporated Harris County",
  d9 "9A.1.site" 6 "Alarm Site" "the specific property (real or personal) or area of the premises on or within which an alarm system is installed or placed",
  d9 "9A.1.system" 7 "Alarm System" "an alarm signal device, burglar alarm, hold-up alarm, heat or motion sensor, or other mechanical or electronic device used to prevent or detect burglary, theft, pilferage or other potential threats to persons or property; to prevent or detect intrusion; or primarily to detect and summon aid for other emergencies",
  { id := "9A.1.system.items", src := c9 s91 [8, 9, 10], kind := .definition, term := "Alarm System (uses)",
    act := "the three uses that make a device an alarm system: (1) to prevent or detect burglary, theft, pilferage or other potential threats to persons or property; (2) to prevent or detect intrusion; (3) primarily to detect and summon aid for other emergencies",
    refs := [.norm "9A.1.system"] },
  { id := "9A.1.scope.health", src := c9 s91 [11, 12], kind := .scope,
    act := "these Rules do not apply to alarm systems installed on the premises of health care facilities licensed by the Texas Department of Health",
    model := [``Alarms.rulesApply, ``Alarms.health_care_exemption_wider, ``Alarms.out_of_scope_needs_nothing],
    issues := [.conflict (.state .LG "233.093") "LG 233.093(b)(1) exempts only emergency response systems managed by licensed health care facilities; Sec 1 exempts every alarm system on their premises (Alarms.health_care_exemption_wider)",
               .ambiguous "the scope exclusion is printed inside the definition of \"Alarm System\""] },
  { id := "9A.1.scope.other", src := c9 s91 [11, 13], kind := .scope,
    act := "these Rules do not apply to alarm systems installed on a motor vehicle, on premises occupied by the United States, the State of Texas or Harris County, or on premises located in an incorporated area within Harris County",
    model := [``Alarms.rulesApply, ``Alarms.out_of_scope_needs_nothing, ``BuildingsIntrusion.county_building_outside_ch9] },
  d9 "9A.1.business" 14 "Alarm System Business" "any person who sells, leases, installs, services, repairs, alters, modifies, monitors, or responds to alarm systems as a livelihood",
  d9 "9A.1.feature" 15 "Alarm System Feature(s)" "the individual type(s) of automated detector(s) with which an alarm system is equipped",
  { id := "9A.1.feature.permitted", src := c9 s91 [15], kind := .construction,
    act := "an alarm system feature is validly permitted only to the extent that it is identified by an applicant on the alarm application submitted to, and on file with, the Alarm Detail",
    model := [``Alarms.Permit.permits, ``Alarms.undisclosed_never_permitted] },
  d9 "9A.1.applicant" 16 "Applicant" "the person, or any agent or employee acting on behalf of such person, for whom an alarm permit is sought",
  d9 "9A.1.dialer" 17 "Automatic Dialing Device" "any device connected to an alarm system which automatically sends a pre-recorded message or coded signal to a pre-determined location indicating activation of the alarm system",
  d9 "9A.1.burglary" 18 "Burglary Alarm" "any alarm system intended to prevent or detect an unauthorized entry or attempt thereof into the alarm site"
    (model := [``Alarms.Feature]),
  d9 "9A.1.central" 19 "Central Station" "an alarm system business which monitors or intercepts signals indicating the activation of an alarm system and which relays this information by live voice to a Harris County law enforcement agency or to a fire department",
  d9 "9A.1.leo" 20 "County Law Enforcement Official" "any certified Texas peace officer who holds a valid commission from the Sheriff, a Harris County Constable, or the Harris County Fire Marshal's Office",
  d9 "9A.1.disconnect" 21 "Disconnect or Deactivate" "when used in regard to an alarm system, to render it disabled so as not to send a signal to an alarm system business nor to sound an audible alarm",
  d9 "9A.1.false" 22 "False Alarm" "an alarm signal received by a law enforcement official that is later determined not to involve a criminal offense, attempted criminal offense, fire, or other emergency"
    (model := [``Alarms.Activation]),
  d9 "9A.1.fire" 23 "Fire Alarm" "any alarm system intended to detect or give notice of fire or smoke" (model := [``Alarms.Feature]),
  d9 "9A.1.permit.fire" 24 "Fire Alarm Permit" "a Permit issued to a person by the Alarm Detail pursuant to the Rules Governing the Operation and Regulation of Alarm Systems in Harris County, Texas, authorizing that person to use the fire and smoke features of an alarm system at a specific site, but not the features at that site that relate to other emergencies"
    (model := [``Alarms.PermitKind.covers, ``Alarms.kinds_partition]),
  d9 "9A.1.firedept" 25 "Fire Department" "a volunteer fire department or any department of a local government whose personnel are either paid or voluntary, and whose purpose is preventing and putting out fires",
  d9 "9A.1.marshal" 26 "Fire Marshal" "the Fire Marshal of Harris County and employees of the Fire Marshal's Office assigned or authorized by the Fire Marshal and the Sheriff or his designee to perform duties prescribed by these rules",
  d9 "9A.1.marshaloffice" 27 "Fire Marshal's Office" "the Harris County Fire Marshal's Office, a departmental, law enforcement unit of Harris County, Texas",
  d9 "9A.1.holdup" 28 "Hold-up Alarm" "any alarm system which, when activated by human action, gives notification of a robbery or attempt thereof"
    (model := [``Alarms.Feature]),
  d9 "9A.1.local" 29 "Local Alarm" "any alarm system emitting audible and/or visual signals located at the alarm site which, when activated, causes notification to be made indirectly to the appropriate Harris County law enforcement agency or fire department",
  d9 "9A.1.panic" 30 "Panic Alarm" "any alarm system which, when activated by human action, gives notification of, or summons a law enforcement agency for any life-threatening reason"
    (model := [``Alarms.Feature]),
  d9 "9A.1.permit" 31 "Permit" "a certificate issued by the Alarm Detail authorizing a person to use an alarm system intended to directly or indirectly summon law enforcement, a fire department, or other public emergency service entity to the alarm site designated on the permit, in regard to the particular functions of the alarm system to which the Permit applies",
  { id := "9A.1.permit.valid", src := c9 s91 [31], kind := .validity,
    act := "a permit is valid for 12 months from the date of issuance", timing := [.lasting (qty 12 .month)],
    model := [``Alarms.lastDayOfTwelveMonths, ``Alarms.twelfth_month_readings],
    issues := [.conflict (.county 9 "Sec_5a_Twelve_Month_Terms" [1]) "Sec 5a ends the term on \"the last day of the twelfth month\", which is exactly 12 months from issuance only for a permit issued on the first of a month"] },
  d9 "9A.1.holder" 32 "Permit Holder" "the person to whom an alarm system permit is issued",
  d9 "9A.1.person" 33 "Person" "includes an individual, corporation, partnership, association, organization, or a similar entity"
    (refs := [c1 [34]]),
  d9 "9A.1.permit.security" 34 "Security Alarm Permit" "a Permit issued to a person by the Alarm Detail pursuant to the Rules Governing the Operation and Regulation of Alarm Systems in Harris County, Texas, authorizing that person to use features of an alarm system at a specific site other than features that relate to the detection of fire or smoke"
    (model := [``Alarms.PermitKind.covers]),
  d9 "9A.1.permit.both" 35 "Security & Fire Alarm Permit" "a Permit issued to a person by the Alarm Detail pursuant to the Rules Governing the Operation and Regulation of Alarm Systems in Harris County, Texas, authorizing that person to use an alarm system at a particular site including both the detection of fire and smoke and features for the detection of other emergencies"
    (model := [``Alarms.PermitKind.covers]),
  d9 "9A.1.sheriff" 36 "Sheriff" "the Sheriff of Harris County and employees of the Sheriff's Office assigned by the Sheriff or his designee to perform the duties prescribed by these Rules"
    (refs := [c1 [43]]),
  d9 "9A.1.sheriffoffice" 37 "Sheriff's Office" "the Harris County Sheriff's Office, a departmental unit of Harris County, Texas",
  d9 "9A.1.silent" 38 "Silent Alarm" "any alarm system not emitting audible or visual signals located at the alarm site which, when activated, causes notification to a central station",
  { id := "9A.1.shutoff", src := c9 s91 [39], kind := .definition, term := "Thirty-minute Shutoff",
    act := "an automatic device associated with a local alarm system which automatically causes the audible and/or visual indication of the local alarm to shut off and discontinue the emission of a signal after a period not to exceed 30 minutes of continuous operation",
    vals := [⟨"continuous operation before shutoff", .le (qty 30 .minute)⟩], model := [``Alarms.shutoffMinutes] },
  d9 "9A.1.variable" 40 "Variable Tone Audible Device" "any audible device capable of emitting sound similar to an emergency vehicle siren or civil defense warning system; does not include an audible device that emits a steady tone and/or a steady tone which turns on and off, or the sound of a bell"]

def s92a : String := "Sec_2a_Permit_Required"

def ch9sec2to3 : List Norm := [
  { id := "9A.2a.permit", src := c9 s92a [1], kind := .prohibition, who := .anyPerson,
    act := "operate, cause to be operated, or allow the operation of an alarm system, or otherwise use an alarm system, in unincorporated Harris County without a valid and unrevoked Permit under these regulations for that use of the alarm system, including each alarm system feature with which it is equipped",
    except := [.ref (.ext "law otherwise allowing the use (\"Unless otherwise allowed by law\")")],
    model := [``Alarms.mayOperate, ``Alarms.no_permit_no_operation, ``Alarms.Permit.permits] },
  { id := "9A.2b.business", src := c9 "Sec_2b_Premises" [1], kind := .scope, who := .role "alarm system business",
    act := "Sec 2 does not apply to an alarm system business which monitors and services alarm systems installed on premises belonging to a person other than the alarm system business",
    model := [``Alarms2.sec2Applies],
    issues := [.ambiguous "\"This section\" in a provision printed as Sec 2b: read as all of Sec 2 (2a-2H)"] },
  { id := "9A.2c.possession", src := c9 "Sec_2c_Ownership_Or_Possession_Of_Premises" [1], kind := .eligibility, who := applicant9,
    act := "requirement for a permit", cond := [.fact "the applicant has legal right of ownership or possession of the premises which is to be the alarm site as set forth on the application"],
    model := [``Alarms2.Application.ownsOrPossesses, ``Alarms2.no_permit_without_possession] },
  { id := "9A.2d.site", src := c9 "Sec_2d_Permits_Not_Transferable" [1], kind := .construction,
    act := "each permit issued by the Alarm Detail is valid only for the alarm site permitted and is not transferable to another person or other alarm site",
    model := [``Alarms2.permitValidFor, ``Alarms2.not_transferable] },
  { id := "9A.2e.onepermit", src := c9 "Sec_2e_One_Permit_For_Each_Site" [1], kind := .construction,
    act := "only one valid permit issued by the Alarm Detail is required for each alarm site",
    cond := [.fact "the alarm site is defined by one physical address",
             .fact "the alarm application on file with the Alarm Detail accurately indicates all operational alarm system features of the permitted system (i.e., Burglary Alarm, Fire Alarm, EMS Alarm, Panic Alarm, and Robbery/Hold-up Alarm)"],
    model := [``Alarms.apartmentPermitsNeeded, ``Alarms.Feature], issues := [emsGap] },
  { id := "9A.2f.undisclosed", src := c9 "Sec_2f_Undisclosed_Alarm_Features" [1], kind := .construction, who := holder,
    act := "false alarms originating from alarm system features not indicated in the permit holder's application on file with the Alarm Detail constitute the absence of a valid alarm permit as to that feature, subjecting the permit holder to the penalties provided by these regulations",
    model := [``Alarms.undisclosed_never_permitted, ``Alarms.undisclosed_true_alarm_readings_differ],
    issues := [.ambiguous "only false alarms are named; whether a genuine alarm from an undisclosed feature is also unpermitted is not said (Sec 18(2) charges for any activation)"] },
  { id := "9A.2G.policies", src := c9 "Sec_2G_Response_By_Law_Enforcement" [1], kind := .construction, who := countyLEO,
    act := "a response made by a County law enforcement official is subject to any applicable policies and procedures of that official's agency governing responses",
    issues := [.typo "printed \"of that County Law Enforcement Official's governing responses\": a noun (agency) is missing"] },
  { id := "9A.2H.nocontract", src := c9 "Sec_2H_No_Contractual_Duty" [1], kind := .construction,
    act := "the issuance of any Alarm Permit does not create a contract, express or implied, nor a duty or guarantee of response from the Sheriff, the Harris County Sheriff's Office, Harris County, or any other agency of Harris County",
    model := [``Alarms2.permitCreatesDutyToRespond] },
  { id := "9A.2H.nofinding", src := c9 "Sec_2H_No_Contractual_Duty" [1], kind := .construction,
    act := "issuance of a permit is not a determination that the alarm system is suitable for any purpose or that it meets requirements of any regulations or laws of Harris County or any other governmental entity",
    model := [``Alarms2.permitCertifiesSystem],
    issues := [.ambiguous "the sentence says \"the Fire Alarm System\" though the paragraph concerns any Alarm Permit"] },
  -- Sec 3a
  { id := "9A.3a.submit", src := c9 s93a [1], kind := .procedure, who := applicant9, whom := some alarmDetail,
    act := "submit an application for a permit authorizing the operation of an alarm system to the Alarm Detail on an Alarm Permit Application created by the Alarm Detail" },
  { id := "9A.3a.contents", src := c9 s93a (lns 1 7), kind := .obligation, who := applicant9,
    act := "set forth on the application: the name, mailing address, e-mail address, telephone numbers and Texas driver's license number, D.P.S. identification number or other identification approved by the Alarm Detail Administrator of the applicant, or of the intended permit holder if other than the applicant; the street address of the alarm site, including suite or apartment number; any business or assumed name used for the alarm site; the name, address, e-mail address and telephone number of the property owner if other than the intended permit holder; the types of alarm system features operating at the site (i.e. Burglary, Fire, EMS, Panic, Robbery/Hold-up Alarm); the name of the alarm system business that installed or will install the system and of the central station/monitoring company (if different), and the numbers of current licenses issued to such business by the Texas Board of Private Investigators and Private Security Agencies, and the State Fire Marshal's Office if the system has fire alarm features",
    refs := [.ext "licenses of the Texas Board of Private Investigators and Private Security Agencies and the State Fire Marshal's Office"],
    model := [``Alarms.Feature], issues := [emsGap] },
  { id := "9A.3a.responders", src := c9 s93a (lns 8 11), kind := .obligation, who := applicant9,
    act := "set forth the names and local telephone numbers of two persons other than the permit holder, or the name and local telephone number of an alarm system business, who can receive notification; come to the alarm site within one hour after a request from a County law enforcement official, or immediately upon the request advise the official of the estimated time the permit holder will arrive; and grant access to the alarm site and deactivate the alarm system if necessary",
    vals := [⟨"time to come to the alarm site after a request", .le (qty 1 .hour)⟩, ⟨"persons named (or one alarm system business)", .eq (qty 2 .count)⟩],
    model := [``Alarms.responseMinutes3a, ``Alarms.response_hour_consistent, ``Alarms2.respondersOk] },
  { id := "9A.3a.documents", src := c9 s93a (lns 12 16), kind := .obligation, who := applicant9,
    act := "attach to the application a copy of the applicable document: the assumed name registration if the site will be operated under an assumed name; the partnership registration, if any, with the names and addresses of the general managing partner and all other general partners if the holder is to be a partnership; if a corporation, the corporate charter with the names and addresses of all officers and the registered agent; the Secretary of State's certificate of authorization to do business if the holder is to be an out-of-state corporation",
    issues := [.typo "line 13 reads \"The assumed name on the registration\"; read as the assumed-name registration"] },
  { id := "9A.3a.conditions", src := c9 s93a [17], kind := .obligation, who := applicant9,
    act := "attach a written representation that there are no dangerous or special conditions present at the alarm site, or, if there are, a separate and detailed statement of their nature" },
  { id := "9A.3a.paid", src := c9 s93a [18], kind := .obligation, who := applicant9,
    act := "attach a written representation that all outstanding fees, fines, charges, costs and/or court judgments of a court of competent jurisdiction relating to these Rules and owed to Harris County by the applicant or intended permit holder have been paid or satisfied" },
  -- Sec 3b
  { id := "9A.3b.sign", src := c9 "Sec_3b_Signature_And_Affirmations" [1], kind := .obligation, who := .role "person making the application",
    act := "sign the application, acknowledging that the person has read it, affirming the correctness and accuracy of the information, authorizing release of the required information to the Sheriff or his designees, and, if the person will not be the permit holder, certifying that the person is authorized to act for the intended permit holder",
    model := [``Alarms2.signatureOk, ``Alarms2.Application.signerIsHolderOrAuthorized] },
  { id := "9A.3b.electronic", src := c9 "Sec_3b_Signature_And_Affirmations" [2], kind := .construction,
    act := "if the application is submitted electronically using the Alarm Permit Application on the Alarm Detail's website, the electronic submission serves as the applicant's signature acknowledging the criteria of Section 3(b)",
    refs := [.county 9 "Sec_3b_Signature_And_Affirmations" [1]], model := [``Alarms2.signatureOk] },
  -- Sec 3c
  { id := "9A.3c.form", src := c9 "Sec_3c_Fees_And_Conditions" [1], kind := .obligation, who := .inferred alarmDetail,
    act := "the application lists the permit fees, the conditions for revocation of the permit and the response fees, and includes by reference these Rules (the Revised Rules Governing the Regulation of Alarm Systems within Harris County, Texas) and any amendments",
    model := [``Alarms2.FormContents, ``Alarms2.formComplete],
    issues := [.gap "passive: the application form is the Alarm Detail's (Sec 3a), so the Alarm Detail is read as bound",
               .ambiguous "Sec 1 names the rules \"Rules Governing the Operation and Regulation of Alarm Systems in Harris County, Texas\"; Sec 3c \"Revised Rules Governing the Regulation of Alarm Systems within Harris County, Texas\""] },
  -- Sec 3d
  { id := "9A.3d.issue", src := c9 s93d (lns 1 5), kind := .obligation, who := .sheriff, whom := some applicant9,
    act := "issue a permit upon submission of an application and payment of the permit fee in accordance with these Rules",
    except := [.fact "the Sheriff finds that any statement in the application was incomplete, misleading or false",
               .fact "the applicant or intended permit holder has not paid all outstanding fees, fines, charges, costs and/or court judgments relating to these Rules and owed to Harris County",
               .fact "the alarm site was previously not permitted while under the control of the applicant or intended permit holder, and outstanding fines, fees, charges, costs and/or court judgments are still owed to Harris County by them",
               .fact "the alarm site has had a history of excessive false alarms because of an unreliable alarm system"],
    model := [``Alarms2.shallIssue, ``Alarms2.refusalGround, ``Alarms2.ground3, ``Alarms2.issue_unless_grounds, ``Alarms2.ground3_subsumed_by_ground2],
    issues := [.ambiguous "ground (3) requires money still owed, which ground (2) already covers, so (3) adds nothing (Alarms2.ground3_subsumed_by_ground2)"] },
  { id := "9A.3d.reliability", src := c9 s93d [5], kind := .power, who := .sheriff,
    act := "establish reasonable standards for determining reliability or unreliability of alarm systems as a Sheriff's Office policy",
    model := [``Alarms2.Application.unreliable] },
  -- Sec 3e
  { id := "9A.3e.notice", hence := ["9A.3e.reapply"], src := c9 "Sec_3e_Denial_Of_Permit" [1], kind := .obligation, who := .sheriff, whom := some applicant9,
    act := "cause a notice of denial to be mailed or e-mailed to the applicant or intended permit holder at the address set out in the application, and furnish a copy to be retained by the Alarm Detail",
    cond := [.fact "the Sheriff denies the application for a permit"],
    model := [``Alarms2.DenialNotice, ``Alarms2.denialNoticeOk] },
  { id := "9A.3e.content", src := c9 "Sec_3e_Denial_Of_Permit" [1], kind := .standard, who := .sheriff,
    act := "the notice of denial states the basis for the denial and informs the applicant or intended permit holder that they may reapply upon resolution or correction of the condition(s) that caused the denial",
    model := [``Alarms2.denialNoticeOk] },
  { id := "9A.3e.reapply", src := c9 "Sec_3e_Denial_Of_Permit" [1], kind := .permission, who := applicant9,
    act := "reapply for a permit upon resolution or correction of the condition(s) that caused the denial",
    model := [``Alarms2.mayReapply] },
  -- Sec 3f
  { id := "9A.3f.block", src := c9 "Sec_3f_Rules_For_Block_Permitting" [1], kind := .power, who := .sheriff,
    act := "establish written rules and policies to govern block permitting by alarm system businesses",
    model := [``Alarms2.blockPermitFiledByBusiness] }]

def s94 : String := "Sec_4_Alarm_Systems_In_Apartment_Complexes"
def s94a : String := "Sec_4a_Apartment_Units"
def s94b : String := "Sec_4b_Tenants"
def s94c : String := "Sec_4c_Owners_And_Property_Managers"
def s95a : String := "Sec_5a_Twelve_Month_Terms"
def s95c : String := "Sec_5c_Notice_Of_Expiration_Date"
def s95d : String := "Sec_5d_Renewal_Application"
def s95g : String := "Sec_5g_Renew_Before_Expiration"

def ch9sec4to9 : List Norm := [
  { id := "9A.4a.unit", src := c9 s94a [1], kind := .construction,
    act := "each residential unit or apartment in a multi-unit housing complex which has an alarm system is a separate alarm site",
    model := [``Alarms.apartmentPermitsNeeded, ``Alarms.apartment_permits_additive] },
  { id := "9A.4b.permit", src := c9 s94b [1], kind := .obligation, who := .role "tenant of an apartment with an alarm system",
    act := "obtain a Permit under these regulations before operating or causing the operation of an alarm system or otherwise using the alarm system in the tenant's residential unit",
    model := [``Alarms2.tenantMayOperate] },
  { id := "9A.4b.representative", src := c9 s94b [1], kind := .obligation, who := .role "tenant of an apartment with an alarm system",
    act := "provide the name of a representative of the apartment owner or property manager who can grant access to the apartment alarm site",
    model := [``Alarms2.tenantMayOperate, ``Alarms2.tenant_needs_representative] },
  { id := "9A.4c.common", src := c9 s94c [1], kind := .obligation, who := .anyOf [.role "owner of an apartment complex", .role "property manager of an apartment complex"],
    act := "obtain a separate permit for any alarm system operated in offices or common areas of the apartment complex, each of which is a separate alarm site",
    model := [``Alarms.apartmentPermitsNeeded, ``Alarms.apartment_permits_additive] },
  -- Sec 5a
  { id := "9A.5a.term", src := c9 s95a [1], kind := .validity,
    act := "each new or renewal permit is valid for a 12 month term from the date of issuance as stated on the permit, and expires on the last day of the twelfth month",
    timing := [.lasting (qty 12 .month)],
    model := [``Alarms.expiryA, ``Alarms.expiryB, ``Alarms.twelfth_month_readings],
    issues := [.ambiguous "\"the twelfth month\" may count the month of issuance as the first (expiry on the last day of the eleventh following month) or not; either way the term is exactly 12 months only for a permit issued on the 1st (Alarms.twelfth_month_readings)"] },
  { id := "9A.5a.renewal", src := c9 s95a [1], kind := .construction,
    act := "each renewal permit term begins on the first day of the month following expiration",
    model := [``Alarms.renewalStart, ``Alarms.renewal_terms_are_whole_months] },
  -- Sec 5b
  { id := "9A.5b.notify", src := c9 "Sec_5b_Transfer_Or_Relinquisment" [1], kind := .obligation,
    who := .anyOf [holder, .role "permit holder's representative", .agentOf holder, .role "permit holder's employee"], whom := some alarmDetail,
    act := "notify the Alarm Detail in writing by mail or e-mail in advance of a transfer or relinquishment of control of the alarm site before the expiration of the 12 month permit term",
    timing := [.priorTo "the transfer or relinquishment of control of the alarm site"],
    model := [``Alarms2.transferNoticeOk, ``Alarms2.same_day_notice_late] },
  { id := "9A.5b.expire", src := c9 "Sec_5b_Transfer_Or_Relinquisment" [1], kind := .construction,
    act := "the permit expires on the date of the transfer or relinquishment of control of the alarm site, rendering the alarm system unpermitted until a new permit is obtained by the party to whom control was transferred or relinquished",
    model := [``Alarms2.permitExpiry, ``Alarms2.transfer_ends_early] },
  -- Sec 5c
  { id := "9A.5c.notice", src := c9 s95c [1], kind := .obligation, who := .sheriff, whom := some holder,
    act := "attempt to give the permit holder notice of the expiration date of the permit and the need for timely renewal",
    timing := [.before (qty 30 .day) "the expiration date of the permit"],
    model := [``Alarms.expirationNoticeDays] },
  { id := "9A.5c.noexcuse", src := c9 s95c [1], kind := .construction, who := holder,
    act := "the notice, or lack of it for whatever reason, does not relieve the permit holder of the duty to renew the permit" },
  { id := "9A.5c.content", src := c9 s95c [1], kind := .standard, who := .sheriff,
    act := "the notice includes a statement that renewal is mandatory, the date the permit expires, instructions on how to renew, the amount of the permit renewal fee, and that if not renewed prior to its expiration the permit shall be revoked",
    issues := [.ambiguous "the notice says an unrenewed permit \"shall be revoked\"; Sec 5a has the permit simply expire at the end of its term"] },
  -- Sec 5d
  { id := "9A.5d.renew", hence := ["9A.5e.unpaid"], src := c9 s95d [1], kind := .deadline, who := holder, whom := some alarmDetail,
    act := "submit to the Alarm Detail a renewal permit application, as promulgated by the Alarm Detail, along with the applicable renewal fee",
    timing := [.anyOf [.priorTo "the expiration of the permit term", .during "the day the permit term expires"]],
    model := [``Alarms2.timely5d, ``Alarms2.renewal_on_expiry_day],
    issues := [.conflict (.county 9 s95g [1]) "Sec 5g requires filing \"prior to the expiration date\": filing on the expiration day is timely under 5d and late under 5g"] },
  -- Sec 5e
  { id := "9A.5e.unpaid", src := c9 "Sec_5e_No_Unpaid_Fees" [1], kind := .obligation, who := .sheriff,
    act := "upon application for a renewal permit, satisfy himself that no fees, fines, charges, costs and/or court judgments are owed to Harris County by the permit holder",
    model := [``Alarms2.mayRenew, ``Alarms2.debt_blocks_renewal],
    issues := [.gap "what follows if money is owed is not stated (Sec 3d grounds apply to new permits)"] },
  -- Sec 5f
  { id := "9A.5f.reinstate", src := c9 "Sec_5f_Reinstatement" [1], kind := .power, who := .sheriff, whom := some holder,
    act := "allow a permit to be renewed in accordance with reinstatement renewal policies",
    cond := [.fact "the permit is not timely renewed after having been revoked pursuant to these Rules"],
    vals := [⟨"reinstatement renewal policies", .eq (.param "reinstatement renewal policies" .sheriff)⟩],
    model := [``Alarms2.lateRenewalAfterRevocation],
    issues := [.ambiguous "\"not timely renewed after having been revoked\": whether revocation for non-renewal, or a late renewal after any revocation, is meant"] },
  -- Sec 5g
  { id := "9A.5g.prior", hence := ["9A.5e.unpaid"], src := c9 s95g [1], kind := .deadline, who := holder,
    act := "file an accurate and complete permit renewal application",
    timing := [.priorTo "the expiration date of the permit"],
    model := [``Alarms2.timely5g, ``Alarms2.renewal_on_expiry_day],
    issues := [.conflict (.county 9 s95d [1]) "Sec 5d allows renewal \"on or before the expiration\""] },
  { id := "9A.5g.filed", src := c9 s95g [1], kind := .construction,
    act := "the renewal application is considered timely filed on the date the completed and certified application and permit fee are received at the office of the Alarm Detail",
    model := [``Alarms2.timely5g] },
  -- Sec 6
  { id := "9A.6a.new", src := c9 "6a_New_Permits" [1], kind := .fee, who := applicant9,
    act := "pay the fee for a new permit for residential and nonresidential alarm sites, issued for one permit term",
    vals := [⟨"new permit fee (one permit term)", .eq (usd 35)⟩],
    model := [``Alarms.newPermitFee, ``Alarms.newFee, ``Alarms.fee_order] },
  { id := "9A.6a.renewal", src := c9 "6a_New_Permits" [1], kind := .fee, who := holder,
    act := "pay the fee for renewal of a permit for residential and nonresidential alarm sites for each renewal term",
    vals := [⟨"renewal fee", .eq (.per (usd 10) (.item "renewal term"))⟩],
    model := [``Alarms.renewalFeePerTerm, ``Alarms.renewalFee] },
  { id := "9A.6a.multi", src := c9 "6a_New_Permits" [1], kind := .power, who := alarmDetail,
    act := "issue renewal permits for one or more renewal terms", model := [``Alarms.renewalFee] },
  { id := "9A.6a.reinstate", src := c9 "6a_New_Permits" [1], kind := .fee, who := holder,
    act := "pay the fee for the reinstatement renewal of a permit for residential and nonresidential alarm sites",
    vals := [⟨"reinstatement renewal fee", .eq (usd 50)⟩],
    model := [``Alarms.reinstatementFee, ``Alarms.reinstateFee, ``Alarms.fee_order] },
  { id := "9A.6b.senior", src := c9 "6b_Exemption" [1], kind := .exemption, who := .role "permit holder of a residential alarm site",
    act := "permit fees for residential alarm sites are not required of permit holders who are at least 65 years of age",
    cond := [.cmp "age of the permit holder" (.ge (qty 65 .year))],
    refs := [.norm "9A.6a.new", .norm "9A.6a.renewal"],
    model := [``Alarms.seniorExempt, ``Alarms.seniorExemptCoversReinstatement, ``Alarms.senior_residential_pays_nothing],
    issues := [.ambiguous "whether the reinstatement renewal fee is a \"permit fee\" covered by the exemption is not said"] },
  { id := "9A.6c.norefund", src := c9 "6c_No_Refunds" [1], kind := .prohibition, who := .inferred .county,
    act := "make a refund of a fee paid pursuant to these Rules",
    model := [``Alarms2.refund, ``Alarms2.no_refund],
    issues := [.gap "passive (\"No refund ... shall be made\"): the County is read as the party bound"] },
  -- Sec 7
  { id := "9A.7a.amend", lest := ["9A.7a.penalty"], src := c9 "7a_New_Information" [1], kind := .deadline, who := holder, whom := some alarmDetail,
    act := "amend any information contained in or attached to the permit application that has changed or is out of date, and file the amendment with the Alarm Detail, including the addition or reduction of any alarm system features and the addition of any separate alarm system at the alarm site",
    timing := [.within (qty 30 .day) "the information changed or became out of date"],
    model := [``Alarms.amendDays],
    issues := [.typo "\"...that has changed or is out of date and filed with the Alarm Detail within 30 days\" is garbled; read as a duty to amend and file within 30 days"] },
  { id := "9A.7a.penalty", src := c9 "7a_New_Information" [1], kind := .penalty, who := holder,
    act := "failure to provide and/or update information contained in or attached to the permit application on file with the Alarm Detail",
    sanctions := [.discretionary (.fine .positive), .discretionary (.administrative "fees"), .discretionary .revokePermit],
    issues := [.gap "the sanction points to \"the alarm permit requirements of any Section herein\" without naming one; the amounts are not stated"] },
  { id := "9A.7b.replace", lest := ["9A.7a.penalty"], src := c9 "7b_Persons_Named_In_Application" [1], kind := .obligation, who := holder, whom := some alarmDetail,
    act := "file an amendment to the permit application listing a person or company able and willing to perform the duties of Secs 8 and 9, so that at all times the application on file with the Sheriff's Alarm Detail designates at least two persons or an alarm system business able and willing to perform them",
    cond := [.fact "a person listed on the application or an amendment is unable or unwilling to perform the duties of Secs 8 and 9"],
    vals := [⟨"persons designated at all times (or one alarm system business)", .ge (qty 2 .count)⟩],
    refs := [.county 9 s98, .county 9 "Sec_9_Duty_Of_Permit_Holder_To_Provide_Access_And_Assistance"],
    model := [``Alarms2.respondersOk, ``Alarms2.one_person_never_enough] },
  -- Sec 8
  { id := "9A.8.1.responders", src := c9 s98 (lns 1 5), kind := .obligation, who := holder,
    act := "as a condition of a valid permit, ensure that he or any person listed with the Alarm Detail under Secs 3 and 7 is willing and able to receive notification at any time; come to the alarm site within one hour after receiving a request from a County law enforcement official, or immediately upon receipt of the request advise the official of the estimated time the permit holder will arrive; and grant access to the alarm site and deactivate the alarm system if necessary",
    vals := [⟨"time to come to the alarm site after a request", .le (qty 1 .hour)⟩],
    refs := [.county 9 s93a, .county 9 "7b_Persons_Named_In_Application"],
    model := [``Alarms.responseMinutes8, ``Alarms.response_hour_consistent, ``Alarms2.respondersOk],
    issues := [.differs (.county 9 s93a [10]) "D118" "Sec 8 joins the three duties with \"and\" (all required of each listed person); Sec 3a(7) lists them as what the named persons can do"] },
  { id := "9A.8.2.residential", src := c9 s98 [1, 6], kind := .obligation, who := .role "residential permit holder", whom := some countyLEO,
    act := "keep the permit at the alarm site and produce it for inspection upon request of any County law enforcement official" },
  { id := "9A.8.2.nonresidential", src := c9 s98 [1, 6], kind := .obligation, who := .role "nonresidential permit holder",
    act := "post the permit in a conspicuous place that is in public view" },
  { id := "9A.8.3.pay", src := c9 s98 [1, 7], kind := .deadline, who := holder, whom := some .county,
    act := "pay all fines, fees, charges and costs associated with the permit and operation of the alarm system",
    timing := [.within (qty 45 .day) "assessment"],
    except := [.fact "as may be otherwise ordered by a court of competent jurisdiction"],
    model := [``Alarms.paymentDaysFromAssessment, ``Alarms.s8Breached, ``Alarms.s8_breach_before_s14a2_clock],
    issues := [.conflict (.county 9 "Sec_14a_Reasons_For_Revocation" [3]) "Sec 14a(2) counts the 45 days from the Sheriff's notice, Sec 8(3) from assessment"] },
  { id := "9A.8.3.more", src := c9 s98 [7], kind := .construction,
    act := "during the 45-day payment period additional fines and fees associated with continued operation of the alarm system may be assessed under these Rules" },
  { id := "9A.8.4.maintain", src := c9 s98 [1, 8], kind := .obligation, who := holder,
    act := "maintain the alarm system in proper working order to prevent activation of the alarm system as a false alarm" },
  { id := "9A.8.5.train", src := c9 s98 [1, 9], kind := .obligation, who := holder,
    act := "ensure that all persons authorized to activate or deactivate the alarm system are trained in its proper operation" },
  { id := "9A.8.6.liable", src := c9 s98 [1, 10], kind := .liability, who := holder,
    act := "is responsible and liable for all fines, fees, costs and charges associated with these Rules, the permit, operation of the alarm system, and false alarms",
    sanctions := [.liability "all fines, fees, costs and charges associated with these Rules, the permit, operation of the alarm system, and false alarms"] },
  -- Sec 9
  { id := "9A.9.respond", src := c9 "Sec_9_Duty_Of_Permit_Holder_To_Provide_Access_And_Assistance" [1], kind := .deadline,
    who := .anyOf [holder, .agentOf holder], whom := some countyLEO,
    act := "come to the alarm site to provide any necessary access or assistance, or immediately upon receipt of the request advise the official of the estimated time of arrival at the alarm site",
    cond := [.fact "receipt of notification from a County law enforcement official that an alarm system has been activated"],
    timing := [.within (qty 1 .hour) "receiving a request from a County law enforcement official to come"],
    model := [``Alarms.responseMinutes9, ``Alarms.response_hour_consistent] }]

def ch9Asides : List Aside := [
  { src := c9 s91 [41], kind := .history },
  { src := c9 s92a [2], kind := .history },
  { src := c9 "Sec_2b_Premises" [2], kind := .history },
  { src := c9 "Sec_2c_Ownership_Or_Possession_Of_Premises" [2], kind := .history },
  { src := c9 "Sec_2d_Permits_Not_Transferable" [2], kind := .history },
  { src := c9 "Sec_2e_One_Permit_For_Each_Site" [2], kind := .history },
  { src := c9 "Sec_2f_Undisclosed_Alarm_Features" [2], kind := .history },
  { src := c9 "Sec_2G_Response_By_Law_Enforcement" [2], kind := .history },
  { src := c9 "Sec_2H_No_Contractual_Duty" [2], kind := .history },
  { src := c9 s93a [19], kind := .history },
  { src := c9 "Sec_3b_Signature_And_Affirmations" [3], kind := .history },
  { src := c9 "Sec_3c_Fees_And_Conditions" [2], kind := .history },
  { src := c9 s93d [6], kind := .history },
  { src := c9 "Sec_3e_Denial_Of_Permit" [2], kind := .history },
  { src := c9 "Sec_3f_Rules_For_Block_Permitting" [2], kind := .history },
  { src := c9 s94 [4], kind := .history },
  { src := c9 s94a [2], kind := .history },
  { src := c9 s94b [2], kind := .history },
  { src := c9 s94c [2], kind := .history },
  { src := c9 s95a [2], kind := .history },
  { src := c9 "Sec_5b_Transfer_Or_Relinquisment" [2], kind := .history },
  { src := c9 s95c [2], kind := .history },
  { src := c9 s95d [2], kind := .history },
  { src := c9 "Sec_5e_No_Unpaid_Fees" [2], kind := .history },
  { src := c9 "Sec_5f_Reinstatement" [2], kind := .history },
  { src := c9 s95g [2], kind := .history },
  { src := c9 "6a_New_Permits" [2], kind := .history },
  { src := c9 "6b_Exemption" [2], kind := .history },
  { src := c9 "6c_No_Refunds" [2], kind := .history },
  { src := c9 "7a_New_Information" [2], kind := .history },
  { src := c9 "7b_Persons_Named_In_Application" [2], kind := .history },
  { src := c9 s98 [11], kind := .history },
  { src := c9 "Sec_9_Duty_Of_Permit_Holder_To_Provide_Access_And_Assistance" [2], kind := .history }]

/-! ## The shard -/

def norms : List Norm :=
  ch5sec1to3 ++ ch5sec4to7 ++ ch5sec8 ++ ch5sec9to10 ++ ch5sec11to14 ++
  ch9sec1 ++ ch9sec2to3 ++ ch9sec4to9

/-- 9A Sec 4 reprints Secs 4a, 4b and 4c word for word (clusters D119-D121). -/
def sameAs : List SameAs := [
  { src := c9 s94 [1], canon := c9 s94a [1], cluster := "D119" },
  { src := c9 s94 [2], canon := c9 s94b [1], cluster := "D120" },
  { src := c9 s94 [3], canon := c9 s94c [1], cluster := "D121" }]

def asides : List Aside :=
  ch5sec1to3Asides ++ ch5sec4to7Asides ++ ch5sec8Asides ++ ch5sec9to10Asides ++ ch5sec11to14Asides ++ ch9Asides

def shard : Shard := { id := "S06", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S06
