import TxLaw.Harris.Rules.Core

/-!
# Harris County Code ch. 28, Subchapter 28G: law enforcement towing and storage fees

What the county's tow truck ordinance (Order of 6-9-2020, amended 1-4-2022)
says about money: the Article VIII schedule of permit, ID card and chip fees,
proration of short permits (Art. I(F), Art. VIII Note 1), the law enforcement
administrative fee and the share remitted to the Tow Management Company
(Art. VI(I)), the freeway towing rates and the 48-hour storage waiver
(Art. X(B), X(G)), and the permit and notice clocks those fees hang on
(Arts. II(E)–(F), VI(D), VI(F)). Written from `data/derived/harris/text.jsonl`
in the three passes of `TxLaw.Rules.Theft`: types, the text clause by clause,
statements and proofs.

Money is in cents (as `Nat`, so `omega` can reason about it), times in hours
or minutes, calendar dates as month and day.

Findings stated rather than settled silently:
* The Article VIII table lists no amounts for law enforcement tows: the Tow
  Truck and Heavy Duty rows point to Note 3, which refers to "a separate
  Commissioners Court order regarding consent tow charges", though these are
  non-consent tows. The only figure in this text is $145.50 in Art. X(G)
  (`lawEnforcementTowCapInTable`).
* Storage maximums are deferred to the state Vehicle Storage Facility Act
  (Note 4), so the daily storage rate is a parameter here.
* Art. X(G) says storage "will not be assessed for the first 48 hours" of a
  freeway program tow; its item 2 says an abandoned vehicle not collected in
  48 hours pays from arrival. For one vehicle under both, the readings differ
  (`waiver_readings_differ`).
* A Vehicle Storage Facility's reinstatement fee ($580) is the tow truck
  figure, two and a half times its own renewal ($230); and since a new storage
  lot permit costs the same $230 as a renewal, letting it lapse (Art. VI(D))
  costs nothing extra in fees (`vsf_lapse_costs_nothing`).
* The provision `X_Freeway_Towing` prints the whole of Article X a second time,
  in an older form (orders of 6-9-2020 only), next to the separate provisions
  A–J. The two disagree: `B_Wrecked_Or_Stalled_Vehicle;_Traffic_Hazard` says
  the storage lot "shall also attempt" to telephone the owner, `G_Rates` says
  "may also attempt" (`phone_attempt_conflict`).
* Art. X(D) excepts "item (3) of subsection (B)", but the list of persons
  authorized is subsection (C); `violatesXD` reads it as (C).
* Proration rounding is not stated; amounts are rounded down to the cent.

Not modelled: insurance, safety, dispatching, matching, hearings and
sanctions (Arts. II(H), IV, VII), towing agreements' service terms (Art.
X(J)), and the consent-tow order Note 3 refers to. A reading aid, not legal
advice.
-/

namespace TxLaw.Harris.Rules.Towing

open TxLaw TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- What a fee in the Article VIII schedule is for. -/
inductive Holder where
  | towTruck | heavyDuty | storageLot | idCard | chip
  deriving DecidableEq, Repr

/-- The rows of the Article VIII schedule. -/
inductive Action where
  | application | new | additionalInspection | replacement | renewal | reinstatement
  deriving DecidableEq, Repr

/-- Where a law enforcement tow ends, for Art. VI(I). -/
inductive Destination where
  /-- A Vehicle Storage Facility: the VSF collects the administrative fee. -/
  | vsf
  /-- Anywhere else: the Towing Company collects it. -/
  | elsewhere
  deriving DecidableEq, Repr

/-- The charges Article VIII lets a permit holder make on a law enforcement
tow; anything else is `other` ("No Additional Fees"). -/
inductive Charge where
  | tow | storage | impoundment | notification | administrative | other
  deriving DecidableEq, Repr

/-- Who towed a vehicle from a freeway, Art. X(C). -/
inductive Wrecker where
  /-- (C)(1): "holding a contract to conduct freeway towing" -/
  | contractOperator
  /-- (C)(2): "called to a police scene on a freeway by a law enforcement officer" -/
  | calledByOfficer
  /-- (C)(3): called by the owner or operator and arriving before the officer
  directs removal (automobile clubs, insurers and the like). -/
  | calledByOwnerArrivedFirst
  /-- Anyone else. -/
  | other
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-! ### Article VIII: the fee schedule -/

/-- Article VIII, "TOW TRUCK FEES AND TOWED VEHICLE CHARGES", in cents.
`none` where the schedule has no row. "No Charge" is `some 0`. -/
def fee : Holder → Action → Option Nat
  -- APPLICATION FEES: "No Charge" (see also Arts. II(C), III(C), V(C), VI(C)).
  | .towTruck, .application => some 0
  | .heavyDuty, .application => some 0
  | .storageLot, .application => some 0
  | .idCard, .application => some 0
  -- NEW LICENSE FEES / NEW PERMIT FEES
  | .idCard, .new => some 15_00
  | .towTruck, .new => some 628_00
  | .heavyDuty, .new => some 628_00
  | .storageLot, .new => some 230_00
  | .storageLot, .additionalInspection => some 200_00
  | .chip, .new => some 0
  -- RENEWAL, REPLACEMENT AND REINSTATEMENT FEES
  | .idCard, .replacement => some 15_00
  | .idCard, .renewal => some 15_00
  | .idCard, .reinstatement => some 15_00
  | .towTruck, .replacement => some 60_00
  | .towTruck, .renewal => some 580_00
  | .towTruck, .reinstatement => some 580_00
  | .heavyDuty, .replacement => some 60_00
  | .heavyDuty, .renewal => some 580_00
  | .heavyDuty, .reinstatement => some 580_00
  | .storageLot, .replacement => some 30_00
  | .storageLot, .renewal => some 230_00
  | .storageLot, .reinstatement => some 580_00
  | .chip, .replacement => some 60_00
  | _, _ => none

/-- Article VIII, "LAW ENFORCEMENT TOW MAXIMUM CHARGES": the table gives no
amount, only "(See Note 3)", and Note 3 points to "a separate Commissioners
Court order regarding consent tow charges". -/
def lawEnforcementTowCapInTable : Option Nat := none

/-- Article VIII, "VEHICLE STORAGE FACILITY MAXIMUM CHARGES", item 4: "Law
Enforcement fee per vehicle (administrative)", $27.50. -/
def tableAdministrativeFee : Nat := 27_50

/-- Article VIII, Note (2) and "No Additional Fees": no charges other than
those the Ordinance provides. -/
def permittedCharge : Charge → Bool
  | .other => false
  | _ => true

/-! ### Proration: Art. I(F) and Note (1) -/

/-- Art. I(F): "Any portion of a month shall be deemed an entire month." -/
def monthsCharged (wholeMonths : Nat) (partialMonth : Bool) : Nat :=
  wholeMonths + if partialMonth then 1 else 0

/-- Art. I(F), Note (1): a permit "for less than 12 months" pays "on a
pro-rata basis". Choice: twelfths of the annual fee, rounded down to the cent. -/
def prorated (annual months : Nat) : Nat :=
  if 12 ≤ months then annual else annual * months / 12

/-! ### Permit clocks: Arts. II(E)–(F), III(E), VI(D) -/

/-- Art. II(E): "All Tow Truck Permits expire annually at midnight on January
31, regardless of the issue date." Months charged for a permit issued in month
`m` (1–12): the issue month, every later month, and January. Issued in
January, it expires that same January 31. -/
def towPermitMonths (m : Nat) : Nat := if m ≤ 1 then 1 else 14 - m

/-- Art. II(F): "Applications may be submitted to the HCSO between December 1
and January 31 of each year." -/
def inTowRenewalWindow (month : Nat) : Bool := month == 12 || month == 1

/-- Art. VI(D): a Vehicle Storage Facility Permit "expires annually on
December 1"; "If a renewal Application is submitted after the date of
expiration, the Permit shall not be renewed. However, a new Application may
be filed." The fee for keeping the lot permitted, by whether renewal was on time. -/
def vsfContinuationFee (onTime : Bool) : Option Nat :=
  if onTime then fee .storageLot .renewal else fee .storageLot .new

/-! ### Article VI: storage -/

/-- Art. VI(I)(1)–(2): the Law Enforcement Administrative Fee collected from
the Vehicle Owner, $27.50. -/
def administrativeFee : Nat := 27_50

/-- Art. VI(I)(1)–(2): the amount remitted to the Tow Management Company for
every vehicle, $22.00, wherever it was taken. -/
def remittedToTMC (_ : Destination) : Nat := 22_00

/-- Who collects the administrative fee, Art. VI(I): the VSF "rather than the
Towing Company" when the vehicle goes to a VSF, otherwise the Towing Company. -/
def collector : Destination → String
  | .vsf => "Vehicle Storage Facility"
  | .elsewhere => "Towing Company"

/-- What the collector keeps of the administrative fee. -/
def retained (d : Destination) : Nat := administrativeFee - remittedToTMC d

/-- Art. VI(F): notice to the registered owner and lienholder "not earlier
than 24 hours but not later than five calendar days after the date the
vehicle is received". Choice: five calendar days as 120 hours. -/
def noticeTimely (hoursAfterReceipt : Nat) : Bool :=
  24 ≤ hoursAfterReceipt && hoursAfterReceipt ≤ 5 * 24

/-- Art. VI(G): an attendant on duty 9:00 a.m. to 5:00 p.m., Monday through
Friday, holidays excluded. `weekday` 0 is Monday; `minute` after midnight. -/
def attendantRequired (weekday minute : Nat) (holiday : Bool) : Bool :=
  weekday < 5 && !holiday && 9 * 60 ≤ minute && minute < 17 * 60

/-- Art. VI(G): no Impoundment Fee unless all five steps are done (inventory,
safekeeping, registration information, protection of broken doors or
windows, an itemized written bill). -/
def mayChargeImpoundment (inventory safekeeping registration protection bill : Bool) : Bool :=
  inventory && safekeeping && registration && protection && bill

/-! ### Article X: freeway towing -/

/-- Art. X(G): "Tow Operators shall perform freeway tows ... at the rate of
$60.00 per tow." -/
def freewayRate : Nat := 60_00

/-- Art. X(G): "Abandoned vehicles and law enforcement tows not conducted
through the freeway towing program will be at a rate of $145.50." -/
def standardRate : Nat := 145_50

/-- Days of storage charged for a number of hours. Choice: each started
24-hour period is a day; the state Vehicle Storage Facility Act, to which
Note (4) defers, is not modelled. -/
def storageDays (hours : Nat) : Nat := (hours + 23) / 24

/-- Art. X(G), first paragraph: storage "will not be assessed for the first 48
hours the vehicle is stored". Read as a deduction: hours after the 48th. -/
def programChargedHours (hoursStored : Nat) : Nat := hoursStored - 48

/-- Art. X(G) item 2 (and X(B) item 2): an abandoned vehicle is stored "for
48 hours at no cost"; if not collected within the 48 hours, "the storage fees
will start at the time the vehicle arrived". -/
def abandonedChargedHours (hoursStored : Nat) : Nat :=
  if hoursStored ≤ 48 then 0 else hoursStored

/-- Storage fee at a daily rate (set by state law, Note 4) for charged hours. -/
def storageFee (dailyRate chargedHours : Nat) : Nat := dailyRate * storageDays chargedHours

/-- Art. X(G) item 2(b): "At no time will the owner of the vehicle be charged
for the tow service" of an abandoned vehicle under Tow and Go. -/
def ownerTowCharge (abandonedTowAndGo : Bool) : Nat :=
  if abandonedTowAndGo then 0 else standardRate

/-- Art. X(B) item 2(a): the storage lot "shall also attempt to contact the
registered owner by phone". -/
def phoneAttemptRequired_XB : Bool := true

/-- Art. X(G) item 2(a): the storage lot "may also attempt to contact the
registered owner by phone". -/
def phoneAttemptRequired_XG : Bool := false

/-- Art. X(C): persons authorized to tow a wrecked or stalled vehicle from a freeway. -/
def authorizedXC : Wrecker → Bool
  | .other => false
  | _ => true

/-- Art. X(D): "Except as provided in item (3) of subsection (B)", a violation
for any tow truck "not operated pursuant to items (1) or (2)" to tow from a
freeway. Reading: "(B)" means (C), the only list with an item (3). The
affirmative defenses (acting under an officer's direction, or a heavy-duty
wrecker summoned under Art. V(D)) are the two Bool arguments. -/
def violatesXD (w : Wrecker) (underOfficerDirection summonedHeavyDuty : Bool) : Bool :=
  match w with
  | .contractOperator | .calledByOfficer | .calledByOwnerArrivedFirst => false
  | .other => !(underOfficerDirection || summonedHeavyDuty)

/-! ## 3. Statements and proofs -/

/-- A heavy duty tow truck pays exactly what a tow truck pays, in every row. -/
theorem heavy_duty_same_as_tow_truck (a : Action) : fee .heavyDuty a = fee .towTruck a := by
  cases a <;> rfl

/-- Applying is free for everything that applies. -/
theorem applications_free (h : Holder) : fee h .application = some 0 ∨ fee h .application = none := by
  cases h <;> simp [fee]

/-- Every ID card row is $15. -/
theorem id_card_rows_all_15 (a : Action) (h : a ≠ .application) (h' : a ≠ .additionalInspection) :
    fee .idCard a = some 15_00 := by
  cases a <;> simp_all [fee]

/-- Renewing a tow truck permit is $48 cheaper than a new one. -/
theorem tow_renewal_saves_48 : fee .towTruck .new = (fee .towTruck .renewal).map (· + 48_00) := by
  decide

/-- **A storage lot's reinstatement is the tow truck figure**: $580, more than
twice its own renewal of $230. -/
theorem vsf_reinstatement_is_tow_figure :
    fee .storageLot .reinstatement = fee .towTruck .reinstatement
      ∧ fee .storageLot .reinstatement = some 580_00 ∧ fee .storageLot .renewal = some 230_00 := by
  decide

/-- **A storage lot loses nothing in fees by renewing late**: Art. VI(D) refuses
the renewal, but a new permit costs the same $230. -/
theorem vsf_lapse_costs_nothing : vsfContinuationFee false = vsfContinuationFee true := by decide

/-- The administrative fee in Art. VI(I) matches the Article VIII table. -/
theorem administrative_fee_consistent : administrativeFee = tableAdministrativeFee := rfl

/-- Whoever collects the administrative fee keeps $5.50 of it. -/
theorem collector_keeps_550 (d : Destination) : retained d = 5_50 := by
  cases d <;> rfl

/-- Proration never charges more than the annual fee. -/
theorem prorated_le_annual (annual months : Nat) : prorated annual months ≤ annual := by
  unfold prorated
  split
  · exact Nat.le_refl _
  · rename_i h
    have : annual * months ≤ annual * 12 := Nat.mul_le_mul_left _ (by omega)
    have := Nat.div_le_div_right (c := 12) this
    rwa [Nat.mul_div_cancel _ (by decide)] at this

/-- More months never cost less. -/
theorem prorated_monotone (annual m m' : Nat) (h : m ≤ m') :
    prorated annual m ≤ prorated annual m' := by
  unfold prorated
  split <;> split
  · exact Nat.le_refl _
  · omega
  · rename_i h1 h2
    have : annual * m ≤ annual * 12 := Nat.mul_le_mul_left _ (by omega)
    have := Nat.div_le_div_right (c := 12) this
    rwa [Nat.mul_div_cancel _ (by decide)] at this
  · exact Nat.div_le_div_right (Nat.mul_le_mul_left _ h)

/-- **A part month is a whole month**: a tow truck permit issued in February,
on any day, pays the full $628, though it runs less than a year. -/
theorem february_permit_pays_full :
    towPermitMonths 2 = 12 ∧ prorated 628_00 (towPermitMonths 2) = 628_00 := by
  decide

/-- Every month of issue gets between one and twelve months charged. -/
theorem tow_permit_months_range (m : Nat) (h1 : 1 ≤ m) (h2 : m ≤ 12) :
    1 ≤ towPermitMonths m ∧ towPermitMonths m ≤ 12 := by
  unfold towPermitMonths; split <;> omega

/-- Under the freeway program the tow is less than half the standard rate. -/
theorem freeway_less_than_half : 2 * freewayRate < standardRate := by decide

/-- The abandoned-vehicle rule never charges fewer hours than the program waiver. -/
theorem abandoned_never_cheaper (h : Nat) : programChargedHours h ≤ abandonedChargedHours h := by
  unfold programChargedHours abandonedChargedHours; split <;> omega

/-- **The 48-hour cliff.** Collected at hour 48 an abandoned vehicle owes no
storage; at hour 49 it owes three days. -/
theorem abandoned_cliff (rate : Nat) :
    storageFee rate (abandonedChargedHours 48) = 0
      ∧ storageFee rate (abandonedChargedHours 49) = 3 * rate := by
  constructor <;> simp [storageFee, abandonedChargedHours, storageDays, Nat.mul_comm]

/-- **The two waivers in Art. X(G) differ.** After 72 hours the first paragraph
charges one day; item 2 charges three. -/
theorem waiver_readings_differ (rate : Nat) (hr : 0 < rate) :
    storageFee rate (programChargedHours 72) = rate
      ∧ storageFee rate (abandonedChargedHours 72) = 3 * rate
      ∧ storageFee rate (programChargedHours 72) < storageFee rate (abandonedChargedHours 72) := by
  simp [storageFee, programChargedHours, abandonedChargedHours, storageDays]; omega

/-- The owner of an abandoned Tow and Go vehicle never pays for the tow. -/
theorem abandoned_tow_free : ownerTowCharge true = 0 := rfl

/-- **Art. X(B) and X(G) conflict** on whether the storage lot must telephone
the owner of an abandoned vehicle. -/
theorem phone_attempt_conflict : phoneAttemptRequired_XB ≠ phoneAttemptRequired_XG := by decide

/-- The Article VIII table sets no law enforcement tow maximum of its own. -/
theorem table_sets_no_tow_cap : lawEnforcementTowCapInTable = none := rfl

/-- Under the reading of Art. X(D), a tow is a violation only when the wrecker
is not authorized by Art. X(C) and neither defense applies. -/
theorem xd_matches_xc (w : Wrecker) (a b : Bool) :
    violatesXD w a b = (!authorizedXC w && !(a || b)) := by
  cases w <;> simp [violatesXD, authorizedXC]

/-- Only the five listed kinds of charge may be made. -/
theorem only_listed_charges (c : Charge) : permittedCharge c = false ↔ c = .other := by
  cases c <;> simp [permittedCharge]

/-- The notice window is four days wide (hours 24 to 120). -/
theorem notice_window (h : Nat) : noticeTimely h = true ↔ 24 ≤ h ∧ h ≤ 120 := by
  simp only [noticeTimely, Bool.and_eq_true, decide_eq_true_iff]

/-! ### Worked cases -/

-- A tow truck permit issued in December: December and January, 2/12 of $628, rounded down.
example : prorated 628_00 (towPermitMonths 12) = 104_66 := by decide
-- Issued in January: it expires that January 31, one month charged.
example : prorated 628_00 (towPermitMonths 1) = 52_33 := by decide
-- Ten and a half months: eleven months charged.
example : monthsCharged 10 true = 11 ∧ prorated 230_00 11 = 210_83 := by decide
-- A non-program law enforcement tow, the administrative fee and three days of
-- storage at a hypothetical $20 a day: $233.00.
example : standardRate + administrativeFee + storageFee 20_00 (3 * 24) = 233_00 := by decide
-- A freeway program tow stored 60 hours: twelve hours charged, one day.
example : storageDays (programChargedHours 60) = 1 := by decide
-- Renewing in December or January is on time; in November it is not.
example : inTowRenewalWindow 12 = true ∧ inTowRenewalWindow 1 = true
    ∧ inTowRenewalWindow 11 = false := by decide
-- Notice mailed 12 hours after receipt is too early; on day 3, on time; on day 6, late.
example : noticeTimely 12 = false ∧ noticeTimely 72 = true ∧ noticeTimely 144 = false := by decide
-- Tuesday 4:30 p.m. needs an attendant; Saturday noon does not.
example : attendantRequired 1 (16 * 60 + 30) false = true
    ∧ attendantRequired 5 (12 * 60) false = false := by decide
-- No itemized bill, no Impoundment Fee.
example : mayChargeImpoundment true true true true false = false := by decide
-- A wrecker that just showed up, with no officer's direction, violates Art. X(D).
example : violatesXD .other false false = true := by decide

/-! ### Citations -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(28, "A_Purpose_And_Scope"),
   (28, "F_Fees_And_Charges"),
   (28, "C_Application_Fee"),
   (28, "E_Expiration_Of_Permit/Chip"),
   (28, "F_Permit_Renewal"),
   (28, "C_Application_Fee,_Operators"),
   (28, "E_Expiration,_Renewal_And_Replacement_Of_ID_Card"),
   (28, "C_Application_Fee_(Heavy_Duty_Tow_Trucks)"),
   (28, "C_Application_Fee_(Vehicle_Storage_Facilities)"),
   (28, "D_Expiration_(Vehicle_Storage_Facilities)"),
   (28, "F_Notice_To_Registered_Owner_By_Storage_Lot_Operator_Pursuant_To_A_Law_Enforcement_Tow"),
   (28, "G_Storage_Lot_Operational_Rules_And_Regulations"),
   (28, "I_Allowable_Fees"),
   (28, "VIII_Fees_And_Charges"),
   (28, "X_Freeway_Towing"),
   (28, "B_Wrecked_Or_Stalled_Vehicle;_Traffic_Hazard"),
   (28, "C_Persons_Authorized"),
   (28, "D_Violations"),
   (28, "G_Rates")]

#guard countyCitesExist countyCites

/-- State sections the ordinance names as its authority (Art. I(A)–(B)). -/
def cites : List (Code × String) := [(.TN, "545.305"), (.TN, "545.306")]

#guard citesExist cites

end TxLaw.Harris.Rules.Towing
