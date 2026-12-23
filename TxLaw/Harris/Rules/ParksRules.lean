import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 32, Subchapter 32A: Rules and Regulations for County Parks

What the county park rules (Order of 8-11-2015, amended 8-27-2019) say, section
by section, except the alcohol table of Sec 17, which is in
`TxLaw.Harris.Rules.ParksAlcohol`. Written from the text in
`data/derived/harris/text.jsonl`, in three passes as in `TxLaw.Rules.Theft`:

1. **Types** – the facts the rules ask about.
2. **The text, clause by clause** – each test named after its section.
3. **Statements and proofs** – what follows, including where the text is open
   or disagrees with itself or with the statute it relies on.

Money is in cents, lengths in feet (stove cylinders in cubic inches), weights in
pounds, speeds in miles per hour, times of day in minutes after midnight,
durations in hours, and calendar dates as `yyyymmdd` numbers.

Findings stated as theorems rather than settled silently:
* Sec 32 says that "In accordance with Section 320.0455 of the Texas Local
  Government Code" a violation is a Class C misdemeanor. § 320.0455 as now in
  the corpus makes a violation a *civil* penalty of not more than $100 per
  violation and creates no offense; it also has the rules adopted by a park
  board subject to Commissioners Court approval, whereas Sec 1 says the Court
  adopted them (`sec32_grade_not_in_statute`, `class_c_fine_exceeds_civil_cap`).
* Sec 4 ("Peace Officer") cites Article 2.12 of the Code of Criminal Procedure;
  the corpus has no Article 2.12 (peace officers are now listed in Art. 2A.001),
  checked by `#guard` at the end.
* Sec 12 bans "other combustibles", with exceptions only for petroleum
  products and propane. Read literally it bans charcoal and firewood, which
  Sec 10 assumes people burn in barbecue pits (`charcoal_literal_conflict`).
* Sec 10's burn-ban exception, "except during special events and in facilities
  with a preapproved fire prevention plan", can be read as one test (both) or
  two (either) (`burn_ban_readings_differ`).
* Sec 4's "Pet" ("a domesticated animal kept for pleasure rather than utility")
  covers a horse kept for pleasure riding, so Sec 24's "Equestrian Area – no
  pets allowed" read literally bars pleasure horses from the equestrian areas
  (`pleasure_horse_barred_from_equestrian_area`).
* Sec 4's "Special Event" counts the individuals the activity is *intended*
  for (more than 50), while Sec 22's officer count uses actual attendees; a
  51-person event needs one officer, a 101-person event two
  (`officers_for_101`).
* NRG Park is exempt from all the rules (`nrg_exempt_from_everything`).

Not modelled: what the posted signs, facility rules or speed limits say (they
are parameters), state law on weapons, fishing or disorderly conduct beyond the
85-decibel presumption Sec 18 points to. This is a reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.ParksRules

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Who Sec 2 designates to enforce the rules. -/
inductive Enforcer where
  | parkSuperintendent
  | sheriff
  | constable
  | deputy
  deriving DecidableEq, Repr

/-- The precincts of the county. -/
inductive Precinct where
  | one | two | three | four
  deriving DecidableEq, Repr

/-- Kinds of living creature, for the Sec 4 definitions of Animal, Pet and
Wildlife and the Sec 13 animal rule. -/
inductive Creature where
  | human
  | dog
  | domesticCat
  | horse
  /-- Another domesticated creature (chicken, rabbit, ...). -/
  | otherDomestic
  /-- A wild creature previously captured. -/
  | capturedWild
  /-- A wild creature at large. -/
  | wild
  deriving DecidableEq, Repr

/-- What Sec 4 asks about a portable gas stove (Precinct Two definition of
"Camp Stove"). -/
structure Stove where
  portableGas : Bool := true
  /-- "a table top style stove that is directly connected to the fuel container" -/
  tableTopDirectlyConnected : Bool := true
  /-- Number of fuel cylinders. -/
  cylinders : Nat := 1
  /-- Size of the cylinder, in cubic inches. -/
  cylinderCubicInches : Nat
  /-- Rating per burner, in Btu per hour. -/
  btuPerBurner : Nat
  /-- Fuel is propane, butane, liquefied petroleum gas or a mixture. -/
  lpFuel : Bool := true
  /-- "intended for outdoor use only" -/
  outdoorOnly : Bool := true
  deriving DecidableEq, Repr

/-- What Sec 4 asks about a motor vehicle or truck. -/
structure Conveyance where
  /-- "a device moved by human power" is not a Vehicle. -/
  humanPowered : Bool := false
  /-- "designed, used, or maintained primarily to transport property" -/
  primarilyProperty : Bool := false
  /-- "manufacturer's rated carrying capacity", in pounds. -/
  ratedCapacityLbs : Nat := 0
  deriving DecidableEq, Repr

/-- Where a vehicle is (Sec 7). -/
inductive Place where
  | road
  | parkingLot
  | shoulder
  | offRoad
  deriving DecidableEq, Repr

/-- What Sec 7 asks about the operation of a vehicle in a park. -/
structure VehicleUse where
  conveyance : Conveyance := {}
  place : Place := .road
  /-- On the shoulder only to park there, or to drive a parked vehicle from the
  shoulder to the paved road. -/
  shoulderManeuver : Bool := false
  /-- "park maintenance or patrol vehicles" -/
  maintenanceOrPatrol : Bool := false
  /-- A truck "making deliveries of materials, supplies, and equipment
  purchased or rented by the County". -/
  countyDelivery : Bool := false
  /-- Speed and posted limit, in miles per hour. -/
  speed : Nat := 0
  postedLimit : Nat := 0
  deriving DecidableEq, Repr

/-- What Sec 7 asks about a parked vehicle. -/
structure Parking where
  inDesignatedArea : Bool
  /-- On the shoulder of a road (in a designated area). -/
  onShoulder : Bool := false
  parallelToRoad : Bool := true
  /-- In the park after hours. -/
  afterHours : Bool := false
  /-- Hours the vehicle has remained in the park. -/
  hoursInPark : Nat := 0
  /-- An officer named in Sec 2 was notified and approved. -/
  approved : Bool := false
  deriving DecidableEq, Repr

/-- Items Sec 12 asks about. -/
inductive Item where
  | gunpowder
  | fireworks
  | explosive
  /-- Some other combustible (charcoal, firewood, lighter fluid not used for
  cooking, ...). -/
  | otherCombustible
  /-- Gasoline and other petroleum products in a motor vehicle's fuel tank. -/
  | vehicleTankFuel
  /-- Propane or petroleum products intended as fuel for cooking. -/
  | cookingFuel
  /-- Petroleum products used to power an electric generator. -/
  | generatorFuel
  /-- Black powder weaponry for an authorized historical reenactment. -/
  | reenactmentBlackPowder
  deriving DecidableEq, Repr

/-- What Sec 10 asks about a fire. -/
structure Fire where
  inDesignatedArea : Bool := false
  /-- "within a camp stove or barbecue pit" -/
  inStoveOrPit : Bool := false
  burnBan : Bool := false
  duringSpecialEvent : Bool := false
  /-- In a facility "with a preapproved fire prevention plan reviewed by the
  Harris County Fire Marshal". -/
  facilityWithPlan : Bool := false
  deriving DecidableEq, Repr

/-- What Sec 13 asks about an animal brought into a park. -/
structure AnimalVisit where
  creature : Creature
  /-- Confined to a vehicle. -/
  confinedToVehicle : Bool := false
  /-- Leash length in feet; `none` if not on a leash. -/
  leashFeet : Option Nat := none
  underControl : Bool := true
  safeDistance : Bool := true
  /-- For horses: kept in areas or trails designated for horses. -/
  inHorseArea : Bool := false
  abandoned : Bool := false
  deriving DecidableEq, Repr

/-- What Sec 22 asks about a special event. Insurance limits in cents. -/
structure SpecialEvent where
  writtenPermission : Bool
  /-- Liability limit for injury or death to one person. -/
  perPerson : Nat
  /-- For injury or death to more than one person. -/
  perOccurrenceBodily : Nat
  /-- For injury or damage to property in any one accident or occurrence. -/
  propertyDamage : Nat
  countyNamedInsured : Bool
  attendees : Nat
  /-- Uniformed Texas certified peace officers on site. -/
  officers : Nat
  coordinatedWithSuperintendent : Bool := true
  deriving DecidableEq, Repr

/-- What Sec 26 asks about a geocache. -/
structure Geocache where
  virtual : Bool
  writtenApproval : Bool
  /-- Name, address, telephone number and site listing given to the
  superintendent. -/
  contactInfoGiven : Bool
  /-- For a container: location approved before it is placed. -/
  locationApproved : Bool := false
  nonBreakable : Bool := true
  hasLatch : Bool := true
  /-- Food, drugs, alcoholic beverages, glass or hazardous items inside. -/
  forbiddenContents : Bool := false
  /-- Environmentally, historically or culturally sensitive area. -/
  sensitiveArea : Bool := false
  dangerous : Bool := false
  createsSpurTrails : Bool := false
  buried : Bool := false
  disturbsVegetationOrHistoric : Bool := false
  digging : Bool := false
  signs : Bool := false
  deriving DecidableEq, Repr

/-- The parks Sec 24 singles out. -/
inductive NamedPark where
  | jones
  | rayMiller
  | aliefAmity
  | bearCreekPioneers
  | mercerArboretum
  | armandBayou
  | nrg
  | other
  deriving DecidableEq, Repr

/-- Activities Sec 24 regulates by park. -/
inductive Activity where
  | wedding
  | burstingPartyFavor
  /-- Fishing, with whether it is in Spring Creek. -/
  | fishing (inSpringCreek : Bool)
  /-- Bicycles, skates, skateboards, with whether on the Spring Creek Greenway. -/
  | wheels (onGreenway : Bool)
  /-- A pet, with whether on the Spring Creek Greenway and whether in an
  equestrian area. -/
  | pet (onGreenway inEquestrianArea : Bool)
  /-- A child, with age in years and whether accompanied. -/
  | child (age : Nat) (accompanied : Bool)
  | generator
  | balloon
  | moonwalk
  /-- A professional photography or video session, with whether registered with
  the park director beforehand. -/
  | proPhotography (registered : Bool)
  /-- Picnicking, with whether in a designated area. -/
  | picnic (designated : Bool)
  /-- A bicycle on a hike and bike trail passing a pedestrian, at a speed and
  posted limit in mph. -/
  | trailPass (speed limit : Nat)
  /-- A drone or model aircraft: in a designated area, within the operator's
  line of sight, authorized in writing by the Park Superintendent. -/
  | drone (designatedArea lineOfSight writtenAuth : Bool)
  deriving DecidableEq, Repr

/-- Approvals Sec 24 refers to. -/
structure Approvals where
  /-- "Weddings are allowed with Superintendent's approval." -/
  superintendent : Bool := false
  /-- Bursting party favors "expressly permitted" at this place. -/
  favorsExpresslyPermitted : Bool := false
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Secs 1–3: authority, administration, area -/

/-- Sec 1: adopted by Commissioners Court "acting in its capacity as the
governing body", authorized by Chapter 320 of the Local Government Code, for
parks "owned, operated, or maintained by the County". -/
def adoptedBy : String := "Commissioners Court of Harris County"

/-- Sec 2: the designated enforcers – each precinct's Park Superintendent, the
Sheriff, the Constables "and their respective deputies". -/
def mayEnforce (_e : Enforcer) : Bool := true

/-- Sec 3: "Except as specifically noted, these Rules and Regulations apply to
all County parks located within Harris County." Sec 24 notes one exception:
NRG Park Complex is "exempt from the application of these Rules". -/
def rulesApply (countyPark inHarrisCounty : Bool) (p : NamedPark) : Bool :=
  countyPark && inHarrisCounty && p != .nrg

/-! ### Sec 4: definitions -/

/-- Sec 4, "Alcoholic Beverage": "more than one-half of one percent (.5%) of
alcohol by volume", suitable for use as a beverage. `abvHundredths` is the
percentage by volume times 100. -/
def isAlcoholicBeverage (abvHundredths : Nat) (suitableAsBeverage : Bool) : Bool :=
  suitableAsBeverage && 50 < abvHundredths

/-- Sec 4, "Animal": a domesticated creature or "a wild living creature
previously captured". -/
def isAnimal : Creature → Bool
  | .human | .wild => false
  | _ => true

/-- Sec 4, "Wildlife": "living creatures that are neither human nor
domesticated". A captured wild creature is both Wildlife and an Animal. -/
def isWildlife : Creature → Bool
  | .wild | .capturedWild => true
  | _ => false

/-- Sec 4, "Pet": "a domesticated animal kept for pleasure rather than utility". -/
def isPet (c : Creature) (keptForPleasure : Bool) : Bool :=
  keptForPleasure && match c with
    | .dog | .domesticCat | .horse | .otherDomestic => true
    | _ => false

/-- Sec 4, "Camp Stove" (Precinct Two only): one cylinder of not more than 75
cubic inches, at most 12,000 Btu per hour per burner, LP fuels, outdoor only. -/
def isCampStoveP2 (s : Stove) : Bool :=
  s.portableGas && s.tableTopDirectlyConnected && s.cylinders == 1 &&
    s.cylinderCubicInches ≤ 75 && s.btuPerBurner ≤ 12_000 && s.lpFuel && s.outdoorOnly

/-- Sec 4: the Camp Stove definition applies "as to Precinct Two only"; in the
other precincts the term is undefined, so any camp stove counts. -/
def isCampStove (p : Precinct) (s : Stove) : Bool :=
  if p == .two then isCampStoveP2 s else true

/-- Sec 4, "Vehicle": every device for transporting people or property on a
road "except a device moved by human power". -/
def isVehicle (c : Conveyance) : Bool := !c.humanPowered

/-- Sec 4, "Truck": a motor vehicle "designed, used, or maintained primarily
to transport property". -/
def isTruck (c : Conveyance) : Bool := isVehicle c && c.primarilyProperty

/-- Sec 4, "Light truck": a truck with a manufacturer's rated carrying capacity
"not to exceed 2,000 pounds". -/
def isLightTruck (c : Conveyance) : Bool := isTruck c && c.ratedCapacityLbs ≤ 2_000

/-- Sec 4, "Special Event": "a non-routine organized activity intended for
more than 50 individuals". -/
def isSpecialEvent (nonRoutine organized : Bool) (intendedFor : Nat) : Bool :=
  nonRoutine && organized && 50 < intendedFor

/-- Sec 4, "Person": excludes the County. -/
def isPerson (isCounty : Bool) : Bool := !isCounty

/-- Sec 4, "Abandon": giving up custody "without making arrangements for
another person to assume custody". -/
def abandons (gaveUpCustody arrangedSuccessor : Bool) : Bool :=
  gaveUpCustody && !arrangedSuccessor

/-- Sec 4, "Park Superintendent": named or designated "by the County
Commissioner of the precinct occupied by the park". -/
def superintendentAppointedBy (p : Precinct) : Precinct := p

/-! ### Secs 5–6: use and hours -/

/-- Sec 5: use only for the designed or designated purpose, no disruption, and
no for-profit video or photography without permission from designated park
personnel. -/
def s5_violation (asDesigned disrupts forProfitFilming permission : Bool) : Bool :=
  !asDesigned || disrupts || (forProfitFilming && !permission)

/-- Sec 6: no one may "enter into or remain within a park" outside the posted
hours unless given prior written approval by the precinct's Commissioner.
`posted` says whether the park is open at a minute of the day. -/
def s6_violation (posted : Nat → Bool) (minute : Nat) (writtenApproval : Bool) : Bool :=
  !posted minute && !writtenApproval

/-! ### Sec 7: vehicles -/

/-- Sec 7 ¶1: vehicles only on roads or parking lots; on the shoulder only to
park or to leave a parking spot; maintenance and patrol vehicles excepted. -/
def s7_placeViolation (u : VehicleUse) : Bool :=
  isVehicle u.conveyance && !u.maintenanceOrPatrol &&
    match u.place with
    | .road | .parkingLot => false
    | .shoulder => !u.shoulderManeuver
    | .offRoad => true

/-- Sec 7 ¶2: no truck other than a light truck or a County delivery truck. -/
def s7_truckViolation (u : VehicleUse) : Bool :=
  isTruck u.conveyance && !isLightTruck u.conveyance && !u.countyDelivery

/-- Sec 7 ¶3: no speed "in excess of the posted speed limit". -/
def s7_speedViolation (u : VehicleUse) : Bool := u.postedLimit < u.speed

/-- Sec 7 ¶4: parked only in a designated area; on a shoulder, parallel. -/
def s7_parkingViolation (p : Parking) : Bool :=
  !p.inDesignatedArea || (p.onShoulder && !p.parallelToRoad)

/-- Sec 7 ¶5: not after hours or "in excess of 24 hours at any given time"
unless a Sec 2 officer is notified and approves. -/
def s7_overstay (p : Parking) : Bool :=
  (p.afterHours || 24 < p.hoursInPark) && !p.approved

/-- Sec 7 ¶5: such a vehicle "will be towed and placed in storage by the
appropriate peace officer at the owner's expense". -/
def towedAtOwnersExpense (p : Parking) : Bool := s7_overstay p

/-! ### Secs 8–9: wildlife and plants -/

/-- Sec 8 ¶1: no willful harming, harassing, disturbing, trapping, confining,
catching, possessing, feeding, hunting, releasing or removing of wildlife
without the Superintendent's specific authority. -/
def s8_violation (willfulActOnWildlife authorized : Bool) : Bool :=
  willfulActOnWildlife && !authorized

/-- Sec 8 ¶2: fishing in accordance with state law "shall be permitted within
all parks, except as specifically prohibited" (Sec 24 limits Jones Park to
Spring Creek). -/
def fishingPermitted (lawfulUnderState specificallyProhibited : Bool) : Bool :=
  lawfulUnderState && !specificallyProhibited

/-- Sec 9: no willful destruction or removal of plant life "without the
consent of or under the direct supervision of the Superintendent". -/
def s9_violation (willfulDestroyOrRemove consent supervised : Bool) : Bool :=
  willfulDestroyOrRemove && !consent && !supervised

/-! ### Sec 10: fires and smoking -/

/-- Sec 10, burn-ban exception, read as one test: "during special events and
in facilities with a preapproved fire prevention plan" – both. -/
def banExceptBoth (f : Fire) : Bool := f.duringSpecialEvent && f.facilityWithPlan

/-- Sec 10, burn-ban exception read as two: special events, or facilities
with a plan. -/
def banExceptEither (f : Fire) : Bool := f.duringSpecialEvent || f.facilityWithPlan

/-- Sec 10: a fire only in designated areas or a camp stove or barbecue pit;
under a burn ban none, except as above. Reading chosen: either exception. -/
def s10_fireViolation (f : Fire) : Bool :=
  if f.burnBan then !banExceptEither f
  else !f.inDesignatedArea && !f.inStoveOrPit

/-- Sec 10: smoking tobacco "confined to those areas designated for such";
under a burn ban no smoking, with the same exception. -/
def s10_smokingViolation (inSmokingArea : Bool) (f : Fire) : Bool :=
  if f.burnBan then !banExceptEither f else !inSmokingArea

/-- The burn-ban rule read with the conjunctive exception, for comparison. -/
def s10_fireViolationBoth (f : Fire) : Bool :=
  if f.burnBan then !banExceptBoth f
  else !f.inDesignatedArea && !f.inStoveOrPit

/-! ### Secs 11–15: weapons, explosives, animals, glass, metal detectors -/

/-- Sec 11: state and federal law "govern the possession of Weapons within a
park" (Weapon as in Penal Code ch. 46). The park rules add no rule of their
own: possession is a park violation exactly when state or federal law forbids
it. `lawful` is that outside answer. -/
def s11_violation (lawful : Bool) : Bool := !lawful

/-- Sec 12: no gunpowder, other combustibles, explosives or fireworks;
excepted are vehicle tank fuel, cooking fuel, generator fuel, and black powder
for a reenactment the Superintendent authorized. -/
def s12_banned (authorizedReenactment : Bool) : Item → Bool
  | .gunpowder | .fireworks | .explosive | .otherCombustible => true
  | .vehicleTankFuel | .cookingFuel | .generatorFuel => false
  | .reenactmentBlackPowder => !authorizedReenactment

/-- Sec 4, "Explosive": a compound or mixture "commonly used or intended for
the purpose of producing an explosion". -/
def isExplosive (commonlyOrIntendedForExplosion : Bool) : Bool := commonlyOrIntendedForExplosion

/-- Sec 13: the leash may be "not exceeding six feet in length (including
retractable leashes)". -/
def maxLeashFeet : Nat := 6

/-- Sec 13: only a dog, domestic cat or horse; a dog or cat confined to a
vehicle or on a leash of at most six feet, under control and at a safe
distance; a horse in areas or trails designated for horses; no abandoning. -/
def s13_violation (a : AnimalVisit) : Bool :=
  a.abandoned ||
  match a.creature with
  | .dog | .domesticCat =>
      !(a.confinedToVehicle ||
          (match a.leashFeet with | some l => l ≤ maxLeashFeet | none => false))
        || !a.underControl || !a.safeDistance
  | .horse => !a.inHorseArea
  | .human => false
  | _ => true

/-- Sec 14: "No person shall use or possess any glass containers in a park." -/
def s14_violation (glassContainer : Bool) : Bool := glassContainer

/-- Sec 15: no metal detector unless the operator "has specifically contracted
with the County for survey, discovery, excavation, restoration, demolition,
or study". -/
def s15_violation (metalDetector contractedWithCounty : Bool) : Bool :=
  metalDetector && !contractedWithCounty

/-! ### Sec 16: reservations -/

/-- Sec 16: "Requests should be made at least 10 business days prior to the
proposed use" – advice, not a condition. -/
def recommendedLeadBusinessDays : Nat := 10

/-- A reservation request: when it arrived (any time unit), for which slot. -/
structure Request where
  arrivedAt : Nat
  requester : String
  deriving DecidableEq, Repr

/-- Sec 16: approval "on a first-come, first-served basis": the earliest
request for a slot gets it. Ties are not addressed by the text; choice: the
one listed first wins. -/
def firstCome : List Request → Option Request
  | [] => none
  | r :: rs => match firstCome rs with
    | none => some r
    | some s => if s.arrivedAt < r.arrivedAt then some s else some r

/-- Sec 16: "no person, except a concessionaire who has contracted with the
County, shall be entitled to continuous, exclusive use of a park or park
facility". -/
def mayHaveExclusiveUse (contractedConcessionaire : Bool) : Bool := contractedConcessionaire

/-- Sec 16: reservations go to the precinct's Park Reservation Office during
posted hours; "some, but not all, parks" also take them on-line 24/7. -/
def mayReserve (atReservationOffice duringPostedHours onlineForThisPark : Bool) : Bool :=
  (atReservationOffice && duringPostedHours) || onlineForThisPark

/-! ### Secs 18–23: loudspeakers, litter, sales, camping, events, facility rules -/

/-- Sec 18 applies Penal Code § 42.01(a)(5) and (c): a noise is presumed
unreasonable if it exceeds 85 decibels after the person receives notice from a
magistrate or peace officer that it is a public nuisance. -/
def loudspeakerPresumedUnreasonable (decibels : Nat) (noticeGiven : Bool) : Bool :=
  noticeGiven && 85 < decibels

/-- Sec 19: rubbish only in the trash cans provided; no willful destruction,
damage or theft of County property; no hazards; no climbing on plant beds or
public buildings; no bringing trash into a park. -/
def s19_violation (rubbishOutsideCans damageOrTheft hazard climbing broughtTrash : Bool) : Bool :=
  rubbishOutsideCans || damageOrTheft || hazard || climbing || broughtTrash

/-- Sec 20: solicitation, sales or seeking donations need "the prior written
approval of Commissioners Court". -/
def s20_violation (soliciting priorWrittenCCApproval : Bool) : Bool :=
  soliciting && !priorWrittenCCApproval

/-- Sec 21: overnight camping only "when authorized by the Superintendent, in
an area specifically designated for camping" – both. -/
def s21_violation (overnight authorized designatedArea : Bool) : Bool :=
  overnight && !(authorized && designatedArea)

/-- Sec 22: insurance of $100,000 per person, $300,000 for more than one
person, and $100,000 property damage, in cents. -/
def insurancePerPerson : Nat := 100_000_00
def insurancePerOccurrence : Nat := 300_000_00
def insuranceProperty : Nat := 100_000_00

/-- Sec 22: at least one officer "for the first 100 attendees or fraction
thereof" and one more "for each additional 100 attendees or fraction thereof".
Reading chosen: at least one officer even for a handful of attendees. -/
def officersRequired (attendees : Nat) : Nat := max 1 ((attendees + 99) / 100)

/-- Sec 22: a special event complies. -/
def s22_complies (e : SpecialEvent) : Bool :=
  e.writtenPermission && insurancePerPerson ≤ e.perPerson &&
    insurancePerOccurrence ≤ e.perOccurrenceBodily && insuranceProperty ≤ e.propertyDamage &&
    e.countyNamedInsured && officersRequired e.attendees ≤ e.officers &&
    e.coordinatedWithSuperintendent

/-- Sec 23: a facility's own rules bind only if "in writing and approved by
the Park Superintendent"; all persons shall comply with rules posted for
individual facilities or special events. -/
def facilityRuleBinding (inWriting approved : Bool) : Bool := inWriting && approved

def s23_violation (ruleBinding posted broken : Bool) : Bool := ruleBinding && posted && broken

/-! ### Sec 24: special provisions -/

/-- Is `a` prohibited at park `p` by Sec 24? -/
def s24_prohibited (p : NamedPark) (ap : Approvals) : Activity → Bool
  | .wedding => !ap.superintendent
  | .burstingPartyFavor => !ap.favorsExpresslyPermitted
  | .fishing inCreek => p == .jones && !inCreek
  | .wheels onGreenway => p == .jones && !onGreenway
  | .pet onGreenway inEquestrian =>
      (p == .jones && !onGreenway) ||
      ((p == .rayMiller || p == .aliefAmity || p == .bearCreekPioneers) && inEquestrian)
  | .child age accompanied => p == .jones && age < 12 && !accompanied
  | .generator | .balloon | .moonwalk => p == .jones
  | .proPhotography registered => (p == .jones || p == .mercerArboretum) && !registered
  | .picnic designated => p == .mercerArboretum && !designated
  | .trailPass speed limit => limit < speed
  | .drone area sight auth => !auth && !(area && sight)

/-- Sec 24 with NRG's exemption: nothing in these rules applies there. -/
def s24_violation (p : NamedPark) (ap : Approvals) (a : Activity) : Bool :=
  p != .nrg && s24_prohibited p ap a

/-- Sec 24, Armand Bayou Nature Center: "Please call 281-474-2551 or go to the
web site -- http://www.abnc.org." No rule; the center's own rules apply under
Sec 23. -/
def armandBayouContact : String := "281-474-2551 / http://www.abnc.org"

/-! ### Secs 25–26: signs and geocaching -/

/-- Sec 25: comply with signs and markers the Park Superintendent installed or
caused to be installed. -/
def s25_violation (signBySuperintendent disobeyed : Bool) : Bool :=
  signBySuperintendent && disobeyed

/-- Sec 26: a geocache complies. -/
def s26_complies (g : Geocache) : Bool :=
  g.writtenApproval && g.contactInfoGiven &&
    !g.sensitiveArea && !g.dangerous && !g.createsSpurTrails &&
    !g.digging && !g.signs &&
    (g.virtual ||
      (g.locationApproved && g.nonBreakable && g.hasLatch && !g.forbiddenContents &&
        !g.buried && !g.disturbsVegetationOrHistoric))

/-- Sec 26: who removes the cache. Park staff remove a container if the
superintendent deems it necessary, if inappropriate items are found, or if
visitors are damaging the park; for a virtual site causing damage the creator
is notified to remove the listing. Returns `true` when staff remove it. -/
def staffRemove (g : Geocache) (deemedNecessary visitorsDamage : Bool) : Bool :=
  !g.virtual && (deemedNecessary || g.forbiddenContents || visitorsDamage)

/-- Sec 26: the creator must be notified (to pick up the container and delist,
or to delist a virtual site) when visitors cause damage. -/
def creatorNotified (visitorsDamage : Bool) : Bool := visitorsDamage

/-! ### Secs 27–33: effect, enforcement, amendment, posting, offense, date -/

/-- Sec 27: the rules are "in addition to, and not in lieu of" other law: an
act is allowed in a park only if both allow it. -/
def allowedInPark (parkRulesAllow otherLawAllows : Bool) : Bool :=
  parkRulesAllow && otherLawAllows

/-- Sec 28: the Superintendent or designee may remove a violator; charges may
also be filed under Sec 32. -/
def mayRemove (isSuperintendentOrDesignee violated : Bool) : Bool :=
  isSuperintendentOrDesignee && violated

/-- Sec 30: amendable "at any time at the discretion of Commissioners Court". -/
def mayAmend (byCommissionersCourt : Bool) : Bool := byCommissionersCourt

/-- Sec 31: posted "conspicuously ... at or near the entrance of all County
parks". -/
def postingComplies (conspicuous atEntrance : Bool) : Bool := conspicuous && atEntrance

/-- Sec 32: a violation "is an offense punishable as a Class C misdemeanor". -/
def offenseGrade : Grade := .classC

/-- LG § 320.0455(c) (as in the corpus): "a civil penalty of not more than
$100 per violation", in cents. -/
def statutoryCivilCap : Nat := 100_00

/-- Sec 33: effective September 1, 2015; earlier rules "superseded and
repealed effective the same date". -/
def effectiveDate : Nat := 20150901

/-- Which rules govern on a date: these, or the superseded ones before. -/
def theseRulesInForce (date : Nat) : Bool := effectiveDate ≤ date

/-! ### Every rule together -/

/-- A violation of one of the sections, for Sec 28 and Sec 32. -/
inductive Violation where
  | s5 | s6 | s7 | s8 | s9 | s10 | s11 | s12 | s13 | s14 | s15
  | s17 | s19 | s20 | s21 | s22 | s23 | s24 | s25 | s26
  deriving DecidableEq, Repr

/-- Sec 32: every violation carries the same grade. -/
def gradeOf (_v : Violation) : Grade := offenseGrade

/-! ## 3. Statements and proofs -/

/-- The Sec 32 grade is a crime with a fine of up to $500, but § 320.0455(c)
caps the consequence at a $100 civil penalty. -/
theorem class_c_fine_exceeds_civil_cap : statutoryCivilCap < maxFine offenseGrade * 100 := by
  decide

/-- **Sec 32 is not what § 320.0455 says.** The section the county relies on
grades nothing: it is classed in the corpus as a penalty section whose only
sanction is the civil penalty; the county order makes every violation a Class C
misdemeanor. Here: every violation is graded Class C, which is a misdemeanor. -/
theorem sec32_grade_not_in_statute (v : Violation) :
    gradeOf v = .classC ∧ (gradeOf v).isFelony = false := by
  exact ⟨rfl, rfl⟩

/-- **Charcoal is banned by Sec 12 read literally**, though Sec 10 lets people
build a fire in a barbecue pit, which is what charcoal is for. -/
theorem charcoal_literal_conflict :
    s12_banned false .otherCombustible = true ∧
    s10_fireViolation { inStoveOrPit := true } = false := by decide

/-- **The burn-ban exception reads two ways**: a special event in a facility
with no fire prevention plan may have a fire under one reading but not the
other. -/
theorem burn_ban_readings_differ :
    let f : Fire := { burnBan := true, duringSpecialEvent := true }
    s10_fireViolation f = false ∧ s10_fireViolationBoth f = true := by decide

/-- Under a burn ban, being in a designated area or a barbecue pit does not help. -/
theorem burn_ban_overrides_pits (f : Fire) (h : f.burnBan = true)
    (he : f.duringSpecialEvent = false) (hp : f.facilityWithPlan = false) :
    s10_fireViolation f = true := by
  simp [s10_fireViolation, banExceptEither, h, he, hp]

/-- **A pleasure horse is a Pet**, so Sec 24 bars it from the equestrian areas
of Ray Miller, Alief Amity and Bear Creek Pioneers Parks, read literally. -/
theorem pleasure_horse_barred_from_equestrian_area :
    isPet .horse true = true ∧
    s24_violation .bearCreekPioneers {} (.pet false true) = true := by decide

/-- NRG Park Complex is exempt from every Sec 24 rule. -/
theorem nrg_exempt_from_everything (ap : Approvals) (a : Activity) :
    s24_violation .nrg ap a = false := by
  simp [s24_violation]

/-- ... and from the rules as a whole (Sec 3 with Sec 24). -/
theorem nrg_rules_never_apply (c h : Bool) : rulesApply c h .nrg = false := by
  simp [rulesApply]

/-- Sec 22's officers: one for up to 100 attendees, two for 101. -/
theorem officers_for_101 : officersRequired 51 = 1 ∧ officersRequired 100 = 1 ∧
    officersRequired 101 = 2 ∧ officersRequired 1000 = 10 := by decide

/-- Every additional 100 attendees adds exactly one officer. -/
theorem officers_step (n : Nat) (h : 1 ≤ n) :
    officersRequired (n + 100) = officersRequired n + 1 := by
  unfold officersRequired
  have h1 : (n + 100 + 99) / 100 = (n + 99) / 100 + 1 := by omega
  have h2 : 1 ≤ (n + 99) / 100 := by omega
  rw [h1]; omega

/-- The officers required always cover the attendees at 100 each. -/
theorem officers_cover (n : Nat) : n ≤ 100 * officersRequired n := by
  unfold officersRequired; omega

/-- The Sec 22 bodily-injury occurrence limit is three times the per-person limit. -/
theorem occurrence_triple : insurancePerOccurrence = 3 * insurancePerPerson := by decide

/-- A 2,000-pound pickup is a light truck; a 2,001-pound one is not, and needs
a County delivery to be allowed. -/
theorem light_truck_boundary :
    s7_truckViolation { conveyance := { primarilyProperty := true, ratedCapacityLbs := 2_000 } } = false ∧
    s7_truckViolation { conveyance := { primarilyProperty := true, ratedCapacityLbs := 2_001 } } = true ∧
    s7_truckViolation { conveyance := { primarilyProperty := true, ratedCapacityLbs := 2_001 },
                        countyDelivery := true } = false := by decide

/-- Sec 7 does not bind bicycles: a device moved by human power is not a
Vehicle, so riding off-road breaks no Sec 7 rule (Sec 24 limits wheels at
Jones Park). -/
theorem bicycles_not_vehicles :
    s7_placeViolation { conveyance := { humanPowered := true }, place := .offRoad } = false := by
  decide

/-- Maintenance and patrol vehicles may drive anywhere under Sec 7 ¶1. -/
theorem patrol_anywhere (u : VehicleUse) (h : u.maintenanceOrPatrol = true) :
    s7_placeViolation u = false := by
  simp [s7_placeViolation, h]

/-- Staying exactly 24 hours is allowed; 25 is not, without approval. -/
theorem twenty_four_hours :
    s7_overstay { inDesignatedArea := true, hoursInPark := 24 } = false ∧
    s7_overstay { inDesignatedArea := true, hoursInPark := 25 } = true := by decide

/-- Approval cures any overstay. -/
theorem approval_cures_overstay (p : Parking) (h : p.approved = true) :
    towedAtOwnersExpense p = false := by
  simp [towedAtOwnersExpense, s7_overstay, h]

/-- Only dogs, cats and horses may come in; a chicken (another domestic
animal) is always a violation, however controlled. -/
theorem chicken_always_violates (a : AnimalVisit) (h : a.creature = .otherDomestic) :
    s13_violation a = true := by
  simp [s13_violation, h]

/-- A six-foot leash complies; a seven-foot retractable leash does not. -/
theorem leash_boundary :
    s13_violation { creature := .dog, leashFeet := some 6 } = false ∧
    s13_violation { creature := .dog, leashFeet := some 7 } = true := by decide

/-- A captured wild creature is both an Animal and Wildlife, so it falls under
both Sec 8 and Sec 13 (where it is barred). -/
theorem captured_wild_double :
    isAnimal .capturedWild = true ∧ isWildlife .capturedWild = true ∧
    s13_violation { creature := .capturedWild } = true := by decide

/-- The Precinct 2 camp stove: a 16.4 oz propane cylinder is about 75 cubic
inches; a 76 cubic inch cylinder or a 12,001 Btu burner fails. -/
theorem camp_stove_limits :
    isCampStoveP2 { cylinderCubicInches := 75, btuPerBurner := 12_000 } = true ∧
    isCampStoveP2 { cylinderCubicInches := 76, btuPerBurner := 12_000 } = false ∧
    isCampStoveP2 { cylinderCubicInches := 75, btuPerBurner := 12_001 } = false ∧
    isCampStoveP2 { cylinders := 2, cylinderCubicInches := 75, btuPerBurner := 10_000 } = false := by
  decide

/-- Outside Precinct Two the definition does not limit stoves. -/
theorem camp_stove_unlimited_elsewhere (s : Stove) : isCampStove .three s = true := by
  simp [isCampStove]

/-- Beer at 0.5% is not an Alcoholic Beverage; at 0.51% it is. -/
theorem alcohol_threshold :
    isAlcoholicBeverage 50 true = false ∧ isAlcoholicBeverage 51 true = true := by decide

/-- A 51-person planned gathering is a Special Event; 50 is not. -/
theorem special_event_threshold :
    isSpecialEvent true true 51 = true ∧ isSpecialEvent true true 50 = false := by decide

/-- Glass is banned outright, so a glass beer bottle is a Sec 14 violation even
where Sec 17 lets the beer be drunk. -/
theorem glass_always_banned : s14_violation true = true := rfl

/-- Camping with authorization but outside a designated area still violates Sec 21. -/
theorem camping_needs_both : s21_violation true true false = true := rfl

/-- Sec 24's drone rule: written authorization or (designated area and line of
sight) – a drone in a designated area flown beyond line of sight violates. -/
theorem drone_line_of_sight :
    s24_violation .other {} (.drone true false false) = true ∧
    s24_violation .other {} (.drone false false true) = false := by decide

/-- An 11-year-old alone at Jones Park violates Sec 24; the same child alone at
another park does not (under Sec 24). -/
theorem jones_children :
    s24_violation .jones {} (.child 11 false) = true ∧
    s24_violation .other {} (.child 11 false) = false ∧
    s24_violation .jones {} (.child 12 false) = false := by decide

/-- Sec 12 lets generator fuel in, but Sec 24 bars generators from Jones Park. -/
theorem jones_generator : s12_banned false .generatorFuel = false ∧
    s24_violation .jones {} .generator = true := by decide

/-- A virtual geocache need not meet the container rules, but still needs
written approval. -/
theorem virtual_geocache_needs_approval :
    s26_complies { virtual := true, writtenApproval := false, contactInfoGiven := true } = false ∧
    s26_complies { virtual := true, writtenApproval := true, contactInfoGiven := true,
                   buried := true } = true := by decide

/-- A buried container never complies. -/
theorem buried_never_complies (g : Geocache) (hv : g.virtual = false) (hb : g.buried = true) :
    s26_complies g = false := by
  simp [s26_complies, hv, hb]

/-- First come, first served: a strictly earlier request beats a later one,
whatever the order they are listed in. -/
theorem earlier_wins (a b : Request) (h : a.arrivedAt < b.arrivedAt) :
    firstCome [b, a] = some a ∧ firstCome [a, b] = some a := by
  have h' : ¬ b.arrivedAt < a.arrivedAt := by omega
  simp [firstCome, h, h']

/-- Sec 27: the park rules never make lawful what other law forbids. -/
theorem other_law_still_applies (p : Bool) : allowedInPark p false = false := by
  simp [allowedInPark]

/-- The 85-decibel presumption needs prior notice. -/
theorem loudspeaker_needs_notice (d : Nat) : loudspeakerPresumedUnreasonable d false = false := by
  simp [loudspeakerPresumedUnreasonable]

/-! ### Worked cases -/

-- A dog in the car at Jones Park, off the greenway: fine under Sec 13, but Sec 24 bars pets there.
example : s13_violation { creature := .dog, confinedToVehicle := true } = false ∧
    s24_violation .jones {} (.pet false false) = true := by decide
-- A 300-person festival with full insurance and three officers complies; with two it does not.
example : s22_complies
    { writtenPermission := true, perPerson := 100_000_00,
      perOccurrenceBodily := 300_000_00, propertyDamage := 100_000_00,
      countyNamedInsured := true, attendees := 300, officers := 3 } = true := by decide
example : s22_complies
    { writtenPermission := true, perPerson := 100_000_00,
      perOccurrenceBodily := 300_000_00, propertyDamage := 100_000_00,
      countyNamedInsured := true, attendees := 300, officers := 2 } = false := by decide
-- Fireworks are always banned; propane for cooking is not.
example : s12_banned true .fireworks = true ∧ s12_banned false .cookingFuel = false := by decide
-- Black powder for an authorized reenactment is allowed.
example : s12_banned true .reenactmentBlackPowder = false := by decide
-- Rules adopted before September 1, 2015 do not govern on that date.
example : theseRulesInForce 20150831 = false ∧ theseRulesInForce 20150901 = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(32, "Sec_1_Authority-Park_Rules"),
   (32, "Sec_2_Administration-Park_Rules"),
   (32, "Sec_3_Areas_Covered-Park_Rules"),
   (32, "Sec_4_Definitions-Park_Rules"),
   (32, "Sec_5_Park_Use"),
   (32, "Sec_6_Park_Hours_Of_Operation"),
   (32, "Sec_7_Vehicles"),
   (32, "Sec_8_Wildlife"),
   (32, "Sec_9_Plant_Life"),
   (32, "Sec_10_Fires/Smoking"),
   (32, "Sec_11_Weapons"),
   (32, "Sec_12_Explosives"),
   (32, "Sec_13_Animals"),
   (32, "Sec_14_Glass_Beverage_Containers"),
   (32, "Sec_15_Metal_Detectors"),
   (32, "Sec_16_Reservations"),
   (32, "Sec_18_Use_Of_Loudspeakers"),
   (32, "Sec_19_Dumping_And_Littering"),
   (32, "Sec_20_Solicitations_And_Sale_Of_Goods_And_Services"),
   (32, "Sec_21_Camping"),
   (32, "Sec_22_Special_Events"),
   (32, "Sec_23_Special_Rules_For_Specific_Park_Facilities"),
   (32, "Sec_24_Special_Provisions"),
   (32, "Sec_25_Park_Signs"),
   (32, "Sec_26_Geocaching"),
   (32, "Sec_27_Effect_On_Existing_Law"),
   (32, "Sec_28_Enforcement"),
   (32, "Sec_30_Amendments"),
   (32, "Sec_31_Posting"),
   (32, "Sec_32_Offenses"),
   (32, "Sec_33_Effective_Date")]

#guard countyCitesExist countyCites

/-- State sections the rules rest on or cite. -/
def cites : List (Code × String) :=
  [(.LG, "320.0455"), (.LG, "320.001"), (.PE, "42.01"), (.PE, "46.01"), (.CR, "2A.001")]

#guard citesExist cites

-- Sec 4 cites "Article 2.12 of the Texas Code of Criminal Procedure"; the
-- corpus has no Article 2.12 (the peace officer list is now Art. 2A.001).
#guard !citesExist [(.CR, "2.12")]

end TxLaw.Harris.Rules.ParksRules
