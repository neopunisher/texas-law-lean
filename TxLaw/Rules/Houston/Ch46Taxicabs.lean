import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 46, Article II: taxicabs

Written from the printed code (Supplement No. 92; Chapter 46, Article II, as
amended through Ord. No. 2025-1050), in three passes:

1. **Types** – a second of the day, a trip, a fuel price, a permit.
2. **The text, section by section** – the § 46-16 day and night trips; the
   § 46-31 fares, flat rates, waiting time, fees, fuel surcharge, contract fares
   and senior discount; the § 46-20 age limit; the airport rules of §§ 46-26 and 46-27;
   the taximeter of § 46-30; the permit rules of Division 2 (§§ 46-62 to
   46-72); and the driver's duties of Division 4 (§§ 46-113 to 46-119).
3. **Statements and proofs.**

Time is counted in seconds, as in the noise rules (`TxLaw.Rules.Houston.Noise`),
because the definitions are written to the minute. Money is in cents, and fuel
prices in tenths of a cent, as the AAA reports them.

What the text leaves open, each stated as a theorem:

* **Day trips and night trips do not meet, read to the second.** § 46-16: a "daytime trip"
  originates "between the hours of 6:00 a.m. and 8:00 p.m.", a "nighttime trip"
  "between the hours of 8:01 p.m. and 5:59 a.m.". 118 seconds a day are neither
  (`neither_day_nor_night`), and for a trip starting then § 46-31(a)(1)–(2) set
  no metered maximum (`no_metered_cap_in_gap`). § 46-2(b) forbids charging more
  than "the rates authorized by this chapter"; in those seconds no metered rate
  is authorized, so either no fare may be demanded or none is capped. (Read to
  the minute, as the times are written, there is no gap; and cabs dispatched
  through a mobile dispatch service are outside § 46-31(a) altogether.)
* **The fuel surcharge table skips fractions of a cent.** § 46-31(a)(11)
  imposes a surcharge whenever the average price "exceeds $3.00", but its first
  row begins at $3.01; an average of $3.005 is above $3.00 and in no row
  (`fuel_table_gap`). The same gap recurs every 50 cents (`fuel_gap_recurs`).
* **The downtown flat rate has no "lesser of" clause.** The IAH and HOU flat
  rates say "the lesser of the applicable flat rate or the actual metered rate
  shall be charged"; the $6.00 central business district rate does not. A
  short downtown trip metering $3.72 may be charged $6.00 on one reading
  (`cbd_flat_above_meter`).
* **Ninety percent is not always a whole cent.** The § 46-31(e) senior fare is
  "90 percent of the fee otherwise applicable"; on the $3.72 drop it is
  334.8 cents (`senior_fare_fraction`). No rounding rule is given.
* **Prorating by the calendar year, for a permit that runs April to March.**
  § 46-68(a) prorates a short permit "for each month or fraction thereof
  remaining in the calendar year", but § 46-70(a) ends every permit on March 31.
  Read literally, a permit issued in February pays for 11 months and lasts 2
  (`proration_mismatch`), and the two counts never agree
  (`proration_never_matches`). The likely intent is the permit year; the
  "not to exceed the full amount of the annual fee" cap does not close the gap.
* **Transfers of permits that cannot be transferred.** § 46-66 forbids transfer
  of a permit "initially applied for on or after the effective date of this
  ordinance"; § 46-72(d) charges a transfer fee on "any permit issued in
  conjunction with a permit computation conducted in 2017 or later", yet
  § 46-63, which provided for the computation, was repealed in 2019. Whether a
  permit can be transferred turns on which ordinance "this ordinance" is
  (`transfer_turns_on_effective_date`).

Choices, each marked "**A choice:**" where made: "between" includes both ends;
a fraction of 1/11 mile is charged as a whole eleventh; § 46-114 gives no
exception for a longer route the passenger asks for.

Not modelled: the zone tables for IAH and HOU (kept on file, not printed), so a
flat rate is an input; the TCI adjustment (§ 46-31(a)(10)); passenger capacity
ratings (§ 46-31(b)); the § 46-31(a) exception for cabs dispatched through a
mobile dispatch service; and, beyond the four permit-number locations, the
50-foot visibility distance and the two-year record period, the color schemes,
signs and inspection items the director judges (§§ 46-21, 46-22, 46-37(c)). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch46Taxicabs

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- §§ 46-26(e) and 46-27(b) send the airport use fee to Chapter 9; Article II
is enforced as an ordinance (§ 46-12, Local Government Code § 54.001). § 601
of the Transportation Code is the Motor Vehicle Safety Responsibility Act that
§ 46-67 sets the insurance minimums by. -/
def cites : List (Code × String) := [(.LG, "54.001"), (.TN, "601.051")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["46-16", "46-17", "46-18", "46-19", "46-20", "46-21", "46-22", "46-23", "46-24",
   "46-25", "46-26", "46-27", "46-29", "46-30", "46-31", "46-32", "46-33", "46-34",
   "46-35", "46-36", "46-37", "46-61", "46-62", "46-64", "46-65", "46-66", "46-67",
   "46-68", "46-70", "46-72", "46-113", "46-114", "46-115", "46-116", "46-117", "46-119"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types

Seconds since midnight are Common's `hms` (`hms 20 0 30` is 8:00:30 p.m.), and
a day has `secondsPerDay` of them. -/

/-! ## 2. Day and night trips (§ 46-16) -/

/-- § 46-16 "Daytime trip means a taxicab trip originating between the hours of
6:00 a.m. and 8:00 p.m." **A choice:** "between" includes both ends. -/
def DaytimeTrip (s : Nat) : Prop := inWindow (hms 6 0 0) (hms 20 0 0) s = true

/-- § 46-16 "Nighttime trip means a taxicab trip originating between the hours
of 8:01 p.m. and 5:59 a.m. of the following day." Same choice. -/
def NighttimeTrip (s : Nat) : Prop := inWindow (hms 20 1 0) (hms 5 59 0) s = true

instance (s : Nat) : Decidable (DaytimeTrip s) := inferInstanceAs (Decidable (_ = true))
instance (s : Nat) : Decidable (NighttimeTrip s) := inferInstanceAs (Decidable (_ = true))

theorem daytimeTrip_iff (s : Nat) : DaytimeTrip s ↔ hms 6 0 0 ≤ s ∧ s ≤ hms 20 0 0 := by
  simp [DaytimeTrip, inWindow, hms]

/-- The night window wraps past midnight. -/
theorem nighttimeTrip_iff (s : Nat) : NighttimeTrip s ↔ hms 20 1 0 ≤ s ∨ s ≤ hms 5 59 0 := by
  have h : ¬ hms 20 1 0 ≤ hms 5 59 0 := by decide
  simp only [NighttimeTrip, inWindow, h, ↓reduceIte, Bool.or_eq_true, decide_eq_true_eq]

/-! ## 3. Fares (§ 46-31) -/

/-- § 46-31(a)(1)–(2): the charge for the first 1/11 mile, by when the trip
starts: "$3.72" by day, "$4.72" by night; `none` in neither. -/
def dropCents (s : Nat) : Option Cents :=
  if DaytimeTrip s then some 372
  else if NighttimeTrip s then some 472
  else none

/-- § 46-31(a)(1)–(2): "$0.27 for each additional 1/11 of a mile or less". -/
def perEleventhCents : Cents := 27

/-- Elevenths of a mile charged for a trip of `d` elevenths, rounded up by the
caller: "the first 1/11 of a mile or less" is one, even for no distance. -/
def elevenths (d : Nat) : Nat := max d 1

/-- § 46-31(a)(1)–(2): the most the meter may show for distance, for a trip
starting at second `s` and covering `d` elevenths of a mile. -/
def maxMetered (s d : Nat) : Option Cents :=
  (dropCents s).map fun drop => drop + perEleventhCents * (elevenths d - 1)

/-- § 46-31(a)(5): waiting time "not to exceed $24.00 per hour"; the most for
`sec` seconds of waiting, in cents, rounded down. -/
def maxWaitingCents (sec : Nat) : Cents := 24_00 * sec / 3600

/-- § 46-31(a)(3)–(4): "the lesser of the applicable flat rate or the actual
metered rate shall be charged". -/
def airportCharge (flat metered : Cents) : Cents := min flat metered

/-- § 46-31(a)(9): "An alternate maximum flat rate of $6.00 shall be imposed
for trips entirely within the central business district." -/
def cbdFlat : Cents := dollars 6

/-- § 46-31(a)(9), read as a cap only: the cab may charge up to $6.00, even
when the meter shows less. -/
def cbdMaxCap (_metered : Cents) : Cents := cbdFlat

/-- § 46-31(a)(9), read like (3)–(4): the lesser of $6.00 and the meter. -/
def cbdMaxLesser (metered : Cents) : Cents := min cbdFlat metered

/-- § 46-31(a)(7): a reservation and billing fee, only for an advance
reservation billed to an account, "shall not exceed ten percent of the total
trip charges imposed, including the tip". Ten times the fee is at most the charges. -/
def reservationFeeOk (advance billedOnAccount : Bool) (fee chargesWithTip : Cents) : Bool :=
  fee == 0 || (advance && billedOnAccount && 10 * fee ≤ chargesWithTip)

/-- § 46-31(a)(8): a toll fee "exactly equal" to the toll, if posted and the
passenger told before entering; prorated per destination. -/
def tollFeeOk (fee toll : Cents) (posted toldFirst : Bool) : Bool :=
  fee == 0 || (fee == toll && posted && toldFirst)

/-- § 46-31(a)(11)a.: the per-trip fuel surcharge, in cents, for an average
price in tenths of a cent (`3000` is $3.00). The table: "$3.00 or less None;
$3.01 to $3.50 $0.50; $3.51 to $4.00 $1.00; Each additional increment of $0.50
$0.50 per additional increment of $0.50". A price that falls in no row gives `none`. -/
def fuelSurchargeTable (mills : Nat) : Option Cents :=
  if mills ≤ 3000 then some 0
  else
    -- rows start at $3.01, $3.51, $4.01, ...: 3010 + 500 k to 3500 + 500 k
    let k := (mills - 3010) / 500
    if 3010 ≤ mills ∧ mills ≤ 3500 + 500 * k then some (50 * (k + 1)) else none

/-- § 46-31(a)(11)a., read as continuous: 50 cents for each $0.50, or part of
$0.50, above $3.00. -/
def fuelSurchargeContinuous (mills : Nat) : Cents :=
  if mills ≤ 3000 then 0 else 50 * ((mills - 3000 + 499) / 500)

/-- § 46-31(a)(11)d.: the averaging period ends "not more than 14 days prior
to the beginning of a calendar quarter". -/
def fuelPeriodOk (daysBeforeQuarter : Nat) : Bool := daysBeforeQuarter ≤ 14

/-- Who rides with a senior, § 46-31(e)(1)a. -/
structure SeniorTrip where
  age : Nat
  /-- proof of age shown, of a kind (e)(2) lists -/
  proofShown : Bool
  /-- ages of others going to the same destination who are not attendants -/
  companions : List Nat
  /-- (e)(1)b.: a disabled rider under a METRO contract -/
  metroContract : Bool
  /-- (e)(1)c.: charged to the rider's personal account (or paid by the rider) -/
  personalAccount : Bool
  deriving DecidableEq, Repr

/-- § 46-31(e)(1): the senior discount applies to a rider "60 years old or
older" with proof, unless a non-attendant companion "13 years of age or older
but less than 60" rides to the same destination, or (b) or (c) applies. -/
def seniorDiscountApplies (t : SeniorTrip) : Bool :=
  60 ≤ t.age && t.proofShown &&
  !(t.companions.any fun a => 13 ≤ a && a < 60) &&
  !t.metroContract && t.personalAccount

/-- § 46-31(e)(1): "a reduced fare equal to 90 percent of the fee", in tenths
of a cent, so that nothing is rounded. -/
def seniorFareMills (fareCents : Cents) : Nat := fareCents * 9

/-- § 46-31(f): lower rates filed "at least ten days before the rates become effective". -/
def lowerRatesFiledInTime (filedDay effectiveDay : Nat) : Bool := filedDay + 10 ≤ effectiveDay

/-- § 46-31(d): "any department, agency or subdivision of the state, the United
States or any foreign government or any nonprofit charitable organization". -/
inductive ContractEntity where
  | stateUnit | unitedStatesUnit | foreignGovernmentUnit | nonprofitCharity | other
  deriving DecidableEq, Repr

/-- § 46-31(d): a permittee's contract to carry an entity's passengers. -/
structure FareContract where
  entity : ContractEntity
  /-- "on a regular basis within the corporate limits of the city" -/
  regularWithinCity : Bool
  /-- the charges are "agreed to in writing by the contracting parties" -/
  agreedInWriting : Bool
  /-- "filed with the director, prior to the transportation of passengers" -/
  filedBeforeTransport : Bool
  deriving DecidableEq, Repr

/-- § 46-31(d): whether the permittee may charge the agreed fares "in lieu of the
fares prescribed in subsection (a)". -/
def contractFaresApply (c : FareContract) : Bool :=
  c.entity != .other && c.regularWithinCity && c.agreedInWriting && c.filedBeforeTransport

/-- § 46-31(a), (d): the most for a contract passenger's trip starting at second
`s` over `d` elevenths of a mile: the `agreed` charge under a qualifying
contract, else the metered maximum. -/
def maxFare (c : FareContract) (agreed : Cents) (s d : Nat) : Option Cents :=
  if contractFaresApply c then some agreed else maxMetered s d

/-- § 46-31(c): passengers to different destinations pay one fare each, the
meter cleared at each stop; to the same destination, one fare in all. -/
def faresCollected (destinations : Nat) : Nat := max destinations 1

/-! ## 4. Vehicles and equipment (§§ 46-18 to 46-24, 46-30, 46-33) -/

/-- § 46-18(a): replacing an electric-drive or wheelchair accessible taxicab
with one that is neither costs "the difference between the permit fee amount
he paid" for it and the replacement's. -/
def replacementCharge (oldSpecial newSpecial : Bool) (oldFee newFee : Cents) : Cents :=
  -- the absolute difference of the two fees
  if oldSpecial && !newSpecial then newFee - oldFee + (oldFee - newFee) else 0

/-- § 46-18(b): no initial service without "an air conditioning system that
was factory-installed". -/
def initialServiceOk (factoryAC : Bool) : Bool := factoryAC

/-- § 46-19: training for "each permittee who first receives a permit and each
licensee who receives a license after September 4, 2019". -/
def trainingRequired (issued : Day) : Bool := decide (date 2019 9 4 < issued)

/-- § 46-20: a taxicab "will be considered to be 15 years old on March 31st of
the 15th year following the manufacturer's model year". The last day it may run
on the stricter reading (`tooOldStrict`), the day before it turns 15; on the
reading of `tooOld` it may also run that March 31. -/
def lastServiceDay (modelYear : Nat) : Day := ⟨(date (modelYear + 15) 3 31).n - 1⟩

/-- § 46-20: "shall not drive ... any taxicab vehicle that is more than 15 years
old". **A choice:** the day it turns 15 it is not yet "more than" 15, so it may
run that day too; `tooOldStrict` takes the day it turns 15 as the first day barred. -/
def tooOld (modelYear : Nat) (d : Day) : Bool := decide ((date (modelYear + 15) 3 31).n < d.n)

/-- The stricter reading: barred from the day it is "considered to be 15 years old".
(Neither reading applies to a wheelchair accessible taxicab inspected under
§ 46-11.6, which may run "beyond any applicable ... age ... limitations".) -/
def tooOldStrict (modelYear : Nat) (d : Day) : Bool := decide ((date (modelYear + 15) 3 31).n ≤ d.n)

/-- A third reading, counting age in whole years as for a person's age: the cab
is "more than 15 years old" only once it is 16, on March 31 of the 16th year.
Not adopted: the bar would then fall a full year after the cab is "considered
to be 15 years old". -/
def tooOldWholeYears (modelYear : Nat) (d : Day) : Bool := decide ((date (modelYear + 16) 3 31).n ≤ d.n)

/-- § 46-21(b): the permit number shown "in four separate and plainly visible locations". -/
def permitNumberLocations : Nat := 4

/-- § 46-22(b): colors "visible from a distance of 50 feet". -/
def colorVisibilityFeet : Nat := 50

/-- § 46-24: the stool light's three permitted mountings. -/
inductive StoolMount where
  | roof | windshields | dashAndRear
  deriving DecidableEq, Repr

/-- § 46-24: lit "when the taxicab is vacant and available for hire or ...
at all times". -/
def stoolLightOk (equipped litNow vacant : Bool) : Bool := equipped && (litNow || !vacant)

/-- § 46-30(a): the training-rider defense to carrying a passenger with the meter
off: "the only passenger ... was a person riding for training purposes only"
(`onlyTrainee`), who holds a license, "had not driven a taxicab within the city for
30 days or more prior to the date the defendant was charged", and a sign was shown. -/
def trainingDefense (onlyTrainee riderLicensed : Bool) (lastDroveDay chargedDay : Nat) (sign : Bool) :
    Bool :=
  onlyTrainee && riderLicensed && decide (lastDroveDay + 30 ≤ chargedDay) && sign

/-- § 46-30(a): carrying a passenger, "whether for hire or not", with the meter
not recording is an offense, but for the training defense. -/
def meterOffense (passenger recording : Bool) (defense : Bool) : Bool :=
  passenger && !recording && !defense

/-- § 46-29: carrying an additional passenger without the first passenger's
permission is unlawful, except the § 46-30(a)(3) training rider. -/
def extraPassengerOffense (extra permission trainingRider : Bool) : Bool :=
  extra && !permission && !trainingRider

/-- § 46-33: a working card reader the passenger keeps control of, and no refusal of card payment. -/
def paymentOk (reader passengerControls refusedCard : Bool) : Bool :=
  reader && passengerControls && !refusedCard

/-- § 46-34: refusing a receipt on request after full payment is unlawful; an e-mailed receipt suffices. -/
def receiptOffense (paidInFull requested gave : Bool) : Bool := paidInFull && requested && !gave

/-- § 46-17: a taxicab is driven only by the permittee, an employee, or one
"operating the vehicle under a written agreement"; any driver is presumed one of these. -/
def operatorOk (permittee employee writtenAgreement : Bool) : Bool :=
  permittee || employee || writtenAgreement

/-- § 46-23: "unlawful for any person to drive a taxicab without the
certification decal and permit being so attached". -/
def decalOffense (decalAttached permitAttached : Bool) : Bool := !(decalAttached && permitAttached)

/-- § 46-25: "Every person shall be allowed to select a taxicab of his choice";
§ 46-26(d) lets a passenger at IAH "request the service of a particular taxicab". -/
def selectionDenied (choseCab allowed : Bool) : Bool := choseCab && !allowed

/-- § 46-32(a)–(e): the license with photograph, the rate card, the airport
zone cards and map, the complaint card and the smoking card; under (e) the
director may let a rear passenger module show the cards instead. -/
def postingOk (license rateCard zoneCards complaintCard smokingCard module : Bool) : Bool :=
  license && (module || (rateCard && zoneCards && complaintCard && smokingCard))

/-- § 46-36: no disposal of a retired taxicab "until all marks of taxicab
identification have been removed". -/
def disposalOffense (disposing marksRemoved : Bool) : Bool := disposing && !marksRemoved

/-! ## 5. Airports (§§ 46-26, 46-27) -/

/-- §§ 46-26(b), 46-27(a): loading or discharging passengers or baggage in the
airline terminal area of IAH or HOU outside a designated zone. -/
def airportLoadingOffense (loadingOrDischarging inTerminalArea inDesignatedZone : Bool) : Bool :=
  loadingOrDischarging && inTerminalArea && !inDesignatedZone

/-- § 46-26(c): standing outside a designated line at IAH, with the defenses of
obeying a traffic control device or "actually and lawfully engaged in the
loading or unloading". -/
def iahStandingOffense (inLine trafficDevice loading : Bool) : Bool :=
  !inLine && !trafficDevice && !loading

/-- §§ 46-26(e), 46-27(b): the airport fee "prorated among them on a per
destination basis"; each destination's share, rounded down, in cents. -/
def airportFeeShare (fee : Cents) (destinations : Nat) : Cents := fee / max destinations 1

/-! ## 6. Permits (§§ 46-35, 46-62 to 46-72) -/

/-- § 46-35(a)(2): the taxicab is presented "within 180 days subsequent to the
date of the granting"; (3): otherwise "automatically revoked". -/
def placedInTime (grantDay presentDay : Nat) : Bool := presentDay ≤ grantDay + 180

/-- § 46-37(a): inspection records "maintained for a period of at least two years". -/
def inspectionRecordYears : Nat := 2

/-- § 46-61 "Principal means the operator and also includes in the case of a
proprietorship the proprietor and proprietor's spouse, in the case of a
partnership each partner, and in the case of a corporation each corporate
officer or director." § 46-64(a)(3) needs criminal history for each. -/
inductive Role where
  | operator | proprietor | proprietorSpouse | partner | officer | director | employee
  deriving DecidableEq, Repr

/-- § 46-61: who is a principal. -/
def Role.principal : Role → Bool
  | .employee => false
  | _ => true

/-- § 46-64(a): six items, sworn; (5) the operator a citizen or an alien "with
the legal right to engage in employment". -/
def permitApplicationOk (items : Nat) (sworn operatorMayWork : Bool) : Bool :=
  6 ≤ items && sworn && operatorMayWork

/-- § 46-62(b): the affirmative defense, read as two alternatives: the cab is
not serving a passenger for pay, or the trip began outside the city where the
cab operates lawfully. -/
def permitDefense (servingForPay originatedOutsideLawfully : Bool) : Bool :=
  !servingForPay || originatedOutsideLawfully

/-- § 46-62(a): operating a taxicab without a current permit, less the defense. -/
def noPermitOffense (hasPermit servingForPay originatedOutsideLawfully : Bool) : Bool :=
  !hasPermit && !permitDefense servingForPay originatedOutsideLawfully

/-- § 46-65(c): the applicant may request a hearing "within 15 business days
following the date of deposit of the notice in the mail". -/
def permitHearingTimely (businessDays : Nat) : Bool := businessDays ≤ 15

/-- § 46-66: "A permit initially applied for on or after the effective date of
this ordinance may not be transferred." The effective date is a parameter. -/
def transferable (effective applied : Day) : Bool := decide (applied < effective)

/-- § 46-72(e): no transfer while a suspension or revocation is pending or in force. -/
def transferAllowed (effective applied : Day) (proceeding suspended approved : Bool)
    (toExistingOrQualified : Bool) : Bool :=
  transferable effective applied && !proceeding && !suspended && approved && toExistingOrQualified

/-- § 46-72(d): "The transfer fee shall be five percent of the purchase price";
in cents, rounded down. -/
def transferFee (priceCents : Cents) : Cents := priceCents * 5 / 100

/-- § 46-67(b): notice endorsements, in days: "30 days' written notice of
termination or cancellation" and "ten days' written notice of non-payment". -/
def noticeDays : Nat × Nat := (30, 10)

/-- § 46-67(b): after a policy ends without replacement the permit is
suspended, and it "shall automatically terminate" if no replacement comes "on
or before the 10th business day". -/
inductive PermitState where
  | active | suspended | terminated
  deriving DecidableEq, Repr

/-- § 46-67(b): the permit's state, `businessDays` after the policy ended
(`none`: replaced, or never lapsed). -/
def afterLapse (businessDays : Option Nat) : PermitState :=
  match businessDays with
  | none => .active
  | some b => if b ≤ 10 then .suspended else .terminated

/-- § 46-68(a): the installment dates, month and day: "April 1, May 1, and June 1". -/
def installmentDates : List (Nat × Nat) := [(4, 1), (5, 1), (6, 1)]

/-- § 46-68(a): a permit issued in month `m` (1–12) is charged "for each month
or fraction thereof remaining in the calendar year". -/
def proratedMonths (m : Nat) : Nat := 13 - m

/-- § 46-70(a): the permit runs to "the succeeding March 31"; the months, or
fractions, it actually covers. -/
def termMonths (m : Nat) : Nat := if m ≤ 3 then 4 - m else 16 - m

/-- § 46-70(b): a temporary decal runs "30 consecutive calendar days"; the
vehicle must have been inspected "within six months preceding". -/
def tempDecalDays : Nat := 30

/-! ## 7. Drivers (§§ 46-113 to 46-119) -/

/-- § 46-113: "shall not drive more than 12 hours in any consecutive 24 hour
period". A schedule is a list of hours, `true` for driving; every run of 24
consecutive hours may hold at most 12. -/
def hoursOk (sched : List Bool) : Bool :=
  (List.range (sched.length + 1)).all fun i =>
    ((sched.drop i).take 24).count true ≤ 12

/-- § 46-114: "he shall take the most direct and shortest route" — a judgment of
the route, taken as the miles driven against the shortest available. **A choice:**
the section states no exception for a route the passenger asks for, so none is
given (`CaseLaw.requestedRoute`). -/
def routeOffense (drivenMiles shortestMiles : Nat) : Bool := shortestMiles < drivenMiles

/-- § 46-115: "pull his vehicle to the curb when loading or unloading". -/
def curbOffense (loading atCurb : Bool) : Bool := loading && !atCurb

/-- § 46-116(a): refusing to stop at the place named is unlawful, except where
it is "not easily accessible by reason of an obstruction, a no parking zone, or
conditions rendering ... unreasonably hazardous" (a judgment, a Bool). -/
def dischargeOffense (refused obstructed noParking hazardous : Bool) : Bool :=
  refused && !obstructed && !noParking && !hazardous

/-- § 46-117: leaving the cab while waiting at a depot, airport or hotel,
except in emergencies or to help passengers load. -/
def leftCabOffense (waitingAtStand left emergency assisting : Bool) : Bool :=
  waitingAtStand && left && !emergency && !assisting

/-- § 46-119: refusing a destination "within the corporate limits". -/
def refuseDestinationOffense (refused withinCity : Bool) : Bool := refused && withinCity

/-! ## 8. Statements and proofs -/

/-- Day and night trips never overlap. -/
theorem day_night_disjoint (s : Nat) : ¬ (DaytimeTrip s ∧ NighttimeTrip s) := by
  simp only [daytimeTrip_iff, nighttimeTrip_iff, hms]; omega

/-- On whole minutes, every trip is a day or a night trip. -/
theorem whole_minutes_are_day_or_night (m : Nat) (h : m < 1440) :
    DaytimeTrip (60 * m) ∨ NighttimeTrip (60 * m) := by
  simp only [daytimeTrip_iff, nighttimeTrip_iff, hms]; omega

/-- Exactly these seconds are neither: 8:00:01–8:00:59 p.m. and
5:59:01–5:59:59 a.m., 118 seconds a day. -/
theorem neither_day_nor_night (s : Nat) (h : s < secondsPerDay) :
    (¬ DaytimeTrip s ∧ ¬ NighttimeTrip s) ↔
      (hms 20 0 1 ≤ s ∧ s ≤ hms 20 0 59) ∨ (hms 5 59 1 ≤ s ∧ s ≤ hms 5 59 59) := by
  simp only [daytimeTrip_iff, nighttimeTrip_iff, hms, secondsPerDay] at *; omega

/-- A trip starting in those seconds has no § 46-31(a)(1)–(2) metered maximum. -/
theorem no_metered_cap_in_gap (s d : Nat)
    (h : (hms 20 0 1 ≤ s ∧ s ≤ hms 20 0 59) ∨ (hms 5 59 1 ≤ s ∧ s ≤ hms 5 59 59)) :
    maxMetered s d = none := by
  have hd : ¬ DaytimeTrip s := by simp only [daytimeTrip_iff, hms] at *; omega
  have hn : ¬ NighttimeTrip s := by simp only [nighttimeTrip_iff, hms] at *; omega
  simp [maxMetered, dropCents, hd, hn]

/-- A cab hailed at 8:00:30 p.m. has no metered cap; at 8:01 p.m. a one-mile
trip is capped at $7.42, and at 8:00 p.m. at $6.42. -/
theorem eight_pm_examples :
    maxMetered (hms 20 0 30) 11 = none ∧
    maxMetered (hms 20 1 0) 11 = some 742 ∧
    maxMetered (hms 20 0 0) 11 = some 642 := by decide

/-- Night costs exactly one dollar more than day, for any distance. -/
theorem night_dollar_more (d : Nat) :
    maxMetered (hms 23 0 0) d = (maxMetered (hms 12 0 0) d).map (· + 100) := by
  simp [maxMetered, dropCents, daytimeTrip_iff, nighttimeTrip_iff, hms]
  exact (Nat.add_right_comm 372 _ 100).symm

/-- The meter never decreases with distance. -/
theorem metered_monotone (s d e : Nat) (h : d ≤ e) :
    (maxMetered s d).getD 0 ≤ (maxMetered s e).getD 0 := by
  unfold maxMetered
  cases dropCents s with
  | none => simp
  | some drop =>
    have : elevenths d - 1 ≤ elevenths e - 1 := by simp only [elevenths]; omega
    have := Nat.mul_le_mul_left perEleventhCents this
    simp only [Option.map_some, Option.getD_some]; exact Nat.add_le_add_left this drop

/-- An hour's waiting is at most $24.00; a quarter hour, $6.00. -/
example : maxWaitingCents 3600 = 24_00 ∧ maxWaitingCents 900 = 6_00 := by decide

/-- The airport flat rate never exceeds the meter. -/
theorem airport_never_above_meter (f m : Nat) : airportCharge f m ≤ m := Nat.min_le_right f m

/-- A one-eleventh-mile downtown trip by day meters $3.72; read as a cap, the
$6.00 flat rate allows $6.00, read like the airport rates, $3.72. -/
theorem cbd_flat_above_meter :
    maxMetered (hms 12 0 0) 1 = some 372 ∧ cbdMaxCap 372 = 600 ∧ cbdMaxLesser 372 = 372 := by
  decide

/-- The two readings agree from a meter of $6.00 up. -/
theorem cbd_readings_agree_from_six (m : Nat) (h : 600 ≤ m) : cbdMaxCap m = cbdMaxLesser m := by
  simp only [cbdMaxCap, cbdMaxLesser, cbdFlat, dollars]; exact (Nat.min_eq_left h).symm

/-- § 46-31(a)(11): an average of $3.005 exceeds $3.00 and is in no row of the table. -/
theorem fuel_table_gap : 3000 < 3005 ∧ fuelSurchargeTable 3005 = none := by decide

/-- The gap recurs above $3.50 and $4.00. -/
theorem fuel_gap_recurs : fuelSurchargeTable 3505 = none ∧ fuelSurchargeTable 4005 = none := by
  decide

/-- On whole cents from $2.80 to $4.29 the table covers every price, and matches
the continuous reading. -/
theorem fuel_table_whole_cents :
    (List.range 150).all (fun c =>
      fuelSurchargeTable (2800 + 10 * c) == some (fuelSurchargeContinuous (2800 + 10 * c))) = true := by
  decide

/-- The rows the table prints: none at $3.00; 50 cents at $3.01 and $3.50; $1.00
at $3.51 and $4.00; $1.50 at $4.01. -/
example : fuelSurchargeTable 3000 = some 0 ∧ fuelSurchargeTable 3010 = some 50 ∧
    fuelSurchargeTable 3500 = some 50 ∧ fuelSurchargeTable 3510 = some 100 ∧
    fuelSurchargeTable 4000 = some 100 ∧ fuelSurchargeTable 4010 = some 150 := by decide

/-- 90 percent of the $3.72 drop is 334.8 cents, not a whole cent. -/
theorem senior_fare_fraction : seniorFareMills 372 = 3348 ∧ seniorFareMills 372 % 10 ≠ 0 := by
  decide

/-- 90 percent is a whole cent exactly when the fare is a whole multiple of ten cents. -/
theorem senior_whole_cent_iff (f : Nat) : seniorFareMills f % 10 = 0 ↔ f % 10 = 0 := by
  simp only [seniorFareMills]; omega

/-- A 65-year-old with a 40-year-old friend loses the discount; with a 12-year-old
grandchild or a 70-year-old spouse keeps it. -/
example : seniorDiscountApplies ⟨65, true, [40], false, true⟩ = false := by decide
example : seniorDiscountApplies ⟨65, true, [12, 70], false, true⟩ = true := by decide
example : seniorDiscountApplies ⟨59, true, [], false, true⟩ = false := by decide

/-- A $10 reservation fee needs at least $100 of trip charges, tip included. -/
example : reservationFeeOk true true 10_00 100_00 = true ∧
    reservationFeeOk true true 10_00 99_99 = false ∧
    reservationFeeOk true false 1 100_00 = false := by decide

/-- § 46-20: a 2010 model may run on 31 March 2025 and not on 1 April 2025; on
the stricter reading, not on 31 March either. -/
theorem fifteen_year_boundary :
    tooOld 2010 (date 2025 3 31) = false ∧ tooOld 2010 (date 2025 4 1) = true ∧
    tooOldStrict 2010 (date 2025 3 31) = true := by decide

/-- The two day-counting readings of § 46-20 differ on one day only, March 31.
(The whole-years reading, `tooOldWholeYears`, would allow almost a year more.) -/
theorem age_readings_differ_one_day (y : Nat) (d : Day)
    (h : tooOld y d ≠ tooOldStrict y d) : d.n = (date (y + 15) 3 31).n := by
  simp only [tooOld, tooOldStrict] at h
  by_cases h1 : (date (y + 15) 3 31).n < d.n <;>
    by_cases h2 : (date (y + 15) 3 31).n ≤ d.n <;> simp [h1, h2] at h <;> omega

/-- On the whole-years reading a 2010 model could still run on 1 April 2025. -/
example : tooOldWholeYears 2010 (date 2025 4 1) = false ∧
    tooOldWholeYears 2010 (date 2026 3 31) = true := by decide

/-- § 46-19: a license issued 4 September 2019 needs no training; 5 September does. -/
example : trainingRequired (date 2019 9 4) = false ∧ trainingRequired (date 2019 9 5) = true := by
  decide

/-- § 46-30(a): a trainee with a license who last drove 30 days before the charge,
with a sign shown, is a defense if the only passenger; 29 days is not, and with a
fare also aboard there is none. -/
example : meterOffense true false (trainingDefense true true 0 30 true) = false ∧
    meterOffense true false (trainingDefense true true 1 30 true) = true ∧
    meterOffense true false (trainingDefense false true 0 30 true) = true := by decide

/-- § 46-114: six miles where five would do, even on request. -/
example : routeOffense 6 5 = true ∧ routeOffense 5 5 = false := by decide

/-- § 46-31(d): a written contract with a state agency, filed beforehand, may
charge $10.00 for a one-mile day trip; unfiled, the $6.42 maximum stands. -/
example : maxFare ⟨.stateUnit, true, true, true⟩ 10_00 (hms 12 0 0) 11 = some 10_00 ∧
    maxFare ⟨.stateUnit, true, true, false⟩ 10_00 (hms 12 0 0) 11 = some 642 ∧
    maxFare ⟨.other, true, true, true⟩ 10_00 (hms 12 0 0) 11 = some 642 := by decide

/-- §§ 46-26(b), 46-27(a): dropping a passenger in the terminal area outside a
designated zone is an offense; in the zone it is not. -/
example : airportLoadingOffense true true false = true ∧
    airportLoadingOffense true true true = false := by decide

/-- § 46-62(b): a cab driving home empty has a defense; a cab serving a fare
picked up in the city without a permit does not. -/
example : noPermitOffense false false false = false ∧ noPermitOffense false true false = true := by
  decide

/-- § 46-67(b): ten business days after lapse the permit is suspended; on the
eleventh it is gone. -/
example : afterLapse (some 10) = .suspended ∧ afterLapse (some 11) = .terminated := by decide

/-- § 46-68 against § 46-70: a permit issued in February is charged for 11 months
and lasts 2; one issued in November is charged for 2 and lasts 5. -/
theorem proration_mismatch :
    proratedMonths 2 = 11 ∧ termMonths 2 = 2 ∧ proratedMonths 11 = 2 ∧ termMonths 11 = 5 := by
  decide

/-- The two counts never agree: from April on the term is three months longer
than the months charged, and from January to March nine months shorter. -/
theorem proration_never_matches (m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) :
    proratedMonths m ≠ termMonths m := by
  simp only [proratedMonths, termMonths]; split <;> omega

/-- § 46-72(d): a $100,000 permit sale pays a $5,000 transfer fee. -/
example : transferFee 100_000_00 = 5_000_00 := by decide

/-- § 46-66 and § 46-72 together: whether a permit applied for in 2020 can be
transferred depends on whether "this ordinance" took effect in 2014 (Ord.
2014-754) or 2021 (Ord. 2021-804). -/
theorem transfer_turns_on_effective_date :
    transferable (date 2014 8 6) (date 2020 1 1) = false ∧
    transferable (date 2021 9 15) (date 2020 1 1) = true := by decide

/-- § 46-113: twelve on, twelve off, twice over, is lawful; twelve on, eleven
off, then one more, breaks the rule. -/
theorem hours_examples :
    hoursOk (List.replicate 12 true ++ List.replicate 12 false ++
             List.replicate 12 true ++ List.replicate 12 false) = true ∧
    hoursOk (List.replicate 12 true ++ List.replicate 11 false ++ [true]) = false := by decide

/-- § 46-116(b): the duty to stop where asked never excuses the § 46-115 curb
rule: stopping where asked but away from the curb is still an offense. -/
theorem discharge_still_at_curb :
    dischargeOffense false false false false = false ∧ curbOffense true false = true := by decide

/-- § 46-61: an employee is not a principal; a proprietor's spouse is. -/
example : Role.employee.principal = false ∧ Role.proprietorSpouse.principal = true := by decide

/-- § 46-32(e): with a module authorized, the cards may be left off; the license may not. -/
example : postingOk true false false false false true = true ∧
    postingOk false true true true true true = false := by decide

/-- § 46-26(c): loading at the curb outside a line is no offense. -/
example : iahStandingOffense false false true = false ∧ iahStandingOffense false false false = true := by
  decide

/-- A $5 airport fee split three ways: $1.66 each, rounded down. -/
example : airportFeeShare 5_00 3 = 166 := by decide

/-- § 46-35: presented on day 180 is in time; 181 is not. -/
example : placedInTime 0 180 = true ∧ placedInTime 0 181 = false := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def tripGap : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 46-16, 46-31(a): is a taxicab trip starting between 8:00 p.m. \
    and 8:01 p.m., or between 5:59 a.m. and 6:00 a.m., a daytime or a nighttime trip?"
  assumed := "Neither, read to the second (`neither_day_nor_night`); no metered maximum is set."

def cbdLesser : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 46-31(a)(9): may a downtown trip that meters less than \
    $6.00 be charged the $6.00 flat rate?"
  assumed := "Both readings are modelled (`cbdMaxCap`, `cbdMaxLesser`)."

def thisOrdinance : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code §§ 46-35, 46-66: which ordinance is 'this ordinance' whose \
    effective date bars transfer of permits?"
  assumed := "Left as a parameter (`transferable`)."

def requestedRoute : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 46-114: does a licensee offend by taking a longer route that \
    the passenger asked for?"
  assumed := "Yes: the section states no such exception (`routeOffense`)."

def ageBoundary : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 46-20: may a taxicab run on the March 31 on which it is \
    'considered to be 15 years old'?"
  assumed := "Both day-readings are modelled (`tooOld`, `tooOldStrict`); a reading \
    in whole years (`tooOldWholeYears`, barred only at 16) is recorded, not adopted."

theorem tripGap_settled : Settled tripGap := sorry
theorem cbdLesser_settled : Settled cbdLesser := sorry
theorem thisOrdinance_settled : Settled thisOrdinance := sorry
theorem ageBoundary_settled : Settled ageBoundary := sorry
theorem requestedRoute_settled : Settled requestedRoute := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch46Taxicabs
