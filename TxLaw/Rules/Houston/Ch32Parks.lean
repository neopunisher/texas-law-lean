import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 32: parks and recreation

Written from the printed code (Supplement No. 92; Chapter 32 as amended in its
entirety by Ord. No. 2016-65, article V added by Ord. No. 2022-812, article XII
as last amended by Ord. No. 2023-648), in three passes:

1. **Types** – a time of day in minutes, the facts of a park use, a park event,
   a vendor, a youth program.
2. **The text, clause by clause** – park revenues (§ 32-7), concessions
   (§ 32-8), the use-of-parks offenses and park hours (§§ 32-26 to 32-41), park
   events (§§ 32-59 to 32-70), nature preserves (§§ 32-117 to 32-127), the zoo
   (§§ 32-150 to 32-155), the parks board (§§ 32-201 to 32-212), park food
   vendors (§§ 32-222 to 32-240), the Miller Theatre Advisory Board (§§ 32-243
   to 32-252), youth program standards of care (§§ 32-261 to 32-292), and
   Buffalo Bayou and Memorial Parks (§§ 32-300 to 32-312).
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Broken references in article V.** § 32-126 speaks of a wetland "established
  under section 32-126", itself; the wetland is established under § 32-125
  (`wetland_hearing_self_reference`). § 32-127 punishes violations of "section
  32-123 and 32-126(b)", but § 32-126 has no subsections
  (`penalty_cites_missing_subsection`); § 32-126 binds only city council, and
  the subsection with duties for "All persons constructing stormwater
  wetlands" is § 32-125(b), the likely intended target. § 1-6 still punishes
  the rest, since § 32-127 also declares "any provision of this article"
  unlawful.
* **§ 32-124 exempts from itself.** "The provisions of this section shall not
  apply to persons or groups which have been issued a permit"; the section
  states no other provision, so the exemption is empty. Read as "this article"
  (or § 32-123, whose (b) opens "Except as may be specifically authorized by a
  permit ... issued in accordance with section 32-124"), it has content
  (`permit_section_self_exempt`).
* **"MPC" is never defined.** § 32-311 defines "MPC Areas" as the areas MPC
  operates, and § 32-312 gives MPC the director's powers, but no section says
  who MPC is (`mpc_undefined`).
* **Three spellings of one park.** § 32-35 names "Keith Weiss Park", § 32-37
  "Keith Wiess Park", and § 32-118 "Keith-Wiess Park"
  (`keith_wiess_spellings`).
* **Firearm "display".** § 32-34 makes it unlawful to "display ... [a] pistol
  ... in, on, along or across the parks". Local Government Code § 229.001(a)
  bars city rules on carrying or possessing firearms; (b)(5) lets a city
  regulate carrying in a public park "other than a handgun carried by a person
  not otherwise prohibited by law". Read as reaching a lawfully carried
  handgun, the display clause is outside every exception
  (`display_clause_meets_preemption`); recorded as an open question.
  § 229.001(c) takes (b)(5) away for sporting-event carry and for handgun
  license holders, while (b)(8) still lets the city regulate a minor's carrying
  of an air gun (`stateLeavesRoom`).
* **§ 32-65 alternatives.** The director must suggest other areas when a park
  use permit is denied under items b, d, e, f, g or h, but not under a., "The
  proposed designated area has been previously reserved"
  (`no_alternatives_when_reserved`).
* **Revocation appeals have no stated clock.** § 32-67(a) lets an applicant
  appeal "the denial or revocation" within ten business days "of the date of
  receipt of the denial"; the words give a revocation no starting point
  (`revocation_appeal_no_start`). Read by analogy, the ten days would run from
  receipt of the revocation, but the text does not say so.
* **Zoo keepers have no exception to §§ 32-154 and 32-155.** § 32-151 and
  § 32-153 exempt "authorized zoo personnel"; § 32-154 (entering an animal
  confinement area) excepts only the children's zoo contact areas, and § 32-155
  (feeding) only the designated public feeding areas. On the words, a keeper
  entering an enclosure or feeding an animal commits an offense
  (`keepers_no_exception`). No court would likely read them so (the
  absurd-results rule), but the text gives no exception.
* **A food truck answers to two sections.** A food truck is a "park food service
  establishment" (§ 32-222), so § 32-223(b)'s permit rule reaches it as well as
  § 32-240's ban. § 32-240(b)'s defenses (special event permit, procurement
  contract) are "to prosecution under this section" only; § 32-223(c)'s sole
  defense is a council concession contract. On the words, a food truck at a
  chapter 25 special event still needs a § 32-223 permit
  (`food_truck_two_offenses`).
* **"Should possess".** §§ 32-271 to 32-276 say each position "will be required
  to have the minimum qualifications outlined in this section", then that the
  holder "should possess" them. Recorded as an open question.
* **Firearm display, § 32-26 music.** See the open questions below; § 32-26's
  "other than for his own enjoyment, provided that such person shall not
  thereby encroach" is modelled as an exception (`articleIIOffense`).

Consistency checks proved: the parks board's three term groups partition
positions 1 to 20 and expire in each of three successive years
(`parks_board_positions_partition`, `every_year_one_group`); vendor hours sit
inside park hours (`vendor_hours_within_park_hours`); a hearing request under
§ 32-232(b) is possible after any mailed notice (`mailed_notice_leaves_time`).

Choices, each marked "**A choice:**" where made: "between the hours of A and B"
includes both ends; "within N days" includes day N, and "within 20 feet"
includes 20 feet. Choices a court could answer also have a stub in `CaseLaw`.

Not modelled: the director's rules (§§ 32-5, 32-25, 32-241), which are not in
the Code; the purposes and duties of offices and boards (§§ 32-2 to 32-6,
32-86, 32-87, 32-116, 32-119, 32-206, 32-248); judgment standards, which are
Bool inputs. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch32Parks

open TxLaw TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections the chapter cites: polling places (Election Code
ch. 43, subch. B, § 43.031), the park board powers borrowed from Local
Government Code ch. 306 (§ 306.001), the service animal definition (Human
Resources Code § 121.002), the youth-program standards of care exemption the
article XII editor's note names (Human Resources Code § 42.041); and the state
firearm preemption § 32-34 is read against (Local Government Code § 229.001). -/
def cites : List (Code × String) :=
  [(.EL, "43.031"), (.LG, "306.001"), (.HR, "121.002"), (.HR, "42.041"), (.LG, "229.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["32-1", "32-7", "32-8", "32-10", "32-11", "32-26", "32-27", "32-28", "32-29", "32-30",
   "32-31", "32-32", "32-33", "32-34", "32-35", "32-36", "32-37", "32-38", "32-39", "32-40",
   "32-41", "32-59", "32-60", "32-61", "32-62", "32-64", "32-65", "32-66", "32-67", "32-67.1",
   "32-68", "32-69", "32-70", "32-117", "32-118", "32-121", "32-122", "32-123", "32-124",
   "32-125", "32-126", "32-127", "32-150", "32-151", "32-152", "32-153", "32-154", "32-155",
   "32-201", "32-202", "32-204", "32-205", "32-207", "32-210", "32-211", "32-212", "32-222",
   "32-223", "32-226", "32-227", "32-228", "32-230", "32-231", "32-232", "32-240", "32-243",
   "32-244", "32-246", "32-247", "32-252", "32-261", "32-262", "32-263", "32-264", "32-271",
   "32-272", "32-273", "32-275", "32-276", "32-281", "32-284", "32-285", "32-291", "32-292",
   "32-300", "32-301", "32-302", "32-311", "32-312", "26-91"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types

Minutes after midnight are Common's `hm`: `hm 23 0` is 11:00 p.m. -/

/-! ## 2. The text -/

/-! ### Article I: revenues, concessions, natural areas, dogs -/

/-- § 32-7(a): "any amount of money in the fund's current fiscal yearend fund
balance that is in excess of four months of the average of the previous three
fiscal years' audited expenditures less debt ... may be appropriated by city
council and transferred to the General Fund". Cents; the three years'
expenditures net of debt are summed first. -/
def transferable (balance expendituresLessDebt3yrs : Cents) : Cents :=
  balance - expendituresLessDebt3yrs / 3 * 4 / 12

/-- § 32-7(b): "100 percent of the revenues ... from all city-owned golf
facilities ... shall be deposited into the parks golf special fund", unless an
ordinance provides otherwise (as § 32-312(3) does for Memorial Park). -/
def golfFundShare : Nat := 100

/-- § 32-8(b): the director may consent in writing "if the right is nonexclusive
and of six months' duration or less. Any other consent shall be effective only if
granted by an express written contract ... executed by the mayor pursuant to an
ordinance". -/
inductive ConsentBy where
  | director | councilContract
  deriving DecidableEq, Repr

/-- § 32-8(b): who may consent to a concession. -/
def consentBy (exclusive : Bool) (months : Nat) : ConsentBy :=
  if !exclusive && months ≤ 6 then .director else .councilContract

/-- § 32-8(a): no one may sell, exhibit, or run a fee-charging activity in a park
"without first obtaining the written consent of the director", except as
specifically authorized elsewhere in the Code. -/
def concessionUnlawful (feeOrSaleActivity hasConsent authorizedElsewhere : Bool) : Bool :=
  feeOrSaleActivity && !hasConsent && !authorizedElsewhere

/-- § 32-10: maintaining or adopting a "natural area" needs an application and a
permit from the director. -/
def naturalAreaUnlawful (maintainsOrAdopts hasPermit : Bool) : Bool :=
  maintainsOrAdopts && !hasPermit

/-- § 32-11(b): "It is a defense to prosecution under any provision of chapter 6
... relating to being or running at large of a dog that the dog and its owner
or handler were in a designated off-leash dog recreation area"; the dog "must
remain under the immediate personal supervision and command of their owner or
handler" to be free of impoundment. -/
def offLeashDefense (inDesignatedArea : Bool) : Bool := inDesignatedArea

/-- § 32-11(b): free of impoundment only when also supervised. -/
def offLeashImpoundable (inDesignatedArea supervised : Bool) : Bool :=
  !(inDesignatedArea && supervised)

/-! ### Article II: use of parks -/

/-- § 32-1 "Members of the public shall include all persons other than (1) those
engaged in park maintenance and construction under authority of the city, and
(2) officers, employees, and agents of government while engaged in the
performance of their duties". -/
def memberOfPublic (cityMaintenance govOnDuty : Bool) : Bool := !cityMaintenance && !govOnDuty

/-- § 32-41(a): parks are open to members of the public "between the hours of
6:00 a.m. and 11:00 p.m." unless other hours are posted or permitted. These are
the general hours: (a) excepts "overnight camping areas designated by the
director" (`afterHoursOffense`). **A choice:** both ends included. -/
def parkOpen (minute : Nat) : Bool := inWindow (hm 6 0) (hm 23 0) minute

/-- § 32-41(b): unlawful "to remain within any park ... outside the hours
designated or permitted for its use who fails to leave immediately after being
requested to do so". (a) takes "overnight camping areas designated by the
director" out of the hours. (c) does not prohibit traffic on sidewalks,
roadways and trails "unless such use is prohibited pursuant to section 26-91"
(`prohibited2691`: a vehicle on posted restricted city property without written
permission). § 32-39: the article does not apply to "workmen of the city and its
agents and contractors in the lawful discharge of their respective duties"
(`cityWorkman`). **A choice:** (b) says "any person", but the hours it refers to
are those (a) sets for "members of the public", so those § 32-1 leaves out of
that term are not reached (`CaseLaw.afterHoursAnyPerson`). (a)'s general hours
give way where "other public use or visitation hours have been posted":
`otherHoursPermit` says posted or permitted hours cover this minute,
`outsidePostedHours` that hours posted for this park leave it out. -/
def afterHoursOffense (minute : Nat) (otherHoursPermit cityMaintenance govOnDuty requested
    leftImmediately passingThrough : Bool)
    (inDesignatedCampArea prohibited2691 cityWorkman outsidePostedHours : Bool := false) : Bool :=
  memberOfPublic cityMaintenance govOnDuty && !cityWorkman && !inDesignatedCampArea &&
  (!parkOpen minute || outsidePostedHours) && !otherHoursPermit && requested && !leftImmediately &&
  !(passingThrough && !prohibited2691)

/-- What a person does in a park, for §§ 32-26 to 32-40. Judgment standards and
director designations are Bool inputs. -/
structure ParkUse where
  /-- § 32-26: plays music or amplifies sound in violation of chapter 30 -/
  musicViolatingCh30 : Bool := false
  /-- § 32-26: "other than for his own enjoyment, provided that such person shall
  not thereby encroach upon the use and enjoyment of the parks by others" -/
  ownEnjoymentNoEncroach : Bool := false
  /-- § 32-27: a glass receptacle, and whether it is an excepted kind -/
  glass : Bool := false
  glassExcepted : Bool := false
  /-- § 32-28 -/
  camps : Bool := false
  inDesignatedCampArea : Bool := false
  /-- § 32-29 -/
  parksOutsideDesignatedArea : Bool := false
  drivesOffParkRoad : Bool := false
  heavyOrCommercialVehicle : Bool := false
  /-- § 32-29(b): "golf carts operated upon golf course cart paths" -/
  golfCart : Bool := false
  onGolfCartPath : Bool := false
  /-- § 32-29(b): a bike, or a powered "personal assistance mobility device ...
  used by an individual with mobility impairment", "operated upon designated
  park roads authorized for such use by the director" -/
  bikeOrMobilityDevice : Bool := false
  onAuthorizedParkRoad : Bool := false
  /-- § 32-30 -/
  ridesAnimalOffBridlePath : Bool := false
  /-- § 32-31 -/
  harmsAnimal : Bool := false
  /-- § 32-32 -/
  postsStructureOrSign : Bool := false
  authorizedByRule : Bool := false
  /-- § 32-33 -/
  onBorderOrBed : Bool := false
  /-- § 32-36 -/
  ballGameOutsideGrounds : Bool := false
  /-- § 32-37: a vessel on a park lake other than Lake Houston, and whether an
  exception applies (toy boat, department project, authorized canoeing) -/
  vesselOnLake : Bool := false
  vesselExcepted : Bool := false
  /-- director's written permission (§§ 32-26, 32-27) -/
  directorPermission : Bool := false
  /-- § 32-39: city workman in the lawful discharge of duty -/
  cityWorkman : Bool := false
  deriving DecidableEq, Repr

/-- §§ 32-26 to 32-37 (other than 32-34 and 32-35) and § 32-40: an offense under
article II. § 32-39: "The provisions of this article shall not be construed to
apply to workmen of the city and its agents and contractors". § 32-29(b): "This
section shall not apply to golf carts operated upon golf course cart paths or
bikes and personal assistance mobility devices operated upon designated park
roads authorized for such use by the director". **A choice:** "This section" is
taken at its word, so the exemption, though printed in (b), reaches (a)'s parking
ban too, and a cart or bike parked on its path or road counts as "operated upon"
it (`CaseLaw.golfCartParking`). -/
def articleIIOffense (u : ParkUse) : Bool :=
  !u.cityWorkman &&
  ((u.musicViolatingCh30 && !u.directorPermission && !u.ownEnjoymentNoEncroach) ||
   (u.glass && !u.glassExcepted && !u.directorPermission) ||
   (u.camps && !u.inDesignatedCampArea) ||
   (!((u.golfCart && u.onGolfCartPath) || (u.bikeOrMobilityDevice && u.onAuthorizedParkRoad)) &&
     (u.parksOutsideDesignatedArea || u.drivesOffParkRoad || u.heavyOrCommercialVehicle)) ||
   u.ridesAnimalOffBridlePath || u.harmsAnimal ||
   (u.postsStructureOrSign && !u.authorizedByRule) ||
   u.onBorderOrBed || u.ballGameOutsideGrounds ||
   (u.vesselOnLake && !u.vesselExcepted))

/-- § 32-27: the excepted glass: "baby bottles, baby food jars, glass lined vacuum
bottles and glass lined picnic beverage coolers". -/
def glassExceptions : List String :=
  ["baby bottle", "baby food jar", "glass lined vacuum bottle", "glass lined picnic beverage cooler"]

/-- § 32-34: what the section reaches with a weapon. -/
inductive WeaponAct where
  | hunt | shoot | fire | display | discharge
  deriving DecidableEq, Repr

/-- § 32-34: "unlawful for any person to hunt any animal or shoot, fire, display,
or discharge any air-gun, paint-ball gun, pistol, shotgun, rifle, or other
firearm or archery arrow in, on, along or across the parks"; except hunting the
director authorizes in Lake Houston Wilderness Park, and "designated target
ranges and other areas of the parks approved for such use". `authorizedHuntLHWP`:
the act is part of hunting "for wildlife management purposes in Lake Houston
Wilderness Park during designated seasons and times" that the director has
authorized. § 32-39: not city workmen, agents or contractors in the lawful
discharge of duty (`cityWorkman`). **A choice:** authorizing the hunt authorizes
the shooting, firing, discharging and displaying that the hunt consists of, not
only the word "hunt" (`CaseLaw.huntingProviso`); every act the section names is
treated alike, so the act does not change the answer. -/
def weaponOffense (_a : WeaponAct) (authorizedHuntLHWP onTargetRange : Bool)
    (cityWorkman : Bool := false) : Bool :=
  !cityWorkman && !onTargetRange && !authorizedHuntLHWP

/-- Local Government Code § 229.001(b)(2), (5), (8): a city may regulate the
discharge of firearms, the carrying of firearms in a public park "other than a
handgun carried by a person not otherwise prohibited by law from carrying a
handgun", and "the carrying of an air gun by a minor on ... public property"
(`minorWithAirGun`), which (c) does not touch.
§ 229.001(c): the (b)(5) park authority "does not apply" (1) to a weapon "in or
... carried to or from an area designated for use in a lawful hunting, fishing,
or other sporting event" and "of the type commonly used in the activity"
(`sportingEventCarry`), or (2) "to a person licensed to carry a handgun"
(`licensedCarrier`). Whether the state leaves the city room to reach this act.
**A choice:** (b)(6), firearm carry by a license holder "in accordance with
Section 411.209, Government Code", is read as giving no room for this ban. -/
def stateLeavesRoom (a : WeaponAct) (handgunLawfullyCarried : Bool)
    (licensedCarrier sportingEventCarry minorWithAirGun : Bool := false) : Bool :=
  match a with
  | .shoot | .fire | .discharge | .hunt => true
  | .display => minorWithAirGun ||
      (!handgunLawfullyCarried && !licensedCarrier && !sportingEventCarry)

/-- § 32-35: "It shall be unlawful for any person to catch fish within the parks"
with the affirmative defense of (1) a permitted area of the named parks, or
(2) "Twelve years of age or less or 65 years of age or more" fishing in a
designated children's and elderly water. -/
def fishingDefense (inPermittedArea : Bool) (age : Nat) (designatedWater : Bool) : Bool :=
  inPermittedArea || ((age ≤ 12 || 65 ≤ age) && designatedWater)

/-- The parks named in § 32-35(1), as printed. -/
def fishingParks : List String :=
  ["Lake Houston", "Lake Houston Wilderness Park", "Cullinan Park Oyster Creek", "Keith Weiss Park"]

/-- The parks named in § 32-37(a) for canoeing, as printed. -/
def canoeParks : List String := ["Cullinan Park", "Lake Houston Wilderness Park", "Keith Wiess Park"]

/-- § 32-38(b): failing to depart after notice from the director, department
staff or police of a failure to comply with law or departmental rules. § 32-39:
not city workmen, agents or contractors in the lawful discharge of duty. -/
def failsToDepart (noticeGiven departed : Bool) (cityWorkman : Bool := false) : Bool :=
  !cityWorkman && noticeGiven && !departed

/-! ### Article III: park events -/

/-- § 32-60 "Park event means: (1) Any group activity or organized event of more
than 75 people ...; or (2) Any group activity or organized event that involves
the reservation or temporary exclusive use of a designated area". -/
def parkEvent (people : Nat) (reservesArea : Bool) : Bool := 75 < people || reservesArea

/-- § 32-61(a): unlawful "to conduct a park event without first having secured a
park use permit", "Except as otherwise specifically authorized in this Code"
(`authorizedElsewhere`); (b) a special event permit under chapter 25 instead
when city services are significantly needed. § 32-59(b): "nothing in this
article shall be construed to prevent members of the public from assembling in
parks for the purpose of engaging in lawful activities without holding a
permit". **A choice:** (b) protects assembly that is not a park event; a lawful
gathering that meets § 32-60 is still unlawful to conduct without a permit
(`CaseLaw.assemblyWithoutPermit`). -/
def eventUnlawful (people : Nat) (reservesArea hasPermit : Bool)
    (authorizedElsewhere : Bool := false) : Bool :=
  parkEvent people reservesArea && !hasPermit && !authorizedElsewhere

/-- § 32-62(b): "The first in time shall be the first in right, provided that if
two or more conflicting applications are received simultaneously, then the
precedence shall be determined by an impartial means of chance." Returns the
winner when times differ; `none` when chance decides. -/
def precedence (timeA timeB : Nat) : Option Bool :=
  if timeA < timeB then some true else if timeB < timeA then some false else none

/-- § 32-64(2) a.–m.: the grounds for denial. -/
inductive DenialGround where
  | a | b | c | d | e | f | g | h | i | j | k | l | m
  deriving DecidableEq, Repr

/-- § 32-65: "If the denial is based upon subitems b, d, e, f, g, or h ..., the
director shall advise the applicant of alternative designated areas". -/
def mustOfferAlternatives : DenialGround → Bool
  | .b | .d | .e | .f | .g | .h => true
  | _ => false

/-- § 32-64: issue if all requirements are met; otherwise deny on any ground. -/
def permitIssues (grounds : List DenialGround) : Bool := grounds.isEmpty

/-- § 32-66: the director "shall require traffic or security precautions" if the
event "may reasonably be expected to result in injury ... or create a riot or
disturbance". -/
def securityPrecautionsRequired (riskFound : Bool) : Bool := riskFound

/-- § 32-66: "In such case, the director may issue the park use permit upon
condition that the applicant must submit a written traffic or security
proposal". The director "shall not consider the content of expression ... in
determining whether the provision of any traffic or security proposal shall be
required". Whether the director may impose that condition. -/
def proposalConditionAllowed (riskFound contentConsidered : Bool) : Bool :=
  riskFound && !contentConsidered

/-- What § 32-67 appeals from. -/
inductive Decision where
  | denial | revocation
  deriving DecidableEq, Repr

/-- § 32-67(a): appeal "within ten business days of the date of receipt of the
denial"; the hearing "within ten business days of the receipt of such request";
(b) the decision "within five business days after the date of the hearing".
The appeal deadline, in business days after receipt of `d`; `none` when the
text gives no starting point. -/
def appealDeadline : Decision → Option Nat
  | .denial => some 10
  | .revocation => none

/-- § 32-67: the longest the process can take from receipt of a denial to the
written decision, in business days. -/
def appealOutside : Nat := 10 + 10 + 5

/-- § 32-67.1: the permittee must (1) obey the permit, (2) clean and restore, and
(3) reimburse; (b) a deposit may be required. § 32-68: "Permits may not be
assigned or transferred under any circumstances." -/
def permitteeCompliant (obeys cleansAndRestores reimburses : Bool) : Bool :=
  obeys && cleansAndRestores && reimburses

/-- § 32-68: permits are never transferable. -/
def parkPermitTransferable : Bool := false

/-- § 32-69(c), § 32-70: where a participation or admission fee is charged (or
voluntary contributions received, "whether or not the contributions are wholly
voluntary"), the user fee is "the park user fee established by city council, if
any, plus the current percentage approved by the mayor and city council of the
gross revenue". Cents; percent in hundredths of a percent. -/
def userFee (baseFee grossRevenue : Cents) (pctBasisPoints : Nat) : Cents :=
  baseFee + grossRevenue * pctBasisPoints / 10_000

/-- § 32-69(f): the director "may waive park user fees for any city-sponsored or
cosponsored function". -/
def feeOwed (baseFee grossRevenue : Cents) (pctBasisPoints : Nat) (citySponsoredWaived : Bool) : Cents :=
  if citySponsoredWaived then 0 else userFee baseFee grossRevenue pctBasisPoints

/-! ### Article V: nature preserves -/

/-- § 32-117: the article does not bind "Department staff, county staff, and
other authorized persons working under staff supervision" on director approved
management plans (`staffOrSupervisedOnPlan`), city or county employees on duty,
others authorized to do rescue, medical or veterinary services, or "vendors or
others on preserve related business, when authorized by the director"
(`authorizedOnBusiness`). -/
def preserveRulesApply (staffOrSupervisedOnPlan employeeOnDuty rescueOrVet
    authorizedOnBusiness : Bool) : Bool :=
  !(staffOrSupervisedOnPlan || employeeOnDuty || rescueOrVet || authorizedOnBusiness)

/-- § 32-118: "A Service Animal does not include emotional support animals,
comfort animals, and therapy dogs." -/
inductive DogKind where
  | service | searchAndRescue | emotionalSupport | comfort | therapy | pet
  deriving DecidableEq, Repr

/-- § 32-123(b)(3)b.: "Dogs are restricted to designated trails, except service
dogs or dogs assisting in official search and rescue activities." -/
def dogMayLeaveTrail : DogKind → Bool
  | .service | .searchAndRescue => true
  | _ => false

/-- § 32-121(b): roads and lighting "constructed prior to October 12, 2022, are
allowed". Days on the `Day` count. -/
def existingImprovementAllowed (built : Day) : Bool := decide (built < date 2022 10 12)

/-- § 32-121(a): development "including and limited to designated trails,
noninvasive benches, signage, bird-friendly lighting, trash cans, and
constructed stormwater wetlands built as required by section 32-125". -/
inductive Amenity where
  | trail | bench | signage | birdFriendlyLighting | trashCan | stormwaterWetland | other
  deriving DecidableEq, Repr

/-- § 32-121(a): whether an amenity may be developed. A stormwater wetland only
if "built as required by section 32-125" (`wetlandBuiltAsRequired`: its
approvals, hearing and design requirements were met). -/
def amenityAllowed (a : Amenity) (wetlandBuiltAsRequired : Bool := false) : Bool :=
  match a with
  | .other => false
  | .stormwaterWetland => wetlandBuiltAsRequired
  | _ => true

/-- § 32-122: boundary markers "at intervals of approximately 330 feet if
feasible". The number for a perimeter, one per started interval. -/
def boundaryMarkers (perimeterFt : Nat) : Nat := (perimeterFt + 329) / 330

/-- The uses § 32-123(b) restricts. -/
structure PreserveUse where
  /-- (1) constructs a structure or building, or develops the natural habitat -/
  builds : Bool := false
  /-- (1) "except as provided by section 32-121 and section 32-125": what is
  being built, if it is one of § 32-121(a)'s amenities -/
  amenity : Option Amenity := none
  wetlandBuiltAsRequired : Bool := false
  /-- (1), § 32-121(c): the construction is what an existing agreement or easement
  provides for: "Existing agreements and easements are allowed under this
  article, including Harris County Flood Control District and utility
  easements" -/
  underExistingAgreement : Bool := false
  /-- (2) the person, or an animal the person allows, enters the waters -/
  entersWater : Bool := false
  /-- (2) "except as provided by section 32-37": such as canoeing or kayaking
  § 32-37 allows, in compliance with the director's rules -/
  waterUseUnder3237 : Bool := false
  offTrail : Bool := false
  dog : Option DogKind := none
  dogOffTrail : Bool := false
  mountainBikeOutsideEisenhower : Bool := false
  bikesOffTrail : Bool := false
  /-- (5) the dog's owner or custodian does not immediately pick up its
  droppings (§ 6-24) -/
  leavesDogDroppings : Bool := false
  newUtilityOutsideCorridor : Bool := false
  /-- (6) installs or removes lines within an existing utility corridor,
  easement or right-of-way, and whether the director approved in writing -/
  changesExistingLines : Bool := false
  directorWrittenApproval : Bool := false
  defaces : Bool := false
  removesWildlife : Bool := false
  /-- (8) releases, abandons, places, buries or otherwise disposes of a live
  animal, carcass or remains -/
  disposesOfAnimal : Bool := false
  /-- (8) "except as provided by section 32-35" -/
  lawfulFishing : Bool := false
  feedsWildlife : Bool := false
  removesArtifacts : Bool := false
  depositsMaterial : Bool := false
  grazesLivestock : Bool := false
  /-- 32-123(b) opening: "Except as may be specifically authorized by a permit" -/
  permitted : Bool := false
  deriving DecidableEq, Repr

/-- § 32-123(b)(1)–(12): a nature preserve offense. (1) excepts what §§ 32-121
and 32-125 provide: (a)'s amenities and (c)'s existing agreements and easements.
**A choice:** § 32-121(a) names kinds of development, not who may build them, so
an amenity of a listed kind is excepted whoever builds it
(`CaseLaw.preserveAmenityBuilder`). -/
def preserveOffense (u : PreserveUse) : Bool :=
  !u.permitted &&
  ((u.builds && !u.underExistingAgreement &&
     !(match u.amenity with | some k => amenityAllowed k u.wetlandBuiltAsRequired | none => false)) ||
   (u.entersWater && !u.waterUseUnder3237) || u.offTrail ||
   (u.dogOffTrail && !(match u.dog with | some k => dogMayLeaveTrail k | none => false)) ||
   u.mountainBikeOutsideEisenhower || u.bikesOffTrail || u.leavesDogDroppings ||
   u.newUtilityOutsideCorridor || (u.changesExistingLines && !u.directorWrittenApproval) ||
   u.defaces || ((u.removesWildlife || u.disposesOfAnimal) && !u.lawfulFishing) || u.feedsWildlife ||
   u.removesArtifacts || u.depositsMaterial || u.grazesLivestock)

/-- § 32-124, as printed: "The provisions of this section shall not apply to
persons or groups which have been issued a permit". The section's own
provisions, other than this sentence and its examples: none. -/
def section124OwnRules : List String := []

/-- § 32-125(a): preserves that "encompass existing tributaries or channels may
be considered" (`encompassesTributary`); wetlands "will only be considered ...
if there is no feasible and prudent alternative ... and if there is no existing
restrictions", with director and council approval after a § 32-126 hearing; (b) plans, design, vegetation
from Appendix A and vendors approved by the director. -/
def wetlandMayBeApproved (encompassesTributary noAlternative noRestrictions directorOK
    councilOK hearingHeld appendixAPlants : Bool) : Bool :=
  encompassesTributary && noAlternative && noRestrictions && directorOK && councilOK &&
  hearingHeld && appendixAPlants

/-- § 32-126: notice "published in a local daily newspaper ... not later than the
seventh day before the date of the hearing". -/
def hearingNoticeTimely (publishDay hearingDay : Nat) : Bool := daysBefore 7 ⟨publishDay⟩ ⟨hearingDay⟩

/-- The section § 32-126 names as the one the wetland is "established under". -/
def wetlandEstablishedUnder : String := "32-126"

/-- The provisions § 32-127 names for its penalty. -/
def penaltyNames : List String := ["32-123", "32-126(b)"]

/-- The subsections § 32-126 has. -/
def subsections126 : List String := []

/-- § 32-127, read with § 1-6: "shall be punished as provided in section 1-6",
at most $500; "Each violation shall constitute and be punishable as a separate
offense." -/
def preserveMaxFine (violations : Nat) : Cents := generalFineCap * violations

/-! ### Article VI: the zoo -/

/-- §§ 32-150, 32-151: entering zoo grounds "at any time other than during those
times during which the zoo is open", set by the managing organization; not
"properly authorized zoo personnel". -/
def zooEntryUnlawful (openNow zooPersonnel : Bool) : Bool := !openNow && !zooPersonnel

/-- §§ 32-152 to 32-155: bringing an animal without the zoo manager's permission;
throwing an object into an enclosure (not authorized foodstuffs, not staff:
§ 32-153 "shall not apply to authorized zoo personnel"); entering an enclosure
(§ 32-154: excepting only "the authorized contact areas within the children's
zoo at such times when the said children's zoo is open"); feeding (§ 32-155:
"Except in designated areas overseen by zoo staff and set aside for feeding
animals with foodstuffs sold by the zoo"). §§ 32-154 and 32-155 name no staff
exception, so `isStaff` excuses only the throwing offense. -/
def zooOffense (bringsAnimal managerPermission throwsObject authorizedFood isStaff
    entersEnclosure childrensZooOpenContact feeds designatedFeeding : Bool) : Bool :=
  (bringsAnimal && !managerPermission) ||
  (throwsObject && !authorizedFood && !isStaff) ||
  (entersEnclosure && !childrensZooOpenContact) ||
  (feeds && !designatedFeeding)

/-! ### Article VIII: Houston Parks Board LGC, Inc. -/

/-- § 32-201: "which shall consist of 20 members". -/
def parksBoardMembers : Nat := 20

/-- § 32-202(1)–(3): the three position groups, expiring January 1 of 2007, 2006
and 2005 "and on the same date in each third successive year thereafter". -/
def group1 : List Nat := [1, 2, 3, 10, 13, 16, 19]
/-- § 32-202(2): positions 4, 5, 6, 11, 14, 17 and 20. -/
def group2 : List Nat := [4, 5, 6, 11, 14, 17, 20]
/-- § 32-202(3): positions 7, 8, 9, 12, 15 and 18. -/
def group3 : List Nat := [7, 8, 9, 12, 15, 18]

/-- § 32-202: the first expiration year of each group. -/
def firstExpiry (g : Nat) : Nat := if g = 1 then 2007 else if g = 2 then 2006 else 2005

/-- § 32-202: the groups whose terms expire on January 1 of `year`. -/
def expiringGroups (year : Nat) : List Nat :=
  [1, 2, 3].filter fun g => firstExpiry g ≤ year && (year - firstExpiry g) % 3 == 0

/-- § 32-211: "A quorum ... not less than a majority" of the members. -/
def quorumFloor (members : Nat) : Nat := members / 2 + 1

/-- § 32-204: members "shall abstain from voting upon matters in which they have
or may have a conflict of interest". -/
def mayVote (conflict : Bool) : Bool := !conflict

/-- § 32-205: officers "hold office for one year or until a successor shall have
been elected and qualified". -/
def officerTermYears : Nat := 1

/-- § 32-207(d): removal of a trustee "upon at least 90 days written notice
(unless waived by the trustee)"; the notice "must be actually received by the
trustee being removed and must contain the appointment of a successor trustee
and the acceptance of the successor trustee endorsed on it"; the successor must
be "a bank with trust powers or a trust company" in the city "with a combined
capital and surplus of at least $20,000,000.00". **A choice:** the trustee's
waiver is of the notice, so it lifts the notice's receipt and contents as well
as the 90 days, and no requirement on the successor
(`CaseLaw.trusteeWaiver`). -/
def trusteeRemovalOK (noticeDays : Nat) (waived : Bool) (successorCapital : Cents)
    (inCity directorApproves received appointsSuccessor acceptanceEndorsed
    bankOrTrustCompany : Bool) : Bool :=
  directorApproves && (waived || (90 ≤ noticeDays && received && appointsSuccessor &&
    acceptanceEndorsed)) && bankOrTrustCompany && dollars 20_000_000 ≤ successorCapital && inCity

/-- § 32-210: "a fidelity bond in the amount of $10,000.00". -/
def fidelityBond : Cents := dollars 10_000

/-- § 32-212 (parks board) and § 32-252 (Miller board): removal causes, including
"Four consecutive absences from regular monthly meetings". The parks board adds
"Failure to obtain or keep in force a fidelity bond". -/
def removable (consecutiveAbsences : Nat) (conflictVote impairingConduct bondLapsed
    isParksBoard : Bool) : Bool :=
  4 ≤ consecutiveAbsences || conflictVote || impairingConduct || (isParksBoard && bondLapsed)

/-! ### Article IX: park food vendors -/

/-- § 32-222: "Food truck means a park food service establishment that is mounted
on wheels, designed to be readily movable, and propelled by a motor. Mobile food
unit means [one] ... propelled solely by human power. A food truck shall not be
considered a mobile food unit"; a concession stand "operates in a fixed
location". -/
inductive VendorUnit where
  | concessionStand | mobileFoodUnit | foodTruck
  deriving DecidableEq, Repr

/-- § 32-222: which kind a unit is. -/
def classify (onWheels motorized : Bool) : VendorUnit :=
  if !onWheels then .concessionStand else if motorized then .foodTruck else .mobileFoodUnit

/-- § 32-223(b), (c): operating a park food service establishment without a
permit, with the defense of "a concession contract approved by city council".
Every unit, a food truck included, is a park food service establishment. -/
def offense223 (hasPermit councilConcession : Bool) : Bool := !hasPermit && !councilConcession

/-- § 32-240: "It shall be unlawful for any person to operate a food truck in any
park", with the defenses of a special event permit, a procurement contract, or
a § 32-8(b) concession contract. -/
def offense240 (specialEvent procurement councilConcession : Bool) : Bool :=
  !(specialEvent || procurement || councilConcession)

/-- Article IX: a food truck answers to both § 32-223 and § 32-240; other units
to § 32-223 alone. -/
def vendorOffense (u : VendorUnit) (hasPermit councilConcession specialEvent procurement : Bool) :
    Bool :=
  match u with
  | .foodTruck => offense240 specialEvent procurement councilConcession ||
      offense223 hasPermit councilConcession
  | _ => offense223 hasPermit councilConcession

/-- § 32-226: qualification factors, judgment standards as Bool inputs. -/
def qualified (meetsArticle ch20Compliant noTrafficInterference noObstruction noLitter
    appropriate : Bool) : Bool :=
  meetsArticle && ch20Compliant && noTrafficInterference && noObstruction && noLitter && appropriate

/-- § 32-227: "The applicant receiving the highest overall rating shall be the
applicant selected". Index of the highest rating. **A choice:** the section
gives no tie-break; the first of tied applicants is returned
(`CaseLaw.vendorTie`). -/
def selected (ratings : List Nat) : Option Nat :=
  let best := ratings.foldl max 0
  ratings.findIdx? (· == best)

/-- § 32-228(c): a permit "cannot be assigned, sold, lent, leased, or otherwise
transferred even though the ownership ... may change"; § 32-230: the vendor
"must agree ... to indemnify". -/
def vendorPermitTransferable : Bool := false

/-- The facts of a vendor's operation, for § 32-231. -/
structure Vending where
  minute : Nat
  withinPermitHours : Bool
  /-- foot-candles beyond the park boundary, in hundredths -/
  spillFcHundredths : Nat
  /-- how far sound carries, in feet -/
  soundCarriesFt : Nat
  /-- radius kept clean, in feet -/
  cleanRadiusFt : Nat
  /-- amount of the bond, or of the "cash deposit or comprehensive public
  liability insurance for property damage" § 32-231(a)(26) lets the vendor
  substitute -/
  bond : Cents
  indemnityAgreed : Bool
  /-- mobile food unit: feet (whole, rounded up) from the nearest entrance,
  exit, hydrant, curb, other listed facility or other mobile food unit -/
  clearanceFt : Nat
  /-- percent of sidewalk width occupied -/
  sidewalkPct : Nat
  deriving DecidableEq, Repr

/-- § 32-231(a)(12): no operation "between the hours of 11:00 p.m. and 7 a.m.";
§ 32-231(b)(6) removal of mobile units over the same hours. **A choice:** both
ends are closed hours. -/
def vendorClosedHour (minute : Nat) : Bool := inWindow (hm 23 0) (hm 7 0) minute

/-- § 32-231(a)(5), (12), (13), (24), (26), § 32-230, and for a mobile food unit
§ 32-231(b)(4), (5): not over 0.5 foot-candles beyond the park; closed 11 p.m.
to 7 a.m.; no sound "beyond 20 feet"; litter-free "within 25 feet"; a $2,500
bond; indemnity; not "within 20 feet" of listed facilities or another unit, so
more than 20 feet away; no more than 40 percent of a sidewalk. Each failure is a
ground to suspend or revoke. **A choice:** "within 20 feet" includes 20 feet. -/
def vendingCompliant (v : Vending) (mobile : Bool) : Bool :=
  v.spillFcHundredths ≤ 50 && !vendorClosedHour v.minute && v.withinPermitHours &&
  v.soundCarriesFt ≤ 20 && 25 ≤ v.cleanRadiusFt && dollars 2_500 ≤ v.bond && v.indemnityAgreed &&
  (!mobile || (20 < v.clearanceFt && v.sidewalkPct ≤ 40))

/-- § 32-231(a)(26): after nonrenewal or cancellation of insurance "the vendor
shall then have five days to replace the coverage or the vendor's permit shall
be deemed revoked". Days without coverage, counted from the nonrenewal or
cancellation itself; the insurer notifies the city "ten days prior" to it. -/
def deemedRevoked (daysWithoutCoverage : Nat) : Bool := 5 < daysWithoutCoverage

/-- § 32-232(c): notices "shall be deemed delivered upon email notification,
personal delivery or three days after deposit" in the mail. -/
inductive Delivery where
  | email | personal | mail
  deriving DecidableEq, Repr

/-- § 32-232(c): the day a notice sent on `sent` is deemed delivered. -/
def deliveredDay (d : Delivery) (sent : Nat) : Nat :=
  match d with
  | .mail => sent + 3
  | _ => sent

/-- § 32-232(b): "ten days' written notice"; "If the vendor requests a hearing
prior to the expiration of that ten-day notice period"; otherwise the
suspension or revocation takes effect when the period ends. Days the vendor has
to ask, counted from delivery. -/
def requestWindow (d : Delivery) (sent : Nat) : Nat := (deliveredDay d sent + 10) - deliveredDay d sent

/-- § 32-232(a): after an immediate suspension, a hearing "within ten days after
the issuance of that order" on written petition. **A choice:** day 10 counts. -/
def summaryHearingTimely (orderDay hearingDay : Nat) : Bool := withinDaysStrict ⟨orderDay⟩ ⟨hearingDay⟩ 10

/-! ### Article XI: Miller Theatre Advisory Board -/

/-- § 32-244(a): "There shall be 21 voting members"; § 32-243: the ex officio
representatives have no vote and do not count for a quorum. -/
def millerVoting : Nat := 21

/-- § 32-244: four-year terms; the initial seven, seven and seven appointed "for
four-year terms, ... three-year terms, and ... two-year terms". The years after
the start in which some group's term ends. -/
def millerExpires (initialTerm year : Nat) : Bool :=
  initialTerm ≤ year && (year - initialTerm) % 4 == 0

/-- § 32-244(b): the initial groups' terms. -/
def millerInitialTerms : List Nat := [4, 3, 2]

/-- § 32-247: officers serve "for one year commencing on January 1 and ending on
December 31". § 32-246: members abstain on conflicts, as § 32-204. -/
def millerOfficerTermMonths : Nat := 12

/-! ### Article XII: youth recreation program standards of care -/

/-- § 32-261 "Participant means a youth (ages 5—13)". -/
def eligibleAge (age : Nat) : Bool := 5 ≤ age && age ≤ 13

/-- § 32-262(f): an applicant convicted of (1) an offense against a person or
family, (2) public indecency, (3) a controlled substance offense, (4) "Any
offense involving moral turpitude", or (5) any offense "that would potentially
put the city at risk" is not considered. -/
def disqualified (againstPerson indecency drugs moralTurpitude cityRisk : Bool) : Bool :=
  againstPerson || indecency || drugs || moralTurpitude || cityRisk

/-- § 32-263(d): the assistant director inspects an after-school site monthly
and the summer program twice; § 32-291(a) staff inspect weekly; § 32-292(c) the
extinguisher monthly, (b) a fire inspection annually; (d) fire drills "Once
every three months" after school and "Once during each program" in summer.
Inspections required over a span of `months` months of after-school program. -/
def afterSchoolInspections (months : Nat) : Nat := months

/-- § 32-292(d)(1): fire drills required over `months` months, one "every three
months". -/
def afterSchoolDrills (months : Nat) : Nat := months / 3

/-- § 32-264: "a parent must sign a registration form that contains" (1) name,
age, address, phone; (2) emergency contacts; (3) doctor; (4) a liability waiver.
§ 32-285(a): no transport without a signed registration/waiver form. -/
def mayEnroll (parentSigned identity emergency doctor waiver : Bool) : Bool :=
  parentSigned && identity && emergency && doctor && waiver

/-- § 32-285: transport needs the signed form on file; seatbelts "if provided". -/
def mayTransport (formFiled seatbeltsProvided wearing : Bool) : Bool :=
  formFiled && (!seatbeltsProvided || wearing)

/-- § 32-284: the five numbers posted by the telephone. -/
def postedNumbers : List String :=
  ["ambulance or EMS", "Houston Police Department", "Houston Fire Department",
   "department administrative office", "program site number and address"]

/-- §§ 32-271 to 32-276: the qualifications, as (months of experience, degree).
Degrees: 0 high school or GED, 1 associate's. -/
inductive Position where
  | facilityManager | programManager | supervisor | specialist | assistant
  deriving DecidableEq, Repr

/-- §§ 32-271 to 32-276: the experience and schooling each position should have. -/
def qualification : Position → Nat × Nat
  | .facilityManager => (24, 1)
  | .programManager => (24, 1)
  | .supervisor => (24, 1)
  | .specialist => (3, 1)
  | .assistant => (3, 0)

/-- § 32-281: "the standard ratio of participants to staff is 25 to 1, based on
average daily attendance. For a field trip ... 10 to 1". Staff needed. -/
def staffNeeded (attendance : Nat) (fieldTrip : Bool) : Nat :=
  let r := if fieldTrip then 10 else 25
  (attendance + r - 1) / r

/-! ### Articles XIII and XIV: Buffalo Bayou and Memorial Parks -/

/-- §§ 32-301(f), (g), 32-302(b), (c): skateboarding and scooters are prohibited in
Buffalo Bayou Park except the Jamail Skateboard Park and Skater's Alley, and in
Buffalo Bayou East Park except designated areas; swimming is prohibited in both. -/
def bayouOffense (skating inSkateArea swimming : Bool) : Bool :=
  (skating && !inSkateArea) || swimming

/-- § 32-302(a)(5): the BBP must present its meter plan to council "no less than
90 days before the first parking meter is installed". -/
def meterPlanTimely (presentedDay installDay : Nat) : Bool := daysBefore 90 ⟨presentedDay⟩ ⟨installDay⟩

/-- §§ 32-302(a)(6), 32-312(7): meter revenue "shall be first expended to defray
costs associated with debt service of those meters, and all remaining funds
shall be allocated" to the conservancy. Returns (debt service, conservancy). -/
def meterSplit (revenue debtService : Cents) : Cents × Cents :=
  (min revenue debtService, revenue - debtService)

/-- § 32-311: the terms the article defines. -/
def memorialDefined : List String := ["Memorial Park", "Memorial Park Agreement", "MPC Areas"]

/-- § 32-301(c) and § 32-312(2): revenues in these parks go to the operator
"Notwithstanding section 32-7(a)". Who receives a park's revenue. -/
inductive Payee where
  | parksSpecialRevenueFund | bbp | mpc
  deriving DecidableEq, Repr

/-- §§ 32-7(a), 32-301(c), 32-302(a)(2), 32-312(2): the payee of park revenues. -/
def revenuePayee (buffaloBayou memorialMPCArea : Bool) : Payee :=
  if buffaloBayou then .bbp else if memorialMPCArea then .mpc else .parksSpecialRevenueFund

/-! ### Penalty -/

/-- § 1-6(a), which governs every chapter 32 offense: "a fine of not exceeding
$500.00"; "Each day any violation ... shall continue shall constitute a separate
offense." That is Common's `generalMaxFine`. -/
example : generalMaxFine 1 = dollars 500 := rfl

/-! ## 3. Statements and proofs -/

/-- § 32-126 names itself as the section a wetland is established under; the
section that establishes the wetland guidelines is § 32-125. -/
theorem wetland_hearing_self_reference :
    wetlandEstablishedUnder = "32-126" ∧ wetlandEstablishedUnder ≠ "32-125" := by decide

/-- § 32-127 names "32-126(b)", and § 32-126 has no subsections. § 32-126 binds
only city council; § 32-125(b), which binds "All persons constructing
stormwater wetlands", is the likely intended target. -/
theorem penalty_cites_missing_subsection :
    "32-126(b)" ∈ penaltyNames ∧ subsections126 = [] := by decide

/-- § 32-124 exempts permit holders from "this section", which has no rules of
its own to exempt them from. -/
theorem permit_section_self_exempt : section124OwnRules.length = 0 := rfl

/-- Read through § 32-123(b)'s own opening, a permit does lift the preserve
rules: the same off-trail entry is an offense without one and not with one. -/
example : preserveOffense { offTrail := true } = true ∧
    preserveOffense { offTrail := true, permitted := true } = false := by decide

/-- "MPC" is used in § 32-312 but § 32-311 defines only "MPC Areas". -/
theorem mpc_undefined : "MPC" ∉ memorialDefined ∧ "MPC Areas" ∈ memorialDefined := by decide

/-- One park, three spellings: § 32-35's "Keith Weiss Park" matches neither
§ 32-37's "Keith Wiess Park" nor § 32-118's "Keith-Wiess Park". -/
theorem keith_wiess_spellings :
    "Keith Weiss Park" ∈ fishingParks ∧ "Keith Weiss Park" ∉ canoeParks ∧
    "Keith Wiess Park" ∈ canoeParks ∧ "Keith-Wiess Park" ∉ canoeParks := by decide

/-- Displaying a lawfully carried handgun in a park is a § 32-34 offense on the
section's words, and none of Local Government Code § 229.001(b)'s exceptions
leaves the city room to reach it; discharging one is both. -/
theorem display_clause_meets_preemption :
    weaponOffense .display false false = true ∧ stateLeavesRoom .display true = false ∧
    weaponOffense .discharge false false = true ∧ stateLeavesRoom .discharge true = true := by
  decide

/-- A denial because the area was already reserved, the commonest reason another
area would serve, carries no duty to suggest one; refusing a concession consent
does. -/
theorem no_alternatives_when_reserved :
    mustOfferAlternatives .a = false ∧ mustOfferAlternatives .d = true := by decide

/-- § 32-67 starts the appeal clock, by its words, only for a denial. -/
theorem revocation_appeal_no_start :
    appealDeadline .denial = some 10 ∧ appealDeadline .revocation = none := by decide

/-- From receipt of a denial, an appeal runs at most 25 business days to the
written decision. -/
example : appealOutside = 25 := rfl

/-- The three term groups hold 7, 7 and 6 positions, together exactly positions 1
to 20, matching the 20 members of § 32-201. -/
theorem parks_board_positions_partition :
    group1.length = 7 ∧ group2.length = 7 ∧ group3.length = 6 ∧
    (List.range 20).all (fun i => ((group1 ++ group2 ++ group3).count (i + 1)) == 1) = true ∧
    (group1 ++ group2 ++ group3).length = parksBoardMembers := by decide

/-- From 2007 on, exactly one group's terms expire each January 1: the three
cycles (2007, 2006 and 2005, each every third year) never coincide and leave no
year out. -/
theorem every_year_one_group (y : Nat) (h : 2007 ≤ y) :
    ((y - 2007) % 3 = 0 ∨ (y - 2006) % 3 = 0 ∨ (y - 2005) % 3 = 0) ∧
    ¬ ((y - 2007) % 3 = 0 ∧ (y - 2006) % 3 = 0) ∧
    ¬ ((y - 2007) % 3 = 0 ∧ (y - 2005) % 3 = 0) ∧
    ¬ ((y - 2006) % 3 = 0 ∧ (y - 2005) % 3 = 0) := by
  omega

/-- On January 1, 2026, group 3 (positions 7, 8, 9, 12, 15, 18) turns over. -/
example : expiringGroups 2026 = [3] := by decide

/-- A quorum of the 20-member parks board is at least 11. -/
example : quorumFloor parksBoardMembers = 11 := by decide

/-- Vendors may operate only while the park is open: any minute a vendor may
operate, the park is open. -/
theorem vendor_hours_within_park_hours (m : Nat) (h : vendorClosedHour m = false) :
    parkOpen m = true := by
  simp only [vendorClosedHour, parkOpen, inWindow, hm] at *
  by_cases h1 : 23 * 60 + 0 ≤ m <;> by_cases h2 : m ≤ 7 * 60 + 0 <;> simp_all
  exact ⟨decide_eq_true (by omega), decide_eq_true (by omega)⟩

/-- But the park opens at 6 a.m., an hour before vendors may. -/
example : parkOpen (hm 6 30) = true ∧ vendorClosedHour (hm 6 30) = true := by decide

/-- Whatever the method of delivery, the vendor has the full ten days after
delivery to ask for a hearing. -/
theorem mailed_notice_leaves_time (d : Delivery) (s : Nat) : requestWindow d s = 10 := by
  simp [requestWindow]

/-- After-hours: a jogger at 11:30 p.m. who leaves when asked commits no offense;
one who stays does; a city maintenance worker is not a member of the public. -/
example : afterHoursOffense (hm 23 30) false false false true true false = false := by decide
example : afterHoursOffense (hm 23 30) false false false true false false = true := by decide
example : afterHoursOffense (hm 23 30) false true false true false false = false := by decide

/-- 75 people without a reservation is not a park event; 76 is. -/
example : parkEvent 75 false = false ∧ parkEvent 76 false = true := by decide

/-- A six-month nonexclusive concession needs only the director; seven months,
or exclusivity, needs a council-authorized contract. -/
example : consentBy false 6 = .director ∧ consentBy false 7 = .councilContract ∧
    consentBy true 1 = .councilContract := by decide

/-- § 32-35: a 12-year-old and a 65-year-old fishing in a designated water have
the defense; a 13-year-old does not. -/
example : fishingDefense false 12 true = true ∧ fishingDefense false 65 true = true ∧
    fishingDefense false 13 true = false := by decide

/-- City workmen are outside article II; the same driving by anyone else is an
offense. -/
example : articleIIOffense { drivesOffParkRoad := true, cityWorkman := true } = false ∧
    articleIIOffense { drivesOffParkRoad := true } = true := by decide

/-- A baby bottle is no offense; a beer bottle is, unless the director permits it. -/
example : articleIIOffense { glass := true, glassExcepted := true } = false ∧
    articleIIOffense { glass := true } = true ∧
    articleIIOffense { glass := true, directorPermission := true } = false := by decide

/-- A service dog may leave the trail in a preserve; a therapy dog may not. -/
example : preserveOffense { dog := some .service, dogOffTrail := true } = false ∧
    preserveOffense { dog := some .therapy, dogOffTrail := true } = true := by decide

/-- Fishing lawfully is not "removing wildlife". -/
example : preserveOffense { removesWildlife := true, lawfulFishing := true } = false := by decide

/-- A road built 11 October 2022 is allowed; one built 12 October 2022 is not. -/
example : existingImprovementAllowed (date 2022 10 11) = true ∧
    existingImprovementAllowed (date 2022 10 12) = false := by decide

/-- A preserve with a 3,300-foot perimeter needs 10 markers; 3,301 feet, 11. -/
example : boundaryMarkers 3300 = 10 ∧ boundaryMarkers 3301 = 11 := by decide

/-- § 32-7(a): a $5,000,000 balance after three years of $9,000,000 net
expenditures (an average of $3,000,000 a year; four months is $1,000,000) leaves
$4,000,000 transferable. -/
example : transferable (dollars 5_000_000) (dollars 9_000_000) = dollars 4_000_000 := by decide

/-- § 32-69(c): a $200 base fee and 10 percent of $5,000 gross: $700. Waived for a
city-sponsored event. -/
example : userFee (dollars 200) (dollars 5_000) 1_000 = dollars 700 ∧
    feeOwed (dollars 200) (dollars 5_000) 1_000 true = 0 := by decide

/-- Food trucks are banned unless one of three defenses applies; a pushcart needs
a permit. -/
example : vendorOffense (classify true true) true false false false = true ∧
    vendorOffense (classify true true) true false true false = false ∧
    vendorOffense (classify true true) false true false false = false ∧
    vendorOffense (classify true false) true false false false = false := by decide

/-- A food truck at a chapter 25 special event without a § 32-223 permit: the
§ 32-240(b)(1) defense answers § 32-240, but § 32-223(c)'s only defense is a
council concession contract, so § 32-223(b) is still broken on the words. -/
theorem food_truck_two_offenses :
    offense240 true false false = false ∧ offense223 false false = true ∧
    vendorOffense .foodTruck false false true false = true := by decide

/-- A zoo keeper entering an enclosure, or feeding an animal outside the public
feeding areas, has no exception in §§ 32-154 or 32-155; throwing food in under
§ 32-153 is excused as staff. -/
theorem keepers_no_exception :
    zooOffense false false false false true true false false false = true ∧
    zooOffense false false false false true false false true false = true ∧
    zooOffense false false true false true false false false false = false := by decide

/-- § 32-26: playing for one's own enjoyment without encroaching on others is
outside the section. -/
example : articleIIOffense { musicViolatingCh30 := true } = true ∧
    articleIIOffense { musicViolatingCh30 := true, ownEnjoymentNoEncroach := true } = false := by
  decide

/-- With ratings 7, 9, 9, 4 the two 9s tie; § 32-227 does not choose, and the
file's choice takes the first. -/
example : selected [7, 9, 9, 4] = some 1 := by decide

/-- A compliant mobile food unit at noon, and the same one at 11:30 p.m. -/
example : vendingCompliant ⟨hm 12 0, true, 50, 20, 25, dollars 2_500, true, 21, 40⟩ true = true ∧
    vendingCompliant ⟨hm 23 30, true, 50, 20, 25, dollars 2_500, true, 21, 40⟩ true = false := by decide

/-- § 32-231(b)(4): exactly 20 feet from a hydrant is "within 20 feet". -/
example : vendingCompliant ⟨hm 12 0, true, 50, 20, 25, dollars 2_500, true, 20, 40⟩ true = false := by
  decide

/-- 0.51 foot-candles beyond the park breaks § 32-231(a)(5). -/
example : vendingCompliant ⟨hm 12 0, true, 51, 20, 25, dollars 2_500, true, 21, 40⟩ false = false := by
  decide

/-- § 32-231(a)(26): five days without coverage are allowed, six are not. -/
example : deemedRevoked 5 = false ∧ deemedRevoked 6 = true := by decide

/-- Miller board stagger: with four-year terms, the 4-, 3- and 2-year initial
groups end in years 2, 3, 4, 6, 7, 8, ...; year 5 sees no expiration. -/
theorem miller_stagger :
    (millerInitialTerms.filter fun t => millerExpires t 5).length = 0 ∧
    (millerInitialTerms.filter fun t => millerExpires t 6).length = 1 ∧
    millerInitialTerms.length * 7 = millerVoting := by decide

/-- § 32-281: 26 children need two staff; a 26-child field trip needs three. -/
example : staffNeeded 26 false = 2 ∧ staffNeeded 26 true = 3 ∧ staffNeeded 25 false = 1 := by
  decide

/-- Staff needed always meets the ratio. -/
theorem staff_meets_ratio (a : Nat) (ft : Bool) :
    a ≤ staffNeeded a ft * (if ft then 10 else 25) := by
  cases ft
  · show a ≤ (a + 25 - 1) / 25 * 25
    omega
  · show a ≤ (a + 10 - 1) / 10 * 10
    omega

/-- Ages 5 to 13 inclusive. -/
example : eligibleAge 4 = false ∧ eligibleAge 5 = true ∧ eligibleAge 13 = true ∧
    eligibleAge 14 = false := by decide

/-- A year of after-school program: twelve monthly inspections and four fire drills. -/
example : afterSchoolInspections 12 = 12 ∧ afterSchoolDrills 12 = 4 := by decide

/-- The specialist and the supervisor both need an associate's degree, but the
specialist only 3 months of experience against 24. -/
example : (qualification .specialist).2 = (qualification .supervisor).2 ∧
    (qualification .specialist).1 < (qualification .supervisor).1 := by decide

/-- Four consecutive absences permit removal; three do not. -/
example : removable 4 false false false true = true ∧ removable 3 false false false true = false :=
  by decide

/-- A Miller board member's lapsed bond is no cause; a parks board member's is. -/
example : removable 0 false false true false = false ∧ removable 0 false false true true = true :=
  by decide

/-- § 32-207(d): 89 days' notice is too short unless waived. -/
example : trusteeRemovalOK 89 false (dollars 20_000_000) true true true true true true = false ∧
    trusteeRemovalOK 89 true (dollars 20_000_000) true true true true true true = true := by decide

/-- § 32-207(d): a notice never received, or naming no successor, or lacking the
endorsed acceptance, does not do; nor does a successor that is no bank or trust
company, waiver or not. -/
example : trusteeRemovalOK 90 false (dollars 20_000_000) true true false true true true = false ∧
    trusteeRemovalOK 90 false (dollars 20_000_000) true true true false true true = false ∧
    trusteeRemovalOK 90 false (dollars 20_000_000) true true true true false true = false ∧
    trusteeRemovalOK 90 true (dollars 20_000_000) true true true true true false = false := by decide

/-- Meter revenue of $100,000 against $30,000 debt service leaves $70,000 for the
park; revenue below debt service leaves nothing. -/
example : meterSplit (dollars 100_000) (dollars 30_000) = (dollars 30_000, dollars 70_000) ∧
    meterSplit (dollars 20_000) (dollars 30_000) = (dollars 20_000, 0) :=
  by decide

/-- Skateboarding in Skater's Alley is allowed; elsewhere in the park it is not;
swimming never is. -/
example : bayouOffense true true false = false ∧ bayouOffense true false false = true ∧
    bayouOffense false false true = true := by decide

/-- § 32-34: shooting, firing or discharging on an authorized Lake Houston
Wilderness Park hunt is no offense; without the authorization it is. -/
example : weaponOffense .shoot true false = false ∧ weaponOffense .fire true false = false ∧
    weaponOffense .discharge true false = false ∧ weaponOffense .shoot false false = true := by decide

/-- § 32-39: a city contractor in the lawful discharge of duty is outside
§§ 32-34, 32-38 and 32-41. -/
example : weaponOffense .discharge false false true = false ∧
    failsToDepart true false true = false ∧
    afterHoursOffense (hm 23 30) false false false true false false false false true = false := by
  decide

/-- § 32-41: no offense in a designated overnight camping area; traffic through a
park at midnight is excused unless § 26-91 prohibits it. -/
example : afterHoursOffense (hm 23 30) false false false true false false true = false ∧
    afterHoursOffense 0 false false false true false true = false ∧
    afterHoursOffense 0 false false false true false true false true = true := by decide

/-- § 32-41(a), (b): where a park is posted to close at 8 p.m., staying at 9 p.m.
after being asked to leave is an offense. -/
example : afterHoursOffense (hm 21 0) false false false true false false = false ∧
    afterHoursOffense (hm 21 0) false false false true false false false false false true = true := by
  decide

/-- § 32-29(b): a golf cart is excused on a golf course cart path, not on a lawn
or hauling merchandise along a park road; a bike is excused on an authorized
park road. -/
example :
    articleIIOffense { drivesOffParkRoad := true, golfCart := true, onGolfCartPath := true } = false ∧
    articleIIOffense { drivesOffParkRoad := true, golfCart := true } = true ∧
    articleIIOffense
      { parksOutsideDesignatedArea := true, golfCart := true, onGolfCartPath := true } = false ∧
    articleIIOffense { heavyOrCommercialVehicle := true, golfCart := true } = true ∧
    articleIIOffense
      { heavyOrCommercialVehicle := true, bikeOrMobilityDevice := true, onAuthorizedParkRoad := true }
      = false := by decide

/-- § 32-123(b)(1), (2): what §§ 32-121, 32-125 and 32-37 provide is excepted. -/
example : preserveOffense { builds := true } = true ∧
    preserveOffense { builds := true, amenity := some .trail } = false ∧
    preserveOffense { builds := true, amenity := some .stormwaterWetland } = true ∧
    preserveOffense
      { builds := true, amenity := some .stormwaterWetland, wetlandBuiltAsRequired := true }
      = false ∧
    preserveOffense { builds := true, underExistingAgreement := true } = false ∧
    preserveOffense { entersWater := true } = true ∧
    preserveOffense { entersWater := true, waterUseUnder3237 := true } = false := by decide

/-- § 32-123(b)(5), (6), (8): droppings left, lines changed without written
approval, and an animal released or a carcass dumped. -/
example : preserveOffense { leavesDogDroppings := true } = true ∧
    preserveOffense { changesExistingLines := true } = true ∧
    preserveOffense { changesExistingLines := true, directorWrittenApproval := true } = false ∧
    preserveOffense { disposesOfAnimal := true } = true ∧
    preserveOffense { disposesOfAnimal := true, lawfulFishing := true } = false := by decide

/-- § 32-117: a volunteer under staff supervision on an approved plan is exempt. -/
example : preserveRulesApply (staffOrSupervisedOnPlan := true) false false false = false := by decide

/-- § 32-121(a): a wetland not built as § 32-125 requires is not allowed. -/
example : amenityAllowed .stormwaterWetland = false ∧
    amenityAllowed .stormwaterWetland true = true ∧ amenityAllowed .bench = true := by decide

/-- § 32-125(a): a preserve with no tributary or channel is not considered. -/
example : wetlandMayBeApproved false true true true true true true = false ∧
    wetlandMayBeApproved true true true true true true true = true := by decide

/-- Local Government Code § 229.001(c): the park exception does not reach a
license holder, or carry to a designated sporting area; (b)(8) still reaches a
minor's air gun carried there. -/
example : stateLeavesRoom .display false = true ∧ stateLeavesRoom .display false true = false ∧
    stateLeavesRoom .display false false true = false ∧
    stateLeavesRoom .display false false true true = true := by decide

/-- § 32-61(a): 100 people need a permit on the file's reading of § 32-59(b),
unless the Code authorizes the event otherwise. -/
example : eventUnlawful 100 false false = true ∧ eventUnlawful 100 false false true = false := by
  decide

/-- § 32-66: a risk finding requires precautions; weighing content bars the
proposal condition, not the precautions. -/
example : securityPrecautionsRequired true = true ∧ proposalConditionAllowed true true = false ∧
    proposalConditionAllowed true false = true := by decide

/-- § 32-264: a filled-in form no parent signed does not enroll the child. -/
example : mayEnroll false true true true true = false ∧ mayEnroll true true true true true = true := by
  decide

/-- § 32-126: notice published on day 3 for a hearing on day 10 is timely; on
day 4 it is not. -/
example : hearingNoticeTimely 3 10 = true ∧ hearingNoticeTimely 4 10 = false := by decide

/-- Ten days camping in a park: at most $5,000 under § 1-6. -/
example : generalMaxFine 10 = dollars 5_000 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def firearmDisplay : OpenQuestion where
  sections := [(.LG, "229.001")]
  question := "Houston Code § 32-34 makes it unlawful to 'display' a pistol or other firearm \
    in a park. Local Government Code § 229.001(a) bars city regulation of carrying and \
    possessing firearms, and (b)(5) allows regulating carrying in a public park only for \
    firearms other than a handgun carried by a person not otherwise prohibited. Is the \
    display clause void under § 229.001(a-1) as applied to a lawfully carried handgun? \
    And, since § 229.001(c) takes (b)(5) away for sporting-event carry and for handgun \
    license holders, does (b)(6) still let the city ban a license holder's display of \
    another firearm?"
  assumed := "The ordinance's words and the state's exceptions are both modelled \
    (`weaponOffense`, `stateLeavesRoom`); the handgun outcome is not decided. \
    (b)(6) is read as giving no room for the ban."

def shouldPossess : OpenQuestion where
  sections := [(.HR, "42.041")]
  question := "Houston Code §§ 32-271 to 32-276 say youth program staff 'will be required to \
    have the minimum qualifications outlined in this section', then list what they 'should \
    possess'. Are the listed qualifications mandatory?"
  assumed := "The qualifications are recorded (`qualification`) without deciding whether \
    they bind."

def golfCartParking : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 32-29(b) says 'This section shall not apply to golf carts \
    operated upon golf course cart paths or bikes and personal assistance mobility devices \
    operated upon designated park roads authorized for such use'. Does that also excuse \
    parking one there outside a designated parking area, which (a) forbids?"
  assumed := "Yes (`articleIIOffense`)."

def huntingProviso : OpenQuestion where
  sections := [(.LG, "229.001")]
  question := "Houston Code § 32-34 lets the director authorize 'hunting' in Lake Houston \
    Wilderness Park, but separately bans shooting, firing, displaying and discharging a \
    weapon in the parks. Does the authorization lift those bans for the hunt too?"
  assumed := "Yes: the acts an authorized hunt consists of are no offense (`weaponOffense`)."

def afterHoursAnyPerson : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 32-41(a) sets park hours for 'members of the public', which \
    § 32-1 defines to leave out government officers on duty; (b) reaches 'any person' who \
    remains outside 'the hours designated or permitted for its use'. Does (b) reach a \
    person who is not a member of the public?"
  assumed := "No (`afterHoursOffense`)."

def assemblyWithoutPermit : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 32-59(b) says nothing in article III prevents members of the \
    public from assembling in parks for lawful activities without a permit; § 32-61(a) \
    makes it unlawful to conduct a park event without one. May a lawful gathering of more \
    than 75 people be held without a permit?"
  assumed := "No: (b) protects only assembly that is not a park event (`eventUnlawful`)."

def trusteeWaiver : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 32-207(d) requires 90 days written notice '(unless waived by \
    the trustee)', actually received and carrying the successor's appointment and \
    acceptance. Does a waiver lift only the 90 days, or the notice with its contents?"
  assumed := "The notice with its receipt and contents (`trusteeRemovalOK`)."

def preserveAmenityBuilder : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 32-123(b)(1) forbids constructing any structure in a nature \
    preserve 'except as provided by section 32-121 and section 32-125', and § 32-121(a) \
    limits development to listed amenities without saying who may build them. May a user \
    without a permit or other authority install one, such as a bench?"
  assumed := "Yes: a listed amenity is excepted whoever builds it (`preserveOffense`)."

def vendorTie : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 32-227 selects the applicant with the highest overall rating \
    and states no tie-break. Who is selected when two tie?"
  assumed := "The first of the tied applicants in the list (`selected`)."

theorem firearmDisplay_settled : Settled firearmDisplay := sorry
theorem shouldPossess_settled : Settled shouldPossess := sorry
theorem golfCartParking_settled : Settled golfCartParking := sorry
theorem huntingProviso_settled : Settled huntingProviso := sorry
theorem afterHoursAnyPerson_settled : Settled afterHoursAnyPerson := sorry
theorem assemblyWithoutPermit_settled : Settled assemblyWithoutPermit := sorry
theorem trusteeWaiver_settled : Settled trusteeWaiver := sorry
theorem vendorTie_settled : Settled vendorTie := sorry
theorem preserveAmenityBuilder_settled : Settled preserveAmenityBuilder := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch32Parks
