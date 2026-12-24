import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 46, Article IV: sightseeing, charter and chauffeured limousine services

Written from the printed code (Supplement No. 92; Chapter 46, Article IV, as
amended through Ord. No. 2025-1050), in three passes:

1. **Types** – a vehicle (body, seats, model year, price), a service's route.
2. **The text, section by section** – the § 46-191 definitions of a chauffeured
   limousine, a passenger van, a sightseeing or charter vehicle and service;
   Division 2 (sightseeing and charter, §§ 46-200 to 46-218) and Division 3
   (limousines, §§ 46-230 to 46-245): permits, terms, fees, insurance,
   lights, hours, fares and airport rules.
3. **Statements and proofs.**

Age follows § 46-191: "The model year shall always count as the first full
year", so a vehicle of model year `m` is `y - m + 1` years old in year `y`.

What the text leaves open, each stated as a theorem:

* **An eight-seat "passenger van" that is not a passenger van.** § 46-191(d)
  admits as a limousine "A passenger van ... with a passenger capacity of eight
  to 15 persons", but "Passenger van" is defined as seating "not less than nine
  but not more than 15"; an eight-person van satisfies the first and not the
  second (`eight_seat_van`).
* **Limousines age out and back in.** A luxury sedan that is neither a classic
  nor of special interest may be a limousine up to 15 years old, and again as
  an "antique" at 25; from 16 to 24 it may not (`limousine_age_gap`). A classic
  or special interest vehicle qualifies at any age.
* **A charter is not a "sightseeing or charter service", as defined.** § 46-191
  defines "Charter service" as carrying passengers "to specific
  destination(s)", but "Sightseeing or charter service", the term § 46-201
  uses, is a copy of the "Sightseeing service" definition with "by charter"
  inserted: a route "providing for eventual discharge at the place at which
  such passengers are picked up", expressly excluding discharge elsewhere. A
  one-way charter, which § 46-202(b) authorizes, falls outside that defined
  term (`one_way_charter_outside_term`). This is a drafting slip, not a hole:
  § 46-201 also forbids driving "any ... charter service motor vehicle" without
  a permit, § 46-200 applies Division 2 to "charter and sightseeing services",
  and § 46-191's definitions yield "where the context clearly indicates a
  different meaning", as § 46-202(b) does.
* **Lights on at different hours.** Sightseeing and charter lights are lit
  "from one-half hour after sunset to one-half hour before sunrise"
  (§ 46-208(c)); limousine lights "from one-half hour before sunset to one-half
  hour after sunrise" (§ 46-236(c)). The limousine window is an hour longer at
  each end of the night, read together (`light_windows_differ`).
* **§ 46-202(a) is missing words.** It authorizes the sightseeing permittee "to
  operate in a manner under which persons picked up." — the clause stops
  there; the rest of the section supplies the sense (return to the point of
  origin). Recorded as an open question.
* **Insurance lapse ends a "license".** § 46-238(e) suspends the *permit* on
  lapse but says that without replacement "the license shall automatically
  terminate", as § 46-549(e) does for wheelchair accessible service providers;
  the parallel §§ 46-67(b), 46-176(c) and 46-207(b) terminate the permit
  (`lapse_terminates_license_word`).
* **Fare changes: 30 days before, or 5 days after.** A sightseeing or charter
  permittee files fare changes "not later than 30 days before the effective
  date" (§ 46-209); a limousine permittee "within five calendar days of the
  change" (§ 46-243) (`fare_notice_contrast`).

Not modelled: the CPI adjustment of the $32,500 and $38,644.57 price floors;
the director's designations (luxury vehicle, passenger van, special
interest); route approval (§ 46-210). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch46Limousines

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 46-207(a) requires "commercial automobile liability insurance meeting all
requirements of Chapter 643 of the Texas Transportation Code"; § 643.101 is
that chapter's insurance requirement. Article IV is enforced as an ordinance
(§ 46-12). -/
def cites : List (Code × String) := [(.TN, "643.101"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["46-191", "46-200", "46-201", "46-202", "46-204", "46-207", "46-208", "46-209", "46-210",
   "46-211", "46-216", "46-218", "46-230", "46-231", "46-232", "46-233", "46-234", "46-235",
   "46-236", "46-237", "46-238", "46-239", "46-240", "46-241", "46-242", "46-243", "46-245",
   "46-549"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Vehicles (§ 46-191) -/

/-- § 46-191: "The age of the vehicle will be measured from the manufacturer
model year date. The model year shall always count as the first full year." -/
def age (modelYear year : Nat) : Nat := year + 1 - modelYear

/-- The body types § 46-191 names. -/
inductive Body where
  | sedan | extended | suv | van | other
  deriving DecidableEq, Repr

/-- A vehicle, as the definitions need it. -/
structure Vehicle where
  body : Body
  /-- passenger capacity, including the driver -/
  capacity : Nat
  modelYear : Nat
  /-- "Luxury motor vehicle": livery edition, a price floor met, or designated -/
  luxury : Bool
  /-- inches the factory wheelbase was extended -/
  extension : Nat
  /-- manufacturer's suggested base price, in cents -/
  msrp : Cents
  /-- recognized by the Classic Car Club of America, or of special interest -/
  classicOrSpecial : Bool
  deriving DecidableEq, Repr

/-- § 46-191 "Passenger van means a motor vehicle built on a small truck
chassis ... seating capacity of not less than nine but not more than 15
persons, including the driver." -/
def isPassengerVan (v : Vehicle) : Bool :=
  v.body == .van && 9 ≤ v.capacity && v.capacity ≤ 15

/-- § 46-191 "antique means a vehicle that is 25 years old or older". -/
def isAntique (v : Vehicle) (year : Nat) : Bool := 25 ≤ age v.modelYear year

/-- § 46-191 "Chauffeured limousine means" (a)–(e), in year `year`:
a. a luxury sedan, "five or six persons", "less than or equal to 15 years";
b. an extended body, "no more than 15 persons", "less than or equal to ten
   years", extended "by 40 inches or more";
c. a luxury SUV, "not less than five persons nor more than nine", 15 years;
d. "A passenger van ... with a passenger capacity of eight to 15 persons", ten
   years, base price "not less than $32,500.00" (the unadjusted figure);
e. "An antique, classic, or special interest vehicle".
Case (d) is written as its own words say, without requiring `isPassengerVan`. -/
def isLimousine (v : Vehicle) (year : Nat) : Bool :=
  let a := age v.modelYear year
  (v.body == .sedan && v.luxury && (v.capacity == 5 || v.capacity == 6) && a ≤ 15) ||
  (v.body == .extended && v.capacity ≤ 15 && a ≤ 10 && 40 ≤ v.extension) ||
  (v.body == .suv && v.luxury && 5 ≤ v.capacity && v.capacity ≤ 9 && a ≤ 15) ||
  (v.body == .van && 8 ≤ v.capacity && v.capacity ≤ 15 && a ≤ 10 && dollars 32_500 ≤ v.msrp) ||
  isAntique v year || v.classicOrSpecial

/-- § 46-191(d), read so that "passenger van" carries its defined meaning. -/
def isLimousineVanStrict (v : Vehicle) (year : Nat) : Bool :=
  isPassengerVan v && v.capacity ≤ 15 && age v.modelYear year ≤ 10 && dollars 32_500 ≤ v.msrp

/-- § 46-191 "Sightseeing or charter vehicle means a motor vehicle with a
manufacturer's seating capacity of 16 persons or more, including the driver". -/
def isSightseeingVehicle (capacity : Nat) : Bool := 16 ≤ capacity

/-- A service's pattern of travel. -/
structure Route where
  /-- passengers end where they were picked up -/
  returnsToOrigin : Bool
  /-- stops at points of public interest -/
  publicInterestStops : Bool
  deriving DecidableEq, Repr

/-- § 46-191 "Charter service means the transporting of passengers by charter
from the same or various points of origin to specific destination(s)." The
definition puts no condition on the route: any destination will do. -/
def isCharterService (_r : Route) : Bool := true

/-- § 46-191 "Sightseeing or charter service means the transporting of
passengers by charter ... upon a route including stops at various points of
public interest and providing for eventual discharge at the place at which such
passengers are picked up. From such definition is specifically excluded the
discharge of passengers from points other than those at which they are picked up." -/
def isSightseeingOrCharterService (r : Route) : Bool := r.returnsToOrigin && r.publicInterestStops

/-! ## 2. Sightseeing and charter (§§ 46-200 to 46-218) -/

/-- §§ 46-200, 46-230: Division 2 applies to "charter and sightseeing
services", Division 3 to "chauffeured limousine services". -/
inductive Division where
  | sightseeingCharter | limousine
  deriving DecidableEq, Repr

/-- §§ 46-200, 46-230: which division governs a vehicle, by its seats: 16 or
more is a sightseeing or charter vehicle; a limousine otherwise. -/
def divisionFor (v : Vehicle) (year : Nat) : Option Division :=
  if 16 ≤ v.capacity then some .sightseeingCharter
  else if isLimousine v year then some .limousine else none

/-- § 46-210: a sightseeing vehicle runs "only over and along routes and
schedules filed with and approved by the director". -/
def routeOffense (onApprovedRoute : Bool) : Bool := !onApprovedRoute

/-- § 46-201: operating or driving without both permit and license is unlawful.
(§ 46-14(e) excuses the sightseeing driver from the Article I license; § 46-201
still requires "a license".) -/
def sightseeingOffense (permit license : Bool) : Bool := !permit || !license

/-- §§ 46-202(a)–(b), 46-235(a): permits run "a term of five years". -/
def permitYears : Nat := 5

/-- § 46-202(a): "A sightseeing service permittee shall wait for the passengers
and return them to the point of origin"; discharging elsewhere is ground for
termination. -/
def sightseeingTerminationGround (dischargedElsewhere : Bool) : Bool := dischargedElsewhere

/-- § 46-204(b)(1): the applicant must "Be not less than 18 years of age". -/
def applicantAgeOk (a : Nat) : Bool := 18 ≤ a

/-- §§ 46-204(d), 46-233(c): a change in partners or officers "reported to the
director within ten days after the change". -/
def changeReportedInTime (days : Nat) : Bool := days ≤ 10

/-- §§ 46-204(h), 46-234(c): a hearing requested "within 15 business days". -/
def hearingTimely (businessDays : Nat) : Bool := businessDays ≤ 15

/-- §§ 46-207(b), 46-238(e): the permit after an uncured lapse. `none`: no
lapse or replaced. -/
inductive LapseState where
  | active | suspended | terminated
  deriving DecidableEq, Repr

/-- § 46-207(b): suspended at lapse, terminated after the tenth business day. -/
def afterLapse (businessDays : Option Nat) : LapseState :=
  match businessDays with
  | none => .active
  | some b => if b ≤ 10 then .suspended else .terminated

/-- § 46-208(b), and § 46-161(a) for pedicabs: "cleaned and disinfected at least
once in each 24-hour period". -/
def cleanedInTime (hoursSince : Nat) : Bool := hoursSince ≤ 24

/-- § 46-208(c): sightseeing lights "lit from one-half hour after sunset to
one-half hour before sunrise". Seconds of a day; `sunset` in the evening,
`sunrise` in the morning. -/
def sightseeingLightsOn (sunrise sunset s : Nat) : Bool :=
  sunset + 1800 ≤ s || s + 1800 ≤ sunrise

/-- § 46-236(c): limousine lights "in operation from one-half hour before
sunset to one-half hour after sunrise". -/
def limousineLightsOn (sunrise sunset s : Nat) : Bool :=
  sunset ≤ s + 1800 || s ≤ sunrise + 1800

/-- § 46-208(e): a valid state inspection "in the last twelve months" suffices.
§ 1-2: calendar months. **A choice:** through the same date a year on; §§ 46-218
and 46-235(b)'s "preceding" periods likewise take in the matching day
(`CaseLaw.inspectionLookBack`). -/
def stateInspectionSuffices (inspected today : Day) : Bool :=
  decide (today ≤ plusMonths inspected 12)

/- The twelve months from 1 March 2027 are 366 days. -/
example : stateInspectionSuffices (date 2027 3 1) (date 2028 3 1) = true ∧
    stateInspectionSuffices (date 2027 3 1) (date 2028 3 2) = false := by decide

/-- §§ 46-208(g), 46-239(c), as § 46-113: no more than 12 hours driving in any
24 consecutive hours. Hours as a list, `true` for driving. -/
def hoursOk (sched : List Bool) : Bool :=
  (List.range (sched.length + 1)).all fun i => ((sched.drop i).take 24).count true ≤ 12

/-- § 46-209: fare changes filed "not later than 30 days before the effective
date"; days are numbered. -/
def sightseeingFareChangeOk (filedDay effectiveDay : Nat) : Bool := filedDay + 30 ≤ effectiveDay

/-- §§ 46-211(a), 46-232(a): the annual fee in "two installments on or before
January 1 and March 1". -/
def installments : List (Nat × Nat) := [(1, 1), (3, 1)]

/-- §§ 46-211(a), 46-232(a): proration "for each month or fraction thereof
remaining in the calendar year", for a permit issued in month `m`. -/
def proratedMonths (m : Nat) : Nat := 13 - m

/-- §§ 46-216, 46-245: "A permit may not be transferred." -/
def transferable : Bool := false

/-- § 46-218: a temporary decal for "30 consecutive calendar days"; the vehicle
inspected "within twelve months preceding", or, if no more than two years old,
holding a valid state inspection. The months are calendar months (§ 1-2);
`vehicleAge` is § 46-191's model-year age (`age`). -/
def sightseeingTempOk (inspected today : Day) (vehicleAge : Nat) (stateInspection : Bool) : Bool :=
  decide (today ≤ plusMonths inspected 12) || (vehicleAge ≤ 2 && stateInspection)

/-- § 46-235(b): a limousine temporary decal needs inspection "within six
months preceding", calendar months (§ 1-2). -/
def limousineTempOk (inspected today : Day) : Bool := decide (today ≤ plusMonths inspected 6)

/- Six months from 31 August 2027 end on 29 February 2028. -/
example : limousineTempOk (date 2027 8 31) (date 2028 2 29) = true ∧
    limousineTempOk (date 2027 8 31) (date 2028 3 1) = false := by decide

/-! ## 3. Limousines (§§ 46-230 to 46-245) -/

/-- § 46-191 "Chauffeured limousine service": "Specifically excluded from this
definition are" vehicles in "any phase of a funeral or funeral service" (a.),
other classes "permitted and licensed by the city" (b.) and vehicles "operating
under a contract with the city" (c.). -/
inductive ServiceExclusion where
  | funeral | otherPermittedClass | cityContract
  deriving DecidableEq, Repr

/-- § 46-231(a)–(b): the permit is required of a "chauffeured limousine
service", so not for an excluded use; (b) is the affirmative defense, "not being
operated for the purpose of serving any passenger in exchange for consideration
or the trip originated in a jurisdiction outside the city" where it runs
lawfully. -/
def limousinePermitOffense (permit forPay outsideLawful : Bool)
    (excluded : Option ServiceExclusion := none) : Bool :=
  !permit && excluded.isNone && forPay && !outsideLawful

/-- § 46-233(g): operating at a city airport without airport privileges. -/
def airportPrivilegeOffense (atAirport privileges : Bool) : Bool := atAirport && !privileges

/-- § 46-235(a): renewal filed "at least 60 days prior to the expiration". -/
def renewalFiledInTime (filedDay expiryDay : Nat) : Bool := filedDay + 60 ≤ expiryDay

/-- § 46-236(a): inspection "at intervals not exceeding 12 months" and "before
January 1st of each year". The interval of calendar months (§ 1-2) from the
`last` inspection. -/
def inspectionCurrent (last today : Day) : Bool := decide (today ≤ plusMonths last 12)

/- The twelve months from 1 March 2027 are 366 days. -/
example : inspectionCurrent (date 2027 3 1) (date 2028 3 1) = true ∧
    inspectionCurrent (date 2027 3 1) (date 2028 3 2) = false := by decide

/-- § 46-237: after notice of a defect the limousine "shall not be operated
... until it has been reinspected and determined to be in compliance"; a
vehicle not submitted on request is suspended until it is. -/
def mayOperateAfterNotice (noticed reinspectedOk : Bool) : Bool := !noticed || reinspectedOk

/-- § 46-238(b): "not less than $500,000.00 combined single limit per accident". -/
def limousineInsuranceOk (limit : Cents) (cityInsured : Bool) : Bool :=
  dollars 500_000 ≤ limit && cityInsured

/-- § 46-238(d): an insurer is released on "written notice ... at least 30 days before". -/
def insurerReleaseOk (noticeDays : Nat) : Bool := 30 ≤ noticeDays

/-- What § 46-238(e) says ends after ten business days without a policy. -/
inductive Instrument where
  | permit | license
  deriving DecidableEq, Repr

/-- The instrument each insurance section terminates: §§ 46-67(b), 46-176(c),
46-207(b) "the permit"; §§ 46-238(e), 46-549(e) "the license". -/
def terminatedOnLapse : List (String × Instrument) :=
  [("46-67", .permit), ("46-176", .permit), ("46-207", .permit), ("46-238", .license),
   ("46-549", .license)]

/-- § 46-239(a)–(b), (e): (a) no operating without a license; (b) "At all times
while in service" the licensee displays it on his upper chest; (e) the defense
for a person engaged to repair or service a vehicle not in service. In a
prosecution under (b) an undisplayed license is presumed not held, but in
service the failure to display is itself the offense. -/
def limoLicenseOffense (licensed displayed repairing inService : Bool) : Bool :=
  !(repairing && !inService) && (!licensed || (inService && !displayed))

/-- § 46-240(a): rental records kept "for a period of two years from the date of contract". -/
def recordKeptOk (yearsSince : Nat) (kept : Bool) : Bool := 2 ≤ yearsSince || kept

/-- § 46-240(a): the fields a rental agreement must hold; airport trips add three. -/
def agreementFields (airport : Bool) : Nat := 6 + (if airport then 3 else 0)

/-- § 46-241(b): a limousine at a place of public accommodation must be hired
at the time; "If the licensee fails to produce a rental agreement evidencing
compliance it shall be presumed" the presence was unlawful. The presumption
yields to proof: `hireProved` is what the evidence otherwise shows about the
hire, `none` if nothing, and then the agreement decides. -/
def accommodationOffense (atAccommodation : Bool) (hireProved : Option Bool)
    (agreementShown : Bool) : Bool :=
  atAccommodation && !(hireProved.getD agreementShown)

/-- § 46-241(b), second sentence: the licensee's own duty "to present a copy of
the rental agreement ... upon request", apart from whether the car was hired. -/
def agreementPresentOffense (requested presented : Bool) : Bool := requested && !presented

/-- § 46-241(c): a limousine shows "only ... the permittee's company name";
a passenger van may add logo and telephone number. -/
def exteriorOk (isVan logo phone : Bool) : Bool := isVan || (!logo && !phone)

/-- § 46-242: at an airport only to drop off or to serve deplaning passengers,
stand only while loading under a rental agreement, and only with an AVI tag. -/
def airportOffense (purposeOk standingOk aviTag : Bool) : Bool :=
  !purposeOk || !standingOk || !aviTag

/-- § 46-243: fare changes reported "within five calendar days of the change". -/
def limoFareChangeOk (changeDay reportDay : Nat) : Bool := reportDay ≤ changeDay + 5

/-! ## 4. Statements and proofs -/

/-- A 2020 luxury van seating eight, priced at $40,000, is a limousine under (d)
in 2025, but not a "passenger van" as defined. -/
theorem eight_seat_van :
    let v : Vehicle := ⟨.van, 8, 2020, false, 0, dollars 40_000, false⟩
    isLimousine v 2025 = true ∧ isPassengerVan v = false ∧ isLimousineVanStrict v 2025 = false := by
  decide

/-- The two readings of (d) differ only at eight seats. -/
theorem van_readings_differ_at_eight (v : Vehicle) (y : Nat) (hb : v.body = .van)
    (hc : v.capacity ≠ 8) (hcap : v.capacity ≤ 15) :
    (v.body == .van && 8 ≤ v.capacity && v.capacity ≤ 15 && age v.modelYear y ≤ 10 &&
      dollars 32_500 ≤ v.msrp) = isLimousineVanStrict v y := by
  simp only [isLimousineVanStrict, isPassengerVan, hb]
  by_cases h9 : 9 ≤ v.capacity
  · have h8 : 8 ≤ v.capacity := by omega
    simp [h8, h9, hcap]
  · have h8 : ¬ 8 ≤ v.capacity := by omega
    simp [h8, h9]

/-- A 2005 luxury sedan for five, neither classic nor of special interest: a
limousine in 2019 (age 15), not in 2020 (16) to 2028 (24), and again in 2029
(25) as an antique. -/
theorem limousine_age_gap :
    let v : Vehicle := ⟨.sedan, 5, 2005, true, 0, dollars 50_000, false⟩
    isLimousine v 2019 = true ∧ isLimousine v 2020 = false ∧
    isLimousine v 2028 = false ∧ isLimousine v 2029 = true := by decide

/-- The same sedan recognized as a classic is a limousine at 18. -/
example : isLimousine ⟨.sedan, 5, 2005, true, 0, dollars 50_000, true⟩ 2022 = true := by decide

/-- § 46-191: the model year is the first year, so a 2025 model is one year old in 2025. -/
example : age 2025 2025 = 1 ∧ age 2010 2024 = 15 := by decide

/-- Limousines (at most 15 seats, cases a–d) and sightseeing vehicles (16 or
more) never overlap by capacity. -/
theorem limousine_sightseeing_disjoint (c : Nat) (h : c ≤ 15) : isSightseeingVehicle c = false := by
  simp [isSightseeingVehicle]; omega

/-- A one-way charter is a "charter service" but not a "sightseeing or charter
service" as § 46-191 defines it. (§ 46-201's second limb, "any ... charter
service motor vehicle", and the definitions' context clause still reach it.) -/
theorem one_way_charter_outside_term :
    isCharterService ⟨false, false⟩ = true ∧ isSightseeingOrCharterService ⟨false, false⟩ = false := by
  decide

/-- Every round trip with stops at points of interest is within the defined term. -/
theorem round_tour_inside (r : Route) (h1 : r.returnsToOrigin = true) (h2 : r.publicInterestStops = true) :
    isSightseeingOrCharterService r = true := by simp [isSightseeingOrCharterService, h1, h2]

/-- With sunset at 8 p.m. and sunrise at 6:30 a.m.: at 8:15 p.m. and at 6:15 a.m.
a limousine's lights must be on and a sightseeing bus's need not be. -/
theorem light_windows_differ :
    let rise := hms 6 30 0
    let set := hms 20 0 0
    limousineLightsOn rise set (hms 20 15 0) = true ∧
    sightseeingLightsOn rise set (hms 20 15 0) = false ∧
    limousineLightsOn rise set (hms 6 15 0) = true ∧
    sightseeingLightsOn rise set (hms 6 15 0) = false := by decide

/-- Whenever a sightseeing vehicle's lights must be on, so must a limousine's. -/
theorem sightseeing_window_inside_limousine (r t s : Nat) (h : sightseeingLightsOn r t s = true) :
    limousineLightsOn r t s = true := by
  simp only [sightseeingLightsOn, limousineLightsOn, Bool.or_eq_true, decide_eq_true_eq] at *
  omega

/-- §§ 46-238(e) and 46-549(e) terminate a license, not the permit, on an
insurance lapse. -/
theorem lapse_terminates_license_word :
    (terminatedOnLapse.filter (·.2 == .license)).map (·.1) = ["46-238", "46-549"] := by decide

/-- § 46-209 against § 46-243: a fare change on day 100 may be reported by a
limousine on day 105, but a sightseeing permittee had to file by day 70. -/
theorem fare_notice_contrast :
    limoFareChangeOk 100 105 = true ∧ sightseeingFareChangeOk 70 100 = true ∧
    sightseeingFareChangeOk 71 100 = false := by decide

/-- Temporary decals: a vehicle inspected nine months ago serves a sightseeing
permittee, not a limousine permittee. -/
theorem temp_decal_contrast :
    sightseeingTempOk (date 2027 1 1) (date 2027 10 1) 5 false = true ∧
    limousineTempOk (date 2027 1 1) (date 2027 10 1) = false := by decide

/-- § 46-231(b): an empty limousine running home needs no Houston permit; one
serving a Houston-originated fare does. -/
example : limousinePermitOffense false false false = false ∧
    limousinePermitOffense false true false = true ∧
    limousinePermitOffense false true true = false := by decide

/-- § 46-191: hired only to carry mourners at a funeral, no permit is needed. -/
example : limousinePermitOffense false true false (some .funeral) = false := by decide

/-- § 46-239: in service an undisplayed license is an offense; off duty a
licensed driver may pocket it; an unlicensed one may drive only to repair. -/
example : limoLicenseOffense true false false true = true ∧
    limoLicenseOffense true false false false = false ∧
    limoLicenseOffense false false false false = true ∧
    limoLicenseOffense false false true false = false := by decide

/-- § 46-241(b): no agreement shown is presumed unlawful; proof of the hire
rebuts it. -/
example : accommodationOffense true none false = true ∧
    accommodationOffense true (some true) false = false ∧
    accommodationOffense true (some false) true = true := by decide

/-- § 46-241(b): a hired car is lawfully there, but refusing the agreement on
request still breaks the licensee's duty. -/
example : accommodationOffense true (some true) false = false ∧
    agreementPresentOffense true false = true ∧ agreementPresentOffense true true = false := by decide

/-- § 46-238: $500,000 combined single limit, city named. -/
example : limousineInsuranceOk (dollars 500_000) true = true ∧
    limousineInsuranceOk (dollars 499_999) true = false := by
  decide

/-- § 46-235(a): a renewal filed 60 days ahead is in time; 59 is not. -/
example : renewalFiledInTime 0 60 = true ∧ renewalFiledInTime 1 60 = false := by decide

/-- § 46-240: an airport trip's agreement has nine fields. -/
example : agreementFields true = 9 ∧ agreementFields false = 6 := by decide

/-- §§ 46-200, 46-230: a 20-seat coach is in Division 2; a 2024 stretch sedan in Division 3. -/
example : divisionFor ⟨.other, 20, 2020, false, 0, 0, false⟩ 2025 = some .sightseeingCharter ∧
    divisionFor ⟨.extended, 10, 2024, false, 48, 0, false⟩ 2025 = some .limousine := by decide

/-- § 46-207(b): day 10 suspended, day 11 terminated. -/
example : afterLapse (some 10) = .suspended ∧ afterLapse (some 11) = .terminated := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def vanEightSeats : OpenQuestion where
  sections := [(.TN, "643.101")]
  question := "Houston Code § 46-191: is an eight-person van a 'chauffeured limousine' \
    under (d), when 'passenger van' is defined to seat nine to fifteen?"
  assumed := "Both readings are modelled (`isLimousine`, `isLimousineVanStrict`)."

def sightseeingClause : OpenQuestion where
  sections := [(.TN, "643.101")]
  question := "Houston Code § 46-202(a): what does the incomplete clause 'operate in a \
    manner under which persons picked up' authorize?"
  assumed := "Read with the rest of (a): carry passengers and return them to the point of origin."

theorem vanEightSeats_settled : Settled vanEightSeats := sorry
theorem sightseeingClause_settled : Settled sightseeingClause := sorry

def inspectionLookBack : OpenQuestion where
  sections := [(.TN, "643.101")]
  question := "Houston Code §§ 46-208(e), 46-218, 46-235(b): is an inspection made on the \
    same date twelve (or six) months before still 'in the last twelve months' or 'within' \
    the months 'preceding'?"
  assumed := "Yes (`stateInspectionSuffices`, `sightseeingTempOk`, `limousineTempOk`)."

theorem inspectionLookBack_settled : Settled inspectionLookBack := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch46Limousines
