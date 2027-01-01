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
  interest" in the property. A new application is called for by "any change in
  ownership", "including but not limited to" a conveyance of an interest "for
  more than 30 days". Read literally, renting the unit to a guest for a weekend
  (a lease of under 30 days, no change in ownership) voids the certificate
  without anyone needing a new one (`literal_guest_voids`;
  `CaseLaw.leasehold`).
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

/-- § 28-733(a) grounds, and (b)'s revocation of an owner's remaining
certificates. -/
inductive Ground where
  | error | falseInfo | noSupplement | hotTax
  | twoAbatements | twoNoiseConvictions | listedConviction
  | portfolio
  deriving DecidableEq, Repr

/-- § 28-733(a)(5): "Two or more instances" of the City removing or abating a
nuisance. -/
def twoAbatements (n : Nat) : Bool := 2 ≤ n

/-- A citation at the property for a chapter 30 violation. -/
structure NoiseCitation where
  day : Day
  convicted : Bool

/-- § 28-733(a)(6): citations "issued over two separate occasions within a
twelvemonth period ..., resulting in two or more convictions". The convictions
counted are those the citations of that period resulted in. -/
def noiseGround (citations : List NoiseCitation) : Bool :=
  citations.any fun s =>
    let period := citations.filter fun c =>
      decide (s.day ≤ c.day) && decide (c.day < plusMonths s.day 12)
    period.any (fun c => c.day.n != s.day.n) && 2 ≤ (period.filter (·.convicted)).length

/-- § 28-733(b): three revocations of one owner's certificates "within any
consecutive twenty-four (24) month period". Months of revocation. -/
def portfolioRevocable (months : List Nat) : Bool :=
  months.any fun s => 3 ≤ (months.filter fun m => s ≤ m && m < s + 24).length

/-- § 28-733(d): after revocation for grounds (2)–(7) or (b), not for (1) error,
ineligible "for the same short-term rental property" for "the one-year period
following the date" of revocation. The year is a calendar year (§ 1-2), and its
last day, the anniversary, is inside the period. -/
def barred (g : Ground) (sameProperty : Bool) (revoked applied : Day) : Bool :=
  g != .error && sameProperty && decide (applied ≤ plusYears revoked 1)

/-- An earlier revocation of the applicant's certificate. -/
structure Revocation where
  ground : Ground
  sameProperty : Bool
  revoked : Day

/-- What § 28-732(b) asks about an application. -/
structure Application where
  /-- (1) information "false, misleading, incorrect, or incomplete" -/
  infoDefective : Bool
  /-- (2) not a complete application, or reasonably requested information withheld -/
  incompleteOrWithheld : Bool
  /-- (3) proof of hotel occupancy tax registration or remittance shown -/
  hotProofShown : Bool
  /-- (4) a former registrant's revocation, if any -/
  revocation : Option Revocation
  filed : Day

/-- § 28-732(b): "The director may deny ... for any of the following reasons". -/
inductive DenialReason where
  | defectiveInfo | incomplete | noHotTaxProof | waitingPeriod
  deriving DecidableEq, Repr

def denialReasons (a : Application) : List DenialReason :=
  (if a.infoDefective then [.defectiveInfo] else []) ++
  (if a.incompleteOrWithheld then [.incomplete] else []) ++
  (if !a.hotProofShown then [.noHotTaxProof] else []) ++
  (if a.revocation.any fun r => barred r.ground r.sameProperty r.revoked a.filed
    then [.waitingPeriod] else [])

/-- Whether the director may deny; "may", so a reason does not compel denial. -/
def mayDeny (a : Application) : Bool := !(denialReasons a).isEmpty

/-- § 28-734: platforms delist "within ten (10) business days". -/
def delistTimely (businessDays : Nat) : Bool := businessDays ≤ 10

/-- § 28-735: hearing request "within 20 calendar days"; decision mailed "in
no event more than 30 calendar days" after the hearing. -/
def appealTimely (days : Nat) : Bool := days ≤ 20

/-- § 28-736(b): the certificate is void on conveying any ownership or
leasehold interest; "Any change in ownership ..., including but not limited to
the sale or conveyance of any ownership or leasehold interest therein for more
than 30 days", requires the new holder to apply. `days` is the term of a
conveyed interest and matters only where ownership does not change. -/
def voided (conveysInterest : Bool) : Bool := conveysInterest
def newApplicationNeeded (changeInOwnership conveysInterest : Bool) (days : Nat) : Bool :=
  changeInOwnership || (conveysInterest && 30 < days)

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
  /-- (5) "available by phone at all times" while any occupants are on the premises -/
  contactAlwaysAvailable : Bool
  /-- (5) "authorized to make decisions regarding the premises" -/
  contactAuthorized : Bool
  /-- (5) takes "reasonable actions to resolve the emergency condition" -/
  contactActsReasonably : Bool
  /-- (5) contacts' names and telephone numbers posted conspicuously -/
  contactsPosted : Bool

def operationOk (o : Operation) : Bool :=
  1 ≤ o.nights && o.hotPaid && !o.specialEventAdvertised && o.listingShowsNumber &&
    o.listingShowsOccupancy && o.contactResponseMinutes ≤ 60 && o.certificatePosted &&
    o.contactAlwaysAvailable && o.contactAuthorized && o.contactActsReasonably && o.contactsPosted

/-- § 28-742(b): a platform may not list a unit without a registration number. -/
def platformMayList (hasNumber : Bool) : Bool := hasNumber

/-- The occupancy limit the article itself sets: none. -/
def articleOccupancyLimit : Option Nat := none

/-! ## 4. Statements and proofs -/

theorem literal_guest_voids :
    voided true = true ∧ newApplicationNeeded false true 3 = false := by decide

/-- An outright sale needs a new application; so does a 31-day lease. -/
example : newApplicationNeeded true true 0 = true ∧ newApplicationNeeded false true 31 = true ∧
    newApplicationNeeded false true 30 = false := by decide

theorem occupancy_limit_unset : articleOccupancyLimit = none := rfl

theorem renewal_on_last_day : renewalTimely 0 = true ∧ directorDeadline = none := by decide

theorem thirty_day_line : isShortTermRental true 29 [] = true ∧ isShortTermRental true 30 [] = false := by
  decide

/-- Three revocations in months 1, 12 and 24 qualify; 1, 12 and 25 do not. -/
example : portfolioRevocable [1, 12, 24] = true ∧ portfolioRevocable [1, 12, 25] = false := by decide

/- Revocation for error carries no waiting period; the anniversary is still
barred, the next day is not; a span holding 29 February is a calendar year; a
(b) revocation bars too; another property is not barred. -/
#guard !barred .error true (date 2026 12 23) (date 2027 1 2)
#guard barred .falseInfo true (date 2026 12 23) (date 2027 12 23)
#guard !barred .falseInfo true (date 2026 12 23) (date 2027 12 24)
#guard barred .falseInfo true (date 2027 3 1) (date 2028 3 1)
#guard barred .portfolio true (date 2026 12 23) (date 2027 6 1)
#guard !barred .falseInfo false (date 2026 12 23) (date 2027 6 1)

/- Two dismissed citations close together do not borrow the convictions of two
others years apart; two convicted citations within twelve months suffice. -/
#guard !noiseGround [⟨date 2026 1 1, false⟩, ⟨date 2026 1 11, false⟩, ⟨date 2031 1 1, true⟩,
  ⟨date 2036 1 1, true⟩]
#guard noiseGround [⟨date 2026 1 1, true⟩, ⟨date 2026 12 31, true⟩]
#guard !noiseGround [⟨date 2026 1 1, true⟩, ⟨date 2027 1 1, true⟩]
#guard !noiseGround [⟨date 2026 1 1, true⟩, ⟨date 2026 1 1, true⟩]

/- No hotel-tax proof is by itself a reason to deny; a clean application gives none. -/
#guard denialReasons ⟨false, false, false, none, date 2027 1 5⟩ == [.noHotTaxProof]
#guard !mayDeny ⟨false, false, true, none, date 2027 1 5⟩
#guard denialReasons ⟨false, false, true, some ⟨.hotTax, true, date 2026 12 23⟩, date 2027 1 5⟩
  == [.waitingPeriod]

/-- An emergency contact who answers in 61 minutes breaks § 28-741(b)(5); so
does posting no contacts, or a contact not always reachable. -/
example : operationOk ⟨2, true, false, true, true, 61, true, true, true, true, true⟩ = false ∧
    operationOk ⟨2, true, false, true, true, 60, true, true, true, true, true⟩ = true ∧
    operationOk ⟨2, true, false, true, true, 60, true, true, true, true, false⟩ = false ∧
    operationOk ⟨2, true, false, true, true, 60, true, false, true, true, true⟩ = false := by decide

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
