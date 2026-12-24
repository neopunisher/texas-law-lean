import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 26, Articles IX and X: parking facilities and booting

Written from the printed code (Supplement No. 92): minimum standards for
private parking facilities that boot or tow (Article IX, §§ 26-601 to 26-624)
and the permitting and operation of vehicle immobilization ("booting")
services (Article X, §§ 26-641 to 26-666).

1. **Types** – why a car was booted, a facility's state.
2. **The text** – scope (§§ 26-602, 26-642), registration (§§ 26-606, 26-607),
   signs, receipts and attendants (§§ 26-616 to 26-624), when booting is
   unlawful (§§ 26-617, 26-644), the permit (§§ 26-651 to 26-655), insurance
   (§ 26-661), boot fees, release time and records (§ 26-662), operators
   (§ 26-664), complaints (§ 26-666), and the § 26-10(a) penalty.
3. **Statements and proofs.**

Findings, each stated as a theorem:

* **A fee tier for a boot the article forbids.** § 26-662(3) caps the boot fee at $25
  when the operator failed to "(iii) properly display a parking fee receipt on the
  vehicle dashboard upon display of such receipt by the vehicle operator to the
  vehicle operator [sic] to the vehicle immobilization service". But § 26-644(b)(5)
  makes it unlawful to boot "for any reason ... other than non-payment", and
  § 26-617(e) treats "Failing to display a receipt" and "Non-payment of parking
  fees" as different things. Read that way, booting for a receipt that was bought but not
  shown is unlawful, so the $25 tier only ever prices an unlawful boot
  (`display_tier_prices_unlawful_boot`). Read with § 26-616(b)(3) ("Paper receipts
  must be displayed on dashboard"), a missing receipt is apparent non-payment,
  booting is lawful, and the $25 cap applies when the receipt turns up
  (`apparent_nonpayment_reading`). Both are modelled.
* **Several boots cost one.** § 26-662(3): the total for removing more than one
  boot may not exceed the fee for one (`many_boots_one_fee`).
* **The one-hour rule waives the fee, not the parking.** § 26-662(6), worked out.
* **Two record periods.** Digital payment records are kept one year (§ 26-624),
  booting forms three (§ 26-662(10)); a booting for a digital payment can be
  examined from the boot form after the payment record is gone
  (`records_outlast_payments`).

Not modelled: application contents and the indemnity text beyond its cap,
criminal history (§ 1-10), what "hazard" means (§ 26-665, a Bool input),
the contents of the § 26-662(2) notice beyond the 24-hour tow warning. A
reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch26Facilities

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The Occupations Code chapter 2308 sections these articles build on: the
boot exclusions (§ 26-642(b)(2)), the signs (§ 26-616), and the booting notice
(§ 26-662(2)). -/
def cites : List (Code × String) :=
  [(.OC, "2308.004"), (.OC, "2308.301"), (.OC, "2308.302"), (.OC, "2308.257")]

#guard citesExist cites

/-- The Houston sections this file reads. -/
def houstonCites : List String :=
  ["26-601", "26-602", "26-606", "26-607", "26-616", "26-617", "26-618", "26-619", "26-620",
   "26-621", "26-622", "26-623", "26-624", "26-642", "26-644", "26-645", "26-652", "26-654",
   "26-655", "26-661", "26-662", "26-663", "26-664", "26-665", "26-666"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Types -/

/-- Why a vehicle was booted. -/
inductive Reason where
  /-- no parking fee paid at all -/
  | nonPayment
  /-- stayed past the receipt's expiration time (§ 26-662(3)(i)) -/
  | overstay
  /-- did not pay a rate change made after entry (§ 26-662(3)(ii)) -/
  | rateChange
  /-- paid but did not properly display the receipt (§ 26-662(3)(iii)) -/
  | notDisplayed
  /-- parked across lines, in a driving lane, in a reserved space, and so on -/
  | placement
  deriving DecidableEq, Repr

/-- The facility and payment facts §§ 26-617 and 26-644 turn on. -/
structure BootFacts where
  permit : Bool
  signsOk : Bool
  operatingRulesOk : Bool
  paidPublicFacility : Bool
  givesReceipts : Bool
  registered : Bool
  validReceiptDisplayed : Bool
  paidDigitally : Bool
  deriving DecidableEq, Repr

/-! ## 2. The text -/

/-! ### Scope -/

/-- § 26-602: Article IX applies "to parking facilities that use booting or towing
to enforce against unauthorized vehicles in the facility", but not to a facility
that boots "in exercise of a statutory or contractual lien right" or to "Any
commercial office building owner or manager who installs or removes a boot in the
building's parking facility". It has no exception for Article V. -/
def appliesArtIX (bootsOrTows lien officeBuilding : Bool) : Bool :=
  bootsOrTows && !lien && !officeBuilding

/-- § 26-642: Article X applies to facilities that "cause or allow the booting or
towing of unauthorized vehicles", but not to "the booting of vehicles" under
Article V, under a lien right, or by a commercial office building owner or
manager. `articleV` is about the boot in question: Article V booting at a lot
does not take the lot's other boots out of Article X. -/
def applies (bootsOrTows lien officeBuilding articleV : Bool) : Bool :=
  bootsOrTows && !lien && !officeBuilding && !articleV

/-! ### Article IX: facilities -/

/-- § 26-601 "Temporary parking facility means a parking facility that operates
during authorized times for not more than a 30-day period up to three times in a
12-month period." -/
def temporaryFacility (days timesIn12Months : Nat) : Bool := days ≤ 30 && timesIn12Months ≤ 3

/-- § 26-606(c): deficiencies to "be remedied within ten calendar days"; (d) a
change of information filed "within 30 days"; (e) a new facility registers "not
later than the thirtieth day following completion ... or new opening". -/
def remedyTimely (days : Nat) : Bool := days ≤ 10
def updateTimely (days : Nat) : Bool := days ≤ 30
def newFacilityTimely (days : Nat) : Bool := days ≤ 30

/-- §§ 26-607(c), 26-616(e): temporary and special-event fee signs "at least two
feet high and two feet wide ... in letters not less than six inches high";
§ 26-616(b), (d): other lettering "at least one inch in height". Inches. -/
def bigSignOk (h w letters : Nat) : Bool := 24 ≤ h && 24 ≤ w && 6 ≤ letters
def letteringOk (inches : Nat) : Bool := 1 ≤ inches

/-- § 26-616(b): what an unauthorized-vehicle sign must state, item by item, as
printed. -/
def section26_616bItems : List (Nat × String) :=
  [(1, "how to pay for parking ... and the hourly or other fee"),
   (2, "the telephone number for the police department's auto dealers detail"),
   (3, "Paper receipts must be displayed on dashboard; Save digital receipt"),
   (4, "Notice to See receipt for expiration time and"),
   (5, "No in-and-out privileges if applicable")]

/-- § 26-617(b): the receipt directive and expiration time "in at least 14 point
font size". -/
def receiptFontOk (points : Nat) : Bool := 14 ≤ points

/-- § 26-618: a parking facility attendant must "(1) Be 16 years of age or older". -/
def facilityAttendantAge (age : Nat) : Bool := 16 ≤ age

/-- § 26-619: third-party enforcers may not have access to money in unmanned pay
stations. -/
def offense26_619 (thirdPartyEnforcer hasAccess : Bool) : Bool := thirdPartyEnforcer && hasAccess

/-- § 26-620: a closed facility must be barricaded with "a barrier gate, chain, or
other durable barrier"; tape and rope are prohibited. -/
inductive Barrier where
  | gate | chain | otherDurable | tape | rope | none
  deriving DecidableEq, Repr

def closureOk : Barrier → Bool
  | .gate | .chain | .otherDurable => true
  | _ => false

/-- § 26-621: where booting is used, pay stations "shall be bagged or rendered
non-operational during special events during any time when attendants are
collecting payment". -/
def payStationsOk (boots specialEvent attendantsCollecting stationsLive : Bool) : Bool :=
  !(boots && specialEvent && attendantsCollecting && stationsLive)

/-- § 26-622: if operating at night or unattended, pay stations lit "to at least
0.7 footcandles between 6:00 p.m. and 6:00 a.m." Light in tenths of a
footcandle; minute of the day. -/
def lightingOk (night unattended : Bool) (tenthsFc m : Nat) : Bool :=
  !(night || unattended) || !inWindow (hm 18 0) (hm 6 0) m || 7 ≤ tenthsFc

/-- § 26-623: a special event fee may be collected "only prospectively from the
drivers of vehicles entering and paying for parking after the initiation of the
special event parking fee". The minute the car entered, the minute its driver
paid, the minute the fee began: both acts must come after it. -/
def eventFeeChargeable (enteredAt paidAt feeStart : Nat) : Bool :=
  decide (feeStart < enteredAt) && decide (feeStart < paidAt)

/-- § 26-624: digital payment records kept "for a period of one year"; § 26-662(10):
booting forms "for a period of three years". § 1-2: "year" means a calendar
year. The last day each record made on `made` must be kept (28 February for one
of 29 February, as `plusYears` counts). -/
def paymentRecordUntil (made : Day) : Day := plusYears made 1
def bootFormUntil (made : Day) : Day := plusYears made 3

/- A year from 1 March 2027 takes in 29 February 2028: 366 days. -/
example : paymentRecordUntil (date 2027 3 1) = date 2028 3 1 ∧
    bootFormUntil (date 2027 3 1) = date 2030 3 1 := by decide

/-! ### When booting is unlawful -/

/-- § 26-644(a)–(b) with § 26-617(a), (d), (e): the reasons a boot is unlawful.
§ 26-617(a) bars booting "for non-payment of parking fees in a parking facility
that does not provide receipts", whether or not the public may use it;
§ 26-644(b)(3) bars any boot at a paid facility "accessible to the public" that
gives none. An overstay and an unpaid rate change leave a fee unpaid, so both readings
count them as non-payment. The `nonPaymentStrict` flag picks the reading for a
receipt bought but not shown: strict (not non-payment, as § 26-617(e) separates
"Failing to display a receipt" from "Non-payment") or apparent (non-payment as
far as anyone can see, as § 26-616(b)(3) warns drivers to display). -/
def isNonPayment (nonPaymentStrict : Bool) : Reason → Bool
  | .nonPayment | .overstay | .rateChange => true
  | .notDisplayed => !nonPaymentStrict
  | .placement => false

def bootUnlawful (strict : Bool) (f : BootFacts) (r : Reason) : Bool :=
  !f.permit ||                                         -- § 26-644(a)
  !f.signsOk ||                                        -- (b)(1)
  !f.operatingRulesOk ||                               -- (b)(2)
  (f.paidPublicFacility && !f.givesReceipts) ||        -- (b)(3)
  (isNonPayment strict r && !f.givesReceipts) ||       -- § 26-617(a)
  !f.registered ||                                     -- (b)(4)
  !isNonPayment strict r ||                            -- (b)(5), § 26-617(d)
  f.validReceiptDisplayed ||                           -- (b)(6)
  f.paidDigitally                                      -- (b)(7), § 26-617(e)

/-- § 26-662(3): the most that may be charged to remove a boot, in cents, before
sales tax: "$25.00" for (i) overstay, (ii) an unpaid rate change, (iii) a receipt
not properly displayed; "$100.00 ... for the failure to pay any parking fee".
`none` where no tier applies. -/
def bootFeeCap : Reason → Option Cents
  | .overstay | .rateChange | .notDisplayed => some 25_00
  | .nonPayment => some 100_00
  | .placement => none

/-- § 26-662(3): "a vehicle mobilization operator responsible for the installation
of more than one boot on a vehicle may not charge a total amount for the removal
of the boots that is greater than the amount of the fee for the removal of a
single boot". -/
def totalBootFee (perBoot : Cents) (_boots : Nat) : Cents := perBoot

/-- § 26-662(4): besides the booting fee, only "the unpaid parking fee for the
immediately preceding 24-hour period and any past due fees for contract
parking". The most owed, given the daily rate, days unpaid, and contract
arrears. -/
def mostOwed (bootFee dailyRate : Cents) (daysUnpaid : Nat) (contractArrears : Cents) : Cents :=
  bootFee + dailyRate * min daysUnpaid 1 + contractArrears

/-- § 26-662(6): remove the boot "not later than one hour after" the request and
payment; if not, "waive the amount of the fee for removal of a boot, excluding
any associated parking fees". Minutes to removal. -/
def feeAfterDelay (bootFee parking : Cents) (minutes : Nat) : Cents :=
  (if minutes ≤ 60 then bootFee else 0) + parking

/-- § 26-662(2): the notice must warn of "the possibility that the vehicle may be
towed after 24 hours". Is `hours` after booting inside the time the warning speaks
of? This is what the notice must say; the section does not itself forbid an
earlier tow. -/
def towWarned (hours : Nat) : Bool := 24 < hours

/-- § 26-662(8): an office "open and manned 24 hours a day, seven days a week,
365 days a year". -/
def officeHoursOk (hoursPerDay daysPerWeek : Nat) : Bool := hoursPerDay = 24 && daysPerWeek = 7

/-- § 26-662(11): booting vehicles carry signs "in letters at least two inches in
height". -/
def bootVehicleSignOk (inches : Nat) : Bool := 2 ≤ inches

/-! ### Article X: permits and operators -/

/-- § 26-645: no monetary or ownership interest of the facility's operator or
manager in the booting service; no rebates. -/
def interestOk (ownsShare takesRebate : Bool) : Bool := !ownsShare && !takesRebate

/-- § 26-652(a): a complete, signed application is approved unless "(1) The
information provided in the application is materially false or incorrect or the
applicant has failed in any material way to comply with this article", a
revocation "during the preceding one year period", insurance short, unresolved
citations, "any unpaid final judgment relating to booting from a justice court",
or criminal history. The year is a calendar year (§ 1-2); `revoked` is the day
of the last revocation. **A choice:** the same date a year after it is outside
the preceding one year period (`CaseLaw.revocationAnniversary`). -/
def bootPermitIssues (complete falseInfo insuranceOk unresolved unpaidJudgment criminalOk : Bool)
    (revoked : Option Day) (today : Day) (materialNoncompliance : Bool := false) : Bool :=
  complete && !falseInfo && !materialNoncompliance && insuranceOk && !unresolved &&
    !unpaidJudgment && criminalOk &&
    match revoked with
    | none => true
    | some d => plusYears d 1 ≤ today

/-- § 26-654: valid one year; renewal "at least 30 days prior to the expiration".
§ 26-655(c): a hearing request "within 20 days". § 26-666(b): the permittee
answers a complaint "within five days after receipt". -/
def bootRenewalTimely (daysBefore : Nat) : Bool := 30 ≤ daysBefore
def bootRevocationHearingTimely (days : Nat) : Bool := days ≤ 20
def complaintAnswerTimely (days : Nat) : Bool := days ≤ 5

/-- § 26-661: general liability "$500,000.00 each Occurrence and $500,000.00
Annual Aggregate", automobile "$500,000.00 Combined Single Limit per Accident",
tail coverage "for two years after such policies expire", 30 days' notice of
cancellation. Cents; `tailEnds` is the last day of the extended reporting period
and the two years are calendar years (§ 1-2). -/
def bootInsuranceOk (occ agg auto : Cents) (expires tailEnds : Day) (noticeDays : Nat) : Bool :=
  dollars 500_000 ≤ occ && dollars 500_000 ≤ agg && dollars 500_000 ≤ auto &&
    plusYears expires 2 ≤ tailEnds && 30 ≤ noticeDays

/- The two years from 1 March 2027 are 731 days. -/
example : bootInsuranceOk 500_000_00 500_000_00 500_000_00 (date 2027 3 1) (date 2029 3 1) 30 = true ∧
    bootInsuranceOk 500_000_00 500_000_00 500_000_00 (date 2027 3 1) (date 2029 2 28) 30 = false := by
  decide

/-- § 26-663(b)–(c): background checks before an employee boots; notice before a
new facility. § 26-664: an operator must "(1) Be 18 years of age or older",
"(2) Wear a picture ID, name tag ... and shirt, jacket or vest", and "(3) Ensure
that the vehicle he utilizes ... has signage as required by section
26-662(11)". Courtesy (item (4)) is not modelled. -/
def operatorOk (age : Nat) (backgroundChecked uniform vehicleSigned : Bool) : Bool :=
  18 ≤ age && backgroundChecked && uniform && vehicleSigned

/-- § 26-665: operations "are subject to temporary suspension when the police
official determines that the continued operation of the service constitutes a
hazard to the public safety and welfare, including but not limited to"
operating in violation of § 26-616 (signs) or § 26-662 (operations), or "in a
parking facility ... in which patrons are unable to make payment". The listed
cases are hazards by the text's own terms ("including"), and the list is not
closed ("but not limited to"): any one of them, or any other hazard the police
official finds (a judgment, a Bool input), suffices. -/
def suspendable (signViolation opsViolation noWayToPay hazard : Bool) : Bool :=
  hazard || signViolation || opsViolation || noWayToPay

/-- § 26-10(a): an Article X violation is "a fine of not less than $300.00 nor more
than $500.00"; Article IX falls under the general $1.00–$200.00. -/
def fineRange (articleX : Bool) : Cents × Cents :=
  if articleX then (dollars 300, dollars 500) else (dollars 1, dollars 200)

/-! ## 3. Statements and proofs -/

/-- A fully compliant facility, a permitted service, no receipt shown. -/
def okFacts : BootFacts := ⟨true, true, true, true, true, true, false, false⟩

/-- Read strictly, the $25 tier for an undisplayed receipt prices only an
unlawful boot. -/
theorem display_tier_prices_unlawful_boot (f : BootFacts) :
    bootUnlawful true f .notDisplayed = true ∧ bootFeeCap .notDisplayed = some 25_00 := by
  simp [bootUnlawful, isNonPayment, bootFeeCap]

/-- Read as apparent non-payment, booting a compliant facility's car for a
receipt not shown is lawful, and the fee is capped at $25. -/
theorem apparent_nonpayment_reading :
    bootUnlawful false okFacts .notDisplayed = false ∧ bootFeeCap .notDisplayed = some 25_00 := by
  decide

/-- The readings differ only for a receipt not shown. -/
theorem readings_differ_only_on_display (r : Reason) :
    bootUnlawful true okFacts r ≠ bootUnlawful false okFacts r ↔ r = .notDisplayed := by
  cases r <;> decide

/-- Overstays and unpaid rate changes are lawful boots at $25 under either
reading. -/
example (strict : Bool) : bootUnlawful strict okFacts .overstay = false ∧ bootFeeCap .overstay = some 25_00 := by
  cases strict <;> decide

/-- Under either reading, booting for placement (parked over the lines) is
unlawful, and so is any boot after a digital payment or with a valid receipt
shown. -/
theorem placement_never (strict : Bool) (f : BootFacts) : bootUnlawful strict f .placement = true := by
  cases strict <;> simp [bootUnlawful, isNonPayment]

example : bootUnlawful false { okFacts with paidDigitally := true } .nonPayment = true := by decide
example : bootUnlawful false { okFacts with validReceiptDisplayed := true } .nonPayment = true := by decide
/-- No receipts at a paid public lot: no boot. -/
example : bootUnlawful false { okFacts with givesReceipts := false } .nonPayment = true := by decide
/-- The ordinary lawful boot: no payment, all in order. -/
example : bootUnlawful true okFacts .nonPayment = false := by decide

/-- § 26-616(b)(5) is the in-and-out notice, apart from item (4). -/
theorem item_5_no_in_and_out :
    section26_616bItems.lookup 5 = some "No in-and-out privileges if applicable" := by decide

/-- A facility closed to the public that gives no receipts still may not boot for
non-payment (§ 26-617(a)). -/
example : bootUnlawful true ⟨true, true, true, false, false, true, false, false⟩ .nonPayment = true := by
  decide

/-- Three boots on one car cost what one does. -/
theorem many_boots_one_fee (fee : Cents) (n : Nat) : totalBootFee fee n = fee := rfl

/-- $100 boot, $10 daily rate, three days unpaid, no contract: at most $110. -/
example : mostOwed 100_00 10_00 3 0 = 110_00 := by decide

/-- Removed in 61 minutes: the boot fee is waived but the $10 parking fee is not. -/
example : feeAfterDelay 100_00 10_00 61 = 10_00 ∧ feeAfterDelay 100_00 10_00 60 = 110_00 := by decide

/-- A booting form is kept exactly two calendar years longer than the payment
record of the same day, 29 February included. -/
theorem records_outlast_payments (made : Day) :
    bootFormUntil made = plusYears (paymentRecordUntil made) 2 := by
  obtain ⟨v, -, -⟩ := Date.ofDay_spec made
  obtain ⟨h1, h2, h3, h4⟩ := (Date.valid_iff _).mp v
  have vp : ((Date.ofDay made).plusMonths 12).valid = true := Date.plusMonths_valid 12 h3
  have np : ((Date.ofDay made).plusMonths 12).numbered := by
    refine Or.inl ?_
    simp only [Date.plusMonths, Date.monthIndex]; omega
  have two : ((Date.ofDay made).plusMonths 12).plusMonths 24 = (Date.ofDay made).plusMonths 36 := by
    have m1 := (Date.valid_iff _).mp vp
    rw [show (12 : Nat) = 12 * 1 from rfl, show (24 : Nat) = 12 * 2 from rfl,
      show (36 : Nat) = 12 * 3 from rfl] at *
    rw [← Date.plusYears_eq_plusMonths 1 ⟨h1, h2⟩] at m1 ⊢
    rw [← Date.plusYears_eq_plusMonths 2 ⟨m1.1, m1.2.1⟩,
      ← Date.plusYears_eq_plusMonths 3 ⟨h1, h2⟩]
    generalize Date.ofDay made = d at *
    obtain ⟨y, m, d⟩ := d
    simp only [Date.plusYears, Date.mk.injEq] at *
    refine ⟨trivial, trivial, ?_⟩
    rw [show y + 1 + 2 = y + 3 by omega]
    by_cases hm : m = 2
    · subst hm
      simp only [daysInMonth_eq, ite_true] at h4 ⊢
      split at h4 <;> split <;> split <;> omega
    · have len : daysInMonth (y + 1) m = daysInMonth (y + 3) m := by
        simp [daysInMonth, hm]
      rw [len]; omega
  show plusMonths made 36 = plusMonths (plusMonths made 12) 24
  rw [plusMonths_eq, plusMonths_eq (plusMonths made 12), plusMonths_eq made 12,
    Date.ofDay_toDay vp np, two]

/-- A temporary facility may run 30 days three times a year, not a fourth. -/
example : temporaryFacility 30 3 = true ∧ temporaryFacility 31 1 = false ∧
    temporaryFacility 10 4 = false := by decide

/-- Pay stations at 0.6 footcandles at 9 p.m. fail; at noon nothing is required. -/
example : lightingOk true false 6 (21 * 60) = false ∧ lightingOk true false 0 (12 * 60) = true ∧
    lightingOk false false 0 (21 * 60) = true := by decide

/-- A car that entered before the event fee started is not charged it, even if the
driver pays afterwards; "after" leaves out the minute of initiation. -/
example : eventFeeChargeable 100 130 120 = false ∧ eventFeeChargeable 125 130 120 = true ∧
    eventFeeChargeable 120 120 120 = false := by decide

/-- Caution tape does not close a lot. -/
example : closureOk .tape = false ∧ closureOk .chain = true := by decide

/-- A 16-year-old may collect fees at a lot but may not boot cars. -/
example : facilityAttendantAge 16 = true ∧ operatorOk 16 true true true = false := by decide
/-- An unmarked truck disqualifies an otherwise qualified operator. -/
example : operatorOk 18 true true false = false ∧ operatorOk 18 true true true = true := by decide

/-- An office-building owner booting in his own garage is outside both articles. -/
example : appliesArtIX true false true = false ∧ applies true false true false = false ∧
    applies true false false false = true := by decide
/-- An Article V boot is outside Article X, but the lot that tows stays under
Article IX. -/
example : applies true false false true = false ∧ appliesArtIX true false false = true := by decide

/-- A revocation less than a calendar year ago bars a booting permit (365 days
on, over 29 February 2028, is still inside it); so does an unpaid justice court
judgment. -/
example : bootPermitIssues true false true false false true (some (date 2027 3 1)) (date 2028 2 29)
      = false ∧
    bootPermitIssues true false true false false true (some (date 2027 3 1)) (date 2028 3 1) = true ∧
    bootPermitIssues true false true false true true none (date 2028 3 1) = false ∧
    bootPermitIssues true false true false false true none (date 2028 3 1) = true := by decide
/-- So does a material failure to comply with the article. -/
example : bootPermitIssues true false true false false true none (date 2028 3 1) true = false := by
  decide

/-- Article X fines are above Article IX's in both ends. -/
example : (fineRange false).2 < (fineRange true).1 := by decide

/-- A booter working a lot with no way to pay may be suspended; so may one the
police official finds hazardous for a reason the list does not name. -/
example : suspendable false false true false = true ∧ suspendable false false false true = true ∧
    suspendable false false false false = false := by decide

/-- The tow warning speaks of towing "after 24 hours". -/
example : towWarned 24 = false ∧ towWarned 25 = true := by decide

/-! ### Questions for case law -/

namespace CaseLaw

def displayTier : OpenQuestion where
  sections := [(.OC, "2308.257")]
  question := "Houston Code §§ 26-644(b)(5), 26-617(e), 26-662(3)(iii): may a car be booted \
    for failing to display a receipt that was in fact bought, with the fee capped at $25, \
    or is any boot for a reason other than actual non-payment unlawful?"
  assumed := "Both readings modelled (`bootUnlawful` with `strict` true or false)."

theorem displayTier_settled : Settled displayTier := sorry

def revocationAnniversary : OpenQuestion where
  sections := [(.OC, "2308.257")]
  question := "Houston Code § 26-652(a)(2): is a permit revoked on the same date a year \
    before still revoked 'during the preceding one year period'?"
  assumed := "No: a permit may issue on that date (`bootPermitIssues`)."

theorem revocationAnniversary_settled : Settled revocationAnniversary := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch26Facilities
