import TxLaw.Rules.Core
import TxLaw.Rules.CR.BailArrestAndSearchWarrants

/-!
# Transportation Code §§ 524.041, 543.001, 545.051, 545.058, 545.420, 546.001, 724.061

Appeal from a license suspension, arrest without warrant for a traffic offense,
driving on the right side, driving on an improved shoulder, racing, what an
emergency vehicle may do, and evidence of a refused specimen. From the official
text as downloaded (current through the 89th Legislature, 2025).

**What turns on the words.**
* § 545.051(a)(1) lifts the duty to keep right for a driver who is passing;
  § 545.051(c) has no passing exception (`passing_on_four_lanes`).
* § 545.051(b)(2) excuses a slow driver preparing to turn left "at an
  intersection or into a private road or driveway"; an alley is none of these
  (§ 541.303(a)), though (c)(3) names it (`alley_turn`).
* § 545.058(a) asks that shoulder driving be "necessary"; (b), for the left
  shoulder, does not (`left_shoulder_needs_no_necessity`).
* § 546.001(3) lets an emergency vehicle speed only while not endangering life or
  property; § 545.365(a)(1) lifts the speed regulation with no such words
  (`speeding_two_answers`).

**Modelled.** § 524.041(a)–(e), with when the decision is final (§§ 524.035(e),
724.041(g)) and refusal appeals (§ 724.047). § 543.001, with the limits of
Code Crim. Proc. art. 14.03(d) and (g) on an officer outside his jurisdiction
(taken from `CR.BailArrestAndSearchWarrants`). § 545.051(a)–(c). § 545.058(a)–(c),
with "slow-moving vehicle" (§ 547.001(7)). § 545.420(a), (b), (d)–(i); (c) is
blank. "Authorized emergency vehicle" (§ 541.201(1)) and §§ 546.001–546.005,
with § 545.365(a). § 724.061.

**Versions.** A day of offense here is the day of its first element, since the
transition clauses leave to former law an offense any element of which came
earlier. § 545.058(c)(4), slow-moving vehicles, is for offenses on
or after September 1, 2019 (H.B. 2837, §§ 2, 8); the same act limited the
§ 546.002(b) condition to § 546.001(2)–(4), and before that day it reached (1)
too (the list of situations is the current one for both). The § 546.002(a) officers
are dated: (1)–(4) alone, then (8) and (22) from June 17, 2005 (S.B. 866), (12)
from June 14, 2013 (S.B. 545) and (17)(B) from September 1, 2023 (H.B. 64). The
2003 amendment (ch. 66) was not read, so no answer is given before May 16, 2003.
§ 545.420(i), impoundment, is modelled in three steps: none before September
1, 2009 (H.B. 548); then only for racing that results in an accident with property
damage or injury; and from June 2, 2023 (H.B. 2899) for any § 545.420(a) offense
and for Penal Code § 42.03(d) or (e). A vehicle seized as evidence is outside the
duty: it "may" go where the officer designates. H.B. 2190, § 36 (2023), also rewrote (i),
keeping the dropped sentence; the published text does not have it
(`CaseLaw.impoundCollisionSentence`). § 545.420(a)–(h) is the text for offenses
on or after September 1, 2003; earlier text is not modelled. § 541.201(1) is the
current list only.

**Not modelled.** The stay and the record review on appeal (§§ 524.042–524.044)
and the standard of review; what follows an arrest (§§ 543.002–543.005, art.
14.06); the fine for §§ 545.051 and 545.058 (§ 542.401); where the subtitle
applies (§§ 542.001–542.004); what signal equipment meets §§ 547.305 and
547.702; municipal ordinances themselves; tort immunity; other rules of
evidence that could exclude a refusal; constitutional limits. Whether a hazard
is immediate, a maneuver safe or necessary, a person "found committing", and the
like are findings. This is a reading aid, not legal advice.
-/

namespace TxLaw.Rules.TN.RoadRulesArrestAndLicenseAppeals

open TxLaw.Rules

/-! ## § 524.041: appeal from the administrative hearing -/

/-- Which chapter the hearing was under. § 724.047: "Chapter 524 governs an
appeal from an action of the department, following an administrative hearing
under this chapter". -/
inductive Proceeding where
  /-- Chapter 524: the specimen was analyzed. -/
  | analysis524
  /-- Chapter 724: the specimen was refused. -/
  | refusal724
  deriving DecidableEq, Repr

/-- What the administrative law judge's decision left in place. -/
inductive Outcome where
  | suspensionSustained
  /-- An order denying a license, left in place. -/
  | denialSustained
  | notSustained
  deriving DecidableEq, Repr

inductive Appellant where
  | person
  | department
  deriving DecidableEq, Repr

inductive Issue where
  | law
  | fact
  deriving DecidableEq, Repr

/-- (a): "A person whose driver's license suspension is sustained may appeal";
§ 724.047 carries Chapter 524 to an action "suspending or denying the issuance of
a license". **A choice:** for a Chapter 524 hearing only a sustained suspension
is appealable under these words (`CaseLaw.denialUnder524`). -/
def s041aPerson : Proceeding → Outcome → Bool
  | _, .suspensionSustained => true
  | .refusal724, .denialSustained => true
  | .analysis524, .denialSustained => false
  | _, .notSustained => false

/-- (d): "The department's right to appeal is limited to issues of law." **A
choice:** (d) is read to give the department an appeal to the court from a
decision that did not sustain, on issues of law only
(`CaseLaw.departmentAppealFromDecision`). -/
def mayAppeal (who : Appellant) (p : Proceeding) (o : Outcome) (i : Issue) : Bool :=
  match who with
  | .person => s041aPerson p o
  | .department => o == .notSustained && i == .law

/-- § 524.035(e): "The decision of the administrative law judge is final when
issued and signed." § 724.041(g) applies it to a refusal hearing. Both acts are
needed, so it is the later day. -/
def finalDay (issued signed : Day) : Day := issued.later signed

/-- (a): "not later than the 30th day after the date the administrative law
judge's decision is final". The day of finality is excluded, and a last day on a
weekend or legal holiday is extended (Gov't Code § 311.014(a), (b), by § 1.002). -/
def filingDeadline (holiday : Holidays) (final : Day) : Day :=
  (final.plus 30).rollPast (fun d => !isBusinessDay holiday d)

def timely (holiday : Holidays) (final filed : Day) : Bool := filed ≤ filingDeadline holiday final

/-- (a): "immediately appealable without the requirement of a motion for
rehearing". -/
def motionForRehearingRequired : Bool := false

inductive Forum where
  | countyCourtAtLaw
  | countyCourt
  | districtCourt
  deriving DecidableEq, Repr

/-- (b): "a county court at law in the county in which the person was arrested
or, if there is not a county court at law in the county, in the county court". -/
def filingForum (countyHasCourtAtLaw : Bool) : Forum :=
  if countyHasCourtAtLaw then .countyCourtAtLaw else .countyCourt

/-- (b): filed in the right court of the county of arrest. -/
def properlyFiled (arrestCounty filedCounty : String) (hasCourtAtLaw : Bool) (f : Forum) : Bool :=
  filedCounty == arrestCounty && f == filingForum hasCourtAtLaw

/-- "on the motion of either party or of the judge". (b) -/
inductive Movant where
  | party
  | judge
  deriving DecidableEq, Repr

/-- (b): "If the county judge is not a licensed attorney, the county judge shall
transfer the case to a district court for the county on the motion of either
party or of the judge." The county judge sits in the county court. -/
def mustTransfer (f : Forum) (countyJudgeLicensed : Bool) (motion : Option Movant) : Bool :=
  f == .countyCourt && !countyJudgeLicensed && motion.isSome

/-- A copy of the petition sent to one agency. (c) -/
structure Copy where
  /-- "by certified mail". -/
  certifiedMail : Bool := true
  /-- "at each agency's headquarters in Austin". -/
  toAustinHeadquarters : Bool := true
  /-- "certified by the clerk of the court in which the petition is filed". -/
  certifiedByThatClerk : Bool := true
  deriving DecidableEq, Repr

def Copy.good (c : Copy) : Bool := c.certifiedMail && c.toAustinHeadquarters && c.certifiedByThatClerk

/-- (c): a copy "to the department and to the State Office of Administrative
Hearings". `none`: no copy was sent to that agency. -/
def copiesSent (department soah : Option Copy) : Bool :=
  department.any Copy.good && soah.any Copy.good

inductive Representative where
  | districtAttorney
  | countyAttorney
  | other
  deriving DecidableEq, Repr

/-- (e): "A district or county attorney may represent the department in an
appeal." Whether (e) authorizes the lawyer; it says nothing against others. -/
def s041eAuthorizes : Representative → Bool
  | .districtAttorney | .countyAttorney => true
  | .other => false

#guard s041aPerson .analysis524 .suspensionSustained && s041aPerson .refusal724 .denialSustained
#guard !s041aPerson .analysis524 .denialSustained && !s041aPerson .refusal724 .notSustained
#guard mayAppeal .department .analysis524 .notSustained .law
#guard !mayAppeal .department .analysis524 .notSustained .fact
#guard mayAppeal .person .refusal724 .suspensionSustained .fact
#guard finalDay (date 2027 3 1) (date 2027 3 2) == date 2027 3 2
-- Final Monday 1 March 2027: the 30th day is Wednesday 31 March.
#guard filingDeadline noHolidays (date 2027 3 1) == date 2027 3 31
-- Final Thursday 4 March: the 30th day is Saturday 3 April, so Monday the 5th.
#guard filingDeadline noHolidays (date 2027 3 4) == date 2027 4 5
#guard timely noHolidays (date 2027 3 1) (date 2027 3 31) && !timely noHolidays (date 2027 3 1) (date 2027 4 1)
#guard !motionForRehearingRequired
#guard filingForum true == .countyCourtAtLaw && filingForum false == .countyCourt
#guard properlyFiled "Bell" "Bell" false .countyCourt && !properlyFiled "Bell" "Travis" false .countyCourt
#guard !properlyFiled "Bell" "Bell" true .countyCourt
#guard mustTransfer .countyCourt false (some .judge) && !mustTransfer .countyCourt false none
#guard !mustTransfer .countyCourt true (some .party) && !mustTransfer .countyCourtAtLaw false (some .party)
#guard copiesSent (some {}) (some {}) && !copiesSent (some {}) none
#guard !copiesSent (some {}) (some { certifiedMail := false })
#guard s041eAuthorizes .countyAttorney && !s041eAuthorizes .other

/-! ## § 543.001: arrest without warrant -/

abbrev Officer := CR.BailArrestAndSearchWarrants.Officer
abbrev Witnessed := CR.BailArrestAndSearchWarrants.Witnessed

/-- What § 543.001 asks, and what art. 14.03 asks when the officer is away. -/
structure Violation where
  /-- The chapter of the Transportation Code violated; `none` for a violation of
  some other law. -/
  chapter : Option Nat
  /-- The person was "found committing" it. -/
  foundCommitting : Bool := true
  grade : Grade := .classC
  breachOfPeace : Bool := false
  county : String := ""
  /-- The counties of the municipality that employs the officer. -/
  employerCounties : List String := []
  deriving DecidableEq, Repr

/-- "a violation of this subtitle": Title 7, Subtitle C, Rules of the Road,
which is chapters 541 through 600. -/
def inSubtitleC : Option Nat → Bool
  | some ch => 541 ≤ ch && ch ≤ 600
  | none => false

/-- "a person found committing a violation of this subtitle". -/
def s543_001 (v : Violation) : Bool := v.foundCommitting && inSubtitleC v.chapter

/-- The same facts as art. 14.03(d) and (g) ask for them. -/
def witnessedOf (v : Violation) : Witnessed :=
  { inPresenceOrView := v.foundCommitting, grade := v.grade, breachOfPeace := v.breachOfPeace,
    trafficSubtitleC := inSubtitleC v.chapter, county := v.county,
    employerCounties := v.employerCounties }

/-- "Any peace officer may arrest without warrant". `none`: not a peace officer,
to whom the section gives nothing. **A choice:** it adds nothing to an officer
outside his jurisdiction, for whom art. 14.03(d) and (g) govern
(`CaseLaw.outsideJurisdiction`). -/
def trafficArrest (officer : Option Officer) (v : Violation) : Bool :=
  match officer with
  | none => false
  | some o => s543_001 v &&
      (o.inJurisdiction || CR.BailArrestAndSearchWarrants.outsideArrest o (witnessedOf v))

def speedingViolation : Violation :=
  { chapter := some 545, county := "Gregg", employerCounties := ["Smith"] }

#guard s543_001 speedingViolation && !s543_001 { speedingViolation with foundCommitting := false }
#guard !s543_001 { chapter := some 521 } && !s543_001 { chapter := some 601 } && !s543_001 { chapter := none }
#guard trafficArrest (some {}) speedingViolation && !trafficArrest none speedingViolation
-- A city officer outside the city's counties may not; inside them he may.
#guard !trafficArrest (some { inJurisdiction := false }) speedingViolation
#guard trafficArrest (some { inJurisdiction := false }) { speedingViolation with county := "Smith" }
-- A sheriff outside his county may not arrest for a Class C traffic violation.
#guard !trafficArrest (some { kind := .sheriff, inJurisdiction := false }) speedingViolation
-- But a racing death is a felony, and art. 14.03(d) reaches felonies.
#guard trafficArrest (some { kind := .sheriff, inJurisdiction := false })
  { speedingViolation with grade := .second }

/-! ## § 545.051: driving on the right side -/

/-- A vehicle that (a)(2) may require yielding to. -/
structure Oncoming where
  /-- "is moving in the proper direction on the unobstructed portion". (a)(2)(A) -/
  properDirectionOnUnobstructed : Bool
  /-- "is an immediate hazard". (a)(2)(B) -/
  immediateHazard : Bool
  /-- The operator yielded the right-of-way to it. -/
  yieldedTo : Bool
  deriving DecidableEq, Repr

/-- Where a left turn goes. -/
inductive TurnInto where
  /-- An intersection, which § 541.303(a) says is not the junction of an alley. -/
  | intersection
  | privateRoad
  | driveway
  | alley
  | elsewhere
  deriving DecidableEq, Repr

/-- The facts for (a) and (c). -/
structure Driving where
  /-- "a roadway of sufficient width". (a) -/
  sufficientWidth : Bool := true
  /-- Left of the center of the roadway, so not on its right half. **A choice:**
  "the center of the roadway" in (a) and "the center line" in (c) are one line
  (`CaseLaw.centerAndCenterLine`). -/
  leftOfCenter : Bool := false
  /-- "passing another vehicle". (a)(1) -/
  passing : Bool := false
  /-- "an obstruction necessitates moving the vehicle left of the center". (a)(2) -/
  obstructionNecessitates : Bool := false
  others : List Oncoming := []
  /-- "a roadway divided into three marked lanes for traffic". (a)(3) -/
  threeMarkedLanes : Bool := false
  /-- "a roadway restricted to one-way traffic". (a)(4) -/
  oneWay : Bool := false
  /-- "lanes for moving vehicles". (c) -/
  lanes : Nat := 2
  /-- In a lane that an official traffic-control device designates, left of the
  center, for a vehicle not otherwise permitted to use it. (c)(1) -/
  designatedLeftLane : Bool := false
  /-- Crossing the center line to turn left "into or out of" this. (c)(3) -/
  crossingToTurn : Option TurnInto := none
  deriving DecidableEq, Repr

/-- (a)(2): the obstruction, and yielding to each vehicle that is both (A) and
(B). With no such vehicle there is no one to yield to. -/
def s051a2 (d : Driving) : Bool :=
  d.obstructionNecessitates &&
    d.others.all (fun v => !(v.properDirectionOnUnobstructed && v.immediateHazard) || v.yieldedTo)

/-- (a)(1)–(4). -/
def exceptedFromA (d : Driving) : Bool := d.passing || s051a2 d || d.threeMarkedLanes || d.oneWay

/-- (a): "shall drive on the right half of the roadway, unless". -/
def violates051a (d : Driving) : Bool := d.sufficientWidth && d.leftOfCenter && !exceptedFromA d

/-- (b): the slow vehicle. -/
structure SlowDriving where
  /-- Miles per hour. -/
  speed : Nat
  /-- "the normal speed of other vehicles at the time and place under the
  existing conditions". -/
  normalSpeed : Nat
  /-- "in the right-hand lane available for vehicles". -/
  inRightLane : Bool := false
  /-- "as close as practicable to the right-hand curb or edge". -/
  closeToRightEdge : Bool := false
  passing : Bool := false
  preparingLeftTurn : Option TurnInto := none
  deriving DecidableEq, Repr

/-- (b)(2): "preparing for a left turn at an intersection or into a private road
or driveway". -/
def s051b2 : Option TurnInto → Bool
  | some .intersection | some .privateRoad | some .driveway => true
  | _ => false

/-- (b): "moving more slowly than the normal speed". -/
def violates051b (s : SlowDriving) : Bool :=
  s.speed < s.normalSpeed && !(s.inRightLane || s.closeToRightEdge) && !s.passing &&
    !s051b2 s.preparingLeftTurn

/-- (c)(3): "in crossing the center line to make a left turn into or out of an
alley, private road, or driveway". -/
def s051c3 : Option TurnInto → Bool
  | some .alley | some .privateRoad | some .driveway => true
  | _ => false

/-- (c): on a two-way roadway "having four or more lanes for moving vehicles",
"may not drive left of the center line of the roadway except" (1)–(3). -/
def violates051c (d : Driving) : Bool :=
  4 ≤ d.lanes && !d.oneWay && d.leftOfCenter &&
    !(d.designatedLeftLane || s051a2 d || s051c3 d.crossingToTurn)

def blocked : Driving :=
  { leftOfCenter := true, obstructionNecessitates := true,
    others := [{ properDirectionOnUnobstructed := true, immediateHazard := true, yieldedTo := true }] }

#guard violates051a { leftOfCenter := true }
#guard !violates051a { leftOfCenter := true, sufficientWidth := false }
#guard !violates051a { leftOfCenter := true, passing := true }
#guard !violates051a { leftOfCenter := true, threeMarkedLanes := true }
#guard !violates051a { leftOfCenter := true, oneWay := true }
#guard !violates051a blocked
#guard violates051a { blocked with
  others := [{ properDirectionOnUnobstructed := true, immediateHazard := true, yieldedTo := false }] }
-- Not an immediate hazard: no yielding is asked.
#guard !violates051a { blocked with
  others := [{ properDirectionOnUnobstructed := true, immediateHazard := false, yieldedTo := false }] }
#guard violates051b { speed := 40, normalSpeed := 60 }
#guard !violates051b { speed := 60, normalSpeed := 60 }
#guard !violates051b { speed := 40, normalSpeed := 60, closeToRightEdge := true }
#guard !violates051b { speed := 40, normalSpeed := 60, preparingLeftTurn := some .driveway }
#guard violates051c { leftOfCenter := true, lanes := 4 } && !violates051c { leftOfCenter := true, lanes := 3 }
#guard !violates051c { leftOfCenter := true, lanes := 4, oneWay := true }
#guard !violates051c { leftOfCenter := true, lanes := 4, designatedLeftLane := true }
#guard !violates051c { leftOfCenter := true, lanes := 4, crossingToTurn := some .alley }

/-! ## § 541.201(1): "authorized emergency vehicle" -/

/-- (A)–(K), with what each asks. -/
inductive Vehicle where
  /-- (A) "a fire department or police vehicle". -/
  | fireOrPolice
  /-- (B) an ambulance operated by a person licensed by the Department of State
  Health Services. -/
  | ambulance (licensed : Bool)
  /-- (C)(i)–(ii). -/
  | emergencyMedical (underProviderLicense underDistrictContract : Bool)
  /-- (D) designated or authorized by a municipality's governing body. -/
  | municipalOrUtility (designated : Bool)
  /-- (E) designated or authorized by the commissioners court. -/
  | countyEmergencyManagement (designated : Bool)
  /-- (F) designated by the department under § 546.0065. -/
  | stateDesignated (designated : Bool)
  /-- (G) a volunteer firefighter's or certified EMS person's private vehicle,
  "when responding to a fire alarm or medical emergency". -/
  | volunteerPrivate (respondingToFireOrMedical : Bool)
  /-- (H) industrial, "when responding to an emergency, but only if" operated to
  the 1989 criteria. -/
  | industrial (respondingToEmergency meetsCriteria : Bool)
  /-- (I) blood or tissue bank, "when making emergency deliveries". -/
  | bloodOrTissueBank (accredited emergencyDelivery : Bool)
  /-- (J) federal, "used for law enforcement purposes". -/
  | federalLawEnforcement
  /-- (K) county emergency management division, private vehicle, designated. -/
  | countyDivisionPrivate (population : Nat) (designated : Bool)
  | other
  deriving DecidableEq, Repr

def authorizedEmergency : Vehicle → Bool
  | .fireOrPolice | .federalLawEnforcement => true
  | .ambulance l => l
  | .emergencyMedical l c => l && c
  | .municipalOrUtility d | .countyEmergencyManagement d | .stateDesignated d => d
  | .volunteerPrivate r => r
  | .industrial r c => r && c
  | .bloodOrTissueBank a d => a && d
  -- "a population of more than 52,600 and less than 55,000"
  | .countyDivisionPrivate p d => 52_600 < p && p < 55_000 && d
  | .other => false

#guard authorizedEmergency .fireOrPolice && !authorizedEmergency (.emergencyMedical true false)
#guard !authorizedEmergency (.volunteerPrivate false)
#guard authorizedEmergency (.countyDivisionPrivate 52_601 true)
#guard !authorizedEmergency (.countyDivisionPrivate 52_600 true)
#guard !authorizedEmergency (.countyDivisionPrivate 55_000 true)

/-! ## § 545.058: driving on an improved shoulder -/

/-- Where the wheels went relative to the line at the edge of the roadway. -/
inductive Contact where
  | none
  /-- A momentary touch of the line, with no crossing. -/
  | momentaryTouch
  /-- Onto the paved shoulder, across the line. -/
  | crossed
  deriving DecidableEq, Repr

/-- "drive on an improved shoulder" (paved, § 541.302(6)). A momentary touch of
the line is not enough (`CaseLaw.touchingTheLine_ruling`). -/
def drivesOnShoulder : Contact → Bool
  | .crossed => true
  | _ => false

/-- The vehicle passed, for (a)(4). -/
inductive Passed where
  | slowingOnMain
  | stoppedOnMain
  | disabled
  | preparingLeftTurn
  /-- None of the above. -/
  | movingNormally
  deriving DecidableEq, Repr

/-- (a)(1)–(7): why the operator is on the right-hand shoulder. -/
inductive RightPurpose where
  | stopStandPark                  -- (1)
  | accelerateBeforeEntering       -- (2)
  | decelerateBeforeRightTurn      -- (3)
  | pass (v : Passed)              -- (4)
  | letFasterVehiclePass           -- (5)
  | trafficControlDevice           -- (6), "as permitted or required"
  | avoidCollision                 -- (7)
  | other
  deriving DecidableEq, Repr

/-- (a)(4): "to pass another vehicle that is slowing or stopped on the main
traveled portion of the highway, disabled, or preparing to make a left turn".
**A choice:** "on the main traveled portion" goes with "slowing or stopped" only
(`CaseLaw.disabledOffTheMainLanes`). -/
def listedRight : RightPurpose → Bool
  | .pass .movingNormally => false
  | .other => false
  | _ => true

structure RightShoulderUse where
  /-- "if that operation is necessary". -/
  necessary : Bool := true
  /-- "and may be done safely". -/
  safe : Bool := true
  purpose : RightPurpose
  deriving DecidableEq, Repr

/-- (a): "may drive on an improved shoulder to the right ... but only". -/
def s058a (u : RightShoulderUse) : Bool := u.necessary && u.safe && listedRight u.purpose

/-- (b)(1)–(3). -/
inductive LeftPurpose where
  /-- (1): to slow or stop, when "the vehicle is disabled" and "traffic or other
  circumstances prohibit the safe movement" to the right-hand shoulder. -/
  | slowOrStop (disabled rightShoulderProhibited : Bool)
  | trafficControlDevice
  | avoidCollision
  | other
  deriving DecidableEq, Repr

def listedLeft : LeftPurpose → Bool
  | .slowOrStop disabled prohibited => disabled && prohibited
  | .trafficControlDevice | .avoidCollision => true
  | .other => false

structure LeftShoulderUse where
  /-- "a divided or limited-access or controlled-access highway". (b) -/
  divided : Bool := false
  limitedOrControlledAccess : Bool := false
  /-- "if that operation may be done safely". -/
  safe : Bool := true
  purpose : LeftPurpose
  deriving DecidableEq, Repr

/-- (b). -/
def s058b (u : LeftShoulderUse) : Bool :=
  (u.divided || u.limitedOrControlledAccess) && u.safe && listedLeft u.purpose

/-- § 547.001(7): the facts. -/
structure Mover where
  /-- It is a motor vehicle. -/
  motorVehicle : Bool := true
  /-- The maximum speed a motor vehicle is designed to operate at, mph. -/
  designedMax : Nat := 70
  /-- An electric personal assistive mobility device. -/
  assistiveDevice : Bool := false
  /-- Towed by: `none`, not towed; `some none`, by an animal; `some (some n)`, by
  a motor vehicle designed for at most `n` mph. -/
  towedBy : Option (Option Nat) := none
  deriving DecidableEq, Repr

/-- § 547.001(7)(A)–(B): "25 miles per hour or less". -/
def slowMovingVehicle (m : Mover) : Bool :=
  (m.motorVehicle && m.designedMax ≤ 25 && !m.assistiveDevice) ||
    match m.towedBy with
    | some none => true
    | some (some n) => n ≤ 25
    | none => false

/-- The vehicle, for (c). -/
structure ShoulderVehicle where
  /-- What § 541.201(1) asks, for "an authorized emergency vehicle". (c)(1) -/
  emergency : Vehicle := .other
  /-- "responding to a call". (c)(1) -/
  respondingToCall : Bool := false
  policePatrol : Bool := false
  bicycle : Bool := false
  mover : Mover := {}
  deriving DecidableEq, Repr

/-- The day (c)(4) was added for offenses on or after. -/
def slowMoverFrom : Day := date 2019 9 1

/-- (c)(1)–(4): "A limitation in this section on driving on an improved shoulder
does not apply to". -/
def limitsLifted (offense : Day) (v : ShoulderVehicle) : Bool :=
  (authorizedEmergency v.emergency && v.respondingToCall) || v.policePatrol || v.bicycle ||
    (slowMoverFrom ≤ offense && slowMovingVehicle v.mover)

/-- Driving on the right-hand improved shoulder against (a). -/
def violates058a (offense : Day) (v : ShoulderVehicle) (c : Contact) (u : RightShoulderUse) : Bool :=
  drivesOnShoulder c && !limitsLifted offense v && !s058a u

/-- Driving on the left-hand improved shoulder against (b). -/
def violates058b (offense : Day) (v : ShoulderVehicle) (c : Contact) (u : LeftShoulderUse) : Bool :=
  drivesOnShoulder c && !limitsLifted offense v && !s058b u

def today : Day := date 2027 1 15

#guard s058a { purpose := .decelerateBeforeRightTurn } && !s058a { necessary := false, purpose := .avoidCollision }
#guard !s058a { safe := false, purpose := .stopStandPark } && !s058a { purpose := .other }
#guard s058a { purpose := .pass .disabled } && !s058a { purpose := .pass .movingNormally }
#guard s058b { divided := true, purpose := .slowOrStop true true }
#guard !s058b { divided := true, purpose := .slowOrStop true false }
#guard !s058b { purpose := .avoidCollision }
#guard slowMovingVehicle { designedMax := 25 } && !slowMovingVehicle { designedMax := 26 }
#guard !slowMovingVehicle { designedMax := 12, assistiveDevice := true }
#guard slowMovingVehicle { motorVehicle := false, towedBy := some none }
#guard !slowMovingVehicle { motorVehicle := false, towedBy := some (some 30) }
#guard violates058a today {} .crossed { purpose := .other }
#guard !violates058a today {} .momentaryTouch { purpose := .other }
#guard !violates058a today {} .crossed { purpose := .letFasterVehiclePass }
#guard !violates058a today { bicycle := true } .crossed { purpose := .other }
#guard violates058a today { emergency := .fireOrPolice } .crossed { purpose := .other }
#guard !violates058a today { emergency := .fireOrPolice, respondingToCall := true } .crossed { purpose := .other }
#guard !violates058a (date 2019 9 1) { mover := { designedMax := 20 } } .crossed { purpose := .other }
#guard violates058a (date 2019 8 31) { mover := { designedMax := 20 } } .crossed { purpose := .other }
#guard violates058b today {} .crossed { purpose := .trafficControlDevice }

/-! ## § 545.420: racing on a highway -/

/-- The facts of (b)(1). -/
structure DragFacts where
  vehicles : Nat
  /-- "from a point side by side at accelerating speeds". (A) -/
  sideBySideAccelerating : Bool := false
  /-- "in a competitive attempt to outdistance each other". (A) -/
  competitive : Bool := false
  /-- "over a common selected course, from the same place to the same place". (B) -/
  commonCourse : Bool := false
  /-- "for the purpose of comparing the relative speeds or power of acceleration
  ... in a specified distance or time". (B) -/
  comparingInDistanceOrTime : Bool := false
  deriving DecidableEq, Repr

/-- (b)(1)(A)–(B): "Drag race". -/
def dragRace (f : DragFacts) : Bool :=
  (2 ≤ f.vehicles && f.sideBySideAccelerating && f.competitive) ||
    (1 ≤ f.vehicles && f.commonCourse && f.comparingInDistanceOrTime)

/-- (b)(2)(A)–(C): what the "use of one or more vehicles" attempts. -/
inductive RaceAim where
  | outgainOrOutdistance        -- (A)
  | preventPassing              -- (A)
  | arriveAhead                 -- (B)
  | testStaminaOverLongRoute    -- (C)
  deriving DecidableEq, Repr

/-- (b)(2): "Race". No agreement or second competitor is asked
(`CaseLaw.raceWithoutCompetitor`). -/
def race (vehicles : Nat) (aim : Option RaceAim) : Bool := 1 ≤ vehicles && aim.isSome

/-- (a)(1)–(5). -/
inductive Event where
  | race (vehicles : Nat) (aim : Option RaceAim)          -- (1)
  | speedCompetitionOrContest                              -- (2), undefined
  | dragRace (f : DragFacts)                               -- (3)
  | accelerationContest                                    -- (3), undefined
  | physicalEnduranceTest                                  -- (4)
  | speedOrAccelerationExhibition (withDragRace : Bool)    -- (5)
  | speedRecordAttempt (withDragRace : Bool)               -- (5)
  | other
  deriving DecidableEq, Repr

/-- (a): is the event one the subsection lists? **A choice:** "in connection with
a drag race" governs the record attempt as well as the exhibition
(`CaseLaw.recordNeedsDragRace`). -/
def listedEvent : Event → Bool
  | .race n aim => race n aim
  | .dragRace f => dragRace f
  | .speedCompetitionOrContest | .accelerationContest | .physicalEnduranceTest => true
  | .speedOrAccelerationExhibition linked => linked
  | .speedRecordAttempt linked => linked
  | .other => false

/-- (a): "may not participate in any manner in". -/
def offense420 (participates : Bool) (e : Event) : Bool := participates && listedEvent e

/-- What resulted to "an individual". (g), (h) -/
inductive Harm where
  | none
  | bodilyInjury
  | seriousBodilyInjury
  | death
  deriving DecidableEq, Repr

/-- The facts "shown on the trial of the offense". (e)–(h) -/
structure Aggravation where
  /-- Previous convictions of an offense under § 545.420(a). -/
  priors : Nat := 0
  /-- Operating "while intoxicated" (Penal Code § 49.01). (e)(2)(A) -/
  intoxicated : Bool := false
  /-- In possession of an open container (§ 49.031). (e)(2)(B) -/
  openContainer : Bool := false
  harm : Harm := .none
  deriving DecidableEq, Repr

/-- (d): "Except as provided by Subsections (e)-(h)", Class B. **A choice:** where
several apply, the highest grade governs (`CaseLaw.overlappingGrades`), and (e)(1)
"one time" and (f) "two times" mean at least that many
(`CaseLaw.priorCountsAtLeast`). The harm is to any individual, the actor
included (`CaseLaw.ownInjury`). -/
def grade420 (a : Aggravation) : Grade :=
  if a.harm == .seriousBodilyInjury || a.harm == .death then .second        -- (h)
  else if a.harm == .bodilyInjury then .third                               -- (g)
  else if 2 ≤ a.priors then .stateJail                                      -- (f)
  else if 1 ≤ a.priors || a.intoxicated || a.openContainer then .classA     -- (e)
  else .classB                                                              -- (d)

/-- The day (i) was added for offenses on or after. -/
def impoundFrom : Day := date 2009 9 1
/-- The day H.B. 2899 took effect. -/
def impoundWidenedFrom : Day := date 2023 6 2

structure ImpoundFacts where
  /-- The day of the first element of the offense. -/
  firstElement : Day
  /-- The vehicle was "used in the commission of an offense under Subsection (a)". -/
  racing : Bool := false
  /-- Used in an offense "punishable under Section 42.03(d) or (e), Penal Code". -/
  recklessExhibition : Bool := false
  /-- The condition before H.B. 2899, in H.B. 548's words: "an accident with
  property damage or personal injury". -/
  accidentWithDamageOrInjury : Bool := false
  /-- "the vehicle is seized as evidence". -/
  seizedAsEvidence : Bool := false
  deriving DecidableEq, Repr

/-- (i): "A peace officer shall require a vehicle ... to be taken to the nearest
licensed vehicle storage facility unless the vehicle is seized as evidence".
Whether the officer must. For a seized vehicle the text says only "may"
(`storagePlace`). H.B. 548 had the same exception. -/
def mustImpound (f : ImpoundFacts) : Bool :=
  !f.seizedAsEvidence &&
    (if impoundWidenedFrom ≤ f.firstElement then f.racing || f.recklessExhibition
    else if impoundFrom ≤ f.firstElement then f.racing && f.accidentWithDamageOrInjury
    else false)

inductive StoragePlace where
  /-- "the nearest licensed vehicle storage facility". -/
  | nearestLicensed
  /-- Seized as evidence: "a storage facility as designated by the peace officer",
  where it "may" go. -/
  | officerMayDesignate
  deriving DecidableEq, Repr

def storagePlace (seizedAsEvidence : Bool) : StoragePlace :=
  if seizedAsEvidence then .officerMayDesignate else .nearestLicensed

/-- (i): the owner of a vehicle removed or stored under it "is not entitled to
take possession of the vehicle until those fees are paid". Whether (i) itself
bars possession. -/
def withheldForFees (removedUnderI feesPaid : Bool) : Bool := removedUnderI && !feesPaid

#guard dragRace { vehicles := 2, sideBySideAccelerating := true, competitive := true }
#guard !dragRace { vehicles := 1, sideBySideAccelerating := true, competitive := true }
#guard dragRace { vehicles := 1, commonCourse := true, comparingInDistanceOrTime := true }
#guard !dragRace { vehicles := 2, commonCourse := true }
#guard race 1 (some .preventPassing) && !race 0 (some .arriveAhead) && !race 2 none
#guard offense420 true (.race 2 (some .arriveAhead)) && !offense420 false .accelerationContest
#guard offense420 true (.speedOrAccelerationExhibition true)
#guard !offense420 true (.speedOrAccelerationExhibition false)
#guard !offense420 true (.speedRecordAttempt false)
#guard grade420 {} == .classB && grade420 { priors := 1 } == .classA
#guard grade420 { openContainer := true } == .classA && grade420 { intoxicated := true } == .classA
#guard grade420 { priors := 2 } == .stateJail && grade420 { priors := 3 } == .stateJail
#guard grade420 { harm := .bodilyInjury, priors := 2 } == .third
#guard grade420 { harm := .death } == .second && grade420 { harm := .seriousBodilyInjury } == .second
#guard mustImpound { firstElement := date 2023 6 2, racing := true }
#guard !mustImpound { firstElement := date 2023 6 1, racing := true }
#guard mustImpound { firstElement := date 2023 6 1, racing := true, accidentWithDamageOrInjury := true }
#guard mustImpound { firstElement := date 2024 1 1, recklessExhibition := true }
#guard !mustImpound
  { firstElement := date 2023 6 1, recklessExhibition := true, accidentWithDamageOrInjury := true }
#guard !mustImpound { firstElement := date 2009 8 31, racing := true, accidentWithDamageOrInjury := true }
#guard !mustImpound { firstElement := date 2026 1 1, racing := true, seizedAsEvidence := true }
#guard storagePlace false == .nearestLicensed && storagePlace true == .officerMayDesignate
#guard withheldForFees true false && !withheldForFees true true && !withheldForFees false false

/-! ## §§ 546.001–546.005: emergency vehicles -/

/-- § 546.002(a): may this officer conduct a "police escort"? `subdivision` is
the officer's subdivision of former Code Crim. Proc. art. 2.12, which the text
still cites (now art. 2A.001), and `asOf` the day of the escort. (8) and (22)
were added June 17, 2005, (12) June 14, 2013, and (17)(B) September 1, 2023.
`none` before May 16, 2003, the day of an amendment not read. -/
def escortOfficer (asOf : Day) (subdivision : Nat) (paragraphB : Bool) : Option Bool :=
  if asOf < date 2003 5 16 then none
  else some ([1, 2, 3, 4].contains subdivision ||
    ((subdivision == 8 || subdivision == 22) && date 2005 6 17 ≤ asOf) ||
    (subdivision == 12 && date 2013 6 14 ≤ asOf) ||
    (subdivision == 17 && paragraphB && date 2023 9 1 ≤ asOf))

/-- § 546.002(b)(1)–(5). -/
inductive Situation where
  | emergencyCall                          -- (1)
  | pursuit                                -- (2), of an actual or suspected violator
  | fireAlarm (returning : Bool)           -- (3), "responding to but not returning from"
  | directingTraffic                       -- (4), for public safety purposes
  | policeEscort (byListedOfficer : Bool)  -- (5), with § 546.002(a)
  | none
  deriving DecidableEq, Repr

def qualifies : Situation → Bool
  | .emergencyCall | .pursuit | .directingTraffic => true
  | .fireAlarm returning => !returning
  | .policeEscort listed => listed
  | .none => false

/-- § 546.001(1)–(4): what the operator does. -/
inductive Conduct where
  /-- (1) "park or stand, irrespective of another provision of this subtitle". -/
  | parkOrStand
  /-- (2) past a red or stop signal or stop sign, "after slowing as necessary". -/
  | passStopSignal (slowedAsNecessary : Bool)
  /-- (3) over a maximum speed limit. `ordinanceLimit` is a limit set by an
  ordinance under § 545.365 for this vehicle. -/
  | exceedSpeed (speed : Nat) (ordinanceLimit : Option Nat) (endangers : Bool)
  /-- (4) "disregard a regulation governing the direction of movement or turning". -/
  | disregardDirection
  deriving DecidableEq, Repr

/-- § 545.365(b): a municipality "may regulate the speed of" an ambulance, an
emergency medical services vehicle, or a blood or tissue bank's vehicle. -/
def ordinanceMayRegulate : Vehicle → Bool
  | .ambulance _ | .emergencyMedical _ _ | .bloodOrTissueBank _ _ => true
  | _ => false

/-- The condition each of § 546.001(1)–(4) carries in its own words. **A choice:**
"except as provided by an ordinance" means no faster than the ordinance allows
(`CaseLaw.ordinanceException`). -/
def ownCondition (v : Vehicle) : Conduct → Bool
  | .parkOrStand | .disregardDirection => true
  | .passStopSignal slowed => slowed
  | .exceedSpeed speed limit endangers =>
      !endangers && (!ordinanceMayRegulate v || limit.all (speed ≤ ·))

/-- The day H.B. 2837 limited the § 546.002(b) condition. -/
def parkingFreedFrom : Day := date 2019 9 1

/-- § 546.002(b): "Sections 546.001(2), (3), and (4) apply only when". Before
September 1, 2019 all of § 546.001 did. -/
def situationAllows (offense : Day) (c : Conduct) (s : List Situation) : Bool :=
  (c == .parkOrStand && parkingFreedFrom ≤ offense) || s.any qualifies

/-- §§ 546.001 and 546.002 together: the conduct is within the permission. -/
def permits546 (offense : Day) (v : Vehicle) (s : List Situation) (c : Conduct) : Bool :=
  authorizedEmergency v && ownCondition v c && situationAllows offense c s

/-- A ground of § 546.004(c)(1)(A) or (B) that the officer has probable cause to
believe. -/
inductive SilentGround where
  /-- (A)(i)–(iii): knowledge of the officer's presence will cause the suspect to
  destroy evidence of a suspected felony, end a continuing felony too soon, or
  evade apprehension or identification. -/
  | destroyEvidence | endContinuingFelony | evade
  /-- (B)(i)–(ii), "because of traffic conditions on a multilaned roadway". -/
  | moreCollisionRisk | longerPursuit
  deriving DecidableEq, Repr

structure Signalling where
  /-- A volunteer fire fighter in "a private vehicle". § 546.004(a) -/
  volunteerFirefighterPrivate : Bool := false
  /-- A police officer. § 546.004(c) -/
  policeOfficer : Bool := false
  /-- Audible and visual signals "meet the pertinent requirements of Sections
  547.305 and 547.702". -/
  audible : Bool := false
  visual : Bool := false
  /-- "for a law enforcement purpose". § 546.004(c) -/
  lawEnforcementPurpose : Bool := false
  /-- "responding to an emergency call or pursuing a suspected violator". (c)(1) -/
  callOrPursuit : Bool := false
  grounds : List SilentGround := []
  /-- "complying with a written regulation" of the employing local government or
  the department on signals. (c)(2) -/
  compliesWrittenRegulation : Bool := false
  deriving DecidableEq, Repr

/-- § 546.004(c): the police officer's excuse from § 546.003. -/
def silentExcused (s : Signalling) : Bool :=
  s.policeOfficer && s.lawEnforcementPurpose &&
    ((s.callOrPursuit && !s.grounds.isEmpty) || s.compliesWrittenRegulation)

/-- § 546.003, "Except as provided by Section 546.004": "audible or visual
signals"; a volunteer's private vehicle, visual ones (§ 546.004(a)). -/
def signalsMet (s : Signalling) : Bool :=
  if s.volunteerFirefighterPrivate then s.visual
  else s.audible || s.visual || silentExcused s

/-- § 546.004(b): a police vehicle "is not required to be equipped with or display
a red light visible from the front of the vehicle". Whether (b) excuses it. -/
def excusedFromFrontRedLight (policeVehicle : Bool) : Bool := policeVehicle

/-- The chapter's permission with its signal duty. **A choice:** conduct without
the required signals is outside the permission
(`CaseLaw.signalsConditionPrivilege`). A `false` here is not a violation by
itself: other law may allow the act (`CaseLaw.exclusiveList_ruling`). -/
def privileged (offense : Day) (v : Vehicle) (s : List Situation) (c : Conduct)
    (g : Signalling) : Bool :=
  permits546 offense v s c && signalsMet g

/-- The facts of § 545.365(a). -/
structure SpeedUse where
  /-- What § 541.201(1) asks, for "an authorized emergency vehicle". (a)(1) -/
  emergency : Vehicle := .other
  /-- "responding to a call". (a)(1) -/
  respondingToCall : Bool := false
  /-- "a police patrol". (a)(2) -/
  policePatrol : Bool := false
  /-- "a physician or ambulance". (a)(3) -/
  physicianOrAmbulance : Bool := false
  /-- "responding to an emergency call". (a)(3) -/
  respondingToEmergencyCall : Bool := false
  deriving DecidableEq, Repr

/-- § 545.365(a)(1)–(3): the speed regulation "does not apply to" these. -/
def speedRegulationLifted (u : SpeedUse) : Bool :=
  (authorizedEmergency u.emergency && u.respondingToCall) || u.policePatrol ||
    (u.physicianOrAmbulance && u.respondingToEmergencyCall)

/-- § 546.005: what the chapter "does not relieve the operator" from: (1) the duty
of "appropriate regard for the safety of all persons", (2) "the consequences of
reckless disregard". Nothing in the permission enters. -/
def stillAnswersFor (appropriateRegard recklessDisregard : Bool) : Bool :=
  !appropriateRegard || recklessDisregard

def onCall : List Situation := [.emergencyCall]
def siren : Signalling := { audible := true }

#guard escortOfficer today 3 false == some true && escortOfficer today 5 false == some false
#guard escortOfficer (date 2005 6 17) 8 false == some true
#guard escortOfficer (date 2005 6 16) 22 false == some false
#guard escortOfficer (date 2013 6 14) 12 false == some true
#guard escortOfficer (date 2013 6 13) 12 false == some false
#guard escortOfficer (date 2023 9 1) 17 true == some true
#guard escortOfficer (date 2023 8 31) 17 true == some false
#guard escortOfficer (date 2003 5 15) 1 false == none
#guard permits546 today .fireOrPolice onCall (.passStopSignal true)
#guard !permits546 today .fireOrPolice onCall (.passStopSignal false)
#guard !permits546 today .fireOrPolice [.fireAlarm true] .disregardDirection
#guard permits546 today .fireOrPolice [] .parkOrStand
#guard !permits546 (date 2019 8 31) .fireOrPolice [] .parkOrStand
#guard !permits546 today .other onCall .parkOrStand
#guard permits546 today .fireOrPolice onCall (.exceedSpeed 90 (some 70) false)
#guard !permits546 today (.ambulance true) onCall (.exceedSpeed 90 (some 70) false)
#guard permits546 today (.ambulance true) onCall (.exceedSpeed 70 (some 70) false)
#guard signalsMet siren && signalsMet { visual := true } && !signalsMet {}
#guard !signalsMet { volunteerFirefighterPrivate := true, audible := true }
def chasing : Signalling :=
  { policeOfficer := true, lawEnforcementPurpose := true, callOrPursuit := true }

#guard signalsMet { chasing with grounds := [.evade] } && !signalsMet chasing
#guard signalsMet { chasing with callOrPursuit := false, compliesWrittenRegulation := true }
#guard excusedFromFrontRedLight true && !excusedFromFrontRedLight false
#guard privileged today .fireOrPolice onCall (.passStopSignal true) siren
#guard !privileged today .fireOrPolice onCall (.passStopSignal true) {}
#guard speedRegulationLifted { emergency := .fireOrPolice, respondingToCall := true }
#guard !speedRegulationLifted { emergency := .fireOrPolice }
#guard !speedRegulationLifted { respondingToCall := true }
#guard speedRegulationLifted { policePatrol := true }
#guard speedRegulationLifted { physicianOrAmbulance := true, respondingToEmergencyCall := true }
#guard !speedRegulationLifted { physicianOrAmbulance := true, respondingToCall := true }
#guard stillAnswersFor true true && !stillAnswersFor true false

/-! ## § 724.061: evidence of a refusal -/

inductive Specimen where
  | breath
  | blood
  | urine
  | other
  deriving DecidableEq, Repr

inductive Response where
  | gave
  | expressRefusal
  /-- "an intentional failure to give the specimen". -/
  | intentionalFailure
  /-- A failure that was not intentional. -/
  | unintentionalFailure
  deriving DecidableEq, Repr

structure Request where
  /-- "a request by an officer". -/
  byOfficer : Bool := true
  specimen : Specimen
  response : Response
  deriving DecidableEq, Repr

/-- "A person's refusal of a request by an officer to submit to the taking of a
specimen of breath or blood, whether the refusal was express or the result of an
intentional failure to give the specimen". -/
def refusal061 (r : Request) : Bool :=
  r.byOfficer && (r.specimen == .breath || r.specimen == .blood) &&
    (r.response == .expressRefusal || r.response == .intentionalFailure)

/-- "may be introduced into evidence at the person's trial". What this section
allows; `false` is not exclusion under other law. -/
def mayIntroduce (r : Request) (atPersonsTrial : Bool) : Bool := refusal061 r && atPersonsTrial

/-- Does the section support telling the jury it may consider the refusal? No
(`CaseLaw.juryInstruction_ruling`). -/
def supportsJuryInstruction : Bool := false

#guard mayIntroduce { specimen := .breath, response := .expressRefusal } true
#guard mayIntroduce { specimen := .blood, response := .intentionalFailure } true
#guard !mayIntroduce { specimen := .breath, response := .unintentionalFailure } true
#guard !mayIntroduce { specimen := .urine, response := .expressRefusal } true
#guard !mayIntroduce { byOfficer := false, specimen := .breath, response := .expressRefusal } true
#guard !mayIntroduce { specimen := .breath, response := .expressRefusal } false
#guard !supportsJuryInstruction

/-! ## Statements and proofs -/

/-- The sections this file reads. -/
def cites : List (Code × String) :=
  [(.TN, "524.041"), (.TN, "524.035"), (.TN, "724.041"), (.TN, "724.047"), (.TN, "1.002"),
   (.GV, "311.014"), (.TN, "543.001"), (.CR, "14.03"), (.TN, "545.051"), (.TN, "541.303"),
   (.TN, "545.058"), (.TN, "541.302"), (.TN, "547.001"), (.TN, "545.420"), (.PE, "49.01"),
   (.PE, "49.031"), (.PE, "42.03"), (.PE, "1.07"), (.TN, "541.201"), (.TN, "546.001"),
   (.TN, "546.002"), (.TN, "546.003"), (.TN, "546.004"), (.TN, "546.005"), (.TN, "546.0065"),
   (.TN, "545.365"), (.CR, "2A.001"), (.TN, "724.061")]

#guard citesExist cites

/-- A timely petition is never due before the 30th day. -/
theorem deadline_at_least_thirty (holiday : Holidays) (final : Day) :
    final.plus 30 ≤ filingDeadline holiday final :=
  Day.le_rollPast _ _ _

/-- The department never appeals on a question of fact. -/
theorem department_law_only (p : Proceeding) (o : Outcome) :
    mayAppeal .department p o .fact = false := by
  cases o <;> simp [mayAppeal]

/-- The person and the department never both have the appeal from one decision. -/
theorem one_side_appeals (p : Proceeding) (o : Outcome) (i j : Issue) :
    ¬ (mayAppeal .person p o i = true ∧ mayAppeal .department p o j = true) := by
  cases p <;> cases o <;> simp [mayAppeal, s041aPerson]

/-- **Passing on a four-lane, two-way road**: (a) excuses it, and (c), which has
no passing exception, still forbids it. -/
theorem passing_on_four_lanes (d : Driving) (hl : d.leftOfCenter = true) (hp : d.passing = true)
    (h4 : 4 ≤ d.lanes) (h1 : d.oneWay = false) (hd : d.designatedLeftLane = false)
    (ho : d.obstructionNecessitates = false) (ht : d.crossingToTurn = none) :
    violates051a d = false ∧ violates051c d = true := by
  simp [violates051a, violates051c, exceptedFromA, s051a2, s051c3, hl, hp, h4, h1, hd, ho, ht]

/-- **A left turn into an alley**: (c)(3) permits crossing the center line for it,
but (b)(2) does not excuse the slow driver getting ready to make it. -/
theorem alley_turn :
    violates051c { leftOfCenter := true, lanes := 4, crossingToTurn := some .alley } = false ∧
    violates051b { speed := 20, normalSpeed := 45, preparingLeftTurn := some .alley } = true := by
  decide

/-- Every obstruction exception under (a)(2) also serves (c). -/
theorem obstruction_serves_both (d : Driving) (h : s051a2 d = true) :
    violates051a d = false ∧ violates051c d = false := by
  simp [violates051a, violates051c, exceptedFromA, h]

/-- The right-hand shoulder needs necessity; the left-hand one, as written, only
safety and a listed purpose. -/
theorem left_shoulder_needs_no_necessity :
    s058a { necessary := false, purpose := .avoidCollision } = false ∧
    s058b { divided := true, purpose := .avoidCollision } = true := by decide

/-- A momentary touch of the line is never a violation of (a) or (b). -/
theorem touch_never_violates (day : Day) (v : ShoulderVehicle) (r : RightShoulderUse)
    (l : LeftShoulderUse) :
    violates058a day v .momentaryTouch r = false ∧ violates058b day v .momentaryTouch l = false := by
  simp [violates058a, violates058b, drivesOnShoulder]

/-- Racing is never below a Class B misdemeanor or above a second degree felony. -/
theorem grade_bounds (a : Aggravation) :
    Grade.classB ≤ grade420 a ∧ grade420 a ≤ Grade.second := by
  unfold grade420
  repeat' split
  all_goals decide

/-- Bodily injury sets the grade whatever the record or condition of the driver. -/
theorem injury_governs (a : Aggravation) (h : a.harm = .bodilyInjury) : grade420 a = .third := by
  simp [grade420, h]

/-- Since June 2, 2023 racing alone requires impoundment of a vehicle not seized as
evidence. -/
theorem impound_now (f : ImpoundFacts) (hd : impoundWidenedFrom ≤ f.firstElement)
    (h : f.racing = true) (hs : f.seizedAsEvidence = false) : mustImpound f = true := by
  simp [mustImpound, hd, h, hs]

/-- **Speeding to a call while endangering people**: outside § 546.001(3), yet
§ 545.365(a)(1) says the speed regulation does not apply. § 546.005 remains. -/
theorem speeding_two_answers :
    permits546 today .fireOrPolice onCall (.exceedSpeed 90 none true) = false ∧
    speedRegulationLifted { emergency := .fireOrPolice, respondingToCall := true } = true := by
  decide

/-- A vehicle that is not an authorized emergency vehicle gets nothing from
§ 546.001. -/
theorem only_authorized (day : Day) (v : Vehicle) (s : List Situation) (c : Conduct)
    (h : authorizedEmergency v = false) : permits546 day v s c = false := by
  simp [permits546, h]

/-- Parking apart, nothing is permitted without a § 546.002(b) situation. -/
theorem situation_needed (day : Day) (v : Vehicle) (c : Conduct) (h : c ≠ .parkOrStand) :
    permits546 day v [] c = false := by
  simp [permits546, situationAllows, h]

/-! ## Questions the text leaves open -/

namespace CaseLaw

/-- `s041aPerson`. -/
def denialUnder524 : OpenQuestion where
  sections := [(.TN, "524.041"), (.TN, "524.035")]
  question := "Section 524.041(a) speaks of a person whose license 'suspension is sustained'. May \
    a person without a license appeal a Chapter 524 decision that leaves an order denying \
    issuance in place?"
  assumed := "No: only a sustained suspension, except as § 724.047 adds for refusals."

theorem denialUnder524_settled : Settled denialUnder524 := sorry

/-- `mayAppeal`. -/
def departmentAppealFromDecision : OpenQuestion where
  sections := [(.TN, "524.041")]
  question := "Subsection (a) gives the appeal to the person whose suspension is sustained; (d) \
    limits 'the department's right to appeal' to issues of law. May the department appeal an \
    administrative law judge's decision that did not sustain the suspension?"
  assumed := "Yes, on issues of law only."

theorem departmentAppealFromDecision_settled : Settled departmentAppealFromDecision := sorry

/-- `copiesSent`. -/
def copiesJurisdictional : OpenQuestion where
  sections := [(.TN, "524.041")]
  question := "Does a failure to send the certified copies § 524.041(c) asks for, which sets no \
    time, defeat the appeal?"
  assumed := "Not decided here: `copiesSent` says only whether (c) was followed."

theorem copiesJurisdictional_settled : Settled copiesJurisdictional := sorry

/-- `trafficArrest`. -/
def outsideJurisdiction : OpenQuestion where
  sections := [(.TN, "543.001"), (.CR, "14.03")]
  question := "Does § 543.001 ('Any peace officer') authorize an officer outside his \
    jurisdiction to arrest for a traffic violation that art. 14.03(d) and (g) do not cover?"
  assumed := "No: outside it, art. 14.03(d) and (g) are the authority."

def outsideJurisdiction_ruling : Ruling outsideJurisdiction where
  citation := "State v. Kurtz, 152 S.W.3d 72 (Tex. Crim. App. 2004)"
  opinion := 1499576
  court := .highest
  words := "Section 543.001 of the Transportation Code provides generally, “Any peace officer may \
    arrest without warrant a person found committing a violation of this subtitle,” ... reject \
    the State’s argument that no statute limited Officer Boyd’s traffic stop of Kurtz. This \
    clause of Article 14.03(g) limited it."
  holding := "Section 543.001 does not free an officer outside his jurisdiction from the limits of art. \
    14.03. Where art. 14.03 withholds authority for a Rules of the Road violation there, the \
    warrantless stop or arrest is unlawful."
  changed := false
  currency := "Art. 14.03(g) was rewritten after Kurtz. Under current (g)(1), officers described by art. \
    2A.001(1), (2) and (5) may not arrest outside jurisdiction for Subtitle C violations. \
    Under (g)(2), municipal officers may do so only within the county or counties of the \
    employing city. Kurtz's statement that only DPS officers may do so, and its result on its \
    own facts, no longer hold for city officers within those counties. 543.001 is unchanged \
    since 1995."

/-- `Driving.leftOfCenter`. -/
def centerAndCenterLine : OpenQuestion where
  sections := [(.TN, "545.051")]
  question := "Is 'the center of the roadway' of § 545.051(a) the 'center line' of (c), where a \
    roadway has more lanes in one direction than the other?"
  assumed := "Yes: one line."

theorem centerAndCenterLine_settled : Settled centerAndCenterLine := sorry

/-- `listedRight`. -/
def disabledOffTheMainLanes : OpenQuestion where
  sections := [(.TN, "545.058")]
  question := "In § 545.058(a)(4), does 'on the main traveled portion of the highway' also limit \
    'disabled' and 'preparing to make a left turn'?"
  assumed := "No: it goes with 'slowing or stopped' only."

theorem disabledOffTheMainLanes_settled : Settled disabledOffTheMainLanes := sorry

/-- `drivesOnShoulder`. -/
def touchingTheLine : OpenQuestion where
  sections := [(.TN, "545.058")]
  question := "Does a momentary touch of the line at the edge of the roadway, without crossing \
    it and with nothing else, amount to driving on the improved shoulder?"
  assumed := "No."

def touchingTheLine_ruling : Ruling touchingTheLine where
  citation := "State v. Cortez, 543 S.W.3d 198, 206 (Tex. Crim. App. 2018)"
  opinion := 6108282
  court := .highest
  words := "we conclude that the court of appeals did not err in holding that, if Cortez's tires \
    touched the fog line at all, which is debatable, his momentary touch of the fog line, without \
    any other indicator of criminal activity, was not enough to justify the stop of Cortez's \
    minivan for driving on an improved shoulder."
  holding := "A momentary touch of the fog line, with no other indicator, does not justify a stop \
    for driving on an improved shoulder. The court did not decide whether the line is part of the \
    roadway or of the shoulder."
  changed := false
  currency := "H.B. 2837 (2019) amended only § 545.058(c), adding slow-moving vehicles; \
    subsection (a), which the opinion quotes, is unchanged."

/-- `listedEvent`. -/
def exhibitionNeedsDragRace : OpenQuestion where
  sections := [(.TN, "545.420")]
  question := "Does § 545.420(a)(5) reach an exhibition of speed or acceleration that has no \
    connection with a drag race?"
  assumed := "No."

def exhibitionNeedsDragRace_ruling : Ruling exhibitionNeedsDragRace where
  citation := "State v. Guzman, 240 S.W.3d 362, 367 (Tex. App.—Austin 2007, pet. ref'd)"
  opinion := 2166605
  court := .appeals
  words := "It plainly prohibits exhibitions of vehicle speed or acceleration in connection with \
    a drag race."
  holding := "An exhibition of acceleration is an offense under (a)(5) only in connection with a \
    drag race."
  changed := false
  currency := "The 2009 and 2023 amendments changed only the heading and subsection (i); (a)(5) \
    reads as the opinion quotes it."

/-- `listedEvent`, on a record attempt. -/
def recordNeedsDragRace : OpenQuestion where
  sections := [(.TN, "545.420")]
  question := "Does 'in connection with a drag race' in § 545.420(a)(5) also govern 'to make a \
    vehicle speed record'?"
  assumed := "Yes."

theorem recordNeedsDragRace_settled : Settled recordNeedsDragRace := sorry

/-- `race`. -/
def raceWithoutCompetitor : OpenQuestion where
  sections := [(.TN, "545.420")]
  question := "Is one driver's attempt to prevent another from passing a 'race' under \
    § 545.420(b)(2)(A) when the other driver is not competing?"
  assumed := "Yes: the definition asks only for one or more vehicles and the attempt."

theorem raceWithoutCompetitor_settled : Settled raceWithoutCompetitor := sorry

/-- `grade420`. -/
def overlappingGrades : OpenQuestion where
  sections := [(.TN, "545.420")]
  question := "When more than one of § 545.420(e)-(h) applies, which grade is the offense?"
  assumed := "The highest."

theorem overlappingGrades_settled : Settled overlappingGrades := sorry

/-- `grade420`. -/
def priorCountsAtLeast : OpenQuestion where
  sections := [(.TN, "545.420")]
  question := "Do 'convicted one time' in § 545.420(e)(1) and 'convicted two times' in (f) mean \
    at least that many, so that a third prior conviction still gives a state jail felony?"
  assumed := "Yes."

theorem priorCountsAtLeast_settled : Settled priorCountsAtLeast := sorry

/-- `grade420`. -/
def ownInjury : OpenQuestion where
  sections := [(.TN, "545.420")]
  question := "Does the racer's own injury count as 'an individual suffered' injury under \
    § 545.420(g) or (h)?"
  assumed := "Yes."

theorem ownInjury_settled : Settled ownInjury := sorry

/-- `mustImpound`. -/
def impoundCollisionSentence : OpenQuestion where
  sections := [(.TN, "545.420")]
  question := "H.B. 2899 (2023) struck the first sentence of § 545.420(i); H.B. 2190 (2023), § 36, \
    amended the same subsection keeping that sentence with 'collision' for 'accident'. Is \
    impoundment still limited to offenses resulting in a collision with damage or injury?"
  assumed := "No: the published text, without the sentence, is followed."

theorem impoundCollisionSentence_settled : Settled impoundCollisionSentence := sorry

/-- `privileged`. -/
def signalsConditionPrivilege : OpenQuestion where
  sections := [(.TN, "546.001"), (.TN, "546.003")]
  question := "Is conduct listed in § 546.001 outside the permission when the operator fails to \
    use the signals § 546.003 requires, or only a breach of a separate duty?"
  assumed := "Outside the permission."

theorem signalsConditionPrivilege_settled : Settled signalsConditionPrivilege := sorry

/-- `permits546` and `speedRegulationLifted`. -/
def speedingWhileEndangering : OpenQuestion where
  sections := [(.TN, "546.001"), (.TN, "545.365")]
  question := "Does § 546.001(3)'s condition, that the operator not endanger life or property, \
    limit § 545.365(a)(1), which lifts speed regulation for an emergency vehicle on a call?"
  assumed := "Not decided here: each is computed on its own words."

theorem speedingWhileEndangering_settled : Settled speedingWhileEndangering := sorry

/-- `ownCondition`. -/
def ordinanceException : OpenQuestion where
  sections := [(.TN, "546.001"), (.TN, "545.365")]
  question := "What does 'except as provided by an ordinance adopted under Section 545.365' in \
    § 546.001(3) take away: speed above the ordinance's limit only, or the permission to exceed \
    any maximum limit once such an ordinance regulates the vehicle?"
  assumed := "Only the excess: the operator may go as fast as the ordinance allows."

theorem ordinanceException_settled : Settled ordinanceException := sorry

/-- `privileged`. -/
def exclusiveList : OpenQuestion where
  sections := [(.TN, "546.001")]
  question := "Is § 546.001 the exclusive list of departures from the traffic laws open to the \
    operator of an emergency vehicle?"
  assumed := "No: a `false` from `permits546` is not a finding that the act was unlawful."

def exclusiveList_ruling : Ruling exclusiveList where
  citation := "City of Austin v. Powell, No. 22-0662, slip op. at 19 (Tex. Dec. 31, 2024)"
  opinion := 11070266
  court := .highest
  words := "The statute as a whole therefore confirms § 546.001’s role as identifying some \
    particularly important and common examples of permissible emergency-response actions, which \
    does not convey that those examples constitute an exclusive list."
  holding := "The enumerated acts are safe harbors, not the only things an emergency responder \
    may do; § 545.062(a), a rule of general application, is not a law 'applicable to emergency \
    action' under Civil Practice and Remedies Code § 101.055(2)."
  changed := false
  currency := "§ 546.001 has not been amended since its enactment in 1995."

/-- `supportsJuryInstruction`. -/
def juryInstruction : OpenQuestion where
  sections := [(.TN, "724.061")]
  question := "Does § 724.061 support instructing the jury that it may consider the defendant's \
    refusal?"
  assumed := "No: it makes the evidence admissible and no more."

def juryInstruction_ruling : Ruling juryInstruction where
  citation := "Bartlett v. State, 270 S.W.3d 147, 153 (Tex. Crim. App. 2008)"
  opinion := 9656834
  court := .highest
  words := "That the statute expressly makes the evidence admissible does not, by itself, also \
    authorize the trial court to single it out for the jury’s particular attention."
  holding := "An instruction that the jury may consider a refusal is an impermissible comment on \
    the weight of the evidence; § 724.061 does not authorize it."
  changed := false
  currency := "§ 724.061 has not been amended since its enactment in 1995."

end CaseLaw

end TxLaw.Rules.TN.RoadRulesArrestAndLicenseAppeals
