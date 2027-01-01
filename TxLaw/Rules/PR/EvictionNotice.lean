import TxLaw.Rules.Core

/-!
# Property Code § 24.005: notice to vacate before an eviction suit

Written from the official text as downloaded (current through the 89th
Legislature, 2025; the version in force from 1 January 2026, as amended by
S.B. 38): the facts asked about, the text subsection by subsection, what follows.

Before a landlord files a forcible detainer suit, the landlord gives written
notice to vacate: at least three days, which a tenant's lease may shorten or lengthen (not for a
forcible entrant's tenant), and at least 30 days for a residential tenant of a
building bought at a tax or trustee's foreclosure sale who paid on time and whom
the purchaser will not keep. The form depends on why: nonpayment alone, for a tenant never late before
the month of the notice, needs a notice to pay rent or vacate. The notice is
delivered by one of the (f-3) methods, or actually received.

Modelled: the length of notice ((a), (b), (c)) and when (b) counts rent as
timely; notice to a forcible entrant ((d)); the form of notice ((a)); the
delivery methods ((f-3), (f-4)); the earliest day suit may be filed, with the
weekend and holiday rule of Gov't Code § 311.014(b).

Not modelled: the tenancy termination requirements of § 91.001 for a holdover;
federal notice periods and the writ-of-possession wait
((c-1)); concurrent response periods ((e)); the text in force before 1 January
2026, which had different delivery rules in the repealed (f), (f-1), (f-2), (g),
(h), (i); the content of a "notice to pay rent or vacate". This is a reading aid,
not legal advice.
-/

namespace TxLaw.Rules.PR.EvictionNotice

open TxLaw.Rules

/-! ## 1. Types -/

/-- Who the occupant is. -/
inductive Occupant where
  /-- (a): "a tenant under a written lease or oral rental agreement" who defaults or
  holds over -/
  | leaseTenant
  /-- (b): "a tenant at will or by sufferance" -/
  | atWillOrSufferance
  /-- (c): "a tenant of a person who acquired possession by forcible entry" -/
  | tenantOfForcibleEntrant
  /-- (d): the occupant's own entry "was a forcible entry under Section 24.001" -/
  | forcibleEntrant
  deriving DecidableEq, Repr

/-- Why the landlord ends the right of possession, for the form of notice in (a). -/
inductive Ground where
  /-- "terminated based solely on nonpayment of rent" -/
  | nonpaymentOnly
  /-- Any other ground, or nonpayment with another ground. -/
  | other
  deriving DecidableEq, Repr

/-- How a notice reached the tenant, for (f-3). -/
inductive Delivery where
  /-- (f-3)(1) "mail, including first class mail, registered mail, certified mail,
  or a delivery service" -/
  | mail
  /-- (f-3)(2) "delivery to the inside of the premises, in a conspicuous place" -/
  | insidePremises
  /-- (f-3)(3) "hand delivery to any tenant of the premises who is 16 years of age
  or older" (the age of the tenant who received it) -/
  | hand (recipientAge : Nat)
  /-- (f-3)(4) "if the parties have agreed in writing, electronic communication" -/
  | electronic (agreedInWriting : Bool)
  /-- Anything else, such as posting on the outside of the door. -/
  | other
  deriving DecidableEq, Repr

/-- The form the notice took. -/
inductive Form where
  | payOrVacate | vacate
  deriving DecidableEq, Repr

/-- What § 24.005 asks about a notice. -/
structure Facts where
  occupant : Occupant
  ground : Ground := .other
  /-- (a): "was not late or delinquent in paying rent to the landlord before the
  month in which the notice is given" -/
  notLateBeforeNoticeMonth : Bool := false
  /-- "unless the parties have contracted for a shorter or longer notice period in a
  written lease or agreement", in days. (a), (b) -/
  contractedDays : Option Nat := none
  /-- (b): the building "is purchased at a tax foreclosure sale or a trustee's
  foreclosure sale". -/
  foreclosureSale : Bool := false
  /-- The sale was "under a lien superior to the tenant's lease". (b) -/
  lienSuperiorToLease : Bool := false
  /-- The tenant is a residential tenant. (b) -/
  residential : Bool := false
  /-- "the tenant timely pays rent", apart from the two ways below. (b) -/
  timelyPaysRent : Bool := false
  /-- During the month of the sale the tenant paid that month's rent to the
  landlord "before receiving any notice that a foreclosure sale is scheduled
  during the month". (b) -/
  paidLandlordBeforeSaleNotice : Bool := false
  /-- The day the tenant received "a written notice of the name and address of the
  purchaser that requests payment". (b) -/
  paymentRequestReceived : Option Day := none
  /-- The day the tenant paid that month's rent to the foreclosing lienholder or
  the purchaser. (b) -/
  paidPurchaserOn : Option Day := none
  /-- "otherwise in default under the tenant's lease after foreclosure". (b) -/
  otherwiseInDefault : Bool := false
  /-- "the purchaser chooses not to continue the lease". (b) -/
  purchaserEndsLease : Bool := false
  /-- (d): the deadline to vacate the notice names; `none` if it says to vacate
  immediately. -/
  vacateBy : Option Day := none
  /-- The form of the notice given. -/
  form : Form := .vacate
  /-- How the notice was delivered. -/
  delivery : Delivery := .mail
  /-- The tenant "actually receives the notice". (f-4) -/
  actuallyReceived : Bool := false
  /-- The day the notice was given. For a mailed notice the caller supplies the
  day relied on; see `CaseLaw.mailedNoticeDay`. -/
  noticeGiven : Day
  deriving DecidableEq, Repr

/-! ## 2. The text, subsection by subsection -/

/-- (b), third sentence, and the fifth-day rule, which rolls past a weekend or
holiday (Gov't Code § 311.014(b)). -/
def timelyRent (holiday : Holidays) (f : Facts) : Bool :=
  f.timelyPaysRent || f.paidLandlordBeforeSaleNotice ||
    match f.paymentRequestReceived, f.paidPurchaserOn with
    | some received, some paid =>
        decide (paid ≤ (received.plus 5).rollPast fun d => isWeekend d || holiday d)
    | _, _ => false

/-- (b), second sentence: the 30-day foreclosure-purchaser rule applies.
**A choice:** it reaches a residential tenant with a lease whether (a) or (b)
otherwise describes the occupancy; see `CaseLaw.whoGetsThirtyDays`. -/
def foreclosurePurchaser (holiday : Holidays) (f : Facts) : Bool :=
  (f.occupant == .leaseTenant || f.occupant == .atWillOrSufferance) && f.foreclosureSale &&
    f.lienSuperiorToLease && f.residential && timelyRent holiday f && !f.otherwiseInDefault &&
    f.purchaserEndsLease

/-- Days of written notice required. (a), (b): three, "unless the parties have
contracted for a shorter or longer notice period"; (b): "at least 30 days" for the
foreclosure purchaser; (c): "at least three days", with no contract exception.
**A choice:** a lease cannot shorten the 30 days, and a longer contracted period
still applies; see `CaseLaw.leaseShortensForeclosure30`. No period is computed for
(d). -/
def requiredDays (holiday : Holidays) (f : Facts) : Option Nat :=
  match f.occupant with
  | .forcibleEntrant => none
  | .tenantOfForcibleEntrant => some 3
  | _ => if foreclosurePurchaser holiday f then some (max 30 (f.contractedDays.getD 30))
      else some (f.contractedDays.getD 3)

/-- (a): the form of notice. "shall be given in the form of a notice to pay rent or
vacate" for a tenant whose right ends "solely on nonpayment of rent" and who was not
late before the month of the notice; otherwise either form "may" be used. -/
def formOk (f : Facts) : Bool :=
  match f.occupant with
  | .leaseTenant =>
      if f.ground == .nonpaymentOnly && f.notLateBeforeNoticeMonth then f.form == .payOrVacate
      else true
  | _ => true

/-- (f-3), (f-4): the notice was delivered by a listed method, or actually received. -/
def deliveryOk (f : Facts) : Bool :=
  f.actuallyReceived ||
    match f.delivery with
    | .mail | .insidePremises => true
    | .hand age => 16 ≤ age
    | .electronic agreed => agreed
    | .other => false

/-- The last day of the notice period: the day of the notice is excluded and the
last day included, and a last day on a weekend or holiday rolls forward (Gov't
Code § 311.014(a)–(b)). -/
def lastNoticeDay (holiday : Holidays) (f : Facts) : Option Day :=
  (requiredDays holiday f).map fun n =>
    (f.noticeGiven.plus n).rollPast fun d => isWeekend d || holiday d

/-- The earliest day a suit may be filed. **A choice:** the tenant has the whole of
the last notice day, so suit is the day after it; see `CaseLaw.dayOfDeliveryCounts`.
For (d), the day of the notice, or the deadline it names; see
`CaseLaw.forcibleEntryDeadline`. -/
def earliestFiling (holiday : Holidays) (f : Facts) : Option Day :=
  match f.occupant with
  | .forcibleEntrant => some ((f.vacateBy.getD f.noticeGiven).later f.noticeGiven)
  | _ => (lastNoticeDay holiday f).map fun d => d.plus 1

/-- May the landlord file on `d`? Notice period run, form and delivery right. An
oral notice under (d) is given as `actuallyReceived`. -/
def mayFile (holiday : Holidays) (f : Facts) (d : Day) : Bool :=
  match earliestFiling holiday f with
  | some e => e ≤ d && formOk f && deliveryOk f
  | none => false

/-! ## 3. Citations -/

/-- The sections this file reads. -/
def cites : List (Code × String) := [(.PR, "24.005"), (.PR, "24.001"), (.PR, "91.001"), (.GV, "311.014")]

-- Executable check, not a kernel proof: every section cited above is in the corpus.
#guard citesExist cites

/-! ## 4. Statements and proofs -/

/-- A month-to-month tenant, notice mailed on Monday 4 January 2027. -/
def basic : Facts := { occupant := .leaseTenant, noticeGiven := date 2027 1 4 }

/-- Three days end on the 7th; suit on the 8th, not the 7th. -/
example : mayFile noHolidays basic (date 2027 1 8) = true ∧
    mayFile noHolidays basic (date 2027 1 7) = false := by decide

/-- Notice on Thursday the 7th: the third day is Sunday the 10th, so the period
runs through Monday the 11th. -/
example : earliestFiling noHolidays { basic with noticeGiven := date 2027 1 7 }
    = some (date 2027 1 12) := by decide

/-- A lease that sets one day shortens it; one that sets ten lengthens it. -/
example : requiredDays noHolidays { basic with contractedDays := some 1 } = some 1 ∧
    requiredDays noHolidays { basic with contractedDays := some 10 } = some 10 := by decide

/-- A forcible entrant's tenant gets three days whatever any lease says. -/
example : requiredDays noHolidays
    { basic with occupant := .tenantOfForcibleEntrant, contractedDays := some 1 } = some 3 := by
  decide

/-- A forcible entrant told to leave at once may be sued that day. -/
example : mayFile noHolidays
    { basic with occupant := .forcibleEntrant, actuallyReceived := true } (date 2027 1 4)
    = true := by decide

/-- The foreclosure purchaser needs 30 days, though the lease says 3. -/
def foreclosure : Facts :=
  { occupant := .atWillOrSufferance, foreclosureSale := true, lienSuperiorToLease := true,
    residential := true, timelyPaysRent := true, purchaserEndsLease := true,
    contractedDays := some 3, noticeGiven := date 2027 1 4 }

example : requiredDays noHolidays foreclosure = some 30 ∧
    requiredDays noHolidays { foreclosure with contractedDays := some 60 } = some 60 := by decide

/-- Without the foreclosure conditions it is the ordinary three days. -/
example : requiredDays noHolidays { foreclosure with otherwiseInDefault := true } = some 3 ∧
    requiredDays noHolidays { foreclosure with timelyPaysRent := false } = some 3 := by decide

/-- Rent paid to the purchaser on the fifth day after the request is timely. -/
example : requiredDays noHolidays
    { foreclosure with
      timelyPaysRent := false, paymentRequestReceived := some (date 2027 1 4),
      paidPurchaserOn := some (date 2027 1 9) } = some 30 := by decide

/-- Nonpayment alone, tenant never late before the month: only a pay-or-vacate notice. -/
def paying : Facts :=
  { basic with ground := .nonpaymentOnly, notLateBeforeNoticeMonth := true }

example : formOk paying = false ∧ formOk { paying with form := .payOrVacate } = true := by decide

/-- A tenant who was late before may get either form. -/
example : formOk { paying with notLateBeforeNoticeMonth := false } = true := by decide

/-- Delivery: mail and inside-the-premises work, posting outside does not, unless the
tenant actually received it. -/
example : deliveryOk basic = true ∧ deliveryOk { basic with delivery := .other } = false ∧
    deliveryOk { basic with delivery := .other, actuallyReceived := true } = true := by decide

/-- Hand delivery needs a tenant who is 16 or older; electronic delivery needs a
written agreement. -/
example : deliveryOk { basic with delivery := .hand 15 } = false ∧
    deliveryOk { basic with delivery := .hand 16 } = true ∧
    deliveryOk { basic with delivery := .electronic false } = false ∧
    deliveryOk { basic with delivery := .electronic true } = true := by decide

/-- A forcible entrant gets no computed period: (d) asks for oral or written notice, by
an immediate or later deadline. -/
theorem forcible_entrant_has_no_period (holiday : Holidays) (f : Facts)
    (h : f.occupant = .forcibleEntrant) : requiredDays holiday f = none := by
  simp [requiredDays, h]

/-- The foreclosure purchaser's period is never less than 30 days. -/
theorem foreclosure_at_least_30 (holiday : Holidays) (f : Facts)
    (h : foreclosurePurchaser holiday f = true) :
    ∃ n, requiredDays holiday f = some n ∧ 30 ≤ n := by
  have h1 : f.occupant ≠ .forcibleEntrant := by
    intro e; simp [foreclosurePurchaser, e] at h
  have h2 : f.occupant ≠ .tenantOfForcibleEntrant := by
    intro e; simp [foreclosurePurchaser, e] at h
  refine ⟨max 30 (f.contractedDays.getD 30), ?_, Nat.le_max_left _ _⟩
  cases ho : f.occupant <;> simp_all [requiredDays]

/-! ## 5. What the text leaves open -/

namespace CaseLaw

/-- `requiredDays`. -/
def leaseShortensForeclosure30 : OpenQuestion where
  sections := [(.PR, "24.005")]
  question := "Subsection (b) lets the parties contract for a shorter or longer notice \
    period, then gives a foreclosure purchaser 'at least 30 days'. Can a lease signed \
    before the foreclosure shorten the 30 days?"
  assumed := "No: the 30 days is a floor for that purchaser, and a longer contracted \
    period still applies (`requiredDays`)."

theorem leaseShortensForeclosure30_settled : Settled leaseShortensForeclosure30 := sorry

/-- `earliestFiling`. -/
def dayOfDeliveryCounts : OpenQuestion where
  sections := [(.PR, "24.005")]
  question := "A landlord must give 'at least three days' written notice ... before the \
    landlord files'. If the notice is delivered on the 4th, is suit on the 7th allowed, \
    or only on the 8th?"
  assumed := "Only on the 8th: the day of delivery is excluded and the last day included \
    (Gov't Code § 311.014(a)), so the tenant has all of the 7th (`earliestFiling`). A last \
    day on a weekend or holiday rolls forward (§ 311.014(b)). The case law has not been \
    searched for this."

theorem dayOfDeliveryCounts_settled : Settled dayOfDeliveryCounts := sorry

/-- `foreclosurePurchaser`. -/
def whoGetsThirtyDays : OpenQuestion where
  sections := [(.PR, "24.005")]
  question := "The 30-day sentence sits in Subsection (b), on tenants at will or by \
    sufferance, but speaks of 'a residential tenant' and the 'tenant's lease'. Does it \
    reach a tenant whose written lease (a) also describes?"
  assumed := "Yes: any residential tenant with a lease (`foreclosurePurchaser`)."

def whoGetsThirtyDays_statute : StatuteAnswer whoGetsThirtyDays where
  citation := "Tex. Prop. Code § 24.005(b)"
  code := .PR
  sect := "24.005"
  words := "the purchaser must give a residential tenant of the building at least 30 days' written \
    notice to vacate if the purchaser chooses not to continue the lease"
  holding := "The sentence reaches 'a residential tenant of the building' whose lease is junior to the \
    foreclosed lien and who pays timely and is not in default under 'the tenant's lease'. A \
    tenant with a written lease is exactly that, and its place in (b) does not take such \
    tenants out."
  changed := false

/-- `Facts.noticeGiven`. -/
def mailedNoticeDay : OpenQuestion where
  sections := [(.PR, "24.005")]
  question := "Since S.B. 38 repealed former Subsection (g), is a mailed notice 'given' on \
    the day it is mailed or the day it arrives?"
  assumed := "Not decided here: `noticeGiven` is the day the caller relies on."

theorem mailedNoticeDay_settled : Settled mailedNoticeDay := sorry

/-- `earliestFiling` for a forcible entrant. -/
def forcibleEntryDeadline : OpenQuestion where
  sections := [(.PR, "24.005")]
  question := "Subsection (d) lets the notice name a deadline to vacate, and requires only \
    that notice be given before suit. May suit be filed before the deadline named?"
  assumed := "No: not before the deadline, and on the day of an immediate notice \
    (`earliestFiling`)."

theorem forcibleEntryDeadline_settled : Settled forcibleEntryDeadline := sorry

end CaseLaw

end TxLaw.Rules.PR.EvictionNotice
