import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 9, Article II, Division 3: airport ground transportation

Written from the printed code (Supplement No. 92; Chapter 9, Article II,
Division 3 as amended through Ord. No. 2020-371), in three passes:

1. **Types** – the twelve vehicle classes of Table 9-1, seats, airports, a
   trip at an airport.
2. **The text, clause by clause** – the § 9-51 definitions that decide which
   rule applies (courtesy vehicle, SGT vehicle, terminal complex, HOU
   transaction day), the § 9-52 permit rule with its taxicab, occasional-user
   and non-airport defenses, the rental-car shuttle rule, the audit deadlines and
   the penalty; the § 9-53 insurance limits, term, deemed denial, the 180-day
   look-back and the 30-day abandonment ground; § 9-54(d) required conditions;
   the § 9-55 application fees and their pro rata rules; the § 9-56 report
   deadlines; § 9-57(g) waivers; the § 9-58 SGT permit and its appeal window;
   §§ 9-59 to 9-61 for TNCs; and Table 9-1 with its two notes.
3. **Statements and proofs.**

What the text leaves open, each stated as a theorem:

* **The seat bands meet.** Table 9-1's annual fees by seats (1–6, 7–11,
  12–24, 25 or more) cover every vehicle with a seat, without overlap
  (`seat_bands_cover`).
* **Occasional use can cost more than a permit.** A class 10 occasional user,
  "no more than twice in any week", pays per trip; at two trips a week for 52
  weeks a 12-to-24-seat vehicle pays $520 and a 25-seat one $780, more than the
  $475 and $550 annual fees (`occasional_can_exceed_annual`); for six seats or
  fewer it never does (`occasional_small_never_exceeds`).
* **Some classes have no application-fee rule.** § 9-55(a) charges a separate
  application fee for classes 2, 4, 5 and 6 and (b) folds it into the annual fee
  for 3, 7, 8 and 12. Class 9 ("All Others") pays an annual use fee and needs a
  permit, but neither paragraph names it; nor are classes 10 and 11 named
  (`application_fee_gap`). Taxicabs (class 1) need no permit (§ 9-53(c)(3)).
* **The self-insurance citation points to the wrong code.** § 9-53(c)(1) cites
  "§ 643.102, Texas Government Code" for motor-carrier self-insurance; there is
  no such Government Code section, and Transportation Code § 643.102 is
  "Self-Insurance" (`self_insurance_cite_is_transportation_code`, checked
  against the corpus).
* **A short suspension has no appeal to council.** § 9-58(i) lets an SGT
  permittee appeal only if "suspended for 16 days or more or revoked"; a
  suspension of 15 days or fewer cannot be appealed (`short_suspension_no_appeal`).
  This looks deliberate rather than a gap: every suspension still needs prior
  "notice and an opportunity to be heard" (§ 9-58(i)(1)).
* **Adjusted gross receipts can go below zero.** Note 1's formula (G − N) − E
  is negative when receipts are under the $15,000 monthly exclusion; read as
  owing nothing (`small_user_owes_nothing`). And the off-airport percentage, "two
  percentage points lower" than the on-airport rate, would be negative under a
  rate below 2% (read as zero).

Choices, each marked "**A choice:**" where made: money in cents, rates in
basis points; a "partial" 15-minute increment in the limousine lot is charged
in full; "within 15 days" includes the fifteenth day; the HOU consolidated
shuttle rule (§ 9-52(h)(2)) applies only once a facility is designated, though
its prohibition sentence is not itself so conditioned.

Not modelled: the director's judgments under §§ 9-53(e)(5), 9-54(a)–(c)
(inputs where they decide a rule); the regulations the director prescribes
(§ 9-52(k)); the hearing officer's procedure; the amounts stated only in the
city fee schedule. § 9-62 only incorporates Chapter 46. A reading aid, not
legal advice.
-/

namespace TxLaw.Rules.Houston.Ch09GroundTransportation

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Division 3 cites: Transportation Code chs. 451–452
(local transit), Occupations Code ch. 2402 (TNCs), Insurance Code ch. 1954
(TNC driver insurance), and Transportation Code § 643.102, the self-insurance
section § 9-53(c)(1) means. -/
def cites : List (Code × String) :=
  [(.TN, "451.001"), (.OC, "2402.001"), (.IN, "1954.001"), (.TN, "643.102")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["9-51", "9-52", "9-53", "9-54", "9-55", "9-56", "9-57", "9-58", "9-59", "9-60", "9-61"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-- § 9-53(c)(1) cites "§ 643.102, Texas Government Code": the corpus has no
such section, but has Transportation Code § 643.102. -/
def self_insurance_cite_is_transportation_code : Bool :=
  !citesExist [(.GV, "643.102")] && citesExist [(.TN, "643.102")]

#guard self_insurance_cite_is_transportation_code

/-! ## 1. Types -/

inductive Airport where
  | IAH | HOU | EFD
  deriving DecidableEq, Repr

/-- The classes of Table 9-1. -/
inductive VClass where
  | taxicab | carrierContract | carrierSpecial | onAirportRental | offAirportRental
  | offAirportParking | courtesyLimo | otherCourtesy | allOthers | occasional | tnc | wavs
  deriving DecidableEq, Repr

/-- Class numbers as printed. -/
def VClass.num : VClass → Nat
  | .taxicab => 1 | .carrierContract => 2 | .carrierSpecial => 3 | .onAirportRental => 4
  | .offAirportRental => 5 | .offAirportParking => 6 | .courtesyLimo => 7
  | .otherCourtesy => 8 | .allOthers => 9 | .occasional => 10 | .tnc => 11 | .wavs => 12

/-! ## 2. The text -/

/-! ### § 9-51: definitions that decide which rule applies -/

/-- § 9-51 "Courtesy vehicle": all four criteria "at all times when it is
operated on city airport premises": (1) provided incidentally by the businesses,
all of which sign the application; (2) for their officers, customers or invitees
only; (3) no fare, direct or indirect, and this is communicated; (4) marked if
the director requires. -/
def courtesyVehicle (incidental allSigned exclusiveUse noFare communicated
    markingRequired marked : Bool) : Bool :=
  incidental && allSigned && exclusiveUse && noFare && communicated && (!markingRequired || marked)

/-- § 9-51 "SGT vehicle": not a taxicab or METRO vehicle, "with a rated
passenger capacity of ten persons or more (including the driver)", for fare, as
part of a regularly scheduled service to or from an airport. -/
def sgtVehicle (taxiOrMetro : Bool) (capacity : Nat) (forFare scheduled : Bool) : Bool :=
  !taxiOrMetro && 10 ≤ capacity && forFare && scheduled

/-- § 9-51 "Terminal complex": within HOU or IAH, "within 400 feet of any part
of" a passenger terminal, a consolidated rental car facility, or a parking
facility. Feet to the nearest of these. -/
def inTerminalComplex (a : Airport) (feetToNearest : Nat) : Bool :=
  a != .EFD && feetToNearest ≤ 400

/-- § 9-51 "HOU transaction day": "a 24-hour period or fraction thereof ...
except that a partial day after the last 24-hour day booked shall not be
considered a transaction day." For a rental of `h` hours (h > 0), booked for its
length: a rental under a day is one; otherwise the whole days. -/
def transactionDays (h : Nat) : Nat := if h < 24 then 1 else h / 24

/-! ### § 9-52: the permit rule and its defenses -/

/-- A trip by a commercial passenger vehicle at a city airport. -/
structure Trip where
  airport : Airport
  /-- boarding or alighting in a terminal complex -/
  boardedInComplex : Bool
  hasPermit : Bool
  directAgreement : Bool
  isTaxicab : Bool
  isNonHoustonTaxi : Bool
  passengersBoardedOnAirport : Bool
  /-- trips transporting passengers within this terminal complex in the seven
  days ending on and including this day -/
  tripsLast7Days : Nat
  /-- only on dedicated public streets, no airport property on this trip -/
  publicStreetsOnly : Bool
  deriving DecidableEq, Repr

/-- § 9-52(e)–(g): the affirmative defenses to a prosecution for lack of an
airport use permit. (e) "A taxicab; or ... A non-Houston taxi, and no passengers
boarded it on airport property"; (f) "not used to transport passengers within a
given terminal complex more than twice during the seven-day period ending on and
including the day of the alleged offense"; (g) "operated exclusively on
dedicated public streets". -/
def noPermitDefense (t : Trip) : Bool :=
  t.isTaxicab || (t.isNonHoustonTaxi && !t.passengersBoardedOnAirport) ||
  t.tripsLast7Days ≤ 2 || t.publicStreetsOnly

/-- § 9-52(b): "It shall be unlawful ... to cause or allow one or more other
persons to board the vehicle, or to alight from the vehicle, in any terminal
complex if there is no airport use permit for the vehicle unless such boarding
and alighting is covered under a direct agreement with the city." -/
def noPermitOffense (t : Trip) : Bool :=
  t.boardedInComplex && !t.hasPermit && !t.directAgreement && !noPermitDefense t

/-- § 9-52(b)(2), with (g): operating on airport property when an airport use
fee "has not been paid when due". Only (g) is a defense to nonpayment. -/
def unpaidFeeOffense (feesUnpaid publicStreetsOnly : Bool) : Bool :=
  feesUnpaid && !publicStreetsOnly

/-- § 9-52(b)(1), (3): operating on airport property "in violation of this
division, any airport use permit, or any condition in an airport use permit", or
when it or its operation "does not comply with any other regulatory approval
required by applicable regulations ... for any part of a trip that includes
airport property". The (e)–(g) defenses are to lack of a permit or nonpayment,
not to these. -/
def operatingOffense (onAirportProperty violatesDivisionOrPermit breachesOtherApproval : Bool) :
    Bool :=
  onAirportProperty && (violatesDivisionOrPermit || breachesOtherApproval)

/-- A paid-up, permitted vehicle without its required license offends on airport
property and not off it. -/
example : operatingOffense true false true = true ∧ operatingOffense true true false = true ∧
    operatingOffense false false true = false := by decide

/-- § 9-52(h)(1)–(2): boarding or alighting "anywhere within 400 feet of a
passenger terminal building" at IAH or HOU, a passenger coming from or going to
an off-airport rental car user's premises, unless on the consolidated shuttle.
**A choice:** at HOU only once a consolidated facility is designated; the
prohibition follows "After a designation becomes effective" and its exception
presupposes a shuttle, though the sentence itself does not say so. -/
def rentalShuttleOffense (a : Airport) (hoDesignated : Bool) (feetToTerminal : Nat)
    (offAirportRentalPassenger consolidatedShuttle : Bool) : Bool :=
  (a == .IAH || (a == .HOU && hoDesignated)) && feetToTerminal ≤ 400 &&
    offAirportRentalPassenger && !consolidatedShuttle

/- § 9-52(j): "a fine not exceeding $500.00. Each day any violation of this
section continues shall constitute a separate offense." The same figure and
per-day count as § 1-6(a): Common's `generalMaxFine`. -/

/-- § 9-52(p): an audit "upon 14 days' written notice"; additional compensation
due "within 15 days of receipt of written notice". Days counted from notice. -/
def auditNoticeOk (noticeDays : Nat) : Bool := 14 ≤ noticeDays
def auditPaymentTimely (daysAfterNotice : Nat) : Bool := daysAfterNotice ≤ 15

/-! ### § 9-53: airport use permits -/

/-- § 9-53(c)(2): limits "not less than $100,000.00 for bodily injury to one
person or death of one person and $300,000.00 for ... all persons ... in any one
accident", for a permittee not covered by Chapter 46 and not a TNC driver. -/
def liabilityOk (perPerson perAccident : Cents) : Bool :=
  100_000_00 ≤ perPerson && 300_000_00 ≤ perAccident

/-- § 9-53(c)(4)(ii): proof of insurance "at least 15 days before any existing
coverage expires". Days before expiry the proof was submitted. -/
def proofTimely (daysBeforeExpiry : Nat) : Bool := 15 ≤ daysBeforeExpiry

/-- § 9-53(d): "a term prescribed by the director, not to exceed 18 months." -/
def termOk (months : Nat) : Bool := months ≤ 18

/-- § 9-53(f): "An application for a permit shall be deemed denied if not
granted on or before the thirtieth day next following the day the application
is completely and effectively filed." Days after filing. -/
def deemedDenied (daysAfterFiling : Nat) (granted : Bool) : Bool :=
  !granted && 30 < daysAfterFiling

/-- § 9-53(e)(4): a denial ground if a permit or other passenger-transportation
approval of the applicant "or to a closely-related party, was revoked
within the 180 day period preceding the date the application is filed, and the
revocation has become final, all because of a violation of a statute, rule,
regulation or ordinance", unless waived. -/
def recentRevocationBars (daysSinceRevocation : Nat) (final forViolation waived : Bool) : Bool :=
  daysSinceRevocation ≤ 180 && final && forViolation && !waived

/-- § 9-53(h)(2): a revocation ground if the activity "has been substantially
abandoned or ceased for a period of 30 consecutive days or more", unless beyond
the applicant's control and resumed with due diligence. -/
def abandonmentGround (daysCeased : Nat) (excused : Bool) : Bool :=
  30 ≤ daysCeased && !excused

/-- § 9-53(l): after a suspension or revocation "for a reason other than
nonpayment of fees", a refund of "the pro rata share of the annual fee paid".
Cents refunded, for whole months left of twelve. -/
def refund (annualFee : Cents) (monthsLeft : Nat) (forNonpayment : Bool) : Cents :=
  if forNonpayment then 0 else annualFee * monthsLeft / 12

/-! ### § 9-54(d): required conditions for commercial carrier service -/

/-- § 9-54(d): every commercial carrier service permit must require "(1)
Maintenance of a regular, predetermined schedule" and "(2) Publication of the
schedule and the carrier's fares". -/
def carrierPermitConditionsOk (schedule publication : Bool) : Bool := schedule && publication

/-! ### § 9-55: application fees -/

/-- How § 9-55 treats each class's application fee. -/
inductive AppFee where
  /-- (a) a separate non-refundable fee -/
  | separate
  /-- (b) "included in the annual use fee" -/
  | included
  /-- not named in (a) or (b) -/
  | unstated
  deriving DecidableEq, Repr

/-- § 9-55(a)–(b). -/
def appFeeRule (c : VClass) : AppFee :=
  if [2, 4, 5, 6].contains c.num then .separate
  else if [3, 7, 8, 12].contains c.num then .included
  else .unstated

/-- § 9-55(c)(2)–(3): a term shorter than a year pays the full fee with a
credit "equal [to] the pro rata part of the permit fee not covered by the short
permit term"; a longer term's fee "shall be increased pro rata". Months of
term; returns (fee paid, credit toward renewal). -/
def termFee (fee : Cents) (months : Nat) : Cents × Cents :=
  if months < 12 then (fee, fee * (12 - months) / 12)
  else (fee * months / 12, 0)

/-- § 9-55(c)(4): "a temporary permit (term shorter than 30 days)". -/
def temporaryPermit (days : Nat) : Bool := days < 30

/-! ### § 9-56: reports -/

/-- § 9-56(b)–(c): monthly reports "on or before the 15th day of the month
following the close of each calendar month". Day of the following month. -/
def reportTimely (dayOfNextMonth : Nat) : Bool := dayOfNextMonth ≤ 15

/-! ### § 9-57(g): waivers -/

/-- What § 9-57(g) lets the director waive. -/
structure Waiver where
  fees : Bool
  permit : Bool
  deriving DecidableEq, Repr

/-- § 9-57(g): for vehicles under other agreements, the fees "(but not the
requirement to obtain an airport use permit)" to avoid double payment; for local
transit vehicles with an essential public service and suitable identification,
and for purely charitable transport, both. -/
def waivable (otherAgreementDoublePayment localTransitEssential charitable : Bool) : Waiver :=
  if localTransitEssential || charitable then ⟨true, true⟩
  else if otherAgreementDoublePayment then ⟨true, false⟩
  else ⟨false, false⟩

/-! ### § 9-58: SGT permits -/

/-- § 9-58(b): "a term of one year from the date of issuance". Years. -/
def sgtTermYears : Nat := 1

/-- § 9-58(i): "Within 15 days following receipt of such a notice, and if the
permittee is wholly or partially suspended for 16 days or more or revoked, the
permittee may appeal the action to the city council". -/
def sgtAppealAllowed (suspensionDays : Nat) (revoked : Bool) (daysAfterNotice : Nat) : Bool :=
  (revoked || 16 ≤ suspensionDays) && daysAfterNotice ≤ 15

/-! ### §§ 9-59 to 9-61: TNCs -/

/-- § 9-59: a TNC must comply with Occupations Code ch. 2402 and hold an airport
use permit; (b) drivers waiting for a fare "shall wait in a designated TNC
commercial vehicle waiting area ... or outside the geofence"; (c) pick up and
drop off "only at designated TNC pick-up and drop off areas". -/
def tncViolation (ch2402 permit : Bool) (waitingInsideGeofenceOutsideArea : Bool)
    (pickupOutsideDesignated : Bool) : Bool :=
  !ch2402 || !permit || waitingInsideGeofenceOutsideArea || pickupOutsideDesignated

/-- § 9-60: the app "must not show available vehicles within the geofence
boundary surrounding an airport, except in designated TNC commercial vehicle
waiting areas". -/
def geofenceViolation (shownInsideGeofence inWaitingArea : Bool) : Bool :=
  shownInsideGeofence && !inWaitingArea

/-- § 9-61(a): trip fees "shall be assessed when entering an airport's designated
geofenced area for the purpose of picking up a passenger"; Table 9-1 class 11:
"(without a TNC operating agreement with the city at IAH and HOU)", "$1.25 per
departure from HOU, $2.75 per departure from IAH"; with one, "Fees pursuant to
TNC operating agreements" (`agreementFee`: the agreement's fee, `none` when there
is no agreement). -/
def tncTripFee (a : Airport) (agreementFee : Option Cents := none) : Cents :=
  match agreementFee with
  | some fee => fee
  | none => match a with
    | .HOU => 1_25 | .IAH => 2_75 | .EFD => 0

/-- Without an agreement the table's $2.75 at IAH; with one, what it says. -/
example : tncTripFee .IAH = 2_75 ∧ tncTripFee .IAH (some 2_00) = 2_00 := by decide

/-- § 9-61(b): fees "are due the 15th day of every month". -/
def tncFeeTimely (dayOfMonth : Nat) : Bool := dayOfMonth ≤ 15

/-! ### Table 9-1 -/

/-- Table 9-1, classes 3, 7, 8, 9 and 12: "The annual use fee, based on number of
seats (including driver) is: 1 through 6 seats: $325.00, 7 through 11 seats:
$400.00, 12 through 24 seats: $475.00, 25 seats or more: $550.00". -/
def annualSeatFee (seats : Nat) : Option Cents :=
  if seats = 0 then none
  else if seats ≤ 6 then some 325_00
  else if seats ≤ 11 then some 400_00
  else if seats ≤ 24 then some 475_00
  else some 550_00

/-- Table 9-1, class 10: "All commercial vehicles using the airport occasionally
(no more than twice in any week)", per trip: $2.00, $3.00, $5.00, $7.50. -/
def occasionalTripFee (seats : Nat) : Option Cents :=
  if seats = 0 then none
  else if seats ≤ 6 then some 2_00
  else if seats ≤ 11 then some 3_00
  else if seats ≤ 24 then some 5_00
  else some 7_50

/-- Table 9-1, class 1: taxicab departures, "$1.25 per departure" at HOU,
"$2.75 per departure anywhere at IAH". -/
def taxiDepartureFee (a : Airport) : Cents := tncTripFee a

/-- Table 9-1, class 4–5 at HOU: the customer facility charge "shall not exceed
a maximum of $8.00 per HOU transaction day". -/
def hobbyCfcMax (rentalHours : Nat) : Cents := 8_00 * transactionDays rentalHours

/-- Table 9-1, class 7: "Additional fee for each hour over first for parking in
Limousine Lots is $1.50 per each 15 minute increment. Waive first chargeable
hour for vehicles waiting for international flights." **A choice:** a part of
an increment counts as a whole. Minutes parked. -/
def limoLotFee (minutes : Nat) (international : Bool) : Cents :=
  let free := if international then 120 else 60
  150 * ((minutes - free + 14) / 15)

/-- Note 1: "(G - N) - E", with "E ... $15,000.00 per month, prorated on a daily
basis". For `days` of a month of `monthDays` days. Subtraction stops at zero. -/
def adjustedGross (g n : Cents) (days monthDays : Nat) : Cents :=
  (g - n) - 15_000_00 * days / monthDays

/-- Note 1: "the off-airport percentage is two percentage points lower than the
prevailing percentage rate ... for on-airport rental car users". Basis points. -/
def offAirportRate (onAirportBp : Nat) : Nat := onAirportBp - 200

/-- Class 5 at IAH: the fee is the off-airport percentage of adjusted gross receipts. -/
def offAirportRentalFee (onAirportBp : Nat) (g n : Cents) (days monthDays : Nat) : Cents :=
  adjustedGross g n days monthDays * offAirportRate onAirportBp / 10_000

/-- Class 6 and Note 2: "8% of gross receipts", less approved non-airport receipts. -/
def offAirportParkingFee (g n : Cents) : Cents := (g - n) * 8 / 100

/-! ## 3. Statements and proofs -/

/-- The seat bands cover every vehicle with at least one seat. -/
theorem seat_bands_cover (s : Nat) (h : 1 ≤ s) :
    (annualSeatFee s).isSome ∧ (occasionalTripFee s).isSome := by
  have : s ≠ 0 := by omega
  simp only [annualSeatFee, occasionalTripFee, this, ite_false]
  constructor <;> split <;> (try split) <;> (try split) <;> rfl

/-- The fees rise with the bands: a vehicle with more seats never pays less. -/
theorem seat_fee_monotone (a b : Nat) (ha : 1 ≤ a) (hab : a ≤ b) :
    ((annualSeatFee a).getD 0) ≤ ((annualSeatFee b).getD 0) := by
  have h1 : a ≠ 0 := by omega
  have h2 : b ≠ 0 := by omega
  simp only [annualSeatFee, h1, h2, ite_false]
  split <;> split <;> (try split) <;> (try split) <;> (try split) <;> (try split) <;>
    simp_all <;> omega

/-- Two occasional trips a week for 52 weeks cost a 12-to-24-seat vehicle $520
and a 25-seat one $780, more than their annual fees of $475 and $550. -/
theorem occasional_can_exceed_annual :
    104 * (occasionalTripFee 20).getD 0 = 520_00 ∧ annualSeatFee 20 = some 475_00 ∧
    104 * (occasionalTripFee 25).getD 0 = 780_00 ∧ annualSeatFee 25 = some 550_00 := by decide

/-- For six seats or fewer, a year of occasional use ($208) stays below the
annual fee ($325). -/
theorem occasional_small_never_exceeds (s : Nat) (h1 : 1 ≤ s) (h6 : s ≤ 6) :
    104 * (occasionalTripFee s).getD 0 < (annualSeatFee s).getD 0 := by
  have : s ≠ 0 := by omega
  simp [occasionalTripFee, annualSeatFee, this, h6]

/-- Classes 9 (all others), 10 (occasional) and 11 (TNCs without an agreement)
are named in neither § 9-55(a) nor (b). -/
theorem application_fee_gap :
    appFeeRule .allOthers = .unstated ∧ appFeeRule .occasional = .unstated ∧
    appFeeRule .tnc = .unstated ∧ annualSeatFee 4 = some 325_00 := by decide

/-- A vehicle carrying passengers within a terminal complex twice in the week has
the § 9-52(f) defense to having no permit; a third time it does not. -/
example : noPermitOffense ⟨.IAH, true, false, false, false, false, false, 2, false⟩ = false := by
  decide
example : noPermitOffense ⟨.IAH, true, false, false, false, false, false, 3, false⟩ = true := by
  decide

/-- The occasional-user and taxicab defenses do not excuse unpaid fees: only the
non-airport defense (g) does. -/
theorem defenses_do_not_reach_fees : unpaidFeeOffense true false = true := rfl

/-- A non-Houston taxi that picks up at the airport has no § 9-52(e) defense;
one that only drops off does. -/
example : noPermitOffense ⟨.IAH, true, false, false, false, true, true, 5, false⟩ = true := by
  decide
example : noPermitOffense ⟨.IAH, true, false, false, false, true, false, 5, false⟩ = false := by
  decide

/-- An off-airport rental shuttle dropping at 399 feet from the IAH terminal
offends; at 401 feet it does not; the consolidated shuttle never does. -/
example : rentalShuttleOffense .IAH false 399 true false = true ∧
    rentalShuttleOffense .IAH false 401 true false = false ∧
    rentalShuttleOffense .IAH false 10 true true = false := by decide

/-- At HOU the rule waits for the director's designation. -/
example : rentalShuttleOffense .HOU false 10 true false = false := by decide

/-- A 25-hour rental at HOU is one transaction day; 47 hours, one; 48, two; 5 hours, one. -/
example : transactionDays 25 = 1 ∧ transactionDays 47 = 1 ∧ transactionDays 48 = 2 ∧
    transactionDays 5 = 1 := by decide

/-- Every rental is at least one transaction day, so the CFC cap is at least $8. -/
theorem cfc_at_least_one_day (h : Nat) : 8_00 ≤ hobbyCfcMax h := by
  simp only [hobbyCfcMax, transactionDays]
  by_cases hh : h < 24
  · simp [hh]
  · simp [hh]; unfold Cents at *; omega

/-- SGT: a 10-seat scheduled van qualifies; a 9-seat one does not. -/
example : sgtVehicle false 10 true true = true ∧ sgtVehicle false 9 true true = false := by decide

/-- A 15-day suspension cannot be appealed to council; a 16-day one can. -/
theorem short_suspension_no_appeal :
    sgtAppealAllowed 15 false 1 = false ∧ sgtAppealAllowed 16 false 1 = true ∧
    sgtAppealAllowed 16 false 16 = false := by decide

/-- § 9-53(f): on day 30 after filing an application is not yet denied; on day
31 it is deemed denied. -/
example : deemedDenied 30 false = false ∧ deemedDenied 31 false = true := by decide

/-- With an 18-month cap on the term, the pro rata application fee is at most one
and a half times the annual fee. -/
theorem term_fee_bounded (fee : Cents) (m : Nat) (h : termOk m = true) :
    2 * (termFee fee m).1 ≤ 3 * fee := by
  simp only [termOk, decide_eq_true_eq] at h
  simp only [termFee]
  by_cases hm : m < 12
  · simp [hm]; unfold Cents at *; omega
  · simp [hm]
    have : fee * m / 12 ≤ fee * 18 / 12 := Nat.div_le_div_right (Nat.mul_le_mul_left _ h)
    unfold Cents at *; omega

/-- A six-month permit pays the full fee and gets half back as a credit. -/
example : termFee 300_00 6 = (300_00, 150_00) := by decide

/-- Note 1: a user with $12,000 of receipts in a 30-day month owes nothing; with
$115,000 and a 10% on-airport rate (8% off-airport) it owes $8,000. -/
theorem small_user_owes_nothing : offAirportRentalFee 1000 12_000_00 0 30 30 = 0 := by decide
example : offAirportRentalFee 1000 115_000_00 0 30 30 = 8_000_00 := by decide

/-- A 30-day partial period in a 31-day month excludes less than $15,000. -/
example : adjustedGross 15_000_00 0 30 31 = 48_388 := by decide

/-- Note 2: $50,000 of parking receipts pays $4,000. -/
example : offAirportParkingFee 50_000_00 0 = 4_000_00 := by decide

/-- Limousine lot: 75 minutes is one increment ($1.50); 61 minutes too; 2 hours
waiting for an international flight is free. -/
example : limoLotFee 75 false = 1_50 ∧ limoLotFee 61 false = 1_50 ∧ limoLotFee 120 true = 0 ∧
    limoLotFee 60 false = 0 := by decide

/-- A violation continuing three days: up to $1,500. -/
example : generalMaxFine 3 = dollars 1_500 := by decide

/-- § 9-53(e)(4): a revocation 181 days before filing no longer bars a permit,
and one not because of a violation never does. -/
example : recentRevocationBars 180 true true false = true ∧
    recentRevocationBars 181 true true false = false ∧
    recentRevocationBars 30 true false false = false := by
  decide

/-- § 9-57(g): a hotel shuttle already paying under a lease may have its fees
waived but still needs a permit. -/
example : waivable true false false = ⟨true, false⟩ := by decide

/-- § 9-53(c)(2): $100,000/$300,000 is enough; $100,000/$250,000 is not. -/
example : liabilityOk 100_000_00 300_000_00 = true ∧ liabilityOk 100_000_00 250_000_00 = false := by
  decide

/-! ### Questions for case law -/

namespace CaseLaw

def negativeAdjustedGross : OpenQuestion where
  sections := [(.TN, "643.102")]
  question := "Houston Code § 9-56, Table 9-1 Note 1: when (G - N) - E is negative, does an \
    off-airport rental car user owe nothing, or carry the shortfall forward?"
  assumed := "Nothing is owed for that period; nothing is carried (`small_user_owes_nothing`)."

def selfInsuranceCite : OpenQuestion where
  sections := [(.TN, "643.102")]
  question := "Houston Code § 9-53(c)(1): is '§ 643.102, Texas Government Code' read as \
    Transportation Code § 643.102 (Self-Insurance)?"
  assumed := "Yes (`self_insurance_cite_is_transportation_code`)."

theorem negativeAdjustedGross_settled : Settled negativeAdjustedGross := sorry
theorem selfInsuranceCite_settled : Settled selfInsuranceCite := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch09GroundTransportation
