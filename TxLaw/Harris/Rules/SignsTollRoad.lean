import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 41, Subchapter 41F: signs visible from a county toll road

The *Regulations of Harris County for the Placement of Signs Visible from the
Main-Traveled Way of a Toll Road within Harris County, Texas* (Order of
2-10-1998, pt. 1, as amended 12-8-2009), §§ 1–13, written from the text in
`data/derived/harris/text.jsonl`:

1. **Types** – sign types and special functions, a sign's facts.
2. **The text, clause by clause** – scope and visibility (§§ 1–2); the type
   and function classes (§ 3); stop orders, appeals and variances (§ 4); the
   permit requirement, its exceptions, the prohibited list, relocation,
   existing signs, subterfuge, identification and the 180-day construction
   limit (§ 5); applications (§ 6); maintenance (§ 7); removal and revocation
   (§§ 8–9); electrical limits (§ 10); height, Tables "A" and "B", area and
   quantity (§ 11); marquee and V-type construction (§ 12); the offense (§ 13).
3. **Statements and proofs**.

**Units.** Distances and heights in feet unless a name says inches; areas in
square feet; times in days (seconds for the five-minute message rule);
dates `yyyymmdd`.

Findings stated as theorems: a 40 sq ft window sign needs a permit while a 40
sq ft construction sign does not (`forty_square_feet_boundary`); Table "A" has
a row for 500 ft and one for "500+", but the rounding-down rule sends every
distance over 500 ft to the 500 ft row (`tableA_500_plus_unreachable`); Table
"B" gives a single business at exactly 250 ft both 75 and 100 sq ft
(`tableB_250_overlap`); a combined multi-business wall sign is capped at twice
the smallest Table "A" size, 150 sq ft, even where one business alone may have
1,000 (`combined_sign_cap_small`); §§ 4 and 5 send revocation "notice and
hearing" to § 8, which has neither — they are in § 9 (`notice_and_hearing_in_9`);
the order dates disagree (1998 in the history notes, "Adopted February 10,
1988" at the end; "Order of 12-8-2009" versus the editor's "December 9, 2009")
(`order_dates_disagree`). § 5 cites "Section 3(b)(2)" for portable signs;
§ 3 has no such labels as published, and the portable class is the second
special function, which is taken to be what is meant (`portable_is_3b2`).

Not modelled: the toll road system map (a linked image), the building, fire
and safety codes signs must meet, the Administrative Procedure Act and Open
Meetings Act procedures, and Transportation Code ch. 395 compensation amounts.
This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.SignsTollRoad

open TxLaw.Rules

/-! ## 1. Types -/

/-- § 3(a): every sign is one of these types. -/
inductive SignType where
  | berm | marquee | projecting | roof | wall
  deriving DecidableEq, Repr

/-- § 3(b): special-function classes, in the order listed. -/
inductive Function where
  | electrical | portable | spectacular | temporary
  deriving DecidableEq, Repr

/-- § 3(b) in published order (for the "Section 3(b)(2)" reference). -/
def specialFunctions : List Function := [.electrical, .portable, .spectacular, .temporary]

/-! ## 2. The text, clause by clause -/

/-! ### Subchapter 41F heading and history -/

/-- Subchapter 41F editor's note: "The Order adopted on December 9, 2009 was
effective on January 1, 2010." -/
def editorAdopted : Nat := 2009_12_09
/-- Editor's note: effective January 1, 2010. -/
def editorEffective : Nat := 2010_01_01
/-- History notes of §§ 1–14: "Order of 2-10-1998 ... Order of 12-8-2009". -/
def historyOrders : List Nat := [1998_02_10, 2009_12_08]
/-- Closing note after § 14: "Adopted February 10, 1988 amended December 8, 2009". -/
def closingAdopted : Nat := 1988_02_10

/-! ### §§ 1–2: scope, definitions, visibility -/

/-- § 2 "Visible": a sign within 660 feet of the edge of pavement of the
main-traveled way is presumed visible and erected to be seen from it; beyond
660 feet there is no presumption either way, and the test is whether any
message-bearing part is legible. -/
def visible (distFt : Nat) (legible : Bool) : Bool := distFt ≤ 660 || legible

/-- § 1 Scope: the regulations apply to signs visible from the main-traveled
way of a toll road and erected to have the message seen from it. Within 660
feet the purpose is presumed (§ 2). -/
def inScope (distFt : Nat) (legible erectedToBeSeen : Bool) : Bool :=
  visible distFt legible && (distFt ≤ 660 || erectedToBeSeen)

/-- § 2 "County Toll Road": built under Transportation Code ch. 284. -/
def isCountyTollRoad (builtUnderCh284 : Bool) : Bool := builtUnderCh284

/-- § 2 "Off-Premise Sign" / "On-Premise Sign". -/
def isOnPremise (freestanding sameP : Bool) : Bool := freestanding && sameP

/-! ### § 3 Classification -/

/-- § 3 "Berm sign": components permanently affixed and the structure
beginning at grade or within six inches of grade. -/
def isBerm (permanent : Bool) (inchesAboveGrade : Nat) : Bool := permanent && inchesAboveGrade ≤ 6

/-- § 3 "Projecting sign": extends beyond the wall "more than 12 inches". -/
def isProjecting (projectionIn : Nat) : Bool := 12 < projectionIn

/-- § 3 "Spectacular sign": moving, flashing, strobe ... or automatically
changing; a message changing not more than once every five minutes (300 s) is
not "automatically changing advertising". -/
def isSpectacular (changeIntervalSec : Option Nat) (flashingOrMoving : Bool) : Bool :=
  flashingOrMoving ||
  match changeIntervalSec with
  | some s => s < 300
  | none => false

/-- § 3 "Temporary sign": light materials; but a portable sign is never temporary. -/
def isTemporary (lightMaterials portable : Bool) : Bool := lightMaterials && !portable

/-- § 3 "Portable sign": movable, incl. trailer and bench signs; removing the
wheels does not change that. -/
def isPortable (designedToMove trailerOrBench : Bool) (_wheelsRemoved : Bool) : Bool :=
  designedToMove || trailerOrBench

/-! ### § 4 Administration and enforcement -/

/-- § 4 stop order: written, given to the permit holder or applicant, their
agent, or the person doing the work, and stating when work may resume. -/
structure StopOrder where
  written : Bool
  toProperPerson : Bool
  statesResumeConditions : Bool
  deriving DecidableEq, Repr

/-- § 4: a stop order is valid, and work must "cease immediately". -/
def stopOrderValid (o : StopOrder) : Bool := o.written && o.toProperPerson && o.statesResumeConditions

/-- § 4 Appeals: notice of appeal to the County Engineer's Office "within 30
days after the decision"; heard by the County Hearing Examiner, a member of
Commissioners Court. -/
def appealTimely (daysAfterDecision : Nat) : Bool := daysAfterDecision ≤ 30

/-- § 4 Variances: written request citing the regulation, the facts, and all
possible effects; a public hearing by the hearing examiner; granted only "by a
majority of the Commissioners Court present", on undue hardship, with findings
in the minutes. -/
structure VarianceRequest where
  written : Bool
  citesRegulation : Bool
  statesFacts : Bool
  statesEffects : Bool
  undueHardship : Bool
  publicHearingHeld : Bool
  findingsInMinutes : Bool
  deriving DecidableEq, Repr

/-- § 4: may the court grant the variance with `yes` of `present` members? -/
def varianceGranted (r : VarianceRequest) (yes present : Nat) : Bool :=
  r.written && r.citesRegulation && r.statesFacts && r.statesEffects && r.undueHardship &&
    r.publicHearingHeld && r.findingsInMinutes && present < 2 * yes

/-! ### § 5 Permits: exceptions -/

/-- The § 5 "Exceptions" list (no permit required). -/
inductive Exception where
  /-- Signs painted on glass, windows or doors "less than 40 square feet". -/
  | glass (area : Nat)
  /-- Signs erected by the County, State (incl. cities, school districts), or
  Federal Government and their lessees. -/
  | government
  | railroadSafety
  | legalNoticeOrHouseNumber
  /-- Construction / sale / rental signs "not over 40 square feet", complying
  with height and placement rules. -/
  | construction (area : Nat) (heightPlacementOk : Bool)
  /-- Temporary signs: at most one per frontage road, displayed at most seven
  consecutive days in any 30-day period, at most 30 sq ft. -/
  | temporary (perFrontageRoad daysIn30 area : Nat)
  | requiredByLaw
  /-- Election signs: from 60 days before to 10 days after the election, on
  private property, lightweight, at most 50 sq ft. `daysBefore`/`daysAfter`:
  exactly one is used. -/
  | election (before : Bool) (days area : Nat) (privateProperty lightweight : Bool)
  /-- On-premise directional / parking signs, at most 10 sq ft. -/
  | directional (area : Nat)
  /-- Canopy or marquee street-number signs: no more than the number of
  entrances, each at most 10 sq ft. -/
  | streetNumber (count entrances area : Nat)
  /-- Non-commercial message signs conforming to §§ 10–12. -/
  | nonCommercial (conforms10to12 : Bool)
  /-- Motorist information panels authorized under Transp. Code ch. 395 subch. B. -/
  | motoristPanel (authorized : Bool)
  deriving DecidableEq, Repr

/-- § 5: does the exception apply? -/
def exceptionApplies : Exception → Bool
  | .glass a => a < 40
  | .government | .railroadSafety | .legalNoticeOrHouseNumber | .requiredByLaw => true
  | .construction a ok => a ≤ 40 && ok
  | .temporary n d a => n ≤ 1 && d ≤ 7 && a ≤ 30
  | .election before d a p l => (if before then d ≤ 60 else d ≤ 10) && p && l && a ≤ 50
  | .directional a => a ≤ 10
  | .streetNumber c e a => c ≤ e && a ≤ 10
  | .nonCommercial ok => ok
  | .motoristPanel ok => ok

/-- § 5 Permit Required: no one may erect, construct, reconstruct, alter,
maintain or use a sign in scope without a written permit from the County
Engineer, unless an exception applies. -/
def permitRequired (inScope : Bool) (exc : Option Exception) : Bool :=
  inScope &&
  match exc with
  | some e => !exceptionApplies e
  | none => true

/-! ### § 5: prohibited signs -/

/-- Facts that bear on the § 5 prohibited list. -/
structure Sign where
  type : SignType
  functions : List Function := []
  offPremise : Bool := false
  /-- An off-premise sign authorized by an operating permit. -/
  operatingPermit : Bool := false
  stereopticon : Bool := false
  unshieldedLights : Bool := false
  /-- A spectacular sign that only gives time, date, temperature, weather or
  stock market reports. -/
  timeTempOnly : Bool := false
  /-- Carnival devices (strings, pennants, balloons ...) not within an exception. -/
  carnivalDevice : Bool := false
  obstructsView : Bool := false
  resemblesTrafficSign : Bool := false
  governmental : Bool := false
  onTreeOrPoleOrRock : Bool := false
  interferesWithTrafficDevice : Bool := false
  inRightOfWayUnlisted : Bool := false
  /-- Conforms to §§ 10–12 (needed for projecting marquee signs). -/
  conforms : Bool := true
  deriving DecidableEq, Repr

/-- § 5 Prohibited Signs: "No permit may be granted for" these. -/
def prohibited (s : Sign) : Bool :=
  !s.conforms ||
  (s.offPremise && !s.operatingPermit) ||
  s.type == .roof ||
  s.type == .projecting ||
  s.stereopticon || s.unshieldedLights ||
  (s.functions.contains .spectacular && !s.timeTempOnly) ||
  s.carnivalDevice ||
  s.functions.contains .portable ||
  s.obstructsView ||
  (s.resemblesTrafficSign && !s.governmental) ||
  s.onTreeOrPoleOrRock || s.interferesWithTrafficDevice || s.inRightOfWayUnlisted

/-- § 5 carnival-device exceptions: corporate and institutional flags limited
to one per frontage road and two per premises. -/
def corporateFlagsOk (perFrontageRoad perPremises : Nat) : Bool :=
  perFrontageRoad ≤ 1 && perPremises ≤ 2

/-- § 5: holiday decorations removed "within 20 calendar days of the passing holiday". -/
def holidayOk (daysAfterHoliday : Nat) : Bool := daysAfterHoliday ≤ 20

/-- § 5: grand-opening streamers for "a completely new business" for no more
than 60 consecutive calendar days. -/
def grandOpeningOk (newBusiness : Bool) (days : Nat) : Bool := newBusiness && days ≤ 60

/-- § 5: non-commercial displays: code-compliant, no flashing, blinking or
searching lights, no moving parts. -/
def nonCommercialDisplayOk (codesOk flashing moving : Bool) : Bool := codesOk && !flashing && !moving

/-! ### § 5: relocation, existing signs, subterfuge, identification, construction -/

/-- § 5 Relocation: an oversize on-premise sign with a valid operating permit
may be relocated on the same premises if the County acquired its site by
eminent domain or purchase, it keeps its permitted height and size without
substantial change in materials, and it otherwise conforms. -/
def mayRelocate (operatingPermit countyAcquired samePermittedSize noMaterialChange conformsOtherwise : Bool) : Bool :=
  operatingPermit && countyAcquired && samePermittedSize && noMaterialChange && conformsOtherwise

/-- § 5 Existing Signs: a sign permitted under an earlier version is not in
violation while it complies with that permit or with these regulations. -/
def existingSignLawful (compliesOldPermit compliesNew : Bool) : Bool := compliesOldPermit || compliesNew

/-- § 5: a sign blown down, taken down, destroyed or removed (other than for
maintenance or changing letters) is re-erected only in full compliance; a
damaged sign must be fully repaired in compliance or removed within 30 days;
a voluntary can or cabinet change requires full compliance. -/
def mustFullyComply (destroyedOrRemoved forMaintenance voluntaryCabinetChange : Bool) : Bool :=
  (destroyedOrRemoved && !forMaintenance) || voluntaryCabinetChange

/-- § 5: a damaged sign is in time if repaired or removed within 30 days. -/
def damageCured (daysSinceDamage : Nat) (repairedOrRemoved : Bool) : Bool :=
  repairedOrRemoved || daysSinceDamage ≤ 30

/-- § 5 Subterfuge: a permit secured through subterfuge and not fully compliant
is void (determined with notice and hearing). -/
def voidForSubterfuge (subterfuge fullyComplies : Bool) : Bool := subterfuge && !fullyComplies

/-- § 5 Identification: owner/lessee/sign company name and a numbered County
Engineer sticker visible from an adjacent public street. -/
def identified (named sticker : Bool) : Bool := named && sticker

/-- § 5 Construction Required: the permit terminates if the sign is not
completed within 180 days from issue. -/
def permitTerminated (daysSinceIssue : Nat) (completed : Bool) : Bool :=
  !completed && 180 < daysSinceIssue

/-! ### §§ 6–9: application, maintenance, removal, revocation -/

/-- § 6: application executed and verified by the owner of the premises or the
authorized lessee, with drawings and data; the County Engineer "shall issue
the permit" if the plans conform. -/
def mustIssue (ownerOrLessee verified plansConform : Bool) : Bool := ownerOrLessee && verified && plansConform

/-- § 6: an applicant keeps an office or agent within Harris County, its
address filed with the County Engineer "or the City of Houston". -/
def serviceOk (officeOrAgentInCounty addressFiled : Bool) : Bool := officeOrAgentInCounty && addressFiled

/-- § 7: after written notice of poor maintenance, the holder has 30 days from
the notice to maintain or remove. -/
def maintenanceDeadline (noticeDay : Nat) : Nat := noticeDay + 30

/-- § 8: is compensation (Transp. Code § 395.005) owed on removal? Not for an
unlawful sign; yes for a sign legally permitted or exempt before passage. -/
def compensationOwed (unlawful legallyExistingNonconforming : Bool) : Bool :=
  !unlawful && legallyExistingNonconforming

/-- § 8: the County Engineer may revoke if the sign is maintained or built in
violation; the owner, lessee, permittee or responsible person must then remove it. -/
def mayRevoke (violation : Bool) : Bool := violation

/-- What each section provides on revocation procedure. -/
structure Procedure where
  notice : Bool
  hearing : Bool
  deriving DecidableEq, Repr

/-- § 8 states grounds for revocation but no notice or hearing. -/
def sec8Procedure : Procedure := { notice := false, hearing := false }
/-- § 9: written notice by certified mail or service; if not conforming within
10 days, notice of a hearing before a hearing examiner (a member of
Commissioners Court). -/
def sec9Procedure : Procedure := { notice := true, hearing := true }

/-- § 9: may the County Engineer notice a revocation hearing? -/
def hearingNoticeDue (daysSinceNotice : Nat) (conforming : Bool) : Bool :=
  !conforming && 10 < daysSinceNotice

/-! ### § 10 Electrical -/

/-- § 10: electrical signs — at most 10 bulbs of at most 100 watts, one 120-volt
lighting circuit, a sunshade screen dimmer, no reflectorized lights. -/
def electricalOk (bulbs maxWatts circuits volts : Nat) (dimmer reflectorized : Bool) : Bool :=
  bulbs ≤ 10 && maxWatts ≤ 100 && circuits ≤ 1 && volts == 120 && dimmer && !reflectorized

/-! ### § 11 Height, size, quantity -/

/-- § 11: "No berm sign shall exceed 12 feet in height above grade." -/
def bermHeightOk (h : Nat) : Bool := h ≤ 12

/-- § 11 Table "A" (wall signs), maximum square footage by distance from the
main-traveled way, as printed: under 100 ft → 75; 100 → 100; 150 → 200; 200 →
300; 250 → 400; 300 → 500; 350 → 600; 400 → 700; 450 → 800; 500 → 900; "500+"
→ 1000. "Intermediate distances shall be rounded down." This reading lets the
rounding rule govern, so every distance of 500 ft or more takes the 500 row. -/
def tableA (d : Nat) : Nat :=
  if d < 100 then 75
  else
    let r := min 500 (d / 50 * 50)
    2 * r - 100

/-- The other reading: the "500+" row applies to every distance over 500 ft. -/
def tableAPlus (d : Nat) : Nat := if 500 < d then 1000 else tableA d

/-- The smallest wall sign size in Table "A". -/
def tableAMin : Nat := 75

/-- § 11 Table "B" rows (berm signs) for a single business: "0 - 250" → 75,
"250+" → 100. Both rows are returned when both apply. -/
def tableBSingle (d : Nat) : List Nat :=
  (if d ≤ 250 then [75] else []) ++ (if 250 ≤ d then [100] else [])

/-- § 11 Table "B", multi-tenant: 2–3 businesses → 200, more than 3 → 300, at
any distance; "Individual business sign area shall not exceed 100 square feet." -/
def tableBMulti (businesses : Nat) : Nat := if businesses ≤ 3 then 200 else 300

/-- § 11: does a multi-tenant berm sign fit? `shares` are each business's areas. -/
def multiBermOk (shares : List Nat) : Bool :=
  2 ≤ shares.length && shares.all (· ≤ 100) && shares.foldl (· + ·) 0 ≤ tableBMulti shares.length

/-- § 11 Method: area is the enclosing rectangle plus cutouts beyond it; each
face of a double-faced, back-to-back or V sign is a separate sign. -/
def faceArea (w h cutouts : Nat) : Nat := w * h + cutouts

/-- § 11 Quantity, berm signs: one per frontage road, plus one per 1,000 feet of
frontage for a business with more than 1,000 feet, never more than five.
"Per 1,000 feet" is read as frontage / 1000. Separation of 500 ft is
`bermSpacingOk`. -/
def bermSignsAllowed (frontageRoads frontageFt : Nat) : Nat :=
  min 5 (frontageRoads + (if 1000 < frontageFt then frontageFt / 1000 else 0))

/-- § 11: additional berm signs "separated a minimum of 500 feet apart". -/
def bermSpacingOk (gapFt : Nat) : Bool := 500 ≤ gapFt

/-- § 11: one wall or marquee sign per traveled direction visible, at most two. -/
def wallSignsAllowed (directionsVisible : Nat) : Nat := min 2 directionsVisible

/-- § 11: on a multi-business site the allowances may be combined into one sign
"no larger than twice the smallest allowable single wall sign listed in Table
"A"" — read as twice the table's smallest entry. -/
def combinedSignMax : Nat := 2 * tableAMin

/-! ### § 12 Construction of certain signs -/

/-- § 12 Marquee: lowest point at least 8 ft (96 in) above sidewalk or ground;
not beyond the marquee's corners; at most 6 ft (72 in) above and 1 ft (12 in)
below the marquee; vertical dimension at most 8 ft (96 in). All inches. -/
def marqueeOk (clearanceIn aboveIn belowIn verticalIn : Nat) (beyondCorners : Bool) : Bool :=
  96 ≤ clearanceIn && aboveIn ≤ 72 && belowIn ≤ 12 && verticalIn ≤ 96 && !beyondCorners

/-- § 12 V-type: angle at most 45 degrees; apex gap at most 1½ ft (18 in). -/
def vTypeOk (angleDeg apexIn : Nat) : Bool := angleDeg ≤ 45 && apexIn ≤ 18

/-- § 12 Back-to-back: common supports; gap at most 1 ft (12 in) plus the
diameter of the upright. -/
def backToBackOk (commonSupports : Bool) (gapIn diamIn : Nat) : Bool :=
  commonSupports && gapIn ≤ 12 + diamIn

/-- § 12 Wall signs: face of sheet metal, wood or plastic. -/
inductive Face where
  | sheetMetal | wood | plastic | other
  deriving DecidableEq, Repr

/-- § 12: allowed wall-sign face materials. -/
def wallFaceOk : Face → Bool
  | .other => false
  | _ => true

/-! ### § 13 Offense -/

/-- § 13: knowingly placing, erecting or maintaining (or causing it) a sign
that violates the regulations. -/
def offense (knowingly violating : Bool) : Bool := knowingly && violating

/-- § 13: "Such an offense is a Class C misdemeanor." -/
def grade : Grade := .classC

/-- § 13: "Each day a violation occurs shall constitute a separate offense":
the most fine for `days` days, in dollars (Penal Code § 12.23). -/
def maxExposure (days : Nat) : Nat := days * maxFine grade

/-! ## 3. Statements and proofs -/

/-- The county provisions this block encodes. -/
def countyCites : List (Nat × String) :=
  [(41, "Subchapter_41F_-_Toll_Road_Sign_Regulations"),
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
   (41, "Sec_13_Definition_Of_Offense;_Penalties")]

#guard countyCitesExist countyCites

/-- State law the text relies on. -/
def cites : List (Code × String) :=
  [(.TN, "395.005"), (.TN, "284.001"), (.PE, "12.23"), (.GV, "2001.001")]

#guard citesExist cites

/-- **40 square feet.** A 40 sq ft window sign needs a permit ("less than 40"),
a 40 sq ft construction sign does not ("not over 40"). -/
theorem forty_square_feet_boundary :
    permitRequired true (some (.glass 40)) = true ∧
    permitRequired true (some (.construction 40 true)) = false := by decide

/-- **Table "A": the "500+" row is unreachable under the rounding rule.** At
501 ft the rounding reading gives 900 sq ft, the "500+" reading 1000. -/
theorem tableA_500_plus_unreachable :
    (∀ d, 500 ≤ d → tableA d = 900) ∧ tableA 501 ≠ tableAPlus 501 := by
  refine ⟨fun d h => ?_, by decide⟩
  have h1 : 500 ≤ d / 50 * 50 := by omega
  simp [tableA, Nat.min_eq_left h1]
  omega

/-- Table "A" is monotone in distance: farther signs may be larger. -/
theorem tableA_monotone (a b : Nat) (h : a ≤ b) : tableA a ≤ tableA b := by
  have hm : a / 50 * 50 ≤ b / 50 * 50 := Nat.mul_le_mul_right 50 (Nat.div_le_div_right h)
  unfold tableA
  simp only [Nat.min_def]
  split <;> split <;> (try split) <;> (try split) <;> omega

/-- Worked rows of Table "A" (rounding down: 249 ft is the 200 row). -/
example : tableA 99 = 75 ∧ tableA 100 = 100 ∧ tableA 249 = 300 ∧ tableA 250 = 400 ∧
    tableA 450 = 800 ∧ tableA 500 = 900 := by decide

/-- **Table "B": 250 ft is in both single-business rows**, with different maxima. -/
theorem tableB_250_overlap : tableBSingle 250 = [75, 100] := by decide

/-- Every other distance gets exactly one row. -/
theorem tableB_one_row (d : Nat) (h : d ≠ 250) : (tableBSingle d).length = 1 := by
  unfold tableBSingle
  by_cases h1 : d ≤ 250 <;> by_cases h2 : 250 ≤ d <;> simp [h1, h2] <;> omega

/-- **The combined multi-business wall sign is small.** It is capped at 150 sq
ft even 500 ft out, where a single business may have 900 (or 1000). -/
theorem combined_sign_cap_small : combinedSignMax = 150 ∧ combinedSignMax < tableA 500 := by decide

/-- **Notice and hearing are in § 9, not § 8.** §§ 4 and 5 refer to "the
revocation provisions of Section 8 regarding notice and hearing". -/
theorem notice_and_hearing_in_9 :
    sec8Procedure.notice = false ∧ sec8Procedure.hearing = false ∧
    sec9Procedure.notice = true ∧ sec9Procedure.hearing = true := by decide

/-- **The dates disagree.** The history notes say 1998, the closing note says
1988; the sections cite an order of December 8, 2009, the editor's note one of
December 9, 2009. -/
theorem order_dates_disagree :
    closingAdopted ∉ historyOrders ∧ editorAdopted ∉ historyOrders ∧ editorAdopted < editorEffective := by
  decide

/-- "Section 3(b)(2)" read as the second special-function class: portable. -/
theorem portable_is_3b2 : specialFunctions[1]? = some .portable := rfl

/-- Portable signs are prohibited whatever else is true of them. -/
theorem portable_prohibited (s : Sign) (h : s.functions.contains .portable = true) :
    prohibited s = true := by
  simp only [List.contains_iff_mem] at h
  simp [prohibited, h]

/-- Roof signs are always prohibited. -/
theorem roof_prohibited (s : Sign) (h : s.type = .roof) : prohibited s = true := by
  simp [prohibited, h]

/-- A message changing exactly every five minutes is not spectacular; every
4 min 59 s is. -/
example : isSpectacular (some 300) false = false ∧ isSpectacular (some 299) false = true := by decide

/-- A sign 660 ft out is presumed visible; 661 ft out it must be legible. -/
example : visible 660 false = true ∧ visible 661 false = false ∧ visible 2000 true = true := by decide

/-- The berm count never exceeds five, however long the frontage. -/
theorem berm_cap (r f : Nat) : bermSignsAllowed r f ≤ 5 := Nat.min_le_left _ _

/-- One frontage road, 1,000 ft: one berm sign; 2,500 ft: three; 9,000 ft: five. -/
example : bermSignsAllowed 1 1000 = 1 ∧ bermSignsAllowed 1 2500 = 3 ∧ bermSignsAllowed 1 9000 = 5 := by
  decide

/-- At most two wall or marquee signs per business. -/
theorem wall_cap (n : Nat) : wallSignsAllowed n ≤ 2 := Nat.min_le_left _ _

/-- Variance: 3 of 5 present carries; 2 of 4 does not (a tie is not a majority). -/
example (r : VarianceRequest) (h : r = ⟨true, true, true, true, true, true, true⟩) :
    varianceGranted r 3 5 = true ∧ varianceGranted r 2 4 = false := by
  subst h; decide

/-- Election signs: 60 days before and 10 days after are in; 61 and 11 are out. -/
example : exceptionApplies (.election true 60 50 true true) = true ∧
    exceptionApplies (.election true 61 50 true true) = false ∧
    exceptionApplies (.election false 11 50 true true) = false := by decide

/-- A temporary sign up 8 days in a 30-day window needs a permit. -/
example : permitRequired true (some (.temporary 1 8 20)) = true := by decide

/-- Unlawful signs are removed without compensation (§ 8). -/
theorem unlawful_no_compensation (b : Bool) : compensationOwed true b = false := rfl

/-- The 180-day construction limit: day 180 keeps the permit, day 181 ends it. -/
example : permitTerminated 180 false = false ∧ permitTerminated 181 false = true := by decide

/-- § 13: ten days of violation expose the offender to up to $5,000 in fines. -/
example : maxExposure 10 = 5_000 := by decide

/-- § 12: a marquee sign 8 ft clear, 6 ft above, 8 ft tall passes; 7 ft 11 in clear fails. -/
example : marqueeOk 96 72 0 96 false = true ∧ marqueeOk 95 72 0 96 false = false := by decide

/-- § 10: eleven bulbs is too many. -/
example : electricalOk 10 100 1 120 true false = true ∧ electricalOk 11 100 1 120 true false = false := by
  decide

/-- Multi-tenant berm (2–3 businesses, 200 sq ft): 70 + 70 + 60 fits, 70 + 70 + 70 does not, and no share may exceed 100. -/
example : multiBermOk [70, 70, 60] = true ∧ multiBermOk [70, 70, 70] = false ∧
    multiBermOk [101, 50] = false := by decide

end TxLaw.Harris.Rules.SignsTollRoad
