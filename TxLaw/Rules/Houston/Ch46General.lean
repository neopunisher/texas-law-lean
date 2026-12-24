import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 46, Article I: vehicles for hire generally

Written from the printed code (Supplement No. 92; Chapter 46, Article I, as
amended through Ord. No. 2025-1050), in three passes:

1. **Types** – a payment to a driver, a trip request, a device use, a vehicle's title.
2. **The text, section by section** – the § 46-1 meaning of "compensation" and
   "for hire"; the duties of §§ 46-2 to 46-11.7; the § 46-12 penalty, with the
   § 1-6 general penalty it points to; the § 46-13.1 disaster suspension; and
   the driver's license rules of Division 2 (§§ 46-14 to 46-15.6).
3. **Statements and proofs.**

Days are counted as numbers: a deadline "within N days" of day `d` is met on
any day up to `d + N`. Business days are counted the same way, as a separate
count the caller supplies; § 1-2's computation-of-time rule is not modelled.
The periods in years in §§ 46-7(a) and 46-11.5 are counted on the calendar, as
§ 1-2 "Year, month" requires.

What the text leaves open, each stated as a theorem:

* **"Compensation" over the federal mileage rate.** § 46-1 excludes from
  compensation operating-cost reimbursement "in an amount that is equal to or
  less than" the GSA rate. Above the rate, either the whole reimbursement or
  only the excess is compensation. A carpool repaid one cent over the GSA
  amount is "for hire" on both readings (`readings_agree_on_for_hire`), but the
  amount of compensation differs by the whole GSA amount
  (`over_rate_readings_differ`).
* **A cross-reference to a subsection that does not exist.** § 46-7(a) directs
  drivers to complete forms "in accordance with the provisions of subsections
  (c) and (d) of this section"; § 46-7 has only (a)–(c) (`section_46_7_has_no_d`).
* **"Immediately" and "within ten calendar days."** § 46-8 requires the
  director to be advised "immediately" of a change, and the change "submitted
  within ten calendar days ... on the form prescribed". The natural reading is
  two duties (notice at once, the form within ten days), not a conflict; but a
  form filed on day 9 with no earlier notice meets the second and not, read
  strictly, the first (`change_report_two_deadlines`).
* **The lost-article ceiling.** § 46-9.3(b) says the permittee "shall keep the
  article for a period of not more than ten days" and then deliver it to the
  police; nothing sets a floor, so delivering it the same day complies
  (`lost_article_no_floor`).
* **Grandfathered salvage titles.** § 46-11.3(b) forfeits the exemption on
  "any transfer" of the vehicle "from a licensee or permittee"; (c), which names
  (b), says (b) does not stop a licensee moving it "from one permittee to
  another". (c) is an express exception, so there is no conflict
  (`transfer_exception_needed`); but it names only a licensee, so a permittee's
  own conveyance of the vehicle still forfeits.
* **§ 46-15.1(1) points to a permit rule.** The license qualification "except
  as provided by section 46-151(b)(4)" refers to the pedicab *permit*
  applicant's driver's-license rule; read as an exception for pedicab drivers,
  an out-of-state license qualifies a pedicab driver and not any other
  (`pedicab_driver_out_of_state`); read literally it excepts nobody applying
  for a license. Recorded as an open question.
* **Do pedicabs get to call out?** § 46-11.7(a)'s first sentence, on seeking
  or soliciting, excepts "a pedicab"; its second, on calling out words,
  gestures or signage, excepts nobody (`pedicab_may_seek_not_call_out`). Read
  so, little is left of the exception. Recorded as an open question.
* **How far does a tax protest shield?** § 46-4(a) says no license or permit
  "shall be terminated if a tax protest ... is underway", without naming the
  ground. It is read to stop a termination for unpaid tax, fee or installment
  (`protest_shields`) but not one for lapsed insurance, which §§ 46-67(b),
  46-176(c), 46-207(b), 46-238(e) and others make automatic
  (`protest_does_not_insure`). Recorded as an open question.
* **The § 46-3 audit runs at most 81 days** from receipt of the data to the
  director's second analysis (`audit_timeline_max`).

Choices, each marked "**A choice:**" where made.

Not modelled: the central business district's boundary (§ 46-1); the content of
records (§§ 46-9(a), 46-11, 46-11.1) beyond who must keep them; hearing
procedure (§ 46-5(c)); the city fee schedule (§ 46-15.4); the § 1-10 list of
disqualifying offenses, taken as a Bool. A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch46General

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- § 46-13.1(a) acts on a proclamation "pursuant to Chapter 418, Texas
Government Code"; § 418.108 is the mayor's declaration of local disaster.
§ 54.001 of the Local Government Code is the authority to enforce ordinances
by fine (§ 46-12). -/
def cites : List (Code × String) := [(.GV, "418.108"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["46-1", "46-2", "46-2.1", "46-3", "46-4", "46-5", "46-6", "46-7", "46-8", "46-9",
   "46-9.1", "46-9.2", "46-9.3", "46-9.4", "46-9.5", "46-10", "46-11", "46-11.1",
   "46-11.2", "46-11.3", "46-11.4", "46-11.5", "46-11.6", "46-11.7", "46-12",
   "46-13.1", "46-14", "46-15", "46-15.1", "46-15.2", "46-15.3", "46-15.5", "46-15.6"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Compensation and "for hire" (§ 46-1) -/

/-- What a driver receives for a trip, each field in cents. -/
structure Payment where
  /-- (1) "Tolls" -/
  tolls : Nat
  /-- (2) reimbursement of "vehicle operating costs" -/
  operatingCosts : Nat
  /-- the GSA "privately-owned vehicle mileage reimbursement" amount for the trip -/
  gsaAmount : Nat
  /-- (3) "Parking costs at the shared destination" -/
  parking : Nat
  /-- anything else: "money, thing of value, payment, ... tip, donation, gratuity" -/
  other : Nat
  deriving DecidableEq, Repr

/-- § 46-1 "Compensation", reading 1: operating-cost reimbursement "equal to or
less than" the GSA rate is not compensation; above it, **all** of it is. -/
def compensationWhole (p : Payment) : Nat :=
  p.other + (if p.operatingCosts ≤ p.gsaAmount then 0 else p.operatingCosts)

/-- Reading 2: only the amount above the GSA rate is compensation. -/
def compensationExcess (p : Payment) : Nat :=
  p.other + (p.operatingCosts - p.gsaAmount)

/-- § 46-1 "For hire means providing ... a transportation service in exchange
for compensation. The term expressly excludes ride sharing." Ridesharing is
travel "for which compensation is not accepted, collected, encouraged,
promoted, or requested". Both readings agree on whether there is compensation. -/
def forHire (p : Payment) : Bool := compensationWhole p != 0

/-- § 46-1 "Vehicle for hire ... means a taxicab, pedicab, sightseeing and
charter vehicle, chauffeured limousine, school vehicle, jitney, or low-speed
shuttle". The seven classes. -/
inductive VehicleClass where
  | taxicab | pedicab | sightseeingCharter | limousine | school | jitney | lowSpeedShuttle
  deriving DecidableEq, Repr

/-! ## 2. Conduct toward passengers (§§ 46-2, 46-2.1, 46-9.1 to 46-9.5, 46-11.2, 46-11.7) -/

/-- The grounds § 46-2(a) forbids: "race, color, ethnicity, religion, sex,
national origin, age, familial status, marital status, military status, sexual
orientation, genetic information, gender identity, pregnancy or disability". -/
def protectedGrounds : Nat := 15

/-- § 46-2(b): a refusal to carry at the authorized rate, or a demand above it,
with the affirmative defense that the driver "advised the passenger of the fare
or estimated fare" and "the passenger advised that he did not have the means to
pay". The second fact is what the passenger said, not whether he could pay. -/
def overchargeOffense (refused : Bool) (charged authorized : Cents)
    (advisedFare passengerAdvisedNoMeans : Bool) : Bool :=
  (refused || authorized < charged) && !(advisedFare && passengerAdvisedNoMeans)

/-- § 46-2.1(b): "The pricing for accessible service shall be equivalent to the
pricing for service provided for non-accessible services." -/
def accessiblePricingOk (accessible standard : Cents) : Bool := accessible == standard

/-- § 46-9.1(a)–(b): the climate system. With a passenger aboard it must be
"in operation" and "functioning in accordance with a passenger's reasonable
request for heating, ventilating, or cooling, unless the passenger(s)
specifically request that the system be turned off". Whether it works "within
the tolerances of the vehicle manufacturer's specifications" and whether a
request is "reasonable" are judgments, taken as Bool inputs. -/
def hvacViolation (hasSystem inGoodRepair passengerPresent running
    passengerAskedOff : Bool) (reasonableRequest : Bool := false)
    (requestFollowed : Bool := false) : Bool :=
  hasSystem && (!inGoodRepair || (passengerPresent && !passengerAskedOff &&
    (!running || (reasonableRequest && !requestFollowed))))

/-- § 46-9.2: the vehicle may be in service only if all seven standards are met
("do not meet any one or more"). Each standard is a judgment, a Bool input. -/
def conditionViolation (standards : List Bool) : Bool := standards.any (· == false)

/-- § 46-9.4(c): clothing "not permitted". -/
inductive Attire where
  | slacks | shorts | shirt | dress | suit | shoes
  | underwearAsOuter | swimwear | cutoffs
  deriving DecidableEq, Repr

/-- § 46-9.4(c): underwear as an outer garment, swimwear, cut-off shorts or trunks. -/
def Attire.forbidden : Attire → Bool
  | .underwearAsOuter | .swimwear | .cutoffs => true
  | _ => false

/-- § 46-9.5: no waiting at a curb or blocking traffic for a fare "unless the
vehicle for hire is operating in compliance with Chapter 45". -/
def blockingViolation (waitingAtCurbOrBlocking compliesWithCh45 : Bool) : Bool :=
  waitingAtCurbOrBlocking && !compliesWithCh45

/-- § 46-11.2(a) reaches a device used "to place or receive a phone call or
write, send, or read a text-based communication", and no other use. -/
inductive PhoneActivity where
  | call | text | other
  deriving DecidableEq, Repr

/-- How a phone is used, for § 46-11.2. -/
structure PhoneUse where
  /-- "during the active provision of transportation services while the passenger is in the vehicle" -/
  passengerAboard : Bool
  /-- "lawfully standing or parked" ((c)) -/
  parked : Bool
  /-- "voice-operated and hands-free" and used that way ((a), (b)) -/
  handsFree : Bool
  /-- (d): called 9-1-1 to report an imminent threat, could not safely stop, and has proof -/
  emergency911 : Bool
  /-- what the device is used for ((a)) -/
  activity : PhoneActivity := .call
  deriving DecidableEq, Repr

/-- § 46-11.2: the offense, after the exceptions in (a)–(c) and the defense in (d). -/
def phoneOffense (u : PhoneUse) : Bool :=
  u.activity != .other && u.passengerAboard && !u.parked && !u.handsFree && !u.emergency911

/-- § 46-11.7(a), two sentences. First: to "seek or solicit a passenger ... for
any vehicle for hire, other than a pedicab" (`solicited`). Second: to call out
"taxicab," "carriage," ... "or any other words or gestures or signage that could
be construed as soliciting a passenger for hire" (`calledOut`).
**A choice:** the second sentence is read as written, with no pedicab
exception, though that leaves a pedicab little room to use the first one's. -/
def solicitationOffense (c : VehicleClass) (solicited : Bool) (calledOut : Bool := false) : Bool :=
  (solicited && c != .pedicab) || calledOut

/-- § 46-11.7(a), (b): "fined not less than $50.00 nor more than $500.00". -/
def solicitationFineRange : Cents × Cents := (dollars 50, dollars 500)

/-- § 46-11(b): quarterly trip and wait-time data are owed by permittees and
registrants "other than wheelchair accessible service providers, who operate
wheelchair accessible vehicles". -/
def quarterlyDataDuty (operatesWAV isWAVProvider : Bool) : Bool := operatesWAV && !isWAVProvider

/-- § 46-11.1: the tracking duty "shall only apply" to permittees with GPS
equipment or those dispatching through an internet-enabled application. -/
def trackingDutyApplies (gps app : Bool) : Bool := gps || app

/-! ## 3. Penalty (§ 46-12, with § 1-6) -/

/-! § 46-12 punishes "as provided by section 1-6"; § 1-6(a): "a fine of not
exceeding $500.00" (`Common.generalFineCap`), and "Each day any violation ... shall
continue shall constitute a separate offense". § 46-12 "Each violation shall constitute
... a separate offense"; with § 1-6(a)'s day count, the most a continuing violation of
`days` days can bring is `Common.generalMaxFine days`. -/

/-! ## 4. Deadlines (§§ 46-3, 46-6, 46-7, 46-8, 46-9, 46-9.3, 46-10, 46-11.4, 46-11.5, 46-15.2, 46-15.5) -/

/-- § 46-3: the director informs of a failure "within 30 days of receipt", the
permittee then has "30 days" to cure, and the director analyzes new data
"Within three weeks of the end of the 30-day cure period". The latest day of
that analysis, counted from receipt of the data. **A choice:** the cure period
runs from the director's notice, and the notice comes on the last day allowed. -/
def auditLastDay : Nat := 30 + 30 + 3 * 7

/-- § 46-6(a)(2): grounds for revoking a license after a drug-screening demand.
`hoursToSubmit`: hours from notice to the test; `businessDaysToReport`: from
the test to the results reaching the director. -/
def drugRevocationGround (positive : Bool) (hoursToSubmit businessDaysToReport : Nat) : Bool :=
  positive || 24 < hoursToSubmit || 5 < businessDaysToReport

/-- § 46-7(a): "Results of the criminal history check shall be valid for two
years from the date the fingerprints are submitted", in calendar years (§ 1-2).
**A choice:** the second anniversary is the last valid day. -/
def criminalHistoryValid (submitted d : Day) : Bool := decide (d ≤ plusYears submitted 2)

/-- § 46-7(b): a provisionally authorized driver must comply with (c)
"within 30 days of being provisionally authorized". -/
def provisionalDays : Nat := 30

/-- § 46-8: a change "shall be submitted within ten calendar days of the change". -/
def changeReportOnTime (changeDay reportDay : Nat) : Bool := reportDay ≤ changeDay + 10

/-- § 46-8, strictly: "advise the director immediately". **A choice:** the same day. -/
def changeReportImmediate (changeDay reportDay : Nat) : Bool := reportDay ≤ changeDay

/-- § 46-9(b): the permittee reports an accident "not later than five business
days after". -/
def accidentReportOnTime (businessDaysAfter : Nat) : Bool := businessDaysAfter ≤ 5

/-- § 46-9(b): records produced "Upon one hour's prior request". -/
def recordsNoticeHours : Nat := 1

/-- § 46-9.3(b): keep a lost article "for a period of not more than ten days
and, if the owner of the article has not called for it within that period of
time, shall then deliver" it to the police. Complies if the owner called for it
by day 10 (`ownerCalledDay`), or it was kept no longer than that. -/
def lostArticleOk (ownerCalledDay : Option Nat) (daysKept : Nat) : Bool :=
  ownerCalledDay.any (· ≤ 10) || daysKept ≤ 10

/-- § 46-10: the director "may ... suspend the permit or certificate of
registration for a period not to exceed 15 days". -/
def deficientServiceSuspensionOk (days : Nat) : Bool := days ≤ 15

/-- § 46-11.4(c): a hearing request is timely if delivered "not later than the
14th business day after the date the vehicle was placed in a secured facility";
(e): the hearing is "held within ten business days after the date the hearing
request was received". The latest hearing, in business days after the tow. -/
def towHearingLatest : Nat := 14 + 10

/-- § 46-11.4(c). -/
def towRequestTimely (businessDaysAfterTow : Nat) : Bool := businessDaysAfterTow ≤ 14

/-- § 46-11.4(g)–(h): who pays storage. With probable cause, the owner pays
before release; without it, the city refunds anything paid. -/
def ownerBearsTowCost (probableCause : Bool) : Bool := probableCause

/-- § 46-11.5: "wait a period of one year from the date the denial,
revocation, or refusal became final". With § 1-2, "year" is a calendar year,
366 days when it spans a 29 February. **A choice:** for a decision final on
29 February the year ends on 28 February (`plusYears`), not on 1 March. -/
def reapplyEligible (finalDay applyDay : Day) : Bool := decide (plusYears finalDay 1 ≤ applyDay)

/-- § 46-15.2(a): written notice of denial "within five days after the date of
the decision". -/
def denialNoticeOnTime (daysAfter : Nat) : Bool := daysAfter ≤ 5

/-- § 46-15.5: an appeal "delivered ... within 15 business days after the date
that notice of the director's decision ... is placed in the United States Mail". -/
def licenseAppealTimely (businessDaysAfterMailing : Nat) : Bool := businessDaysAfterMailing ≤ 15

/-! ## 5. Permits and licenses (§§ 46-4, 46-5, 46-11.3, 46-11.6, 46-13.1, 46-14 to 46-15.6) -/

/-- § 46-4(b) and § 46-15.1(4): the three classes allowed to drive. -/
inductive WorkStatus where
  | citizen | permanentResident | authorizedToWork | none
  deriving DecidableEq, Repr

/-- § 46-4(b), § 46-15.1(4). -/
def WorkStatus.ok : WorkStatus → Bool
  | .none => false
  | _ => true

/-- § 46-4(a): a license or permit "may be terminated" for "failure to pay any
applicable tax, fee, or installment payments" or lapsed insurance. "No license
or permit ... shall be terminated if a tax protest or value-related tax
litigation is underway or prior to the date on which the tax becomes past due".
**A choice:** the protest bar holds back a termination for nonpayment (tax, or
an unpaid fee or installment, `unpaidFee`) but not one for lapsed insurance:
the bar speaks only of taxes, and §§ 46-67(b), 46-176(c), 46-207(b) and
46-238(e) end an uninsured permit or license "automatically", with no exception
for a protest. The past-due condition speaks of "the tax", so it holds back only a
termination for unpaid tax. -/
def mayTerminate (unpaidTax taxPastDue protestPending lapsedInsurance : Bool)
    (unpaidFee : Bool := false) : Bool :=
  lapsedInsurance || (!protestPending && (unpaidFee || (unpaidTax && taxPastDue)))

/-- § 46-5(b): the three added grounds for revocation, suspension or nonrenewal,
after notice and hearing. -/
def section46_5Ground (issuedInError falseInfo violatedChapter : Bool) : Bool :=
  issuedInError || falseInfo || violatedChapter

/-- A vehicle's title brand, § 46-11.3(a). -/
inductive Title where
  | clean | salvage | junk | rebuiltSalvage | totalLoss | nonrepairable
  deriving DecidableEq, Repr

/-- § 46-11.3(a): the forbidden brands. -/
def Title.branded : Title → Bool
  | .clean => false
  | _ => true

/-- § 46-11.3(b): the grandfather date, "on or before August 6, 2014". -/
def grandfatherDay : Day := date 2014 8 6

/-- What has happened to a grandfathered vehicle since its permit. -/
inductive Conveyance where
  | none
  /-- "revocation of a permit" -/
  | revoked
  /-- "any transfer, lease, sale, rental, assignment ... from a licensee or permittee" -/
  | sold
  /-- (c): "a licensee ... transferring a vehicle ... from one permittee to another permittee" -/
  | licenseeMovesPermittee
  deriving DecidableEq, Repr

/-- § 46-11.3(b) read alone: any conveyance, including (c)'s, forfeits. -/
def exemptionKeptLiteral (c : Conveyance) : Bool := c == .none

/-- § 46-11.3(b)–(c) read together: (c) carves its transfer out of (b). -/
def exemptionKept (c : Conveyance) : Bool :=
  c == .none || c == .licenseeMovesPermittee

/-- § 46-11.3(a), (b), (d): may this vehicle operate? Grandfathered only if
applied for and permitted on or before 6 August 2014, not forfeited, and
inspected yearly. -/
def titleOk (t : Title) (permitDay : Day) (c : Conveyance) (inspectedThisYear : Bool) : Bool :=
  !t.branded || (decide (permitDay ≤ grandfatherDay) && exemptionKept c && inspectedThisYear)

/-- § 46-11.6: a wheelchair accessible vehicle may run past the age and mileage
limits if inspected "prior to the expiration of the permit" and found compliant. -/
def wavPastAgeOk (inspectedDay permitExpiry : Nat) (compliant : Bool) : Bool :=
  decide (inspectedDay < permitExpiry) && compliant

/-- § 46-13.1(c): an executive order may suspend insurance requirements only
for "vehicles for hire that are not in operation". -/
def insuranceSuspensionApplies (orderSuspendsInsurance inOperation : Bool) : Bool :=
  orderSuspendsInsurance && !inOperation

/-- § 46-13.1(d): the order lasts until rescinded by the mayor or terminated by
ordinance. -/
def orderInForce (rescinded terminatedByCouncil : Bool) : Bool :=
  !rescinded && !terminatedByCouncil

/-- § 46-14(a), (e): driving a vehicle for hire without a license is unlawful,
except "the driver of a sightseeing or charter vehicle". -/
def unlicensedOffense (c : VehicleClass) (hasLicense : Bool) : Bool :=
  !hasLicense && c != .sightseeingCharter

/-- The applicant's driver's license, § 46-15.1(1). -/
inductive StateLicense where
  /-- "a valid state class A, B or C Texas driver license" -/
  | texasABC
  /-- a license "issued by a state of the United States, the District of Columbia, or a territory" -/
  | otherJurisdiction
  | none
  deriving DecidableEq, Repr

/-- An applicant for a vehicle-for-hire driver's license. -/
structure Applicant where
  cls : VehicleClass
  stateLicense : StateLicense
  age : Nat
  /-- "no criminal history that is disallowed under section 1-10" -/
  cleanUnder1_10 : Bool
  work : WorkStatus
  deriving DecidableEq, Repr

/-- § 46-15.1(1), read so that "Except as provided by section 46-151(b)(4)"
lets a pedicab driver hold any U.S. driver's license, as 46-151(b)(4)b. allows
a pedicab permittee. -/
def licenseOk (a : Applicant) : Bool :=
  match a.stateLicense with
  | .texasABC => true
  | .otherJurisdiction => a.cls == .pedicab
  | .none => false

/-- § 46-15.1(1)–(4). -/
def qualified (a : Applicant) : Bool :=
  licenseOk a && 18 ≤ a.age && a.cleanUnder1_10 && a.work.ok

/-- § 46-15 lists ten items for an application, numbered (1)–(10). -/
def applicationItems : Nat := 10

/-- § 46-15.3: licenses "valid for two years from the date of issuance", except
school vehicle licenses, which § 46-291 governs. In years; `none` defers. -/
def licenseTermYears (c : VehicleClass) : Option Nat :=
  if c == .school then none else some 2

/-- § 46-15.6: the license is valid only while the state license is "current
and valid" (with the same § 46-151(b)(4) exception). -/
def licenseValid (cls : VehicleClass) (s : StateLicense) (stateCurrent : Bool) : Bool :=
  stateCurrent && (s == .texasABC || (s == .otherJurisdiction && cls == .pedicab))

/-! ## 6. Statements and proofs -/

/-- Below the GSA rate the readings agree, and the reimbursement is not compensation. -/
theorem under_rate_agree (p : Payment) (h : p.operatingCosts ≤ p.gsaAmount) :
    compensationWhole p = p.other ∧ compensationExcess p = p.other := by
  simp [compensationWhole, compensationExcess, h, Nat.sub_eq_zero_of_le h]

/-- One cent over a $30.00 GSA amount: the whole $30.01 is compensation on one
reading, one cent on the other. -/
theorem over_rate_readings_differ :
    let p : Payment := ⟨0, 30_01, 30_00, 0, 0⟩
    compensationWhole p = 30_01 ∧ compensationExcess p = 1 ∧ forHire p = true := by decide

/-- The readings agree on whether there is compensation at all, so on "for hire". -/
theorem readings_agree_on_for_hire (p : Payment) :
    (compensationWhole p = 0) ↔ (compensationExcess p = 0) := by
  unfold compensationWhole compensationExcess
  split <;> constructor <;> intro h <;> omega

/-- Tolls and parking never make a trip for hire. -/
theorem tolls_parking_not_hire (t k : Cents) : forHire ⟨t, 0, 0, k, 0⟩ = false := by
  simp [forHire, compensationWhole]

/-- The § 46-2(b) defense does not swallow the rule: an overcharge with no fare
advice is an offense; the defense needs both facts. -/
theorem overcharge_defense_narrow :
    overchargeOffense false 25_00 20_00 false false = true ∧
    overchargeOffense false 25_00 20_00 true false = true ∧
    overchargeOffense true 0 20_00 true true = false := by decide

/-- Charging exactly the authorized rate is no § 46-2(b) offense. -/
theorem exact_rate_ok (a : Cents) (b c : Bool) : overchargeOffense false a a b c = false := by
  simp [overchargeOffense]

/-- § 46-11.2: a handheld photograph or music, neither a call nor a text, is no
offense; a handheld text is. -/
example : phoneOffense ⟨true, false, false, false, .other⟩ = false ∧
    phoneOffense ⟨true, false, false, false, .text⟩ = true := by decide

/-- § 46-2(b): the fare stated, the passenger silent about money: no defense,
whatever he could pay. -/
example : overchargeOffense true 0 20_00 (advisedFare := true) (passengerAdvisedNoMeans := false) = true := by
  decide

/-- § 46-11.2: hands-free use, use while parked, and a documented 9-1-1 call are
each enough to avoid the offense; a handheld call with a passenger aboard while
moving is the offense. -/
theorem phone_exceptions :
    phoneOffense ⟨true, false, false, false, .call⟩ = true ∧
    phoneOffense ⟨true, true, false, false, .call⟩ = false ∧
    phoneOffense ⟨true, false, true, false, .call⟩ = false ∧
    phoneOffense ⟨true, false, false, true, .call⟩ = false ∧
    phoneOffense ⟨false, false, false, false, .call⟩ = false := by decide

/-- § 46-11.7's specific range lies within the § 1-6 general cap, and its floor is $50. -/
theorem solicitation_fine_within_general :
    solicitationFineRange.1 ≤ solicitationFineRange.2 ∧ solicitationFineRange.2 ≤ generalFineCap := by
  decide

/-- Only a pedicab may be sought for in silence; calling out for any class,
pedicabs included, is an offense. -/
theorem only_pedicabs_solicit (c : VehicleClass) :
    solicitationOffense c true false = false ↔ c = .pedicab := by
  cases c <;> decide

theorem pedicab_may_seek_not_call_out :
    solicitationOffense .pedicab true false = false ∧
    solicitationOffense .pedicab true true = true := by decide

/-- A thirty-day continuing violation: up to $15,000. -/
example : generalMaxFine 30 = dollars 15_000 := by decide

/-- § 46-3: the director's second analysis comes at most 81 days after the
data are received. -/
theorem audit_timeline_max : auditLastDay = 81 := by decide

/-- § 46-6: 24 hours to submit is in time; 25 is a ground. Five business days to
report is in time; six is a ground. -/
example : drugRevocationGround false 24 5 = false := by decide
example : drugRevocationGround false 25 0 = true := by decide
example : drugRevocationGround false 0 6 = true := by decide

/-- § 46-7(a) points to "subsections (c) and (d) of this section"; § 46-7 has
three subsections, so "(d)" names nothing. -/
def section46_7Subsections : List String := ["a", "b", "c"]

theorem section_46_7_has_no_d : "d" ∉ section46_7Subsections := by decide

/-- § 46-8: a report on day 9 after a change meets "within ten calendar days"
but not "immediately"; the two deadlines differ on every day from 1 to 10. -/
theorem change_report_two_deadlines (d k : Nat) (h1 : 1 ≤ k) (h2 : k ≤ 10) :
    changeReportOnTime d (d + k) = true ∧ changeReportImmediate d (d + k) = false := by
  simp [changeReportOnTime, changeReportImmediate]; omega

/-- § 46-9.3(b) sets a ceiling and no floor: delivering an unclaimed article to
the police on day 0 complies; keeping it 11 days does not. -/
theorem lost_article_no_floor :
    lostArticleOk none 0 = true ∧ lostArticleOk none 10 = true ∧ lostArticleOk none 11 = false := by
  decide

/-- An owner who first calls on day 20 does not excuse the delivery due after
day 10; one who called on day 10 does. -/
example : lostArticleOk (some 20) 20 = false ∧ lostArticleOk (some 10) 20 = true := by decide

/-- § 46-11.4: a towed owner may wait at most 24 business days for a hearing. -/
theorem tow_hearing_latest : towHearingLatest = 24 ∧ towRequestTimely 14 = true ∧
    towRequestTimely 15 = false := by decide

/-- § 46-11.3(b) read alone would forfeit the exemption on the very transfer
(c) says (b) does not prohibit; (c) names (b), so it is read as an exception. -/
theorem transfer_exception_needed :
    exemptionKeptLiteral .licenseeMovesPermittee = false ∧
    exemptionKept .licenseeMovesPermittee = true := by decide

/-- A salvage-titled cab permitted 1 July 2014 and inspected yearly may run; the
same cab permitted 7 August 2014 may not; a sale forfeits the exemption. -/
theorem salvage_examples :
    titleOk .salvage (date 2014 7 1) .none true = true ∧
    titleOk .salvage (date 2014 8 6) .none true = true ∧
    titleOk .salvage (date 2014 8 7) .none true = false ∧
    titleOk .salvage (date 2014 7 1) .sold true = false ∧
    titleOk .clean (date 2024 1 1) .sold false = true := by decide

/-- § 46-11.5: final on 1 March 2027, eligible on 1 March 2028; 29 February
2028, 365 days on, is still inside the year. -/
example : reapplyEligible (date 2027 3 1) (date 2028 3 1) = true ∧
    reapplyEligible (date 2027 3 1) (date 2028 2 29) = false := by decide

/-- § 46-7(a): prints submitted 1 March 2027 stand through 1 March 2029, 731
days later. -/
example : criminalHistoryValid (date 2027 3 1) (date 2029 3 1) = true ∧
    criminalHistoryValid (date 2027 3 1) (date 2029 3 2) = false := by decide

/-- § 46-14(e): a sightseeing driver needs no license; a taxicab driver does. -/
example : unlicensedOffense .sightseeingCharter false = false ∧
    unlicensedOffense .taxicab false = true := by decide

/-- On the pedicab reading of § 46-15.1(1), an 18-year-old pedicab driver with
an out-of-state license qualifies; a taxicab driver with the same does not. -/
theorem pedicab_driver_out_of_state :
    qualified ⟨.pedicab, .otherJurisdiction, 18, true, .citizen⟩ = true ∧
    qualified ⟨.taxicab, .otherJurisdiction, 18, true, .citizen⟩ = false := by decide

/-- 17 is too young under § 46-15.1(2), whatever else holds. -/
theorem seventeen_too_young (c : VehicleClass) (s : StateLicense) (b : Bool) (w : WorkStatus) :
    qualified ⟨c, s, 17, b, w⟩ = false := by
  simp [qualified]

/-- § 46-15.1 and § 46-15.6 agree: whoever qualifies on license grounds keeps a
valid license while the state license is current. -/
theorem qualification_and_status_agree (a : Applicant) (h : licenseOk a = true) :
    licenseValid a.cls a.stateLicense true = true := by
  rcases a with ⟨c, s, _, _, _⟩
  cases s <;> cases c <;> simp_all [licenseOk, licenseValid]

/-- § 46-15.3: every class but school vehicles is licensed for two years. -/
theorem two_year_terms (c : VehicleClass) (h : c ≠ .school) : licenseTermYears c = some 2 := by
  cases c <;> simp_all [licenseTermYears]

/-- § 46-4(a): no termination for unpaid tax, fee or installment while a protest
is pending. -/
theorem protest_shields (tax past fee : Bool) :
    mayTerminate tax past true false fee = false := by
  simp [mayTerminate]

/-- § 46-4(a): a pending protest does not keep an uninsured permit. -/
theorem protest_does_not_insure (tax past protest fee : Bool) :
    mayTerminate tax past protest true fee = true := by
  simp [mayTerminate]

/-- § 46-4(a): an unpaid fee needs no past-due tax; an unpaid tax does. -/
example : mayTerminate false false false false (unpaidFee := true) = true ∧
    mayTerminate true false false false = false := by decide

/-- § 46-13.1(c): an order cannot lift insurance for a vehicle in operation. -/
theorem insurance_never_lifted_in_operation (b : Bool) :
    insuranceSuspensionApplies b true = false := by simp [insuranceSuspensionApplies]

/-- § 46-10: a 15-day suspension is allowed; 16 is not. -/
example : deficientServiceSuspensionOk 15 = true ∧ deficientServiceSuspensionOk 16 = false := by decide

/-- § 46-15.5: an appeal on business day 15 is timely; day 16 is not. -/
example : licenseAppealTimely 15 = true ∧ licenseAppealTimely 16 = false := by decide

/-- § 46-9.2: one failed standard of seven is enough. -/
example : conditionViolation [true, true, true, false, true, true, true] = true := by decide
example : conditionViolation (List.replicate 7 true) = false := by decide

/-- § 46-9.1: a passenger who asks for the air off may have it off. -/
example : hvacViolation true true true false true = false := by decide
example : hvacViolation true true true false false = true := by decide

/-- § 46-9.1(b): running, but not as the passenger reasonably asked. -/
example : hvacViolation true true true true false (reasonableRequest := true)
      (requestFollowed := false) = true ∧
    hvacViolation true true true true false (reasonableRequest := true)
      (requestFollowed := true) = false := by decide

/-- § 46-11(b): a wheelchair accessible service provider owes no quarterly data;
a taxicab company running accessible cabs does. -/
example : quarterlyDataDuty true true = false ∧ quarterlyDataDuty true false = true := by decide

/-- § 46-11.1: a permittee with neither GPS nor an app has no tracking duty. -/
example : trackingDutyApplies false false = false ∧ trackingDutyApplies true false = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def mileageOverRate : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 46-1: when operating-cost reimbursement exceeds the GSA \
    mileage rate, is the whole reimbursement 'compensation', or only the excess?"
  assumed := "Both readings are modelled (`compensationWhole`, `compensationExcess`); \
    they agree on whether a trip is 'for hire'."

def pedicabLicenseException : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 46-15.1(1), 46-15.6: does 'except as provided by section \
    46-151(b)(4)', a pedicab permit rule, let a pedicab driver's-license applicant hold \
    a driver's license from another state?"
  assumed := "Yes (`licenseOk`): the exception is read as extending 46-151(b)(4)b. to \
    pedicab drivers."

def pedicabCallOut : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 46-11.7(a): does 'other than a pedicab', written in the \
    first sentence, also free a pedicab driver from the second sentence's ban on calling \
    out words, gestures or signage that solicit a passenger?"
  assumed := "No (`solicitationOffense`): the second sentence names no exception."

def protestBarReach : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 46-4(a): do the bars on terminating while a tax protest \
    is underway, and before 'the tax' is past due, also stop a termination for lapsed \
    insurance or an unpaid fee?"
  assumed := "Neither stops a termination for lapsed insurance. The protest bar stops one \
    for an unpaid fee; the past-due bar does not, as it speaks of the tax \
    (`mayTerminate`)."

def leapDayWait : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 1-2, 46-11.5: does a year from a decision final on \
    29 February end on 28 February or on 1 March?"
  assumed := "28 February (`reapplyEligible`, by `plusYears`)."

theorem mileageOverRate_settled : Settled mileageOverRate := sorry
theorem pedicabCallOut_settled : Settled pedicabCallOut := sorry
theorem protestBarReach_settled : Settled protestBarReach := sorry
theorem leapDayWait_settled : Settled leapDayWait := sorry
theorem pedicabLicenseException_settled : Settled pedicabLicenseException := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch46General
