import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Articles III–IV: sewer service charges; development and utility extensions

Written from the printed code (Supplement No. 92), Article III (§§ 47-121 to
47-160) and Article IV (§§ 47-161 to 47-185), in three passes:

1. **Types** – a month's water and wastewater, a submeter, a developer contract.
2. **The text, clause by clause** – sewer charges and who pays them
   (§§ 47-122 to 47-133), submeter credits (§ 47-129), billing, adjustment,
   discontinuance and penalties (§§ 47-134 to 47-138), Lake Houston septic
   collection (§ 47-139), wholesale rates (§ 47-140), the industrial user
   charge (§§ 47-141 to 47-145); then cost sharing, developer contracts,
   permits and pro-rata reimbursement (§§ 47-162 to 47-171).
3. **Statements and proofs.**

Money is in cents; volumes in gallons or thousands of gallons as the text
counts them; concentrations in mg/L.

What the text leaves open, each stated as a theorem:

* **The industrial rate never drops below the uniform rate.** § 47-143's R is
  the strength formula "OR the rate per thousand gallons specified in section
  47-122(b)(2)b, whichever is greater" (`industrial_rate_floor`); so § 47-143(c)'s
  promise that a permittee "may reduce his user charge rate by obtaining
  greater removals" stops at that floor (`pretreatment_gain_stops_at_floor`).
* **The restore-fee cross-reference.** § 47-136: "The cost to restore water
  service after termination for nonpayment shall be the same as provided in
  sections 47-70(e) and 47-70(f)". The restoration fee is § 47-70(d); (e) is
  the penalty for *unauthorized* restoration, (f) extends those procedures to
  sewer. Read literally, a customer cut off for unpaid sewer charges pays the
  reclosing fee and escalating penalties ($0, $75, $230) rather than the
  restoration fee (`restore_reference_mismatch`). Read as meaning § 47-70(d),
  it pays the restoration fee.
* **A hearing that does not stop termination.** § 47-136 bars termination
  only if the customer follows § 47-70.1 "and a hearing official determines
  that the disputed charges are incorrect" (`sewer_dispute_needs_both`); the
  suspension while the hearing is pending comes from § 47-70.1(e), not here.
* **Extensions add up.** § 47-164(4)b.: an initial extension of three years
  and one more "for up to one more year", and "the total contract term
  extension shall not exceed four years" – consistent (`extensions_fit_cap`).
* **Two pro-rata ranges.** § 47-162 makes cost-sharing developers subject to
  pro-rata reimbursement "as provided in sections 47-162 through 47-170";
  § 47-164(7) says "47-168 through 47-170". Only §§ 47-168 to 47-170 say how
  (a reading note, not a conflict).

Choices, each marked "**A choice:**" where made: "within N days" includes N;
"$5,000.00 or more" includes $5,000.

Not modelled: definitions not used in a rule; the allocated unit cost method
(§ 47-142); the permit application's contents (§ 47-165(b)); the city's rights
over permittee main (§ 47-167). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47SewerCharges

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections Articles III–IV name: Local Government Code chapter 252
(competitive procurement), which § 47-164(3) requires for 70-percent
contracts, cited by its first section; and the ordinance-enforcement
authority behind the § 1-6 penalties of §§ 47-137, 47-138. -/
def cites : List (Code × String) := [(.LG, "252.021"), (.LG, "54.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["47-122", "47-123", "47-125", "47-126", "47-127", "47-128", "47-129", "47-131",
   "47-132", "47-133", "47-134", "47-135", "47-136", "47-137", "47-138", "47-139",
   "47-140", "47-141", "47-143", "47-144", "47-145",
   "47-162", "47-163", "47-164", "47-165", "47-166", "47-168", "47-169", "47-170", "47-171"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Article III: who pays and how much -/

/-- § 47-122(a)(2)b., (b)(1)b.: "the user's monthly water usage multiplied by
the wastewater volume rate ... for each 1,000 gallon increment". Rate in cents
per thousand, usage in thousands. -/
def sewerCharge (basic rate : Cents) (thousands : Nat) : Cents := basic + rate * thousands

/-- § 47-123(4)–(5): a commercial or industrial user without city water pays
"the cost of a single commercial equivalent unless" it requires more under the
§ 47-1002 table. -/
def equivalentsBilled (required : Nat) : Nat := max 1 required

/-- § 47-125: "no reduced rates or free sanitary sewer service shall be
furnished". The charge is never reduced below the rate. -/
def chargedAtRate (rateCharge billed : Cents) : Bool := rateCharge ≤ billed

/-- § 47-126 (by § 47-68(c)): sewer-only service waits for the deposit. -/
def sewerOnlyMayStart (depositRequired depositMade : Bool) : Bool := !depositRequired || depositMade

/-- § 47-127: metered sources by their readings, unmetered sources by the
city's estimate, "in addition". -/
def sewerBasis (meteredGallons estimatedUnmetered : Nat) : Nat := meteredGallons + estimatedUnmetered

/-- § 47-128: a private-supply meter must be accessible "during the hours from
4:00 a.m. to 5:00 p.m., Monday through Saturday". Day 0 = Sunday; hour 0–23
and the minutes past it. **A choice:** 5:00 p.m. itself included. -/
-- weekday numbered from Sunday = 0, unlike Core's Day.weekday (Monday = 0, Sunday = 6).
def meterAccessRequired (weekday hour : Nat) (minute : Nat := 0) : Bool :=
  weekday ≠ 0 && inWindow (hm 4 0) (hm 17 0) (hm hour minute)

/-- § 47-129: a submeter credit program account. -/
structure Submeter where
  singleFamily : Bool
  /-- (a) water "for the manufacture of a product or as cooling water" -/
  processOrCooling : Bool
  /-- (d) days from the date set to the reading -/
  readingDaysOff : Nat
  /-- (i) consecutive months with no readings -/
  missedMonths : Nat
  deriving DecidableEq, Repr

/-- § 47-129(a): eligibility. -/
def submeterEligible (s : Submeter) : Bool := !s.singleFamily && s.processOrCooling

/-- § 47-129(d): readings "within two days of the date specified". -/
def readingAccepted (s : Submeter) : Bool := s.readingDaysOff ≤ 2

/-- § 47-129(i): removal after failing to submit readings "for six consecutive
months or more". -/
def removedFromProgram (s : Submeter) : Bool := 6 ≤ s.missedMonths

/-- § 47-129(f): wastewater billed = city meter less the submeter; (d) less the
administrative processing fee from the credit. Gallons. -/
def billedWastewater (cityMeter submeter : Nat) : Nat := cityMeter - submeter

/-- § 47-129(e): when a submeter tests inaccurate and the start of the error is
unknown, the bill is adjusted "for a period extending back one-half of the
time elapsed since the date of the last test". Days. -/
def backAdjustDays (startKnown : Option Nat) (daysSinceLastTest : Nat) : Nat :=
  match startKnown with
  | some d => d
  | none => daysSinceLastTest / 2

/-- § 47-129(e): tests "at least once every twelve months", calendar months
(§ 1-2), from the last test. -/
def testOverdue (lastTest today : Day) : Bool := decide (plusMonths lastTest 12 < today)

/- The twelve months from 1 March 2027 are 366 days. -/
example : testOverdue (date 2027 3 1) (date 2028 3 1) = false ∧
    testOverdue (date 2027 3 1) (date 2028 3 2) = true := by decide

/-- § 47-129(h): out-of-range readings get "a 30-day period to make
corrections", with "a credit based on the credit for the same period of the
prior year, subject to prior year compliance"; after it, none "until submeter
readings fall within range compliance". In range, the credit is the one on the
current readings (§ 47-129(f)–(g)). -/
def creditDuringCorrection (daysSinceNotice priorYearCredit currentCredit : Nat)
    (inRange priorYearCompliant : Bool) : Nat :=
  if inRange then currentCredit
  else if daysSinceNotice ≤ 30 && priorYearCompliant then priorYearCredit else 0

/-- § 47-129(l): knowingly false information or an unnotified connection: an
offense, and removal "for a period of one year". -/
def submeterBarMonths : Nat := 12

/-- § 47-131(a): with several sources and only one discharging, only that one
is metered; without the meter, "the city's estimate of the total water usage,
irrespective of actual discharge". -/
def multiSourceBasis (meterInstalled : Bool) (dischargingSource totalEstimate : Nat) : Nat :=
  if meterInstalled then dischargingSource else totalEstimate

/-- § 47-132: the owner pays where the city does not supply all the water and
"individual water meters are not provided for each living unit". -/
def ownerPaysMultiUnit (cityAllWater eachUnitMetered : Bool) : Bool :=
  !cityAllWater && !eachUnitMetered

/-- § 47-133: "No deductions will be made for vacancies"; a unit removed "by
remodeling or abandonment" is relieved once the owner asks in writing. -/
def unitsCharged (units removedAndRecorded _vacant : Nat) : Nat := units - removedAndRecorded

/-- § 47-134(a): water customers are billed "concurrently with the monthly or
bimonthly water bills"; sewer-only dischargers who are not water customers get
"bimonthly bills ... for the charges incurred during the preceding two
months". Months per bill. -/
def monthsPerBill (waterCustomer waterBillBimonthly : Bool) : Nat :=
  if !waterCustomer || waterBillBimonthly then 2 else 1

example : monthsPerBill true true = 2 ∧ monthsPerBill true false = 1 ∧
    monthsPerBill false false = 2 := by decide

/-- § 47-135(b): "A single-family residential customer may apply" for a credit
for first filling a new pool "within six months of the day the pool passes the
city's final inspection", given when "(2) Based on the customer's meter
reading, the department determines that the customer has received city water
documented on the permit in addition to the customer's normal usage";
"proportional to the number of gallons required to fill the pool". § 1-2: a
month is "a calendar month" (`plusMonths`); the last day counts. -/
def poolCredit (inspected applied : Day) (singleFamily meterShowsFill : Bool)
    (rate poolThousands : Nat) : Nat :=
  if singleFamily && meterShowsFill && decide (inspected ≤ applied) &&
      decide (applied ≤ plusMonths inspected 6)
  then rate * poolThousands else 0

/-- § 47-135(b): six calendar months from 1 July run to 1 January, so 31
December, the 183rd day, is in time; from 1 February they end 1 August, so 2
August, the 182nd day, is late. A commercial customer, or a meter showing no
extra water, gets nothing. -/
example : poolCredit (date 2026 7 1) (date 2026 12 31) true true 500 15 = 7_500 ∧
    poolCredit (date 2026 2 1) (date 2026 8 2) true true 500 15 = 0 ∧
    poolCredit (date 2026 7 1) (date 2026 7 31) false true 500 15 = 0 ∧
    poolCredit (date 2026 7 1) (date 2026 7 31) true false 500 15 = 0 := by decide +kernel

/-- § 47-136: termination for disputed sewer charges is barred only if the
customer "follows procedures prescribed in section 47-70.1" and "a hearing
official determines that the disputed charges are incorrect". -/
def sewerTerminationBarred (followedProcedure foundIncorrect : Bool) : Bool :=
  followedProcedure && foundIncorrect

/-- What § 47-136 sends a reconnected sewer customer to, read literally: § 47-70(e),
the reclosing fee plus a penalty by occurrence ($0, $75, $230). -/
def literalRestorePenalty : Nat → Cents
  | 0 | 1 => 0
  | 2 => 75_00
  | _ => 230_00

/-- § 47-139(a): the "Lake Houston vicinity" is the lake and land "within 200
feet of the lakeshore or within the watershed". -/
def lakeHoustonVicinity (feetFromShore : Nat) (inWatershed : Bool) : Bool :=
  feetFromShore ≤ 200 || inWatershed

/-- § 47-139(b): one fee "for each collection and disposal of up to 500
gallons"; the number of fees for a load. -/
def collectionsFor (gallons : Nat) : Nat := (gallons + 499) / 500

/-- § 47-140(b)–(c): unmetered wholesale quantity "0.250 × A × B" thousand
gallons: A days in the month, B residential equivalent units. In gallons:
250 per unit per day. -/
def wholesaleGallons (days units : Nat) : Nat := 250 * days * units

/-- § 47-140(b), (c): the capital-contribution rates need all three conditions. -/
def capitalRateEligible (discharges purchasedCapacity contracted : Bool) : Bool :=
  discharges && purchasedCapacity && contracted

/-- § 47-143(a): R per thousand gallons, the strength formula "[X + (BOD ×
8.337 × Y/1000) + (SS × 8.337 × Z/1000) + (NH3 x 8.337 x W/1000)] ... OR the
rate ... specified in section 47-122(b)(2)b, whichever is greater". Fees in
hundredths of a cent; 8.337 as 8337/1000; the result in hundredths of a
cent per thousand gallons (rounded down). -/
def strengthRate (x y z w bod ss nh3 : Nat) : Nat :=
  x + (bod * 8337 * y + ss * 8337 * z + nh3 * 8337 * w) / 1_000_000

def industrialRate (x y z w bod ss nh3 uniform : Nat) : Nat :=
  max (strengthRate x y z w bod ss nh3) uniform

/-- § 47-143(a): "UC = BC + Q × R". -/
def userCharge (bc q r : Nat) : Nat := bc + q * r

/-- § 47-144(a): meters to be installed within "30 days from the date of
issuance of the industrial waste permit"; (b) otherwise estimated usage. -/
def estimatedBilling (daysSincePermit : Nat) (installed : Bool) : Bool :=
  !installed && 30 < daysSincePermit

/-- § 47-145: the program charge is "in addition to the charges set out above",
for each permittee. -/
def industrialMonthly (userCh programCharge : Nat) (permittee : Bool) : Nat :=
  userCh + (if permittee then programCharge else 0)

/-- § 47-141(d): "All user charges ... shall be an obligation of the permittee
as a condition of keeping his permit valid." -/
def permitValid (unpaidUserCharges : Cents) : Bool := unpaidUserCharges == 0

/-! ## 2. Article IV: development and utility extensions -/

/-- § 47-162: under a cost-sharing contract the developer pays "one-half of the
construction cost"; the city half, plus "the entire cost of oversizing". -/
def developerShare (construction : Cents) : Cents := construction / 2
def cityShare (construction oversizing : Cents) : Cents := construction - construction / 2 + oversizing

/-- §§ 47-162, 47-164(7), 47-168: "$5,000.00 or more" unreimbursed opens pro-rata
reimbursement. -/
def proRataEligible (unreimbursed : Cents) : Bool := 5_000_00 ≤ unreimbursed

/-- § 47-163: conditions for acceptance of developer-built main. -/
structure MainProject where
  capacityObtained : Bool
  engineerDesigned : Bool
  inPublicEasement : Bool
  /-- offsite main diameter, inches (`none`: on-site) -/
  offsiteDiameter : Option Nat
  departmentPermitsSmaller : Bool
  platsApproved : Bool
  /-- the department's cost estimate, cents -/
  estimate : Cents
  bonded : Bool
  recordDrawings : Bool
  inspected : Bool
  /-- (2) "The design of main must conform to the design standards" -/
  conformsToStandards : Bool
  /-- (2) "Plans and profiles shall be approved by the department prior to
  commencement of construction" -/
  plansApprovedFirst : Bool
  deriving DecidableEq, Repr

/-- § 47-163(4): bonds when "estimated by the department to cost more than
$25,000.00". -/
def bondRequired (p : MainProject) : Bool := 25_000_00 < p.estimate

/-- § 47-163(1)–(6). (2) "the minimum diameter size for offsite main shall be
eight inches, unless otherwise permitted", with conformity to the design
standards and plans approved before construction. -/
def mainAcceptable (p : MainProject) : Bool :=
  p.capacityObtained && p.engineerDesigned && p.inPublicEasement &&
    (match p.offsiteDiameter with
     | some d => 8 ≤ d || p.departmentPermitsSmaller
     | none => true) &&
    p.platsApproved && (!bondRequired p || p.bonded) && p.recordDrawings && p.inspected &&
    p.conformsToStandards && p.plansApprovedFirst

/-- § 47-163(4): the performance bond guarantees work "for a period of one year
after acceptance". -/
def warrantyYears : Nat := 1

/-- § 47-164: the three reimbursement methods. -/
inductive Method where
  /-- (1) 50 percent, capped at the Charter's no-council-approval amount -/
  | fifty
  /-- (2) 30 percent -/
  | thirty
  /-- (3)a. 70 percent, low or moderate cost homes -/
  | seventyLowCost
  /-- (3)b. 70 percent, other single-family homes -/
  | seventyOther
  deriving DecidableEq, Repr

/-- § 47-164: the developer's eligible costs. -/
structure Costs where
  construction : Cents
  oversizingBalance : Cents
  design : Cents
  inspectionMgmt : Cents
  stormPerLot : Cents
  lots : Nat
  interest : Cents
  /-- the water and wastewater main these costs are for is off-site (an
  off-site storm sewer main's cost is left out of `stormPerLot`) -/
  offsiteMain : Bool := false
  deriving DecidableEq, Repr

/-- § 47-164(1)–(3), before the contract cap. (3)a.(iv): "Up to a $3,000.00 per
lot reimbursement of storm sewer drainage cost". `adminCap` is the Charter
amount for method (1). (3): "Reimbursement under this item is not available for
off-site main", "this item" being (3), both a. and b. **A choice:** for off-site
main the items that are the main's drop out (construction, inspection, design,
oversizing, interest); a.(iv)'s storm sewer drainage cost stays. -/
def reimbursement (m : Method) (c : Costs) (adminCap : Cents) : Cents :=
  match m with
  | .fifty => min (c.construction * 50 / 100 + c.oversizingBalance + c.design) adminCap
  | .thirty => c.construction * 30 / 100 + c.oversizingBalance
  | .seventyLowCost =>
    (if c.offsiteMain then 0 else
      (c.construction + c.inspectionMgmt) * 70 / 100 + c.design + c.oversizingBalance +
        c.interest) +
      c.lots * min c.stormPerLot 3_000_00
  | .seventyOther =>
    if c.offsiteMain then 0 else
      c.construction * 70 / 100 + c.design + c.oversizingBalance + c.interest

/-- § 47-164(4)d.: "In no case shall the city reimburse ... in excess of the
amount set out in the developer contract, which must not ever exceed
$1,000,000.00 per contract." -/
def contractCap : Cents := 1_000_000_00

def paid (m : Method) (c : Costs) (adminCap contractAmount : Cents) : Cents :=
  min (reimbursement m c adminCap) (min contractAmount contractCap)

/-- § 47-164(3)a.: "single family residences located within the city limits
having initial purchase prices ... that do not exceed the latest available
12-month listing for median price". -/
def lowCostHome (withinCityLimits : Bool) (price median : Cents) : Bool :=
  withinCityLimits && price ≤ median

example : lowCostHome false 200_000_00 300_000_00 = false ∧
    lowCostHome true 300_000_00 300_000_00 = true := by decide

/-- § 47-164(3): 70-percent reimbursement is paid "upon the completion of at
least 25 percent of the total number of housing units". -/
def seventyPayable (built required : Nat) : Bool := required ≤ 4 * built

/-- § 47-164(4)a.: reimbursement is forfeited unless the contract was executed
before construction, construction began "within 18 months after the date of
countersignature", and there was completed "100 percent of the facilities ...
(and 25 percent of the number of housing units required by a 70 percent
developer reimbursement contract) within three years of the date the developer
commences construction". § 1-2: calendar months and years. `extension` is in
months, added to each limit. `seventyUnits`: on a 70-percent contract, the units
built within that time and the units required; `none` on any other. -/
def reimbursable (executedFirst : Bool) (countersigned started completed : Day) (extension : Nat)
    (seventyUnits : Option (Nat × Nat)) : Bool :=
  executedFirst && started ≤ plusMonths countersigned (18 + extension) &&
    completed ≤ plusMonths started (36 + extension) &&
    seventyUnits.all fun (built, required) => seventyPayable built required

/-- § 47-164(4)b.: what the subsequent extension needs: "in the director's
reasonable judgment, the economic conditions described in subitem b(ii) ...
continue to exist, and the developer has completed construction of the project
and at least 25 percent of the housing units, but has been unable to sell the
housing units". -/
structure SubsequentGround where
  slowdownContinues : Bool
  projectComplete : Bool
  unitsBuilt : Nat
  unitsRequired : Nat
  unableToSell : Bool
  deriving DecidableEq, Repr

def subsequentGrounded (g : SubsequentGround) : Bool :=
  g.slowdownContinues && g.projectComplete && g.unitsRequired ≤ 4 * g.unitsBuilt && g.unableToSell

/-- § 47-164(4)b.: extensions: an initial three years; "Thereafter, the
director may authorize one subsequent extension for up to one more year" on the
ground above, so only after an initial one; and "the total contract term
extension shall not exceed four years, unless approved by city council".
Years; `g` matters only when `subsequent` is not 0. **A choice:** the first
sentence of b., "The director may extend the contract term ... if the developer
can show good cause for its delay", is read as the general power these two named
extensions carry out. Read as a route of its own, good cause alone would reach
the four years without the subsequent extension's conditions. -/
def extensionAllowed (initial subsequent : Nat) (council : Bool) (g : SubsequentGround) : Bool :=
  council || (initial ≤ 3 && subsequent ≤ 1 && initial + subsequent ≤ 4 &&
    (subsequent == 0 || (0 < initial && subsequentGrounded g)))

/-- § 47-164(4)c.: payments under the original and assistance contracts
together "shall not ... exceed the total amount set out in the original". -/
def assistanceAllowed (paidOriginal assistance original : Cents) : Bool :=
  paidOriginal + assistance ≤ original

/-- § 47-164: council notice "at least ten days prior to approval"; the
application fee refunded if complete and "funds are not available within 30
days". -/
def councilNoticeTimely (daysBeforeApproval : Nat) : Bool := 10 ≤ daysBeforeApproval
def applicationFeeRefunded (complete : Bool) (daysWithoutFunds : Nat) : Bool :=
  complete && 30 < daysWithoutFunds

/-- § 47-164(6): the fee adjusts by the CPI change "rounded up to the next ten
dollar increment". Fee and result in cents, change in basis points; the raised
fee is kept exact (in ten-thousandths of a cent) and rounded up to ten
dollars. -/
def adjustedFee (fee : Cents) (bp : Nat) : Cents :=
  dollars ((fee * (10_000 + bp) + 9_999_999) / 10_000_000 * 10)

/-- § 47-164(9): "in the event a developer defaults ..., the developer shall be
barred from any additional developer contract for a period of a year",
"Except as provided in subsection (5) above". Item (5), the delegation
paragraph, allows "Development assistance contracts with a successor developer
... or with the original developer when its default on the original developer
participation contract is solely due to its failure to meet the construction or
home sales deadlines"; such a contract is not barred. -/
def barredAfterDefault (monthsSinceDefault : Nat) (assistanceForDeadlineDefault : Bool) : Bool :=
  !assistanceForDeadlineDefault && monthsSinceDefault < 12

/-- § 47-165(c): the permit is granted on a complete application, valid bonds
and evidence of capacity. -/
def permitGranted (complete bonds capacity : Bool) : Bool := complete && bonds && capacity

/-- § 47-166: under a permit, the bonds are "in the full amount of the
construction contract". -/
def bondAdequate (bond contract : Cents) : Bool := contract ≤ bond

/-- § 47-168: the statement of costs "Within 90 days of the date the main is
accepted"; connections for "15 years after city acceptance" require the
pro-rata deposit. -/
def costStatementTimely (days : Nat) : Bool := days ≤ 90
def proRataDue (yearsSinceAcceptance : Nat) : Bool := yearsSinceAcceptance < 15

/-- § 47-169: the account pays only permittees' approved off-site main costs. -/
def proRataSpendAllowed (forPermitteeOffsite approvedByCouncil : Bool) : Bool :=
  forPermitteeOffsite && approvedByCouncil

/-- § 47-170: reimbursements "semi-annually on May 1 and November 1". Month numbers. -/
def reimbursementMonth (m : Nat) : Bool := m == 5 || m == 11

/-- § 47-171: laying or connecting into main without permit or contract: "a fine
not to exceed $500.00. Each day ... shall constitute a separate offense." -/
def unpermittedConnectionMax (days : Nat) : Cents := perDay (dollars 500) days

/-! ## 3. Statements and proofs -/

/-- The industrial rate is never below the uniform § 47-122 rate. -/
theorem industrial_rate_floor (x y z w b s n u : Nat) : u ≤ industrialRate x y z w b s n u :=
  Nat.le_max_right _ _

/-- Better pretreatment lowers the strength rate, but once it is at or under
the uniform rate it gains nothing. -/
theorem pretreatment_gain_stops_at_floor (x y z w b s n u : Nat)
    (h : strengthRate x y z w b s n ≤ u) : industrialRate x y z w b s n u = u :=
  Nat.max_eq_right h

/-- The strength rate does not rise when BOD falls. -/
theorem strength_monotone_bod (x y z w b b' s n : Nat) (h : b' ≤ b) :
    strengthRate x y z w b' s n ≤ strengthRate x y z w b s n := by
  simp only [strengthRate]
  have : b' * 8337 * y ≤ b * 8337 * y := Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ h)
  have := Nat.div_le_div_right (c := 1_000_000) (Nat.add_le_add_right (Nat.add_le_add_right this
    (s * 8337 * z)) (n * 8337 * w))
  omega

/-- A worked § 47-143 charge: X = 30¢, Y = 20¢/lb BOD, Z = 15¢/lb SS, W = 50¢/lb
NH3 (in hundredths of a cent), at 400 mg/L BOD, 300 SS, 30 NH3: R ≈ $1.47 per
thousand gallons; with a uniform rate of $2.00, R is $2.00. -/
example : strengthRate 3000 2000 1500 5000 400 300 30 = 14671 ∧
    industrialRate 3000 2000 1500 5000 400 300 30 20000 = 20000 := by decide

/-- § 47-140: 30 days and 100 units is 750,000 gallons. -/
example : wholesaleGallons 30 100 = 750_000 := by decide

/-- § 47-123: a commercial user needing no extra equivalents still pays one. -/
example : equivalentsBilled 0 = 1 ∧ equivalentsBilled 3 = 3 := by decide

/-- § 47-128: no access duty on Sunday, or after 5 p.m. -/
example : meterAccessRequired 0 10 = false ∧ meterAccessRequired 6 17 = true ∧
    meterAccessRequired 6 18 = false ∧ meterAccessRequired 1 17 30 = false := by decide

/-- § 47-129(e): last tested 200 days ago, error start unknown: 100 days back. -/
example : backAdjustDays none 200 = 100 := by decide

/-- § 47-129(h): day 30 still earns last year's credit; day 31 earns none, nor
does a customer out of compliance last year. In range, this month's credit. -/
example : creditDuringCorrection 30 500 300 false true = 500 ∧
    creditDuringCorrection 31 500 300 false true = 0 ∧
    creditDuringCorrection 10 500 300 false false = 0 ∧
    creditDuringCorrection 100 500 300 true true = 300 := by
  decide

/-- § 47-129(i): five missed months keep the customer in; six remove it. -/
example : removedFromProgram ⟨false, true, 0, 5⟩ = false ∧ removedFromProgram ⟨false, true, 0, 6⟩ = true := by
  decide

/-- § 47-139: a 1,200-gallon tank takes three collection fees. -/
example : collectionsFor 1_200 = 3 ∧ collectionsFor 500 = 1 := by decide

/-- § 47-136 needs both: following the procedure alone does not bar
termination. -/
theorem sewer_dispute_needs_both : sewerTerminationBarred true false = false := rfl

/-- § 47-136, read literally: a first restoration after nonpayment carries no
penalty, a third $230, and none of them is the § 47-70(d) restoration fee. -/
theorem restore_reference_mismatch :
    literalRestorePenalty 1 = 0 ∧ literalRestorePenalty 3 = 230_00 := by decide

/-- §§ 47-137, 47-138: "fined as provided in section 1-6" (Common's
`generalMaxFine`: "a fine of not exceeding $500.00" for each day). Thirty days
of discharging without paying: up to $15,000. -/
example : generalMaxFine 30 = 15_000_00 := by decide

/-- § 47-133: vacancies change nothing; recorded removals do. -/
example : unitsCharged 20 0 5 = 20 ∧ unitsCharged 20 2 5 = 18 := by decide

/-- § 47-162: the halves add up to the construction cost (and the city alone
pays oversizing). -/
theorem cost_sharing_adds_up (c o : Nat) : developerShare c + cityShare c o = c + o := by
  show c / 2 + (c - c / 2 + o) = c + o
  have := Nat.div_le_self c 2
  omega

/-- § 47-163: a 6-inch offsite main is not acceptable without the department's
leave; bonds are required above $25,000. -/
example : mainAcceptable
    ⟨true, true, true, some 6, false, true, 10_000_00, false, true, true, true, true⟩ = false := by
  decide
example :
    bondRequired ⟨true, true, true, none, false, true, 25_000_00, false, true, true, true, true⟩ = false ∧
    bondRequired ⟨true, true, true, none, false, true, 25_000_01, false, true, true, true, true⟩ = true := by
  decide

/-- § 47-163(2): construction begun before the plans were approved, or a design
off the standards, is not accepted. -/
example :
    mainAcceptable ⟨true, true, true, none, false, true, 10_000_00, false, true, true, true, true⟩ = true ∧
    mainAcceptable ⟨true, true, true, none, false, true, 10_000_00, false, true, true, true, false⟩ = false ∧
    mainAcceptable ⟨true, true, true, none, false, true, 10_000_00, false, true, true, false, true⟩ = false := by
  decide

/-- § 47-164: whatever the method and costs, the city never pays over
$1,000,000 on a contract. -/
theorem contract_cap_holds (m : Method) (c : Costs) (a k : Cents) : paid m c a k ≤ 1_000_000_00 := by
  simp only [paid]
  exact Nat.le_trans (Nat.min_le_right _ _) (Nat.min_le_right _ _)

/-- § 47-164(3)a.(iv): the storm-sewer item is capped at $3,000 a lot. -/
example : reimbursement .seventyLowCost ⟨0, 0, 0, 0, 5_000_00, 10, 0, false⟩ 0 = 30_000_00 := by
  decide

/-- § 47-164(3): no 70-percent reimbursement for off-site main; the 30-percent
method still pays. -/
example : reimbursement .seventyOther ⟨100_000_00, 0, 0, 0, 0, 0, 0, true⟩ 0 = 0 ∧
    reimbursement .thirty ⟨100_000_00, 0, 0, 0, 0, 0, 0, true⟩ 0 = 30_000_00 := by decide

/-- § 47-164(3): 25 of 100 units built is enough; 24 is not. -/
example : seventyPayable 25 100 = true ∧ seventyPayable 24 100 = false := by decide

/-- § 47-164(4)a.: countersigned 31 August 2026, construction starting after
29 February 2028 forfeits reimbursement without an extension; the three years run
from the start. -/
example : reimbursable true (date 2026 8 31) (date 2028 2 29) (date 2031 2 28) 0 none = true ∧
    reimbursable true (date 2026 8 31) (date 2028 3 1) (date 2030 1 1) 0 none = false ∧
    reimbursable true (date 2026 8 31) (date 2027 3 1) (date 2030 3 1) 0 none = true ∧
    reimbursable true (date 2026 8 31) (date 2027 3 1) (date 2030 3 2) 0 none = false := by decide

/-- § 47-164(4)a.(iii): a 70-percent contract with 10 of 100 units built in the
three years forfeits, though the facilities are done. -/
example : reimbursable true (date 2027 1 1) (date 2027 6 1) (date 2029 6 1) 0 (some (10, 100)) = false ∧
    reimbursable true (date 2027 1 1) (date 2027 6 1) (date 2029 6 1) 0 (some (25, 100)) = true := by
  decide

/-- The extension terms fit the four-year cap: the most the director alone may
grant is exactly four years. -/
theorem extensions_fit_cap (i s : Nat) (g : SubsequentGround)
    (h : extensionAllowed i s false g = true) : i + s ≤ 4 := by
  simp only [extensionAllowed, Bool.false_or, Bool.and_eq_true, decide_eq_true_eq] at h
  exact h.1.2

example : extensionAllowed 3 1 false ⟨true, true, 25, 100, true⟩ = true ∧
    extensionAllowed 3 2 false ⟨true, true, 25, 100, true⟩ = false := by decide

/-- § 47-164(4)b.: there is no subsequent year with the project unfinished, or
with no initial extension before it. -/
example : extensionAllowed 3 1 false ⟨true, false, 25, 100, true⟩ = false ∧
    extensionAllowed 0 1 false ⟨true, true, 25, 100, true⟩ = false ∧
    extensionAllowed 3 0 false ⟨false, false, 0, 100, false⟩ = true := by decide

/-- § 47-164(9) with (5): a development assistance contract with
an original developer whose default was only a missed deadline is not barred;
any other contract is barred for a year. -/
theorem default_bar_exception :
    barredAfterDefault 6 true = false ∧ barredAfterDefault 6 false = true ∧
    barredAfterDefault 12 false = false := by decide

/-- § 47-164: a $250 fee with a 3.1% CPI change becomes $260 (257.75, rounded
up to the next ten). -/
example : adjustedFee (dollars 250) 310 = dollars 260 := by decide

/-- § 47-164(6): $100 raised by 0.05% is $100.05, so $110. -/
example : adjustedFee (dollars 100) 5 = dollars 110 ∧ adjustedFee (dollars 100) 0 = dollars 100 := by
  decide

/-- § 47-168: at 15 years the pro-rata charge ends (and § 47-170 the
reimbursement). -/
example : proRataDue 14 = true ∧ proRataDue 15 = false := by decide

/-- §§ 47-162, 47-168: $5,000 unreimbursed is enough; $4,999.99 is not. -/
example : proRataEligible 5_000_00 = true ∧ proRataEligible 4_999_99 = false := by decide

/-- § 47-171: a week of an unpermitted connection: up to $3,500. -/
example : unpermittedConnectionMax 7 = 3_500_00 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def restoreFeeReference : OpenQuestion where
  sections := [(.LG, "54.001")]
  question := "Houston Code § 47-136: does 'the same as provided in sections 47-70(e) and \
    47-70(f)' mean the § 47-70(d) restoration fee, or the reclosing fee and penalties for \
    unauthorized restoration in § 47-70(e)?"
  assumed := "Recorded only; the literal reading is shown (`literalRestorePenalty`)."

def offsiteStormCost : OpenQuestion where
  sections := [(.LG, "252.021")]
  question := "Houston Code § 47-164(3): when 'Reimbursement under this item is not \
    available for off-site main', which of the item's eligible costs drop out?"
  assumed := "Construction, inspection, design, oversizing and interest; the storm sewer \
    drainage cost of a.(iv) stays."

def goodCauseExtension : OpenQuestion where
  sections := [(.LG, "252.021")]
  question := "Houston Code § 47-164(4)b.: may the director extend a developer contract on \
    'good cause for its delay' alone, outside the initial and subsequent extensions and \
    their conditions?"
  assumed := "No: good cause is carried out by the two named extensions."

theorem goodCauseExtension_settled : Settled goodCauseExtension := sorry
theorem restoreFeeReference_settled : Settled restoreFeeReference := sorry
theorem offsiteStormCost_settled : Settled offsiteStormCost := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47SewerCharges
