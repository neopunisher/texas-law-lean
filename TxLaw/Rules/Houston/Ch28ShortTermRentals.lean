import TxLaw.Rules.Core
import TxLaw.Houston.Gen
import TxLaw.Rules.Houston.Common

/-!
# Houston Code of Ordinances, Chapter 28, Article XXIII: short-term rentals

Written from the printed code (Supplement No. 92), §§ 28-721 to 28-742
(Ord. No. 2025-322, effective January 1, 2026): what a short-term rental is,
the certificate of registration, denial and revocation (including the listed
Penal Code convictions and the three-in-24-months rule), delisting by
platforms within ten business days, the operating rules (one-night minimum,
no special events, listings with the registration number, an emergency
contact who answers within an hour), and the $100–$500 daily fine.

What the text leaves open, each stated as a theorem:

* **Every rental is a conveyance of a leasehold?** § 28-736(b) voids the
  certificate "if the registrant sells or conveys any ownership or leasehold
  interest" in the property, and only a conveyance "for more than 30 days"
  calls for a new application. Read literally, renting the unit to a guest for
  a weekend (a lease of under 30 days) voids the certificate without anyone
  needing a new one (`literal_guest_voids`; `CaseLaw.leasehold`).
* **Occupancy limits that are not set.** § 28-741(b)(4)b. requires every
  listing to show "the maximum permitted occupancy limits"; the article sets
  none, so the figure must come from elsewhere (the Construction or Fire Code)
  (`occupancy_limit_unset`).
* **Renewal can lapse.** Renewal is "not more than 90 calendar days prior" to
  expiry (§ 28-731(e)) with no minimum lead time and no deadline for the
  director (`renewal_on_last_day`).
* **The 30-day line.** A stay of 29 nights is a short-term rental; 30 is not
  (`thirty_day_line`).

Not modelled: application contents (§ 28-731(b)), chapter 10, 30 and 39
duties incorporated by § 28-741(a), hotel occupancy taxes, and rules
(§ 28-743). A reading aid, not legal advice.
-/

namespace TxLaw.Rules.Houston.Ch28ShortTermRentals

open TxLaw.Rules TxLaw.Rules.Houston.Common

/-- The state law the article names. -/
def cites : List (Code × String) :=
  [(.TX, "156.001"), (.PE, "20A.02"), (.PE, "43.02"), (.PE, "43.021"), (.PE, "43.03"), (.PE, "43.04"),
   (.PE, "43.05"), (.PE, "22.02"), (.PE, "22.011"), (.PE, "22.021"), (.PE, "21.02"), (.PE, "43.25"),
   (.PE, "43.251"), (.PE, "42.01"), (.PE, "42.12")]

#guard citesExist cites

/-- The Houston sections this file writes out. -/
def houstonCites : List String :=
  ["28-721", "28-722", "28-723", "28-731", "28-732", "28-733", "28-734", "28-735", "28-736",
   "28-741", "28-742"]

#guard houstonCites.all fun l =>
  TxLaw.Houston.Gen.code.any fun ch => ch.sections.any fun s => s.label == l

/-! ## 1. Definition and offense: §§ 28-721 to 28-723 -/

/-- § 28-721 exclusions. -/
inductive Excluded where
  | boardingHome | bedAndBreakfast | hotel | lodgingFacility | alternateHousing
  | regulatedServices | leaseback
  deriving DecidableEq, Repr

/-- § 28-721 "Short-term rental": a dwelling unit rented "for a period of
less than 30 consecutive days". -/
def isShortTermRental (dwelling : Bool) (nights : Nat) (excl : List Excluded) : Bool :=
  dwelling && nights < 30 && excl.isEmpty

/-- § 28-722(a): operating, renting, leasing or advertising without a
certificate. -/
def registrationOffense (str registered : Bool) : Bool := str && !registered

/-- § 28-723(a): "not less than $100.00 and not more than $500.00 for each
violation", each day separate. -/
def fineOk (f : Cents) : Bool := inRange (dollars 100) (dollars 500) f
def maxFine (violations days : Nat) : Cents := perDay (dollars 500 * violations) days

/-! ## 2. Certificates: §§ 28-731 to 28-736 -/

/-- § 28-731(c): changes within 15 calendar days; (e) renewal "not more than
90 calendar days prior". -/
def supplementTimely (days : Nat) : Bool := days ≤ 15
def renewalTimely (daysBefore : Nat) : Bool := daysBefore ≤ 90
/-- The article's deadline for acting on a renewal: none. -/
def directorDeadline : Option Nat := none

/-- § 28-733(a) grounds. -/
inductive Ground where
  | error | falseInfo | noSupplement | hotTax
  | twoAbatements | twoNoiseConvictions | listedConviction
  deriving DecidableEq, Repr

/-- § 28-733(a)(5), (6): two abatements; two chapter 30 convictions from
citations on two occasions within twelve months. -/
def twoAbatements (n : Nat) : Bool := 2 ≤ n
-- unlike Common.plusMonths, twelve months is a flat 365 days.
def noiseGround (citationDays : List Nat) (convictions : Nat) : Bool :=
  2 ≤ convictions && citationDays.any fun a => citationDays.any fun b => a < b && b - a < 365

/-- § 28-733(b): three revocations of one owner's certificates "within any
consecutive twenty-four (24) month period". Months of revocation. -/
def portfolioRevocable (months : List Nat) : Bool :=
  months.any fun s => 3 ≤ (months.filter fun m => s ≤ m && m < s + 24).length

/-- § 28-733(d): a one-year bar after revocation for grounds (2)–(7) or (b),
not for (1) error. -/
-- unlike Common.plusYears, one year is a flat 365 days.
def barred (g : Ground) (daysSince : Nat) : Bool := g != .error && daysSince < 365

/-- § 28-734: platforms delist "within ten (10) business days". -/
def delistTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 28-735: hearing request "within 20 calendar days"; decision mailed "in
no event more than 30 calendar days" after the hearing. -/
def appealTimely (days : Nat) : Bool := days ≤ 20

/-- § 28-736(b): the certificate is void on conveying any ownership or
leasehold interest; a new application is needed for a conveyance "for more
than 30 days". -/
def voided (conveysInterest : Bool) : Bool := conveysInterest
def newApplicationNeeded (conveysInterest : Bool) (days : Nat) : Bool := conveysInterest && 30 < days

/-! ## 3. Operation: §§ 28-741, 28-742 -/

/-- § 28-741(b). -/
structure Operation where
  nights : Nat
  hotPaid : Bool
  specialEventAdvertised : Bool
  listingShowsNumber : Bool
  listingShowsOccupancy : Bool
  contactResponseMinutes : Nat
  certificatePosted : Bool

def operationOk (o : Operation) : Bool :=
  1 ≤ o.nights && o.hotPaid && !o.specialEventAdvertised && o.listingShowsNumber &&
    o.listingShowsOccupancy && o.contactResponseMinutes ≤ 60 && o.certificatePosted

/-- § 28-742(b): a platform may not list a unit without a registration number. -/
def platformMayList (hasNumber : Bool) : Bool := hasNumber

/-- The occupancy limit the article itself sets: none. -/
def articleOccupancyLimit : Option Nat := none

/-! ## 4. Statements and proofs -/

theorem literal_guest_voids : voided true = true ∧ newApplicationNeeded true 3 = false := by decide

theorem occupancy_limit_unset : articleOccupancyLimit = none := rfl

theorem renewal_on_last_day : renewalTimely 0 = true ∧ directorDeadline = none := by decide

theorem thirty_day_line : isShortTermRental true 29 [] = true ∧ isShortTermRental true 30 [] = false := by
  decide

/-- Three revocations in months 1, 12 and 24 qualify; 1, 12 and 25 do not. -/
example : portfolioRevocable [1, 12, 24] = true ∧ portfolioRevocable [1, 12, 25] = false := by decide

/-- Revocation for error carries no waiting period. -/
example : barred .error 10 = false ∧ barred .falseInfo 364 = true ∧ barred .falseInfo 365 = false := by
  decide

/-- An emergency contact who answers in 61 minutes breaks § 28-741(b)(5). -/
example : operationOk ⟨2, true, false, true, true, 61, true⟩ = false ∧
    operationOk ⟨2, true, false, true, true, 60, true⟩ = true := by decide

theorem fine_within_cap (f : Cents) (h : fineOk f = true) : f ≤ dollars 500 := by
  simp only [fineOk, inRange, Bool.and_eq_true] at h
  exact of_decide_eq_true h.2

/-- So every lawful fine is within the ordinary Local Government Code § 54.001(b) cap. -/
example (f : Cents) (h : fineOk f = true) : withinStateCap .ordinary f = true :=
  decide_eq_true (fine_within_cap f h)

namespace CaseLaw

def leasehold : OpenQuestion where
  sections := [(.TX, "156.001")]
  question := "Houston Code § 28-736(b) voids a certificate if the registrant 'conveys any ... \
    leasehold interest' in the property. Does renting the short-term rental to a guest convey a \
    leasehold interest, or is a guest stay a license outside the clause?"
  assumed := "Modelled literally as an input (`voided`); the intended reading is likely a \
    license."

theorem leasehold_settled : Settled leasehold := sorry

end CaseLaw

end TxLaw.Rules.Houston.Ch28ShortTermRentals
