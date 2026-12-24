import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 47, Articles IX, X and XV: wastewater, water and drainage impact fees; capacity reservations

Written from the printed code (Supplement No. 92), Article IX (§§ 47-301 to
47-380), Article X (§§ 47-381 to 47-410) and Article XV (§§ 47-881 to 47-1000),
in three passes:

1. **Types** – service units, a fee per unit, dates measured from June 20, 1990.
2. **The text, clause by clause** – building permits and reservations
   (§ 47-313), the fee and its yearly index adjustment (§§ 47-316, 47-384,
   47-884), when fees are assessed and collected (§§ 47-317, 47-318, 47-391,
   47-392, 47-891, 47-892), their computation, exemptions, credits and offsets
   (§§ 47-319, 47-321, 47-326, 47-393, 47-395, 47-386, 47-893 to 47-896),
   accounting and refunds (§§ 47-322, 47-401, 47-901), appeals and relief
   (§§ 47-323, 47-324, 47-402, 47-403, 47-902, 47-903), capacity reservations,
   service-area restrictions, the review board and accelerated projects
   (§§ 47-332 to 47-339, 47-351, 47-352), and drainage letters (§ 47-904).
3. **Statements and proofs.**

Money in cents; service units in hundredths where the text rounds so.

What the text leaves open, each stated as a theorem:

* **A refund rule that never pays.** §§ 47-322(d)(3) and 47-401(d)(3): when the
  actual-cost maximum fee is below the fee paid, "the city shall refund the
  difference if such difference exceeds the ... impact fee paid by more than
  ten percent. If the difference is less than ten percent, no refund". A
  difference cannot exceed the fee it is part of, so read literally no refund
  is ever due (`literal_refund_never_due`); read as "the difference exceeds ten
  percent of the fee paid", it works – but a difference of exactly ten percent
  is in neither sentence (`exactly_ten_percent_gap`). § 47-901(d)(4) repeats the
  same words for drainage fees.
* **Capital recovery charges abolished but still printed.** § 47-325: "On and
  after June 20, 1990, ... the city shall neither impose on or collect from a
  new development any capital recovery charges"; yet § 47-332(a) (from 1983–88
  ordinances) still issues each reservation "conditioned upon payment of
  [capital recovery] charges within six months", and §§ 47-334, 47-335(b),
  47-336, 47-351, 47-352 still turn on them (`capital_recovery_conflict`). Not a
  live conflict: § 47-325 says the impact-fee division "replace[s] and
  supersede[s] those provisions for payment [of] capital recovery charges", so
  the condition in § 47-332(a) is spent and the payment due is the impact fee
  (§ 47-313(a)). Stale text that was never conformed.
* **Wrong section for credits.** § 47-393(4) reduces the water fee "by any
  allowable credits in the manner provided in section 47-394"; § 47-394 is
  "Determination of service units", and credits are in § 47-395
  (`water_credit_reference`).
* **A missing number.** § 47-338(d): "A decision must be rendered within days
  after the hearing" – no number (`board_decision_no_deadline`); § 47-338(g)
  makes the board's limits directory in any case.
* **A Charter section that does not exist.** § 47-901(a) allocates interest "in
  accordance with Section 22, Article IV of the City Charter"; Article IV has
  sections 1 to 5, and the drainage fund is Article IX, § 22, which § 47-882
  cites (`charter_reference`).
* **Drainage refunds narrower than the statute.** § 47-901(d)(1) refunds only if
  "The city denies service to the property ... and" one of a.–c., including
  "c. The city has not spent the impact fees within ten years". LG § 395.025(c)
  requires a refund of any fee "not spent ... within 10 years after the date of
  payment" without a denial of service (`drainage_refund_narrower`). The
  statute controls.
* **"Section 47-42" again.** §§ 47-301, 47-325, 47-383, 47-385, 47-395 measure
  credits and replaced charges by "city ordinances referenced in section
  47-42", a section inside the reserved range "47-40—47-42", repealed in 1996
  (`credit_definition_repealed`). The editor's note to that range ("Regarding
  references to section 47-42, see section 47-325") acknowledges the stale
  reference; but § 47-325 itself only repeats the phrase, so the list of
  ordinances it means is no longer printed anywhere in the Code.
* **The water fee's index base.** § 47-384(b) adjusts the water fee by the index
  "multiplied by the sum of water impact fees and wastewater impact fees" until
  the water fee reaches the wastewater fee; § 47-316(b) freezes the wastewater
  fee meanwhile. So the water fee closes the gap faster than the index alone
  (`water_catches_up`). § 47-384(d) suspended the water fee's adjustment from
  May 19, 2021 until it resumed "effective July 1, 2026"
  (`water_index_suspended`).

Choices, each marked "**A choice:**" where made; "within" includes its last
day.

Not modelled: purposes and authority (§§ 47-311, 47-312, 47-381, 47-382,
47-881, 47-882), definitions not used in a rule, the application contents
(§ 47-331), the service-unit tables (§§ 47-320, 47-394), service-area maps
(§ 47-885), project priorities (§ 47-353); §§ 47-334, 47-385 and 47-391 are
cited in the findings above but their rules are not written out. A reading
aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch47ImpactFees

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state sections these articles rest on: Local Government Code chapter
395 (impact fees), its refund and accounting sections. -/
def cites : List (Code × String) := [(.LG, "395.025"), (.LG, "395.024"), (.LG, "395.001")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["47-301", "47-313", "47-316", "47-317", "47-318", "47-319", "47-321", "47-322", "47-323",
   "47-324", "47-325", "47-326", "47-332", "47-333", "47-335", "47-336", "47-337", "47-338",
   "47-339", "47-351", "47-352", "47-384", "47-386", "47-392", "47-393", "47-395", "47-401",
   "47-402", "47-403", "47-884", "47-891", "47-892", "47-893", "47-894", "47-895", "47-896",
   "47-901", "47-902", "47-903", "47-904"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Permits and fees -/

/-- § 47-301(25): "Standard base level means, for each acre of land, a level of
utility service sufficient to ... dispose of an average of 1,575 gallons per
day". Gallons per day for `acres` (in hundredths of an acre). -/
def standardBase (acresHundredths : Nat) : Nat := 1_575 * acresHundredths / 100

/-- § 47-313(a): "no building permit shall be issued with respect to any building
or new development in the wastewater benefit area, which will require
additional wastewater capacity" without an unexpired reservation for "at least
as great as the additional amount required" and proof the impact fees were
paid; (b) not for wholesale district contracts. -/
def buildingPermitAllowed (inBenefitArea wholesaleDistrict : Bool) (needed reserved : Nat)
    (reservationValid feesPaid : Bool) : Bool :=
  !inBenefitArea || wholesaleDistrict || needed == 0 ||
    (reservationValid && needed ≤ reserved && feesPaid)

/-- The bar stops at the benefit area's edge. -/
example : buildingPermitAllowed false false 10 0 false false = true ∧
    buildingPermitAllowed true false 10 0 false false = false := by decide

/-- §§ 47-316(b), 47-384(b), 47-884(c): on July 1 each year the fee rises by the
index's percentage increase "(if any)", but "shall never exceed the maximum".
Increase in basis points. -/
def indexed (fee maximum : Cents) (bp : Nat) : Cents := min (fee + fee * bp / 10_000) maximum

/-- § 47-384(d): the water fee's index adjustment is suspended "Effective May 19,
2021" and resumes "effective July 1, 2026": none on July 1 of 2021 to 2025. -/
def waterIndexSuspended (julyYear : Nat) : Bool := 2021 ≤ julyYear && julyYear < 2026

/-- § 47-384(b): until the water fee reaches the wastewater fee, it rises by the
index times "the sum of water impact fees and wastewater impact fees"; after,
by the index times the water fee; not at all while (d) suspends it. § 47-316(b):
the wastewater fee "shall remain unchanged until the water impact fee equals or
exceeds" it. The fees on July 1 of `julyYear`. -/
def nextYear (julyYear : Nat) (water wastewater waterMax wastewaterMax : Cents) (bp : Nat) :
    Cents × Cents :=
  if water < wastewater then
    (if waterIndexSuspended julyYear then water
      else min (water + (water + wastewater) * bp / 10_000) waterMax, wastewater)
  else
    (if waterIndexSuspended julyYear then water else indexed water waterMax bp,
      indexed wastewater wastewaterMax bp)

/-- §§ 47-319(1), 47-393(1), 47-893(1): the fee is "the number of service units
... multiplied by" the fee per unit; less (§ 47-319(3)–(4), 47-393(3))
units already reserved or used by razed structures (drainage counts surface
instead: `drainageFee`); "shall not exceed" the
maximum per unit at assessment times the units (§§ 47-319(6), 47-393(5)); and
less credits and offsets, but an offset never beyond the fee due
(§§ 47-321(b), 47-395(b), 47-895(b)). -/
def impactFee (units priorUnits : Nat) (perUnit maxPerUnit credit : Cents) (lowCostHome : Bool) : Cents :=
  if lowCostHome then 0
  else
    let gross := (units - priorUnits) * perUnit
    min gross (units * maxPerUnit) - credit

/-- §§ 47-319(2), 47-393(2), 47-893(3): "the house must be a single family
residence located within city limits having an initial purchase price ... that
does not exceed the latest available 12-month listing for median price". -/
def lowCost (singleFamily inCityLimits : Bool) (price median : Cents) : Bool :=
  singleFamily && inCityLimits && price ≤ median

/-- A cheap house in the extraterritorial jurisdiction, or a duplex, is not
exempt. -/
example : lowCost true true 200_000_00 300_000_00 = true ∧
    lowCost true false 200_000_00 300_000_00 = false ∧
    lowCost false true 200_000_00 300_000_00 = false := by decide

/-- §§ 47-326, 47-386: an existing development connected after a main extension
pays the computed fee less "a credit against the fee equal to the charge for one
service unit". -/
def existingConnectionFee (units : Nat) (perUnit : Cents) : Cents := (units - 1) * perUnit

/-- § 47-321(d), § 47-395(d): a credit applies to the first fee and "thereafter
to all subsequently collected fees, until the credit or offset is exhausted".
What is paid on each fee in turn. -/
def applyCredit : Cents → List Cents → List Cents
  | _, [] => []
  | c, f :: fs => (f - c) :: applyCredit (c - f) fs

/-- § 47-893(2): on an improved lot, a credit equal to "the existing impervious
surface on which drainage fees are being paid at the time a building permit
application is submitted" (`paidUnits`); (4): where the development "involves
the alteration of existing structures", the fee is on the units over "the
existing impervious surface", and at "less than or equal ... no impact fee is
due". Service units in hundredths. **A choice:** for an alteration (4) counts
all existing surface, paid on or not. -/
def drainageFee (newUnits existingUnits paidUnits : Nat) (alteration : Bool) (rate : Cents) :
    Cents :=
  (newUnits - (if alteration then existingUnits else paidUnits)) * rate / 100

/-! ## 2. When assessed and collected -/

/-- June 20, 1990, the date Article IX's and X's fees took over. -/
def feeDate : Day := date 1990 6 20

/-- § 47-317: the assessment event, by whether the development had final plat
recordation and a reservation before June 20, 1990. -/
inductive Event where
  | buildingPermitOrChargeFirst
  | reservationObtained
  | platOrChargeFirst
  | platApprovalOrReservationFirst
  deriving DecidableEq, Repr

def wastewaterAssessedAt (platBefore reservationBefore : Bool) : Event :=
  match platBefore, reservationBefore with
  | true, true => .buildingPermitOrChargeFirst      -- (1)
  | true, false => .reservationObtained             -- (2)
  | false, true => .platOrChargeFirst               -- (3)
  | false, false => .platApprovalOrReservationFirst -- (4)

/-- §§ 47-318, 47-392: collected "at the time of issuance of building permits",
or at connection if no permit; § 47-892 drainage "at or before" the permit.
§ 47-318 alone adds: "Provided, however, the developer and the department may
agree to an earlier date for payment to reserve wastewater capacity". -/
inductive CollectAt where
  | permit
  | connection
  | agreedEarlierDate
  deriving DecidableEq, Repr

def collectedAt (permitRequired : Bool) (wastewaterEarlierAgreed : Bool := false) : CollectAt :=
  if wastewaterEarlierAgreed then .agreedEarlierDate
  else if permitRequired then .permit else .connection

example : collectedAt true = .permit ∧ collectedAt false = .connection ∧
    collectedAt true true = .agreedEarlierDate := by decide

/-- § 47-891: drainage fees assessed on permit applications "submitted after
April 3, 2014". -/
def drainageAssessed (applied : Day) : Bool := decide (date 2014 4 3 < applied)

/-! ## 3. Accounting and refunds -/

/-- §§ 47-322(c), 47-401(c), 47-901(c): funds spent "not to exceed ten years from
the date ... deposited"; (d)(1) unspent after ten years refunded on
application. Years. -/
def unspentRefundDue (yearsSincePayment : Nat) (spent : Bool) : Bool :=
  !spent && 10 ≤ yearsSincePayment

/-- §§ 47-322(d)(2), 47-901(d)(3): refund per service unit = (fees collected −
expenditures) / service units; times the development's units. -/
def refundFor (collected spent : Cents) (totalUnits devUnits : Nat) : Cents :=
  (collected - spent) / totalUnits * devUnits

/-- §§ 47-322(d)(3), 47-401(d)(3), read literally: refund "if such difference
exceeds the ... impact fee paid by more than ten percent". -/
def literalRefund (paid actualMax : Cents) : Bool :=
  let diff := paid - actualMax
  actualMax < paid && 110 * paid < 100 * diff

/-- Read as "if such difference exceeds ten percent of the ... impact fee paid";
"If the difference is less than ten percent, no refund". `none`: neither
sentence answers. -/
def intendedRefund (paid actualMax : Cents) : Option Bool :=
  let diff := paid - actualMax
  if 10 * diff > paid then some true
  else if 10 * diff < paid then some false
  else none

/-- § 47-901(d)(1): drainage refund: service denied and (a) facilities exist,
(b) not built in five years, or (c) not spent in ten. -/
def drainageRefund (serviceDenied facilitiesExist : Bool) (yearsUnbuilt yearsUnspent : Nat) : Bool :=
  serviceDenied && (facilitiesExist || 5 ≤ yearsUnbuilt || 10 ≤ yearsUnspent)

/-- LG § 395.025(c): "The political subdivision shall refund any impact fee or
part of it that is not spent ... within 10 years after the date of payment." -/
def stateRefundUnspent (yearsUnspent : Nat) : Bool := 10 ≤ yearsUnspent

/-- § 47-901(a) names "Section 22, Article IV of the City Charter". -/
def drainageFundCharter : String × String := ("IV", "22")

/-! ## 4. Appeals and relief -/

/-- §§ 47-323(c), 47-402(c), 47-902(c): notice of appeal "within 30 days
following the decision"; with payment or security for the full fee, the
application proceeds meanwhile. -/
def appealTimely (days : Nat) : Bool := days ≤ 30
def processedPendingAppeal (security feeDetermined : Cents) : Bool := feeDetermined ≤ security

/-- §§ 47-324(a), 47-403(a), 47-903(a): a late duty must "commence within 60 days
of the date of the request". -/
def dutyLate (daysSinceRequest : Nat) (commenced : Bool) : Bool := !commenced && 60 < daysSinceRequest

/-- §§ 47-324(b), 47-403(b), 47-903(b): a variance only "upon finding that a
strict application ... would ... result in confiscation of the property"; and
(c) the reduction is made up "from other city funds". -/
def varianceAllowed (hearing confiscation : Bool) : Bool := hearing && confiscation
def fundMadeWhole (reduction appropriated : Cents) : Bool := reduction ≤ appropriated

/-! ## 5. Reservations: §§ 47-325 to 47-352 -/

/-- § 47-325 abolishes capital recovery charges from June 20, 1990. -/
def capitalRecoveryAllowed (d : Day) : Bool := decide (d < feeDate)

/-- § 47-332(a): a reservation is issued "conditioned upon payment of those
[capital recovery] charges within six months". As printed, it requires them. -/
def reservationRequiresCapitalRecovery : Bool := true

/-- § 47-332(c): the director "shall issue" for a small residential development
when the facilities are fully reserved but under capacity, service is at or
below the standard base level, and none was issued "during the preceding 12
months". -/
def smallReservation (wouldQualify underCapacity residentialAtBase : Bool)
    (monthsSincePrior : Option Nat) : Bool :=
  wouldQualify && underCapacity && residentialAtBase &&
    match monthsSincePrior with
    | some m => 12 ≤ m
    | none => true

/-- § 47-333(a): restrictions when facilities operate "at 85 percent of their
legally permitted capacity" and more would overload them. **A choice:** at 85
percent or more. (b): restrictions too when they are "regularly operating at a
level which substantially exceeds their design or legally permitted capacity"
(a finding). -/
def restrictionsRequired (loadPct : Nat) (wouldOverload substantiallyExceeds : Bool) : Bool :=
  (85 ≤ loadPct && wouldOverload) || substantiallyExceeds

/-- The kinds of development § 47-333(a) and (b) except. -/
inductive Exempt where
  | firePoliceSchoolHealth | noIncrease | septicExtension | priorCommitment | wasteloadPlan
  | atOrBelowBase
  | other
  deriving DecidableEq, Repr

/-- § 47-333(a)(1)–(5), (b)(1)–(4): reservations still issued in a restricted
area. Neither restriction reaches reservations "conditioned upon the
acquisition or construction of wastewater facilities". `underB`: the area is
restricted under (b), which has no septic-tank or standard-base-level exception
and admits fire, police, school and health facilities "only where the director
finds" a "minimal effect". Where (a) applies too, (b)'s narrower list governs
(§ 1-2, the greater restriction). -/
def issuedDespiteRestriction (e : Exempt) (underB minimalEffect conditionedOnFacilities : Bool) :
    Bool :=
  conditionedOnFacilities ||
    if underB then
      match e with
      | .firePoliceSchoolHealth => minimalEffect
      | .noIncrease | .priorCommitment | .wasteloadPlan => true
      | .septicExtension | .atOrBelowBase | .other => false
    else e != .other

example : restrictionsRequired 150 false true = true ∧ restrictionsRequired 85 true false = true ∧
    restrictionsRequired 85 false false = false := by decide

example : issuedDespiteRestriction .septicExtension false false false = true ∧
    issuedDespiteRestriction .septicExtension true false false = false ∧
    issuedDespiteRestriction .firePoliceSchoolHealth true false false = false ∧
    issuedDespiteRestriction .other false false true = true := by decide

/-- § 47-333(d): notice posted "for a period of ten days". -/
def postingDays : Nat := 10

/-- § 47-335(c): a transfer that leaves a tract below the standard base level is
noted in the real property records. -/
def transferRecorded (remaining base : Nat) (restricted : Bool) : Bool := restricted && remaining < base

/-- § 47-336(c), (k): an interim plant needs a "three hundred-foot buffer zone"
or full enclosure; and without a city contract a bond "equal to 150 percent of
the estimated annual cost". -/
def plantSited (bufferFeet : Nat) (enclosed : Bool) : Bool := 300 ≤ bufferFeet || enclosed
def operatorBond (annualCost : Cents) : Cents := annualCost * 150 / 100

/-- § 47-337: five members, three by the mayor (positions 1–3) and two by
council (4–5); terms of two years; 1, 3, 5 end in odd years, 2, 4 in even;
positions 1 and 4 engineers; three a quorum. -/
def mayorPositions : List Nat := [1, 2, 3]
def councilPositions : List Nat := [4, 5]
def expiresOddYears (p : Nat) : Bool := p % 2 == 1
def quorum : Nat := 3

/-- § 47-338(b): notice of appeal "within 15 days after receiving written
notice"; (c) the director may grant relief "During the ten days"; (d) the
hearing "no earlier than ten days and no later than 40 days after receipt";
the decision "within days" – no number. -/
def boardAppealTimely (days : Nat) : Bool := days ≤ 15
def hearingDayOk (day : Nat) : Bool := 10 ≤ day && day ≤ 40
def boardDecisionDeadline : Option Nat := none

/-- § 47-339(a): the application fee is "the lesser of" the scheduled fee and the
maximum; the city is exempt. -/
def applicationFee (scheduled maximum : Cents) (city : Bool) : Cents :=
  if city then 0 else min scheduled maximum

/-- § 47-351(b)(4): the minimum subscription amount "shall not exceed a sum equal
to 85 percent of the excess of the total estimated cost ... over the city's
minimum share". -/
def minimumSubscriptionOk (minSub total cityShare : Cents) : Bool :=
  100 * minSub ≤ 85 * (total - cityShare)

/-- § 47-352(a): non-site-specific applications "may not exceed 15 percent of the
minimum subscription amount"; (c) on cancellation, refunds "within 60 days of
the close of the subscription period". -/
def nonSiteOk (nonSite minSub : Cents) : Bool := 100 * nonSite ≤ 15 * minSub
def proceeds (subscribed minSub : Cents) (councilApproved : Bool) : Bool :=
  minSub ≤ subscribed || councilApproved
def refundDeadline (periodClosed : Day) : Day := periodClosed.plus 60

/-- Counted from June 1, whenever the cancellation notice goes out. -/
example : refundDeadline (date 2027 6 1) = date 2027 7 31 := by decide +kernel

/-! ## 6. Drainage: §§ 47-894 to 47-904 -/

/-- § 47-894(b): an adjustment needs a showing that "no drainage will ever flow
off all or a significant portion" and the owner's covenant. -/
def drainageAdjustment (noOutflow covenant : Bool) : Bool := noOutflow && covenant

/-- § 47-895(a): an offset is "pursuant to a development agreement approved by
the city", for a plan facility, not reimbursed, serving only the city system,
not on-site drainage; (b) in the same service area. -/
def drainageOffset (agreement inPlan reimbursed onlyCity onSite sameArea : Bool) : Bool :=
  agreement && inPlan && !reimbursed && onlyCity && !onSite && sameArea

example : drainageOffset false true false true false true = false ∧
    drainageOffset true true false true false true = true := by decide

/-- § 47-896: a benefit-area owner may connect by agreement only if "adequate
capacity exists". -/
def benefitAreaAgreement (capacity : Bool) : Bool := capacity

/-- § 47-904: a drainage letter expires unless progress is made "within two
years", with "an additional two years" on evidence of progress; progress
includes spending "more than five percent of the most recent appraised market
value". § 1-2: "year" means a calendar year. `obtained` is the day of the
letter; spending in cents. The added years are "to complete the project or make
additional progress". **A choice:** one extension, running to the fourth
anniversary, which like the second is inside the period (28 February for a
29 February letter's second, as `plusYears` counts). -/
def letterAlive (obtained today : Day) (progressShown : Bool) : Bool :=
  today ≤ plusYears obtained 2 || (progressShown && today ≤ plusYears obtained 4)

/-- The other reading of "or make additional progress": each showing made before
expiry adds two more years. The year the letter then expires. -/
def letterExpiryRenewable (timelyShowings : Nat) : Nat := 2 + 2 * timelyShowings

def spendingIsProgress (spent appraised : Cents) : Bool := 20 * spent > appraised

/-! ## 7. Statements and proofs -/

/-- Read literally, the § 47-322(d)(3) refund is never due: the difference is
never more than 110% of the fee paid. -/
theorem literal_refund_never_due (p a : Cents) : literalRefund p a = false := by
  simp only [literalRefund, Bool.and_eq_false_iff, decide_eq_false_iff_not]
  right
  have h : ∀ x y : Nat, ¬ 110 * x < 100 * (x - y) := by intro x y; omega
  exact h p a

/-- Read as intended, a fee paid $1,000 against an actual-cost fee of $900 is a
difference of exactly ten percent: neither refunded nor refused. -/
theorem exactly_ten_percent_gap : intendedRefund 1_000_00 900_00 = none := by decide

example : intendedRefund 1_200_00 1_000_00 = some true ∧ intendedRefund 1_050_00 1_000_00 = some false := by
  decide

/-- § 47-325 bars capital recovery charges today, while § 47-332's printed text
still conditions every reservation on them (spent text, superseded by
§ 47-325's own words). -/
theorem capital_recovery_conflict :
    capitalRecoveryAllowed (date 2026 12 11) = false ∧ reservationRequiresCapitalRecovery = true := by
  decide

/-- § 47-393(4) sends credits to § 47-394, whose heading is the determination of
service units; credits are § 47-395. -/
theorem water_credit_reference :
    (TxLaw.Houston.Gen.c46.sections.any fun s =>
      s.label == "47-394" && s.heading == "Determination of service units") = true ∧
    (TxLaw.Houston.Gen.c46.sections.any fun s =>
      s.label == "47-395" && s.heading.startsWith "Credits") = true := by
  constructor <;> decide +kernel

/-- § 47-338(d) states no number of days for the board's decision. -/
theorem board_decision_no_deadline : boardDecisionDeadline = none := rfl

/-- Charter Article IV has no § 22; Article IX does. -/
theorem charter_reference :
    (TxLaw.Houston.Gen.a3.id == drainageFundCharter.1 &&
      !(TxLaw.Houston.Gen.a3.sections.any fun s => s.label == drainageFundCharter.2)) = true ∧
    (TxLaw.Houston.Gen.a14.id == "IX" &&
      TxLaw.Houston.Gen.a14.sections.any fun s => s.label == "22") = true := by
  constructor <;> decide +kernel

/-- §§ 47-301, 47-383: credits measured by ordinances "referenced in section
47-42"; § 47-42 exists only inside the reserved range labelled 47-40. -/
theorem credit_definition_repealed :
    (TxLaw.Houston.Gen.c46.sections.any fun s => s.label == "47-42") = false ∧
    (TxLaw.Houston.Gen.c46.sections.any fun s => s.label == "47-40" && s.heading == "Reserved") = true := by
  constructor <;> decide +kernel

/-- Eleven years unspent, service never denied: the state requires a refund;
§ 47-901(d)(1) does not give one. -/
theorem drainage_refund_narrower :
    stateRefundUnspent 11 = true ∧ drainageRefund false false 0 11 = false := by decide

/-- § 47-384: with the water fee at $1,000 and the wastewater fee at $2,000, a
3% index raises water by $90 (3% of $3,000), not $30. -/
theorem water_catches_up :
    nextYear 2026 1_000_00 2_000_00 10_000_00 10_000_00 300 = (1_090_00, 2_000_00) := by decide

/-- § 47-384(d): on July 1, 2023 the same index leaves both fees where they
were; once the water fee has caught up, only the wastewater fee moves. -/
theorem water_index_suspended :
    nextYear 2023 1_000_00 2_000_00 10_000_00 10_000_00 300 = (1_000_00, 2_000_00) ∧
    nextYear 2023 2_000_00 2_000_00 10_000_00 10_000_00 300 = (2_000_00, 2_060_00) := by decide

/-- The yearly adjustment never passes the maximum. -/
theorem indexed_capped (f m : Cents) (b : Nat) : indexed f m b ≤ m := Nat.min_le_right _ _

/-- The fee never exceeds the maximum at assessment times the units. -/
theorem fee_capped (u p : Nat) (f m c : Cents) (h : Bool) : impactFee u p f m c h ≤ u * m := by
  unfold impactFee
  cases h
  · simp only [Bool.false_eq_true, ite_false]
    exact Nat.le_trans (Nat.sub_le _ _) (Nat.min_le_right ((u - p) * f) (u * m))
  · simp

/-- A low or moderate cost home pays nothing. -/
example : impactFee 1 0 1_500_00 2_000_00 0 true = 0 := by decide

/-- Ten units at $1,500, two already reserved: $12,000; less a $5,000 credit:
$7,000. -/
example : impactFee 10 2 1_500_00 2_000_00 5_000_00 false = 7_000_00 := by decide

/-- § 47-321(d): a $5,000 credit across three $2,000 fees: $0, $0, $1,000. -/
example : applyCredit 5_000_00 [2_000_00, 2_000_00, 2_000_00] = [0, 0, 1_000_00] := by decide

/-- A credit never makes the total paid exceed the fees. -/
theorem credit_never_raises (c : Cents) (fs : List Cents) : (applyCredit c fs).sum ≤ fs.sum := by
  induction fs generalizing c with
  | nil => simp [applyCredit]
  | cons f fs ih =>
    simp only [applyCredit, List.sum_cons]
    exact Nat.add_le_add (Nat.sub_le f c) (ih (c - f))

/-- §§ 47-326, 47-386: an existing house (one unit) pays nothing on connection. -/
example : existingConnectionFee 1 1_500_00 = 0 := by decide

/-- § 47-893(2), (4): altering to less impervious surface owes no fee; rebuilding
on paid-for surface pays for the excess; surface no drainage fee was paid on
earns no credit. -/
example : drainageFee 300 350 350 true 1_000_00 = 0 ∧ drainageFee 350 300 300 false 1_000_00 = 500_00 ∧
    drainageFee 350 300 0 false 1_000_00 = 3_500_00 := by decide

/-- § 47-317: each combination of facts has exactly one assessment rule. -/
example : wastewaterAssessedAt false false = .platApprovalOrReservationFirst := rfl

/-- § 47-891: April 3, 2014 itself is not "after". -/
example : drainageAssessed (date 2014 4 3) = false ∧ drainageAssessed (date 2014 4 4) = true := by decide

/-- § 47-337: the mayor's three and the council's two positions make five, and
the odd positions (three) and even (two) stagger the two-year terms. -/
theorem board_adds_up :
    mayorPositions.length + councilPositions.length = 5 ∧
    ((mayorPositions ++ councilPositions).filter expiresOddYears).length = 3 ∧
    quorum * 2 > 5 := by decide

/-- § 47-338(d): a hearing on day 9 is too soon, day 41 too late. -/
example : hearingDayOk 9 = false ∧ hearingDayOk 10 = true ∧ hearingDayOk 40 = true ∧
    hearingDayOk 41 = false := by decide

/-- § 47-351(b)(4): a $10 million project with a $2 million city share may ask
for at most $6.8 million in subscriptions. -/
example : minimumSubscriptionOk 6_800_000_00 10_000_000_00 2_000_000_00 = true ∧
    minimumSubscriptionOk 6_800_000_01 10_000_000_00 2_000_000_00 = false := by decide

/-- § 47-336(k): a $200,000 annual cost needs a $300,000 bond. -/
example : operatorBond 200_000_00 = 300_000_00 := by decide

/-- § 47-904: two calendar years from 1 March 2027 are 731 days; without progress
the letter has expired the day after, and with progress it lasts to four. -/
example : letterAlive (date 2027 3 1) (date 2029 3 1) false = true ∧
    letterAlive (date 2027 3 1) (date 2029 3 2) false = false ∧
    letterAlive (date 2027 3 1) (date 2031 3 1) true = true ∧
    letterAlive (date 2027 3 1) (date 2031 3 2) true = false := by decide

/-- Showings in years two and four: on the renewable reading the letter runs to
year six. -/
example : letterExpiryRenewable 0 = 2 ∧ letterExpiryRenewable 2 = 6 := by decide

/-- § 47-904(b)(4): exactly five percent is not "more than five percent". -/
example : spendingIsProgress 5_000_00 100_000_00 = false ∧ spendingIsProgress 5_000_01 100_000_00 = true := by
  decide

/-- § 47-301: one acre at the standard base level is 1,575 gallons a day; a
quarter acre 393. -/
example : standardBase 100 = 1_575 ∧ standardBase 25 = 393 := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def tenPercentRefund : OpenQuestion where
  sections := [(.LG, "395.025")]
  question := "Houston Code §§ 47-322(d)(3), 47-401(d)(3): is a refund due when the fee \
    paid exceeds the actual-cost maximum by more than ten percent, and what happens at \
    exactly ten percent?"
  assumed := "Both the literal reading (`literalRefund`, never due) and the intended one \
    (`intendedRefund`, silent at ten percent) are modelled."

def capitalRecovery : OpenQuestion where
  sections := [(.LG, "395.001")]
  question := "Houston Code §§ 47-325, 47-332: after June 20, 1990, may a wastewater \
    capacity reservation still be conditioned on payment of a capital recovery charge?"
  assumed := "No: § 47-325 expressly supersedes the capital recovery provisions; the \
    § 47-332 condition is read as spent and the impact fee is what is paid."

def alterationCredit : OpenQuestion where
  sections := [(.LG, "395.001")]
  question := "Houston Code § 47-893(2), (4): when existing structures are altered, does \
    impervious surface on which no drainage fee is being paid still count against the fee?"
  assumed := "Yes: (4) measures against all 'existing impervious surface' (`drainageFee`)."

def renewableLetter : OpenQuestion where
  sections := [(.LG, "395.001")]
  question := "Houston Code § 47-904(a): does further progress during the two added years \
    extend a drainage letter again?"
  assumed := "No: one extension (`letterAlive`); the other reading is `letterExpiryRenewable`."

theorem tenPercentRefund_settled : Settled tenPercentRefund := sorry
theorem capitalRecovery_settled : Settled capitalRecovery := sorry
theorem alterationCredit_settled : Settled alterationCredit := sorry
theorem renewableLetter_settled : Settled renewableLetter := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch47ImpactFees
