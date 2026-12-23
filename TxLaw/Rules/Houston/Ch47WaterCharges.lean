import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Article II: city water service charges

Written from the printed code (Supplement No. 92), Article II (§§ 47-61 to
47-120), in three passes:

1. **Types** – a month's usage, a bill, a meter, a customer class.
2. **The text, clause by clause** – the conservation rate and the formulas of
   § 47-61 (per-unit gross quantity, contract treated water, EBS), the GRP
   charge (§ 47-62), minimum charges and umbrella accounts (§§ 47-63, 47-71),
   billing errors and their look-back windows (§ 47-65), late charges and
   termination (§§ 47-69, 47-70), disputes (§§ 47-70.1, 47-75.2), meter tests
   (§ 47-73), leak and large-bill adjustments (§§ 47-74, 47-74.1, 47-75),
   untreated water (§§ 47-84 to 47-90) and city departments as customers
   (§ 47-101).
3. **Statements and proofs.**

The rates themselves are in the city fee schedule, not in the Code; they are
inputs here. Money is in cents, water in gallons (or thousands of gallons
where the text counts so), time in days.

What the text leaves open, each stated as a theorem:

* **Leak repairs on day 30.** § 47-74(b)(1) gives the full adjustment if the
  leak is repaired "within 30 days", (b)(2) a quarter-rate charge if repaired
  "between 30 and 60 days", (b)(3) half rate "after 60 days". A repair on day
  30 falls in both (1) and (2) (`day_30_in_two_tiers`); one on day 60 is in
  (2) only. Read in the customer's favour (the section is a remedial
  adjustment), (1) governs; the text itself does not say.
* **The conservation-rate cliff.** § 47-61(a): a single-family customer using
  "more than 3,000 gallons" is "charged at the incremental rate for all their
  water usage". With any conservation rate below the incremental rate, using
  one more gallon past 3,000 raises the bill by more than that gallon's price
  (`conservation_cliff`).
* **A bill measured against usage.** § 47-75(a) lets a customer seek an
  adjustment when "a water bill ... is greater than 200 percent of the average
  usage" – dollars against gallons. Read as usage against usage, or bill against
  average bill, the two can disagree when rates change (`two_hundred_percent_readings`).
* **A cross-reference with a dot.** § 47-63(e) allows "a fine as described
  under Section 47.7"; there is no § 47.7, and read as § 47-7 it is the
  tampering fine of up to $500 (`lock_tamper_ref`). A typographical slip whose
  meaning is plain.
* **A state citation outside the corpus.** § 47-88 authorizes long-term
  contracts "pursuant to the provisions of section 402.021 of the Texas Local
  Government Code"; that section is not in this project's statutes
  (`long_term_contract_cite_missing`), but neither is any of LG chapter 402
  (`lg_chapter_402_absent`), so this is a gap in the corpus, not evidence that
  the ordinance's citation is wrong. Not counted as a finding about the text.
* **Residential look-back is lopsided.** § 47-65: an error in the customer's
  favour reaches back two years, one in the city's favour three months; a
  non-residential customer two years both ways (`lookback_asymmetry`).
* **"Untreated" in the treated-water formula.** § 47-61(f)(3), on contract
  treated water, says "The contract rate for all water supplied under an
  untreated water supply contract is as stated in the city fee schedule"; read
  in context it means treated (recorded as `CaseLaw.untreatedInTreated`).
* § 47-75.1 (exceptional circumstances adjustment) is printed inside § 47-75
  without its own heading, so it has no label in the parsed code; it is
  written out here under § 47-75.

Choices, each marked "**A choice:**" where made: "within N days" includes
day N; "more than" is strict.

Not modelled: definitions not used in a rule, EBS installation and conveyance
(§ 47-61(e)(3)), hearing procedure beyond its deadlines, the GRP program's
administration (§ 47-62(d)–(f)), disinfection rates (§ 47-77), the information
a delinquent customer must give (§ 47-78), sale to the state (§ 47-102). A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47WaterCharges

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Article II names: the Penal Code chapter on false
statements (ch. 37) runs through §§ 47-74, 47-74.1, 47-75, cited by its first
section; and the municipal ordinance-enforcement authority. -/
def cites : List (Code × String) := [(.PE, "37.02"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["47-61", "47-62", "47-63", "47-64", "47-65", "47-67", "47-68", "47-69", "47-70",
   "47-70.1", "47-70.2", "47-71", "47-72", "47-73", "47-74", "47-74.1", "47-75",
   "47-75.2", "47-76", "47-79", "47-84", "47-85", "47-86", "47-87", "47-88", "47-89",
   "47-90", "47-101"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Rates and formulas: §§ 47-61 to 47-64 -/

/-- § 47-61(a), (b) "Conservation rate means the reduced volume rate charged to
single-family residential users for water usage of 3,000 gallons or less in a
month"; above that, "charged at the incremental rate for all their water
usage". Rates in cents per 1,000 gallons; usage in gallons. The volume charge
only (the defined charge and TCEQ fee are added separately). -/
def volumeCharge (conservationRate incrementalRate : Cents) (gallons : Nat) : Cents :=
  if gallons ≤ 3_000 then conservationRate * gallons / 1_000
  else incrementalRate * gallons / 1_000

/-- § 47-61(b) "Per unit gross quantity per meter = W / U", where "a unit ...
served by x meters ... shall be counted only as 1/x unit". Units are counted
in sixtieths, so 1/x is exact for x up to 6. `servedBy` lists, for each unit
on this meter, how many meters serve it. -/
def unitsOnMeter60 (servedBy : List Nat) : Nat := (servedBy.map fun x => 60 / x).foldl (· + ·) 0

/-- "In no event shall the sum of units used ... exceed the actual number of
units located at the multifamily residential establishment." -/
def unitsWithinActual (perMeter60 : List Nat) (actualUnits : Nat) : Bool :=
  perMeter60.foldl (· + ·) 0 ≤ 60 * actualUnits

/-- § 47-61(f)(3): "P×R plus (P-M) × F", P in thousands of gallons, but "if the
minimum monthly amount ... is greater than P, P shall equal M". -/
def contractCharge (delivered minimum : Nat) (rate factor : Cents) : Cents :=
  let p := max delivered minimum
  p * rate + (p - minimum) * factor

/-- § 47-61(f)(1)b., (2)b.: a commercial customer qualifies for contract treated
water with "at least 150,000,000 gallons per month". -/
def contractMinimumGallons : Nat := 150_000_000

/-- § 47-61(e)(5): "The emergency shall be deemed to have ceased when the EBS
customer so notifies the director or when 30 days have elapsed", whichever
first. Days the connection stays open without an extension. -/
def ebsOpenDays (customerEndsOnDay : Option Nat) : Nat :=
  match customerEndsOnDay with
  | some d => min d 30
  | none => 30

/-- § 47-61(g): "The initial rebate is set at $0.50". -/
def paperlessRebate : Cents := 50

/-- § 47-62(b): "R × P × Q", where P is the GRP reduction percentage "required
... under the subsidence district regulatory plan, or the percentage required
under the GRP agreement, whichever percentage is the greater". Rate in cents
per 1,000 gallons, Q in thousands of gallons, percent whole. -/
def grpCharge (rate : Cents) (planPct agreementPct qThousands : Nat) : Cents :=
  rate * max planPct agreementPct * qThousands / 100

/-- § 47-63(a): with several meters, "the total charge ... shall be computed as
if each were connected to separate premises, except a multifamily residential
customer that has established an umbrella account shall pay the minimum
monthly charge based on the size of its largest meter only". -/
def minimumCharges (minFor : Nat → Cents) (meterSizes : List Nat) (umbrella : Bool) : Cents :=
  if umbrella then minFor (meterSizes.foldl max 0)
  else (meterSizes.map minFor).foldl (· + ·) 0

/-- § 47-63(c)–(e): with a meter lock, "the defined charge ... shall be
suspended". Tampering with no usage: the lock fee again, "no other penalty";
tampering with usage: "a fine as described under Section 47.7 may be
assessed", the defined charges reassessed back to the lock, and no new lock. -/
inductive LockOutcome where
  | suspended
  | refeeOnly
  | fineAndReassess
  deriving DecidableEq, Repr

def lockOutcome (tampered registeredUsage : Bool) : LockOutcome :=
  if !tampered then .suspended
  else if registeredUsage then .fineAndReassess else .refeeOnly

/-- The section § 47-63(e) names, as printed. -/
def lockTamperRef : String := "47.7"

/-- § 47-64(b): "The charge for a fire line with a city approved backflow
prevention device with a bypass meter will be the same as for unmetered fire
lines." The fee by line diameter is from the fee schedule. -/
def fireLineCharge (unmeteredFee : Nat → Cents) (diameter : Nat) (_backflowWithBypass : Bool) :
    Cents := unmeteredFee diameter

/-! ## 2. Billing errors, deposits, late charges, termination: §§ 47-65 to 47-70.2 -/

/-- § 47-65: the customer class for billing-error look-back. -/
inductive Klass where
  | residential
  | nonResidential
  deriving DecidableEq, Repr

/-- § 47-65: how many days back an error may be corrected. Residential: "up to
two years" for a credit, "up to three months" when the customer would owe.
Non-residential: "more than two years prior" may not be corrected. Fraud or
theft: "back to the date of the fraud or theft" (`none`: no limit).
**A choice:** a year is 365 days, three months 90. -/
-- unlike Common.plusMonths / plusYears (§ 1-2 calendar months and years), fixed day counts.
def lookbackDays (k : Klass) (customerOwes fraud : Bool) : Option Nat :=
  if fraud && customerOwes then none
  else match k with
    | .residential => some (if customerOwes then 90 else 730)
    | .nonResidential => some 730

/-- § 47-65: an overcharge "more than six times the customer's average bill" is
refunded on request; otherwise credited, unless "extreme economic hardship". -/
def overchargeRefunded (overcharge avgBill : Cents) (requested hardship : Bool) : Bool :=
  (6 * avgBill < overcharge && requested) || hardship

/-- § 47-67: the change-of-customer fee "shall be added to the first bill sent
to the new customer". -/
def firstBill (usageCharges changeFee : Cents) : Cents := usageCharges + changeFee

/-- § 47-68(c): "If a deposit is required, water service will not be commenced
until the applicant has made the required deposit". (f): on discontinuance the
customer gets "the deposit or the remaining portion thereof after all charges
due the city ... have been deducted". -/
def serviceMayStart (depositRequired depositMade : Bool) : Bool := !depositRequired || depositMade

def depositRefund (deposit owed : Cents) : Cents := deposit - owed

/-- § 47-69(b): who is exempt from late charges. -/
structure Payer where
  governmental : Bool
  contractAllowsLateFee : Bool
  exemptSenior : Bool
  disabled : Bool
  disabledVeteran : Bool
  deriving DecidableEq, Repr

def lateExempt (p : Payer) : Bool :=
  (p.governmental && !p.contractAllowsLateFee) || p.exemptSenior || p.disabled || p.disabledVeteran

/-- § 47-69(a): "ten percent of the past due amount as a charge for late
payment", unless a hearing was requested, the payer is exempt, or a check on
a frozen institution was made good "within 30 days" of notice. -/
def lateCharge (p : Payer) (pastDue : Cents) (hearingRequested : Bool)
    (frozenCheckPaidWithin : Option Nat) : Cents :=
  if hearingRequested || lateExempt p then 0
  else match frozenCheckPaidWithin with
    | some d => if d ≤ 30 then 0 else pastDue / 10
    | none => pastDue / 10

/-- § 47-70(b): "at the end of the ten-day period following notice ... the water
shall be immediately turned off". -/
def mayTurnOff (daysSinceNotice : Nat) (challenged : Bool) : Bool :=
  !challenged && 10 ≤ daysSinceNotice

/-- § 47-70(e): penalties for unauthorized restoration, by occurrence (from 1):
"(1) No penalty for first occurrence; (2) $75.00 for second occurrence; and
(3) $230.00 for third and subsequent occurrences." -/
def restorePenalty : Nat → Cents
  | 0 | 1 => 0
  | 2 => 75_00
  | _ => 230_00

/-- Total penalties over `n` occurrences. -/
def restorePenaltiesTotal : Nat → Cents
  | 0 => 0
  | n + 1 => restorePenaltiesTotal n + restorePenalty (n + 1)

/-- § 47-70.1(a): "90 days from the date of the first bill that is disputed to
request an administrative review or hearing"; (c) a hearing "within ten days
of ... notification of the administrative review outcome"; (d) notice of
counsel "at least ten business days prior to the hearing". -/
def reviewTimely (daysSinceFirstBill : Nat) : Bool := daysSinceFirstBill ≤ 90
def hearingTimely (daysSinceReviewOutcome : Nat) : Bool := daysSinceReviewOutcome ≤ 10
def counselNoticeTimely (businessDaysBefore : Nat) : Bool := 10 ≤ businessDaysBefore

/-- § 47-70.1(c)(1)–(10): matters for which "the department shall not provide
hearings". -/
inductive NoHearing where
  | deferredPay | waterFund | inabilityToPay | rateSchedule | depositAmount
  | latePenalties | inconsistentRequests | adminFees | notCustomer | paymentPlanExtension
  deriving DecidableEq, Repr

/-- § 47-70.1(e): a hearing request suspends termination unless service was
already terminated, the account was closed or moved, undisputed charges are
unpaid, or meter readings were prevented "within the last 60 days". -/
def terminationSuspended (alreadyTerminated closedOrMoved undisputedUnpaid : Bool)
    (daysSinceReadingPrevented : Option Nat) : Bool :=
  !(alreadyTerminated || closedOrMoved || undisputedUnpaid ||
    match daysSinceReadingPrevented with
    | some d => d ≤ 60
    | none => false)

/-- § 47-70.2(a): a payment that exceeds the amount due "by the exact sum of
$1.00" with the box checked is a $1.00 gift to the W.A.T.E.R. Fund. -/
def waterFundGift (paid due : Cents) (boxChecked : Bool) : Cents :=
  if boxChecked && paid == due + 1_00 then 1_00 else 0

/-- § 47-70.2(b): a W.A.T.E.R. credit is split "in the same proportion, which the
water and sanitary sewer charges bear to the customer's total bill". The
water share, in cents (rounded down). -/
def waterShare (credit waterCharge total : Cents) : Cents := credit * waterCharge / total

/-! ## 3. Umbrella accounts, meters, tests: §§ 47-71 to 47-73 -/

/-- § 47-71(c)–(d): an umbrella account. -/
structure UmbrellaApp where
  contiguous : Bool
  sameOwner : Bool
  applied : Bool
  /-- (d)(1)–(4): submeters, water-only meters, wastewater-only meters, single-unit meters -/
  includesExcludedMeter : Bool
  deriving DecidableEq, Repr

def umbrellaGranted (u : UmbrellaApp) : Bool :=
  u.contiguous && u.sameOwner && u.applied && !u.includesExcludedMeter

/-- § 47-71(g): "An umbrella account that is delinquent may not be terminated
by owner election"; a transfer of ownership ends it regardless. -/
def umbrellaEnds (transfer ownerElects delinquent : Bool) : Bool :=
  transfer || (ownerElects && !delinquent)

/-- § 47-72: "Any scaling or reduction of a water bill ... is unlawful ...
unless such reduction is made in accordance with specific provisions"; the
employee "shall be personally responsible for the reduction". -/
def employeeOwes (reduction : Cents) (authorized : Bool) : Cents :=
  if authorized then 0 else reduction

/-- § 47-73(c): bills adjusted "for up to 24 months"; an adjustment in the
city's favour is "prorated over future billings equal to the number of past
billings for which the adjustment was accrued". Monthly installment,
rounded up. -/
def adjustmentMonths (requested : Nat) : Nat := min requested 24
def proratedInstallment (amount : Cents) (pastBillings : Nat) : Cents :=
  (amount + pastBillings - 1) / pastBillings

/-- § 47-73(d): a retest is charged if the meter is accurate and either within
the manufacturer's warranty or "tested ... within the previous 12 months". -/
def retestCharged (accurate inWarranty : Bool) (monthsSinceLastTest : Option Nat) : Bool :=
  accurate && (inWarranty || match monthsSinceLastTest with
    | some m => m ≤ 12
    | none => false)

/-! ## 4. Adjustments: §§ 47-74 to 47-75.2 -/

/-- § 47-74(b): the tiers by days from the first bill showing the leak to the
repair. Several may apply. -/
inductive LeakTier where
  /-- (1) "within 30 days": average usage at full rate, no excess charged -/
  | full
  /-- (2) "between 30 and 60 days": excess at one-fourth rate -/
  | quarter
  /-- (3) "after 60 days": excess at one-half rate -/
  | half
  deriving DecidableEq, Repr

/-- **A choice:** "within 30" and "between 30 and 60" both include their ends;
"after 60" excludes 60. -/
def leakTiers (days : Nat) : List LeakTier :=
  (if days ≤ 30 then [.full] else []) ++
  (if 30 ≤ days ∧ days ≤ 60 then [.quarter] else []) ++
  (if 60 < days then [.half] else [])

/-- § 47-74(b): the adjusted bill, rate in cents per 1,000 gallons, usage in
thousands. (5) a city-caused leak is billed as tier (1). -/
def leakBill (t : LeakTier) (rate : Cents) (avg excess : Nat) : Cents :=
  match t with
  | .full => rate * avg
  | .quarter => rate * avg + rate * excess / 4
  | .half => rate * avg + rate * excess / 2

/-- § 47-74(a): "within six months of the repair", and for "a period not to
exceed three consecutive months". **A choice:** six months is 182 days. -/
def leakApplicationTimely (daysSinceRepair monthsCovered : Nat) : Bool :=
  daysSinceRepair ≤ 182 && monthsCovered ≤ 3

/-- §§ 47-74(c), 47-75(c): an adjustment "no more than six times the ...
average bill" is credited; "more than six times" is refunded on request; and
any is refunded on "extreme economic hardship". -/
def adjustmentRefunded (adj avgBill : Cents) (requested hardship : Bool) : Bool :=
  (6 * avgBill < adj && requested) || hardship

/-- § 47-74.1(b), (d): the leak balance remaining is cut to $1,000 when "greater
than $1,000.00", or for an eligible elderly customer to $100 when "greater
than $100.00". -/
def lbrAdjusted (lbr : Cents) (elderly : Bool) : Cents :=
  if elderly then min lbr 100_00 else min lbr 1_000_00

/-- § 47-74.1(c)(5), (6), (i): applied "within 30 days" after the adjustment
appeared on the bill, and no LBR adjustment "during the past 12-month period". -/
def lbrEligible (daysSinceAdjustmentBill : Nat) (monthsSinceLastLbr : Option Nat) : Bool :=
  daysSinceAdjustmentBill ≤ 30 && match monthsSinceLastLbr with
    | some m => 12 ≤ m
    | none => true

/-- § 47-75(a): "a water bill ... that is greater than 200 percent of the
average usage". Read as usage against average usage. -/
def largeByUsage (usage avgUsage : Nat) : Bool := 2 * avgUsage < usage

/-- Read as the bill against the average bill. -/
def largeByBill (bill avgBill : Cents) : Bool := 2 * avgBill < bill

/-- § 47-75(b): the bill is recomputed "using as the gross quantity 125 percent
of the average monthly gross quantity". -/
def recomputedQuantity (avgGallons : Nat) : Nat := avgGallons * 125 / 100

/-- § 47-75(a): "within six months of receipt" and "only one such monthly bill
out of any 12 consecutive monthly bills". -/
def largeBillEligible (daysSinceBill : Nat) (monthsSincePrior : Option Nat) : Bool :=
  daysSinceBill ≤ 182 && match monthsSincePrior with
    | some m => 12 ≤ m
    | none => true

/-- § 47-75.1(a)–(b), printed in § 47-75: "any billed amount in excess of two
times the average monthly bill ... may be reduced by up to $10,000.00", "no
more than one ... in a 24 month period". The most the bill may come down. -/
def exceptionalReduction (bill avgBill : Cents) (monthsSincePrior : Option Nat) : Cents :=
  let ok := match monthsSincePrior with
    | some m => 24 ≤ m
    | none => true
  if ok && 2 * avgBill < bill then min (bill - 2 * avgBill) 10_000_00 else 0

/-- § 47-75.2(a), (c): three members, three-year terms; review requested "Not
later than ten days following the decision of the hearing officer"; the board
"may not make any adjustment greater than allowed". -/
def boardMembers : Nat := 3
def boardTermYears : Nat := 3
def boardReviewTimely (days : Nat) : Bool := days ≤ 10
def boardAdjustment (ordered allowed : Cents) : Cents := min ordered allowed

/-- § 47-76: the field-collection charge "shall be added to the amount of such
bill" when paid to a city representative in the field. -/
def billWithFieldCollection (bill charge : Cents) (paidInField : Bool) : Cents :=
  if paidInField then bill + charge else bill

/-- § 47-79: "Each such request shall include payment ... of the copying fees". -/
def billingSummaryRequestComplete (feeDue paid : Cents) : Bool := feeDue ≤ paid

/-! ## 5. Untreated water and city use: §§ 47-84 to 47-101 -/

/-- § 47-84(d): without a contract "nor shall there be any minimum monthly
quantity". The monthly charge at the standard rate (cents per 1,000 gallons). -/
def noContractCharge (rate : Cents) (thousands : Nat) : Cents := rate * thousands

/-- § 47-85: the buyer agrees to buy "at least ninety percent of all its
untreated water requirements from the city". -/
def ninetyPercentMet (fromCity total : Nat) : Bool := 9 * total ≤ 10 * fromCity

/-- § 47-85: "a surcharge equal to five percent of the otherwise applicable
cost for the portion of the water delivered ... which exceeds the contract
quantity whenever the amount actually delivered exceeds the contract quantity
by ten percent or more". Cost in cents, rate per 1,000 gallons. -/
def untreatedCost (rate : Cents) (contractQty delivered : Nat) : Cents :=
  let base := rate * delivered
  if 11 * contractQty ≤ 10 * delivered then base + rate * (delivered - contractQty) * 5 / 100
  else base

/-- § 47-86(b): minimum-take relief "not to exceed 14 days in any calendar year",
applied for "at least 30 days prior". -/
def ceaseReliefOk (days daysNotice : Nat) : Bool := days ≤ 14 && 30 ≤ daysNotice

/-- § 47-86(b): the minimum payment relieved "prorata", for `days` of a
`monthDays` month. -/
def ceaseRelief (minimumPayment : Cents) (days monthDays : Nat) : Cents :=
  minimumPayment * days / monthDays

/-- §§ 47-87, 47-89(e): unpaid amounts bear "interest ... at the rate of ten
percent per annum". Simple interest over `days`, in cents. -/
def lateInterest (amount : Cents) (days : Nat) : Cents := amount * 10 * days / (100 * 365)

/-- § 47-87: the statement is rendered "on or before the tenth day of each month". -/
def statementTimely (dayOfMonth : Nat) : Bool := dayOfMonth ≤ 10

/-- § 47-88 cites "section 402.021 of the Texas Local Government Code". -/
def longTermContractCite : List (Code × String) := [(.LG, "402.021")]

/-- § 47-89(c)(1)b.: applications "on or before April 1"; (d)(3) a meter
"inaccurately measuring the water by two percent or more" must be fixed;
(e) rice payment "before November 1", additional waterings "before December 1". -/
def april1 (year : Nat) : Day := date year 4 1
def november1 (year : Nat) : Day := date year 11 1
def december1 (year : Nat) : Day := date year 12 1

def agApplicationTimely (year : Nat) (filed : Day) : Bool := filed ≤ april1 year

/-- Meter error in tenths of a percent. -/
def agMeterMustBeFixed (errorTenthsPct : Nat) : Bool := 20 ≤ errorTenthsPct

/-- § 47-89(c)(2): an agricultural application is approved if there is an
anticipated surplus, satisfactory facilities, no arrears, and compliance. -/
def agApproved (surplus facilitiesOk inArrears complies : Bool) : Bool :=
  surplus && facilitiesOk && !inArrears && complies

/-- § 47-90: SE plant participants pay "the current operations and maintenance
rate ... or the latest price charged for certificates by the ... District,
whichever rate is higher". -/
def certificatePrice (seParticipant : Bool) (omRate districtPrice contractBase : Cents) : Cents :=
  if seParticipant then max omRate districtPrice else contractBase

/-- § 47-101(a): a city department is a customer for a meter serving areas
"used primarily for ... activities for which fees ... are paid" and "under the
control of" an enterprise operation. -/
def cityDeptIsCustomer (feeActivities enterprise : Bool) : Bool := feeActivities && enterprise

/-! ## 6. Statements and proofs -/

/-- A repair on day 30 falls in two § 47-74 tiers; on day 60 in one; on day 61
in the half-rate tier only. -/
theorem day_30_in_two_tiers :
    leakTiers 30 = [.full, .quarter] ∧ leakTiers 60 = [.quarter] ∧ leakTiers 61 = [.half] := by
  decide

/-- Apart from day 30, the tiers never overlap and always cover the day. -/
theorem leak_tiers_one (d : Nat) (h : d ≠ 30) : (leakTiers d).length = 1 := by
  simp only [leakTiers]
  by_cases h1 : d ≤ 30 <;> by_cases h2 : 30 ≤ d ∧ d ≤ 60 <;> by_cases h3 : 60 < d <;>
    simp [h1, h2, h3] <;> omega

/-- The tiers rise with delay: for the same usage, full ≤ quarter ≤ half. -/
theorem leak_tiers_ordered (r : Cents) (a e : Nat) :
    leakBill .full r a e ≤ leakBill .quarter r a e ∧ leakBill .quarter r a e ≤ leakBill .half r a e := by
  simp only [leakBill]
  have key : ∀ x y : Nat, x ≤ x + y / 4 ∧ x + y / 4 ≤ x + y / 2 := by intro x y; omega
  exact key (r * a) (r * e)

/-- The conservation cliff: with conservation rate $4 and incremental $5 per
1,000 gallons, 3,000 gallons cost $12 and 3,001 gallons $15.005 (rounded
down to $15.00) – $3 for one gallon. -/
theorem conservation_cliff :
    volumeCharge 400 500 3_000 = 1_200 ∧ volumeCharge 400 500 3_001 = 1_500 := by decide

/-- Whenever the conservation rate is lower, the step at 3,000 gallons is at
least 3 times the difference in rate. -/
theorem cliff_size (c i : Cents) (h : c < i) :
    volumeCharge c i 3_000 + 3 * (i - c) ≤ volumeCharge c i 3_001 := by
  have key : ∀ c i : Nat, c < i → c * 3_000 / 1_000 + 3 * (i - c) ≤ i * 3_001 / 1_000 := by
    intro c i h; omega
  exact key c i h

/-- A unit served by two meters counts as half a unit on each: two units on a
meter, one served by two meters, are 1.5 units (90 sixtieths). -/
example : unitsOnMeter60 [1, 2] = 90 := by decide

/-- Halves on both meters add back to the unit; the § 47-61 cap is met. -/
example : unitsWithinActual [unitsOnMeter60 [1, 2], unitsOnMeter60 [2]] 2 = true := by decide

/-- § 47-61(f)(3): below the minimum the customer pays the minimum at the rate
and nothing at the factor; above it, the factor applies to the excess. -/
theorem contract_below_minimum (d m : Nat) (r f : Cents) (h : d ≤ m) :
    contractCharge d m r f = m * r := by
  simp only [contractCharge, Nat.max_eq_right h, Nat.sub_self, Nat.zero_mul, Nat.add_zero]

example : contractCharge 150_000 150_000 50 10 = 7_500_000 ∧
    contractCharge 160_000 150_000 50 10 = 8_100_000 := by decide

/-- The EBS connection never stays open past 30 days without an extension. -/
theorem ebs_at_most_30 (x : Option Nat) : ebsOpenDays x ≤ 30 := by
  cases x <;> simp [ebsOpenDays]; omega

/-- § 47-62: the greater percentage governs, so the GRP charge never falls when
the agreement asks for less than the plan. -/
example : grpCharge 300 30 20 1_000 = grpCharge 300 30 30 1_000 := by decide

/-- § 47-63: two 2-inch meters and a 4-inch under an umbrella pay only the
4-inch minimum. -/
example : minimumCharges (fun s => 10_00 * s) [2, 2, 4] true = 40_00 ∧
    minimumCharges (fun s => 10_00 * s) [2, 2, 4] false = 80_00 := by decide

/-- § 47-63(e) names "Section 47.7"; no section of Chapter 47 has that label,
and § 47-7 does. -/
theorem lock_tamper_ref :
    (TxLaw.Houston.Gen.c46.sections.any fun s => s.label == lockTamperRef) = false ∧
    (TxLaw.Houston.Gen.c46.sections.any fun s => s.label == "47-7") = true := by
  constructor <;> decide +kernel

/-- § 47-65: three months against two years, for a residential customer. -/
theorem lookback_asymmetry :
    lookbackDays .residential true false = some 90 ∧
    lookbackDays .residential false false = some 730 ∧
    lookbackDays .nonResidential true false = some 730 ∧
    lookbackDays .residential true true = none := by decide

/-- § 47-69: a $200 past-due bill draws $20; a disabled veteran pays none. -/
example : lateCharge ⟨false, false, false, false, false⟩ 200_00 false none = 20_00 ∧
    lateCharge ⟨false, false, false, false, true⟩ 200_00 false none = 0 := by decide

/-- A governmental customer pays late charges only if its contract says so. -/
example : lateCharge ⟨true, true, false, false, false⟩ 200_00 false none = 20_00 := by decide

/-- § 47-70(e): three unauthorized restorations cost $305 in penalties, and each
later one $230. -/
theorem restore_penalties : restorePenaltiesTotal 3 = 305_00 := by decide

theorem restore_later (n : Nat) (h : 3 ≤ n) :
    restorePenaltiesTotal (n + 1) = restorePenaltiesTotal n + 230_00 := by
  show restorePenaltiesTotal n + restorePenalty (n + 1) = _
  congr 1
  match n, h with
  | k + 3, _ => rfl

/-- § 47-70.1(e): preventing meter readings 61 days ago no longer blocks the
suspension; 60 days ago it does. -/
example : terminationSuspended false false false (some 61) = true ∧
    terminationSuspended false false false (some 60) = false := by decide

/-- § 47-70.2: exactly $1.00 over is a gift; $1.01 over is not. -/
example : waterFundGift 51_00 50_00 true = 1_00 ∧ waterFundGift 51_01 50_00 true = 0 := by decide

/-- § 47-71(g): a delinquent owner cannot elect out, but a sale still ends the
umbrella account. -/
example : umbrellaEnds false true true = false ∧ umbrellaEnds true false true = true := by decide

/-- § 47-73(c): a 24-month cap, and $100 owed over 3 past billings is $33.34 a
month (rounded up). -/
example : adjustmentMonths 30 = 24 ∧ proratedInstallment 100_00 3 = 33_34 := by decide

/-- § 47-74.1: an elderly customer's $2,000 balance goes to $100, another's to
$1,000; a balance at or under the threshold is unchanged. -/
example : lbrAdjusted 2_000_00 true = 100_00 ∧ lbrAdjusted 2_000_00 false = 1_000_00 ∧
    lbrAdjusted 900_00 false = 900_00 := by decide

/-- The LBR adjustment never raises a balance. -/
theorem lbr_never_raises (b : Cents) (e : Bool) : lbrAdjusted b e ≤ b := by
  cases e <;> exact Nat.min_le_left _ _

/-- § 47-75(a): the two readings of "200 percent of the average usage" part
ways after a rate rise: usage 1.5 times the average, billed at a doubled
rate, is a large bill by money but not by water. -/
theorem two_hundred_percent_readings :
    largeByUsage 15_000 10_000 = false ∧ largeByBill (2 * 15 * 500) (10 * 500) = true := by decide

/-- § 47-75(b): the recomputed quantity is 125% of average; for 8,000 gallons,
10,000. -/
example : recomputedQuantity 8_000 = 10_000 := by decide

/-- § 47-75.1: the reduction never exceeds $10,000, and none within 24 months
of the last. -/
theorem exceptional_capped (b a : Cents) (m : Option Nat) : exceptionalReduction b a m ≤ 10_000_00 := by
  simp only [exceptionalReduction]
  cases m <;> dsimp only <;> split
  all_goals first | exact Nat.min_le_right _ _ | exact Nat.zero_le _

example : exceptionalReduction 50_000_00 100_00 (some 23) = 0 := by decide

/-- § 47-75.2(c): the board's adjustment never exceeds what the section allows. -/
theorem board_capped (o a : Cents) : boardAdjustment o a ≤ a := Nat.min_le_right o a

/-- § 47-85: the surcharge cliff. A 1,000 contract quantity with 1,099
delivered pays no surcharge; 1,100 pays 5% on the 100 over. -/
theorem surcharge_cliff :
    untreatedCost 100 1_000 1_099 = 109_900 ∧ untreatedCost 100 1_000 1_100 = 110_500 := by decide

/-- § 47-85: 90 of 100 units from the city meets the 90% requirement; 89 does not. -/
example : ninetyPercentMet 90 100 = true ∧ ninetyPercentMet 89 100 = false := by decide

/-- § 47-86(b): 14 days of relief from a $3,000 minimum in a 30-day month is $1,400. -/
example : ceaseReliefOk 14 30 = true ∧ ceaseRelief 3_000_00 14 30 = 1_400_00 := by decide

/-- §§ 47-87, 47-89(e): $10,000 a year late is $1,000 in interest. -/
example : lateInterest 10_000_00 365 = 1_000_00 := by decide

/-- § 47-88's citation is not among this project's statutes. -/
theorem long_term_contract_cite_missing : citesExist longTermContractCite = false := by
  decide +kernel

/-- No section of LG chapter 402 is in the corpus at all: the missing citation
says nothing about whether § 47-88 cites correctly. -/
def lgChapter402InCorpus : Bool :=
  (corpus .LG).any fun ch => ch.sections.any fun s => s.label.startsWith "402."

#guard !lgChapter402InCorpus

theorem lg_chapter_402_absent : lgChapter402InCorpus = false := by decide +kernel

/-- § 47-89: 1.9% meter error is tolerated, 2.0% is not; April 1 is the last
filing day, in a common year and a leap year. -/
example : agMeterMustBeFixed 19 = false ∧ agMeterMustBeFixed 20 = true ∧
    agApplicationTimely 2026 (date 2026 4 1) = true ∧
    agApplicationTimely 2026 (date 2026 4 2) = false ∧
    agApplicationTimely 2028 (date 2028 4 1) = true ∧
    agApplicationTimely 2028 (date 2028 4 2) = false := by decide

/-- § 47-90: the higher of the two prices. -/
example : certificatePrice true 120 150 90 = 150 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def leakDay30 : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-74(b): is a leak repaired on the 30th day 'within 30 days' \
    (tier 1, no excess charge) or 'between 30 and 60 days' (tier 2, quarter rate)?"
  assumed := "Both tiers are returned (`leakTiers`); neither is taken as the law."

def billAgainstUsage : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-75(a): is 'a water bill ... greater than 200 percent of the \
    average usage' measured in gallons or in dollars?"
  assumed := "Both readings are modelled (`largeByUsage`, `largeByBill`)."

def untreatedInTreated : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-61(f)(3): does 'all water supplied under an untreated water \
    supply contract', in the subsection on contract treated water, mean treated water?"
  assumed := "Treated water: the formula `contractCharge` is applied to treated water contracts."

theorem leakDay30_settled : Settled leakDay30 := sorry
theorem billAgainstUsage_settled : Settled billAgainstUsage := sorry
theorem untreatedInTreated_settled : Settled untreatedInTreated := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47WaterCharges
