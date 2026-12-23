import TxLaw.Harris.Rules.Core

/-!
# Harris County Code, Chapter 20: Food Establishments

The county's food establishment rules (Orders of 6-28-2016 and 11-15-2022),
read from the text as downloaded, in three passes:

1. **Types** – the permit classes, the lines of the Sec 11 fee table, and the
   facts the category definitions and the mobile-unit rules ask about.
2. **The text, clause by clause** – the fee table (Sec 11), the four permit
   categories it defines, the nonprofit exemption (3B), the temporary-permit
   deadline and per-booth rule (4C, 10B, 10D), late and missed-appointment
   fees, the certified food manager rule (4H), the plan-review trigger (4D),
   the mobile-unit measurements (9C, 9D, 9E/9H, 9J, 9L), the hearing clocks
   (5C, 6A) and the criminal penalty (Sec 7).
3. **Statements and proofs** – coverage of the fee table, monotonicity, and
   the places the text overlaps, leaves a gap or reads oddly.

Money is in cents. Lengths are in inches, except sign lettering, which Sec 9C
measures to the half inch ("one and a half (1½) inches"), so it is in half
inches. Distances in feet are converted to inches.

Findings stated below as theorems or comments:
* Category A covers any place where non-TCS food "is processed or prepared";
  Category B expressly includes slicing citrus garnishes and mixing crushed ice
  with syrup. A bar that does only that fits both (`garnish_fits_A_and_B`).
* A store selling only prepackaged non-TCS food beyond the "limited" kind fits
  none of A–D on a literal reading (`packaged_snacks_fit_no_category`).
* Sec 3B exempts nonprofits from the permit fee "with the exception of
  educational institutions/schools", which have their own $250 fee
  (`nonprofit_school_pays`). Ch. 43 Sec 3B goes the other way for school pools.
* Sec 11 lists a "Replacement Permit" ($40) and a "Duplicate Permit" ($20)
  without saying how they differ; ch. 43 charges $40 for "Duplicate or
  Replacement Permit".
* The GPS replacement fee ($300) is more than three times the GPS fee ($85).
* Sec 11 does not say what the late fees are late for, nor whether a fraction
  of a day counts as "up to 30 days" late (`lateFee`).
* Food handler certifications last two years (4I), but the food handler
  administrative fee is annual.
* "Category C" fee is $100 for a year at farmers' markets; Category D, also
  annual, is $265 – more than Category B's $165.
* Sec 4C makes a temporary application late if received less than 24 hours
  before the event; the untimely fee is exactly double the timely one.

Not modelled: application contents (4A), hearing procedure (5D–5E, 6B–6C),
reinstatement (5F–5G), injunctions (Sec 8), enforcement (Sec 12). This is a
reading aid, not legal advice.
-/

namespace TxLaw.Harris.Rules.FoodEstablishments

open TxLaw.Rules TxLaw.Harris.Rules

/-! ## 1. Types -/

/-- Each line of the Sec 11 fee table, in the order printed. -/
inductive FeeItem where
  | categoryA | categoryB | categoryC | categoryD | transitional30Day
  | mobileFoodUnit | roadsideFoodVendor | schools | servicingArea
  | gps | gpsReplacement | foodHandlerAdmin
  | temporaryTimely | temporaryUntimely
  | planReview | reinspection | expedite | replacementPermit | duplicatePermit
  | lateUpTo30 | late31Plus | missedAppointment
  | cfmClassroom | cfmOnline | foodHandlerClass
  deriving DecidableEq, Repr

/-- The permits a food establishment can hold under Sec 11. -/
inductive PermitClass where
  | categoryA | categoryB | categoryC | categoryD | transitional30Day
  | mobileFoodUnit | roadsideFoodVendor | schools | servicingArea
  /-- A temporary food establishment permit; `timely` per Sec 4C. -/
  | temporary (timely : Bool)
  deriving DecidableEq, Repr

/-- How much food preparation happens on site. -/
inductive Prep where
  /-- None at all. -/
  | none
  /-- Only "sliced citrus beverage garnishments or crushed ice mixed with a
  sugar water-based syrup" (named in Category B). -/
  | garnishOnly
  /-- Any other processing or preparation of unpackaged TCS or non-TCS food. -/
  | full
  deriving DecidableEq, Repr

/-- What the Sec 11 category definitions ask about a fixed establishment. -/
structure Establishment where
  prep : Prep := .none
  /-- "a commercial kitchen provided for use by multiple food establishments" -/
  sharedCommercialKitchen : Bool := false
  /-- Sells prepackaged TCS food. -/
  sellsPrepackagedTCS : Bool := false
  /-- Sells or serves "limited non-TCS foods". -/
  sellsLimitedNonTCS : Bool := false
  /-- Sells non-TCS food not shown to be "limited" (e.g. a full range of
  packaged snacks), without preparing it. -/
  sellsOtherNonTCS : Bool := false
  /-- "a farmer or food producer" at a PHS approved Farmers' Market. -/
  farmersMarketVendor : Bool := false
  /-- A state licensed manufacturer or cottage food operation giving samples or
  selling prepackaged food at a PHS approved Temporary Event. -/
  sampleVendor : Bool := false
  deriving DecidableEq, Repr

/-- A pushcart's measurements, in inches (Sec 9D). -/
structure Pushcart where
  width : Nat
  length : Nat
  /-- "including a unit's shade umbrella" -/
  height : Nat
  /-- Height of the bottom of the unit above the ground. -/
  clearance : Nat
  motorized : Bool := false
  deriving DecidableEq, Repr

/-- A mobile unit's business-name sign (Sec 9C). Letters in half inches. -/
structure Sign where
  letterHeightHalfInches : Nat
  letterWidthHalfInches : Nat
  sidesDisplayed : Nat
  permanentlyAffixed : Bool := true
  deriving DecidableEq, Repr

/-! ## 2. The text, clause by clause -/

/-- Sec 11, line by line, in cents. -/
def fee : FeeItem → Cents
  | .categoryA => 365_00
  | .categoryB => 165_00
  | .categoryC => 100_00
  | .categoryD => 265_00
  | .transitional30Day => 200_00
  | .mobileFoodUnit => 300_00
  | .roadsideFoodVendor => 135_00
  | .schools => 250_00
  | .servicingArea => 300_00
  | .gps => 85_00
  | .gpsReplacement => 300_00
  | .foodHandlerAdmin => 35_00
  | .temporaryTimely => 80_00
  | .temporaryUntimely => 160_00
  | .planReview => 150_00
  | .reinspection => 150_00
  | .expedite => 200_00
  | .replacementPermit => 40_00
  | .duplicatePermit => 20_00
  | .lateUpTo30 => 75_00
  | .late31Plus => 150_00
  | .missedAppointment => 100_00
  | .cfmClassroom => 100_00
  | .cfmOnline => 75_00
  | .foodHandlerClass => 10_00

/-- Every line of Sec 11, once each. -/
def allItems : List FeeItem :=
  [.categoryA, .categoryB, .categoryC, .categoryD, .transitional30Day,
   .mobileFoodUnit, .roadsideFoodVendor, .schools, .servicingArea,
   .gps, .gpsReplacement, .foodHandlerAdmin, .temporaryTimely, .temporaryUntimely,
   .planReview, .reinspection, .expedite, .replacementPermit, .duplicatePermit,
   .lateUpTo30, .late31Plus, .missedAppointment, .cfmClassroom, .cfmOnline,
   .foodHandlerClass]

/-- The fee line for each permit class. -/
def permitItem : PermitClass → FeeItem
  | .categoryA => .categoryA
  | .categoryB => .categoryB
  | .categoryC => .categoryC
  | .categoryD => .categoryD
  | .transitional30Day => .transitional30Day
  | .mobileFoodUnit => .mobileFoodUnit
  | .roadsideFoodVendor => .roadsideFoodVendor
  | .schools => .schools
  | .servicingArea => .servicingArea
  | .temporary true => .temporaryTimely
  | .temporary false => .temporaryUntimely

/-- Sec 3B: "A food establishment operated solely by a nonprofit organization
is exempt from the permitting fee requirement ..., with the exception of
educational institutions/schools". -/
def permitFee (c : PermitClass) (nonprofit : Bool) : Cents :=
  if nonprofit && c != .schools then 0 else fee (permitItem c)

/-- Sec 11, Category A: "any place where unpackaged TCS food or non-TCS is
processed or prepared, or a commercial kitchen provided for use by multiple
food establishments". Slicing a garnish is preparing non-TCS food. -/
def isCategoryA (e : Establishment) : Bool :=
  e.prep != .none || e.sharedCommercialKitchen

/-- Sec 11, Category B: "any place where only prepackaged TCS foods are sold
and/or limited non-TCS foods, including sliced citrus beverage garnishments or
crushed ice mixed with a sugar water-based syrup, are served or sold". "Only"
is read to shut out full preparation, a shared kitchen, and other non-TCS food. -/
def isCategoryB (e : Establishment) : Bool :=
  e.prep != .full && !e.sharedCommercialKitchen && !e.sellsOtherNonTCS &&
    (e.sellsPrepackagedTCS || e.sellsLimitedNonTCS || e.prep == .garnishOnly)

/-- Sec 11, Category C (Farmers' Market Vendor); Sec 10C. -/
def isCategoryC (e : Establishment) : Bool := e.farmersMarketVendor

/-- Sec 11, Category D (Food Sample Permit); Sec 10D. -/
def isCategoryD (e : Establishment) : Bool := e.sampleVendor

/-- How many of A–D an establishment fits. -/
def categoriesFitted (e : Establishment) : Nat :=
  [isCategoryA e, isCategoryB e, isCategoryC e, isCategoryD e].count true

/-- Sec 4H: a certified food manager is required unless the establishment
"handles only prepackaged food and does not prepare or package food". -/
def cfmRequired (e : Establishment) : Bool :=
  e.prep != .none || e.sharedCommercialKitchen

/-- Sec 4C: "Applications are considered late if not received at least 24 hours
prior to the start of the event." Sec 11 also treats "on-site issuance" as untimely. -/
def temporaryTimely (hoursBeforeEvent : Nat) (onSite : Bool) : Bool :=
  !onSite && 24 ≤ hoursBeforeEvent

/-- Secs 10B(1)–(2), 10D: a separate temporary or food sample permit for every
booth location, and for every business sharing a booth. -/
def temporaryTotal (timely : Bool) (businessBooths : Nat) : Cents :=
  businessBooths * fee (permitItem (.temporary timely))

/-- Sec 10B: a temporary permit covers "14 consecutive days or less". -/
def temporaryPermitCovers (consecutiveDays : Nat) : Bool := consecutiveDays ≤ 14

/-- Sec 11: "Late Fee up to 30 days" $75; "31 or more days late" $150.
**A choice:** 0 days late owes nothing; the text does not say whether part of a
day counts. -/
def lateFee (daysLate : Nat) : Cents :=
  if daysLate = 0 then 0
  else if daysLate ≤ 30 then fee .lateUpTo30
  else fee .late31Plus

/-- Sec 11: appointments "must be cancelled or rescheduled by 8 am on the day
prior". `daysBefore` counts calendar days before the appointment day;
`minuteOfDay` is when the cancellation came. "By 8 am" is read to include 8:00. -/
def cancelledInTime (daysBefore minuteOfDay : Nat) : Bool :=
  2 ≤ daysBefore || (daysBefore == 1 && minuteOfDay ≤ 8 * 60)

/-- Sec 11: the missed-appointment fee. -/
def missedAppointmentFee (attended : Bool) (daysBefore minuteOfDay : Nat) : Cents :=
  if attended || cancelledInTime daysBefore minuteOfDay then 0 else fee .missedAppointment

/-- Sec 4D: plans are required for a remodel of "at least 20 percent of the area
of the preparation and storage area or an increase in dining capacity". -/
def remodelNeedsPlans (percentOfPrepStorage : Nat) (diningIncrease : Bool) : Bool :=
  20 ≤ percentOfPrepStorage || diningIncrease

/-- Sec 4I: food handler certifications "are good for two years". In months. -/
def foodHandlerCertMonths : Nat := 24

/-- Sec 4K: a reapplication bar of "up to six months". In months. -/
def maxReapplyBarMonths : Nat := 6

/-- Sec 5C: business days to request a hearing on a denial, suspension or revocation. -/
def sec5CRequestDays : Nat := 3

/-- Sec 6A: business days to request a hearing on permit conditions. -/
def sec6ARequestDays : Nat := 5

/-- Secs 5C and 6A: the hearing "must be held within 15 business days". -/
def hearingDays : Nat := 15

/-- Sec 9C: letters "not less than six inches in height, not less than one and
a half (1½) inches in width, permanently affixed, and prominently displayed
upon at least two sides". -/
def signOk (s : Sign) : Bool :=
  12 ≤ s.letterHeightHalfInches && 3 ≤ s.letterWidthHalfInches && 2 ≤ s.sidesDisplayed
    && s.permanentlyAffixed

/-- Sec 9D: "shall not exceed four feet in width, eight feet in length, and
eight feet in height", bottom "at least six inches from the ground", "shall not
be motorized". -/
def pushcartOk (p : Pushcart) : Bool :=
  p.width ≤ 48 && p.length ≤ 96 && p.height ≤ 96 && 6 ≤ p.clearance && !p.motorized

/-- Secs 9E and 9H: written permission (property owner; restroom) is needed
unless the unit will be on the property for not "more than two hours". Minutes. -/
def needsPropertyPermission (minutesOnProperty : Nat) : Bool := 120 < minutesOnProperty

def needsRestroomPermission (minutesOnProperty : Nat) : Bool := 120 < minutesOnProperty

/-- Sec 9J: a unit "within 500 feet of a structure" needs a Fire Marshal
certificate. Inches; "within" read as inclusive. -/
def needsFireCertificate (inchesToStructure : Nat) : Bool := inchesToStructure ≤ 500 * 12

/-- Sec 9L: a unit that prepares food must be serviced "in the 24 hours
preceding each day of operation". -/
def servicedInTime (preparesOnUnit : Bool) (hoursSinceService : Nat) : Bool :=
  !preparesOnUnit || hoursSinceService ≤ 24

/-- What a new mobile food unit pays to start: permit and GPS (Secs 9A, 11). -/
def mobileStartCost : Cents := fee .mobileFoodUnit + fee .gps

/-- Sec 7: operating without a permit is a Class C misdemeanor (7B), each day a
separate offense (7C). Highest total fine, in cents, using Penal Code § 12.23. -/
def maxFineForDays (days : Nat) : Cents := days * (maxFine .classC * 100)

/-! ## 3. Statements and proofs -/

/-- The county provisions this file reads. -/
def countyCites : List (Nat × String) :=
  [(20, "Sec_3A_Permits_Required"), (20, "Sec_3B_Exemptions_From_Fees"),
   (20, "Sec_4C_Application_For_Temporary_Food_Establishment"),
   (20, "Sec_4D_Plans,_Specifications"), (20, "Sec_4H_Certified_Food_Manager"),
   (20, "Sec_4I_Two_Year_Certifications"), (20, "Sec_4K_Denial,_Revocation_Of_Certificates"),
   (20, "Sec_5C_Right_To_Request_A_Hearing"), (20, "Sec_6A_Right_To_Request_A_Hearing"),
   (20, "Sec_7A_Offense"), (20, "Sec_7B_Misdemeanor"), (20, "Sec_7C_Separate_Offenses"),
   (20, "Sec_9A_Permit,_Medallion,_And_GPS"), (20, "Sec_9B_Guidelines,_Mobile_Food_Units"),
   (20, "Sec_9C_Signage"), (20, "Sec_9D_Pushcarts"),
   (20, "Sec_9E_Permission_Of_Property_Owner"), (20, "Sec_9H_Restroom_Exception"),
   (20, "Sec_9J_Certificate_From_Fire_Marshal"), (20, "Sec_9L_Servicing_Areas"),
   (20, "Sec_10B_Temporary_Events"), (20, "Sec_10C_Farmers'_Market_Vendor"),
   (20, "Sec_10D_Food_Sample_Permit"), (20, "Sec_11_Fees")]

#guard countyCitesExist countyCites

/-- The state section relied on: the Class C ceiling. -/
def cites : List (Code × String) := [(.PE, "12.23")]

#guard citesExist cites

/-- The fee table is listed whole and once. -/
theorem allItems_complete (i : FeeItem) : i ∈ allItems := by
  cases i <;> decide

theorem allItems_nodup : allItems.Nodup := by decide

/-- Every line of Sec 11 is a positive amount no greater than $365. -/
theorem fees_bounded (i : FeeItem) : 10_00 ≤ fee i ∧ fee i ≤ 365_00 := by
  cases i <;> decide

/-- Category A is the dearest permit of all. -/
theorem categoryA_dearest (c : PermitClass) : permitFee c false ≤ fee .categoryA := by
  cases c with
  | temporary t => cases t <;> decide
  | _ => decide

/-- The category fees are not in letter order: A > D > B > C. -/
theorem category_fee_order :
    fee .categoryA > fee .categoryD ∧ fee .categoryD > fee .categoryB ∧
    fee .categoryB > fee .categoryC := by decide

/-- Sec 3B: a nonprofit pays no permit fee – unless it is a school. -/
theorem nonprofit_school_pays :
    permitFee .categoryA true = 0 ∧ permitFee .schools true = 250_00 := by decide

theorem nonprofit_exempt (c : PermitClass) (h : c ≠ .schools) : permitFee c true = 0 := by
  simp [permitFee, h]

/-- **Category A and B overlap.** A bar that only slices citrus garnishes is a
place where non-TCS food "is processed or prepared" (A) and serves "sliced citrus beverage
garnishments" (B). Sec 11 does not say which fee applies: $365 or $165. -/
theorem garnish_fits_A_and_B :
    let e : Establishment := { prep := .garnishOnly, sellsPrepackagedTCS := true }
    isCategoryA e = true ∧ isCategoryB e = true ∧ categoriesFitted e = 2 := by decide

/-- **A gap on a literal reading.** A store selling only prepackaged non-TCS food
that is not "limited" (a full snack aisle) prepares nothing, so is not A, and
sells no TCS food and no "limited" non-TCS food, so is not B. -/
theorem packaged_snacks_fit_no_category :
    categoriesFitted { sellsOtherNonTCS := true } = 0 := by decide

/-- Every Category A place needs a certified food manager under Sec 4H, and so
does a Category B bar that slices garnishes. -/
theorem categoryA_needs_cfm (e : Establishment) (h : isCategoryA e = true) :
    cfmRequired e = true := h

theorem garnish_bar_needs_cfm : cfmRequired { prep := .garnishOnly } = true := by decide

/-- A pure prepackaged-TCS shop is Category B and needs no certified food manager. -/
theorem prepackaged_shop_no_cfm :
    let e : Establishment := { sellsPrepackagedTCS := true }
    isCategoryB e = true ∧ cfmRequired e = false := by decide

/-- Sec 11: an untimely temporary permit costs exactly double a timely one. -/
theorem untimely_is_double : fee .temporaryUntimely = 2 * fee .temporaryTimely := rfl

/-- Sec 4C's 24-hour line: 24 hours ahead is timely, 23 is not. -/
theorem temporary_24_hour_line :
    temporaryTimely 24 false = true ∧ temporaryTimely 23 false = false ∧
    temporaryTimely 1000 true = false := by decide

/-- Secs 10B and 10D: the temporary charge rises with every booth. -/
theorem temporaryTotal_monotone (t : Bool) (a b : Nat) (h : a ≤ b) :
    temporaryTotal t a ≤ temporaryTotal t b := Nat.mul_le_mul_right _ h

/-- The two late-fee bands cover every day late exactly once, with no gap at 30/31. -/
theorem late_bands_partition (d : Nat) (h : 1 ≤ d) :
    (lateFee d = 75_00 ∧ d ≤ 30) ∨ (lateFee d = 150_00 ∧ 31 ≤ d) := by
  unfold lateFee
  repeat' split
  all_goals simp [fee] at *
  all_goals omega

/-- Paying later never costs less. -/
theorem lateFee_monotone (a b : Nat) (h : a ≤ b) : lateFee a ≤ lateFee b := by
  unfold lateFee
  repeat' split
  all_goals simp [fee]
  all_goals omega

/-- Cancelling at 8:00 the day before is in time; 8:01 is not. -/
theorem eight_am_line :
    missedAppointmentFee false 1 480 = 0 ∧ missedAppointmentFee false 1 481 = 100_00 := by
  decide

/-- Sec 4D: a 19 percent remodel with no new seats needs no plans; 20 percent does. -/
theorem remodel_threshold :
    remodelNeedsPlans 19 false = false ∧ remodelNeedsPlans 20 false = true ∧
    remodelNeedsPlans 0 true = true := by decide

/-- Sec 9D's limits are inclusive: a 4 × 8 × 8 ft cart six inches off the
ground passes; one inch more in any direction fails. -/
theorem pushcart_limits :
    pushcartOk { width := 48, length := 96, height := 96, clearance := 6 } = true ∧
    pushcartOk { width := 49, length := 96, height := 96, clearance := 6 } = false ∧
    pushcartOk { width := 48, length := 96, height := 96, clearance := 5 } = false := by decide

/-- A cart that passes still passes when made no larger and raised no lower. -/
theorem pushcart_smaller_ok (p q : Pushcart) (hp : pushcartOk p = true)
    (hw : q.width ≤ p.width) (hl : q.length ≤ p.length) (hh : q.height ≤ p.height)
    (hc : p.clearance ≤ q.clearance) (hm : q.motorized = false) : pushcartOk q = true := by
  simp only [pushcartOk, hm, Bool.not_false, Bool.and_true, Bool.and_eq_true,
    decide_eq_true_eq] at hp ⊢
  omega

/-- Secs 9E and 9H draw the two-hour line in the same place. -/
theorem permission_rules_agree (m : Nat) :
    needsPropertyPermission m = needsRestroomPermission m := rfl

/-- Sec 9C: lettering of 6 by 1½ inches on two sides is enough; 1 inch wide is not. -/
theorem sign_minimums :
    signOk { letterHeightHalfInches := 12, letterWidthHalfInches := 3, sidesDisplayed := 2 } = true ∧
    signOk { letterHeightHalfInches := 12, letterWidthHalfInches := 2, sidesDisplayed := 2 } = false
    := by decide

/-- Sec 6A gives two more business days to contest permit conditions than Sec 5C
gives to contest a suspension. -/
theorem conditions_appeal_longer : sec6ARequestDays = sec5CRequestDays + 2 := rfl

/-- Food handler certificates outlast two annual permit terms; Sec 4K's
reapplication bar is at most half a year. -/
theorem certificate_vs_bar : foodHandlerCertMonths = 2 * 12 ∧ maxReapplyBarMonths * 2 = 12 :=
  ⟨rfl, rfl⟩

/-- Sec 7: thirty days without a permit is thirty Class C offenses, up to $15,000. -/
theorem thirty_days_unpermitted : maxFineForDays 30 = 15_000_00 := by decide

/-! ### Worked cases -/

-- A taqueria: Category A, $365, needs a certified food manager.
example : isCategoryA { prep := .full } = true ∧ permitFee .categoryA false = 365_00 := by decide
-- A food truck's first year: $300 permit plus $85 GPS.
example : mobileStartCost = 385_00 := by decide
-- Two businesses sharing one booth, applying 2 days ahead: two permits, $160.
example : temporaryTotal (temporaryTimely 48 false) 2 = 160_00 := by decide
-- The same, applying on site: $320.
example : temporaryTotal (temporaryTimely 0 true) 2 = 320_00 := by decide
-- Renewal paid 45 days late: $150.
example : lateFee 45 = 150_00 := by decide
-- A nonprofit church kitchen (Category A): no permit fee.
example : permitFee .categoryA true = 0 := by decide
-- A truck parked 90 minutes at a lot 300 feet from a store: no owner
-- permission needed, but a Fire Marshal certificate is.
example : needsPropertyPermission 90 = false ∧ needsFireCertificate (300 * 12) = true := by
  decide
-- A truck serviced 30 hours before opening is out of compliance.
example : servicedInTime true 30 = false := by decide

end TxLaw.Harris.Rules.FoodEstablishments
