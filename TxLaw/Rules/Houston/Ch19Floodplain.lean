import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 19: floodplain

Written from the printed code (Supplement No. 92; Chapter 19 as amended in its
entirety by Ord. No. 2018-258, with later amendments to §§ 19-23 and 19-91), in
three passes:

1. **Types** – flood zones, elevations (in inches above the datum), the work
   proposed, the facts of a site.
2. **The text, clause by clause** – the § 19-2 thresholds (minimum flood
   protection elevation, substantial damage and improvement, conveyance,
   recreational vehicle, breakaway wall), the § 19-3 recreational vehicle rule,
   the § 19-4 "more restrictive" rule, the § 19-11 permit gate, the § 19-16
   permit term, the variance rules of §§ 19-20 to 19-22, the § 19-23 appeal
   deadline, the elevation tables of §§ 19-32 to 19-34, the floodway rules of
   §§ 19-42 to 19-44, the coastal rules of § 19-52, the manufactured home rules
   of §§ 19-61 to 19-82, and the enforcement and fines of §§ 19-91 and 19-92.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **An RV on site exactly 180 days.** § 19-3(1) lets an RV stay "less than 180
  consecutive days" without a permit; the § 19-2 definition of "floodplain
  development permit" reaches the placement of an RV "for more than 180 days".
  On the 180th day the RV is outside § 19-3(1), so § 19-3(2) requires it to be
  permitted under article IV, but the permit the § 19-2 definition describes
  does not yet reach it (`rv_day_180_gap`). The RV is not unregulated; the two
  day counts simply do not meet.
* **A manufactured home exactly 50 feet long.** § 19-74(2)b. and (3)b. set tie
  counts for homes "in excess of 50 feet" and "less than 50 feet"; a 50-foot
  home has no stated count (`fifty_foot_home_no_tie_count`).
* **"Two side ties".** For a home over 50 feet, § 19-74(2)b. requires "two side
  ties", where the shorter home gets "one additional tie per side". Read as two
  in all, the longer home needs no more over-the-top ties than the shorter one
  (`two_side_ties_total_reading_no_more`). The per-side reading is the likelier
  one (the frame-tie rule in (3)b. counts per side, and the older federal
  anchoring standard this text appears to follow spoke of two ties per side),
  but the words do not say so.
* **§ 19-43(c) and (d) overlap.** For an addition in a floodway lifted 30
  inches above the 0.2 percent flood level on elevated floor construction with
  offset volume and fees paid, (c) says the engineer "shall deny" (it needs 3
  feet) while (d), read by its words to reach "a development in a floodway",
  says "shall issue" (it needs 2 feet) (`floodway_c_and_d_collide`). § 1-2's
  general rule closes this on the likely reading: "the provision imposing the
  greater restriction ... shall be deemed to be controlling", so (c)'s 3 feet
  governs additions, replacements and substantial improvements
  (`greater_restriction_resolves`), which also fits (d)'s preamble about
  "vacant land". On that reading new building on vacant floodway land needs
  24 inches plus offset volume while an addition needs 36 inches
  (`vacant_land_needs_less_height`), leaving aside the public facilities of (b)
  and the bridges of (e). § 19-43(f)'s appeal lists (a), (b), (c) and (e) but
  not (d); that is no gap, since (d) has no "shall deny" clause and a
  development that fails (d), with no other exception open to it, is refused
  under the (a) prohibition, which (f) reaches (`appeal_omits_d`).
* **VO zones have no elevation table.** A VO zone is in the Houston special
  flood hazard area, but § 19-33 lists A, AE, A1–30, AH, A99, X Shaded and AO,
  and § 19-52 reaches only V, VE and V1–30 (`vo_zone_no_elevation_rule`).
  § 19-32(a)'s general standards and its utility rule still apply there.
* **The AO table can sit below the X Shaded one.** An AO residence needs its
  floor 2 feet above the FIRM depth over grade; an X Shaded residence needs the
  0.2 percent elevation plus 2 feet. Where the 0.2 percent level is above
  grade plus the depth, the zone with the stated flood depth asks for less
  (`ao_can_be_below_x_shaded`).
* **The vent rule's "whichever is lower".** § 19-32(a)(8): the top of all
  openings "no higher than one foot above grade or BFE, whichever is lower"
  reads as min(grade + 1 ft, BFE) or as min(grade, BFE) + 1 ft; the readings
  differ (`vent_readings_differ`).
* **Fines over $500.** § 19-92 fines up to $2,000 a day and names no
  culpable mental state, so § 1-6(b) requires knowledge; and Local Government
  Code § 54.001(b) allows more than $500 only for rules governing fire safety,
  zoning, or public health and sanitation. Whether a floodplain rule is one of
  those is recorded as an open question.

Choices, each marked "**A choice:**" where made: elevations are whole inches
above one datum; "within N days" counts N whole days after the event; months
are counted as whole months.

Not modelled: the FEMA maps themselves; what is "reasonably safe from flooding",
"adequately anchored", "exceptional hardship" and the other judgment standards,
which are Bool inputs; the contents of the application forms (§§ 19-17(a),
19-18, 19-20(b)); the hearing procedure of § 19-23(b)–(f) beyond its deadline.
A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch19Floodplain

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state authority for municipal floodplain rules (Water Code § 16.315),
for enforcing ordinances and their fine ceiling (Local Government Code
§ 54.001), and a home-rule city's power to enforce ordinances protecting
health, life and property (Local Government Code § 54.004). -/
def cites : List (Code × String) := [(.WA, "16.315"), (.LG, "54.001"), (.LG, "54.004")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["19-1", "19-2", "19-3", "19-4", "19-11", "19-12", "19-13", "19-16", "19-17", "19-19",
   "19-20", "19-21", "19-22", "19-23", "19-31", "19-32", "19-33", "19-34", "19-41",
   "19-42", "19-43", "19-44", "19-51", "19-52", "19-61", "19-71", "19-72", "19-73",
   "19-74", "19-75", "19-81", "19-82", "19-91", "19-92"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- Flood zones named in § 19-2. -/
inductive Zone where
  | A | AE | A1to30 | AH | A99 | AO | VO | V | VE | V1to30 | XShaded | XUnshaded
  deriving DecidableEq, Repr

/-- § 19-2 "Special flood hazard area ... designated as unnumbered A Zones, AE
Zones, AO Zones, AH Zones, A1 through A99 Zones, VO Zones, V1 through V30 Zones,
VE Zones or V Zones." -/
def Zone.special : Zone → Bool
  | .XShaded | .XUnshaded => false
  | _ => true

/-- § 19-2 "Houston special flood hazard area means the land in the special flood
hazard area ... [and] X Shaded Zones." -/
def Zone.houstonSpecial (z : Zone) : Bool := z.special || z == .XShaded

/-- § 19-2 "V1 through V30 Zones or VE Zones or V Zones or coastal high hazard
area means those areas subject to high velocity waters"; § 19-51: "Within
special flood hazard areas, certain areas have been designated as coastal high
hazard areas." -/
def Zone.coastal : Zone → Bool
  | .V | .VE | .V1to30 => true
  | _ => false

/-- § 19-33(a): "Zones A1—30, AE, AH, A, and A99". -/
def Zone.table33a : Zone → Bool
  | .A1to30 | .AE | .AH | .A | .A99 => true
  | _ => false

/-! ## 2. The text -/

/-! ### § 19-2 definitions used in the rules -/

/-- § 19-2 "Minimum flood protection elevation means the 0.2 percent flood
elevation, plus 2 feet." In inches. -/
def mfpe (elev02 : Nat) : Nat := elev02 + 24

/-- § 19-2 "Substantial damage means the damage ... for which the cost of repair
... would equal or exceed 50 percent of the market value of the structure." -/
def substantialDamage (repairCost marketValue : Cents) : Bool := marketValue ≤ 2 * repairCost

/-- § 19-2 "Substantial improvement means any repair, ... the cost of which
equals or exceeds 50 percent of the market value ... This term shall include a
structure that has incurred substantial damage ... The term shall not include
... (1) [work] to correct existing violations ... the minimum necessary ...; or
(2) Any alteration of a historic structure [that] will not preclude [its]
continued designation". -/
def substantialImprovement (cost marketValue : Cents) (alreadySubstDamaged codeCorrection
    historicKept : Bool) : Bool :=
  (marketValue ≤ 2 * cost || alreadySubstDamaged) && !codeCorrection && !historicKept

/-- § 19-2 "Conveyance means, unless otherwise determined by the city engineer,
the flow of water during the base flood with a velocity that is greater than
one foot per second or a depth that is greater than one foot." Velocity in
tenths of a foot per second, depth in inches; `engineer` is the city engineer's
own determination, if one was made, and it controls. -/
def conveyance (velTenths depthIn : Nat) (engineer : Option Bool := none) : Bool :=
  engineer.getD (10 < velTenths || 12 < depthIn)

/-- § 19-2 "Recreational vehicle means a vehicle that is: (1) Built on a single
chassis; (2) Four hundred square feet or less ...; (3) ... self-propelled or
permanently towable ...; and (4) Designed primarily not for use as a permanent
dwelling". -/
def isRV (singleChassis : Bool) (sqFt : Nat) (towable temporary : Bool) : Bool :=
  singleChassis && sqFt ≤ 400 && towable && temporary

/-- § 19-2 "Breakaway walls must have a design safe loading resistance of not
less than ten and not more than 20 pounds per square foot. Use of breakaway
walls that exceed ... 20 pounds per square foot ... may be permitted only if a
professional engineer ... certifies" the two conditions. -/
def breakawayOK (psf : Nat) (peCertified : Bool) : Bool :=
  (10 ≤ psf && psf ≤ 20) || (20 < psf && peCertified)

/-- § 19-91(c)(3): the city engineer is authorized to file a certificate of
non-compliance "for properties the city engineer determines to be in violation
of the provisions of this chapter, for which a temporary damage repair permit is
issued, or for which a substantial damage determination persists for six months
or more". § 19-2 counts the six months "from the date of the first notice of
violation". Only the third ground has a waiting period. -/
def nonComplianceDue (monthsUnresolved : Nat) (inViolation tempRepairPermit : Bool := false) :
    Bool :=
  inViolation || tempRepairPermit || decide (6 ≤ monthsUnresolved)

/-- A temporary repair permit or a violation needs no waiting period. -/
example : nonComplianceDue 0 (tempRepairPermit := true) = true ∧
    nonComplianceDue 0 (inViolation := true) = true ∧
    nonComplianceDue 5 = false ∧ nonComplianceDue 6 = true := by decide

/-- § 19-2 "Start of construction ... means the date the building permit was
issued, provided the actual start ... is or was within 180 days after the
permit date." Returns the start day; `none` when the proviso fails (work begun
before the permit date or more than 180 days after it), for which the
definition names no date. -/
def startOfConstruction (permitDay actualDay : Nat) : Option Nat :=
  if permitDay ≤ actualDay ∧ actualDay ≤ permitDay + 180 then some permitDay else none

/-- Work begun on day 180 dates from the permit; on day 200, or before the permit
issued, the text gives no start date. -/
example : startOfConstruction 0 180 = some 0 ∧ startOfConstruction 0 200 = none ∧
    startOfConstruction 100 100 = some 100 ∧ startOfConstruction 100 99 = none := by decide

/-! ### § 19-3 recreational vehicles -/

/-- § 19-3 "All recreational vehicles placed in a Houston special flood hazard
area ... must be: (1) On the site for less than 180 consecutive days, and ready
for highway use; or (2) Be permitted ... and meet the elevation and anchoring
requirements for manufactured homes." -/
def rvCompliant (days : Nat) (ready permittedAndElevated : Bool) : Bool :=
  (decide (days < 180) && ready) || permittedAndElevated

/-- § 19-3 "A recreational vehicle is ready for highway use if it is on its
wheels or jacking system, is attached to the site by quick disconnect type
utilities and security devices, has no permanently attached additions and has
current vehicle registration and inspection stickers". -/
def readyForHighway (onWheels quickDisconnect noAdditions currentTags : Bool) : Bool :=
  onWheels && quickDisconnect && noAdditions && currentTags

/-- § 19-2 "Floodplain development permit ... shall also include a permit for the
placement of a recreational vehicle for more than 180 days". -/
def permitDefCoversRV (days : Nat) : Bool := decide (180 < days)

/-! ### §§ 19-1(d), 19-4: the more restrictive elevation controls -/

/-! § 19-4(b)(1) "the more restrictive base flood or 0.2 percent chance flood
elevations ... shall be controlling, and in no instance may any determination
... based on the effective FIRM be reduced by study data"; § 19-1(d) "The
provisions of this chapter shall take precedence over any less restrictive
conflicting laws". Elevations are floors, so the higher controls:
`Common.controllingFloor`. -/

/-- § 19-12(4): where a mapped boundary is in doubt, the maps "shall be liberally
construed by the city engineer in favor of inclusion of the site in a Houston
special flood hazard area". § 19-12(8): conflicting data are reconciled "to
determine the more restrictive" elevation, as `controllingFloor` does. -/
def siteIncluded (mappedIn boundaryInDoubt : Bool) : Bool := mappedIn || boundaryInDoubt

/-- § 19-4(b)(2): "the applicant shall provide two surveys" when alternative
elevations exist. Otherwise § 19-4(b) asks for no survey. -/
def surveysRequired (alternativeExists : Bool) : Nat := if alternativeExists then 2 else 0

example : surveysRequired true = 2 ∧ surveysRequired false = 0 := by decide

/-! ### § 19-11 the permit gate; § 19-16 the floodplain permit -/

/-- § 19-11(a): no building or other permit, and no plat, "unless the applicant
demonstrates one of the following": (1) meets the chapter; (2) a variance and
an approved drainage plan; (3) a floodplain development permit; (4) removal of
a substantial damage determination. -/
def gateOpen (meets varianceAndDrainage fdp sdRemoved : Bool) : Bool :=
  meets || varianceAndDrainage || fdp || sdRemoved

/-- § 19-11(b): "A substantial damage determination shall be appealed prior to a
request for a temporary flood damage repair permit." -/
def tempRepairRequestOK (appealedFirst : Bool) : Bool := appealedFirst

/-- § 19-16(a): "Any development within a Houston special flood hazard area
shall be unlawful without a floodplain development permit"; § 19-44: "No
floodplain development permit shall be necessary for construction of a
boathouse or pier on Lake Houston." -/
def needsFDP (z : Zone) (boathouseOnLakeHouston : Bool) : Bool :=
  z.houstonSpecial && !boathouseOnLakeHouston

/-- § 19-16(b): the permit "will expire if development has not commenced within
18 months after issuance, and upon completion of the project ..., or after five
years has elapsed ..., whichever occurs first." Months after issuance.
**A choice:** months are whole months. -/
def expiryMonth (commencedWithin18 : Bool) (completion : Option Nat) : Nat :=
  let a := if commencedWithin18 then 60 else 18
  match completion with
  | some c => min a (min c 60)
  | none => min a 60

/-- § 19-16(c): no permit or plat "on properties with existing floodplain
violations unless the work permitted will remedy the violation, or the
violations have been otherwise removed or corrected." -/
def violationBarLifted (existingViolation remedies : Bool) : Bool :=
  !existingViolation || remedies

/-! ### § 19-13 plats; § 19-17 the application; § 19-19 review -/

/-- § 19-13(b), (e): a plat touching the Houston special flood hazard area is
subject to an approved drainage plan, and "The city planning commission shall
not approve a final plat until the city engineer has approved the drainage
plan"; § 19-81 applies the same to manufactured home parks. -/
def finalPlatApprovable (inHSFHA drainageApproved : Bool) : Bool :=
  !inHSFHA || drainageApproved

/-- § 19-13(b): the drainage plan "shall include both 0.2 percent chance flood
elevations" when alternatives exist under § 19-4. -/
def elevationsOnDrainagePlan (alternativeExists : Bool) : Nat := if alternativeExists then 2 else 1

/-- § 19-17(c), (d): what the applicant must show turns on the engineer's
conveyance finding. `some false`: "no conveyance capacity"; `some true` or
`none` (no determination): an engineering analysis under § 19-34(b). -/
inductive Showing where
  | noLossOfStorage
  | engineeringAnalysis
  deriving DecidableEq, Repr

/-- § 19-17(c), (d): the showing required for a conveyance finding. -/
def showingRequired (conveyanceFinding : Option Bool) : Showing :=
  match conveyanceFinding with
  | some false => .noLossOfStorage
  | _ => .engineeringAnalysis

/-- § 19-17(a)(7): 0.2 percent elevations are required "except that, this
information is not required for A Zones where base flood elevation data has not
been provided". -/
def elev02Required (z : Zone) (bfeProvided : Bool) : Bool := !(z == .A && !bfeProvided)

/-- § 19-17(e): "Payment of any applicable fees when due is a condition of the
processing of any application". § 19-19(a): the engineer "may deny" on any of
the five listed dangers (Bool inputs). -/
def mayDeny19_19 (lifeOrProperty susceptibility sweptMaterials access cost : Bool) : Bool :=
  lifeOrProperty || susceptibility || sweptMaterials || access || cost

/-- § 19-19(c): "A permittee shall submit an elevation certificate ... before the
framing of a structure has started. Failure to do so may result in the
revocation". Days measured on one count. -/
def elevationCertOnTime (certDay framingDay : Nat) : Bool := certDay < framingDay

/-! ### §§ 19-20 to 19-23 variances, revocation -/

/-- § 19-20(b): "no variance may be granted for development on vacant land in a
floodway, and no variance may be granted after an applicant has complied ...
and a permit has been issued." -/
def varianceBarred (vacantFloodway permitIssued : Bool) : Bool := vacantFloodway || permitIssued

/-- § 19-21(a): "A variance application may be filed only by the owner of the
property or the attorney-in-fact for the owner", with written authorization. -/
def mayFileVariance (isOwner isAttorneyInFact hasAuthorization : Bool) : Bool :=
  isOwner || (isAttorneyInFact && hasAuthorization)

/-- § 19-22(b), (c): to grant, the board "must affirmatively find" the three
things in (b) and that the variance will have none of the six effects in (c).
Judgment standards, as Bool inputs. -/
structure BoardFindings where
  exceptionalHardship : Bool
  noFeasibleMethod : Bool
  unjustified : Bool
  raisesFloodLevel : Bool
  threatensSafety : Bool
  nuisance : Bool
  fraud : Bool
  extraordinaryExpense : Bool
  conflictsWithLaw : Bool
  deriving DecidableEq, Repr

/-- § 19-22(a): "The board may consider the granting of a variance under the
following circumstances" (1)–(5). -/
inductive Circumstance where
  /-- (1) work on a historic structure; whether it keeps the designation -/
  | historic (keepsDesignation : Bool)
  /-- (2) improvement required to correct an existing code violation -/
  | codeCorrection (identifiedByOfficial minimumNecessary : Bool)
  /-- (3) the city engineer finds the variance consistent with the procedures
  and standards for granting variances -/
  | engineerFindsConsistent
  /-- (4) a functionally dependent use. (4)a.'s "applicable requirements of
  sections 19-20, 19-21 and 19-22" are the rest of `boardMayGrant` and
  `mayFileVariance` -/
  | functionallyDependent (protectedAt02 noNewThreat : Bool)
  /-- (5) an appeal from a Houston special flood hazard area or 0.2 percent
  elevation determination administered on supplemental data -/
  | dataAppeal (shownIncorrect agencyConcurs : Bool)
  deriving DecidableEq, Repr

/-- § 19-22(a)(1)–(5): the conditions each circumstance carries. -/
def Circumstance.met : Circumstance → Bool
  | .historic keeps => keeps
  | .codeCorrection identified minimum => identified && minimum
  | .engineerFindsConsistent => true
  | .functionallyDependent protected02 noThreat => protected02 && noThreat
  | .dataAppeal incorrect concurs => incorrect && concurs

/-- § 19-22(a)–(c) with § 19-20(b): the board may grant only if the application
is within a circumstance of (a), no bar applies, the lot is not a disaggregated
part of a disapproved development, all three (b) findings are made and none of
the six (c) effects follows. `circumstances` are those the application claims. -/
def boardMayGrant (circumstances : List Circumstance) (f : BoardFindings)
    (vacantFloodway permitIssued disaggregatedLot : Bool) : Bool :=
  circumstances.any Circumstance.met &&
  !varianceBarred vacantFloodway permitIssued && !disaggregatedLot &&
  f.exceptionalHardship && f.noFeasibleMethod && f.unjustified &&
  !f.raisesFloodLevel && !f.threatensSafety && !f.nuisance && !f.fraud &&
  !f.extraordinaryExpense && !f.conflictsWithLaw

/-- With every finding made, an ordinary new house in none of the (a)
circumstances still gets no variance. -/
example : boardMayGrant [] ⟨true, true, true, false, false, false, false, false, false⟩
      false false false = false ∧
    boardMayGrant [.engineerFindsConsistent]
      ⟨true, true, true, false, false, false, false, false, false⟩ false false false = true := by
  decide

/-- § 19-22(f): "The city engineer may grant a variance for reconstruction of a
structure damaged by fire, hail, wind or other event that is not flooding, if
the applicant proposes to reconstruct on an existing foundation that is
currently below the minimum flood protection elevation, and the reconstruction
will not increase the footprint". -/
def engineerMayGrant (floodDamage onExistingFoundation : Bool) (foundation elev02 : Nat)
    (oldFootprint newFootprint : Nat) : Bool :=
  !floodDamage && onExistingFoundation && decide (foundation < mfpe elev02) &&
  decide (newFootprint ≤ oldFootprint)

/-- § 19-22(j): "Modification to the development scope or detail in an approved
variance shall void the variance." § 19-22(h): denial "shall be final". -/
def varianceStands (modified : Bool) : Bool := !modified

/-- § 19-23(g): appeal "upon the filing of a written application with the city
secretary within ten days after the board's written order is rendered".
**A choice:** "within ten days" includes the tenth day. -/
def revocationAppealTimely (orderDay fileDay : Nat) : Bool :=
  orderDay ≤ fileDay && fileDay ≤ orderDay + 10

/-! ### §§ 19-31 to 19-34 standards -/

/-- § 19-31: which divisions of article III apply. (1) Houston special flood
hazard area: division 2; (2) watercourse or floodway: divisions 2 and 3;
(3) coastal high hazard area: divisions 2 and 4. § 19-41 repeats that
division 3 applies "In addition to complying with the standards set out in
division 2"; § 19-75 has a manufactured home in a floodway or coastal high
hazard area "also specifically comply with divisions 3 and 4". -/
def divisions (z : Zone) (floodway : Bool) : List Nat :=
  (if z.houstonSpecial || floodway then [2] else []) ++
  (if floodway then [3] else []) ++ (if z.coastal then [4] else [])

/-- § 19-31(1): "Substantial improvements and substantial damage are regulated
only in the special flood hazard area". -/
def substantialRegulated (z : Zone) : Bool := z.special

/-- § 19-32(a)(8): "a minimum of two openings having a total net area of not
less than one square inch for every square foot of enclosed area". The count
and area of the minimum criterion only; `floodVentsOK` adds the certification
alternative and the height of the openings. -/
def openingsAreaOK (count totalSqIn enclosedSqFt : Nat) : Bool :=
  2 ≤ count && enclosedSqFt ≤ totalSqIn

/-- § 19-32(a)(8) "with the top of all such openings no higher than one foot
above grade or BFE, whichever is lower", read as min(grade + 1 ft, BFE). -/
def ventTopLimitA (grade bfe : Nat) : Nat := min (grade + 12) bfe

/-- The same, read as min(grade, BFE) + 1 ft. -/
def ventTopLimitB (grade bfe : Nat) : Nat := min grade bfe + 12

/-- § 19-32(a)(8): "Designs for meeting this requirement must either be
certified by a registered architect or professional engineer licensed in the
State of Texas or meet or exceed the following minimum criterion": two openings
of the stated area, their tops no higher than the limit (`ventTopLimitA` or
`ventTopLimitB`, by the reading taken). -/
def floodVentsOK (certified : Bool) (count totalSqIn enclosedSqFt topElev topLimit : Nat) : Bool :=
  certified || (openingsAreaOK count totalSqIn enclosedSqFt && decide (topElev ≤ topLimit))

/-- A certified design with one opening passes; uncertified it does not. -/
example : floodVentsOK true 1 500 400 100 112 = true ∧
    floodVentsOK false 1 500 400 100 112 = false ∧
    floodVentsOK false 2 500 400 100 112 = true ∧
    floodVentsOK false 2 500 400 113 112 = false := by decide

/-- The work proposed, for § 19-33. -/
inductive Work where
  | newConstruction
  | substantialImprovement
  /-- an addition, its size as a percent of the structure's habitable area, and
  the existing structure's floor elevation -/
  | addition (pctOfHabitable existingFloor : Nat)
  deriving DecidableEq, Repr

/-- Facts of a site, in inches above the datum. -/
structure Site where
  elev02 : Nat
  bfe : Nat
  /-- highest adjacent grade -/
  hag : Nat
  /-- AO depth number on the FIRM, in feet, if any -/
  depth : Option Nat
  deriving DecidableEq, Repr

/-- § 19-33: the lowest elevation the lowest floor (and, for a residence, all
utilities) must reach. `none`: § 19-33 states no requirement. Floodproofing is
the alternative for nonresidential structures in (a)(2)b., (b)(2)b., (c)(2).

(a) A zones: residence at MFPE, "except that additions which are no greater than
33% of the habitable area ... at one foot above base flood elevation";
nonresidential at MFPE.
(b) X Shaded: "Any addition to, and new construction of" (not substantial
improvement); residence additions up to 33% "at the same elevation as the
structure it is being added to".
(c) AO: "at least two feet above the depth number ... or at least three feet
above the highest adjacent grade if no depth number is specified".
(e) critical facilities in X Shaded: "at least three feet above" the 0.2 percent
elevation. -/
def requiredFloor (z : Zone) (residential critical : Bool) (w : Work) (s : Site) : Option Nat :=
  if z.table33a then
    match w, residential with
    | .addition p _, true => if p ≤ 33 then some (s.bfe + 12) else some (mfpe s.elev02)
    | _, _ => some (mfpe s.elev02)
  else if z == .XShaded then
    if critical then some (s.elev02 + 36)
    else match w, residential with
      | .substantialImprovement, _ => none
      | .addition p e, true => if p ≤ 33 then some e else some (mfpe s.elev02)
      | _, _ => some (mfpe s.elev02)
  else if z == .AO then
    match s.depth with
    | some d => some (s.hag + (d + 2) * 12)
    | none => some (s.hag + 36)
  else if z.coastal then
    some (mfpe s.elev02)          -- § 19-52(a)(2), to the lowest structural member
  else none

/-- § 19-34(a): no loss of storage in a no-conveyance area, shown by (1) no net
fill on-site; (2) off-site mitigation; (3) "an amount of fill associated with
elevated floor construction" that the city engineer recognizes, without
requiring mitigation; or (4) "In the 0.2 percent chance floodplain," fill that
does not impact or impede the 100 year overland sheet flow. **A choice:** "the
0.2 percent chance floodplain" is the X Shaded Zone. Read as all land with at
least that chance of flooding, it would take in the whole Houston special flood
hazard area and limit nothing. -/
def storageShown (z : Zone) (noNetFill offsite floorFillRecognized noSheetFlowImpact : Bool) :
    Bool :=
  noNetFill || offsite || floorFillRecognized || (z == .XShaded && noSheetFlowImpact)

/-- Option (4) is not open in an AE zone. -/
example : storageShown .AE false false false true = false ∧
    storageShown .XShaded false false false true = true ∧
    storageShown .AE true false false false = true := by decide

/-- § 19-34(b): where there is (or may be) conveyance, no change in conveyance
and no loss of storage; "except that, if the applicant submits a Conditional
Letter of Map Revision approved by FEMA", only no loss of storage. -/
def conveyanceShown (changesConveyance losesStorage clomr : Bool) : Bool :=
  !losesStorage && (clomr || !changesConveyance)

/-- § 19-34(d): in areas of combined probability, a deviation "so long as there is
zero net fill below the 0.2% flood elevation". -/
def combinedDeviationOK (netFillCuYd : Nat) : Bool := netFillCuYd == 0

/-! ### §§ 19-42 to 19-44 watercourses and floodways -/

/-- § 19-42: a county watercourse "shall not be altered or relocated unless the
county engineer ... certifies ... that the flood-carrying capacity of the
altered watercourse will be the same as or greater than" the original. -/
def watercourseAlterationOK (certified : Bool) (oldCapacity newCapacity : Nat) : Bool :=
  certified && decide (oldCapacity ≤ newCapacity)

/-- § 19-43(b): "For those facilities necessary to protect the health, safety and
welfare of the general public, the city engineer may issue" a permit for work
in a floodway, if a professional engineer submits "supporting documentation or
an engineering analysis acceptable to the city engineer" and certifies (1) no
adverse effect on flood levels, (2) no impeding of floodwaters and (3) no
adverse effect on conveyance. It sets no height and asks no offset volume. -/
def floodwayB (publicNecessity analysisAccepted noAdverseLevels noImpede
    noAdverseConveyance : Bool) : Bool :=
  publicNecessity && analysisAccepted && noAdverseLevels && noImpede && noAdverseConveyance

/-- § 19-43(c): "shall issue" for an addition, replacement or substantial
improvement if (1) the lowest horizontal structural member is "at least three
feet above the 0.2 percent chance flood level"; (2) elevated floor
construction; (3) fees paid. "If the city engineer cannot so determine, then
the city engineer shall deny". `above02` is inches above the 0.2 percent level. -/
def floodwayC (above02 : Nat) (elevatedFloor feesPaid : Bool) : Bool :=
  decide (36 ≤ above02) && elevatedFloor && feesPaid

/-- § 19-43(d): "shall issue ... for a development in a floodway" if (1) at least
two feet above the 0.2 percent level; (2) elevated floor construction;
(3) floodway conveyance offset volume; (4) fees paid. -/
def floodwayD (above02 : Nat) (elevatedFloor offset feesPaid : Bool) : Bool :=
  decide (24 ≤ above02) && elevatedFloor && offset && feesPaid

/-- § 19-43(d)(3): off-site offset volume "located within one-quarter mile
upstream and in the same watershed". Distance in feet. -/
def offsiteOffsetOK (distFt : Nat) (upstream sameWatershed : Bool) : Bool :=
  decide (distFt ≤ 1320) && upstream && sameWatershed

/-- § 19-43(e)(2): a bridge's lowest member "at least 18 inches above the base
flood level, or at least the 0.2 percent chance flood level, whichever is
higher"; (1) zero increase in flood levels. "If the city engineer determines
that construction to this elevation is not practical ..., the city engineer may
approve a deviation from this standard"; the deviation is from (2)'s elevation
only. § 19-44 applies this to a boathouse or pier where a floodway is
designated. -/
def bridgeOK (memberElev bfe elev02 : Nat) (zeroIncrease : Bool)
    (notPractical deviationApproved : Bool := false) : Bool :=
  zeroIncrease &&
  (decide (max (bfe + 18) elev02 ≤ memberElev) || (notPractical && deviationApproved))

/-- At 120 inches with the 0.2 percent level at 130, only an approved deviation
passes, and none excuses a rise in flood levels. -/
example : bridgeOK 120 100 130 true = false ∧ bridgeOK 120 100 130 true true true = true ∧
    bridgeOK 120 100 130 true false true = false ∧
    bridgeOK 120 100 130 false true true = false := by decide

/-- The subsections of § 19-43 whose denial § 19-43(f) lets the general appeals
board reach: "(a), (b), (c) or (e)". -/
def appealableSubsections : List Char := ['a', 'b', 'c', 'e']

/-- § 19-43(f): after such a denial the permit issues if the board finds the
improvement insubstantial, no flood level increase, no impeded flow, and the
rest of the chapter is met. -/
def appealRelief (deniedUnder : Char) (insubstantial noIncrease noImpede othersMet : Bool) :
    Bool :=
  appealableSubsections.contains deniedUnder && insubstantial && noIncrease && noImpede &&
  othersMet

/-! ### § 19-52 coastal high hazard areas -/

/-- What the space enclosed by breakaway walls is used for. -/
inductive EnclosureUse where
  | parking | buildingAccess | storage | habitation
  /-- any other use: a shop, a workshop -/
  | other
  deriving DecidableEq, Repr

/-- § 19-52(a)(7): "may be used only for parking of vehicles, building access, or
storage"; (8): "shall not be used for human habitation". -/
def EnclosureUse.allowed : EnclosureUse → Bool
  | .parking | .buildingAccess | .storage => true
  | .habitation | .other => false

/-- The facts of a structure in a coastal high hazard area. -/
structure CoastalBuild where
  /-- (1) landward of the reach of the mean high tide -/
  landward : Bool
  /-- (2) bottom of the lowest horizontal structural member, in inches -/
  memberElev : Nat
  /-- (2), (9) the space below is open, apart from any breakaway walls -/
  openBelow : Bool
  /-- (3), (4) elevated on and securely anchored to adequately anchored pilings
  or columns, themselves designed to withstand the water and wind loads -/
  onAnchoredPilings : Bool
  /-- (5) fill used as structural support -/
  structuralFill : Bool
  /-- (6) an alteration of the topography "that would increase potential flood
  damage" -/
  harmfulAlteration : Bool
  /-- (7), (8) the use of a breakaway enclosure; `none` if there is none -/
  breakawayUse : Option EnclosureUse

/-- § 19-52(a)(1)–(9). (7) also says breakaway walls "are allowed below the base
flood elevation"; how high the walls reach is not modelled. -/
def coastalOK (b : CoastalBuild) (elev02 : Nat) : Bool :=
  b.landward && decide (mfpe elev02 ≤ b.memberElev) && b.openBelow && b.onAnchoredPilings &&
  !b.structuralFill && !b.harmfulAlteration && b.breakawayUse.all EnclosureUse.allowed

/-- A compliant structure with a parking enclosure; then a shop in the
enclosure, a solid perimeter wall, no pilings, and harmful grading. -/
example :
    let b : CoastalBuild := ⟨true, 124, true, true, false, false, some .parking⟩
    coastalOK b 100 = true ∧
    coastalOK { b with breakawayUse := some .other } 100 = false ∧
    coastalOK { b with openBelow := false } 100 = false ∧
    coastalOK { b with onAnchoredPilings := false } 100 = false ∧
    coastalOK { b with harmfulAlteration := true } 100 = false := by decide

/-! ### Article IV manufactured homes -/

/-- § 19-74(1): "Each component of the anchoring system ... shall be capable of
carrying a force of 4,800 pounds." -/
def anchorOK (componentLbs : Nat) : Bool := 4800 ≤ componentLbs

/-- How § 19-74(2)b.'s "two side ties" is read for a home over 50 feet. -/
inductive TieReading where
  /-- two per side, as for the shorter home's "one additional tie per side" -/
  | perSide
  /-- two in all -/
  | total
  deriving DecidableEq, Repr

/-- § 19-74(2): over-the-top ties. Four corners, plus for a home "in excess of 50
feet" two side ties, and for one "less than 50 feet" one per side. `none`: the
section states no count (exactly 50 feet). -/
def overTopTies (r : TieReading) (lengthFt : Nat) : Option Nat :=
  if 50 < lengthFt then some (4 + (match r with | .perSide => 4 | .total => 2))
  else if lengthFt < 50 then some (4 + 2)
  else none

/-- § 19-74(3): frame ties. One at each corner, plus five per side over 50 feet,
four per side under 50 feet. -/
def frameTies (lengthFt : Nat) : Option Nat :=
  if 50 < lengthFt then some (4 + 10)
  else if lengthFt < 50 then some (4 + 8)
  else none

/-- § 19-74(5)d.: "Pilings shall be placed in stable soil not more than ten feet
apart, center to center, and shall be reinforced if they extend more than six
feet above ground level." A Texas professional engineer "must certify in writing
that the size, strength, and treatment processes for wooden pilings and methods
of reinforcement for those pilings are sufficient". Inches. -/
def pilingsOK (spacingIn heightIn : Nat) (reinforced wooden peCertified : Bool) : Bool :=
  decide (spacingIn ≤ 120) && (decide (heightIn ≤ 72) || reinforced) &&
  (!wooden || peCertified)

/-- § 19-74(5)a.: the lowest floor "at least at the minimum flood protection
elevation". -/
def mhFloorOK (floor elev02 : Nat) : Bool := mfpe elev02 ≤ floor

/-- §§ 19-71 to 19-73: placement "reasonably safe from flooding" (19-71);
designed against flotation (19-72(1)), of flood-resistant materials (19-72(2))
and "by methods and practices that minimize flood damage" (19-72(3)); water and
sewage systems protected (19-73). Judgment standards, as Bool inputs. -/
def mhStandardsMet (reasonablySafe antiFlotation resistantMaterials methodsMinimizeDamage
    utilitiesProtected : Bool) : Bool :=
  reasonablySafe && antiFlotation && resistantMaterials && methodsMinimizeDamage &&
  utilitiesProtected

/-- Methods that do not minimize flood damage fail § 19-72(3). -/
example : mhStandardsMet true true true false true = false ∧
    mhStandardsMet true true true true true = true := by decide

/-- § 19-61(b): a manufactured home permit in the Houston special flood hazard
area needs a floodplain development permit application; § 19-82: a licensed
park operator "shall file an evacuation plan with the fire chief ... prior to
being issued a floodplain development permit". -/
def mhParkPermitReady (z : Zone) (fdpApplied evacuationPlanFiled : Bool) : Bool :=
  !z.houstonSpecial || (fdpApplied && evacuationPlanFiled)

/-! ### §§ 19-91, 19-92 enforcement -/

/-- § 19-91(c)(2): on request, a stop-work hearing "shall be held within three
business days unless the permittee ... requests an extension". -/
def stopWorkHearingTimely (businessDaysAfterRequest : Nat) (extensionRequested : Bool) : Bool :=
  extensionRequested || businessDaysAfterRequest ≤ 3

/-- § 19-92: "a fine of not less than $250.00 nor more than $2,000.00. Each day
that any violation continues shall constitute a separate offense." Dollars,
lowest and highest, over `days` days. § 1-6(b) (a fine "exceeding $500.00"
with no culpable mental state needs knowledge) is `Common.knowledgeRequired`. -/
def fineRange (days : Nat) : Cents × Cents := (perDay (dollars 250) days, perDay (dollars 2_000) days)

/-! ## 3. Statements and proofs -/

/-- An RV on site exactly 180 days is outside § 19-3(1), whatever its
readiness, and outside the § 19-2 permit for placement "for more than 180
days". § 19-3(2) still requires it to be permitted under article IV; what is
missing is only the match between the two day counts. -/
theorem rv_day_180_gap (ready : Bool) :
    rvCompliant 180 ready false = false ∧ permitDefCoversRV 180 = false := by
  cases ready <;> decide

/-- Below 180 days a highway-ready RV complies; above 180 days the permit
definition reaches it. Only day 180 falls between. -/
theorem rv_only_day_180_between (d : Nat) :
    (rvCompliant d true false = false ∧ permitDefCoversRV d = false) ↔ d = 180 := by
  simp [rvCompliant, permitDefCoversRV]; omega

/-- A 50-foot manufactured home has no stated over-the-top or frame tie count. -/
theorem fifty_foot_home_no_tie_count (r : TieReading) :
    overTopTies r 50 = none ∧ frameTies 50 = none := by
  cases r <;> decide

/-- Read as two in all, "two side ties" gives a home over 50 feet the same six
over-the-top ties as a shorter one; read per side, eight. -/
theorem two_side_ties_total_reading_no_more :
    overTopTies .total 60 = overTopTies .total 40 ∧
    overTopTies .perSide 60 = some 8 ∧ overTopTies .perSide 40 = some 6 := by decide

/-- Frame ties grow with length on either side of 50 feet. -/
theorem frame_ties_longer_more : frameTies 51 = some 14 ∧ frameTies 49 = some 12 := by decide

/-- § 19-43(c) and (d), read by their words, collide: an addition 30 inches
above the 0.2 percent level on elevated floor construction with offset and fees
fails (c), which then says "shall deny", and meets (d), which says "shall
issue". -/
theorem floodway_c_and_d_collide :
    floodwayC 30 true true = false ∧ floodwayD 30 true true true = true := by decide

/-- The collision covers every height from 24 to 35 inches. -/
theorem collision_band (h : Nat) :
    (floodwayC h true true = false ∧ floodwayD h true true true = true) ↔ 24 ≤ h ∧ h < 36 := by
  simp [floodwayC, floodwayD]; omega

/-- § 1-2 ("Generally"): "Where any provision of the Code imposes greater
restrictions upon the subject matter than the general provisions ..., the
provision imposing the greater restriction or regulation shall be deemed to be
controlling." For an addition, replacement or substantial improvement in a
floodway, (c)'s three feet controls over (d)'s two. -/
def floodwayAddition (above02 : Nat) (elevatedFloor feesPaid : Bool) : Bool :=
  floodwayC above02 elevatedFloor feesPaid

/-- Under § 1-2 the collision band is closed: an addition below 36 inches is
denied whatever (d) would say, and (c)'s test is never weaker than (d)'s on
height. -/
theorem greater_restriction_resolves (h : Nat) (ef fees : Bool) :
    (h < 36 → floodwayAddition h ef fees = false) ∧
    (floodwayC h ef fees = true → floodwayD h ef true fees = true) := by
  cases ef <;> cases fees <;> simp [floodwayAddition, floodwayC, floodwayD] <;> omega

/-- Read (d) as limited to vacant land (or (c) as controlling under § 1-2): new
building there, other than under (b) or (e), needs 24 inches and offset volume,
while an addition to an existing building needs 36. -/
theorem vacant_land_needs_less_height :
    floodwayD 24 true true true = true ∧ floodwayC 24 true true = false := by decide

/-- § 19-43(f)'s appeal names denials under (a), (b), (c) and (e), not (d). This is
no gap: (d) has no "shall deny" clause, so a development that fails (d), with no
other exception open to it, is refused under the (a) prohibition, and (f)
reaches that denial. -/
theorem appeal_omits_d : appealRelief 'd' true true true true = false ∧
    appealRelief 'c' true true true true = true ∧
    appealRelief 'a' true true true true = true := by decide

/-- § 19-20(b) bars any variance for development on vacant floodway land, and
§ 19-43(d) requires the permit to issue there when its four conditions hold.
(d) is not the only way in: (b) allows public-necessity facilities and (e)
bridges. -/
theorem vacant_floodway_no_variance_but_permit :
    boardMayGrant [.engineerFindsConsistent]
      ⟨true, true, true, false, false, false, false, false, false⟩
      true false false = false ∧ floodwayD 24 true true true = true := by decide

/-- A certified public water facility (`floodwayB`) or a bridge can be permitted
on vacant floodway land where (d) fails. -/
example : floodwayD 0 true false true = false ∧ floodwayB true true true true true = true ∧
    bridgeOK 130 100 130 true = true := by decide

/-- The bridge rule's "whichever is higher" is never below either level, absent
an approved deviation. -/
theorem bridge_never_below (m bfe e : Nat) (h : bridgeOK m bfe e true = true) :
    bfe + 18 ≤ m ∧ e ≤ m := by
  simp [bridgeOK] at h; omega

/-- A VO zone is in the Houston special flood hazard area but gets no § 19-33 or
§ 19-52 elevation. -/
theorem vo_zone_no_elevation_rule (res crit : Bool) (w : Work) (s : Site) :
    Zone.VO.houstonSpecial = true ∧ requiredFloor .VO res crit w s = none := by
  constructor
  · rfl
  · simp [requiredFloor, Zone.table33a, Zone.coastal]

/-- Every other zone in the Houston special flood hazard area gets a § 19-33 or
§ 19-52 elevation for new construction. -/
theorem other_zones_have_rule (z : Zone) (s : Site) (h : z.houstonSpecial = true) (hz : z ≠ .VO) :
    (requiredFloor z true false .newConstruction s).isSome = true := by
  cases z <;> simp_all [requiredFloor, Zone.table33a, Zone.coastal, Zone.houstonSpecial,
    Zone.special] <;> cases s.depth <;> rfl

/-- The AO table can ask less than the X Shaded one: grade 1,200 inches, depth
number 1 foot, 0.2 percent level 1,260 inches. AO: 1,236; X Shaded: 1,284. -/
theorem ao_can_be_below_x_shaded :
    let s : Site := ⟨1260, 1240, 1200, some 1⟩
    requiredFloor .AO true false .newConstruction s = some 1236 ∧
    requiredFloor .XShaded true false .newConstruction s = some 1284 := by decide

/-- In the A zones, the 33-percent addition exception lowers the requirement
from MFPE to BFE + 1 ft. -/
theorem small_addition_lower (s : Site) (e : Nat) :
    requiredFloor .AE true false (.addition 33 e) s = some (s.bfe + 12) ∧
    requiredFloor .AE true false (.addition 34 e) s = some (mfpe s.elev02) := by
  simp [requiredFloor, Zone.table33a]

/-- In X Shaded, substantial improvement of a non-critical structure has no
§ 19-33 elevation, consistent with § 19-31(1): substantial improvements are
regulated only in the special flood hazard area, which X Shaded is not. -/
theorem x_shaded_substantial_consistent (s : Site) (r : Bool) :
    requiredFloor .XShaded r false .substantialImprovement s = none ∧
    substantialRegulated .XShaded = false := by
  cases r <;> simp [requiredFloor, Zone.table33a, substantialRegulated, Zone.special]

/-- A critical facility in X Shaded must sit 12 inches above the MFPE that other
nonresidential structures there need. -/
theorem critical_facility_stricter (s : Site) :
    requiredFloor .XShaded false true .newConstruction s = some (mfpe s.elev02 + 12) := by
  simp [requiredFloor, Zone.table33a, mfpe]

/-- The two readings of the vent rule differ: grade 100, BFE 105 gives 105 or 112. -/
theorem vent_readings_differ : ventTopLimitA 100 105 = 105 ∧ ventTopLimitB 100 105 = 112 := by
  decide

/-- Reading B is never stricter than reading A. -/
theorem vent_A_le_B (g b : Nat) : ventTopLimitA g b ≤ ventTopLimitB g b := by
  simp only [ventTopLimitA, ventTopLimitB]; omega

/-- § 19-12(4): a site whose boundary is in doubt is treated as inside. -/
example : siteIncluded false true = true := by decide

/-- § 19-4(b)(1): the controlling elevation never falls below the FIRM's. -/
theorem study_never_lowers (firm study : Nat) : firm ≤ controllingFloor firm study :=
  Nat.le_max_left _ _

/-- § 19-16(b): every permit expires within five years, and within 18 months if
work has not begun. -/
theorem expiry_bounds (c : Bool) (comp : Option Nat) :
    expiryMonth c comp ≤ 60 ∧ (c = false → expiryMonth false comp ≤ 18) := by
  cases c <;> cases comp <;> simp [expiryMonth] <;> omega

/-- Substantial damage at exactly half the market value counts ("equal or
exceed"); one dollar less does not. -/
example : substantialDamage (dollars 50_000) (dollars 100_000) = true := by decide
example : substantialDamage (dollars 49_999) (dollars 100_000) = false := by decide

/-- A structure already substantially damaged is a substantial improvement
whatever the repair costs, unless an exclusion applies. -/
example : substantialImprovement (dollars 1) (dollars 100_000) true false false = true := by decide
example : substantialImprovement (dollars 60_000) (dollars 100_000) false false true = false := by decide

/-- Breakaway walls: 10–20 psf by right; above 20 only with a P.E.'s
certificate; below 10 never. -/
example : breakawayOK 15 false = true := by decide
example : breakawayOK 25 false = false := by decide
example : breakawayOK 25 true = true := by decide
example : breakawayOK 9 true = false := by decide

/-- Conveyance needs more than one foot per second or more than one foot deep,
unless the city engineer determines otherwise. -/
example : conveyance 10 12 = false := by decide
example : conveyance 11 0 = true := by decide
example : conveyance 20 24 (some false) = false := by decide
example : conveyance 10 12 (some true) = true := by decide

/-- Coastal high hazard areas lie within the special flood hazard area (§ 19-51). -/
theorem coastal_within_special (z : Zone) (h : z.coastal = true) : z.special = true := by
  cases z <;> simp_all [Zone.coastal, Zone.special]

/-- § 19-31: a floodway in a coastal zone takes divisions 2, 3 and 4. -/
example : divisions .VE true = [2, 3, 4] := by decide
example : divisions .XUnshaded false = [] := by decide

/-- § 19-92: thirty days of a continuing violation run from $7,500 to $60,000,
and because the top fine is over $500 with no mental state named, § 1-6(b)
asks for knowledge. -/
theorem thirty_days_fine :
    fineRange 30 = (dollars 7_500, dollars 60_000) ∧ knowledgeRequired (dollars 2_000) false = true := by
  decide

/-- § 19-23(g): an appeal on day 10 after the order is timely; on day 11 it is not. -/
example : revocationAppealTimely 100 110 = true := by decide
example : revocationAppealTimely 100 111 = false := by decide

/-- § 19-22(f): a fire-damaged house on its old slab below MFPE may get an
engineer's variance; flood damage may not. -/
example : engineerMayGrant false true 100 90 2000 2000 = true := by decide
example : engineerMayGrant true true 100 90 2000 2000 = false := by decide
example : engineerMayGrant false true 100 90 2000 2100 = false := by decide

/-- § 19-74(5)d.: pilings 10 feet apart, 7 feet tall, need reinforcement; wooden
ones need an engineer's certificate whatever their height. -/
example : pilingsOK 120 84 false false false = false := by decide
example : pilingsOK 120 84 true false false = true := by decide
example : pilingsOK 120 60 false true false = false := by decide
example : pilingsOK 120 60 false true true = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def floodFineCeiling : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 19-92 sets fines up to $2,000 a day. Local Government Code \
    § 54.001(b) caps ordinance fines at $500 except for rules governing fire safety, zoning, \
    or public health and sanitation. Is a floodplain management rule one of those?"
  assumed := "The $2,000 ceiling is modelled as written (`fineRange`); its validity is not \
    decided."

def floodwayDScope : OpenQuestion where
  sections := [(.WA, "16.315")]
  question := "Houston Code § 19-43(d): does 'a development in a floodway' reach additions and \
    replacements that § 19-43(c) also governs, or only development on vacant land, which its \
    preamble names?"
  assumed := "Both readings are shown (`floodway_c_and_d_collide`, \
    `vacant_land_needs_less_height`); the § 1-2 greater-restriction rule points to (c) \
    controlling additions (`floodwayAddition`)."

def ventWhicheverLower : OpenQuestion where
  sections := [(.WA, "16.315")]
  question := "Houston Code § 19-32(a)(8): is 'no higher than one foot above grade or BFE, \
    whichever is lower' min(grade + 1 ft, BFE) or min(grade, BFE) + 1 ft?"
  assumed := "Both readings are modelled (`ventTopLimitA`, `ventTopLimitB`)."

def twoSideTies : OpenQuestion where
  sections := [(.WA, "16.315")]
  question := "Houston Code § 19-74(2)b.: are a long manufactured home's 'two side ties' two \
    per side or two in all, and what counts apply to a home exactly 50 feet long?"
  assumed := "Both readings are modelled (`TieReading`); a 50-foot home has no count."

def sheetFlowFloodplain : OpenQuestion where
  sections := [(.WA, "16.315")]
  question := "Houston Code § 19-34(a)(4): is 'the 0.2 percent chance floodplain' only the X \
    Shaded Zone, or all land with at least that chance of flooding, A zones included?"
  assumed := "Only the X Shaded Zone (`storageShown`)."

theorem sheetFlowFloodplain_settled : Settled sheetFlowFloodplain := sorry
theorem floodFineCeiling_settled : Settled floodFineCeiling := sorry
theorem floodwayDScope_settled : Settled floodwayDScope := sorry
theorem ventWhicheverLower_settled : Settled ventWhicheverLower := sorry
theorem twoSideTies_settled : Settled twoSideTies := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch19Floodplain
