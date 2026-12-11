import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 42, Subchapter 42D: on-premise signs in the ETJ

The county's regulations for on-premise signs in the area of municipal
extraterritorial jurisdiction (Order of 5-17-1988, as amended through
1-9-2007), Sections I–VII. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – signs, places, the scenic districts, the two Houston sign codes.
2. **The text, clause by clause** – definitions (§ I), which Houston code a
   sign must meet and the 60 percent destruction rule (§ II), inspection
   entry, stop orders, revocation and appeals (§ III), permits (§ IV), notice,
   hearing and removal (§ V), the toll road conflict rule (§ VI), penalties
   (§ VII).
3. **Statements and proofs**.

**Units.** Calendar dates are `yyyymmdd` numbers (`19870831` is August 31,
1987); periods are in days; times of day in minutes after midnight; distances
in feet; costs in cents.

**Not in this file.** The two Houston sign codes the Subchapter adopts by
reference (Appendices A and B) are documents linked from the code, not in the
data: § II's "location, height, size and anchoring requirements" are modelled
only as *which* code governs and *which of its provisions* apply, not as their
content. (The 1993 code's own text, as reproduced as Chapter 46, is modelled
in `SignsHouston1` and its siblings.) § VIII (severability), the Scenic
Districts map and the appendices are recorded as narrative/external.

Findings stated as theorems rather than settled silently:
* § II names a code for signs erected from August 31, 1987 to before July 20,
  1994 and for signs erected on or after November 1, 1994; a sign erected
  between July 20 and October 31, 1994 has no code (`gap_1994`).
* § II ¶2's scenic district rule, read as pointing back to ¶1 ("the City of
  Houston Sign Code to in Section II 1."), adds nothing to ¶1
  (`scenic_rule_adds_nothing`).
* § III lets a party appeal to Commissioners Court with notice "no less than
  10 days following the decision" — literally, not before day 10; read as a
  deadline it is the reverse (`cc_appeal_readings_disagree`).
* § IV voids a construction permit unless the sign is completed "within one
  180 days" (taken as 180 days; `construction_permit_life`).
* In § I the "Champions Drive" and "Champion Forest Drive" Scenic Districts
  have the same road, ends and date (`champions_duplicate`); the US 290 strip
  is "300 feet plus on each side", without the "one-half of the width of the
  right-of-way" every other district adds (`us290_narrower`); the T.C. Jester
  district, even after its 2007 expansion, leaves two stretches uncovered
  (`tcJester_gaps`).
* § VII makes every day a separate Class C offense (`fine_three_days`).

Minor text errors noted in comments: Cypresswood's "existing Scenic Drive",
Old Louetta's "incorporated limits", T.C. Jester's "city of within" and
"extending along extending along", a stray "Adopted January 9, 2007" line, and
§ IV's second history note citing "§ III".
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.SignsOnPremise

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- The facts § I's definitions ask about a display. -/
structure Sign where
  /-- "any outdoor display, design, pictorial or other representation" -/
  outdoor : Bool := true
  /-- constructed or placed "so that the same shall be used for advertising" -/
  usedForAdvertising : Bool := true
  /-- identifies or advertises the business, person, activity, goods, products
  or services primarily sold or offered for sale on the premises -/
  advertisesPremises : Bool := true
  /-- the premises are used for business purposes (see `businessPurposes`) -/
  premisesBusinessUse : Bool := true
  deriving DecidableEq, Repr

/-- The facts the § I definition of "Business Purposes" asks about. -/
structure PropertyUse where
  /-- the primary purpose is conducting a commercial enterprise there -/
  primaryCommercial : Bool
  /-- the enterprise is legitimate and complies "with all applicable law
  governing such activity" -/
  lawful : Bool
  deriving DecidableEq, Repr

/-- Where a sign stands. -/
structure Place where
  /-- in Harris County -/
  inCounty : Bool := true
  /-- in the extraterritorial jurisdiction of some municipality
  (Loc. Gov't Code ch. 42) -/
  inMunicipalETJ : Bool := true
  deriving DecidableEq, Repr

/-- The two City of Houston sign codes § II adopts (Appendices A and B). -/
inductive HoustonCode where
  /-- the Houston Sign Code in effect on August 31, 1987 (Appendix "A") -/
  | of1987
  /-- the Houston Sign Code placed into effect on October 14, 1993 (Appendix "B") -/
  | of1993
  deriving DecidableEq, Repr

/-- The subjects a Houston sign code provision may deal with. -/
inductive Aspect where
  | location | height | size | anchoring | permit | permitFee | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### § I Definitions -/

/-- § I "Sign": an outdoor representation used for advertising (including the
sign structure). -/
def isSign (s : Sign) : Bool := s.outdoor && s.usedForAdvertising

/-- § I "Business Purposes": property used "for the primary purpose of
conducting ... a legitimate commercial enterprise in compliance with all
applicable law". -/
def businessPurposes (u : PropertyUse) : Bool := u.primaryCommercial && u.lawful

/-- § I "On-Premise Sign": a sign advertising what is primarily sold on the
premises, "when such premises is used for business purposes". -/
def isOnPremise (s : Sign) : Bool :=
  isSign s && s.advertisesPremises && s.premisesBusinessUse

/-- § I "Sign Regulation Application Area": the municipal ETJ in the County. -/
def inApplicationArea (p : Place) : Bool := p.inCounty && p.inMunicipalETJ

/-- § I "Person": "an individual, company, corporation, partnership,
association or any other entity" — i.e. anyone. -/
inductive PersonKind where
  | individual | company | corporation | partnership | association | otherEntity
  deriving DecidableEq, Repr

def isPerson (_ : PersonKind) : Bool := true

/-- The Subchapter regulates on-premise signs in the application area. -/
def regulated (s : Sign) (p : Place) : Bool := isOnPremise s && inApplicationArea p

/-! ### § I Scenic Districts

Each district is a strip along a road between named points. The strip extends
"300 feet plus one-half of the width of the right-of-way ... on each side of
the centerline" (so its total width is 600 ft plus the right-of-way width),
"save and except any area that may be within the corporate limits of an
incorporated city or within an existing Scenic District". -/

/-- How § I words the width of a district strip. -/
inductive StripWidth where
  /-- "300 feet plus one-half of the width of the right-of-way ... on each side" -/
  | plusHalfRow
  /-- US 290: "300 feet plus on each side" (the term after "plus" is missing) -/
  | plusNothing
  deriving DecidableEq, Repr

/-- A § I Scenic District: name, road, segments (from, to), effective date
of creation (`yyyymmdd`), width wording, and later expansions. -/
structure ScenicDistrict where
  name : String
  road : String
  segments : List (String × String)
  created : Nat
  width : StripWidth := .plusHalfRow
  expansions : List (Nat × List (String × String)) := []
  deriving Repr

/-- The eighteen districts listed in § I, in the order given. -/
def scenicDistricts : List ScenicDistrict :=
  [ { name := "United States Highway 290", road := "US 290",
      segments := [("Sam Houston Toll Road", "Waller County line")], created := 19900403,
      width := .plusNothing },
    { name := "State Highway 249", road := "SH 249",
      segments := [("Beltway 8", "Montgomery County Line")], created := 19900605 },
    -- "within an existing Scenic Drive" (sic) in the original description.
    { name := "Cypresswood Drive", road := "Cypresswood Drive",
      segments := [("Grant Road", "F.M. 1960")], created := 19951201,
      expansions := [(20041201, [("33 feet east of Carolina Hills", "Fairfield Place")])] },
    { name := "Champions Drive", road := "Champion Forest Drive",
      segments := [("Bammel-North Houston Road", "Spring Cypress Road")], created := 19951201 },
    { name := "Champion Forest Drive", road := "Champion Forest Drive",
      segments := [("Bammel-North Houston Road", "Spring Cypress Road")], created := 19951201 },
    { name := "Cutten Road", road := "Cutten Road",
      segments := [("frontage road of State Highway 249", "approximately 50 feet North of Cutten Parkway")],
      created := 19951201 },
    { name := "Jones Road", road := "Jones Road",
      segments := [("Grant Road", "State Highway 249")], created := 19951201 },
    { name := "Louetta Road", road := "Louetta Road",
      segments := [("Grant Road", "Aldine Westfield Road")], created := 19951201,
      expansions := [(20041201, [("Grant Road", "Spring Cypress Road")])] },
    -- "within the incorporated limits of an incorporated city" (sic).
    { name := "Old Louetta Road", road := "Old Louetta Road",
      segments := [("Spring Cypress Road", "Louetta Road")], created := 19951201 },
    { name := "Spring Cypress Road", road := "Spring Cypress Road",
      segments := [("State Highway 249", "Old Louetta Road")], created := 19951201,
      expansions := [(20041201, [("Little Cypress Creek", "State Highway 249"),
                                 ("Telge Road", "U.S. 290")])] },
    { name := "F.M. 1960", road := "F.M. 1960",
      segments := [("Lee Road", "city limits of Houston at Northern Center Railroad"),
                   ("city limits of Houston west of Mills Road", "U.S. 290")], created := 20041201 },
    { name := "Ella Boulevard", road := "Ella Boulevard",
      segments := [("city limits of Houston", "Cypress Cove Drive"),
                   ("Blue Cypress Drive", "Falvel Road")], created := 20041201 },
    -- Expansion text: "extending along extending along" and "city of within" (sic);
    -- followed by a stray line "Adopted January 9, 2007".
    { name := "T.C. Jester Boulevard", road := "T.C. Jester Boulevard",
      segments := [("N. Sam Houston Parkway W.", "20 feet south of HCFCD No. P145-00-00"),
                   ("148 feet southeast of Cornerstone Park Drive", "F.M. 1960"),
                   ("120 feet southeast of Pebble Trace Drive", "112 feet northeast of Ivy Falls Drive"),
                   ("113 feet southeast of Springton Lane", "152 feet northwest of Slashwood Lane"),
                   ("Louetta Road", "105 feet northwest of Center Court Drive"),
                   ("Spring Cypress/Klein Cemetery Road", "25 feet northwest of Windrose Trail Lane")],
      created := 20041201,
      expansions := [(20070201,
        [("112 feet northeast of Ivy Falls Drive", "113 feet southeast of Springton Lane"),
         ("152 feet northwest of Slashwood Lane", "Louetta Road"),
         ("105 feet northwest of Center Court Drive", "Spring Cypress Road"),
         ("25 feet northwest of Windrose Trail Lane", "F.M. 2920")])] },
    { name := "Stuebner Airline Road", road := "Stuebner Airline Road",
      segments := [("F.M. 1960", "F.M. 2920")], created := 20041201 },
    { name := "Veterans Memorial", road := "Veterans Memorial",
      segments := [("N. Sam Houston Parkway", "F.M. 1960")], created := 20041201 },
    { name := "Kuykendahl Road", road := "Kuykendahl Road",
      segments := [("city limits of Houston", "Spring Creek Bridge")], created := 20041201 },
    { name := "Walters Road", road := "Walters Road",
      segments := [("Gears Road", "Canton Oaks Court")], created := 20041201 },
    { name := "F.M. 2100", road := "F.M. 2100",
      segments := [("U.S. Highway 90", "county line of Harris County")], created := 20070201 } ]

/-- Total width of a district strip in feet, given the right-of-way width in
feet: 300 ft plus half the right-of-way on each side, i.e. 600 + row. For US
290, read literally, 300 ft on each side. -/
def stripWidth (w : StripWidth) (row : Nat) : Nat :=
  match w with
  | .plusHalfRow => 600 + row
  | .plusNothing => 600

/-- A point `dist` feet from the centerline lies in the strip (compared in
doubled feet so that half the right-of-way is exact). -/
def inStrip (w : StripWidth) (row dist : Nat) : Bool := 2 * dist ≤ stripWidth w row

/-- § I: a point in the strip is in the district unless it is "within the
corporate limits of an incorporated city or within an existing Scenic District". -/
def inScenicDistrict (w : StripWidth) (row dist : Nat) (inCity inExistingDistrict : Bool) : Bool :=
  inStrip w row dist && !inCity && !inExistingDistrict

/-! ### § II Which Houston code a sign must meet -/

/-- § II ¶1: signs erected "on or after August 31, 1987, and before July 20,
1994" conform to the 1987 Houston code; "All signs erected on or after
November 1, 1994" to the 1993 code. Otherwise § II names none. -/
def applicableCode (erected : Nat) : Option HoustonCode :=
  if 19870831 ≤ erected && erected < 19940720 then some .of1987
  else if 19941101 ≤ erected then some .of1993
  else none

/-- § II ¶1: "Only those provisions of the City of Houston Sign Code which
relate to location, height, size and anchoring of on-premise signs shall
apply"; provisions on permits or permit fees "shall not apply". -/
def houstonProvisionApplies : Aspect → Bool
  | .location | .height | .size | .anchoring => true
  | _ => false

/-- § II ¶2: a sign erected in a Scenic District "on or after the date of
creation" conforms to "the City of Houston Sign Code to in Section II 1.
above". **A choice:** the garbled reference is read as "the code referred to
in ¶1", i.e. `applicableCode`. Before the district's creation ¶2 says nothing. -/
def scenicCode (created erected : Nat) : Option HoustonCode :=
  if created ≤ erected then applicableCode erected else none

/-- § II ¶3: a sign "is considered to have been destroyed if the cost of
re-erecting ... is more than 60 percent of the cost of erecting a new sign".
Costs in cents. -/
def destroyed (repairCost newCost : Nat) : Bool := repairCost * 100 > 60 * newCost

/-- Why a sign was taken down (§ II ¶3). -/
inductive TakenDown where
  | notTakenDown
  | maintenance
  /-- "changing the letters, symbols or other matter on such sign" -/
  | copyChange
  | otherPurpose
  deriving DecidableEq, Repr

/-- § II ¶3: when a sign (or a substantial part) is destroyed, or taken down
"for any purpose other than maintenance operations or for changing the
letters", it may be rebuilt only "in full conformance with" the 1993 code.
**A choice:** "blown down" counts only when the 60 percent test is met
("blown down or otherwise destroyed"). -/
def mustRebuildTo1993 (repairCost newCost : Nat) (t : TakenDown) : Bool :=
  destroyed repairCost newCost || t == .otherPurpose

/-- § II ¶3: a cabinet replacement must "remain the same size as previously
permitted and conform" to the 1993 code; a voluntary replacement "not incident
to the sign structure being blown down or destroyed" is not permitted unless
the structure is also brought into conformity with the 1993 code. -/
def cabinetReplacementAllowed (sameSize cabinetConforms incidentToDestruction
    structureConforms : Bool) : Bool :=
  sameSize && cabinetConforms && (incidentToDestruction || structureConforms)

/-! ### § III Administration and enforcement -/

inductive Weekday where
  | mon | tue | wed | thu | fri | sat | sun
  deriving DecidableEq, Repr

/-- § III ¶2(b): entry for inspection "between the hours of 8:00 a.m and 5:00
p.m., Mondays through Saturdays" on presenting identification; at any time
where "extreme hazards are known to exist" and the person in charge "is not
available (after ... a good faith effort to locate" them). `minute` is minutes
after midnight; the hours are taken as inclusive. -/
def entryAllowed (d : Weekday) (minute : Nat) (idShown hazard inChargeAvailable
    goodFaithEffort : Bool) : Bool :=
  idShown &&
    ((d != .sun && 8 * 60 ≤ minute && minute ≤ 17 * 60) ||
     (hazard && !inChargeAvailable && goodFaithEffort))

/-- § III ¶2(c): a stop order is in writing, "Where the work presents hazards
of probable, imminent injury ... the County Engineer's Office shall not be
required to give written notice." -/
def writtenStopOrderRequired (imminentHazard : Bool) : Bool := !imminentHazard

/-- § III ¶2(c): after a stop order the Office "shall initiate proceedings to
revoke any permit ... unless the cause of the stop order is resolved". -/
def mustInitiateRevocation (resolved : Bool) : Bool := !resolved

/-- § III ¶2(d): permits may be revoked after notice and hearing under § V;
if the Office finds health, safety or welfare endangered it "may immediately
revoke". -/
def mayRevokeBeforeHearing (endangered : Bool) : Bool := endangered

/-- § III ¶2(d): after an immediate revocation the hearing is "conducted not
later than three business days after the effective date of the revocation
unless the affected permittee requests a later date in writing". -/
def emergencyHearingTimely (businessDaysAfter : Nat) (writtenRequestForLater : Bool) : Bool :=
  writtenRequestForLater || businessDaysAfter ≤ 3

/-- § III ¶3: an appeal of a decision of the Office lies "within 30 days after
the decision". -/
def engineerAppealTimely (daysAfter : Nat) : Bool := daysAfter ≤ 30

/-- § III ¶3 / § V: the hearing "shall be conducted by a member of
Commissioners Court, appointed by the Commissioners Court as hearing examiner,
and shall be held in accordance with the Administrative Procedure Act". -/
structure Hearing where
  examinerIsCommissioner : Bool
  appointedByCourt : Bool
  underAPA : Bool
  partyMayPresent : Bool
  deriving DecidableEq, Repr

def hearingValid (h : Hearing) : Bool :=
  h.examinerIsCommissioner && h.appointedByCourt && h.underAPA && h.partyMayPresent

/-- § III ¶3, as written: written notice of appeal to Commissioners Court "no
less than 10 days following the decision" — at least 10 days after it. -/
def ccAppealTimelyLiteral (daysAfter : Nat) : Bool := 10 ≤ daysAfter

/-- § III ¶3, read as a deadline ("no more than 10 days"). -/
def ccAppealTimelyDeadline (daysAfter : Nat) : Bool := daysAfter ≤ 10

/-- § III ¶3: the appeal to Commissioners Court also requires that the party
"complies with the decision ... pending appeal, unless the County Engineer's
Office directs otherwise". Both notice readings are offered as a parameter. -/
def ccAppealAllowed (timely : Nat → Bool) (daysAfter : Nat) (writtenNotice complies
    excused : Bool) : Bool :=
  timely daysAfter && writtenNotice && (complies || excused)

/-! ### § IV Permits -/

/-- § IV ¶1: "On or after May 31, 1988, no person shall erect an on-premise
sign in the extraterritorial jurisdiction without first having secured
construction and operating permits". -/
def permitsNeededBeforeErecting (erected : Nat) : Bool := 19880531 ≤ erected

/-- § IV ¶1: signs "erected on or after August 31, 1987, but prior to May 31,
1988, must receive operating permits within 180 days after the effective
date of these regulations" (the effective date is not stated; days are
counted from it). -/
def retroactivePermitCase (erected : Nat) : Bool :=
  19870831 ≤ erected && erected < 19880531

def retroactivePermitTimely (daysAfterEffective : Nat) : Bool := daysAfterEffective ≤ 180

/-- § IV ¶2: to receive an operating permit a sign erected on or after
August 31, 1987 "must conform to the requirements of these regulations". -/
def operatingPermitIssuable (erected : Nat) (conforms : Bool) : Bool :=
  19870831 ≤ erected && conforms

/-- § IV ¶3: a permit "secured through subterfuge and ... not in full
compliance" "shall be revoked" (after notice and hearing under § V). -/
def mustRevokeForSubterfuge (subterfuge compliant : Bool) : Bool := subterfuge && !compliant

/-- § IV ¶4: a permitted sign is "plainly marked with the name of the owner,
lessee or the sign company" and has a numbered sticker, tag or token
"conspicuous and easily identifiable from an adjacent public street". -/
structure Marking where
  nameShown : Bool
  numberedTagAffixed : Bool
  conspicuousFromStreet : Bool
  deriving DecidableEq, Repr

def markingOk (m : Marking) : Bool := m.nameShown && m.numberedTagAffixed && m.conspicuousFromStreet

/-- Who signed an application (§ IV ¶5). -/
inductive Applicant where
  | premisesOwner | authorizedLessee | signCompany | other
  deriving DecidableEq, Repr

/-- § IV ¶5: the application is "accompanied by drawings and descriptive
data" and "executed and verified by the owner of the premises ... or the
authorized lessee". -/
def applicationValid (a : Applicant) (drawings verified : Bool) : Bool :=
  drawings && verified && (a == .premisesOwner || a == .authorizedLessee)

/-- § IV ¶5: the Office "shall issue the construction permit" if the plans
conform to these regulations and other laws; § IV ¶7: the applicant keeps an
office in Harris County or a recorded agent for service there. -/
def constructionPermitIssues (appValid plansConform otherLawsOk harrisOfficeOrAgent : Bool) : Bool :=
  appValid && plansConform && otherLawsOk && harrisOfficeOrAgent

/-- § IV ¶5: "Upon construction of the sign in accordance with the plans and
specifications, the County Engineer's Office shall issue the operating permit." -/
def operatingPermitIssues (hasConstructionPermit builtPerPlans : Bool) : Bool :=
  hasConstructionPermit && builtPerPlans

/-- § IV ¶6: a construction permit is "null and void unless construction of a
sign is completed within one 180 days [sic], or the permit is renewed for an
additional 180 days". One renewal is provided for. -/
def constructionPermitVoid (daysToComplete : Nat) (renewed : Bool) : Bool :=
  daysToComplete > (if renewed then 360 else 180)

/-! ### § V Revocation and removal -/

/-- How a notice is delivered. -/
inductive Service where
  | certifiedMail | personal | regularMail | posted
  deriving DecidableEq, Repr

/-- § V ¶3: "all written notices to alter or remove a sign or revoke a permit"
go "by certified mail or written notice served personally". -/
def serviceOk : Service → Bool
  | .certifiedMail | .personal => true
  | _ => false

/-- § V ¶3: "If the sign is not conforming within 10 days, the County
Engineer's office shall give notice ... of a hearing to revoke the permit and
remove the sign at the expense of the owner, lessee, permittee, or person
responsible". -/
def hearingNoticeDue (daysSinceNotice : Nat) (conforming : Bool) : Bool :=
  !conforming && daysSinceNotice > 10

/-- § V ¶2: once a permit is revoked the responsible person "must cease
construction or remove the sign". -/
def mustCeaseOrRemove (revoked : Bool) : Bool := revoked

/-! ### § VI Conflicts -/

inductive Regulations where
  | onPremise42D
  /-- the Toll Road Sign Regulations (effective August 20, 1985) -/
  | tollRoad
  deriving DecidableEq, Repr

/-- § VI: in a conflict, the Toll Road Sign Regulations control for ETJ signs
"visible from the main-travelled way of a County tollroad ... and ... erected
for the purpose of having the message seen from" it. -/
def controlling (conflict visible erectedToBeSeen : Bool) : Regulations :=
  if conflict && visible && erectedToBeSeen then .tollRoad else .onPremise42D

/-! ### § VII Penalties -/

/-- § VII: a violation is a Class C misdemeanor. -/
def offenseGrade : Grade := .classC

/-- § VII: "Each day in which a violation occurs shall constitute a separate
offense": the highest total fine in dollars for `days` days (Penal Code § 12.23). -/
def maxTotalFine (days : Nat) : Nat := days * maxFine offenseGrade

/-! ## 3. Statements and proofs -/

/-- Every on-premise sign is a sign, and regulation needs the ETJ. -/
theorem onPremise_isSign (s : Sign) (h : isOnPremise s = true) : isSign s = true := by
  simp only [isOnPremise, Bool.and_eq_true] at h; exact h.1.1

theorem regulated_needs_etj (s : Sign) (p : Place) (h : regulated s p = true) :
    p.inMunicipalETJ = true := by
  simp [regulated, inApplicationArea] at h; exact h.2.2

/-- A sign on premises not used for business purposes is not an on-premise sign. -/
theorem no_business_no_onPremise (s : Sign) (h : s.premisesBusinessUse = false) :
    isOnPremise s = false := by simp [isOnPremise, h]

/-- **A four-month gap.** No Houston code is named for a sign erected between
July 20 and October 31, 1994, nor for one erected before August 31, 1987. -/
theorem gap_1994 : applicableCode 19940719 = some .of1987 ∧ applicableCode 19940720 = none ∧
    applicableCode 19941031 = none ∧ applicableCode 19941101 = some .of1993 ∧
    applicableCode 19870830 = none := by decide

/-- The 1987 code and the 1993 code never both apply. -/
theorem codes_exclusive (d : Nat) : applicableCode d ≠ none →
    (applicableCode d = some .of1987 ↔ d < 19940720) := by
  unfold applicableCode
  by_cases h1 : 19870831 ≤ d <;> by_cases h2 : d < 19940720 <;> by_cases h3 : 19941101 ≤ d <;>
    simp [h1, h2, h3] <;> omega

/-- Under the reading of ¶2 as pointing to ¶1, the scenic rule changes nothing
for a sign erected after the district's creation. -/
theorem scenic_rule_adds_nothing (created erected : Nat) (h : created ≤ erected) :
    scenicCode created erected = applicableCode erected := by
  simp [scenicCode, h]

/-- Permit and fee provisions of the Houston code never apply in the ETJ. -/
theorem no_houston_permits : houstonProvisionApplies .permit = false ∧
    houstonProvisionApplies .permitFee = false := by decide

/-- 60 percent exactly is not destroyed; one cent more is (on a $10,000 sign). -/
theorem sixty_percent_edge : destroyed 6_000_00 10_000_00 = false ∧
    destroyed 6_000_01 10_000_00 = true := by decide

/-- Maintenance and copy changes never trigger the 1993 rebuild rule unless the
sign is destroyed. -/
theorem maintenance_safe (r n : Nat) (h : destroyed r n = false) :
    mustRebuildTo1993 r n .maintenance = false ∧ mustRebuildTo1993 r n .copyChange = false := by
  simp [mustRebuildTo1993, h]

/-- A voluntary cabinet swap on a nonconforming structure is never allowed. -/
theorem voluntary_cabinet_needs_structure (a b : Bool) :
    cabinetReplacementAllowed a b false false = false := by cases a <;> cases b <;> rfl

/-- No entry on Sunday without an emergency; and an emergency entry still
needs identification. -/
theorem sunday_entry (m : Nat) (a g : Bool) : entryAllowed .sun m true false a g = false ∧
    entryAllowed .sun m false true false true = false := by
  constructor <;> simp [entryAllowed]

/-- Weekday hours: 8:00 a.m. in, 5:01 p.m. out. -/
theorem entry_hours : entryAllowed .sat 480 true false true false = true ∧
    entryAllowed .sat 1021 true false true false = false := by decide

/-- **The Commissioners Court appeal clock reads two ways.** Notice on day 5
is too early as written but timely as a deadline; on day 30 the reverse. -/
theorem cc_appeal_readings_disagree :
    ccAppealTimelyLiteral 5 = false ∧ ccAppealTimelyDeadline 5 = true ∧
    ccAppealTimelyLiteral 30 = true ∧ ccAppealTimelyDeadline 30 = false := by decide

/-- Only day 10 satisfies both readings. -/
theorem cc_appeal_only_day_10 (d : Nat) :
    (ccAppealTimelyLiteral d && ccAppealTimelyDeadline d) = true ↔ d = 10 := by
  simp [ccAppealTimelyLiteral, ccAppealTimelyDeadline]; omega

/-- The emergency hearing must come within 3 business days unless the
permittee asks in writing for later. -/
theorem emergency_hearing (n : Nat) (h : 3 < n) : emergencyHearingTimely n false = false := by
  simp [emergencyHearingTimely]; omega

/-- A sign erected before May 31, 1988 needed no permit before erection; one
erected before August 31, 1987 falls under neither § II nor § IV's permit
rules (`gap_1994` shows § II names no code for it either). -/
theorem pre_1987_untouched :
    permitsNeededBeforeErecting 19870830 = false ∧ retroactivePermitCase 19870830 = false ∧
    operatingPermitIssuable 19870830 true = false := by decide

/-- § IV's two permit regimes meet exactly at May 31, 1988. -/
theorem permit_regimes_partition (d : Nat) (h : 19870831 ≤ d) :
    (retroactivePermitCase d || permitsNeededBeforeErecting d) = true ∧
    (retroactivePermitCase d && permitsNeededBeforeErecting d) = false := by
  simp [retroactivePermitCase, permitsNeededBeforeErecting]; omega

/-- A construction permit lives 180 days, or 360 with its one renewal. -/
theorem construction_permit_life :
    constructionPermitVoid 180 false = false ∧ constructionPermitVoid 181 false = true ∧
    constructionPermitVoid 360 true = false ∧ constructionPermitVoid 361 true = true := by decide

/-- A sign company cannot sign the application itself. -/
theorem sign_company_cannot_apply (d v : Bool) : applicationValid .signCompany d v = false := by
  cases d <;> cases v <;> rfl

/-- The hearing notice can come no earlier than day 11 after the first notice. -/
theorem hearing_notice_day (n : Nat) (c : Bool) (h : hearingNoticeDue n c = true) : 11 ≤ n := by
  simp [hearingNoticeDue] at h; omega

/-- § VI: a sign merely visible from a toll road, not erected to be seen from
it, stays under these regulations even in a conflict. -/
theorem visible_not_enough : controlling true true false = .onPremise42D ∧
    controlling true true true = .tollRoad := by decide

/-- Three days of violation: up to $1,500. -/
theorem fine_three_days : maxTotalFine 3 = 1_500 := by decide

/-- **Two names, one district.** "Champions Drive" and "Champion Forest Drive"
Scenic Districts run along the same road between the same points from the
same date. -/
theorem champions_duplicate :
    (scenicDistricts.filter (fun d => d.road == "Champion Forest Drive")).map
      (fun d => (d.segments, d.created)) =
      [([("Bammel-North Houston Road", "Spring Cypress Road")], 19951201),
       ([("Bammel-North Houston Road", "Spring Cypress Road")], 19951201)] := by decide

/-- **US 290's strip is narrower as written.** With any right-of-way, the
literal "300 feet plus on each side" strip is narrower than the "plus one-half
of the width of the right-of-way" strip of every other district. -/
theorem us290_narrower (row : Nat) (h : 0 < row) :
    stripWidth .plusNothing row < stripWidth .plusHalfRow row := by
  simp [stripWidth]; omega

theorem only_us290_plusNothing :
    (scenicDistricts.filter (fun d => d.width == .plusNothing)).map (·.name) =
      ["United States Highway 290"] := by decide

/-- Eighteen districts, listed in order of creation. -/
theorem districts_chronological :
    scenicDistricts.length = 18 ∧
    (scenicDistricts.map (·.created)).Pairwise (· ≤ ·) := by decide

/-- A point 350 ft from the centerline of a 120 ft right-of-way is in an
ordinary district strip (limit 360 ft) unless inside a city. -/
example : inScenicDistrict .plusHalfRow 120 350 false false = true ∧
    inScenicDistrict .plusHalfRow 120 350 true false = false ∧
    inScenicDistrict .plusHalfRow 120 361 false false = false := by decide

/-! ### T.C. Jester coverage

The T.C. Jester landmarks in the order the text lists them, taken (a choice)
as their order along the road from south to north:
0 N. Sam Houston Pkwy W., 1 20 ft S of HCFCD P145, 2 148 ft SE of Cornerstone
Park, 3 F.M. 1960, 4 120 ft SE of Pebble Trace, 5 112 ft NE of Ivy Falls, 6 113
ft SE of Springton, 7 152 ft NW of Slashwood, 8 Louetta Road, 9 105 ft NW of
Center Court, 10 Spring Cypress (/Klein Cemetery) Road, 11 25 ft NW of Windrose
Trail, 12 F.M. 2920. -/

/-- 2004 segments, as landmark index pairs. -/
def tcJester2004 : List (Nat × Nat) := [(0, 1), (2, 3), (4, 5), (6, 7), (8, 9), (10, 11)]
/-- 2007 expansion segments. -/
def tcJester2007 : List (Nat × Nat) := [(5, 6), (7, 8), (9, 10), (11, 12)]

/-- Is the stretch between landmarks `i` and `i+1` covered? -/
def covered (segs : List (Nat × Nat)) (i : Nat) : Bool :=
  segs.any fun (a, b) => a ≤ i && i + 1 ≤ b

/-- **Two stretches stay out.** After the 2007 expansion the district still
omits the stretch from 20 ft south of HCFCD P145 to 148 ft southeast of
Cornerstone Park, and from F.M. 1960 to 120 ft southeast of Pebble Trace; the
expansion fills exactly the other gaps. -/
theorem tcJester_gaps :
    (List.range 12).filter (fun i => !covered (tcJester2004 ++ tcJester2007) i) = [1, 3] ∧
    (List.range 12).filter (fun i => !covered tcJester2004 i) = [1, 3, 5, 7, 9, 11] := by decide

/-! ## Citations -/

/-- County provisions encoded here. -/
def countyCites : List (Nat × String) :=
  [(42, "I_Definitions"),
   (42, "II_Location,_Height,_Size,_And_Anchoring_Of_On-Premise_Signs"),
   (42, "III_Administration_And_Enforcement"),
   (42, "IV_Permits"),
   (42, "V_Revocation_And_Removal"),
   (42, "VI_Conflicts"),
   (42, "VII_Penalties")]

#guard countyCitesExist countyCites

/-- State sections the text names: the ETJ (Loc. Gov't Code § 42.021), the
APA hearing (Gov't Code § 2001.001 ff.) and the Class C fine (Penal Code § 12.23). -/
def cites : List (Code × String) := [(.LG, "42.021"), (.GV, "2001.001"), (.PE, "12.23")]

#guard citesExist cites

end TxLaw.Harris.Rules.SignsOnPremise
