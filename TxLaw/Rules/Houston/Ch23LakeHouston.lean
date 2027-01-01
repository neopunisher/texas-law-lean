import TxLaw.Rules.Core
import TxLaw.Rules.Houston.Common
import TxLaw.Houston.Gen

/-!
# Houston Code of Ordinances, Chapter 23: Lake Houston

Written from the printed code (Supplement No. 92; Chapter 23 as set out by
Ord. No. 2011-862 and amended through Ord. No. 2021-431), in three passes:

1. **Types** – a place on or near the lake (distances in feet, elevation), a
   vessel (toilet, holding tank, cabin height), a pier and the vessels moored
   at it, a license (the year it is for and the year it was issued), an offense
   (its section and article).
2. **The text, clause by clause** – the § 23-1 definitions that carry numbers
   (cabin, sanitary vessel, normal water level, water supply protection area);
   the restricted areas of §§ 23-6, 23-7, 23-13, 23-14; the prohibitions of
   §§ 23-3, 23-5, 23-8, 23-10 to 23-12; Article II (wells, sewage, fuel tanks,
   waste, construction); Article III (dredging permits and their one-year
   term); Article IV (bulkheads, piers, jetties, boat ramps, the 30-day repair
   deadline, the two-vessel rule); Article V (shoreline and vessel licenses,
   tags, mooring, the 72-hour rules, cabins); Article VI (permit and license
   issuance, insurance, variances, plan retention, transfer); Article VII
   (noise, liveries, sirens, towing skiers, airboats, event permits, accident
   reports); and the § 23-16 fines, set against Local Government Code
   § 54.001 and the § 1-6 general penalty.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **§§ 23-6(e) and 23-7(d) point at a reserved section.** The defense is for a
  person "designated by the Director of Houston Public Works, or authorized by
  section 23-18 of this chapter"; § 23-18 is reserved (§§ 23-18 to 23-30). The
  second limb is empty (`section_23_18_is_reserved`), so a peace officer on
  official business who was not designated by the director has a defense in the
  patrol cove (§ 23-14, which names § 23-9) and to the airboat ban (§ 23-203)
  but none under the text of §§ 23-6 and 23-7 in the dam and water-supply
  restricted areas (`officer_defense_differs`). § 23-9 (who may enforce the
  chapter) is the likely intended target. The gap is narrower than it looks: § 1-2(b)
  applies Penal Code Titles 1 to 3, so an officer who reasonably believes the
  entry is authorized by law is justified under Penal Code § 9.21 (public duty);
  what is lost is only the ordinance's own defense.
* **A pier with three sanitary vessels is a commercial pier.** § 23-94 forbids
  mooring "more than two sanitary vessels at a pier that is not a commercial
  pier"; § 23-1 makes a "commercial pier" include "any pier to be used for the
  mooring of more than two vessels that require licenses", and the vessels that
  require licenses (§ 23-152) are exactly the sanitary vessels. If "to be used"
  covers actual use, the § 23-94 prohibition can never be broken
  (`two_vessel_rule_vacuous_on_use_reading`); read as the designated use, it
  can (`two_vessel_rule_bites_on_design_reading`). "To be used" looks forward,
  which favours the designed-use reading; on the actual-use reading the pier
  would still need a commercial pier license (§ 23-1 "Pier license").
* **A license can expire before its year begins.** §§ 23-98, 23-148 and 23-155
  issue licenses "for one calendar year", and § 23-180(a) lets the application
  be filed "after September 1 of the preceding calendar year"; but § 23-180(g)
  says every license "shall expire at the end of the calendar year in which the
  license was issued". A license for 2027 issued in November 2026 expires on
  December 31, 2026 under (g) (`license_expires_before_its_year`). The "except
  where otherwise stated" clause of (g) and the term sections likely close it;
  recorded as an open question.
* **The $4,000 fines lose the floor, and may pass the state cap.** §§ 23-36(d),
  23-38(e) and 23-39(d) set "a fine of not more than $4,000.00", a specific
  penalty, so § 23-16's $100 floor does not apply to them while it applies to
  every other Article II offense (`specific_penalty_has_no_floor`). Local
  Government Code § 54.001(b) allows $4,000 only for a rule "that governs the
  dumping of refuse", $2,000 for public health and sanitation. § 23-39(d)
  reaches "a violation of this section", including the (c) duty to keep a spill
  prevention plan, which is not dumping; at $4,000 it passes the $2,000 cap
  (`spill_plan_fine_passes_state_cap`).
* **"Dredge" refers to an elevation the chapter never states.** § 23-1 "Dredge
  means to remove material from below the stated normal conservation pool
  elevations of the lake"; no conservation pool elevation is stated. The
  nearest is the "normal water level" of 45 feet; § 23-1 also defines a
  "spillway elevation" of 44½ feet, half a foot below it, and uses it nowhere.
  Modelled with the elevation as a parameter (`dredge_depends_on_pool`).
* **The knowledge requirement turns on the article.** § 1-6(b) requires
  knowledge where a fine may exceed $500 and no culpable mental state is
  stated; § 23-16 makes Articles II and III punishable to $2,000 and the rest to
  $500, so the same kind of act needs knowledge in one article and not in
  another (`knowledge_by_article`).

Choices, each marked "**A choice:**" where made: distances and times are whole
feet and whole minutes; "within N feet" includes N; "more than 72 hours" is
strict; "from ... to ..." includes both ends; a day count of "within 30 days of
receipt" counts the day after receipt as day one (§ 1-2 "Computation of time").

Not modelled: whether a commercial enterprise is "inconsistent with" the lake's
use as drinking water (§ 23-3), whether receptacles are "adequate" (§ 23-93),
whether a structure is "deteriorated" or an "imminent and substantial threat"
(§§ 23-5(b), 23-31), the operator's "careful and prudent manner" (§ 23-202(c)),
the variance findings (§ 23-179) and event-permit grounds (§ 23-204(c)): each is
a Bool input. The state and federal regulations adopted by §§ 23-35, 23-37,
23-60, 23-196; inspections (§§ 23-58, 23-95, 23-163, 23-181); appeals
(§ 23-183) and arrest (§ 23-206). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch23LakeHouston

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- State sections the chapter cites or rests on: public duty (Penal Code § 9.21,
applied by § 1-2(b)), trespass (§ 23-10), the Water
Safety Act's mirror, accident-duty and incident-report rules (§§ 23-202, 23-205)
and local boating rules, and the cap on municipal fines (§ 23-16). -/
def cites : List (Code × String) :=
  [(.LG, "54.001"), (.PE, "9.21"), (.PE, "30.05"), (.PW, "31.071"), (.PW, "31.092"),
   (.PW, "31.104"), (.PW, "31.105")]

#guard citesExist cites

/-- The Houston sections this file writes out (full or partial). -/
def houstonCites : List String :=
  ["23-1", "23-3", "23-5", "23-6", "23-7", "23-8", "23-9", "23-10", "23-11", "23-12",
   "23-13", "23-14", "23-15", "23-16",
   "23-31", "23-32", "23-33", "23-34", "23-35", "23-36", "23-38", "23-39", "23-40",
   "23-56", "23-57", "23-59", "23-60", "23-61",
   "23-76", "23-77", "23-91", "23-92", "23-93", "23-94", "23-96", "23-98", "23-99",
   "23-100", "23-101", "23-116", "23-117", "23-131", "23-132", "23-133",
   "23-146", "23-147", "23-148", "23-149", "23-150", "23-151", "23-152", "23-153",
   "23-154", "23-155", "23-156", "23-157", "23-158", "23-159", "23-160", "23-161",
   "23-162",
   "23-176", "23-177", "23-178", "23-179", "23-180", "23-182",
   "23-197", "23-198", "23-199", "23-200", "23-201", "23-202", "23-203", "23-204",
   "23-205"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definitions with numbers (§ 23-1) -/

/-- § 23-1 "Normal water level means the level of the surface of the water of
Lake Houston when it is at an elevation of 45 feet above mean sea level". -/
def normalWaterLevelFt : Nat := 45

/-- § 23-1 "Spillway elevation means 44½ feet above mean sea level." In tenths of
a foot. Defined and used nowhere in the chapter. (The text extraction garbles the
fraction; printed PDF p. 1055.) -/
def spillwayElevationTenthsFt : Nat := 445

/-- § 23-1 "Water supply protection area means the area of land within 1,000
feet of Lake Houston measured horizontally from the shoreline." -/
def wspaFt : Nat := 1000

/-- In the water supply protection area: within 1,000 feet of the shoreline
(**A choice:** "within" includes 1,000). -/
def inWSPA (feetFromShoreline : Nat) : Bool := feetFromShoreline ≤ wspaFt

/-- § 23-1 "Cabin means the area, hold, house or superstructure on a vessel that
is or can be enclosed and that is four feet or more in height." Height in inches. -/
def isCabin (enclosable : Bool) (heightIn : Nat) : Bool := enclosable && 48 ≤ heightIn

/-- A vessel, for §§ 23-1, 23-152, 23-157, 23-162. -/
structure Vessel where
  toilet : Bool
  holdingTank : Bool
  /-- an enclosable area, hold or superstructure, if any -/
  enclosable : Bool
  /-- its height in inches -/
  enclosedHeightIn : Nat
  deriving DecidableEq, Repr

/-- § 23-1 "Sanitary vessel means a vessel equipped with a toilet, sewage
holding tank or cabin." -/
def Vessel.sanitary (v : Vessel) : Bool :=
  v.toilet || v.holdingTank || isCabin v.enclosable v.enclosedHeightIn

/-- § 23-152: a license is required to operate "a vessel equipped with a toilet,
sewage holding tank or cabin" – the same three things. -/
def Vessel.requiresLicense (v : Vessel) : Bool :=
  v.toilet || v.holdingTank || isCabin v.enclosable v.enclosedHeightIn

/-- § 23-1 "Dredge means to remove material from below the stated normal
conservation pool elevations of the lake." No such elevation is stated; it is
a parameter here. Both elevations are in the same unit (feet, or tenths of a
foot). -/
def isDredging (poolElevation removalElevation : Nat) : Bool :=
  removalElevation < poolElevation

/-! ## 2. Article I: general rules -/

/-- § 23-9: "peace officers, the public works official, the parks official,
and the health officer" may enforce the chapter. -/
inductive Person where
  | peaceOfficer | publicWorksOfficial | parksOfficial | healthOfficer
  | gameWarden | publicMember
  deriving DecidableEq, Repr

/-- § 23-9: the persons authorized to enforce the chapter. -/
def Person.enforcer : Person → Bool
  | .peaceOfficer | .publicWorksOfficial | .parksOfficial | .healthOfficer => true
  | _ => false

/-- The sections of Article I, §§ 23-1 to 23-17; §§ 23-18 to 23-30 are reserved. -/
def articleIReserved (n : Nat) : Bool := 18 ≤ n && n ≤ 30

/-- What § 23-18 authorizes: nothing, it is reserved. -/
def authorizedBy23_18 (_p : Person) : Bool := !articleIReserved 18

/-- § 23-6(e), § 23-7(d): "the person is designated by the Director of Houston
Public Works, or authorized by section 23-18 of this chapter, and is engaged in
official business". -/
def restrictedAreaDefense (p : Person) (designatedByDirector officialBusiness : Bool) : Bool :=
  (designatedByDirector || authorizedBy23_18 p) && officialBusiness

/-- A place on the lake, for the restricted areas. Distances in feet,
"measured horizontally". -/
structure Place where
  /-- upstream distance from the Lake Houston Dam; `none` if downstream -/
  upstreamOfDamFt : Option Nat
  /-- between the dam and the river weir, downstream -/
  betweenDamAndWeir : Bool
  /-- distance to the nearest § 23-6(b) facility (SolarBee, monitoring station,
  pumping station, canal or pipeline right-of-way, designated area) -/
  toWaterFacilityFt : Nat
  /-- distance to the dam or a pumping station water intake structure -/
  toDamOrIntakeFt : Nat
  /-- distance to a public launch or ramp, commercial pier or commercial shoreline -/
  toLaunchOrCommercialFt : Nat
  inPatrolCove : Bool
  deriving DecidableEq, Repr

/-- § 23-6(a) "The area extending 500 feet upstream of Lake Houston Dam thence
downstream to the river weir is restricted"; (b) "The area extending 200 feet
from" the listed facilities. -/
def restricted23_6 (x : Place) : Bool :=
  (match x.upstreamOfDamFt with | some d => d ≤ 500 | none => false) ||
  x.betweenDamAndWeir || x.toWaterFacilityFt ≤ 200

/-- § 23-6(c): "unlawful for any person to enter, operate a vessel, fish, swim,
or perform any activities in the restricted area", less the (e) defense. -/
def offense23_6 (x : Place) (p : Person) (designated officialBusiness : Bool) : Bool :=
  restricted23_6 x && !restrictedAreaDefense p designated officialBusiness

/-- § 23-7(a): "one-quarter mile from the Lake Houston Dam or any pumping station
water intake structures" (1,320 feet). -/
def restricted23_7 (x : Place) : Bool := x.toDamOrIntakeFt ≤ 1320

/-- § 23-7(b): "unlawful to construct or maintain a facility or structure,
including but not limited to boat ramps, piers or marinas, in the restricted
area", less the (d) defense. -/
def offense23_7 (x : Place) (p : Person) (constructsOrMaintains designated officialBusiness : Bool) :
    Bool :=
  restricted23_7 x && constructsOrMaintains && !restrictedAreaDefense p designated officialBusiness

/-- § 23-13: "unlawful to swim within 100 feet of any public launch or ramp, or
any commercial pier or commercial shoreline on the lake, unless otherwise
indicated by official city signage". -/
def swimOffense (x : Place) (signageAllows : Bool) : Bool :=
  x.toLaunchOrCommercialFt ≤ 100 && !signageAllows

/-- § 23-14(b): unlawful to "operate a vessel, fish, swim, or perform other
activities" in the patrol cove; a defense that "the person is designated in
section 23-9 of this chapter and is engaged in official business, or is
otherwise engaged in the rendition of official police patrol, rescue, or
emergency activities". -/
def coveOffense (x : Place) (p : Person) (officialBusiness patrolRescueEmergency : Bool) : Bool :=
  x.inPatrolCove && !((p.enforcer && officialBusiness) || patrolRescueEmergency)

/-- § 23-8: "unlawful for any person to hunt or discharge a firearm on, over or
across the lake", except "peace officers or game wardens in the lawful discharge
of their duties". -/
def firearmOffense (p : Person) (huntsOrFires onDuty : Bool) : Bool :=
  huntsOrFires && !((p == .peaceOfficer || p == .gameWarden) && onDuty)

/-- § 23-3: unlawful to "operate any concession, or engage in any commercial
enterprise whatsoever, on the lake that is inconsistent with its use as a
source of city drinking water". The inconsistency is a Bool input. -/
def commercialEnterpriseOffense (onLake inconsistentWithDrinkingWater : Bool) : Bool :=
  onLake && inconsistentWithDrinkingWater

/-- § 23-5(a): unlawful to place or maintain "any structure of any nature
whatsoever within, over, on or in the lake or its shoreline", "Except as
otherwise specifically provided in this Code" (e.g. a permitted and licensed
pier). -/
def structureOffense (onLakeOrShoreline otherwiseProvided : Bool) : Bool :=
  onLakeOrShoreline && !otherwiseProvided

/-- §§ 23-5(b), 23-31(a): the public works official may require the owner to
repair or demolish a deteriorated structure; "In the event the owner cannot be
located, or refuses to timely repair or demolish", the official may demolish or
remove it; on the director's determination that it "may cause an imminent and
substantial threat", it may be removed "without notice to the owner". Whether a
structure is deteriorated, and the threat, are Bool inputs (partial). -/
def cityMayRemove (deteriorated ownerUnlocatedOrRefuses imminentThreat : Bool) : Bool :=
  deteriorated && (ownerUnlocatedOrRefuses || imminentThreat)

/-- Removal without notice needs the director's imminent-threat determination. -/
def removalWithoutNotice (deteriorated imminentThreat : Bool) : Bool :=
  deteriorated && imminentThreat

/-- § 23-10: a person who disobeys a lake rule "may be required to leave the
lake"; one who fails to comply with the request "shall be subject to
prosecution under section 30.05 of the Texas Penal Code". -/
def trespassExposure (disobeyedRule askedToLeaveByEnforcer left : Bool) : Bool :=
  disobeyedRule && askedToLeaveByEnforcer && !left

/-- § 23-11: "Camping on the lake, including its islands, is forbidden except at
designated locations in city parks." -/
def campingOffense (campsOnLakeOrIsland designatedParkLocation : Bool) : Bool :=
  campsOnLakeOrIsland && !designatedParkLocation

/-- § 23-12: pontoons, barrels or containers on the lake must be "permanently
attached to a vessel or pier by a mechanical device". -/
def containerOffense (onLake mechanicallyAttached : Bool) : Bool :=
  onLake && !mechanicallyAttached

/-! ### Article II: water supply protection -/

/-- § 23-32: "No well shall be drilled within the control area of Lake Houston,
which is nearer than 1,000 feet from the normal water's edge of Lake Houston or
any of its drains, streams or tributaries. In addition, no well shall be drilled
within such control area at an elevation of less than 48 feet above mean sea
level." § 23-1 "Well": "well includes injection wells, but shall not include
monitor wells". -/
def wellProhibited (inControlArea : Bool) (feetFromWater elevationFt : Nat)
    (monitorWell : Bool := false) : Bool :=
  !monitorWell && inControlArea && (feetFromWater < 1000 || elevationFt < 48)

/-- § 23-33: no "privy, portable toilet, outhouse, or any other open-type
toilet in the water supply protection area". -/
def openToiletOffense (feetFromShoreline : Nat) (openTypeToilet : Bool) : Bool :=
  inWSPA feetFromShoreline && openTypeToilet

/-- § 23-34: "No on-site sewage facilities may be installed in the water supply
protection area"; and no facility may overflow or let its contents reach the
surface, anywhere. -/
def sewageOffense (feetFromShoreline : Nat) (installsNew overflows : Bool) : Bool :=
  (inWSPA feetFromShoreline && installsNew) || overflows

/-- § 23-35: a fuel storage tank in the area needs (a) leak detection and
secondary containment, (b) state and federal permits, and (c) maintenance so
its contents do not reach the ground or the lake. -/
def fuelTankOffense (feetFromShoreline : Nat) (occupiesMaintainsOrUsesTank leakDetection permitted
    maintained : Bool) : Bool :=
  inWSPA feetFromShoreline && occupiesMaintainsOrUsesTank && !(leakDetection && permitted && maintained)

/-- § 23-36(a), (b): unlawful to dispose of waste in the control area; an
affirmative defense that "(1) The person has a current permit, and (2) Any
disposal or discharge is in compliance with the permit". -/
def wasteOffense (inControlArea disposes currentPermit compliant : Bool) : Bool :=
  inControlArea && disposes && !(currentPermit && compliant)

/-- § 23-38(c): "No person shall apply specialty fertilizers to land in the
water supply protection area." -/
def fertilizerOffense (feetFromShoreline : Nat) (appliesSpecialtyFertilizer : Bool) : Bool :=
  inWSPA feetFromShoreline && appliesSpecialtyFertilizer

/-- § 23-39(c): a commercial operation in the area "shall utilize best
management practices ... and shall have on site a spill prevention plan". -/
def spillPlanOffense (feetFromShoreline : Nat) (commercialOperation bmp spillPlanOnSite : Bool) :
    Bool :=
  inWSPA feetFromShoreline && commercialOperation && !(bmp && spillPlanOnSite)

/-- § 23-40(a): a construction site in the area "shall have on site a current
storm water pollution prevention plan". -/
def swppOffense (feetFromShoreline : Nat) (constructionSite planOnSite : Bool) : Bool :=
  inWSPA feetFromShoreline && constructionSite && !planOnSite

/-- Where waste goes, for §§ 23-38(a) and 23-39(a). -/
inductive Receiver where
  | canal | ditch | stormDrain | lake | elsewhere
  deriving DecidableEq, Repr

/-- § 23-38(a): "Except as may otherwise be provided in this Code, it shall be
unlawful for any person to dispose of any waste into any canal, ditch, or storm
drain in the water supply protection area." -/
def drainDisposalOffense (feetFromShoreline : Nat) (into : Receiver)
    (otherwiseProvided : Bool) : Bool :=
  inWSPA feetFromShoreline &&
  (into == .canal || into == .ditch || into == .stormDrain) && !otherwiseProvided

/-- § 23-38(b): "No person shall maintain waste in a nonpermitted condition in
the water supply protection area." -/
def maintainedWasteOffense (feetFromShoreline : Nat) (maintainsWaste permittedCondition : Bool) :
    Bool :=
  inWSPA feetFromShoreline && maintainsWaste && !permittedCondition

/-- § 23-38(d): "Any owner of property in the water supply protection area shall
maintain said property so as to prevent waste, or any other pollutant from
reaching the lake." (§ 23-1 "Owner": lawful possession by title or lease.) -/
def propertyUpkeepViolation (feetFromShoreline : Nat) (owner maintainedSoAsToPrevent : Bool) :
    Bool :=
  inWSPA feetFromShoreline && owner && !maintainedSoAsToPrevent

/-- § 23-39(a): unlawful for "any commercial operation ... located in the water
supply protection area, to dispose of waste into the lake"; (b) an affirmative
defense that "(1) The operator has a current permit, and (2) Any release is in
compliance with the permit". -/
def commercialDisposalOffense (feetFromShoreline : Nat) (commercialOperation : Bool)
    (into : Receiver) (currentPermit compliant : Bool) : Bool :=
  inWSPA feetFromShoreline && commercialOperation && into == .lake &&
  !(currentPermit && compliant)

/-- § 23-40(b): "Any construction on the lake or in the water supply protection
area shall utilize best management practices for pollution prevention in
accordance with the most protective of federal, state, county, or city
regulations governing such construction." `bmpUnderMostProtective`: practices
that meet that most protective rule; meeting only a weaker one is not enough. -/
def constructionBmpViolation (onLake : Bool) (feetFromShoreline : Nat)
    (construction bmpUnderMostProtective : Bool) : Bool :=
  (onLake || inWSPA feetFromShoreline) && construction && !bmpUnderMostProtective

/-- Waste into a storm drain 500 feet out; a car wash dumping into the lake with
no permit, and with a permit it complies with. -/
example : drainDisposalOffense 500 .stormDrain false = true ∧
    drainDisposalOffense 1001 .stormDrain false = false ∧
    commercialDisposalOffense 500 true .lake false false = true ∧
    commercialDisposalOffense 500 true .lake true true = false := by decide
example : maintainedWasteOffense 500 true false = true ∧
    propertyUpkeepViolation 500 true false = true ∧
    constructionBmpViolation true 2000 true false = true ∧
    constructionBmpViolation false 2000 true false = false := by decide

/-! ### Article III: dredging, excavating and mining -/

/-- § 23-56: unlawful "to perform or cause to be performed any dredging,
excavating or mining in the control area without first having obtained a permit
issued under this chapter". -/
def unpermittedDredgeOffense (inControlArea performs causesToBePerformed
    permitFirstObtained : Bool) : Bool :=
  inControlArea && (performs || causesToBePerformed) && !permitFirstObtained

/-- § 23-57: "All waste from dredging, excavating and mining activities shall be
properly deposited outside the control area in compliance with the applicant's
state or federal permits and applicable law." -/
def spoilDepositViolation (wasteFromDredgingOrMining depositedOutsideControlArea properly
    compliesWithPermitsAndLaw : Bool) : Bool :=
  wasteFromDredgingOrMining &&
  !(depositedOutsideControlArea && properly && compliesWithPermitsAndLaw)

/-- Dredging with no permit; spoil left inside the control area. -/
example : unpermittedDredgeOffense true false true false = true ∧
    unpermittedDredgeOffense true true false true = false ∧
    spoilDepositViolation true false true true = true ∧
    spoilDepositViolation true true true true = false := by decide

/-- §§ 23-56, 23-57, 23-60, 23-178(a), (b): what must be in hand before a
dredging, excavating or mining permit issues. -/
structure DredgeApplication where
  /-- § 23-178(a)(1) "A complete application" -/
  completeApplication : Bool
  /-- (a)(2) "Proof of insurance, if required" -/
  insuranceRequired : Bool
  insuranceProof : Bool
  /-- (a)(6) "Plans, specifications and such other documents" requested -/
  plansAndDocuments : Bool
  /-- (a)(7) parks director and city council approvals, "if required" -/
  approvalsRequired : Bool
  approvalsCopy : Bool
  /-- (b) "any required inspection" -/
  inspectionRequired : Bool
  inspectionConducted : Bool
  stateFederalPermits : Bool
  plat : Bool
  sitePlan : Bool
  methods : Bool
  volumeEstimate : Bool
  financialAssurance : Bool
  indemnity : Bool
  /-- § 23-60 the certification that all waste "will be properly deposited outside
  the control area and in compliance with the applicant's state or federal permits
  and applicable law" -/
  wasteDepositCertified : Bool
  feesPaid : Bool
  deriving DecidableEq, Repr

/-- § 23-56 "will not be processed or issued until the applicant demonstrates
that it has obtained all required state and federal permits"; § 23-57 "must
include a plat ..., a site plan ..., the proposed methods ..., and an estimate of
the amount of material to be removed"; § 23-60 financial assurance and the
certifications of indemnity and of waste deposit; § 23-15 fees "a condition of the processing"; § 23-178(a)(1), (2),
(6), (7) the complete application, insurance proof, plans and approvals; (b) no
permit "until any required inspection has been conducted". -/
def DredgeApplication.issuable (a : DredgeApplication) : Bool :=
  a.stateFederalPermits && a.plat && a.sitePlan && a.methods && a.volumeEstimate &&
  a.financialAssurance && a.indemnity && a.wasteDepositCertified && a.feesPaid &&
  a.completeApplication && (!a.insuranceRequired || a.insuranceProof) && a.plansAndDocuments &&
  (!a.approvalsRequired || a.approvalsCopy) &&
  (!a.inspectionRequired || a.inspectionConducted)

/-- Everything in, insurance and inspection required. -/
def fullDredgeApplication : DredgeApplication :=
  { completeApplication := true, insuranceRequired := true, insuranceProof := true,
    plansAndDocuments := true, approvalsRequired := false, approvalsCopy := false,
    inspectionRequired := true, inspectionConducted := true, stateFederalPermits := true,
    plat := true, sitePlan := true, methods := true, volumeEstimate := true,
    financialAssurance := true, indemnity := true, wasteDepositCertified := true,
    feesPaid := true }

example : fullDredgeApplication.issuable = true ∧
    { fullDredgeApplication with insuranceProof := false }.issuable = false ∧
    { fullDredgeApplication with inspectionConducted := false }.issuable = false ∧
    { fullDredgeApplication with wasteDepositCertified := false }.issuable = false ∧
    { fullDredgeApplication with approvalsRequired := true }.issuable = false := by decide

/-- § 23-59: participating in an operation is unlawful "unless the person in
charge of the operation at the site thereof is in possession of a permit ... and
is in compliance with all terms of applicable state and federal permits". -/
def dredgeSiteOffense (personInChargeHasPermit stateFederalCompliant : Bool) : Bool :=
  !(personInChargeHasPermit && stateFederalCompliant)

/-- § 23-61: "each permit issued under this article shall expire one calendar
year from its date of issuance". A date is (year, month, day). -/
def dredgePermitExpiry (issued : Nat × Nat × Nat) : Nat × Nat × Nat :=
  (issued.1 + 1, issued.2.1, issued.2.2)

/-! ### Article IV: construction on the lake -/

/-- What is built, for §§ 23-76, 23-91, 23-116, 23-131, 23-132. -/
inductive Work where
  | bulkhead | pier | jetty | boatRamp
  deriving DecidableEq, Repr

/-- Papers held for building, erecting, altering or making major repairs. -/
structure Papers where
  constructionPermit : Bool
  driveway : Bool
  dredging : Bool
  sealedPlans : Bool
  deriving DecidableEq, Repr

/-- §§ 23-76, 23-91, 23-131: "unlawful to build, erect, alter or make major
repairs ... unless a construction permit has been issued"; § 23-116 "unlawful to
build, erect, alter, or make major repairs to any jetty" (no permit cures it);
§ 23-132 a boat ramp also needs "a driveway permit" and "a dredging and
excavation permit", with plans "sealed by a licensed professional engineer". -/
def mayBuild : Work → Papers → Bool
  | .bulkhead, p => p.constructionPermit
  | .pier, p => p.constructionPermit
  | .jetty, _ => false
  | .boatRamp, p => p.constructionPermit && p.driveway && p.dredging && p.sealedPlans

/-- §§ 23-77, 23-117, 23-133: "The owner or lessee shall complete any required
repairs within 30 days of receipt of notice". Days are numbered; **A choice:**
the day of receipt is not counted (§ 1-2). -/
def repairDeadline (receiptDay : Nat) : Nat := receiptDay + 30

def repairLate (receiptDay completedDay : Nat) : Bool := repairDeadline receiptDay < completedDay

/-- § 23-77 "All private bulkheads shall be constructed on private property." -/
def bulkheadOffense (privateBulkhead onPrivateProperty : Bool) : Bool :=
  privateBulkhead && !onPrivateProperty

/-- § 23-92: "unlawful to construct, own, use, maintain, or occupy more than one
pier for each residential lot that borders the lake". -/
def tooManyPiers (piers : Nat) : Bool := 1 < piers

/-- § 23-93: "maintain adequate receptacles"; adequacy a Bool input. -/
def receptacleOffense (adequateReceptacles : Bool) : Bool := !adequateReceptacles

/-- A vessel moored at a pier, for § 23-94. -/
structure Moored where
  vessel : Vessel
  licensed : Bool
  /-- consecutive days moored there -/
  days : Nat
  dockageReceipt : Bool
  deriving DecidableEq, Repr

/-- § 23-94's exceptions: "additional licensed vessels" may moor "at any duly
licensed pier for a period not in excess of three consecutive days", and one
"that displays a current dockage receipt" for "not in excess of 15 consecutive
days". -/
def Moored.excused (m : Moored) (pierLicensed : Bool) : Bool :=
  pierLicensed && m.licensed && (m.days ≤ 3 || (m.dockageReceipt && m.days ≤ 15))

/-- The sanitary vessels at the pier that no exception covers. -/
def unexcusedSanitary (pierLicensed : Bool) (ms : List Moored) : Nat :=
  (ms.filter fun m => m.vessel.sanitary && !m.excused pierLicensed).length

/-- All sanitary vessels at the pier. -/
def sanitaryCount (ms : List Moored) : Nat := (ms.filter fun m => m.vessel.sanitary).length

/-- § 23-1 "Commercial pier ... The term also includes any pier to be used for
the mooring of more than two vessels that require licenses". Read on actual use:
the vessels now moored there count. -/
def commercialByUse (forMoney : Bool) (ms : List Moored) : Bool :=
  forMoney || 2 < (ms.filter fun m => m.vessel.requiresLicense).length

/-- Read on designated use: what the pier is laid out and licensed for. -/
def commercialByDesign (forMoney : Bool) (designedSpaces : Nat) : Bool :=
  forMoney || 2 < designedSpaces

/-- § 23-94: "unlawful to dock or moor more than two sanitary vessels at a pier
that is not a commercial pier", less the exceptions. -/
def twoVesselOffense (commercial pierLicensed : Bool) (ms : List Moored) : Bool :=
  !commercial && 2 < unexcusedSanitary pierLicensed ms

/-- §§ 23-96, 23-100: a pier may be used, owned, rented or leased only if
licensed and with the tag "attached to its outermost extremity"; an illegible tag
is itself unlawful. -/
def pierLicenseOffense (licensed tagAtOutermost tagLegible : Bool) : Bool :=
  !licensed || !tagAtOutermost || !tagLegible

/-- §§ 23-101(a), 23-151(a): grounds the official "reasonably believes"; any one
suffices. -/
def mayRevoke (grounds : List Bool) : Bool := grounds.any id

/-- §§ 23-101(b), 23-151(b): the official "shall remove the license tag ...
within 48 hours after revocation". Hours from revocation. -/
def tagRemovalTimely (hoursAfterRevocation : Nat) : Bool := hoursAfterRevocation ≤ 48

/-! ### Article V: shoreline and vessel licenses -/

/-- §§ 23-99, 23-149, 23-156: the tag's inscription. -/
inductive LicenseKind where
  | pier | shoreline | vessel
  deriving DecidableEq, Repr

def inscription : LicenseKind → String
  | .pier => "City of Houston Pier License"
  | .shoreline => "City of Houston Shoreline License"
  | .vessel => "City of Houston Vessel License"

/-- §§ 23-99, 23-149, 23-156: a metal tag with the inscription, "the calendar
year for which the license is valid and the license serial number". -/
structure Tag where
  metal : Bool
  text : String
  year : Option Nat
  serial : Option Nat
  deriving DecidableEq, Repr

def Tag.proper (k : LicenseKind) (t : Tag) : Bool :=
  t.metal && t.text == inscription k && t.year.isSome && t.serial.isSome

/-- § 23-146 "A shoreline license shall be required for any shoreline at which a
sanitary vessel shall be moored"; § 23-150(a) the owner must display the tag or
a pier license; § 23-147 a commercial shoreline always needs a license;
§ 23-150(a), (b) "It shall be unlawful to display an illegible" shoreline or
commercial shoreline license tag. `tagDisplayed` is what the shoreline's own
limb asks for: under (b) a commercial shoreline needs the "commercial shoreline
license tag", and a pier license does not stand in for it. -/
def shorelineOffense (commercial sanitaryMoored licensed tagDisplayed tagLegible : Bool) : Bool :=
  ((commercial || sanitaryMoored) && !(licensed && tagDisplayed)) || (tagDisplayed && !tagLegible)

/-- A licensed shoreline with an illegible tag, with or without a vessel moored;
the same with a legible one. -/
example : shorelineOffense false true true true false = true ∧
    shorelineOffense true false true true false = true ∧
    shorelineOffense false false true true false = true ∧
    shorelineOffense false true true true true = false := by decide

/-- § 23-152: operating "a vessel equipped with a toilet, sewage holding tank or
cabin upon the lake unless a vessel license has been issued"; § 23-157 the tag
"attached to the stern or transom ... visible from the rear", the license "on
board", and no illegible license or tag. -/
def vesselOffense (v : Vessel) (licensed tagOnStern licenseOnBoard legible : Bool) : Bool :=
  v.requiresLicense && !(licensed && tagOnStern && licenseOnBoard && legible)

/-- § 23-153 "Each vessel license must list the location(s) on the lake at which
the vessel may be moored"; § 23-154 the vessel must be inspected and its
sanitation devices "certified by the state, ... designed by a sanitarian
registered in the state, and ... in good working order". -/
def vesselLicenseIssuable (mooringListed inspected certified sanitarianDesigned working : Bool) :
    Bool :=
  mooringListed && inspected && certified && sanitarianDesigned && working

/-- § 23-158: revocation if "the sanitary vessel is located on the lake and is in
violation of any ordinance or state law regulating sanitation or pollution". -/
def mayRevokeVessel (onLake sanitationViolation : Bool) : Bool := onLake && sanitationViolation

/-- § 23-159: sanitary vessels may be moored "at a licensed pier, or a licensed
shoreline" only. -/
def mooringOffense (v : Vessel) (atLicensedPierOrShoreline : Bool) : Bool :=
  v.sanitary && !atLicensedPierOrShoreline

/-- § 23-160: "unlawful to moor any unattended vessel in open water for a period
of more than 72 hours"; not "moored in open water" if "connected to the shore or
pier by a gangplank". -/
def openWaterOffense (unattended gangplank : Bool) (hours : Nat) : Bool :=
  unattended && !gangplank && 72 < hours

/-- § 23-161(a): "Any vessel left unattended at anchorage for more than 72 hours,
or in a waterlogged or sunken condition, shall be deemed to be abandoned"; (b)
"vessels may be temporarily anchored or beached while the owner or operator is
engaged in recreational activity". **A choice:** the proviso, printed in (b),
is read as qualifying the (a) 72-hour rule. "At anchorage" is undefined, a Bool
finding. -/
def abandoned (unattended atAnchorage waterlogged recreating : Bool) (hours : Nat) : Bool :=
  waterlogged || (unattended && atAnchorage && !recreating && 72 < hours)

/-- § 23-161(c): "unlawful for any person to abandon any property on or in the
lake". -/
def abandonPropertyOffense (onOrInLake abandons : Bool) : Bool := onOrInLake && abandons

example : abandonPropertyOffense true true = true ∧ abandonPropertyOffense false true = false := by
  decide

/-- § 23-162: a vessel with a cabin must have "a sealed sanitary toilet, sewage
holding tank, or other marine sanitation device that has been certified by the
state, and is designed by a sanitarian registered in the state". -/
def cabinOffense (v : Vessel) (certifiedDevice : Bool) : Bool :=
  isCabin v.enclosable v.enclosedHeightIn && !certifiedDevice

/-! ### Article VI: permits and licenses -/

/-- A license: the calendar year it is for, and when it was issued. -/
structure License where
  forYear : Nat
  issuedYear : Nat
  deriving DecidableEq, Repr

/-- §§ 23-98, 23-148, 23-155: "shall be issued for one calendar year" – the year
applied for (§ 23-180(a)(2) "The calendar year being applied for"). Valid in
year `y`. -/
def validByTerm (l : License) (y : Nat) : Bool := y == l.forYear

/-- § 23-180(g): "Every license ... shall expire at the end of the calendar year
in which the license was issued." -/
def validBy180g (l : License) (y : Nat) : Bool := y == l.issuedYear

/-- § 23-180(a): the application "may be filed with the director after
September 1 of the preceding calendar year". Dates (year, month, day). -/
def fileableFor (forYear : Nat) (filed : Nat × Nat × Nat) : Bool :=
  let (y, m, d) := filed
  decide (forYear - 1 < y) || (y + 1 == forYear && (9 < m || (m == 9 && 1 < d)))

/-- § 23-177: "Failure or refusal of the permit holder to obtain and keep in
force the insurance coverage required hereunder shall automatically terminate
the permit." -/
def permitInForce (issued insuranceRequired insuranceInForce : Bool) : Bool :=
  issued && (!insuranceRequired || insuranceInForce)

/-- § 23-178(a): the official "shall issue ... a permit after the applicant has
submitted all of" (1)–(7); (b) not "until any required inspection has been
conducted"; § 23-176 nothing is done without it. -/
def permitMustIssue (items : List Bool) (inspectionDone : Bool) : Bool :=
  items.all id && inspectionDone

/-- What a license application carries, § 23-180(a)-(e). -/
structure LicenseApplication where
  kind : LicenseKind
  /-- (a)(1)-(8), one entry each: type, year, names, addresses, telephones -/
  general : List Bool
  /-- (b)(1)-(7) for a pier or shoreline, (c)(1)-(12) for a vessel -/
  particular : List Bool
  /-- (a)(9) "The payment of the fee" -/
  feePaid : Bool
  /-- (a)(9) the statement, "signed by the owner" -/
  signedByOwnerWithStatement : Bool
  /-- (d) "any required federal or state permits, licenses or authorizations" -/
  permitProofRequired : Bool
  permitProof : Bool
  /-- (d) parks director and city council approvals, "if required" -/
  approvalsRequired : Bool
  approvalsProof : Bool
  /-- (e) "any required inspection" -/
  inspectionRequired : Bool
  inspectionConducted : Bool
  /-- (b), pier or shoreline: the official "may require" copies of the owner's
  deed and of any lease -/
  deedCopiesRequired : Bool
  deedCopiesFurnished : Bool
  /-- § 23-97, pier: the official "may require that the pier be altered", occupy
  less space, or comply with another ordinance -/
  alterationRequired : Bool
  alterationMade : Bool
  /-- § 23-154, vessel: identity; statements correct; every sanitation device
  state-certified; sanitarian-designed; in good working order -/
  vesselVerifications : List Bool
  deriving DecidableEq, Repr

/-- The number of items in § 23-180(b) or (c). -/
def particularItems : LicenseKind → Nat
  | .pier | .shoreline => 7
  | .vessel => 12

/-- § 23-180(a): the official "shall issue ... a license ... after the applicant
has submitted all of the following"; (b)-(d) add to it, including any deed and
lease copies the official requires; (e) no license "until any required
inspection has been conducted". Two other sections set conditions of their own:
§ 23-97 "As a condition for the issuance of any pier license" any required
alteration, and § 23-154 "As a condition for issuance of a vessel license" an
inspection that verifies the vessel and its sanitation devices
(`vesselLicenseIssuable`). The filing date is `fileableFor`. -/
def licenseMustIssue (a : LicenseApplication) : Bool :=
  a.general.length == 8 && a.general.all id &&
  a.particular.length == particularItems a.kind && a.particular.all id &&
  a.feePaid && a.signedByOwnerWithStatement &&
  (!a.permitProofRequired || a.permitProof) && (!a.approvalsRequired || a.approvalsProof) &&
  (!a.inspectionRequired || a.inspectionConducted) &&
  (a.kind == .vessel || !a.deedCopiesRequired || a.deedCopiesFurnished) &&
  (a.kind != .pier || !a.alterationRequired || a.alterationMade) &&
  (a.kind != .vessel || (a.inspectionConducted && a.vesselVerifications.length == 5 &&
    a.vesselVerifications.all id))

/-- A complete vessel license application, inspection required. -/
def fullVesselApplication : LicenseApplication :=
  { kind := .vessel, general := List.replicate 8 true, particular := List.replicate 12 true,
    feePaid := true, signedByOwnerWithStatement := true, permitProofRequired := false,
    permitProof := false, approvalsRequired := false, approvalsProof := false,
    inspectionRequired := true, inspectionConducted := true, deedCopiesRequired := false,
    deedCopiesFurnished := false, alterationRequired := false, alterationMade := false,
    vesselVerifications := List.replicate 5 true }

example : licenseMustIssue fullVesselApplication = true ∧
    licenseMustIssue { fullVesselApplication with feePaid := false } = false ∧
    licenseMustIssue { fullVesselApplication with inspectionConducted := false } = false ∧
    licenseMustIssue { fullVesselApplication with particular := List.replicate 7 true } = false := by
  decide

/-- A vessel inspected and found with an uncertified device gets no license; a
pier with a required alteration not made, or a required deed not furnished, gets
none either. -/
example :
    licenseMustIssue { fullVesselApplication with
      vesselVerifications := [true, true, false, true, true] } = false ∧
    let pier := { fullVesselApplication with
      kind := .pier, particular := List.replicate 7 true, vesselVerifications := [] }
    licenseMustIssue pier = true ∧
    licenseMustIssue { pier with alterationRequired := true } = false ∧
    licenseMustIssue { pier with deedCopiesRequired := true } = false := by decide

/-- § 23-178(c): approved plans retained "for a period of not less than 90 days
from the date of completion of the work". **A choice:** the day of completion is
not counted (§ 1-2), so the 90th day after it is still a day of retention. -/
def mayDiscardPlans (completionDay today : Nat) : Bool := completionDay + 90 < today

/-- § 23-178(e), § 23-180(h): suspension or revocation needs "written notice and
an opportunity to appear"; (e) says "prior". -/
def revocationEffective (ground noticeGiven hearingOffered : Bool) : Bool :=
  ground && noticeGiven && hearingOffered

/-- § 23-179(a): a variance needs (1) a. or b., and (2)–(5) all; and only from
provisions not "required by state law". -/
def varianceAllowed (fromStateLawProvision undueHardship infeasible selfCreated intentPreserved
    injurious economicOnly : Bool) : Bool :=
  !fromStateLawProvision && (undueHardship || infeasible) && !selfCreated && intentPreserved &&
  !injurious && !economicOnly

/-- § 23-182: "Permits and licenses issued under this chapter are not
transferable." A permit protects only the person it was issued to. -/
def permitCovers (issuedTo actor : Nat) : Bool := issuedTo == actor

/-! ### Article VII: boating -/

/-- § 23-197: vessels must comply with posted and buoyed areas. -/
def postedAreaOffense (complies : Bool) : Bool := !complies

/-- § 23-198: "Noise level may not exceed 80 decibels within 100 feet of the
vessel on the lake"; and "All inboard motorboats shall be equipped with
through-hull exhaust". -/
def boatNoiseOffense (db : Nat) (measuredWithinFt : Nat) (inboard throughHull : Bool) : Bool :=
  (measuredWithinFt ≤ 100 && 80 < db) || (inboard && !throughHull)

/-- § 23-199: livery records "shall be kept for six months". Months since the hire. -/
def mayDiscardLiveryRecord (monthsSinceHire : Nat) : Bool := 6 ≤ monthsSinceHire

/-- § 23-200: a livery may not "permit any vessel to depart ... unless the vessel
carries all equipment required". -/
def liveryOffense (departs fullyEquipped : Bool) : Bool := departs && !fullyEquipped

/-- § 23-201: no siren on a vessel on the lake, except vessels operated by
persons authorized to enforce the chapter "to the extent such persons are
authorized to use sirens for the performance of their duties". -/
def sirenOffense (p : Person) (usesSiren authorizedToUseSirenForDuties performingDuties : Bool) :
    Bool :=
  usesSiren && !(p.enforcer && authorizedToUseSirenForDuties && performingDuties)

/-- A health officer on duty but not authorized to use a siren for it commits
the offense; one so authorized does not. -/
example : sirenOffense .healthOfficer true false true = true ∧
    sirenOffense .healthOfficer true true true = false := by decide

/-- § 23-202(a): a mirror "not less than four inches ... from bottom to top and
across", "mounted firmly so as to give the boat operator a full and complete view
beyond the rear of the boat at all times", or "A person 13 years of age or older
observes". Inches; age in years. -/
def towEquipped (mirrorHeightIn mirrorWidthIn : Nat) (mountedFirmly fullRearView : Bool)
    (observerAge : Option Nat) : Bool :=
  (4 ≤ mirrorHeightIn && 4 ≤ mirrorWidthIn && mountedFirmly && fullRearView) ||
  (match observerAge with | some a => 13 ≤ a | none => false)

/-- § 23-202(b): no towing "during the period from one-half hour after sunset to
one-half hour before sunrise". Minutes of the day; **A choice:** both ends in.
Unlike `Common.inWindow`, the window always wraps midnight and no subtraction
is taken from `sunrise`. -/
def darkTowWindow (sunset sunrise t : Nat) : Bool :=
  sunset + 30 ≤ t || t + 30 ≤ sunrise

/-- § 23-202(e): no skiing "within a distance of less than 200 feet from any
bridge, pier, anchored vessel, or person". -/
def skiTooClose (feet : Nat) : Bool := feet < 200

/-- § 23-202(a), (b), (e), (f) together. -/
def towOffense (mirrorH mirrorW : Nat) (mountedFirmly fullRearView : Bool)
    (observerAge : Option Nat) (sunset sunrise t feet : Nat) (inBuoyedRestricted : Bool) : Bool :=
  !towEquipped mirrorH mirrorW mountedFirmly fullRearView observerAge ||
  darkTowWindow sunset sunrise t || skiTooClose feet || inBuoyedRestricted

/-- What a skier, or the skier's gear, is made to strike, for § 23-202(d). -/
inductive Struck where
  | person | skiJump | marker | likeSkiingObject | otherObject
  deriving DecidableEq, Repr

/-- § 23-202(d): no one may operate or manipulate a vessel, tow rope or other
device so "as to cause them, or any person on them, to collide with or strike
against any person or object other than ski jumps, markers and like objects
normally used in competitive or recreational skiing". `causes`: what the
operation causes to be struck, if anything. -/
def skiCollisionOffense (causes : Option Struck) : Bool :=
  match causes with
  | some .person | some .otherObject => true
  | _ => false

example : skiCollisionOffense (some .person) = true ∧ skiCollisionOffense (some .skiJump) = false ∧
    skiCollisionOffense none = false := by decide

/-- § 23-203: no airboat; a defense for "a person designated by the Director of
Houston Public Works, or by section 23-9 of this chapter, engaged in official
business". -/
def airboatOffense (p : Person) (operatesAirboat designated officialBusiness : Bool) : Bool :=
  operatesAirboat && !((designated || p.enforcer) && officialBusiness)

/-- § 23-204(b): the event application "at least 15 days prior thereto". Days
numbered. -/
def eventApplicationTimely (filedDay eventDay : Nat) : Bool := filedDay + 15 ≤ eventDay

/-- § 23-204(a): "Public events such as regattas ... are prohibited unless
authorized by an event permit"; "unlawful to erect or permit the erection of race
or course markers, ski jumps or any similar recreation item in the lake unless
authorized". -/
def eventOffense (holdsPublicEvent erectsOrPermitsItemInLake eventPermitAuthorizes : Bool) : Bool :=
  (holdsPublicEvent || erectsOrPermitsItemInLake) && !eventPermitAuthorizes

example : eventOffense true false false = true ∧ eventOffense false true false = true ∧
    eventOffense true true true = false := by decide

/-- § 23-205(a): the operator of a vessel involved in a collision, "so far as is
possible without serious danger to himself or his own vessel, crew and
passengers", must render the assistance "as may be practicable and as may be
necessary". -/
def renderAidViolation (involvedOperator possibleWithoutSeriousDanger practicable necessary
    rendered : Bool) : Bool :=
  involvedOperator && possibleWithoutSeriousDanger && practicable && necessary && !rendered

/-- § 23-205(a), "and also to give his name, address and identification of his
vessel in writing to any person injured and to the owner of any property
damaged". **A choice:** the opening "so far as is possible without serious
danger" stands before both infinitives of the one duty and is read as
qualifying both. Parks and Wildlife Code § 31.104, which § 23-196 makes
operators on the lake comply with, attaches those words to the assistance duty
(1) only. -/
def identifyViolation (involvedOperator possibleWithoutSeriousDanger personInjured
    gaveInjuredInWriting propertyDamaged gaveOwnerInWriting : Bool) : Bool :=
  involvedOperator && possibleWithoutSeriousDanger &&
  ((personInjured && !gaveInjuredInWriting) || (propertyDamaged && !gaveOwnerInWriting))

/-- Leaving a collision without giving needed aid, or a name to the owner of a
damaged boat. -/
example : renderAidViolation true true true true false = true ∧
    renderAidViolation true false true true false = false ∧
    identifyViolation true true false false true false = true ∧
    identifyViolation true true true true true true = false := by decide

/-- § 23-204(c): the permit "shall" be granted on full payment unless one of
grounds (1)–(6). -/
def eventPermitMustIssue (paid : Bool) (grounds : List Bool) (timely : Bool) : Bool :=
  paid && timely && !grounds.any id

/-- § 23-205(b): a report to the parks director "if the collision, accident or
other casualty results in death or injury to a person or damage to property in
excess of $500.00", "on or before 30 days from the date". -/
def cityReportRequired (death injury : Bool) (damage : Cents) : Bool :=
  death || injury || dollars 500 < damage

def cityReportTimely (accidentDay filedDay : Nat) : Bool := filedDay ≤ accidentDay + 30

/-- Water Safety Act § 31.105(a): the state report is for death, injury "that
requires medical treatment beyond the provision of first aid", or damage above
an amount the commission sets "of not less than $2,000". At that floor: -/
def stateReportRequired (death injuryBeyondFirstAid : Bool) (damage : Cents) : Bool :=
  death || injuryBeyondFirstAid || dollars 2_000 < damage

/-! ### Fines: § 23-16, § 1-6, Local Government Code § 54.001 -/

/-- The articles of Chapter 23. -/
inductive Article where
  | I | II | III | IV | V | VI | VII
  deriving DecidableEq, Repr

/-- The article a section number falls in (§§ 23-1 to 23-17, 23-31 to 23-40,
23-56 to 23-61, 23-76 to 23-133, 23-146 to 23-163, 23-176 to 23-183, 23-196 to
23-206). -/
def articleOf (n : Nat) : Option Article :=
  if 1 ≤ n ∧ n ≤ 30 then some .I
  else if 31 ≤ n ∧ n ≤ 55 then some .II
  else if 56 ≤ n ∧ n ≤ 75 then some .III
  else if 76 ≤ n ∧ n ≤ 145 then some .IV
  else if 146 ≤ n ∧ n ≤ 175 then some .V
  else if 176 ≤ n ∧ n ≤ 195 then some .VI
  else if 196 ≤ n ∧ n ≤ 206 then some .VII
  else none

/-- An offense: its section number and whether it is under subsection (a) (only
§ 23-38 distinguishes). -/
structure Offense where
  sec : Nat
  subA : Bool
  deriving DecidableEq, Repr

/-- §§ 23-36(d), 23-38(e) ("A violation of subsection (a)"), 23-39(d): "a fine of
not more than $4,000.00". -/
def specificPenalty (o : Offense) : Option Cents :=
  if o.sec = 36 ∨ o.sec = 39 ∨ (o.sec = 38 ∧ o.subA) then some (dollars 4_000) else none

/-- § 23-16(a): "no specific penalty is provided" → "not less than $100.00 nor
more than $500.00, except violation of any provision of articles II and III is
punishable by a fine of not less than $100.00 nor more than $2,000.00".
(lowest, highest) per offense. -/
def fineRange (o : Offense) : Cents × Cents :=
  match specificPenalty o with
  | some m => (0, m)
  | none =>
    match articleOf o.sec with
    | some .II | some .III => (dollars 100, dollars 2_000)
    | _ => (dollars 100, dollars 500)

/-- § 23-16(a) "Each day that any violation continues shall constitute and be
punishable as a separate offense." -/
def maxFineForDays (o : Offense) (days : Nat) : Cents := perDay (fineRange o).2 days

/-- § 1-6(b) (`Common.knowledgeRequired`): where a fine may exceed $500 and no
culpable mental state is prescribed, knowledge must be shown. None of these
offenses states one. -/
def offenseNeedsKnowledge (o : Offense) : Bool := knowledgeRequired (fineRange o).2 false

/-! LG § 54.001(b)'s caps ($500; $2,000 for public health and sanitation; $4,000
for the dumping of refuse) are `Common.stateCap`. -/

/-! ## 3. Statements and proofs -/

/-- § 23-18 is reserved: the "authorized by section 23-18" limb of the §§ 23-6(e)
and 23-7(d) defenses is empty, and the Code lists § 23-18 as "Reserved". -/
theorem section_23_18_is_reserved (p : Person) : authorizedBy23_18 p = false := rfl

#guard TxLaw.Houston.Gen.code.any fun ch =>
  ch.sections.any fun s => s.label == "23-18" && s.heading == "Reserved"

/-- A place 100 feet upstream of the dam, in the patrol cove. -/
def nearDam : Place :=
  { upstreamOfDamFt := some 100, betweenDamAndWeir := false, toWaterFacilityFt := 5000,
    toDamOrIntakeFt := 100, toLaunchOrCommercialFt := 5000, inPatrolCove := true }

/-- A peace officer on official business, not designated by the director, has a
defense in the patrol cove (§ 23-14 names § 23-9) and to the airboat ban
(§ 23-203) but none under § 23-6(e) in the restricted area. (Penal Code § 9.21,
applied by § 1-2(b), may still justify the entry; that is outside this model.) -/
theorem officer_defense_differs :
    offense23_6 nearDam .peaceOfficer false true = true ∧
    coveOffense nearDam .peaceOfficer true false = false ∧
    airboatOffense .peaceOfficer true false true = false := by decide

/-- The defense is only "designated and on official business": no one else. -/
theorem restricted_defense_is_designation (p : Person) (d b : Bool) :
    restrictedAreaDefense p d b = (d && b) := by
  cases d <;> cases b <;> rfl

/-- The § 23-6(a) dam zone (500 feet upstream) lies inside the § 23-7 quarter
mile, so no structure may stand where no one may go. -/
theorem dam_zone_inside_quarter_mile (x : Place) (d : Nat)
    (h : x.upstreamOfDamFt = some d) (hd : d ≤ 500) (hx : x.toDamOrIntakeFt ≤ d) :
    restricted23_6 x = true ∧ restricted23_7 x = true := by
  constructor
  · simp [restricted23_6, h, hd]
  · simp [restricted23_7]; omega

/-- The sanitary vessels and the vessels needing a license are the same. -/
theorem sanitary_iff_requires_license (v : Vessel) : v.sanitary = v.requiresLicense := rfl

/-- A vessel with a 47-inch enclosable cabin is not a sanitary vessel; at 48 it is. -/
example : (Vessel.mk false false true 47).sanitary = false := by decide
example : (Vessel.mk false false true 48).sanitary = true := by decide

/-- Every unexcused sanitary vessel is a sanitary vessel. -/
theorem unexcused_le_sanitary (pl : Bool) (ms : List Moored) :
    unexcusedSanitary pl ms ≤ sanitaryCount ms := by
  induction ms with
  | nil => simp [unexcusedSanitary, sanitaryCount]
  | cons m ms ih =>
    simp only [unexcusedSanitary, sanitaryCount, List.filter_cons] at *
    by_cases hs : m.vessel.sanitary = true <;> by_cases he : m.excused pl = true <;>
      simp [hs, he] <;> omega

/-- On the actual-use reading of "commercial pier", § 23-94 can never be broken:
three unexcused sanitary vessels make the pier commercial. -/
theorem two_vessel_rule_vacuous_on_use_reading (forMoney pl : Bool) (ms : List Moored) :
    twoVesselOffense (commercialByUse forMoney ms) pl ms = false := by
  unfold twoVesselOffense commercialByUse
  have h := unexcused_le_sanitary pl ms
  have he : sanitaryCount ms = (ms.filter fun m => m.vessel.requiresLicense).length := rfl
  cases forMoney <;> simp
  omega

/-- A houseboat with a toilet, licensed, moored 10 days without a receipt. -/
def houseboat : Moored :=
  { vessel := ⟨true, false, false, 0⟩, licensed := true, days := 10, dockageReceipt := false }

/-- On the designated-use reading (a private pier laid out for two), three such
houseboats break § 23-94. -/
theorem two_vessel_rule_bites_on_design_reading :
    twoVesselOffense (commercialByDesign false 2) true [houseboat, houseboat, houseboat] = true ∧
    commercialByUse false [houseboat, houseboat, houseboat] = true := by decide

/-- The visitors' exception: a third licensed vessel staying three days is excused;
a fourth day is not, unless it shows a dockage receipt (to 15 days). -/
example : twoVesselOffense false true
    [houseboat, houseboat, { houseboat with days := 3 }] = false := by decide
example : twoVesselOffense false true
    [houseboat, houseboat, { houseboat with days := 4 }] = true := by decide
example : twoVesselOffense false true
    [houseboat, houseboat, { houseboat with days := 15, dockageReceipt := true }] = false := by
  decide
example : twoVesselOffense false true
    [houseboat, houseboat, { houseboat with days := 16, dockageReceipt := true }] = true := by
  decide

/-- A license for 2027, applied for on November 1, 2026 (after September 1 of the
preceding year, so in time) and issued that month: under § 23-180(g) it is
valid only in 2026, the year before its own, while the term sections make it
valid for 2027. -/
theorem license_expires_before_its_year :
    let l : License := ⟨2027, 2026⟩
    fileableFor 2027 (2026, 11, 1) = true ∧
    validByTerm l 2027 = true ∧
    validBy180g l 2027 = false ∧ validBy180g l 2026 = true := by
  decide

/-- Filed on September 1 itself is too early ("after September 1"). -/
example : fileableFor 2027 (2026, 9, 1) = false := by decide
example : fileableFor 2027 (2026, 9, 2) = true := by decide

/-- When the license is issued in the year it is for, the two agree. -/
theorem same_year_agrees (y n : Nat) : validByTerm ⟨y, y⟩ n = validBy180g ⟨y, y⟩ n := by
  rfl

/-- The $4,000 offenses have no floor; every other Article II offense has $100. -/
theorem specific_penalty_has_no_floor :
    fineRange ⟨36, false⟩ = (0, dollars 4_000) ∧ fineRange ⟨39, false⟩ = (0, dollars 4_000) ∧
    fineRange ⟨38, true⟩ = (0, dollars 4_000) ∧ fineRange ⟨38, false⟩ = (dollars 100, dollars 2_000) ∧
    fineRange ⟨33, false⟩ = (dollars 100, dollars 2_000) := by decide

/-- § 23-39(d) reaches the (c) spill-plan duty. It is not dumping refuse; as
public health and sanitation the state cap is $2,000, half the city's $4,000. -/
theorem spill_plan_fine_passes_state_cap :
    spillPlanOffense 500 true true false = true ∧
    (fineRange ⟨39, false⟩).2 = dollars 4_000 ∧ stateCap .publicHealthSanitation = dollars 2_000 ∧
    stateCap .publicHealthSanitation < (fineRange ⟨39, false⟩).2 := by decide

/-- Every § 23-16 range sits within the $2,000 public health cap, the § 23-16(b)
finding for Articles II and III, and $500 elsewhere. -/
theorem general_fines_within_state_caps (n : Nat) (a : Bool)
    (h : specificPenalty ⟨n, a⟩ = none) :
    (fineRange ⟨n, a⟩).2 ≤ stateCap .publicHealthSanitation ∧
    (articleOf n ≠ some .II → articleOf n ≠ some .III →
      (fineRange ⟨n, a⟩).2 ≤ stateCap .ordinary) := by
  simp only [fineRange, h]
  constructor
  · split <;> decide
  · intro h2 h3; split <;> simp_all [stateCap]

/-- Knowledge is required in Articles II and III, not in Articles I and IV to VII:
swimming near a ramp (§ 23-13) versus an outhouse near the lake (§ 23-33). -/
theorem knowledge_by_article :
    offenseNeedsKnowledge ⟨13, false⟩ = false ∧ offenseNeedsKnowledge ⟨33, false⟩ = true ∧
    offenseNeedsKnowledge ⟨56, false⟩ = true ∧ offenseNeedsKnowledge ⟨152, false⟩ = false := by decide

/-- A dredging permit left unrenewed while work goes on for ten days: ten
offenses, up to $20,000. -/
example : maxFineForDays ⟨56, false⟩ 10 = dollars 20_000 := by decide

/-- Dumping waste for three days: up to $12,000, at the LG § 54.001 dumping cap
each day. -/
example : maxFineForDays ⟨36, false⟩ 3 = 3 * stateCap .dumpingRefuse := by decide

/-- "Dredge" depends on the unstated pool elevation: removing material at 44.7
feet (in tenths, 447) is dredging if the pool is the 45-foot normal level and
not if it is the 44½-foot spillway elevation. -/
theorem dredge_depends_on_pool :
    isDredging (normalWaterLevelFt * 10) 447 = true ∧
    isDredging spillwayElevationTenthsFt 447 = false ∧
    spillwayElevationTenthsFt < normalWaterLevelFt * 10 := by decide

/-- Below the spillway elevation, at 44.2 feet, removal is dredging on either. -/
example : isDredging spillwayElevationTenthsFt 442 = true := by decide

/-- A well 1,200 feet from the water's edge but at 47 feet of elevation is
barred; one at 48 feet is not; outside the control area neither rule applies. -/
example : wellProhibited true 1200 47 = true := by decide
example : wellProhibited true 1200 48 = false := by decide
example : wellProhibited false 10 0 = false := by decide
/-- A monitor well is not a "well" (§ 23-1), even at the water's edge. -/
example : wellProhibited true 10 50 = true ∧ wellProhibited true 10 50 true = false := by decide

/-- The 48-foot floor for wells is 3 feet above the normal water level. -/
theorem well_floor_above_water : normalWaterLevelFt + 3 = 48 := rfl

/-- §§ 23-160 and 23-161 share one threshold: an unattended vessel at 72 hours is
neither moored too long nor abandoned (at anchorage); at 73 hours, both. -/
theorem seventy_two_hours :
    openWaterOffense true false 72 = false ∧ abandoned true true false false 72 = false ∧
    openWaterOffense true false 73 = true ∧ abandoned true true false false 73 = true ∧
    openWaterOffense true true 1000 = false := by
  decide

/-- The gangplank clause is in § 23-160 only: a gangplank takes a vessel out of
"open water", while § 23-161(a) turns on being "at anchorage", with no gangplank
clause. Whether a vessel tied by gangplank is "at anchorage" is not decided here;
one that is, unattended for 100 hours, is abandoned. -/
theorem gangplank_only_in_160 :
    openWaterOffense true true 100 = false ∧ abandoned true true false false 100 = true := by decide

/-- A sound vessel not at anchorage (stored out of the water) is not abandoned by
time alone. -/
example : abandoned true false false false 100 = false := by decide

/-- Repairs ordered by a notice received on day 10 must be done by day 40. -/
example : repairLate 10 40 = false ∧ repairLate 10 41 = true := by decide

/-- A boat ramp with a construction permit alone may not be built; a jetty never. -/
example : mayBuild .boatRamp ⟨true, false, false, false⟩ = false := by decide
example : mayBuild .boatRamp ⟨true, true, true, true⟩ = true := by decide
theorem jetty_never (p : Papers) : mayBuild .jetty p = false := rfl

/-- The skier rule: a 4-by-4-inch mirror or a 13-year-old observer suffices, a
12-year-old does not. -/
example : towEquipped 4 4 true true none = true ∧ towEquipped 3 6 true true (some 13) = true ∧
    towEquipped 3 6 true true (some 12) = false := by decide
/-- A big enough mirror lying loose, or giving no full view, does not count. -/
example : towEquipped 6 6 false false none = false ∧ towEquipped 6 6 true false none = false ∧
    towOffense 6 6 false false none (hm 20 15) (hm 6 40) (hm 12 0) 500 false = true := by decide

/-- The state's mirror rule (Parks and Wildlife Code § 31.071): the same mirror
and mounting; (b) excuses "water ski tournaments, competitions, or exhibitions",
which the city does not, and a vessel that, "in addition to its operator, has on
board a person 13 years of age or older observing", where the city says neither
that the observer is on board nor that the observer is not the operator. -/
def stateTowEquipped (mirrorH mirrorW : Nat) (mountedFirmly fullRearView : Bool)
    (observerAge : Option Nat) (observerOnBoard tournament : Bool)
    (observerIsOperator : Bool := false) : Bool :=
  towEquipped mirrorH mirrorW mountedFirmly fullRearView
    (if observerOnBoard && !observerIsOperator then observerAge else none) || tournament

theorem city_mirror_stricter_for_tournaments :
    stateTowEquipped 0 0 false false none false true = true ∧
    towEquipped 0 0 false false none = false := by decide

/-- An observer watching from a dock satisfies the city's words but not the
state's. -/
theorem state_observer_must_be_on_board :
    towEquipped 0 0 false false (some 14) = true ∧
    stateTowEquipped 0 0 false false (some 14) false false = false := by decide

/-- The operator cannot be the state's observer. -/
example : stateTowEquipped 0 0 false false (some 30) true false true = false ∧
    stateTowEquipped 0 0 false false (some 30) true false = true := by decide

/-- Sunset 8:15 p.m. (1215), sunrise 6:40 a.m. (400): towing at 8:44 p.m. is
lawful, at 8:45 p.m. it is not; at 6:09 a.m. it is not, at 6:11 a.m. it is. -/
example : darkTowWindow (hm 20 15) (hm 6 40) (hm 20 44) = false ∧
    darkTowWindow (hm 20 15) (hm 6 40) (hm 20 45) = true ∧
    darkTowWindow (hm 20 15) (hm 6 40) (hm 6 9) = true ∧
    darkTowWindow (hm 20 15) (hm 6 40) (hm 6 11) = false := by decide

/-- Skiing exactly 200 feet from a pier is lawful; 199 is not. -/
example : skiTooClose 200 = false ∧ skiTooClose 199 = true := by decide

/-- An event application 15 days ahead is timely; 14 is not. -/
example : eventApplicationTimely 1 16 = true ∧ eventApplicationTimely 2 16 = false := by decide

/-- A boat collision with $1,000 of damage and no injury must be reported to the
city, not to the state; the city's threshold is lower. -/
theorem city_report_reaches_further :
    cityReportRequired false false (dollars 1_000) = true ∧
    stateReportRequired false false (dollars 1_000) = false := by
  decide

/-- Whatever the state requires a report for, the city does too (an injury
beyond first aid is an injury). -/
theorem state_report_implies_city (d i : Bool) (n : Cents) (h : stateReportRequired d i n = true) :
    cityReportRequired d i n = true := by
  cases d <;> cases i <;> simp_all [stateReportRequired, cityReportRequired, dollars]
  have h' := of_decide_eq_true h
  simp only [Cents] at *
  exact decide_eq_true (by omega)

/-- § 23-198's 80 dB on the lake is above the § 30-5 limits (65, 58 and 68 dB(A))
and the § 30-9 permit limit of 75, but below the 85 dB(A) up to which
§ 30-16(5), (7) defend daytime construction and power tools. At the lake's
boundary Chapter 30 "should" govern, which is not a command. -/
theorem lake_noise_above_shore_limits :
    68 < 80 ∧ 75 < 80 ∧ 80 < 85 ∧ boatNoiseOffense 80 100 false false = false ∧
    boatNoiseOffense 81 100 false false = true ∧ boatNoiseOffense 90 101 false false = false := by
  decide

/-- A variance can never rest on economic hardship alone, nor depart from a
state-law requirement. -/
theorem variance_limits (a b c d e : Bool) :
    varianceAllowed a b c d e false true = false ∧ varianceAllowed true b c d e false false = false := by
  cases a <;> cases b <;> cases c <;> cases d <;> cases e <;> decide

/-- A permit holder whose required insurance lapses holds no permit. -/
example : permitInForce true true false = false := by decide

/-- Plans are kept through the 90th day and may go after it. -/
example : mayDiscardPlans 100 190 = false ∧ mayDiscardPlans 100 191 = true := by decide

/-- A tag is proper only with its own inscription. -/
example : Tag.proper .pier ⟨true, "City of Houston Pier License", some 2026, some 17⟩ = true ∧
    Tag.proper .vessel ⟨true, "City of Houston Pier License", some 2026, some 17⟩ = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def section23_18 : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 23-6(e), 23-7(d): the defense for a person 'authorized by \
    section 23-18', a reserved section. Is it read as § 23-9 (persons authorized to enforce \
    the chapter), or as empty?"
  assumed := "Empty, as written (`authorizedBy23_18`); only a person designated by the \
    director and on official business has the defense."

def commercialPierUse : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 23-1: is a pier 'to be used for the mooring of more than two \
    vessels that require licenses' judged by actual use, which empties § 23-94, or by its \
    designed or licensed use?"
  assumed := "Both readings are modelled (`commercialByUse`, `commercialByDesign`); neither \
    is taken as the law."

def licenseTerm : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 23-98, 23-148, 23-155 and 23-180(g): does a license issued in \
    the year before the year applied for expire at the end of the year of issue, or run for \
    the calendar year applied for?"
  assumed := "The term sections are 'otherwise stated' under § 23-180(g): the license runs \
    for the year applied for (`validByTerm`)."

def fourThousandCap : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 23-36, 23-38(a), 23-39: are these rules ones that 'govern the \
    dumping of refuse' under Local Government Code § 54.001(b)(2), so that $4,000 is within \
    the cap, including for the § 23-39(c) spill-plan duty?"
  assumed := "Disposal of waste is dumping of refuse; the § 23-39(c) duty is not \
    (`spill_plan_fine_passes_state_cap`)."

def collisionIdentifyDanger : OpenQuestion where
  sections := [(.PW, "31.104")]
  question := "Houston Code § 23-205(a): does 'so far as is possible without serious \
    danger' qualify the duty to give name, address and vessel identification in writing, \
    or only the duty to render assistance?"
  assumed := "Both duties (`identifyViolation`); Parks and Wildlife Code § 31.104 limits \
    the words to assistance."

theorem section23_18_settled : Settled section23_18 := sorry
theorem commercialPierUse_settled : Settled commercialPierUse := sorry
theorem licenseTerm_settled : Settled licenseTerm := sorry
theorem fourThousandCap_settled : Settled fourThousandCap := sorry
theorem collisionIdentifyDanger_settled : Settled collisionIdentifyDanger := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch23LakeHouston
