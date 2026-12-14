import TxLaw.Harris.Norm
import TxLaw.Harris.Rules.BusinessSOB
import TxLaw.Harris.Rules.BusinessSOBVenues
import TxLaw.Harris.Rules.Towing
import TxLaw.Harris.Rules.BusinessTowOperations

/-!
# Norms of shard S18

Chapter 28, Subchapter 28F (Regulations for Sexually Oriented Businesses,
Order of 8-6-1996 as revised 10-23-2018): Class 1 permits from § 2.3 on
(revocation, appeals, reapplication, renewal, contents, display, distance,
conduct, inspection, age, prohibited conduct and employment, the trafficking
sign), Class 2 permits (§§ 3.1–3.8), Adult Motels (§ 4), Adult Cabarets (§ 5)
and their entertainers (§ 6), Adult Bookstores, Theaters and Arcades (§ 7),
Massage Parlors (§ 8) and §§ 9.1–9.2; and the start of Subchapter 28G (Tow
Truck Ordinance, Order of 6-9-2020 as amended 1-4-2022): Article I (purpose,
jurisdiction, construction, definitions, surrender of property, fees, effect
of other laws), Article II (Towing Companies) and Article III(A)–(E)
(Operators' ID cards). Formalized as `TxLaw.Harris.Norm.Norm`s following
`data/harris/norms/BRIEF.md`.

Narrative provisions formalized (section 7 of the brief): § 8.1 (authority and
purpose for the Massage Parlor rules, non-legalization), § 9.1 (severability),
§ 9.2 (cumulative authority), Art. I(G) (effect of other laws, savings and
severability).

Dedup: every venue subsection ends with the same two or three sanction
sentences ("a person commits a Class A misdemeanor offense if the person
operates in violation of this Subsection", the § 243.010(a) injunction, and
the permit sanction). `dups.json` marks them IDENTICAL (D262, D263, D265) to
the § 2.9 / § 2.10 copies, but "this Subsection" names a different rule in
each section, so each copy is formalized as its own norm and the SameAs is
refused with an `.ambiguous` issue. The same holds for § 3.1 line 8 (D191:
"the application" is the Class 2 application, not the game room one). SameAs
are kept where the words mean the same thing wherever they stand: the § 2.15
offense items shared with the game room rules (D240, D241), the § 3.5
district court appeal sentences (D259, D260) and the § 8.1 purpose line
(D254).

Findings recorded as issues:
* § 2.3 line 1 gives the power to "The Permit Administrator"; elsewhere "SOB
  Permit Administrator".
* §§ 2.3 / 2.4 and 3.3 / 3.4: a revocation or suspension is final on the
  seventh day after posting (mailing), while a hearing may be requested until
  the thirtieth.
* §§ 2.4(h), 3.4(h) call the hearing examiner's decision "final"; §§ 2.5(a),
  3.5(a) let the losing party appeal to district court.
* § 2.4(e): an absent appellant's permit is "automatically denied or
  revoked", even if the action appealed was a suspension; § 3.4(e) instead
  "upholds" a denial or revocation and says nothing of a suspension.
* § 2.9(d) (and §§ 4.5, 5.3, 5.4, 6.2, 6.3, 7.4, 7.5): a violation "may be
  grounds" for denial, but § 2.2(a)(1) / § 3.2(a)(1) say a permit "shall be
  denied" for any violation.
* § 2.10(b): "two or more SOBs" within 2,000 feet; one is no bar. § 2.10(c)
  speaks of "Subsection (a) and Subsection (b) above" for the two items of
  one subsection. § 2.10(d)'s grandfather claims closed on December 31, 2018.
* §§ 2.11, 2.12 rely on "Adult Motel" "as defined in these regulations"; the
  only definition (§ 4.1) is "As used in this Subsection".
* § 2.12(b) names "Fire Marshal Official", (a) "Fire Safety Officials";
  § 2.12(e)'s mandatory sanction reaches only "an Adult Motel's" permit.
* § 2.13 makes it unlawful for the minor to be present; who answers for it is
  not said.
* § 2.14 recites no Class A misdemeanor clause; the trafficking sign section
  (printed "2.6", history § 2.16) recites no sanction at all.
* § 2.15 and § 3.2(a)(2): whether the two- and five-year look-backs also
  govern "currently charged" is not clear.
* § 3.1(e)(3) asks for a certification about "Subsection 2.2(a)(2)" (the
  Class 1 list), not § 3.2(a)(2).
* § 3.2(a)(7) denies a Class 2 permit for being "sued" under CPRC ch. 125;
  the Class 1 ground needs a judgment.
* § 3.3(b) makes revocation mandatory for every § 3.3(a) ground, so the
  suspension options of §§ 3.3(a), 3.4(g), 6.2, 6.3 are unreachable through
  § 3.3; § 3.3(c) counts finality from certified mailing though notice may go
  by e-mail.
* § 3.4(j) sends the order to "the Applicant or SOB Employee", leaving out
  the Owner.
* § 3.5(c) lets a winner before the examiner work during the district court
  appeal; § 3.5(d)–(e) forbid work pending any appeal "for denial" or "for
  revocation".
* § 4 has no § 4.3, § 5 two § 5.2s, and § 4.6's anchor is "Sec_Sec_4.6"; the
  § 4.5 history line reads "Order of Order of".
* §§ 6.3, 6.4 sanction "an Adult Entertainer's" permit, a term not defined.
* § 7.3 requires a Class 2 permit to work at "an Adult Bookstore or an Adult
  Arcade", leaving out the Adult Theater its own sanction names; § 7.5 covers
  bookstores and arcades only.
* § 8.3 defines "Nude" differently from § 1.4.
* Art. I(A) excludes tows under a county contract while Art. IV(C) and
  I(D)(10) require contract tow trucks to hold a Permit.
* Art. I(D)(22) cites CCP Art. 2.12, not in the corpus.
* Art. II(A) exempts heavy duty trucks from carrying a Chip; Art. IV(B) lets
  only Operators with a Permit, Chip and ID card load.
* Art. II(A): the "Harris County rate of $145.50" and the "standard Harris
  County tow charge" are not tied to any stated schedule.
* Art. II(G) line 6 (TMS use) sits in the non-transfer section.
* Art. II(H) names both the "Texas Department of Insurance" and the "State
  Board of Insurance".
* Art. II(I): the owner's name, city and state are required twice (items 1–2
  and 7), with different size rules.
* Art. III(A) lets a changed employer stand until the card is next issued;
  III(E) requires an application to change employer.
-/

namespace TxLaw.Harris.Norms.S18

open TxLaw TxLaw.Rules TxLaw.Harris.Norm TxLaw.Harris.Rules

/-- The provisions of shard S18, as (chapter, anchor name). Generated by
`python3 -I tools/harris_shards.py . lean S18`; the narrative provisions
`Sec_8.1_Authority_To_Regulate`, `Sec_9.1_Severance_Clause`,
`Sec_9.2_Cummulative_Effect` and `G_Effect_Of_Other_Laws` are added in
document order (brief, section 7). -/
def items : List (Nat × String) := [
  (28, "Sec_2.3_Revocation_Or_Suspension_Of_A_Class_1_SOB_Permit"),
  (28, "Sec_2.4_Class_1_SOB_Permit_Appeals"),
  (28, "Sec_2.5_District_Court_Appeals_For_Class_1_SOB_Permits"),
  (28, "Sec_2.6_Reapplication_For_A_Class_1_SOB_Permit"),
  (28, "Sec_2.7_Renewal_Of_A_Class_1_SOB_Permit"),
  (28, "Sec_2.8_Contents_Of_A_Class_1_SOB_Permit"),
  (28, "Sec_2.9_Class_1_SOB_Permit_Displayed"),
  (28, "Sec_2.10_Distance_Restrictions"),
  (28, "Sec_2.11_Conduct_Of_Employees,_Independent_Contractors,_And/Or_Customers"),
  (28, "Sec_2.12_Inspection_By_Law_Enforcement"),
  (28, "Sec_2.13_Age_Requirements"),
  (28, "Sec_2.14_Prohibited_Conduct"),
  (28, "Sec_2.15_Prohibited_Employment"),
  (28, "Sec_2.6_Posting_Human_Trafficking_Information"),
  (28, "Sec_3.1_Application"),
  (28, "Sec_3.2_Denial_Of_A_Class_2_SOB_Permit"),
  (28, "Sec_3.3_Revocation_Or_Suspension_Of_A_Class_2_SOB_Permit"),
  (28, "Sec_3.4_Class_2_SOB_Permit_Appeals"),
  (28, "Sec_3.5_District_Court_Appeals_For_Class_2_SOB_Permits"),
  (28, "Sec_3.6_Reapplication_For_A_Class_2_SOB_Permit"),
  (28, "Sec_3.7_Renewal_Of_A_Class_2_SOB_Permit."),
  (28, "Sec_3.8_Contents_Of_A_Class_2_SOB_Permit"),
  (28, "Sec_4.1_Defined"),
  (28, "Sec_4.2_Class_1_SOB_Permit_Required"),
  (28, "Sec_4.4_Class_2_SOB_Permit_Required"),
  (28, "Sec_4.5_Check-In_Requirements"),
  (28, "Sec_Sec_4.6_Application_Of_General_SOB_Requirements"),
  (28, "Sec_5.1_Defined"),
  (28, "Sec_5.2_Class_1_SOB_Permit_Required"),
  (28, "Sec_5.2_Class_2_SOB_Permit_Required"),
  (28, "Sec_5.3_Hours_Of_Operation"),
  (28, "Sec_5.4_Public_Right-Of-Way"),
  (28, "Sec_5.5_Application_Of_General_SOB_Requirements"),
  (28, "Sec_6.1_Defined"),
  (28, "Sec_6.2_Class_2_SOB_Permit_Displayed"),
  (28, "Sec_6.3_Six_Feet_Rule"),
  (28, "Sec_6.4_Prohibited_Conduct"),
  (28, "Sec_7.1_Defined"),
  (28, "Sec_7.2_Class_1_SOB_Permit_Required"),
  (28, "Sec_7.3_Class_2_SOB_Permit"),
  (28, "Sec_7.4_Hours_Of_Operation"),
  (28, "Sec_7.5_Viewing_Rooms/Booths"),
  (28, "Sec_7.6_Application_Of_General_SOB_Requirements"),
  (28, "Sec_8.1_Authority_To_Regulate"),
  (28, "Sec_8.2_Areas_Covered_By_These_Regulations"),
  (28, "Sec_8.3_Definitions"),
  (28, "Sec_8.4_Massage_Parlors_Strictly_Prohibited"),
  (28, "Sec_9.1_Severance_Clause"),
  (28, "Sec_9.2_Cummulative_Effect"),
  (28, "A_Purpose_And_Scope"),
  (28, "B_Jurisdiction"),
  (28, "C_Construction"),
  (28, "D_Definitions"),
  (28, "E_Surrender_Of_Department_Property"),
  (28, "F_Fees_And_Charges"),
  (28, "G_Effect_Of_Other_Laws"),
  (28, "A_Permit_And_Chip_Required"),
  (28, "B_Application_Process"),
  (28, "C_Application_Fee"),
  (28, "D_Issuance"),
  (28, "E_Expiration_Of_Permit/Chip"),
  (28, "F_Permit_Renewal"),
  (28, "G_Permits/Chips_Are_Nontransferable"),
  (28, "H_Insurance_Requirements"),
  (28, "I_Required_Identification_On_Tow_Trucks"),
  (28, "J_Required_Records"),
  (28, "K_Denial,_Refusal_To_Renew,_Suspension,_Or_Revocation"),
  (28, "A_Identification_Card(s)_Required_(ID_Card)"),
  (28, "B_Application_Process,_Operators"),
  (28, "C_Application_Fee,_Operators"),
  (28, "D_Issuance_Of_ID_Card"),
  (28, "E_Expiration,_Renewal_And_Replacement_Of_ID_Card")]

/-! ## Helpers -/

def s28 (n : String) (l : List Nat := []) : Src := src 28 n l

-- 28F anchors
def a21 : String := "Sec_2.1_Application_For_SOB_Permit"
def a22 : String := "Sec_2.2_Denial_Of_A_Class_1_SOB_Permit"
def a14 : String := "Sec_1.4_General_Definitions_SOB"
def a2h : String := "Sec_2_Class_1_SOB_Permits"
def a23 : String := "Sec_2.3_Revocation_Or_Suspension_Of_A_Class_1_SOB_Permit"
def a24 : String := "Sec_2.4_Class_1_SOB_Permit_Appeals"
def a25 : String := "Sec_2.5_District_Court_Appeals_For_Class_1_SOB_Permits"
def a26 : String := "Sec_2.6_Reapplication_For_A_Class_1_SOB_Permit"
def a27 : String := "Sec_2.7_Renewal_Of_A_Class_1_SOB_Permit"
def a28 : String := "Sec_2.8_Contents_Of_A_Class_1_SOB_Permit"
def a29 : String := "Sec_2.9_Class_1_SOB_Permit_Displayed"
def a210 : String := "Sec_2.10_Distance_Restrictions"
def a211 : String := "Sec_2.11_Conduct_Of_Employees,_Independent_Contractors,_And/Or_Customers"
def a212 : String := "Sec_2.12_Inspection_By_Law_Enforcement"
def a213 : String := "Sec_2.13_Age_Requirements"
def a214 : String := "Sec_2.14_Prohibited_Conduct"
def a215 : String := "Sec_2.15_Prohibited_Employment"
def a216 : String := "Sec_2.6_Posting_Human_Trafficking_Information"
def a31 : String := "Sec_3.1_Application"
def a32 : String := "Sec_3.2_Denial_Of_A_Class_2_SOB_Permit"
def a33 : String := "Sec_3.3_Revocation_Or_Suspension_Of_A_Class_2_SOB_Permit"
def a34 : String := "Sec_3.4_Class_2_SOB_Permit_Appeals"
def a35 : String := "Sec_3.5_District_Court_Appeals_For_Class_2_SOB_Permits"
def a36 : String := "Sec_3.6_Reapplication_For_A_Class_2_SOB_Permit"
def a37 : String := "Sec_3.7_Renewal_Of_A_Class_2_SOB_Permit."
def a38 : String := "Sec_3.8_Contents_Of_A_Class_2_SOB_Permit"
def a41 : String := "Sec_4.1_Defined"
def a42 : String := "Sec_4.2_Class_1_SOB_Permit_Required"
def a44 : String := "Sec_4.4_Class_2_SOB_Permit_Required"
def a45 : String := "Sec_4.5_Check-In_Requirements"
def a46 : String := "Sec_Sec_4.6_Application_Of_General_SOB_Requirements"
def a51 : String := "Sec_5.1_Defined"
def a52a : String := "Sec_5.2_Class_1_SOB_Permit_Required"
def a52b : String := "Sec_5.2_Class_2_SOB_Permit_Required"
def a53 : String := "Sec_5.3_Hours_Of_Operation"
def a54 : String := "Sec_5.4_Public_Right-Of-Way"
def a55 : String := "Sec_5.5_Application_Of_General_SOB_Requirements"
def a61 : String := "Sec_6.1_Defined"
def a62 : String := "Sec_6.2_Class_2_SOB_Permit_Displayed"
def a63 : String := "Sec_6.3_Six_Feet_Rule"
def a64 : String := "Sec_6.4_Prohibited_Conduct"
def a71 : String := "Sec_7.1_Defined"
def a72 : String := "Sec_7.2_Class_1_SOB_Permit_Required"
def a73 : String := "Sec_7.3_Class_2_SOB_Permit"
def a74 : String := "Sec_7.4_Hours_Of_Operation"
def a75 : String := "Sec_7.5_Viewing_Rooms/Booths"
def a76 : String := "Sec_7.6_Application_Of_General_SOB_Requirements"
def a81 : String := "Sec_8.1_Authority_To_Regulate"
def a82 : String := "Sec_8.2_Areas_Covered_By_These_Regulations"
def a83 : String := "Sec_8.3_Definitions"
def a84 : String := "Sec_8.4_Massage_Parlors_Strictly_Prohibited"
def a91 : String := "Sec_9.1_Severance_Clause"
def a92 : String := "Sec_9.2_Cummulative_Effect"

-- canonicals elsewhere (dups.json)
def bh23 : String := "2.3_Revocation_Or_Suspension_Of_A_Class_1_Boarding_Home_Permit"
def bh33 : String := "3.3_Revocation_Or_Suspension_Of_A_Class_2_Boarding_Home_Permit."
def bh35 : String := "3.5_Reapplication_For_A_Class_2_Boarding_Home_Permit"
def bh36 : String := "3.6_Renewal_Of_A_Class_2_Boarding_Home_Permit"
def bh37 : String := "3.7_Contents_Of_A_Class_2_Boarding_Home_Permit"
def bh43 : String := "4.3_Class_1_Boarding_Home_Permit_And_Required_Documents_Displayed"
def bh31 : String := "3.1_Application"
def gr39 : String := "3.9_Distancing_Restrictions"
def gr22 : String := "2.2_Grounds_For_Denial,_Revocation,_Or_Suspension_Of_A_Game_Room_Permit"
def gr21 : String := "2.1_Application"

-- parties
def adm : Party := .official "SOB Permit Administrator"
def examiner : Party := .official "hearing examiner"
def sobP : Party := .role "SOB"
def owners1 : Party := .role "Applicant(s) or SOB Owner(s)"
def owners2 : Party := .role "Applicant or SOB Owner/Employee"
def ownerEmp : Party := .role "SOB Owner or SOB Employee"
def hcso : Party := .dept "Harris County Sheriff's Office (HCSO)"
def towCo : Party := .role "Towing Company"
def towOp : Party := .role "Operator"
def vsf : Party := .role "Vehicle Storage Facility (VSF)"
def tmc : Party := .role "Tow Management Company (TMC)"

/-- The issue recorded when `dups.json` calls a sanction sentence IDENTICAL but
its "this Subsection" names a different rule. -/
def refused (cluster canon here : String) : Issue :=
  .ambiguous s!"SameAs refused (cluster {cluster}): the words repeat {canon}, but \"this Subsection\" here means {here}, so it is a different norm"

def c262 : String := "Sec 2.9 line 2"
def c263 : String := "Sec 2.9 line 3"
def c265 : String := "Sec 2.10 line 8"

def mSobA : List Lean.Name := [``BusinessSOB.classAMisdemeanor, ``BusinessSOB.every_rule_is_class_a]
def mSobInj : List Lean.Name := [``BusinessSOB.injunctionAvailable]
def mVenA : List Lean.Name := [``BusinessSOBVenues.sanction, ``BusinessSOBVenues.all_class_a]
def mVenInj : List Lean.Name := [``BusinessSOBVenues.sanction]

/-- "Pursuant to Section 243.010(b) of the Texas Local Government Code, a person
commits a Class A misdemeanor offense if the person operates in violation of
this Subsection." -/
def classA (id : String) (s : Src) (sub : String) (issues : List Issue := [])
    (model : List Lean.Name := mSobA) : Norm :=
  { id := id, src := s, kind := .penalty, who := .anyPerson,
    act := s!"a person operates in violation of {sub}",
    sanctions := [.offense (some .classA)], refs := [.state .LG "243.010"],
    model := model, issues := issues }

/-- "Pursuant to Section 243.010(a) ..., Harris County may sue in district
court for an injunction to prohibit the violation of this Subsection." -/
def injunct (id : String) (s : Src) (sub : String) (issues : List Issue := [])
    (model : List Lean.Name := mSobInj) : Norm :=
  { id := id, src := s, kind := .power, who := .county,
    act := s!"sue in district court for an injunction to prohibit the violation of {sub}",
    sanctions := [.injunction], refs := [.state .LG "243.010"], model := model, issues := issues }

/-- "A violation of this Subsection may be grounds for denial, revocation, or
suspension of ..." -/
def mayGround (id : String) (s : Src) (sub permit : String) (issues : List Issue := [])
    (model : List Lean.Name := []) : Norm :=
  { id := id, src := s, kind := .penalty,
    act := s!"a violation of {sub} may be grounds for denial, revocation, or suspension of {permit}",
    sanctions := [.denyPermit, .revokePermit, .suspendPermit],
    gloss := "discretionary (\"may be grounds\")", model := model, issues := issues }

/-- "Any violation of this Subsection shall result in mandatory denial or
revocation of ..." -/
def mustRevoke (id : String) (s : Src) (sub permit : String) (issues : List Issue := [])
    (model : List Lean.Name := []) (verb : String := "shall result in") : Norm :=
  { id := id, src := s, kind := .penalty,
    act := s!"any violation of {sub} {verb} mandatory denial or revocation of {permit}",
    sanctions := [.denyPermit, .revokePermit], gloss := "mandatory",
    model := model, issues := issues }

/-- The `may be grounds` vs `shall be denied` finding of the rules block. -/
def mayVsShall (class1 : Bool := true) : Issue :=
  if class1 then
    .conflict (.county 28 a22 [1, 2]) "\"may be grounds\" for denial, but Sec 2.2(a)(1) says a Class 1 SOB Permit \"shall be denied\" on a finding of any violation of any applicable Section"
  else
    .conflict (.county 28 a32 [1, 2]) "\"may be grounds\" for denial, but Sec 3.2(a)(1) says a Class 2 SOB Permit \"shall be denied\" on a finding of any violation, and Sec 3.3(b) makes revocation mandatory"

/-- Every SOB / tow section ends in a history line. -/
def hist (anchor : String) (line : Nat) : Aside := { src := s28 anchor [line], kind := .history }

/-! ## 28F § 2: Class 1 SOB permits (§§ 2.3–2.16) -/

def class1 : List Norm := [
  -- § 2.3
  { id := "28F.2.3.a.power", src := s28 a23 [1, 2, 3, 4], kind := .power, who := adm,
    act := "revoke or suspend a Class 1 SOB Permit",
    cond := [.any [.fact "the SOB has violated, or is not in compliance with, any applicable Section or Subsection of these Regulations",
                   .fact "the Applicant(s) made a misleading statement in, provided false, fraudulent, or untruthful information in, and/or withheld pertinent information in the application for a Class 1 SOB Permit",
                   .fact "the Class 1 SOB Permit should not have been issued pursuant to these Regulations"]],
    model := [``BusinessSOB.mayRevokeOrSuspend],
    issues := [.ambiguous "line 1 gives the authority to \"The Permit Administrator\"; everywhere else the officer is the \"SOB Permit Administrator\" (Sec 1.4)",
               .differs (.county 28 bh23 [2]) "D215" "line 3: \"Boarding Home\" becomes \"SOB\" and the item ends with \"or\"",
               .differs (.county 28 bh33 [2]) "D224" "line 2: the ground is that \"the SOB\" (not \"a Boarding Home Owner or Employee\") has violated or is not in compliance"] },
  { id := "28F.2.3.b.notice", src := s28 a23 [5], kind := .deadline, who := adm, whom := some (.role "SOB Owner(s)"),
    act := "document the violation in a revocation or suspension letter and give notice to the SOB Owner(s) by posting a copy of the letter on an entrance door of the SOB",
    cond := [.fact "any of the stated events or conditions providing a basis for revocation or suspension of a Class 1 SOB Permit have occurred"],
    timing := [.within (qty 30 .day) "the date on which the letter was drafted by the SOB Permit Administrator"],
    model := [``BusinessSOB.noticeDays, ``BusinessSOB.noticeTimely],
    hence := ["28F.2.3.b.final"] },
  { id := "28F.2.3.b.reasons", src := s28 a23 [5], kind := .obligation, who := adm,
    act := "state in the revocation or suspension letter the reason(s) for the action" },
  { id := "28F.2.3.b.final", src := s28 a23 [5], kind := .procedure, who := adm,
    act := "a revocation or suspension of a Class 1 SOB Permit becomes final on the seventh day after the letter is posted on an entrance door of the SOB",
    timing := [.other "on the seventh day after the revocation or suspension letter is posted on an entrance door of the SOB"],
    vals := [⟨"days from posting to finality", .eq (qty 7 .day)⟩],
    model := [``BusinessSOB.finalDays, ``BusinessSOB.finalOn, ``BusinessSOB.final_before_appeal_window_closes],
    issues := [.conflict (.county 28 a24 [2]) "the action is final on day 7 after posting, while a hearing may be requested until day 30 after posting"] },
  -- § 2.4
  { id := "28F.2.4.a.request", src := s28 a24 [1], kind := .procedure, who := owners1,
    act := "make a written request for a hearing before a hearing examiner appointed by the Harris County Commissioners Court",
    cond := [.fact "the SOB Permit Administrator denies a Class 1 SOB Permit Application, revokes a Class 1 SOB Permit, or suspends a Class 1 SOB Permit"],
    model := [``BusinessSOB.hearingRequestTimely] },
  { id := "28F.2.4.a.appoint", src := s28 a24 [1], kind := .power, who := .commissionersCourt,
    act := "appoint the hearing examiner who hears Class 1 SOB Permit appeals" },
  { id := "28F.2.4.a.impartial", src := s28 a24 [1], kind := .eligibility, who := examiner,
    act := "qualification of the hearing examiner for a Class 1 SOB Permit appeal",
    cond := [.fact "the hearing examiner has not participated in any investigation of the alleged grounds for denial, revocation, or suspension of the Class 1 SOB Permit"],
    model := [``BusinessSOB.examinerQualified] },
  { id := "28F.2.4.b.deadline", src := s28 a24 [2], kind := .deadline, who := owners1, whom := some adm,
    act := "deliver the request for a hearing, in writing, to the SOB Permit Administrator",
    timing := [.within (qty 30 .day) "the date when the denial, revocation, or suspension letter was posted at an entrance door of the SOB by the SOB Permit Administrator"],
    model := [``BusinessSOB.requestDays, ``BusinessSOB.hearingRequestTimely],
    lest := ["28F.2.4.b.waiver"] },
  { id := "28F.2.4.b.waiver", src := s28 a24 [2], kind := .procedure, who := owners1,
    act := "the Applicant(s) or SOB Owner(s) waive the right to a Class 1 SOB Permit appeal hearing",
    cond := [.fact "the request is not timely received by the SOB Permit Administrator"],
    model := [``BusinessSOB.hearingRequestTimely] },
  { id := "28F.2.4.c.rights", src := s28 a24 [3], kind := .permission, who := owners1,
    act := "present evidence, cross-examine witnesses, and be represented by legal counsel at the hearing" },
  { id := "28F.2.4.c.evidence", src := s28 a24 [3], kind := .construction,
    act := "the formal rules of evidence do not apply at the Class 1 SOB Permit appeal hearing" },
  { id := "28F.2.4.d.reporter", src := s28 a24 [4], kind := .obligation, who := owners1,
    act := "provide a court reporter and an interpreter if necessary for the Class 1 SOB Permit appeal hearings before the hearing examiner" },
  { id := "28F.2.4.e.present", src := s28 a24 [5], kind := .obligation, who := owners1,
    act := "be present in person at the Class 1 SOB Permit appeal hearings",
    lest := ["28F.2.4.e.absent"] },
  { id := "28F.2.4.e.absent", src := s28 a24 [5], kind := .procedure,
    act := "the Class 1 SOB Permit is automatically denied or revoked",
    cond := [.fact "the Applicant(s) or SOB Owner(s) are not present in person at the Class 1 SOB Permit appeal hearing"],
    model := [``BusinessSOB.automaticOutcome, ``BusinessSOB.absent_loses],
    issues := [.ambiguous "where the action appealed was a suspension, \"automatically denied or revoked\" would turn a suspension into a revocation; the text does not say whether that is meant"] },
  { id := "28F.2.4.f.denial", src := s28 a24 [6], kind := .power, who := examiner,
    act := "uphold or reverse the denial of a Class 1 SOB Permit",
    model := [``BusinessSOB.orderAllowed, ``BusinessSOB.no_suspension_for_denial] },
  { id := "28F.2.4.g.suspension", src := s28 a24 [7], kind := .power, who := examiner,
    act := "uphold, reverse, or modify the suspension of a Class 1 SOB Permit by ordering a shorter or longer suspension",
    model := [``BusinessSOB.orderAllowed] },
  { id := "28F.2.4.h.revocation", src := s28 a24 [8], kind := .power, who := examiner,
    act := "uphold, modify or reverse the revocation of a Class 1 SOB Permit and instead order a suspension",
    except := [.fact "the hearing examiner finds that a violation of a particular Section or Subsection has occurred and that the specific violation calls for mandatory revocation"],
    model := [``BusinessSOB.orderAllowed] },
  { id := "28F.2.4.h.mandatory", src := s28 a24 [8], kind := .obligation, who := examiner,
    act := "strictly abide by the mandatory revocation and not retroactively modify or change the status of that revocation",
    cond := [.fact "the hearing examiner finds that a violation of a particular Section or Subsection of these Regulations has occurred and that the specific violation calls for mandatory revocation"],
    model := [``BusinessSOB.mandatory_revocation_upheld] },
  { id := "28F.2.4.i.final", src := s28 a24 [9], kind := .construction,
    act := "the decision of the hearing examiner is final",
    issues := [.conflict (.county 28 a25 [1]) "called \"final\", yet Sec 2.5(a) lets the losing party appeal to district court"] },
  { id := "28F.2.4.j.order", src := s28 a24 [10], kind := .deadline, who := examiner,
    act := "issue a written order memorializing the hearing examiner's decision",
    timing := [.within (qty 30 .day) "the date of the Class 1 SOB permit appeal hearing"],
    model := [``BusinessSOB.orderDays],
    hence := ["28F.2.4.j.distribute"] },
  { id := "28F.2.4.j.distribute", src := s28 a24 [10], kind := .obligation, who := .inferred examiner,
    act := "distribute the written order to the Applicant(s) or SOB Owner(s) and the SOB Permit Administrator via certified mail or e-mail",
    issues := [.gap "who distributes the order is not said (passive voice); read as the hearing examiner, who issues the written order in the sentence before"] },
  { id := "28F.2.4.k.nooperate", src := s28 a24 [11], kind := .prohibition, who := sobP,
    act := "operate during the pendency of an appeal to the hearing examiner",
    model := [``BusinessSOB.mayOperate, ``BusinessSOB.no_operation_while_pending],
    lest := ["28F.2.3.a.power"], issues := [.gap "the general Class A misdemeanor and injunction of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations: a person who violates a regulation adopted under LGC ch. 243) are in another shard, so they are not linked here; this section recites no penalty of its own"] },
  -- § 2.5 (lines 1-2 are canonical for D259, D260)
  { id := "28F.2.5.a.appeal", src := s28 a25 [1], kind := .deadline, who := .role "losing party",
    act := "appeal the final decision of the hearing examiner by filing a petition in a district court in the county with jurisdiction",
    timing := [.within (qty 30 .day) "the date of the decision by the hearing examiner"],
    model := [``BusinessSOB.districtCourtDays, ``BusinessSOB.petitionTimely] },
  { id := "28F.2.5.b.standard", src := s28 a25 [2], kind := .construction,
    act := "appeals to the district court are governed by the substantial evidence rule defined by Section 2001.174 of the Texas Government Code",
    refs := [.state .GV "2001.174"] },
  { id := "28F.2.5.c.won", src := s28 a25 [3], kind := .permission, who := sobP,
    act := "resume operation and operate during the pendency of an appeal by the County to the district court",
    cond := [.fact "the Applicant(s)' or SOB Owner(s)' appeal to the hearing examiner is successful"],
    model := [``BusinessSOB.mayOperate, ``BusinessSOB.district_appeal_operation] },
  { id := "28F.2.5.c.lost", src := s28 a25 [3], kind := .prohibition, who := sobP,
    act := "resume operation or operate during the pendency of an appeal by the SOB to the district court",
    cond := [.fact "the Applicant(s)' or SOB Owner(s)' appeal to the hearing examiner is unsuccessful"],
    model := [``BusinessSOB.mayOperate, ``BusinessSOB.district_appeal_operation],
    lest := ["28F.2.3.a.power"], issues := [.gap "the general Class A misdemeanor and injunction of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations: a person who violates a regulation adopted under LGC ch. 243) are in another shard, so they are not linked here; this section recites no penalty of its own"] },
  -- § 2.6 reapplication
  { id := "28F.2.6.a.reapply", src := s28 a26 [1], kind := .permission, who := .role "Applicant(s)",
    act := "reapply for a Class 1 SOB Permit after the hearing examiner's final ruling of the denial or revocation of a Class 1 SOB Permit",
    timing := [.after (qty 365 .day) "the date of the hearing examiner's ruling"],
    model := [``BusinessSOB.mayReapply, ``BusinessSOB.reapply_clears_denial_bar],
    issues := [.differs (.county 28 bh35) "D034" "adds \"the denial or\" (Class 2 boarding home: revocation only) and waits \"the expiration of 365\" days instead of 180"] },
  { id := "28F.2.6.b.new", src := s28 a26 [2], kind := .construction,
    act := "the reapplication is considered a new application in regard to the timelines and fee established in Subsection 2.1 and for any applicable distance requirements set forth in these Regulations",
    refs := [.county 28 a21, .county 28 a210],
    issues := [.differs (.county 28 bh35) "D034" "refers to Subsection 2.1 and adds the distance requirements (the boarding home rule refers to 3.1 only)"] },
  -- § 2.7 renewal
  { id := "28F.2.7.a.renew", src := s28 a27 [1], kind := .permission, who := .role "Class 1 SOB Permit holder",
    act := "renew a Class 1 SOB Permit for the following year by filing a complete application of a Class 1 SOB Permit and paying the applicable fee set forth in these Regulations",
    timing := [.opensBefore (qty 90 .day) "the expiration of the current permit"],
    vals := [⟨"renewal window opens before expiration", .eq (qty 90 .day)⟩,
             ⟨"renewal fee", .eq (.param "applicable Class 1 SOB Permit fee" adm)⟩],
    refs := [.county 28 a21 [5]],
    model := [``BusinessSOB.inRenewalWindow],
    issues := [.differs (.county 28 bh36) "D035" "drops \"before expiration of the current permit\" from the filing window, so the text does not itself close the window at expiration"] },
  { id := "28F.2.7.b.same", src := s28 a27 [2], kind := .construction,
    act := "a renewal application is subject to the same requirements in these Regulations as are required for a Class 1 SOB Permit application",
    refs := [.county 28 a21] },
  { id := "28F.2.7.b.continue", src := s28 a27 [2], kind := .effective,
    act := "the previous Class 1 SOB Permit remains in effect until the SOB Permit Administrator makes a determination whether the Class 1 SOB Permit will be renewed",
    cond := [.fact "the completed renewal application was submitted within the 90 day period"],
    model := [``BusinessSOB.inEffect, ``BusinessSOB.renewal_extends],
    issues := [.gap "no time limit is set for the Administrator's renewal determination"] },
  -- § 2.8 contents
  { id := "28F.2.8.a.valid", src := s28 a28 [1], kind := .validity,
    act := "a Class 1 SOB Permit is valid for 365 days", timing := [.lasting (qty 365 .day)],
    model := [``BusinessSOB.expiresOn] },
  { id := "28F.2.8.b.issue", src := s28 a28 [2], kind := .obligation, who := adm, whom := some (.role "proposed SOB"),
    act := "issue the proposed SOB a Class 1 SOB Permit",
    cond := [.fact "the application process is complete and the proposed SOB has met all the requirements set forth in these Regulations"],
    issues := [.differs (.county 28 bh37 [2]) "D225" "the permit is issued to \"the proposed SOB\" (Class 1 SOB) rather than to \"the Applicant\" (Class 2 boarding home)"] },
  { id := "28F.2.8.c.contents", src := s28 a28 (lns 3 11), kind := .standard, who := adm,
    act := "the Class 1 SOB Permit contains: the date the Permit was issued; the date the Permit expires; the name of the SOB; the type of commercial enterprise the SOB is operating as (e.g., \"an Adult Motel\"); the physical address of the SOB; the name of the SOB Owner(s); what exemptions, if any, the SOB was granted; and the signature of the SOB Permit Administrator",
    model := [``BusinessSOB.Permit, ``BusinessSOB.Permit.complete] },
  { id := "28F.2.8.d.copy", src := s28 a28 [12], kind := .obligation, who := adm,
    act := "keep a signed copy of the Class 1 SOB Permit for the SOB Permit Administrator's records" },
  -- § 2.9 display
  { id := "28F.2.9.a.display", src := s28 a29 [1], kind := .obligation, who := sobP,
    act := "post and display its current valid Class 1 SOB Permit conspicuously in plain sight in a common area accessible to the public and patrons",
    model := [``BusinessSOB.displayOk],
    issues := [.differs (.county 28 bh43 [1]) "D226" "the duty is the SOB's (not the boarding homeowner's) and the permit is the Class 1 SOB Permit"],
    lest := ["28F.2.9.b.classA", "28F.2.9.c.injunction", "28F.2.9.d.sanction", "28F.2.3.a.power"] },
  classA "28F.2.9.b.classA" (s28 a29 [2]) "Sec 2.9 (display of the Class 1 SOB Permit)",
  injunct "28F.2.9.c.injunction" (s28 a29 [3]) "Sec 2.9 (display of the Class 1 SOB Permit)",
  mayGround "28F.2.9.d.sanction" (s28 a29 [4]) "Sec 2.9 (display)" "the Class 1 SOB Permit"
    (issues := [mayVsShall]) (model := [``BusinessSOB.sanction, ``BusinessSOB.display_may_vs_shall]),
  -- § 2.10 distance
  { id := "28F.2.10.a.1500", src := s28 a210 [1, 2], kind := .prohibition, who := sobP,
    act := "be located within 1,500 feet from any existing or planned school, regular place of religious worship, child care facility, and/or residential neighborhood",
    vals := [⟨"distance to an existing or planned school, regular place of religious worship, child care facility or residential neighborhood", .le (qty 1500 .foot)⟩],
    refs := [.county 28 a14 [2, 3, 10, 11]],
    model := [``BusinessSOB.s2_10a, ``BusinessSOB.distanceViolation],
    issues := [.differs (.county 28 gr39 [3]) "D252" "adds \"child care facility\" and lists the uses with \"and/or\" (the game room rule has \"or\")",
               .ambiguous "\"within 1,500 feet\" is read as including exactly 1,500 feet"],
    lest := ["28F.2.10.d.classA", "28F.2.10.e.injunction", "28F.2.10.f.sanction", "28F.2.3.a.power"] },
  { id := "28F.2.10.a.planned", src := s28 a210 [2], kind := .definition, term := "Planned",
    act := "steps have been taken toward the facility's or structure's development including but not limited to a Permit received, a plat approved, design work started, a bond received, or an order approved by a governmental entity's governing body" },
  { id := "28F.2.10.a.2000", src := s28 a210 [3], kind := .prohibition, who := sobP,
    act := "be located within a distance of 2,000 feet from where two or more SOBs are located",
    vals := [⟨"distance to a place where two or more SOBs are located", .le (qty 2000 .foot)⟩],
    cond := [.cmp "SOBs located within 2,000 feet" (.ge (qty 2 .count))],
    model := [``BusinessSOB.s2_10b, ``BusinessSOB.one_neighbor_is_allowed],
    issues := [.differs (.county 28 gr39 [4]) "D253" "counts \"SOBs\" rather than \"other game rooms\"",
               .ambiguous "\"from where two or more SOBs are located\": a single SOB within 2,000 feet is no bar; whether the two must be at one place or anywhere within the radius is not said"],
    lest := ["28F.2.10.d.classA", "28F.2.10.e.injunction", "28F.2.10.f.sanction", "28F.2.3.a.power"] },
  { id := "28F.2.10.b.measure", src := s28 a210 [4], kind := .construction,
    act := "distances are measured in a straight line from the nearest property line upon which the SOB sits to the nearest property line used for the purposes identified in the 1,500-foot and 2,000-foot items",
    refs := [.norm "28F.2.10.a.1500", .norm "28F.2.10.a.2000"],
    issues := [.ambiguous "the text says \"Subsection (a) and Subsection (b) above\", but the two distances are items (1) and (2) of one subsection"] },
  { id := "28F.2.10.c.grandfather", src := s28 a210 [5], kind := .exemption, who := sobP,
    act := "is exempt from the distance restrictions",
    cond := [.fact "proof that the Applicant continuously owned and operated the SOB at the same location and under the same name prior to October 23, 2018"],
    except := [.fact "the SOB changes its name, its Owner, and/or adds another Owner after October 23, 2018",
               .fact "the Class 1 SOB Permit is suspended or revoked, denied renewal, or allowed to lapse"],
    timing := [.other "continuous ownership and operation at the same location under the same name began prior to October 23, 2018"],
    refs := [.norm "28F.2.10.a.1500", .norm "28F.2.10.a.2000"],
    model := [``BusinessSOB.exempt, ``BusinessSOB.History] },
  { id := "28F.2.10.c.newsob", src := s28 a210 [5], kind := .construction, who := sobP,
    act := "the SOB is considered a new SOB and is not exempt from the distance requirements",
    cond := [.any [.fact "the SOB changes its name, its Owner, and/or adds another Owner after October 23, 2018",
                   .fact "the Class 1 SOB Permit is suspended or revoked",
                   .fact "the Class 1 SOB Permit is denied renewal",
                   .fact "the Class 1 SOB Permit is allowed to lapse"]],
    model := [``BusinessSOB.exempt] },
  { id := "28F.2.10.c.claim", src := s28 a210 [5], kind := .deadline, who := .role "Applicant",
    act := "submit any application claiming a distance exemption under Sec 2.10",
    timing := [.by_ (date 2018 12 31)],
    model := [``BusinessSOB.no_new_exemption_claims],
    issues := [.stale "the claim window closed on December 31, 2018, so the exemption can no longer be newly claimed"] },
  classA "28F.2.10.d.classA" (s28 a210 [6]) "Sec 2.10 (distance restrictions)" (issues := [refused "D262" c262 "Sec 2.10"]),
  injunct "28F.2.10.e.injunction" (s28 a210 [7]) "Sec 2.10 (distance restrictions)" (issues := [refused "D263" c263 "Sec 2.10"]),
  mustRevoke "28F.2.10.f.sanction" (s28 a210 [8]) "Sec 2.10 (distance restrictions)" "the Class 1 SOB Permit"
    (model := [``BusinessSOB.sanction]),
  -- § 2.11
  { id := "28F.2.11.a.conduct", src := s28 a211 [1], kind := .prohibition,
    who := .role "owner, operator or any agent or employee of a SOB",
    act := "knowingly allow or permit any person to engage in specified sexual activities or to use the devices set out in Section 7.1(a)(2), within the SOB",
    except := [.fact "the SOB is an \"Adult Motel\" as defined in these regulations"],
    refs := [.county 28 a14 (lns 48 52), .county 28 a71 [4], .county 28 a41 (lns 2 4)],
    model := [``BusinessSOB.s2_11_violated, ``BusinessSOB.adult_motel_outside_2_11],
    issues := [.ambiguous "\"Adult Motel\" \"as defined in these regulations\": the only definition is Sec 4.1, which opens \"As used in this Subsection\""],
    lest := ["28F.2.11.b.classA", "28F.2.11.c.injunction", "28F.2.11.d.sanction"] },
  classA "28F.2.11.b.classA" (s28 a211 [2]) "Sec 2.11 (conduct within the SOB)" (issues := [refused "D262" c262 "Sec 2.11"]),
  injunct "28F.2.11.c.injunction" (s28 a211 [3]) "Sec 2.11 (conduct within the SOB)" (issues := [refused "D263" c263 "Sec 2.11"]),
  mustRevoke "28F.2.11.d.sanction" (s28 a211 [4]) "Sec 2.11 (conduct within the SOB)" "the Class 1 SOB Permit"
    (verb := "shall be grounds for") (model := [``BusinessSOB.sanction]),
  -- § 2.12
  { id := "28F.2.12.a.inspect", src := s28 a212 [1], kind := .power,
    who := .role "Peace Officers and Fire Safety Officials", whom := some sobP,
    act := "inspect a SOB to ensure compliance with these Regulations",
    refs := [.county 28 a14 [4]] },
  { id := "28F.2.12.a.consent", src := s28 a212 [1], kind := .construction,
    act := "a Class 1 SOB Permit issued pursuant to these Regulations gives Peace Officers and Fire Safety Officials implied consent to enter and to inspect any SOB for violations of these Regulations" },
  { id := "28F.2.12.b.noexclude", src := s28 a212 [2], kind := .prohibition, who := sobP,
    act := "exclude, prohibit or prevent any Peace Officer or Fire Marshal Official from conducting an inspection authorized by these Regulations",
    model := [``BusinessSOB.s2_12_violated],
    issues := [.ambiguous "(b) protects a \"Fire Marshal Official\"; (a) authorizes \"Fire Safety Officials\" (Sec 1.4 line 4); whether they are the same officials is not said"],
    lest := ["28F.2.12.c.classA", "28F.2.12.d.injunction", "28F.2.12.e.sanction", "28F.2.3.a.power"] },
  classA "28F.2.12.c.classA" (s28 a212 [3]) "Sec 2.12 (inspection)" (issues := [refused "D262" c262 "Sec 2.12"]),
  injunct "28F.2.12.d.injunction" (s28 a212 [4]) "Sec 2.12 (inspection)" (issues := [refused "D263" c263 "Sec 2.12"]),
  mustRevoke "28F.2.12.e.sanction" (s28 a212 [5]) "Sec 2.12 (inspection)" "an Adult Motel's Class 1 SOB Permit"
    (model := [``BusinessSOB.sanction, ``BusinessSOB.inspection_sanction_only_adult_motels])
    (issues := [.differs (.county 28 a210 [8]) "D265" "the mandatory sanction reaches only \"an Adult Motel's\" Class 1 SOB Permit; for any other SOB the subsection names no permit sanction"]),
  -- § 2.13
  { id := "28F.2.13.a.age", src := s28 a213 [1], kind := .prohibition, who := .role "individual(s) under the age of 18",
    act := "be on the premises of an SOB during business hours",
    cond := [.cmp "age of the individual" (.lt (qty 18 .year))],
    model := [``BusinessSOB.s2_13_violated],
    issues := [.gap "the clause makes it unlawful for the minor to be present; it does not say whether the SOB, its owner or the minor answers for the violation, though the penalty clause speaks of a person who \"operates\""],
    lest := ["28F.2.13.c.injunction", "28F.2.13.d.sanction"] },
  classA "28F.2.13.b.classA" (s28 a213 [2]) "Sec 2.13 (age requirements)" (issues := [refused "D262" c262 "Sec 2.13"]),
  injunct "28F.2.13.c.injunction" (s28 a213 [3]) "Sec 2.13 (age requirements)" (issues := [refused "D263" c263 "Sec 2.13"]),
  mustRevoke "28F.2.13.d.sanction" (s28 a213 [4]) "Sec 2.13 (age requirements)" "the Class 1 SOB Permit"
    (issues := [refused "D265" c265 "Sec 2.13"]) (model := [``BusinessSOB.sanction]),
  -- § 2.14 (lines 2, 5, 6 canonical for D267-D269)
  { id := "28F.2.14.a.abate", src := s28 a214 (lns 1 6), kind := .obligation, who := sobP,
    act := "prevent and/or abate the following activities from occurring on the premises: prostitution, promotion of prostitution, or aggravated promotion of prostitution as defined by the Texas Penal Code; compelling prostitution as defined by the Texas Penal Code; employing a minor at a sexually oriented business as defined by Section 243.002 of the Texas Local Government Code; trafficking of person(s) as described by Section 20A.02 of the Texas Penal Code; and/or sexual conduct or performance by a child as described by Section 43.25 of the Texas Penal Code",
    refs := [.stateCh .PE "43", .state .LG "243.002", .state .PE "20A.02", .state .PE "43.25"],
    lest := ["28F.2.14.c.injunction", "28F.2.14.d.sanction", "28F.2.3.a.power"], issues := [.gap "Sec 2.14 recites no Class A misdemeanor clause; the general one of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations) is in another shard, so it is not linked here"] },
  { id := "28F.2.14.b.three", src := s28 a214 [7], kind := .construction, who := sobP,
    act := "it is a violation of Sec 2.14 if three or more of the offenses listed in Subsection 2.14(a)(1)-(5) occur on the premises of the SOB within a period of 365 days",
    cond := [.cmp "listed offenses occurring on the premises within a period of 365 days" (.ge (qty 3 .count))],
    vals := [⟨"period in which the offenses occur", .eq (qty 365 .day)⟩],
    refs := [.norm "28F.2.14.a.abate"],
    model := [``BusinessSOB.s2_14_violated, ``BusinessSOB.two_offenses_never],
    issues := [.gap "Sec 2.14 recites no Class A misdemeanor clause, unlike the other subsections of Sec 2 (Sec 1.2 makes every violation of a Ch. 243 regulation a Class A misdemeanor)"] },
  injunct "28F.2.14.c.injunction" (s28 a214 [8]) "Sec 2.14 (prohibited conduct)" (issues := [refused "D263" c263 "Sec 2.14"]),
  mustRevoke "28F.2.14.d.sanction" (s28 a214 [9]) "Sec 2.14 (prohibited conduct)" "the Class 1 SOB Permit"
    (issues := [refused "D265" c265 "Sec 2.14"]) (model := [``BusinessSOB.sanction]),
  -- § 2.15 (lines 8 and 13 are SameAs the game room list)
  { id := "28F.2.15.a.employ", src := s28 a215 ([1, 2, 3, 4, 5, 6, 7, 9, 10, 11, 12]), kind := .prohibition,
    who := .role "Sexually Oriented Businesses",
    act := "employ and/or contract with any individual who has been convicted of, entered a plea of nolo contendere or guilty, received deferred adjudication, or who is currently charged with any of the following offenses: prostitution, promotion of prostitution, aggravated promotion of prostitution, compelling prostitution, obscenity, sale distribution, or display of harmful material to a minor, sexual performance by child, or possession of child pornography (Penal Code ch. 43); a criminal offense in Penal Code ch. 20; a criminal offense in Penal Code ch. 21; sexual assault or aggravated sexual assault (Penal Code ch. 22); incest, solicitation of a child or harboring a runaway child (Penal Code ch. 25); gambling, gambling promotion, keeping a gambling place, communicating gambling information, possession of gambling devices or equipment, or possession of gambling paraphernalia (Penal Code ch. 47); forgery, credit card abuse or commercial bribery (Penal Code ch. 32); a criminal offense in Health & Safety Code ch. 481, Subchapter D; a criminal offense in Penal Code ch. 34; a criminal offense in Local Government Code ch. 352, Subchapter B; a violation of Occupations Code ch. 455; criminal attempt, conspiracy, or solicitation to commit any of the foregoing; or any offense under the laws of another state or of the United States that would have been punishable as one of them if committed in this State",
    cond := [.ref (.norm "28F.2.15.a.misd"), .ref (.norm "28F.2.15.a.felony")],
    refs := [.stateCh .PE "43", .stateCh .PE "20", .stateCh .PE "21", .stateCh .PE "22", .stateCh .PE "25",
             .stateCh .PE "47", .stateCh .PE "32", .stateCh .HS "481", .stateCh .PE "34", .stateCh .LG "352",
             .stateCh .OC "455"],
    model := [``BusinessSOB.s2_15_violated, ``BusinessSOB.employment_bar_is_denial_bar],
    issues := [.differs (.county 28 gr22 [4]) "D239" "line 7 abbreviates \"Tex. Penal Code\"; same offenses",
               .ambiguous "the look-back clauses follow the list with \"and,\"; whether they also limit \"currently charged\" (a pending charge would then bar only within the look-back) or only convictions, pleas and deferred adjudications is not said",
               .ambiguous "the conditions are joined by \"and,\" but the two look-back clauses are alternatives (\"; or,\"): read as: the misdemeanor look-back for a misdemeanor, the felony look-back for a felony"],
    lest := ["28F.2.15.b.classA", "28F.2.15.c.injunction", "28F.2.15.d.sanction", "28F.2.3.a.power"] },
  { id := "28F.2.15.a.misd", src := s28 a215 [14], kind := .construction,
    act := "the Sec 2.15 bar applies to a misdemeanor offense if less than two years has elapsed since the date of the violation, or of the conviction, or of the date of release from confinement imposed by the conviction, whichever is the later date",
    vals := [⟨"time elapsed since the later of violation, conviction or release from confinement (misdemeanor)", .lt (qty 2 .year)⟩],
    model := [``BusinessSOB.Prior.lookback, ``BusinessSOB.Prior.lastDate, ``BusinessSOB.Prior.bars],
    issues := [.differs (.county 28 gr22 [8]) "D242" "\"has\" for \"have\" and small wording changes; same two-year misdemeanor look-back"] },
  { id := "28F.2.15.a.felony", src := s28 a215 [15], kind := .construction,
    act := "the Sec 2.15 bar applies to a felony offense if less than five years has elapsed since the date of the violation, or conviction, or the date of release from confinement imposed by the conviction, whichever is the later date",
    vals := [⟨"time elapsed since the later of violation, conviction or release from confinement (felony)", .lt (qty 5 .year)⟩],
    model := [``BusinessSOB.Prior.lookback, ``BusinessSOB.Prior.lastDate, ``BusinessSOB.Prior.bars],
    issues := [.differs (.county 28 gr22 [8]) "D242" "five years for a felony where the game room line has two years for a misdemeanor"] },
  classA "28F.2.15.b.classA" (s28 a215 [16]) "Sec 2.15 (prohibited employment)" (issues := [refused "D262" c262 "Sec 2.15"]),
  injunct "28F.2.15.c.injunction" (s28 a215 [17]) "Sec 2.15 (prohibited employment)" (issues := [refused "D263" c263 "Sec 2.15"]),
  mustRevoke "28F.2.15.d.sanction" (s28 a215 [18]) "Sec 2.15 (prohibited employment)" "the Class 1 SOB Permit"
    (verb := "shall be grounds for") (model := [``BusinessSOB.sanction])
    (issues := [.differs (.county 28 a211 [4]) "D266" "\"A violation\" for \"Any violation\"; same mandatory sanction"]),
  -- § 2.16 (printed "Sec 2.6")
  { id := "28F.2.16.a.sign", src := s28 a216 [1], kind := .obligation, who := sobP,
    act := "post a sign containing educational information regarding human trafficking including the National Human Trafficking Hotline: 1(888) 373-7888",
    model := [``BusinessSOB.hotline],
    issues := [.gap "the general Class A misdemeanor and injunction of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations: a person who violates a regulation adopted under LGC ch. 243) are in another shard, so they are not linked here; this section recites no penalty of its own",
               .typo "the section is printed \"Sec 2.6\", the number of the reapplication section; its history line cites § 2.16",
               .gap "no penalty, injunction or permit sanction is recited for this section"],
    lest := ["28F.2.3.a.power"] },
  { id := "28F.2.16.b.where", src := s28 a216 [2], kind := .standard, who := sobP,
    act := "the signs are posted at eye level adjacent to each entrance, in each public restroom and in any employee dressing room or breakroom",
    model := [``BusinessSOB.signsRequired, ``BusinessSOB.signOk],
    lest := ["28F.2.3.a.power"], issues := [.gap "the general Class A misdemeanor and injunction of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations: a person who violates a regulation adopted under LGC ch. 243) are in another shard, so they are not linked here; this section recites no penalty of its own"] },
  { id := "28F.2.16.c.source", src := s28 a216 [3], kind := .obligation, who := sobP,
    act := "obtain the signs from the SOB Permit Administrator",
    model := [``BusinessSOB.signOk],
    issues := [.gap "the general Class A misdemeanor and injunction of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations: a person who violates a regulation adopted under LGC ch. 243) are in another shard, so they are not linked here; this section recites no penalty of its own",
               .gap "the Administrator's duty to supply the signs, and any charge for them, is not stated"],
    lest := ["28F.2.3.a.power"] }]

def class1SameAs : List SameAs := [
  { src := s28 a215 [8], canon := s28 gr22 [5], cluster := "D240" },
  { src := s28 a215 [13], canon := s28 gr22 [7], cluster := "D241" }]

def class1Asides : List Aside := [
  hist a23 6, hist a24 12, hist a25 4, hist a26 3, hist a27 3, hist a28 13, hist a29 5,
  hist a210 9, hist a211 5, hist a212 6, hist a213 5, hist a214 10, hist a215 19, hist a216 4]


/-! ## 28F § 3: Class 2 SOB permits -/

def class2 : List Norm := [
  -- § 3.1
  { id := "28F.3.1.a.required", src := s28 a31 [1], kind := .prohibition, who := .anyPerson,
    act := "engage in any of the activities outlined in Subsection 1.4(n)(1)-(11) (SOB Employee) or 1.4(o)(1)-(11) (SOB Owner) in a SOB located in Harris County without having been issued a Class 2 SOB permit pursuant to these Regulations, regardless of whether that SOB has been issued a Class 1 SOB Permit",
    refs := [.county 28 a14 (lns 17 40)],
    model := [``BusinessSOBVenues.violates3_1a, ``BusinessSOBVenues.class1_no_excuse],
    lest := ["28F.3.1.a.classA", "28F.3.1.a.injunction"] },
  { id := "28F.3.1.a.classA", src := s28 a31 [2], kind := .penalty, who := .anyPerson,
    act := "a person engages in any of the activities outlined in Subsection 1.4(n)(1)-(11) or 1.4(o)(1)-(11) in a SOB located in Harris County without being issued a Class 2 SOB Permit",
    sanctions := [.offense (some .classA)], refs := [.state .LG "243.010", .county 28 a14 (lns 17 40)],
    model := mVenA,
    issues := [.typo "\"Texas Local Government Code,,\" (doubled comma)"] },
  injunct "28F.3.1.a.injunction" (s28 a31 [3]) "Sec 3.1 (Class 2 SOB Permit required)" (issues := [refused "D263" c263 "Sec 3.1"]) (model := mVenInj),
  { id := "28F.3.1.b.file", src := s28 a31 [4], kind := .obligation, who := .role "Applicant", whom := some adm,
    act := "file a complete application with the SOB Permit Administrator on the form provided by the SOB Permit Administrator",
    model := [``BusinessSOBVenues.complete],
    issues := [.differs (.county 28 bh31 [4]) "D221" "\"Boarding Home\" becomes \"SOB\" throughout; same filing rule"],
    lest := ["28F.3.1.d.incomplete"] },
  { id := "28F.3.1.b.hours", src := s28 a31 [4], kind := .power, who := adm,
    act := "establish the hours when an application can be submitted" },
  { id := "28F.3.1.c.inperson", src := s28 a31 [5], kind := .obligation, who := .role "Applicant",
    act := "apply in person", model := [``BusinessSOBVenues.complete] },
  { id := "28F.3.1.c.who", src := s28 a31 [6], kind := .eligibility, who := .role "Applicant",
    act := "who may apply for a Class 2 SOB Permit", cond := [.fact "the Applicant is a SOB Owner and/or Employee"],
    refs := [.county 28 a14 (lns 17 40)], model := [``BusinessSOBVenues.complete] },
  { id := "28F.3.1.d.schedule", src := s28 a31 [7], kind := .obligation, who := adm, whom := some (.role "Applicant"),
    act := "provide the fee schedule to the Applicant",
    issues := [.differs (.county 28 a21 [5]) "D257" "\"Applicant\" for \"Applicant(s)\"; same rule"] },
  { id := "28F.3.1.d.fee", src := s28 a31 [7], kind := .fee, who := .role "Applicant",
    act := "Class 2 SOB Permit fees, which must be based on the cost of processing the applications and investigating the applicants (LGC 243.009)",
    vals := [⟨"Class 2 SOB Permit application fee", .eq (.param "Class 2 SOB Permit fee (fee schedule)" adm)⟩],
    refs := [.state .LG "243.009"],
    model := [``BusinessSOBVenues.FeeSchedule] },
  { id := "28F.3.1.d.incomplete", src := s28 a31 [8], kind := .procedure, who := adm,
    act := "an incomplete application results in denial of the application and forfeiture of the application fee",
    cond := [.fact "the Class 2 SOB Permit application is incomplete"],
    sanctions := [.denyPermit, .forfeiture "the application fee"],
    model := [``BusinessSOBVenues.incompleteOutcome, ``BusinessSOBVenues.incomplete_forfeits],
    issues := [.ambiguous "SameAs refused (cluster D191): the sentence repeats the game room rule (2.1_Application line 7) word for word, but \"the application\" here is the Class 2 SOB Permit application"] },
  { id := "28F.3.1.e.docs", src := s28 a31 (lns 9 13), kind := .standard, who := .role "Applicant",
    act := "each complete Class 2 SOB Permit Application is accompanied by: a color copy of the Applicant's driver's license or government-issued photo identification; a color copy of the Applicant's social security card; a certification stating the Applicant has not violated, or been convicted of, any offense listed in Subsection 2.2(a)(2); and a valid mailing address and e-mail address",
    refs := [.county 28 a22 (lns 3 17)],
    model := [``BusinessSOBVenues.Documents, ``BusinessSOBVenues.docsComplete],
    issues := [.ambiguous "the certification refers to \"Subsection 2.2(a)(2)\", the Class 1 offense list, not the Class 2 list of Sec 3.2(a)(2); the two lists read alike",
               .differs (.county 28 bh31 [12]) "D222" "item (3) certifies against Subsection 2.2(a)(2) where the boarding home rule cites (d)(e) and (f)"],
    lest := ["28F.3.1.f.deny"] },
  { id := "28F.3.1.f.deny", src := s28 a31 [14], kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit application",
    cond := [.fact "failure to produce all documents and information required by Subsection 3.1(e)(1)-(4)"],
    refs := [.norm "28F.3.1.e.docs"],
    model := [``BusinessSOBVenues.missing_ssc_incomplete],
    issues := [.differs (.county 28 bh31 [14]) "D223" "\"Boarding Home\" becomes \"SOB\"; same rule"] },
  { id := "28F.3.1.g.nowork", src := s28 a31 [15], kind := .prohibition, who := ownerEmp,
    act := "work at a SOB during the pendency of their application; they may work only if their Class 2 SOB Permit application has been approved and the Class 2 SOB Permit issued",
    model := [``BusinessSOBVenues.mayWork3_1g, ``BusinessSOBVenues.no_work_pending],
    lest := ["28F.3.1.a.classA", "28F.3.1.a.injunction"] },
  { id := "28F.3.1.h.nontransfer", src := s28 a31 [16], kind := .construction,
    act := "a Class 2 SOB Permit is not transferable, assignable, or divisible" },
  { id := "28F.3.1.h.attempt", src := s28 a31 [16], kind := .prohibition, who := .anyPerson,
    act := "attempt to transfer, assign or divide a Class 2 SOB Permit",
    model := [``BusinessSOBVenues.violates3_1h],
    lest := ["28F.3.1.h.classA", "28F.3.1.a.injunction"] },
  { id := "28F.3.1.h.classA", src := s28 a31 [17], kind := .penalty, who := .anyPerson,
    act := "a person transfers, assigns, or divides a Class 2 SOB Permit in violation of Sec 3.1",
    sanctions := [.offense (some .classA)], refs := [.state .LG "243.010"], model := mVenA,
    issues := [.differs (.county 28 a21 [32]) "D258" "Class 2 SOB Permit instead of Class 1",
               .ambiguous "the penalty reaches a completed transfer, assignment or division; the prohibition reaches an attempt"] },
  -- § 3.2 denial (D040: differs from Sec 2.2 throughout)
  { id := "28F.3.2.a1.violation", src := s28 a32 [1, 2], kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit",
    cond := [.fact "a finding by the SOB Permit Administrator that the Applicant has violated, or is not in compliance with, any applicable Section or Subsection of these Regulations"],
    model := [``BusinessSOBVenues.mustDeny],
    issues := [.differs (.county 28 a22 [2]) "D040" "the ground concerns the Applicant, not the proposed SOB"] },
  { id := "28F.3.2.a2.offenses", src := s28 a32 (lns 3 15), kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit where the Applicant has been convicted of, entered a plea of nolo contendere or guilty, received deferred adjudication, or is currently charged with any of: prostitution, promotion of prostitution, aggravated promotion of prostitution, compelling prostitution, obscenity, sale distribution, or display of harmful material to a minor, sexual performance by child, or possession of child pornography (Penal Code ch. 43); a criminal offense in Penal Code ch. 20; a criminal offense in Penal Code ch. 21; sexual assault or aggravated sexual assault (Penal Code ch. 22); incest, solicitation of a child or harboring a runaway child (Penal Code ch. 25); gambling, gambling promotion, keeping a gambling place, communicating gambling information, possession of gambling devices or equipment, or possession of gambling paraphernalia (Penal Code ch. 47); forgery, credit card abuse or commercial bribery (Penal Code ch. 32); a criminal offense in Health & Safety Code ch. 481, Subchapter D; a criminal offense in Penal Code ch. 34; a criminal offense in Local Government Code ch. 352, Subchapter B; a violation of Occupations Code ch. 455; criminal attempt, conspiracy, or solicitation to commit any of the foregoing; or an offense under the laws of another state or of the United States that would have been punishable as one of them if committed in this State",
    cond := [.ref (.norm "28F.3.2.a2.misd"), .ref (.norm "28F.3.2.a2.felony")],
    refs := [.stateCh .PE "43", .stateCh .PE "20", .stateCh .PE "21", .stateCh .PE "22", .stateCh .PE "25",
             .stateCh .PE "47", .stateCh .PE "32", .stateCh .HS "481", .stateCh .PE "34", .stateCh .LG "352",
             .stateCh .OC "455"],
    model := [``BusinessSOBVenues.priorDisqualifies, ``BusinessSOBVenues.OffenseGroup, ``BusinessSOBVenues.charged_disqualifies, ``BusinessSOBVenues.unlisted_never],
    issues := [.differs (.county 28 a22 [3]) "D040" "only the Applicant's own record counts; the Class 1 ground also reaches officers, directors and partners of an entity applicant",
               .ambiguous "whether the look-back clauses joined by \"and,\" also limit \"currently charged\"; the rules block reads a pending charge as disqualifying by itself"] },
  { id := "28F.3.2.a2.misd", src := s28 a32 [16], kind := .construction,
    act := "the Sec 3.2(a)(2) ground applies to a misdemeanor if less than two years has elapsed since the date of the violation, or of the conviction, or of the date of release from confinement imposed by the conviction, whichever is the later date",
    vals := [⟨"time elapsed since the later of violation, conviction or release (misdemeanor)", .lt (qty 2 .year)⟩],
    model := [``BusinessSOBVenues.latestDay, ``BusinessSOBVenues.lookbackDays, ``BusinessSOBVenues.yearDays] },
  { id := "28F.3.2.a2.felony", src := s28 a32 [17], kind := .construction,
    act := "the Sec 3.2(a)(2) ground applies to a felony if less than five years has elapsed since the date of the violation, or conviction, or the date of release from confinement imposed by the conviction, whichever is the later date",
    vals := [⟨"time elapsed since the later of violation, conviction or release (felony)", .lt (qty 5 .year)⟩],
    model := [``BusinessSOBVenues.latestDay, ``BusinessSOBVenues.lookbackDays, ``BusinessSOBVenues.yearDays] },
  { id := "28F.3.2.a3.misleading", src := s28 a32 [1, 18], kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit",
    cond := [.fact "the Applicant made a misleading statement in, provided false, fraudulent, or untruthful information in, and/or withheld pertinent information in the application for a Class 2 SOB Permit"],
    model := [``BusinessSOBVenues.mustDeny] },
  { id := "28F.3.2.a4.age", src := s28 a32 [1, 19], kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit", cond := [.cmp "age of the Applicant" (.lt (qty 18 .year))],
    model := [``BusinessSOBVenues.mustDeny, ``BusinessSOBVenues.minor_denied] },
  { id := "28F.3.2.a5.denied", src := s28 a32 [1, 20], kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit",
    cond := [.fact "the Applicant has had a Class 1 or Class 2 SOB Permit denied within the 365 day period immediately preceding the date the application was filed"],
    vals := [⟨"look-back for a prior denial", .eq (qty 365 .day)⟩],
    model := [``BusinessSOBVenues.within365] },
  { id := "28F.3.2.a6.revoked", src := s28 a32 [1, 21], kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit",
    cond := [.fact "the Applicant has had a Class 1 or Class 2 SOB Permit revoked within the 365 day period immediately preceding the date the application was filed"],
    vals := [⟨"look-back for a prior revocation", .eq (qty 365 .day)⟩],
    model := [``BusinessSOBVenues.within365] },
  { id := "28F.3.2.a7.sued", src := s28 a32 [1, 22], kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit",
    cond := [.fact "the Applicant has been sued pursuant to Chapter 125 of the Texas Civil Practices & Remedies Code within five years immediately preceding the date the application was filed"],
    vals := [⟨"look-back for a Chapter 125 suit", .eq (qty 5 .year)⟩],
    refs := [.stateCh .CP "125"],
    model := [``BusinessSOBVenues.suedWithinFive, ``BusinessSOBVenues.sued_without_judgment_denies],
    issues := [.differs (.county 28 a22 [25]) "D040" "being sued suffices; the Class 1 ground needs a business the applicant operated to have been sued with judgment entered against it"] },
  { id := "28F.3.2.a8.fee", src := s28 a32 [1, 23], kind := .obligation, who := adm,
    act := "deny a Class 2 SOB Permit",
    cond := [.fact "an application or renewal fee required by these Regulations has not been paid"],
    model := [``BusinessSOBVenues.mustDeny] },
  { id := "28F.3.2.b.notice", src := s28 a32 [24], kind := .deadline, who := adm, whom := some (.role "Applicant(s)"),
    act := "document the reason for denial in a denial letter and provide notice to the Applicant(s) by certified mail or e-mail",
    cond := [.fact "any of the stated events or conditions providing a basis for denial of a Class 2 SOB Permit have occurred"],
    timing := [.within (qty 30 .day) "the date on which the denial letter was drafted by the SOB Permit Administrator"],
    model := [``BusinessSOBVenues.noticeTimely],
    issues := [.differs (.county 28 a22 [26]) "D040" "notice by certified mail or e-mail, not by posting on an entrance door"] },
  { id := "28F.3.2.b.reasons", src := s28 a32 [24], kind := .obligation, who := adm,
    act := "state in the denial letter the reason(s) for the action" },
  -- § 3.3 revocation or suspension
  { id := "28F.3.3.a.grounds", src := s28 a33 (lns 1 7), kind := .obligation, who := adm, whom := some ownerEmp,
    act := "revoke or suspend a Class 2 SOB Permit",
    cond := [.any [.fact "a SOB Owner or Employee has violated, or is not in compliance with, any applicable Section or Subsection of these Regulations",
                   .fact "a SOB Owner or Employee failed to display on his/her person at all times while on the premises of a SOB a current valid Class 2 SOB Permit",
                   .fact "a SOB Owner or Employee violated any of the offenses described in Subsection 3.2(a)(2)",
                   .fact "a SOB Owner or Employee is found on the premises of a SOB in Harris County, and providing services to that SOB, without a Class 2 Permit for that location",
                   .fact "a SOB Owner or Employee made a misleading statement in, provided false, fraudulent, or untruthful information in, and/or withheld pertinent information in the application for a Class 2 SOB Permit",
                   .fact "the Class 2 SOB Permit should not have been issued pursuant to these Regulations"]],
    refs := [.county 28 a32 (lns 3 17)],
    model := [``BusinessSOBVenues.RevocationGround, ``BusinessSOBVenues.class2Action],
    issues := [.differs (.county 28 bh33 [2]) "D224" "line 2: \"SOB\" for \"Boarding Home\"",
               .differs (.county 28 bh23 [2]) "D215" "line 6: the misleading-application ground is a SOB Owner's or Employee's, for a Class 2 SOB Permit"] },
  { id := "28F.3.3.b.mandatory", src := s28 a33 [8], kind := .obligation, who := adm,
    act := "revoke the Class 2 SOB Permit of a SOB Owner or SOB Employee found to be in violation of Subsection 3.3(a)",
    refs := [.norm "28F.3.3.a.grounds"],
    model := [``BusinessSOBVenues.class2Action, ``BusinessSOBVenues.class2_suspension_unreachable],
    issues := [.conflict (.norm "28F.3.3.a.grounds") "revocation is mandatory for every (a) ground, so the \"or suspended\" of (a), the suspension powers of Sec 3.4(g) and the \"may be grounds for ... suspension\" of Secs 6.2 and 6.3 cannot be reached through Sec 3.3"] },
  { id := "28F.3.3.c.notice", src := s28 a33 [9], kind := .deadline, who := adm, whom := some ownerEmp,
    act := "document the violation in a revocation or suspension letter and provide notice to the SOB Owner or SOB Employee via certified mail or e-mail",
    cond := [.fact "any of the stated events or conditions providing a basis for revocation or suspension of a Class 2 SOB Permit have occurred"],
    timing := [.within (qty 30 .day) "the date on which the revocation or suspension letter was drafted by the SOB Permit Administrator"],
    model := [``BusinessSOBVenues.noticeTimely],
    issues := [.typo "\"provide notice the SOB Owner or SOB Employee\" lacks \"to\""],
    hence := ["28F.3.3.c.final"] },
  { id := "28F.3.3.c.reasons", src := s28 a33 [9], kind := .obligation, who := adm,
    act := "state in the revocation or suspension letter the reason(s) for the action" },
  { id := "28F.3.3.c.final", src := s28 a33 [9], kind := .procedure, who := adm,
    act := "a revocation or suspension of a Class 2 SOB Permit becomes final on the seventh day after the letter is mailed via certified mail",
    timing := [.other "on the seventh day after the revocation or suspension letter is mailed via certified mail"],
    vals := [⟨"days from mailing to finality", .eq (qty 7 .day)⟩],
    model := [``BusinessSOBVenues.finalDay, ``BusinessSOBVenues.final_before_appeal_window],
    issues := [.gap "finality runs from certified mailing, but notice may be given by e-mail alone; when an e-mailed action becomes final is not said",
               .conflict (.county 28 a34 [2]) "final on day 7 after mailing while a hearing may be requested until day 30 after transmission"] },
  -- § 3.4 appeals (D041: differs from Sec 2.4)
  { id := "28F.3.4.a.request", src := s28 a34 [1], kind := .procedure, who := .role "Applicant or SOB Owner/Employees",
    act := "make a written request for a hearing before a hearing examiner appointed by the Harris County Commissioners Court",
    cond := [.fact "the SOB Permit Administrator denies a Class 2 SOB Permit Application, revokes a Class 2 SOB Permit, or suspends a Class 2 SOB Permit"],
    issues := [.differs (.county 28 a24 [1]) "D041" "Class 2 permit; the appellant is \"the Applicant or SOB Owner/Employees\""] },
  { id := "28F.3.4.a.appoint", src := s28 a34 [1], kind := .power, who := .commissionersCourt,
    act := "appoint the hearing examiner who hears Class 2 SOB Permit appeals",
    model := [``BusinessSOBVenues.examinerQualified] },
  { id := "28F.3.4.a.impartial", src := s28 a34 [1], kind := .eligibility, who := examiner,
    act := "qualification of the hearing examiner for a Class 2 SOB Permit appeal",
    cond := [.fact "the hearing examiner has not participated in any investigation of the alleged grounds for denial, revocation, or suspension of the Class 2 SOB Permit"],
    model := [``BusinessSOBVenues.examinerQualified] },
  { id := "28F.3.4.b.deadline", src := s28 a34 [2], kind := .deadline, who := .role "Applicant or SOB Owner/Employees", whom := some adm,
    act := "deliver the request for a hearing, in writing, to the SOB Permit Administrator",
    timing := [.within (qty 30 .day) "the date when the denial, revocation, or suspension letter was transmitted by the SOB Permit Administrator"],
    model := [``BusinessSOBVenues.requestTimely],
    issues := [.differs (.county 28 a24 [2]) "D041" "the 30 days run from transmission of the letter, not from posting on an entrance door"],
    lest := ["28F.3.4.b.waiver"] },
  { id := "28F.3.4.b.waiver", src := s28 a34 [2], kind := .procedure, who := .role "Applicant or SOB Owner/Employees",
    act := "the appellant waives the right to a Class 2 SOB Permit appeal hearing",
    cond := [.fact "the request is not timely received by the SOB Permit Administrator"],
    model := [``BusinessSOBVenues.requestTimely] },
  { id := "28F.3.4.c.rights", src := s28 a34 [3], kind := .permission, who := owners2,
    act := "present evidence, cross-examine witnesses, and be represented by legal counsel at the hearing",
    model := [``BusinessSOBVenues.HearingRules, ``BusinessSOBVenues.hearingRules] },
  { id := "28F.3.4.c.evidence", src := s28 a34 [3], kind := .construction,
    act := "the formal rules of evidence do not apply at the Class 2 SOB Permit appeal hearing",
    model := [``BusinessSOBVenues.hearingRules] },
  { id := "28F.3.4.d.reporter", src := s28 a34 [4], kind := .obligation, who := owners2,
    act := "provide a court reporter and an interpreter if necessary for the Class 2 SOB Permit appeal hearings before the hearing examiner",
    model := [``BusinessSOBVenues.hearingRules] },
  { id := "28F.3.4.e.present", src := s28 a34 [5], kind := .obligation, who := owners2,
    act := "be present in person at the Class 2 SOB Permit appeal hearings",
    lest := ["28F.3.4.e.absent"] },
  { id := "28F.3.4.e.absent", src := s28 a34 [5], kind := .procedure,
    act := "the denial or revocation of the Class 2 SOB Permit is automatically upheld",
    cond := [.fact "the Applicant or SOB Owner/Employee is not present in person at the Class 2 SOB Permit appeal hearing"],
    model := [``BusinessSOBVenues.absenceUpholds, ``BusinessSOBVenues.absence_silent_on_suspension],
    issues := [.gap "what happens to an absent appellant's suspension is not said",
               .differs (.county 28 a24 [5]) "D041" "the action is \"automatically upheld\" (Class 1: the permit is \"automatically denied or revoked\")"] },
  { id := "28F.3.4.f.denial", src := s28 a34 [6], kind := .power, who := examiner,
    act := "uphold or reverse the denial of a Class 2 SOB Permit",
    model := [``BusinessSOBVenues.rulingAllowed, ``BusinessSOBVenues.denial_no_suspension] },
  { id := "28F.3.4.g.suspension", src := s28 a34 [7], kind := .power, who := examiner,
    act := "uphold, reverse, or modify the suspension of a Class 2 SOB Permit by ordering a shorter or longer suspension",
    model := [``BusinessSOBVenues.rulingAllowed] },
  { id := "28F.3.4.h.revocation", src := s28 a34 [8], kind := .power, who := examiner,
    act := "uphold, modify or reverse the revocation of a Class 2 SOB Permit and instead order a suspension",
    except := [.fact "the hearing examiner finds that a violation of a particular Section or Subsection has occurred and that the specific violation calls for mandatory revocation"],
    model := [``BusinessSOBVenues.rulingAllowed],
    issues := [.ambiguous "Sec 3.3(b) makes revocation mandatory for every Sec 3.3(a) ground, so whenever the revocation rests on Sec 3.3 the examiner may not substitute a suspension"] },
  { id := "28F.3.4.h.mandatory", src := s28 a34 [8], kind := .obligation, who := examiner,
    act := "strictly abide by the mandatory revocation and not retroactively modify or change the status of that revocation",
    cond := [.fact "the hearing examiner finds that a violation of a particular Section or Subsection of these Regulations has occurred and that the specific violation calls for mandatory revocation"],
    model := [``BusinessSOBVenues.mandatory_revocation_upheld_only] },
  { id := "28F.3.4.i.final", src := s28 a34 [9], kind := .construction,
    act := "the decision of the hearing examiner is final",
    issues := [.conflict (.county 28 a35 [1]) "called \"final\", yet Sec 3.5(a) lets the losing party appeal to district court"] },
  { id := "28F.3.4.j.order", src := s28 a34 [10], kind := .deadline, who := examiner,
    act := "issue a written order memorializing the hearing examiner's decision",
    timing := [.within (qty 30 .day) "the date of the Class 2 SOB permit appeal hearing"],
    model := [``BusinessSOBVenues.orderTimely],
    hence := ["28F.3.4.j.distribute"] },
  { id := "28F.3.4.j.distribute", src := s28 a34 [10], kind := .obligation, who := .inferred examiner,
    act := "distribute the written order to the Applicant or SOB Employee, and the SOB Permit Administrator, via certified mail or email",
    issues := [.gap "the order goes to \"the Applicant or SOB Employee\"; a SOB Owner who appealed is not named",
               .gap "who distributes the order is not said (passive voice); read as the hearing examiner, who issues the written order in the sentence before"] },
  { id := "28F.3.4.k.nowork", src := s28 a34 [11], kind := .prohibition, who := owners2,
    act := "work at any SOB during the pendency of an appeal to the hearing examiner",
    model := [``BusinessSOBVenues.mayWorkPendingExaminer],
    lest := ["28F.3.3.a.grounds"], issues := [.gap "the general Class A misdemeanor and injunction of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations: a person who violates a regulation adopted under LGC ch. 243) are in another shard, so they are not linked here; this section recites no penalty of its own"] },
  -- § 3.5 (lines 1-2 SameAs Sec 2.5)
  { id := "28F.3.5.c.won", src := s28 a35 [3], kind := .permission, who := owners2,
    act := "resume employment and work at a SOB in Harris County during the pendency of an appeal to the district court",
    cond := [.fact "the Applicant's or SOB Owner/Employee's appeal to the hearing examiner is successful"],
    model := [``BusinessSOBVenues.mayWork3_5c, ``BusinessSOBVenues.court_appeal_work_conflict],
    issues := [.conflict (.county 28 a35 [4, 5]) "a winner before the examiner may work during the County's district court appeal, but (d) and (e) say no one may work pending an appeal to the district court for denial or for revocation"] },
  { id := "28F.3.5.d.denial", src := s28 a35 [4], kind := .prohibition, who := owners2,
    act := "work at a SOB in Harris County pending an appeal to the district court for denial of a Class 2 SOB Permit",
    model := [``BusinessSOBVenues.mayWork3_5def],
    lest := ["28F.3.3.a.grounds"], issues := [.gap "the general Class A misdemeanor and injunction of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations: a person who violates a regulation adopted under LGC ch. 243) are in another shard, so they are not linked here; this section recites no penalty of its own"] },
  { id := "28F.3.5.e.revocation", src := s28 a35 [5], kind := .prohibition, who := owners2,
    act := "work at a SOB in Harris County pending an appeal to the district court for revocation of a Class 2 SOB Permit",
    model := [``BusinessSOBVenues.mayWork3_5def],
    issues := [.gap "the general Class A misdemeanor and injunction of Sec 1.2 (Sec_1.2_Administration_Of_SOB_Regulations: a person who violates a regulation adopted under LGC ch. 243) are in another shard, so they are not linked here; this section recites no penalty of its own",
               .differs (.county 28 a35 [4]) "D270" "\"revocation\" for \"denial\"; same rule"],
    lest := ["28F.3.3.a.grounds"] },
  { id := "28F.3.5.f.suspension", src := s28 a35 [6], kind := .permission, who := owners2,
    act := "resume employment pending an appeal to the district court for suspension of a Class 2 SOB Permit",
    cond := [.fact "the suspension ordered by the hearing examiner has expired"],
    model := [``BusinessSOBVenues.mayWork3_5def] },
  -- § 3.6
  { id := "28F.3.6.a.reapply", src := s28 a36 [1], kind := .permission, who := .role "Applicant(s)",
    act := "reapply for a Class 2 SOB Permit after the hearing examiner's final ruling of the denial or revocation of a Class 2 SOB Permit",
    timing := [.after (qty 365 .day) "the date of the hearing examiner's ruling"],
    model := [``BusinessSOBVenues.mayReapply, ``BusinessSOBVenues.reapply_clears_365],
    issues := [.differs (.county 28 bh35) "D034" "adds \"the denial or\" and waits the expiration of 365 days instead of 180"] },
  { id := "28F.3.6.b.new", src := s28 a36 [2], kind := .construction,
    act := "the reapplication is considered a new application in regard to the timelines and fee established in Section 3.1",
    refs := [.county 28 a31],
    issues := [.differs (.county 28 a26 [2]) "D034" "unlike the Class 1 rule, no mention of distance requirements"] },
  -- § 3.7
  { id := "28F.3.7.a.renew", src := s28 a37 [1], kind := .permission, who := .role "Class 2 SOB Permit holder",
    act := "renew a Class 2 SOB Permit for the following year by filing a complete application of a Class 2 SOB Permit and paying the applicable fee set forth in these Regulations",
    timing := [.opensBefore (qty 90 .day) "the expiration of the current permit"],
    vals := [⟨"renewal window opens before expiration", .eq (qty 90 .day)⟩,
             ⟨"renewal fee", .eq (.param "applicable Class 2 SOB Permit fee" adm)⟩],
    model := [``BusinessSOBVenues.renewalWindowOpen],
    issues := [.differs (.county 28 bh36) "D035" "drops \"before expiration of the current permit\" from the filing window"] },
  { id := "28F.3.7.b.same", src := s28 a37 [2], kind := .construction,
    act := "a renewal application is subject to the same requirements in these Regulations as are required for a Class 2 SOB Permit application",
    refs := [.county 28 a31] },
  { id := "28F.3.7.b.continue", src := s28 a37 [2], kind := .effective,
    act := "the previous Class 2 SOB Permit remains in effect until the SOB Permit Administrator makes a determination whether the Class 2 SOB Permit will be renewed",
    cond := [.fact "the completed renewal application was submitted within the 90 day period"],
    model := [``BusinessSOBVenues.permitInEffect, ``BusinessSOBVenues.timely_renewal_extends],
    issues := [.gap "no time limit is set for the Administrator's renewal determination"] },
  -- § 3.8
  { id := "28F.3.8.a.valid", src := s28 a38 [1], kind := .validity,
    act := "a Class 2 SOB Permit is valid for 365 days", timing := [.lasting (qty 365 .day)],
    model := [``BusinessSOBVenues.validityDays] },
  { id := "28F.3.8.b.issue", src := s28 a38 [2], kind := .obligation, who := adm, whom := some (.role "Applicant"),
    act := "issue the Applicant a Class 2 SOB Permit",
    cond := [.fact "the application process is complete and the Applicant has met all the requirements set forth in these Regulations"],
    model := [``BusinessSOBVenues.mustIssue],
    issues := [.differs (.county 28 bh37 [2]) "D225" "\"SOB\" for \"Boarding Home\"; same rule"] },
  { id := "28F.3.8.c.contents", src := s28 a38 (lns 3 9), kind := .standard, who := adm,
    act := "the Class 2 SOB Permit contains: the date the Permit was issued; the date the Permit expires; the name of the SOB Owner/Employee; a color photo of the SOB Owner/Employee; the name and physical address of the SOB(s) the SOB Owner/Employee is permitted to work at; and the signature of the SOB Permit Administrator",
    model := [``BusinessSOBVenues.PermitContents, ``BusinessSOBVenues.contentsComplete] },
  { id := "28F.3.8.d.copy", src := s28 a38 [10], kind := .obligation, who := adm,
    act := "keep a signed copy of the Class 2 SOB Permit for the SOB Permit Administrator's records",
    model := [``BusinessSOBVenues.mustIssue],
    issues := [.differs (.county 28 a28 [12]) "D261" "Class 2 instead of Class 1; same duty"] }]

def class2SameAs : List SameAs := [
  { src := s28 a35 [1], canon := s28 a25 [1], cluster := "D259" },
  { src := s28 a35 [2], canon := s28 a25 [2], cluster := "D260" }]

def class2Asides : List Aside := [
  hist a31 18, hist a32 25, hist a33 10, hist a34 12, hist a35 7, hist a36 3, hist a37 3, hist a38 11]

/-! ## 28F §§ 4–9: venues, Massage Parlors, additional regulations -/

def venues : List Norm := [
  -- § 4.1
  { id := "28F.4.1.scope", src := s28 a41 [1], kind := .construction,
    act := "the Sec 4.1 definition applies \"as used in this Subsection\"",
    issues := [.ambiguous "Secs 2.11 and 2.12 use \"Adult Motel\" \"as defined in these regulations\", but this definition is limited to \"this Subsection\""] },
  { id := "28F.4.1.adultMotel", src := s28 a41 (lns 2 4), kind := .definition, term := "Adult Motel",
    act := "a hotel, motel, or similar commercial establishment which (1) offers accommodations to the public for any form of consideration; provides patrons with closed-circuit television transmissions, cable television transmissions, subscriber programming, any disk or other physical medium that allows an image to be displayed on a computer or other video screen and any image transmitted to a computer or other video screen by telephone line, cable, satellite transmission, or other method, films, motion pictures, video cassettes, slides, or other photographic reproductions characterized by the depiction or description of \"specified sexual activities\" or \"specified anatomical areas\"; and has a sign visible from the public right-of-way which advertises the availability of this type of material; and (2) regularly offers a sleeping room for rent for a period of time that is less than ten (10) hours",
    vals := [⟨"rental period regularly offered", .lt (qty 10 .hour)⟩],
    refs := [.county 28 a14 (lns 43 52)],
    model := [``BusinessSOBVenues.Lodging, ``BusinessSOBVenues.isAdultMotel] },
  { id := "28F.4.1.primafacie", src := s28 a41 [5], kind := .construction,
    act := "evidence that a sleeping room in a hotel, motel, or similar commercial establishment has been rented and vacated two or more times in a period of time that is less than 10 hours constitutes prima facie evidence that the business is an Adult Motel",
    cond := [.cmp "times a sleeping room was rented and vacated" (.ge (qty 2 .count)),
             .cmp "period in which it was rented and vacated" (.lt (qty 10 .hour))],
    model := [``BusinessSOBVenues.primaFacieAdultMotel] },
  -- § 4.2 (canonical D042)
  { id := "28F.4.2.permit", src := s28 a42 [1], kind := .prohibition, who := .anyPerson,
    act := "operate an Adult Motel in Harris County that has not been issued a valid Class 1 SOB Permit",
    refs := [.norm "28F.4.1.adultMotel"],
    model := [``BusinessSOBVenues.violates4_2, ``BusinessSOBVenues.venueClass1Rule],
    lest := ["28F.4.2.classA", "28F.4.2.injunction"] },
  classA "28F.4.2.classA" (s28 a42 [2]) "Sec 4.2 (Adult Motel Class 1 SOB Permit)" (model := mVenA),
  injunct "28F.4.2.injunction" (s28 a42 [3]) "Sec 4.2 (Adult Motel Class 1 SOB Permit)" (model := mVenInj),
  -- § 4.4 (canonical D043)
  { id := "28F.4.4.permit", src := s28 a44 [1], kind := .prohibition, who := ownerEmp,
    act := "work at, be employed by, and/or provide service to an Adult Motel without being issued a valid Class 2 SOB Permit",
    model := [``BusinessSOBVenues.venueClass2Rule, ``BusinessSOBVenues.violatesVenueClass2],
    issues := [.typo "Sec 4 has no Sec 4.3: the numbering skips from 4.2 to 4.4"],
    lest := ["28F.4.4.classA", "28F.4.4.injunction", "28F.4.4.sanction", "28F.3.3.a.grounds"] },
  classA "28F.4.4.classA" (s28 a44 [2]) "Sec 4.4 (Adult Motel Class 2 SOB Permit)" (model := mVenA),
  injunct "28F.4.4.injunction" (s28 a44 [3]) "Sec 4.4 (Adult Motel Class 2 SOB Permit)" (model := mVenInj),
  mustRevoke "28F.4.4.sanction" (s28 a44 [4]) "Sec 4.4 (Adult Motel Class 2 SOB Permit)" "an Adult Motel's Class 1 SOB Permit"
    (model := [``BusinessSOBVenues.sanction]),
  -- § 4.5
  { id := "28F.4.5.a.id", src := s28 a45 [1], kind := .prohibition, who := .role "Adult Motel",
    act := "provide lodging to any guest/customer who does not present a valid government issued photo identification confirming the identity of the guest/customer; the requirement extends to all guests/customers, including individuals who intend to lodge in the same room",
    model := [``BusinessSOBVenues.mayLodge],
    lest := ["28F.4.5.c.classA", "28F.4.5.d.injunction", "28F.4.5.e.sanction", "28F.2.3.a.power"] },
  { id := "28F.4.5.b.copy", src := s28 a45 [2], kind := .obligation, who := .role "Adult Motel",
    act := "make a photocopy of every guest's/customer's valid government issued photo identification and maintain the information for one calendar year",
    timing := [.lasting (qty 1 .year)],
    model := [``BusinessSOBVenues.idRecordRequired],
    issues := [.ambiguous "\"one calendar year\" may mean 365 days from lodging or to the end of the calendar year; the rules block reads 365 days"],
    lest := ["28F.4.5.c.classA", "28F.4.5.d.injunction", "28F.4.5.e.sanction", "28F.2.3.a.power"] },
  { id := "28F.4.5.b.organize", src := s28 a45 [2], kind := .standard, who := .role "Adult Motel",
    act := "the identification records are organized by the day the guest/customer was provided lodging at the Adult Motel",
    lest := ["28F.4.5.c.classA", "28F.4.5.d.injunction", "28F.4.5.e.sanction", "28F.2.3.a.power"] },
  { id := "28F.4.5.b.available", src := s28 a45 [2], kind := .obligation, who := .role "Adult Motel", whom := some .lawEnforcement,
    act := "make the identification records available to law enforcement upon request",
    timing := [.upon "a request by law enforcement"],
    lest := ["28F.4.5.c.classA", "28F.4.5.d.injunction", "28F.4.5.e.sanction", "28F.2.3.a.power"] },
  classA "28F.4.5.c.classA" (s28 a45 [3]) "Sec 4.5 (check-in requirements)" (issues := [refused "D262" c262 "Sec 4.5"]) (model := mVenA),
  injunct "28F.4.5.d.injunction" (s28 a45 [4]) "Sec 4.5 (check-in requirements)" (issues := [refused "D263" c263 "Sec 4.5"]) (model := mVenInj),
  mayGround "28F.4.5.e.sanction" (s28 a45 [5]) "Sec 4.5 (check-in requirements)" "an Adult Motel's Class 1 SOB Permit"
    (issues := [mayVsShall, .differs (.county 28 a29 [4]) "D264" "the permit is \"an Adult Motel's\" Class 1 SOB Permit"])
    (model := [``BusinessSOBVenues.sanction]),
  -- § 4.6
  { id := "28F.4.6.cumulative", src := s28 a46 [1], kind := .scope,
    act := "the requirements and provisions for Adult Motels are in addition to the requirements in Section 2 of these Regulations",
    refs := [.county 28 a2h],
    model := [``BusinessSOBVenues.subjectToSection2, ``BusinessSOBVenues.venue_rules_cumulative],
    issues := [.typo "the provision's anchor and heading read \"Sec Sec 4.6\""] },
  -- § 5.1
  { id := "28F.5.1.scope", src := s28 a51 [1], kind := .construction,
    act := "the Sec 5.1 definition applies \"as used in this Subsection\"" },
  { id := "28F.5.1.adultCabaret", src := s28 a51 [2], kind := .definition, term := "Adult Cabaret",
    act := "a commercial establishment which has live performances which are characterized by the exposure of any portion of the areola of the breast and intended to provide sexual stimulation or gratification",
    model := [``BusinessSOBVenues.isAdultCabaret] },
  -- § 5.2(1) (D042 differs)
  { id := "28F.5.2.1.permit", src := s28 a52a [1], kind := .prohibition, who := .anyPerson,
    act := "operate an Adult Cabaret in Harris County that has not been issued a Class 1 SOB Permit",
    refs := [.norm "28F.5.1.adultCabaret"],
    model := [``BusinessSOBVenues.venueClass1Rule],
    issues := [.differs (.county 28 a42) "D042" "Adult Cabaret for Adult Motel; drops \"valid\" before Class 1 SOB Permit",
               .typo "Sec 5 has two sections numbered 5.2 (history: § 5.2(1) and § 5.2(2))"],
    lest := ["28F.5.2.1.classA", "28F.5.2.1.injunction"] },
  classA "28F.5.2.1.classA" (s28 a52a [2]) "Sec 5.2(1) (Adult Cabaret Class 1 SOB Permit)" (model := mVenA),
  injunct "28F.5.2.1.injunction" (s28 a52a [3]) "Sec 5.2(1) (Adult Cabaret Class 1 SOB Permit)" (model := mVenInj),
  -- § 5.2(2) (D043 differs)
  { id := "28F.5.2.2.permit", src := s28 a52b [1], kind := .prohibition, who := ownerEmp,
    act := "work at, be employed by, and/or provide service to an Adult Cabaret without being issued a Class 2 SOB Permit",
    model := [``BusinessSOBVenues.venueClass2Rule, ``BusinessSOBVenues.violatesVenueClass2],
    issues := [.differs (.county 28 a44) "D043" "Adult Cabaret for Adult Motel; drops \"valid\""],
    lest := ["28F.5.2.2.classA", "28F.5.2.2.injunction", "28F.5.2.2.sanction", "28F.3.3.a.grounds"] },
  classA "28F.5.2.2.classA" (s28 a52b [2]) "Sec 5.2(2) (Adult Cabaret Class 2 SOB Permit)" (model := mVenA),
  injunct "28F.5.2.2.injunction" (s28 a52b [3]) "Sec 5.2(2) (Adult Cabaret Class 2 SOB Permit)" (model := mVenInj),
  mustRevoke "28F.5.2.2.sanction" (s28 a52b [4]) "Sec 5.2(2) (Adult Cabaret Class 2 SOB Permit)" "an Adult Cabaret's Class 1 SOB Permit"
    (model := [``BusinessSOBVenues.sanction]),
  -- § 5.3 (canonical D044)
  { id := "28F.5.3.hours", src := s28 a53 [1], kind := .prohibition, who := .role "Adult Cabaret",
    act := "operate between the hours of 2:00 a.m. and 10:00 a.m.",
    cond := [.time (.daily (.clock 200) (.clock 1000))],
    model := [``BusinessSOBVenues.closedHour, ``BusinessSOBVenues.violatesHours, ``BusinessSOBVenues.motels_no_hours],
    issues := [.ambiguous "whether operating at exactly 2:00 a.m. or 10:00 a.m. is \"between\" the hours is not said; the rules block reads [2:00, 10:00)"],
    lest := ["28F.5.3.classA", "28F.5.3.injunction", "28F.5.3.sanction", "28F.2.3.a.power"] },
  classA "28F.5.3.classA" (s28 a53 [2]) "Sec 5.3 (Adult Cabaret hours of operation)" (model := mVenA),
  injunct "28F.5.3.injunction" (s28 a53 [3]) "Sec 5.3 (Adult Cabaret hours of operation)" (model := mVenInj),
  mayGround "28F.5.3.sanction" (s28 a53 [4]) "Sec 5.3 (hours of operation)" "an Adult Cabaret's Class 1 SOB Permit"
    (issues := [mayVsShall]) (model := [``BusinessSOBVenues.sanction]),
  -- § 5.4
  { id := "28F.5.4.nudity", src := s28 a54 [1], kind := .prohibition, who := .role "Adult Cabaret",
    act := "allow a SOB Owner, SOB Employee, or any other person who provides service to an Adult Cabaret to appear in a state of nudity in an area of the Adult Cabaret which can be viewed from the public right-of-way",
    refs := [.county 28 a14 [53]],
    model := [``BusinessSOBVenues.violates5_4],
    lest := ["28F.5.4.classA", "28F.5.4.injunction", "28F.5.4.sanction", "28F.2.3.a.power"] },
  classA "28F.5.4.classA" (s28 a54 [2]) "Sec 5.4 (public right-of-way)" (issues := [refused "D262" c262 "Sec 5.4"]) (model := mVenA),
  injunct "28F.5.4.injunction" (s28 a54 [3]) "Sec 5.4 (public right-of-way)" (issues := [refused "D263" c263 "Sec 5.4"]) (model := mVenInj),
  mayGround "28F.5.4.sanction" (s28 a54 [4]) "Sec 5.4 (public right-of-way)" "an Adult Cabaret's Class 1 SOB Permit"
    (issues := [mayVsShall, .differs (.county 28 a29 [4]) "D264" "\"Any violation\"; the permit is \"an Adult Cabaret's\""])
    (model := [``BusinessSOBVenues.sanction]),
  -- § 5.5
  { id := "28F.5.5.cumulative", src := s28 a55 [1], kind := .scope,
    act := "the requirements and provisions for Adult Cabarets are in addition to the requirements in Section 2 of these Regulations",
    refs := [.county 28 a2h],
    model := [``BusinessSOBVenues.subjectToSection2],
    issues := [.differs (.county 28 a46 [1]) "D271" "Adult Cabarets for Adult Motels"] },
  -- § 6.1
  { id := "28F.6.1.scope", src := s28 a61 [1], kind := .construction,
    act := "the Sec 6.1 definition applies \"as used in this Subsection\"" },
  { id := "28F.6.1.entertainer", src := s28 a61 [2], kind := .definition, term := "Adult Cabaret Entertainer",
    act := "an employee and/or independent contractor of an Adult Cabaret who offers a service and/or sells, rents, or exhibits devices or other items intended to provide sexual stimulation or sexual gratification",
    model := [``BusinessSOBVenues.isEntertainer] },
  -- § 6.2
  { id := "28F.6.2.display", src := s28 a62 [1], kind := .obligation, who := .role "Adult Cabaret Entertainer",
    act := "at all times display on their person their Class 2 SOB Permit while on the premises of an Adult Cabaret",
    model := [``BusinessSOBVenues.violates6_2],
    lest := ["28F.6.2.classA", "28F.6.2.injunction", "28F.6.2.sanction", "28F.3.3.a.grounds"] },
  classA "28F.6.2.classA" (s28 a62 [2]) "Sec 6.2 (Class 2 SOB Permit displayed)" (issues := [refused "D262" c262 "Sec 6.2"]) (model := mVenA),
  injunct "28F.6.2.injunction" (s28 a62 [3]) "Sec 6.2 (Class 2 SOB Permit displayed)" (issues := [refused "D263" c263 "Sec 6.2"]) (model := mVenInj),
  mayGround "28F.6.2.sanction" (s28 a62 [4]) "Sec 6.2 (display)" "an Adult Cabaret Entertainer's Class 2 SOB Permit"
    (issues := [mayVsShall false, .differs (.county 28 a29 [4]) "D264" "the permit is an Adult Cabaret Entertainer's Class 2 SOB Permit"])
    (model := [``BusinessSOBVenues.sanction, ``BusinessSOBVenues.entertainer_suspension_conflict]),
  -- § 6.3
  { id := "28F.6.3.sixfeet", src := s28 a63 [1], kind := .prohibition, who := .role "Adult Cabaret Entertainer",
    act := "perform at an Adult Cabaret within six feet of the nearest patron",
    vals := [⟨"distance from the nearest patron while performing", .lt (qty 6 .foot)⟩],
    model := [``BusinessSOBVenues.violates6_3],
    issues := [.ambiguous "\"within six feet\" is read as closer than six feet; whether exactly six feet is within is not said"],
    lest := ["28F.6.3.classA", "28F.6.3.injunction", "28F.6.3.sanction", "28F.3.3.a.grounds"] },
  classA "28F.6.3.classA" (s28 a63 [2]) "Sec 6.3 (six feet rule)" (issues := [refused "D262" c262 "Sec 6.3"]) (model := mVenA),
  injunct "28F.6.3.injunction" (s28 a63 [3]) "Sec 6.3 (six feet rule)" (issues := [refused "D263" c263 "Sec 6.3"]) (model := mVenInj),
  mayGround "28F.6.3.sanction" (s28 a63 [4]) "Sec 6.3 (six feet rule)" "an Adult Entertainer's Class 2 SOB Permit"
    (issues := [mayVsShall false, .differs (.county 28 a29 [4]) "D264" "\"Any violation\"; the permit is \"an Adult Entertainer's\" Class 2 SOB Permit",
                .dangling "\"Adult Entertainer\" is not defined; read as Adult Cabaret Entertainer (Sec 6.1)"])
    (model := [``BusinessSOBVenues.sanction, ``BusinessSOBVenues.entertainer_suspension_conflict]),
  -- § 6.4
  { id := "28F.6.4.conduct", src := s28 a64 (lns 1 7), kind := .prohibition, who := .role "Adult Cabaret Entertainer",
    act := "exposing any portions of the pubic region, genitals, vulva, and/or anus on the premises of an Adult Cabaret; engaging in sexual intercourse, masturbation, sodomy, oral copulation, flagellation or any other public sexual acts on the premises of an Adult Cabaret; engaging in prostitution, promotion of prostitution, or aggravated promotion of prostitution as defined by the Texas Penal Code; engaging in compelling prostitution as defined by the Texas Penal Code; engaging in trafficking of person(s) as described by Section 20A.02 of the Texas Penal Code; or engaging in sexual conduct or performance by a child as described by Section 43.25 of the Texas Penal Code",
    refs := [.stateCh .PE "43", .state .PE "20A.02", .state .PE "43.25"],
    model := [``BusinessSOBVenues.EntertainerConduct, ``BusinessSOBVenues.prohibited6_4],
    issues := [.differs (.county 28 a214 [2]) "D267" "prohibits the entertainer from \"engaging in\" the offense, where Sec 2.14 requires the SOB to prevent or abate it",
               .differs (.county 28 a214 [5]) "D268" "\"engaging in\" trafficking; \"or\" for \"and/or\"",
               .differs (.county 28 a214 [6]) "D269" "\"engaging in\" sexual conduct or performance by a child",
               .typo "line 2 reads \"and or anus\""],
    lest := ["28F.6.4.classA", "28F.6.4.injunction", "28F.6.4.sanction", "28F.3.3.a.grounds"] },
  classA "28F.6.4.classA" (s28 a64 [8]) "Sec 6.4 (prohibited conduct)" (issues := [refused "D262" c262 "Sec 6.4"]) (model := mVenA),
  injunct "28F.6.4.injunction" (s28 a64 [9]) "Sec 6.4 (prohibited conduct)" (issues := [refused "D263" c263 "Sec 6.4"]) (model := mVenInj),
  mustRevoke "28F.6.4.sanction" (s28 a64 [10]) "Sec 6.4 (prohibited conduct)" "an Adult Entertainer's Class 2 SOB Permit"
    (issues := [.differs (.county 28 a210 [8]) "D265" "the permit is \"an Adult Entertainer's\" Class 2 SOB Permit",
                .dangling "\"Adult Entertainer\" is not defined; read as Adult Cabaret Entertainer (Sec 6.1)"])
    (model := [``BusinessSOBVenues.sanction]),
  -- § 7.1
  { id := "28F.7.1.scope", src := s28 a71 [1], kind := .construction,
    act := "the Sec 7.1 definitions apply \"as used in this Subsection\"",
    issues := [.ambiguous "Sec 2.11 refers to the devices of \"Section 7.1(a)(2)\", relying on this definition outside Sec 7"] },
  { id := "28F.7.1.arcade", src := s28 a71 (lns 2 4), kind := .definition, term := "Adult Arcades",
    act := "a commercial business to which the public is permitted or invited to interact with a device as follows: (1) coin-operated or slug-operated or electronically, electrically, or mechanically controlled still or motion picture machines, projectors, or other image-producing devices maintained to show images to five or fewer persons per machine at any one time, where the images are distinguished or characterized by the depiction or description of \"specified sexual activities\" or \"specified anatomical areas\"; or (2) a device or object including an anthropomorphic device or object designed for one or more persons to engage in specified sexual activities with the device or object",
    vals := [⟨"persons per machine at any one time", .le (qty 5 .count)⟩],
    refs := [.county 28 a14 (lns 43 52)],
    model := [``BusinessSOBVenues.isAdultArcade] },
  { id := "28F.7.1.bookstore", src := s28 a71 [5, 6], kind := .definition, term := "Adult Bookstore",
    act := "a commercial business to which the public is permitted or invited which, as its principal business purpose, offers for sale or rental for any form of consideration books, magazines, periodicals, or other printed matter, or photographs, films, motion pictures, video cassettes, or video reproductions, slides, or other visual representations which depict or describe \"specified sexual activities\" or \"specified anatomical areas\"",
    refs := [.county 28 a14 (lns 43 52)],
    model := [``BusinessSOBVenues.isAdultBookstore] },
  { id := "28F.7.1.theater", src := s28 a71 [7], kind := .definition, term := "Adult Theater",
    act := "a commercial establishment that regularly shows, for any form of consideration, films, motion pictures, video cassettes, slides or similar photographic reproductions which are characterized by the depiction or description of specified sexual activities or specified anatomical areas",
    refs := [.county 28 a14 (lns 43 52)],
    model := [``BusinessSOBVenues.isAdultTheater] },
  -- § 7.2 (D042 differs)
  { id := "28F.7.2.permit", src := s28 a72 [1], kind := .prohibition, who := .anyPerson,
    act := "operate an Adult Bookstore, Adult Theater, or an Adult Arcade in Harris County that has not been issued a Class 1 SOB Permit",
    model := [``BusinessSOBVenues.venueClass1Rule],
    issues := [.differs (.county 28 a42) "D042" "Adult Bookstore, Adult Theater or Adult Arcade for Adult Motel; drops \"valid\""],
    lest := ["28F.7.2.classA", "28F.7.2.injunction"] },
  classA "28F.7.2.classA" (s28 a72 [2]) "Sec 7.2 (Class 1 SOB Permit required)" (model := mVenA),
  injunct "28F.7.2.injunction" (s28 a72 [3]) "Sec 7.2 (Class 1 SOB Permit required)" (model := mVenInj),
  -- § 7.3
  { id := "28F.7.3.permit", src := s28 a73 [1], kind := .prohibition,
    who := .anyOf [.role "Adult Bookstore, Adult Theater or Adult Arcade SOB Owner", .role "Adult Bookstore, Adult Theater or Adult Arcade SOB Employee",
                   .role "Adult Bookstore, Adult Theater or Adult Arcade employee",
                   .role "any other person otherwise offering a service and/or selling, renting, or exhibiting devices or any other items intended to provide sexual stimulation or sexual gratification"],
    act := "work at, be employed by, and/or provide service to an Adult Bookstore or an Adult Arcade without being issued a Class 2 SOB Permit",
    model := [``BusinessSOBVenues.venueClass2Rule, ``BusinessSOBVenues.violatesVenueClass2, ``BusinessSOBVenues.theater_worker_gap_closed_by_3_1],
    issues := [.gap "the persons covered include Adult Theater workers, but the places of work named are only \"an Adult Bookstore or an Adult Arcade\"; Sec 3.1(a) still requires a Class 2 permit of Adult Theater workers"],
    lest := ["28F.7.3.classA", "28F.7.3.injunction", "28F.7.3.sanction", "28F.3.3.a.grounds"] },
  classA "28F.7.3.classA" (s28 a73 [2]) "Sec 7.3 (Class 2 SOB Permit)" (issues := [refused "D262" c262 "Sec 7.3"]) (model := mVenA),
  injunct "28F.7.3.injunction" (s28 a73 [3]) "Sec 7.3 (Class 2 SOB Permit)" (issues := [refused "D263" c263 "Sec 7.3"]) (model := mVenInj),
  mustRevoke "28F.7.3.sanction" (s28 a73 [4]) "Sec 7.3 (Class 2 SOB Permit)" "an Adult Bookstore, Adult Theater or an Adult Arcade's Class 1 SOB Permit"
    (model := [``BusinessSOBVenues.sanction]),
  -- § 7.4 (D044 differs)
  { id := "28F.7.4.hours", src := s28 a74 [1], kind := .prohibition, who := .role "Adult Bookstore, Adult Theater or Adult Arcade",
    act := "operate between the hours of 2 a.m. and 10:00 a.m.",
    cond := [.time (.daily (.clock 200) (.clock 1000))],
    model := [``BusinessSOBVenues.closedHour, ``BusinessSOBVenues.violatesHours],
    issues := [.differs (.county 28 a53 [1]) "D044" "Adult Bookstore, Adult Theater or Adult Arcade for Adult Cabaret; \"2 a.m.\" for \"2:00 a.m.\"; same hours"],
    lest := ["28F.7.4.classA", "28F.7.4.injunction", "28F.7.4.sanction", "28F.2.3.a.power"] },
  classA "28F.7.4.classA" (s28 a74 [2]) "Sec 7.4 (hours of operation)" (model := mVenA),
  injunct "28F.7.4.injunction" (s28 a74 [3]) "Sec 7.4 (hours of operation)" (model := mVenInj),
  mayGround "28F.7.4.sanction" (s28 a74 [4]) "Sec 7.4 (hours of operation)" "an Adult Bookstore's, Adult Theater's or an Adult Arcade's Class 1 SOB Permit"
    (issues := [mayVsShall]) (model := [``BusinessSOBVenues.sanction]),
  -- § 7.5
  { id := "28F.7.5.a.one", src := s28 a75 [1], kind := .standard, who := .role "Adult Bookstore or Adult Arcade",
    act := "viewing rooms and/or viewing booths within an Adult Bookstore or an Adult Arcade are occupied by no more than one person at any time",
    vals := [⟨"occupants of a viewing room or booth", .le (qty 1 .count)⟩],
    model := [``BusinessSOBVenues.Booth, ``BusinessSOBVenues.boothOk, ``BusinessSOBVenues.violates7_5, ``BusinessSOBVenues.booth_rules_skip_theaters],
    lest := ["28F.7.5.e.classA", "28F.7.5.f.injunction", "28F.7.5.g.sanction", "28F.2.3.a.power"] },
  { id := "28F.7.5.b.unlocked", src := s28 a75 [2], kind := .standard, who := .role "Adult Bookstore or Adult Arcade",
    act := "viewing rooms and/or viewing booths within an Adult Bookstore or an Adult Arcade are not locked at any time",
    model := [``BusinessSOBVenues.boothOk],
    lest := ["28F.7.5.e.classA", "28F.7.5.f.injunction", "28F.7.5.g.sanction", "28F.2.3.a.power"] },
  { id := "28F.7.5.c.holes", src := s28 a75 [3], kind := .standard, who := .role "Adult Bookstore or Adult Arcade",
    act := "viewing room(s) and/or viewing booth(s) within an Adult Bookstore or an Adult Arcade have no holes and/or openings between adjacent and/or adjoining viewing rooms and/or viewing booths",
    model := [``BusinessSOBVenues.boothOk],
    lest := ["28F.7.5.e.classA", "28F.7.5.f.injunction", "28F.7.5.g.sanction", "28F.2.3.a.power"] },
  { id := "28F.7.5.d.live", src := s28 a75 [4], kind := .prohibition, who := .role "Adult Bookstore or Adult Arcade",
    act := "provide Live Entertainment in any viewing room and/or viewing booth within an Adult Bookstore or an Adult Arcade",
    refs := [.county 28 a14 [7]],
    model := [``BusinessSOBVenues.boothOk],
    issues := [.gap "Sec 7.5 covers Adult Bookstores and Adult Arcades only; Adult Theaters are not named"],
    lest := ["28F.7.5.e.classA", "28F.7.5.f.injunction", "28F.7.5.g.sanction", "28F.2.3.a.power"] },
  classA "28F.7.5.e.classA" (s28 a75 [5]) "Sec 7.5 (viewing rooms/booths)" (issues := [refused "D262" c262 "Sec 7.5"]) (model := mVenA),
  injunct "28F.7.5.f.injunction" (s28 a75 [6]) "Sec 7.5 (viewing rooms/booths)" (issues := [refused "D263" c263 "Sec 7.5"]) (model := mVenInj),
  mayGround "28F.7.5.g.sanction" (s28 a75 [7]) "Sec 7.5 (viewing rooms/booths)" "an Adult Bookstore or an Adult Arcade's Class 1 SOB Permit"
    (issues := [mayVsShall, .differs (.county 28 a29 [4]) "D264" "\"Any violation\"; the permit is an Adult Bookstore's or Adult Arcade's"])
    (model := [``BusinessSOBVenues.sanction]),
  -- § 7.6
  { id := "28F.7.6.cumulative", src := s28 a76 [1], kind := .scope,
    act := "the requirements and provisions for Adult Bookstores, Adult Theaters and Adult Arcades are in addition to the requirements in Section 2 of these Regulations",
    refs := [.county 28 a2h],
    model := [``BusinessSOBVenues.subjectToSection2] },
  -- § 8.1 (narrative)
  { id := "28F.8.1.authority", src := s28 a81 [1], kind := .purpose, who := .commissionersCourt,
    act := "the regulations on Massage Parlors are promulgated pursuant to and in conformity with Chapter 234 of the Texas Local Government Code, as amended",
    refs := [.stateCh .LG "234"] },
  { id := "28F.8.1.content", src := s28 a81 [3], kind := .construction,
    act := "the regulations on Massage Parlors have neither the intent nor the effect of imposing limits or restrictions on the content of any communicative material, including sexually oriented material",
    issues := [.differs (.county 28 "Sec_1.1_Authority_To_Regulate_SOB" [4]) "D255" "\"The regulations on Massage Parlors\" for \"The provisions of these Regulations\""] },
  { id := "28F.8.1.access", src := s28 a81 [4], kind := .construction,
    act := "the regulations on Massage Parlors have neither the intent nor the effect of imposing limits or restrictions on adults' access to sexually oriented material protected by the First Amendment",
    refs := [.ext "U.S. Constitution, First Amendment"],
    issues := [.differs (.county 28 "Sec_1.1_Authority_To_Regulate_SOB" [5]) "D256" "\"The regulations on Massage Parlors\" for \"The provisions of these Regulations\"; \"adult's\" for \"an adult's\""] },
  { id := "28F.8.1.nolegalize", src := s28 a81 [5], kind := .construction,
    act := "these Regulations do not legalize anything prohibited under the Texas Penal Code and any other law(s) or regulation(s)",
    model := [``BusinessSOB.lawfulOverall, ``BusinessSOB.no_legalization],
    issues := [.differs (.county 28 "1.1_Authority_To_Regulate_Game_Rooms" [3]) "D231" "\"and any other law(s)\" for \"or any other law(s)\""] },
  -- § 8.2
  { id := "28F.8.2.area", src := s28 a82 [1], kind := .scope,
    act := "these regulations apply to Massage Parlors located in the unincorporated area of Harris County",
    model := [``BusinessSOBVenues.massageRulesApply] },
  -- § 8.3
  { id := "28F.8.3.harris", src := s28 a83 [1], kind := .definition, term := "Harris County",
    act := "the parts of Harris County, Texas outside the corporate limits of a municipality",
    model := [``BusinessSOBVenues.massageRulesApply] },
  { id := "28F.8.3.parlor", src := s28 a83 (lns 2 5), kind := .definition, term := "Massage Parlor",
    act := "a business establishment that purports to provide services and that allows (1) a nude person to provide massage service to a customer; (2) a person to engage in sexual contact for compensation; or (3) a person to provide massage services in clothing intended to arouse or gratify the sexual desire of any person",
    model := [``BusinessSOBVenues.isMassageParlor] },
  { id := "28F.8.3.nude", src := s28 a83 (lns 6 8), kind := .definition, term := "Nude",
    act := "a person who is (1) entirely unclothed; or (2) clothed in a manner that leaves uncovered or visible through less than fully opaque clothing any portion of the breasts below the top of the areola of the breasts or any portion of the genitals or buttocks",
    model := [``BusinessSOBVenues.isNude],
    issues := [.ambiguous "differs from the Sec 1.4 definition of \"Nude\" or \"Nudity\" (line 8) used for the SOB rules",
               .typo "\"clothed in a manner that leave uncovered\" (for \"leaves\")"] },
  { id := "28F.8.3.contact", src := s28 a83 (lns 9 16), kind := .definition, term := "Sexual Contact",
    act := "(1) any touching of any part of the genitalia or anus; (2) any touching of the breasts of a female without the written consent of the female; (3) any offer or agreement to engage in any activity described in (1) or (2); (4) kissing without the consent of both persons; (5) deviate sexual intercourse, sexual contact, sexual intercourse, indecent exposure, sex assault, prostitution, and promotions of prostitution as described in Chapters 21, 22, and 43 of the Texas Penal Code, or any offer or agreement to engage in such activities; (6) any behavior, gesture, or expression that may reasonably be interpreted as inappropriately seductive or sexual; or (7) inappropriate sexual comments about or to a client, including sexual comments about a person's body",
    refs := [.stateCh .PE "21", .stateCh .PE "22", .stateCh .PE "43"],
    model := [``BusinessSOBVenues.SexualContact],
    issues := [.ambiguous "item (5) uses \"sexual contact\" inside the definition of \"Sexual Contact\""] },
  -- § 8.4
  { id := "28F.8.4.a.ban", src := s28 a84 [1], kind := .prohibition,
    who := .role "any person, individual, business, company, corporation, or other entity",
    act := "operate a Massage Parlor in Harris County",
    refs := [.norm "28F.8.3.parlor", .norm "28F.8.3.harris"],
    model := [``BusinessSOBVenues.violates8_4, ``BusinessSOBVenues.massage_no_permit_path],
    lest := ["28F.8.4.b.offense", "28F.8.4.c.civil", "28F.8.4.d.injunction"] },
  { id := "28F.8.4.b.offense", src := s28 a84 [2], kind := .penalty, who := .anyPerson,
    act := "a person intentionally or knowingly operates a Massage Parlor in Harris County",
    sanctions := [.offense (some .classA)], refs := [.state .LG "234.105"],
    model := [``BusinessSOBVenues.offense8_4] },
  { id := "28F.8.4.c.civil", src := s28 a84 [3], kind := .penalty, who := .anyPerson,
    act := "a person who operates a Massage Parlor in Harris County is liable to the county for a civil penalty for each violation",
    sanctions := [.civilPenalty (.le (usd 1000)), .eachDaySeparate], refs := [.state .LG "234.104"],
    model := [``BusinessSOBVenues.maxCivilPenalty, ``BusinessSOBVenues.penalty_per_day] },
  { id := "28F.8.4.c.suit", src := s28 a84 [3], kind := .power, who := .county,
    act := "bring suit in district court to recover a civil penalty authorized by these Regulations",
    refs := [.state .LG "234.104"] },
  { id := "28F.8.4.d.injunction", src := s28 a84 [4], kind := .power, who := .county,
    act := "sue in district court for an injunction to prohibit the violation of Sec 8.4 against any person or entity who maintains, owns, uses, is a party to the use, or who owns the real property where the violation or threatened violation is occurring and/or has occurred",
    sanctions := [.injunction], refs := [.state .LG "234.103"],
    model := [``BusinessSOBVenues.enjoinable] },
  -- § 9.1, 9.2 (narrative)
  { id := "28F.9.1.adopt", src := s28 a91 [1], kind := .severability, who := .commissionersCourt,
    act := "the Commissioners Court declares the adoption of these Regulations and each separate part; any part held to be invalid does not affect the validity of the remaining portions",
    issues := [.differs (.county 28 "6.1_Severance_Clause") "D036" "drops the cross reference to Chapter 1, Section 11 (Severability)"] },
  { id := "28F.9.2.cumulative", src := s28 a92 [1], kind := .construction,
    act := "authority under these Regulations is cumulative of other authority that Harris County and its incorporated municipalities have to regulate SOBs and does not limit that authority" }]

def venueSameAs : List SameAs := [
  { src := s28 a81 [2], canon := s28 "Sec_1.1_Authority_To_Regulate_SOB" [2], cluster := "D254" }]

def venueAsides : List Aside := [
  hist a41 6, hist a42 4, hist a44 5,
  { src := s28 a45 [6], kind := .history, gloss := "reads \"Order of Order of 10-23-2018\" (doubled)" }, hist a46 2, hist a51 3, hist a52a 4, hist a52b 5,
  hist a53 5, hist a54 5, hist a55 2, hist a61 3, hist a62 5, hist a63 5, hist a64 11, hist a71 8,
  hist a72 4, hist a73 5, hist a74 5, hist a75 8, hist a76 2, hist a81 6, hist a82 2, hist a83 17,
  hist a84 5, hist a91 2, hist a92 2,
  { src := s28 a92 [3], kind := .history, gloss := "Adopted August 6, 1996; Revised October 23, 2018" },
  { src := s28 a92 [4], kind := .editorNote, gloss := "State Law Reference: Loc. Gov't Code ch. 234; § 243",
    refs := [.stateCh .LG "234", .stateCh .LG "243"] }]

/-! ## 28G Article I: general provisions -/

def tA : String := "A_Purpose_And_Scope"
def tB : String := "B_Jurisdiction"
def tC : String := "C_Construction"
def tD : String := "D_Definitions"
def tE : String := "E_Surrender_Of_Department_Property"
def tF : String := "F_Fees_And_Charges"
def tG : String := "G_Effect_Of_Other_Laws"
def art7 : String := "VII_Denial,_Refusal_To_Renew,_Suspension,_Notifications_Of_Complaint,_Or_Revocation_Of_Permits_And_Id_Cards"
def art8 : String := "VIII_Fees_And_Charges"

/-- An Art. I(D) definition. -/
def tdef (id : String) (line : Nat) (term act : String) (model : List Lean.Name := [])
    (refs : List Ref := []) (issues : List Issue := []) (vals : List Val := []) (lines : List Nat := [line])
    (cond : List Cond := []) : Norm :=
  { id := id, src := s28 tD lines, kind := .definition, term := term, act := act,
    model := model, refs := refs, issues := issues, vals := vals, cond := cond }

def towI : List Norm := [
  -- I(A)
  { id := "28G.I.A.purpose", src := s28 tA [1], kind := .purpose, who := .county,
    act := "pursuant to the authority granted by state law, in order to protect the public, to protect the rights of persons whose vehicles may be towed, to maintain safe and efficient operating rules, and to preserve the peace of the community, Harris County engages in the licensing and regulation of business enterprises engaged in the Law Enforcement Towing, removing, and storing of Motor Vehicles in the unincorporated areas of Harris County at the request of a Law Enforcement Officer",
    refs := [.ext "state law (authority not named)"] },
  { id := "28G.I.A.scope", src := s28 tA [1], kind := .scope,
    act := "the Ordinance regulates business enterprises engaged in the Law Enforcement Towing, removing, and storing of Motor Vehicles in the unincorporated areas of Harris County at the request of a Law Enforcement Officer" },
  { id := "28G.I.A.ordinance", src := s28 tA [2], kind := .construction,
    act := "this Ordinance is deemed to be an \"Ordinance\" as that word is used in Texas Transportation Code Section 545.306 and as hereafter amended",
    refs := [.state .TN "545.306"] },
  { id := "28G.I.A.enforce", src := s28 tA [3], kind := .power, who := hcso,
    act := "enforce these rules" },
  { id := "28G.I.A.register", src := s28 tA [4], kind := .prohibition, who := .anyPerson,
    act := "operate a Tow Truck or Heavy Duty Tow Truck at the request of a Law Enforcement Officer in the unincorporated areas of Harris County on Law Enforcement towed vehicles unless the Tow Truck has been registered with the HCSO" },
  { id := "28G.I.A.contract", src := s28 tA [4], kind := .scope,
    act := "this Ordinance does not apply to a tow conducted pursuant to a contract with the County for such services; services are then pursuant to the contract rather than this regulation",
    model := [``BusinessTowOperations.ordinanceApplies, ``BusinessTowOperations.contract_tow_overlap],
    issues := [.conflict (.county 28 "C_Evidentiary_Crime_Scenes") "Art. IV(C) and the Contract Tow Truck definition (I(D)(10)) require a contract tow truck to hold a Permit under this Ordinance, which this exclusion says does not apply to county contract tows"] },
  { id := "28G.I.A.vsf", src := s28 tA [5], kind := .prohibition, who := .role "person or business entity",
    act := "operate a Vehicle Storage Facility for the storage of Motor Vehicles that have been subjected to Law Enforcement Tows under this Ordinance unless the facility is registered with the HCSO",
    except := [.fact "the vehicle is instead taken to a location designated by the vehicle's owner"] },
  { id := "28G.I.A.tms", src := s28 tA [6], kind := .record, who := hcso,
    act := "the HCSO has selected a Towing Management System (TMS) to support electronic dispatching of tow requests to tow truck operators" },
  -- I(B)
  { id := "28G.I.B.jurisdiction", src := s28 tB [1], kind := .scope,
    act := "these rules apply to all removals or storage of Motor Vehicles authorized by Texas Transportation Code Section 545.305 and as hereafter amended, in the unincorporated areas of Harris County",
    refs := [.state .TN "545.305"],
    model := [``BusinessTowOperations.inJurisdiction] },
  -- I(C)
  { id := "28G.I.C.cca", src := s28 tC [1], kind := .construction,
    act := "the Code Construction Act of Texas (Texas Government Code Chapter 311) applies for the purpose of construing these rules unless an alternative instruction, definition, or application is contained herein",
    refs := [.stateCh .GV "311"],
    model := [``BusinessTowOperations.construe, ``BusinessTowOperations.own_reading_wins] },
  { id := "28G.I.C.shall", src := s28 tC [2], kind := .construction,
    act := "the word \"shall\" is mandatory and not discretionary as used in this Ordinance",
    model := [``BusinessTowOperations.Modal.mandatory, ``BusinessTowOperations.shall_binds] },
  { id := "28G.I.C.rule", src := s28 tC [3], kind := .construction,
    act := "the word \"rule\" includes \"regulation,\" \"ordinance\" or \"order\" and all have the same meaning as applied in this Ordinance",
    model := [``BusinessTowOperations.meansRule] },
  { id := "28G.I.C.liberal", src := s28 tC [4], kind := .construction,
    act := "this Ordinance must be liberally construed to give effect to its purpose and intent",
    refs := [.norm "28G.I.A.purpose"] },
  -- I(D)
  { id := "28G.I.D.intro", src := s28 tD [1], kind := .construction,
    act := "the following words and terms, when used in this Ordinance, have the following meanings, unless the context clearly indicates otherwise" },
  tdef "28G.I.D.adverse" 2 "Adverse Action" "an action that occurs when a person or entity's permit, chip, or ID is collected by or surrendered to a Tow Truck Inspector or HCSO VCD supervisor"
    (model := [``BusinessTowOperations.isAdverseAction]),
  tdef "28G.I.D.anonymous" 3 "Anonymous" "expression of communication of thoughts or opinions from an unknown source; writing, expressive conduct, symbolism, photographs, videotape or related forms of communication created by or containing unknown persons",
  tdef "28G.I.D.applicant" 4 "Applicant" "a person who applies for a Harris County ID, Permit, or Chip, or fills out an application for renewal or replacement",
  tdef "28G.I.D.application" 5 "Application" "the written form approved by the HCSO and all required documentation and all applicable fees",
  tdef "28G.I.D.arrest" 6 "Arrest" "a situation where a law enforcement officer takes the vehicle operator into custody",
  tdef "28G.I.D.ach" 7 "Automated Clearing House (ACH)" "method to facilitate electronic funds transfers (payments) between entities" (lines := [7, 8]),
  tdef "28G.I.D.auxlights" 9 "Auxiliary Tow Lights" "a set of red lamps, connected to the Tow Truck or operated wirelessly, which are attached to the rear of the towed vehicle, and when lit, will signal stops and turn movements of the towed vehicle",
  tdef "28G.I.D.chip" 10 "Chip" "a numbered metal tag issued to each Tow Truck by the HCSO to be used to Match (when the TMS is unavailable) at a Law Enforcement Scene, whose number corresponds with the Tow Truck Permit number",
  tdef "28G.I.D.consent" 11 "Consent Tow" "any tow of a motor vehicle where the tow truck is summoned by the owner or operator of the vehicle or by a person who has possession, custody, or control of the vehicle; does not include an incident management tow or a private property tow"
    (model := [``BusinessTowOperations.isConsentTow, ``BusinessTowOperations.le_tow_not_consent]),
  tdef "28G.I.D.contract" 12 "Contract Tow Truck" "a Tow Truck or Towing Company under contract with a Law Enforcement Agency to perform towing services, including Law Enforcement Tows from Evidentiary Crime Scenes, which also possesses a valid Permit under this Ordinance (whether or not contractually required to be Permitted); does not include a Tow Truck owned and operated by a Law Enforcement Agency or its sponsoring government unit"
    (model := [``BusinessTowOperations.isContractTowTruck, ``BusinessTowOperations.contract_truck_permitted]),
  tdef "28G.I.D.conviction" 13 "Conviction" "a finding of guilt by a judge or jury, or any plea of guilty or nolo contendere, unless the conviction has been held invalid by the courts, or the proceedings against the defendant have been dismissed and the defendant discharged by the court"
    (model := [``BusinessTowOperations.isConviction, ``BusinessTowOperations.invalid_plea_not_conviction]),
  tdef "28G.I.D.crash" 14 "Crash" "a situation where one or more motor vehicles have collided with any other motor vehicle or object",
  tdef "28G.I.D.district" 15 "District" "a predefined response or assignment area located within the jurisdiction of the Harris County Sheriff; boundaries of districts are subject to change from time to time",
  tdef "28G.I.D.emergency" 16 "Emergency Lights" "flashing, rotating or strobe lights that are mounted above the roof of the Tow Truck",
  { id := "28G.I.D.emergency.mount", src := s28 tD [16], kind := .standard, who := .role "Tow Truck",
    act := "emergency lights are mounted as high and as wide as possible and are visible in all directions when activated" },
  { id := "28G.I.D.emergency.extra", src := s28 tD [16], kind := .permission, who := .role "stationary tow truck",
    act := "use additional lighting with equipment authorized by Section 545.157 and Section 547.305 of the Texas Transportation Code",
    refs := [.state .TN "545.157", .state .TN "547.305"] },
  tdef "28G.I.D.evidentiary" 17 "Evidentiary Crime Scene" "a crime scene in unincorporated Harris County that requires the response of a Law Enforcement Agency's specialized investigative unit(s), for example a homicide scene or an auto theft \"chop shop\"",
  tdef "28G.I.D.freeway" 18 "Freeway" "the entire public right-of-way of a divided, controlled-access highway located within the County, including its roadway lanes, ramps, shoulders, unimproved areas, but excluding frontage or service roads"
    (model := [``BusinessTowOperations.isFreewayPart, ``BusinessTowOperations.frontage_not_freeway]),
  tdef "28G.I.D.hcso" 19 "HCSO" "the Harris County Sheriff's Office"
    (refs := [.county 1 "Sec_2_Definitions_And_Rules_Of_Construction" [19]])
    (issues := [.ambiguous "the line ends with an editor's cross reference \"{Cross Reference Chapter 1, Section 2.1 (HCSO)}\", kept on this norm because it shares the line"]),
  tdef "28G.I.D.heavy" 20 "Heavy Duty Tow Truck" "TDLR approved extendable boom, tandem axle tow trucks"
    (model := [``BusinessTowOperations.HeavyDutySpec, ``BusinessTowOperations.isHeavyDuty]),
  { id := "28G.I.D.heavy.spec", src := s28 tD [20], kind := .standard, who := .role "Heavy Duty Tow Truck",
    act := "an acceptable heavy duty tow truck has a minimum boom manufacturer rating of 30 Tons and a minimum of two winches, each with a minimum 30,000 pound manufacturer rating and a minimum of 200 feet of ¾ inch diameter wire rope; the end of each wire rope is swaged",
    vals := [⟨"boom manufacturer rating", .ge (qty 30 .ton)⟩, ⟨"winches", .ge (qty 2 .count)⟩,
             ⟨"winch manufacturer rating", .ge (qty 30000 .pound)⟩, ⟨"wire rope per winch", .ge (qty 200 .foot)⟩,
             ⟨"wire rope diameter", .eq (.frac 3 4 .inch)⟩],
    model := [``BusinessTowOperations.Winch.ok, ``BusinessTowOperations.isHeavyDuty, ``BusinessTowOperations.heavy_duty_two_winches],
    issues := [.ambiguous "\"¾ inch diameter wire rope\" may be an exact size or a minimum; the rules block reads it as at least ¾ inch"] },
  tdef "28G.I.D.stoplamp" 21 "High Mounted Stop Lamp" "a lamp conforming to 49 C.F.R. § 571.108"
    (refs := [.ext "49 C.F.R. § 571.108"]),
  tdef "28G.I.D.hooked" 22 "Hooked Up" "a motor vehicle has been hooked up when it has been attached to a tow truck, lifted in tow position, configured with tow lights and safety chains, and if necessary placed on a dolly in a raised position such that the only act remaining for the tow operator is to drive away"
    (model := [``BusinessTowOperations.HookUp, ``BusinessTowOperations.isHookedUp]),
  tdef "28G.I.D.idcard" 23 "ID Card(s)" "Identification Card(s) issued to a Tow Truck Operator upon approval by the HCSO, containing the applicant's physical description and including, but not limited to: picture, height and weight, date of birth, hair and eye color, Texas driver's license number, current employer, date the ID card is issued, and date of expiration",
  tdef "28G.I.D.leo" 24 "Law Enforcement Officer" "a Harris County Sheriff, the Harris County Fire Marshal, a Harris County Constable or their deputies and other Peace Officers (See Texas Code Criminal Procedure Article 2.12) commissioned by Harris County or Harris County officials"
    (model := [``BusinessTowOperations.isLawEnforcementOfficer])
    (refs := [.ext "Texas Code of Criminal Procedure Article 2.12"])
    (issues := [.stale "CCP Art. 2.12 is not in the corpus (the list of peace officers is now CCP Art. 2A.001)",
                .differs (.county 1 "Sec_2_Definitions_And_Rules_Of_Construction" [22]) "D067" "\"A Harris County Sheriff\" for \"the Harris County Sheriff\"; \"Texas Code Criminal Procedure\" for \"CCP\"; same officers"]),
  tdef "28G.I.D.lescene" 25 "Law Enforcement Scene" "the scene of a crime, collision, or arrest, or the location of a vehicle which is a traffic hazard, a recovered stolen vehicle, or an abandoned vehicle"
    (model := [``BusinessTowOperations.SceneKind, ``BusinessTowOperations.isLawEnforcementScene]),
  tdef "28G.I.D.letow" 26 "Law Enforcement Tow" "any tow conducted at a Law Enforcement Scene or Evidentiary Crime Scene initiated by a Law Enforcement Officer"
    (model := [``BusinessTowOperations.isLawEnforcementTow]),
  tdef "28G.I.D.match" 27 "Match" "the selection process used by a Law Enforcement Officer to determine which Tow Truck Operator will perform a Law Enforcement Tow at a Law Enforcement Scene or, when applicable, at an Evidentiary Crime Scene"
    (model := [``BusinessTowOperations.matchUsed]),
  { id := "28G.I.D.match.only", src := s28 tD [27], kind := .scope,
    act := "the match selection process is utilized only when the Towing Management System is unavailable",
    model := [``BusinessTowOperations.matchUsed, ``BusinessTowOperations.match_only_without_tms] },
  tdef "28G.I.D.motorvehicle" 28 "Motor Vehicle" "a vehicle subject to Texas Transportation Code Section 501.002 et seq., and as hereafter amended, or any other device designed to be self-propelled or transported on any public highway, road, or street"
    (refs := [.state .TN "501.002"]),
  tdef "28G.I.D.safety" 29 "Nearest Place Of Safety" "during the period each day between 10:00 P.M. and 6:00 A.M., the nearest permitted Vehicle Storage Facility that is lighted, manned on a twenty-four hour basis, and provides the vehicle owner with access to a telephone and other facilities or other safe place"
    (cond := [.time (.daily (.clock 2200) (.clock 600))])
    (model := [``BusinessTowOperations.isNight, ``BusinessTowOperations.qualifiesAsPlaceOfSafety, ``BusinessTowOperations.night_vsf_rule]),
  tdef "28G.I.D.safety.day" 29 "Nearest Place Of Safety" "at all other times (outside 10:00 P.M. to 6:00 A.M.), the nearest licensed storage facility or other safe place"
    (cond := [.not (.time (.daily (.clock 2200) (.clock 600)))])
    (model := [``BusinessTowOperations.qualifiesAsPlaceOfSafety]),
  tdef "28G.I.D.nonconsent" 30 "Nonconsent Tow" "the tow of a motor vehicle in every instance in which the vehicle owner is unwilling or unable to designate a tow operator to remove the vehicle, including instances in which the vehicle is (i) abandoned or stolen, or (ii) being operated by a person who is the subject of an arrest or who is physically or mentally unable or unwilling to request a tow operator or destination, when a law enforcement officer determines that no other authorized person is present and able to remove the vehicle"
    (model := [``BusinessTowOperations.isNonconsentTow]),
  tdef "28G.I.D.operate" 31 "Operate" "to drive or otherwise use a Tow Truck",
  tdef "28G.I.D.operator" 32 "Operator" "any person operating a Tow Truck, regardless of whether the person owns the truck",
  tdef "28G.I.D.holder" 33 "Permit Holder" "the person to whom the HCSO issues a permit",
  tdef "28G.I.D.publicroad" 34 "Public Road" "a road, street, or a highway that has not been discontinued and that has been established by law, including each publicly maintained road or highway opened to and used by the public",
  tdef "28G.I.D.safeplace" 35 "Safe Place" "a location chosen with regard to the following criteria: the age, physical or other condition of the vehicle owner, including whether the vehicle owner is accompanied by one or more minor children, the remoteness of the location, the proximity of authorities or persons who could render aid or assistance, the time of day, the climatic conditions, the character of the location or surrounding neighborhood and the vehicle owner's knowledge or familiarity with the location or surrounding neighborhood"
    (model := [``BusinessTowOperations.Place, ``BusinessTowOperations.safe_place_always]),
  tdef "28G.I.D.stalled" 36 "Stalled Vehicle" "a vehicle that has a flat tire or other mechanical problem, is out of gas or, due to factors other than physical damage from a collision, may not be operated in a normal manner"
    (model := [``BusinessTowOperations.isStalled, ``BusinessTowOperations.stalled_xor_wrecked]),
  tdef "28G.I.D.storageco" 37 "Storage Company" "a person, partnership, corporation, or any other association engaged in the business of storing motor vehicles for compensation or the expectation of compensation; includes the owner, operator, employee, and/or agent of the Storage Company",
  tdef "28G.I.D.vsfact" 38 "Texas Vehicle Storage Facility Act" "Texas Occupations Code Chapter 2303, as amended, and successor statutes thereto"
    (refs := [.stateCh .OC "2303"]),
  tdef "28G.I.D.tow" 39 "Tow" "the removal from public or private property of a vehicle, including a trailer towed by the vehicle, by means of a Tow Truck only"
    (model := [``BusinessTowOperations.isTow]),
  tdef "28G.I.D.tmc" 40 "Tow Management Company (TMC)" "an entity that will act as an agent for the HCSO and perform various functions on behalf of the HCSO and provide a technology platform to support the HCSO Law Enforcement Towing and Storage Services program",
  tdef "28G.I.D.tms" 41 "Tow Management System (TMS)" "the technology platform utilized by the HCSO to dispatch tow requests and track vehicles towed through the entire towed vehicle process, whether for HCSO enforcement reasons or for collisions reported to the HCSO; it comprises dispatch, impound, and administrative applications utilized by the HCSO and other participants in the Towing and Storage Program"
    (issues := [.ambiguous "Art. I(A) calls it the \"Towing Management System\"; the definition names the \"Tow Management System\""]),
  { id := "28G.I.D.tms.use", src := s28 tD [41], kind := .obligation,
    who := .role "participating Towing Companies, Tow Truck Operators, and Vehicle Storage Facilities",
    act := "utilize the TMS provided by the TMC",
    model := [``BusinessTowOperations.tmsUseViolation] },
  tdef "28G.I.D.towtruck" 42 "Tow Truck" "a motor vehicle adapted or used to tow, carry, push, winch or otherwise move any Motor Vehicle; commonly called a \"wrecker\"",
  tdef "28G.I.D.inspector" 43 "Tow Truck Inspector" "a person designated by the HCSO to enforce this Ordinance and authorized to seize any HCSO property including but not limited to ID Cards, Chips, and Permits",
  { id := "28G.I.D.inspector.power", src := s28 tD [43], kind := .power, who := .official "Tow Truck Inspector",
    act := "enforce this Ordinance, seize any HCSO property including but not limited to ID Cards, Chips, and Permits, and enforce rules/regulations through the Tow Management System",
    model := [``BusinessTowOperations.mayRequireSurrender, ``BusinessTowOperations.inspector_can_demand] },
  tdef "28G.I.D.towop" 44 "Tow Truck Operator" "the person that drives a Tow Truck"
    (issues := [.ambiguous "\"Operator\" (item 30) is any person operating a Tow Truck; \"Tow Truck Operator\" is the person that drives it; the two overlap"]),
  tdef "28G.I.D.permit" 45 "Tow Truck Permit" "a numbered tag issued by the HCSO authorizing a specific Tow Truck to perform Law Enforcement Tows and that includes a Tow Truck Permit number",
  tdef "28G.I.D.towco" 46 "Towing Company" "a person, partnership, corporation, or any other association engaged in the business of towing Motor Vehicles on a Public Road, for compensation or with the expectation of compensation, or who owns or operates a Tow Truck for which a Permit has been issued under this Ordinance; includes the owner, operator, employee, and/or agent of the Towing Company",
  tdef "28G.I.D.unethical" 47 "Unethical Behavior" "conduct and behavior by a towing company, owner or Operator that shows a lack of honesty, trustworthiness and/or integrity",
  tdef "28G.I.D.vcd" 48 "VCD" "Harris County Sheriff's Office Vehicular Crimes Division",
  tdef "28G.I.D.owner" 49 "Vehicle Owner" "the Motor Vehicle's legal or registered owner, or such owner's authorized representative who is physically present at the Law Enforcement Scene"
    (model := [``BusinessTowOperations.isVehicleOwner]),
  tdef "28G.I.D.vsf" 50 "Vehicle Storage Facility (VSF)" "a person, partnership, corporation, or any other association (other than a governmental entity) engaged in the business of operating a garage, parking lot, storage lot, or any type of facility to store Motor Vehicles subject to Law Enforcement Tows under this Ordinance",
  tdef "28G.I.D.vsfpermit" 51 "Vehicle Storage Facility Permit" "a document issued by the HCSO that grants the holder the right to store motor vehicles that were the subject of Law Enforcement Tows under this Ordinance",
  tdef "28G.I.D.workingday" 52 "Working Day" "any day that the HCSO conducts normal business, excluding Harris County holidays and weekends"
    (model := [``BusinessTowOperations.isWorkingDay, ``BusinessTowOperations.weekend_not_working]),
  tdef "28G.I.D.wrecked" 53 "Wrecked Vehicle" "a vehicle that, due to a collision, is incapable of being driven or moved"
    (model := [``BusinessTowOperations.isWrecked]),
  tdef "28G.I.D.directive" 54 "Written Directive" "a document issued to a Tow Truck Operator by a Law Enforcement Officer directing a vehicle to be towed (for example, a Tow Slip)",
  -- I(E)
  { id := "28G.I.E.property", src := s28 tE [1], kind := .construction,
    act := "all ID Cards, Chips and Permits are the property of the HCSO",
    model := [``BusinessTowOperations.ownedByHCSO] },
  { id := "28G.I.E.surrender", src := s28 tE [2], kind := .power,
    who := .official "HCSO VCD supervisor with rank of Sergeant or above, or other personnel designated as Tow Truck Inspector",
    act := "require any person in possession of HCSO property to immediately surrender such property",
    timing := [.upon "the requirement to surrender"],
    model := [``BusinessTowOperations.mayRequireSurrender, ``BusinessTowOperations.deputy_cannot_demand, ``BusinessTowOperations.vcd_lieutenant_can_demand] },
  { id := "28G.I.E.hold", src := s28 tE [2], kind := .obligation, who := hcso,
    act := "hold surrendered property pending any appeal under Article VII",
    refs := [.county 28 art7] },
  { id := "28G.I.E.appeal", src := s28 tE [3], kind := .procedure, who := .role "person, Storage Company, or Towing Company required to surrender an ID Card, Chip, or Permit",
    act := "appeal to the HCSO pursuant to Article VII",
    refs := [.county 28 art7],
    model := [``BusinessTowOperations.surrenderAppeal] },
  { id := "28G.I.E.refuse", src := s28 tE [4], kind := .prohibition, who := .anyPerson,
    act := "refuse to surrender any HCSO property when required",
    model := [``BusinessTowOperations.refusalViolation],
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here"] },
  -- I(F)
  { id := "28G.I.F.where", src := s28 tF [1], kind := .construction,
    act := "all fees and charges relating to the Law Enforcement Towing and storage of Motor Vehicles, the issuance of any Permits, Chips, ID cards, and all other applicable fees and charges are set forth in Article VIII",
    refs := [.county 28 art8],
    model := [``Towing.fee] },
  { id := "28G.I.F.amend", src := s28 tF [2], kind := .power, who := .commissionersCourt,
    act := "approve or amend the fees and charges set forth in Article VIII in the manner authorized by law for taking official action",
    refs := [.county 28 art8] },
  { id := "28G.I.F.amount", src := s28 tF [2], kind := .fee,
    act := "each fee or charge is in an amount that will offset the entire cost of implementing and enforcing this Ordinance as permitted by State law",
    vals := [⟨"fee or charge", .eq (.paramRef "Article VIII schedule" (.county 28 art8))⟩],
    refs := [.ext "State law (cost-recovery limit, not named)"] },
  { id := "28G.I.F.prorate", src := s28 tF [3], kind := .fee, who := towCo,
    act := "Tow Truck Permits that are for less than 12 months are pro-rated",
    cond := [.cmp "term of the Tow Truck Permit" (.lt (qty 12 .month))],
    vals := [⟨"pro-rated Tow Truck Permit fee", .eq (.paramRef "Tow Truck permit fee" (.county 28 art8))⟩],
    model := [``Towing.prorated, ``Towing.prorated_le_annual, ``Towing.february_permit_pays_full],
    issues := [.gap "the pro-ration formula and rounding are not stated"] },
  { id := "28G.I.F.month", src := s28 tF [3], kind := .construction,
    act := "any portion of a month is deemed an entire month (for pro-ration)",
    model := [``Towing.monthsCharged] },
  { id := "28G.I.F.nonrefund", src := s28 tF [4], kind := .construction,
    act := "all fees are non-refundable",
    except := [.fact "it is otherwise indicated"] },
  -- I(G) (narrative)
  { id := "28G.I.G.nocontravene", src := s28 tG [1], kind := .construction,
    act := "it is not intended, and no term of this ordinance should be so construed, to contravene any applicable law or to pre-empt any federal statute; terminology that might be construed to include matters not within the legal scope of this Ordinance is intended to be construed as limited to that legal scope, and any part that might otherwise be construed as invalid, illegal, or unenforceable should be construed as limited in scope and application to only the circumstances to which it can legally apply" },
  { id := "28G.I.G.severability", src := s28 tG [1], kind := .severability,
    act := "to the extent that any provision or part thereof is still found to be invalid, illegal or unenforceable in any respect, it shall not affect any other provision" }]

def towIAsides : List Aside := [
  hist tA 7, hist tB 2,
  { src := s28 tC [5], kind := .editorNote, gloss := "Cross Reference Chapter 1, Section 2.3 (Code Construction Act)",
    refs := [.county 1 "Sec_2_Definitions_And_Rules_Of_Construction" [56]] },
  hist tC 6, hist tD 55, hist tE 5, hist tF 5,
  { src := s28 tG [2], kind := .editorNote, gloss := "Cross Reference Chapter 1, Section 11 (Severability)",
    refs := [.county 1 "Sec_11_Severability"] },
  hist tG 3]

/-! ## 28G Articles II–III: Towing Companies and Operators -/

def tIIA : String := "A_Permit_And_Chip_Required"
def tIIB : String := "B_Application_Process"
def tIIC : String := "C_Application_Fee"
def tIID : String := "D_Issuance"
def tIIE : String := "E_Expiration_Of_Permit/Chip"
def tIIF : String := "F_Permit_Renewal"
def tIIG : String := "G_Permits/Chips_Are_Nontransferable"
def tIIH : String := "H_Insurance_Requirements"
def tIII : String := "I_Required_Identification_On_Tow_Trucks"
def tIIJ : String := "J_Required_Records"
def tIIK : String := "K_Denial,_Refusal_To_Renew,_Suspension,_Or_Revocation"
def tIIIA : String := "A_Identification_Card(s)_Required_(ID_Card)"
def tIIIB : String := "B_Application_Process,_Operators"
def tIIIC : String := "C_Application_Fee,_Operators"
def tIIID : String := "D_Issuance_Of_ID_Card"
def tIIIE : String := "E_Expiration,_Renewal_And_Replacement_Of_ID_Card"

def towII : List Norm := [
  -- II(A)
  { id := "28G.II.A.permit", src := s28 tIIA [1], kind := .prohibition, who := towCo,
    act := "perform Law Enforcement Tows in the unincorporated areas of Harris County without a current and valid Permit, Chip and, where utilized, an active TMS account",
    model := [``BusinessTowOperations.TruckStanding, ``BusinessTowOperations.mayPerformLETows, ``BusinessTowOperations.tms_only_where_used],
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here"] },
  { id := "28G.II.A.affix", src := s28 tIIA [2], kind := .standard, who := towCo,
    act := "the Permit is affixed to the rear of the Tow Truck and clearly visible at all times",
    model := [``BusinessTowOperations.permitDisplayViolation] },
  { id := "28G.II.A.responsible", src := s28 tIIA [3], kind := .obligation, who := towCo,
    act := "be responsible for the Permits issued to it" },
  { id := "28G.II.A.lost", src := s28 tIIA [3], kind := .obligation, who := towCo,
    act := "obtain a police report and pay for the replacement of a lost or stolen Permit or Chip",
    cond := [.fact "a Permit or Chip is lost or stolen"],
    model := [``BusinessTowOperations.replacementAllowed] },
  { id := "28G.II.A.chips", src := s28 tIIA [4], kind := .prohibition, who := .anyPerson,
    act := "possess more than one Chip with the same number or possess a Chip that does not match a Tow Truck's Permit number",
    model := [``BusinessTowOperations.chipPossessionViolation, ``BusinessTowOperations.duplicate_chip_violation, ``BusinessTowOperations.mismatched_chip_violation, ``BusinessTowOperations.one_chip_fine],
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here"] },
  { id := "28G.II.A.carry", src := s28 tIIA [5], kind := .obligation, who := towOp,
    act := "carry the numbered metal Chip issued by the HCSO that corresponds with the Tow Truck Permit number at all times when operating a Tow Truck",
    except := [.fact "the truck is a Heavy Duty Tow Truck"],
    model := [``BusinessTowOperations.chipCarryViolation, ``BusinessTowOperations.heavy_duty_chip_conflict],
    issues := [.conflict (.county 28 "B_Law_Enforcement_Scenes") "heavy duty trucks are exempt from the Chip here, but Art. IV(B) lets only Tow Truck Operators with a Permit, Chip and ID card match or load for a Law Enforcement Tow, with no heavy duty exception"] },
  { id := "28G.II.A.chipneeded", src := s28 tIIA [5], kind := .eligibility, who := .role "Tow Truck",
    act := "what a Tow Truck needs to participate in a Law Enforcement Tow at any Law Enforcement or Evidentiary Crime Scene, even in areas that utilize the TMS",
    cond := [.fact "a numbered metal Chip issued by the HCSO that corresponds with the Tow Truck Permit number"],
    except := [.fact "the truck is a Heavy Duty Tow Truck"] },
  { id := "28G.II.A.onechip", src := s28 tIIA [6], kind := .prohibition, who := hcso,
    act := "issue more than one metal Chip per Tow Truck",
    vals := [⟨"metal Chips per Tow Truck", .le (qty 1 .count)⟩],
    model := [``BusinessTowOperations.chipsIssuable] },
  { id := "28G.II.A.altered", src := s28 tIIA [7], kind := .prohibition, who := .anyPerson,
    act := "use an altered or mutilated Chip in the Matching process",
    model := [``BusinessTowOperations.chipUsableInMatch],
    lest := ["28G.II.A.altered.surrender"] },
  { id := "28G.II.A.altered.surrender", src := s28 tIIA [7], kind := .power, who := .lawEnforcement,
    act := "require that the Chip be immediately surrendered to a HCSO supervisor with the rank of Sergeant or above, or personnel designated as a Tow Truck Inspector",
    cond := [.fact "while conducting a Match the Law Enforcement Officer determines that the Chip is altered or mutilated beyond normal wear and tear"],
    timing := [.upon "the officer's requirement"] },
  { id := "28G.II.A.altered.replace", src := s28 tIIA [7], kind := .obligation, who := towCo,
    act := "obtain a replacement Chip (for an altered or mutilated Chip)" },
  { id := "28G.II.A.vsf.collect", src := s28 tIIA [8], kind := .fee, who := vsf, whom := some (.role "Vehicle Owner"),
    act := "when a Towing Company transports a vehicle to a VSF, the VSF (rather than the Towing Company) collects from the Vehicle Owner a Law Enforcement Administrative Fee in addition to the Harris County rate before releasing the vehicle",
    vals := [⟨"Law Enforcement Administrative Fee", .eq (.money 27_50)⟩, ⟨"Harris County rate", .eq (.money 145_50)⟩],
    except := [.fact "an exemption described in this Ordinance or state law applies"],
    timing := [.priorTo "releasing the vehicle"],
    refs := [.ext "state law (exemptions, not named)"],
    model := [``BusinessTowOperations.adminFee, ``BusinessTowOperations.countyTowRate, ``BusinessTowOperations.vsfCollects, ``BusinessTowOperations.vsf_collects_173, ``Towing.administrativeFee, ``Towing.collector],
    issues := [.ambiguous "\"the Harris County rate of $145.50\" is not tied here to any schedule or service; Article VIII's law enforcement tow rows give no amount (see `Towing.lawEnforcementTowCapInTable`)"] },
  { id := "28G.II.A.vsf.remit", src := s28 tIIA [8], kind := .deadline, who := vsf, whom := some tmc,
    act := "remit to the TMC, through ACH, an amount for every vehicle towed to the VSF",
    vals := [⟨"remittance per vehicle", .eq (.money 22_00)⟩],
    timing := [.other "within the first 10 days of the following month"],
    model := [``BusinessTowOperations.remitPerVehicle, ``BusinessTowOperations.remitTimely, ``BusinessTowOperations.remit_on_11th_late, ``Towing.remittedToTMC, ``Towing.collector_keeps_550] },
  { id := "28G.II.A.co.collect", src := s28 tIIA [9], kind := .fee, who := towCo, whom := some (.role "Vehicle Owner"),
    act := "when a Towing Company transports a vehicle to a location other than a VSF, the Towing Company collects from the Vehicle Owner a Law Enforcement Administrative Fee, on top of the standard Harris County tow charge",
    vals := [⟨"Law Enforcement Administrative Fee", .eq (.money 27_50)⟩,
             ⟨"standard Harris County tow charge", .eq (.param "standard Harris County tow charge" .commissionersCourt)⟩],
    except := [.fact "an exemption described in this Ordinance or state law applies"],
    model := [``BusinessTowOperations.adminFee, ``Towing.administrativeFee, ``Towing.collector],
    issues := [.gap "the \"standard Harris County tow charge\" is not stated here or in Article VIII"] },
  { id := "28G.II.A.co.remit", src := s28 tIIA [9], kind := .deadline, who := towCo, whom := some tmc,
    act := "remit to the TMC, through ACH, an amount for every vehicle towed to a location other than a VSF",
    vals := [⟨"remittance per vehicle", .eq (.money 22_00)⟩],
    timing := [.other "within the first 10 days of the following month"],
    model := [``BusinessTowOperations.remitPerVehicle, ``BusinessTowOperations.remitTimely, ``Towing.remittedToTMC] },
  -- II(B)
  { id := "28G.II.B.file", src := s28 tIIB (lns 1 8), kind := .obligation, who := towCo, whom := some hcso,
    act := "to obtain a Permit and Chip for any Tow Truck, file a written Application with the HCSO including: the year and make of the Tow Truck to which the Permit will apply; the Vehicle Identification Number (VIN) of the Tow Truck; the current Texas permit plate number for the Tow Truck; the name, address and telephone number of the Tow Truck owner; the Operator's Texas Operators License number; the name of the insurance company, the policy number and the insurance agent's name and telephone number; a list of the storage lots the Operator uses and that are listed on the Tow Truck; and the applicant's original signature",
    model := [``BusinessTowOperations.TruckApplication, ``BusinessTowOperations.applicationComplete],
    hence := ["28G.II.D.issue"] },
  { id := "28G.II.B.attach", src := s28 tIIB (lns 9 18), kind := .standard, who := towCo,
    act := "the written application form is accompanied by: a copy of the \"Tow Truck Cab Card\" issued by the Texas Department of License and Regulation (TDLR); a receipt from the Harris County Tax Office showing current registration, or, if the Tow Truck is registered outside Harris County, the current registration from the county where the Tow Truck is located; proof of passage of designated inspection; a copy of the Towing Company's most recent Tow Truck invoice; a current original business card for the Towing Company, which includes the business name, business phone number and all addresses and phone numbers of storage lots to be used by the Towing Company; and an original \"CERTIFICATE OF INSURANCE\" for the Tow Truck being Permitted with the certificate holder named as HARRIS COUNTY SHERIFF'S OFFICE, ATTN: VCD/Towing and Storage Unit, 1200 Baker Street, Houston, Texas 77002",
    model := [``BusinessTowOperations.TruckApplication, ``BusinessTowOperations.applicationComplete],
    issues := [.gap "\"proof of passage of designated inspection\": the inspection is not designated here"] },
  { id := "28G.II.B.deliver", src := s28 tIIB [19], kind := .obligation, who := towCo, whom := some hcso,
    act := "submit the Application to the HCSO by hand delivery or by delivery through the United States Postal Service or any private courier service",
    model := [``BusinessTowOperations.deliveryAllowed] },
  { id := "28G.II.B.nofax", src := s28 tIIB [19], kind := .prohibition, who := towCo,
    act := "submit an Application, or supporting documentation, by facsimile or electronic mail",
    model := [``BusinessTowOperations.deliveryAllowed, ``BusinessTowOperations.fax_never_complete] },
  -- II(C) (canonical D045)
  { id := "28G.II.C.nofee", src := s28 tIIC [1], kind := .fee, who := .role "applicant for a Tow Truck Permit and Chip",
    act := "no fee is required to submit an application",
    vals := [⟨"application fee", .eq (usd 0)⟩],
    model := [``Towing.fee, ``Towing.applications_free] },
  { id := "28G.II.C.permitfee", src := s28 tIIC [1], kind := .effective, who := .role "applicant for a Tow Truck Permit and Chip",
    act := "no permit goes into effect until a Permit Fee as provided in Article VIII is paid",
    vals := [⟨"Permit Fee", .eq (.paramRef "Tow Truck Permit Fee" (.county 28 art8))⟩],
    refs := [.county 28 art8],
    model := [``Towing.fee] },
  -- II(D)
  { id := "28G.II.D.issue", src := s28 tIID [1], kind := .obligation, who := hcso,
    act := "issue a Permit and Chip",
    cond := [.fact "the HCSO determines that the applicant has satisfied all requirements under this Ordinance"],
    model := [``BusinessTowOperations.mustIssue] },
  { id := "28G.II.D.replacement", src := s28 tIID [2], kind := .prohibition, who := hcso,
    act := "approve an Application for a replacement Chip",
    except := [.fact "the applicant already possesses a valid Tow Truck Permit"],
    model := [``BusinessTowOperations.replacementChipApprovable, ``BusinessTowOperations.no_permit_no_replacement_chip] },
  -- II(E)
  { id := "28G.II.E.expire", src := s28 tIIE [1], kind := .validity,
    act := "all Tow Truck Permits expire annually at midnight on January 31, regardless of the issue date",
    timing := [.on (.dayOfYear 131), .every (qty 1 .year)],
    model := [``Towing.towPermitMonths, ``Towing.tow_permit_months_range],
    issues := [.ambiguous "\"midnight on January 31\" may be the start or the end of January 31; the rules block counts January as a month of the permit"] },
  { id := "28G.II.E.renewal", src := s28 tIIE [1], kind := .obligation, who := .role "Permit Holder",
    act := "file a renewal Application to renew a Permit",
    within := ["28G.II.F.window"], lest := ["28G.II.F.return"] },
  { id := "28G.II.E.chip", src := s28 tIIE [2], kind := .construction,
    act := "a Chip is valid only with its corresponding Permit and expires only when its corresponding Permit expires" },
  { id := "28G.II.E.chipreplace", src := s28 tIIE [2], kind := .obligation, who := .role "Chip holder",
    act := "have the Chip replaced if it is torn or mutilated beyond normal wear and tear" },
  -- II(F)
  { id := "28G.II.F.window", src := s28 tIIF [1], kind := .procedure, who := .role "Permit Holder", whom := some hcso,
    act := "annual renewal Applications may be submitted to the HCSO between December 1 and January 31 of each year",
    timing := [.from_ (.dayOfYear 1201), .by_ (.dayOfYear 131), .every (qty 1 .year)],
    model := [``Towing.inTowRenewalWindow] },
  { id := "28G.II.F.return", src := s28 tIIF [2], kind := .deadline, who := .role "Tow Truck owner", whom := some hcso,
    act := "return the Permit and Chip to the HCSO",
    cond := [.fact "the owner fails to renew the Permit before it expires"],
    timing := [.by_ (.dayOfYear 201)],
    sanctions := [.violationOf (.county 28 tA)],
    gloss := "\"or the owner will be in violation of this Ordinance\" (the Ordinance is cited by its Art. I(A) purpose and scope)",
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here"] },
  { id := "28G.II.F.expired", src := s28 tIIF [3], kind := .prohibition, who := .anyPerson,
    act := "operate a Tow Truck with an expired Permit",
    sanctions := [.violationOf (.county 28 tA)],
    gloss := "\"constitutes a violation of this Ordinance\" (the Ordinance is cited by its Art. I(A) purpose and scope)",
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here"] },
  -- II(G)
  { id := "28G.II.G.nontransfer", src := s28 tIIG [1], kind := .prohibition, who := towCo,
    act := "assign or transfer a Permit and/or Chip",
    except := [.ref (.norm "28G.II.G.replacement")],
    model := [``BusinessTowOperations.Transfer, ``BusinessTowOperations.transferAllowed] },
  { id := "28G.II.G.replacement", src := s28 tIIG (lns 1 4), kind := .exemption, who := towCo,
    act := "a Permit and/or Chip may be transferred to a replacement truck",
    cond := [.fact "the replacement truck belongs to the same Towing Company",
             .fact "the Towing Company obtains the HCSO's written permission",
             .fact "the replacement truck passes inspection",
             .fact "proof of insurance is submitted to the HCSO"],
    refs := [.norm "28G.II.G.nontransfer"],
    model := [``BusinessTowOperations.transferAllowed, ``BusinessTowOperations.no_cross_company_transfer] },
  { id := "28G.II.G.procedures", src := s28 tIIG [5], kind := .prohibition, who := towCo,
    act := "fail to follow the procedures for transferring a Permit and/or Chip to a replacement truck",
    refs := [.norm "28G.II.G.replacement"],
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here"] },
  { id := "28G.II.G.tms", src := s28 tIIG [6], kind := .prohibition, who := towCo,
    act := "fail to utilize the TMS to receive and process Dispatched tow requests from the HCSO in an area utilizing the TMS",
    model := [``BusinessTowOperations.tmsUseViolation],
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here",
               .ambiguous "the TMS rule sits in the section on non-transferable permits; its subject (Towing Company or Operator) is not named"] },
  -- II(H)
  { id := "28G.II.H.proof", src := s28 tIIH [1], kind := .obligation, who := .role "applicant", whom := some hcso,
    act := "file with the HCSO proof of motor vehicle liability insurance coverage issued by an insurance company listed as an authorized auto liability lines carrier on the Texas Department of Insurance list of authorized insurance companies, meeting all the requirements of Art. II(H)",
    timing := [.priorTo "the issuance of any Tow Truck Permit"],
    model := [``BusinessTowOperations.Insurance, ``BusinessTowOperations.insuranceSufficient] },
  { id := "28G.II.H.carry", src := s28 tIIH [2], kind := .obligation, who := .inferred towCo,
    act := "carry proof of insurance in the Tow Truck at all times",
    model := [``BusinessTowOperations.proofCarriedViolation],
    issues := [.gap "who must carry the proof is not said (passive voice); read as the Towing Company, which holds the Permit and files the insurance, though the Operator driving the Tow Truck may also be meant"] },
  { id := "28G.II.H.keep", src := s28 tIIH [3], kind := .obligation, who := .role "applicant",
    act := "procure, and keep in full force and effect, a policy of liability and property damage insurance",
    lest := ["28G.II.H.noparticipate"] },
  { id := "28G.II.H.certificate", src := s28 tIIH [3], kind := .obligation, who := .role "registrant", whom := some hcso,
    act := "file a certificate of insurance with the HCSO at the time of initial registration and upon renewal",
    timing := [.anyOf [.upon "initial registration", .upon "renewal"]] },
  { id := "28G.II.H.certterms", src := s28 tIIH [3], kind := .standard, who := .role "registrant",
    act := "the certificate clarifies the type and amount of insurance coverage and provides for notice to the HCSO of cancellation of, or material change in, the policy",
    vals := [⟨"notice to the HCSO of cancellation or material change", .eq (qty 30 .day)⟩],
    model := [``BusinessTowOperations.minNoticeDays] },
  { id := "28G.II.H.carrier", src := s28 tIIH [4], kind := .standard, who := .role "applicant",
    act := "each policy is issued by a casualty insurance company authorized to do business in the State of Texas that complies with all applicable rules and regulations of the State Board of Insurance",
    refs := [.ext "rules and regulations of the State Board of Insurance"],
    model := [``BusinessTowOperations.insuranceSufficient],
    issues := [.ambiguous "line 1 names the \"Texas Department of Insurance\"; line 4 names the \"State Board of Insurance\""] },
  { id := "28G.II.H.liability", src := s28 tIIH [5], kind := .standard, who := towCo,
    act := "liability insurance for each Tow Truck, per tow truck per incident, which is combined single limit liability for bodily injury to or death of an individual per occurrence, loss or damage (excluding cargo) per occurrence, or both",
    vals := [⟨"liability insurance per tow truck per incident (combined single limit)", .ge (usd 500000)⟩],
    model := [``BusinessTowOperations.minLiability, ``BusinessTowOperations.low_liability_bars],
    lest := ["28G.II.H.noparticipate"] },
  { id := "28G.II.H.onhook", src := s28 tIIH [6], kind := .standard, who := towCo,
    act := "each Tow Truck has an on hook/cargo insurance policy",
    vals := [⟨"on hook/cargo coverage", .ge (usd 100000)⟩],
    model := [``BusinessTowOperations.minOnHook],
    lest := ["28G.II.H.noparticipate"] },
  { id := "28G.II.H.statements", src := s28 tIIH (lns 7 9), kind := .standard, who := .role "registrant",
    act := "the certificate of insurance specifically states that the policy covers the vehicle subject to the Permit; identifies the vehicle by year, make and vehicle identification number and lists all drivers insured on the liability policy; and indicates that the policy complies with the minimum liability limits established by these rules",
    model := [``BusinessTowOperations.insuranceSufficient] },
  { id := "28G.II.H.statutes", src := s28 tIIH [10], kind := .obligation, who := towCo,
    act := "maintain insurance for each Tow Truck it owns or operates which meets the requirements of all other applicable statutes in addition to the insurance requirements of this Ordinance",
    refs := [.ext "all other applicable statutes (not named)"],
    model := [``BusinessTowOperations.insuranceSufficient] },
  { id := "28G.II.H.inspect", src := s28 tIIH [10], kind := .power, who := .lawEnforcement,
    act := "inspect the Tow Truck for the insurance coverage" },
  { id := "28G.II.H.noparticipate", src := s28 tIIH [11], kind := .prohibition, who := towCo,
    act := "participate in any Law Enforcement Tows",
    cond := [.fact "it fails to provide the required insurance limits"],
    model := [``BusinessTowOperations.insuranceAllowsLETows] },
  -- II(I)
  { id := "28G.II.I.name", src := s28 tIII [1, 2], kind := .obligation, who := towCo,
    act := "maintain on each Tow Truck it owns or operates the owner's legal business name or legal assumed name as specified on the \"Tow Truck Cab Card\" issued by TDLR, and the city and state in which the owner's business office is located",
    cond := [.fact "the Towing Company has been issued a towing Permit"],
    model := [``BusinessTowOperations.Markings, ``BusinessTowOperations.markingsViolation] },
  { id := "28G.II.I.doors", src := s28 tIII [3], kind := .standard, who := towCo,
    act := "the Towing Company name and phone number, including area code, are permanently inscribed or affixed on the front or rear doors on each side of each Permitted Tow Truck, in contrasting colors, and clearly visible at 50 feet during normal daylight",
    vals := [⟨"door letter height", .ge (qty 3 .inch)⟩, ⟨"door letter width", .ge (.frac 1 2 .inch)⟩,
             ⟨"visibility distance in normal daylight", .ge (qty 50 .foot)⟩],
    model := [``BusinessTowOperations.Lettering, ``BusinessTowOperations.doorLetteringOK, ``BusinessTowOperations.door_lettering_stricter] },
  { id := "28G.II.I.ghost", src := s28 tIII [3], kind := .prohibition, who := towCo,
    act := "use ghost decals or lettering for the required markings" },
  { id := "28G.II.I.other", src := s28 tIII [3], kind := .standard, who := towCo,
    act := "all other required markings",
    vals := [⟨"letter height", .ge (qty 2 .inch)⟩, ⟨"letter width", .ge (.frac 1 2 .inch)⟩],
    model := [``BusinessTowOperations.otherLetteringOK] },
  { id := "28G.II.I.plate", src := s28 tIII [4], kind := .obligation, who := towCo,
    act := "display a permit plate issued by the Texas Department of Licensing and Regulation pursuant to Texas Occupations Code Section 2308.109 and as hereafter amended or its successor statute",
    refs := [.state .OC "2308.109"] },
  { id := "28G.II.I.hcw", src := s28 tIII [5], kind := .obligation, who := towCo,
    act := "display the letters \"HCW\" followed by the Tow Truck Permit number on each side of the front fenders of each Tow Truck it owns or operates",
    issues := [.gap "no size is given for the \"HCW\" marking beyond the two-inch rule for \"all other required markings\""] },
  { id := "28G.II.I.vsf", src := s28 tIII [6], kind := .obligation, who := towCo,
    act := "display on the bed of the Tow Truck the address of the Vehicle Storage Facility",
    vals := [⟨"letter height", .ge (qty 2 .inch)⟩, ⟨"letter width", .ge (.frac 1 2 .inch)⟩] },
  { id := "28G.II.I.vsf.alt", src := s28 tIII [6], kind := .permission, who := towCo,
    act := "affix the Vehicle Storage Facility address instead to both sides of the rollback itself or on the storage box",
    cond := [.fact "it is visible from the side of the vehicle"] },
  { id := "28G.II.I.owner", src := s28 tIII [7], kind := .obligation, who := towCo,
    act := "show the name, city, and state of the tow truck owner, as it appears on the registration, on both sides of the tow truck",
    vals := [⟨"letter height", .ge (qty 2 .inch)⟩],
    issues := [.ambiguous "items 1-2 already require the owner's name and city and state (as on the TDLR Cab Card); item 7 repeats them as on the registration, with a height rule only"] },
  { id := "28G.II.I.violation", src := s28 tIII (lns 8 10), kind := .prohibition, who := .role "Permitted Towing Company",
    act := "fail to satisfy any requirement of Art. II(I); use magnetic or removable signs; or have additional stickers or logos that are not related to the operations of towing a vehicle (e.g., \"In memory of\", bumper stickers)",
    model := [``BusinessTowOperations.markingsViolation, ``BusinessTowOperations.magnetic_always_violation],
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here"] },
  -- II(J)
  { id := "28G.II.J.keep", src := s28 tIIJ [1], kind := .obligation, who := towCo,
    act := "maintain a record of Law Enforcement Tows",
    cond := [.fact "the Towing Company has been issued a Permit"],
    timing := [.lasting (qty 3 .year)],
    vals := [⟨"record retention", .ge (qty 3 .year)⟩],
    model := [``BusinessTowOperations.mayDiscardRecord, ``BusinessTowOperations.keep_two_year_records] },
  { id := "28G.II.J.inspect", src := s28 tIIJ [1], kind := .power, who := hcso, whom := some towCo,
    act := "inspect all records including, but not limited to, Tow Truck slips from Law Enforcement Officers and charges to customers relating to vehicles authorized to be towed by any Law Enforcement Agency" },
  { id := "28G.II.J.access", src := s28 tIIJ [2], kind := .prohibition, who := towCo,
    act := "fail to provide the HCSO with access to records or fail to provide requested records",
    model := [``BusinessTowOperations.recordsViolation],
    issues := [.gap "the sanction for a \"violation of this Ordinance\" (revocation or suspension of a Permit or ID card, Art. VII(A)) is in another shard, so it is not linked here"] },
  -- II(K)
  { id := "28G.II.K.adverse", src := s28 tIIK [1], kind := .obligation, who := hcso,
    act := "deny, refuse to renew, suspend, or revoke a Permit or Chip issued under this Ordinance in accordance with Article VII",
    refs := [.county 28 art7],
    model := [``BusinessTowOperations.adverseActionProcedure, ``BusinessTowOperations.all_through_article_vii],
    issues := [.ambiguous "\"shall deny, refuse to renew, suspend, or revoke\" states no ground; read as requiring the HCSO to act on the grounds and by the procedure of Article VII"] },
  -- III(A)
  { id := "28G.III.A.idcard", src := s28 tIIIA [1], kind := .eligibility, who := towOp,
    act := "what an Operator needs to participate in Law Enforcement Tows within the unincorporated areas of Harris County",
    cond := [.fact "a current ID card(s) issued by the HCSO"],
    model := [``BusinessTowOperations.Operator, ``BusinessTowOperations.operatorMayParticipate] },
  { id := "28G.III.A.allow", src := s28 tIIIA [2], kind := .prohibition, who := .anyPerson,
    act := "allow, permit, or cause any person to drive or operate any Permitted Tow Truck at a Law Enforcement Scene or Evidentiary Crime Scene unless the Operator also has a current ID card issued by the HCSO",
    model := [``BusinessTowOperations.allowingViolation] },
  { id := "28G.III.A.display", src := s28 tIIIA [3], kind := .obligation, who := towOp,
    act := "clearly display the ID card on his/her person when at a Law Enforcement Scene",
    model := [``BusinessTowOperations.displayViolation] },
  { id := "28G.III.A.employer", src := s28 tIIIA [4], kind := .standard, who := towOp,
    act := "the Operator's Current Employer is listed on the Operator's ID card" },
  { id := "28G.III.A.change", src := s28 tIIIA [4], kind := .obligation, who := towOp,
    act := "have changes in employer corrected on the Operator's ID card when the Operator's ID card(s) are next issued",
    timing := [.upon "the Operator's ID card(s) are next issued from the office"],
    model := [``BusinessTowOperations.employerMayLag],
    issues := [.conflict (.county 28 tIIIE [2]) "a changed employer may stand until the card is next issued, while Art. III(E) requires the Operator to file an application and pay fees to change employer"] },
  -- III(B)
  { id := "28G.III.B.apply", src := s28 tIIIB [1, 2, 3, 4, 5, 8], kind := .obligation, who := .role "applicant", whom := some hcso,
    act := "to obtain an ID card(s), submit an application on a form furnished by the HCSO providing: the name and address of the applicant; the applicant's date of birth; the applicant's height, weight, hair color, eye color, gender, race; the applicant's employer; and the applicant's signature",
    model := [``BusinessTowOperations.IdApplication, ``BusinessTowOperations.idApplicationComplete],
    hence := ["28G.III.D.issue"] },
  { id := "28G.III.B.felony", src := s28 tIIIB [1, 6], kind := .obligation, who := .role "applicant",
    act := "state on the application whether the applicant was convicted of a felony offense in the past five years preceding the date of the application (including probation and/or deferred adjudication)",
    vals := [⟨"felony look-back", .eq (qty 5 .year)⟩],
    model := [``BusinessTowOperations.felonyLookbackYears, ``BusinessTowOperations.mustDisclose, ``BusinessTowOperations.lookbacks_differ],
    issues := [.ambiguous "\"convicted ... (including probation and/or deferred adjudication)\" reaches dispositions that the I(D)(11) definition of Conviction does not mention"] },
  { id := "28G.III.B.turpitude", src := s28 tIIIB [1, 7], kind := .obligation, who := .role "applicant",
    act := "state on the application whether the applicant was convicted of a crime involving moral turpitude within the last 10 years",
    vals := [⟨"moral turpitude look-back", .eq (qty 10 .year)⟩],
    model := [``BusinessTowOperations.turpitudeLookbackYears, ``BusinessTowOperations.mustDisclose] },
  -- III(C)
  { id := "28G.III.C.nofee", src := s28 tIIIC [1], kind := .fee, who := .role "applicant for an ID card",
    act := "no fee is required to submit an application",
    vals := [⟨"application fee", .eq (usd 0)⟩],
    model := [``Towing.fee, ``Towing.applications_free] },
  { id := "28G.III.C.cardfee", src := s28 tIIIC [1], kind := .fee, who := .role "applicant for an ID card",
    act := "no ID card is issued until the applicable ID card fee as provided in Article VIII is paid",
    vals := [⟨"ID card fee", .eq (.paramRef "ID card fee" (.county 28 art8))⟩],
    model := [``Towing.fee, ``Towing.id_card_rows_all_15, ``BusinessTowOperations.no_card_unpaid] },
  -- III(D)
  { id := "28G.III.D.issue", src := s28 tIIID [1], kind := .obligation, who := hcso,
    act := "issue an ID card after the applicant satisfies the requirements of Article III",
    model := [``BusinessTowOperations.mustIssueIdCard],
    hence := ["28G.III.D.register"] },
  { id := "28G.III.D.register", src := s28 tIIID [2], kind := .obligation, who := towOp, whom := some tmc,
    act := "register with the Tow management company and download their app to receive dispatch requests",
    timing := [.other "after an ID card is issued"],
    model := [``BusinessTowOperations.postIssueDuties],
    issues := [.gap "no time limit is set for registering and downloading the app"] },
  -- III(E)
  { id := "28G.III.E.expire", src := s28 tIIIE [1], kind := .validity,
    act := "each ID card expires one year from the date the ID card was issued",
    timing := [.lasting (qty 1 .year)] },
  { id := "28G.III.E.renew", src := s28 tIIIE [2], kind := .obligation, who := towOp, whom := some hcso,
    act := "to renew or replace his or her ID card or change employer, file an application and pay the fees provided in Article VIII",
    vals := [⟨"renewal, replacement or change fee", .eq (.paramRef "ID card renewal/replacement fee" (.county 28 art8))⟩],
    refs := [.county 28 art8],
    model := [``Towing.fee] },
  { id := "28G.III.E.lost", src := s28 tIIIE (lns 3 4), kind := .permission, who := towOp,
    act := "obtain a replacement ID card by filing a police report and paying a Replacement Fee as provided in Article VIII",
    cond := [.fact "the Operator's ID card(s) is lost or destroyed"],
    vals := [⟨"Replacement Fee", .eq (.paramRef "ID card Replacement Fee" (.county 28 art8))⟩],
    model := [``Towing.fee] }]

def towIIAsides : List Aside := [
  hist tIIA 10, hist tIIB 20, hist tIIC 2, hist tIID 3, hist tIIE 3, hist tIIF 4, hist tIIG 7,
  hist tIIH 12, hist tIII 11, hist tIIJ 3, hist tIIK 2, hist tIIIA 5, hist tIIIB 9, hist tIIIC 2,
  hist tIIID 3, hist tIIIE 5]

/-! ## The shard -/

def norms : List Norm := class1 ++ class2 ++ venues ++ towI ++ towII

def sameAs : List SameAs := class1SameAs ++ class2SameAs ++ venueSameAs

def asides : List Aside := class1Asides ++ class2Asides ++ venueAsides ++ towIAsides ++ towIIAsides

def shard : Shard := { id := "S18", items := items, norms := norms, sameAs := sameAs, asides := asides }

#guard shard.problems.isEmpty

end TxLaw.Harris.Norms.S18
