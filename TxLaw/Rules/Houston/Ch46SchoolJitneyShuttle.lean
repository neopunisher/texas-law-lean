import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 46, Articles V–VII: school vehicles, jitneys and low-speed shuttles

Written from the printed code (Supplement No. 92; Chapter 46, Articles V, VI
and VII, as amended through Ord. No. 2025-1050), in three passes:

1. **Types** – a vehicle's seats, speed and model year; an application.
2. **The text, article by article** – for each: what the vehicle is, the permit
   and license, its term and fee dates, inspection, insurance, age, marking,
   zones and rates, and the 12-hour driving limit.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **Criteria (5) and (6) do not exist.** § 46-288(b) gives a hearing for a
  denial "on the basis of any of criteria (2) through (6), above"; § 46-288(a)
  lists four (`criteria_two_to_six`).
* **The jitney age limit has no edge.** § 46-353(a) bars a jitney "more than 15
  years old", but (b) lets an older jitney keep running if inspected before
  the permit expires and (c) lets one be put into service "beyond the age
  limitations" if inspected. Every compliant jitney may run at any age
  (`jitney_age_limit_swallowed`); the low-speed shuttle limit of § 46-424 yields
  only for a wheelchair accessible shuttle inspected under § 46-11.6
  (`shuttle_age_limit_binds`).
* **Fifteen days or fifteen business days.** A jitney applicant's first appeal
  is due "within 15 business days" (§ 46-335(b)), the appeal after an amended
  application "within 15 days" (§ 46-335(c)); for shuttles (§ 46-396(d)) both
  are business days (`jitney_second_appeal_shorter`).
* **A corporation must hold a driver's license.** § 46-331(b)(5) requires
  every jitney permit applicant to "Hold a current and valid class A, B, or C
  Texas driver license"; unlike § 46-151(b)(4) (pedicabs) and § 46-391(b)(5)
  (shuttles), it is not limited to natural persons, though (3) is. Read
  literally, an entity cannot qualify (`entity_jitney_applicant_fails`).
* **Paid "on or before" June 1, inspected "before" June 1.** As for pedicabs,
  §§ 46-394(a) and 46-397(b) split on the day itself (`june_first_split`).

A part year costs half: "an amount equal to ½ of the foregoing fees", after
March 1 for school vehicles (§ 46-289(b)) and after December for jitneys
(§ 46-336(a)). The ½ is on the printed pages; text extraction drops it.

Not modelled: zone maps and filed rates (inputs); the director's approval of
colors; the Texas Administrative Code certificate (a Bool). § 46-371 also
excludes "a motorized mobility device, as defined by § 542.009 of the
Transportation Code"; that section is not in this project's corpus, so it is
not cited here (a gap in the corpus, not in the ordinance). A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch46SchoolJitneyShuttle

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 46-292(a) requires insurance "meeting all requirements of Chapter 643 of
the Texas Transportation Code" (§ 643.101); § 46-371 defines low-speed shuttles
against Transportation Code §§ 541.201, 551.201 and 551.351. -/
def cites : List (Code × String) :=
  [(.TN, "643.101"), (.TN, "541.201"), (.TN, "551.201"), (.TN, "551.351")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["46-1", "46-11.6", "46-276", "46-278", "46-286", "46-287", "46-288", "46-289", "46-290", "46-291", "46-292",
   "46-293", "46-294", "46-301", "46-302", "46-303", "46-304",
   "46-321", "46-323", "46-331", "46-332", "46-333", "46-335", "46-336", "46-337", "46-338",
   "46-339", "46-340", "46-341", "46-342", "46-351", "46-352", "46-353", "46-354",
   "46-371", "46-373", "46-391", "46-392", "46-394", "46-396", "46-397", "46-398", "46-399",
   "46-400", "46-401", "46-402", "46-403", "46-421", "46-422", "46-423", "46-424", "46-425",
   "46-426"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Common rules -/

/-- §§ 46-354(g), 46-426(f): no more than 12 hours driving "in any consecutive
24-hour period". Hours as a list, `true` for driving. -/
def hoursOk (sched : List Bool) : Bool :=
  (List.range (sched.length + 1)).all fun i => ((sched.drop i).take 24).count true ≤ 12

/-- §§ 46-354(g), 46-426(f): the hours log kept "for a period of six months". -/
def logMonths : Nat := 6

/-- §§ 46-337(a), 46-397(a): "cleaned and disinfected at least once in each 24-hour period". -/
def cleanedInTime (hoursSince : Nat) : Bool := hoursSince ≤ 24

/-- The insurance lapse rule of §§ 46-292(b), 46-338(b), 46-398(b): suspended at
lapse; "on or before the tenth business day" a replacement saves the permit. -/
def terminatedAfterLapse (businessDays : Nat) : Bool := 10 < businessDays

/-- §§ 46-341(a), 46-402(a): a change of owners voids the permit "unless an
application for transfer is filed within ten days". -/
def survivesChange (daysToFile : Nat) : Bool := daysToFile ≤ 10

/-- §§ 46-291(a), 46-342(a), 46-403(a): permits are "valid for five years". -/
def permitYears : Nat := 5

/-- §§ 46-353(a), 46-424: a vehicle "is considered to be 15 years old on the
31st day of May of the 15th year following the manufacturer's model year". -/
def fifteenOn (modelYear : Nat) : Day := date (modelYear + 15) 5 31

/-- "more than 15 years old": after that day. -/
def overAge (modelYear : Nat) (d : Day) : Bool := decide ((fifteenOn modelYear).n < d.n)

/-! ## 2. School vehicles (Article V) -/

/-- § 46-276 "School vehicle means any motorized vehicle ... with a
manufacturer's rated seating capacity of not more than 15 passengers, including
the driver, that is used for hire to transport students to or from any school
... or that is used under the sponsorship of the school to transport students to
or from any school-sponsored activity" of a school in the city (`forHire` and
`sponsored` each mean such a use for a school "situated in the city"). The term excludes a vehicle "owned or
leased by the person who operates the school and operated by that person's
employees for the primary purpose of providing transportation to students of the
school", and a bus under state or federal licensing. **A choice:** "for hire"
belongs to the first use only, since the second opens its own "that is used". -/
def isSchoolVehicle (seats : Nat)
    (forHire sponsored ownedOrLeasedBySchool drivenByItsEmployees primarilyForItsStudents
      licensedBus : Bool) : Bool :=
  seats ≤ 15 && (forHire || sponsored) &&
  !(ownedOrLeasedBySchool && drivenByItsEmployees && primarilyForItsStudents) && !licensedBus

/-- § 46-276 "School" includes programs "for students under 21 years of age"
with special needs, and job training centers "regardless of the age". -/
def isStudentProgram (age : Nat) (specialNeeds jobCenter regularSchool : Bool) : Bool :=
  regularSchool || jobCenter || (specialNeeds && age < 21)

/-- § 46-278: a vehicle under another article "may [not] be utilized as a school
vehicle except by additionally complying with this article". -/
def otherArticleVehicleOk (usedForStudents compliesArticleV : Bool) : Bool :=
  !usedForStudents || compliesArticleV

/-- § 46-286(b): driving without a license and designation on the permit, with
the defense "that the vehicle was not being used for the transport of any student". -/
def schoolDriverOffense (licensed designated carryingStudent : Bool) : Bool :=
  !(licensed && designated) && carryingStudent

/-- § 46-287(a): the application comes with five things: the vehicles, the
licensees, each licensee's state certificate, evidence of qualifications, and a
place of business in the metropolitan area. -/
def schoolApplicationOk (vehicles licensees certificates qualifications placeOfBusiness : Bool) : Bool :=
  vehicles && licensees && certificates && qualifications && placeOfBusiness

/-- § 46-288(a): the four grounds to refuse a permit. -/
def schoolDenialGrounds (unfit noCertificate : Bool) (naturalAge : Option Nat) (falseInfo : Bool) : Bool :=
  unfit || noCertificate || (match naturalAge with | some a => a < 18 | none => false) || falseInfo

/-- The number of criteria § 46-288(a) lists, (1)–(4). -/
def section46_288Criteria : Nat := 4

/-- § 46-288(b): hearings for criteria "(2) through (6)". -/
def criteriaReferenced : List Nat := [2, 3, 4, 5, 6]

/-- §§ 46-288(b), 46-335(b), 46-396(c): an appeal "within 15 business days" of
mailing; a decision "within 30 business days" of filing. -/
def appealTimely (businessDays : Nat) : Bool := businessDays ≤ 15

/-- § 46-289(a): two installments "on or before November 1 and February 1". -/
def schoolInstallments : List (Nat × Nat) := [(11, 1), (2, 1)]

/-- § 46-289(b): a permit issued, or an additional vehicle placed into service,
"after March 1" pays "an amount equal to ½ of the foregoing fees ... for the
balance of the annual fee period". In twelfths of the annual fee. -/
def schoolPartYearTwelfths (afterMarch1 : Bool) : Nat := if afterMarch1 then 6 else 12

/-- § 46-290(b): inspected "during October of each year". Month 10. -/
def schoolInspectionMonthOk (month : Nat) : Bool := month == 10

/-- § 46-290(b)(5), §§ 46-337(b)(5), 46-397(b)(5): no seats "added in excess of
the manufacturer's specifications". -/
def seatsOk (installed manufacturer : Nat) : Bool := installed ≤ manufacturer

/-- § 46-291(a): a school-vehicle license "shall be valid for three years"
(§ 46-15.3 defers to it). -/
def schoolLicenseYears : Nat := 3

/-- § 46-293(a): registered to, or leased "on a long-term basis of at least a
year" to, the permittee. Months of lease; `none` for owned. -/
def ownershipOk (leaseMonths : Option Nat) : Bool :=
  match leaseMonths with
  | none => true
  | some m => 12 ≤ m

/-- § 46-294: "personal to the permittee ... may not be sold, transferred or
conveyed by operation of law or otherwise"; (b) no cap on vehicles. -/
def schoolPermitTransferable : Bool := false

/-- § 46-301: marking "in characters at least three inches high and having a
brush stroke width of at least 3/8 of an inch". In sixteenths of an inch. -/
def schoolMarkingOk (heightSixteenths strokeSixteenths : Nat) : Bool :=
  48 ≤ heightSixteenths && 6 ≤ strokeSixteenths

/-- § 46-302: a written contract for "each student who is transported". -/
def contractsOk (students contracts : Nat) : Bool := students ≤ contracts

/-- § 46-303: students loaded "in a safe manner" — a judgment, a Bool. -/
def loadingOk (safe : Bool) : Bool := safe

/-- § 46-304(b): no more persons on board "than the seating capacity of spaces". -/
def standeeOffense (aboard seats : Nat) : Bool := seats < aboard

/-! ## 3. Jitneys (Article VI) -/

/-- § 46-321 "Jitney means a motorized passenger vehicle having a manufacturer's
rated seating capacity of not less than nine nor more than 15 persons including
the driver, that is operated in a zone carrying passengers from place to place in
exchange for a fee". -/
def isJitney (seats : Nat) (operatedInZone forFee : Bool) : Bool :=
  9 ≤ seats && seats ≤ 15 && operatedInZone && forFee

/-- §§ 46-323, 46-373: no airport zone without "an airport use permit". -/
def airportZoneOk (airportZone airportPermit : Bool) : Bool := !airportZone || airportPermit

/-- § 46-331(b): the jitney applicant. (3) age "if a natural person"; (5) a
Texas class A, B, or C license (not limited to natural persons in the text). -/
def jitneyApplicantOk (clean : Bool) (naturalAge : Option Nat) (texasLicense placeOfBusiness : Bool) : Bool :=
  clean && (match naturalAge with | some a => 18 ≤ a | none => true) && texasLicense && placeOfBusiness

/-- §§ 46-332, 46-339, 46-392, 46-399: driving without a license is unlawful;
the driver is the permittee, an employee, or under written agreement. -/
def unlicensedOffense (licensed : Bool) : Bool := !licensed

/-- § 46-333(a): one application fee "regardless of the number of permits requested". -/
def applicationFees (_permits : Nat) : Nat := 1

/-- § 46-335(c): after an amended application is denied, appeal "within 15 days". -/
def jitneySecondAppealOk (calendarDays : Nat) : Bool := calendarDays ≤ 15

/-- § 46-336(a): annual fee "on or before June 1 and September 1". -/
def jitneyInstallments : List (Nat × Nat) := [(6, 1), (9, 1)]

/-- § 46-336(a): a permit issued "after December" pays "an amount equal to ½ of the
foregoing fees ... for the balance of the annual fee period", however many months
remain. In twelfths of the annual fee. -/
def jitneyPartYearTwelfths (afterDecember : Bool) : Nat := if afterDecember then 6 else 12

/-- § 46-338(b): "no less than $1,000,000.00 combined single limit per accident". -/
def jitneyInsuranceOk (limit : Cents) : Bool := dollars 1_000_000 ≤ limit

/-- § 46-340(a), (f): a fixed fare per person, as filed, except through a
mobile dispatch service. -/
def jitneyFareOffense (charged filed : Cents) (dispatched : Bool) : Bool := charged != filed && !dispatched

/-- § 46-340(e): carrying for hire outside the filed zone, except "due to a
road closure or construction present within such zone". -/
def outOfZoneOffense (outside closure : Bool) : Bool := outside && !closure

/-- § 46-351, § 46-422: no rider outside the body or blocking the driver's view. -/
def riderPositionOffense (outside blocking : Bool) : Bool := outside || blocking

/-- § 46-352(c), § 46-423(c): a color photograph "within 15 days" of approval. -/
def photoOnTime (days : Nat) : Bool := days ≤ 15

/-- § 46-352(d)(2): "jitney" in letters "at least six inches tall with a brush
stroke width of at least one inch"; (3): other signs "not less than three
inches in length nor less than 5/16 of an inch". Sixteenths of an inch. -/
def jitneyWordOk (heightSixteenths strokeSixteenths : Nat) : Bool :=
  96 ≤ heightSixteenths && 16 ≤ strokeSixteenths

/-- § 46-352(d)(3), § 46-423(d)(2): other signage, three inches and 5/16. -/
def signageOk (heightSixteenths strokeSixteenths : Nat) : Bool :=
  48 ≤ heightSixteenths && 5 ≤ strokeSixteenths

/-- § 46-352(d)(1), § 46-423(d)(1): "Have no taximeter". -/
def meterOk (hasTaximeter : Bool) : Bool := !hasTaximeter

/-- § 46-353(a)–(c): may a jitney run? (a) not over age; or (b) inspected
before the permit expires and compliant; or (c) put into service after an
inspection showing compliance. -/
def jitneyMayRun (modelYear : Nat) (d : Day) (inspectedCompliant : Bool) : Bool :=
  !overAge modelYear d || inspectedCompliant

/-- § 46-354(b): solicitation is unlawful, but a licensee "may indicate
available space by gesture from within the jitney and may stop when flagged". -/
def jitneySolicitOffense (solicited gestureFromInside : Bool) : Bool := solicited && !gestureFromInside

/-- § 46-354(f): "Additional passengers shall have the right to utilize the
jitney up to the manufacturer's rated seating capacity." -/
def jitneyMayAdd (aboard seats : Nat) : Bool := aboard < seats

/-- § 46-354(c)–(d): no jitney shall "stop or stand to pick up or discharge any
passenger in a taxicab zone", or "at any place that is not upon the streets and
highways designated upon the zone". -/
def jitneyStopOffense (taxicabZone offZone : Bool) : Bool := taxicabZone || offZone

/-- § 46-354(e): no stopping or standing "upon the public streets or other public
property, except as required to comply with lawful traffic control devices and to
discharge and pick up passengers". -/
def jitneyStandingOffense (stoppedOnPublicProperty forTrafficDevice forPassengers : Bool) : Bool :=
  stoppedOnPublicProperty && !forTrafficDevice && !forPassengers

/-! ## 4. Low-speed shuttles (Article VII) -/

/-- § 46-371 "Low-speed shuttle means a motorized nonfossil fuel powered vehicle
with a seating capacity of four to eight passengers, including the driver, that
has an attainable speed of more than 20 miles per hour and not more than 25
miles per hour", meeting FMVSS 500, "and is used to transport passengers for
hire"; not a vehicle modified after manufacture to meet FMVSS 500. -/
def isLowSpeedShuttle (seats topMph : Nat) (nonFossil fmvss500 modified forHire : Bool) : Bool :=
  4 ≤ seats && seats ≤ 8 && 20 < topMph && topMph ≤ 25 && nonFossil && fmvss500 && !modified &&
  forHire

/-- § 46-391(b)(5): a natural-person applicant must be 18 and hold a Texas
class A, B, or C license. -/
def shuttleApplicantOk (clean insured placeOfBusiness : Bool) (natural : Option (Nat × Bool)) : Bool :=
  clean && insured && placeOfBusiness &&
  (match natural with | some (a, tx) => 18 ≤ a && tx | none => true)

/-- § 46-394(a): the annual fee "on or before June 1". The fee for
`year`, paid on `paid`. -/
def shuttleFeeOnTime (year : Nat) (paid : Day) : Bool := paid ≤ date year 6 1

/-- § 46-397(b): inspected "before June 1 of each year" (and § 46-337(b) for jitneys). -/
def shuttleInspectionOnTime (year : Nat) (inspected : Day) : Bool := inspected < date year 6 1

/-- § 46-398(b): "not less than $500,000.00 combined single limit per occurrence". -/
def shuttleInsuranceOk (limit : Cents) : Bool := dollars 500_000 ≤ limit

/-- § 46-400(d): deviating from the filed zone "while in service with any
passenger for hire on board". -/
def shuttleZoneOffense (deviated passengerAboard : Bool) : Bool := deviated && passengerAboard

/-- § 46-400(e), § 46-401: a fare other than as filed; refusing a receipt. -/
def shuttleFareOffense (charged filed : Cents) : Bool := charged != filed

/-- § 46-401: refusing a receipt on request after full payment. -/
def shuttleReceiptOffense (paidInFull requested gave : Bool) : Bool := paidInFull && requested && !gave

/-- § 46-403(b): adding, deleting or substituting a shuttle needs an inspection. -/
def amendmentNeedsInspection : Bool := true

/-- § 46-421(a): no roadway whose "posted speed limit exceeds 35 miles per hour,
except for the purpose of crossing"; no speed above "the lesser of the posted
speed limit or 25 miles per hour". -/
def shuttleRoadOffense (postedMph mph : Nat) (crossing : Bool) : Bool :=
  (35 < postedMph && !crossing) || min postedMph 25 < mph

/-- § 46-421(a): nor may one be operated "in a zone that has not approved by the
director", with or without a passenger. -/
def shuttleUnapprovedZoneOffense (zoneApproved : Bool) : Bool := !zoneApproved

/-- § 46-421(b): not "upon any portion of a public sidewalk except as necessary to
access locations immediately adjacent to a roadway through the use of points of
ingress and egress made available for use by motor vehicles". -/
def shuttleSidewalkOffense (onSidewalk necessaryForAccess viaVehicleAccessPoint : Bool) : Bool :=
  onSidewalk && !(necessaryForAccess && viaVehicleAccessPoint)

/-- § 46-424: a shuttle "more than 15 years old" may not run. § 46-11.6: a
wheelchair accessible vehicle for hire (§ 46-1 counts a low-speed shuttle) may
run "beyond any applicable vehicle for hire age and mileage limitations" if,
under a valid permit, it is inspected "prior to the expiration of the permit" and
found compliant (`inspectedCompliant`). -/
def shuttleMayRun (modelYear : Nat) (d : Day) (wheelchairAccessible inspectedCompliant : Bool) : Bool :=
  !overAge modelYear d || (wheelchairAccessible && inspectedCompliant)

/-- § 46-425: additional passengers need the first passenger's permission. -/
def shuttleExtraOffense (extra permission : Bool) : Bool := extra && !permission

/-- § 46-426(b)–(d): soliciting; stopping to pick up or discharge "in a taxicab
zone or any other area designated for other categories of vehicles"
(`reservedArea`), or off a street with an approved zone. -/
def shuttleStopOffense (solicited reservedArea offZone : Bool) : Bool := solicited || reservedArea || offZone

/-- § 46-426(c), second sentence: when loading or unloading, "pull the low-speed
shuttle to the curb and ensure that the low-speed shuttle does not impede normal
vehicular and pedestrian movement". -/
def shuttleCurbOffense (loading atCurb impedes : Bool) : Bool := loading && (!atCurb || impedes)

/-- § 46-426(e): no stopping or standing "upon the public streets or other public
property, except as required to comply with lawful traffic control devices and to
discharge and pick up passengers". -/
def shuttleStandingOffense (stoppedOnPublicProperty forTrafficDevice forPassengers : Bool) : Bool :=
  stoppedOnPublicProperty && !forTrafficDevice && !forPassengers

/-! ## 5. Statements and proofs -/

/-- § 46-288(b) names criteria 5 and 6, which (a) does not have. -/
theorem criteria_two_to_six :
    (criteriaReferenced.filter (section46_288Criteria < ·)) = [5, 6] := by decide

/-- § 46-336(a): a jitney permitted after December pays half the annual fee, not
the whole. -/
theorem jitney_part_year_half_fee :
    jitneyPartYearTwelfths true = 6 ∧ jitneyPartYearTwelfths false = 12 := by decide

/-- § 46-289(b): half after March 1. -/
example : schoolPartYearTwelfths true = 6 ∧ schoolPartYearTwelfths false = 12 := by decide

/-- § 46-353: an inspected, compliant jitney may run at any age, so (a) binds
only uninspected jitneys. -/
theorem jitney_age_limit_swallowed (m : Nat) (d : Day) : jitneyMayRun m d true = true := by
  simp [jitneyMayRun]

/-- §§ 46-424, 46-11.6: a 2000 shuttle may run on 31 May 2015; on 1 June 2015,
only if it is wheelchair accessible and inspected compliant. -/
theorem shuttle_age_limit_binds :
    shuttleMayRun 2000 (date 2015 5 31) false false = true ∧
    shuttleMayRun 2000 (date 2015 6 1) false true = false ∧
    shuttleMayRun 2000 (date 2015 6 1) true false = false ∧
    shuttleMayRun 2000 (date 2015 6 1) true true = true ∧
    jitneyMayRun 2000 (date 2015 6 1) true = true := by decide

/-- § 46-335: an appeal from `mailed` to `filed` that is within 15 calendar days
(subsection (c)) is within 15 business days (subsection (b)), whatever the
holidays; not the reverse: Friday 6 to Sunday 22 November 2026 is 16 days and 10
business days. -/
theorem jitney_second_appeal_shorter :
    (∀ (holiday : Holidays) (mailed filed : Day),
      jitneySecondAppealOk (daysBetween mailed filed) = true →
        appealTimely (businessDaysBetween holiday mailed filed) = true) ∧
    jitneySecondAppealOk (daysBetween (date 2026 11 6) (date 2026 11 22)) = false ∧
    appealTimely (businessDaysBetween noHolidays (date 2026 11 6) (date 2026 11 22)) = true := by
  refine ⟨fun holiday mailed filed h => ?_, by decide, by decide⟩
  have hle : businessDaysBetween holiday mailed filed ≤ daysBetween mailed filed := by
    unfold businessDaysBetween
    exact Nat.le_trans (List.length_filter_le _ _) (Nat.le_of_eq List.length_range)
  exact decide_eq_true (Nat.le_trans hle (of_decide_eq_true h))

/-- June 1 of any year: the fee is on time, the inspection late. -/
theorem june_first_split (y : Nat) : shuttleFeeOnTime y (date y 6 1) = true ∧
    shuttleInspectionOnTime y (date y 6 1) = false := by
  simp only [shuttleFeeOnTime, shuttleInspectionOnTime, decide_eq_true_eq, decide_eq_false_iff_not]
  exact ⟨Nat.le_refl _, Nat.lt_irrefl _⟩

/-- Jitneys (9–15 seats) and low-speed shuttles (4–8) never overlap. -/
theorem jitney_shuttle_disjoint (s t : Nat) (z f b1 b2 b3 b4 : Bool) :
    ¬ (isJitney s z f = true ∧ isLowSpeedShuttle s t b1 b2 b3 b4 = true) := by
  simp only [isJitney, isLowSpeedShuttle, Bool.and_eq_true, decide_eq_true_eq]; omega

/-- Every jitney fits the school vehicle seat limit, so § 46-278 makes a jitney
that carries students comply with both articles. -/
theorem jitney_seats_within_school (s : Nat) (z f : Bool) (h : isJitney s z f = true) :
    isSchoolVehicle s true false false false false false = true := by
  simp only [isJitney, isSchoolVehicle, Bool.and_eq_true, decide_eq_true_eq] at *; simp; omega

/-- § 46-421: on a 30 mph street a shuttle may go 25, not 26; on a 20 mph
street, 20; on a 40 mph street only to cross. -/
example : shuttleRoadOffense 30 25 false = false ∧ shuttleRoadOffense 30 26 false = true ∧
    shuttleRoadOffense 20 21 false = true ∧ shuttleRoadOffense 40 20 false = true ∧
    shuttleRoadOffense 40 20 true = false := by decide

/-- A low-speed shuttle that can reach 25 mph never needs to slow below its
top speed on a 25–35 mph street. -/
theorem shuttle_top_speed_lawful (p : Nat) (h1 : 25 ≤ p) (h2 : p ≤ 35) :
    shuttleRoadOffense p 25 false = false := by
  simp only [shuttleRoadOffense]
  have : min p 25 = 25 := Nat.min_eq_right h1
  simp [this]; omega

/-- § 46-371: a 6-seat electric cart for hire topping out at 25 mph is a shuttle;
at 20 it is not, nor is one never used for hire. -/
example : isLowSpeedShuttle 6 25 true true false true = true ∧
    isLowSpeedShuttle 6 20 true true false true = false ∧
    isLowSpeedShuttle 6 25 true true false false = false := by decide

/-- § 46-321: a 12-seat van in a zone for a fee is a jitney; without a fee, or
outside any zone, it is not. -/
example : isJitney 12 true true = true ∧ isJitney 12 true false = false ∧
    isJitney 12 false true = false := by decide

/-- § 46-276: a van used under the school's sponsorship need not be for hire; a
school-owned van run for hire by a contractor is not excluded; the school's own
van driven by its employees to carry its students is. -/
example : isSchoolVehicle 12 false true false false false false = true ∧
    isSchoolVehicle 12 true false true false true false = true ∧
    isSchoolVehicle 12 true true true true true false = false ∧
    isSchoolVehicle 12 false false false false false false = false := by decide

/-- § 46-421(a): an unapproved zone is an offense even with no one aboard, when
§ 46-400(d) is not engaged. -/
example : shuttleUnapprovedZoneOffense false = true ∧ shuttleZoneOffense true false = false := by
  decide

/-- § 46-426(c), (e): waiting at the curb for no light and no passenger is an
offense; so is loading away from the curb or in the way of traffic. -/
example : shuttleStandingOffense true false false = true ∧ shuttleStandingOffense true false true = false ∧
    shuttleCurbOffense true false false = true ∧ shuttleCurbOffense true true true = true ∧
    shuttleCurbOffense true true false = false := by decide

/-- § 46-421(b): crossing the sidewalk at a driveway to reach an address is
allowed; driving along it is not. -/
example : shuttleSidewalkOffense true true true = false ∧ shuttleSidewalkOffense true false true = true ∧
    shuttleSidewalkOffense true true false = true := by decide

/-- § 46-354(c)–(e): a jitney may not load in a taxicab zone or off its zone's
streets, or wait with no light and no passenger. -/
example : jitneyStopOffense true false = true ∧ jitneyStopOffense false true = true ∧
    jitneyStopOffense false false = false ∧ jitneyStandingOffense true false false = true ∧
    jitneyStandingOffense true true false = false := by decide

/-- § 46-304: eight aboard a seven-seat van is an offense. -/
example : standeeOffense 8 7 = true ∧ standeeOffense 7 7 = false := by decide

/-- § 46-286(b): an unlicensed driver with no students aboard has a defense. -/
example : schoolDriverOffense false false false = false ∧ schoolDriverOffense true false true = true := by
  decide

/-- § 46-301: letters three inches by 3/8 pass; 2 15/16 inches do not. -/
example : schoolMarkingOk 48 6 = true ∧ schoolMarkingOk 47 6 = false := by decide

/-- § 46-293: an 11-month lease is too short. -/
example : ownershipOk (some 11) = false ∧ ownershipOk (some 12) = true ∧ ownershipOk none = true := by
  decide

/-- § 46-340(e): leaving the zone for a road closure is allowed. -/
example : outOfZoneOffense true true = false ∧ outOfZoneOffense true false = true := by decide

/-- §§ 46-338, 46-398: a $750,000 policy serves a shuttle and not a jitney. -/
example : shuttleInsuranceOk (dollars 750_000) = true ∧ jitneyInsuranceOk (dollars 750_000) = false := by
  decide

/-- § 46-354(g), § 46-426(f): 12 on, 12 off is lawful; 13 straight is not. -/
example : hoursOk (List.replicate 12 true ++ List.replicate 12 false) = true ∧
    hoursOk (List.replicate 13 true) = false := by decide

/-- § 46-276: a 20-year-old special-needs student is within "School"; a
22-year-old is only at a job center. -/
example : isStudentProgram 20 true false false = true ∧ isStudentProgram 22 true false false = false ∧
    isStudentProgram 40 false true false = true := by decide

/-- § 46-331(b)(5): read literally, even a corporate jitney applicant must hold
a Texas driver license, which no entity can; § 46-391(b)(5) limits the shuttle
rule to natural persons. -/
theorem entity_jitney_applicant_fails (clean pob : Bool) :
    jitneyApplicantOk clean none false pob = false ∧
    shuttleApplicantOk true true true none = true := by
  simp [jitneyApplicantOk, shuttleApplicantOk]

/-! ### Questions for case law -/

namespace CaseLaw

def sponsoredForHire : OpenQuestion where
  sections := [(.TN, "643.101")]
  question := "Houston Code § 46-276: is a vehicle used under a school's sponsorship for a \
    school-sponsored activity a school vehicle if it is not used for hire?"
  assumed := "Yes: 'for hire' belongs to the first use only (`isSchoolVehicle`)."

def jitneyAge : OpenQuestion where
  sections := [(.TN, "643.101")]
  question := "Houston Code § 46-353: does subsection (c) let any jitney, however old, be \
    placed into service after one passing inspection?"
  assumed := "Yes, as written (`jitney_age_limit_swallowed`)."

theorem sponsoredForHire_settled : Settled sponsoredForHire := sorry
theorem jitneyAge_settled : Settled jitneyAge := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch46SchoolJitneyShuttle
